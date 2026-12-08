"""Packs the chest renders into the app assets.

Render every <look>_<step>.png with model.py, then: python pack.py <frames_dir>
Looks and colours: mini 2EA8FF, world FF9F1C, boss 8E5BFF, completion FF4FA3,
gold FFD23F. Steps (lid): 0 0.15 0.35 0.6 0.8 1.
"""
import os
import sys

from PIL import Image

SRC = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'chests')
LOOKS = ('mini', 'world', 'boss', 'completion', 'gold')
SIDE = 480

frames = {f'{look}_{i}': Image.open(os.path.join(SRC, f'{look}_{i}.png')).convert('RGBA')
          for look in LOOKS for i in range(6)}

# One square crop for every frame, so the chest never jumps as it opens.
boxes = [im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox() for im in frames.values()]
left, top = min(b[0] for b in boxes), min(b[1] for b in boxes)
right, bottom = max(b[2] for b in boxes), max(b[3] for b in boxes)
side = int(max(right - left, bottom - top) * 1.04)
cx = (left + right) // 2
crop = (cx - side // 2, bottom + side // 40 - side, cx - side // 2 + side, bottom + side // 40)

os.makedirs(OUT, exist_ok=True)
total = 0
for name, im in frames.items():
    path = os.path.join(OUT, f'{name}.webp')
    im.crop(crop).resize((SIDE, SIDE), Image.LANCZOS).save(path, quality=88, method=5)
    total += os.path.getsize(path)
print(len(frames), 'frames', total // 1024, 'KB')
