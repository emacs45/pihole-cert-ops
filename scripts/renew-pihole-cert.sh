#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${PIHOLE_CERT_DOMAIN:-pihole.int.emxlab.dev}"
ACME_HOME="${ACME_HOME:-/root/.acme.sh}"
FULLCHAIN_FILE="${PIHOLE_FULLCHAIN_FILE:-/etc/nginx/ssl/pihole.fullchain.pem}"
KEY_FILE="${PIHOLE_KEY_FILE:-/etc/nginx/ssl/pihole.key}"
RELOAD_CMD="${PIHOLE_RELOAD_CMD:-systemctl reload nginx}"

: "${CF_Token:?CF_Token missing}"
: "${CF_Zone_ID:?CF_Zone_ID missing}"

unset CF_Account_ID
unset CF_Key
unset CF_Email

"${ACME_HOME}/acme.sh" --issue \
  -d "${DOMAIN}" \
  --dns dns_cf \
  --ecc \
  --force

"${ACME_HOME}/acme.sh" --install-cert \
  -d "${DOMAIN}" \
  --ecc \
  --fullchain-file "${FULLCHAIN_FILE}" \
  --key-file "${KEY_FILE}" \
  --reloadcmd "${RELOAD_CMD}"

"$(dirname "$0")/check-pihole-cert.sh"
