# 60-completions.bash — Lazy Bash Completions

# Lazy-load bash-completion on first Tab if not already wired by Omarchy
if [[ ! -v BASH_COMPLETION_VERSINFO ]] && ! complete -p -D >/dev/null 2>&1; then
  if [[ -r /usr/share/bash-completion/bash_completion ]]; then
    _dotfiles_lazy_completion() {
      complete -r -D 2>/dev/null || true
      unset -f _dotfiles_lazy_completion
      source /usr/share/bash-completion/bash_completion
      if declare -F _completion_loader >/dev/null; then
        _completion_loader "$1"
      fi
      return 124
    }
    complete -D -F _dotfiles_lazy_completion
  fi
fi

# Lightweight alias completion wiring (waits for lazy completion to load _git/_systemctl)
_dotfiles_wire_completion() {
  local alias_name="$1" target_cmd="$2" loader_fn="$3"
  if declare -F "$loader_fn" >/dev/null 2>&1; then
    complete -o bashdefault -o default -o nospace -F "$loader_fn" "$alias_name"
  elif declare -F _completion_loader >/dev/null 2>&1; then
    _completion_loader "$target_cmd" 2>/dev/null || true
    declare -F "$loader_fn" >/dev/null 2>&1 && complete -o bashdefault -o default -o nospace -F "$loader_fn" "$alias_name"
  fi
}

# Attach git completion to `g` if git completion is already available
if declare -F __git_wrap__git_main >/dev/null 2>&1; then
  complete -o bashdefault -o default -o nospace -F __git_wrap__git_main g
fi
unset -f _dotfiles_wire_completion
