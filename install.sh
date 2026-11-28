#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PY="/workspace/.hermes/tools/python-3.14.7+20260901-linux-x64/bin/python3"
VENV="$ROOT/.venv"
UV="$(command -v uv || true)"

cd "$ROOT"

if [ ! -x "$VENV/bin/python" ]; then
  if [ -n "$UV" ]; then
    echo "creating venv with uv: $PY -> $VENV"
    "$UV" venv --python "$PY" "$VENV"
  else
    echo "creating venv with python -m venv: $PY -> $VENV"
    "$PY" -m venv "$VENV"
  fi
else
  echo "venv already exists: $VENV"
fi

# yara-python (bbot dep) has no cp314 wheel and its build defaults to clang,
# which is not installed here. gcc builds it fine.
export CC="${CC:-gcc}" CXX="${CXX:-g++}"

if [ -n "$UV" ]; then
  "$UV" pip install --python "$VENV/bin/python" -r requirements.txt
else
  "$VENV/bin/python" -m pip install -r requirements.txt
fi

# bbot's core-deps check wants to apt-install 7z as root on first run. We have
# no sudo, so mark the check done for the preset we use; modules needing 7z
# would still fail, subdomain-enum does not use it.
mkdir -p "$ROOT/.bbot/cache"
"$VENV/bin/python" - "$ROOT/.bbot/cache" <<'PY'
import sys, mmh3, orjson
from bbot.core.helpers.depsinstaller.installer import DepsInstaller
name = str(mmh3.hash(orjson.dumps(DepsInstaller.CORE_DEPS, option=orjson.OPT_SORT_KEYS)))
open(f"{sys.argv[1]}/{name}", "w").close()
PY

PF_URL="https://github.com/sundowndev/phoneinfoga/releases/download/v2.11.0"
PF_TAR="$ROOT/vendor/phoneinfoga_Linux_x86_64.tar.gz"
PF_SUMS="$ROOT/vendor/phoneinfoga_checksums.txt"
PF_BIN="$ROOT/bin/phoneinfoga"
PF_SHA="faaeb80bff24eaffe64df4cc37ade6c5a8cf92a76498da08a85bf09f122d3955"

mkdir -p "$ROOT/vendor" "$ROOT/bin"
if [ -x "$PF_BIN" ] && echo "$PF_SHA  $PF_BIN" | sha256sum -c --status -; then
  echo "phoneinfoga already installed: $PF_BIN"
else
  curl -fsSL -o "$PF_SUMS" "$PF_URL/phoneinfoga_checksums.txt"
  want=$(awk '$2 == "phoneinfoga_Linux_x86_64.tar.gz" {print $1}' "$PF_SUMS")
  [ -n "$want" ] || { echo "phoneinfoga checksum missing from release" >&2; exit 1; }
  curl -fsSL -o "$PF_TAR" "$PF_URL/phoneinfoga_Linux_x86_64.tar.gz"
  echo "$want  $PF_TAR" | sha256sum -c -
  tar xzf "$PF_TAR" -C "$ROOT/bin" phoneinfoga
  chmod +x "$PF_BIN"
  echo "installed phoneinfoga: $PF_BIN"
fi

BB_DIR="$ROOT/vendor/blackbird"
BB_COMMIT="$ROOT/vendor/blackbird.commit"
if [ ! -d "$BB_DIR" ]; then
  git clone --depth 1 https://github.com/antoniaci/blackbird "$BB_DIR"
  git -C "$BB_DIR" rev-parse HEAD >"$BB_COMMIT"
  echo "vendored blackbird: $(cat "$BB_COMMIT")"
else
  echo "blackbird already vendored: $BB_DIR"
  # a hand-cloned vendor/blackbird has no commit file; doctor reads it
  [ -f "$BB_COMMIT" ] || git -C "$BB_DIR" rev-parse HEAD >"$BB_COMMIT"
fi
# blackbird pins old deps (aiohttp 3.12.13, reportlab 4.4.2) that clash with the
# kit's own pins, so install just the package names and let the resolver keep
# the versions already in the venv.
BB_DEPS="$(sed 's/==.*//' "$BB_DIR/requirements.txt" | tr '\n' ' ')"
if [ -n "$UV" ]; then
  "$UV" pip install --python "$VENV/bin/python" $BB_DEPS
else
  "$VENV/bin/pip" install $BB_DEPS
fi

mkdir -p "$HOME/.local/bin"
ln -sf "$ROOT/bin/osint-kit" "$HOME/.local/bin/osint-kit"

echo "installed requirements into $VENV"
echo "linked $HOME/.local/bin/osint-kit -> $ROOT/bin/osint-kit"