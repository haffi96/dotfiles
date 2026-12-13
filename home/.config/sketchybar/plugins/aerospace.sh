#!/usr/bin/env bash
# Updates all AeroSpace workspace items: highlights the focused workspace,
# shows app icons of the windows in each one, dims empty workspaces.
# Written for macOS's stock bash 3.2 (no associative arrays).

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map.sh"

focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
windows="$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)"

args=()
for sid in $(aerospace list-workspaces --all); do
  label=""
  while IFS='|' read -r ws app; do
    [[ "$ws" == "$sid" ]] || continue
    __icon_map "$app"
    label+="$icon_result"
  done <<<"$windows"

  if [[ "$sid" == "$focused" ]]; then
    args+=(--set "space.$sid" background.drawing=on icon.color=$ACCENT_COLOR label.color=$WHITE)
  elif [[ -n "$label" ]]; then
    args+=(--set "space.$sid" background.drawing=off icon.color=$WHITE label.color=$GREY)
  else
    args+=(--set "space.$sid" background.drawing=off icon.color=$DIM label.color=$GREY)
  fi

  if [[ -n "$label" ]]; then
    args+=(label="$label" label.drawing=on)
  else
    args+=(label.drawing=off)
  fi
done

sketchybar "${args[@]}"
