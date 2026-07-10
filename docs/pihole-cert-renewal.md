# Pi-hole Zertifikat: Runbook

## Ziel

`https://pihole.int.emxlab.dev/admin/login` soll ein gueltiges Let's Encrypt
Zertifikat von nginx ausliefern.

## Architektur

- Domain: `pihole.int.emxlab.dev`
- DNS Provider: Cloudflare, Zone `emxlab.dev`
- Challenge: DNS-01 ueber `acme.sh --dns dns_cf`
- Zertifikatspfad nginx: `/etc/nginx/ssl/pihole.fullchain.pem`
- Key-Pfad nginx: `/etc/nginx/ssl/pihole.key`

## Cloudflare Token

Der Token braucht fuer die Zone `emxlab.dev`:

- `Zone - Zone - Read`
- `Zone - DNS - Edit`

Die Zone ID fuer `emxlab.dev`:

```text
1311aa5bc962466c222adef0dd9a469f
```

Niemals den Token-Wert in Git speichern.

## Schnelle Diagnose

Auf dem Pi:

```bash
openssl s_client -connect 127.0.0.1:443 -servername pihole.int.emxlab.dev </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Wenn `notAfter` in der Vergangenheit liegt, ist das ausgelieferte Zertifikat
abgelaufen.

Cloudflare Token und Zone pruefen:

```bash
curl -s -H "Authorization: Bearer $CF_Token" \
  "https://api.cloudflare.com/client/v4/zones/$CF_Zone_ID"
```

Erwartet:

```text
"success":true
"name":"emxlab.dev"
```

Gespeicherte acme.sh Cloudflare-Werte pruefen:

```bash
grep -E 'SAVED_CF_Token|SAVED_CF_Account_ID|SAVED_CF_Zone_ID' /root/.acme.sh/account.conf
```

Wichtig: `SAVED_CF_Account_ID` darf keine E-Mail-Adresse sein.

## Manuelle Erneuerung

In derselben SSH-Session:

```bash
unset CF_Account_ID
unset CF_Key
unset CF_Email

export CF_Token='REDACTED'
export CF_Zone_ID='1311aa5bc962466c222adef0dd9a469f'

/root/.acme.sh/acme.sh --issue \
  -d pihole.int.emxlab.dev \
  --dns dns_cf \
  --ecc \
  --force
```

Danach installieren:

```bash
/root/.acme.sh/acme.sh --install-cert \
  -d pihole.int.emxlab.dev \
  --ecc \
  --fullchain-file /etc/nginx/ssl/pihole.fullchain.pem \
  --key-file /etc/nginx/ssl/pihole.key \
  --reloadcmd "systemctl reload nginx"
```

Final pruefen:

```bash
openssl s_client -connect 127.0.0.1:443 -servername pihole.int.emxlab.dev </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

## Cron

`acme.sh` installiert normalerweise einen Cronjob. Pruefen:

```bash
crontab -l | grep acme
```

Empfohlen ist Logging, damit Fehler nicht verschwinden:

```cron
22 10 * * * "/root/.acme.sh"/acme.sh --cron --home "/root/.acme.sh" --log >> /var/log/acme.sh-cron.log 2>&1
```

Logs ansehen:

```bash
tail -n 100 /var/log/acme.sh-cron.log
```

## Warum es kaputtgehen kann

Typische Ursachen:

- Cloudflare Token wurde geloescht, rotiert oder hat falsche Rechte.
- `SAVED_CF_Account_ID` ist falsch gesetzt, z.B. auf eine E-Mail-Adresse.
- `acme.sh` kann die Zone nicht lesen und meldet `invalid domain`.
- Cronjob leitet Fehler nach `/dev/null` um.
- nginx zeigt auf einen alten Zertifikatspfad oder wurde nicht neu geladen.
