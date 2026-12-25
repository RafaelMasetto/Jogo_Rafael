"""Step 41i: the bronze birds' stand-ins, drawn by code at the board's own size until the owner paints them (art_source/gemini/bronze_birds_prompts.md).
Writes art_source/pixellab/beasts/bird_1_bronze/east.png and bird_2_old/east.png; then tools/import_beasts.gd and Godot's --import."""
import os
from PIL import Image, ImageDraw

DARK, LOW, MID, HIGH, SHINE = (74, 42, 18), (122, 74, 30), (176, 114, 46), (222, 168, 82), (255, 226, 150)
GREY, PALE, LEG, EYE, INK = (92, 88, 74), (150, 144, 120), (70, 64, 48), (214, 46, 30), (16, 10, 8)


def finish(img, path):
    """The near-black outline all round, then the picture alone."""
    w, h = img.size
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and img.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), INK + (255,))
    out = out.crop(out.getbbox())
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path)
    print(path, out.size)


def feather(d, x0, y0, x1, y1, c, edge):
    d.line([(x0, y0), (x1, y1)], fill=c, width=3)
    d.line([(x0, y0 - 1), (x1, y1 - 1)], fill=edge)


class Small:
    """Draws at a share of the coordinates given: a flock's bird is no taller than a wolf, wings and all."""

    def __init__(self, d, k):
        self.d, self.k = d, k

    def _at(self, pts):
        flat = [v for p in pts for v in (p if isinstance(p, tuple) else (p,))]
        return [round(v * self.k) for v in flat]

    def line(self, pts, fill, width=1):
        self.d.line(self._at(pts), fill=fill, width=max(1, round(width * self.k)))

    def polygon(self, pts, fill):
        self.d.polygon(self._at(pts), fill=fill)

    def ellipse(self, pts, fill):
        self.d.ellipse(self._at(pts), fill=fill)

    def point(self, pts, fill):
        self.d.point(self._at(pts), fill=fill)


def bird():
    """In the air, wings thrown up, a long neck drawn back, legs trailing."""
    img = Image.new("RGBA", (72, 60)); d = Small(ImageDraw.Draw(img), 0.72)
    for i in range(6):  # the far wing
        feather(d, 38 + i, 30, 44 + i * 4, 8 + i * 3, LOW, MID)
    d.polygon([(34, 30), (44, 16), (52, 24), (44, 34)], fill=DARK)
    d.line([(26, 41), (12, 50)], fill=LEG, width=2); d.line([(30, 42), (17, 54)], fill=LEG, width=2)  # the legs
    for i in range(4):  # the tail
        feather(d, 24, 36, 10 + i, 30 + i * 4, LOW, HIGH)
    d.ellipse([22, 29, 46, 43], fill=GREY); d.ellipse([24, 29, 44, 38], fill=PALE)  # the body
    d.line([(42, 33), (49, 38), (54, 33), (55, 27)], fill=GREY, width=4)  # the neck, an S
    d.line([(43, 32), (50, 36), (54, 31)], fill=PALE)
    d.ellipse([51, 21, 59, 28], fill=GREY); d.line([(50, 21), (45, 17)], fill=MID, width=2)  # the head and its crest
    d.polygon([(58, 22), (70, 27), (58, 27)], fill=MID); d.line([(58, 22), (69, 26)], fill=SHINE)  # the beak
    d.point([(55, 24), (56, 24)], fill=EYE)
    for i in range(7):  # the near wing, each feather edged with metal
        feather(d, 34 - i, 33, 30 - i * 4, 5 + i * 4, MID, SHINE)
    d.polygon([(40, 34), (32, 14), (18, 22), (24, 38)], fill=LOW)
    for k in range(5):
        d.line([(37 - k * 3, 33 - k), (31 - k * 3, 17 + k * 2)], fill=HIGH)
    finish(img, "art_source/pixellab/beasts/bird_1_bronze/east.png")


def old():
    """On the ground: a great hunched body all plates of bronze, two thick legs, a neck like a crane's with a spearhead on it."""
    img = Image.new("RGBA", (96, 78)); d = ImageDraw.Draw(img)
    d.line([(48, 50), (52, 62), (47, 74)], fill=DARK, width=5); d.line([(47, 74), (57, 75)], fill=DARK, width=3)  # the far leg
    for i in range(5):  # the tail drags
        feather(d, 26, 44 + i, 4 + i, 58 + i * 3, LOW, HIGH)
    d.ellipse([20, 22, 62, 58], fill=LOW)
    for r in range(5):  # the wing's plates, row on row
        for c in range(7 - r // 2):
            x, y = 23 + c * 5 + r % 2 * 2, 27 + r * 6
            d.ellipse([x, y, x + 8, y + 9], fill=DARK); d.ellipse([x, y, x + 7, y + 7], fill=MID if (r + c) % 3 else HIGH); d.line([(x + 1, y + 1), (x + 5, y)], fill=SHINE)
    for i in range(4):
        feather(d, 30 + i * 5, 52, 14 + i * 6, 65 + i % 2 * 2, MID, SHINE)
    d.line([(38, 54), (37, 65), (41, 75)], fill=LEG, width=5); d.line([(41, 76), (52, 76)], fill=LEG, width=3)  # the near leg
    d.line([(56, 36), (67, 40), (71, 31), (66, 21), (69, 12)], fill=GREY, width=7, joint="curve")
    d.line([(57, 33), (66, 36), (68, 30), (64, 21), (67, 11)], fill=PALE, width=2)
    for y in (17, 22, 27, 33):
        d.line([(65, y), (72, y + 1)], fill=LOW)
    d.ellipse([63, 5, 76, 15], fill=GREY); d.ellipse([64, 5, 74, 11], fill=PALE)
    for i in range(4):  # the crown
        d.line([(66 - i, 6), (58 - i * 2, 1 + i * 3)], fill=HIGH, width=2)
    d.polygon([(74, 6), (94, 13), (74, 14)], fill=MID); d.line([(74, 7), (92, 12)], fill=SHINE); d.line([(74, 11), (90, 13)], fill=DARK)
    d.rectangle([69, 8, 71, 9], fill=EYE)
    finish(img, "art_source/pixellab/beasts/bird_2_old/east.png")


bird()
old()
