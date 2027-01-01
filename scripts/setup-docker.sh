#!/usr/bin/env bash
set -euo pipefail

TARGET_USER="${SUDO_USER:-$USER}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
  echo "Error: Run this script as a regular user (not root directly)." >&2
  exit 1
fi

USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
DOCKER_REPO_FILE="/etc/yum.repos.d/docker-ce.repo"
DOCKER_REPO_URL="https://download.docker.com/linux/fedora/docker-ce.repo"
DRY_RUN=0
DOCKER_PACKAGES=(
  docker-ce
  docker-ce-cli
  containerd.io
  docker-buildx-plugin
  docker-compose-plugin
)

usage() {
  cat <<EOF
Usage: $(basename "$0") [options]

Remove Podman completely, install Docker Engine from the official Fedora repo,
enable docker.service, and configure sudoless Docker access for '$TARGET_USER'.

Options:
  -n, --dry-run  Show what would be done without making any changes
  -h, --help     Show this help message
EOF
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -n|--dry-run)
        DRY_RUN=1
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        echo "Unknown option: $1" >&2
        usage >&2
        exit 1
        ;;
    esac
    shift
  done
}

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[DRY-RUN] would run:'
    printf ' %q' "$@"
    printf '\n'
    return 0
  fi
  "$@"
}

step() {
  printf '\n==> %s\n' "$1"
}

remove_podman() {
  step "Removing Podman completely"

  # Stop/disable system Podman units if present
  for unit in podman.socket podman.service; do
    if systemctl list-unit-files "$unit" >/dev/null 2>&1; then
      if systemctl is-active --quiet "$unit" 2>/dev/null || systemctl is-enabled --quiet "$unit" 2>/dev/null; then
        run sudo systemctl disable --now "$unit"
        echo "Disabled and stopped system $unit"
      fi
    fi
  done

  # Stop/disable user Podman units if running as TARGET_USER
  if [[ "$TARGET_USER" == "$USER" ]]; then
    for unit in podman.socket podman.service; do
      if systemctl --user list-unit-files "$unit" >/dev/null 2>&1; then
        if systemctl --user is-active --quiet "$unit" 2>/dev/null || systemctl --user is-enabled --quiet "$unit" 2>/dev/null; then
          run systemctl --user disable --now "$unit"
          echo "Disabled and stopped user $unit"
        fi
      fi
    done
  fi

  # Collect installed podman packages (and buildah if present)
  local podman_pkgs=()
  mapfile -t podman_pkgs < <(rpm -qa --qf '%{NAME}\n' 'podman*' 'buildah' 2>/dev/null | sort -u)

  if [[ ${#podman_pkgs[@]} -gt 0 ]]; then
    echo "Removing packages: ${podman_pkgs[*]}"
    run sudo dnf remove -y "${podman_pkgs[@]}"
  else
    echo "No Podman packages installed — skipping package removal."
  fi

  # Clean up Podman storage/config directories (leaves /etc/containers intact for skopeo)
  local cleaned=0
  for dir in /var/lib/containers "$USER_HOME/.local/share/containers" "$USER_HOME/.config/containers"; do
    if [[ -e "$dir" ]]; then
      echo "Removing $dir"
      run sudo rm -rf "$dir"
      cleaned=1
    fi
  done
  if [[ "$cleaned" -eq 0 ]]; then
    echo "No Podman storage/config directories found — skipping cleanup."
  fi
}

setup_docker_repo() {
  step "Configuring Docker CE repository"

  if [[ -f "$DOCKER_REPO_FILE" ]]; then
    echo "Docker CE repo already exists ($DOCKER_REPO_FILE) — skipping."
    return
  fi

  # DNF5 uses 'config-manager addrepo --from-repofile=...'
  if dnf --version 2>/dev/null | head -n1 | grep -q '^dnf5'; then
    run sudo dnf config-manager addrepo --from-repofile="$DOCKER_REPO_URL"
  else
    run sudo dnf install -y dnf-plugins-core
    run sudo dnf config-manager --add-repo "$DOCKER_REPO_URL"
  fi
}

install_docker() {
  step "Installing Docker Engine packages"

  local missing_pkgs=()
  local pkg
  for pkg in "${DOCKER_PACKAGES[@]}"; do
    if ! rpm -q "$pkg" >/dev/null 2>&1; then
      missing_pkgs+=("$pkg")
    fi
  done

  if [[ ${#missing_pkgs[@]} -eq 0 ]]; then
    echo "All Docker packages are already installed — skipping."
    return
  fi

  echo "Installing: ${missing_pkgs[*]}"
  run sudo dnf install -y "${missing_pkgs[@]}"
}

enable_docker_service() {
  step "Enabling and starting Docker service"

  if systemctl is-enabled --quiet docker.service 2>/dev/null && systemctl is-active --quiet docker.service 2>/dev/null; then
    echo "docker.service is already enabled and running — skipping."
  else
    run sudo systemctl enable --now docker.service
  fi
}

setup_sudoless_docker() {
  step "Configuring sudoless Docker access for '$TARGET_USER'"

  if ! getent group docker >/dev/null 2>&1; then
    run sudo groupadd docker
    echo "Created 'docker' group."
  else
    echo "Group 'docker' already exists."
  fi

  local need_relogin=0
  if id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx "docker"; then
    echo "User '$TARGET_USER' is already in the 'docker' group — skipping."
  else
    run sudo usermod -aG docker "$TARGET_USER"
    echo "Added '$TARGET_USER' to the 'docker' group."
    need_relogin=1
  fi

  if ! id -nG | tr ' ' '\n' | grep -qx "docker"; then
    need_relogin=1
  fi

  step "Done!"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Dry run complete — no changes were made."
  elif [[ "$need_relogin" -eq 1 ]]; then
    echo "Log out and log back in (or run 'newgrp docker') to use Docker without sudo."
  else
    echo "Sudoless Docker is ready! Test with: docker run --rm hello-world"
  fi
}

main() {
  parse_args "$@"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Running in DRY-RUN mode — no changes will be made."
  fi
  remove_podman
  setup_docker_repo
  install_docker
  enable_docker_service
  setup_sudoless_docker
}

main "$@"
