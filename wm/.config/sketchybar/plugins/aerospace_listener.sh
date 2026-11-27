#!/bin/bash
# Long-running bridge: `aerospace subscribe` -> sketchybar events.
# Started (and restarted) by sketchybarrc. Socket events arrive in ~70ms,
# unlike exec-and-forget callbacks, which lag behind.

# The user's fork emits `layout-changed` (bsp/monocle/floating switches).
# On a build without it, approximate by re-checking after every keybinding.
supports_layout_changed() {
  # an unknown event name makes subscribe exit at once, listing valid events
  aerospace subscribe __probe__ 2>&1 | grep -q 'layout-changed'
}

# The fork's monocle isn't visible in %{workspace-root-container-layout}
# (it still says h_tiles), only in layout-changed events. Remember it per
# workspace here; layout.sh reads this dir.
MONOCLE_DIR="${TMPDIR:-/tmp}/sketchybar_monocle"
mkdir -p "$MONOCLE_DIR"

while true; do
  if supports_layout_changed; then
    EVENTS="mode-changed focus-changed focused-workspace-changed layout-changed"
  else
    EVENTS="mode-changed focus-changed focused-workspace-changed binding-triggered"
  fi

  # shellcheck disable=SC2086
  aerospace subscribe $EVENTS 2>/dev/null |
  while IFS= read -r line; do
    case "$line" in
      *'"mode-changed"'*)
        mode="${line##*\"mode\":\"}"; mode="${mode%%\"*}"
        sketchybar --trigger aerospace_layout_change AEROSPACE_MODE="$mode" ;;
      *'"layout-changed"'*)
        layout="${line##*\"layout\":\"}"; layout="${layout%%\"*}"
        ws="${line##*\"workspace\":\"}"; ws="${ws%%\"*}"
        case "$layout" in
          *accordion) touch "$MONOCLE_DIR/$ws" ;;
          *tiles)     rm -f "$MONOCLE_DIR/$ws" ;;
        esac # floating: a per-window state, workspace keeps its mode
        sketchybar --trigger aerospace_layout_change ;;
      *'"binding-triggered"'*)
        # fallback only: broadcast before the binding's commands run
        (sleep 0.15; sketchybar --trigger aerospace_layout_change) & ;;
      *)
        # focus/workspace changes, and layout-changed (sent after the change)
        sketchybar --trigger aerospace_layout_change ;;
    esac
  done
  sleep 2 # aerospace not running / restarted: reconnect
done
