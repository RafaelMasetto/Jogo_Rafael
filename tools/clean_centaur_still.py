"""Cleans a centaur's still painted in Gemini (art_source/gemini/centaur_prompts.md) back onto its 72 by 72 grid, before the sheets are
painted from it: each square becomes the colour most of its middle has, snapped to the colours the prompt names; the human half is laid
back exactly from centaur/refs/ wherever the painting still shows skin or outline there; lone squares outside the figure go.

    python tools/clean_centaur_still.py male
Writes art_source/gemini/centaur/<sex>_still.png's clean version, <sex>_still_clean.png (28 times enlarged), and says what it changed.
"""
import glob
import sys
from collections import Counter

from PIL import Image

N, ZOOM = 72, 28
SKIN = ["e9a985", "be7a5e", "8b4f3e"]
HORSE = ["c9a873", "a07f50", "75583a", "4a3626", "5b4a40", "3a2d28", "241a18", "8a8072", "55504a", "0e0202", "ddcb9f", "e0c088"]  # (the last two: the pale belly, the coat's brightest light)
WHITE = (255, 255, 255)
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def dist(a, b):
    m = (a[0] + b[0]) / 2
    r, g, b_ = a[0] - b[0], a[1] - b[1], a[2] - b[2]
    return (2 + m / 256) * r * r + 4 * g * g + (2 + (255 - m) / 256) * b_ * b_


def main(sex):
    folder = "art_source/gemini/centaur/"
    src = Image.open([f for f in glob.glob(folder + sex + "_still.*")][0]).convert("RGB")
    ref = Image.open(folder + "refs/" + sex + "_top_half.png").convert("RGB").resize((N, N), Image.NEAREST)
    horse = [rgb(h) for h in HORSE] + [WHITE]
    palette = [rgb(h) for h in SKIN] + horse
    if sex == "female":
        palette += [rgb(h) for h in ("9a9892", "747370", "4c4b4b")]  # (her shirt's greys, down to its hem)
    skin = {rgb(h) for h in SKIN}
    cell = src.width / N
    out = Image.new("RGB", (N, N), WHITE)
    kept = human = 0
    for y in range(N):
        for x in range(N):
            r = ref.getpixel((x, y))
            votes = Counter()
            for i in range(5):
                for j in range(5):
                    p = src.getpixel((int((x + 0.26 + 0.12 * i) * cell), int((y + 0.26 + 0.12 * j) * cell)))
                    votes[min(palette if r != WHITE or (31 <= y <= 34 and 42 <= x <= 52) else horse, key=lambda c: dist(c, p))] += 1  # (skin only where the human half is, and down the ragged line at the waist)
            c = votes.most_common(1)[0][0]
            if r != WHITE:
                human += 1
                if c in skin or not (y >= 31 and 43 <= x <= 52):  # (only at the waist does the coat climb over the skin)
                    c = r
                    kept += 1
            out.putpixel((x, y), c)
    # The outline is one colour all round: whatever is near black and touches the white.
    for y in range(1, N - 1):
        for x in range(1, N - 1):
            if out.getpixel((x, y)) == rgb("241a18") and WHITE in [out.getpixel(q) for q in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))]:
                out.putpixel((x, y), rgb("0e0202"))
    # Lone squares: whatever does not hang together with the figure.
    seen, parts = set(), []
    for y in range(N):
        for x in range(N):
            if (x, y) in seen or out.getpixel((x, y)) == WHITE:
                continue
            todo, part = [(x, y)], []
            seen.add((x, y))
            while todo:
                a, b = todo.pop()
                part.append((a, b))
                for q in ((a + i, b + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                    if 0 <= q[0] < N and 0 <= q[1] < N and q not in seen and out.getpixel(q) != WHITE:
                        seen.add(q)
                        todo.append(q)
            parts.append(part)
    parts.sort(key=len, reverse=True)
    for part in parts[1:]:
        for q in part:
            out.putpixel(q, WHITE)
    ys = [y for x, y in parts[0]]
    xs = [x for x, y in parts[0]]
    print("%s: %d by %d, %d squares; %d of the human half's %d laid back; %d loose squares taken out" % (
        sex, max(xs) - min(xs) + 1, max(ys) - min(ys) + 1, len(parts[0]), kept, human, sum(map(len, parts[1:]))))
    out.resize((N * ZOOM, N * ZOOM), Image.NEAREST).save(folder + sex + "_still_clean.png")


main(sys.argv[1])
