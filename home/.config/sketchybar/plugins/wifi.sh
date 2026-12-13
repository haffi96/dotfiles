#!/usr/bin/env bash
# macOS 15 redacts the SSID from networksetup/ipconfig; system_profiler still reports it.
source "${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"

ssid="$(system_profiler SPAirPortDataType 2>/dev/null \
  | awk '/Current Network Information:/{getline; sub(/^[ \t]+/, ""); sub(/:$/, ""); print; exit}')"

if [[ -n "$ssid" ]]; then
  sketchybar --set "$NAME" icon="󰖩" icon.color=$BLUE label="$ssid"
else
  sketchybar --set "$NAME" icon="󰖪" icon.color=$DIM label="Off"
fi
