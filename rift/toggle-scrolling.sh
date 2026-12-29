#!/bin/sh
# Caps+. (see config.toml): flip the focused workspace between traditional and scrolling.
CLI=/opt/homebrew/bin/rift-cli
mode=$($CLI query workspaces | /usr/bin/jq -r '.[] | select(.is_focused) | .layout_mode')
[ "$mode" = scrolling ] && next=traditional || next=scrolling
exec $CLI execute workspace set-layout "$next"
