#!/usr/bin/env bash
# setup-local.sh — Run on your MacBook to install cmux + mosh and configure Ghostty.
set -euo pipefail

GHOSTTY_CONFIG="$HOME/.config/ghostty/config"

echo "==> Phase 1: Local MacBook Setup"

# ── 1. Homebrew check ──────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  echo "ERROR: Homebrew is required. Install from https://brew.sh" >&2
  exit 1
fi

# ── 2. Install cmux ────────────────────────────────────────────────
echo "--> Installing cmux (Ghostty-based AI terminal)..."
brew tap manaflow-ai/cmux
brew install --cask cmux

# ── 3. Install mosh ────────────────────────────────────────────────
echo "--> Installing mosh..."
brew install mosh

# ── 4. Configure Ghostty ───────────────────────────────────────────
echo "--> Configuring Ghostty at $GHOSTTY_CONFIG..."
mkdir -p "$(dirname "$GHOSTTY_CONFIG")"

REQUIRED_LINES=(
  "shell-integration-features = sudo,ssh-terminfo,ssh-env"
  "terminfo-graphical = true"
)

for line in "${REQUIRED_LINES[@]}"; do
  if [ -f "$GHOSTTY_CONFIG" ] && grep -qF "$line" "$GHOSTTY_CONFIG"; then
    echo "    Already present: $line"
  else
    echo "$line" >> "$GHOSTTY_CONFIG"
    echo "    Added: $line"
  fi
done

echo ""
echo "==> Local setup complete."
echo ""
echo "Next steps:"
echo "  1. Push Ghostty terminfo to your DGX:"
echo "       ./scripts/push-terminfo.sh <DGX_HOST>"
echo "  2. Deploy and run the remote setup on the DGX (from this Mac):"
echo "       ./scripts/deploy-remote.sh <DGX_HOST>"
echo "  3. Connect:"
echo "       mosh <DGX_HOST> -- zellij --layout satori"
