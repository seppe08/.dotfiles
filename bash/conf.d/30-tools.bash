# 30-tools.bash — Fast, Cached Integrations (fzf, zoxide, starship, mise, dircolors)

# Fallback LS_COLORS if not already populated
if [[ -z ${LS_COLORS:-} ]] && command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi

# ── fzf: Modern fuzzy finder with fd + bat/eza previews ──────────────────────
if command -v fzf >/dev/null 2>&1; then
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
  fi

  # Sleek cyan-accented palette matching Starship prompt
  export FZF_DEFAULT_OPTS="
    --height=55%
    --layout=reverse
    --border=rounded
    --info=inline-right
    --prompt='❯ '
    --pointer='▶'
    --marker='✓'
    --color=fg:#cad3f5,bg:-1,hl:#7dc4e4
    --color=fg+:#ffffff,bg+:#24273a,hl+:#8bd5ca
    --color=info:#8087a2,prompt:#7dc4e4,pointer:#8bd5ca
    --color=marker:#a6da95,spinner:#8bd5ca,header:#8087a2
    --color=border:#494d64
    --bind='ctrl-/:toggle-preview'
    --bind='ctrl-d:preview-half-page-down,ctrl-u:preview-half-page-up'
  "

  if command -v bat >/dev/null 2>&1; then
    export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :300 {} 2>/dev/null || cat {}'"
  fi

  if command -v eza >/dev/null 2>&1; then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=auto {} 2>/dev/null'"
  fi

  # Source key-bindings only if not already loaded by Omarchy
  if ! declare -F __fzf_history__ >/dev/null 2>&1; then
    for _fzf_kb in \
      /usr/share/fzf/key-bindings.bash \
      /usr/share/fzf/shell/key-bindings.bash \
      /usr/share/doc/fzf/examples/key-bindings.bash
    do
      if [[ -r $_fzf_kb ]]; then
        source "$_fzf_kb"
        break
      fi
    done
    unset _fzf_kb
  fi
fi

# ── Cached tool init helper (fallback when Omarchy isn't managing them) ─────
_bash_cached_init() {
  local name="$1" bin="$2"
  shift 2
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/bash-init"
  local cache="$cache_dir/$name.bash"

  if [[ ! -s $cache || $bin -nt $cache ]]; then
    mkdir -p "$cache_dir" 2>/dev/null || return 1
    "$bin" "$@" >"${cache}.tmp" 2>/dev/null && mv -f "${cache}.tmp" "$cache" || {
      rm -f "${cache}.tmp"
      return 1
    }
  fi
  source "$cache"
}

if ! declare -F starship_preexec >/dev/null 2>&1 && command -v starship >/dev/null 2>&1; then
  _bash_cached_init starship "$(type -P starship)" init bash --print-full-init
fi

if ! declare -F __zoxide_z >/dev/null 2>&1 && command -v zoxide >/dev/null 2>&1; then
  _bash_cached_init zoxide "$(type -P zoxide)" init bash
fi

if ! declare -F mise >/dev/null 2>&1 && command -v mise >/dev/null 2>&1; then
  _bash_cached_init mise "$(type -P mise)" activate bash
fi

if ! declare -F _atuin_precmd >/dev/null 2>&1 && command -v atuin >/dev/null 2>&1; then
  _bash_cached_init atuin "$(type -P atuin)" init bash --disable-up-arrow
fi

if ! declare -F _direnv_hook >/dev/null 2>&1 && command -v direnv >/dev/null 2>&1; then
  _bash_cached_init direnv "$(type -P direnv)" hook bash
fi

unset -f _bash_cached_init
