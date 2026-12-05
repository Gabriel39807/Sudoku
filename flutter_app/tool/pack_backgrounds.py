"""Turns the baked PNGs into the WebP files the app ships."""
import time
import pathlib

from PIL import Image

for png in pathlib.Path('build/backgrounds').rglob('*.png'):
    target = pathlib.Path('assets/cosmetics/backgrounds') / png.parent.name / (png.stem + '.webp')
    target.parent.mkdir(parents=True, exist_ok=True)
    for attempt in range(30):
        try:
            Image.open(png).convert('RGB').save(target, quality=86, method=6)
            break
        except OSError:  # OneDrive holds the file while it syncs
            if attempt == 29:
                raise
            time.sleep(1)
