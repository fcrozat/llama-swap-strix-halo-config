#!/usr/bin/env bash
# Serve a fastasfuck (.faf) model from upstream's own container — the same image
# faf_pod uses in capacity-ttl.yaml (ghcr.io/cheblan/fastasfuck, built from
# deploy/container/Containerfile of github.com/Cheblan/fastasfuck).
#
#   ./run-fastasfuck.sh                                   # serve $MODEL on $PORT
#   ./run-fastasfuck.sh --print-config                    # what it would run with
#   ./run-fastasfuck.sh --total-slots 1 --capacity 32768  # flags pass through
#   ./run-fastasfuck.sh transcode <ckpt-dir> <out-name>   # build a model dir
#   ./run-fastasfuck.sh list                              # what the store holds
#
# `--print-config` is the free pre-flight: run() applies the config file and the
# flags and prints the result before any preflight check, any device, any byte of
# weights (tools/fastasfuck_server.cpp). The parser is strict in the same pass —
# an unknown --option is fatal, the same flag twice is fatal, a relative path is
# fatal, a second --config is fatal — so that one no-cost run proves the whole
# argument set. Do it before spending a measurement window on a load.
#
# Why every path is spelled out here instead of left to the image: the image
# ships no model files ("Weights are not included in the image - mount your model
# directory at /models") and its CMD is `--config
# /opt/fastasfuck/fastasfuck-server.conf`, whose four file keys point at
# /models/<file> flat — while ${dir} on this box holds one directory per model,
# mounted at /models as every other engine here mounts it. So this script restates
# --config and overrides the file keys for the per-model directory. Precedence is
# built-in default < config file < flag, and flags win wherever they sit
# (serve/server_config.cpp::load), so the rest of upstream's served config stands:
# 4 slots x 262144, q8 KV precommitted, MTP drafting, prompt cache on.
#
# What the server writes, and where:
#   * the disk prompt cache            --prompt-cache-dir      (default /models/prompt-cache)
#   * the calibrated MTP profile       --mtp-calib-cache-file   (default: beside the weights)
# Both go to $CACHE because the store is mounted ro. A third file has no flag: the
# ~2.6 MB draft2s_pca_r512.bin Act-PCA sidecar belongs next to weights.faf, so on a
# ro store both two-stage heads log one warning and recompute it in ~5 s at every
# start. That warning is expected here, not a fault.
#
# The RAM tier of the prompt cache has NO cap of its own. It is held only by
# prompt-cache-ram-margin-gib, and a writer-side margin watch re-reads
# /proc/meminfo every second and frees RAM entries down to margin + 1 GiB when
# anything else on the box takes memory (serve/prompt_cache.hpp). It is the one
# cache on this machine that gives memory back instead of being taken away — and
# the reason the entry still claims upstream's whole budget: see the faf entry's
# comment and TODO.md §12.
#
# upstream's preflight runs before the load and logs its own advice
# (run_system_preflight_checks): it wants 68 GiB of GPU-addressable space, so it
# passes here on the 122880 MiB of TTM this box sets with
# `options ttm pages_limit=31457280` in /etc/modprobe.d/amdgpu_llm_optimized.conf.
# It also NOTICEs transparent hugepages = always — which this box has — and swap
# active, which this box does not (SwapTotal 0). Neither is fatal; both are host
# settings, so they stay host decisions.
#
# Run it on the host: $MODELS resolves in podman's mount namespace, not in a
# distrobox's (AGENTS.md, Paths) — except that ./run-llama-swap.sh has made the
# host path exist inside this one, so it works from here too.
#
# To move to a new release: IMAGE=<tag> ./run-fastasfuck.sh --print-config to try
# the flags, then bump faf_image, podman pull, restart the swap. Tags carry no
# `v` prefix and none ever did: ghcr's tags/list is twelve (1.0.0 ... 1.4.1 plus
# latest) and upstream's git tags are those same eleven, so a `v`-prefixed tag is
# not just unlisted — pulling :v0.6.1 fails with "manifest unknown".
set -euo pipefail

IMAGE=${IMAGE:-ghcr.io/cheblan/fastasfuck:1.4.1}
MODELS=${MODELS:-/var/lib/models/llama}
MODEL=${MODEL:-ThinkingCap-Qwen3.8-Flash-Next-faf}
CACHE=${CACHE:-$HOME/fastasfuck-cache}
NAME=${NAME:-faf-manual}
PORT=${PORT:-8080}
# serve has no auth: keep the published port on loopback unless PUB says otherwise.
PUB=${PUB:-127.0.0.1}
CONF=${CONF:-/opt/fastasfuck/fastasfuck-server.conf}
M=/models/$MODEL

# The store is what the engine can see; the four files the served config names are
# what it needs. Sizes come from the release card (huggingface.co/Cheblan/
# ThinkingCap-Qwen3.8-Flash-Next-faf) and are checked because a truncated download
# reads as a corrupt .faf header from the inside, several GiB in.
model_dir=${MODELS}/${MODEL}
check_store() {
  local missing=0 f
  for f in weights.faf ngram.table tokenizer.json generation_config.json; do
    [[ -f ${model_dir}/${f} ]] || { echo "missing ${model_dir}/${f}" >&2; missing=1; }
  done
  if ((missing)); then
    echo "get them with: hf download Cheblan/${MODEL} --local-dir ${model_dir}" >&2
    exit 1
  fi
  for f in weights.faf ngram.table vision.faf; do
    [[ -f ${model_dir}/${f} ]] && printf '%s %s\n' "$f" "$(stat -c %s "${model_dir}/${f}")"
  done
}

case ${1:-} in
  list)
    check_store
    exit 0
    ;;
  transcode)
    # Build a model directory from an unpacked HF checkpoint (the .safetensors
    # shards plus config.json). Both converters take --src/--out/--git, and the
    # git hash is written into the file headers, so pass the checkpoint commit.
    # The engine refuses an output directory holding a file it does not own, so
    # the converters stage under $OUT/converted and $OUT/<ngram dir> and the model
    # directory is assembled afterwards — hardlinked, since $MODELS is one
    # filesystem and a copy of 65 GiB would cost 65 GiB.
    SRC=${1:-}; OUT=${2:-}
    [[ -n $SRC && -n $OUT ]] || { echo "usage: $0 transcode <checkpoint-dir> <out-name> [git-hash]" >&2; exit 1; }
    GIT=${3:-}
    [[ -n $GIT ]] || GIT=$(cat "${SRC}/.git/ORIG_HEAD" 2>/dev/null || echo unknown)
    DEST=${MODELS}/${OUT}
    mkdir -p "$DEST"
    podman run --rm --volume "$SRC":/src:ro --volume "$DEST":/out:rw --device /dev/dri --device /dev/kfd \
      --security-opt seccomp=unconfined "$IMAGE" convert_qwen4exp --src /src --out /out --git "$GIT" --vision
    podman run --rm --volume "$SRC":/src:ro --volume "$DEST":/out:rw \
      "$IMAGE" convert_ngram_table --src /src --out /out --git "$GIT"
    echo "assembled dir: move the converter output up into ${DEST} and hardlink the" >&2
    echo "tokenizer files beside it (converter subdirs are printed above); the" >&2
    echo "engine wants weights.faf, ngram.table, tokenizer.json and" >&2
    echo "generation_config.json in one directory." >&2
    exit 0
    ;;
esac

mkdir -p "$CACHE"

# The image's ENTRYPOINT is the binary, so the args below replace its CMD and
# --config has to be said here. Container port stays 5300 (the served config's),
# which is what --publish forwards to.
exec podman run \
  --name "$NAME" --replace --rm \
  --device /dev/dri --device /dev/kfd \
  --group-add keep-groups --security-opt seccomp=unconfined \
  --ulimit memlock=-1:-1 \
  --userns keep-id:uid=1000,gid=1000 \
  --volume "$MODELS":/models:ro \
  --volume "$CACHE":/faf_cache:rw,z \
  --publish "$PUB:$PORT:5300" \
  "$IMAGE" \
  --config "$CONF" \
  --weights "$M/weights.faf" \
  --ngram "$M/ngram.table" \
  --tokenizer "$M/tokenizer.json" \
  --generation-config "$M/generation_config.json" \
  --model-id "$MODEL" \
  --prompt-cache-dir /faf_cache/prompt-cache \
  --prompt-cache-gib 32 \
  --mtp-calib-cache-file /faf_cache/mtp-calib.json \
  "$@"
