"""Inks a scenery render and packs it as a transparent WebP.

python finish.py render.png out.webp      (expects render_id.png next to render.png)
"""
import sys
import time

import numpy as np
from PIL import Image, ImageChops, ImageEnhance, ImageFilter

src, out = sys.argv[1], sys.argv[2]
render = Image.open(src).convert("RGBA")
alpha = render.getchannel("A")
image = render.convert("RGB")
raw = np.asarray(Image.open(src.replace(".png", "_id.png")).convert("RGBA")).astype(np.int32)
ids = np.where(raw[:, :, 3] > 127, raw[:, :, 0] + raw[:, :, 1] * 256, 0)


def mask(array):
    return Image.fromarray((array * 255).astype(np.uint8), "L")


# Each piece casts a soft shadow on whatever is behind it.
for number_shift in ((12, 12),):
    things = mask(ids > 0)
    edge = np.zeros(ids.shape, dtype=bool)
    for axis in (0, 1):
        different = ids != np.roll(ids, 1, axis)
        edge |= different | np.roll(different, -1, axis)
    edge[0, :] = edge[-1, :] = edge[:, 0] = edge[:, -1] = False
    line = mask(edge).filter(ImageFilter.GaussianBlur(0.7)).point(lambda v: min(255, int(v * 1.15)))
    glow = mask(edge).filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(min(255, v * 1.6) * 0.28))
    image = Image.composite(Image.new("RGB", image.size, (44, 28, 86)), image, ImageChops.multiply(glow, things))
    ink = ImageEnhance.Color(image).enhance(1.35).point(lambda v: int(v * 0.58))
    image = Image.composite(ink, image, ImageChops.multiply(line, alpha))

image = ImageEnhance.Color(image).enhance(1.08)
result = image.convert("RGBA")
result.putalpha(alpha)
for attempt in range(6):
    try:
        result.save(out, quality=82, method=6)
        break
    except OSError:
        time.sleep(2)
