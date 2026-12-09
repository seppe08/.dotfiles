# Modular Bash Configuration

A fast, modular, modern Bash 5.3+ configuration designed to keep `~/.bashrc` strictly as a minimal loader.

## Structure

- `~/.bashrc` (symlinked to `bashrc`) — Pure loader only; explicitly sources each separate module below.
- `inputrc` — Readline enhancements (prefix history search, colored completion, bracketed paste, Ctrl+Arrow word navigation).
- `conf.d/00-env.bash` — XDG base directories, zero-fork `PATH` helpers/deduplication, `EDITOR`/`LESS`/`BAT`/`MANPAGER`.
- `conf.d/10-options.bash` — Modern `shopt` ergonomics (`autocd`, `cdspell`, `dirspell`, `globstar`, `extglob`, `histverify`, `stty -ixon`).
- `conf.d/20-history.bash` — 100k-line XDG history with deduplication, timestamps, and safe `PROMPT_COMMAND` sync.
- `conf.d/30-tools.bash` — Sleek `fzf` theme + `fd`/`bat`/`eza` previews, plus cached fallbacks for `starship`, `zoxide`, and `mise`.
- `conf.d/40-aliases.bash` — `eza`, `bat`, `fd`, `rg`, safe `cp`/`mv`/`rm`, git, pacman, and systemd shortcuts.
- `conf.d/50-functions.bash` — `mkcd`, `up`, `backup`, `extract`, `ports`, `fkill`, `fgb`, `fgl`, `fgd`, `frg`, `fenv`, `y`, `keys`, `bench`, and long-command desktop notifications.
- `conf.d/60-completions.bash` — Lazy-loaded `bash-completion` and alias completions.
- `conf.d/90-keybindings.bash` — Conflict-free bindings: `Alt+O` (fuzzy open in `$EDITOR`), `Alt+J` (`zoxide` jump), `Alt+Z` (`fg` resume), `Alt+Shift+G` (fuzzy git branch), `Ctrl+X d` (fuzzy git diff), `Ctrl+X ?` (`keys` cheatsheet).

## Local Overrides

Machine-specific or private settings can live in:
- `~/.config/bash/local.bash`
- `~/.bashrc.local`
