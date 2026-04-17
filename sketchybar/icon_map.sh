#!/bin/bash
# to find more look up sketchybar_app_font and go to 'mappings'

__icon_map() {
  case "$1" in
    "Finder") icon_result=":finder:" ;;
    "Zen")    icon_result=":zen_browser:" ;;
    "Obsidian")    icon_result=":zen_browser:" ;;
    "Bitwarden")    icon_result=":bit_warden:" ;;
    "sioyek")    icon_result=":sioyek:" ;;
    "kitty")    icon_result=":kitty:" ;;
    "Karabiner-Elements")    icon_result=":karabiner_elements:" ;;
    "Karabiner-EventViewer")    icon_result=":karabiner_elements_event_viewer:" ;;
    "Messages")    icon_result=":messages:" ;;
    "PyCharm")    icon_result=":pycharm:" ;;
    "zoom.us")    icon_result=":zoom:" ;;
    "Vesktop")    icon_result=":vesktop:" ;;
    "Tor Browser")    icon_result=":tor_browser:" ;;
    "Terminal")    icon_result=":terminal:" ;;
    "Safari")    icon_result=":safari:" ;;
    "Google Chrome")    icon_result=":google_chrome:" ;;
    "Microsoft Word")    icon_result=":microsoft_word:" ;;
    "Cursor")    icon_result=":cursor:" ;;
    *)        icon_result="" ;;
  esac
}

icon_map() {
  __icon_map "$1"
  printf '%s' "$icon_result"
}
