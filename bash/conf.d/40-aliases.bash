# 40-aliases.bash — Clean, Modern CLI Aliases

# ── File Listing (eza) ────────────────────────────────────────────────────────
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -lh --group-directories-first --icons=auto --git'
  alias la='eza -lah --group-directories-first --icons=auto --git'
  alias lsa='la'
  alias lt='eza --tree --level=2 --long --icons=auto --git'
  alias lta='eza --tree --level=3 -a --icons=auto --git'
else
  alias ls='ls --color=auto --group-directories-first'
  alias ll='ls -lh --color=auto'
  alias la='ls -lah --color=auto'
fi

# ── Modern Replacements ───────────────────────────────────────────────────────
if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never'
  alias catp='bat'
fi

command -v fd >/dev/null 2>&1 && alias find='fd'
alias grep='grep --color=auto'

# Safer file operations (prompt on overwrite/multi-delete)
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -I'
alias mkdir='mkdir -pv'

# Human-readable system checks
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ip='ip -color=auto'
alias diff='diff --color=auto'

# Quick directory jumps
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'

# ── Git Shortcuts ─────────────────────────────────────────────────────────────
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gsw='git switch'
alias gb='git branch -vv'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -n 20'
alias gla='git log --oneline --graph --decorate --all -n 30'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull --rebase --autostash'
alias gst='git stash'
alias gstp='git stash pop'

# ── Editor & Shell ────────────────────────────────────────────────────────────
alias v='nvim'
alias vi='nvim'
alias sudo='sudo ' # Allow aliases to expand after sudo
alias reload='exec bash -l'
alias path='printf "%s\n" "${PATH//:/$'\''\n'\''}"'
command -v kitty >/dev/null 2>&1 && alias kssh='kitten ssh'

# ── Arch / Systemd Shortcuts ──────────────────────────────────────────────────
if command -v pacman >/dev/null 2>&1; then
  alias pacup='sudo pacman -Syu'
  alias pacs='pacman -Ss'
  alias pacq='pacman -Qs'
fi
command -v systemctl >/dev/null 2>&1 && alias sc='systemctl' && alias scu='systemctl --user'
