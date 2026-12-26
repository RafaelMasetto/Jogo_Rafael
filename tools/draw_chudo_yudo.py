"""Step 46a: the Chudo-Yudo's stand-ins, its body and a biter's head, drawn by code until the owner paints them (art_source/gemini/chudo_yudo_prompts.md). All are drawn facing
left; the heads are kept facing right, as every figure is (the battle turns the enemy's). Writes art_source/pixellab/beasts/chudo_*/east.png."""
import os
from PIL import Image, ImageDraw

INK, DEEP, SHADE, MID, LIT = (14, 12, 12), (36, 48, 38), (58, 78, 54), (88, 112, 70), (132, 152, 94)
BELLY, BELLY_LIT, BONE, GUM, EYE = (150, 128, 84), (196, 172, 118), (226, 216, 180), (124, 40, 40), (250, 176, 44)


def finish(img, name, turn=True):
    w, h = img.size
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and img.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), INK + (255,))
    out = out.crop(out.getbbox())
    if turn:
        out = out.transpose(Image.FLIP_LEFT_RIGHT)
    path = "art_source/pixellab/beasts/%s/east.png" % name
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path)
    print(path, out.size)


def body():
    img = Image.new("RGBA", (190, 170)); d = ImageDraw.Draw(img)
    d.polygon([(120, 60), (176, 86), (186, 130), (170, 158), (120, 150)], fill=DEEP)  # the haunches, going back into the dark
    d.ellipse([14, 18, 150, 156], fill=SHADE); d.ellipse([18, 18, 138, 140], fill=MID); d.ellipse([28, 20, 104, 84], fill=LIT)
    d.ellipse([12, 74, 92, 158], fill=BELLY); d.ellipse([15, 76, 78, 146], fill=BELLY_LIT)
    for i in range(4):  # the belly's plates
        d.arc([14, 72 + i * 13, 86, 104 + i * 13], 30, 150, fill=BELLY, width=2)
    for r in range(8):  # scales, larger toward the back
        for c in range(11):
            x, y = 44 + c * 10 + r % 2 * 5, 26 + r * 13
            if ((x - 82) / 64) ** 2 + ((y - 86) / 66) ** 2 < 0.9 and not (x < 88 and y > 74):
                d.arc([x, y, x + 10, y + 10], 20, 160, fill=SHADE if x < 104 else DEEP, width=2)
    for i in range(7):  # the ridge
        x = 60 + i * 15; y = 19 + max(0, i - 2) ** 2 * 2
        d.polygon([(x, y + 6), (x + 8, y - 11), (x + 13, y + 8)], fill=DEEP); d.line([(x + 1, y + 5), (x + 8, y - 10)], fill=LIT)
    for x, y in ((18, 128), (66, 140)):  # two forefeet, planted
        d.polygon([(x + 6, y - 26), (x + 34, y - 28), (x + 36, y + 14), (x - 4, y + 16)], fill=MID); d.line([(x + 6, y - 24), (x - 2, y + 12)], fill=LIT, width=3)
        for k in range(4):
            d.polygon([(x - 6 + k * 10, y + 10), (x + 2 + k * 10, y + 10), (x - 5 + k * 10, y + 20)], fill=BONE)
    finish(img, "chudo_body", False)


def biter(look, horns=3, scar=False):
    img = Image.new("RGBA", (52, 40)); d = ImageDraw.Draw(img)
    for i in range(min(3, horns)):  # horns, swept back
        d.line([(34, 9 + i * 3), (47, 3 + i * 5)], fill=BONE, width=3 - i // 2)
    d.polygon([(46, 14), (36, 6), (22, 7), (8, 14), (3, 19), (8, 21), (30, 21), (46, 26)], fill=MID)
    d.polygon([(36, 7), (22, 8), (9, 14), (6, 17), (26, 13), (42, 13)], fill=LIT)
    d.polygon([(8, 20), (30, 20), (34, 26), (12, 26)], fill=GUM)
    d.polygon([(46, 20), (32, 24), (12, 30), (7, 33), (14, 36), (34, 34), (46, 27)], fill=SHADE); d.line([(12, 34), (34, 33)], fill=BELLY, width=2)
    for i in range(6):
        d.polygon([(8 + i * 4, 20), (11 + i * 4, 20), (9 + i * 4, 25 - i % 2)], fill=BONE)
    for i in range(5):
        d.polygon([(12 + i * 4, 30 - i // 2), (15 + i * 4, 30 - i // 2), (14 + i * 4, 25)], fill=BONE)
    d.ellipse([24, 10, 30, 15], fill=EYE); d.line([(26, 11), (26, 14)], fill=INK); d.line([(21, 9), (31, 8)], fill=DEEP, width=2)
    d.point([(6, 16), (8, 15)], fill=INK)
    if horns > 3:  # a ram's, down past the jaw
        d.arc([30, 2, 50, 26], 200, 80, fill=BONE, width=4)
    if scar:
        d.line([(18, 6), (30, 19)], fill=BELLY_LIT, width=2); d.ellipse([24, 10, 30, 15], fill=(206, 206, 196))
    finish(img, look)


def burner(look, crest=0, cracked=False):
    """Longer and narrower, soot to the eyes, and a light in its throat."""
    soot, soot_lit, fire, hot = (34, 28, 28), (62, 50, 46), (232, 98, 28), (255, 206, 96)
    img = Image.new("RGBA", (56, 42)); d = ImageDraw.Draw(img)
    for i in range(crest):
        d.polygon([(32 + i * 5, 12), (36 + i * 5, 0 + i * 2), (39 + i * 5, 13)], fill=SHADE); d.line([(33 + i * 5, 11), (36 + i * 5, 1 + i * 2)], fill=LIT)
    d.polygon([(50, 15), (40, 8), (28, 10), (6, 16), (2, 20), (6, 22), (32, 23), (50, 27)], fill=MID)
    d.polygon([(40, 9), (28, 11), (10, 16), (30, 15), (48, 15)], fill=LIT)
    d.polygon([(26, 11), (6, 16), (2, 20), (6, 22), (24, 22)], fill=soot); d.line([(24, 12), (7, 17)], fill=soot_lit, width=2)
    d.polygon([(6, 22), (34, 23), (34, 28), (10, 30)], fill=fire); d.polygon([(14, 23), (34, 23), (34, 26), (18, 27)], fill=hot)
    d.polygon([(50, 22), (34, 26), (10, 31), (5, 33), (12, 36), (36, 36), (50, 29)], fill=SHADE); d.polygon([(22, 28), (10, 31), (5, 33), (12, 36), (22, 36)], fill=soot)
    for i in range(7):
        d.polygon([(6 + i * 4, 22), (8 + i * 4, 22), (7 + i * 4, 26)], fill=BONE)
    d.ellipse([30, 12, 35, 16], fill=hot); d.line([(32, 12), (32, 16)], fill=INK); d.ellipse([4, 17, 7, 19], fill=fire)
    if cracked:
        for x, y in ((38, 14), (44, 18), (36, 20)):
            d.line([(x, y), (x + 5, y + 4), (x + 3, y + 7)], fill=fire)
    finish(img, look)


def old():
    """Grey, thin-skinned, with a beard, and awake."""
    img = Image.new("RGBA", (56, 54)); d = ImageDraw.Draw(img)
    grey, pale, dim = (112, 118, 104), (166, 168, 146), (70, 78, 70)
    for i in range(3):
        d.line([(38 + i * 3, 12), (46 + i * 3, 3 + i * 4), (54, 4 + i * 6)], fill=BONE, width=2)
    d.polygon([(50, 16), (40, 8), (26, 9), (10, 17), (5, 22), (10, 25), (32, 25), (50, 28)], fill=grey); d.polygon([(40, 9), (27, 10), (12, 17), (30, 15), (46, 15)], fill=pale)
    d.polygon([(50, 24), (32, 26), (13, 28), (10, 31), (18, 33), (38, 32), (50, 29)], fill=dim)
    for x in (13, 21, 30):
        d.polygon([(x, 24), (x + 3, 24), (x + 1, 31)], fill=BONE)
    for i in range(7):  # the beard
        d.line([(16 + i * 4, 31), (14 + i * 4 + i % 3, 42 + (i * 5) % 10)], fill=(214, 212, 196) if i % 2 else (164, 162, 150), width=3)
    d.ellipse([26, 11, 34, 18], fill=(240, 236, 214)); d.ellipse([28, 13, 31, 16], fill=(70, 150, 170)); d.point((29, 14), fill=INK)
    d.line([(24, 9), (35, 8)], fill=dim, width=2)
    finish(img, "chudo_old_head")


def hand():
    """Palm down, four fingers like roots, and one that burns, held out."""
    img = Image.new("RGBA", (58, 44)); d = ImageDraw.Draw(img)
    d.polygon([(56, 14), (40, 12), (26, 18), (22, 30), (34, 38), (56, 34)], fill=MID); d.polygon([(54, 15), (40, 13), (27, 19), (30, 22), (54, 21)], fill=LIT)
    for i, (x, y) in enumerate(((10, 34), (16, 40), (26, 42), (36, 42))):
        d.line([(28 + i * 3, 30 + i), ((28 + x) // 2, y - 5), (x, y)], fill=SHADE if i % 2 else MID, width=5); d.polygon([(x + 1, y - 2), (x + 1, y + 2), (x - 5, y + 2)], fill=BONE)
    d.line([(28, 22), (17, 17), (6, 18)], fill=(196, 74, 24), width=6); d.line([(26, 21), (16, 16), (7, 17)], fill=(255, 170, 60), width=3)
    for x, y, r in ((5, 13, 4), (9, 8, 3), (3, 7, 2), (13, 11, 3)):
        d.polygon([(x - r, y + r), (x, y - r - 2), (x + r, y + r)], fill=(240, 120, 36)); d.polygon([(x - r // 2, y + r), (x, y), (x + r // 2, y + r)], fill=(255, 226, 130))
    finish(img, "chudo_hand")


# (the body and "chudo_biter" are painted since 2026-12-26, chudo_yudo_prompts.md: not drawn again, or the paintings would be overwritten)
hand()
biter("chudo_biter_horned", 4)
biter("chudo_biter_scarred", 1, True)
burner("chudo_burner")
burner("chudo_burner_crested", 3)
burner("chudo_burner_cracked", 0, True)
old()
