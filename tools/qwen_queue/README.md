# The Qwen queue

Gear painted by an open model on the home PC, without anybody at the keyboard (the owner, 2026-12-25). It stands beside the Gemini paint queue
(`tools/paint_queue.ps1`) and touches nothing of it. **Only the home PC can paint**: the model (19.5 GB) and its program are in
`C:\Users\Mazetto\LocalImageAI`, outside the repository (another place: the environment variable `LOCAL_IMAGE_AI`).

- **The model**: Qwen-Image-Edit-2511 (Apache 2.0, so the game may be sold with its pictures) with its 4-step LoRA, run by stable-diffusion.cpp
  on the RX 580. MiniMax H3-Image is out (its licence bars the US and Europe), FLUX 3 Klein too (turned down by the owner).
- **The window**: the desktop shortcut "Qwen queue", or `pythonw tools\qwen_queue\window.pyw`. *Começar* starts the painter, which goes on when the window
  or Claude is closed; *Pausar depois desta* and *Parar agora* stop it. Each finished sheet is shown as painted and on the game's man, still and moving:
  *Aprovar*, *Refazer* (another draw, next in line) or *Recusar*, with a word on what is wrong. The painter stops by itself while the card is over 84 degrees.
- **The files**, all in `LocalImageAI\queue` and not in git: `jobs.json` (the queue), `out/` (the sheets), `cut/` (the layers cut from them), `verdicts.json`
  (the owner's word on each), `approved/`, `log.txt`. **Nothing goes into the game by itself.**
- `trial.py` puts painted strips into the game on this PC, and takes them out again; `jobs.py bodies` writes the queue; `worker.py` paints it; `cut.py ID` cuts one sheet and checks it; `window.pyw --selftest` presses the window's buttons on made-up files.
- **The prompts** are made from `art_source/qwen/pieces.md`, one description a piece. Correcting a fault means correcting that text, or the shared text in `jobs.py`.

## What the sheets have taught (keep adding)

- **What is not said is lost or invented**: the first mail came without its linen sleeves, collar and hem, and the first gambeson with a gold buckle. Name every part, its colour, size and place.
- **The pattern goes on the sheet itself**, as its first figure, at the size of the others. On a second picture, the model painted that picture again in the middle of the sheet.
- **Three poses a sheet, not seven** (8 minutes; the pattern makes four): of seven, one came undressed and two with an arm raised that hung. Never speak of a blow or a moment: the figures are stiff cut-outs, and each is told by its place on the sheet and its pose.
- "Red-brown" came out red: say what the brown is like (old saddles, wet earth) and "never red". A buckle needs its size in blocks.
- **Never name what is not wanted**: "it is no linen breeches" gave the mail brown stockings. Say what is there, and that the rest stays green.
- **The poses come from the game's own strips** (`assets/units/paperdoll/<body>/anim/<clip>/bare.png`, `attack_slash#1`), never from `art_source/.../cut`: the pilot's first night was painted
  over the paper-doll experiment's frames of 2026-12-14, which the game no longer plays, and could not go into it.
- **Two poses a sheet, the pattern above at the left and below at the right.** A pose is told by its arms, but **for boots by its feet** (told by the arms, the straddle stayed barefoot twice), and softly: "far out" spread the legs.
- Say that all four figures wear the piece in the finished sheet: small pieces (helmet, boots) were otherwise left off one.
- The same piece looks different on another body (her mail has no linen sleeves, his has brass edges): a paragraph of its own, `## id @body`, in `pieces.md`.
- A frame whose body is the standing one needs no painting: the game's still layer fits it. In the free cell the pattern stands a second time.
- The mannequin's dark green line stays round the piece, and `cut.py` blackens it. Asked for a black outline, the model drew one round the whole figure and spoilt the cut.
- Say firmly that the figures do not move, and on which side of the picture each arm is: with that cut short, the raised arm changed sides on all four pieces.
- **To know whether a prompt is better, paint the same draw (seed) again under it.**
- A piece that comes half painted on a sheet of three poses (the gambeson) goes on sheets of two, the pattern first and last.
- Several poses on one sheet keep one outfit; one pose a picture does not.
- The colours are brought to the piece's own palette by code (`cut.py`); the drawing is never touched by code.
