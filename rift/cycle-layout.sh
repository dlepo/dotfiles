#!/bin/sh
# Caps+. / Caps+, (see config.toml): step the focused workspace to the next / previous
# tiling layout. Usage: cycle-layout.sh next|prev
CLI=/opt/homebrew/bin/rift-cli
MODES="traditional bsp stack master_stack scrolling"

current=$($CLI query workspaces | /usr/bin/jq -r '.[] | select(.is_focused) | .layout_mode')
[ "$1" = prev ] && MODES=$(echo $MODES | tr ' ' '\n' | tail -r | tr '\n' ' ')

set -- $MODES
first=$1 next=$1
while [ $# -gt 0 ]; do
  if [ "$1" = "$current" ]; then next=${2:-$first}; break; fi
  shift
done
exec $CLI execute workspace set-layout "$next"
