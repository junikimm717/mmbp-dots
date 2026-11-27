#!/bin/bash
# Shows the focused AeroSpace layout (bsp / monocle / float / full) or the
# 'service' binding mode, and recolors the active window border to match.
# Triggered by plugins/aerospace_listener.sh on every focus/mode/binding event,
# so it must be cheap.
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"
NAME="${NAME:-layout}"

BMODE="${AEROSPACE_MODE:-$(aerospace list-modes --current 2>/dev/null)}"
INFO="$(aerospace list-windows --focused --format '%{window-layout}|%{workspace-root-container-layout}|%{window-is-fullscreen}|%{workspace}' 2>/dev/null)"
if [ -z "$INFO" ]; then # empty workspace: no focused window
  INFO="|$(aerospace list-workspaces --focused --format '%{workspace-root-container-layout}|false|%{workspace}' 2>/dev/null)"
fi
IFS='|' read -r WIN ROOT FULL WS <<< "$INFO"
# set by aerospace_listener.sh from layout-changed events
MONOCLE_FLAG="${TMPDIR:-/tmp}/sketchybar_monocle/$WS"

# In the bsp fork, tiles = bsp and accordion = whole-workspace monocle.
if [ "$BMODE" = "service" ]; then
  ICON="󰖷"; LABEL="service"; COLOR=$MODE_SERVICE
elif [ "$FULL" = "true" ]; then
  ICON="󰊓"; LABEL="full"; COLOR=$MODE_FULL
elif [ "$WIN" = "floating" ]; then
  ICON="󰌨"; LABEL="float"; COLOR=$MODE_FLOAT
elif [[ "$ROOT" == *accordion ]] || [ -n "$WS" -a -f "$MONOCLE_FLAG" ]; then
  ICON="󰄱"; LABEL="monocle"; COLOR=$MODE_MONOCLE
else
  ICON="󰕰"; LABEL="bsp"; COLOR=$MODE_BSP
fi

sketchybar --set "$NAME" icon="$ICON" icon.color=$COLOR label="$LABEL"

# Only poke borders when the color actually changes, and never start a new
# (foreground) borders instance from here.
CACHE="${TMPDIR:-/tmp}/sketchybar_border_color"
if [ "$(cat "$CACHE" 2>/dev/null)" != "$COLOR" ] && pgrep -x borders >/dev/null; then
  borders active_color=$COLOR inactive_color=$BORDER_INACTIVE
  echo "$COLOR" > "$CACHE"
fi
