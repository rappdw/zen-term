#!/usr/bin/env bash
# push-terminfo.sh — Run on your MacBook to push Ghostty terminfo to a remote host.
# Usage: ./scripts/push-terminfo.sh <DGX_HOST>
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <DGX_HOST>" >&2
  echo "  DGX_HOST can be an IP, hostname, or SSH alias." >&2
  exit 1
fi

DGX_HOST="$1"

echo "==> Pushing xterm-ghostty terminfo to $DGX_HOST..."

if ! infocmp -x xterm-ghostty &>/dev/null; then
  echo "ERROR: xterm-ghostty terminfo not found locally." >&2
  echo "Make sure cmux/Ghostty is installed and its terminfo is registered." >&2
  exit 1
fi

infocmp -x xterm-ghostty | ssh "$DGX_HOST" -- tic -x -

echo "==> Done. The DGX now recognises the Ghostty terminal type."
