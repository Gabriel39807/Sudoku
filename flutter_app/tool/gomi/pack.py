"""Packs the frames of animate.py into one looping WebP per mood.

python pack.py <frames_dir>
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

SRC = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'gomi')
MOODS = ('idle', 'happy', 'sad', 'cheer', 'sleepy')
FRAMES, SIDE = 24, 360
# How high each mood hops: the shadow shrinks while Gomi is in the air.
HOP = {'happy': 0.5, 'cheer': 1.0}

os.makedirs(OUT, exist_ok=True)
frames = {m: [Image.open(os.path.join(SRC, f'{m}_{f:02d}.png')).convert('RGBA') for f in range(FRAMES)] for m in MOODS}

# One square crop for every mood, so Gomi never changes size or place.
boxes = [im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox() for ims in frames.values() for im in ims]
left, top = min(b[0] for b in boxes), min(b[1] for b in boxes)
right, bottom = max(b[2] for b in boxes), max(b[3] for b in boxes)
floor = max(im.getchannel('A').getbbox()[3] for im in frames['idle'])
bottom = max(bottom, floor + 14)
side = max(right - left, bottom - top)
cx = (left + right) // 2
crop = (cx - side // 2, bottom - side, cx - side // 2 + side, bottom)
body = frames['idle'][0].getchannel('A').getbbox()
mid = (body[0] + body[2]) // 2 - 8


def shadow(size, lift):
    layer = Image.new('RGBA', size)
    w, h = 105 * (1 - 0.35 * lift), 20 * (1 - 0.35 * lift)
    ImageDraw.Draw(layer).ellipse((mid - w, floor - 8 - h, mid + w, floor - 8 + h), fill=(30, 8, 70, int(120 * (1 - 0.5 * lift))))
    return layer.filter(ImageFilter.GaussianBlur(8))


for mood, ims in frames.items():
    out = []
    for f, im in enumerate(ims):
        lift = HOP.get(mood, 0) * abs(math.sin(2 * math.pi * f / FRAMES))
        under = shadow(im.size, lift)
        under.alpha_composite(im)
        out.append(under.crop(crop).resize((SIDE, SIDE), Image.LANCZOS))
    path = os.path.join(OUT, f'{mood}.webp')
    out[0].save(path, save_all=True, append_images=out[1:], duration=83, loop=0, quality=82, method=6)
    out[0].save(os.path.join(OUT, f'{mood}_still.webp'), quality=90, method=6)
    print(mood, os.path.getsize(path) // 1024, 'KB')
