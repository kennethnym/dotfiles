#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$HOME/dotfiles"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
backed_up=0

for arg in "$@"; do
  # allows: ./install.sh macos   (sets $macos=1)
  declare "${arg}=1"
done

if [[ -n "${macos:-}" ]]; then
  linux=""
else
  linux=1
fi

link_path() {
  local src="$1"
  local dst="$2"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "ok:   $dst -> $src"
    return
  fi

  mkdir -p "$(dirname "$dst")"

  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/"
    backed_up=1
    echo "bak:  $dst -> $BACKUP_DIR/$(basename "$dst")"
  fi

  ln -s "$src" "$dst"
  echo "link: $dst -> $src"
}

# Shared configs (Linux + macOS)
python3 "$DOTFILES/antigravity/sync.py"
for theme in "$DOTFILES"/antigravity/themes/*.json; do
  link_path "$theme" "$HOME/.gemini/antigravity-cli/themes/${theme##*/}"
done

link_path "$DOTFILES/nvim"          "$HOME/.config/nvim"
link_path "$DOTFILES/neru"          "$HOME/.config/neru"
link_path "$DOTFILES/zellij"        "$HOME/.config/zellij"
link_path "$DOTFILES/starship.toml" "$HOME/.config/starship.toml"
link_path "$DOTFILES/ghostty"       "$HOME/.config/ghostty"
link_path "$DOTFILES/zed"           "$HOME/.config/zed"
link_path "$DOTFILES/.wezterm.lua"  "$HOME/.wezterm.lua"

if [[ -z "${linux:-}" ]]; then
  # macOS-only configs
  link_path "$DOTFILES/aerospace.toml" "$HOME/.aerospace.toml"
else
  # Linux-only configs (Niri + Noctalia + Vicinae)
  link_path "$DOTFILES/niri"       "$HOME/.config/niri"
  link_path "$DOTFILES/noctalia"   "$HOME/.config/noctalia"
  link_path "$DOTFILES/vicinae"    "$HOME/.config/vicinae"
  link_path "$DOTFILES/fontconfig"    "$HOME/.config/fontconfig"
  link_path "$DOTFILES/gtk-3.0"       "$HOME/.config/gtk-3.0"
  link_path "$DOTFILES/gtk-4.0"       "$HOME/.config/gtk-4.0"
  link_path "$DOTFILES/environment.d" "$HOME/.config/environment.d"

  if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f || :
  fi
  if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface font-name 'Inter 11' || :
    gsettings set org.gnome.desktop.interface monospace-font-name 'CommitMono Nerd Font 11' || :
    gsettings set org.gnome.desktop.interface font-antialiasing 'grayscale' || :
    gsettings set org.gnome.desktop.interface font-hinting 'none' || :
  fi
fi

if [[ "$backed_up" -eq 1 ]]; then
  echo "Previous configs backed up to: $BACKUP_DIR"
fi
