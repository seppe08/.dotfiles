# 90-keybindings.bash — Conflict-Free Interactive Keybindings
# Avoids Readline defaults (\C-f, \C-g, \er, \eg, \C-xg), fzf (\C-r, \C-t, \ec, \C-z), and tmux (\C-b).

# Alt-Z: Foreground the most recent suspended job (e.g. nvim suspended with Ctrl-Z)
_bash_fg_resume() {
  if [[ -n $(jobs -p 2>/dev/null) ]]; then
    READLINE_LINE="fg"
    READLINE_POINT=2
  fi
}
bind -x '"\ez": _bash_fg_resume'

# Ctrl-X ?: Print quick cheatsheet of custom functions and keybindings
bind -x '"\C-x?": keys'

if command -v fzf >/dev/null 2>&1; then
  # Alt-O: Fuzzy-find a file and open it in $EDITOR
  _fzf_open_file() {
    local file
    file=$(eval "${FZF_DEFAULT_COMMAND:-fd --type f}" 2>/dev/null | fzf)
    if [[ -n $file ]]; then
      READLINE_LINE="${EDITOR:-nvim} $(printf '%q' "$file")"
      READLINE_POINT=${#READLINE_LINE}
    fi
  }
  bind -x '"\eo": _fzf_open_file'

  # Alt-Shift-G: Fuzzy-switch git branch
  bind -x '"\eG": fgb'

  # Ctrl-X d: Fuzzy git diff & open in $EDITOR
  bind -x '"\C-xd": fgd'
fi

# Alt-J: Interactive zoxide directory jump (zi)
if declare -F __zoxide_zi >/dev/null 2>&1; then
  bind -x '"\ej": zi'
fi
