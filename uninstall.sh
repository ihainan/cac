#!/usr/bin/env bash
# uninstall.sh — remove the installed cacp binary
set -eu

DEST_DIR="${CACP_INSTALL_DIR:-$HOME/.local/bin}"
DEST="$DEST_DIR/cacp"

if [[ -e "$DEST" ]]; then
    rm -f "$DEST"
    echo "removed → $DEST"
else
    echo "not installed at $DEST"
fi

if [[ -d "$HOME/.cac-proxy" ]]; then
    echo
    echo "config and Claude data remain at: $HOME/.cac-proxy/"
    echo "to remove everything:  rm -rf ~/.cac-proxy"
fi
