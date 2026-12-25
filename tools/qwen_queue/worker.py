"""Paints the Qwen queue's jobs one after another, without Claude and without the window: python tools/qwen_queue/worker.py [--only ID]
What it is told: queue/control.txt ("run", "pause" = after this sheet, "stop" = now, this sheet begins again later). What it tells: queue/state.json.
A job is done once queue/out/ID.png exists. Three failures one after another stop it."""
import ctypes as C, json, os, subprocess, sys, time
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from jobs import HOME, QUEUE
HOT, COOL = 84, 70                              # degrees: over HOT the painting is stopped until the card is at COOL
OUT = QUEUE/"out"; CONTROL = QUEUE/"control.txt"; STATE = QUEUE/"state.json"; LOCK = QUEUE/"worker.lock"; M = HOME/"models"
FILES = dict(program=HOME/"program_h3/sd-cli.exe", model=M/"qwen-image-edit-2511-Q4_K_M.gguf", llm=M/"Qwen2.5-VL-7B-Q4_K_M.gguf", vision=M/"Qwen2.5-VL-7B-mmproj-Q8_0.gguf", vae=M/"qwen_image_vae.safetensors", lora=M/"qwen2511-lightning-4steps.safetensors")

class Card:
    """The AMD card's temperature, by its driver; None where it cannot be read."""
    def __init__(self):
        self.ctx = None
        try:
            self.dll = C.WinDLL("atiadlxx.dll"); self.keep = []
            def room(n): b = C.create_string_buffer(n); self.keep.append(b); return C.addressof(b)
            self.cb = C.WINFUNCTYPE(C.c_void_p, C.c_int)(room); ctx = C.c_void_p()
            if self.dll.ADL2_Main_Control_Create(self.cb, 1, C.byref(ctx)) == 0: self.ctx = ctx
        except OSError: pass
    def heat(self):
        if self.ctx is None: return None
        t = C.c_int(); ok = self.dll.ADL2_OverdriveN_Temperature_Get(self.ctx, 0, 1, C.byref(t)) == 0
        return round(t.value/1000) if ok and t.value > 0 else None

def read(path, other):
    try: return path.read_text(encoding="utf-8").strip()
    except OSError: return other
def wish(): return read(CONTROL, "run")
def tell(**what):
    t = STATE.with_suffix(".tmp"); t.write_text(json.dumps(dict(what, at=time.time(), pid=os.getpid()), ensure_ascii=False), encoding="utf-8")
    for _ in range(20):                          # the window may be reading it at that moment
        try: os.replace(t, STATE); return
        except PermissionError: time.sleep(.05)
def alive(pid):
    h = C.windll.kernel32.OpenProcess(0x1000, False, pid)
    if not h: return False
    code = C.c_ulong(); C.windll.kernel32.GetExitCodeProcess(h, C.byref(code)); C.windll.kernel32.CloseHandle(h); return code.value == 259
def running():
    pid = read(LOCK, ""); return pid.isdigit() and alive(int(pid))
def log(text):
    line = f"{time.strftime('%d/%m %H:%M')} {text}"; print(line, flush=True)
    with open(QUEUE/"log.txt", "a", encoding="utf-8") as f: f.write(line + "\n")

def command(job, out):
    prompt = OUT/f"{job['id']}.txt"; prompt.write_text(job["prompt"] + f" <lora:{FILES['lora'].stem}:1>", encoding="utf-8"); w, h = job["size"]
    cmd = [FILES["program"], "--diffusion-model", FILES["model"], "--llm", FILES["llm"], "--llm_vision", FILES["vision"], "--vae", FILES["vae"], "--lora-model-dir", M,
           "--model-args", "qwen_image_zero_cond_t=true", "--prompt-file", prompt, "-W", w, "-H", h, "--steps", job.get("steps", 4), "--cfg-scale", "1.0", "--sampling-method", "euler", "--flow-shift", "3",
           "--seed", job["seed"], "--offload-to-cpu", "--flash-attn", "on", "--segmented-compute", "on", "--vae-tiling", "-v", "-o", out]
    for r in job["refs"]: cmd += ["-r", QUEUE/"refs"/r]
    return [str(c) for c in cmd]

def paint(job, card, left):
    """"done", "failed", "stopped" (the owner) or "hot"."""
    out, part, t0 = OUT/f"{job['id']}.png", OUT/f"{job['id']}.part.png", time.time()
    part.unlink(missing_ok=True)
    with open(OUT/f"{job['id']}.log", "w", encoding="utf-8", errors="replace") as f:
        p = subprocess.Popen(command(job, part), stdout=f, stderr=subprocess.STDOUT, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS | subprocess.CREATE_NO_WINDOW)
        end = None
        while p.poll() is None:
            heat = card.heat(); w = wish(); tell(doing="painting", job=job["id"], started=t0, heat=heat, left=left)
            if w == "stop": end = "stopped"
            elif heat and heat >= HOT: end = "hot"
            elif time.time()-t0 > 2*3600: end = "failed"
            if end: p.kill(); p.wait(); break
            time.sleep(3)
    if end: part.unlink(missing_ok=True); return end
    if p.returncode or not part.exists(): return "failed"
    os.replace(part, out); (OUT/f"{job['id']}.json").write_text(json.dumps(dict(job, minutes=round((time.time()-t0)/60, 1), painted=time.strftime("%Y-%m-%d %H:%M")), ensure_ascii=False, indent=1), encoding="utf-8")
    return "done"

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    if running(): print("It is painting already."); return
    miss = [str(f) for f in FILES.values() if not f.exists()]
    if miss: log("Missing: " + ", ".join(miss)); tell(doing="missing", what=miss); return
    LOCK.write_text(str(os.getpid())); CONTROL.write_text("run"); C.windll.kernel32.SetThreadExecutionState(0x80000001)  # the PC does not go to sleep meanwhile
    card, tries, row = Card(), {}, 0; only = sys.argv[sys.argv.index("--only")+1] if "--only" in sys.argv else None
    try:
        while True:
            if wish() in ("pause", "stop"): log("Paused."); tell(doing="paused"); return
            jobs = [j for j in json.loads((QUEUE/"jobs.json").read_text(encoding="utf-8")) if not (OUT/f"{j['id']}.png").exists() and tries.get(j["id"], 0) < 2 and only in (None, j["id"])]
            if not jobs: log("The queue is empty."); tell(doing="empty"); return
            job = jobs[0]; t = time.time(); how = paint(job, card, len(jobs)); log(f"{job['id']}: {how}, {(time.time()-t)/60:.0f} min")
            if how == "failed":
                tries[job["id"]] = tries.get(job["id"], 0)+1; row += 1
                if row >= 3: log("Three failures in a row: stopped."); tell(doing="failed", job=job["id"]); return
            elif how == "done": row = 0
            elif how == "hot":
                while (card.heat() or 0) > COOL and wish() == "run": tell(doing="cooling", heat=card.heat(), left=len(jobs)); time.sleep(10)
    finally: LOCK.unlink(missing_ok=True)
if __name__ == "__main__": main()
