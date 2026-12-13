#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
# shellcheck disable=SC1091
source "${REPO_ROOT}/custom/lib/common.sh"

detect_platform
if [[ "${PLATFORM_OS}" != "macos" ]]; then
  exit 0
fi

log "Running macOS package setup."
ensure_package git
ensure_package curl
ensure_package stow

local_backup_root="${HOME}/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "${local_backup_root}"

xdg_aerospace_conf="${HOME}/.config/aerospace/aerospace.toml"
source_aerospace_conf="${REPO_ROOT}/home/.config/aerospace/aerospace.toml"
legacy_aerospace_conf="${HOME}/.aerospace.toml"

if [[ -f "${source_aerospace_conf}" ]]; then
  mkdir -p "$(dirname "${xdg_aerospace_conf}")"
  backup_conflict "${xdg_aerospace_conf}" "${local_backup_root}" "${source_aerospace_conf}"
  ln -sfn "${source_aerospace_conf}" "${xdg_aerospace_conf}"
  log "Linked AeroSpace config: ${xdg_aerospace_conf} -> ${source_aerospace_conf}"
fi

# AeroSpace refuses to load ("Ambiguous config") if both config locations exist,
# so move any legacy ~/.aerospace.toml out of the way.
if [[ -e "${legacy_aerospace_conf}" || -L "${legacy_aerospace_conf}" ]]; then
  backup_conflict "${legacy_aerospace_conf}" "${local_backup_root}"
  log "Removed legacy AeroSpace config ${legacy_aerospace_conf} (conflicts with ${xdg_aerospace_conf})"
fi

# SketchyBar (status bar integrated with AeroSpace).
# Config is stowed from home/.config/sketchybar.
log "Setting up SketchyBar."
if ! brew list sketchybar >/dev/null 2>&1; then
  brew tap FelixKratz/formulae
  brew trust --formula felixkratz/formulae/sketchybar 2>/dev/null || true
  brew install felixkratz/formulae/sketchybar
fi
for font_cask in font-sketchybar-app-font font-hack-nerd-font; do
  brew list --cask "${font_cask}" >/dev/null 2>&1 || brew install --cask "${font_cask}"
done

# SketchyBar replaces the native menu bar, so auto-hide it.
defaults write NSGlobalDomain _HIHideMenuBar -bool true
# The SketchyBar service is (re)started at the end of stow_apply.sh, once its config is linked.
