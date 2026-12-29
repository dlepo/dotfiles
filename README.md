# dominic's dotfiles (`~/.config`)

Everything needed to rebuild this Mac lives in this repo. No Nix.

## After a fresh reset (or a new Mac)

1. **Setup Assistant**: connect to Wi-Fi, create the user `dominic` (keeps paths matching), sign in to your Apple Account.
2. **Open Terminal** (kitty isn't installed yet) and install the command line tools. Wait for the dialog to finish:
   ```bash
   xcode-select --install
   ```
3. **Clone this repo and run the installer** (asks for your password a few times):
   ```bash
   git clone https://github.com/dlepo/dotfiles.git ~/.config
   ~/.config/bootstrap/install.sh
   ```
   If a package fails, the script keeps going; re-run it after fixing (it's safe to re-run).
4. **Grant permissions** when macOS asks (System Settings → Privacy & Security):
   - AeroSpace → Accessibility
   - Karabiner-Elements → Accessibility, Input Monitoring, and under General → Login Items & Extensions allow its background items and **Driver Extension** (Karabiner walks you through it on first launch)
5. **Log out and back in** so key repeat, the hidden menu bar and the bar/tiling start cleanly.
6. **Restore SSH keys** from Bitwarden (SSH key items): either enable Bitwarden's SSH agent (Settings → SSH agent), or copy the keys into `~/.ssh` and run `chmod 600 ~/.ssh/id_ed25519*`. Then switch this repo to SSH and log in to the GitHub CLI:
   ```bash
   git -C ~/.config remote set-url origin git@github.com:dlepo/dotfiles.git
   gh auth login
   ```
7. **Restore personal files** from the backup drive (Documents, Pictures, projects) and re-clone repos with `gh repo clone <name>`.
8. **Sign in to apps**: Bitwarden, Zen (sync), Obsidian (open the vault folder), Raycast (import settings export), Spotify, Steam, Zoom, Vesktop.
9. **Not in the Brewfile**: sioyek (download from github.com/ahrm/sioyek/releases), Minecraft and Steam games (their own launchers).

Python packages: `uv venv && uv pip install numpy matplotlib` inside a project.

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
