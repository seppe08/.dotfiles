#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link_file() {
  local src="$1" dst="$2"
  if [[ -L $dst && $(readlink -f "$dst") == "$src" ]]; then
    printf 'ok: %s -> %s\n' "$dst" "$src"
    return 0
  fi
  if [[ -e $dst || -L $dst ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/"
    printf 'backup: %s -> %s/\n' "$dst" "$BACKUP_DIR"
  fi
  ln -s "$src" "$dst"
  printf 'linked: %s -> %s\n' "$dst" "$src"
}

link_file "$DOTFILES_DIR/bash/bashrc" "$HOME/.bashrc"
link_file "$DOTFILES_DIR/bash/inputrc" "$HOME/.inputrc"
