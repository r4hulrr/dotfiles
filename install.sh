#!/usr/bin/env bash
# Symlink these dotfiles into place. Existing files are moved to *.bak first.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak"; echo "backed up $2 -> $2.bak"; fi
  mkdir -p "$(dirname "$2")"
  ln -sfn "$1" "$2"; echo "linked $2"
}
link "$DIR/nvim"      "$HOME/.config/nvim"
link "$DIR/tmux.conf" "$HOME/.tmux.conf"
echo "done. open nvim once to let lazy.nvim install plugins."
