"""Step 43b: takes the specks out of a beast's cut frames (tools/cut_beast_sheet.gd, cut_beast_actions.gd): bits of the picture next door, too small to be
part of the animal and too far from it. With "LOOK:iron", also the white that shows through a hanging chain's links, which would twinkle: iron grey. Usage: python tools/clean_specks.py LOOK [LOOK ...]   (then tools/import_beast_animations.gd)"""
import glob, sys
from collections import deque
from PIL import Image

MOST = 8  # pixels
NEAR = 2  # tiles of the picture away from the animal

for arg in sys.argv[1:]:
    look, _, iron = arg.partition(":")
    n = 0
    for path in glob.glob(f"art_source/pixellab/anims_beasts/{look}/*/frame_*.png"):
        im = Image.open(path).convert("RGBA"); px = im.load(); w, h = im.size
        left = {(x, y) for x in range(w) for y in range(h) if px[x, y][3] > 0}
        parts = []
        while left:
            start = left.pop(); part = [start]; todo = deque(part)
            while todo:
                x, y = todo.popleft()
                for p in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                    if p in left:
                        left.remove(p); part.append(p); todo.append(p)
            parts.append(part)
        parts.sort(key=len, reverse=True)
        body = parts[0]
        for part in parts[1:]:
            if len(part) <= MOST and min(max(abs(a - c), abs(b - d)) for a, b in part for c, d in body) > NEAR:
                for p in part:
                    px[p] = (0, 0, 0, 0)
                n += 1
        if iron:
            for x in range(1, w - 1):
                for y in range(1, h - 1):
                    if px[x, y][3] and min(px[x, y][:3]) > 170 and sum(px[p][3] == 0 for p in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))) >= 2:
                        px[x, y] = (98, 98, 106, 255)
        im.save(path)
    print(look, n, "specks out")
