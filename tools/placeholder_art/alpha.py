"""Recolors the direwolf sheet into the Alpha Wolf: black coat, silver mane, red eyes. Needs Pillow."""
import os
from PIL import Image
here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/sprites/creatures/")
im = Image.open(here + "direwolf.png").convert("RGBA")
px = im.load()
RAMP = [(34, (12, 11, 20)), (50, (25, 26, 42)), (66, (43, 47, 70)), (82, (92, 102, 132)), (100, (150, 163, 194)), (999, (222, 232, 248))]
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if not a or (r, g, b) == (32, 22, 36): continue
        if r > 150 and r > b * 1.25: px[x, y] = (255, min(255, g // 2 + 20), 48, a); continue
        v = (r + g + b) / 3
        px[x, y] = next(c for top, c in RAMP if v < top) + (a,)
im.save(here + "alpha_wolf.png")
