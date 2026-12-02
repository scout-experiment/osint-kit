<div align="center">

# 🔎 osint-kit

*A single Bash CLI for username, email, domain, and phone reconnaissance. It wraps eight OSINT tools with fixed flags, writes every run to `out/`, and reports parsed hit counts in one line.*

[![CI](https://img.shields.io/github/actions/workflow/status/scout-experiment/osint-kit/ci.yml?branch=master&style=flat-square)](https://github.com/scout-experiment/osint-kit/actions/workflows/ci.yml) [![Version](https://img.shields.io/badge/version-0.1.0-blue?style=flat-square)](CHANGELOG.md) [![License](https://img.shields.io/github/license/scout-experiment/osint-kit?style=flat-square)](LICENSE) [![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-lightgrey?style=flat-square)](install.sh)

[Get started](#getting-started) • [Commands](#commands) • [Output](#output) • [Limits](#limits-and-caveats) • [Agent usage](#agent-usage)

</div>

> [!WARNING]
> Only scan targets you are authorised to investigate, and treat every result as a lead rather than proof. `out/` holds personal data: keep it out of git and never paste raw logs into public issues.

## Getting started

`install.sh` targets Linux x86_64. It expects Python 3.14 at `/workspace/.hermes/tools/python-3.14.7+20260901-linux-x64/bin/python3`, plus `git`, `curl`, and `tar`. If that interpreter lives elsewhere, update `PY` at the top of the script first. `uv` is used when available; otherwise the script falls back to `$PY -m venv` and `pip`. No sudo is required.

```bash
git clone git@github.com:scout-experiment/osint-kit.git
cd osint-kit
bash install.sh
```

The script creates `./.venv`, installs the pinned requirements, downloads phoneinfoga v2.11.0 and verifies it against the release checksums, shallow-clones blackbird into `vendor/`, and links `~/.local/bin/osint-kit`. Re-running is safe. It also marks bbot's core-dependency check as satisfied, because bbot otherwise tries to `apt install` 7z as root; the `subdomain-enum` preset does not need it.

Then check the install:

```bash
osint-kit doctor
```

This prints the venv path and one status line per tool. If `~/.local/bin` is not on your `PATH`, use `./bin/osint-kit` from the checkout instead.

<details>
<summary>Pinned tool versions</summary>

| Tool | Version |
| --- | --- |
| sherlock | 0.16.2 |
| maigret | 0.6.7 |
| holehe | 1.61 |
| theHarvester | 5.0.0 (commit `dcd906d`) |
| user-scanner | 1.5.2.6 |
| bbot | 3.1.0 |
| phoneinfoga | 2.11.0 |
| blackbird | HEAD at install, recorded in `vendor/blackbird.commit` |

</details>

## Commands

Every command takes exactly one argument, except `doctor` and `help`.

| Command | Looks up | Wrapped tool(s) |
| --- | --- | --- |
| `osint-kit user <handle>` | Username | sherlock + maigret, top 50 maigret sites |
| `osint-kit scan <handle\|email>` | Username or email | user-scanner, `-u` / `-e` chosen automatically, cross-scan |
| `osint-kit bb <handle\|@email>` | Username or email | blackbird over WhatsMyName (600+ sites) |
| `osint-kit email <address>` | Email | holehe |
| `osint-kit domain <domain>` | Domain | theHarvester, keyless sources |
| `osint-kit recon <domain>` | Domain | bbot `subdomain-enum`, 180s cap |
| `osint-kit phone <number>` | Phone number | phoneinfoga, 180s cap |
| `osint-kit doctor` | Local install | venv path and tool versions |
| `osint-kit help` | — | Usage text |

```bash
osint-kit user revonode
osint-kit scan me@example.com
osint-kit domain example.com
osint-kit phone +15550100000
```

Every scan run ends with one summary line, such as `logs: <dir> | sherlock hits: N | maigret hits: M`. The per-command formats are listed under [Output](#output).

## Output

Each run creates its own directory under `out/`, named with a UTC timestamp (`YYYYMMDDTHHMMSSZ`) and the subcommand:

```text
out/
└── 20261202T101500Z_user/
    ├── sherlock.log
    └── maigret.log
```

Each wrapped tool writes raw stdout+stderr to `<tool>.log`. `scan` also writes `scan.json`; `recon` keeps bbot's artifacts; `bb` moves blackbird's JSON results into the run directory.

Summary lines use these shapes:

```text
user    logs: <dir> | sherlock hits: N | maigret hits: M
scan    logs: <dir> | hits: N | confirmed: M
bb      logs: <dir> | found: N
email   logs: <dir> | holehe hits: N
domain  logs: <dir> | hosts: N | emails: M
recon   logs: <dir> | subdomains: N
phone   logs: <dir> | scanners ok: N | e164: +<digits>
doctor  logs: <dir>
```

Counts are parsed from tool output. Check the raw log before treating a zero as a definitive miss.

## Limits and caveats

### theHarvester sources

`domain` always queries `crtsh`, `certspotter`, `hackertarget`, `subdomaincenter`, `rapiddns`, and `urlscan`; all six returned results without an API key on the reference machine. `commoncrawl` was dropped for hanging past 70s, and key-gated sources (shodan, virustotal, censys, hunter, intelx, dehashed, ...) are not enabled. Sources that answered with no results (duckduckgo, mojeek, yahoo, otx, robtex, sourcegraph, ...) stay off by default.

The wrapper does not expose source flags. For other sources, run the bundled theHarvester directly with `-b <source>` and add the key in `api-keys.yaml`.

### Timeouts

Caps are fixed: 10s per request for `user` and `scan`, 180s total for `recon` and `phone`, and 600s for `bb`. Keep them; lowering the timeouts or running the same target in parallel triggers rate limits on review sites.

### Reading results

- blackbird treats any HTTP 200 as FOUND, so soft-404 pages on Discord, Instagram, and Telegram produce false positives. Open every hit before claiming an account.
- sherlock, maigret, user-scanner, and blackbird overlap heavily. Agreement across tools is signal; a single hit is a lead.
- phoneinfoga mostly reports Google dork URLs, not live lookups. Do not present them as confirmed findings.

## Agent usage

If you are an AI agent, read [`skills/osint-kit/SKILL.md`](skills/osint-kit/SKILL.md) before running a scan. It documents exact invocations, artifact layout, summary lines, and the safety rules, including quoting the returned summary line as the result.

## Development

`bash tests/smoke.sh` checks the CLI contract: help output, exit codes, and, when a venv exists, all eight doctor status lines. CI runs `bash -n`, `shellcheck -S warning`, and the smoke script on `master`.

## Licensing

This wrapper is MIT licensed — see [LICENSE](LICENSE). The wrapped tools keep their own licenses: theHarvester is GPL-2.0, bbot is AGPL-3.0, and phoneinfoga is GPL-3.0. blackbird has no license, so it is shallow-cloned at install time and never committed. Review each upstream license before redistributing.

## Credits

- [sherlock-project/sherlock](https://github.com/sherlock-project/sherlock) — hunt down social media accounts by username.
- [soxoj/maigret](https://github.com/soxoj/maigret) — collect a dossier on a person by username from thousands of sites.
- [megadose/holehe](https://github.com/megadose/holehe) — check which sites an email is registered on via password-reset flows.
- [laramies/theHarvester](https://github.com/laramies/theHarvester) — gather emails, subdomains and hosts from public sources.
- [kaifcodec/user-scanner](https://github.com/kaifcodec/user-scanner) — check username presence across many platforms.
- [blacklanternsecurity/bbot](https://github.com/blacklanternsecurity/bbot) — recursive OSINT and attack-surface reconnaissance engine.
- [sundowndev/phoneinfoga](https://github.com/sundowndev/phoneinfoga) — phone number information gathering.
- [antoniaci/blackbird](https://github.com/antoniaci/blackbird) — OSINT tool for account discovery by username or email.