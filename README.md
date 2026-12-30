# dominic's dotfiles (`~/.config`)

Everything needed to rebuild this Mac lives in this repo. No Nix.

## After a fresh reset (or a new Mac)

1. **Setup Assistant**: connect to Wi-Fi, create the user `dominic` (keeps paths matching), sign in to your Apple Account.
2. **Open Terminal** (Rex isn't installed yet) and install the command line tools. Wait for the dialog to finish:
   ```bash
   xcode-select --install
   ```
3. **Clone this repo and run the installer** (asks for your password a few times):
   ```bash
   git clone https://github.com/dlepo/dotfiles.git ~/.config
   ~/.config/bootstrap/install.sh
   ```
   If a package fails, the script keeps going; re-run it after fixing (it's safe to re-run).
4. **Grant permissions** (System Settings → Privacy & Security):
   - **Accessibility → turn on `rift`**. If it isn't listed, click **+** and pick `/opt/homebrew/opt/rift/Rift.app` (⇧⌘G to type the path). Then run `brew services restart rift`.
   - Karabiner-Elements → Accessibility, Input Monitoring, and under General → Login Items & Extensions allow its background items and **Driver Extension** (Karabiner walks you through it on first launch)
5. **Log out and back in** so key repeat, the hidden menu bar, "Displays have separate Spaces" (Rift needs it; `macos.sh` sets it) and the bar/tiling start cleanly. Rift and SketchyBar start at login on their own (`brew services`). Check it worked: Caps Lock+2 switches to workspace 2 and the bar highlights it.
6. **Restore SSH keys** from Bitwarden (SSH key items): either enable Bitwarden's SSH agent (Settings → SSH agent), or copy the keys into `~/.ssh` and run `chmod 600 ~/.ssh/id_ed25519*`. Then switch this repo to SSH and log in to the GitHub CLI:
   ```bash
   git -C ~/.config remote set-url origin git@github.com:dlepo/dotfiles.git
   gh auth login
   ```
7. **Restore personal files** from the backup drive (Documents, Pictures, projects) and re-clone repos with `gh repo clone <name>`.
8. **Sign in to apps**: Bitwarden, Zen (sync), Obsidian (open the vault folder), Raycast (import settings export), Spotify, Steam, Zoom, Vesktop.
9. **Not in the Brewfile**: sioyek (download from github.com/ahrm/sioyek/releases), Minecraft and Steam games (their own launchers).
   Also on the current Mac, install by hand only if needed: Xcode (App Store), Firefox, balenaEtcher, CrystalFetch, Logitech G Hub, rekordbox (all `brew install --cask <name>`; G Hub is `logitech-g-hub`), Rust (`brew install rustup && rustup default stable`; zsh already puts `~/.cargo/bin` on PATH), LearnHarness.

Python packages: `uv venv && uv pip install numpy matplotlib` inside a project.

## Window manager keys (Rift)

Caps Lock is remapped to Ctrl+Option by Karabiner and acts as the WM key. All bindings are in `rift/config.toml`; change the modifiers once under `[modifier_combinations]`.

| Keys | Action |
|---|---|
| Caps + H/J/K/L | Focus left/down/up/right |
| Caps + Shift + H/J/K/L | Move window |
| Caps + 1–9, P, V, Z | Switch workspace |
| Caps + Cmd + 1–9, P, V, Z | Send window to workspace |
| Caps + Tab | Previous workspace |
| Caps + Cmd + Tab | Move workspace to next display |
| Caps + / and Caps + , | Flip split direction / toggle stack |
| Caps + - and Caps + = | Shrink / grow window |
| Caps + Enter | Open Rex |
| Caps + Shift + R | Reload SketchyBar |
| Caps + ; then Esc / R / F / H·J·K·L | Reload Rift / balance sizes / float window / join with neighbour |

## What's where

| Path | What it does |
|---|---|
| `bootstrap/install.sh` | One-shot setup: Homebrew → Brewfile → SbarLua → `~/.zshenv` → macOS defaults → start apps. Safe to re-run. |
| `bootstrap/Brewfile` | Every CLI tool, app and font. |
| `bootstrap/macos.sh` | Dock / Finder / keyboard / dark mode / hidden menu bar settings. |
| `rift/` | Tiling WM config (`config.toml`, hot-reloads on save). Caps Lock = Ctrl+Alt is the WM key. `run_on_start` tells SketchyBar about workspace changes. |
| `sketchybar/` | `sketchybarrc` starts `init.lua` with Homebrew's `lua`; `init.lua` loads SbarLua from `~/.local/share/sketchybar_lua/`. |
| `karabiner/` | Hotkeys. |
| `zsh/` | `.zshenv` (PATH, EDITOR), `.zprofile` (Homebrew), `.zshrc` (prompt, aliases, history). `~/.zshenv` points zsh here. |
| `git/`, `nvim/` | App configs. |
| `kitty/` | Old terminal config, kept for reference. Rex replaced kitty. |

## Everyday

- Add an app: `brew install --cask foo`, then add `cask "foo"` to `bootstrap/Brewfile`.
- See installed things missing from the Brewfile: `brew bundle cleanup --file bootstrap/Brewfile`
- Update everything: `brew update && brew upgrade`
- Rift: edits to `rift/config.toml` apply on save; after changing `run_on_start` or upgrading, `brew services restart rift`. Adding a workspace means updating `workspace_names` there and `WORKSPACES` in `sketchybar/init.lua`.
- Save changes: `git add -A && git commit -m "…" && git push`

`gh/hosts.yml` (GitHub token) and `raycast/` are gitignored on purpose.

## Leftovers on the current Mac (not part of this setup)

A new Mac won't have these, and nothing here uses them. Safe to remove when convenient:

- **Nix / nix-darwin**: `/nix`, `~/.nix-profile`, `~/nix-darwin/`, `/Applications/Nix Apps`, `~/Applications/Home Manager Apps` (old copies of Bitwarden, kitty, sioyek). Remove with `/nix/nix-installer uninstall`.
- **python.org Python 3.14** in `/Applications/Python 3.14` and its PATH lines in `~/.zprofile`. zsh ignores `~/.zprofile` (ZDOTDIR points to `~/.config/zsh`); Homebrew's `python@3.13` + `uv` is the real Python.
- **kitty** (`/Applications/kitty.app`): replaced by Rex, no longer in the Brewfile. Remove with `brew uninstall --cask kitty` (its config in `kitty/` stays).
- `~/.profile` (rustup's `. "$HOME/.cargo/env"`), which zsh doesn't read either.
