"""A row of creatures on white (their other looks, one Gemini picture) cut apart by shape, not by columns, for their wings and hands reach over one another, and each shrunk to a still.

Usage: python tools/split_looks.py PICTURE HEIGHT NAME,NAME,... [white]     ("-" skips one; NAME is its folder in art_source/pixellab/beasts)
The figures are taken as the largest shapes, left to right; crumbs (a drop, a loose feather) go with the nearest one. HEIGHT is the tallest one's: the others keep their size beside it. Then tools/import_beasts.gd.
Used (2026-12-26): bronze_bird_looks 39, bronze_shrike_looks 37, old_bronze_looks 78, drowned_looks 47, rusalka_looks 57 white."""
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

OUT = "art_source/pixellab/beasts/"


def shapes(ink):
    """Each inked pixel's shape, by joining runs of rows: a number per shape, 0 where there is none."""
    h, w = ink.shape; mark = np.zeros((h, w), int); up = [0]
    def root(i):
        while up[i] != i: up[i] = up[up[i]]; i = up[i]
        return i
    for y in range(h):
        x = 0
        while x < w:
            if not ink[y, x]: x += 1; continue
            a = x
            while x < w and ink[y, x]: x += 1
            near = sorted({root(i) for i in mark[y - 1, max(0, a - 1):x + 1] if i}) if y else []
            if not near: up.append(len(up)); near = [len(up) - 1]
            for i in near[1:]: up[root(i)] = near[0]
            mark[y, a:x] = near[0]
    return np.array([root(i) for i in range(len(up))])[mark]


def main():
    picture, tall, names = sys.argv[1], int(sys.argv[2]), sys.argv[3].split(","); im = Image.open(picture).convert("RGB"); a = np.asarray(im)
    mark = shapes(a.min(axis=2) < (238 if "white" in sys.argv else 215)); ids, size = np.unique(mark[mark > 0], return_counts=True); big = list(ids[np.argsort(-size)][:len(names)]); box = {}
    for i in ids: ys, xs = np.where(mark == i) if size[list(ids).index(i)] > 12 else ([], []); box[i] = (xs.min(), ys.min(), xs.max(), ys.max()) if len(xs) else None
    middle = lambda i: ((box[i][0] + box[i][2]) / 2, (box[i][1] + box[i][3]) / 2)
    of = {i: i for i in big}
    for i in ids:
        if i not in of and box[i]: of[i] = min(big, key=lambda b: np.hypot(max(box[b][0] - middle(i)[0], 0, middle(i)[0] - box[b][2]), max(box[b][1] - middle(i)[1], 0, middle(i)[1] - box[b][3])))
    big.sort(key=lambda i: middle(i)[0]); highest = max(box[i][3] - box[i][1] for i in big); jobs = []
    for i, name in zip(big, names):
        if name == "-": continue
        x0, y0, x1, y1 = box[i]; alien = np.isin(mark, [k for k in ids if of.get(k) != i]); p = np.pad(alien, 3); alien = np.any([p[3 + dy:3 + dy + a.shape[0], 3 + dx:3 + dx + a.shape[1]] for dy in range(-3, 4) for dx in range(-3, 4)], axis=0) & (mark != i)
        one = a.copy(); one[alien] = 255; f = os.path.join(tempfile.gettempdir(), name + "_look.png"); Image.fromarray(one).crop((max(0, x0 - 14), max(0, y0 - 14), min(im.width, x1 + 15), min(im.height, y1 + 15))).save(f)
        os.makedirs(OUT + name, exist_ok=True); jobs.append((name, f, subprocess.Popen([sys.executable, "tools/still_from_design.py", f, OUT + name + "/east.png", str(round(tall * (y1 - y0) / highest))] + (["white"] if "white" in sys.argv else []))))
    for name, f, p in jobs: p.wait(); os.remove(f); print(name, Image.open(OUT + name + "/east.png").size)


if __name__ == "__main__":
    main()
