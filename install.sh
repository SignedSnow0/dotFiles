#!/usr/bin/env bash
# Symlink this rice repo into ~/.config so apps keep using their normal paths.
# Safe to re-run.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

links=(
  .luarc.json
  fish
  hypr
  kitty
  nvim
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

if [[ ! -f "$REPO/tmux/plugins/tpm/tpm" ]]; then
  echo "note: tmux plugins are missing; reinstall tpm/plugins into $REPO/tmux/plugins" >&2
fi
