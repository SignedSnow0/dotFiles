#!/usr/bin/env bash
# Regenerate the ASCII wallpapers from Marathon key art with the
# asciify.org engine (the same `asciify-engine` package the site uses).
#
# The key art is Bungie's public press-kit image:
#   https://press.bungie.com/Marathon-Gameplay-Reveal-Press-Kit
#   mrthn_KeyArt-Reveal16x9.jpg
#
# Requirements: node/npx >= 18, ImageMagick, python3 + pillow/numpy.
#
# Usage:
#   asciify-wallpapers.sh /path/to/mrthn_KeyArt-Reveal16x9.jpg
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")/../.." && pwd)"
SRC="${1:-$HOME/Pictures/Marathon/mrthn_KeyArt-Reveal16x9.jpg}"
ART="$REPO/hypr/ascii-art"
WALLS="$REPO/hypr/wallpapers"

[[ -f "$SRC" ]] || { echo "asciify-wallpapers: no key art at $SRC" >&2; exit 1; }
command -v magick >/dev/null || { echo "asciify-wallpapers: ImageMagick is required" >&2; exit 1; }
command -v npx >/dev/null || { echo "asciify-wallpapers: node/npx is required" >&2; exit 1; }

mkdir -p "$ART" "$WALLS"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Panel crops from the 4000x2250 key art.
magick "$SRC" -crop 1680x1050+1000+0 +repage -resize 1920x1200 "$TMP/runner.png"
magick "$SRC" -crop 1260x787+2740+80 +repage -resize 1920x1200 "$TMP/ai.png"
magick "$SRC" -resize 1920x1080 -background '#0b0b0b' -gravity center \
  -extent 1920x1200 "$TMP/full.png"

# Crush the midtones so the character ramp keeps its negative space.
magick "$TMP/full.png" -colorspace Gray -auto-level -gamma 1.35 \
  -contrast-stretch 1%x1% "$TMP/full-pre.png"
magick "$TMP/runner.png" -colorspace Gray -auto-level -gamma 1.5 \
  -contrast-stretch 2%x2% "$TMP/runner-pre.png"
magick "$TMP/ai.png" -colorspace Gray -auto-level -gamma 1.6 \
  -contrast-stretch 2%x2% "$TMP/ai-pre.png"

convert_one() {
  local name="$1" cols="$2"
  echo "asciify: $name (${cols} cols)"
  npx -y asciify-engine "$TMP/$name-pre.png" -f text -w "$cols" \
    --tone -c standard --dither ordered >"$ART/$name.txt"
  python3 "$REPO/hypr/scripts/render-ascii-wallpaper.py" \
    "$ART/$name.txt" "$TMP/$name.png" "$WALLS/asciify-$name.png"
}

convert_one full 220
convert_one runner 110
convert_one ai 100

echo "done: $WALLS/asciify-*.png"
