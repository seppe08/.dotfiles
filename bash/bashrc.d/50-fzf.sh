# fzf configuration (cached init for fast startup)

if command -v fzf >/dev/null 2>&1; then
    _fzf_bin="$(command -v fzf)"
    _fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/fzf-init.bash"
    if [ ! -s "$_fzf_cache" ] || [ "$_fzf_bin" -nt "$_fzf_cache" ]; then
        mkdir -p "$(dirname "$_fzf_cache")"
        fzf --bash > "$_fzf_cache" 2>/dev/null
    fi
    [ -s "$_fzf_cache" ] && . "$_fzf_cache"
    unset _fzf_bin _fzf_cache

    # Use fd if available (faster & respects .gitignore)
    if command -v fd >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
    fi

    # Rosé Pine (default dark) theme + clean layout
    export FZF_DEFAULT_OPTS="\
--height=40% --layout=reverse --border=rounded --info=inline-right \
--color=fg:#908caa,bg:#191724,hl:#ebbcba \
--color=fg+:#e0def4,bg+:#26233a,hl+:#ebbcba \
--color=border:#403d52,header:#31748f,gutter:#191724 \
--color=spinner:#f6c177,info:#9ccfd8 \
--color=pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"

    if command -v bat >/dev/null 2>&1; then
        export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :200 {} 2>/dev/null'"
    fi
fi
