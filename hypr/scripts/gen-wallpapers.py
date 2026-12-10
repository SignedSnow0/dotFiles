#!/usr/bin/env python3
"""Generate the Marathon Mono wallpaper set.

The wallpapers are simple, graphic compositions rendered in the rice palette
and finished with a 1-bit-ish ordered dither so they read like terminal art
without being literal ASCII.  Run this once to (re)build the PNGs in
``hypr/wallpapers``; the wallpaper timer only ever touches the PNGs.

Dependencies: python-pillow, python-numpy.
"""
from pathlib import Path
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1920, 1200
OUT = Path(__file__).resolve().parent.parent / "wallpapers"
OUT.mkdir(parents=True, exist_ok=True)

PALETTE = np.array([
    (11, 11, 11),
    (20, 20, 20),
    (30, 30, 30),
    (45, 45, 45),
    (66, 66, 66),
    (96, 96, 96),
    (140, 140, 140),
    (196, 196, 196),
    (232, 232, 232),
], dtype=np.uint8)

GREEN = (138, 255, 158)
RED = (255, 95, 95)
MUTED = (85, 85, 85)
SUBTLE = (140, 140, 140)
INK = (11, 11, 11)

BIG = "/usr/share/fonts/TTF/BigBlueTerm437NerdFontMono-Regular.ttf"

BAYER = np.array([
    [0, 32, 8, 40, 2, 34, 10, 42],
    [48, 16, 56, 24, 50, 18, 58, 26],
    [12, 44, 4, 36, 14, 46, 6, 38],
    [60, 28, 52, 20, 62, 30, 54, 22],
    [3, 35, 11, 43, 1, 33, 9, 41],
    [51, 19, 59, 27, 49, 17, 57, 25],
    [15, 47, 7, 39, 13, 45, 5, 37],
    [63, 31, 55, 23, 61, 29, 53, 21],
], dtype=np.float32) / 64.0


# ----------------------------------------------------------------- helpers --
def dither(gray):
    """Ordered-dither a 0..1 grayscale array into the palette."""
    gray = np.clip(gray, 0.0, 1.0)
    tile = np.tile(BAYER, (H // 8 + 2, W // 8 + 2))[:H, :W]
    levels = len(PALETTE) - 1
    v = gray + (tile - 0.5) * (1.0 / levels)
    idx = np.clip(np.round(v * levels).astype(np.int16), 0, levels)
    return Image.fromarray(PALETTE[idx], "RGB")


def vgrad(top, bottom):
    y = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]
    return (top + (bottom - top) * y) * np.ones((1, W), dtype=np.float32)


def radial(cx, cy, r, inner, outer):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / r
    return np.clip(inner + (outer - inner) * d, 0.0, 1.0)


def circle_mask(cx, cy, rx, ry=None):
    ry = rx if ry is None else ry
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    return ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2 <= 1.0


def ellipse_ring_mask(cx, cy, rx, ry, thickness):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.sqrt(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2)
    scale = min(rx, ry)
    return np.abs(d - 1.0) * scale <= thickness


def add_text(img, text, xy, size, fill, anchor="la", font=BIG):
    f = ImageFont.truetype(font, size)
    ImageDraw.Draw(img).text(xy, text, font=f, fill=fill, anchor=anchor)


def stars(img, n=120, seed=1, region=(0.0, 0.7)):
    rng = np.random.default_rng(seed)
    d = ImageDraw.Draw(img)
    for _ in range(n):
        x = int(rng.uniform(0, W))
        y = int(rng.uniform(region[0] * H, region[1] * H))
        r = 1 if rng.random() < 0.82 else 2
        c = int(rng.uniform(70, 210))
        d.ellipse([x - r, y - r, x + r, y + r], fill=(c, c, c))
    return img


def add_scanlines(img, alpha=14, step=3):
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for y in range(0, H, step):
        d.line([(0, y), (W, y)], fill=(0, 0, 0, alpha))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def add_vignette(img, strength=0.4):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.sqrt(((xx - W / 2) / (W / 2)) ** 2 + ((yy - H / 2) / (H / 2)) ** 2)
    v = np.clip(1.0 - strength * np.clip(d - 0.3, 0, 1.4), 0.0, 1.0)
    arr = np.asarray(img, dtype=np.float32) * v[:, :, None]
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")


def hud(img, left_top=("UESC MARATHON", "DURANDAL LINK ESTABLISHED"),
        left_bottom="MARATHON // MONO", right_bottom="SYS.04",
        right_top=None):
    d = ImageDraw.Draw(img)
    add_text(img, left_top[0], (48, 42), 20, SUBTLE)
    add_text(img, left_top[1], (48, 68), 15, MUTED)
    if right_top:
        add_text(img, right_top, (W - 48, 42), 18, MUTED, anchor="ra")
    add_text(img, left_bottom, (48, H - 58), 22, MUTED)
    add_text(img, right_bottom, (W - 48, H - 58), 20, GREEN, anchor="ra")
    return img


def save(img, name):
    img = add_vignette(img)
    img = add_scanlines(img)
    img.save(OUT / f"{name}.png", "PNG", optimize=True)
    print(f"wrote {name}.png")


# -------------------------------------------------------------------- sun --
def make_sun():
    cx, cy, r = int(W * 0.52), int(H * 0.36), 300
    gray = vgrad(0.0, 0.18)
    gray = np.where(circle_mask(cx, cy, r), radial(cx, cy, r, 1.0, 0.28), gray)
    ring = circle_mask(cx, cy, r + 11) & ~circle_mask(cx, cy, r - 2)
    gray = np.where(ring, 0.72, gray)
    img = dither(gray)
    img = stars(img, n=80, seed=4, region=(0.02, 0.55))

    d = ImageDraw.Draw(img)
    horizon = int(H * 0.66)
    d.rectangle([0, horizon, W, H], fill=INK)
    for amp, freq, phase, base, color in [
        (52, 0.011, 0.0, 0, (16, 16, 16)),
        (34, 0.019, 1.7, 18, (13, 13, 13)),
    ]:
        ridge = [(0, horizon + base)]
        for x in range(0, W + 80, 80):
            ridge.append((x, horizon + base - int(amp + amp * 0.7 * np.sin(x * freq + phase))))
        ridge += [(W, horizon + base), (W, H), (0, H)]
        d.polygon(ridge, fill=color)

    # Lone figure against the sun.
    fx, fy = int(W * 0.40), horizon + 6
    d.ellipse([fx - 13, fy - 180, fx + 13, fy - 154], fill=(0, 0, 0))
    d.polygon([(fx - 22, fy - 152), (fx + 22, fy - 152),
               (fx + 46, fy - 16), (fx - 46, fy - 16)], fill=(0, 0, 0))
    d.polygon([(fx - 18, fy - 16), (fx - 2, fy - 16),
               (fx - 8, fy + 36), (fx - 26, fy + 36)], fill=(0, 0, 0))
    d.polygon([(fx + 2, fy - 16), (fx + 18, fy - 16),
               (fx + 26, fy + 36), (fx + 8, fy + 36)], fill=(0, 0, 0))
    d.line([(fx + 30, fy - 150), (fx + 52, fy + 42)], fill=(0, 0, 0), width=5)
    d.line([(0, horizon), (W, horizon)], fill=GREEN, width=2)

    save(hud(img, right_bottom="SYS.04"), "sun")


# ------------------------------------------------------------------- ring --
def make_ring():
    cx, cy = W // 2, H // 2
    gray = radial(cx, cy, W * 0.65, 0.12, 0.0)
    ring = vgrad(0.92, 0.26)
    outer = circle_mask(cx, cy, 560, 330)
    inner = circle_mask(cx, cy, 470, 255)
    gray = np.where(outer & ~inner, ring, gray)
    edge = circle_mask(cx, cy, 480, 262) & ~circle_mask(cx, cy, 470, 255)
    gray = np.where(edge, 0.55, gray)
    img = dither(gray)

    d = ImageDraw.Draw(img)
    for x in (cx, cx - 560, cx + 560):
        d.ellipse([x - 9, cy - 9, x + 9, cy + 9], fill=GREEN)
    save(hud(img, left_top=("UESC MARATHON", "DURANDAL LINK ESTABLISHED"),
             right_top="SYS.04", right_bottom="[ OK ]"), "ring")


# ---------------------------------------------------------------- horizon --
def make_horizon():
    horizon = int(H * 0.70)
    gray = vgrad(0.0, 0.22)
    gray[horizon:] = vgrad(0.0, 0.05)[horizon:]

    # Planet with a ring, low on the right.
    pcx, pcy, pr = int(W * 0.70), horizon - 250, 170
    planet = radial(pcx - 50, pcy - 50, pr * 1.35, 0.95, 0.16)
    gray = np.where(circle_mask(pcx, pcy, pr), planet, gray)
    # Saturn-style ring band across the planet.
    band = circle_mask(pcx, pcy, pr + 260, 46) & ~circle_mask(pcx, pcy, pr - 5, 40)
    band &= ~(circle_mask(pcx, pcy, pr, pr) & ~circle_mask(pcx, pcy, pr, 30))
    gray = np.where(band, 0.42, gray)
    outer_ring = ellipse_ring_mask(pcx, pcy, pr + 250, 62, 2.5)
    gray = np.where(outer_ring, 0.68, gray)

    img = dither(gray)
    img = stars(img, n=150, seed=11, region=(0.01, 0.68))

    d = ImageDraw.Draw(img)
    d.rectangle([0, horizon, W, H], fill=INK)
    for amp, freq, phase, base, color in [
        (60, 0.009, 0.4, 0, (17, 17, 17)),
        (38, 0.017, 2.1, 22, (13, 13, 13)),
        (22, 0.031, 4.0, 40, (9, 9, 9)),
    ]:
        ridge = [(0, horizon + base)]
        for x in range(0, W + 60, 60):
            ridge.append((x, horizon + base - int(amp + amp * 0.6 * np.sin(x * freq + phase))))
        ridge += [(W, horizon + base), (W, H), (0, H)]
        d.polygon(ridge, fill=color)
    d.line([(0, horizon), (W, horizon)], fill=GREEN, width=2)

    # Small relay tower on the horizon.
    tx, ty = int(W * 0.26), horizon
    d.line([(tx, ty), (tx, ty - 150)], fill=(0, 0, 0), width=4)
    d.line([(tx - 26, ty), (tx, ty - 150), (tx + 26, ty)], fill=(0, 0, 0), width=2)
    d.ellipse([tx - 5, ty - 158, tx + 5, ty - 148], fill=GREEN)

    save(hud(img, right_top="SECTOR 7", right_bottom="UESC // 3012"), "horizon")


# ------------------------------------------------------------------- grid --
def make_grid():
    horizon = int(H * 0.56)
    gray = vgrad(0.0, 0.10)
    img = dither(gray)
    d = ImageDraw.Draw(img)
    vp = (W // 2, horizon)
    for x in range(-W, 2 * W, 120):
        d.line([(x, H), vp], fill=(55, 55, 55), width=1)
    for i in range(1, 19):
        y = int(horizon + (H - horizon) * (i / 18.0) ** 2)
        d.line([(0, y), (W, y)], fill=(55, 55, 55), width=1)

    sr = 210
    sun = radial(vp[0], vp[1] - 40, sr, 1.0, 0.14)
    mask = circle_mask(vp[0], vp[1] - 40, sr)
    sun_img = dither(np.where(mask, sun, 0.0))
    img = Image.composite(sun_img, img, Image.fromarray((mask * 255).astype(np.uint8), "L"))
    d = ImageDraw.Draw(img)
    d.line([(0, horizon), (W, horizon)], fill=GREEN, width=2)
    save(hud(img, left_top=("SECTOR 7", "GRID 1.5x"),
             right_bottom="DURANDAL"), "grid")


# ------------------------------------------------------------------ glyph --
def make_glyph():
    cx, cy = W // 2, H // 2 - 40
    gray = radial(cx, cy, W * 0.55, 0.14, 0.0)
    outer = circle_mask(cx, cy, 390)
    inner = circle_mask(cx, cy, 330)
    gray = np.where(outer & ~inner, vgrad(0.90, 0.24), gray)

    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    b = cy - cx
    dist = np.abs(yy - xx - b) / np.sqrt(2)
    slash = (dist < 28) & circle_mask(cx, cy, 330)
    gray = np.where(slash, 0.55, gray)
    img = dither(gray)

    d = ImageDraw.Draw(img)
    d.ellipse([cx - 12, cy - 12, cx + 12, cy + 12], fill=GREEN)
    add_text(img, "MARATHON", (W // 2, H - 156), 42, SUBTLE, anchor="ma")
    add_text(img, "DURANDAL", (W // 2, H - 108), 22, GREEN, anchor="ma")
    save(hud(img, left_top=("SYS.04", "UESC // 3012"),
             right_bottom="CLASS 1"), "glyph")


# ---------------------------------------------------------------- officer --
def make_officer():
    cx, cy = W // 2, int(H * 0.44)
    gray = radial(cx, cy, W * 0.66, 0.09, 0.0)

    # Helmet silhouette: dome on top, tapered jaw and chin.
    mask_img = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask_img)
    md.ellipse([cx - 248, cy - 322, cx + 248, cy + 128], fill=255)
    md.polygon([(cx - 248, cy - 60), (cx + 248, cy - 60),
                (cx + 176, cy + 286), (cx - 176, cy + 286)], fill=255)
    md.ellipse([cx - 176, cy + 196, cx + 176, cy + 356], fill=255)
    # Ear pods.
    md.ellipse([cx - 300, cy - 30, cx - 208, cy + 74], fill=255)
    md.ellipse([cx + 208, cy - 30, cx + 300, cy + 74], fill=255)
    helmet = np.asarray(mask_img, dtype=np.float32) / 255.0 > 0.5

    # Vertical light falloff + top-left highlight.
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    fall = 1.0 - np.clip((yy - (cy - 322)) / 700.0, 0, 1)
    shade = 0.22 + 0.34 * fall
    glow = np.clip(1.0 - np.sqrt((xx - (cx - 110)) ** 2 + (yy - (cy - 170)) ** 2) / 420.0, 0, 1)
    shade = np.clip(shade + glow * 0.22, 0, 1)
    gray = np.where(helmet, shade, gray)

    # Ear pods read darker.
    for ex in (cx - 254, cx + 254):
        gray = np.where(circle_mask(ex, cy + 22, 46), 0.16, gray)

    # Visor recess.
    visor = Image.new("L", (W, H), 0)
    ImageDraw.Draw(visor).rounded_rectangle(
        [cx - 226, cy - 66, cx + 226, cy + 128], radius=54, fill=255)
    visor = np.asarray(visor, dtype=np.float32) / 255.0 > 0.5
    gray = np.where(visor, 0.05, gray)

    # Brow plate just above the visor.
    brow = (np.abs(yy - (cy - 78)) < 6) & (np.abs(xx - cx) < 236) & helmet
    gray = np.where(brow, 0.60, gray)
    # Center ridge on the dome.
    ridge = (np.abs(xx - cx) < 3) & helmet & (yy < cy - 70)
    gray = np.where(ridge, 0.48, gray)

    # Cheek vents on the lower jaw.
    jaw = circle_mask(cx, cy + 262, 150, 80)
    for y in range(cy + 232, cy + 320, 20):
        vent = (np.abs(yy - y) < 4) & jaw
        gray = np.where(vent, 0.12, gray)

    # Sloped shoulders.
    shoulders = Image.new("L", (W, H), 0)
    sd = ImageDraw.Draw(shoulders)
    sd.polygon([(cx - 540, H), (cx - 300, cy + 360), (cx - 110, cy + 360), (cx - 150, H)], fill=255)
    sd.polygon([(cx + 540, H), (cx + 300, cy + 360), (cx + 110, cy + 360), (cx + 150, H)], fill=255)
    shoulders = np.asarray(shoulders, dtype=np.float32) / 255.0 > 0.5
    gray = np.where(shoulders, 0.17, gray)

    img = dither(gray)

    d = ImageDraw.Draw(img)
    # Glowing visor slit.
    d.rounded_rectangle([cx - 196, cy + 8, cx + 196, cy + 52], radius=22, fill=GREEN)
    d.rounded_rectangle([cx - 186, cy + 18, cx + 186, cy + 42], radius=12, fill=(16, 40, 20))
    # Red status sensors on the ear pods.
    for ex in (cx - 254, cx + 254):
        d.ellipse([ex - 8, cy - 6, ex + 8, cy + 10], fill=RED)
    # Collar lights.
    for x in range(cx - 96, cx + 97, 32):
        d.ellipse([x - 4, cy + 382, x + 4, cy + 390], fill=GREEN)
    # Panel seam down the jaw.
    d.line([(cx, cy + 150), (cx, cy + 300)], fill=(30, 30, 30), width=2)

    save(hud(img, left_top=("SECURITY OFFICER", "UESC MARATHON // CLASS 1"),
             right_top="SYS.04", right_bottom="DURANDAL"), "officer")


def main():
    make_sun()
    make_ring()
    make_horizon()
    make_grid()
    make_glyph()
    make_officer()
    print(f"wallpapers written to {OUT}")


if __name__ == "__main__":
    main()
