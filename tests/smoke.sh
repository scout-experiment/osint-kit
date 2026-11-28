#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() { echo "smoke: FAIL: $*" >&2; exit 1; }

bash -n bin/osint-kit || fail "bash -n bin/osint-kit"

out="$(./bin/osint-kit help)" || fail "help exited non-zero"
case "$out" in *usage:*) ;; *) fail "help output missing 'usage:'" ;; esac

rc=0; ./bin/osint-kit >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "bare invocation rc=$rc (want 2)"

rc=0; ./bin/osint-kit bogus >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] || fail "unknown command rc=$rc (want 2)"

if [ -x .venv/bin/python ]; then
  out="$(./bin/osint-kit doctor)" || fail "doctor exited non-zero"
  n="$(printf '%s\n' "$out" | grep -cE '^(sherlock|maigret|holehe|theHarvester|user-scanner|bbot|phoneinfoga|blackbird): ok')" || true
  [ "$n" -eq 8 ] || fail "doctor: $n ok lines (want 8)"
else
  echo "SKIP doctor (no venv)"
fi

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S warning bin/osint-kit install.sh tests/smoke.sh || fail "shellcheck"
else
  echo "SKIP shellcheck (not installed)"
fi

echo "smoke: ok"
