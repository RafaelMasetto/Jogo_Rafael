"""Step 41j: the stand-ins of a mill-pond's folk, drawn by code at the board's own size until the owner paints them (art_source/gemini/pond_folk_prompts.md): five drowned,
three masters. Writes art_source/pixellab/beasts/pond_*/east.png; then tools/import_beasts.gd and Godot's --import."""
import os
from PIL import Image, ImageDraw

INK, EYE, WEED, WEED_LIT = (12, 12, 14), (214, 232, 190), (44, 66, 34), (84, 112, 52)
SKIN = ((74, 92, 90), (118, 138, 128), (164, 182, 162))  # drowned: grey-green, deep, middle, lit


def finish(img, look):
    w, h = img.size
    out = img.copy()
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and img.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                out.putpixel((x, y), INK + (255,))
    out = out.crop(out.getbbox())
    path = "art_source/pixellab/beasts/%s/east.png" % look
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path)
    print(path, out.size)


def limb(d, pts, tones, wide):
    d.line(pts, fill=tones[0], width=wide, joint="curve")
    d.line([(x - 1, y) for x, y in pts], fill=tones[1], width=max(1, wide - 2), joint="curve")


def drowned(look, cloth, hair, belly=0, skirt=False, hat="", long_hair=False):
    """Stooped, both arms held out before it, water running off."""
    img = Image.new("RGBA", (56, 60)); d = ImageDraw.Draw(img)
    dark, mid, lit = cloth
    limb(d, [(30, 26), (39, 27), (47, 24)], SKIN, 4)  # the far arm
    d.ellipse([45, 21, 50, 26], fill=SKIN[0])
    if skirt:
        d.polygon([(18, 32), (32, 32), (36, 52), (13, 53)], fill=dark); d.polygon([(18, 32), (26, 32), (25, 52), (14, 53)], fill=mid)
        d.rectangle([18, 52, 21, 55], fill=SKIN[1]); d.rectangle([28, 51, 31, 54], fill=SKIN[0])
    else:
        limb(d, [(28, 36), (31, 45), (29, 53)], (dark, dark, mid), 6); d.rectangle([28, 52, 34, 54], fill=SKIN[0])
        limb(d, [(21, 36), (20, 46), (18, 54)], (dark, mid, lit), 6); d.rectangle([17, 53, 24, 56], fill=SKIN[1])
    d.polygon([(15, 21), (29, 18), (34 + belly, 30), (32 + belly, 38), (17, 38), (13, 29)], fill=dark)  # the trunk, bent forward
    d.polygon([(16, 21), (27, 19), (29 + belly, 30), (27 + belly, 37), (18, 37), (14, 29)], fill=mid)
    d.line([(17, 22), (15, 29), (18, 36)], fill=lit, width=2)
    d.line([(22, 21), (25 + belly // 2, 37)], fill=WEED, width=2)
    limb(d, [(21, 24), (31, 30), (42, 30)], (dark, mid, lit), 5)  # the near arm
    d.ellipse([40, 27, 47, 33], fill=SKIN[1]); d.line([(46, 28), (49, 29)], fill=SKIN[2]); d.line([(46, 31), (49, 32)], fill=SKIN[2])
    if long_hair:
        d.polygon([(20, 8), (28, 7), (24, 30), (15, 33), (16, 18)], fill=hair)
    d.ellipse([22, 7, 34, 20], fill=SKIN[1]); d.ellipse([23, 7, 32, 15], fill=SKIN[2])  # the head
    d.polygon([(22, 7), (30, 5), (33, 8), (26, 10), (23, 16), (21, 14)], fill=hair)
    d.rectangle([29, 12, 30, 13], fill=EYE); d.rectangle([33, 12, 33, 13], fill=EYE); d.line([(29, 17), (33, 17)], fill=INK)
    if hat == "helmet":
        d.pieslice([20, 2, 36, 18], 180, 360, fill=(104, 78, 60)); d.line([(19, 10), (37, 10)], fill=(150, 104, 70), width=2); d.line([(24, 5), (30, 4)], fill=(186, 176, 160))
    elif hat == "hood":
        d.polygon([(19, 20), (19, 9), (26, 3), (34, 6), (31, 9), (27, 9), (25, 20)], fill=dark); d.line([(20, 18), (20, 9), (26, 4)], fill=lit)
    elif hat == "cap":
        d.polygon([(20, 9), (24, 3), (34, 5), (35, 9)], fill=mid); d.line([(22, 6), (32, 5)], fill=lit)
    for x, y, n in ((16, 36, 7), (24, 38, 5), (43, 33, 6), (31 + belly, 36, 8)):
        d.line([(x, y), (x, y + n)], fill=WEED_LIT if n % 2 else (150, 190, 196))
    finish(img, look)


def master(look, skin, coat, face):
    """Very fat, bow-legged, his hands folded on a wet waistcoat; the face says which pond."""
    img = Image.new("RGBA", (80, 72)); d = ImageDraw.Draw(img)
    lean = face == "pike"
    fat = 0 if not lean else 9
    limb(d, [(45, 50), (52, 58), (48, 66)], skin, 9); d.polygon([(44, 65), (62, 66), (60, 70), (44, 70)], fill=skin[0])
    limb(d, [(29, 50), (22, 58), (26, 66)], skin, 9); d.polygon([(20, 65), (38, 67), (36, 71), (20, 71)], fill=skin[1]); d.line([(26, 67), (27, 71)], fill=skin[0]); d.line([(32, 68), (32, 71)], fill=skin[0])
    d.polygon([(14 + fat, 40), (8 + fat, 60), (18 + fat, 58)], fill=coat[0])  # the coat's tail, dripping
    d.ellipse([14 + fat, 20, 62 - fat, 60], fill=coat[0]); d.ellipse([15 + fat, 20, 52 - fat, 57], fill=coat[1])
    d.ellipse([28, 28, 62 - fat, 59], fill=skin[1]); d.ellipse([32, 30, 56 - fat, 50], fill=skin[2])  # the belly
    for x, y in ((38, 40), (46, 36), (44, 50), (52 - fat, 44)):
        d.ellipse([x, y, x + 3, y + 2], fill=skin[0])
    d.line([(20 + fat, 25), (17 + fat, 38), (20 + fat, 50)], fill=coat[2], width=2)
    limb(d, [(22 + fat // 2, 32), (27, 46), (42, 48)], (coat[0], coat[1], coat[2]), 8); d.ellipse([39, 43, 50, 52], fill=skin[1]); d.line([(48, 45), (53, 45)], fill=skin[2], width=2); d.line([(48, 49), (53, 50)], fill=skin[2], width=2)
    if face == "frog":
        d.ellipse([27, 7, 58, 31], fill=skin[1]); d.ellipse([29, 8, 52, 24], fill=skin[2])
        for x in (33, 49):
            d.ellipse([x, 2, x + 9, 11], fill=skin[1]); d.ellipse([x + 2, 3, x + 8, 9], fill=(232, 204, 92)); d.rectangle([x + 4, 5, x + 7, 6], fill=INK)
        d.line([(33, 22), (45, 26), (57, 21)], fill=INK, width=2)
        for x in range(32, 56, 4):
            d.line([(x, 27), (x - 2 + x % 3, 38 + x % 5)], fill=WEED if x % 8 else WEED_LIT, width=3)
    elif face == "catfish":
        d.ellipse([24, 6, 60, 30], fill=skin[1]); d.ellipse([26, 7, 52, 20], fill=skin[2])
        for x in (36, 52):
            d.rectangle([x, 12, x + 2, 14], fill=(240, 240, 220)); d.point((x + 2, 13), fill=INK)
        d.line([(30, 23), (46, 26), (60, 22)], fill=INK, width=2)
        for x0, x1, y1 in ((32, 14, 40), (38, 26, 46), (54, 68, 38), (58, 74, 28)):
            d.line([(x0, 23), ((x0 + x1) // 2, 34), (x1, y1)], fill=skin[2], width=2)
        d.polygon([(26, 12), (14, 6), (24, 20)], fill=skin[0])
    else:
        d.polygon([(26, 12), (40, 6), (54, 12), (76, 20), (76, 24), (52, 27), (30, 26)], fill=skin[1]); d.polygon([(28, 12), (40, 7), (54, 13), (72, 20), (40, 18)], fill=skin[2])
        d.line([(48, 24), (75, 22)], fill=INK)
        for x in range(52, 74, 4):
            d.line([(x, 23), (x + 1, 20)], fill=(244, 244, 228))
        d.ellipse([42, 10, 48, 16], fill=(232, 204, 92)); d.rectangle([45, 12, 46, 14], fill=INK)
        for i in range(4):
            d.line([(30 - i, 10 + i * 3), (18 - i, 4 + i * 6)], fill=skin[0], width=2)
    for x, y, n in ((10 + fat, 59, 5), (30, 58, 5), (52 - fat, 57, 6)):
        d.line([(x, y), (x, y + n)], fill=(150, 190, 196))
    finish(img, look)


def rusalka(look, dress, hair, mark):
    """Upright and slender, one hand held out palm up, the other drawing a comb through hair that reaches the ground and runs with water."""
    img = Image.new("RGBA", (52, 62)); d = ImageDraw.Draw(img)
    skin = ((120, 142, 150), (176, 196, 198), (222, 234, 230))
    dark, mid, lit = dress
    d.polygon([(18, 9), (30, 6), (30, 20), (25, 40), (20, 56), (7, 58), (10, 38), (14, 20)], fill=hair[0])  # the hair, all of it
    for i in range(4):
        d.line([(20 + i, 12), (14 + i * 2, 34), (9 + i * 3, 56)], fill=hair[1])
    limb(d, [(29, 24), (38, 27), (45, 24)], skin, 4); d.line([(44, 23), (49, 23)], fill=skin[2], width=2)
    d.polygon([(21, 21), (31, 20), (32, 33), (38, 55), (18, 57), (20, 33)], fill=dark); d.polygon([(21, 21), (28, 20), (27, 33), (28, 55), (18, 57), (20, 33)], fill=mid)
    d.line([(22, 23), (21, 34), (20, 55)], fill=lit, width=2); d.line([(27, 34), (31, 54)], fill=lit)
    d.rectangle([22, 56, 26, 58], fill=skin[1]); d.rectangle([31, 55, 35, 57], fill=skin[0])
    limb(d, [(23, 24), (15, 27), (16, 18)], skin, 4); d.line([(13, 14), (20, 14)], fill=(238, 232, 206), width=2)
    for x in range(13, 20, 2):
        d.line([(x, 15), (x, 18)], fill=(238, 232, 206))
    d.ellipse([22, 6, 34, 19], fill=skin[1]); d.ellipse([23, 7, 33, 16], fill=skin[2])
    d.polygon([(21, 6), (30, 4), (34, 8), (27, 9), (23, 14), (20, 14)], fill=hair[0]); d.line([(22, 7), (30, 5)], fill=hair[1])
    d.rectangle([28, 11, 29, 12], fill=(24, 60, 66)); d.rectangle([32, 11, 32, 12], fill=(24, 60, 66)); d.line([(29, 16), (32, 15)], fill=(150, 60, 70))
    if mark == "wreath":
        for i, x in enumerate(range(21, 34, 3)):
            d.ellipse([x, 4 + (i % 2), x + 3, 7 + (i % 2)], fill=((242, 240, 220), (208, 190, 84), WEED_LIT)[i % 3])
    elif mark == "veil":
        d.polygon([(20, 6), (31, 3), (35, 8), (22, 12), (17, 40), (9, 44), (14, 20)], fill=(206, 214, 214)); d.line([(21, 8), (15, 24), (12, 42)], fill=(246, 250, 248), width=2)
    elif mark == "reeds":
        for x, y in ((20, 5), (24, 3), (29, 3), (33, 5)):
            d.line([(x, y + 3), (x - 3 + (x - 20) // 3, y - 3)], fill=WEED_LIT, width=2)
    finish(img, look)


rusalka("pond_3_rusalka", ((58, 92, 84), (102, 142, 124), (170, 200, 176)), ((68, 112, 62), (118, 164, 92)), "wreath")
rusalka("pond_3_bride", ((128, 132, 142), (186, 190, 194), (232, 234, 230)), ((150, 116, 60), (206, 176, 104)), "veil")
rusalka("pond_3_black", ((34, 26, 44), (62, 48, 78), (108, 88, 128)), ((20, 20, 28), (58, 60, 78)), "reeds")
drowned("pond_1_man", ((58, 52, 44), (98, 88, 70), (140, 128, 100)), (44, 38, 30))
drowned("pond_1_woman", ((44, 56, 76), (74, 92, 116), (118, 138, 156)), (112, 74, 38), skirt=True, long_hair=True)
drowned("pond_1_soldier", ((70, 40, 36), (116, 62, 50), (158, 98, 76)), (30, 30, 30), hat="helmet")
drowned("pond_1_carter", ((60, 66, 38), (98, 106, 60), (142, 148, 92)), (92, 88, 80), belly=5, hat="cap")
drowned("pond_1_monk", ((40, 34, 32), (68, 58, 54), (104, 92, 84)), (120, 116, 108), hat="hood", skirt=True)
master("pond_2_master", ((58, 82, 36), (98, 128, 56), (154, 178, 92)), ((52, 34, 40), (92, 56, 62), (136, 92, 92)), "frog")
master("pond_2_catfish", ((52, 56, 66), (88, 94, 104), (142, 146, 148)), ((36, 52, 48), (58, 82, 74), (96, 124, 110)), "catfish")
master("pond_2_pike", ((60, 74, 40), (112, 124, 60), (190, 190, 120)), ((40, 42, 58), (66, 70, 94), (108, 112, 134)), "pike")
