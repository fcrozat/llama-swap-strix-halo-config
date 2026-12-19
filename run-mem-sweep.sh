#!/usr/bin/env bash
# run-mem-sweep.sh - measure what these entries really cost the host, and what
# the router should therefore be told they cost.
#
# Produces the numbers that go into each entry's `capacities: {mem: }`. It never
# edits the config; it prints suggested claims and you write them by hand with a
# sentence about where the figure came from.
#
# WHY THE SHAPE IS THIS SHAPE (AGENTS.md, "Measuring without other clients in
# the sample"). Read this before changing anything here:
#
#   * The host is the only honest instrument. RSS and `podman stats` lie: a
#     model reporting 6.4 GiB of RSS was holding 111.8 GiB, the rest being kfd
#     device memory no container stat shows. So this samples MemAvailable and
#     takes peak = baseline - trough.
#   * `suggested` is what was resident when the first prompt was answered. For
#     an engine that sizes itself to the pool (`low-memory adapt`: faf's
#     prompt-cache RAM tier) that is a FLOOR, not the worst case - the tier grows
#     into the free pool afterwards, bounded only by the floor its own log names.
#     Those rows are priced at the pool minus that floor; AGENTS.md, and the foot
#     note under the table says which rows this applies to.
#   * On a gufo entry the host is not honest *alone*: one load moved
#     MemAvailable by 41208 while reporting `gpu_device_used_mib=56348`
#     (AGENTS.md, "Memory: measured, not guessed"). So each load also reads the
#     engine's own `load_started` / `load_completed` lines out of `podman logs`
#     before the unload removes the container, and the suggested claim is the
#     largest of the instruments with the winner named on the row - which
#     instrument a number came from is part of the number.
#   * A baseline is only good if the pool was empty when it was taken. This box
#     answers from one of its own models, so any request made between two
#     entries reloads the resident one and the baseline becomes the model being
#     evicted. Hence the guard: refuse to start unless `ls-*` is empty.
#   * A row is void, not conservative, if the journal shows a
#     `capacity: model=... evict=...` line dated inside that entry's window -
#     something else wanted a model while we were measuring.
#   * The whole window has to be ONE synchronous call. Returning from a wait is
#     itself a request to the model serving the session that runs this, which
#     reloads ~112 GiB inside the window. Do not detach this and poll it.
#   * Port 8080 is on the wildcard address, so the LAN and tailscale share the
#     engine. The window pins the unit to loopback with a systemd drop-in under
#     $XDG_RUNTIME_DIR (a reboot clears it, so a forgotten lock cannot outlive
#     the window), proves the pin by probing every non-loopback address, and
#     runs a watchdog that removes the pin if loopback itself stops answering.
#
# WHAT IT COSTS: the resident model is unloaded for the duration and every
# client gets connection-refused while pinned - about 1.5-2.5 min per entry,
# plus a cold reload of the restore model on the way out (61 s observed). That
# is a 500-free interruption (refusing a connect cannot kill a generation in
# flight, an eviction can) but it is still an interruption: announce it, and run
# it between requests, per AGENTS.md "Applying a change".
#
#   FLOOR=1000 ./run-mem-sweep.sh --run gufo-ds41
#     FLOOR MiB is the emergency line: MemAvailable is sampled every second for
#     the whole load and unload is posted the moment it goes under, so the one
#     entry that wants 122002 of a 124000 pool cannot turn the box into swap.
#     It is the only abort path either instrument has. Default 1000, 0 disables.
#
#   DECODE_TOKENS=24 ./run-mem-sweep.sh --run some-thinking-model
#     The probe asks for this many tokens (default 24). On a model that reasons,
#     max_tokens covers the thinking span, so 24 buys silence: content "",
#     finish_reason length. The row still measures memory correctly, so it is not
#     marked VOID - it is tagged EMPTY-REPLY with the finish reason and how many
#     characters of reasoning it spent, which is the evidence that the shipped
#     posture truncates. Raise the budget, or pass the switch that turns thinking
#     off, per the engine's own rules (AGENTS.md "Testing a model").
#   DRIVE_EXTRA_JSON='{"thinking":{"type":"disabled"}}' ./run-mem-sweep.sh --run x
#     Object merged into the probe request body. The probe prompt is fixed (it
#     must be the same request across entries), so this is how a row gets the
#     one field a given engine needs to answer at all.
#
#   DRIVE_IMAGE=1 ./run-mem-sweep.sh --run gufo-krea2-turbo
#     Drives /v1/images/generations (prompt "a red square", 1024x1024) instead
#     of chat. The three text-to-image entries error a chat request before the
#     image weights are exercised - their rows then price a near-empty load -
#     so without this switch the sweep cannot price them at all.
#
# Usage:
#   ./run-mem-sweep.sh                 # dry run: plan + guard, loads nothing
#   ./run-mem-sweep.sh --run           # the window, over every ${run} entry
#   ./run-mem-sweep.sh --run qwen3.8-27b openjev-q4
#   ./run-mem-sweep.sh --run --restore=hipfire-4b    # warm something else going
#   ./run-mem-sweep.sh --run --keep-open             # leave the pin in (debug)
#
# Decision models (`/v1/chat/completions` -> 501) are detected from that 501 and
# driven through /v1/systemone instead; the schema is in TODO.md §1.
set -uo pipefail

CONFIG=${CONFIG:-$(cd "$(dirname "$0")" && pwd)/capacity-ttl.yaml}
RUN=""
RESTORE=""
KEEP_OPEN=""
ENTRIES=()
for a in "$@"; do
  case "$a" in
    --run) RUN=1 ;;
    --restore=*) RESTORE=${a#*=} ;;
    --keep-open) KEEP_OPEN=1 ;;
    -*) echo "unknown flag: $a" >&2; exit 2 ;;
    *) ENTRIES+=("$a") ;;
  esac
done
[ -f "$CONFIG" ] || { echo "no config at $CONFIG (set CONFIG=)" >&2; exit 2; }

# Every route but /health has required an API key since 2026-12-07 (AGENTS.md,
# "Who may call the router"), and this script drives /v1 and /api, so it carries
# one too: the environment the unit was started with, else the file prometheus
# and the activity exporter read. Refuse without it rather than 401 into an
# abort - the first run after the key landed did exactly that, and the unload it
# 401'd left the pool full, which the guard then (correctly) refused to measure.
API_KEY=${LLAMA_SWAP_API_KEY:-}
if [ -z "$API_KEY" ] && [ -r "${HOME}/.config/llama-swap/api-key" ]; then
  API_KEY=$(head -n1 "${HOME}/.config/llama-swap/api-key")
fi
[ -n "$API_KEY" ] || {
  echo "no API key: export LLAMA_SWAP_API_KEY or populate ~/.config/llama-swap/api-key" >&2
  exit 2
}
export API_KEY

DROPIN=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/systemd/user/llama-swap.service.d/loopback.conf
PIN=${PIN_LISTEN:-127.0.0.1:8080}   # what the pinned unit listens on, and what we probe
MEM=${MEM:-}
[ -n "$MEM" ] || for m in /run/host/proc/meminfo /proc/meminfo; do
  [ -r "$m" ] && { MEM=$m; break; }
done
WATCH_PID=""

free_mib() { awk '/MemAvailable/ {printf "%d", $2 / 1024}' "$MEM"; }
resident() { podman ps --format '{{.Names}}' 2>/dev/null | grep '^ls-' | tr '\n' ' '; }

take_window() {
  echo "=== taking the window at $(date +%H:%M:%S) ==="
  echo "resident before: [$(resident)]  $(free_mib) MiB free"

  mkdir -p "$(dirname "$DROPIN")"
  printf '[Service]\nEnvironment=LISTEN=%s\n' "$PIN" > "$DROPIN"
  systemctl --user daemon-reload && systemctl --user restart llama-swap
  for _ in $(seq 1 60); do
    [ "$(curl -s -m 3 -o /dev/null -w '%{http_code}' "http://$PIN/health")" = 200 ] && break
    sleep 1
  done

  # Prove it: any other address of this box must refuse, or a foreign request
  # lands mid-sweep and voids the rows. `ip` is not always in the container.
  local leak=0 addrs=""
  addrs=$( (hostname -I 2>/dev/null || true
            awk '/32 host/ {print $1}' /proc/net/fib_trie 2>/dev/null) |
           tr ' ' '\n' | grep -vE '^127\.|^$|^0\.0\.0\.0$' | sort -u | head -3)
  if [ -z "$addrs" ]; then
    echo "  pin: no non-loopback address visible here - cannot prove it externally"
  fi
  for a in $addrs; do
    code=$(curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$a:8080/health" 2>/dev/null \
           || echo refused)
    printf '  pin %-16s %s\n' "$a" "${code:-refused}"
    [ "$code" = 200 ] && leak=1
  done
  printf '  pin %-16s %s\n' "localhost" \
    "$(curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$PIN/health")"
  [ "$leak" = 1 ] && { echo "ABORT: the pin leaked"; exit 1; }

  # Watchdog: if loopback itself dies, unpin first and die second. Kill this by
  # PID later - `pkill -f` matches the command line of the shell doing the
  # killing, which is this script.
  ( while sleep 5; do
      curl -s -m 4 -o /dev/null "http://$PIN/health" || {
        echo "watchdog: loopback stopped answering, releasing the pin"; drop_pin; exit 0; }
    done ) &
  WATCH_PID=$!

  echo "=== emptying the pool (the eviction everyone pays for) ==="
  for n in $(resident); do
    curl -s -m 90 -o /dev/null -w "unload ${n}: %{http_code}\n" \
      -H "Authorization: Bearer $API_KEY" \
      -X POST "http://$PIN/api/models/unload/${n#ls-}"
  done
  for _ in $(seq 1 90); do [ -z "$(resident)" ] && break; sleep 2; done
  # Empty is not the same as settled. 2026-12-01: the last container was gone at
  # 96650 MiB free and the pool was at 123865 a minute later - 27 GiB still on
  # its way back. A baseline taken into that rise sits *below* the load it is
  # supposed to bracket, so peak reads 0 and resid goes negative, which is what
  # the first row of that sweep did. Wait for the reclaim to stop.
  prev=$(free_mib) stable=0
  for _ in $(seq 1 45); do
    sleep 2; now=$(free_mib)
    drift=$(( now > prev ? now - prev : prev - now ))
    [ "$drift" -le 200 ] && stable=$(( stable + 1 )) || stable=0
    prev=$now
    [ "$stable" -ge 3 ] && break
  done
  echo "resident now: [$(resident)]  $(free_mib) MiB free (settled)"
  if [ -n "$(resident)" ]; then
    echo "ABORT: pool would not empty - a load now would evict it"
    exit 1
  fi
}

drop_pin() {
  [ -n "$KEEP_OPEN" ] && { echo "--keep-open: leaving the pin in place"; return; }
  [ -f "$DROPIN" ] || return
  rm -f "$DROPIN" && systemctl --user daemon-reload && systemctl --user restart llama-swap
  for _ in $(seq 1 60); do
    [ "$(curl -s -m 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/health)" = 200 ] && break
    sleep 1
  done
  curl -s -m 5 -o /dev/null -w 'after unpin, localhost/health: %{http_code}\n' \
    http://127.0.0.1:8080/health
}

cleanup() {
  rc=$?
  echo "--- cleanup at $(date +%H:%M:%S) (rc $rc) ---"
  [ -n "$WATCH_PID" ] && kill "$WATCH_PID" 2>/dev/null
  drop_pin
  echo "resident: [$(resident)]  $(free_mib) MiB free"
  exit $rc
}
trap cleanup EXIT INT TERM

if [ -n "$RUN" ]; then
  take_window
else
  echo "dry run: not pinning, not unloading, not loading"
fi

CONFIG="$CONFIG" MEM="$MEM" RUN="$RUN" RESTORE="$RESTORE" FLOOR="${FLOOR:-1000}" \
  LOAD_BUDGET="${LOAD_BUDGET:-}" \
  python3 - ${ENTRIES[@]+"${ENTRIES[@]}"} <<'PY'
"""The measuring half of run-mem-sweep.sh. Entries and live claims are read out
of the config, so this cannot go stale against it the way a hardcoded list does.
"""
import json, os, re, subprocess, sys, threading, time, urllib.error, urllib.request

SWAP = "http://127.0.0.1:8080"
API_KEY = os.environ["API_KEY"]
MEM = os.environ["MEM"]
CONFIG = os.environ["CONFIG"]
RUN = os.environ.get("RUN") == "1"
RESTORE = os.environ.get("RESTORE") or "gufo-flash-next"
FLOOR = int(os.environ.get("FLOOR") or 0)
DECODE_TOKENS = 220          # enough to be a real decode; KV is committed at init
SETTLE_S = 45
LOAD_BUDGET_S = int(os.environ.get("LOAD_BUDGET") or 300)   # 600 for a 122 GiB load
argv = sys.argv[1:]


def sh(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True).stdout.strip()


def parse(path):
    """{entry: {"claim": MiB|None, "family": "run"}} from the config's own text.

    Text, not YAML: this wants the same two facts a reader greps for, and it must
    not disagree with what llama-swap loads. Scoped to the `models:` block so
    `hooks: on_startup:` is not mistaken for an entry.
    """
    out, cur, in_models = {}, None, False
    for line in open(path):
        if line[:1] not in (" ", "#", "\n"):      # top-level key
            in_models = line.startswith("models:")
            continue
        if not in_models:
            continue
        m = re.match(r"^  ([A-Za-z0-9._-]+):\s*$", line)
        if m:
            cur = m.group(1)
            out[cur] = {"claim": None, "family": None}
            continue
        if cur and "${run}" in line:
            out[cur]["family"] = "run"
        m = re.search(r"capacities:\s*\{[^}]*mem:\s*(\d+)", line)
        if m and out[cur]["claim"] is None:
            out[cur]["claim"] = int(m.group(1))
    return out


def mem_avail():
    """MiB. meminfo counts KiB - reading it as MiB is a 1024x claim."""
    for line in open(MEM):
        if line.startswith("MemAvailable:"):
            return int(line.split()[1]) // 1024
    raise RuntimeError("no MemAvailable in " + MEM)


def resident():
    return [n for n in sh("podman ps --format '{{.Names}}'").split() if n.startswith("ls-")]


def post(path, obj, timeout=300):
    req = urllib.request.Request(SWAP + path, data=json.dumps(obj).encode(),
                                 headers={"Content-Type": "application/json",
                                          "Authorization": "Bearer " + API_KEY},
                                 method="POST")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read())


def unload(entry):
    """POST the unload and return the status. Through urllib, not a shell curl:
    the first version of this went through sh() with the header in single
    quotes, where the subprocess shell does not expand $API_KEY - the header
    went out as the literal string "$API_KEY", the unload 401'd, sh() swallowed
    it, and the container sat resident through the whole window while the sweep
    read it as a foreign load. A failed unload is now visible, not silent."""
    req = urllib.request.Request(SWAP + f"/api/models/unload/{entry}",
                                 headers={"Authorization": "Bearer " + API_KEY},
                                 method="POST")
    try:
        with urllib.request.urlopen(req, timeout=90) as r:
            return r.status
    except Exception as e:
        return f"unload failed: {type(e).__name__}: {e}"


def evictions(since):
    out = sh(f'journalctl --user -u llama-swap --no-pager --since "@{int(since)}" 2>/dev/null')
    return [l for l in out.splitlines() if "capacity: model=" in l and "evict=" in l]


# What the probe actually got back. A load is proven by the pool moving; whether
# the model ANSWERED is a separate fact, and at DECODE_TOKENS=24 a thinking model
# spends the whole budget on reasoning and returns content "" (AGENTS.md: lfm3
# did it at 900 too). Recording the shape keeps "ok" meaning "loaded" without
# letting it also mean "answered".
ANSWER = {}


def answer_shape(body):
    ch = (body.get("choices") or [{}])[0]
    msg = ch.get("message") or {}
    usage = body.get("usage") or {}
    return {"finish": ch.get("finish_reason"),
            "content": len(msg.get("content") or ""),
            "reasoning": len(msg.get("reasoning_content") or ""),
            "completion_tokens": usage.get("completion_tokens")}


def drive(entry, deadline):
    """Trigger the load plus one request. Returns how it was driven, or None."""
    extra = json.loads(os.environ.get("DRIVE_EXTRA_JSON", "{}"))
    # DRIVE_IMAGE=1 drives the image verb's own route instead. The three
    # text-to-image entries answer /v1/images/generations, and a chat request
    # to them errors before the image weights are ever exercised - the row
    # then prices a near-empty load, which is what the 2026-12-18 batch found
    # on all three (~400 MiB peaks against 24000-36500 claims). 1024x1024 is
    # the shape their claims were measured at: activations scale with pixels,
    # and a smaller probe would under-claim.
    image = bool(os.environ.get("DRIVE_IMAGE"))
    if image:
        route = "/v1/images/generations"
        body = {"model": entry, "prompt": "a red square",
                "size": "1024x1024", **extra}
    else:
        route = "/v1/chat/completions"
        body = {"model": entry, "max_tokens": DECODE_TOKENS,
                "messages": [{"role": "user", "content": "Reply with exactly: sweep"}],
                **extra}
    while time.time() < deadline:
        try:
            resp = post(route, body)
            ANSWER.clear()
            ANSWER.update(answer_shape(resp))
            return "image" if image else "chat"
        except urllib.error.HTTPError as e:
            body = ""
            try:
                body = e.read().decode(errors="replace")
            except Exception:
                pass
            if e.code == 501 and "systemone" in body:
                try:                      # decision model, by design (TODO §1)
                    body = post("/v1/systemone", {
                        "model": entry, "state": "sweep baseline for measurement",
                        "questions": {"q": {"type": "noul",
                                            "instructions": "Report the load."}}})
                    ANSWER.clear()
                    ANSWER.update({"finish": "systemone",
                                   "content": len(json.dumps(body)),
                                   "reasoning": 0,
                                   "completion_tokens": None})
                    return "systemone"
                except Exception:
                    pass
            return None
        except Exception:
            time.sleep(2)                 # container starting, or queued behind us
    return None


def engine_lines(entry):
    """What the engine itself says this load cost, from its container log.

    Only gufo prints these. `host_available_mib` is on both load lines, so the
    delta is the engine's own view of what the host gave up; weights it staged
    and never uploaded to the device are invisible to that delta, which is why
    `gpu_device_used_mib` at `load_completed` is weighed beside it and not after
    it. llama.cpp logs neither, so both stay None and the host stands alone.
    Has to run before the unload takes the container, and its log, away.

    faf prints neither field, so both stay None for it - but its startup block
    says it adapts, which is the other thing the row needs to carry.
    """
    txt = sh(f"podman logs ls-{entry} 2>&1") or ""
    avail = [int(n) for n in re.findall(r"host_available_mib=(\d+)", txt)]
    dev = [int(n) for n in re.findall(r"gpu_device_used_mib=(\d+)", txt)]
    return {"eng": (avail[0] - avail[-1]) if len(avail) >= 2 else None,
            "dev": dev[-1] if dev else None,
            "adapt": bool(re.search(r"low-memory adapt", txt))}


def measure(entry):
    base = mem_avail()                    # pool verified empty before this ran
    trough = base
    deadline = time.time() + LOAD_BUDGET_S
    t0 = time.time()
    # drive() blocks until the model answers, which is exactly when the load
    # lands, so nothing here would see a 122 GiB overshoot in time to stop it.
    # Sampled in a thread instead: it also makes the trough a 1 s series rather
    # than whatever the settle loop happened to catch.
    stop = threading.Event()
    watch = {"low": base, "at": None}

    def keep_watch():
        while not stop.is_set():
            a = mem_avail()
            if a < watch["low"]:
                watch["low"], watch["at"] = a, time.time()
            if FLOOR and a < FLOOR:
                print(f"  {unload(entry)}", flush=True)
                print(f"  GUARD: MemAvailable fell to {a} MiB (floor {FLOOR}) - "
                      f"unloaded {entry}", flush=True)
                return
            time.sleep(1)

    th = threading.Thread(target=keep_watch, daemon=True)
    th.start()
    how = answered = None
    plateau, stable = base, 0
    try:
        how = drive(entry, deadline)
        answered = round(time.time() - t0, 1)
        plateau, stable, until = mem_avail(), 0, min(deadline, time.time() + SETTLE_S)
        while time.time() < until:
            time.sleep(1)
            a = mem_avail()
            trough = min(trough, a)
            if a == plateau:
                stable += 1
                if stable >= 3:
                    break
            else:
                plateau, stable = a, 0
    finally:
        stop.set()
        th.join(timeout=5)
    trough = min(trough, watch["low"])
    settled = max(plateau, trough)
    eng = engine_lines(entry)             # before the unload, or it is gone
    us = unload(entry)
    if not (isinstance(us, int) and us == 200):
        print(f"  {entry}: {us}", flush=True)
    return {"base": base, "trough": trough, "settled": settled, "peak": base - trough,
            "resid": base - settled, "answered": answered, "how": how,
            "guard": watch["low"] if (FLOOR and watch["low"] < FLOOR) else None, **eng}


CFG = parse(CONFIG)
plan = argv or [k for k, v in CFG.items() if v["family"] == "run"]
unknown = [e for e in plan if e not in CFG]
if unknown:
    sys.exit(f"not entries in {os.path.basename(CONFIG)}: {', '.join(unknown)}")

t0 = time.time()
print(f"mode: {'MEASURE' if RUN else 'DRY RUN - loads nothing'}   config: {CONFIG}")
print(f"meminfo: {MEM}  ({mem_avail()} MiB free now)")
print(f"resident: {resident() or '[]'}")
for e in plan:
    print(f"  {e:20} live claim {CFG[e]['claim']}  family {CFG[e]['family']}")
if not RUN:
    print(f"~1.5-2.5 min per entry, so about {len(plan) * 2.5:.0f} min window; "
          f"{RESTORE} is unloaded for it and warmed again on the way out")
    if resident():
        print(f"REFUSE: pool not empty ({resident()}) - run it inside the window")
    sys.exit(0)

def wait_empty(limit_s=90):
    """The unload is graceful: a stopped container can still be listed for
    seconds while it releases tens of GiB of device memory (observed ~10 s on
    qwen4). The 21:29 window unloaded a row's model and the next row's empty-pool
    check read the still-stopping container as a foreign load a second later, and
    the sweep stopped after one entry. Wait the container out before looking
    again; a truly foreign model never drains, and the check below still stops
    the sweep on it."""
    for _ in range(limit_s // 2):
        if not resident():
            return True
        time.sleep(2)
    return not resident()


rows = []
for e in plan:
    since = time.time()
    if resident():
        wait_empty()
    if resident():
        print(f"  {e}: pool is not empty ({resident()}), stopping the sweep")
        break
    m = measure(e)
    void = evictions(since)
    if m["guard"] is not None:
        status = f"ABORT (guard: hit {m['guard']} MiB)"
    elif void:
        status = f"VOID ({len(void)} eviction line(s))"
    else:
        status = "ok"
    # An answered reply is not part of a memory row's evidence, but an empty one
    # on a chat entry is worth saying out loud: it means the shipped posture
    # truncates, which the load numbers would otherwise hide.
    if m["how"] == "chat" and not ANSWER.get("content"):
        status += f" EMPTY-REPLY(finish={ANSWER.get('finish')}, " \
                  f"reasoning={ANSWER.get('reasoning')}c)"
    rows.append((e, m, status))
    fmt = lambda v: f"{v:>6}" if v is not None else "     -"
    print(f"  {e:20} claim {CFG[e]['claim'] or 0:>6}  base {m['base']:>6}  "
          f"trough {m['trough']:>6}  peak {m['peak']:>6}  resid {m['resid']:>6}  "
          f"eng {fmt(m['eng'])}  dev {fmt(m['dev'])}  "
          f"{m['answered']}s via {m['how'] or 'UNDROVE'}  {rows[-1][2]}")

print(f"restoring {RESTORE} ...")
try:
    post("/v1/chat/completions", {"model": RESTORE, "max_tokens": 8,
                                  "messages": [{"role": "user", "content": "ping"}]})
except Exception as ex:
    print(f"  restore failed ({type(ex).__name__}: {ex}) - the next request pays the "
          "cold load")
# A row counts when the load is proven, which is either an answered request or
# the engine's own load_completed line. The audio entries answer nothing a chat
# completion can carry, so `how` stays None on a load that really happened and
# really moved the pool; dropping them threw away good rows.
keep = [r for r in rows if r[2] == "ok" and (r[1]["how"] or r[1]["eng"] is not None)]
if keep:
    print("\nentry                 live    peak   resid     eng     dev  suggested  from")
    for e, m, _ in keep:
        # The largest instrument wins. Under-claiming is the failure that loads
        # two models which do not fit; over-claiming only evicts early. Naming
        # the winner is what lets the config sentence say where the number came
        # from, which AGENTS.md asks for.
        won = {"peak": m["peak"], "resid": m["resid"],
               "engine": m["eng"] or 0, "device": m["dev"] or 0}
        src = max(won, key=won.get)
        # Round UP, never to nearest: on 2026-12-01 the nearest-500 rule offered
        # 6000 for a measured peak of 6056, i.e. a claim below what the load
        # actually cost - the direction that loads two models which do not fit.
        sug = ((won[src] + 499) // 500) * 500
        print(f"{e:20} {CFG[e]['claim'] or 0:>6}  {m['peak']:>6}  {m['resid']:>6}"
              f"  {m['eng'] or 0:>6}  {m['dev'] or 0:>6}  {sug:>9}  "
              f"{sug - (CFG[e]['claim'] or 0):+} {src}")
    adaptive = [e for e, m, _ in keep if m.get("adapt")]
    if adaptive:
        print(f"  {', '.join(adaptive)}: the engine said it adapts, so `suggested`"
              " is the resident set at first token, not the worst case. Its RAM"
              " caches grow into the free pool up to the floor the same log line"
              " names; price the row at the pool minus that floor (AGENTS.md), or"
              " the claim admits a co-tenant those caches will then take from it.")
    logged = [e for e, m, _ in keep if not m["how"]]
    if logged:
        print(f"  {' '.join(logged)}: loaded and measured on the engine's own "
              "load_completed, but never answered a request - the row is a load, "
              "not a decode")
print(f"window: {int(time.time() - t0)} s over {len(rows)} entries, "
      f"{len(rows) - len(keep)} voided or undriven - write the kept ones into the "
      "config by hand, each with its method beside it")
PY
