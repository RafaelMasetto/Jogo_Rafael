"""How each shield looks on an arm: the reference its action sheets attach (2026-12-25).

Attached with the market's front-on picture, over the flat green dummy, Gemini stuck the same flat shield on every frame. The elf woman's
sword sheet, painted over her bare body, has every shield seen right; this lays four of its frames side by side on the green dummy:
the outside, the inside with the fist on the grip, tucked in behind a lunge, and raised.
Writes art_source/gemini/figures/refs/<shield>_held.png. From the repository's root:
    python tools/shield_views.py
"""
from PIL import Image

ANIM = "assets/units/paperdoll/elf_female/anim/"
REFS = "art_source/gemini/figures/refs/"
SHIELDS = {"wooden": "wooden_shield", "heater": "heater_shield", "tower": "tower_shield",
           "reinforced": "reinforced_shield", "buckler": "buckler_shield"}
CUT, ROOF = "sword_slash", "sword_parry"
VIEWS = [(CUT, 0), (CUT, 6), (CUT, 7), (ROOF, 2)]
# The buckler's inside is seen in the parry only; its fourth is the arm at full reach.
OWN = {"buckler": [(CUT, 0), (ROOF, 2), (CUT, 7), (ROOF, 7)]}
FRAMES, SCALE, GAP = 12, 8, 14


def frame(name, clip, index):
    sheet = Image.open(f"{ANIM}{clip}/{name}.png").convert("RGBA")
    width = sheet.width // FRAMES
    return sheet.crop((index * width, 0, (index + 1) * width, sheet.height))


def dummy(img):
    """The figure in the two greens of tools/make_mannequin.gd, on white."""
    out = Image.new("RGBA", img.size, "white")
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = img.getpixel((x, y))
            if a >= 128:
                out.putpixel((x, y), (0, 100, 0, 255) if (r + g + b) / 3 < 84 else (0, 230, 0, 255))
    return out


def clean(shield):
    """The bake left bits of her fist and arm in the shield's layer: they are the dummy's here. Only patches of light skin: a lone pixel is wood."""
    skin = set()
    for y in range(shield.height):
        for x in range(shield.width):
            r, g, b, a = shield.getpixel((x, y))
            if a and r + g + b >= 270 and r - b >= 14 and b >= g * 0.8 and r >= g * 1.12:
                skin.add((x, y))
    out = shield.copy()
    while skin:
        patch, todo = set(), [skin.pop()]
        while todo:
            x, y = todo.pop()
            patch.add((x, y))
            for p in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if p in skin:
                    skin.remove(p)
                    todo.append(p)
        if len(patch) >= 3:
            for p in patch:
                out.putpixel(p, (0, 230, 0, 255))
    # A pixel or two missing in the middle of the board.
    for y in range(1, shield.height - 1):
        for x in range(1, shield.width - 1):
            near = [shield.getpixel(p) for p in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))]
            if not shield.getpixel((x, y))[3] and sum(n[3] > 0 for n in near) >= 3:
                out.putpixel((x, y), next(n for n in near if n[3]))
    return out


def main():
    for look, name in SHIELDS.items():
        cells = []
        for clip, index in OWN.get(look, VIEWS):
            body, shield = frame("bare", clip, index), clean(frame("shield-" + look, clip, index))
            box = Image.alpha_composite(body, shield).getbbox()
            cell = dummy(body)
            cell.alpha_composite(shield)
            cells.append(cell.crop(box))
        height = max(c.height for c in cells)
        strip = Image.new("RGB", (sum(c.width + GAP for c in cells) + GAP, height + 2 * GAP), "white")
        x = GAP
        for c in cells:
            strip.paste(c.convert("RGB"), (x, GAP + height - c.height))
            x += c.width + GAP
        strip.resize((strip.width * SCALE, strip.height * SCALE), Image.NEAREST).save(f"{REFS}{name}_held.png")
        print(f"{REFS}{name}_held.png")


if __name__ == "__main__":
    main()
