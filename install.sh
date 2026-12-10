#!/usr/bin/env bash
# Symlink this rice repo into ~/.config so apps keep using their normal paths.
# Safe to re-run.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$CONFIG"

links=(
  .luarc.json
  btop
  fish
  hypr
  kitty
  mako
  nvim
  quickshell
  rofi
  starship.toml
  tmux
  waybar
)

for item in "${links[@]}"; do
  src="$REPO/$item"
  dest="$CONFIG/$item"

  if [[ ! -e "$src" ]]; then
    echo "skip: $src does not exist" >&2
    continue
  fi

  if [[ -L "$dest" ]]; then
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      echo "ok: $dest"
      continue
    fi
    echo "relink: $dest (was $current)"
    ln -sfn "$src" "$dest"
  elif [[ -e "$dest" ]]; then
    echo "ERROR: $dest exists and is not a symlink; not overwriting." >&2
    echo "Move it aside or delete it, then re-run this script." >&2
    exit 1
  else
    ln -s "$src" "$dest"
    echo "linked: $dest -> $src"
  fi
done

# Nested config files whose parent directories also contain package-managed
# data (cava shaders/themes, neofetch extras). Link only the file.
file_links=(
  cava/config
  neofetch/config.conf
)

for item in "${file_links[@]}"; do
  src="$REPO/$item"
  dest="$CONFIG/$item"

  if [[ ! -e "$src" ]]; then
    echo "skip: $src does not exist" >&2
    continue
  fi

  mkdir -p "$(dirname "$dest")"

  if [[ -L "$dest" ]]; then
    current="$(readlink "$dest")"
    if [[ "$current" == "$src" ]]; then
      echo "ok: $dest"
      continue
    fi
    echo "relink: $dest (was $current)"
    ln -sfn "$src" "$dest"
  elif [[ -e "$dest" ]]; then
    backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    echo "backup: $dest -> $backup"
    ln -s "$src" "$dest"
  else
    ln -s "$src" "$dest"
    echo "linked: $dest -> $src"
  fi
done

# Link the wallpaper timer into the systemd user directory. The installed
# copies were previously regular files, which meant repo edits never reached
# the running units.
SYSTEMD_DIR="$CONFIG/systemd/user"
mkdir -p "$SYSTEMD_DIR"

for unit in awww-wallpaper.service awww-wallpaper.timer; do
  src="$REPO/hypr/scripts/$unit"
  dest="$SYSTEMD_DIR/$unit"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "ok: $dest"
    continue
  fi

  if [[ -e "$dest" && ! -L "$dest" ]]; then
    backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    echo "backup: $dest -> $backup"
  fi

  ln -sfn "$src" "$dest"
  echo "linked: $dest -> $src"
done

if command -v systemctl >/dev/null 2>&1; then
  systemctl --user daemon-reload || true
  systemctl --user enable --now awww-wallpaper.timer || true
fi

if [[ ! -f "$REPO/tmux/plugins/tpm/tpm" ]]; then
  echo "note: tmux plugins are missing; reinstall tpm/plugins into $REPO/tmux/plugins" >&2
fi

if ! command -v mako >/dev/null 2>&1; then
  echo "note: mako is not installed; install it for desktop notifications (sudo pacman -S mako)" >&2
fi
