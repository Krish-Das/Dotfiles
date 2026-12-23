#!/usr/bin/env sh

hyprctl switchxkblayout all next >/dev/null || exit 1
name=$(hyprctl devices -j | jq -r '[.keyboards[] | select(.main)][0].active_keymap')
notify-send -t 1000 \
  -h string:x-canonical-private-synchronous:kbd-layout \
  "Layout" "$name"
