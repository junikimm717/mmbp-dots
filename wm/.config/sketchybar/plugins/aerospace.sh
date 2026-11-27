#!/bin/bash
# Workspace pills: focused = filled accent, visible on another monitor =
# accent outline, occupied = bright icon, empty = dim icon.
source "$CONFIG_DIR/colors.sh"

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
NONEMPTY=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "
VISIBLE=" $(aerospace list-workspaces --monitor all --visible | tr '\n' ' ') "

args=()
for sid in $(aerospace list-workspaces --all); do
  if [ "$sid" = "$FOCUSED" ]; then
    args+=(--set "space.$sid" icon.color=$BG_DARK background.color=$ACCENT background.border_width=0)
  elif [[ "$VISIBLE" == *" $sid "* ]]; then
    args+=(--set "space.$sid" icon.color=$ACCENT background.color=$ITEM_BG background.border_width=2)
  elif [[ "$NONEMPTY" == *" $sid "* ]]; then
    args+=(--set "space.$sid" icon.color=$FG background.color=$ITEM_BG background.border_width=0)
  else
    args+=(--set "space.$sid" icon.color=$COMMENT background.color=$ITEM_BG background.border_width=0)
  fi
done

sketchybar "${args[@]}"
