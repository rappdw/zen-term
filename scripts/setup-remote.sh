#!/usr/bin/env bash
# setup-remote.sh — Run on the DGX Spark to install mosh + zellij,
#                   deploy the Satori layout, and configure notifications.
set -euo pipefail

ZELLIJ_LAYOUT_DIR="$HOME/.config/zellij/layouts"
LAYOUT_SRC="$(cd "$(dirname "$0")/.." && pwd)/layouts/satori.kdl"
SHELL_RC="$HOME/.bashrc"

# Prefer zshrc if user runs zsh
if [ "$(basename "$SHELL")" = "zsh" ]; then
  SHELL_RC="$HOME/.zshrc"
fi

echo "==> Phase 2: DGX Spark Remote Setup"

# ── 1. Install packages ────────────────────────────────────────────
echo "--> Installing mosh and zellij..."
sudo apt-get update -qq
sudo apt-get install -y mosh zellij

# ── 2. Deploy Satori Zellij layout ────────────────────────────────
echo "--> Installing Satori layout to $ZELLIJ_LAYOUT_DIR/satori.kdl..."
mkdir -p "$ZELLIJ_LAYOUT_DIR"

if [ -f "$LAYOUT_SRC" ]; then
  cp "$LAYOUT_SRC" "$ZELLIJ_LAYOUT_DIR/satori.kdl"
  echo "    Copied from repo: $LAYOUT_SRC"
else
  echo "    WARNING: $LAYOUT_SRC not found. Writing layout inline." >&2
  cat > "$ZELLIJ_LAYOUT_DIR/satori.kdl" <<'KDL'
layout {
    pane size=1 borderless=true {
        plugin location="zellij:tab-bar"
    }
    pane split_direction="vertical" {
        pane name="Claude Code" command="claude" {
            args "code"
        }
        pane split_direction="horizontal" {
            pane name="GPU Monitor" command="nvidia-smi" {
                args "-l" "1"
            }
            pane name="Project Logs"
        }
    }
    pane size=2 borderless=true {
        plugin location="zellij:status-bar"
    }
}
KDL
fi

# ── 3. Add notification helpers to shell rc ────────────────────────
echo "--> Configuring cmux notification helpers in $SHELL_RC..."

MARKER="# -- satori-notifications --"
if grep -qF "$MARKER" "$SHELL_RC" 2>/dev/null; then
  echo "    Notification block already present, skipping."
else
  cat >> "$SHELL_RC" <<'SHELL'

# -- satori-notifications --
# Trigger cmux AI notification rings via OSC 777 sequences.
notify_cmux() {
  printf "\e]777;notify;%s;%s\a" "$1" "$2"
}
# Wraps claude code and notifies cmux when the agent exits / needs attention.
alias claude-watch='claude code; notify_cmux "Claude Code" "Agent needs attention on DGX"'
# -- end satori-notifications --
SHELL
  echo "    Added notify_cmux function and claude-watch alias."
fi

echo ""
echo "==> Remote setup complete."
echo ""
echo "Connect from your Mac with:"
echo "  mosh <DGX_HOST> -- zellij --layout satori"
