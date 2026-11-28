# Changelog

All notable changes to this project are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versioning follows
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-11-28

### Added

- Initial release of `osint-kit`, a single CLI wrapping eight OSINT tools with
  one `out/<timestamp>_<subcommand>/` log layout and a per-run summary line.
- Subcommands: `user`, `scan`, `bb`, `email`, `domain`, `recon`, `phone`,
  `doctor`.
- Wrapped tools and pinned versions:
  - sherlock 0.16.2
  - maigret 0.6.7
  - holehe 1.61
  - theHarvester 5.0.0 (commit `dcd906d3270ef9125753053c91177785b6c065a2`)
  - user-scanner 1.5.2.6
  - bbot 3.1.0
  - phoneinfoga 2.11.0
  - blackbird (commit `471ef970b4cd45378de1270c1b2b06687aa158b7`, shallow-cloned at install)
- Agent usage skill at `skills/osint-kit/SKILL.md`.
- MIT license for the wrapper.