"""A trial in the game, on this PC only: python tools/qwen_queue/trial.py in human_male g1 [top-gambeson=g2 top-chainmail=g1,g2 shoes-leather-boots=- ...]   |   out     (two draws: of its first and its second sheet; -: the game's own stays)
"in" writes the body's slash strips (assets/units/paperdoll/BODY/anim/attack_slash/PIECE.png) from the painted layers of that draw; the first and
the last frame, the standing body, take the game's own still layer. The strips it replaces are kept in queue/trial_kept, and "out" puts them back.
Then let Godot import them (--import). Nothing of a trial is committed."""
import json, shutil, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cut
from jobs import DOLLS, ITEMS, QUEUE, body, parts
KEPT = QUEUE/"trial_kept"

def strip(people, item, draw):
    n = body(people).width; s = Image.new("RGBA", (n*6, n)); still = Image.open(DOLLS/people/f"{item}.png").convert("RGBA")
    for k in (0, 5):
        s.paste(still, (k*n, 0)); a, b = (np.asarray(im)[..., 3] > 127 for im in (body(people), body(f"{people}/attack_slash#{k}")))
        print(f"  {item} frame {k}: the standing layer on it, the body {(a & b).sum()/(a | b).sum():.0%} the same")
    draws = draw.split(",")*2
    for d, (tag, poses) in zip(draws, parts(item)):
        i = f"{people}_{item}_{tag}_{d}"; f = cut.work(i)
        for k, (where, _) in enumerate(poses, 1): s.paste(Image.open(QUEUE/"cut"/i/f"layer_{k}.png"), (int(where.split("#")[1])*n, 0))
        print(f"  {item} {tag}: pose {[x['pose'] for x in f['frames']]} missing {f['missing']}")
    return s
def put_in(people, draw, other):
    for item in ITEMS:
        if other.get(item) == "-": continue          # the game's own stays
        to = DOLLS/people/"anim/attack_slash"/f"{item}.png"; keep = KEPT/people/f"{item}.png"; s = strip(people, item, other.get(item, draw)); keep.parent.mkdir(parents=True, exist_ok=True)
        if not keep.exists() and not (KEPT/people/f"{item}.none").exists(): shutil.copy2(to, keep) if to.exists() else (KEPT/people/f"{item}.none").write_text("")
        s.save(to); print("in:", to.relative_to(DOLLS))
def take_out():
    for keep in KEPT.glob("*/*"):
        to = DOLLS/keep.parent.name/"anim/attack_slash"/f"{keep.stem}.png"
        if keep.suffix == ".png": shutil.copy2(keep, to)
        else: to.unlink(missing_ok=True); Path(str(to)+".import").unlink(missing_ok=True)
        print("back:", to.relative_to(DOLLS))
    if KEPT.exists(): shutil.rmtree(KEPT)            # our own copies, all put back above
if __name__ == "__main__":
    if sys.argv[1] == "out": take_out()
    else: put_in(sys.argv[2], sys.argv[3], dict(a.split("=") for a in sys.argv[4:]))
