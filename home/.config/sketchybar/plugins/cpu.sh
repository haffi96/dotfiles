#!/usr/bin/env bash
cores="$(sysctl -n hw.ncpu)"
cpu="$(ps -A -o %cpu= | awk -v n="$cores" '{s+=$1} END {printf "%d", s/n}')"
sketchybar --set "$NAME" label="${cpu}%"
