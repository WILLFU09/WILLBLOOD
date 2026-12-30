#!/bin/sh
# One-command installer: clones WILLFU09/WILLBLOOD to ~/WILLBLOOD, ensures Blood is installed,
# compiles the native `bin/willblood` kernel, and installs the plugin into Antigravity App + CLI.
set -eu

REPO_URL="${WILLBLOOD_REPO_URL:-https://github.com/WILLFU09/WILLBLOOD.git}"
INSTALL_DIR="${WILLBLOOD_SOURCE_DIR:-$HOME/WILLBLOOD}"
PLUGIN_DIR="$HOME/.gemini/config/plugins/willblood"

echo "==> Installing WILLBLOOD into Antigravity App & CLI"

# 1. Clone or update writable repo (needed for self_rebuild & self_publish to GitHub)
if [ -d "$INSTALL_DIR/.git" ]; then
  echo "==> Updating existing repo at $INSTALL_DIR"
  git -C "$INSTALL_DIR" pull --rebase --autostash || true
else
  echo "==> Cloning $REPO_URL -> $INSTALL_DIR"
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

# 2. Ensure Blood compiler is installed
export PATH="$HOME/.blood/bin:$HOME/.local/blood:$PATH"
if ! command -v blood >/dev/null 2>&1; then
  echo "==> Blood compiler not found; installing Blood..."
  curl -fsSL https://blood-lang.org/install.sh | sh
  export PATH="$HOME/.blood/bin:$PATH"
fi

# 3. Compile native WILLBLOOD kernel binary
echo "==> Building native bin/willblood kernel..."
mkdir -p "$INSTALL_DIR/bin"
(cd "$INSTALL_DIR" && blood test && blood build -o bin/willblood)
chmod +x "$INSTALL_DIR/scripts/willblood-mcp.sh" "$INSTALL_DIR/scripts/install-to-app.sh"

# 4. Install plugin into Antigravity App & CLI
if command -v agy >/dev/null 2>&1; then
  echo "==> Installing plugin via agy CLI (syncs automatically with Antigravity App)..."
  agy plugin validate "$INSTALL_DIR" || true
  if ! agy plugin install "$INSTALL_DIR"; then
    echo "==> Refreshing existing WILLBLOOD plugin installation..."
    agy plugin uninstall willblood >/dev/null 2>&1 || true
    agy plugin install "$INSTALL_DIR"
  fi
else
  echo "==> agy CLI not on PATH; installing directly into $PLUGIN_DIR for Antigravity App..."
  mkdir -p "$HOME/.gemini/config/plugins"
  if [ "$INSTALL_DIR" != "$PLUGIN_DIR" ]; then
    rm -rf "$PLUGIN_DIR"
    ln -s "$INSTALL_DIR" "$PLUGIN_DIR"
  fi
fi

echo ""
echo "WILLBLOOD is installed!"
echo "  - Source repo (for self-evolution & GitHub push): $INSTALL_DIR"
echo "  - In Antigravity App: open Plugins -> Installed -> WILLBLOOD (or pick agent 'willblood')"
echo "  - In terminal (standalone Porcelain TUI): $INSTALL_DIR/bin/willblood"
