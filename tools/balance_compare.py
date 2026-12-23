"""Step 36f: compares setups of the standalone battle on the same seeds, the AI playing both sides, many battles at once.

  python tools/balance_compare.py 1-24 "plain=--no-hiding;ambushed=--ambush;ours=--ambush=ours"
      [--factions bandits,goblins] [--strengths 2] [--company "--company-level=2 --company-size=6"] [--terrain forest] [--at-once 12]

Each setup is NAME=ARGS, the first the one the others are compared with. For each: the battles won, the company and the enemies left standing,
the rounds, the surprises (the company's / the enemy's), and against the first, seed by seed, the difference in battles won, in
fighters left and in fighters left less enemies left (net), each with its standard error: under twice it, it may be chance.

The battles are those of tools/balance_runs.ps1, faster: --seeds plays many in one go, --fast draws nothing, --fixed-fps does not wait for
the clock (about 5 seconds a battle, 48 a minute). Each process has its own user:// (APPDATA), so they share no test save folder. Strength 0
is Weak, 1 Medium, 2 Strong... A company that always wins, or never, tells nothing: pick its size and level so that it wins half.
"""
import argparse, os, re, statistics, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.path.join(ROOT, "tools", "godot", "Godot_v4.7.2-stable_win64_console.exe")
CHUNK = 6

sys.stdout.reconfigure(encoding="utf-8")
p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
p.add_argument("seeds")
p.add_argument("setups")
p.add_argument("--factions", default="bandits,goblins")
p.add_argument("--strengths", default="2")
p.add_argument("--company", default="--company-level=2 --company-size=6")
p.add_argument("--terrain", default="forest")
p.add_argument("--at-once", type=int, default=12)
a = p.parse_args()
first, last = (int(x) for x in a.seeds.split("-"))
seeds = list(range(first, last + 1))
setups = dict(s.split("=", 1) for s in a.setups.split(";"))
bands = ["%s:%s" % (f, k) for f in a.factions.split(",") for k in a.strengths.split(",")]


def count(text, name):
    m = re.search(name + r"=(\d+)", text)
    return int(m[1]) if m else 0


def play(job):
    setup, band, some = job
    home = os.path.join(tempfile.gettempdir(), "laminas_balance", "%s_%s_%d" % (setup, band.replace(":", ""), some[0]))
    os.makedirs(home, exist_ok=True)
    args = [GODOT, "--headless", "--fixed-fps", "5", "--path", ROOT, "res://scenes/battle.tscn", "--", "--lang=en", "--autoplay", "--quit-on-end",
            "--battle-log", "--speed=300", "--fast", "--seeds=" + ",".join(map(str, some)), "--enemies=" + band,
            "--battle-terrain=" + a.terrain, "--save-dir=user://saves_teste"] + a.company.split() + setups[setup].split()
    try:
        out = subprocess.run(args, env=dict(os.environ, APPDATA=home), capture_output=True, timeout=600).stdout
    except subprocess.TimeoutExpired as e:
        out = e.stdout or b""
    battles = re.split(r"SEED: \d+\r?\n", out.decode("utf-8", "replace"))
    rows = []
    for i, seed in enumerate(some):
        text = battles[i] if i < len(battles) else ""
        m = re.search(r"RESULT: (\w+) \| rounds=(\d+) \| players_alive=(\d+) \| enemies_alive=(\d+) \| enemies_fled=(\d+)", text)
        if not m:
            print("no result: %s %s seed %d" % (setup, band, seed))
            continue
        acts = re.search(r"ACTIONS: (.*)\| enemies(.*)", text)
        rows.append({"key": (band, seed), "setup": setup, "band": band, "won": float(m[1] == "VICTORY"), "rounds": int(m[2]), "left": int(m[3]),
                     "foes": int(m[4]) - int(m[5]), "ours": count(acts[1], "from_hiding") if acts else 0,
                     "theirs": count(acts[2], "from_hiding") if acts else 0, "errors": text.count("SCRIPT ERROR")})
    return rows


start = time.time()
jobs = [(s, b, seeds[i:i + CHUNK]) for i in range(0, len(seeds), CHUNK) for b in bands for s in setups]
with ThreadPoolExecutor(a.at_once) as pool:
    rows = [r for some in pool.map(play, jobs) for r in some]
print("%d battles in %d s, %d script errors" % (len(rows), time.time() - start, sum(r["errors"] for r in rows)))
base = next(iter(setups))
known = {(r["setup"], r["key"]): r for r in rows}
for group in ["all"] + (bands if len(bands) > 1 else []):
    for setup in setups:
        some = [r for r in rows if r["setup"] == setup and group in ("all", r["band"])]
        if not some:
            continue
        mean = lambda k: statistics.mean(r[k] for r in some)
        line = "%-11s %-10s n=%-3d won %3.0f%%  left %.2f  foes %.2f  rounds %4.1f  surprises %.1f / %.1f" % (
            group, setup, len(some), 100 * mean("won"), mean("left"), mean("foes"), mean("rounds"), mean("ours"), mean("theirs"))
        if setup != base:
            pairs = [(r, known[(base, r["key"])]) for r in some if (base, r["key"]) in known]
            for name, of in (("won", lambda r: r["won"]), ("left", lambda r: r["left"]), ("net", lambda r: r["left"] - r["foes"])):
                d = [of(x) - of(y) for x, y in pairs]
                if len(d) > 1:
                    line += "  | %s %+.2f ±%.2f" % (name, statistics.mean(d), statistics.stdev(d) / len(d) ** 0.5)
        print(line)
