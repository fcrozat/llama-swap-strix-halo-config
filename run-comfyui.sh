#!/usr/bin/env bash
# Serve ComfyUI (image/video generation) from the kyuz0 Strix Halo toolbox image
# (docker.io/kyuz0/amd-strix-halo-comfyui, the gfx1151 build this box's cockpit
# catalog points at). This is the ad-hoc shape; the resident shape is the quadlet
# in comfyui/ — the two carry the same flags and move together, like the two
# flush_interval copies in caddy/Caddyfile.
#
#   ./run-comfyui.sh                 # foreground, UI on 127.0.0.1:8188
#   comfyui/install.sh               # the same thing as a user quadlet
#
# The UI is published on loopback only: ComfyUI has no authentication of its own,
# so the door off the machine is caddy's TLS front on :8445 (caddy/Caddyfile),
# which reaches 127.0.0.1:8188. Tailnet membership is the access control there,
# same story as open-webui on :8444.
#
# MEMORY: ComfyUI is NOT under llama-swap's pool arithmetic. The swap's
# routing.router.settings.capacity.pools.mem: 124000 knows nothing about this
# container, and the box has no swap, so a ComfyUI workflow running beside a
# ~112 GiB-class LLM hands the OOM killer the choice of victim. Check what is
# resident first (podman ps | grep '^ls-'); small workflows (SDXL-class, ~10 GiB)
# are fine beside the small models, the big ones want the pool to themselves.
# --disable-mmap is not a tuning knob here: kyuz0 marks it critical on gfx1151
# (ROCm maps >64 GB very slowly and this box has 128 GB of unified memory), and
# --cache-none/--disable-smart-memory are the same unified-memory posture.
#
# THE LLAMA-SWAP WIRING: ComfyUI core has no LLM client — the connection is a
# custom node's (install one via ComfyUI Manager, e.g. any OpenAI-compatible
# chat/completions pack). What this script guarantees is that the router is
# reachable and named: OPENAI_API_BASE_URL / OPENAI_BASE_URL point at
# host.containers.internal:8080/v1 (pasta's gateway — podman writes that name
# into every container's /etc/hosts, the same route open-webui and the
# monitoring exporters use), and OPENAI_API_KEY arrives from the one-line key
# file, never from this tree. In a node that reads environment, those three are
# enough; in one that asks per-node, paste that URL and key into its fields.
# The key is read at run time from ~/.config/llama-swap/api-key, so a rotation
# needs no edit here — but a wrong value locks nothing: ComfyUI comes up either
# way and only the node's calls 401.
#
# Paths: the four binds are the cockpit's defaults (~/comfy-models,
# ~/comfy-inputs, ~/comfy-outputs), so a model downloaded here is the model the
# cockpit's ComfyUI backend serves, and vice versa. The user directory is this
# deployment's own, not the cockpit's. All four overridable by environment.
#
# The image ships workflows under /opt/comfy-workflows and a model manager
# (`podman exec -it comfyui model_manager`) that pulls the checkpoint/encoder/
# VAE/LoRA chains the bundled workflows need — the store starts empty on purpose.
set -euo pipefail

IMAGE=${IMAGE:-docker.io/kyuz0/amd-strix-halo-comfyui:latest}
NAME=${NAME:-comfyui}
PORT=${PORT:-8188}
# Loopback only — see the header: the unauthenticated UI's door off the machine
# is caddy's :8445, and publishing this on 0.0.0.0 would put ComfyUI (no auth)
# on the LAN, which nothing else on this box does.
PUB=${PUB:-127.0.0.1}

COMFY_MODELS=${COMFY_MODELS:-$HOME/comfy-models}
COMFY_INPUTS=${COMFY_INPUTS:-$HOME/comfy-inputs}
COMFY_OUTPUTS=${COMFY_OUTPUTS:-$HOME/comfy-outputs}
COMFY_USER=${COMFY_USER:-$HOME/.local/share/comfyui/user}

# The swap's key, refused missing rather than started keyless: a node pointed at
# the router with no key answers 401 on every call, and a silent start would
# send someone to debug the node instead of this file. Same stance as
# run-llama-swap.sh's LLAMA_SWAP_API_KEY check.
KEY_FILE=${KEY_FILE:-$HOME/.config/llama-swap/api-key}
[[ -s $KEY_FILE ]] || { echo "missing llama-swap key: $KEY_FILE (one line; see apiKeys in capacity-ttl.yaml)" >&2; exit 1; }
SWAP_KEY=$(tr -d '\r\n' < "$KEY_FILE")
SWAP_URL=${SWAP_URL:-http://host.containers.internal:8080/v1}

mkdir -p "$COMFY_MODELS" "$COMFY_INPUTS" "$COMFY_OUTPUTS" "$COMFY_USER"

# Shape mirrors ai-toolbox-cockpit's ComfyUI runner (the known-good command for
# this image) plus the seccomp=unconfined this repo's ROCm engines all carry:
#   - --userns=keep-id so the container runs as this uid and the four binds
#     (owned by it) are writable; HOME=/workspace because /opt/ComfyUI is not
#     the writable half of the image, which is why outputs land on a bind.
#   - ,z on every bind: shared SELinux labels, the posture run-hipfire.sh
#     documents — a :Z here would pin the dirs to this one container's MCS
#     categories and every later run (quadlet included) would read EACCES.
#   - no /dev/accel/accel0: that is hipfire's NPU claim (npu: 1); ComfyUI is
#     GPU-only ROCm and takes the DRI/KFD pair like every other engine here.
exec podman run \
  --name "$NAME" --replace --rm \
  --device /dev/dri --device /dev/kfd \
  --group-add keep-groups --security-opt seccomp=unconfined \
  --userns=keep-id \
  --volume "$COMFY_MODELS":/opt/ComfyUI/models:z \
  --volume "$COMFY_INPUTS":/opt/ComfyUI/input:z \
  --volume "$COMFY_OUTPUTS":/workspace/comfy-outputs:z \
  --volume "$COMFY_USER":/opt/ComfyUI/user:z \
  --env HOME=/workspace \
  --env OPENAI_API_BASE_URL="$SWAP_URL" \
  --env OPENAI_BASE_URL="$SWAP_URL" \
  --env OPENAI_API_KEY="$SWAP_KEY" \
  --publish "$PUB:$PORT:$PORT" \
  "$IMAGE" \
  /opt/venv/bin/python /opt/ComfyUI/main.py \
  --listen 0.0.0.0 --port "$PORT" \
  --output-directory /workspace/comfy-outputs \
  --input-directory /opt/ComfyUI/input \
  --user-directory /opt/ComfyUI/user \
  --disable-mmap --gpu-only --disable-smart-memory --cache-none --bf16-vae