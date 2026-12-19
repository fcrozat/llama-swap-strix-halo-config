#!/usr/bin/env bash
# Serve Gufo Image Studio (accemlcc/gufo-image-studio, a zero-dependency
# Python-stdlib web UI for gufo image models: text-to-image, brush-masked
# inpainting, outpainting, LoRA controls) against the llama-swap on :8080.
# This is the ad-hoc shape; the resident shape is the quadlet in
# gufo-image-studio/ — the two carry the same wiring and move together, like
# run-comfyui.sh and comfyui/.
#
#   ./run-gufo-image-studio.sh           # foreground, UI on 127.0.0.1:8190
#   gufo-image-studio/install.sh         # the same thing as a user quadlet
#
# THE SWAP WIRING, which is the whole point here: the studio is the only image
# UI on this box that talks to gufo THROUGH the router instead of beside it.
# GUFO_IMAGE_URL points at host.containers.internal:8080 (pasta's gateway — the
# route open-webui, the monitoring exporters and ComfyUI all use), the studio
# appends /v1/images/generations, /v1/images/edits and /v1/models itself, and
# the swap loads the requested image model under its own pool arithmetic — so
# a generation evicts a chat model the way every other request here does, and
# the box's one-pool-of-RAM discipline holds. The model picker is the swap's
# /v1/models, all ids at once: for images pick Qwen-Image-2.1-Turbo,
# Krea-2-Turbo or FLUX.3-Image-Klein; a chat model picked for a generation is
# the engine's error to answer. First generation of a cold model pays the
# load (tens of seconds); the studio's proxy timeout is 900 s for exactly that.
#
# The key: capacity-ttl.yaml sets apiKeys, so every /v1/* call 401s without a
# Bearer. Upstream's UI only sends a backend token for its Unsloth mode (the
# key field is hidden on the gufo backend), so this deployment carries
# gufo-image-studio/backend-token-env-fallback.patch: two lines giving
# _backend_token and the LLM enhancer's token an env fallback
# (GUFO_BACKEND_TOKEN / GUFO_LLM_TOKEN), which install.sh and this script
# apply to the checkout idempotently. Both names hold the one swap key — the
# open-webui "one secret repeated" posture, systemd cannot rename a variable.
# The key itself is read at run time from ~/.config/llama-swap/api-key and
# never enters this tree.
#
# The same env carries the prompt enhancer: GUFO_LLM_URL at the swap root, so
# the Enhance button lists the swap's ids and expands prompts through whatever
# chat model the swap has (or loads). The enhancer's model field is the swap's
# listing too.
#
# KNOWN LIMITS, measured not guessed:
#   - LoRA discovery 404s: the studio asks the backend for /sdapi/v1/loras and
#     the swap does not forward /sdapi/* (404 keyed, measured). Generation,
#     editing and the enhancer are unaffected; the LoRA dropdown stays empty.
#   - The video tab needs GUFO_VIDEO_URL at a gufo video server; nothing on
#     this box serves one, so it is left at the dead default on purpose —
#     a connection refused reads as "no video server", a swap URL would answer
#     /health and then fail on /v1/videos.
#   - The studio has no authentication of its own: loopback only, and the door
#     off the machine is caddy's :8446 (caddy/Caddyfile), tailnet membership
#     being the gate, same story as ComfyUI on :8445.
#
# Memory: the studio container itself is CPU-only and negligible (python
# stdlib). The memory cost of a generation is the gufo engine's, and that is
# the swap's to price — see "Memory: measured, not guessed".
#
# The checkout lives outside this tree (~/strix/gufo-image-studio, a plain
# git clone — nothing here is vendored); the patch is the only local delta and
# it is kept above so a re-clone is one install.sh away. Outputs persist in
# ~/gufo-image-studio-outputs, mounted over the checkout's outputs/ so a
# re-clone keeps the gallery.
set -euo pipefail

IMAGE=${IMAGE:-docker.io/library/python:3.13-slim}
NAME=${NAME:-gufo-image-studio}
PORT=${PORT:-8190}
# Loopback only — see the header: the unauthenticated UI's door off the machine
# is caddy's :8446.
PUB=${PUB:-127.0.0.1}

STUDIO_DIR=${STUDIO_DIR:-$HOME/strix/gufo-image-studio}
STUDIO_OUTPUTS=${STUDIO_OUTPUTS:-$HOME/gufo-image-studio-outputs}
[[ -f $STUDIO_DIR/server.py ]] || {
  echo "missing checkout: $STUDIO_DIR/server.py" >&2
  echo "  git clone https://github.com/accemlcc/gufo-image-studio.git $STUDIO_DIR" >&2
  exit 1
}
mkdir -p "$STUDIO_OUTPUTS"

# The token patch, applied idempotently: marker present = done; a hunk that no
# longer applies means upstream moved those lines — loud, not silent. The quadlet
# install does the same; the two copies move together.
SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if ! grep -q GUFO_BACKEND_TOKEN "$STUDIO_DIR/server.py"; then
  git -C "$STUDIO_DIR" apply "$SRC/gufo-image-studio/backend-token-env-fallback.patch" || {
    echo "the token patch no longer applies to $STUDIO_DIR/server.py — upstream moved it;" >&2
    echo "rebuild the patch (two env-fallback hunks) before running" >&2
    exit 1
  }
  echo "applied backend-token-env-fallback.patch to $STUDIO_DIR"
fi

# The swap's key, refused missing rather than started keyless: every /v1/* call
# through the swap 401s without one, and a silent start would send someone to
# debug the studio instead of this file. Same stance as run-llama-swap.sh.
KEY_FILE=${KEY_FILE:-$HOME/.config/llama-swap/api-key}
[[ -s $KEY_FILE ]] || { echo "missing llama-swap key: $KEY_FILE (one line; see apiKeys in capacity-ttl.yaml)" >&2; exit 1; }
SWAP_KEY=$(tr -d '\r\n' < "$KEY_FILE")
SWAP_URL=${SWAP_URL:-http://host.containers.internal:8080}

# No devices, no GPU: the studio is the proxy half. The gufo engine that does
# the work is a llama-swap container, and its memory is the pool's business.
exec podman run \
  --name "$NAME" --replace --rm \
  --volume "$STUDIO_DIR":/opt/studio:z \
  --volume "$STUDIO_OUTPUTS":/opt/studio/outputs:z \
  --env GUFO_IMAGE_URL="$SWAP_URL" \
  --env GUFO_LLM_URL="$SWAP_URL" \
  --env GUFO_BACKEND_TOKEN="$SWAP_KEY" \
  --env GUFO_LLM_TOKEN="$SWAP_KEY" \
  --publish "$PUB:$PORT:$PORT" \
  "$IMAGE" \
  python3 /opt/studio/server.py --host 0.0.0.0 --port "$PORT"