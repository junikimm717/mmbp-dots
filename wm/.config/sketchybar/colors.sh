#!/bin/bash
# Tokyo Night (night) palette for sketchybar, format 0xAARRGGBB.
# To change colorschemes, rewrite this file only; every item reads these names.

export BAR_COLOR=0xd91a1b26      # bg, ~85% opaque so blur shows through
export BAR_BORDER=0xff292e42
export ITEM_BG=0xff24283b        # pill background (bg_highlight-ish)
export ITEM_BG_HL=0xff292e42
export POPUP_BG=0xf016161e

export FG=0xffc0caf5
export FG_DARK=0xffa9b1d6
export COMMENT=0xff565f89
export BG_DARK=0xff16161e

export BLUE=0xff7aa2f7
export CYAN=0xff7dcfff
export MAGENTA=0xffbb9af7
export ORANGE=0xffff9e64
export YELLOW=0xffe0af68
export GREEN=0xff9ece6a
export RED=0xfff7768e

export ACCENT=$BLUE              # focused workspace, highlights

# Layout / binding-mode colors: sketchybar layout pill + active window border
export MODE_BSP=$BLUE
export MODE_MONOCLE=$MAGENTA
export MODE_FLOAT=$ORANGE
export MODE_FULL=$GREEN
export MODE_SERVICE=$RED
export BORDER_INACTIVE=0xff3b4261
