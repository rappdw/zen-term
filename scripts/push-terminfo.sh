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

# Ghostty / cmux may install terminfo in its app bundle rather than the
# system terminfo database. Check the common locations so infocmp can find it.
GHOSTTY_TERMINFO_DIRS=(
  "$HOME/.terminfo"
  "/Applications/Ghostty.app/Contents/Resources/terminfo"
  "/Applications/cmux.app/Contents/Resources/terminfo"
)

for dir in "${GHOSTTY_TERMINFO_DIRS[@]}"; do
  if [ -d "$dir" ]; then
    export TERMINFO_DIRS="${TERMINFO_DIRS:+$TERMINFO_DIRS:}$dir"
  fi
done

if ! infocmp -x xterm-ghostty &>/dev/null; then
  echo "ERROR: xterm-ghostty terminfo not found locally." >&2
  echo "" >&2
  echo "Searched the system terminfo database and:" >&2
  for dir in "${GHOSTTY_TERMINFO_DIRS[@]}"; do
    echo "  $dir" >&2
  done
  echo "" >&2
  echo "If Ghostty/cmux is installed elsewhere, set TERMINFO_DIRS and retry:" >&2
  echo "  TERMINFO_DIRS=/path/to/terminfo ./scripts/push-terminfo.sh $DGX_HOST" >&2
  exit 1
fi

infocmp -x xterm-ghostty | ssh "$DGX_HOST" -- tic -x -

echo "==> Done. The DGX now recognises the Ghostty terminal type."
