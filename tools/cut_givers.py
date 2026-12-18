"""Cuts the contract givers' portraits (step 28a) for the game.

Reads every painting in art_source/gemini/givers/ named like the game wants them ("reeve_m.jpeg", "steward_f.png";
a try such as "reeve_m_2.png" is skipped), crops it to a square (its middle, if Gemini gave another shape), shrinks
it to 512x512 and saves it as assets/illustrations/givers/<name>.jpg, where Givers.portrait_path finds it.

Run from the project folder:  python tools/cut_givers.py
"""
import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art_source" / "gemini" / "givers"
OUT = ROOT / "assets" / "illustrations" / "givers"
SIZE = 512
NAME = re.compile(r"^(reeve|guild_master|merchant|steward|castellan)_(m|f)$")


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    done = 0
    for path in sorted(SRC.iterdir()):
        if path.suffix.lower() not in (".png", ".jpg", ".jpeg", ".webp") or not NAME.match(path.stem):
            continue
        image = Image.open(path).convert("RGB")
        side = min(image.size)
        left = (image.width - side) // 2
        top = (image.height - side) // 2
        image = image.crop((left, top, left + side, top + side)).resize((SIZE, SIZE), Image.LANCZOS)
        image.save(OUT / (path.stem + ".jpg"), quality=90)
        print(f"{path.name} -> assets/illustrations/givers/{path.stem}.jpg")
        done += 1
    print(f"{done} portraits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
