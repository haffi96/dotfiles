#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck disable=SC1091
source "${REPO_ROOT}/custom/lib/common.sh"

main() {
  detect_platform

  if ! command_exists stow; then
    die "GNU stow is required but not installed."
  fi

  local backup_root
  backup_root="${HOME}/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)"
  mkdir -p "${backup_root}"

  local packages=(git home scripts)

  local pkg
  for pkg in "${packages[@]}"; do
    log "Stowing package: ${pkg}"
    if [[ "$pkg" == "home" ]]; then
      stow_package "${REPO_ROOT}" "${pkg}" "${backup_root}" '^(\.config/aerospace(/.*)?|\.tmux\.conf)$'
    else
      stow_package "${REPO_ROOT}" "${pkg}" "${backup_root}"
    fi
  done

  log "Linking managed fonts into ~/.fonts"
  link_tree_files "${REPO_ROOT}/fonts/.fonts" "${HOME}/.fonts" "${backup_root}"

  if [[ "${PLATFORM_OS}" == "macos" ]] && command_exists sketchybar; then
    log "Restarting SketchyBar with the linked config"
    brew services restart sketchybar >/dev/null 2>&1 || warn "Could not restart SketchyBar service."
  fi

  log "Stow apply complete."
}

main "$@"
