<<<<<<< HEAD
# dominic application config repo

This directory is for app-level configs that are intentionally separate from `~/nix-darwin`.

Suggested tracked directories:

- `aerospace/`
- `sketchybar/`
- any other app config directories you want to restore on a fresh machine

This repo's remote should be:

- `git@github.com:dlepo/dotfiles.git`

## First-time setup

Run once on this machine:

```bash
cd ~/.config
git init
git branch -M main
git remote add origin git@github.com:dlepo/dotfiles.git
```

## Add and push current config

```bash
cd ~/.config

# add the baseline files you want tracked
git add .gitignore README.md aerospace sketchybar

git commit -m "initialize app config repo"
git push -u origin main
```

## Daily change workflow (config repo)

Whenever you edit app config files in `~/.config`:

```bash
cd ~/.config

# check what changed
git status

# stage only intended config dirs/files
git add aerospace sketchybar
# add more as needed, e.g.:
# git add nvim karabiner

git commit -m "describe app config change"
git push origin main
```

## Fresh machine restore

```bash
# clone app configs
git clone git@github.com:dlepo/dotfiles.git ~/.config

# then reload apps after files are in place
aerospace reload-config
sketchybar --reload
```
=======
# dotfiles
pretty self explanatory tbh
>>>>>>> 4d17b2ba6109e797c4a275f1516f2a932c21b02d
