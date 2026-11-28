---
name: osint-kit
description: "Use when running OSINT lookups from this repo: username, email, domain, phone."
---

# osint-kit

Run OSINT lookups through one wrapper. Use when asked to footprint a handle, email, domain, or phone number, or to check tool health. Always quote the returned summary line as the result; raw evidence lives in the log dir.

## Commands

`./bin/osint-kit <command> [arg]` — one arg each, no config.

| Command | Exact tool invocation | Returns |
|---|---|---|
| `user <handle>` | sherlock `--timeout 10 --print-found`; maigret `--no-progressbar --timeout 10 --top-sites 50` | Found usernames on Sherlock + Maigret site sets |
| `scan <target>` | user-scanner `-u <handle>` or `-e <email>` (auto when arg contains `@`), `-t 10 -C 30 --cross-scan -f json -o DIR/scan.json` | Hits plus cross-scan confirmed accounts; structured JSON |
| `bb <handle\|@email>` | vendored blackbird `-u` / `-e` (auto on `@`), `--json --no-nsfw`, WhatsMyName 600+ sites | Per-site FOUND flags (verify before trusting) |
| `email <addr>` | holehe `--no-color` | Services registered to the email |
| `domain <domain>` | theHarvester `-d <domain> -b crtsh,certspotter,hackertarget,subdomaincenter,rapiddns,urlscan` (keyless) | Hosts and emails from CT/cert feeds |
| `recon <domain>` | bbot `-t <domain> -p subdomain-enum -y --no-color`, 180s cap | Subdomain list |
| `phone <number>` | vendored phoneinfoga `scan -n <number>`, 180s cap | Scanner success count + E164 normalization |
| `doctor` | version probe for every tool + venv path | Tool health table |

## Artifacts

Every run creates `out/<UTC-timestamp>_<cmd>/` (timestamp `YYYYMMDDTHHMMSSZ`). Inside: `<tool>.log` per tool with raw stdout+stderr, `scan.json` for `scan`, blackbird JSON results moved in from the vendored checkout, bbot output for `recon`.

Read the log dir for evidence; treat the summary line as the reported metric.

## Summary lines (last line of every run)

```
user    logs: <dir> | sherlock hits: N | maigret hits: M
scan    logs: <dir> | hits: N | confirmed: M
bb      logs: <dir> | found: N
email   logs: <dir> | holehe hits: N
domain  logs: <dir> | hosts: N | emails: M
recon   logs: <dir> | subdomains: N
phone   logs: <dir> | scanners ok: N | e164: +<digits>
doctor  logs: <dir>
```

Counts are parsed from tool output; zero means zero, not an error. Check the log before reporting a miss as absent.

## Pitfalls

- blackbird marks any HTTP 200 as FOUND — soft-404 pages (Discord, Instagram, Telegram) false-positive. Open every hit manually before claiming an account.
- sherlock, maigret, user-scanner, and blackbird overlap heavily. Cross-check across them; agreement is signal, one tool alone is a lead.
- phoneinfoga reports mostly Google dork URLs, not live lookups. Do not present dorks as confirmed findings.
- Review sites rate-limit. Keep the built-in timeouts; do not lower them or parallelize the same target.
- `out/` holds personal data. Never commit it, never paste whole logs into public issues.
- Only scan targets you are authorized to assess.

## Verify

```
bash tests/smoke.sh
```