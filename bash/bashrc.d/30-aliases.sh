# Aliases

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# Listing
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh --color=auto --group-directories-first'
alias la='ls -lAh --color=auto --group-directories-first'
alias l='ls -CF --color=auto --group-directories-first'

# Search colors
alias grep='grep --color=auto'
alias egrep='grep -E --color=auto'
alias fgrep='grep -F --color=auto'

# Safer file operations
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -I'
alias mkdir='mkdir -p'

# Modern tools (already installed)
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
    alias rcat='/usr/bin/cat'
fi

# Editor shortcuts
if command -v nvim >/dev/null 2>&1; then
    alias v='nvim'
    alias n='nvim'
fi

# Git shortcuts
if command -v git >/dev/null 2>&1; then
    alias g='git'
    alias gs='git status -sb'
    alias ga='git add'
    alias gc='git commit'
    alias gp='git push'
    alias gl='git log --oneline --graph --decorate -n 20'
    alias gd='git diff'
    alias gco='git checkout'
fi

# Utilities
alias reload='source "$HOME/.bashrc"'
alias path='printf "%s\n" "${PATH//:/$'\''\n'\''}"'
alias df='df -h'
alias free='free -h'
