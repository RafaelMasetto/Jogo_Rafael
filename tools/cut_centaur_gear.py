"""Cuts what Gemini painted over the centaurs' two mannequins (art_source/gemini/centaur_gear_prompts.md and centaur_gear_2_prompts.md: the
chest pieces; centaur_barding_prompts.md: the bardings) back onto their canvas, a layer for the man and one for the woman. The mannequins'
picture is the bare bodies block for block (12 pictures' pixels a block), and Gemini gives it back only stretched, so every art pixel is read
from the middle of its own block: white and green are nothing, the rest is the piece, its colours brought down to a few flat ones.

    python tools/cut_centaur_gear.py chainmail gambeson      (the pictures' names in centaur/gear/ or centaur/barding/; none: all of them)
Writes, beside the painting, cut/<sex>_<name>.png (120 by 88, as centaur/frames/) and cut/<name>_check.png to look at: each body bare, dressed,
and the piece alone. Then tools/import_centaurs.gd puts them in the paper dolls in place of what the humans lend.
"""
import glob
import os
import sys
from collections import Counter

import numpy as np
from PIL import Image

FOLDER = "art_source/gemini/centaur/"
BLOCK = 12  # of the mannequins' picture
CANVAS = (120, 88)
# Where the mannequins' blocks lie on the canvas, and the blocks each of the two has to itself.
SEXES = {"male": ((12, -1), (0, 82)), "female": ((-58, -1), (82, 160))}
COLOURS = 14
SMALL = 3  # a speck of so few pixels, away from the piece, is the painter's dust


def green(c):
    return c[1] > c[0] + 24 and c[1] > c[2] + 24


def white(c):
    return min(c) > 236 and max(c) - min(c) < 14


def read(img, col, row):
    """A block's colour: the median of its middle half; None for the mannequin, "white" for the ground."""
    w, h = img.shape[1] / 160, img.shape[0] / 90
    x0, x1 = int((col + 0.28) * w), int((col + 0.72) * w) + 1
    y0, y1 = int((row + 0.28) * h), int((row + 0.72) * h) + 1
    c = tuple(int(v) for v in np.median(img[y0:y1, x0:x1].reshape(-1, 3), axis=0))
    return None if green(c) else "white" if white(c) else c


def flatten(colours):
    """The piece's few flat colours: k-means over every block of both figures, begun from the commonest, so the two are one piece."""
    pts = np.array(colours, float)
    seeds = [pts[0]]
    while len(seeds) < min(COLOURS, len({tuple(p) for p in colours})):  # the farthest from those there are
        d = np.min([((pts - s) ** 2).sum(1) for s in seeds], axis=0)
        seeds.append(pts[int(d.argmax())])
    mid = np.array(seeds)
    for _ in range(30):
        near = ((pts[:, None] - mid[None]) ** 2).sum(2).argmin(1)
        mid = np.array([pts[near == i].mean(0) if (near == i).any() else mid[i] for i in range(len(mid))])
    return lambda c: tuple(int(round(v)) for v in mid[((mid - np.array(c, float)) ** 2).sum(1).argmin()])


def parts(cells):
    left, out = set(cells), []
    while left:
        todo, part = [left.pop()], []
        while todo:
            x, y = todo.pop()
            part.append((x, y))
            for q in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                if q in left:
                    left.remove(q)
                    todo.append(q)
        out.append(part)
    return sorted(out, key=len, reverse=True)


def cut(path):
    name = os.path.splitext(os.path.basename(path))[0]
    img = np.array(Image.open(path).convert("RGB"))
    bodies = {s: Image.open("assets/units/paperdoll/centaur_%s/bare.png" % s).convert("RGBA") for s in SEXES}
    pieces, off = {}, {}
    for sex, ((dx, dy), (c0, c1)) in SEXES.items():
        body, piece = bodies[sex], {}
        wrong = seen = 0
        blocks = {(col, row): read(img, col, row) for row in range(90) for col in range(c0, c1)}
        # White on the body is the piece's light, unless it hangs together with the white outside: then it is the ground, showing
        # where Gemini drew the arm a block thinner (the women's far arm, 2026-12-24).
        ground = [q for q, c in blocks.items() if c == "white" and not (0 <= q[0] + dx < CANVAS[0] and 0 <= q[1] + dy < CANVAS[1] and body.getpixel((q[0] + dx, q[1] + dy))[3] > 127)]
        outside = set(ground)
        while ground:
            col, row = ground.pop()
            for q in ((col + 1, row), (col - 1, row), (col, row + 1), (col, row - 1)):
                if q not in outside and blocks.get(q) == "white":
                    outside.add(q)
                    ground.append(q)
        for row in range(90):
            for col in range(c0, c1):
                x, y = col + dx, row + dy
                if not (0 <= x < CANVAS[0] and 0 <= y < CANVAS[1]):
                    continue
                c, on = blocks[(col, row)], body.getpixel((x, y))[3] > 127
                seen += on
                wrong += (c is None) != on and not (on and c is not None and c != "white") and not (not on and c not in (None, "white"))
                if c == "white" and on and (col, row) not in outside:
                    c = (246, 244, 238)  # white on the body is the piece's brightest light: the body is green
                if c is not None and c != "white":
                    piece[(x, y)] = c
        for part in parts(piece)[1:]:
            if len(part) <= SMALL:
                for q in part:
                    del piece[q]
        pieces[sex], off[sex] = piece, 100.0 * wrong / seen
    flat = flatten([c for p in pieces.values() for c in p.values()])
    out = os.path.join(os.path.dirname(path), "cut")
    os.makedirs(out, exist_ok=True)
    check = Image.new("RGBA", (CANVAS[0] * 3, CANVAS[1] * 2), (92, 104, 84, 255))
    for n, (sex, piece) in enumerate(pieces.items()):
        layer = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
        for q, c in piece.items():
            layer.putpixel(q, flat(c) + (255,))
        layer.save(os.path.join(out, "%s_%s.png" % (sex, name)))
        for i, stack in enumerate(([bodies[sex]], [bodies[sex], layer], [layer])):
            for pic in stack:
                check.alpha_composite(pic, (CANVAS[0] * i, CANVAS[1] * n))
        print("%s %s: %d pixels, %d colours, %.1f%% of the mannequin moved" % (sex, name, len(piece), len({flat(c) for c in piece.values()}), off[sex]))
    check.resize((check.width * 5, check.height * 5), Image.NEAREST).save(os.path.join(out, name + "_check.png"))


names = sys.argv[1:]
found = [p for f in ("gear", "barding") for p in sorted(glob.glob(FOLDER + f + "/*.*")) if p.lower().endswith((".png", ".jpeg", ".jpg", ".webp"))]
found = [p for p in found if os.path.splitext(os.path.basename(p))[0] != "icons" and (not names or os.path.splitext(os.path.basename(p))[0] in names)]
if not found:
    sys.exit("nothing painted by that name")
for p in found:
    cut(p)
