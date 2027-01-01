#!/usr/bin/env bash
set -euo pipefail

shopt -s nullglob
matches=(/sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode)
shopt -u nullglob

if [[ ${#matches[@]} -eq 0 ]]; then
  echo "Error: Lenovo conservation_mode sysfs file not found." >&2
  echo "Make sure the 'ideapad_acpi' kernel module is loaded." >&2
  exit 1
fi

SYSFS_FILE="${matches[0]}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [command]

Turn Lenovo battery conservation mode on or off.

Commands:
  on|enable|1    Enable conservation mode (caps charge ~60%)
  off|disable|0  Disable conservation mode (charges to 100%)
  toggle         Toggle between on and off
  status         Show current conservation mode status (default)
  -h|--help      Show this help message
EOF
}

notify() {
  if command -v notify-send >/dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    notify-send "Lenovo Conservation Mode" "$1" 2>/dev/null || true
  fi
}

get_state() {
  cat "$SYSFS_FILE"
}

set_state() {
  local value="$1"
  local label

  if [[ "$value" == "1" ]]; then
    label="ON"
  else
    label="OFF"
  fi

  if [[ -w "$SYSFS_FILE" ]]; then
    printf '%s\n' "$value" >"$SYSFS_FILE"
  else
    printf '%s\n' "$value" | sudo tee "$SYSFS_FILE" >/dev/null
  fi

  echo "Conservation mode turned $label."
  notify "Turned $label."
}

status() {
  local state
  state="$(get_state)"
  if [[ "$state" == "1" ]]; then
    echo "Conservation mode is ON."
  else
    echo "Conservation mode is OFF."
  fi
}

case "${1:-status}" in
  on|enable|start|1)
    set_state 1
    ;;
  off|disable|stop|0)
    set_state 0
    ;;
  toggle)
    if [[ "$(get_state)" == "1" ]]; then
      set_state 0
    else
      set_state 1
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
