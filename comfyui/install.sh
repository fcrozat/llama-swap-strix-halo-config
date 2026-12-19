#!/usr/bin/env bash
# ComfyUI as a rootless user quadlet, beside the llama-swap on :8080.
#
#   ./install.sh                 # install or update, then start (idempotent)
#   ./install.sh status          # unit state + UI + the swap route from inside
#   ./install.sh remove          # stop and unlink; keeps the data directories
#
# The quadlet lives next to this script and is symlinked into
# ~/.config/containers/systemd, so this repo stays the only copy to edit. After
# any edit here: ./install.sh again (it is daemon-reload + restart, nothing else).
# run-comfyui.sh one tree up is the same deployment in ad-hoc foreground form;
# the flags in the two move together.
#
# Also fine from inside a distrobox on this host: $HOME, the user manager and the
# podman store are the host's, so the host's quadlet generator is the one that
# reads what this writes.
#
# The llama-swap key is written to ~/.config/comfyui/env (600, outside this tree)
# on every install, read from ~/.config/llama-swap/api-key — so a rotation is a
# re-run of this script, and the quadlet never carries the secret.

set -euo pipefail

SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
QDIR=${XDG_CONFIG_HOME:-$HOME/.config}/containers/systemd
UNITS=(comfyui.container)
PORT=8188
# 127.0.0.1, not localhost: /etc/hosts here maps localhost to ::1 alone, and pasta
# accepts a connection on ::1 for a published port then resets it — the open-webui
# finding. Talk IPv4 to it.
UI_URL=http://127.0.0.1:$PORT
SWAP_PORT=8080
SWAP_UNIT=llama-swap.service
KEY_FILE=${KEY_FILE:-$HOME/.config/llama-swap/api-key}
ENV_FILE=$HOME/.config/comfyui/env
DATA_DIRS=("$HOME/comfy-models" "$HOME/comfy-inputs" "$HOME/comfy-outputs" \
           "$HOME/.local/share/comfyui/user")

die() { echo "error: $*" >&2; exit 1; }

wait_http() {
  local url=$1 what=$2 deadline=$((SECONDS + ${3:-180}))
  while ((SECONDS < deadline)); do
    curl -fsS -o /dev/null --max-time 3 "$url" 2>/dev/null && return 0
    sleep 2
  done
  echo "warning: $what did not answer on $url within ${3:-180}s (journalctl --user -u $what -n 50)" >&2
  return 1
}

# The one wiring assumption that cannot be checked from the host: does the
# container see the swap through pasta's gateway, and does the key it was handed
# get past apiKeys? /v1/models needs the key and loads no model, so this is a
# cheap full-wiring proof. Prints the model count, or nothing.
swap_from_container() {
  podman exec comfyui sh -c \
    "curl -fsS -m 10 -H \"Authorization: Bearer \$OPENAI_API_KEY\" http://host.containers.internal:$SWAP_PORT/v1/models" \
    2>/dev/null | python3 -c 'import json,sys; print(len(json.load(sys.stdin)["data"]))' 2>/dev/null || true
}

cmd=${1:-install}

if [[ $cmd == status ]]; then
  systemctl --user --no-pager --full list-units 'comfyui*' --all || true
  podman ps -a --filter name=comfyui --format '  container: {{.Names}}  {{.Status}}  ports={{.Ports}}' || true
  printf '  swap from host:      '
  curl -fsS -m 5 "http://127.0.0.1:$SWAP_PORT/health" 2>/dev/null || echo "no answer on :$SWAP_PORT"
  printf '  swap from container: '
  if podman container exists comfyui >/dev/null 2>&1; then
    n=$(swap_from_container)
    [[ -n $n ]] && echo "OK — $n model ids offered (host.containers.internal:$SWAP_PORT/v1, key accepted)" \
      || echo "cannot list /v1/models from inside — route or key broken"
  else
    echo "not running"
  fi
  exit 0
fi

if [[ $cmd == remove ]]; then
  systemctl --user stop comfyui.service 2>/dev/null || true
  for u in "${UNITS[@]}"; do rm -f "$QDIR/$u"; done
  systemctl --user daemon-reload
  podman rm -f comfyui >/dev/null 2>&1 || true
  echo "removed. Data kept: ${DATA_DIRS[*]} (and $ENV_FILE)"
  exit 0
fi

[[ $cmd == install ]] || die "unknown command: $cmd (install|status|remove)"

command -v podman >/dev/null || die "podman not installed"

# --- secret ---------------------------------------------------------------------
# Rewritten by grep+append, never sed: a key is arbitrary bytes and a delimiter
# or an & in the replacement would corrupt the file. The quadlet reads it via
# EnvironmentFile= with no `-` prefix on purpose — a missing file is a failed
# unit, not a ComfyUI quietly coming up keyless and 401ing every node call.
[[ -s $KEY_FILE ]] ||
  die "no llama-swap key at $KEY_FILE — capacity-ttl.yaml sets apiKeys, so a keyless
     container 401s on every LLM node call. Create it (one line, the key) or point
     KEY_FILE at it."
swap_key=$(tr -d '\r\n' < "$KEY_FILE")
[[ -n $swap_key ]] || die "$KEY_FILE is empty"
mkdir -p "$(dirname "$ENV_FILE")"
tmp_env=$(mktemp "$(dirname "$ENV_FILE")/.env.XXXXXX")
grep -v '^OPENAI_API_KEY=' "$ENV_FILE" 2>/dev/null > "$tmp_env" || true
printf 'OPENAI_API_KEY=%s\n' "$swap_key" >> "$tmp_env"
chmod 600 "$tmp_env"; mv "$tmp_env" "$ENV_FILE"
echo "wrote $ENV_FILE (OPENAI_API_KEY from $KEY_FILE, 600)"

# --- data dirs ------------------------------------------------------------------
# The cockpit's defaults, so models downloaded through this UI and through the
# cockpit's ComfyUI backend are the same files. podman would create them at run
# time anyway; making them here keeps a typo in a bind path from silently
# minting an empty directory somewhere unexpected.
mkdir -p "${DATA_DIRS[@]}"

# --- unit -----------------------------------------------------------------------
mkdir -p "$QDIR"
for u in "${UNITS[@]}"; do
  [[ -f $SRC/$u ]] || die "missing quadlet: $SRC/$u"
  ln -sfn "$SRC/$u" "$QDIR/$u"
done

systemctl --user daemon-reload

# The generator failing is loud here rather than mysterious later: a rejected key
# in [Container] drops the whole unit silently, so "no FragmentPath after
# daemon-reload" is the actual signal that the file is bad.
frag=$(systemctl --user show comfyui.service -p FragmentPath --value)
[[ -n $frag ]] || die "comfyui.service was not generated — quadlet generator missing
  from the user manager, or a rejected key in comfyui.container:
  journalctl --user -x -b | grep -i quadlet"
echo "generated: $frag"

# Stop, drop the container, start: `restart` alone keeps a stopped container
# around, and the settings that matter (env, ports, binds) only apply to a fresh
# `podman run`.
systemctl --user stop comfyui.service 2>/dev/null || true
podman rm -f comfyui >/dev/null 2>&1 || true
systemctl --user start comfyui.service

# First boot imports torch and probes the GPU; /system_stats answers once the
# server loop is up and names the device, which is also the GPU proof.
wait_http "$UI_URL/system_stats" comfyui 180 || true

echo
n=$(swap_from_container || true)
if [[ -n $n ]]; then
  echo "llama-swap: reachable from the container, key accepted — $n model ids"
else
  echo "warning: the container cannot list /v1/models through the swap" >&2
  echo "         podman exec comfyui curl -sv http://host.containers.internal:$SWAP_PORT/health" >&2
fi

cat <<EOF

ComfyUI     $UI_URL      (127.0.0.1, not localhost — ::1 gets reset through pasta)
  tailnet   https://<this node>.ts.net:8445/   (caddy front; ComfyUI has no auth,
            tailnet membership is the gate)
  models    ~/comfy-models (empty on purpose: \`podman exec -it comfyui model_manager\`
            downloads the checkpoints/encoders/VAEs/LoRAs the bundled workflows need)
  outputs   ~/comfy-outputs
  LLM nodes point at http://host.containers.internal:8080/v1 with the key from
  OPENAI_API_KEY — env is set in the container; a node that asks per-node pastes it.

EOF