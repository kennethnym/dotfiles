#!/bin/bash
set -euo pipefail

for arg in "$@"; do
  # allows: ./install.sh macos   (sets $macos=1)
  declare "${arg}=1"
done

if [[ -n "${macos:-}" ]]; then
  linux=""
else
  linux=1
fi

mkdir -p "$HOME/.config"

# install neovim config
if [ ! -d "$HOME/.config/nvim" ]; then
  ln -s "$HOME/dotfiles/nvim" "$HOME/.config/nvim" || :
fi

# install zellij config
if [ ! -d "$HOME/.config/zellij" ]; then
  ln -s "$HOME/dotfiles/zellij" "$HOME/.config/zellij" || :
fi

# install starship config
ln -s "$HOME/dotfiles/starship.toml" "$HOME/.config/starship.toml" || :

if [ ! -n "${linux:-}" ]; then
  # macos-only configs
  ln -s "$HOME/dotfiles/aerospace.toml" "$HOME/.aerospace.toml" || :

  if [ ! -d "$HOME/.config/sketchybar" ]; then
    ln -s "$HOME/dotfiles/sketchybar" "$HOME/.config/sketchybar" || :
  fi
  if [ ! -d "$HOME/.config/borders" ]; then
    ln -s "$HOME/dotfiles/borders" "$HOME/.config/borders" || :
  fi
  if [ ! -d "$HOME/.config/neovide" ]; then
    ln -s "$HOME/dotfiles/neovide" "$HOME/.config/neovide" || :
  fi
  if [ ! -d "$HOME/.config/ghostty" ]; then
    ln -s "$HOME/dotfiles/ghostty" "$HOME/.config/ghostty" || :
  fi
else
  # linux-only configs
  if [ ! -d "$HOME/.config/sway" ]; then
    ln -s "$HOME/dotfiles/sway" "$HOME/.config/sway" || :
  fi
  if [ ! -d "$HOME/.config/waybar" ]; then
    ln -s "$HOME/dotfiles/waybar" "$HOME/.config/waybar" || :
  fi
  if [ ! -d "$HOME/.config/rofi" ]; then
    ln -s "$HOME/dotfiles/rofi" "$HOME/.config/rofi" || :
  fi
  if [ ! -d "$HOME/.config/dunst" ]; then
    ln -s "$HOME/dotfiles/dunst" "$HOME/.config/dunst" || :
  fi
fi

