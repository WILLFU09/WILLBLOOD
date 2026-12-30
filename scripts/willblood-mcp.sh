#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DATA_DIR="${WILLBLOOD_PLUGIN_DATA:-${PLUGIN_DATA:-$ROOT_DIR/.willblood}}"

# Prefer explicit WILLBLOOD_SOURCE_DIR, else ~/WILLBLOOD (writable git clone for self-evolution), else plugin root.
if [ -n "${WILLBLOOD_SOURCE_DIR:-}" ]; then
  SRC_DIR="$WILLBLOOD_SOURCE_DIR"
elif [ -f "$HOME/WILLBLOOD/package.blood" ]; then
  SRC_DIR="$HOME/WILLBLOOD"
else
  SRC_DIR="$ROOT_DIR"
fi

export PATH="$HOME/.blood/bin:$HOME/.local/blood:$PATH"
export WILLBLOOD_SOURCE_DIR="$SRC_DIR"
export WILLBLOOD_DATA_DIR="$DATA_DIR"

# Writable overlay priority: explicit env > live repo build > plugin data overlay > bundled binary.
if [ -n "${WILLBLOOD_BIN:-}" ] && [ -x "$WILLBLOOD_BIN" ]; then
  exec "$WILLBLOOD_BIN" mcp "$@"
fi

if [ -x "$SRC_DIR/bin/willblood" ]; then
  exec "$SRC_DIR/bin/willblood" mcp "$@"
fi

if [ -x "$DATA_DIR/bin/willblood" ]; then
  exec "$DATA_DIR/bin/willblood" mcp "$@"
fi

if [ -x "$ROOT_DIR/bin/willblood" ]; then
  exec "$ROOT_DIR/bin/willblood" mcp "$@"
fi

# First-run bootstrap: compile the Blood binary into the writable data directory.
if command -v blood >/dev/null 2>&1 && [ -f "$SRC_DIR/package.blood" ]; then
  mkdir -p "$DATA_DIR/bin"
  (cd "$SRC_DIR" && blood build -o "$DATA_DIR/bin/willblood" >&2)
  exec "$DATA_DIR/bin/willblood" mcp "$@"
fi

echo "willblood-mcp: could not locate compiled willblood binary or Blood compiler (install Blood or run 'blood build -o bin/willblood')" >&2
exit 1
