"""Cuts a painted sheet off the green, puts each layer on the bare figure and measures it: python tools/qwen_queue/cut.py ID
Writes queue/cut/ID/ : layer_N.png (on the game's canvas), review.png (the piece in the game, then the poses), moving.gif, facts.json."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parent))
from jobs import BODY, CH, DOLLS, QUEUE, Z, body, cell, green, worn
GROUND = (120, 128, 112, 255)

def native(im, z):
    a = np.asarray(im.convert("RGB")); h, w = a.shape[0]//z, a.shape[1]//z; q = z//4
    a = a[:h*z, :w*z].reshape(h, z, w, z, 3).transpose(0, 2, 1, 3, 4)[:, :, q:z-q, q:z-q].reshape(h, w, -1, 3); return np.median(a, axis=2).astype(int)
def grow(m, n):
    out = m.copy(); p = np.pad(m, n); h, w = m.shape
    for dy in range(2*n+1):
        for dx in range(2*n+1): out |= p[dy:dy+h, dx:dx+w]
    return out
def cut(a, figure, slot=""):
    """The piece's mask: not green, not the white around, on the body or within two pixels of it, and no crumbs of one or two pixels away from it."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]; key = (g > r+30) & (g > b+25); pale = a.min(axis=2) > 232; h, w = pale.shape
    seen, todo = np.zeros((h, w), bool), [(y, x) for y in range(h) for x in range(w) if (y in (0, h-1) or x in (0, w-1)) and pale[y, x]]
    while todo:
        y, x = todo.pop()
        if 0 <= y < h and 0 <= x < w and pale[y, x] and not seen[y, x]: seen[y, x] = True; todo += [(y+1, x), (y-1, x), (y, x+1), (y, x-1)]
    near = grow(figure, 2)
    if slot == "head":                             # a helmet's point stands clear of the head
        for up in range(1, 7): near[:-up] |= figure[up:]
    piece = ~key & ~seen & near; left, keep = piece.copy(), np.zeros((h, w), bool)
    while left.any():
        group, todo = [], [tuple(np.argwhere(left)[0])]
        while todo:
            y, x = todo.pop()
            if 0 <= y < h and 0 <= x < w and left[y, x]: left[y, x] = False; group.append((y, x)); todo += [(y+i, x+j) for i in (-1, 0, 1) for j in (-1, 0, 1)]
        on = sum(figure[p] for p in group)
        rows = np.where(figure.any(axis=1))[0]; at = (np.mean([p[0] for p in group])-rows[0])/(rows[-1]-rows[0]+1)   # 0 the crown, 1 the soles
        if slot == "shoes" and at < .55 or slot == "head" and at > .6: continue       # a boot's brown on the head is no boot
        if len(group) >= 3 and on*2 >= len(group):
            for p in group: keep[p] = True
    return keep
def outline(a, piece):
    """The mannequin's own dark green line where it runs along the piece: it is the piece's outline there, and turns black."""
    r, g, b = a[..., 0], a[..., 1], a[..., 2]; key = (g > r+30) & (g > b+25); dark, bright = key & (g < 140), key & (g >= 140)
    def beside(m): p = np.pad(m, 1); return p[:-2, 1:-1].astype(int)+p[2:, 1:-1]+p[1:-1, :-2]+p[1:-1, 2:]
    return dark & (beside(piece) >= 1) & (beside(bright) <= 1)
def palette(people, item):
    p = np.asarray(Image.open(DOLLS/people/f"{item}.png").convert("RGBA")).astype(int); c = p[p[..., 3] > 127][:, :3]
    c = c[~((c[:, 2] > c[:, 0]+25) & (c[:, 1] > c[:, 0]+20))]; return np.unique(c, axis=0, return_counts=True)
def snap(a, mask, colours):
    out = a.copy(); px = a[mask]
    if len(px): out[mask] = colours[((px[:, None]-colours[None])**2 * np.array([2, 4, 3])).sum(axis=2).argmin(axis=1)]
    return out
KINDS = {"iron or black": lambda c: (c.max(axis=1)-c.min(axis=1) < 26) & (c.mean(axis=1) < 170), "linen": lambda c: (c.mean(axis=1) >= 140) & (c.max(axis=1)-c.min(axis=1) >= 12) | (c.mean(axis=1) >= 170),
         "brown": lambda c: (c[:, 0]-c[:, 2] >= 26) & (c.mean(axis=1) < 140)}
def shares(c):
    c = c[c.mean(axis=1) > 32]                   # the outline is nobody's material
    return {k: float(f(c).mean()) if len(c) else 0. for k, f in KINDS.items()}
def on_ground(im): b = Image.new("RGBA", im.size, GROUND); b.alpha_composite(im); return b.convert("RGB")

def work(ident):
    job = json.loads((QUEUE/"out"/f"{ident}.json").read_text(encoding="utf-8")); sheet = Image.open(QUEUE/"out"/f"{ident}.png"); to = QUEUE/"cut"/ident; to.mkdir(parents=True, exist_ok=True)
    people, item = job["people"], job["item"]; box = tuple(job.get("box") or BODY[people]); X0, Y0, CW = box; colours, counts = palette(people, item); own = body(people); full = own.width; own.alpha_composite(Image.open(DOLLS/people/f"{item}.png").convert("RGBA"))
    want = shares(np.repeat(colours, counts, axis=0)); K = 6; facts = dict(id=ident, frames=[])
    if job["kind"] == "sheet":
        a = native(sheet, Z); cells = [(a[(k//2)*CH:(k//2)*CH+CH, (k % 2)*CW:(k % 2)*CW+CW], p) for k, p in enumerate(job["poses"], 1)]
    else:
        a = native(sheet, 10); x = (64-CW)//2; cells = [(a[4:4+CH, x:x+CW], people)]
    row, top = [cell(own, people, box)], [cell(worn(people, item), people, box).convert("RGB")]
    for k, (c, path) in enumerate(cells, 1):
        g = np.asarray(cell(green(path), people, box)).astype(int); figure = g[..., :3].min(axis=2) < 215; m = cut(c, figure, item.split("-")[0]); line = outline(c, m); s = snap(c, m, colours) if job["kind"] == "sheet" else c.copy(); s[line] = (8, 4, 3); has = shares(c[m]); m = m | line
        lay = np.zeros((full, full, 4), "uint8"); lay[Y0:Y0+CH, X0:X0+CW, :3][m] = s[m]; lay[Y0:Y0+CH, X0:X0+CW, 3][m] = 255; Image.fromarray(lay).save(to/f"layer_{k}.png")
        man = body(path); man.alpha_composite(Image.fromarray(lay)); row.append(cell(man, people, box)); top.append(Image.fromarray(c.astype("uint8")))
        got = (c.min(axis=2) < 215) & grow(figure, 2); miss = [n for n, v in want.items() if v > .04 and has[n] < v*.4]
        facts["frames"].append(dict(pose=round(float((got & figure).sum()/(got | figure).sum()), 3), pixels=int(m.sum()), missing=miss, shares={n: round(v, 2) for n, v in has.items()}))
    extra = sum(int(((c.min(axis=2) < 215) & ~grow(np.asarray(cell(green(p), people, box)).astype(int)[..., :3].min(axis=2) < 215, 3)).sum()) for c, p in cells)
    facts.update(pose=round(min(f["pose"] for f in facts["frames"]), 3), stray=extra, missing=sorted({n for f in facts["frames"] for n in f["missing"]}), wanted={n: round(v, 2) for n, v in want.items()}, minutes=job["minutes"])
    n = len(row); s = Image.new("RGB", (n*CW*K, 2*CH*K), "white")
    for k in range(n): s.paste(top[k].resize((CW*K, CH*K), 0), (k*CW*K, 0)); s.paste(on_ground(row[k]).resize((CW*K, CH*K), 0), (k*CW*K, CH*K))
    s.save(to/"review.png")
    if n > 2:
        f = [on_ground(r).resize((CW*4, CH*4), 0) for r in row]; f[0].save(to/"moving.gif", save_all=True, append_images=f[1:], duration=[300]+[200]*(n-1), loop=0)
    (to/"facts.json").write_text(json.dumps(facts, ensure_ascii=False, indent=1), encoding="utf-8"); return facts
if __name__ == "__main__": print(json.dumps(work(sys.argv[1]), ensure_ascii=False))
