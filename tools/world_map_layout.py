"""The world map's new drawing, tried outside the game (step 41a, docs/world_map_overhaul.md): cuts Gemini's sheets **on their own pixel grid**
(every sheet is a true 256 or 128 pixel picture enlarged; anything else turns its crisp pixels to noise) and lays out a whole piece of country to look at:
a range with its foothills, a wood, a swamp, a lake and a river, a road and its settlements, with cast shadows and soft borders between the grounds.
A sketch for 41b, not the game's own drawing: the sizes, gaps, mixes, light and borders in it are the ones that looked right.

    python tools/world_map_layout.py [SEED]      writes art_source/gemini/world_map/layout.png
"""
import random
import sys

import numpy as np
from PIL import Image

M = "art_source/gemini/world_map/"
P = "art_source/gemini/map_pilot/"
A = "assets/world/"
T, W, H = 32, 40, 24
PW, PH = W * T, H * T


# ---------------------------------------------------------------------------------------------- cutting

def native(path, n):
    """The sheet as the n-wide picture it is: the median of the middle of each of its big pixels."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    p = a.shape[1] / n
    rows = round(a.shape[0] / p)
    ks = (0.3, 0.42, 0.5, 0.58, 0.7)
    ys = [((np.arange(rows) + k) * p).astype(int) for k in ks]
    xs = [((np.arange(n) + k) * p).astype(int) for k in ks]
    return np.median(np.stack([a[np.ix_(y, x)] for y in ys for x in xs]), axis=0)


def few(rgb, mask, n):
    """At most n colours (of the piece's own), no dither."""
    pix = Image.fromarray(rgb[mask].astype(np.uint8).reshape(1, -1, 3))
    out = rgb.copy()
    out[mask] = np.asarray(pix.quantize(n, Image.MEDIANCUT, dither=Image.NONE).convert("RGB")).reshape(-1, 3)
    return out


def pieces(path, n, cols, rows, half=(), colours=40):
    """The sheet's pieces as RGBA arrays, whole pixels only. half: the pieces to bring down to half their size, two by two."""
    a = native(path, n)
    mag = (a[:, :, 0] - a[:, :, 1] > 60) & (a[:, :, 2] - a[:, :, 1] > 60)
    # What is left of the magenta round a piece: a pixel tinted by it takes the darkest neighbour inside.
    tint = ~mag & (np.minimum(a[:, :, 0], a[:, :, 2]) - a[:, :, 1] > 22)
    mag |= tint
    a = few(a, ~mag, colours)
    ch, cw = a.shape[0] / rows, a.shape[1] / cols
    out = []
    for k in range(cols * rows):
        y0, x0 = int(k // cols * ch), int(k % cols * cw)
        c, m = a[y0:int(y0 + ch), x0:int(x0 + cw)], ~mag[y0:int(y0 + ch), x0:int(x0 + cw)]
        ys, xs = np.where(m)
        c, m = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        o = np.dstack([c, m * 255]).astype(np.uint8)
        out.append(halve(o) if half == "all" or k in half else o)
    return out


def halve(o):
    """Half the size, each 2 by 2 becoming the one of its four pixels nearest their middle colour (so no new colours, no blur)."""
    h, w = (o.shape[0] + 1) // 2 * 2, (o.shape[1] + 1) // 2 * 2
    p = np.zeros((h, w, 4), np.uint8)
    p[h - o.shape[0]:, :o.shape[1]] = o
    q = np.stack([p[0::2, 0::2], p[0::2, 1::2], p[1::2, 0::2], p[1::2, 1::2]]).astype(np.float32)
    al = q[..., 3] > 0
    mid = (q[..., :3] * al[..., None]).sum(0) / np.maximum(al.sum(0), 1)[..., None]
    d = ((q[..., :3] - mid) ** 2).sum(-1) + ~al * 1e9
    out = np.take_along_axis(q, d.argmin(0)[None, ..., None], 0)[0]
    out[..., 3] = (al.sum(0) >= 2) * 255
    return out.astype(np.uint8)


# ---------------------------------------------------------------------------------------------- grounds

def seam(cost):
    c = cost.copy()
    for y in range(1, len(c)):
        c[y] += np.minimum(np.minimum(np.r_[np.inf, c[y - 1, :-1]], np.r_[c[y - 1, 1:], np.inf]), c[y - 1])
    p = [int(c[-1].argmin())]
    for y in range(len(c) - 2, -1, -1):
        lo = max(0, p[-1] - 1)
        p.append(lo + int(c[y, lo:p[-1] + 2].argmin()))
    return p[::-1]


def wrap(a, m):
    n = a.shape[1] - m
    o = a[:, :n].copy()
    for y, x in enumerate(seam(((a[:, :m] - a[:, n:]) ** 2).sum(2))):
        o[y, :x] = a[y, n:n + x]
    return o


def ground(path, n, light=1.0, colours=24):
    a = few(native(path, n), np.ones((n, n), bool), colours)
    a = wrap(a, n // 5)
    a = wrap(a.transpose(1, 0, 2), n // 5).transpose(1, 0, 2) * light
    return np.tile(a, (PH // a.shape[0] + 1, PW // a.shape[1] + 1, 1))[:PH, :PW]


# ---------------------------------------------------------------------------------------------- the land

SEED = int(sys.argv[1]) if len(sys.argv) > 1 else 7
rng = random.Random(SEED)


def noise(seed, cells):
    """Smooth noise, -1 to 1, with this many swells across the map."""
    r = np.random.RandomState(seed + SEED * 97)
    n = r.rand(int(cells * H / W) + 3, cells + 3).astype(np.float32)
    a = np.asarray(Image.fromarray(n).resize((PW + 64, PH + 64), Image.BICUBIC))[32:32 + PH, 32:32 + PW]
    return a * 2 - 1


rough = noise(1, 9) * 0.9 + noise(2, 26) * 0.45 + noise(3, 80) * 0.18
grain = np.random.RandomState(SEED).rand(PH, PW)
gy, gx = np.mgrid[0:PH, 0:PW] / T


def along(points):
    """How far each pixel is from a line through these points, in tiles; and how far along the line, 0 to 1."""
    best, where = np.full((PH, PW), 1e9), np.zeros((PH, PW))
    total = len(points) - 1
    for i, (a, b) in enumerate(zip(points, points[1:])):
        d = np.subtract(b, a)
        t = np.clip(((gx - a[0]) * d[0] + (gy - a[1]) * d[1]) / (d @ d), 0, 1)
        r = np.hypot(gx - a[0] - t * d[0], gy - a[1] - t * d[1])
        k = r < best
        best[k], where[k] = r[k], ((i + t) / total)[k]
    return best, where


def curve(points, n=6):
    """A smooth line through the points (Catmull-Rom)."""
    p = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = (np.array(q, float) for q in p[i - 1:i + 3])
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out + [points[-1]]


SPINE = curve([(-1, 6.5), (4, 5), (9, 6.2), (14, 4.2), (19, 5.2), (23, 2.6), (27, 1)])
RIVER = curve([(17.5, 7.5), (18.6, 9.5), (17.2, 11.5), (19.6, 13.6), (19, 16), (21.5, 17.6), (24, 17.4)])
ROAD = curve([(-1, 15.2), (4, 14.2), (8.5, 15.4), (13, 13.4), (18.3, 12.6), (23, 11.2), (27, 12.8), (31, 11.6), (36, 13.2), (41, 12.4)])
TRACK = curve([(8.5, 15.4), (9.4, 18), (8, 20.4)])
far, _ = along(SPINE)
wide = 2.7 + noise(12, 5) * 0.9
# Side valleys run up into the range from its foot, never through its crest; there the hills and the firs go in and the rock steps back.
glen = np.clip(1 - np.abs(noise(73, 8) * 0.8 + noise(74, 19) * 0.3) / 0.17, 0, 1) * np.clip((far - 0.55) / 0.9, 0, 1)
mount = wide + 0.25 - far + rough * 0.5 - glen * 2.1                      # tiles inside the range
lake = np.maximum(2.0 - np.hypot((gx - 25.0) * 0.55, (gy - 18.4) * 1.05), 1.25 - np.hypot((gx - 28.4) * 0.6, gy - 16.9)) + rough * 0.5 + noise(13, 14) * 0.5
river, _ = along(RIVER)
river = 0.34 - river + noise(5, 60) * 0.08
road = np.maximum(0.27 - along(ROAD)[0], 0.17 - along(TRACK)[0]) + noise(6, 70) * 0.07
water = np.maximum(lake, river)
wood = 4.6 - np.hypot((gx - 33.8) * 0.74, (gy - 5.6) * 1.0) + rough * 1.15
wood = np.maximum(wood, 2.5 - np.hypot((gx - 2.8) * 0.6, gy - 21.6) + rough * 0.9)
copse = noise(14, 13) * 2.2 + noise(15, 34) * 0.7 - 1.75                       # small woods strewn over the open country
wood = np.maximum(wood, copse) - np.maximum(0, mount + 0.4) * 1.5 - np.maximum(0, water + 0.7) * 3
bog = 3.0 - np.hypot((gx - 32.6) * 0.50, gy - 19.0) + rough * 0.8
bog = np.minimum(bog, -(lake - 0.1) * 2 + 2)
places = {"town_north": (18.3, 12.6 - 1.2), "village": (8.5, 15.1), "village_west": (31.2, 11.4), "castle": (13.6, 12.6)}
clear = np.min([np.hypot(gx - x, (gy - y) * 1.3) for x, y in places.values()], axis=0)
wood = np.minimum(wood, (clear - 1.5) * 1.5)
hill = np.maximum(2.25 - np.abs(far - wide - 1.1) + noise(8, 7) * 0.9, noise(9, 6) * 2.4 + noise(10, 15) * 0.6 - 1.2) - np.maximum(0, wood) - np.maximum(0, water + 0.8) * 2 - np.maximum(0, 1.7 - clear)

# **One land, not many things** (the owner, 2026-12-23: "continuity"): one height under everything, rising from the plain through the hills to the crest of
# the range, with spurs running down from it. All that lies or stands on it is lit by its slopes and tinted by its height, so nothing is an island.
spurs = np.abs(noise(70, 17) * 0.75 + noise(71, 36) * 0.35)
ridges = 1 - np.clip(spurs * 1.7, 0, 1)
rise = 1 / (1 + np.exp(-(wide - far + 0.4 + rough * 0.25) * 1.5))                # 0 on the plain, 1 on the crest
high = rise * (0.72 + 0.5 * ridges) + np.clip(hill * 0.12, 0, 0.18) * (1 - rise) + noise(72, 9) * 0.035
soft_h = np.asarray(Image.fromarray(high.astype(np.float32)).resize((PW // 22, PH // 22), Image.BOX).resize((PW, PH), Image.BICUBIC))
sy, sx = np.gradient(soft_h * T * 3.4)
slope = np.clip((sx * 0.8 + sy * 0.6) / np.sqrt(1 + sx ** 2 + sy ** 2), -1, 1)      # lit from the upper left: ground rising away from the light is in shade
slope = -slope


moor = ground(P + "ground_moor.jpeg", 256)
rock = ground(M + "ground_rock.jpeg", 128, 1.05)
floor = ground(M + "ground_wood.jpeg", 128, 1.25)
mire = ground(M + "ground_bog_b.jpeg", 256, 0.95)
mud = ground(P + "ground_road.jpeg", 128, 1.05)
sea = np.asarray(Image.open(A + "water_grass.png").convert("RGB")).astype(np.float32)


def levels(v, steps):
    """A smooth value cut into a few flat steps with a ragged edge, so a tint stays pixel art."""
    return np.floor(np.clip(v + (grain - 0.5) * 0.5 / steps, 0, 0.999) * steps) / (steps - 1)


# The moor is not one green: dry on its swells, dark in its hollows, brown with heather toward the high ground.
dry = levels(noise(20, 6) * 0.6 + noise(21, 15) * 0.3 + 0.45, 4)[..., None]
heath = levels(np.clip(1.25 - (far - wide) * 0.28 + noise(22, 11) * 0.35, 0, 1), 4)[..., None]
damp = levels(np.clip(np.maximum(1 + bog * 0.55, 1.05 + water * 0.75) + noise(23, 20) * 0.2, 0, 1), 4)[..., None]
land = moor * (1 + 0.10 * (dry - 0.4)) + np.array([13, 5, -5]) * dry
land = land * (1 - 0.15 * heath) + np.array([20, 5, 0]) * heath * 0.8
land = land * (1 - 0.22 * damp) + np.array([-6, 0, 2]) * damp


def lay(img, over, field, soft, ragged=0.35):
    """Lays one ground over another where its field is above 0, breaking up into specks over `soft` tiles instead of ending in a line."""
    f = field + (grain - 0.5) * 2 * soft * (0.35 + 0.65 * (noise(int(soft * 100) + 40, 90) * 0.5 + 0.5)) * ragged / 0.35
    img[f > 0] = over[f > 0]
    return f > 0


lay(land, land * 0.80, wood + 0.45, 0.35)                                 # the shade a wood throws at its foot
lay(land, floor, wood + 0.02, 0.22)
lay(land, mud * 0.86, np.where(bog > -0.3, bog + 0.22, -1), 0.2)
lay(land, mire, bog, 0.12)
# Up to the range the turf dries, thins and breaks into stones before it is rock; the rock is the mountains' own middle grey, not a dark floor between them.
climb = np.clip((mount + 1.5) / 1.5, 0, 1)
land = land * (1 - 0.35 * levels(climb, 5)[..., None]) + np.array([104, 96, 78]) * 0.35 * levels(climb, 5)[..., None]
grey = rock * 0.62 + np.array([112, 108, 104]) * 0.42
lay(land, grey * 0.92, mount + 0.45, 0.95)
lay(land, grey, mount + 0.1, 0.3)
# Water: a wet bank, a dark lip, then the water, lighter in the shallows.
lay(land, mud * 0.80, water + 0.14, 0.10)
deep = levels(np.clip(water * 0.9, 0, 1), 4)[..., None]
swell = levels(noise(30, 40) * 0.5 + 0.5, 3)[..., None]
glint = np.random.RandomState(SEED + 2).rand(PH // 3 + 1, PW // 9 + 2)            # short level strokes of light, no two rows alike
shift = np.random.RandomState(SEED + 3).randint(0, 9, PH // 3 + 1)[:, None]
row, col = np.mgrid[0:PH, 0:PW]
sheen = (row % 3 == 0) & (glint[row // 3, (col + shift[row[:, 0] // 3]) // 9] > 0.90) & ((col + shift[row[:, 0] // 3]) % 9 < 6)
blue = np.array([58, 80, 92.0]) * (1 - deep) + np.array([33, 47, 59.0]) * deep + (swell - 0.5) * 7
blue[sheen] += 15
lay(land, blue * 0.62, water + 0.03, 0.02)
lay(land, blue, water, 0.02)
lay(land, mud * 0.72, road + 0.055, 0.05)
lay(land, mud * 1.12, road, 0.03)

img = np.clip(land, 0, 255)

# ---------------------------------------------------------------------------------------------- what stands on it

massif = pieces(M + "mountains_a.jpeg", 240, 3, 2, colours=48)
giant = pieces(M + "giants_a.jpeg", 256, 2, 2, colours=64)
furred = pieces(M + "peaks_c.jpeg", 256, 3, 3, colours=48)
peak = pieces(M + "mountains_b.jpeg", 256, 4, 3, colours=48)
crag = pieces(M + "mountains_c.jpeg", 256, 4, 4, colours=48)
rubble = [halve(c) for c in crag]
fir = pieces(M + "trees_a.jpeg", 128, 4, 4, colours=48)
leaf = pieces(M + "trees_b.jpeg", 128, 4, 4, colours=48)
down = pieces(M + "hills_a.jpeg", 256, 4, 3, colours=40)
thing = pieces(M + "open_land_a.jpeg", 256, 4, 4, half="all")
fen = pieces(M + "swamp_a.jpeg", 256, 4, 4, half="all")
yard = pieces(P + "attachments_a.jpeg", 256, 3, 3, half="all")

stand = []  # (foot y, middle x, picture, how much of its foot dissolves, shadow, light)


def value(field, x, y):
    return field[min(PH - 1, max(0, int(y * T))), min(PW - 1, max(0, int(x * T)))]


def put(p, x, y, melt=0.0, shadow=0.32, light=1.0, flip=True):
    stand.append((y * T, x * T, p[:, ::-1] if flip and rng.random() < 0.5 else p, melt, shadow, light))


def scatter(tries, ok, pick, gap, squash=0.55, taken=None, **how):
    """Throws pieces at the land; each stays if the land wants it there and no other stands within its share (gap) of their widths."""
    taken = {} if taken is None else taken  # (by squares of three tiles, so only neighbours are looked at)
    for _ in range(tries):
        x, y = rng.uniform(-1, W + 1), rng.uniform(-0.5, H + 1.5)
        v = ok(x, y)
        if v is None or v <= 0:
            continue
        p = pick(x, y, v)
        if p is None:
            continue
        r = p.shape[1] / T * gap
        cx, cy = int(x // 3), int(y // 3)
        if any(abs(x - a) < (r + c) / 2 and abs(y - b) < (r + c) / 2 * squash for i in (-1, 0, 1) for j in (-1, 0, 1) for a, b, c in taken.get((cx + i, cy + j), ())):
            continue
        taken.setdefault((cx, cy), []).append((x, y, r))
        put(p, x, y, **{k: (f(x, y, v) if callable(f) else f) for k, f in how.items()})
    return taken


# (the light faces away from us are lit from the left, so a mirrored mountain would be lit from the wrong side: rock is never flipped)
# A range is **one family of rock**: only peaks that could be each other's neighbours, set so close that each stands on the last one's shoulder; its height falls evenly from the
# crest to the rim, and the rim runs out in crags, stones and the hills that carry them. (The odd ones, the table, the ribs, the egg, the arch, belong to ranges of their own.)
taken = {}


def crest(x, y):
    return value(mount, x, y - 0.35)


def before_king(x, y, w):
    """Whether a piece this wide (in tiles) with its foot here would hide a king: in front of him nothing stands but what reaches no higher than his knees."""
    return any(abs(x - a) < 1.75 + w * 0.35 and -0.35 < y - b < 0.35 + w * 0.62 for a, b in throne)


# The kings first: a few, far apart, on the crest itself, never two alike next to each other; the rest of the range climbs up to them.
kings = [1, 3, 0, 2, 3]
throne = []
rng.shuffle(kings)
for i, t in enumerate(np.linspace(0.09, 0.90, 5)):
    x, y = SPINE[int(t * (len(SPINE) - 1))]
    x, y = x + rng.uniform(-0.6, 0.6), y + 1.0 + rng.uniform(-0.3, 0.3)
    put(giant[kings[i]], x, y, melt=0.34, shadow=0.12, flip=False)
    throne.append((x, y))
scatter(5000, lambda x, y: crest(x, y) - 1.0 if not before_king(x, y, 2.4) else 0, lambda *a: rng.choice([massif[i] for i in (0, 3, 3)]), 0.78, 0.60, taken, melt=0.3, shadow=0.14, flip=False)
scatter(14000, lambda x, y: crest(x, y) - 0.45 if not before_king(x, y, 1.8) else 0, lambda *a: rng.choice([peak[i] for i in (0, 0, 1, 1, 3, 5, 6, 10, 10, 11, 7)]), 0.50, 0.50, taken, melt=0.34, shadow=0.14, flip=False)
fur = noise(63, 6) * 0.9 + noise(64, 14) * 0.4                                # which flanks of the range are wooded
scatter(9000, lambda x, y: 1 if -0.9 < value(mount, x, y) < 0.75 and value(fur, x, y) + 0.35 * (value(wood, x, y) > -2.5) > 0.12 and value(water, x, y) < -0.5 else 0,
        lambda *a: furred[rng.choice((0, 1, 2, 3, 4, 6, 7, 8, 8))], 0.66, 0.5, taken, melt=0.22, shadow=0.16, light=1.08, flip=False)
low = [halve(massif[3]), halve(massif[0])] + [halve(peak[i]) for i in (0, 1, 1, 3, 10)] + [rubble[i] for i in (2, 7, 7, 8)]
scatter(24000, lambda x, y: value(mount, x, y) + 0.25 if not before_king(x, y, 0.75) else 0, lambda *a: rng.choice(low), 0.52, 0.5, taken, melt=0.34, shadow=0.16, flip=False)
strewn = {}
scatter(9000, lambda x, y: 1 if -1.15 < value(mount, x, y) < 0.3 and rng.random() < 1.2 + value(mount, x, y) else 0, lambda *a: halve(rng.choice([rubble[i] for i in (0, 1, 4, 4, 7, 9, 12)] + [thing[0], thing[0]])), 1.0, 0.8, strewn, melt=0.2, shadow=0.14, flip=False)
hills = {}
quiet = noise(80, 10) * 0.9 + noise(81, 24) * 0.4                          # where the hills lie down and leave open slopes between them
scatter(9000, lambda x, y: value(hill, x, y) - 0.25 - 0.9 * max(0, value(quiet, x, y)) if value(road, x, y) < -0.4 and value(mount, x, y) < -0.05 else 0, lambda *a: rng.choice([down[i] for i in (0, 0, 0, 1, 2, 2, 8, 6, 3, 10)] + ([crag[3]] if rng.random() < 0.3 else [])), 0.56, 0.44, hills, melt=0.75,
        shadow=0.08, light=lambda x, y, v: 0.90 + 0.07 * value(quiet, x, y) + rng.uniform(-0.03, 0.03), flip=False)

mix = noise(50, 7) * 0.9 + noise(51, 22) * 0.55
DARK = [0, 0, 1, 1, 2, 4, 4, 5, 5, 6, 7, 8, 9, 10, 11, 11]
BROAD = [0, 0, 1, 2, 6, 6, 6, 14, 14, 15, 8, 4]
SMALL_F, SMALL_L = [0, 1, 12, 13, 12, 13, 14, 10], [12, 12, 13, 9, 10, 0, 1]


def tree(x, y, v):
    broad = value(mix, x, y) > 0.1 + rng.gauss(0, 0.18)
    if v < 0.55:
        return (leaf if broad else fir)[rng.choice(SMALL_L if broad else SMALL_F)]
    return (leaf if broad else fir)[rng.choice(BROAD if broad else DARK)]


crown = noise(60, 13)
timber = noise(61, 11) * 0.9 + noise(62, 30) * 0.4
scatter(9000, lambda x, y: 1 if -1.7 < value(mount, x, y) < 0.45 and value(wood, x, y) < 0 and value(timber, x, y) + 0.5 * max(0, value(fur, x, y)) > 0.05 + abs(value(mount, x, y) + 0.5) * 0.35 and value(water, x, y) < -0.2 else 0,
        lambda x, y, v: fir[rng.choice([0, 1, 12, 13, 12, 13, 0, 6, 4] if value(mount, x, y) < -0.3 else [12, 13, 13, 6])], 0.62, 0.7, shadow=0.24, light=1.12)
scatter(60000, lambda x, y: value(wood, x, y) + 0.12 if value(road, x, y - 0.1) < -0.12 else 0, tree, 0.43, 0.60, melt=0.0,
        shadow=lambda x, y, v: 0.30 if v < 0.5 else 0.16,
        light=lambda x, y, v: 1.16 + 0.16 * value(crown, x, y) + rng.uniform(-0.07, 0.07))
scatter(900, lambda x, y: 1 if -1.6 < value(wood, x, y) < -0.1 and value(water, x, y) < -0.3 and value(road, x, y) < -0.3 and value(mount, x, y) < -0.4 else 0,
        lambda *a: rng.choice([fir[0], fir[1], fir[12], fir[13], leaf[0], leaf[12], leaf[13], leaf[9]]), 1.7, 0.8, light=1.12)
wet = {}
scatter(5000, lambda x, y: value(bog, x, y) - 0.05 if value(water, x, y) < -0.15 else 0,
        lambda *a: rng.choice([fen[i] for i in (0, 0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 8, 9, 11, 13, 13, 14)]), 0.78, 0.6, wet, melt=0.05, shadow=0.2, light=1.08)
scatter(1500, lambda x, y: 1 if -0.75 < value(bog, x, y) < 0.15 and value(water, x, y) < -0.2 and value(road, x, y) < -0.3 else 0,
        lambda *a: rng.choice([fen[1], fen[5], fen[0], leaf[12], leaf[5], leaf[9], thing[9], thing[8]]), 1.0, 0.7, wet, melt=0.05, shadow=0.18)
scatter(1500, lambda x, y: 1 if -0.22 < value(lake, x, y) < -0.02 else 0, lambda *a: fen[rng.choice((0, 1, 0))], 0.9, 0.7, wet, shadow=0.15)
open_ = -np.maximum.reduce([mount + 0.4, wood + 0.7, bog + 0.4, water + 0.4, hill, road + 0.5, 1.5 - clear])
scatter(420, lambda x, y: value(open_, x, y) - 0.05,
        lambda *a: rng.choice([thing[i] for i in (0, 0, 1, 2, 3, 3, 3, 4, 4, 5, 6, 8, 8, 8, 9, 9, 9, 9, 13, 14, 15)] + [leaf[9], leaf[12], leaf[12], fir[12], leaf[0]]), 2.0, 0.85, melt=0.05, shadow=0.22, light=0.98)
for n, (x, y) in places.items():
    put(np.asarray(Image.open(A + n + ".png").convert("RGBA")), x, y + 0.75, flip=False)
for k, (x, y) in {0: (5.7, 16.6), 3: (10.4, 17), 6: (29.3, 9.6), 2: (22.6, 19.1), 7: (15.9, 9.3), 8: (24.4, 11.95)}.items():
    put(yard[k], x, y, flip=False)

dither = np.random.RandomState(SEED + 1).rand(256, 256)
for y, x, p, melt, dark, light in sorted(stand, key=lambda s: s[0]):
    h, w = p.shape[:2]
    left, top = int(round(x - w / 2)), int(round(y - h))
    alpha = p[..., 3] > 0
    if melt:  # its foot breaks up into the ground instead of ending in a line
        up = (np.arange(h)[::-1] / (h * melt))[:, None]
        alpha = alpha & (dither[:h, :w] < 0.15 + up * 0.95)
    if dark:  # its shadow lies to the right of it, along the ground, as long as half its height
        sh = np.zeros((h, w + h), bool)
        for r in range(0, h, 1):
            row = h - 1 - (h - 1 - r) // 3
            s = (h - 1 - r) // 2
            sh[row, s:s + w] |= p[r, :, 3] > 0
        ys, xs = np.where(sh)
        ys, xs = ys + top, xs + left + 1
        k = (ys >= 0) & (ys < PH) & (xs >= 0) & (xs < PW)
        img[ys[k], xs[k]] = img[ys[k], xs[k]] * (1 - dark) + np.array([14, 16, 26]) * dark
    ys, xs = np.where(alpha)
    k = (ys + top >= 0) & (ys + top < PH) & (xs + left >= 0) & (xs + left < PW)
    ys, xs = ys[k], xs[k]
    img[ys + top, xs + left] = np.clip(p[ys, xs, :3] * light, 0, 255)

# The land's own light over everything on it: whole flanks brighter or darker together, in flat steps; far summits paler, valleys deeper and bluer.
tone = levels(np.clip(slope * 0.5 + 0.5, 0, 1), 11)[..., None]
img = img * (0.72 + 0.56 * tone)
# Old snow on whatever catches the light high up, thinning downward: the crest is one white-flecked line from end to end.
bright = img.mean(2)
lofty = np.zeros((PH, PW))
for x, y in throne:  # round each king's head and shoulders
    lofty = np.maximum(lofty, np.clip(1.25 - np.hypot((gx - x) / 2.0, (gy - y + 1.7) / 1.3), 0, 1))
snowy = (bright > 128) & (grain < np.clip((soft_h - 0.82) * 1.6, 0, 0.30) + lofty * 0.85) & (mount > 0.6)
img[snowy] = img[snowy] * 0.35 + np.array([206, 211, 214]) * 0.65
haze = levels(np.clip((soft_h - 0.75) * 1.6, 0, 1), 5)[..., None] * 0.16
img = img * (1 - haze) + np.array([176, 182, 186]) * haze
hollow = levels(np.clip((0.62 - ridges) * 1.6, 0, 1) * np.clip((rise - 0.45) * 2.4, 0, 1), 5)[..., None] * 0.30
img = img * (1 - hollow) + np.array([34, 40, 54]) * hollow
out = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
out.save(M + "layout.png")
out.crop((60, 90, 700, 450)).resize((1280, 720), Image.NEAREST).save("%s/za.png" % sys.argv[2]) if len(sys.argv) > 2 else None
print(len(stand), "pieces", out.size, "massifs", [p.shape[1] for p in massif], "peaks", [p.shape[1] for p in peak], "firs", [p.shape[1] for p in fir])
