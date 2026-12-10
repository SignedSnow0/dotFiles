#!/usr/bin/env bash
# Print the number of pending package updates.
# Prefer yay so AUR updates are included, then fall back to repo-only tools.
set -uo pipefail

if command -v yay >/dev/null 2>&1; then
  count="$(timeout 20 yay -Qu --quiet 2>/dev/null | wc -l)"
elif command -v checkupdates >/dev/null 2>&1; then
  count="$(timeout 20 checkupdates 2>/dev/null | wc -l)"
else
  count="$(pacman -Qu 2>/dev/null | wc -l)"
fi

echo "${count//[[:space:]]/}"
