#!/usr/bin/env bash
# $INFO holds the name of the newly focused app on front_app_switched.

[[ "$SENDER" != "front_app_switched" ]] && exit 0

source "${CONFIG_DIR:-$HOME/.config/sketchybar}/plugins/icon_map.sh"
__icon_map "$INFO"
sketchybar --set "$NAME" icon="$icon_result" label="$INFO"
