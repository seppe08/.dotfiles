# Dotfiles

Personal dotfiles covering **Bash**, **Ghostty**, **Hyprland**, **Kitty**, **Neovim**, and **Starship**. Works standalone on any Linux distribution and automatically enables [Omarchy](https://omarchy.org/)-specific configuration when Omarchy OS is installed.

## Structure

```text
.dotfiles/
├── install.sh              # Conditional, idempotent symlink installer
├── bash/                   # Modular Bash 5.3+ & Readline configuration
│   ├── bashrc              # Minimal loader
│   ├── inputrc             # Readline bindings & completion polish
│   ├── conf.d/             # Numbered config modules (00-env .. 90-keybindings)
│   └── README.md
├── ghostty/                # Ghostty terminal configuration
│   ├── config
│   ├── keybinds.conf
│   └── README.md
├── gnome/                  # GNOME Shell extensions (GNOME desktop only)
│   └── extensions/
│       └── center-windows@local/
├── hypr/                   # Omarchy Lua-based Hyprland configuration
│   ├── hyprland.lua        # Entry point (bootstraps Omarchy defaults + overrides)
│   ├── autostart.lua
│   ├── bindings.lua
│   ├── input.lua
│   ├── looknfeel.lua
│   ├── monitors.lua
│   ├── hyprsunset.conf
│   └── xdph.conf
├── kitty/                  # Kitty terminal configuration (0.51+)
│   ├── kitty.conf
│   ├── keybinds.conf
│   └── README.md
├── nvim/                   # LazyVim-based Neovim configuration
│   ├── init.lua
│   ├── lua/config/
│   ├── lua/plugins/
│   ├── plugin/after/
│   └── README.md
└── starship/               # Starship prompt configuration
    └── starship.toml
```

## Installation

Clone the repository to `~/.dotfiles` and run `install.sh`:

```bash
git clone https://github.com/seppe08/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

### How `install.sh` Works

- **Conditional symlinking**: Each configuration is linked only if its corresponding program is installed (`command -v`):
  - `bash` -> `~/.bashrc`, `~/.inputrc`
  - `ghostty` -> `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty`
  - `gnome` (GNOME desktop only) -> `${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/center-windows@local`
  - `Hyprland` / `hyprland` (Omarchy OS only) -> `${XDG_CONFIG_HOME:-$HOME/.config}/hypr`
  - `kitty` -> `${XDG_CONFIG_HOME:-$HOME/.config}/kitty`
  - `nvim` -> `${XDG_CONFIG_HOME:-$HOME/.config}/nvim`
  - `starship` -> `${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml`
- **Safe backups**: Existing files, directories, or conflicting symlinks at a target path are moved to `~/.dotfiles-backup/<YYYYMMDD-HHMMSS>/` before creating the new symlink.
- **Idempotent**: Re-running `./install.sh` skips already-correct symlinks (`ok: ...`) and missing tools (`skip: ...`).

## Configurations

### Bash (`bash/`)

A fast, modular Bash configuration where `~/.bashrc` acts purely as a loader for `conf.d/` modules, Omarchy defaults, and Readline (`inputrc`).

- **Modules**: Environment & XDG paths (`00-env.bash`), shell options (`10-options.bash`), 100k-line XDG history (`20-history.bash`), `fzf`/`starship`/`zoxide`/`mise` setup (`30-tools.bash`), aliases (`40-aliases.bash`), helper functions (`50-functions.bash`), lazy completions (`60-completions.bash`), and keybindings (`90-keybindings.bash`).
- **Local overrides**: Machine-specific settings can be placed in `~/.config/bash/local.bash` or `~/.bashrc.local`.
- See [bash/README.md](bash/README.md) for full details.

### Ghostty (`ghostty/`)

Ghostty configuration (`ghostty/config`) with optional Omarchy live theming (`config-file = ?~/.local/state/omarchy/current/theme/ghostty.conf`), `GoogleSansCode Nerd Font`, block cursor, `shell-integration-features = no-cursor,sudo,title`, and `Ctrl+Shift` keybindings in `keybinds.conf` matching the Kitty layout.

- See [ghostty/README.md](ghostty/README.md) for the full keybinding table.

### Hyprland (`hypr/`)

Omarchy Lua-based Hyprland configuration (`hyprland.lua` loads `/usr/share/omarchy/default/hypr/bootstrap.lua`, `default.hypr.omarchy`, personal overrides in `hypr/{monitors,input,bindings,looknfeel,autostart}.lua`, and `default.hypr.toggles`), alongside `hyprsunset.conf` and `xdph.conf`.

### Kitty (`kitty/`)

Modern Kitty configuration (`0.51+`) with Omarchy live theming (`~/.local/state/omarchy/current/theme/kitty.conf`), low-latency Wayland rendering, block cursor with subtle trail, full shell integration (`enabled no-cursor`), `kitty-scrollback.nvim` integration, and `Ctrl+Shift` (`kitty_mod`) keybindings in `keybinds.conf`.

- See [kitty/README.md](kitty/README.md) for the full keybinding table.

### Neovim (`nvim/`)

[LazyVim](https://www.lazyvim.org/)-based Neovim setup with custom options, keymaps, autocmds, transparency (`plugin/after/transparency.lua`), Omarchy live theme hot-reload (`lua/plugins/omarchy-theme-hotreload.lua`), and `lua/plugins/theme.lua` symlinked to `~/.local/state/omarchy/current/theme/neovim.lua`.

- See [nvim/README.md](nvim/README.md).

### Starship (`starship/`)

Minimal prompt (`starship/starship.toml`) using standard ANSI colors so it automatically adapts to the active Omarchy theme. Displays username/SSH host, container/sudo indicators, directory, git status/branch/state, language toolchains (`rust`, `golang`, `nodejs`, `python`), jobs, command duration, and exit status.

## Verification

Run `./install.sh` to verify all symlinks, and optionally validate individual configs:

```bash
./install.sh
bash -ic 'exit 0'
hyprctl configerrors
kitty +runpy 'from kitty.config import load_config; load_config()'
nvim --headless "+qa"
starship print-config > /dev/null
```
