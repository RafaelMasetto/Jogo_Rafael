"""Writes the Qwen queue's jobs: python tools/qwen_queue/jobs.py night   (docs: tools/qwen_queue/README.md)

A sheet has eight cells of 40x56 game pixels, four above and four below, each pixel 8x8. The first cell is the green mannequin standing in the
finished piece, at the size of the others; the other seven are the bare mannequin in the poses to dress. So the model copies the piece from the
sheet itself: with the piece on a second picture it painted that picture again in the middle of the sheet (2026-12-25)."""
import json, os, re, sys
from pathlib import Path
import numpy as np
from PIL import Image
REPO = Path(__file__).resolve().parents[2]
HOME = Path(os.environ.get("LOCAL_IMAGE_AI", r"C:\Users\Mazetto\LocalImageAI")); QUEUE = HOME/"queue"
CUT = REPO/"art_source/gemini/figures/cut"; DOLLS = REPO/"assets/units/paperdoll"
G, D = (0, 214, 59), (0, 92, 30); CW, CH, Z = 40, 56, 8; X0, Y0 = 19, 8      # a cell of the 76x76 canvas

def green(path):
    """A bare figure as the flat mannequin: bright green, dark green for outline and inner lines, the briefs gone."""
    a = np.asarray(Image.open(path).convert("RGBA")).astype(int); on = a[..., 3] > 127; s = np.pad(on, 1)
    edge = on & ~(s[:-2, 1:-1] & s[2:, 1:-1] & s[1:-1, :-2] & s[1:-1, 2:]); lum = a[..., :3] @ np.array([.3, .59, .11])
    grey = on & (abs(a[..., 0]-a[..., 2]) < 22) & (lum > 40) & (lum < 130) & ~edge; near = np.zeros_like(on); p = np.pad(grey, 2); h, w = on.shape
    for dy in range(5):
        for dx in range(5): near |= p[dy:dy+h, dx:dx+w]
    out = np.full((h, w, 4), 255, "uint8"); out[on, :3] = G; out[on & ((lum < 62) | edge) & ~(near & ~edge), :3] = D
    return Image.fromarray(out)
def cell(im): return im.crop((X0, Y0, X0+CW, Y0+CH))
def worn(people, item):
    b = green(DOLLS/people/"bare.png"); p = Image.open(DOLLS/people/f"{item}.png").convert("RGBA")
    a = np.array(p); r, g, bl = (a[..., i].astype(int) for i in range(3)); fringe = (a[..., 3] > 0) & (bl > r+25) & (g > r+20)  # teal left over from the cutting
    a[fringe, :3] = a[fringe, :3].min(axis=1, keepdims=True); b.alpha_composite(Image.fromarray(a)); return b
def pieces():
    out = {}
    for part in re.split(r"^## ", (REPO/"art_source/qwen/pieces.md").read_text(encoding="utf-8"), flags=re.M)[1:]:
        key, name, text = part.split("\n", 2); out[key.strip()] = (name.split(":", 1)[1].strip(), " ".join(text.split()))
    return out

PIXELS = ("True pixel art: every block is one square of one flat colour, all blocks are the size of the figures' own and lie on their grid; "
  "crisp and hard-edged. Plain pure white background, empty but for the figures.")
COUNT = {2: "two", 3: "three"}; PLACE = ["above at the left", "above at the right", "below at the left", "below at the right"]
def sheet_prompt(name, text, poses):
    n = COUNT[len(poses)]; two = len(poses) == 2            # two poses: the pattern stands in the last place too
    return ("Edit this pixel art sheet: paint clothing on it, and change nothing else. It shows four figures cut out of flat green card, bright green with a dark green outline. They are stiff cut-outs, not living men: none of them moves an arm, a leg or the head. "
  + (f"The figures {PLACE[0]} and {PLACE[3]} are finished: they wear {name}. Leave them exactly as they are: they are the pattern. " if two else f"The figure {PLACE[0]} is finished: it wears {name}. Leave it exactly as it is: it is the pattern. ")
  + f"The other {n} are bare. Put that very same piece on each of the {n}, whole, copied from the pattern part by part and colour by colour: "
  + "; ".join(f"the one {PLACE[k]}, {w}" for k, w in enumerate(poses, 1)) + f". Each of the {n} ends up fully dressed in it. "
  f"What the piece is made of, from the pattern, all of which must be seen on each of the {n}: {text} "
  "The same colours, the same materials, the same parts at the same places on the body and of the same size as on the pattern; where the body bends or an arm is raised, the piece follows it. "
  "The green card stays as it was wherever the piece does not cover it, block for block, with its dark green outline: every head, both arms, both fists, both legs and feet exactly where they are now, each raised fist on the side where it is raised now, each hanging arm hanging. " + PIXELS)
def still_prompt(name, text): return (
  "Edit this picture. It is a flat green pixel art mannequin of a man, standing, bright green with a dark green outline. Dress him in one piece of medieval gear and nothing else, the gear of a poor sellsword, worn and real: "
  f"{name}. {text} Light falls from the upper left. Everything the piece does not cover stays flat bare green: no skin, no face, no other clothes, no weapon. The mannequin keeps his pose, his place and his size. " + PIXELS)

UP = "with the fist at the picture's LEFT raised beside the head, and the arm at the picture's RIGHT slanting down and out"
SLASH = [("slash/frame_000.png", "with the fist at the picture's LEFT only as high as the chin, well below the top of the head, its elbow bent, and the arm at the picture's RIGHT slanting down and out"), ("slash/frame_001.png", UP), ("slash/frame_002.png", "with the fist at the picture's LEFT raised high over the head, and the arm at the picture's RIGHT hanging low"), ("slash/frame_003.png", "hunched forward, its rounded back and the stump of its far shoulder at the left, its near arm slanting down across the body to the fist at the lower right"),
  ("slash/frame_004.png", "hunched forward, its rounded back and the stump of its far shoulder at the left, its near arm slanting across the body to the fist at the right"), ("slash/frame_005.png", "standing upright, both arms hanging at its sides"), ("walk/frame_003.png", "standing narrow, one leg before the other, both arms hanging at its sides")]
def big(im, k): return im.convert("RGB").resize((im.width*k, im.height*k), Image.NEAREST)
def sheet_job(people, item, tag, poses, cols, seed, z=Z, draw=None):
    name, text = pieces()[item]; rows = 2; s = Image.new("RGB", (CW*cols, CH*rows), "white"); pattern = cell(worn(people, item)).convert("RGB"); s.paste(pattern, (0, 0)); files = [CUT/people/f for f, w in poses]
    for k, p in enumerate(files, 1): s.paste(cell(green(p)).convert("RGB"), (k % cols*CW, k//cols*CH))
    if len(poses) == 2: s.paste(pattern, (CW, CH))
    (QUEUE/"refs").mkdir(parents=True, exist_ok=True); ref = QUEUE/"refs"/f"{people}_{item}_{tag}.png"; big(s, z).save(ref)
    return dict(id=f"{people}_{item}_{tag}_{draw or seed}", people=people, item=item, kind="sheet", tag=tag, cols=cols, z=z, poses=[str(p.relative_to(REPO)) for p in files], prompt=sheet_prompt(name, text, [w for f, w in poses]), refs=[ref.name], size=[CW*cols*z, CH*rows*z], seed=seed)
def still_job(people, item, seed):
    name, text = pieces()[item]; box = Image.new("RGB", (64, 64), "white"); box.paste(cell(green(DOLLS/people/"bare.png")).convert("RGB"), (12, 4)); big(box, 10).save(QUEUE/"refs"/f"{people}_still.png")
    return dict(id=f"{people}_{item}_still_{seed}", people=people, item=item, kind="still", tag="still", prompt=still_prompt(name, text), refs=[f"{people}_still.png"], size=[640, 640], seed=seed)
def slash(people, item, seed, draw=None):
    """The five poses of the slash that need painting (its last frame is the standing one, whose layer the game has)."""
    parts = [("slashA", SLASH[:3]), ("slashB", SLASH[3:5])]
    if item == "top-gambeson": parts = [("slashC", SLASH[:2]), ("slashD", SLASH[2:4]), ("slashB", SLASH[3:5])]    # three poses a sheet left it half undressed, twice
    return [sheet_job(people, item, tag, poses, 2, seed, draw=draw) for tag, poses in parts]
def night(first=3, last=9):
    """One draw of everything before the second of anything."""
    m = "human_male"; items = ("top-gambeson", "top-chainmail", "head-helmet", "shoes-leather-boots"); old = QUEUE/"jobs.json"; out = []
    if old.exists(): out = [j for j in json.loads(old.read_text(encoding="utf-8")) if (QUEUE/"out"/f"{j['id']}.png").exists()]     # painted ones stay to be judged
    for seed in range(first, last+1):
        for i in items: out += slash(m, i, seed)
        if seed in (3, 5, 7): out += [still_job(m, i, seed) for i in items]
    return out
if __name__ == "__main__":
    jobs = globals()[sys.argv[1]](**json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}); QUEUE.mkdir(parents=True, exist_ok=True); (QUEUE/"jobs.json").write_text(json.dumps(jobs, indent=1, ensure_ascii=False), encoding="utf-8"); print(len(jobs), "jobs written to", QUEUE/"jobs.json")
