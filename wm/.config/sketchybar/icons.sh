#!/bin/bash
# Workspace -> icon. Mirrors the semantic split in aerospace.toml
# (on-window-detected rules). Update both together.
# Glyphs are Nerd Font Material Design icons (U+F0000+); edit with care,
# shell heredocs can strip private-use characters.
ws_icon() {
  case "$1" in
    1) echo "󰆍" ;;  # md-console: terminals (kitty, alacritty)
    2) echo "󰖟" ;;  # md-web: browsers (firefox, brave)
    3) echo "󰅴" ;;  # md-code-tags: editors, AI apps, figma, orbstack
    4) echo "󰊌" ;;  # md-forum: slack, zoom, keybase, kakaotalk
    5) echo "󰒋" ;;  # md-server: VMs (UTM, qemu)
    6) echo "󰝚" ;;  # md-music: youtube music, musescore
    7) echo "󰒓" ;;  # md-cog: system settings
    8) echo "󰙯" ;;  # md-discord
    9) echo "󰠱" ;;  # md-shape: geometry
    *) echo "$1" ;;
  esac
}
