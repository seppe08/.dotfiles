# Ghostty Configuration

A fast, minimal Ghostty configuration with optional Omarchy live theme integration, block cursor, full shell integration, and `Ctrl+Shift` keybindings matching the Kitty setup.

## Setup

Run `./install.sh` from the repository root, or symlink manually:

```bash
ln -sfn ~/.dotfiles/ghostty ~/.config/ghostty
```

Reload running Ghostty instances anytime with `Ctrl+Shift+F5`.

## Highlights

- **Optional Omarchy theming**: `config-file = ?~/.local/state/omarchy/current/theme/ghostty.conf` loads the active Omarchy theme when present and is silently skipped on non-Omarchy systems.
- **Block cursor + full shell integration**: `shell-integration-features = no-cursor,sudo,title` enables prompt jumping and cwd inheritance while preserving `cursor-style = block`.
- **Conflict-free keybinds**: Uses `Ctrl+Shift` so `Ctrl+*`, `Alt+*`, and `Super+*` remain free for Bash, Neovim, and Hyprland.

## Keybindings

| Shortcut | Action |
| :--- | :--- |
| `Ctrl+Shift+\` / `Ctrl+Shift+-` | Vertical / horizontal split |
| `Ctrl+Shift+Alt+Enter` | New OS window |
| `Ctrl+Shift+H/J/K/L` | Focus neighboring split |
| `Ctrl+Shift+Arrow` | Resize active split |
| `Ctrl+Shift+Z` / `Ctrl+Shift+E` | Toggle split zoom / equalize splits |
| `Ctrl+Shift+W` | Close active split |
| `Ctrl+Shift+T` / `Ctrl+Shift+Q` | New tab / close tab |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
| `Ctrl+Shift+1..9` | Jump to tab 1–9 |
| `Ctrl+Shift+PageUp/PageDown` | Jump to previous / next shell prompt |
| `Ctrl+Shift+/` / `Ctrl+Shift+G` | Open scrollback / screen in `$EDITOR` |
| `Ctrl++` / `Ctrl+-` / `Ctrl+0` | Increase / decrease / reset font size |
| `Ctrl+Shift+F5` | Reload `config` |
