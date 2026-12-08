"""Finishes a world render: outlines, drop shadows, bloom, sparkles, darker edges.

python paint.py render.png out.png      (expects render_id.png next to render.png)
"""
import random
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

src, out = sys.argv[1], sys.argv[2]
# The picture repeats vertically: work with a wrapped margin and crop it at the end.
PAD = 96


def wrapped(path):
    a = np.asarray(Image.open(path).convert("RGB"))
    return np.pad(a, ((PAD, PAD), (0, 0), (0, 0)), mode="wrap")


image = Image.fromarray(wrapped(src))
raw = wrapped(src.replace(".png", "_id.png")).astype(np.int32)
ids = raw[:, :, 0] + raw[:, :, 1] * 256
w, h = image.size
unit = w / 1280


def mask(array):
    return Image.fromarray((array * 255).astype(np.uint8), "L")


def darken(base, amount, colour):
    return Image.composite(Image.new("RGB", base.size, colour), base, amount)


# Drop shadows on the ground, falling down and to the right.
things = mask(ids > 0)
shadow = ImageChops.offset(things, int(16 * unit), int(20 * unit)).filter(ImageFilter.GaussianBlur(9 * unit))
shadow = ImageChops.multiply(shadow, ImageChops.invert(things)).point(lambda v: int(v * 0.38))
image = darken(image, shadow, (52, 34, 92))

# Ink line wherever two different pieces meet.
edge = np.zeros(ids.shape, dtype=bool)
for axis in (0, 1):
    different = ids != np.roll(ids, 1, axis)
    edge |= different | np.roll(different, -1, axis)
line = mask(edge).filter(ImageFilter.GaussianBlur(0.8 * unit))
line = line.point(lambda v: min(255, int(v * 1.2)))
ink = ImageEnhance.Color(image).enhance(1.4).point(lambda v: int(v * 0.5))
image = Image.composite(ink, image, line)

# Soft bloom and richer colour.
bright = image.point(lambda v: max(0, v - 190) * 2).filter(ImageFilter.GaussianBlur(14 * unit))
image = ImageChops.screen(image, bright.point(lambda v: int(v * 0.45)))
image = ImageEnhance.Color(image).enhance(1.12)
image = ImageEnhance.Brightness(image).enhance(1.04)

# Edges sink a little so the lit path leads the eye.
x = np.abs(np.linspace(-1, 1, w))
side = np.clip((x - 0.45) / 0.55, 0, 1) ** 1.6
vignette = Image.fromarray((np.tile(side, (h, 1)) * 80).astype(np.uint8), "L")
image = darken(image, vignette, (24, 22, 70))

# Sparkles near the edges.
random.seed(7)
stars = Image.new("L", (w, h), 0)
draw = ImageDraw.Draw(stars)
for _ in range(46):
    cx = random.choice((random.uniform(0.03, 0.31), random.uniform(0.69, 0.97))) * w
    cy = random.uniform(0.01, 0.99) * h
    r = random.uniform(6, 15) * unit
    t = r * 0.18
    tall = h - 2 * PAD
    base = cy / h * tall + PAD
    for cy in (base - tall, base, base + tall):
        draw.polygon([(cx, cy - r), (cx + t, cy - t), (cx + r, cy), (cx + t, cy + t),
                      (cx, cy + r), (cx - t, cy + t), (cx - r, cy), (cx - t, cy - t)], fill=235)
glow = stars.filter(ImageFilter.GaussianBlur(5 * unit))
image = darken(image, glow, (255, 240, 170))
image = darken(image, stars, (255, 255, 240))
image.crop((0, PAD, w, h - PAD)).save(out, quality=90)
