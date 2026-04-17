#!/bin/bash

WS="$1"
[ -z "$NAME" ] && exit 0

. "$HOME/.config/sketchybar/icon_map.sh"

FOCUSED="$(aerospace list-workspaces --focused 2>/dev/null | head -n 1)"
VISIBLE="$(aerospace list-workspaces --monitor all --visible 2>/dev/null)"
OCCUPIED="$(aerospace list-workspaces --monitor all --empty no 2>/dev/null)"
WINDOWS="$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)"

icons=""

while IFS='|' read -r workspace app_name; do
  [ "$workspace" = "$WS" ] || continue
  [ -n "$app_name" ] || continue
  icon="$(icon_map "$app_name")"
  [ -n "$icon" ] || continue
  icons="${icons}${icon} "
done <<< "$WINDOWS"

icons="${icons% }"

if [ -n "$icons" ]; then
  icon_drawing=on
else
  icon_drawing=off
fi

if [ "$WS" = "$FOCUSED" ]; then
  sketchybar --set "$NAME" \
    icon="$icons" \
    icon.drawing="$icon_drawing" \
    label="$WS" \
    icon.color=0xff1e1e2e \
    label.color=0xff1e1e2e \
    background.color=0xff89b4fa \
    background.drawing=on
  exit 0
fi

if printf '%s\n' "$VISIBLE" | grep -Fxq "$WS"; then
  sketchybar --set "$NAME" \
    icon="$icons" \
    icon.drawing="$icon_drawing" \
    label="$WS" \
    icon.color=0xffcdd6f4 \
    label.color=0xffcdd6f4 \
    background.color=0x6689b4fa \
    background.drawing=on
  exit 0
fi

if printf '%s\n' "$OCCUPIED" | grep -Fxq "$WS"; then
  sketchybar --set "$NAME" \
    icon="$icons" \
    icon.drawing="$icon_drawing" \
    label="$WS" \
    icon.color=0xffcdd6f4 \
    label.color=0xffcdd6f4 \
    background.color=0x33ffffff \
    background.drawing=on
  exit 0
fi

sketchybar --set "$NAME" \
  icon="" \
  icon.drawing=off \
  label="$WS" \
  icon.color=0xff6c7086 \
  label.color=0xff6c7086 \
  background.color=0x00000000 \
  background.drawing=on
