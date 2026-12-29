#!/bin/bash
# Fresh-Mac setup. Safe to re-run.
#   xcode-select --install
#   git clone https://github.com/dlepo/dotfiles.git ~/.config
#   ~/.config/bootstrap/install.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "==> Homebrew"
if ! command -v brew >/dev/null && [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "==> Packages (Brewfile)"
# Homebrew 7+ requires third-party taps to be trusted before use
brew tap felixkratz/formulae
brew trust felixkratz/formulae
brew tap acsandmann/tap
brew trust acsandmann/tap
brew bundle --file "$HERE/Brewfile" || echo "!! Some packages failed (see above); continuing with the rest of setup."

echo "==> SbarLua (Lua bindings for SketchyBar)"
if [ ! -f "$HOME/.local/share/sketchybar_lua/sketchybar.so" ]; then
  tmp="$(mktemp -d)"
  git clone --depth 1 https://github.com/FelixKratz/SbarLua.git "$tmp/SbarLua"
  make -C "$tmp/SbarLua" install
  rm -rf "$tmp"
fi

echo "==> zsh (ZDOTDIR -> ~/.config/zsh)"
[ -L "$HOME/.zshenv" ] && rm "$HOME/.zshenv"
cat > "$HOME/.zshenv" <<'ZSHENV'
export ZDOTDIR="$HOME/.config/zsh"
source "$ZDOTDIR/.zshenv"
ZSHENV

echo "==> macOS defaults"
"$HERE/macos.sh"

echo "==> Start services"
brew services restart sketchybar
brew services restart rift
open -a Karabiner-Elements || true

echo "Done. Log out and back in for key-repeat and menu-bar settings."
