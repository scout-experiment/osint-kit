# osint-kit

Minimal username / email / domain reconnaissance CLI. Wraps sherlock, maigret,
holehe, theHarvester, bbot, phoneinfoga and blackbird; every run is logged to
disk.

## Install

```bash
bash install.sh
```

Creates `./.venv` from `/workspace/.hermes/tools/python-3.14.7+20260901-linux-x64/bin/python3`
(uv, falls back to `python3 -m venv`), installs `requirements.txt`, and symlinks
`~/.local/bin/osint-kit`. No sudo. Re-running is safe. Also downloads the
phoneinfoga v2.11.0 release into `./vendor`, verifies it against the published
checksums, and extracts `./bin/phoneinfoga`.

## Use

```bash
osint-kit user revonode        # sherlock + maigret, top 50 maigret sites
osint-kit scan revonode        # user-scanner, -u for handle / -e for email, cross-scan
osint-kit bb revonode          # blackbird, WhatsMyName 600+ sites, -u handle / -e email
osint-kit email me@example.com # holehe
osint-kit domain example.com   # theHarvester, keyless sources
osint-kit recon example.com    # bbot subdomain-enum, 180s cap
osint-kit phone +15550100000   # phoneinfoga scan
osint-kit doctor               # venv path + tool versions
osint-kit help                 # usage
```

Logs: `./out/<UTC-timestamp>_<subcommand>/<tool>.log` (raw stdout+stderr).
Each command prints the log dir and parsed hit counts.

## theHarvester keyless sources

Default list: `crtsh`, `certspotter`, `hackertarget`, `subdomaincenter`,
`rapiddns`, `urlscan`. All were verified to return results with no API key on
this machine.

Dropped from all sources: `commoncrawl` (hung past 70s) and every key-gated
source (shodan, virustotal, censys, hunter, intelx, dehashed, ...). Sources that
answered but returned nothing (`duckduckgo`, `mojeek`, `yahoo`, `otx`,
`robtex`, `sourcegraph`, ...) are not enabled by default. Add your own with
`theHarvester -b <source>` plus keys in `api-keys.yaml`.

Only scan targets you are authorised to investigate; public data only.

## Agent usage

If you are an AI agent, read `skills/osint-kit/SKILL.md` — it documents the
subcommands, arguments, output layout, and the safety rules to follow before
running any scan.

## License

This wrapper is MIT licensed — see [LICENSE](LICENSE). The wrapped tools keep
their own licenses: theHarvester is GPL-2.0, bbot is AGPL-3.0, phoneinfoga is
GPL-3.0, and blackbird has no license, so it is cloned at install time and
never vendored into this repository. Review each upstream license before
redistributing.

## Credits

- [sherlock-project/sherlock](https://github.com/sherlock-project/sherlock) — hunt down social media accounts by username.
- [soxoj/maigret](https://github.com/soxoj/maigret) — collect a dossier on a person by username from thousands of sites.
- [megadose/holehe](https://github.com/megadose/holehe) — check which sites an email is registered on via password-reset flows.
- [laramies/theHarvester](https://github.com/laramies/theHarvester) — gather emails, subdomains and hosts from public sources.
- [kaifcodec/user-scanner](https://github.com/kaifcodec/user-scanner) — check username presence across many platforms.
- [blacklanternsecurity/bbot](https://github.com/blacklanternsecurity/bbot) — recursive OSINT and attack-surface reconnaissance engine.
- [sundowndev/phoneinfoga](https://github.com/sundowndev/phoneinfoga) — phone number information gathering.
- [antoniaci/blackbird](https://github.com/antoniaci/blackbird) — OSINT tool for account discovery by username or email.
