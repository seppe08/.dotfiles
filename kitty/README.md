# Modern Kitty Configuration

A fast, polished Kitty (`0.51+`) configuration integrated with Omarchy's live theme system, Neovim, and Bash shell integration.

## Setup

Symlink into `~/.config/kitty`:

```bash
ln -sfn ~/.dotfiles/kitty ~/.config/kitty
```

Reload running Kitty instances anytime with `Ctrl+Shift+F5` or `omarchy restart terminal`.

## Highlights

- **Block cursor + full shell integration**: `shell_integration enabled no-cursor` enables prompt jumping, last-command output viewing, cwd inheritance, and smart close confirmation while keeping `cursor_shape block` (`hollow` when unfocused) with a subtle `cursor_trail`.
- **Low-latency rendering**: `repaint_delay 6`, `input_delay 1`, `sync_to_monitor yes`.
- **Conflict-free keybinds**: Uses `Ctrl+Shift` (`kitty_mod`) so `Ctrl+*`, `Alt+*`, and `Super+*` remain free for Bash (`Ctrl+F`, `Ctrl+G`, `Alt+R`), Neovim, and Hyprland.

## Keybindings (`kitty_mod = Ctrl+Shift`)

| Shortcut | Action |
| :--- | :--- |
| `Ctrl+Shift+\` / `Ctrl+Shift+-` | Vertical / horizontal split (cwd) |
| `Ctrl+Shift+Alt+Enter` | New OS window (cwd) |
| `Ctrl+Shift+H/J/K/L` | Focus neighboring split |
| `Ctrl+Shift+Z` | Toggle split zoom (`stack` layout) |
| `Ctrl+Shift+R` | Interactive split resize mode |
| `Ctrl+Shift+S` | Cycle layouts |
| `Ctrl+Shift+B` | Broadcast input to splits (`Ctrl+Esc` to exit) |
| `Ctrl+Shift+W` | Close active split |
| `Ctrl+Shift+T` / `Ctrl+Shift+Q` | New tab (cwd) / close tab |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab |
| `Ctrl+Shift+1..9` | Jump to tab 1–9 |
| `Ctrl+Shift+PageUp/PageDown` | Jump to previous / next shell prompt |
| `Ctrl+Shift+G` | Open last command output in Neovim (`kitty-scrollback.nvim`) |
| `Ctrl+Shift+/` | Open full scrollback in Neovim (`kitty-scrollback.nvim`) |
| `Ctrl+Shift+Alt+F` | Fuzzy-search scrollback with `fzf` (copies selection) |
| `Ctrl+Shift+E` / `Ctrl+Shift+F` | URL hints / file path hints |
| `Ctrl+Shift+Y` / `Ctrl+Shift+X` | Copy git hash / full line via hints |
| `Ctrl+Shift+I` | Unicode / Nerd Font symbol picker |
| `Ctrl++` / `Ctrl+-` / `Ctrl+0` | Increase / decrease / reset font size |
| `Ctrl+Shift+F5` | Live-reload `kitty.conf` |
