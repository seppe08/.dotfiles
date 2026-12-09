# 00-env.bash — Environment, XDG paths, PATH hygiene, pager & tool defaults

# XDG Base Directories
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Pure-bash PATH helpers (zero subshell forks)
path_prepend() {
  local dir="${1%/}"
  [[ -d $dir ]] || return 0
  case ":$PATH:" in
    *":$dir:"*) ;;
    *) export PATH="$dir${PATH:+:$PATH}" ;;
  esac
}

path_append() {
  local dir="${1%/}"
  [[ -d $dir ]] || return 0
  case ":$PATH:" in
    *":$dir:"*) ;;
    *) export PATH="${PATH:+$PATH:}$dir" ;;
  esac
}

path_dedupe() {
  local -A _seen=()
  local -a _parts=() _out=()
  local IFS=':' p
  read -ra _parts <<< "$PATH"
  for p in "${_parts[@]}"; do
    [[ -n $p && -z ${_seen[$p]:-} ]] || continue
    _seen[$p]=1
    _out+=("$p")
  done
  PATH="${_out[*]}"
  export PATH
}

# Common user bin directories
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/bin"
path_append "$HOME/.cargo/bin"
path_append "$HOME/go/bin"
path_dedupe

# Preferred editor & pager
if command -v nvim >/dev/null 2>&1; then
  export EDITOR="${EDITOR:-nvim}"
  export VISUAL="${VISUAL:-nvim}"
fi

# Clean, fast, colored less
export LESS="-R -F -X -i -M -W -z-4"
export LESSHISTFILE="${XDG_STATE_HOME}/less/history"

# Ripgrep config (only if present) & bat theme
[[ -r "${XDG_CONFIG_HOME}/ripgrep/config" ]] && export RIPGREP_CONFIG_PATH="${XDG_CONFIG_HOME}/ripgrep/config"
export BAT_THEME="${BAT_THEME:-ansi}"
export BAT_STYLE="${BAT_STYLE:-numbers,changes,header}"

# Man pages via bat (if available)
if command -v bat >/dev/null 2>&1; then
  export MANROFFOPT="-c"
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# Clean xtrace prefix when debugging scripts with `bash -x`
export PS4='+ ${BASH_SOURCE##*/}:${LINENO}: '
