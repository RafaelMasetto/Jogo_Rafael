"""Dresses a mannequin sheet (tools/make_mannequin.gd) in what was already painted over it, all in the mannequin's own two greens: a coat, trousers and boots.
Why (2026-12-24): with only hair to add, Gemini saw an undressed woman, lying on her back in the death's last frames, and refused three hair sheets of four
("I can't generate unsafe images"); every sheet with clothes on it went through. The bake cuts a layer by its colour (whatever is neither green nor white),
so green clothes change nothing for it.

    python tools/dress_mannequin.py art_source/gemini/figures/elf_female/12/body [bottoms-wool-trousers shoes-leather-boots top-gambeson]
writes actions_mannequin_dressed.png there. Also, once for each set:
    python tools/dress_mannequin.py --refs elf_female
writes refs/<set>_<hair>_dressed.png: the hair references with the same clothes on, from the game's own layers.

**The wig stand** (the same evening: the dressed dummy got one hair of three through, and Gemini refused the last two again): all in one green, a coat does not
read as a coat, and the figure still lay there on its back. Hair needs no legs, no skin and no face, so it gets none:
    python tools/dress_mannequin.py --stand art_source/gemini/figures/elf_female/12/body
writes actions_mannequin_stand.png: the dummy cut off at the waist, its coat quilted in dark green lines, head and arms left (the hair passes behind them); and
    python tools/dress_mannequin.py --stand-refs elf_female
refs/<set>_<hair>_stand.png: each hair on that same green stand. The bake places a frame by the bare sheet and cuts by colour: it misses nothing."""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

BODY, LINE = (0, 230, 0), (0, 100, 0)
WEAR = ["bottoms-wool-trousers", "shoes-leather-boots", "top-gambeson"]  # the coat last: it falls over the trousers


def dress(folder, wear):
    base = Image.open(folder + "/actions_mannequin.png").convert("RGB")
    out = np.asarray(base).copy()
    for name in wear:
        path = next(p for p in glob.glob(folder + "/" + name + ".*") if p.lower().endswith((".png", ".jpeg", ".jpg")))
        a = np.asarray(Image.open(path).convert("RGB").resize(base.size, Image.NEAREST)).astype(int)
        green = a[..., 1] - np.maximum(a[..., 0], a[..., 2]) > 25
        thing = ~green & ~(a.min(2) > 226)
        # white shut in by the coat is the coat's own light: the coat is pale, the paper is what the mannequin does not cover either
        shut = ~green & ~thing & (np.asarray(base).min(2) < 200)
        dark = a.mean(2) < 62
        out[(thing & ~dark) | shut] = BODY
        out[thing & dark] = LINE
    Image.fromarray(out).save(folder + "/actions_mannequin_dressed.png")
    print(folder, "dressed in", ", ".join(wear))


def refs(name):
    doll = "assets/units/paperdoll/%s/" % name
    for path in sorted(glob.glob(doll + "hair-*.png")):
        pic = Image.open(doll + "bare.png").convert("RGBA")
        for layer in WEAR:
            pic.alpha_composite(Image.open(doll + layer + ".png").convert("RGBA"))
        pic.alpha_composite(Image.open(path).convert("RGBA"))
        box = pic.getbbox()
        pic = pic.crop((box[0] - 5, box[1] - 5, box[2] + 5, box[3] + 5))
        big = Image.new("RGB", (pic.width * 6, pic.height * 6), "white")
        pic = pic.resize(big.size, Image.NEAREST)
        big.paste(pic, (0, 0), pic)
        out = "art_source/gemini/figures/refs/%s_%s_dressed.png" % (name, os.path.splitext(os.path.basename(path))[0])
        big.save(out)
        print(out, big.size)


def quilt(green, coat):
    """Dark green stitching, a diamond net over the coat: what it covers reads as padded cloth."""
    ys, xs = np.nonzero(coat)
    step = 26 if green.shape[1] > 1000 else 30
    net = ((xs + ys) % step < 3) | ((xs - ys) % step < 3)
    green[ys[net], xs[net]] = LINE


def layer_of(folder, name, size):
    path = next(p for p in glob.glob(folder + "/" + name + ".*") if p.lower().endswith((".png", ".jpeg", ".jpg")))
    a = np.asarray(Image.open(path).convert("RGB").resize(size, Image.NEAREST)).astype(int)
    return ~(a[..., 1] - np.maximum(a[..., 0], a[..., 2]) > 25) & ~(a.min(2) > 226)


def stand(folder):
    dress(folder, WEAR)
    base = Image.open(folder + "/actions_mannequin.png").convert("RGB")
    out = np.asarray(Image.open(folder + "/actions_mannequin_dressed.png").convert("RGB")).copy()
    bare = np.asarray(base).min(2) < 200
    coat = layer_of(folder, "top-gambeson", base.size)
    a = np.asarray(Image.open(next(iter(glob.glob(folder + "/top-gambeson.*")))).convert("RGB").resize(base.size, Image.NEAREST)).astype(int)
    coat |= bare & (a.min(2) > 226)  # the coat's own light
    legs = layer_of(folder, "bottoms-wool-trousers", base.size) | layer_of(folder, "shoes-leather-boots", base.size)
    legs = np.asarray(Image.fromarray((legs * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(15))) > 127
    # (the hands stay, where they hang before the legs: the trousers' sheet shows them green)
    out[legs & ~((~layer_of(folder, "bottoms-wool-trousers", base.size)) & bare & ~coat & ~layer_of(folder, "shoes-leather-boots", base.size))] = 255
    quilt(out, coat & (out[..., 1] == BODY[1]))
    # what is left loose of the legs (their outline, an ankle): only the piece of each cell with the coat in it stays, and its hands
    from collections import deque
    ink = out.min(2) < 200
    seen = np.zeros(ink.shape, bool)
    h, w = ink.shape
    for y, x in zip(*np.nonzero(ink)):
        if seen[y, x]:
            continue
        seen[y, x] = True
        part, todo = [], deque([(y, x)])
        while todo:
            q = todo.popleft()
            part.append(q)
            for j in (-1, 0, 1):
                for i in (-1, 0, 1):
                    n = (q[0] + j, q[1] + i)
                    if 0 <= n[0] < h and 0 <= n[1] < w and ink[n] and not seen[n]:
                        seen[n] = True
                        todo.append(n)
        if len(part) < 0.004 * h * w / 24 * 10:
            for q in part:
                out[q] = 255
    Image.fromarray(out).save(folder + "/actions_mannequin_stand.png")
    print(folder, "on a wig stand")


def stand_refs(name):
    doll = "assets/units/paperdoll/%s/" % name
    read = lambda n: np.asarray(Image.open(doll + n + ".png").convert("RGBA")).astype(int)
    bare, coat, legs = read("bare"), read("top-gambeson"), read("bottoms-wool-trousers")
    shoes = read("shoes-leather-boots")
    on = lambda a: a[..., 3] > 127
    body = on(coat) | on(bare)
    waist = np.nonzero(on(legs).any(1))[0].min() + 1
    body[waist:] &= on(bare)[waist:] & ~on(legs)[waist:] & ~on(shoes)[waist:]
    body[np.nonzero(on(shoes).any(1))[0].min():] = False
    pic = np.full(bare.shape[:2] + (3,), 255, np.uint8)
    pic[body] = BODY
    top = np.where(on(coat)[..., None], coat, bare)
    pic[body & (top[..., :3].mean(2) < 62)] = LINE
    ys, xs = np.nonzero(on(coat) & body)
    net = ((xs + ys) % 8 == 0) | ((xs - ys) % 8 == 0)
    pic[ys[net], xs[net]] = LINE
    for path in sorted(glob.glob(doll + "hair-*.png")):
        hair = np.asarray(Image.open(path).convert("RGBA")).astype(int)
        one = pic.copy()
        one[on(hair)] = hair[on(hair)][:, :3]
        ys, xs = np.nonzero(one.min(2) < 255)
        one = Image.fromarray(one).crop((xs.min() - 5, ys.min() - 5, xs.max() + 6, ys.max() + 6))
        out = "art_source/gemini/figures/refs/%s_%s_stand.png" % (name, os.path.splitext(os.path.basename(path))[0])
        one.resize((one.width * 6, one.height * 6), Image.NEAREST).save(out)
        print(out)


if sys.argv[1] == "--refs":
    refs(sys.argv[2])
elif sys.argv[1] == "--stand":
    stand(sys.argv[2])
elif sys.argv[1] == "--stand-refs":
    stand_refs(sys.argv[2])
else:
    dress(sys.argv[1], sys.argv[2:] or WEAR)
