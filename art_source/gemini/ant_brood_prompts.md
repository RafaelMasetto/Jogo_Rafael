# The gold ants' brood: Gemini prompts (the red worker, the soldier, the queen)

The gold ant (`ant_gold`) came from Gemini with no PixelLab sprite (2026-12-20, `gemini_figures_pilot_prompts.md`) and is in
the game since 2026-12-21, in 12-frame clips. These are the brood's three other looks, still drawn in code
(`PixelArt.CODE_BEASTS`): **the rust-red worker** (`ant_red`, the gold ant's second look), **the soldier** (`ant_soldier`)
and **the queen** (`ant_queen`). Their lines in the creatures' design sheet (`event_pictures_prompts.md`, *The creatures*)
are repeated in each prompt, as `icon_lessons.md` lesson 6 asks: a creature drifts to Gemini's average one otherwise.

**Each look is two sheets of 6 by 4 on white**, as the gold ant's: sheet A the idle (rows 1-2) and the move (rows 3-4),
sheet B the attack (rows 1-2) and the death (rows 3-4); the hit is cut from the death's first frames and back. Cut by
`tools/cut_beast_sheet.gd` with the two sheets joined by a comma, then `import_beasts.gd` (add the look) and
`import_beast_animations.gd`:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_beast_sheet.gd -- "art_source/gemini/beasts/ant_red_a.jpeg,art_source/gemini/beasts/ant_red_b.jpeg" ant_red ant_2_red 21

**Heights on the board** (the last number, the standing figure in pixels): the worker 21 (the gold one's), **the soldier
about 30** (a large dog: the grey wolf is 40 high), **the queen about 34** (long rather than tall: a third bigger than a
soldier, most of it gaster). Look at each beside the gold ant and the wolves before settling it.

**The red worker is a variation** (CLAUDE.md: Gemini paints new looks of a beast from a kept sheet): the gold ant's own two
sheets attached, the same ant, frame for frame, only its colours changed. The soldier and the queen are new creatures:
the gold ant's sheet is attached for the pixel art, the size of the pixels and the layout, and each is described in full.

<!-- paint-style: ant sheet -->

> Crisp pixel art for a 2D tactical game: big square pixels, a dark outline, a few flat shades with hard edges, the light
> from the upper left. The sheet: on a flat pure white background (#FFFFFF) and nothing else, exactly 6 columns and 4 rows
> of equal cells, one frame in each, the creature the same size in every cell, seen exactly from the side and facing
> right, its feet on the same ground line in every cell of a row; no shadow, no ground, no text, no numbers, no grid lines.
> The sheet holds two moves of twelve frames each, read like a book: frames 1 to 6 on the first row of the move, frames 7
> to 12 on the row below. The motion is smooth and even: each frame moves only a little further than the one before it,
> like the frames of a film, never a jump, and no frame repeats another. The creature is exactly the same in every frame:
> the same size, the same shape, the same colours, the same number of legs (six, all from the thorax, three on the near
> side drawn whole and the three on the far side showing past them, darker).

## 1. The rust-red worker (`ant_red`)

The gold ant's second look: the same worker from another hill, where the sand is iron-red. Its two sheets are **the gold
ant's own two, recoloured**: the same frames, the same poses, so the cut lines them up the same way.

**Sheet A: the idle and the scuttle.**

<!-- paint: art_source/gemini/beasts/ant_red_a.png | attach: art_source/gemini/beasts/ant_gold_a.jpeg | prefix: Create an image, 16:9. | note: the red ant: the gold ant's sheet A, recoloured -->

> [the ant sheet above]
>
> Redraw the attached sheet **exactly as it is, frame for frame**: the same ant in the same 24 poses, the same size, in the
> same cells, the same feelers in the same places, the same sprays of sand in the same frames. **Change only its colours**:
> this is the same giant gold-digging ant as big as a fox, from a hill dug in **iron-red desert sand**. Its lacquered shell
> is a **deep rust red, like old brick or dried blood**, going to **black at every joint**: the legs and the feelers
> **black**, the gaster, the thorax and the head rust red with a sharp **pale orange highlight** along the top of the gaster
> and the dome of the head where the light falls. The fringe of short hairs at the joints and round the waist is **dark
> ochre**. The dust caught in its seams and hairs is **red-gold**, a few tiny glints, fewer than the attached ant's, mostly
> on the jaws and the front feet, which dig; the sand its feet throw up is **rust-red**, not golden. The scissor jaws are
> **dark amber**, the tiny clustered eyes black. It must not turn into a fire ant cartoon, a red beetle or a lobster, and
> it must not become shiny all over or glow: the same living insect, rust red and black.

**Sheet B: the bite and the death.**

<!-- paint: art_source/gemini/beasts/ant_red_b.png | attach: art_source/gemini/beasts/ant_gold_b.jpeg; art_source/gemini/beasts/ant_red_a.png | prefix: Create an image, 16:9. | note: the red ant: the gold ant's sheet B, recoloured -->

> [the ant sheet above]
>
> Redraw the first attached sheet **exactly as it is, frame for frame**: the same ant in the same 24 poses (the biting
> lunge on rows 1 and 2, the death on its back on rows 3 and 4), the same size, in the same cells. **Change only its
> colours, to those of the ant in the second attached sheet**: the deep rust-red shell going to black at every joint, black
> legs and feelers, a pale orange highlight on the gaster and the head, dark ochre hairs, a few red-gold glints on the jaws
> and front feet, dark amber jaws. Lying dead on its back, its rust-red underside shows a little paler, its black legs
> curled above it. It must not turn into a red beetle, a lobster or anything shiny: the same living insect, rust red and
> black.

## 2. The gold-ant soldier (`ant_soldier`)

The design sheet: the worker's shape **as big as a large dog**, but with **a head as big as its gaster**, square and heavy
like a helmet, on a short thick neck; it stands higher, its front legs braced. Its shell **thicker and dull**, scratched and
chipped like old armour plate, a ridge across the top of the head, small **red eyes**; **near-black brown**, the gold dust
only along the jaws and the head's ridge. Its own thing: **mandibles as long as a forearm**, curved and **hooked at the
tips**, a row of teeth along the inside; **they lock and do not let go** (its action, Lock jaws: on a hit, it grips).
It must not look like the worker merely bigger, a stag beetle with antler jaws, a crab, a mantis or the spitting spider.
(No torn leather or broken spear in its jaws, unlike the design sheet: at the board's size it would flicker in and out
between the idle and the bite.)

**First try** (`beasts/ant_soldier_a.jpeg`, 2026-12-21): the colours, the red eyes and the toothed, hooked jaws are right,
but it is **the worker with a bigger head**: the head only a little larger than a worker's, the gaster still the worker's
big round one, the legs long and thin, the body level. **The second try** below (new names, `ant_soldier2_a` and `_b`)
attaches the first for its colours, eyes and jaws only and gives the proportions in plain measures: the head as long as a
third of the whole ant and as big as the gaster, the gaster small, the legs short and thick, the front raised.
<!-- paint-style: soldier -->

> The creature is **a gold-ant soldier**, the brood's guard: a giant ant **as big as a large dog**, built for one thing,
> to bite and hold. Seen from the side, facing right, it is **heavy at the front**: its **head is enormous, as big as its
> gaster**, a **square, flat-topped block** like an iron helmet, wider than its thorax, with **a hard ridge running across
> the top from side to side** and the cheeks bulging with jaw muscle; the head sits on **a short, thick neck** and is
> carried **level and forward**, never drooping. From the front of the head come **two great mandibles as long as the
> head itself**, curved like reaping hooks, **crossing at the tips** when closed, **hooked inward at their points**, with a
> **row of small teeth along each inner edge**; they are the first thing anyone sees. Behind the head, a **short, humped
> thorax**, then a **pinched waist of two small beads**, then a **compact, egg-shaped gaster**, smaller than the head,
> carried low. **Its proportions, measured from its jaws to its tail**: the head with its jaws is **a third of its whole
> length** and **as tall as the gaster**; the gaster is **a quarter of its length**, a small hard egg, much smaller than
> a worker's round gaster for its size; the body **slopes up from the tail to the head**, the head the highest point.
> **Six legs, short and thick, as thick as the feelers are long**, jointed and spiny, bent at sharp angles, **the front
> pair braced wide and forward** so the head stands high, the feet small and hooked. Two **short elbowed feelers** spring from the front of the
> head and are **held forward and low**, twitching, pointing at whatever it means to bite. Its shell is **thick and dull,
> not glossy**: a **near-black brown**, like old bog oak, **scratched, chipped and pitted** like battered armour plate,
> with **pale nicks and scrapes** on the head and the gaster where blades have skidded off it; only along **the ridge of
> the head and the inner edges of the jaws** is there **gold dust**, a few bright yellow glints, where it digs and bites.
> Its **small eyes are dull red**, one on each side of the head, two bright red pixels. A few coarse **dark hairs** bristle
> at the joints of the legs. It stands **taller than a worker**, its body tilted up toward the head, menacing, still.
>
> It must not look like: the gold-ant worker made bigger (its head is far bigger, square and heavy, its gaster small, its
> legs short and thick, its colour near-black); a stag beetle (no antler jaws branching, no wing cases); a crab (no claws,
> no sideways body); a mantis (no raised grasping forelegs, no long neck); a spider (six legs, no fangs, no round hairy
> body); a cartoon ant (no face, no big eyes, no standing upright); anything made of metal or gold.

**The design still** (the third try, 2026-12-21): one big picture of the soldier alone, standing, to settle its body before
any sheet. Only the boar is attached, for the pixel art: the second try attached the gold ant's sheet "for the pixel art
only", and Gemini copied the worker's body and poses frame for frame. The owner judges the still; the sheets then attach it.

<!-- paint: art_source/gemini/beasts/ant_soldier_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the soldier's design: one big still, no ant attached -->

> One single creature, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other
> frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels,
> the same dark outline, the same few flat shades with hard edges, the light from the upper left); **use the attached
> picture only for that**, not for the animal: there is no boar here. The creature fills two thirds of the picture's width,
> seen exactly from the side, facing right, standing on all six legs.
>
> [the soldier above]

**Sheet A: the idle and the march.** Attach the design still: the sheet is that soldier, animated.

<!-- paint: art_source/gemini/beasts/ant_soldier3_a.png | attach: art_source/gemini/beasts/ant_soldier_design.png; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the soldier's sheet A, from its design still -->

> [the ant sheet above]
>
> The creature is **exactly the one in the first attached picture**: the same body, the same proportions, the same huge
> head and jaws, the same colours, every frame. Draw it smaller, the same size in every cell, filling about **four fifths
> of its cell's width**. The second attached picture is another beast's sheet of this game: use it **only for the layout**
> (how big a beast stands in its cell, the cells' even spacing), not for the animal.
>> Rows 1 and 2: standing guard, alive, a loop (frame 12 leads straight back into frame 1). The six feet stay planted, the
> body still and braced; everything small moves: frames 1 to 3, the great jaws **open slowly a little**, the feelers
> lowering toward the ground ahead; frames 4 to 6, the jaws **snap shut once** with a hard click, crossing at the tips,
> the head jerking a fraction; frames 7 to 9, the head **lifts and swings a little up and back down**, as if weighing an
> enemy, the feelers rising and spreading; frames 10 to 12, the jaws grinding a little, the feelers coming back down to
> where they began, the gaster settling.
>
> Rows 3 and 4: a heavy, steady march forward, in place, a loop (frame 12 leads back into frame 1), the ant's gait: three
> legs on the ground at once, the front and back legs of one side with the middle leg of the other, while the other three
> swing forward, then the other way round (frames 1 to 6 one set, frames 7 to 12 the other). It is **slower and heavier
> than a worker's scuttle**: each leg lifts less high and comes down hard, the great head **bobs a little with each
> step** but stays level and forward, the jaws a little open, the feelers swept back along the head; no sand flies.

**Sheet B: the bite that holds, and the death.** Attach sheet A: the same soldier.

<!-- paint: art_source/gemini/beasts/ant_soldier3_b.png | attach: art_source/gemini/beasts/ant_soldier3_a.png; art_source/gemini/beasts/ant_soldier_design.png | prefix: Create an image, 16:9. | note: the gold-ant soldier, sheet B: lock jaws and death -->

> [the ant sheet above]
>
> [the soldier above]
>
> The soldier is exactly the one in the attached sheet, in the same pixel art, size and colours, its cells the same size
> and its feet on the same ground lines; only its moves are new.
>
> Rows 1 and 2: **the bite that locks on**, which starts and ends standing as in frame 1 of the attached sheet. Frame 1:
> standing, feelers forward at the enemy ahead. Frame 2: the body **sinks low** on its bent legs, the head lowering.
> Frame 3: the jaws **spread wide apart**, wider than the head. Frame 4: it **lunges**, the whole body driving forward and
> up behind the head, the back legs straightening. Frame 5: the jaws **slam shut** at full reach (this is the blow),
> crossing deep past each other. Frame 6: **locked**: the jaws stay clamped shut, the head **wrenches down and to the
> right**, the body braced back against the pull. Frame 7: the head **wrenches up**, still clamped, the front legs lifting
> off the ground with the effort. Frame 8: **wrenches down again**, harder, the gaster lifting behind for balance. Frame 9:
> holding, the whole body straining back, every leg braced. Frame 10: the jaws **open** at last, the head jerking back.
> Frame 11: the body drawing back on its legs, the jaws coming half shut. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck and dying**, slowly, a heavy thing falling. Frame 1: standing as in frame 1 of the attached
> sheet. Frame 2: the blow lands: the great head **snaps up and back**, the jaws gaping, the feelers jerking flat. Frame 3:
> the body recoils to the left, the near legs buckling. Frame 4: it staggers, **the heavy head dragging down** toward the
> ground. Frame 5: the head **hits the ground**, the jaws digging in, the gaster rising behind. Frame 6: it **topples onto
> its side**, the weight of the head pulling it over, the far legs in the air. Frame 7: lying on its side, the legs
> kicking. Frame 8: rolling onto its back, the head still on its side on the ground. Frame 9: on its back, the six legs
> flailing in the air, the jaws opening and closing. Frame 10: the legs slowing, beginning to curl in, the jaws gaping.
> Frame 11: the legs curled halfway, a last snap of the jaws. Frame 12: still, on its back, the legs curled tight above
> it, the great jaws **locked shut** for good.

## 3. The gold-ant queen (`ant_queen`)

The design sheet: **a third bigger than a soldier**, long rather than tall: an enormous **swollen gaster** as big as a
barrel, dragging close to the ground, a small head, short legs straining under the weight; **wings worn to stumps**, two
pairs of torn glassy wings folded on her back. Her shell **gilded** all over by a lifetime underground in gold-bearing sand,
the gaster **banded** in bright gold and dark brown like a great striped cask, its skin stretched thin and shining; heavy,
slow, soft at the waist. **Burnished gold**, dark bronze, the smoky glass of the wing stumps. It must not look like a wasp,
a bee, a termite queen like a white grub, a spider's egg sac, a dragon, or anything that flies.

**First try** (`beasts/ant_queen_a.jpeg`, 2026-12-21): **a bee, not an ant queen**. Its gaster is striped **cream and
gold** like a bumblebee and **held up off the ground** like a worker's, its legs long and easy, its head the worker's size,
its wing stumps four little whole grey wings standing up like a fly's (and gone in frame 1). The words "stretched thin and
shining, pale" gave the cream stripes. **The second try** below (new names, `ant_queen2_a` and `_b`, so the first stays to
compare): the bands **dark brown and gold only, nothing pale**; the gaster **resting on the ground**; the legs short and
bent; the head small; the wings **torn stumps lying flat**; and a *must not* that names the bee.

<!-- paint-style: queen -->

> The creature is **a gold-ant queen**, the mother of the brood, who leaves the hill only when it is threatened: a giant
> ant **a third bigger than a large dog, and long and low, not tall**. Seen from the side, facing right, **two thirds of
> her is gaster**: behind a pinched waist her **enormous swollen gaster**, as big as a barrel and twice as long as the rest
> of her, is **too heavy to carry**: its **whole underside rests on the ground**, flattened a little where it presses on
> it, so the ground line runs along her belly, and she drags it. It is **hooped like a great cask**: broad bands of
> **burnished deep gold** (the colour of old honey and brass, **never pale yellow, never cream, never white**) between
> narrower bands of **dark chocolate brown**, every band edged with a thin black line; a single sharp highlight along its
> top where the light falls; the shell taut and glossy. In front of the waist, **a short, thick, humped thorax** in **dark
> bronze**, and lying **flat along its back** the **stumps of two pairs of wings**, torn off short: four **ragged,
> triangular scraps** of smoky grey, no longer than the thorax, their torn edges jagged, lying flat and still, **never
> standing up, never whole, never like a fly's or a bee's wings**. In front, **a small head**, smaller than a worker's,
> held **low, almost to the ground**, dark gold, with **short curved jaws**, two black eyes, and **two long elbowed
> feelers** that sweep before her. **Six short, thick legs**, bronze going to black at the joints, **bent sharply at every
> joint** and splayed wide, **straining**, the body hanging low between them: they shift the front of her, they cannot lift
> the gaster. Gold dust clings in tiny bright yellow points in the seams of the bands and on the legs, and a few grains
> fall from her as she moves. Heavy, slow, swollen, regal and grotesque.
>
> It must not look like: **a bee or a bumblebee** (no cream or pale yellow stripes, no fuzzy body, no round body held off
> the ground, no upright wings); a wasp (no narrow waist on a body held up, no stinger); a termite queen like a white grub;
> a spider or an egg sac; a beetle; a statue or anything made of metal; the gold-ant worker or soldier merely bigger (her
> gaster drags on the ground, theirs is carried).

**The design still** (the third try, 2026-12-21): one big picture of the queen alone, as for the soldier; only the boar
attached. The second try's colours were right (deep gold and dark brown, no cream) but her body was again a worker's.

<!-- paint: art_source/gemini/beasts/ant_queen_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the queen's design: one big still, no ant attached -->

> One single creature, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other
> frames, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels, the same
> dark outline, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only
> for that**, not for the animal: there is no boar here. The creature fills four fifths of the picture's width, seen
> exactly from the side, facing right, her gaster lying on the bottom line of the picture's middle third as on the ground.
>
> [the queen above]

**Sheet A: the idle and the crawl.** Attach the design still: the sheet is that queen, animated.

<!-- paint: art_source/gemini/beasts/ant_queen3_a.png | attach: art_source/gemini/beasts/ant_queen_design.png; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the queen's sheet A, from her design still -->

> [the ant sheet above]
>
> The creature is **exactly the one in the first attached picture**: the same body, the same proportions, the same
> gaster lying on the ground, the same wing stumps, the same colours, every frame. Draw her smaller, the same size in
> every cell, filling **almost the whole width of her cell**. The second attached picture is another beast's sheet of this
> game: use it **only for the layout** (how big a beast stands in its cell, the cells' even spacing), not for the animal.
>> Rows 1 and 2: resting, alive, a loop (frame 12 leads straight back into frame 1). The feet stay where they are; she
> **breathes**: frames 1 to 3, the great gaster **swells**, its gold bands spreading apart and the shining skin between
> them stretching wider; frames 4 to 6, it **sinks back**, the bands closing up; frames 7 to 9, the **wing stumps lift and
> quiver** a little on her back and the feelers sweep up and out, tasting the air; frames 10 to 12, the stumps settle flat,
> the feelers come back down, the gaster swelling gently again. A few grains of gold dust drift down from her in frames 5
> and 11.
>
> Rows 3 and 4: **a slow, heavy crawl** forward, in place, a loop (frame 12 leads back into frame 1). Her six short legs
> **heave** in the ant's gait (three on the ground at once, then the other three; frames 1 to 6 one set, frames 7 to 12 the
> other), each step a strain; the great gaster **drags along the ground** behind, its belly sliding on it and
> **rocking side to side** like a full cask on a cart, a beat behind the legs; the small head stays low and forward, the
> feelers sweeping the ground ahead; **gold dust trails** from the gaster in a thin glittering line in frames 6 and 12.

**Sheet B: the crushing bite and the death.** Attach sheet A: the same queen.

<!-- paint: art_source/gemini/beasts/ant_queen3_b.png | attach: art_source/gemini/beasts/ant_queen3_a.png; art_source/gemini/beasts/ant_queen_design.png | prefix: Create an image, 16:9. | note: the gold-ant queen, sheet B: bite and death -->

> [the ant sheet above]
>
> [the queen above]
>
> The queen is exactly the one in the attached sheet, in the same pixel art, size and colours, her cells the same size and
> her feet on the same ground lines; only her moves are new.
>
> Rows 1 and 2: **a heavy, lunging bite**, which starts and ends as in frame 1 of the attached sheet. Frame 1: resting,
> feelers forward at the enemy ahead. Frame 2: the feelers sweep back, the front of her body **rears up a little** on the
> front legs, the gaster pressing down behind as a counterweight. Frame 3: rearing higher, the head and thorax lifted, the
> wing stumps rising on her back. Frame 4: the jaws open wide. Frame 5: she **heaves forward**, her whole weight swinging
> behind the head, the gaster rolling forward. Frame 6: the head **drives down and forward**, the jaws biting shut (this
> is the blow). Frame 7: the jaws clamped, the head **grinding** side to side. Frame 8: the head shaking once more, gold
> dust shaken loose. Frame 9: the jaws open, the head lifting away. Frame 10: she settles back, the front legs taking her
> weight again. Frame 11: the gaster rolling back into place, the wing stumps settling. Frame 12: resting as in frame 1.
>
> Rows 3 and 4: **struck and dying**, too heavy to fall over. Frame 1: resting as in frame 1 of the attached sheet. Frame
> 2: the blow lands: the head **jerks up**, the feelers flung back, the wing stumps **jerking up** on her back. Frame 3: she
> recoils, the legs scrabbling, the great gaster **lurching** to the left. Frame 4: the front legs **buckle**, the head
> sinking. Frame 5: the head and thorax **sink to the ground**, the jaws on the sand. Frame 6: the legs give way one after
> another, the body settling flat. Frame 7: **the gaster sags** fully to the ground, its gold bands slackening. Frame 8: a
> long shudder runs through her, the wing stumps quivering. Frame 9: the legs **curl in** under her, one by one. Frame 10:
> the feelers droop to the ground. Frame 11: the wing stumps fall flat, a last few grains of gold dust settling around her.
> Frame 12: still, **lying flat on her belly** (not on her back: she is too heavy to roll), the legs curled under her, the
> feelers limp on the ground, the great gold-banded gaster still.
