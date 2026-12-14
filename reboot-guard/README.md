# reboot-guard

Holds MicroOS's post-update reboot until the box's herdr sessions are quiet,
so a nightly `transactional-update` run cannot kill a terminal mid-turn.

## What happened, measured

The host is openSUSE MicroOS (20261210, kernel 7.3.8-1-default). On
2026-12-14 `transactional-update.timer` fired at 01:16:21 and the machine
went down on kernel 7.3.7 and came back on 7.3.8 at 01:18 — `wtmp` records
both halves. Every herdr terminal on the box died with it. This was not
rebootmgr: `rebootmgr.service` is installed but **disabled and inactive**
here, and its configuration (`rebootmgr.conf(5)`) only knows time windows,
not sessions. The reboot came from the update itself:

    transactional-update.timer  (daily, RandomizedDelaySec=2h, enabled)
      → transactional-update.service  (root, `ConditionACPower=true`)
      → /usr/sbin/transactional-update cleanup dup reboot
      → ends with `tukit reboot auto`   (REBOOT_AFTERWARDS=1)

`transactional-update.conf(5)` on `auto`: *"Uses rebootmgr if available and
active; falls back to systemd otherwise."* rebootmgr inactive → plain
`systemctl reboot`, two minutes after the timer fired. kured is not
installed, so there is no other reboot daemon on the box.

## What the guard changes

One config knob plus one timer.

1. **`REBOOT_METHOD=none`** in `/etc/transactional-update.conf` (created by
   `install.sh`; `/etc` persists across updates on MicroOS). The man page
   for `none`: *"Ignores any reboot request, the user has to reboot the
   machine manually or by other means."* Updates keep landing on snapshots
   exactly as before; the script still writes the needed level into
   `/run/reboot-needed` (`reboot` / `kexec` / `soft-reboot`) — that file is
   the pending-reboot signal.
2. **`herdr-reboot-guard.timer`** (every 5 min, root system unit) runs
   `herdr-reboot-guard.sh check`, the "other means": it reboots only when
   every gate below passes.

### Decision rules (every tick)

| # | Gate | Source | Defers when |
|---|------|--------|-------------|
| 0 | nothing pending | `/run/reboot-needed` absent/empty/`none` | no reboot happens at all; the service is `ConditionPathExists`-gated so quiet ticks stay out of the journal |
| 1 | updater idle | `systemctl is-active transactional-update.service` | an update run is in progress |
| 2 | herdr quiet | `hc ls --json`, run as the herdr-core server's user (the socket's owner), as root | any terminal reports `status: "working"` (agents report their turn state; see `hc get <t>`) |
| 3 | grace | `idle_since` timestamp in `/run/herdr-reboot-guard/` | the quiet state is younger than `MIN_IDLE_SECONDS` (default 600 s), so a gap between two agent turns is not caught |
| 4 | llama-swap quiet | `strix-ls-exporter` at `127.0.0.1:9103/metrics`: newest `llamaswap_client_last_request_timestamp_seconds` | a request completed within `LLM_QUIET_SECONDS` (default 300 s); an unreachable or stale exporter (> `EXPORTER_STALE_SECONDS`, default 180 s, matching the monitoring stack's `last_poll` alert rule) counts as busy, not as "no traffic" |
| 5 | safety valve | `first_deferred` timestamp | after `MAX_DEFER_SECONDS` (default 86400 s = 24 h) of **continuous** deferral it reboots anyway, so a box that is never quiet still activates its updates |

Escape hatches: `herdr-reboot-guard.sh --force` reboots immediately if a
reboot is pending, gates or no gates; `sudo touch /run/herdr-reboot-guard/force`
does the same on the next tick. A force file never outlives the boot that
created it — the state directory is on tmpfs (see Layout).

## Layout

| What | Where | Why |
|------|-------|-----|
| script | `/usr/local/sbin/herdr-reboot-guard.sh` | `/` is a read-only btrfs snapshot on MicroOS, but `/usr/local` is its own **read-write** subvolume (`subvol=/@/usr/local`, measured from the host's `/proc/1/mounts`), so an admin script there persists across updates. Root-owned, and a copy rather than a symlink into this tree: a root service must not execute a user-writable file. |
| units | `/etc/systemd/system/herdr-reboot-guard.{service,timer}` | config data; `/etc` is the admin area and an rw subvolume |
| config knob | `/etc/transactional-update.conf` (`REBOOT_METHOD=none`) | config data |
| state | `/run/herdr-reboot-guard/` | runtime state, tmpfs — the same lifetime as the pending signal it qualifies (`/run/reboot-needed`): a reboot ends the deferral episode by construction, so no stale `force` file and no carried-over 24 h budget |

`/etc` holds config only; runtime state lives in `/run`; the executable lives
in `/usr/local/sbin`.

The reboot is always a full `systemctl reboot`, whatever the pending level
says. The level describes what the *update* needs; a full reboot activates
everything. Soft-reboot was deliberately not used: systemd 262 on this box
has no native `soft-reboot` verb, and the soft-reboot units in
`/etc/systemd/system/soft-reboot.target.requires/` sit in a directory
systemd does not load units from (with a dangling
`prepare-nextroot-for-softreboot.service` symlink beside them) — that wiring
is half-present and not worth betting a reboot on.

## Install

From this tree, on the host (the units are root system units, so this is the
one step that needs your password):

    cd ~/strix/launchers/reboot-guard
    sudo ./install.sh

It copies the script to `/usr/local/sbin/herdr-reboot-guard.sh` (the rw
`/usr/local` subvolume; a copy, not a symlink into this tree — re-run `sudo
./install.sh` after editing here), installs the two units, removes the
pre-layout-change `/etc/herdr-reboot-guard/` copy if present, sets
`REBOOT_METHOD=none` (it refuses to override a different method already set
in the conf), and enables the timer. State needs no install step: it is
runtime-only under `/run/herdr-reboot-guard/`, created on the guard's first
run.

Verify:

    systemctl list-timers herdr-reboot-guard.timer
    sudo /usr/local/sbin/herdr-reboot-guard.sh --status

## Testing

As your normal user, without root and without waiting for an update — the
script degrades to a direct `hc` call when you are the server's user, and
takes fake-input hooks:

    cd ~/strix/launchers/reboot-guard
    GUARD_STATE_DIR=/tmp/rg ./herdr-reboot-guard.sh --status          # real hc, real exporter
    echo '{"terminals":[]}' > /tmp/rg-idle.json
    echo 'reboot' > /tmp/rg-pending
    GUARD_STATE_DIR=/tmp/rg GUARD_REBOOT_NEEDED_FILE=/tmp/rg-pending \
      GUARD_FAKE_HC_JSON=/tmp/rg-idle.json GUARD_FAKE_LLM=quiet \
      ./herdr-reboot-guard.sh --dry-run        # → grace started, would reboot after 600 s
    # back the grace timestamp up (the file holds an epoch, not an mtime) and
    # rerun → "[dry-run] would run: systemctl reboot"
    echo $(( $(date +%s) - 700 )) > /tmp/rg/idle_since

The busy path needs no fabrication: an agent session reports
`status: "working"` in `hc ls` for the whole of its turn, so a real
`--dry-run` with a fake pending file defers with
`herdr: 1 of N terminal(s) working`.

After install, the first real `transactional-update` run should show in
`journalctl -u transactional-update.service` that it finished without a
reboot, `/run/reboot-needed` should appear, and
`journalctl -u herdr-reboot-guard.service` should fill with deferral lines
until a quiet window, then one reboot.

## Uninstall

    sudo ./uninstall.sh

Stops and disables the timer, removes the units, the script from
`/usr/local/sbin/` (and the pre-layout-change `/etc/herdr-reboot-guard/`
copy), and the guard's runtime state in `/run/herdr-reboot-guard/`
(including any force file left behind), and reverts the
`REBOOT_METHOD=none` that `install.sh` added —
backing `/etc/transactional-update.conf` up to `*.pre-uninstall.bak` first,
and deleting the conf itself if nothing else is in it. `transactional-update`
then goes back to its packaged behavior (`REBOOT_METHOD` unset = `auto`: it
reboots on its own after updates). If the conf sets `REBOOT_METHOD=none`
*without* install.sh's marker — you set it yourself — the conf is left alone
and the script says so, because with the guard gone that line means updates
apply but never reboot. `sudo ./install.sh --uninstall` still works and just
runs this script.

## Knobs

Edit the env in the unit's `Environment=` or the script's defaults:

| Knob | Default | Meaning |
|------|---------|---------|
| `MIN_IDLE_SECONDS` | 600 | grace: all gates quiet this long before rebooting |
| `MAX_DEFER_SECONDS` | 86400 | forced reboot after this much continuous deferral |
| `LLM_QUIET_SECONDS` | 300 | exporter quiet window for the LLM gate |
| `EXPORTER_STALE_SECONDS` | 180 | exporter last-poll staleness = gate unreachable |
| `HC_USER` / `HC_XDG_RUNTIME_DIR` | socket owner / `/run/user/1000` | who runs herdr-core — by default its socket's owner, discovered at runtime — and where its socket lives |
| `LLAMA_SWAP_METRICS_URL` | `http://127.0.0.1:9103/metrics` | the activity exporter |
| `GUARD_STATE_DIR` | `/run/herdr-reboot-guard` | where the deferral state lives; the test examples below redirect it to /tmp |

## Limitations, stated plainly

- **The LLM gate sees finished requests.** The exporter counts activity rows
  llama-swap writes when a request *completes*; there is no in-flight gauge
  anywhere (`llama-swap /metrics` carries only system/GPU families). Agent
  generations are covered directly by the hc-working gate (the agent *is* a
  terminal, and it reports `working` for the whole turn); a long non-agent
  generation — say an open-webui user on the tailnet — that started more
  than `LLM_QUIET_SECONDS` before its previous completion can still be
  caught. The window is a trade-off, not a guarantee.
- **A herdr server that is not running counts as idle.** True by
  construction — terminals live inside the `herdr-core` process — but it
  means a box whose herdr was never started reboots on the first quiet
  tick.
- **`rebootmgr` and this guard are alternatives, not layers.** If you later
  enable `rebootmgr.service` *and* switch `REBOOT_METHOD` back to `auto` or
  `rebootmgr`, reboots bypass the guard entirely (rebootmgrd knows nothing
  about herdr). Pick one path.
- **The guard is a root system unit reading a user's sockets and a user's
  repo's metrics.** It shells out to `hc` as the herdr-core server's user
  and scrapes the exporter; if either moves, the gates degrade to "defer"
  (fail-safe) and
  the 24 h valve bounds the wait.
