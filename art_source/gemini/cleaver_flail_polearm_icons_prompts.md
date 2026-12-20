# Cleavers, flails and polearms: the icons (step 33b-2, Gemini prompts)

**Painted and in the game** (2026-12-20): `action_icons/sheet_f.jpeg`, the owner's Gemini, every cell right at the first
try; cut with the command below (`.jpeg`) and wired in `GameData`.

Step 33b-2 made the cleaver, the flail and the polearm weapon types with their own skill branches
(`docs/cleaver_and_flail_skills.md`). Until now they borrow other pictures (`GameData.SKILL_BRANCHES` and `ACTIONS`,
each `"icon"`):

| Picture | What it is | Borrows today |
|---|---|---|
| `cleavers` | the Cleavers branch's emblem | the Axes' |
| `flails` | the Flails branch's emblem | the Maces and hammers' |
| `polearms` | the Polearms branch's emblem | the Spears' |
| `strike` | the polearm's plain blow | none (the button shows the weapon) |
| `open_the_wound` | the cleaver's own action | Hook shield's |
| `hack_away` | the cleaver's third action (and its tier 6 skill) | the Roundhouse's |
| `whirl` | the flail's third action, a stance (and its tier 6 skill) | Whirl of steel's |
| `pull_down` | the polearm's own action | the Sweep's |
| `cleave_the_helm` | the polearm's third action (and its tier 6 skill) | the Overhead cut's |

So **one sheet of nine, 3x3**: `art_source/gemini/action_icons/sheet_f.png`. The tier 6 skills share their action's
name, so one picture serves both. The other 21 skills of the three branches show their branch's emblem with the tier
marked (I to VIII), as every branch's skills do (`SkillIcons.skill_icon`); a picture for every skill could come later,
for every branch at once.

## How to paint it

1. The paint queue (`tools\paint_queue.ps1`) copies the text and the files and files the picture. By hand: a new Gemini
   chat (Helium, thinking on High), a **square (1:1)** picture.
2. Attach **`art_source/gemini/action_icons/sheet_b.jpeg`** and **`art_source/gemini/action_icons/sheet_e.jpeg`** (the
   action icons' style: whole little scenes, one accent colour each).
3. Paste the whole text in one go.
4. Save it as `art_source/gemini/action_icons/sheet_f.png` (a second try `sheet_f_2.png`; JPEG does too).

If Gemini writes words or numbers: *"The same sheet with no text, letters or numbers anywhere."* If the grid comes out
uneven: *"Redo it as an exact 3x3 grid of equal square cells, every icon centred in its own cell and not touching the
edges."* One icon wrong: ask for it again by its number (left to right, top row first).

## The style

<!-- paint-style: icon style -->
> A sheet of 9 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 3x3 grid of equal square cells
> separated by thin near-black lines. Each cell holds one emblem, centred, with a clear margin all round so nothing
> touches the cell's edge, on a plain, flat, very dark charcoal background. Painted style: bold, simple silhouettes that
> read at a very small size (48 pixels), a dark outline around each object, detailed but restrained shading, a clear
> light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark
> leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong, saturated accent colour of
> its own**, named in its cell, so the nine are told apart by colour as well as by shape, and no two share one. Plain,
> worn mercenary and peasant gear, not heroic, not ornate, no gold leaf, no engraving; grim, bleak, weathered, violent.
> No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no faces in close-up, never a
> whole person: only hands, arms, a boot, a piece of armour.

## Sheet F: the three branches and their five actions (3x3)

<!-- paint: art_source/gemini/action_icons/sheet_f.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 3x3 -->
> [the icon style above]
>
> Three weapons that are new to this game, each the poor man's answer to the knight: the **cleaver** (a broad, heavy,
> single-edged chopping blade, the butcher's and the farmhand's, that opens terrible wounds in flesh), the **flail** (an
> iron head on a chain at the end of a haft, born from the peasant's threshing flail, that swings around shields) and the
> **polearm** (a broad hooked cutting blade on a long pole, the billhook made a weapon, that cuts and hooks from the
> second rank). Row 1 is their three emblems, still and at rest. Rows 2 and 3 are their blows, each caught at its most
> telling instant. The nine icons, left to right, top to bottom:
>
> Row 1, the emblems (still, nothing moving, nobody holding them):
>
> 1. **Cleavers, the branch's emblem** (accent: sickly verdigris green). A heavy war cleaver standing upright, sunk a
>    hand's width deep into the top of a squat round elm butcher's block, leaning a little to the right. The blade is
>    broad and short, as wide as a man's hand, widening towards a squared-off, slightly upswept tip, with a thick dark
>    spine and one bright, much-sharpened edge worn into a shallow curve by the grindstone; a round hole is punched
>    through its upper corner for hanging. The grip is two slabs of yellowed cow horn held by three fat copper rivets,
>    and the copper has gone a strong **verdigris green**, as has a loose copper ring hanging from the hole: the accent.
>    The block's end grain is hacked into a lattice of a thousand old cuts, darkened in the middle by years of soaked-in
>    blood to near black; one gristly white knuckle-bone lies on it. It must **not** look like: the Axes branch's icon
>    (no haft, no beard, no axe at all: the blade *is* the weapon, held by a short grip); a kitchen knife or a modern
>    butcher's shop sign; the Chop action (nothing is being struck, there is no shield).
> 2. **Flails, the branch's emblem** (accent: threshing-straw gold). A military flail hanging at rest from an iron wall
>    hook by a leather loop at the butt of its haft: a short, thick ash haft, dark with hand grease, bound with a spiral
>    of worn leather, an iron cap and swivel ring at its head, then a short chain of four heavy black links falling
>    straight down, and at its end a round iron head the size of a fist, set with eight short blunt pyramid spikes, one
>    of them broken off. The head hangs still, just above a plank floor that has one fresh round dent in it. Round the
>    haft, just below the iron cap, is knotted a thick twist of **golden threshing straw**, the accent, its loose stalks
>    sticking out, and three gold stalks are caught between the chain's links, a reminder of the barn it came from. It
>    must **not** look like: the Maces branch's icon (no rigid mace head on a shaft); a prisoner's ball and chain or
>    shackle; nunchaku; a morning star on a coat of arms; the Bash or Daze actions (nothing swings, nothing is hit).
> 3. **Polearms, the branch's emblem** (accent: deep woad blue). The head of a billhook-glaive standing straight up, big,
>    filling the upper two thirds of the cell, its long pole running down and out of the bottom edge: a broad, heavy,
>    slightly curved cutting blade like a giant pruning hook, single-edged on its front, with a **sharp forward-curving
>    hook** at the top of the edge, a short back spike sticking out behind, and a narrow top spike; the blade is
>    blackened iron with a bright ground edge, pitted with rust spots, nicked twice. It is fixed to the dark ash pole by
>    a socket and two long iron langets nailed down the wood with square nails. Tied round the pole just below the
>    socket, a short ragged strip of **woad-blue** cloth, the accent, hanging still, frayed at the end. It must **not**
>    look like: the Spears branch's icon (no leaf-shaped thrusting point, the blade cuts); an ornate palace halberd with
>    gilding or a crescent axe; a scythe (the blade stands upright along the pole, not at a right angle to it); an axe.
>
> Row 2, the blows:
>
> 4. **Strike, the polearm's plain blow** (accent: a burst of hot spark orange). Seen from the side, a long diagonal:
>    the dark ash pole crosses the whole cell from the lower left corner to the upper right, two big leather-gauntleted
>    hands on it far apart at the lower left, and at its far end the billhook-glaive blade has just come down edge first
>    on the shoulder of a coat of riveted mail, high at the upper right, small with distance (only the mail-clad shoulder
>    and a bit of a padded collar show). Where the edge bites, a fan of **bright orange sparks** and a few burst rings fly
>    outward, the accent and the brightest thing in the cell. The length of the pole between the hands and the blow is
>    the point: the blow comes from far away. It must **not** look like: the Thrust or Spearwall icons (the point does
>    not stab, the edge cuts); the Parry (no blade meets a blade); the Downward strike's axe.
> 5. **Open the wound, the cleaver's careful blow at the gaps** (accent: one thin, bright scarlet stream). Seen close,
>    almost touching: a mail sleeve on a forearm crossing the cell, old and battered, its rings already burst open in one
>    ragged tear by earlier blows, the broken rings curling outward and the stained quilted padding showing through.
>    Into exactly that tear, carefully, not swung but placed, goes the **squared forward corner** of the broad cleaver,
>    coming in from the upper right, its horn grip and one bare scarred knuckle at the edge of the cell. From the cut a
>    single ribbon of **bright scarlet** wells out along the blade's edge and runs down over the grey rings in three
>    drops: the only warm colour on the grey metal. It must **not** look like: the Find the gap icon (no slim stiletto,
>    no point, no seam between steel plates: a broad blade's corner in torn mail); the Chop (no big swing, no shield);
>    the Hook shield icon.
> 6. **Hack away, two chops in one breath** (accent: faded royal purple). Seen from the front: a mercenary's thick
>    padded jack covered in **faded royal-purple wool**, the accent, fills the lower half of the cell, its shoulder and
>    upper chest only, a dented iron gorget at the top edge. In it, side by side, **two fresh deep diagonal gashes**, the
>    first already gaping open with the white tow stuffing bursting out, the second being made at this very instant by
>    the broad cleaver, buried in it at the bottom of its stroke. Above, a faint ghost of the same cleaver at the top of
>    its swing, and two short, steep, smoky motion smears linking the two: up, down, up, down. Two short hard strokes,
>    not one wide one. It must **not** look like: the Roundhouse, the Wide swing or Whirl of steel (no circle, no wide
>    arc, not seen from above); Make kindling (no wooden shield, no wood chips); a single Chop.
>
> Row 3, the blows:
>
> 7. **Whirl, the flail kept spinning** (accent: a long faded rose-pink ribbon). Seen from the side, at eye level: a
>    single gauntleted fist and forearm rise from the bottom of the cell holding the flail's short haft straight up, and
>    above it the spiked iron head swings round **in a flat circle over the fighter's head**, like a sling, drawn as a
>    wide, flattened ellipse of motion blur with the chain a taut grey streak; tied to the haft's iron cap, a long
>    **faded rose-pink ribbon**, the accent, streams round the same circle and shows its path. At the right edge of the
>    cell, an enemy's iron-shod boot has just stepped in and stops short, its toe lifted, a spray of grit kicked up: no
>    one comes near. It must **not** look like: the Whirl of steel or the Roundhouse icons (not seen from above, no
>    autumn leaves, no blades, no axe); a sling or a lasso; a magic circle or halo; the Bash.
> 8. **Pull down, the hook drags a man off his feet** (accent: deep sea teal). Seen low, at knee height: the forward
>    hook of the billhook-glaive, its long pole coming in from the left, has caught a man **behind the ankle**, together
>    with the heavy hem of his **deep teal woollen cloak**, the accent, and is yanking towards the left, towards the
>    viewer's side. His boot is jerked off the muddy ground, toe pointing up, the other knee buckling, the cloak dragged
>    taut in folds round the hook, a spray of dark mud and one dropped spear shaft falling. Only his legs, boots and cloak
>    are in the cell. It must **not** look like: the Drag down icon (no beast, no jaws, no mane); the Sweep (no low flat
>    swing of a shaft); the Hook shield (no shield hooked); By the collar (not grabbed by hand).
> 9. **Cleave the helm, the great blow from above** (accent: the cold, bright raw-steel white of a fresh cut). Seen from
>    in front and slightly above: a round open-faced iron helmet, dark, old and dented, with a riveted brim and a frayed
>    leather chin strap, fills the lower half of the cell, the head inside it not shown (only shadow under the brim). The
>    heavy billhook-glaive blade has just come straight down from above, its pole rising vertically out of the top of
>    the cell, and is **sunk into the helmet's crown**, splitting it in one clean line: the torn edges of the iron along
>    the cut shine a **bright raw-steel white**, the accent, against the dark helmet, and two tiny curls of metal spring
>    off. Weight, not speed: a falling thing. It must **not** look like: the Daze icon (no mace, no ringing lines, the
>    helmet is cut, not struck); the Overhead cut (no greatsword, no blade raised); the Veteran's notched helmet at rest.

## Cutting it

Once it is saved, Claude cuts it (whole scenes, like sheets B to E), one line:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=3x3 --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/action_icons/sheet_f.png res://assets/ui/skill_icons cleavers flails polearms strike open_the_wound hack_away whirl pull_down cleave_the_helm

then `--import`, and in `GameData`: the three branches lose their borrowed `"icon"`, and the actions' `"icon"` becomes
their own name (`open_the_wound`, `hack_away`, `whirl`, `pull_down`, `cleave_the_helm`; `strike` already is).
