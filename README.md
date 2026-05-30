# nvim-config

Portable Neovim config for macOS.

This repo tracks the full `~/.config/nvim` configuration in `nvim/`, including
`init.lua`, Lua plugin specs, and `lazy-lock.json` for reproducible plugin
versions.

## Install On A New Mac

Clone or copy this repo, then run:

```sh
cd ~/nvim-config
./install.sh --brew --sync
```

What the installer does:

- Installs command-line dependencies from `Brewfile` when `--brew` is passed.
- Backs up an existing `~/.config/nvim` to `~/.config/nvim.backup.<timestamp>`.
- Copies this repo's `nvim/` directory to `~/.config/nvim`.
- Creates the undo, swap, and backup directories used by the config.
- Runs `nvim --headless "+Lazy! sync" +qa` when `--sync` is passed.

If Homebrew is not installed, install it first from https://brew.sh/ or omit
`--brew` and install the packages another way.

## Manual Install

```sh
mkdir -p ~/.config
cp -R nvim ~/.config/nvim
mkdir -p ~/.vim/swapfiles ~/.vim/undo ~/.vim/backup
nvim
```

On first launch, the config bootstraps `lazy.nvim` and installs plugins.

## Update This Repo From The Live Config

After changing your active Neovim config, refresh this repo with:

```sh
rsync -a --delete ~/.config/nvim/ ~/nvim-config/nvim/
cd ~/nvim-config
git status
git add .
git commit -m "Update nvim config"
```

## Push To A Remote

```sh
cd ~/nvim-config
git remote add origin git@github.com:YOUR_USER/nvim-config.git
git branch -M main
git push -u origin main
```

