# Handy shell functions

# Create a directory and cd into it
mkcd() {
    mkdir -p -- "$1" && cd -- "$1" || return
}

# Jump up N directories (default: 1)
up() {
    local count="${1:-1}"
    local target=""
    local i
    for ((i = 0; i < count; i++)); do
        target+="../"
    done
    cd -- "$target" || return
}

# Universal archive extractor
extract() {
    if [ ! -f "$1" ]; then
        printf "extract: '%s' is not a valid file\n" "$1" >&2
        return 1
    fi
    case "$1" in
        *.tar.bz2) tar xjf "$1" ;;
        *.tar.gz)  tar xzf "$1" ;;
        *.tar.xz)  tar xJf "$1" ;;
        *.tar.zst) tar --zstd -xf "$1" ;;
        *.tar)     tar xf "$1" ;;
        *.tbz2)    tar xjf "$1" ;;
        *.tgz)     tar xzf "$1" ;;
        *.bz2)     bunzip2 "$1" ;;
        *.gz)      gunzip "$1" ;;
        *.xz)      unxz "$1" ;;
        *.zst)     unzstd "$1" ;;
        *.zip)     unzip "$1" ;;
        *.7z)      7z x "$1" ;;
        *.rar)     unrar x "$1" ;;
        *)         printf "extract: unsupported archive format '%s'\n" "$1" >&2; return 1 ;;
    esac
}

# Fuzzy-find a file with fd + fzf and open it in $EDITOR
ff() {
    if ! command -v fzf >/dev/null 2>&1; then
        printf "ff: fzf is not installed\n" >&2
        return 1
    fi
    local file
    file="$(fzf --preview 'bat --style=numbers --color=always --line-range :200 {} 2>/dev/null || cat {}')" || return
    [ -n "$file" ] && "${EDITOR:-vi}" -- "$file"
}
