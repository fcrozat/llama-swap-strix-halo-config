#!/usr/bin/env bash
# Gufo Image Studio as a rootless user quadlet, in front of the llama-swap's
# image models on :8080.
#
#   ./install.sh                 # install or update, then start (idempotent)
#   ./install.sh status          # unit + UI + the swap route through the studio
#   ./install.sh remove          # stop and unlink; keeps checkout and outputs
#
# The quadlet lives next to this script and is symlinked into
# ~/.config/containers/systemd, so this repo stays the only copy to edit. After
# any edit here: ./install.sh again (it is daemon-reload + restart, nothing
# else). run-gufo-image-studio.sh one tree up is the same deployment in ad-hoc
# foreground form; the wiring in the two moves together.
#
# Also fine from inside a distrobox on this host: $HOME, the user manager and
# the podman store are the host's, so the host's quadlet generator is the one
# that reads what this writes.
#
# Two things this writes outside this tree, both secrets-or-state and neither
# committed: ~/.config/gufo-image-studio/env (the swap key under the two token
# names the patched server reads, rewritten from ~/.config/llama-swap/api-key
# on every install, so a rotation is a re-run) and the two patches applied to
# the ~/strix/gufo-image-studio checkout (idempotent; a hunk that no longer
# applies is a loud stop, not a silent skip).

set -euo pipefail

SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
QDIR=${XDG_CONFIG_HOME:-$HOME/.config}/containers/systemd
UNITS=(gufo-image-studio.container)
PORT=8190
# 127.0.0.1, not localhost: /etc/hosts here maps localhost to ::1 alone, and
# pasta accepts a connection on ::1 for a published port then resets it — the
# open-webui finding. Talk IPv4 to it.
UI_URL=http://127.0.0.1:$PORT
SWAP_PORT=8080
SWAP_UNIT=llama-swap.service
KEY_FILE=${KEY_FILE:-$HOME/.config/llama-swap/api-key}
ENV_FILE=$HOME/.config/gufo-image-studio/env
STUDIO_DIR=${STUDIO_DIR:-$HOME/strix/gufo-image-studio}
STUDIO_OUTPUTS=${STUDIO_OUTPUTS:-$HOME/gufo-image-studio-outputs}

die() { echo "error: $*" >&2; exit 1; }

wait_http() {
  local url=$1 what=$2 deadline=$((SECONDS + ${3:-60}))
  while ((SECONDS < deadline)); do
    curl -fsS -o /dev/null --max-time 3 "$url" 2>/dev/null && return 0
    sleep 2
  done
  echo "warning: $what did not answer on $url within ${3:-60}s (journalctl --user -u $what -n 50)" >&2
  return 1
}

# The one wiring assumption that cannot be checked from the host: can the
# studio, from inside its container, list models THROUGH the swap with the key
# it was handed? /api/llm/models is the studio proxying the swap's /v1/models
# with the env token — a 200 here is the whole route proven in one call, and
# it loads no model. python:slim has no curl, so this reads with the stdlib.
swap_through_studio() {
  podman exec gufo-image-studio python3 -c '
import json, urllib.request
with urllib.request.urlopen("http://127.0.0.1:8190/api/llm/models", timeout=15) as r:
    print(len(json.load(r)["data"]))
' 2>/dev/null || true
}

cmd=${1:-install}

if [[ $cmd == status ]]; then
  systemctl --user --no-pager --full list-units 'gufo-image-studio*' --all || true
  podman ps -a --filter name=gufo-image-studio --format '  container: {{.Names}}  {{.Status}}  ports={{.Ports}}' || true
  printf '  swap from host:      '
  curl -fsS -m 5 "http://127.0.0.1:$SWAP_PORT/health" 2>/dev/null || echo "no answer on :$SWAP_PORT"
  printf '  studio /health:      '
  curl -fsS -m 5 "$UI_URL/health" 2>/dev/null || echo "no answer on :$PORT"
  printf '  swap through studio: '
  if podman container exists gufo-image-studio >/dev/null 2>&1; then
    n=$(swap_through_studio)
    [[ -n $n ]] && echo "OK — $n ids via the swap with the key (studio /api/llm/models)" \
      || echo "cannot list models through the swap — route, key or patch broken"
  else
    echo "not running"
  fi
  exit 0
fi

if [[ $cmd == remove ]]; then
  systemctl --user stop gufo-image-studio.service 2>/dev/null || true
  for u in "${UNITS[@]}"; do rm -f "$QDIR/$u"; done
  systemctl --user daemon-reload
  podman rm -f gufo-image-studio >/dev/null 2>&1 || true
  echo "removed. Kept: $STUDIO_DIR, $STUDIO_OUTPUTS (and $ENV_FILE)"
  exit 0
fi

[[ $cmd == install ]] || die "unknown command: $cmd (install|status|remove)"

command -v podman >/dev/null || die "podman not installed"

# --- checkout -------------------------------------------------------------------
[[ -f $STUDIO_DIR/server.py ]] ||
  die "no studio checkout at $STUDIO_DIR/server.py —
     git clone https://github.com/accemlcc/gufo-image-studio.git $STUDIO_DIR"

# --- local deltas ---------------------------------------------------------------
# backend-token-env-fallback.patch: upstream's UI only sends a backend token
# for its Unsloth mode, and the swap 401s everything without one, so
# _backend_token and the enhancer get env fallbacks. model-list-filters.patch:
# narrows /api/models to GUFO_IMAGE_MODELS and /api/llm/models to
# GUFO_LLM_MODELS, orders each dropdown by its whitelist (first id = the
# default selection) and drops "Auto" — the empty model the router rejects —
# from both, so the router's config order cannot put a ~123 GiB chat model
# one click away from a generation, nor the enhancer onto TTS/ASR ids. Marker
# present in server.py = done; a hunk that no longer applies is a loud stop.
# The run script carries the same block and the copies move together.
apply_patch() { # $1 patch file, $2 marker that says "already applied"
  grep -q "$2" "$STUDIO_DIR/server.py" && return 0
  git -C "$STUDIO_DIR" apply "$1" ||
    die "$(basename "$1") no longer applies to $STUDIO_DIR/server.py — upstream
       moved it; rebuild the patch before installing"
  echo "applied $(basename "$1") to $STUDIO_DIR"
}
apply_patch "$SRC/backend-token-env-fallback.patch" GUFO_BACKEND_TOKEN
apply_patch "$SRC/model-list-filters.patch" GUFO_IMAGE_MODELS

# --- secret ---------------------------------------------------------------------
# Rewritten by grep+append, never sed: a key is arbitrary bytes and a delimiter
# or an & in the replacement would corrupt the file. One secret under two names
# (image backend + LLM enhancer), the open-webui posture.
[[ -s $KEY_FILE ]] ||
  die "no llama-swap key at $KEY_FILE — capacity-ttl.yaml sets apiKeys, so a
     keyless studio 401s on every generation and every enhance. Create it (one
     line, the key) or point KEY_FILE at it."
swap_key=$(tr -d '\r\n' < "$KEY_FILE")
[[ -n $swap_key ]] || die "$KEY_FILE is empty"
mkdir -p "$(dirname "$ENV_FILE")"
tmp_env=$(mktemp "$(dirname "$ENV_FILE")/.env.XXXXXX")
grep -v -E '^(GUFO_BACKEND_TOKEN|GUFO_LLM_TOKEN)=' "$ENV_FILE" 2>/dev/null > "$tmp_env" || true
printf 'GUFO_BACKEND_TOKEN=%s\nGUFO_LLM_TOKEN=%s\n' "$swap_key" "$swap_key" >> "$tmp_env"
chmod 600 "$tmp_env"; mv "$tmp_env" "$ENV_FILE"
echo "wrote $ENV_FILE (two swap-key tokens from $KEY_FILE, 600)"

# --- data dirs ------------------------------------------------------------------
mkdir -p "$STUDIO_OUTPUTS"

# --- unit -----------------------------------------------------------------------
mkdir -p "$QDIR"
for u in "${UNITS[@]}"; do
  [[ -f $SRC/$u ]] || die "missing quadlet: $SRC/$u"
  ln -sfn "$SRC/$u" "$QDIR/$u"
done

systemctl --user daemon-reload

# The generator failing is loud here rather than mysterious later: a rejected
# key in [Container] drops the whole unit silently, so "no FragmentPath after
# daemon-reload" is the actual signal that the file is bad.
frag=$(systemctl --user show gufo-image-studio.service -p FragmentPath --value)
[[ -n $frag ]] || die "gufo-image-studio.service was not generated — quadlet generator
  missing from the user manager, or a rejected key in gufo-image-studio.container:
  journalctl --user -x -b | grep -i quadlet"
echo "generated: $frag"

# Stop, drop the container, start: `restart` alone keeps a stopped container
# around, and the settings that matter (env, ports, binds) only apply to a
# fresh `podman run`.
systemctl --user stop gufo-image-studio.service 2>/dev/null || true
podman rm -f gufo-image-studio >/dev/null 2>&1 || true
systemctl --user start gufo-image-studio.service

# The studio is stdlib; /health answers as soon as the loop is up.
wait_http "$UI_URL/health" gufo-image-studio 60 || true

echo
n=$(swap_through_studio || true)
if [[ -n $n ]]; then
  echo "llama-swap: reachable through the studio, key accepted — $n model ids"
else
  echo "warning: the studio cannot list /v1/models through the swap" >&2
  echo "         podman logs gufo-image-studio --tail 20" >&2
fi

cat <<EOF

Gufo Image Studio  $UI_URL      (127.0.0.1, not localhost — ::1 gets reset
                                through pasta)
  tailnet          https://<this node>.ts.net:8446/   (caddy front; the studio
                   has no auth, tailnet membership is the gate)
  models           the swap's /v1/models — for images pick Qwen-Image-2.1-Turbo,
                   Krea-2-Turbo or FLUX.3-Image-Klein; the swap loads the model
                   (first generation of a cold one pays the load)
  outputs          $STUDIO_OUTPUTS (the persistent gallery)
  LoRA dropdown    stays empty: the swap does not forward /sdapi/v1/loras (404)
  enhancer         lists the swap's ids through the same key (GUFO_LLM_URL)

EOF