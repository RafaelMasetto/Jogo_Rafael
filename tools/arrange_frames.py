"""Puts a painted bare sheet's frames in another order, or a little to one side of their cells (2026-12-24), without painting anything again:
for a sheet whose frames are each right but where one comes too soon, or where the thing to be held needs room at a cell's edge.
The bake places every frame by its own legs, so a frame moved sideways plays exactly as before. Python and PIL.

    python tools/arrange_frames.py SOURCE OUT COLSxROWS [order=1,2,3,...] [shift=FRAME:PIXELS,FRAME:PIXELS...]

order: the painted frames (counted from 1) in the order they are to stand; shift: a frame of the NEW sheet, and how many of the
source's pixels it moves to the right. Stops if a figure would leave its cell. E.g. the elf woman's throws:
    python tools/arrange_frames.py .../throws/actions_painted.jpeg .../throws/actions_bare.png 6x4 order=1,2,3,4,5,7,6,8 shift=3:40,4:36,5:40,6:30
(an order shorter than the sheet leaves the rest as they are)
"""
import sys

import numpy as np
from PIL import Image

source, out = sys.argv[1:3]
cols, rows = (int(v) for v in sys.argv[3].split("x"))
more = dict(a.split("=", 1) for a in sys.argv[4:])
count = cols * rows
order = [int(v) for v in more.get("order", "").split(",") if v]
order += list(range(len(order) + 1, count + 1))
if sorted(order) != list(range(1, count + 1)):
    sys.exit("order: each frame once")
shift = {int(k): int(v) for k, v in (p.split(":") for p in more.get("shift", "").split(",") if p)}
sheet = Image.open(source).convert("RGB")
w, h = sheet.size
box = lambda k: (k % cols * w // cols, k // cols * h // rows, (k % cols + 1) * w // cols, (k // cols + 1) * h // rows)
new = Image.new("RGB", (w, h), "white")
for place in range(count):
    cell = sheet.crop(box(order[place] - 1))
    by = shift.get(place + 1, 0)
    ink = np.where((np.asarray(cell.convert("L")) < 200).any(0))[0]
    if ink.min() + by < 2 or ink.max() + by > cell.width - 3:
        sys.exit("frame %d: moved by %d the figure leaves its cell (it stands from %d to %d of %d)" % (place + 1, by, ink.min(), ink.max(), cell.width))
    left, top = box(place)[:2]
    if by:
        moved = Image.new("RGB", cell.size, "white")
        moved.paste(cell, (by, 0))
        cell = moved
    new.paste(cell, (left, top))
new.save(out)
print(out, new.size)
