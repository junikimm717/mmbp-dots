#!/bin/bash
# "Memory Used" like Activity Monitor: app (anonymous - purgeable) + wired + compressed
source "$CONFIG_DIR/colors.sh"
PAGE=$(pagesize)
TOTAL=$(sysctl -n hw.memsize)
USED=$(vm_stat | awk -v p="$PAGE" '
  /Anonymous pages/            {gsub(/\./,"",$3); a=$3}
  /Pages purgeable/            {gsub(/\./,"",$3); u=$3}
  /Pages wired down/           {gsub(/\./,"",$4); w=$4}
  /occupied by compressor/     {gsub(/\./,"",$5); c=$5}
  END {print (a-u+w+c)*p}')
PCT=$(( USED * 100 / TOTAL ))
COLOR=$CYAN; [ "$PCT" -ge 75 ] && COLOR=$YELLOW; [ "$PCT" -ge 90 ] && COLOR=$RED
GB=$(awk -v u="$USED" 'BEGIN {printf "%.1f", u/1073741824}')
sketchybar --set "$NAME" icon.color=$COLOR label="${GB}G"
