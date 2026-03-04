#!/usr/bin/env bash
# deploy-remote.sh — Run on your MacBook to deploy and execute the remote
#                    setup on a DGX host over SSH.
# Usage: ./scripts/deploy-remote.sh <DGX_HOST>
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <DGX_HOST>" >&2
  echo "  DGX_HOST can be an IP, hostname, or SSH alias." >&2
  exit 1
fi

DGX_HOST="$1"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE_TMP="/tmp/satori-setup"

echo "==> Deploying Satori remote setup to $DGX_HOST..."

# ── 1. Create staging directory and copy files in one shot ─────────
echo "--> Copying files to $DGX_HOST:$REMOTE_TMP..."
ssh "$DGX_HOST" "mkdir -p $REMOTE_TMP/layouts $REMOTE_TMP/scripts"
scp -q \
  "$REPO_ROOT"/layouts/satori*.kdl \
  "$REPO_ROOT/scripts/setup-remote.sh" \
  "$DGX_HOST:$REMOTE_TMP/"

# ── 2. Run setup-remote.sh on the DGX ─────────────────────────────
# Move files into the expected directory structure, then execute.
# Use -tt to force a TTY so sudo password prompts work.
echo "--> Running setup-remote.sh on $DGX_HOST..."
ssh -tt "$DGX_HOST" <<REMOTE
  set -e
  mv $REMOTE_TMP/satori.kdl $REMOTE_TMP/layouts/
  mv $REMOTE_TMP/setup-remote.sh $REMOTE_TMP/scripts/
  cd $REMOTE_TMP && bash scripts/setup-remote.sh
  rm -rf $REMOTE_TMP
  exit
REMOTE

echo ""
echo "==> Done. Connect with:"
echo "     mosh $DGX_HOST -- zellij --layout satori"
