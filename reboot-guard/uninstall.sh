#!/usr/bin/env bash
#
# uninstall.sh — remove the herdr reboot guard from the MicroOS host.
#
#   sudo ./uninstall.sh
#
# What it does:
#   1. stops and disables herdr-reboot-guard.timer (and stops any running
#      guard service)
#   2. removes the two units from /etc/systemd/system/, the script from
#      /usr/local/sbin/, and the pre-layout-change copy in /etc/herdr-reboot-guard/
#   3. removes the guard's runtime state in /run/herdr-reboot-guard/,
#      including any force file that was left behind
#   4. reverts the REBOOT_METHOD=none that install.sh added to
#      /etc/transactional-update.conf: everything from install.sh's marker
#      line to the end of the file is deleted (backup goes to
#      <conf>.pre-uninstall.bak), and the conf itself is removed if nothing
#      else is in it. Without the revert the guard is gone but the conf still
#      says "never reboot", so updates would keep applying and nothing would
#      ever activate them.
#
# If the conf sets REBOOT_METHOD=none *without* install.sh's marker — you set
# it yourself — the conf is left alone and this is reported instead: after the
# guard is gone, that line means updates apply but never reboot.
set -euo pipefail

SCRIPT_PATH=/usr/local/sbin/herdr-reboot-guard.sh
ETC_DIR=/etc/herdr-reboot-guard
UNITS_DIR=/etc/systemd/system
STATE_DIR=/run/herdr-reboot-guard
TU_CONF=${TU_CONF:-/etc/transactional-update.conf}
# MARKER must stay in sync with install.sh; MARKER_LEGACY is the spelling the
# tree's earlier location wrote, and a box installed from there must still be
# reverted by this script.
MARKER='# managed by ~/strix/launchers/reboot-guard/install.sh'
MARKER_LEGACY='# managed by ~/strix/reboot-guard/install.sh'

if [ "$(id -u)" -ne 0 ]; then echo "run with sudo: $0" >&2; exit 1; fi

fail=0

echo "== timer and service"
if systemctl disable --now herdr-reboot-guard.timer; then
    echo "timer disabled and stopped"
else
    echo "warning: could not disable herdr-reboot-guard.timer" >&2
    fail=1
fi
systemctl stop herdr-reboot-guard.service 2>/dev/null || true

echo "== units and script"
rm -f "$UNITS_DIR/herdr-reboot-guard.service" "$UNITS_DIR/herdr-reboot-guard.timer"
rm -f "$SCRIPT_PATH"
rm -rf "$ETC_DIR"
echo "removed units, $SCRIPT_PATH and $ETC_DIR (wherever present)"

echo "== state"
rm -rf "$STATE_DIR"
echo "removed $STATE_DIR (including any force file)"

echo "== $TU_CONF"
if [ ! -f "$TU_CONF" ]; then
    echo "no conf file; nothing to revert"
elif grep -qxF -e "$MARKER" -e "$MARKER_LEGACY" "$TU_CONF"; then
    backup="${TU_CONF}.pre-uninstall.bak"
    cp -p "$TU_CONF" "$backup"
    # install.sh owns everything from its marker line to the end of the file
    # (it wrote the block at EOF in both the create and the append case).
    sed -i '/^# managed by ~\/strix\/\(launchers\/\)\?reboot-guard\/install\.sh$/,$d' "$TU_CONF"
    if [ ! -s "$TU_CONF" ] || ! grep -q '[^[:space:]]' "$TU_CONF"; then
        rm -f "$TU_CONF"
        echo "conf held only the guard's block — removed (backup: $backup)"
    else
        echo "guard block removed; rest of the conf kept (backup: $backup)"
    fi
else
    echo "conf has no install.sh marker — left alone."
    if grep -qE '^[[:space:]]*REBOOT_METHOD=' "$TU_CONF"; then
        current=$(grep -E '^[[:space:]]*REBOOT_METHOD=' "$TU_CONF" | tail -1 | cut -d= -f2 | tr -d '[:space:]"'"'")
        if [ "$current" = "none" ]; then
            echo "warning: it sets REBOOT_METHOD=none — with the guard gone," >&2
            echo "         updates will apply but nothing will ever reboot them." >&2
            echo "         Remove that line by hand to hand the reboot back." >&2
            fail=1
        fi
    fi
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "uninstalled. transactional-update is back to its packaged behavior"
    echo "(REBOOT_METHOD unset = auto: it reboots on its own after updates again)."
else
    echo "uninstalled with warnings — see above." >&2
fi
exit "$fail"
