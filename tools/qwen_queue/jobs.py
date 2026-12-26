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
DOLLS = REPO/"assets/units/paperdoll"
G, D = (0, 214, 59), (0, 92, 30); CH, Z = 56, 8
BODY = {"human_male": (23, 8, 40), "human_female": (23, 8, 40), "dwarf_male": (16, 4, 44)}                    # where a cell begins on the body's own canvas, and its width

def body(where):
    """A bare figure of the game: "people" (standing) or "people/clip#frame", from its strip as the game plays it."""
    people, _, rest = where.partition("/")
    if not rest: return Image.open(DOLLS/people/"bare.png").convert("RGBA")
    clip, k = rest.split("#"); s = Image.open(DOLLS/people/"anim"/clip/"bare.png").convert("RGBA"); n = s.height; return s.crop((int(k)*n, 0, int(k)*n+n, n))
def green(where):
    """A bare figure as the flat mannequin: bright green, dark green for outline and inner lines, the underclothes gone."""
    a = np.asarray(body(where)).astype(int); on = a[..., 3] > 127; s = np.pad(on, 1)
    edge = on & ~(s[:-2, 1:-1] & s[2:, 1:-1] & s[1:-1, :-2] & s[1:-1, 2:]); lum = a[..., :3] @ np.array([.3, .59, .11])
    grey = on & (abs(a[..., 0]-a[..., 2]) < 22) & (lum > 40) & (lum < 130) & ~edge; near = np.zeros_like(on); p = np.pad(grey, 2); h, w = on.shape
    for dy in range(5):
        for dx in range(5): near |= p[dy:dy+h, dx:dx+w]
    out = np.full((h, w, 4), 255, "uint8"); out[on, :3] = G; out[on & ((lum < 62) | edge) & ~(near & ~edge), :3] = D
    return Image.fromarray(out)
def cell(im, people, box=None): x, y, w = box or BODY[people]; return im.crop((x, y, x+w, y+CH))
def worn(people, item):
    b = green(people); p = Image.open(DOLLS/people/f"{item}.png").convert("RGBA")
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
  + "; ".join(f"the one {PLACE[k]}, {w}" for k, w in enumerate(poses, 1)) + f". Each of the {n} ends up fully dressed in it: in the finished sheet all FOUR figures wear {name}, the two above and the two below. "
  f"What the piece is made of, from the pattern, all of which must be seen on each of the {n}: {text} "
  "The same colours, the same materials, the same parts at the same places on the body and of the same size as on the pattern; where the body bends or an arm is raised, the piece follows it. "
  "The green card stays as it was wherever the piece does not cover it, block for block, with its dark green outline: every head, both arms, both fists, both legs and feet exactly where they are now, each raised fist on the side where it is raised now, each hanging arm hanging. " + PIXELS)
def still_prompt(name, text): return (
  "Edit this picture. It is a flat green pixel art mannequin of a man, standing, bright green with a dark green outline. Dress him in one piece of medieval gear and nothing else, the gear of a poor sellsword, worn and real: "
  f"{name}. {text} Light falls from the upper left. Everything the piece does not cover stays flat bare green: no skin, no face, no other clothes, no weapon. The mannequin keeps his pose, his place and his size. " + PIXELS)

RAISED = "legs apart, the fist at the picture's LEFT raised high beside the head, the arm at the picture's RIGHT slanting down and out"
REACH = "leaning in a long step to the right, the stump of its far shoulder at the left, its near arm stretched across the body and out to the right"
LOW = "leaning in a long step to the right, the stump of its far shoulder at the left, its near arm slanting steeply down to the lower right"
OUT = "standing upright, the arm at the picture's LEFT hanging, the fist at the picture's RIGHT held a little out from the waist"
# The game's slash (anim/attack_slash): frames 0 and 5 are the standing body, whose layer the game has.
SLASH = [("slashA", [("attack_slash#1", RAISED), ("attack_slash#4", OUT)]), ("slashB", [("attack_slash#2", REACH), ("attack_slash#3", LOW)])]
# Boots are told by the feet: told by its arms, the straddle was left barefoot twice (2026-12-26). It stands in the other place too.
FEET = [("slashE", [("attack_slash#4", "standing, its two feet close together, a boot on each"), ("attack_slash#1", "standing with its feet a little apart, one foot at the lower left, the other at the lower right, both exactly where they are now, a boot on each")]),
  ("slashB", [("attack_slash#2", "in a step, the hind foot at the lower left, the fore foot flat at the lower right, both exactly where they are now, a boot on each"), ("attack_slash#3", "in a step, the hind foot at the lower left, the fore foot flat at the lower right, both exactly where they are now, a boot on each")])]
# The other blows of one body. A pose is told by its arms, and for boots by its feet.
STAND, APART, STEP = ("standing, its two feet close together, a boot on each", FEET[0][1][1][1], FEET[1][1][0][1])
THRUST = {0: ("standing upright, both forearms bent forward at the waist, the fist at the picture's RIGHT a little out", STAND), 1: ("feet apart, the elbow at the picture's LEFT drawn back, both fists as high as the waist", APART),
  2: ("leaning in a step to the right, the stump of its far shoulder at the left, its near arm stretched out level to the right, as high as the shoulder", STEP), 3: ("leaning in a step to the right, the stump of its far shoulder at the left, its near arm stretched out level to the right, as high as the shoulder", STEP)}
FOLDED = ("standing upright, both forearms across the belly, the two fists together out at the picture's RIGHT, as high as the waist", STAND)
BACK = ("feet apart, both forearms across the belly toward the picture's LEFT, the two fists together at the left of the waist", APART)
LIFTED = ("feet apart, both arms reaching over to the SAME side, across the chest and up to the picture's LEFT, the two fists one above the other close beside the left side of the head, only the bent elbow at the picture's right", APART)
DOWN = ("leaning in a step to the right, both arms stretched down side by side to the two fists at the lower right", STEP)
# Clip: how its cells begin on each body's canvas (and their width), and its poses, two a sheet. The frames left out are the standing body's.
BOXES = {"attack_thrust": {"human_male": (20, 8, 48), "human_female": (20, 8, 48), "dwarf_male": (15, 4, 50)}}
def poses_of(people, clip):
    if clip == "attack_thrust": return [("thrustA", [(1, THRUST[1]), (0, THRUST[0])]), ("thrustB", [(2, THRUST[2]), (3, THRUST[3])])]
    if people == "human_male": return [("heavyA", [(1, BACK), (2, LIFTED)]), ("heavyB", [(3, DOWN), (0, FOLDED)]), ("heavyC", [(4, FOLDED), (0, FOLDED)])]
    return [("heavyA", [(1, LIFTED), (2, DOWN)]), ("heavyB", [(0, FOLDED), (3, FOLDED)])]
def parts(item, people="human_male", clip="attack_slash"):
    if clip == "attack_slash": return FEET if item.startswith("shoes-") else SLASH
    return [(tag, [(f"{clip}#{k}", words[item.startswith("shoes-")]) for k, words in poses]) for tag, poses in poses_of(people, clip)]
def big(im, k): return im.convert("RGB").resize((im.width*k, im.height*k), Image.NEAREST)
def told(people, item): p = pieces(); return p.get(f"{item} @{people}") or p[item]
def sheet_job(people, item, tag, poses, seed, draw=None, box=None):
    """Four cells: the pattern first and last, two poses between."""
    name, text = told(people, item); box = box or BODY[people]; w = box[2]; pattern = cell(worn(people, item), people, box).convert("RGB"); s = Image.new("RGB", (w*2, CH*2), "white"); wheres = [f"{people}/{f}" for f, _ in poses]
    for k, im in enumerate([pattern]+[cell(green(p), people, box).convert("RGB") for p in wheres]+[pattern]): s.paste(im, (k % 2*w, k//2*CH))
    (QUEUE/"refs").mkdir(parents=True, exist_ok=True); ref = QUEUE/"refs"/f"{people}_{item}_{tag}_game.png"; big(s, Z).save(ref)
    return dict(id=f"{people}_{item}_{tag}_g{draw or seed}", people=people, item=item, kind="sheet", tag=tag, box=box, poses=wheres, prompt=sheet_prompt(name, text, [w for f, w in poses]), refs=[ref.name], size=[w*2*Z, CH*2*Z], seed=seed)
def still_job(people, item, seed):
    name, text = told(people, item); w = BODY[people][2]; box = Image.new("RGB", (64, 64), "white"); box.paste(cell(green(people), people).convert("RGB"), ((64-w)//2, 4)); big(box, 10).save(QUEUE/"refs"/f"{people}_still.png")
    return dict(id=f"{people}_{item}_still_g{seed}", people=people, item=item, kind="still", tag="still", prompt=still_prompt(name, text), refs=[f"{people}_still.png"], size=[640, 640], seed=seed)
ITEMS = ("top-chainmail", "top-gambeson", "head-helmet", "shoes-leather-boots")
def blow(people, item, seed, clip="attack_slash"): return [sheet_job(people, item, tag, poses, seed, box=BOXES.get(clip, {}).get(people)) for tag, poses in parts(item, people, clip)]
def bodies(draws=3, clips=("attack_slash",)):
    """These blows on the man, the woman and the dwarf, one draw of everything before the second of anything."""
    return [j for seed in range(1, draws+1) for people in ("human_male", "human_female", "dwarf_male") for item in ITEMS for clip in clips for j in blow(people, item, seed, clip)]
if __name__ == "__main__":
    jobs = globals()[sys.argv[1]](**json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}); QUEUE.mkdir(parents=True, exist_ok=True); (QUEUE/"jobs.json").write_text(json.dumps(jobs, indent=1, ensure_ascii=False), encoding="utf-8"); print(len(jobs), "jobs written to", QUEUE/"jobs.json")
