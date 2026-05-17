#!/usr/bin/env bash
# install.sh — copy bin/cacp into $CACP_INSTALL_DIR (default ~/.local/bin)
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
SRC="$HERE/bin/cacp"
DEST_DIR="${CACP_INSTALL_DIR:-$HOME/.local/bin}"
DEST="$DEST_DIR/cacp"

[[ -f "$SRC" ]] || { echo "error: $SRC not found" >&2; exit 1; }

mkdir -p "$DEST_DIR"
cp -f "$SRC" "$DEST"
chmod +x "$DEST"
echo "installed → $DEST"

case ":$PATH:" in
    *:"$DEST_DIR":*)
        ;;
    *)
        echo
        echo "warning: $DEST_DIR is not on your PATH."
        echo "add this to your shell rc (e.g. ~/.zshrc or ~/.bashrc):"
        echo "  export PATH=\"$DEST_DIR:\$PATH\""
        ;;
esac

echo
echo "next:"
echo "  cacp init      # configure your HTTP proxy"
echo "  cacp           # start Claude Code"
