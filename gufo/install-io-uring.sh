#!/usr/bin/env bash
# Build/install the SELinux module for gufo's io_uring host-buffer pins.
# Run on the host, not inside a distrobox. No model is loaded and llama-swap
# is not restarted. --check only compiles and packages the module.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
module=gufo_io_uring
check=false
if [[ ${1:-} == --check ]]; then
  check=true
  shift
fi
if (( $# != 0 )); then
  echo "usage: $0 [--check]" >&2
  exit 2
fi

for tool in checkmodule semodule_package; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "missing $tool; run this script on the host" >&2
    exit 1
  }
done

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
checkmodule -M -m -o "$tmp/$module.mod" "$here/io_uring.te"
semodule_package -o "$tmp/$module.pp" -m "$tmp/$module.mod"

if $check; then
  echo "ok: $module compiled and packaged; not installed"
  exit 0
fi

semodule_bin=$(command -v semodule) || {
  echo "missing semodule; run this script on the host" >&2
  exit 1
}
if (( EUID == 0 )); then
  "$semodule_bin" -i "$tmp/$module.pp"
else
  command -v sudo >/dev/null 2>&1 || {
    echo "root required to install the SELinux module" >&2
    exit 1
  }
  sudo "$semodule_bin" -i "$tmp/$module.pp"
fi

echo "installed $module; SELinux policy reloaded, llama-swap not restarted"
