#!/usr/bin/env bash
#
# herdr-reboot-guard.sh — the "other means" that transactional-update.conf(5)
# leaves for REBOOT_METHOD=none: reboot only when the box's herdr sessions
# are quiet.
#
# Why this exists
# ---------------
# The host is openSUSE MicroOS. transactional-update.timer applies updates
# daily; the shipped transactional-update.service runs
# `transactional-update cleanup dup reboot`, and the trailing `reboot` makes
# the script end with `tukit reboot auto`. Measured on 2026-12-14: `auto`
# means "rebootmgr if available and active, systemd otherwise"
# (transactional-update.conf(5)); rebootmgr.service is disabled on this box,
# so it fell back to a plain `systemctl reboot` — the machine went down on
# kernel 7.3.7 at 01:18 and came back on 7.3.8 two minutes after the timer
# fired at 01:16, killing every herdr terminal mid-turn.
#
# install.sh sets REBOOT_METHOD=none in /etc/transactional-update.conf, so
# updates keep landing on snapshots but nothing reboots on their own. This
# script, driven by herdr-reboot-guard.timer, is then the gated reboot:
#
#   1. a reboot is actually pending — /run/reboot-needed holds
#      reboot|kexec|soft-reboot (transactional-update writes it whenever a
#      new snapshot needs activation; "none"/empty/absent = nothing pending)
#   2. no transactional-update run is in progress
#   3. no herdr terminal reports status "working" — `hc ls --json` through
#      the server's own user — and that quiet state has held for
#      MIN_IDLE_SECONDS, so a gap between two agent turns is not caught
#   4. the llama-swap activity exporter (strix-ls-exporter, :9103) saw no
#      request within LLM_QUIET_SECONDS; an unreachable or stale exporter
#      counts as busy, like the exporter's own last_poll > 180 rule
#
# After MAX_DEFER_SECONDS of continuous deferral it reboots anyway, so a
# box that is never quiet still activates its updates. The reboot itself is
# always a full `systemctl reboot`, whatever the pending level says: the
# level only describes what the update needs, and soft-reboot wiring on this
# box is half-present (see README).
#
# State lives in /run/herdr-reboot-guard (tmpfs), deliberately: the pending
# signal it qualifies (/run/reboot-needed) is tmpfs too, so a reboot ends the
# deferral episode by construction — no stale force file, no 24 h budget
# carried across boots.
#
# Usage: herdr-reboot-guard.sh [check|--dry-run|--status|--force]
#   check     default; what the timer runs
#   --dry-run check, but print the reboot instead of running it
#   --status  print the current gates without changing any state
#   --force   reboot now if a reboot is pending, gates or no gates
#
# Test hooks (see README "Testing"): GUARD_FAKE_HC_JSON=<file>,
# GUARD_FAKE_LLM=quiet|busy|unreachable, GUARD_REBOOT_NEEDED_FILE=<file>,
# GUARD_STATE_DIR=<dir>.
set -euo pipefail

# ---- knobs (env-overridable) ------------------------------------------------
STATE_DIR=${GUARD_STATE_DIR:-/run/herdr-reboot-guard}
REBOOT_NEEDED_FILE=${GUARD_REBOOT_NEEDED_FILE:-/run/reboot-needed}
MIN_IDLE_SECONDS=${MIN_IDLE_SECONDS:-600}          # grace: all gates quiet this long
MAX_DEFER_SECONDS=${MAX_DEFER_SECONDS:-86400}      # forced reboot after this much deferral
LLM_QUIET_SECONDS=${LLM_QUIET_SECONDS:-300}        # exporter quiet window
EXPORTER_STALE_SECONDS=${EXPORTER_STALE_SECONDS:-180}  # matches the last_poll alert rule
METRICS_URL=${LLAMA_SWAP_METRICS_URL:-http://127.0.0.1:9103/metrics}
HC_USER=${HC_USER:-}                           # default: the herdr-core socket's owner
HC_XDG_RUNTIME_DIR=${HC_XDG_RUNTIME_DIR:-/run/user/1000}
HC_BIN=${HC_BIN:-/usr/bin/hc}
TU_UNIT=${TU_UNIT:-transactional-update.service}

DRY_RUN=0
MODE=check
for arg in "$@"; do
    case "$arg" in
        check)      MODE=check ;;
        --dry-run)  DRY_RUN=1 ;;
        --status)   MODE=status ;;
        --force)    MODE=force ;;
        -h|--help)  sed -n '3,53p' "$0"; exit 0 ;;
        *)          echo "herdr-reboot-guard: unknown argument: $arg" >&2; exit 2 ;;
    esac
done

log() { printf '%s\n' "$*"; }
now() { date +%s; }

# ---- pending state ----------------------------------------------------------
# transactional-update writes the needed level into NEEDS_RESTARTING_FILE
# (/run/reboot-needed) whenever the running system is behind the default
# snapshot. /run is tmpfs, so a reboot clears it along with everything else.
pending_level() {
    local lv
    [ -r "$REBOOT_NEEDED_FILE" ] || return 0
    lv=$(tr -d '[:space:]' < "$REBOOT_NEEDED_FILE" 2>/dev/null || true)
    case "$lv" in
        reboot|kexec|soft-reboot) printf '%s' "$lv" ;;
        # "none", empty, or anything unexpected: nothing pending
    esac
}

# ---- gate 3: herdr terminals -------------------------------------------------
HC_STATE=unknown HC_TOTAL=-1 HC_WORKING=-1 HC_WORKING_LIST= HC_DETAIL=
hc_snapshot() {
    local socket="$HC_XDG_RUNTIME_DIR/herdr-core/default.sock" json rc=0 user home

    if [ -n "${GUARD_FAKE_HC_JSON:-}" ]; then          # test hook
        json=$(cat "$GUARD_FAKE_HC_JSON")
        HC_STATE=ok-fake
    elif [ ! -S "$socket" ]; then
        # No server means no live terminals: terminals live inside the
        # herdr-core process, so a reboot cannot interrupt one.
        HC_STATE=server_down; HC_DETAIL="no herdr-core server socket"
        return
    else
        # The server's user is the socket's owner, discovered at runtime:
        # this tree is meant to be cloned by strangers, so no account
        # name is baked in here.
        user=${HC_USER:-$(stat -c %U "$socket" 2>/dev/null || true)}
        if [ -z "$user" ] || [ "$user" = "-" ]; then
            HC_STATE=failed; HC_DETAIL="cannot determine the herdr-core server user"
            return
        fi
        if [ "$(id -u)" -eq 0 ]; then
            home=$(getent passwd "$user" | cut -d: -f6)
            json=$(timeout 10 runuser -u "$user" -- \
                env HOME="${home:-/home/$user}" XDG_RUNTIME_DIR="$HC_XDG_RUNTIME_DIR" \
                PATH=/usr/local/bin:/usr/bin:/bin "$HC_BIN" ls --json 2>/dev/null) || rc=$?
        elif [ "$user" = "$(id -un)" ]; then
            json=$(timeout 10 env XDG_RUNTIME_DIR="$HC_XDG_RUNTIME_DIR" \
                "$HC_BIN" ls --json 2>/dev/null) || rc=$?
        else
            HC_STATE=need_root; HC_DETAIL="cannot query hc as $user without root"
            return
        fi
    fi

    if [ "$rc" -ne 0 ] || [ -z "$json" ]; then
        HC_STATE=failed; HC_DETAIL="hc ls --json exited $rc"
        return
    fi
    if ! command -v jq >/dev/null 2>&1; then
        HC_STATE=failed; HC_DETAIL="jq not found"
        return
    fi
    HC_TOTAL=$(printf '%s' "$json" | jq '[.terminals[]?] | length') || { HC_STATE=failed; return; }
    HC_WORKING=$(printf '%s' "$json" | jq \
        '[.terminals[]? | select((.status | if type == "object" then (.state // "") else (. // "") end) == "working")] | length') || { HC_STATE=failed; return; }
    HC_WORKING_LIST=$(printf '%s' "$json" | jq -r \
        '[.terminals[]? | select((.status | if type == "object" then (.state // "") else (. // "") end) == "working") | .address] | join(",")') || true
    HC_STATE=ok
}

# ---- gate 4: llama-swap activity --------------------------------------------
# The exporter counts finished requests only, so this sees "last request
# completed Ns ago", not a live in-flight gauge — good enough next to the
# hc-working gate, which covers agent-driven generations directly.
LLM_STATE=unknown LLM_DETAIL=
llm_gate() {
    if [ -n "${GUARD_FAKE_LLM:-}" ]; then              # test hook
        LLM_STATE=$GUARD_FAKE_LLM; LLM_DETAIL="fake"
        return
    fi
    local metrics poll newest age
    metrics=$(timeout 5 curl -fsS "$METRICS_URL" 2>/dev/null) || {
        LLM_STATE=unreachable; LLM_DETAIL="curl $METRICS_URL failed"
        return
    }
    poll=$(printf '%s\n' "$metrics" | awk '$1 == "llamaswap_exporter_last_poll_timestamp_seconds" { printf "%d", $2; exit }')
    if [ -z "$poll" ]; then
        LLM_STATE=unreachable; LLM_DETAIL="no llamaswap_exporter_last_poll_timestamp_seconds series"
        return
    fi
    age=$(( $(now) - poll ))
    if [ "$age" -gt "$EXPORTER_STALE_SECONDS" ]; then
        LLM_STATE=unreachable; LLM_DETAIL="exporter last polled ${age}s ago (> ${EXPORTER_STALE_SECONDS}s, treating blind as busy)"
        return
    fi
    newest=$(printf '%s\n' "$metrics" | awk '$1 ~ /^llamaswap_client_last_request_timestamp_seconds/ { v = $2 + 0; if (v > m) m = v } END { printf "%d", m + 0 }')
    if [ "$newest" -eq 0 ]; then
        LLM_STATE=quiet; LLM_DETAIL="no client requests seen yet"
        return
    fi
    age=$(( $(now) - newest ))
    if [ "$age" -lt "$LLM_QUIET_SECONDS" ]; then
        LLM_STATE=busy; LLM_DETAIL="last request completed ${age}s ago (< ${LLM_QUIET_SECONDS}s quiet window)"
    else
        LLM_STATE=quiet; LLM_DETAIL="last request completed ${age}s ago"
    fi
}

# ---- state helpers -----------------------------------------------------------
mkdir_state() { [ -d "$STATE_DIR" ] || mkdir -p "$STATE_DIR"; }

read_age() {  # read_age <file> -> seconds since the epoch stored in file, or -1
    local f=$1 t
    [ -f "$f" ] || { printf -- '-1'; return; }
    t=$(cat "$f" 2>/dev/null) || { printf -- '-1'; return; }
    [[ "$t" =~ ^[0-9]+$ ]] || { printf -- '-1'; return; }
    printf '%s' "$(( $(now) - t ))"
}

write_status() {  # write_status <pending> <decision> <notes...>
    local pending=$1 decision=$2; shift 2
    [ -d "$STATE_DIR" ] || return 0
    {
        printf 'ts=%s\n' "$(now)"
        printf 'pending=%s\n' "${pending:-none}"
        printf 'decision=%s\n' "$decision"
        printf 'herdr_state=%s herdr_terminals=%s herdr_working=%s\n' "$HC_STATE" "$HC_TOTAL" "$HC_WORKING"
        printf 'llm_state=%s\n' "$LLM_STATE"
        printf '%s\n' "$*"
    } > "$STATE_DIR/status"
}

reboot_now() {  # reboot_now <level>
    local level=$1
    if [ "$DRY_RUN" -eq 1 ]; then
        log "[dry-run] would run: systemctl reboot   (pending level: $level)"
        write_status "$level" "dry-run-reboot"
        return 0
    fi
    log "REBOOTING now: pending level=$level; herdr quiet for ${idle_for:-?}s; deferral reset"
    sync
    systemctl reboot
    # unreachable on success
}

# ---- commands ----------------------------------------------------------------
cmd_status() {
    local level; level=$(pending_level)
    hc_snapshot
    llm_gate
    printf 'pending:           %s   (%s)\n' "${level:-none}" "$REBOOT_NEEDED_FILE"
    printf 'update running:    %s\n' "$(systemctl is-active "$TU_UNIT" 2>&1 || true)"
    printf 'herdr:             state=%s terminals=%s working=%s %s %s\n' \
        "$HC_STATE" "$HC_TOTAL" "$HC_WORKING" "${HC_WORKING_LIST:+[$HC_WORKING_LIST]}" "${HC_DETAIL:-}"
    printf 'llm gate:          %s   (%s)\n' "$LLM_STATE" "$LLM_DETAIL"
    printf 'grace elapsed:     %ss of %ss\n' "$(read_age "$STATE_DIR/idle_since")" "$MIN_IDLE_SECONDS"
    printf 'deferring for:     %ss of %ss\n' "$(read_age "$STATE_DIR/first_deferred")" "$MAX_DEFER_SECONDS"
    printf 'force file:        %s\n' "$([ -f "$STATE_DIR/force" ] && echo present || echo absent)"
    printf 'knobs:             MIN_IDLE=%ss MAX_DEFER=%ss LLM_QUIET=%ss METRICS=%s HC_USER=%s\n' \
        "$MIN_IDLE_SECONDS" "$MAX_DEFER_SECONDS" "$LLM_QUIET_SECONDS" "$METRICS_URL" "$HC_USER"
}

cmd_force() {
    local level; level=$(pending_level)
    if [ -z "$level" ]; then
        log "--force: nothing pending in $REBOOT_NEEDED_FILE — refusing to reboot"
        exit 1
    fi
    log "--force: rebooting now regardless of the gates (pending level: $level)"
    idle_for=0
    reboot_now "$level"
}

cmd_check() {
    mkdir_state
    local level reasons=()
    level=$(pending_level)

    if [ -z "$level" ]; then
        rm -f "$STATE_DIR/idle_since" "$STATE_DIR/first_deferred"
        log "nothing pending ($REBOOT_NEEDED_FILE absent, empty, or none)"
        write_status "" "none"
        return 0
    fi

    if [ -f "$STATE_DIR/force" ]; then
        rm -f "$STATE_DIR/force"
        log "force file was present — rebooting now (pending level: $level)"
        idle_for=0
        reboot_now "$level"
        return 0
    fi

    if systemctl is-active -q "$TU_UNIT" 2>/dev/null; then
        reasons+=("$TU_UNIT is running — not rebooting mid-update")
    fi

    hc_snapshot
    case "$HC_STATE" in
        ok)
            [ "$HC_WORKING" -gt 0 ] && \
                reasons+=("herdr: $HC_WORKING of $HC_TOTAL terminal(s) working [${HC_WORKING_LIST:-?}]")
            ;;
        server_down)
            log "herdr: $HC_DETAIL — no live sessions to protect"
            ;;
        *)
            reasons+=("herdr check ${HC_STATE}: ${HC_DETAIL:-unknown}")
            ;;
    esac

    llm_gate
    case "$LLM_STATE" in
        busy)        reasons+=("llama-swap: $LLM_DETAIL") ;;
        unreachable) reasons+=("llama-swap: gate unreachable — $LLM_DETAIL") ;;
    esac

    if [ "${#reasons[@]}" -gt 0 ]; then
        rm -f "$STATE_DIR/idle_since"
        if [ ! -f "$STATE_DIR/first_deferred" ]; then
            date +%s > "$STATE_DIR/first_deferred"
        fi
        local deferred_for; deferred_for=$(read_age "$STATE_DIR/first_deferred")
        [ "$deferred_for" -lt 0 ] && deferred_for=0
        local r
        for r in "${reasons[@]}"; do log "defer: $r"; done
        if [ "$deferred_for" -ge "$MAX_DEFER_SECONDS" ]; then
            log "FORCING reboot after ${deferred_for}s of continuous deferral (MAX_DEFER_SECONDS=$MAX_DEFER_SECONDS); pending level=$level"
            idle_for="$deferred_for"
            reboot_now "$level"
            return 0
        fi
        log "deferred ${deferred_for}s of ${MAX_DEFER_SECONDS}s forced-reboot budget; timer rechecks in 5 min"
        write_status "$level" "deferred" "$(printf 'reasons=%s' "${reasons[*]}")"
        return 0
    fi

    # All gates quiet: hold for the grace period so a gap between two agent
    # turns does not become a reboot.
    if [ ! -f "$STATE_DIR/idle_since" ]; then
        date +%s > "$STATE_DIR/idle_since"
        log "all gates quiet (herdr: $HC_TOTAL terminals, none working; llama-swap: $LLM_DETAIL); grace ${MIN_IDLE_SECONDS}s before reboot"
        write_status "$level" "grace-start"
        return 0
    fi
    local idle_age; idle_age=$(read_age "$STATE_DIR/idle_since")
    [ "$idle_age" -lt 0 ] && idle_age=0
    if [ "$idle_age" -lt "$MIN_IDLE_SECONDS" ]; then
        log "quiet for ${idle_age}s of ${MIN_IDLE_SECONDS}s grace; rebooting in $(( MIN_IDLE_SECONDS - idle_age ))s if it stays quiet"
        write_status "$level" "grace" "idle_age=${idle_age}"
        return 0
    fi

    rm -f "$STATE_DIR/first_deferred"
    idle_for=$idle_age
    log "quiet for ${idle_age}s (>= ${MIN_IDLE_SECONDS}s grace); herdr: $HC_TOTAL terminals none working; llama-swap: $LLM_DETAIL"
    reboot_now "$level"
}

case "$MODE" in
    check)  cmd_check ;;
    status) cmd_status ;;
    force)  cmd_force ;;
esac
