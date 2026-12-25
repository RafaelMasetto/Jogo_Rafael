"""Cuts the centaurs' sheets painted in Gemini (art_source/gemini/centaur_prompts.md: twelve frames of one move, 4 columns by 3 rows) into frames of
true pixels: each sheet is read on its own grid, every pixel takes the nearest colour of that centaur's clean still, and the frames stay where they stand in
their cells, so a gallop rises and falls and nobody slides; the whole move is then set so that its first frame's hooves and waist lie where the still's do.

    python tools/cut_centaur_sheets.py            both, all four moves
Writes art_source/gemini/centaur/frames/<sex>_<idle|gallop|hit|death, and each blow that is painted>.png (12 frames side by side on one canvas, clear ground) and <sex>_preview.gif, and prints for each
frame its height and its count of colours' worth of pixels, to see at once a frame that shrank or jumped.
"""
import glob
import os

import numpy as np
from PIL import Image

D = "art_source/gemini/centaur/"
CANVAS = (120, 88)      # wide enough for a gallop with its tail, high enough for a stagger
FEET, WAIST = 80, 72    # where the still's lowest hoof and its human half's middle stand on it
TIME = {"idle": 110, "gallop": 50, "hit": 45, "death": 80}
# Their blows and shots (centaur_blows_prompts.md, 2026-12-25): each is cut as soon as its sheet is there.
BLOWS = ("thrust", "shoot", "cut", "heavy", "throw", "crossbow", "hooves")
# Frames left out, counted from 1: in the man's death the seventh has him up again, a front leg lifted, after both his knees are on the ground. The last frame, which
# stays on the field, is held in their place, so a move is always twelve.
LEAVE_OUT = {("male", "death"): [7]}


def edges(a, axis):
    """Where the colours change along an axis, the slow part taken out."""
    g = np.abs(np.diff(a, axis=axis)).sum(2).sum(1 - axis)
    return g - np.convolve(g, np.ones(41) / 41, "same")


def pulse(g, p):
    return (g * np.exp(-2j * np.pi * (np.arange(len(g)) + 1) / p)).sum()


def head_width(mask):
    """How wide a head is: the widest of a figure's top eighth."""
    y = np.where(mask.any(1))[0].min()
    return max(np.ptp(np.where(row)[0]) + 1 for row in mask[y:y + max(4, mask.any(1).sum() // 8)] if row.any())


def read(path, palette, wide):
    """The twelve cells, each read on its own grid. Gemini draws one sheet a little larger than the next, so the size of a pixel comes from the
    head, which never changes (the still's is `wide` pixels), and from the edges near that size."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    ch, cw = a.shape[0] // 3, a.shape[1] // 4
    gx, gy = edges(a, 1), edges(a, 0)
    heads = [head_width(part) for part in [(a[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw].min(-1) < 215) for r in range(3) for c in range(4)]]
    guess = np.percentile(heads, 30) / wide
    p = max(np.arange(guess * 0.96, guess * 1.04, 0.005), key=lambda q: abs(pulse(gx, q)) / np.abs(gx).sum() + abs(pulse(gy, q)) / np.abs(gy).sum())
    pal = np.array(palette, np.float32)
    cells = []
    for r in range(3):
        for c in range(4):
            part = a[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw]
            at = []
            for axis, size in ((0, ch), (1, cw)):
                start = (-np.angle(pulse(edges(part, axis), p)) / (2 * np.pi)) % 1 * p     # where this cell's first pixel begins
                at.append(start - p + (np.arange(int((size - start) / p) + 1)) * p)
            ks = (0.32, 0.5, 0.68)
            s = np.stack([part[np.ix_(np.clip(at[0] + ky * p, 0, ch - 1).astype(int), np.clip(at[1] + kx * p, 0, cw - 1).astype(int))] for ky in ks for kx in ks])
            m = np.median(s, axis=0)
            red = (m[..., None, 0] + pal[:, 0]) / 512
            e = m[..., None, :] - pal
            cells.append(np.array(palette, np.uint8)[((2 + red) * e[..., 0] ** 2 + 4 * e[..., 1] ** 2 + (3 - red) * e[..., 2] ** 2).argmin(-1)])
    return cells, p


DARK = 150  # (a colour whose three parts add up to less is outline)


def trim(c, m):
    """The outline is unbroken, so whatever is pale and touches the empty ground is the white bleeding in: it goes; what the outline then lacks is drawn in."""
    for _ in range(2):
        q = np.pad(m, 1)
        rim = m & ~(q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:])
        pale = rim & (c.astype(int).sum(-1) >= DARK)
        dark = np.pad(m & (c.astype(int).sum(-1) < DARK), 1)
        near = dark[:-2, 1:-1] | dark[2:, 1:-1] | dark[1:-1, :-2] | dark[1:-1, 2:]
        m = m & ~(pale & near & (c.astype(int).sum(-1) > 560))
    q = np.pad(m, 1)
    rim = m & ~(q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:])
    c = c.copy()
    c[rim & (c.astype(int).sum(-1) >= 330)] = (14, 2, 2)
    return c, m


def biggest(mask):
    """Only what hangs together with the figure (its tail's loose tips too, if they are near it)."""
    seen = np.zeros_like(mask)
    best = seen
    for y, x in zip(*np.where(mask)):
        if seen[y, x]:
            continue
        part = np.zeros_like(mask)
        todo = [(y, x)]
        part[y, x] = seen[y, x] = True
        while todo:
            b, a = todo.pop()
            for i in range(max(0, b - 2), min(mask.shape[0], b + 3)):
                for j in range(max(0, a - 2), min(mask.shape[1], a + 3)):
                    if mask[i, j] and not seen[i, j]:
                        seen[i, j] = part[i, j] = True
                        todo.append((i, j))
        if part.sum() > best.sum():
            best = part
    return best


def patches(mask):
    """The pieces of a mask that hang together, corners too."""
    seen = np.zeros_like(mask)
    for y, x in zip(*np.where(mask)):
        if seen[y, x]:
            continue
        todo, part = [(y, x)], []
        seen[y, x] = True
        while todo:
            b, a = todo.pop()
            part.append((b, a))
            for i in range(max(0, b - 1), min(mask.shape[0], b + 2)):
                for j in range(max(0, a - 1), min(mask.shape[1], a + 2)):
                    if mask[i, j] and not seen[i, j]:
                        seen[i, j] = True
                        todo.append((i, j))
        yield part


def mend(c, m):
    """Skin belongs to the human half: a few pixels of it alone on the coat or the outline take the commonest colour round them. White belongs to an eye: elsewhere it is
    the empty ground seen through a gap."""
    c, m = c.copy(), m.copy()
    for part in patches(m.copy()):
        if len(part) < 12:  # a scrap of the row above
            for y, x in part:
                m[y, x] = False
    v = c.astype(int)
    skin = m & (v[..., 0] > 130) & (v[..., 0] - v[..., 2] > 45) & (v[..., 1] < v[..., 0] * 0.74) & (v[..., 0] - v[..., 1] > 40)
    top = np.where(m.any(1))[0].min()
    for part in patches(skin):
        if len(part) > 7 or max(y for y, x in part) < top + 14:
            continue
        for y, x in part:
            near = [tuple(c[i, j]) for i in range(max(0, y - 1), min(c.shape[0], y + 2)) for j in range(max(0, x - 1), min(c.shape[1], x + 2)) if m[i, j] and not skin[i, j]]
            if near:
                c[y, x] = max(set(near), key=near.count)
    m[(v.sum(-1) > 700) & (np.arange(len(m))[:, None] > top + 13)] = False
    return c, m


os.makedirs(D + "frames", exist_ok=True)
for sex in ("male", "female"):
    still = np.asarray(Image.open(D + sex + "_still_clean.png").convert("RGB").resize((72, 72), Image.NEAREST))
    palette = [tuple(int(v) for v in c) for c in np.unique(still.reshape(-1, 3), axis=0)]
    body = (still != 255).any(-1)
    sy, sx = np.where(body)
    tall = sy.max() - sy.min() + 1
    gif, times = [], []
    for move in ("idle", "gallop", "hit", "death") + BLOWS:
        path = glob.glob(D + "%s_%s.jpeg" % (sex, move)) + glob.glob(D + "%s_%s.png" % (sex, move))
        if not path and move in BLOWS:
            continue  # not painted yet
        cells, size = read(path[0], palette, head_width(body))
        kept = [c for i, c in enumerate(cells, 1) if i not in LEAVE_OUT.get((sex, move), [])]
        cells = kept + [kept[-1]] * (12 - len(kept))
        cells, masks = zip(*[mend(*trim(c, biggest((c != 255).any(-1)))) for c in cells])
        ys, xs = np.where(masks[0])
        first_head = np.where(masks[0][ys.min():ys.min() + 8])[1].mean()
        # The gallop's first frame is not standing: its head's height above the ground is taken from the still.
        dx = round(WAIST - first_head)
        dy = FEET - (tall - 1) - ys.min() if move != "gallop" else FEET - max(np.where(m)[0].max() for m in masks)
        strip = np.zeros((CANVAS[1], CANVAS[0] * 12, 4), np.uint8)
        line = []
        for i, (c, m) in enumerate(zip(cells, masks)):
            y, x = np.where(m)
            line.append("%d/%d" % (y.max() - y.min() + 1, m.sum()))
            ty, tx = y + dy, x + dx
            k = (ty >= 0) & (ty < CANVAS[1]) & (tx >= 0) & (tx < CANVAS[0])
            if not k.all():
                line[-1] += "!cut%d" % (~k).sum()
            strip[ty[k], tx[k] + i * CANVAS[0], :3] = c[y[k], x[k]]
            strip[ty[k], tx[k] + i * CANVAS[0], 3] = 255
        Image.fromarray(strip).save(D + "frames/%s_%s.png" % (sex, move))
        print(sex, move, "a pixel is %.2f" % size, " ".join(line))
        for _ in range(1 if move != "gallop" else 3):
            for i in range(12):
                f = Image.new("RGB", CANVAS, (94, 106, 68))
                part = Image.fromarray(strip[:, i * CANVAS[0]:(i + 1) * CANVAS[0]])
                f.paste(part, (0, 0), part)
                gif.append(f.resize((CANVAS[0] * 4, CANVAS[1] * 4), Image.NEAREST))
                times.append(TIME.get(move, 60))
    gif[0].save(D + "frames/%s_preview.gif" % sex, save_all=True, append_images=gif[1:], duration=times, loop=0)
