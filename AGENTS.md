# strix launchers

llama-swap routing config plus container launchers for one AMD Strix Halo box
(gfx1151, 124.4 GiB of unified CPU/GPU memory). Clients call llama-swap on
:8080 and name a model; llama-swap starts and stops every engine container
itself, rootless as uid 1000, each published on 127.0.0.1 so nothing bypasses it.

## Applying a change

**A save restarts the resident engine, so this unit ignores saves.**
`-watch-config` polls every 2 s and, when the config changes, stops the running
model container and starts it again - any save, even one that edits only a
comment, even for a model whose entry did not change. Observed: a save recreated
`ls-gufo-flash-next` and the cold reload took 61 s, with every client that wanted
that model waiting behind it. `run-llama-swap.sh` defaults it on, so `llama-swap.service` sets
`Environment=WATCH_CONFIG=false`. That file is tracked here and symlinked to
`~/.config/systemd/user/llama-swap.service`, so editing it edits the service -
`systemd-analyze --user verify llama-swap.service` checks it and `daemon-reload`
makes systemd read it, though the running unit keeps its old settings until it
restarts. Applying `capacity-ttl.yaml` is an explicit restart, never a file write.

Which leaves the etiquette the same either way: announced, between requests,
never while a person or another agent session could be mid-request.

`systemctl --user stop llama-swap` stays off the table outright: it takes away the
model this agent answers from and nothing returns it until the unit starts again.
To free memory with no config change, unload one model instead -
`podman stop ls-<model_id>` or `curl -X POST localhost:8080/api/models/unload/<model_id>`
- the curl form needs a key, `podman stop` does not.

1. Look at what is warm first: `podman ps --format '{{.Names}}' | grep '^ls-'`.
   Anything resident is what the restart will interrupt.
2. Edit `capacity-ttl.yaml` (`config.yaml` is a symlink to it; keep it one), then
   validate with the package binary - `/usr/bin/llama-swap` on the host,
   `/run/host/usr/bin/llama-swap` inside a distrobox - done when it prints
   `config is valid: N model(s)` with N moved by exactly what was added. Validation
   substitutes `${env.LLAMA_SWAP_API_KEY}` exactly as a load does, so source the
   secret first (`set -a; . ~/.config/llama-swap/env; set +a`) or it stops with
   `environment variable 'LLAMA_SWAP_API_KEY' is not set`. If the
   edit touches `store.path`, `mkdir -p` its directory first: `-validate` refuses a
   missing parent (`directory ... is not writable: no such file or directory`) and
   llama-swap creates no directory, so the unit fails at startup rather than
   falling back to a memory store.
3. `systemctl --user daemon-reload && systemctl --user restart llama-swap`, then
   wait for the preload's `Health check passed`, which is in
   `journalctl --user -u llama-swap --since '-2 min'` - not in
   `curl -s localhost:8080/logs`, since `/logs` needs a key like every route
   except `/health`; the box is not usable before that.
4. Confirm the id and its alias in `/v1/models` (with the key - see *Who may call
   the router*), and commit - the history is this
   file's changelog, one commit per behaviour change, explaining the number rather
   than just the edit.

What the webui badges a model with comes from two places: a `capabilities` block in
its entry, or discovery when it first becomes ready, cached in the SQLite store at
`store.path` for 30 d and rewritten on every load. With no `store` that cache is
`:memory:`, so a restart blanks every badge until each model is used again - which
is what the listing looked like on 2026-11-24. Two engines cannot answer the
question about themselves at all, so their blocks are the only source there. Gufo is
read for a context length only, which is why the `--mmproj` entries claim
`in: [text, image]` by hand, and hipfire reports no context length at all, so its
prober takes the listing only. `tools` stayed unset on all of them until
2026-12-18, when function calling was first proven on this box - on qwen4, under
its production default, which now carries `capabilities.tools: true`. The rest
stay unset until each answers a tools request the same way: the rule above
applies, a claim is a client sending requests that fail.

Health is `/health` (swap) and `/ready` (a loaded engine) - except fastasfuck,
which has no `/ready` and is checked on `/health` by its own `checkEndpoint`.
`/api/version` gives
the build actually running - `version`, `commit`, `build_date` - which is how a
package upgrade is confirmed. `/v1/models/{id}` is not implemented - it 404s for
good ids too, so never treat it as a health check. Neither is `/api/models` nor
`/api/allmodels`, so a `capacities.mem` claim is not readable over HTTP at all:
read the file, or the router's own `capacity: model=` journal line.

## Ours vs vendored

`capacity-ttl.yaml` is the live config (`config.yaml` is a symlink to it),
`capacity-old.yaml` and `simple-routing.yaml` are earlier layouts kept for
reference, and `run-*.sh` (each documents itself in its header),
`README.md`, `TODO.md` and `PUBLISHING.md` are ours; `README.md` is the
public intro the front page renders.

Nothing upstream is vendored, because nothing upstream arrives here: llama-swap
is a distro package. An engine upgrade is a package
transaction plus the announced restart above, rollback is the distro's own
snapshot tool, and neither is this repo's business - neither leaves a file in
this directory for `.gitignore` to mind. This tree publishes no license file:
upstream's MIT text was never ours to claim.
Upstream's config documentation is its own repo README. The live config and
`simple-routing.yaml` carry the schema modeline an editor resolves keys and pool
names against (`capacity-old.yaml` is a superseded snapshot, left as it was):

    # yaml-language-server: $schema=https://raw.githubusercontent.com/mostlygeek/llama-swap/refs/heads/main/config-schema.json

## Publishable history

This tree and its whole history are meant to be cloned by strangers, so write
every commit for that reader. Config paths take `${env.HOME}` (or the `home`
macro built on it) and prose takes `$USER` or `~`, which keeps the local account
name out of every blob. A commit message names a thing rather than quoting it -
"the literal absolute path", and a probe's output as the claim it supported.
The author identity is the one personal thing kept deliberately, on every
commit: it is a decision, so it stays.

### Pre-commit leak gate

Before every `git commit`, run this gate on the exact staged payload and the
proposed commit message. A clean `HEAD` or working tree is not enough.

1. **Stage deliberately.** Use explicit paths; never use `git add -A` for a
   broad change without reviewing every path. Run `git diff --cached --check`
   and inspect the complete `git diff --cached`. Exclude credentials, keys,
   certificates, bundles, logs, probes, `.env` files and harness state.
2. **Scan the payload.** Check the staged diff and message for the local
   account name and `/home/<name>`, private hosts/IPs, private-key markers,
   credential assignments and `user:pass@` URLs. Use `${env.HOME}`, `$USER`,
   `<private-IP>` and `<node>.ts.net` placeholders; never copy values from
   `~/.config`, environment files, journals or containers.
   **Done:** every hit is removed or an intentional placeholder, and the
   message names the thing rather than quoting the value.
3. **Audit history before pushing.** Run the full five-surface object-store
   audit in `PUBLISHING.md` over all refs, including messages, identities,
   refs/paths and unreachable objects. Use a positive control so an empty blob
   list cannot pass. **Done:** all critical needles are zero or explicitly
   justified; after a rewrite, a fresh clone passes the same audit.
4. **Stop on a hit.** Do not commit or push a suspected leak. If it is already
   committed, follow the rewrite procedure in `PUBLISHING.md`; deleting it in
   a later commit is not enough.

Anything already committed is a history problem rather than an edit: audit the
object store, then rewrite it. `PUBLISHING.md` is that runbook - what clean
means, the five surfaces to grep, the `filter-repo` traps (`--replace-text`
reaches blobs only; binaries are skipped whole), and why the tip needs
hand-writing after a substitution. Every hash changes, so a first push is a
one-way door, so audit again before pushing. `TODO.md` §3 records what the last
audit found and how the first push went; `PUBLISHING.md` ends with the
`gh repo create` line for a box that has no remote yet.

## Memory: measured, not guessed

The pool is the binding constraint, not the GPU -
`routing.router.settings.capacity.pools.mem: 124000` MiB allowed resident at
once, `evict_cost` decides who leaves, `globalTTL: 900` reclaims after idle, and
`npu: 1` keeps a single hipfire container on `/dev/accel/accel0`. That ceiling
was raised to its current value rather than tightened: 124000 is 97.3% of the
box, because the largest measured model costs 122930 - gufo-ds41, retaken on
0.7.0, against the 122002 that set the ceiling - and a ceiling below a model
means llama-swap refuses to start it. Nothing protects the machine except that
the top two claims cannot coexist with much of anything. Nothing cushions an
overshoot either: `SwapTotal: 0` on this box, so a claim that under-states its
model does not degrade it slowly, it hands the OOM killer the choice of victim.
ds41 resident leaves 1021 MiB of MemAvailable, and that is the whole margin.
The one exception to "nothing cushions an overshoot" is fastasfuck's prompt-cache
RAM tier, which watches `/proc/meminfo` every second and gives RAM back when
anything else grows - a brake, not a cushion: it holds MemAvailable at its own 4
GiB margin and it cannot give back what a load has already taken.

Why a model vanished is one grep, and it is also the check on the measurement
below: `journalctl --user -u llama-swap | grep 'capacity: model='` prints
`capacity: model=gufo-flash-next evict=[loom-inkling] pools=map[mem:118000 ...]`
and names the model someone asked for and who was stopped to make room. Read it
as an observation, not a schema: the pool value is what the config held that day
and `loom-inkling` is an entry this file no longer has. The `model=` / `evict=`
pair is the answer; the numbers beside it are not.

Read `host_available_mib` from the engine's own `load_started` / `load_completed`
lines (`podman logs ls-<id>`) and use the delta, but only from a load that
loaded alone: a load that evicted something reports the evicted container's
memory coming back while its own goes out, so the delta is wrong in whichever
direction the churn went. RSS lies: flash-next reports 6.4 GiB of RSS while
holding 111.8 GiB, `Mlocked` stays 0, and the rest is kfd device memory no
container stat shows. Every `capacities: {mem:}` is a claim
about physical RAM; a guessed one is how two models get loaded that do not fit.
An engine's delta is what that engine counts, which is not always what the host
is short: gufo-deepseek reports 101145 while the host gave up 112863, the gap
being expert staging and its component cache. Take both and claim the larger.

For a gufo entry a third figure has to be weighed: the same load that moved
MemAvailable by 41208 reported `gpu_device_used_mib=56348`. Two instruments 15
GiB apart on a box with one pool of RAM, and which one is physically right is
not settled here - that the host reading is not safe alone is. So a gufo row is
the larger of the two at `load_completed`. Settling is worse still: the host
residue fell to 7696 once the weights were uploaded, so a settled reading is the
staging buffers rather than the model and under-states the load 7x. What would
settle the device figure is a second model loaded beside it with /proc/meminfo
watched the whole way, not a third reading of the same load.

`run-mem-sweep.sh` reads all three per load and prints the winner beside the row
(`peak`, `resid`, `eng`, `dev`), because by hand a row gets adopted from
whichever instrument happened to be read first. The engine lines have to be read
out of `podman logs` before the unload removes the container, which is why they
are taken inside the measurement rather than after it. The suggestion rounds the
winner UP to the next 500: until 2026-12-01 it rounded to nearest, which offered
6000 for a measured 6056 - a claim below what the load cost, in the one
direction that loads two models which do not fit.

llama.cpp logs no `host_available_mib` at all, so for its entries the method is
to sample meminfo every half second across the load and take the trough
(`/run/host/proc/meminfo` where it exists; this distrobox has no `/run/host/proc`
and the fallback `/proc/meminfo` is the host's - `MemTotal` there is the full
124.4 GiB and a `--pid=host` read agrees within 40 MiB). Two things make that
trustworthy. Empty the pool first and verify it *settled*, not merely empty: the
2026-12-01 sweep printed 96650 MiB free with no `ls-*` resident and 123865 a
minute later, and its first row baselined into that rise, reading peak 0 and
resid -22882 - so the script waits for MemAvailable to plateau before the first
baseline now. And this box answers from one of its own models, so a request you
did not plan for reloads 112 GiB between two entries and the baseline becomes
the model being evicted - two rows of the first sweep were void that way. And take a
repeat: qwen3.8-27b measured 54883, then 54674 with its 17 GiB of weights
already in the page cache, 0.4% apart, which is what shows the trough is the
resident set and not cached file reads. Settled and trough agreed on every row
of that sweep, so llama.cpp commits KV at init and `--ctx-size` sets the bill
before a token is read - 131072 in the run macro through that sweep, and 65536
since 2026-11-24. The `${run}` claims were retaken at 65536 the same evening and
moved 3374-13056 MiB depending on how much context the arch buys (`TODO.md` §1);
the gufo entries are still on 131072 and have not been retaken. `TODO.md` §1 has
both tables.

Read the label though: hipfire's `free_after_weights=` is memory still free, not
a weight size. Its KV is `vmm` - the load says `0 MiB committed at load` and
commits per token as context grows - so what is resident after a short probe
says nothing about a long prompt, and a resident-set delta taken then
under-claims. For hipfire the claim is the full-context worst case, built from
its own lines: weights + `kv_bytes_per_token` x `max_seq` + prefill scratch +
draft/vision. That is a second method beside the delta, and it is worth saying
which one a number came from.

A third instrument, for an engine that sizes itself to the pool - and for those
the sweep's `peak` is a floor, not a bill. faf closes its startup block with its
own accounting: `memory: MemAvailable 30.5 GiB after loading (GPU buffers 87.3
GiB for 4 slots, n-gram row cache 1.5 GiB); needs the prompt cache's RAM margin
4.0 GiB + one state at full capacity (262,144 tokens) 4.2 GiB = 8.2 GiB
(low-memory adapt: short of it, the RAM caches are turned down)`. Host and engine
agree there to 1.4 GiB, where gufo's two instruments sit 15 GiB apart. What that
line prices is the floor, so the row is the empty pool minus the floor - 123759 -
8397 = 115362 - and not the 94332 the sweep measured, because the RAM caches are
not yet full when the first prompt is answered. Adopt the peak and the smaller
claim admits a co-tenant that tier takes back within a minute, from a box with no
swap. Tell the two shapes apart by the load line: `pure static flat pre-allocation`
means the whole context's KV is already inside the peak, `commits per token as
context grows` means it is not.

## Measuring without other clients in the sample

Update, 2026-12-07: the pin is no longer a window - `llama-swap.service` now
carries `Environment=LISTEN=127.0.0.1:8080` itself, and `llama-swap-lan.service`
forwards the box's LAN address (`LAN_BIND` in `~/.config/llama-swap/env`) onto
that bind. The wildcard is gone for good and the drop-in below is superseded,
but the sweep still writes and removes one: it now writes the value the unit
already carries, and its unpin returns the unit to its own bind rather than
re-opening the wildcard. One interaction to know: the sweep's leak probe reads
the forwarder's 200 on the LAN address as a leak and aborts - which is honest,
the forwarder does re-open the LAN door mid-window - so stop `llama-swap-lan`
for the window (`systemctl --user stop llama-swap-lan`; it touches nothing
else) and the probe passes.

`:8080` on the wildcard address means the LAN and the tailscale interface share
the engine mid-measurement, so a delta or a tok/s figure can carry someone
else's queue - `gufo_sessions` batches four of them together. Pin the swap to
loopback for the window with a drop-in nothing tracks. It has to be a drop-in:
the unit's own `Environment=LISTEN=:8080` beats the manager environment, so
`systemctl --user set-environment` changes nothing.

`./run-mem-sweep.sh` is that window scripted end to end - dry run by default, and
with `--run` it pins, proves the pin against every non-loopback address, refuses
to measure a pool it cannot see empty, voids a row when a foreign `capacity:`
line lands inside its window, and unpins on a trap even if it is killed mid-run.
Prefer it to a hand-rolled batch. The recipe below stays because the script can
die between the pin and the trap, and then the cleanup is yours by hand.

```sh
D=${XDG_RUNTIME_DIR}/systemd/user/llama-swap.service.d/loopback.conf
mkdir -p "${D%/*}"
printf '[Service]\nEnvironment=LISTEN=127.0.0.1:8080\n' > "$D"
systemctl --user daemon-reload && systemctl --user restart llama-swap
# afterwards, for everyone again:
rm "$D" && systemctl --user daemon-reload && systemctl --user restart llama-swap
```

Under `$XDG_RUNTIME_DIR` on purpose: a reboot clears it, so a forgotten lock
cannot outlive the window. Prove it took twice - `systemctl --user show
llama-swap -p Environment` prints the loopback value, and a request to any other
address of the box, its LAN one or its tailscale one, refuses while
`localhost:8080/health` answers 200. A distrobox keeps working, because pasta
forwards the container's localhost to the host loopback; that is what lets a
shell in here measure a box shut to everything else.

It costs both monitoring jobs, not one. The `llama-swap` job (the `/metrics`
scrape of `host.containers.internal:8080`) goes `up == 0` straight away. The
`llama-swap-activity` exporter polls the same address, so it keeps serving its
last state, logs `poll failed ... Connection refused` every 10 s, and trips its
`last_poll_timestamp > 180` rule - which is expected for the window, not a
fault. If an agent runs this while it is served by the box itself, a detached
watchdog that probes `127.0.0.1:8080` and removes the drop-in on failure is
cheap insurance: the same forwarding that lets it measure is the only thing
keeping its own session alive. Clear the lock by hand when the window closes,
though: `pkill -f loopback-watchdog` matches the command line of the shell that
runs it and kills that shell before its `rm`.

Serving yourself is the harder half, and the only shape that survives it is one
synchronous tool call per sweep. A detached batch with its wait in a separate
call cannot work: returning from the wait is itself a request to your own model,
so the box reloads its 112 GiB engine inside the window and the baseline becomes
that eviction - that voided rows twice on 2026-11-24.

Nor is your session the only one. Ninety idle seconds logged six
`/v1/chat/completions` against the preload model, one of them a 108114-token
prompt, so a live agent works on these models and stopping its engine answers
the in-flight request with a 500. Unload what you are served by, keep every
model request out of the window, and read a `capacity: model=... evict=[...]`
line dated inside that window as grounds to void the row: something else wanted
a model while you were measuring. Date the engine's own lines with the same
care and expect skew between them and the journal - a load the host started at
17:52:01 logged itself as 16:52:26 inside the container, seconds agreeing and
the hour not - so match such lines on seconds and treat the hour as the
container's clock, not as evidence about which load was which.

An unmanaged probe container is worse than inaccurate, it is unsafe: the router's
pool arithmetic cannot see what a container it did not start is holding, so it
will load 112000 of managed pool onto a box where a probe has already taken
88 GiB. So a probe measures only from a pool verified empty, and the sweep says
so out loud when it refuses one (`24753 MiB free at 13:33`), with a guard that
stops a reloaded `ls-*` container for the length of the probe rather than letting
both land.

## Serving the tailnet on 8443, 8444, 8445 and 8446

Caddy (distro package, 2.11.4) fronts five apps for tailnet clients on four
listeners. `https://<node>.ts.net:8443` carries two of them, told apart by path:
`/llama-swap/*` strips its prefix and goes to `127.0.0.1:8080`, `/grafana/*`
keeps its prefix and goes to `127.0.0.1:3000`, `/v1/*` goes to `127.0.0.1:8080`
with nothing to strip, and `/` answers an index of all four instead of
redirecting to a guess. Strip versus keep is the apps' decision, not taste:
llama-swap has no base-path setting, so the engine must see `/v1/…` whole, while
grafana is configured with `GF_SERVER_SERVE_FROM_SUB_PATH=true` and checks the
path it is handed - stripping there leaves it answering `/grafana/` URLs while
being served `/`, which is a 404 for everything. Grafana's two halves therefore
move together. The front is **additive** for both: llama-swap listens in the
clear on `127.0.0.1:8080`, plus the LAN forwarder onto that bind, and grafana is
still published on 3000, so this adds a TLS path and takes nothing away from
either, and no change to caddy justifies a llama-swap restart. The node's name
and address are not in the repo: `~/.config/caddy/env` (from `caddy/env.example`)
supplies `TS_FQDN` and `TS_BIND`, the unit reads it with `EnvironmentFile=` and no
`-` prefix, and both sites bind `{$TS_BIND}` — an address, not the interface
name, which this build cannot resolve. A ts.net name is a private network's
name, so it belongs with the account name: out of the blobs (§15).

The third app, open-webui, is on `https://<node>.ts.net:8444/` at its root,
because it has no base-path setting of its own and cannot live under a prefix on
the shared listener: measured on the `:main` image, the SPA is mounted at `/`
with `/static` and `/ws` beside it, there is no `APP_BASE_PATH`-style env, and
the built HTML references `/_app`, `/static` and `/api` absolutely - a
`/openwebui` prefix, stripped or kept, hands the browser URLs this site does not
serve. A second site on the same bind keeps it unmodified at the root it was
built for, and the same certificate serves both listeners: a certificate is
issued for a name, not a name-and-port. This is the one part of the front that
is **not** additive: the quadlet in `~/strix/openwebui` pins the publish to
`127.0.0.1:3001` alongside it, so the LAN address and the tailscale address both
refuse `:3001` and 8444 is the only door off the machine - a client that had
`:3001` open when the pin landed had to move. Verified through 8444: `/health`,
the SPA and its absolute `/static` and `/_app` assets, and a websocket upgrade on
`/ws/socket.io/` (101 Switching Protocols - and note the app allows websocket
transport only, `transports=['websocket']`, so a curl polling handshake answers
400 "Invalid transport": the app, not the front). One measured fact the
Caddyfile now records with it: behind the front, open-webui's own access log
shows the forwarder's address (the host's own tailscale address, port 0), never
the tailnet peer, so caddy's journal is where "who is using the UI" gets
answered.

The unprefixed `/v1` is **proxied**, not redirected to the prefixed spelling. A 308
works and was built first, but it makes a client send its POST and its Bearer header
to a URL it did not ask for, and 308 is cacheable; before either, `/v1/models` fell
through to the index and answered `200 text/html`, a wrong answer that reads like a
reply (§15).

Applying a caddy change is `systemctl --user reload caddy`: `ExecReload` is
`caddy reload`, no listener closes and no engine is touched, so the etiquette of
*Applying a change* does not bind this unit. It does bind `restart`, which drops
the listener and then waits out a 300 s grace for connections in flight.

Six things to know before editing `caddy/Caddyfile`, all measured (§15):

- `caddy validate` never binds a socket, so it passes every address mistake in the
  file. Only a start finds them. `caddy fmt` rewrites `{$VAR}` as `${VAR}`.
- `bind tailscale0` fails — the bind value goes to the resolver, and `getent
  ahostsv4 tailscale0` is empty. The tailnet IP is in the file; `tailscale ip -4`
  refreshes it, and a stale address is a unit that will not start rather than a
  server quietly open on the wrong interface. A hostname site address on its own
  binds every local address, so the `bind` line is what keeps both listeners
  off the LAN.
- An **empty** placeholder is not caught by an absent file and does not fail:
  substitution yields nothing, `validate` says "Valid configuration", and the server
  that starts provisions no http listener at all — unit active, no error, nothing
  served. `ExecStartPre` therefore tests both values non-empty. Check `ss -tlnp`,
  never `is-active`, when asking whether this front is up.
- Without `auto_https disable_redirects` a hostname site makes caddy reach for
  :80 and :443, and the failure prints as
  `listening on <the tailnet address>:80: bind: permission denied` — a global-options
  problem wearing a port problem's clothes.
- `servers { metrics }` is what puts HTTP traffic on the admin endpoint at
  `localhost:2019/metrics` - durations, time to first byte, in-flight, sizes, by
  status code. Remove it and the endpoint still answers, with the two reload gauges
  and the upstream health, so nothing errors: the monitoring scrape succeeds and
  every traffic panel goes blank (104 series against 2, measured on a throwaway
  copy). The consumer is `~/strix/monitoring`, which scrapes that address from the
  host's network namespace - which is also why the admin endpoint must stay on
  loopback: it is unauthenticated, and it can `/stop` this server or POST it a
  replacement config.
- `handle`'s shorthand takes **one** matcher token. `handle /v1 /v1/*` does not
  parse, and the error - `wrong argument count or unexpected line ending after
  '/v1/*'` - is the same one a quoting mistake produces, so it reads as neither. The
  single-token `handle /v1*` does parse and also catches `/v1foo`; two paths want a
  named matcher. Each proxied block carries its own `flush_interval -1`, so the
  copies move together or one spelling stops streaming.

`ProtectHome=no` and `--security-opt label=disable` are requirements, not
sloppiness. The package's own unit runs unconfined; a user unit does not, and runs
as `caddy_t`, which is denied `getattr` on its own admin.sock and on the symlinked
config (labels already correct — `restorecon` moves nothing, so it is a domain
problem). And `ProtectHome=read-only` hides the symlinked config's target from the
`readlink -f` that `run-caddy-cert.sh` uses, so the renewal dies there.

Cert: `tailscale cert` under the tailscale CA, ~90 d. `caddy-cert.timer` runs it
daily with `--min-validity 336h` — which returns the cached pair until 14 days
remain — writes `~/.config/caddy/certs/` (key `0600`, never in this repo) and
reloads only when the bytes changed. `DRY_RUN=true ./run-caddy-cert.sh` mints into a
temp dir and proves the pair against itself — cert and key public halves are the same
number, SAN is the name asked for — touching neither the live files nor caddy; it is
also how to check the admin console has HTTPS enabled for the tailnet at all. The
name comes from `TS_FQDN` in that same env file, so a clone without one fails with a
sentence instead of issuing for the wrong host. A request to `/llama-swap/*` here is
a request to llama-swap: the resident-model rule in *Measuring without other clients
in the sample* applies unchanged, and ignoring it costs a swap through this front as
fast as through 8080.

The front carries the router's key rule unchanged too, which is the point of it:
caddy forwards `Authorization` and injects nothing, so through TLS
`/llama-swap/v1/models` is 401 and 200-with-a-Bearer, the unprefixed `/v1/models`
answers the same two, `/llama-swap/health` is the 200 that needs no credential,
and `/llama-swap/ui/` answered 200 to `curl -u x:<key>`.
A tailnet client that stopped working when the key went on is missing a key, not a
certificate - and see *Who may call the router* before assuming the front broke.

The fourth app, ComfyUI, is on `https://<node>.ts.net:8445/` at its root for the
same reason open-webui has :8444: it is built for `/`, has no base-path setting,
and the frontend's `/api` calls and `/ws` websocket are made from the app's point
of view of `/` (its first HTML is `./assets`-relative, which is not the part a
prefix breaks). The deployment is the only one here that is not an engine under
the swap's management: `run-comfyui.sh` (ad-hoc, foreground) and
`comfyui/comfyui.container` + `comfyui/install.sh` (quadlet) both run the kyuz0
gfx1151 toolbox image, publish 127.0.0.1:8188 only, and carry no authentication
of their own — the :8445 front is the only door off the machine and tailnet
membership is the gate. Memory: the swap's pool cannot see this container and
the box has no swap, so a workflow beside a ~112 GiB-class LLM is an
OOM-killer election, not a slowdown; the quadlet is therefore started, not
enabled, and nothing image-shaped is resident by default. The model directories
are the cockpit's defaults (`~/comfy-models` and friends), so a download here
and a download from ai-toolbox-cockpit's ComfyUI backend are the same files.
The llama-swap wiring is env plus a custom node: the container carries
`OPENAI_API_BASE_URL`/`OPENAI_BASE_URL` at `host.containers.internal:8080/v1`
and `OPENAI_API_KEY` from `~/.config/comfyui/env`, which `comfyui/install.sh`
rewrites from the swap's one-line key file on every install (600, never in this
tree) — ComfyUI core has no LLM client, so the node that actually calls is one
installed through ComfyUI Manager. The image is the floating `:latest`, the
`gufo_image` posture: a pull moves the engine version and nothing in this tree
announces it. Verified on the live box: UI and `/system_stats` through the front
(GPU named, websocket upgrades 101 over HTTP/1.1), and `/v1/models` from inside
the container lists 40 ids with the key accepted.

The fifth app, Gufo Image Studio (accemlcc/gufo-image-studio — a Python-stdlib
web UI: text-to-image, brush-masked inpainting, outpainting, LoRA controls),
is on :8446 and is the only image UI here that talks to gufo THROUGH the
router: `GUFO_IMAGE_URL`/`GUFO_LLM_URL` are the swap root, the studio appends
`/v1/images/…` itself, and a generation loads Qwen-Image-2.1-Turbo (33500),
Krea-2-Turbo or FLUX.3-Image-Klein under the same pool arithmetic as every
other request — measured on the live box: qwen4 (74000) and the image model
coexist at 107500 of the 124000 pool, nothing evicted, and a 1024x1024
generation answered through studio → swap → gufo in 30.5 s cold. Two deltas
from upstream, kept as patches in this tree and applied idempotently by
install.sh and run-gufo-image-studio.sh: `backend-token-env-fallback.patch`,
because upstream's UI sends a backend token only for its Unsloth mode, giving
`_backend_token` and the enhancer an env fallback (`GUFO_BACKEND_TOKEN` /
`GUFO_LLM_TOKEN`, one swap key under two names, in
`~/.config/gufo-image-studio/env` written by install.sh); and
`model-list-filters.patch`, because the router's list order puts DeepSeek
V4.1 Flash — the ~123 GiB chat model, this tree's data[0] trap — at the top
of what the studio would otherwise offer, and both dropdowns default to an
"Auto" (empty model) the router answers with "no model id could be
identified" (measured): with `GUFO_IMAGE_MODELS` and `GUFO_LLM_MODELS` set
(the swap's image and chat ids, spelled in the quadlet and the run script —
append there when capacity-ttl.yaml gains a model), the two model endpoints
are narrowed server-side, each dropdown ordered BY its whitelist so the
deployment's first id is the default selection, and "Auto" is dropped from
both. Verified: `/api/models` answers exactly the three image ids, `/api/llm/models`
the chat whitelist in order, both `filtered: true`; an enhance through
`qwen3.8-27b` — chosen to sit beside a resident model at 119000 of the
124000 pool — answers, and a generation still answers. Known limits, measured: the swap does not
forward `/sdapi/v1/loras` (404 keyed), so the studio's LoRA dropdown stays
empty; generation and the enhancer are unaffected.
The studio container itself is CPU-only stdlib; the checkout lives at
`~/strix/gufo-image-studio` (a plain clone, nothing vendored), outputs persist
at `~/gufo-image-studio-outputs` mounted over the checkout's `outputs/` so a
re-clone keeps the gallery.

## Who may call the router

`:8080` sat on the wildcard address, so the LAN and the tailnet both shared an
unauthenticated router: model names, client IPs and token counts were one GET
away for anything on either network. caddy's front adds TLS, not permission.
`apiKeys` in `capacity-ttl.yaml` is the part that says no, since 2026-12-07 -
and the same day the bind moved to `127.0.0.1:8080` in `llama-swap.service`,
with `llama-swap-lan.service` forwarding the box's LAN address (`LAN_BIND` in
the env file) onto it: the non-loopback doors now are that forwarder and
caddy's 8443, and the key rule binds both unchanged.

Measured on the live box, because `-validate` cannot answer this:

- no credential: `/health` 200; `/v1/models` `/metrics` `/logs` `/api/*` `/ui/`
  and `/v1/*` all 401.
- with one, all of those return 200. Accepted forms: `Authorization: Bearer`,
  `x-api-key` (any case), HTTP Basic with any username.
- refused: `?api_key=` in the query string, and a *prefix* of a real key. Exact
  match only, so a truncated secret looks like an unknown client.

`/health` staying open is load-bearing: `run-llama-swap.sh`, `run-mem-sweep.sh`
and the alert probes all use it and carry no secret.

The value lives in `~/.config/llama-swap/api-key` (one line) and
`~/.config/llama-swap/env` (`LLAMA_SWAP_API_KEY=…`), never in this repo.
`llama-swap.service` supplies it with `EnvironmentFile=` and no `-` prefix, and
`run-llama-swap.sh` refuses to exec without it, so a missing secret is a failed
unit rather than a router quietly back open. Unset is
`environment variable 'LLAMA_SWAP_API_KEY' is not set`; empty is
`empty api key found in apiKeys` - the schema wants `minLength: 1`. Both are
config-load failures, which is why `-validate` needs the env file sourced.

`api-key` is mode **644**, not 600. prometheus runs as `nobody` (uid 65534 in the
image) and reads that file through a bind mount for its scrape, and 0600 is
refused - same mount, 0600 `Permission denied`, 0644 readable. It is not a local
leak: `~` and `~/.config` are both `0700`, so no other account here
can traverse to the file, and a container reaches it only because podman performs
the bind as its owning user. Do not tighten it without moving the scrape.

Clients that must present it, and where each keeps it:

- prometheus's `/metrics` scrape: `monitoring/prometheus/prometheus.yml`
  `authorization.credentials_file`, on a `:ro,z` mount of `api-key`.
- the activity exporter: `--api-key-file` on the same mount; it sends Bearer on
  `/api/metrics/activity` (its access lines arrive as `<private-IP>`, the box's
  own address through pasta, not loopback).
- open-webui: three names in `openwebui.env` - `OPENAI_API_KEY`,
  `AUDIO_STT_OPENAI_API_KEY`, `AUDIO_TTS_OPENAI_API_KEY` - one secret repeated,
  because systemd cannot rename a variable and the UI asks for all three.
  `openwebui/install.sh` writes them from `api-key`.
- this agent: pi's llama-chooser provider in `~/.pi/agent/llama-chooser-servers.json`,
  field `apiKey`. llama-chooser re-reads that file when mtime or size changes, so
  a rotation needs no pi restart - but a wrong value in it locks this session out
  at the next inference, so prove the string against `/v1/models` before
  restarting the router, not after.
- a browser gets a Basic prompt for `/ui/`, and that path is proven through the
  front: `/llama-swap/ui/` returns 200 to `curl -u x:<key>` over TLS. What has not
  been tried from a browser is llama-swap's refusal of **cross-site** Basic with 403,
  which is the rule a web app on another origin runs into and the reason such an app
  must send Bearer.

Rotation: keys are equivalent, with no per-key permissions or rate limits -
append a second, restart, move clients, drop the first, and update `api-key`
because the scrape reads that file.

Asking what is resident is `/running` (keyed), and that is the instrument for a
post-restart smoke test. `/v1/models` returns configured ids in config order and
its first entry need not be resident: a probe at `data[0]` asked for
"DeepSeek V4.1 Flash", loaded ds41, and this session's own next request evicted
it to reload flash-next - about 70 s of pool churn for what was meant to be a
header test.

## Engines and their flag sets

Run macros differ in ports and mount sets enough that a new entry must copy its
engine's macros rather than the nearest neighbour's.
llama-swap expands macros in file order, so the `gufo_*` fragments stay above the
run macros that use them. `${env.VAR}` is its own syntax for its process
environment, substituted before macro expansion; an unknown `${MACRO}` or an
unset `${env.VAR}` is a load error rather than an empty string, which is why the
account path is a `home` macro and not a bare `${HOME}`.

Traps around gufo:

- Read `gufo --version` before assuming an arch needs a module. Its `Built
  extensions` list is what is compiled into the binary, and an arch that came
  to this box as a module can move inside it: `inkling2 0.1.0` is built in as
  of 0.37.0 (extension API 0.3.47), so `gufo-inkling` runs on core with no
  module, and `gufo model list` offers `inkling-2-mini` from the built-in.
  `deepseek41flash 0.7.0` followed at 0.41.0 (API 0.3.76), in-tree at the same
  version the store carried from git, so `gufo-ds41` runs on the built-in too.
  The installed module of that name is then the thing to remove -
  `./run-gufo.sh ext remove <name>`, store only - not to rebuild: gufo skips it
  while it is stale, and `ext update` would build it back over the built-in.
  `--mmproj` moved the same way and is a core `serve llm` option now, which is
  why the entry keeps it with no module installed.
- After `podman pull`, run `./run-gufo.sh ext update` for whatever the store
  still holds - three modules today: `lfm3` (the five LFM3 entries), `krea2`
  (gufo-krea2-turbo) and `flux_klein` (gufo-flux3-klein), each the only runner
  for its entries since none of the three archs appears in the Built list.
  `deepseek41flash` left this rule at 0.41.0 (built-in, its store copy removed
  2026-12-08 rather than updated), and `gufo-ds41`'s `--stream-experts` is a
  built-in extension option now - `serve llm --help` carries it tagged
  `(deepseek41)`.
  A stale module takes down everything that needs it, not one entry, and says so
  only as a warning: both `not built for this gufo` lines sat in an otherwise
  healthy `ls-gufo-flash-next` for two days - image of 2026-11-29, store rebuilt
  2026-12-01 - while six of the 25 entries could not start. A module compiled
  for another gufo build shows `needs update` and is skipped, so `gufo-ds41`
  fails as an "Unknown option" load error. Nothing announces the skip to a
  client: `/ready` still answers 200
  and the server only logs `extension <name> is not built for this gufo`, so
  read that log after a pull rather than trusting the health check. 0.42.0 is
  the fourth pull to leave the store stale, after 0.36.0, 0.40.0 and 0.41.0:
  `lfm3` went stale against extension API 0.3.92, 21 container starts logged
  the warning across two days while the five LFM3 entries stayed served and
  unable to load, and `ext update` on the same git pin put them back with no
  edit to the config - the pin declares `api_version: ">= 0.3.65"`, no upper
  bound, so the declaration never objected while the compiled module did.
  0.44.0 (2026-12-20, extension API 0.3.122) was the fifth pull to leave the
  store stale, and the first recorded with all three modules at once -
  `lfm3` 0.8.0, `krea2` 0.1.1 and `flux_klein` 0.1.0, three skip lines in one
  container's start log. `ext update` rebuilt all three to `ready` with no
  edit to the config; the `lfm3` pin stayed at 0.8.0 with 0.8.1 offered, a git
  pin being rebuilt and never moved. Note
  what let it run unseen: `gufo_image` is the floating `:latest` where
  `hipfire_image` and `faf_image` pin a tag, so the engine version here moves
  with a pull and not with an edit, and nothing in this tree announces it.
  The update needs no window - store only, no GPU, no port, and a running
  server keeps the set it already loaded - but it moves a registry install to
  the release the registry reviews, so it is a version bump as well as a
  rebuild: that one went 0.3.0 -> 0.5.1 and 0.6.2 -> 0.7.0. Read the entry's
  measured claims before quoting them across a bump, since they belong to the
  version that was loaded when they were taken. `gufo --version` names the
  build and the extension API it speaks; read both before trusting a module
  list.
- **A flag named twice is fatal since 0.46.0.** The parser exits with `the
  argument '--context <N>' cannot be used multiple times` before `load_started`
  - a container that dies with nothing measured, a client that sees a failing
  load - where every earlier build took the last value (these entries' 0.44/0.45
  load lines reading `context_tokens=262144` are that rule's proof). So an entry
  that overrides a shared flag must not repeat it: the three 256k entries take
  `gufo_serve_tail_256k`, and `run-gufo.sh` drops its scripted pair when the CLI
  names that flag. To try an argv against a new build without loading, run it
  with `--model` at a nonexistent path - it fails on the model, and a bad option
  fails first. `serve <verb> --help` is the flag list; without `${gufo_ext}`
  mounted the modules' own flags (`--krea2-quant`, `--flux-quant`) are absent
  from it, and with a bogus `--model` a provider-scoped flag answers "provider
  ... does not support" rather than a parse error (§18).
- A module the image cannot build at all is worse than a stale one, and
  `ext list` says so in its own words ("no reviewed release supports linux and
  extension API x.y.z") rather than as `needs update`. Read the whole list after
  an upgrade, not just the rows belonging to installed modules.
- `serve asr` and `serve decision` advertise a `--npu` flag (XDNA, naming
  `lfm3-audio-asr` and `d1`) that no entry here uses and nobody has measured. It
  points at the same `/dev/accel/accel0` that `npu: 1` holds for one hipfire
  container, so pricing it means deciding who yields.
- Loom is not an engine on this box, and since 0.37.0 it is not a way to serve
  Inkling either. The `loom` module was tried and is gone: it builds against the
  image's `libloom_text_embed.so` and seats over the built-in, then dies at
  `load_started` with `fatal_signal signal=11` some 230 ms into the container,
  pool free and `seccomp=unconfined` both on and off. It is not in the reviewed
  registry (so `ext update` would rebuild it but never move it), it is removed
  from the live store, and `TODO.md` §6 keeps the numbers in case it is ever
  revisited. Nothing installed here needs Loom's kernels.
  What was left behind by that is the loom *package*: a directory whose
  `llm_config.json` names an arch and a GGUF (`inkling-2-mini-loom`: arch
  `inkling2`, `Inkling-2-Mini-UD-Q4_K_XL.gguf`, vocab 200058). On gufo 0.36.0
  `--env GUFO_MODELS_DIR=/models` (which `${gufo_pod}` mounts but does not set)
  plus `--model inkling-2-mini-loom` resolved that directory and served it
  through core, which was the way back when the inkling2 module went stale after
  a pull. That recipe is closed and moot: on 0.37.0 `gufo model list` reports
  `inkling-2-mini-loom  loom  installed, no loaded extension offers it` - the
  built-in `loom 0.3.6` offers its models by repository
  (`gufo model install loom-fun/<NAME>`), not by that pinned id - and with the
  arch built in there is no stale-module day to have a way back for. Point
  `--model` at the GGUF path and `--mmproj` beside it; that is the whole entry.

hipfire runs upstream's own image: `ghcr.io/warpfront/hipfire`, `full` variant
(ROCm 10.1.0-3, kernel packs for gfx1100/gfx1151/gfx1201 baked in), release tag
pinned in `hipfire_image`. A tag does not re-pull itself, so a bump is edit +
`podman pull` + restart. It serves as uid 1000 with `HOME=/home/hipfire`, so the
model store mounts at `/home/hipfire/.hipfire/models` and that bind needs `,z`:
the store is shared, and a `:Z` (private) run labels it with one container's
SELinux MCS categories - every later container then reads `failed to list model
directory: Permission denied (os error 13)` before a model is even chosen.

"Baked in" means the kernels ship, not that a route is chosen: 0.4.7 loads
`qwen3.5-4b` here as `no closed route plan (UnsupportedRoute("model arch 5 on
gfx1151 has no closed route"))` on a predicted fallback plan, with 42 `unplanned
kernel ... bound lazily` warnings after ready. Every tag here took a predicted
plan, for four different reasons; the load lines say which, so read them before
quoting that tag's speed.

`HIPFIRE_QWEN4_NPU_TRUNK=auto` is likewise not a promise of NPU work. It packed
2.0 GiB of panels for flash-next off a built-in calibration taken on kernel
`7.3.0-rc7-perfopt+` and build `hipfire-0.4.2:npu-trunk-bf16-rowmajor-v1` (this
host: `7.3.5-1-default`), then planned `rows=20 families=none plan=[gpu 0..20]
predicted=+0.0%`. It claims `/dev/accel/accel0` whatever it decides, so `npu: 1`
holds either way.

fastasfuck (`faf_pod` / `faf_run`, `ghcr.io/cheblan/fastasfuck`, tag in
`faf_image`) serves the `.faf` format and needs no module, no install and no
`ext update`: what it needs is a model directory holding `weights.faf`,
`ngram.table`, `tokenizer.json` and `generation_config.json`, because the image
ships no weights and its own `/opt/fastasfuck/fastasfuck-server.conf` - identical
to the repo's `deploy/fastasfuck-server.conf` - names them flat at `/models/`,
which is why `faf_run` restates that config and overrides eight settings. Two of
its properties matter beyond its own entry:

- `--print-config` is a free pre-flight. `run()` applies the file and the flags
  and prints every effective setting with its source (`# flag`, `# file:52`,
  `# default`) before any preflight check, any device, any byte of weights, and
  the parser is strict in the same pass: an unknown `--option`, the same flag
  twice, a relative path, a second `--config` are each fatal. Use it before
  spending a measurement window, and after any tag bump.
- Its prompt-cache RAM tier has no cap of its own. It is held only by
  `prompt-cache-ram-margin-gib` and a writer-side watch that reads
  `/proc/meminfo` once a second and frees RAM entries down to margin + 1 GiB when
  anything else on the box grows (`serve/prompt_cache.hpp`, `Options::ram_watch_*`).
  It is the only memory on this machine that yields instead of being taken, which
  is what `TODO.md` §12 has to demonstrate before `faf-flash-next`'s claim can
  come down from the composed 115000 to the ~92000 resident before anything is
  cached.
- It has no `/ready`. The route strings in the shipped binary
  (`/opt/fastasfuck/bin/fastasfuck_server`, `grep -a -o -E '/(health|ready|v1)'`)
  are `/health`, `/v1/models`, `/v1/chat/completions`, `/v1/completions` and
  `/v1/responses`, so the entry sets `checkEndpoint: /health` where every other
  entry here leans on `/ready`. Wrong here and llama-swap waits out
  `healthCheckTimeout` on a model that loaded - read this line before
  `TODO.md` §12's first window, not after.

## Testing a model

Request it through llama-swap so the swap is exercised too, and take throughput
from gufo's `usage` fields (`completion_tokens_per_second`, `prefill_ms`), not
from curl's wall time: the first request includes the container start and load
(10-20 s for the big ones).

Ask the engine before paying for a swap. hipfire answers without touching the
pool: `hipfire list` (does the store read, which tag is each file) and
`hipfire fit <tag>` (installed, size, whether it fits, which route) take well
under a minute and load nothing - with 8.7 GiB free, `fit` on flash-next said
"installed, 116.7 GiB" and "DOES NOT FIT", which was the whole answer.
fastasfuck's equivalent is `./run-fastasfuck.sh --print-config`: the whole
effective config, with the source of every value, and no device or weight
touched.

Give thinking models headroom — `max_tokens` near 1000 or more, and past that
for a 1.7B, which thinks longer than a bigger model to get the same answer.
Asked for 220, Inkling spent 218 of them on reasoning and returned empty
`content`.

Hipfire's Qwen tags are that trap with a documented fix: `max_tokens` covers the
`<think>` span, so 64 and 400 both came back `content: ""`,
`finish_reason: "length"`, budget gone on `reasoning_content`.
`"chat_template_kwargs": {"enable_thinking": false}` answers properly and
llama-swap forwards it unchanged; `reasoning_effort: "low"` does not - upstream
makes it prompt strength, never a think-token budget - and neither did the
`"thinking": "off"` form. hipfire's `usage` has no per-second fields and its
stream carries no `usage` at all, so throughput there is wall-clock divided by
`completion_tokens`, unlike gufo.

The same trap on the gufo side, where headroom is not the answer: `lfm3-1.7b` on
the 0.7.0 module returned `content: ""` at `max_tokens` 48 and again at 900 -
3829 characters of `reasoning_content` at the second, `finish_reason: "length"`
both times. `"reasoning_effort": "none"`, `"thinking": {"type": "disabled"}`
and `"chat_template_kwargs": {"enable_thinking": false}` each answered in 2
tokens with `finish_reason: stop`, and llama-swap forwards all three unchanged.
Effort levels are not budgets: `low` and `minimal` ran out exactly as the default
did. gufo wants `thinking` as an object carrying `type` - `"off"` and
`{"enabled": false}` are both 400s.

The box now defaults the other way: `gufo_lfm3_run` carries `--think off`, one of
the Reasoning Defaults block of `serve llm` (`asr`, `tts` and `decision` have no
such block, so the audio and omni entries keep whatever the model preset says).
A bare request then answers instead of truncating. It is a default, not a lock -
`"thinking": {"type": "enabled"}` and `"reasoning_effort": "high"` each reason
again - so advise a client that opts back in headroom, not a cap: the machines
and widgets question came back empty at 900 and then answered correctly after
1345 reasoning tokens at 2000. `--reasoning-budget` therefore stays unset - a
number small enough to be worth having would cut short a thought that was still
converging, trading an empty reply for a wrong one. A client cannot cap its own
span either: `thinking.budget`, `.budget_tokens` and `.max_tokens` are each
accepted and silently ignored, which is worse than the 400 that the enum
fields get elsewhere.

fastasfuck is the opposite posture on the same switches - read from its source
(`serve/openai.cpp` at the 1.4.1 tag), not yet asked of it here. Four spellings
of a thinking budget are read (`max_thinking_tokens`, `reasoning.max_tokens`,
`thinking.budget_tokens`, `chat_template_kwargs.thinking_budget`) and two that
disagree are a 400 naming both, not a silent pass. Top-level `thinking_budget` is
not one of them, and nothing rejects an unknown key at the top level, so it is
silently ignored - the one spelling on this engine that behaves the way the LFM3
module does. On/off answers to `chat_template_kwargs.enable_thinking`, top-level
`enable_thinking`, `thinking.type` (only `enabled` / `disabled`) and
`reasoning_effort: "none"` - `chat_template_kwargs.reasoning_effort` goes through
the same effort parser - and again two that disagree are refused. An
unrecognised `chat_template_kwargs` key is a 400 listing the three it supports. And its chat template is not a file: the
checkpoint's `chat_template.jinja` is reproduced in C++ (`serve/chat_template.hpp`,
"byte-identical to transformers' `apply_chat_template`"), so the `.jinja` sitting
in the model directory is not read at runtime.

Capability fields lie. The inkling2 README says `/v1/models` advertises
`input_modalities: [text, image]` once a projector is loaded; on gufo 0.35.0 no
entry carries that key, and llama-swap strips what it does not know anyway. Prove
a modality by asking for it - a real image request that answers correctly - not
by a field.

Names have three meanings: the `gufo model install` id (`inkling-2-mini-loom`),
`useModelName` sent upstream (`Inkling-2-Mini`), and `aliases` clients may send.
Request the alias, not the install id.

## Paths

A `-v` argument resolves in podman's mount namespace: `/var/lib/models/llama`.
From this shell the same files appear as `/run/host/var/lib/models/llama`, and
passing that to `-v` fails with `statfs ... no such file or directory`.
`run-llama-swap.sh` makes the host path exist inside a distrobox once, so the
config says `/var/lib/models` and works in both places.
