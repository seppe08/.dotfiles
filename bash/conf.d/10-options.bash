# 10-options.bash — Modern Bash 5+ Shell Options

# Navigation ergonomics
shopt -s autocd 2>/dev/null || true       # Type a directory path to cd into it
shopt -s cdspell 2>/dev/null || true      # Fix minor typos in cd paths
shopt -s dirspell 2>/dev/null || true     # Fix minor typos during tab completion
shopt -s cdable_vars 2>/dev/null || true  # Allow cd to variable names holding paths

# Globbing power
shopt -s globstar 2>/dev/null || true     # ** matches recursively
shopt -s extglob 2>/dev/null || true      # Extended pattern matching: !(foo), +(bar)
shopt -s nocaseglob 2>/dev/null || true   # Case-insensitive filename globbing

# Terminal & completion polish
shopt -s checkwinsize                     # Keep LINES and COLUMNS accurate after resize
shopt -s no_empty_cmd_completion          # Don't freeze trying to complete an empty line
shopt -s histverify 2>/dev/null || true   # Let user edit history expansion (!$, !!) before running
shopt -s cmdhist                          # Save multi-line commands as one history entry
shopt -s lithist                          # Preserve newlines in multi-line history entries

# Disable legacy Ctrl-S / Ctrl-Q XON/XOFF flow control so Ctrl-S works in Readline
[[ -t 0 ]] && stty -ixon 2>/dev/null || true

# Disable command hashing so newly installed mise/shim binaries are found immediately
set +h
