#!/usr/bin/env bash
set -euo pipefail

TARGET_USER="${SUDO_USER:-$USER}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" || ! "$TARGET_USER" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
  echo "Error: Invalid target user '${TARGET_USER}'." >&2
  exit 1
fi

SUDOERS_FILE="/etc/sudoers.d/99-nopasswd-${TARGET_USER}"
TIMER_UNIT="nopasswd-expire-${TARGET_USER}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [command] [minutes]

Toggle temporary or permanent passwordless sudo (inspired by Omarchy's
omarchy-sudo-passwordless utility).

Commands:
  on [minutes]   Enable passwordless sudo (default: 15 minutes)
  <minutes>      Enable passwordless sudo for the given number of minutes
  permanent      Enable passwordless sudo with no expiration timer
  off|disable    Disable passwordless sudo and cancel any active timer
  toggle         Disable if active, otherwise enable for 15 minutes
  status         Show current status (default)
  -h|--help      Show this help message

Examples:
  $(basename "$0") on         # Enable for 15 minutes
  $(basename "$0") 60         # Enable for 1 hour
  $(basename "$0") permanent  # Enable until manually disabled
  $(basename "$0") off        # Disable immediately
EOF
}

notify() {
  if command -v notify-send >/dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    notify-send "Passwordless Sudo" "$1" 2>/dev/null || true
  fi
}

cancel_timer() {
  if sudo systemctl is-active --quiet "${TIMER_UNIT}.timer" 2>/dev/null; then
    sudo systemctl stop "${TIMER_UNIT}.timer" >/dev/null 2>&1 || true
  fi
  sudo systemctl reset-failed "${TIMER_UNIT}.timer" "${TIMER_UNIT}.service" >/dev/null 2>&1 || true
}

is_enabled() {
  sudo test -f "$SUDOERS_FILE" 2>/dev/null
}

write_sudoers_rule() {
  local tmp
  tmp="$(mktemp)"
  trap 'rm -f "$tmp"' RETURN

  printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$TARGET_USER" >"$tmp"
  if ! sudo visudo -cf "$tmp" >/dev/null; then
    echo "Error: Generated sudoers rule failed visudo validation." >&2
    exit 1
  fi

  sudo install -m 0440 -o root -g root "$tmp" "$SUDOERS_FILE"
}

enable_timed() {
  local minutes="$1"
  if ! [[ "$minutes" =~ ^[0-9]+$ ]] || (( minutes <= 0 )); then
    echo "Error: Minutes must be a positive integer (got '$minutes')." >&2
    exit 1
  fi

  if ! command -v systemd-run >/dev/null 2>&1; then
    echo "Error: 'systemd-run' not found. Use 'permanent' or install systemd." >&2
    exit 1
  fi

  cancel_timer
  write_sudoers_rule

  sudo systemd-run \
    --unit="$TIMER_UNIT" \
    --on-active="${minutes}m" \
    --description="Expire passwordless sudo for ${TARGET_USER}" \
    /usr/bin/rm -f "$SUDOERS_FILE" >/dev/null

  echo "Passwordless sudo ENABLED for ${TARGET_USER} (expires in ${minutes}m)."
  notify "Enabled for ${minutes}m."
}

enable_permanent() {
  cancel_timer
  write_sudoers_rule

  echo "Passwordless sudo ENABLED permanently for ${TARGET_USER}."
  echo "Run '$(basename "$0") off' to disable it."
  notify "Enabled permanently."
}

disable_nopasswd() {
  cancel_timer
  if is_enabled; then
    sudo rm -f "$SUDOERS_FILE"
    echo "Passwordless sudo DISABLED for ${TARGET_USER}."
    notify "Disabled — password prompt restored."
  else
    echo "Passwordless sudo is already disabled for ${TARGET_USER}."
  fi
}

status() {
  if [[ -f "$SUDOERS_FILE" ]]; then
    echo "Passwordless sudo is ACTIVE (${SUDOERS_FILE})."
    if systemctl is-active --quiet "${TIMER_UNIT}.timer" 2>/dev/null; then
      local next
      next="$(systemctl show "${TIMER_UNIT}.timer" -p NextElapseUSecRealtime --value 2>/dev/null || true)"
      if [[ -n "$next" ]]; then
        echo "Auto-expires at: ${next}"
      else
        echo "Auto-expiration timer is active."
      fi
    else
      echo "Mode: permanent (no expiration timer)."
    fi
  else
    echo "Passwordless sudo is INACTIVE (or requires sudo to inspect ${SUDOERS_FILE})."
    echo "Tip: check with 'sudo -n true' or 'sudo $(basename "$0") status'."
  fi
}

cmd="${1:-status}"

case "$cmd" in
  on|enable|start)
    enable_timed "${2:-15}"
    ;;
  permanent|perm)
    enable_permanent
    ;;
  off|disable|stop|--disable)
    disable_nopasswd
    ;;
  toggle)
    if is_enabled; then
      disable_nopasswd
    else
      enable_timed 15
    fi
    ;;
  status)
    status
    ;;
  -h|--help)
    usage
    ;;
  *)
    if [[ "$cmd" =~ ^[0-9]+$ ]]; then
      enable_timed "$cmd"
    else
      echo "Unknown command: $cmd" >&2
      usage >&2
      exit 1
    fi
    ;;
esac
