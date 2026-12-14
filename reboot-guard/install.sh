#!/usr/bin/env bash
#
# install.sh — install or remove the herdr reboot guard on the MicroOS host.
#
#   sudo ./install.sh            install (or re-sync after editing the tree)
#
# Removal is uninstall.sh; `sudo ./install.sh --uninstall` still works and
# just execs it.
#
# What it does:
#   1. copies herdr-reboot-guard.sh to /usr/local/sbin/ — MicroOS mounts
#      /usr/local as a read-write btrfs subvolume (subvol=/@/usr/local) over
#      the read-only root, so it persists across updates; a copy, not a
#      symlink into this tree, because a root service must not execute a
#      user-writable file
#   2. installs the two units into /etc/systemd/system/ (config data),
#      removes the pre-layout-change /etc/herdr-reboot-guard/ copy if present
#   3. sets REBOOT_METHOD=none in /etc/transactional-update.conf — the knob
#      transactional-update.conf(5) documents as "ignores any reboot request,
#      the user has to reboot the machine manually or by other means". It
#      refuses to run if the file already picks a different method, rather
#      than silently overriding a decision.
#   4. daemon-reload, enable --now herdr-reboot-guard.timer
#
# State is runtime-only under /run/herdr-reboot-guard (tmpfs, matching the
# pending signal's own lifecycle); the guard creates it on its first run.
set -euo pipefail

SRC=$(cd "$(dirname "$0")" && pwd)
SCRIPT_DIR=/usr/local/sbin
ETC_DIR=/etc/herdr-reboot-guard   # pre-layout-change install location; cleaned up
UNITS_DIR=/etc/systemd/system
TU_CONF=/etc/transactional-update.conf
MARKER="# managed by ~/strix/launchers/reboot-guard/install.sh"

if [ "${1:-}" = "--uninstall" ]; then
    exec "$SRC/uninstall.sh"
fi

if [ "$(id -u)" -ne 0 ]; then echo "run with sudo: $0" >&2; exit 1; fi

# ---- pre-flight: everything the guard shells out to must exist --------------
missing=()
command -v systemctl >/dev/null || missing+=(systemctl)
command -v runuser   >/dev/null || missing+=(runuser)
command -v jq        >/dev/null || missing+=(jq)
command -v curl      >/dev/null || missing+=(curl)
[ -x /usr/bin/hc ] || missing+=(/usr/bin/hc)
if [ "${#missing[@]}" -gt 0 ]; then
    echo "missing on this host: ${missing[*]}" >&2
    echo "this guard is built for the MicroOS host as described in README.md" >&2
    exit 1
fi

# ---- /usr/local must be the read-write subvolume -----------------------------
if ! touch "$SCRIPT_DIR/.install-test" 2>/dev/null; then
    echo "$SCRIPT_DIR is not writable — on MicroOS /usr/local must be the" >&2
    echo "read-write subvolume over the read-only root (findmnt /usr/local)" >&2
    exit 1
fi
rm -f "$SCRIPT_DIR/.install-test"

# ---- 1+2: script and units ----------------------------------------------------
install -m 0755 -o root -g root "$SRC/herdr-reboot-guard.sh" "$SCRIPT_DIR/herdr-reboot-guard.sh"
install -m 0644 -o root -g root "$SRC/herdr-reboot-guard.service" "$UNITS_DIR/herdr-reboot-guard.service"
install -m 0644 -o root -g root "$SRC/herdr-reboot-guard.timer"   "$UNITS_DIR/herdr-reboot-guard.timer"
rm -rf "$ETC_DIR"

# ---- 3: REBOOT_METHOD=none ---------------------------------------------------
if [ ! -e "$TU_CONF" ]; then
    {
        echo "$MARKER"
        echo "# Updates keep applying to snapshots; herdr-reboot-guard.timer"
        echo "# performs the reboot once herdr terminals are quiet (see README)."
        echo "REBOOT_METHOD=none"
    } > "$TU_CONF"
    echo "created $TU_CONF with REBOOT_METHOD=none"
elif grep -qE '^[[:space:]]*REBOOT_METHOD=' "$TU_CONF"; then
    current=$(grep -E '^[[:space:]]*REBOOT_METHOD=' "$TU_CONF" | tail -1 | cut -d= -f2 | tr -d '[:space:]"'"'")
    if [ "$current" != "none" ]; then
        echo "$TU_CONF already sets REBOOT_METHOD=$current — the guard needs 'none'" >&2
        echo "set it to none by hand (or remove the line) and re-run this installer." >&2
        exit 1
    fi
    echo "$TU_CONF already sets REBOOT_METHOD=none"
else
    {
        echo ""
        echo "$MARKER"
        echo "REBOOT_METHOD=none"
    } >> "$TU_CONF"
    echo "appended REBOOT_METHOD=none to $TU_CONF"
fi

# ---- 4: activate --------------------------------------------------------------
systemctl daemon-reload
systemctl enable --now herdr-reboot-guard.timer

echo
echo "installed. verify with:"
echo "  systemctl list-timers herdr-reboot-guard.timer"
echo "  sudo $SCRIPT_DIR/herdr-reboot-guard.sh --status"
