"""Brings a layer painted over the mannequin back to the mannequin's size (2026-12-25), painting nothing again: Gemini drew the buckler over the
elf woman's spear thrust right, but every figure in it a quarter larger, and the bake lays a layer where the bare sheet's figure stands.
Each frame is scaled by the figures' heights and set so that the dummy's feet and back lie on the mannequin's. Python and PIL.

    python tools/fit_layer.py LAYER MANNEQUIN OUT.png COLSxROWS

Keep the painted one outside the folder (in its first/): the bake reads every picture in it.
"""
import sys

import numpy as np
from PIL import Image

layer_path, dummy_path, out_path, grid = sys.argv[1:5]
cols, rows = (int(v) for v in grid.split("x"))
dummy = Image.open(dummy_path).convert("RGB")
layer = Image.open(layer_path).convert("RGB")
W, H = dummy.size
layer = layer.resize((W, H), Image.LANCZOS)


def cells(img):
    return [img.crop((k % cols * W // cols, k // cols * H // rows, (k % cols + 1) * W // cols, (k // cols + 1) * H // rows)) for k in range(cols * rows)]


def figure(cell):
    """The left edge, top and foot of the green figure."""
    a = np.asarray(cell).astype(int)
    green = a[..., 1] - np.maximum(a[..., 0], a[..., 2]) > 40
    x, y = np.where(green.sum(0) > 3)[0], np.where(green.sum(1) > 3)[0]
    return x.min(), y.min(), y.max() + 1


painted, wanted = cells(layer), cells(dummy)
boxes = [(figure(p), figure(w)) for p, w in zip(painted, wanted)]
scale = float(np.median([(w[2] - w[1]) / (p[2] - p[1]) for p, w in boxes]))
out = Image.new("RGB", (W, H), "white")
for k, (cell, (p, w)) in enumerate(zip(painted, boxes)):
    small = cell.resize((round(cell.width * scale), round(cell.height * scale)), Image.LANCZOS)
    room = Image.new("RGB", cell.size, "white")
    room.paste(small, (round(w[0] - p[0] * scale), round(w[2] - p[2] * scale)))
    out.paste(room, (k % cols * W // cols, k // cols * H // rows))
out.save(out_path)
print(out_path, "scaled by %.3f" % scale)
