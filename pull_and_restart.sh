#!/bin/bash

set -euo pipefail

###########################################
# CONFIGURATION
###########################################

APP_NAME="journal_project"
APP_DIR="/opt/$APP_NAME"
BRANCH="main"

###########################################
# HELPERS
###########################################

log() { echo ""; echo ">>> $*"; }

###########################################
# PULL LATEST CODE
###########################################

log "Stashing local changes..."

cd "$APP_DIR"

# Stash tracked and untracked changes
git stash push -u -m "Auto-stash before pulling latest code"

log "Pulling latest code from branch '$BRANCH'..."

# Fetch latest changes
git fetch origin

# Reset local branch to match the remote branch
git reset --hard "origin/$BRANCH"

log "Applying stashed changes..."

# Restore the stashed changes
git stash pop

log "Code update completed successfully."

###########################################
# UPDATE PYTHON DEPENDENCIES
###########################################

log "Updating Python dependencies..."

"$APP_DIR/venv/bin/pip" install --upgrade pip wheel setuptools

if [ -f "$APP_DIR/requirements.txt" ]; then
    "$APP_DIR/venv/bin/pip" install -r "$APP_DIR/requirements.txt"
fi

###########################################
# RESTART GUNICORN
###########################################

log "Restarting gunicorn service..."

sudo systemctl restart "${APP_NAME}"

###########################################
# RELOAD NGINX
###########################################

log "Testing and reloading nginx..."

sudo nginx -t
sudo systemctl reload nginx

###########################################
# STATUS
###########################################

echo ""
echo "======================================"
echo "Redeploy Complete"
echo "======================================"
echo ""
echo "Service status:"
sudo systemctl status "${APP_NAME}" --no-pager
echo ""
echo "Nginx status:"
sudo systemctl status nginx --no-pager