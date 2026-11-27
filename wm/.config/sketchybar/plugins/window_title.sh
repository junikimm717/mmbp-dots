#!/bin/bash
TITLE="$(aerospace list-windows --focused --format '%{window-title}' 2>/dev/null)"
if [ -z "$TITLE" ]; then
  sketchybar --set "$NAME" drawing=off
else
  sketchybar --set "$NAME" drawing=on label="$TITLE"
fi
