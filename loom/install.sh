#!/usr/bin/env bash
# Build the hrx-loom ciru.5 engine image for the Ciru MASTERCLASS entry in
# capacity-ttl.yaml. Idempotent: the image is built once, and a re-run without
# --build only reports what is already there.
#
#   ./install.sh            # build if missing, else report
#   ./install.sh --build    # rebuild even if present (after a store refresh)
#
# The wheel comes from the model store's engine/ directory — never from this
# tree — and is checked against the store's own SHA256SUMS before it is copied
# into a throwaway build context. Weights are not touched; this script and the
# image carry no secret and no model bytes.

set -euo pipefail

SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
MODEL_DIR=${MODEL_DIR:-/var/lib/models/llama/mistral-5-nano-masterclass}
WHEEL_NAME='hrx_loom-0.3.0+ciru.5-py3-none-manylinux_2_39_x86_64.whl'
IMAGE=localhost/hrx-loom:ciru.5

die() { echo "error: $*" >&2; exit 1; }

command -v podman >/dev/null || die "podman not installed"
[[ -f $MODEL_DIR/engine/$WHEEL_NAME ]] ||
  die "no engine wheel at $MODEL_DIR/engine/$WHEEL_NAME —
     hf download ciruai/Mistral-5-Nano-95B-A7B-Ciru-MASTERCLASS --local-dir $MODEL_DIR"

# Integrity before anything else: the store's own sums, checked from inside the
# store directory so the relative paths in SHA256SUMS resolve.
( cd "$MODEL_DIR/engine" && sha256sum -c SHA256SUMS --quiet ) ||
  die "SHA256SUMS mismatch in $MODEL_DIR/engine — re-download the repo"

if [[ ${1:-} == --build ]] || ! podman image exists "$IMAGE"; then
  ctx=$(mktemp -d)
  trap 'rm -rf "$ctx"' EXIT
  cp "$MODEL_DIR/engine/$WHEEL_NAME" "$ctx/"
  cp "$SRC/Containerfile" "$ctx/"
  podman build -t "$IMAGE" "$ctx"
  echo "built $IMAGE"
else
  echo "$IMAGE already present — --build to rebuild"
fi

podman image inspect "$IMAGE" --format 'image: {{.RepoTags}}  created: {{.Created}}  size: {{.Size}}'
