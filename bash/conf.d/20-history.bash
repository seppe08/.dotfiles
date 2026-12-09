# 20-history.bash — Rich, Deduplicated, Cross-Session History

# Ensure XDG state directory exists for history
_hist_dir="${XDG_STATE_HOME:-$HOME/.local/state}/bash"
[[ -d $_hist_dir ]] || mkdir -p "$_hist_dir" 2>/dev/null

export HISTFILE="${_hist_dir}/history"
# Migrate legacy ~/.bash_history once if new XDG history doesn't exist yet
if [[ ! -e $HISTFILE && -s "$HOME/.bash_history" ]]; then
  cp "$HOME/.bash_history" "$HISTFILE" 2>/dev/null || true
fi
unset _hist_dir

shopt -s histappend

export HISTSIZE=100000
export HISTFILESIZE=200000
export HISTCONTROL="ignoreboth:erasedups"
export HISTTIMEFORMAT="%F %T  "
export HISTIGNORE="ls:ll:la:lsa:cd:..:...:pwd:exit:clear:c:history:bg:fg"

# Append new history lines immediately without clobbering Starship/Mise PROMPT_COMMAND
_bash_sync_history() {
  history -a
}

if [[ ${PROMPT_COMMAND@a} == *a* ]]; then
  PROMPT_COMMAND+=("_bash_sync_history")
elif [[ ${PROMPT_COMMAND:-} != *"_bash_sync_history"* ]]; then
  PROMPT_COMMAND="_bash_sync_history${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
