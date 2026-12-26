"""Cuts the world map's painted sheets for the game (step 41b, docs/world_map_overhaul.md).

    python tools/cut_world_map.py [--look FOLDER]

Reads art_source/gemini/world_map/ and writes assets/world/map/:
  pieces.png    every piece used, packed on one sheet, on its own pixel grid; the foot of what melts into the ground is broken up here
  pieces.json   for each land and each part it plays ("peak", "hill", "fir"...), its pieces' places on the sheet; one named twice is drawn twice as often
  grounds.png   the grounds, each made seamless, CELL pixels square, one under another in the order of GROUNDS (as in world_ground.gdshader)
--look also writes, for each land, a picture of its parts side by side, to check the table below by eye.

The cutting itself (a sheet's own pixels, never shrunk off its grid) is what tools/world_map_layout.py found out.
"""
import glob
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image

M = "art_source/gemini/world_map/"
P = "art_source/gemini/map_pilot/"
OUT = "assets/world/map/"
CELL = 200
SHEET_W = 1024

# Each sheet: how many of its own pixels it is wide, its columns and rows, how many colours each piece keeps.
SHEETS = {
    "giants_a": (256, 2, 2, 64), "giants_b": (256, 2, 2, 64), "ranges_a": (256, 1, 3, 64), "mountains_a": (240, 3, 2, 48), "mountains_b": (256, 4, 3, 48),
    "mountains_c": (256, 4, 4, 48), "peaks_c": (256, 3, 3, 48), "slopes_a": (256, 3, 3, 48), "hills_a": (256, 4, 3, 40), "hills_b": (256, 3, 3, 40),
    "trees_a": (128, 4, 4, 48), "trees_b": (128, 4, 4, 48), "broad_a": (256, 5, 5, 48), "small_a": (256, 5, 5, 48), "open_land_a": (256, 4, 4, 48), "fields_a": (256, 3, 3, 48),
    "west_hills": (256, 3, 3, 48), "west_trees": (256, 5, 5, 48), "west_marks": (256, 4, 4, 48),
    "east_mountains": (256, 3, 3, 48), "east_ranges": (256, 1, 3, 64), "east_trees": (256, 5, 5, 48), "east_marks": (256, 4, 4, 48),
    "south_giants": (256, 2, 2, 64), "south_ranges": (256, 1, 3, 64), "south_mountains": (256, 3, 3, 48), "south_trees": (256, 5, 5, 48), "south_marks": (256, 4, 4, 48),
    "north_giants": (256, 2, 2, 64), "north_ranges": (256, 1, 3, 64), "north_peaks": (256, 3, 3, 48), "north_slopes": (256, 3, 3, 48), "north_crags": (256, 4, 4, 48),
    "north_hills": (256, 3, 3, 48), "north_trees": (256, 5, 5, 48), "north_marks": (256, 4, 4, 48),
    "desert_giants": (256, 2, 2, 64), "desert_ranges": (256, 1, 3, 64), "desert_peaks": (256, 3, 3, 48), "desert_slopes": (256, 3, 3, 48), "desert_crags": (256, 4, 4, 48),
    "dunes_a": (256, 3, 3, 40), "desert_trees": (256, 5, 5, 48), "desert_marks": (256, 4, 4, 48), "shore_a": (256, 4, 4, 48),
    "swamp_a": (256, 4, 4, 48), "swamp_trees": (256, 5, 5, 48), "north_swamp": (256, 4, 4, 48),
}

# What stands on the land (step 41g): cut whole and in order, a list a sheet in pieces.json's "places". The number after the grid: 1 at its own size, 2 at half
# of it (what stands round a settlement is smaller than the settlement). A sheet not painted yet is left out, and the game does without it.
STANDING = {"settle_heartlands": (3, 3, 1), "settle_north": (3, 3, 1), "settle_west": (3, 3, 1), "settle_east": (3, 3, 1), "settle_south": (3, 3, 1), "settle_desert": (3, 3, 1),
            "settle_peoples": (4, 4, 1), "cities_a": (2, 2, 1), "cities_b": (2, 2, 1), "cities_c": (2, 2, 1),
            "parts_heartlands": (5, 5, 2), "parts_north": (5, 5, 2), "parts_west": (5, 5, 2), "parts_east": (5, 5, 2), "parts_south": (5, 5, 2), "parts_desert": (5, 5, 2),
            "lairs_a": (4, 4, 1), "lairs_b": (4, 4, 1), "lairs_c": (2, 2, 1), "bridges_a": (4, 3, 1), "bridges_b": (4, 3, 1), "attachments_a": (3, 3, 2), "attach_regions": (4, 4, 2), "attach_dwarf_elf": (4, 4, 2), "attach_winged_centaur": (4, 4, 2)}

# How much of a part's foot breaks up into the ground.
MELT = {"giant": 0.34, "range": 0.34, "peak": 0.34, "furred": 0.22, "low": 0.34, "slope": 0.5, "stone": 0.2, "hill": 0.75, "mark": 0.05, "small": 0.05, "field": 0.12, "shore": 0.05, "bank": 0.05, "shallow": 0.0, "shore_mark": 0.0, "verge": 0.05, "fen": 0.08, "fen_tree": 0.0, "fen_mark": 0.05}

# What each land is made of. "sheet indices"; /2 after the sheet's name: at half its size, /4 at a quarter (always whole steps, so the pixels stay true).
TREES = {"fir": ["trees_a 0 0 1 1 2 4 4 5 5 6 7 8 9 10 11 11"], "fir_small": ["trees_a 0 1 12 13 12 13 14 10"],
         "broad": ["trees_b 0 0 1 6 6 6 14 15 8 4", "broad_a/2 0 1 2 3 4 6 7 8 15 16 17 18"], "broad_small": ["trees_b 12 12 13 9 10 0 1", "broad_a/2 10 11 12 13 20 22 24"]}
# (The tall reed, shore_a 0, is left out: at half its size it looks like a hand reaching out of the water.)
# Along the water (step 41f): what stands on the bank, what stands in the shallows (gone from sight under winter's ice), and what somebody left there.
SHORES = dict(bank=["shore_a/2 1 1 1 2 3 5 10", "swamp_a/2 1 5", "small_a/2 17 2 0"], shallow=["shore_a/2 1 1 7 7 11 11 11", "shore_a*shoal/2 12"], shore_mark=["shore_a/2 4 4 6 8 9 13 13 14"])
FROZEN_SHORES = dict(bank=["north_swamp/2 0 0 0 1 10", "north_crags/2 0 6", "north_crags/4 0 8"], shallow=["north_swamp/2 0 0 1", "north_crags/2 6", "north_crags/4 13"], shore_mark=["north_swamp/2 5 11 7", "north_marks/2 6"])
# Swamps (step 41d): what grows in them, their trees, and what somebody left there.
FENS = dict(fen=["swamp_a/2 0 0 0 1 1 5 5 5 13 14", "swamp_trees/2 15 19 22 22 23 23 23 24"], fen_tree=["swamp_trees/2 0 1 2 3 4 5 6 7 8 9 11 12 14 16 18", "swamp_a/2 2 3 4 4"],
            fen_mark=["swamp_a/2 6 7 8 9 10 11 12 15", "swamp_trees/2 17 20 21"])
FROZEN_FENS = dict(fen=["north_swamp/2 0 0 0 0 1 1 1 10"], fen_tree=["north_swamp/2 2 2 3 3 6 6", "north_trees/2 10 11 12"], fen_mark=["north_swamp/2 4 5 7 8 9 11 12 14 15"])
STONES = ["mountains_c/4 0 4 4 7 9 12", "open_land_a/2 0", "small_a/2 15 16 17 19"]
LANDS = {
    "heartlands": dict(TREES, **FENS, **SHORES, verge=["open_land_a/2 1 6 7 7 12 10"],
        giant=["giants_a 0 1 2 3", "giants_b 0 2 3"], range=["ranges_a 0 1 2"],
        peak=["mountains_a 0 3", "mountains_b 0 0 1 1 3 5 6 10 10 11 7"], furred=["peaks_c 0 1 2 3 4 6 7 8"],
        low=["mountains_a/2 3 0", "mountains_b/2 0 1 1 3 10", "mountains_c/2 2 7 7 8"], slope=["slopes_a/2 0 1 4 6 8", "slopes_a 0 4 8"], stone=STONES,
        hill=["hills_a 0 0 0 1 1 2 2 3 6 8 10", "hills_b*moor 0 1 2 3 4 7"],
        lone=["trees_a 0 1 12 13", "trees_b 0 12 4", "broad_a/2 0 1 5 6 8 9"],
        mark=["open_land_a/2 1 2 5 6 7 10 12 13 14 15", "open_land_a/2 1 4 4"], small=["open_land_a/2 3 8 8 9 9 0", "small_a/2 0 1 2 4 10 11 12 13 14 15 17 19 22"],
        field=["fields_a/2 0 1 2 3 4 5 6 8"]),
    "north": dict(FROZEN_FENS, **FROZEN_SHORES, verge=["north_marks/2 1 4 8 11 14 14"],
        giant=["north_giants 0 1 2 3"], range=["north_ranges 0 1 2"], peak=["north_peaks 0 0 1 1 2 4 5 5 6 8"], furred=["north_slopes 0 3 5"],
        low=["north_peaks/2 0 1 5 6", "north_crags 3 6", "north_slopes/2 0 5 8"], slope=["north_slopes 0 5 8", "north_slopes/2 0 5 6 8", "north_crags 2"],
        stone=["north_crags/2 0 0 3 8 7", "north_crags/4 0 1 8"],
        hill=["north_hills 0 1 1 2 3 5 6 6 7 8 8", "north_crags 2"],
        fir=["north_trees/2 0 1 2 3 4 5 6 8 9", "north_trees/2 15 16 17 18 19 15 16 17", "trees_a 6"], fir_small=["north_trees/2 5 6 8 9 20 22 10"],
        broad=["north_trees/2 10 11 12 13 21 23 24", "north_trees/2 0 2 4 5 9"], broad_small=["north_trees/2 20 21 22 23 24 14"],
        lone=["north_trees/2 0 1 3 5 8 21 23"], mark=["north_marks/2 0 1 2 4 5 6 7 8 10 11 13 14"], small=["north_crags/2 0 0 2 14 12", "north_trees/2 20 22 14 7", "north_crags/4 0 8"], field=[]),
    "west": dict(FENS, **SHORES, verge=["west_marks/2 1 3 6 6 13", "open_land_a/2 7"],
        giant=["giants_a 0 2", "giants_b 0 2"], range=["ranges_a 1 2"], peak=["mountains_b 1 1 3 5 10", "mountains_a 0 3"], furred=["peaks_c 3 7 8"],
        low=["mountains_c/2 2 7 8", "mountains_b/2 1 3 10", "west_hills/2 0 7"], slope=["slopes_a 0 8", "west_hills 0 7", "slopes_a/2 0 1 8"], stone=STONES,
        hill=["west_hills 0 1 1 2 3 4 5 6 8", "hills_a 6 10 3 0"],
        fir=["west_trees/2 5 6 7 8 9 5 7 9", "west_trees/2 15 16 17 18 19"], fir_small=["west_trees/2 20 21 8 20 5"],
        broad=["west_trees/2 0 1 2 3 4", "west_trees/2 15 16 17 18 19 15 16 17 18", "trees_b 1"], broad_small=["west_trees/2 10 12 14 24 10 12 21", "west_trees*fern/2 22 23"],
        lone=["west_trees/2 0 2 3 10 11 12 13 14 24"], mark=["west_marks/2 0 1 2 3 4 5 6 8 10 11 12 13 14 15"], small=["west_trees*fern/2 22 23", "open_land_a/2 0 8 8 9", "small_a/2 2 10 11 15 16 17 23"], field=["fields_a/2 3 4 6"]),
    "east": dict(FENS, **SHORES, verge=["east_marks/2 3 4 4 7 11 12"],
        giant=[], range=["east_ranges 0 2 1"], peak=["east_mountains 0 0 2 3 4 5 6 7 8"], furred=["east_mountains 0 2 3 4"],
        low=["east_mountains/2 0 2 3 4 5 8"], slope=["east_mountains/2 0 2 7 8"], stone=STONES,
        hill=["hills_b*steppe 0 1 1 2 3 4 7 7", "hills_a*steppe 0 2 8"],
        fir=["east_trees/2 15 16 17 18 19", "east_trees/2 5 6 7 9", "trees_a 4 8 11"], fir_small=["east_trees/2 5 8 6", "trees_a 12 13 1"],
        broad=["east_trees/2 0 1 2 3 0 1 2 3", "east_trees/2 10 11 13 14 5 6", "trees_b 4 4"], broad_small=["east_trees/2 1 3 8 20 22 24", "trees_b 12"],
        lone=["east_trees/2 0 1 2 3 5 10 11 20 24"], mark=["east_marks/2 0 1 3 4 5 6 7 8 10 11 12 14 15"], small=["east_trees/2 21 23 23", "small_a/2 0 0 1 4 4 7 17", "open_land_a/2 9 9"], field=["fields_a/2 0 1 5 1 4"]),
    "south": dict(FENS, **dict(SHORES, bank=["shore_a/2 1 1 3 3 5", "small_a/2 0", "south_mountains/4 8 4", "south_trees/2 21"]), verge=["south_marks/2 1 4 7 7 7 12"],
        giant=["south_giants 0 1 2 3"], range=["south_ranges 0 1 2"], peak=["south_mountains 0 0 2 2 3 5", "south_giants/2 2 3"], furred=["south_mountains 1 4"],
        low=["south_mountains/2 0 2 3 5", "south_giants/2 2"], slope=["south_mountains 8 4", "south_mountains/2 8 4 2"], stone=["south_mountains/4 8 4 2 0", "small_a/2 17 19"],
        hill=["hills_b*dry 0 1 1 2 4 5 7", "hills_a*dry 0 6 10"],
        fir=["south_trees/2 0 1 2 15 15 0 1", "south_trees/2 10 12 13 14 17 17"], fir_small=["south_trees/2 2 3 4 19 20 21"],
        broad=["south_trees/2 5 6 7 8 9 16 16 18 18", "south_trees/2 10 11 12 13 14 17"], broad_small=["south_trees/2 19 20 21 22 24 3"],
        lone=["south_trees/2 0 1 2 5 6 7 9 10 11 14"], mark=["south_marks/2 0 1 2 3 4 5 6 7 8 9 11 12 13 14 15"], small=["south_trees/2 20 21 24 22", "small_a/2 1 4 6 9 13 17 19"], field=["south_marks 11", "fields_a/2 0 1 3 5"]),
    "desert": dict(bank=["shore_a/2 1 3", "small_a/2 0 1", "desert_trees/2 15 16 17 19 1", "desert_crags*red/4 1 8"], shallow=["shore_a/2 1 7", "shore_a*shoal/2 12"], shore_mark=["desert_trees/2 15 17 19", "shore_a/2 13"],
        verge=["desert_marks/2 8 9 11 15 15"],
        giant=["desert_giants*red 0 1 3"], range=["desert_ranges*red 0 1 2"], peak=["desert_peaks*red 0 1 2 4 8 0", "desert_giants*red/2 0 1"], furred=["desert_slopes*red 1 3 6"],
        low=["desert_peaks*red/2 0 2 4 8", "desert_crags*red 13 14 15"], slope=["desert_slopes*red 1 3 6 7", "desert_peaks*red 7", "desert_slopes*red/2 1 3 6"], stone=["desert_crags*red/2 1 3 8 12 14", "desert_crags*red/4 3 8 14"],
        hill=["dunes_a*sand 0 0 1 2 3 3 4 6 7 7"],
        fir=["desert_trees/2 0 1 2 4 15 17 19", "desert_trees/2 16 18"], fir_small=["desert_trees/2 1 4 16 23 24"],
        broad=["desert_trees/2 5 6 7 8 9 16", "desert_trees/2 18 15"], broad_small=["desert_trees/2 20 21 22 23 24 9"],
        lone=["desert_trees/2 0 2 5 6 7 9 10 11 13"], mark=["desert_marks/2 0 1 2 4 5 6 8 9 11 12 13 14 15", "desert_crags*red/2 0 2 4 10 11"], small=["desert_trees/2 20 21 23 24", "desert_trees/2 20 21 23 24", "desert_crags*red/4 1 8", "dunes_a*sand/2 4 7"], field=[]),
}

# A sheet's name with *WORD: laid in another light, so it lies on another land's ground. (Red, green and blue times these; then this much of its own grey.)
TINTS = {"moor": ((0.90, 0.93, 0.92), 0.12), "dry": ((1.0, 0.84, 0.74), 0.10), "steppe": ((0.98, 0.88, 0.80), 0.08), "sand": ((0.93, 0.85, 0.68), 0.0), "red": ((0.92, 0.94, 0.94), 0.22), "shoal": ((0.88, 0.94, 0.90), 0.35), "fern": ((0.86, 0.92, 0.95), 0.30)}

# The grounds from top to bottom on their sheet: the file, its own width in pixels, how light it is laid.
GROUNDS = [(P + "ground_moor", 256, 1.0), (M + "ground_snow", 256, 0.95), (M + "ground_heath", 256, 1.08), (M + "ground_steppe", 256, 0.92), (M + "ground_dry", 256, 0.98), (M + "ground_sand", 256, 0.98),
           (M + "ground_rock", 128, 1.05), (M + "ground_wood", 128, 1.25), (M + "ground_leaf", 256, 0.95), (M + "ground_cracked", 256, 0.9), (M + "ground_water", 256, 1.0), (M + "ground_ice", 256, 1.15),
           (P + "ground_road", 128, 1.05), (M + "ground_bog_b", 256, 0.95)]

# The battlefield's drowned trees (step 41d): at their own size, onto assets/world/battle_drowned_N.png and battle_drowned_snow_N.png.
DROWNED = {"": ["swamp_trees 0 1 4 6 7 8 11 14"], "_snow": ["north_swamp 2 3 6"]}


def painted(name):
    base = name if "/" in name else (P if name == "attachments_a" else M) + name
    return [f for f in sorted(glob.glob(base + ".*")) if not f.endswith(".import")]


def sheet_path(name):
    base = name
    found = painted(name)
    if not found:
        sys.exit("not painted: " + base)
    return found[0]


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
    """At most n colours (of its own), no dither."""
    pix = Image.fromarray(rgb[mask].astype(np.uint8).reshape(1, -1, 3))
    out = rgb.copy()
    out[mask] = np.asarray(pix.quantize(n, Image.MEDIANCUT, dither=Image.NONE).convert("RGB")).reshape(-1, 3)
    return out


def main_part(m):
    """The piece without crumbs of its neighbours at the cell's edge: whatever touches the edge and is small beside the whole goes."""
    lab = np.zeros(m.shape, int)
    sizes, edge, n = [0], [False], 0
    for y, x in zip(*np.where(m)):
        if lab[y, x]:
            continue
        n += 1
        stack, size, touches = [(y, x)], 0, False
        lab[y, x] = n
        while stack:
            a, b = stack.pop()
            size += 1
            touches |= a in (0, m.shape[0] - 1) or b in (0, m.shape[1] - 1)
            for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1), (a + 1, b + 1), (a - 1, b - 1), (a + 1, b - 1), (a - 1, b + 1)):
                if 0 <= c < m.shape[0] and 0 <= d < m.shape[1] and m[c, d] and not lab[c, d]:
                    lab[c, d] = n
                    stack.append((c, d))
        sizes.append(size)
        edge.append(touches)
    keep = [k > 0 and not (edge[k] and sizes[k] < 0.12 * sum(sizes)) for k in range(n + 1)]
    return np.array(keep)[lab]


def cells(name):
    n, cols, rows, colours = SHEETS[name] if name in SHEETS else (256, STANDING[name][0], STANDING[name][1], 56)
    a = native(sheet_path(name), n)
    mag = (a[:, :, 0] - a[:, :, 1] > 60) & (a[:, :, 2] - a[:, :, 1] > 60)
    mag |= ~mag & (np.minimum(a[:, :, 0], a[:, :, 2]) - a[:, :, 1] > 22)  # what is tinted by it, round a piece
    # The magenta's last breath on trunks and shadows: no pixel is left pinker than it is green.
    a[..., 1] = np.where(~mag, np.maximum(a[..., 1], np.minimum(a[..., 0], a[..., 2]) - 3), a[..., 1])
    ch, cw = a.shape[0] / rows, a.shape[1] / cols
    out = []
    for k in range(cols * rows):
        y0, x0 = int(k // cols * ch), int(k % cols * cw)
        c, m = a[y0:int(y0 + ch), x0:int(x0 + cw)], main_part(~mag[y0:int(y0 + ch), x0:int(x0 + cw)])
        ys, xs = np.where(m)
        c, m = c[ys.min():ys.max() + 1, xs.min():xs.max() + 1], m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        # Each piece keeps colours of its own. (Until 2026-12-24 the whole sheet shared them, and what was green on a brown sheet turned brown.)
        o = np.dstack([few(c, m, colours), m * 255]).astype(np.uint8)
        if name.startswith("settle_") and name != "settle_peoples" and k >= 6:
            o = with_banner(o, c)
        out.append(o)
    return out


def with_banner(o, raw):
    """A castle's flag in the marker colours (WorldArt.BANNER_MARKERS), which the game turns into its house's: red the field, yellow the charge.
    Read off the piece as painted (raw), before its colours were made fewer: the yellow blot is lost among them."""
    r, g, b = (raw[..., k] for k in range(3))
    solid = o[..., 3] > 0
    red = solid & (r > 125) & (g < 0.45 * r) & (b < 0.45 * r)
    # The flag is the reddest patch there is; everything else as red (a roof, a rock) lies away from it.
    ys, xs = np.where(red)
    if not len(ys):
        return o
    top = np.argmax((r - np.maximum(g, b))[ys, xs])
    flag = np.zeros_like(red)
    flag[ys[top], xs[top]] = True
    while True:
        more = flag.copy()
        more[1:] |= flag[:-1]
        more[:-1] |= flag[1:]
        more[:, 1:] |= flag[:, :-1]
        more[:, :-1] |= flag[:, 1:]
        gold = more & solid & (r > 150) & (g > 0.68 * r) & (b < 0.6 * r) & (r - b > 70)
        more = (more & red) | gold | flag
        if (more == flag).all():
            break
        flag = more
    gold = flag & ~red
    bright = np.percentile(r[flag & red], 80)
    o = o.copy()
    o[flag & red & (r >= 0.82 * bright), :3] = (255, 0, 0)
    o[flag & red & (r < 0.82 * bright), :3] = (160, 0, 0)
    o[gold, :3] = (255, 255, 0)
    return o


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


def tinted(o, by, grey):
    c = o[..., :3].astype(np.float32) * np.array(by)
    o = o.copy()
    o[..., :3] = np.clip(c * (1 - grey) + c.mean(2, keepdims=True) * grey, 0, 255)
    return o


DITHER = np.random.RandomState(8).rand(256, 256)


def melted(o, melt):
    """Its foot breaks up into the ground instead of ending in a line."""
    h, w = o.shape[:2]
    up = (np.arange(h)[::-1] / (h * melt))[:, None]
    o = o.copy()
    o[..., 3] = np.where((o[..., 3] > 0) & (DITHER[:h, :w] < 0.15 + up * 0.95), 255, 0)
    return o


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
    """The patch made to follow on from itself: its last m columns laid under its first along the line where they differ least."""
    n = a.shape[1] - m
    o = a[:, :n].copy()
    for y, x in enumerate(seam(((a[:, :m] - a[:, n:]) ** 2).sum(2))):
        o[y, :x] = a[y, n:n + x]
    return o


def ground(path, n, light):
    a = few(native(sheet_path(path), n), np.ones((n, n), bool), 28)
    keep = CELL if n > CELL else CELL // 2
    a = wrap(a, n - keep)
    a = wrap(a.transpose(1, 0, 2), n - keep).transpose(1, 0, 2)
    a = np.tile(a, (CELL // keep, CELL // keep, 1))
    return np.clip(a * light, 0, 255).astype(np.uint8)


def main():
    os.makedirs(OUT, exist_ok=True)
    made, order = {}, []
    standing = [n for n in STANDING if painted(n)]
    print("not painted yet:", ", ".join(n for n in STANDING if n not in standing) or "nothing")
    names = sorted({line.split()[0].split("/")[0].split("*")[0] for parts in LANDS.values() for lines in parts.values() for line in lines} | set(standing))
    with ProcessPoolExecutor(min(6, os.cpu_count() or 1)) as pool:
        sheets = dict(zip(names, pool.map(cells, names)))
    table = {}
    for land, parts in LANDS.items():
        table[land] = {}
        for part, lines in parts.items():
            keys = []
            for line in lines:
                name, *which = line.split()
                name, _, by = name.partition("/")
                name, _, tint = name.partition("*")
                for k in which:
                    key = (name, int(k), int(by or 1), MELT.get(part, 0.0), tint)
                    if key not in made:
                        o = sheets[name][int(k)]
                        for _ in range({1: 0, 2: 1, 4: 2}[key[2]]):
                            o = halve(o)
                        if tint:
                            o = tinted(o, *TINTS[tint])
                        made[key] = melted(o, key[3]) if key[3] else o
                        order.append(key)
                    keys.append(key)
            table[land][part] = keys
    places = {}
    for name in standing:
        places[name] = []
        for k, o in enumerate(sheets[name]):
            key = (name, k, STANDING[name][2], "standing", "")
            made[key] = halve(o) if key[2] == 2 else o
            order.append(key)
            places[name].append(key)
    # Packed on shelves, the tallest first, two clear pixels round each (the snow's shader looks at the pixels above).
    order.sort(key=lambda k: -made[k].shape[0])
    x = y = 2
    shelf, at = 0, {}
    for k in order:
        h, w = made[k].shape[:2]
        if x + w + 2 > SHEET_W:
            x, y, shelf = 2, y + shelf + 3, 0
        at[k] = (x, y, w, h)
        x, shelf = x + w + 3, max(shelf, h)
    img = np.zeros((y + shelf + 2, SHEET_W, 4), np.uint8)
    for k, (x, y, w, h) in at.items():
        o = made[k].copy()
        o[o[..., 3] == 0] = 0
        img[y:y + h, x:x + w] = o
    Image.fromarray(img).save(OUT + "pieces.png", optimize=True)
    with open(OUT + "pieces.json", "w", newline="\n") as f:
        out = {land: {part: [list(at[k]) for k in keys] for part, keys in parts.items()} for land, parts in table.items()}
        out["places"] = {name: [list(at[k]) for k in keys] for name, keys in places.items()}
        json.dump(out, f, separators=(",", ":"))
    Image.fromarray(np.vstack([ground(*g) for g in GROUNDS])).save(OUT + "grounds.png", optimize=True)
    for look, lines in DROWNED.items():
        n = 0
        for line in lines:
            name, *which = line.split()
            for k in which:
                n += 1
                Image.fromarray(sheets[name][int(k)]).save("assets/world/battle_drowned%s_%d.png" % (look, n))
    print(len(made), "pieces on", img.shape[1], "x", img.shape[0], "|", len(GROUNDS), "grounds")
    if "--look" in sys.argv:
        folder = sys.argv[sys.argv.index("--look") + 1]
        for land, parts in table.items():
            sheet = Image.new("RGB", (1500, 1400), (96, 104, 62) if land not in ("north", "desert") else (120, 120, 120))
            y = 4
            for part, keys in parts.items():
                x, tall = 4, 0
                for k in dict.fromkeys(keys):
                    o = Image.fromarray(made[k])
                    if x + o.width > 1496:
                        x, y, tall = 4, y + tall + 4, 0
                    sheet.paste(o, (x, y), o)
                    x, tall = x + o.width + 6, max(tall, o.height)
                y += tall + 6
            sheet.crop((0, 0, 1500, min(1400, y))).save(os.path.join(folder, "look_%s.png" % land))


if __name__ == "__main__":
    main()
