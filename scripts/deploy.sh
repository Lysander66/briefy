#!/usr/bin/env bash
# Deploy Briefy to remote server.
# Usage: ./scripts/deploy.sh [ssh_host]
# Prerequisite: SSH config has host (default: briefy-server) with HostName and User set.

set -e

SSH_HOST="${1:-briefy-server}"
REMOTE_APP_DIR="${REMOTE_APP_DIR:-/opt/briefy}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "Deploying to $SSH_HOST ($REMOTE_APP_DIR)..."

rsync -avz --delete \
  --exclude='.venv' \
  --exclude='__pycache__' \
  --exclude='*.pyc' \
  --exclude='.git' \
  --exclude='*.log' \
  --exclude='.cursor' \
  --exclude='temp' \
  "$PROJECT_ROOT/" "$SSH_HOST:$REMOTE_APP_DIR/"

echo "Syncing dependencies and restarting service..."
ssh "$SSH_HOST" "bash -l -c 'cd $REMOTE_APP_DIR && uv sync'"
if ssh "$SSH_HOST" "systemctl list-unit-files --type=service | grep -q '^briefy.service'"; then
  ssh "$SSH_HOST" "sudo systemctl restart briefy"
  echo "Done. Check: ssh $SSH_HOST 'sudo systemctl status briefy'"
else
  echo "Done. First-time setup: install systemd unit (see deploy/README.md), then run deploy again to start."
fi
