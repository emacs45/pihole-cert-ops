#!/usr/bin/env bash
set -euo pipefail

DOMAIN="${PIHOLE_CERT_DOMAIN:-pihole.int.emxlab.dev}"
HOST="${PIHOLE_CERT_HOST:-127.0.0.1}"
PORT="${PIHOLE_CERT_PORT:-443}"

openssl s_client \
  -connect "${HOST}:${PORT}" \
  -servername "${DOMAIN}" \
  </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
