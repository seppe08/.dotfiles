# 50-functions.bash — High-Signal Productivity Functions

# Create a directory and immediately cd into it
mkcd() {
  [[ -n $1 ]] || { echo "Usage: mkcd <dir>" >&2; return 1; }
  mkdir -p -- "$1" && builtin cd -- "$1"
}

# Jump up N parent directories (default: 1)
up() {
  local count="${1:-1}"
  local path=""
  while (( count-- > 0 )); do
    path+="../"
  done
  builtin cd "${path:-.}" || return 1
}

# Create a timestamped backup copy of a file or directory
backup() {
  [[ -e $1 ]] || { echo "backup: '$1' not found" >&2; return 1; }
  local stamp
  printf -v stamp '%(%Y%m%d-%H%M%S)T' -1
  cp -a -- "$1" "${1%/}.bak.${stamp}"
}

# Universal archive extractor
extract() {
  [[ -f $1 ]] || { echo "extract: '$1' is not a valid file" >&2; return 1; }
  case "${1,,}" in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.xz|*.txz)   tar xJf "$1" ;;
    *.tar.zst|*.tzst) tar --zstd -xf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.xz)             unxz "$1" ;;
    *.zst)            unzstd "$1" ;;
    *.zip)            unzip "$1" ;;
    *.7z)             7z x "$1" ;;
    *.rar)            unrar x "$1" ;;
    *)                echo "extract: unsupported format '$1'" >&2; return 1 ;;
  esac
}

# Show listening ports cleanly
ports() {
  ss -tulnp 2>/dev/null || netstat -tulnp 2>/dev/null
}

# Interactive fzf helpers (only defined when fzf is installed)
if command -v fzf >/dev/null 2>&1; then
  # Fuzzy-select and kill a process
  fkill() {
    local pid
    pid=$(ps -ef | sed 1d | fzf -m --header='Select process(es) to kill' | awk '{print $2}')
    [[ -n $pid ]] && echo "$pid" | xargs kill -"${1:-9}"
  }

  # Fuzzy-switch git branch (local + remote)
  fgb() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    local branch
    branch=$(git branch --all --color=always | grep -v '/HEAD\b' |
      fzf --ansi --no-multi --preview-window 'right:55%' \
          --preview 'git log --oneline --graph --date=short --color=always --pretty="format:%C(auto)%cd %h%d %s" $(sed s/^..// <<< {} | cut -d" " -f1) -n 25' |
      sed 's/^..//' | awk '{print $1}' | sed 's#^remotes/[^/]*/##')
    [[ -n $branch ]] && git switch "$branch"
  }

  # Fuzzy-browse git commit history
  fgl() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    git log --graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" |
      fzf --ansi --no-sort --reverse --tiebreak=index --preview-window='right:55%' \
          --preview 'f() { set -- $(echo -- "$@" | grep -o "[a-f0-9]\{7,\}"); [ $# -eq 0 ] || git show --color=always $1; }; f {}'
  }

  # Interactive ripgrep -> fzf -> nvim at exact line
  if command -v rg >/dev/null 2>&1; then
    frg() {
      local selection file line
      selection=$(rg --color=always --line-number --no-heading --smart-case "${*:-}" |
        fzf --ansi --delimiter : \
            --preview 'bat --style=numbers --color=always --highlight-line {2} {1} 2>/dev/null' \
            --preview-window '+{2}/2')
      [[ -n $selection ]] || return 0
      IFS=: read -r file line _ <<< "$selection"
      "${EDITOR:-nvim}" "+${line}" "$file"
    }
  fi

  # Fuzzy-inspect environment variables
  fenv() {
    printenv | sort | fzf --preview 'echo {}' --preview-window=down:3:wrap
  }

  # Fuzzy-preview modified git files and open selected file in $EDITOR
  fgd() {
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository" >&2; return 1; }
    local file preview_cmd
    if command -v delta >/dev/null 2>&1; then
      preview_cmd='git diff --color=always -- {} | delta'
    else
      preview_cmd='git diff --color=always -- {}'
    fi
    file=$(git status --short | awk '{print $NF}' |
      fzf --preview "$preview_cmd" --preview-window='right:65%')
    [[ -n $file ]] && "${EDITOR:-nvim}" "$file"
  }
fi

# Yazi wrapper: cd into the last visited directory on exit (when yazi is installed)
if command -v yazi >/dev/null 2>&1; then
  y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [[ -n $cwd && $cwd != "$PWD" ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# Quick cheatsheet for custom functions and conflict-free keybindings
keys() {
  cat <<'EOF'
Keybindings (conflict-free):
  Alt+O        Fuzzy-find file and open in $EDITOR
  Alt+J        Interactive zoxide directory jump (zi)
  Alt+Z        Foreground suspended job (fg)
  Alt+Shift+G  Fuzzy-switch git branch (fgb)
  Ctrl+X d     Fuzzy git diff & open in $EDITOR (fgd)
  Ctrl+X ?     Show this cheatsheet (keys)
  Ctrl+R/T     fzf history / file insert (Omarchy + fzf)
  Alt+C        fzf directory cd (Omarchy + fzf)

Functions:
  mkcd <dir>   Create directory and cd into it
  up [N]       Go up N parent directories
  backup <p>   Timestamped backup copy
  extract <f>  Universal archive extractor
  fgb / fgl    Fuzzy git branch switch / commit log browser
  fgd / frg    Fuzzy git diff / ripgrep -> nvim at line
  fkill / fenv Fuzzy process killer / env inspector
  ports        Show listening TCP/UDP ports
  bench [N]    Benchmark bash startup time
EOF
}

# Desktop notification for long-running commands (>= 15s; set BASH_NOTIFY_THRESHOLD=0 to disable)
if command -v notify-send >/dev/null 2>&1; then
  _bash_notify_threshold="${BASH_NOTIFY_THRESHOLD:-15}"
  _bash_cmd_start=0

  _bash_preexec_timer() {
    _bash_cmd_start=$EPOCHSECONDS
  }

  _bash_precmd_notify() {
    local rc=$?
    if (( _bash_cmd_start > 0 && _bash_notify_threshold > 0 )); then
      local elapsed=$(( EPOCHSECONDS - _bash_cmd_start ))
      if (( elapsed >= _bash_notify_threshold )); then
        local last_cmd
        last_cmd=$(HISTTIMEFORMAT= history 1 | sed 's/^[[:space:]]*[0-9]\+[[:space:]]*//')
        local status_icon="✓"
        (( rc != 0 )) && status_icon="✗ (exit $rc)"
        notify-send -a "Bash" "Command finished in ${elapsed}s ${status_icon}" "$last_cmd" 2>/dev/null || true
      fi
    fi
    _bash_cmd_start=0
  }

  if [[ ${PS0-} != *"_bash_preexec_timer"* ]]; then
    PS0+='${| _bash_preexec_timer; }'
  fi

  if [[ ${PROMPT_COMMAND@a} == *a* ]]; then
    PROMPT_COMMAND+=("_bash_precmd_notify")
  elif [[ ${PROMPT_COMMAND:-} != *"_bash_precmd_notify"* ]]; then
    PROMPT_COMMAND="_bash_precmd_notify${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
  fi
fi

# Benchmark interactive bash startup speed
bench() {
  local runs="${1:-5}" i
  local TIMEFORMAT='%3R'
  echo "Benchmarking bash -ic exit ($runs runs):"
  for (( i = 1; i <= runs; i++ )); do
    time bash -ic exit 2>&1 | tr -d 'exit\n'
    echo "s"
  done
}
