"""The Qwen queue's window: starts and stops the painter, and takes the owner's word on each sheet. Closing it does not stop the painting.
   pythonw tools/qwen_queue/window.pyw      --selftest [picture.png]: opens on made-up files, presses every button, says what came of it"""
import json, shutil, subprocess, sys, time, traceback
import tkinter as tk
from pathlib import Path
from tkinter import messagebox, ttk
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cut, jobs, worker
from PIL import Image, ImageTk
NAMES = {"top-gambeson": "Gambeson", "top-chainmail": "Cota de malha", "head-helmet": "Elmo de ferro", "shoes-leather-boots": "Botas de couro"}
BODIES = {"human_male": "Homem", "human_female": "Mulher", "dwarf_male": "Anão"}
KINDS = {"sheet": "golpe", "still": "parado"}; SAID = {"approved": "aprovada", "again": "refazer", "refused": "recusada"}
BG, FG, DIM, RED, GOOD = "#1e1c1a", "#e8e2d8", "#9a9288", "#e0705a", "#8fbf6a"

class Window:
    def __init__(self, root):
        self.root, self.Q = root, jobs.QUEUE; self.shown = None; self.frames = []; self.k = 0; self.bad = {}
        root.title("Fila do Qwen"); root.configure(bg=BG); root.geometry("1500x860"); root.minsize(1100, 700)
        st = ttk.Style(); st.theme_use("clam"); st.configure("Treeview", background="#2a2724", fieldbackground="#2a2724", foreground=FG, rowheight=26); st.configure("Treeview.Heading", background="#3a3632", foreground=FG); st.map("Treeview", background=[("selected", "#6a5a3a")])
        top = tk.Frame(root, bg=BG); top.pack(fill="x", padx=12, pady=8)
        self.b = {}
        for key, text, do in (("start", "Começar", self.start), ("pause", "Pausar depois desta", lambda: self.tell("pause")), ("stop", "Parar agora", lambda: self.tell("stop"))): self.b[key] = self.button(top, text, do)
        self.now = tk.Label(top, bg=BG, fg=FG, font=("Segoe UI", 11), anchor="w", justify="left"); self.now.pack(side="left", padx=16, fill="x", expand=True)
        body = tk.Frame(root, bg=BG); body.pack(fill="both", expand=True, padx=12)
        self.list = ttk.Treeview(body, columns=("state",), height=20); self.list.heading("#0", text="Folha"); self.list.heading("state", text="Situação"); self.list.column("#0", width=290); self.list.column("state", width=120)
        self.list.pack(side="left", fill="y"); self.list.bind("<<TreeviewSelect>>", lambda e: self.show()); self.list.tag_configure("new", foreground="#f0c060"); self.list.tag_configure("approved", foreground=GOOD); self.list.tag_configure("refused", foreground=DIM); self.list.tag_configure("again", foreground=DIM)
        right = tk.Frame(body, bg=BG); right.pack(side="left", fill="both", expand=True, padx=(12, 0))
        self.title = tk.Label(right, bg=BG, fg=FG, font=("Segoe UI", 14, "bold"), anchor="w"); self.title.pack(fill="x")
        self.facts = tk.Label(right, bg=BG, fg=DIM, font=("Segoe UI", 10), anchor="w", justify="left"); self.facts.pack(fill="x")
        foot = tk.Frame(right, bg=BG); foot.pack(side="bottom", fill="x", pady=8)
        self.move = tk.Label(right, bg=BG); self.move.pack(side="bottom", pady=4); self.view = tk.Label(right, bg=BG); self.view.pack(fill="both", expand=True); self.view.bind("<Configure>", lambda e: self.fit())
        tk.Label(foot, text="O que está errado ou o que mudar (opcional):", bg=BG, fg=DIM).pack(anchor="w"); self.words = tk.Text(foot, height=2, bg="#2a2724", fg=FG, insertbackground=FG, relief="flat", font=("Segoe UI", 10)); self.words.pack(fill="x", pady=4)
        for key, text in (("approved", "Aprovar"), ("again", "Refazer"), ("refused", "Recusar")): self.b[key] = self.button(foot, text, lambda k=key: self.judge(k))
        self.b["large"] = self.button(foot, "Ver a folha grande", self.large); self.tick(); self.step()
    def button(self, where, text, do):
        b = tk.Button(where, text=text, command=do, bg="#4a4238", fg=FG, activebackground="#6a5a3a", activeforeground=FG, disabledforeground="#6e675f", relief="flat", padx=14, pady=6, font=("Segoe UI", 10)); b.pack(side="left", padx=(0, 8)); return b
    # --- files
    def load(self, name, other):
        try: return json.loads((self.Q/name).read_text(encoding="utf-8"))
        except (OSError, ValueError): return other
    def save(self, name, what): t = self.Q/(name+".tmp"); t.write_text(json.dumps(what, ensure_ascii=False, indent=1), encoding="utf-8"); t.replace(self.Q/name)
    def label(self, j): return f"{BODIES.get(j['people'], j['people'])}: {NAMES.get(j['item'], j['item'])}, {KINDS[j['kind']]}{j.get('tag', '')[5:]}, {j['id'].rsplit('_', 1)[1]}"
    # --- the painter
    def start(self):
        if worker.running(): worker.CONTROL.write_text("run")
        else: worker.CONTROL.write_text("run"); subprocess.Popen([str(Path(sys.executable).with_name("pythonw.exe")), str(Path(worker.__file__))], creationflags=0x00000208, close_fds=True)
    def tell(self, word): worker.CONTROL.write_text(word)
    def tick(self):
        try: self.update()
        except Exception: traceback.print_exc()
        self.root.after(3000, self.tick)
    def update(self):
        js, said, s, on = self.load("jobs.json", []), self.load("verdicts.json", {}), self.load("state.json", {}), worker.running(); by = {j["id"]: j for j in js}; word = worker.wish()
        ready = {j["id"] for j in js if (self.Q/"out"/f"{j['id']}.png").exists()}; todo = len(js)-len(ready); heat = f", placa a {s['heat']} °C" if s.get("heat") else ""
        if on and s.get("doing") == "painting" and s.get("job") in by: t = f"Pintando: {self.label(by[s['job']])}, há {(time.time()-s['started'])/60:.0f} min{heat}. Faltam {todo}." + (" Vai pausar depois desta." if word == "pause" else "")
        elif on and s.get("doing") == "cooling": t = f"Esperando a placa esfriar{heat}. Faltam {todo}."
        elif on: t = "Começando..."
        else: t = {"empty": "Fila vazia: tudo pintado.", "failed": "Parou: três falhas seguidas.", "missing": "Faltam arquivos do modelo neste PC."}.get(s.get("doing") if todo or s.get("doing") == "empty" else "empty", f"Parado. Faltam {todo}.")
        self.now.config(text=t); self.b["start"].config(state="normal" if not on or word != "run" else "disabled")
        for k in ("pause", "stop"): self.b[k].config(state="normal" if on else "disabled")
        for j in js:                              # finished ones first come first shown; what waits stands below
            i = j["id"]; v = said.get(i, {}).get("said"); state, tag = (SAID[v], v) if v else ("para ver", "new") if i in ready else ("pintando", "") if on and s.get("job") == i and s.get("doing") == "painting" else ("na fila", "")
            if not self.list.exists(i): self.list.insert("", "end", iid=i, text=self.label(j))
            if self.list.item(i, "values") != (state,): self.list.item(i, values=(state,), tags=(tag,))
        for i in self.list.get_children():
            if i not in by: self.list.delete(i)
        rank = {"para ver": 0, "pintando": 1, "na fila": 2}; order = sorted(js, key=lambda j: rank.get(self.list.item(j["id"], "values")[0], 3))
        if [j["id"] for j in order] != list(self.list.get_children()):
            for n, j in enumerate(order): self.list.move(j["id"], "", n)
        if not self.list.selection() and order: self.list.selection_set(order[0]["id"])
        elif self.shown is None and self.list.selection() and self.list.selection()[0] in ready: self.show()
    # --- a sheet
    def show(self):
        if not self.list.selection(): return
        i = self.list.selection()[0]; j = next((x for x in self.load("jobs.json", []) if x["id"] == i), None)
        if not j: return
        self.title.config(text=self.label(j)); there = (self.Q/"out"/f"{i}.json").exists(); self.shown = None; self.frames = []; self.full = None; self.view.config(image=""); self.move.config(image=""); self.words.delete("1.0", "end")
        for k in ("approved", "again", "refused", "large"): self.b[k].config(state="normal" if there else "disabled")
        if not there: self.facts.config(text="Ainda não foi pintada.", fg=DIM); return
        if i not in self.bad:
            try:
                f = self.Q/"cut"/i/"facts.json"
                if not f.exists() or f.stat().st_mtime < (self.Q/"out"/f"{i}.png").stat().st_mtime: cut.work(i)
            except Exception as e: self.bad[i] = str(e)
        if i in self.bad: self.facts.config(text="Não consegui recortar: " + self.bad[i], fg=RED); self.full = Image.open(self.Q/"out"/f"{i}.png")
        else:
            f = self.load(f"cut/{i}/facts.json", {}); worry = []; pt = {"iron or black": "ferro", "linen": "linho", "brown": "marrom"}
            if f["pose"] < .93: worry.append(f"alguma pose mudou ({f['pose']:.0%})")
            if f["missing"]: worry.append("pode faltar: " + ", ".join(pt[m] for m in f["missing"]))
            if f["stray"] > 30: worry.append("há coisas pintadas fora do corpo (já cortadas)")
            self.facts.config(text=f"Em cima, como foi pintada; embaixo, no homem do jogo. A primeira é a peça atual. {f['minutes']:.0f} min.\n" + ("Atenção: " + "; ".join(worry) + "." if worry else "A conferência não achou nada errado."), fg=RED if worry else GOOD)
            self.full = Image.open(self.Q/"cut"/i/"review.png").convert("RGB"); g = self.Q/"cut"/i/"moving.gif"
            if g.exists():
                im = Image.open(g)
                for n in range(im.n_frames): im.seek(n); self.frames.append((ImageTk.PhotoImage(im.convert("RGB")), im.info.get("duration", 150)))
        self.shown = i; said = self.load("verdicts.json", {}).get(i, {}).get("words"); self.words.insert("1.0", said or ""); self.fit()
    def fit(self):
        if getattr(self, "full", None) is None: return
        w, h = max(200, self.view.winfo_width()-4), max(150, self.view.winfo_height()-4); im = self.full.copy(); r = min(w/im.width, h/im.height); size = (max(1, int(im.width*r)), max(1, int(im.height*r)))
        if getattr(self, "drawn", None) == (self.shown, size) and self.view.cget("image"): return
        self.drawn = (self.shown, size); self.photo = ImageTk.PhotoImage(im.resize(size, Image.NEAREST if r >= 1 else Image.BOX)); self.view.config(image=self.photo)
    def step(self):
        wait = 200
        if self.frames: self.k = (self.k+1) % len(self.frames); p, wait = self.frames[self.k]; self.move.config(image=p)
        self.root.after(max(40, int(wait)), self.step)
    def judge(self, said):
        i = self.shown
        if not i: return
        v = self.load("verdicts.json", {}); was = v.get(i, {}).get("said"); v[i] = dict(said=said, words=self.words.get("1.0", "end").strip(), at=time.strftime("%Y-%m-%d %H:%M")); self.save("verdicts.json", v)
        to = self.Q/"approved"/i
        if said == "approved": shutil.copytree(self.Q/"cut"/i, to, dirs_exist_ok=True) if i not in self.bad else None
        elif to.exists(): shutil.rmtree(to)       # our own copy; the sheet and its cut stay
        if said == "again" and was != "again":
            js = self.load("jobs.json", []); j = next(x for x in js if x["id"] == i); stem = i.rsplit("_", 1)[0]; seed = max(x["seed"] for x in js if x["id"].rsplit("_", 1)[0] == stem)+1
            at = next((n for n, x in enumerate(js) if not (self.Q/"out"/f"{x['id']}.png").exists() and x["id"] != self.load("state.json", {}).get("job")), len(js)); js.insert(at, dict(j, id=f"{stem}_{seed}", seed=seed)); self.save("jobs.json", js)
        self.update(); nxt = next((x for x in self.list.get_children() if self.list.item(x, "values")[0] == "para ver"), None)
        if nxt: self.list.selection_set(nxt); self.list.see(nxt)
    def large(self):
        if self.shown: import os; os.startfile(self.Q/"out"/f"{self.shown}.png")

def selftest(picture=None):
    import tempfile
    real = jobs.QUEUE; js = [j for j in json.loads((real/"jobs.json").read_text(encoding="utf-8")) if j["seed"] == 1][:3]; q = Path(tempfile.mkdtemp()); (q/"out").mkdir(); shutil.copytree(real/"refs", q/"refs")
    for j in js[:2]: Image.open(real/"refs"/j["refs"][0]).save(q/"out"/f"{j['id']}.png"); (q/"out"/f"{j['id']}.json").write_text(json.dumps(dict(j, minutes=15)))
    jobs.QUEUE = cut.QUEUE = q; worker.CONTROL, worker.STATE, worker.LOCK = q/"control.txt", q/"state.json", q/"worker.lock"; (q/"jobs.json").write_text(json.dumps(js)); root = tk.Tk(); w = Window(root); checks = []
    def ok(what, yes): checks.append(yes); print("ok  " if yes else "FAIL", what)
    def go():
        root.update(); a, b = js[0]["id"], js[1]["id"]; ok("the first finished sheet is shown", w.shown == a); ok("three rows", len(w.list.get_children()) == 3)
        if picture: from PIL import ImageGrab; root.lift(); root.attributes("-topmost", True); root.update(); time.sleep(.4); x, y = root.winfo_rootx(), root.winfo_rooty(); ImageGrab.grab((x, y, x+root.winfo_width(), y+root.winfo_height())).save(picture)
        w.words.insert("1.0", "falta o cinto"); w.b["again"].invoke(); root.update(); now = w.load("jobs.json", [])
        ok("redo adds a new draw, next in line", len(now) == 4 and now[2]["seed"] == 2 and now[2]["item"] == js[0]["item"]); ok("the words are kept", w.load("verdicts.json", {})[a]["words"] == "falta o cinto"); ok("the next to look at is shown", w.shown == b)
        w.b["approved"].invoke(); root.update(); ok("an approved one is copied", (q/"approved"/b/"layer_1.png").exists()); w.list.selection_set(b); root.update(); w.b["refused"].invoke(); root.update(); ok("refused after all: the copy goes, the sheet stays", not (q/"approved"/b).exists() and (q/"out"/f"{b}.png").exists())
        w.tell("pause"); ok("pause is told", worker.wish() == "pause"); w.list.selection_set(js[2]["id"]); root.update(); ok("an unpainted one cannot be judged", w.b["approved"].cget("state") == "disabled"); root.destroy()
    root.after(700, go); root.mainloop(); shutil.rmtree(q); print("QWEN QUEUE WINDOW:", "PASSED" if all(checks) and len(checks) == 9 else "FAILED", f"({sum(checks)} of 9)")
if __name__ == "__main__":
    if "--selftest" in sys.argv: a = sys.argv[sys.argv.index("--selftest")+1:]; selftest(a[0] if a else None)
    else: r = tk.Tk(); Window(r); r.mainloop()
