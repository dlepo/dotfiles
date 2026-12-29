#!/bin/bash
# macOS preferences (formerly system.defaults in nix-darwin). Safe to re-run.
set -euo pipefail

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock mru-spaces -bool false      # don't reorder Spaces (keeps Rift workspaces stable)
defaults write com.apple.dock orientation -string bottom
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 36
defaults write com.apple.spaces spans-displays -bool false # "Displays have separate Spaces" (required by Rift)
for corner in tl tr br bl; do                              # disable hot corners
  defaults write com.apple.dock "wvous-${corner}-corner" -int 1
done

if command -v dockutil >/dev/null; then
  dockutil --remove all --no-restart
  for app in /Applications/Obsidian.app /Applications/Bitwarden.app /Applications/sioyek.app; do
    [ -d "$app" ] && dockutil --add "$app" --no-restart
  done
fi

# Finder
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder ShowStatusBar -bool true

# Global
defaults write NSGlobalDomain _HIHideMenuBar -bool true    # SketchyBar replaces the menu bar
defaults write NSGlobalDomain AppleInterfaceStyle -string Dark
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain KeyRepeat -int 2

killall Dock Finder SystemUIServer 2>/dev/null || true
echo "macOS defaults applied (key repeat needs a logout to take effect)."
