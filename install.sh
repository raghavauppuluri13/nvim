#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--brew] [--sync]

Options:
  --brew   Install macOS dependencies with Homebrew using ./Brewfile.
  --sync   Run lazy.nvim plugin sync after installing the config.
  -h, --help
           Show this help.
USAGE
}

install_brew=false
sync_plugins=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --brew)
      install_brew=true
      ;;
    --sync)
      sync_plugins=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
source_dir="$repo_dir/nvim"
target_dir="$HOME/.config/nvim"

if [[ ! -d "$source_dir" ]]; then
  echo "Missing config directory: $source_dir" >&2
  exit 1
fi

if [[ "$install_brew" == true ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is not installed. Install it from https://brew.sh/ and rerun this script." >&2
    exit 1
  fi
  brew bundle --file="$repo_dir/Brewfile"
fi

mkdir -p "$HOME/.config"

if [[ -e "$target_dir" || -L "$target_dir" ]]; then
  timestamp="$(date +%Y%m%d-%H%M%S)"
  backup_dir="$HOME/.config/nvim.backup.$timestamp"
  mv "$target_dir" "$backup_dir"
  echo "Backed up existing config to $backup_dir"
fi

mkdir -p "$target_dir"
cp -R "$source_dir/." "$target_dir/"

mkdir -p "$HOME/.vim/swapfiles" "$HOME/.vim/undo" "$HOME/.vim/backup"

if [[ "$sync_plugins" == true ]]; then
  if ! command -v nvim >/dev/null 2>&1; then
    echo "nvim is not installed. Rerun with --brew or install Neovim manually." >&2
    exit 1
  fi
  nvim --headless "+Lazy! sync" +qa
fi

echo "Installed Neovim config to $target_dir"
