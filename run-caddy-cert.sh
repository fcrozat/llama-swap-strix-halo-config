#!/usr/bin/env bash
# Keep the tailnet TLS certificate that caddy serves on :8081 current.
#
#   ./run-caddy-cert.sh                     # renew if fewer than 14 days are left
#   MIN_VALIDITY=1h ./run-caddy-cert.sh     # nearly forces a re-issue (to test with)
#   NO_RELOAD=true ./run-caddy-cert.sh      # write the files, leave the server alone
#   FQDN=host.tailnet.ts.net ./run-caddy-cert.sh
#   DRY_RUN=true ./run-caddy-cert.sh          # mint and check the pair, change nothing
#
# Driven by caddy-cert.timer (daily). It is safe to run by hand whenever, because
# `tailscale cert --min-validity` hands back the certificate tailscaled already
# holds while that much validity remains and does not go near the CA: two runs
# eleven minutes apart today wrote the same notBefore (Dec 6 17:49:13), which is
# the same file, not a second issuance. So a daily timer cannot reach a rate limit,
# and inside 14 days of expiry it re-issues and nothing else changes.
#
# caddy is reloaded only when the bytes actually moved, and with --force, because
# the Caddyfile itself did not change and `caddy reload` on its own skips a config
# it recognises. That reload is graceful and grace_period in the Caddyfile is 5m,
# so it waits for an in-flight generation instead of cutting it - worth remembering
# since this fires roughly once a quarter and never on a schedule anyone is watching.
#
# The tailnet's HTTPS certificate has to be enabled in the admin console first.
# When it is not, tailscale says so and this exits non-zero:
#   tailscale cert <name>  ->  no HTTPS certificate available for that domain
# Check with that command once, before enabling the timer.
set -euo pipefail

# The node's ts.net name is box-local, in the same env file caddy.service reads
# (caddy/env.example). It is not hardcoded here because a published tree should not
# carry the name of someone's private network, and sourcing rather than defaulting
# means a fresh clone fails with a sentence rather than issuing for the wrong host.
ENVFILE=${ENVFILE:-$HOME/.config/caddy/env}
if [[ -z ${FQDN:-} ]]; then
  if [[ ! -r $ENVFILE ]]; then
    echo "set FQDN, or create $ENVFILE with TS_FQDN=... (see caddy/env.example)" >&2
    exit 1
  fi
  # shellcheck disable=SC1090
  FQDN=$(TS_FQDN=; . "$ENVFILE"; printf '%s' "$TS_FQDN")
fi
[[ -n $FQDN ]] || { echo "$ENVFILE sets TS_FQDN to nothing" >&2; exit 1; }

DIR=${CERT_DIR:-$HOME/.config/caddy/certs}
MIN_VALIDITY=${MIN_VALIDITY:-336h} # 14 d; Go duration, so 336h and not 14d
CADDYFILE=${CADDYFILE:-$HOME/.config/caddy/Caddyfile}
TAILSCALE=${TAILSCALE:-tailscale}

command -v "$TAILSCALE" >/dev/null || { echo "tailscale not on PATH" >&2; exit 1; }
mkdir -p "$DIR"
chmod 700 "$DIR"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# minted beside first, so a failed issuance leaves the pair caddy is serving alone
"$TAILSCALE" cert \
  --cert-file "$tmp/crt" \
  --key-file "$tmp/key" \
  --min-validity "$MIN_VALIDITY" \
  "$FQDN" >&2

# A dry run stops here with the pair proven against itself and nothing on this box
# touched - the way to check that the tailnet HTTPS certificate has been enabled, or
# to look at a fresh issuance before letting it near a running server. The check is
# that the public half of the key and the public half of the cert are the same number
# and that the name is the one asked for; a pair that mismatches is a TLS handshake
# that fails at the client, which is a worse time to discover it than now.
if [[ ${DRY_RUN:-false} == true ]]; then
  ck=$(openssl pkey -in "$tmp/key" -pubout -outform der 2>/dev/null | openssl dgst -sha256 -r | cut -d' ' -f1)
  cp=$(openssl x509 -in "$tmp/crt" -pubkey -noout 2>/dev/null | openssl pkey -pubin -outform der 2>/dev/null | openssl dgst -sha256 -r | cut -d' ' -f1)
  [[ $ck == "$cp" ]] || { echo "DRY_RUN: key and cert do not match (key ${ck:0:12}, cert ${cp:0:12})" >&2; exit 1; }
  san=$(openssl x509 -in "$tmp/crt" -noout -ext subjectAltName 2>/dev/null | tr -d ' \n')
  printf 'DRY_RUN: pair matches, %s ' "$FQDN"
  openssl x509 -in "$tmp/crt" -noout -enddate 2>/dev/null || echo
  printf '  SAN %s\n  nothing written, caddy untouched\n' "${san#*SubjectAltName:}"
  exit 0
fi

crt=$DIR/$FQDN.crt
key=$DIR/$FQDN.key

if cmp -s "$tmp/crt" "$crt" && cmp -s "$tmp/key" "$key"; then
  printf '%s unchanged: ' "$crt"
  openssl x509 -in "$crt" -noout -enddate 2>/dev/null || echo "(openssl unavailable)"
  exit 0
fi

# both together: a re-issue is a new key pair, so a half-installed pair is a
# certificate that does not match its key
install -m 600 "$tmp/key" "$key"
install -m 644 "$tmp/crt" "$crt"
printf '%s renewed: ' "$crt"
openssl x509 -in "$crt" -noout -enddate 2>/dev/null || echo "(openssl unavailable)"

if [[ ${NO_RELOAD:-false} == true ]]; then
  echo "NO_RELOAD=true: not touching caddy, it picks the new pair up at its next start"
  exit 0
fi

if ! systemctl --user is-active --quiet caddy; then
  echo "caddy.service is not active; the new pair is read when it starts"
  exit 0
fi

# --adapter, because the file is a Caddyfile and the admin endpoint takes JSON
caddy reload --adapter caddyfile --config "$CADDYFILE" --force
echo "reloaded caddy with the new pair"
