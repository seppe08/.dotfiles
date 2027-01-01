# Prompt configuration (Starship with cached init, fast built-in fallback)

if command -v starship >/dev/null 2>&1; then
    _starship_bin="$(command -v starship)"
    _starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship-init.bash"
    if [ ! -s "$_starship_cache" ] || [ "$_starship_bin" -nt "$_starship_cache" ]; then
        mkdir -p "$(dirname "$_starship_cache")"
        starship init bash --print-full-init > "$_starship_cache" 2>/dev/null
    fi
    [ -s "$_starship_cache" ] && . "$_starship_cache"
    unset _starship_bin _starship_cache
else
    # Fast built-in Rosé Pine-tinted fallback prompt until starship is installed
    _rp_prompt() {
        local exit_code=$?
        local branch=""
        local host=""
        if [ -n "${SSH_CONNECTION:-}" ]; then
            host="\[\e[38;2;246;193;119m\]\u@\h\[\e[0m\] "
        fi
        if command -v git >/dev/null 2>&1; then
            branch="$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)"
            [ -n "$branch" ] && branch=" \[\e[38;2;196;167;231m\]$branch\[\e[0m\]"
        fi
        local sym_color="\[\e[38;2;156;207;216m\]" # foam
        [ "$exit_code" -ne 0 ] && sym_color="\[\e[38;2;235;111;146m\]" # love
        PS1="${host}\[\e[38;2;156;207;216m\]\w\[\e[0m\]${branch} ${sym_color}>>\[\e[0m\] "
    }
    PROMPT_COMMAND="_rp_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
