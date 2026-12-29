# dominic's dotfiles (`~/.config`)

Everything needed to rebuild this Mac lives in this repo. No Nix.

## Fresh Mac

```bash
xcode-select --install                                   # git + compilers
git clone https://github.com/dlepo/dotfiles.git ~/.config
~/.config/bootstrap/install.sh                           # needs your password a few times
```
After restoring your SSH key: `git -C ~/.config remote set-url origin git@github.com:dlepo/dotfiles.git` (so you can push).
Then log out and back in. Grant AeroSpace and Karabiner their Accessibility / Input Monitoring permissions when macOS asks.

## What's where

| Path | What it does |
|---|---|
| `bootstrap/install.sh` | One-shot setup: Homebrew → Brewfile → SbarLua → `~/.zshenv` → macOS defaults → start apps. Safe to re-run. |
| `bootstrap/Brewfile` | Every CLI tool, app and font. |
| `bootstrap/macos.sh` | Dock / Finder / keyboard / dark mode / hidden menu bar settings. |
| `aerospace/` | Tiling WM config. Calls `/opt/homebrew/bin/sketchybar` on workspace change. |
| `sketchybar/` | `sketchybarrc` starts `init.lua` with Homebrew's `lua`; `init.lua` loads SbarLua from `~/.local/share/sketchybar_lua/`. |
| `karabiner/` | Hotkeys. |
| `zsh/` | `.zshenv` (PATH, EDITOR), `.zprofile` (Homebrew), `.zshrc` (prompt, aliases, history). `~/.zshenv` points zsh here. |
| `git/`, `kitty/`, `nvim/` | App configs. |

## Everyday

- Add an app: `brew install --cask foo`, then add `cask "foo"` to `bootstrap/Brewfile`.
- See installed things missing from the Brewfile: `brew bundle cleanup --file bootstrap/Brewfile`
- Update everything: `brew update && brew upgrade`
- Save changes: `git add -A && git commit -m "…" && git push`

`gh/hosts.yml` (GitHub token) and `raycast/` are gitignored on purpose.
