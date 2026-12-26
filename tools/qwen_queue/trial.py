"""A trial in the game, on this PC only: python tools/qwen_queue/trial.py in human_male attack_slash g1 [top-gambeson=g2 top-chainmail=g1,g2 shoes-leather-boots=- ...]   |   out
"in" writes the body's strips of that blow (assets/units/paperdoll/BODY/anim/CLIP/PIECE.png) from the painted layers of that draw (g1,g2: a draw for each of its sheets; -: the game's own stays);
the frames that are not painted, the standing body's, take the game's own still layer. The strips it replaces are kept in queue/trial_kept, and "out" puts them back.
Then let Godot import them (--import). Nothing of a trial is committed."""
import json, shutil, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cut
from jobs import DOLLS, ITEMS, QUEUE, body, parts
KEPT = QUEUE/"trial_kept"

def strip(people, item, draw, clip="attack_slash"):
    bare = Image.open(DOLLS/people/"anim"/clip/"bare.png"); n = bare.height; count = bare.width//n; s = Image.new("RGBA", (n*count, n)); still = Image.open(DOLLS/people/f"{item}.png").convert("RGBA"); done = set()
    sheets = parts(item, people, clip); draws = (draw.split(",")*len(sheets))[:len(sheets)]
    for d, (tag, poses) in zip(draws, sheets):
        i = f"{people}_{item}_{tag}_{d}"; f = cut.work(i)
        for k, (where, _) in enumerate(poses, 1):
            at = int(where.split("#")[1]); s.paste(Image.open(QUEUE/"cut"/i/f"layer_{k}.png"), (at*n, 0)); done.add(at)
        print(f"  {item} {tag}: pose {[x['pose'] for x in f['frames']]} missing {f['missing']}")
    for k in set(range(count))-done:
        s.paste(still, (k*n, 0)); a, b = (np.asarray(im)[..., 3] > 127 for im in (body(people), body(f"{people}/{clip}#{k}"))); print(f"  {item} frame {k}: the standing layer on it, the body {(a & b).sum()/(a | b).sum():.0%} the same")
    return s
def put_in(people, clip, draw, other):
    for item in ITEMS:
        if other.get(item) == "-": continue
        to = DOLLS/people/"anim"/clip/f"{item}.png"; keep = KEPT/people/clip/f"{item}.png"; s = strip(people, item, other.get(item, draw), clip); keep.parent.mkdir(parents=True, exist_ok=True)
        if not keep.exists() and not keep.with_suffix(".none").exists(): shutil.copy2(to, keep) if to.exists() else keep.with_suffix(".none").write_text("")
        s.save(to); print("in:", to.relative_to(DOLLS))
def take_out():
    for keep in KEPT.glob("*/*/*"):
        to = DOLLS/keep.parent.parent.name/"anim"/keep.parent.name/f"{keep.stem}.png"
        if keep.suffix == ".png": shutil.copy2(keep, to)
        else: to.unlink(missing_ok=True); Path(str(to)+".import").unlink(missing_ok=True)
        print("back:", to.relative_to(DOLLS))
    if KEPT.exists(): shutil.rmtree(KEPT)            # our own copies, all put back above
if __name__ == "__main__":
    if sys.argv[1] == "out": take_out()
    else: put_in(sys.argv[2], sys.argv[3], sys.argv[4], dict(a.split("=") for a in sys.argv[5:]))
