"""Step 46a: the Chudo-Yudo's stand-ins, its body and a biter's head, drawn by code until the owner paints them (art_source/gemini/chudo_yudo_prompts.md). Both face left.
Writes art_source/pixellab/beasts/chudo_body/east.png and chudo_biter/east.png."""
import os
from PIL import Image, ImageDraw

INK, DEEP, SHADE, MID, LIT = (14, 12, 12), (36, 48, 38), (58, 78, 54), (88, 112, 70), (132, 152, 94)
BELLY, BELLY_LIT, BONE, GUM, EYE = (150, 128, 84), (196, 172, 118), (226, 216, 180), (124, 40, 40), (250, 176, 44)


def finish(img, name):
    w, h = img.size
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and img.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), INK + (255,))
    out = out.crop(out.getbbox())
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
    finish(img, "chudo_body")


def biter():
    img = Image.new("RGBA", (52, 40)); d = ImageDraw.Draw(img)
    for i in range(3):  # horns, swept back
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
    finish(img, "chudo_biter")


body()
biter()
