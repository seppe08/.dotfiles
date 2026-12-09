#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

has_cmd() {
  local cmd
  for cmd in "$@"; do
    if command -v "$cmd" >/dev/null 2>&1; then
      return 0
    fi
  done
  return 1
}

link_file() {
  local src="$1" dst="$2"
  local src_real

  if [[ ! -e $src && ! -L $src ]]; then
    printf 'missing: %s\n' "$src" >&2
    return 1
  fi

  src_real="$(readlink -f "$src")"

  if [[ -L $dst && $(readlink -f "$dst") == "$src_real" ]]; then
    printf 'ok: %s -> %s\n' "$dst" "$src"
    return 0
  fi

  mkdir -p "$(dirname -- "$dst")"

  if [[ -e $dst || -L $dst ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/"
    printf 'backup: %s -> %s/\n' "$dst" "$BACKUP_DIR"
  fi

  ln -s "$src" "$dst"
  printf 'linked: %s -> %s\n' "$dst" "$src"
}

if has_cmd bash; then
  link_file "$DOTFILES_DIR/bash/bashrc" "$HOME/.bashrc"
  link_file "$DOTFILES_DIR/bash/inputrc" "$HOME/.inputrc"
else
  printf 'skip: bash (not installed)\n'
fi

if has_cmd Hyprland hyprland; then
  link_file "$DOTFILES_DIR/hypr" "$CONFIG_DIR/hypr"
else
  printf 'skip: hypr (Hyprland not installed)\n'
fi

if has_cmd kitty; then
  link_file "$DOTFILES_DIR/kitty" "$CONFIG_DIR/kitty"
else
  printf 'skip: kitty (not installed)\n'
fi

if has_cmd nvim; then
  link_file "$DOTFILES_DIR/nvim" "$CONFIG_DIR/nvim"
else
  printf 'skip: nvim (not installed)\n'
fi

if has_cmd starship; then
  link_file "$DOTFILES_DIR/starship/starship.toml" "$CONFIG_DIR/starship.toml"
else
  printf 'skip: starship (not installed)\n'
fi
