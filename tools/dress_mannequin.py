"""Dresses a mannequin sheet (tools/make_mannequin.gd) in what was already painted over it, all in the mannequin's own two greens: a coat, trousers and boots.
Why (2026-12-24): with only hair to add, Gemini saw an undressed woman, lying on her back in the death's last frames, and refused three hair sheets of four
("I can't generate unsafe images"); every sheet with clothes on it went through. The bake cuts a layer by its colour (whatever is neither green nor white),
so green clothes change nothing for it.

    python tools/dress_mannequin.py art_source/gemini/figures/elf_female/12/body [bottoms-wool-trousers shoes-leather-boots top-gambeson]
writes actions_mannequin_dressed.png there. Also, once for each set:
    python tools/dress_mannequin.py --refs elf_female
writes refs/<set>_<hair>_dressed.png: the hair references with the same clothes on, from the game's own layers."""
import glob
import os
import sys

import numpy as np
from PIL import Image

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


if sys.argv[1] == "--refs":
    refs(sys.argv[2])
else:
    dress(sys.argv[1], sys.argv[2:] or WEAR)
