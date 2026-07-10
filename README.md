# Pi-hole Certificate Ops

Operational notes and small helpers for managing the Pi-hole TLS certificate at `pihole.int.emxlab.dev`.

The setup uses `acme.sh`, Let's Encrypt, Cloudflare DNS-01 validation, and nginx.

## Contents

- `docs/pihole-cert-renewal.md` - renewal and troubleshooting runbook
- `scripts/check-pihole-cert.sh` - inspect the certificate served by nginx
- `scripts/renew-pihole-cert.sh` - force renewal and reinstall the certificate
- `cron/acme-sh.cron.example` - acme.sh cron entry with logging
- `nginx/pihole.nginx.conf` - nginx TLS snippet
- `terraform/cloudflare-acme-token.tf.example` - Cloudflare token policy example

## Do Not Commit

- Cloudflare API tokens
- private keys
- issued certificates
- `/root/.acme.sh/account.conf`
- Terraform state or `.tfvars` files

Use `.env.example` as a reference only. Keep real values on the target host or in a secret store.
