#!/usr/bin/env bash
set -euo pipefail

PID_FILE="${XDG_RUNTIME_DIR:-/tmp}/keep-awake.pid"
WHO="keep-awake"
WHY="Keep laptop awake even when lid is closed"
WHAT="handle-lid-switch:sleep:idle"

usage() {
  cat <<EOF
Usage: $(basename "$0") [command]

Keep the laptop awake even when the lid is closed using systemd-inhibit.

Commands:
  (none)    Run in the foreground (press Ctrl+C to stop)
  start|on  Run in the background
  stop|off  Stop the background inhibitor
  toggle    Toggle the background inhibitor on/off
  status    Show whether keep-awake is currently active
  -h|--help Show this help message
EOF
}

notify() {
  if command -v notify-send >/dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    notify-send "Keep Awake" "$1" 2>/dev/null || true
  fi
}

is_running() {
  if [[ -f "$PID_FILE" ]]; then
    local pid
    pid="$(<"$PID_FILE")"
    if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
      return 0
    fi
    rm -f "$PID_FILE"
  fi
  return 1
}

start_bg() {
  if is_running; then
    echo "keep-awake is already running (PID $(<"$PID_FILE"))."
    exit 0
  fi

  nohup systemd-inhibit \
    --what="$WHAT" \
    --who="$WHO" \
    --why="$WHY" \
    --mode=block \
    sleep infinity >/dev/null 2>&1 &

  local pid=$!
  sleep 0.2
  if ! kill -0 "$pid" 2>/dev/null; then
    echo "Failed to start systemd-inhibit. Try running '$(basename "$0")' in the foreground to see the error." >&2
    exit 1
  fi

  echo "$pid" >"$PID_FILE"
  echo "keep-awake enabled in background (PID $pid). Lid close will not suspend."
  notify "Enabled — laptop will stay awake with lid closed."
}

stop_bg() {
  if ! is_running; then
    echo "keep-awake is not running."
    exit 0
  fi

  local pid
  pid="$(<"$PID_FILE")"
  kill "$pid" 2>/dev/null || true
  rm -f "$PID_FILE"
  echo "keep-awake disabled. Normal lid-close behavior restored."
  notify "Disabled — normal lid-close behavior restored."
}

status() {
  if is_running; then
    echo "keep-awake is ACTIVE (PID $(<"$PID_FILE"))."
  else
    echo "keep-awake is INACTIVE."
  fi
}

run_fg() {
  echo "keep-awake active (inhibiting: $WHAT)."
  echo "Close the lid safely — press Ctrl+C to stop and restore normal behavior."
  notify "Enabled — press Ctrl+C in terminal to stop."
  exec systemd-inhibit \
    --what="$WHAT" \
    --who="$WHO" \
    --why="$WHY" \
    --mode=block \
    sleep infinity
}

case "${1:-}" in
  "")
    run_fg
    ;;
  start|on)
    start_bg
    ;;
  stop|off)
    stop_bg
    ;;
  toggle)
    if is_running; then
      stop_bg
    else
      start_bg
    fi
    ;;
  status)
    status
    ;;
  -h|--help)
    usage
    ;;
  *)
    echo "Unknown command: $1" >&2
    usage >&2
    exit 1
    ;;
esac
