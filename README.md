# Homelab

Dieses Repo haelt wiederholbare Konfiguration und Runbooks fuer das Homelab.
Secrets, private Keys und ausgestellte Zertifikate gehoeren nicht ins Git.

## Pi-hole Zertifikat

Der Pi-hole Host nutzt:

- `acme.sh` fuer Let's Encrypt
- Cloudflare DNS-01 Challenge (`dns_cf`)
- nginx als TLS-Endpunkt
- Domain: `pihole.int.emxlab.dev`

Die wichtigsten Dateien:

- `docs/pihole-cert-renewal.md` - Runbook fuer Fehleranalyse und Erneuerung
- `scripts/check-pihole-cert.sh` - prueft das von nginx ausgelieferte Zertifikat
- `scripts/renew-pihole-cert.sh` - manuelle Erneuerung mit Cloudflare DNS
- `nginx/pihole.nginx.conf` - Beispiel fuer den nginx TLS-Server
- `cron/acme-sh.cron.example` - Cronjob mit Logging
- `terraform/cloudflare-acme-token.tf.example` - Beispiel fuer Token-Rechte

## Grundregel

Ins Repo gehoeren nur Dinge, die man gefahrlos teilen kann:

- Konfigurationsbeispiele
- Scripts ohne echte Tokens
- Dokumentation
- Terraform-Beispiele ohne State und ohne Token-Werte

Nicht ins Repo:

- `/root/.acme.sh/account.conf`
- `/root/.acme.sh/*/*.key`
- `/etc/nginx/ssl/*.key`
- Cloudflare API Tokens
- Terraform State
