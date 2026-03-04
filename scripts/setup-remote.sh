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

# ── 2. Deploy Satori Zellij layouts ───────────────────────────────
echo "--> Installing Satori layouts to $ZELLIJ_LAYOUT_DIR/..."
mkdir -p "$ZELLIJ_LAYOUT_DIR"

LAYOUT_DIR="$(cd "$(dirname "$0")/.." && pwd)/layouts"
LAYOUT_COUNT=0

for layout_file in "$LAYOUT_DIR"/satori*.kdl; do
  if [ -f "$layout_file" ]; then
    cp "$layout_file" "$ZELLIJ_LAYOUT_DIR/"
    echo "    Installed: $(basename "$layout_file")"
    LAYOUT_COUNT=$((LAYOUT_COUNT + 1))
  fi
done

if [ "$LAYOUT_COUNT" -eq 0 ]; then
  echo "    WARNING: No layout files found in $LAYOUT_DIR. Writing default inline." >&2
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
  printf "\e]777;notify;%s;%s\a" "${1:-Satori}" "${2:-}"
}

# Set the Zellij pane name to reflect current agent status.
# Usage: satori_status "working" | "waiting" | "done" | "error"
satori_status() {
  local status="${1:-}"
  local label="${2:-Claude Code}"
  case "$status" in
    working) printf "\e]0;⟳ %s\a" "$label" ;;
    waiting) printf "\e]0;◉ %s\a" "$label" ;;
    done)    printf "\e]0;✓ %s\a" "$label" ;;
    error)   printf "\e]0;✗ %s\a" "$label" ;;
    *)       printf "\e]0;%s\a" "$label" ;;
  esac
}

# Wraps claude code: sets status indicators and notifies cmux on exit.
claude-watch() {
  satori_status working "Claude Code"
  claude code "$@"
  local exit_code=$?
  if [ $exit_code -eq 0 ]; then
    satori_status done "Claude Code"
    notify_cmux "Claude Code" "Agent finished successfully"
  else
    satori_status error "Claude Code"
    notify_cmux "Claude Code" "Agent needs attention (exit $exit_code)"
  fi
  return $exit_code
}
# -- end satori-notifications --
SHELL
  echo "    Added notify_cmux function and claude-watch alias."
fi

echo ""
echo "==> Remote setup complete."
echo ""
echo "Connect from your Mac with:"
echo "  mosh <DGX_HOST> -- zellij --layout satori"
