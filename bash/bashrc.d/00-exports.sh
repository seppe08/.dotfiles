# Environment variables & deduplicated PATH

_path_prepend() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1:$PATH" ;;
    esac
}

# Preserve user-local bins (including Antigravity CLI and opencode)
_path_prepend "$HOME/bin"
_path_prepend "$HOME/.opencode/bin"
_path_prepend "$HOME/.local/bin"
export PATH
unset -f _path_prepend

# Default editor
if command -v nvim >/dev/null 2>&1; then
    export EDITOR="nvim"
    export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
    export EDITOR="vim"
    export VISUAL="vim"
fi

# Crisp pager
export PAGER="less"
export LESS="-RFX"

# Colorized man pages using bat (already installed)
if command -v bat >/dev/null 2>&1; then
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT="-c"
fi
