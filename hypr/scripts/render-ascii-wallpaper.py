#!/usr/bin/env python3
"""Render asciify-engine text output into Marathon Mono wallpapers.

The text comes from the asciify.org engine (``npx asciify-engine ... -f text``);
this script only styles the characters to match the rice palette: grayscale
for neutral areas, green for cool highlights, red for warm highlights.
"""
from pathlib import Path
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

W, H = 1920, 1200
SS = 2  # supersample factor
BG = (11, 11, 11)
GREEN = (138, 255, 158)
RED = (255, 95, 95)
MUTED = (85, 85, 85)
SUBTLE = (140, 140, 140)
FONT = "/usr/share/fonts/TTF/BigBlueTerm437NerdFontMono-Regular.ttf"
CHARS = " .:-=+*#%@"


def font_at(size):
    return ImageFont.truetype(FONT, size)


def ramp_index(ch):
    if ch in CHARS:
        return CHARS.index(ch) / (len(CHARS) - 1)
    return 0.45


import os

MODE = os.environ.get("ASCII_COLOR", "duotone")  # duotone | mono | gray


def pick_color(rgb, t):
    """Map a source pixel to the rice's gray/green/red palette."""
    if MODE == "mono":
        k = 0.32 + 0.68 * t
        return tuple(int(v * k) for v in GREEN)
    if MODE == "gray":
        v = int(52 + 184 * t)
        return (v, v, v)

    r, g, b = [int(v) for v in rgb]
    mx, mn = max(r, g, b), min(r, g, b)
    sat = mx - mn

    # Warm, saturated pixels become the red accent (neon, warnings).
    if sat > 52 and r >= g + 22 and r >= b + 12:
        k = 0.42 + 0.58 * t
        return tuple(int(v * k) for v in RED)
    # Cool/cyan pixels become the green accent.
    if sat > 48 and (b >= r + 20 or g >= r + 16):
        k = 0.30 + 0.66 * t
        return tuple(int(v * k) for v in GREEN)
    # Everything else is grayscale driven by character density.
    v = int(52 + 184 * t)
    return (v, v, v)


def add_hud(img):
    d = ImageDraw.Draw(img)
    f_small = font_at(30)
    f_tiny = font_at(22)
    pad = 56
    d.text((pad, 64), "MARATHON // ASCII", font=f_small, fill=GREEN)
    d.text((pad, 98), "ASCIFFY ENGINE // SYS.04", font=f_tiny, fill=MUTED)
    d.text((W - pad, 64), "UESC // 3012", font=f_tiny, fill=SUBTLE, anchor="ra")
    d.text((pad, H - 78), "DURANDAL // DECK 04", font=f_tiny, fill=MUTED)
    d.text((W - pad, H - 78), "[ OK ]", font=f_small, fill=GREEN, anchor="ra")
    return img


def scanlines(img):
    a = np.asarray(img, dtype=np.float32)
    a[::3] *= 0.992
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def vignette(img):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
    v = np.clip(1.0 - 0.28 * np.clip(d - 0.35, 0, 1.4), 0, 1)
    a = np.asarray(img, dtype=np.float32) * v[:, :, None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def render(txt_path, src_path, out_path):
    lines = Path(txt_path).read_text().splitlines()
    rows = len(lines)
    cols = max(len(line) for line in lines)

    # Fit the monospace grid inside the frame.
    ref = font_at(100)
    cw = ref.getlength("M") / 100.0
    lh = (ref.getmetrics()[0] + ref.getmetrics()[1]) / 100.0
    size = min((W * 0.90) / (cols * cw), (H * 0.84) / (rows * lh))
    f = font_at(max(6, int(size * SS)))
    cell_w = f.getlength("M")
    cell_h = sum(f.getmetrics())

    canvas = Image.new("RGB", (W * SS, H * SS), BG)
    d = ImageDraw.Draw(canvas)

    src = Image.open(src_path).convert("RGB").resize((cols, rows), Image.LANCZOS)
    src_px = np.asarray(src)

    x0 = (W * SS - cols * cell_w) / 2
    y0 = (H * SS - rows * cell_h) / 2

    for r, line in enumerate(lines):
        for c, ch in enumerate(line[:cols]):
            if ch == " ":
                continue
            t = ramp_index(ch)
            color = pick_color(src_px[r, c], t)
            d.text((x0 + c * cell_w, y0 + r * cell_h), ch, font=f, fill=color)

    img = canvas.resize((W, H), Image.LANCZOS)
    img = vignette(img)
    img = scanlines(img)
    img = add_hud(img)
    img.save(out_path, "PNG", optimize=True)
    print(f"wrote {out_path}  ({cols}x{rows} chars, font {size:.1f}px)")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: render-ascii-wallpaper.py <text> <source-image> <out.png>")
    render(sys.argv[1], sys.argv[2], sys.argv[3])
