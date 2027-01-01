# History configuration

HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL="ignoreboth:erasedups"
HISTTIMEFORMAT="%F %T "
HISTIGNORE="ls:ll:la:l:cd:pwd:exit:clear:history"

shopt -s histappend
shopt -s cmdhist
shopt -s lithist

# Append new history entries immediately without slowing down prompts
if [[ ";${PROMPT_COMMAND:-};" != *";history -a;"* ]]; then
    PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
