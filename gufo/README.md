# gufo io_uring confinement

gufo 0.46 tries to pin a 16 MiB host buffer with `io_uring_setup` and
`io_uring_register`. On this host the default Podman seccomp profile returns
`ENOSYS`; with seccomp disabled, SELinux `container_t` returns `EACCES`. The
model still loads: this is a performance warning, not a failed load.

- `seccomp.json` is Podman's default profile plus only those two syscalls. It
  does not use `seccomp=unconfined`.
- `io_uring.te` grants only `container_t` the `create getattr map read write`
  permissions on `io_uring_t:anon_inode`, matching upstream's
  `kernel_io_uring_use` interface. The base policy already has the type
  transition. It grants no io_uring command, SQPOLL or credential override.
- `install-io-uring.sh` builds and installs that module. It never loads a model
  and never restarts llama-swap.

## Install on the host

Run on the host, not inside a distrobox:

```sh
cd ~/strix/launchers
./gufo/install-io-uring.sh --check   # compile/package only; no root needed
./gufo/install-io-uring.sh           # uses sudo when needed
```

The install reloads the SELinux policy. Apply the config afterwards only using
the announced restart procedure in `AGENTS.md`; a file save is not an apply
when `WATCH_CONFIG=false`.

## Probe without a model or GPU

After installing the module, this uses the normal SELinux label and the new
seccomp profile:

```sh
cd ~/strix/launchers
podman run --rm \
  --security-opt seccomp="$PWD/gufo/seccomp.json" \
  --ulimit memlock=-1:-1 --entrypoint gufo \
  ghcr.io/gufo-org/toolboxes/gufo-runtime:latest \
  serve llm --model /nope/nope.gguf
```

Expected: no `cannot pin host memory` line; the final error is the deliberately
missing model. If `Permission denied` remains, check that `gufo_io_uring` is
installed and active. If the error is instead `ENOMEM` with a low memlock
limit, that is a separate locked-memory limit issue, not this seccomp/SELinux
fix.
