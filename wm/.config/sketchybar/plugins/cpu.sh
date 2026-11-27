#!/bin/bash
source "$CONFIG_DIR/colors.sh"
NCPU="$(sysctl -n hw.ncpu)"
LOAD="$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {printf "%d", s/n}')"
COLOR=$GREEN; [ "$LOAD" -ge 60 ] && COLOR=$YELLOW; [ "$LOAD" -ge 85 ] && COLOR=$RED
sketchybar --set "$NAME" icon.color=$COLOR label="${LOAD}%"
