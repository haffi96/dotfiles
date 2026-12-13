#!/usr/bin/env bash
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"

batt="$(pmset -g batt)"
pct="$(grep -Eo '[0-9]+%' <<<"$batt" | head -1 | tr -d '%')"
[[ -z "$pct" ]] && { sketchybar --set "$NAME" drawing=off; exit 0; }

color=$GREEN
case $pct in
  9[0-9]|100) icon="󰁹" ;;
  [6-8][0-9]) icon="󰂀" ;;
  [3-5][0-9]) icon="󰁾" ;;
  [1-2][0-9]) icon="󰁼"; color=$ORANGE ;;
  *)          icon="󰁺"; color=$RED ;;
esac

if grep -q 'AC Power' <<<"$batt"; then
  icon="󰂄"
  color=$GREEN
fi

sketchybar --set "$NAME" drawing=on icon="$icon" icon.color=$color label="${pct}%"
