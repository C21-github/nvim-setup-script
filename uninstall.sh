#!/usr/bin/env bash
# Undo install.sh: remove symlinked configs (restoring the newest backups),
# and everything recorded in the manifest. System packages are left alone.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$HOME/.local/share/dotfiles-manifest"

unlink_cfg() { # <dest>
  local dest=$1 bak
  if [ -L "$dest" ] && [[ "$(readlink "$dest")" == "$DOTFILES"* ]]; then
    rm "$dest"; echo "removed $dest"
    bak=$(ls -d "$dest".bak.* 2>/dev/null | sort | tail -n1 || true)
    if [ -n "$bak" ]; then mv "$bak" "$dest"; echo "restored $bak -> $dest"; fi
  fi
}
unlink_cfg "$HOME/.config/nvim"
unlink_cfg "$HOME/.tmux.conf"
unlink_cfg "$HOME/.zshrc"

if [ -f "$MANIFEST" ]; then
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "$p" in "$HOME"/*) ;; *) echo "skipping non-home path: $p"; continue ;; esac
    if [ -e "$p" ] || [ -L "$p" ]; then rm -rf -- "$p"; echo "removed $p"; fi
  done <"$MANIFEST"
  rm -f "$MANIFEST"
fi
command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
echo "Done. (Default shell, if changed, can be reset with: chsh -s /bin/bash)"
