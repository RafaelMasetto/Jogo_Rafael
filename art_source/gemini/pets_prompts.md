# The company's animals: Gemini prompts (step 43a, the war dog and the bull mastiff)

**Painted, cut and in the game (2026-12-24).**

The two animals every kennel can sell since step 43a (`docs/pets.md`): **the war dog** (`war_dog`, everywhere) and **the bull mastiff** (`bull_mastiff`, the Heartlands). Three of the wolves' looks stood in for them at first, so
on the board a company's dog looked like an enemy's wolf: **that is what these pictures cure**. Their lines in the creatures' design sheet (`event_pictures_prompts.md`, *The creatures*) come first and are repeated here in full.

**All ten are painted and in (2026-12-24)**: the designs hold, the sheets move well, the icons read at 48 pixels. Cut with: `cut_beast_sheet.gd -- "war_dog_a.jpeg,war_dog_b.jpeg" war_dog dog_1_war 32 0.965` (0.965, or the white tip of its tail goes with the background) and `... bull_mastiff dog_2_mastiff 33`;
`cut_beast_actions.gd -- actions/war_dog_a.jpeg war_dog worry_the_heels white=0.965` and `... actions/bull_mastiff_a.jpeg bull_mastiff take_the_arm,to_his_knees`; then `python tools/clean_specks.py war_dog bull_mastiff:iron` (bits of the next picture, and the white twinkling through the chain). The icon *Dead weight* needs `--bg=1c1c1c`. **With the death painted again** the first command is `cut_beast_sheet.gd -- "war_dog_a.jpeg,war_dog_b.jpeg,war_dog_death.jpeg" war_dog dog_1_war 32 0.965 skip=7,8` (its seventh and eighth frames have the dog on its back, legs in the air, as if at play).

**Ten pictures**, in this order: for each dog a design still, sheet A (the idle and the run), sheet B (the bite and the death) and its own actions; then the nine icons; then the kennel's picture for the town's page.

| Picture | What it is | Cut by |
|---|---|---|
| `beasts/war_dog_design`, `beasts/bull_mastiff_design` | the design stills: judge these before painting the sheets | (not cut) |
| `beasts/war_dog_a`, `_b`; `beasts/bull_mastiff_a`, `_b` | two clips each, 6 by 4 on white | `tools/cut_beast_sheet.gd`, the two joined by a comma |
| `beasts/actions/war_dog_a` | Worry the heels (`worry_the_heels`), 6 by 2 | `tools/cut_beast_actions.gd` |
| `beasts/actions/bull_mastiff_a` | Take the arm (`take_the_arm`), To the knees (`to_his_knees`), 6 by 4 | the same |
| `pets_icons/sheet_a` | nine icons, 3 by 3 | `tools/cut_icon_sheet.gd` with `--grid=3x3 --size=48` |
| `places/place_kennel` | the strip at the top of the kennel's page | as the other places' |

**Heights on the board** (standing, in pixels; the grey wolf is 40): the war dog about **32**, the mastiff about **34** but half as wide again and twice as heavy. Look at both beside a man and a grey wolf before settling them.

**No dog attached to a dog.** Each design still attaches only the brown boar's sheet, for the pixels (CLAUDE.md, *A new creature's attachments*): a wolf's would give a wolf, and the war dog's would give a second war dog. Each dog's sheets attach its own
still. **Fetch**, **Unleash** and **Call to heel** only move the dog: they play its run and need no clip.

**When they are in** (Claude): the sheets are cut over the stills (folders `dog_1_war`, `dog_2_mastiff`), the looks come off `STILL_LOOKS` in `tests/factions_test.gd`, the three actions' `"motion"` their own names, the nine icons their own ids, and the three passives come off `TO_PAINT` in `tests/progression_test.gd`.

<!-- paint-style: dog sheet -->

> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline unbroken all round the animal, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background (#FFFFFF) and nothing
> else, exactly 6 columns and 4 rows of equal cells, one frame in each, evenly spaced from the top to the bottom with clear white above every ear and tail, the dog the same size in every cell, seen exactly from the side and facing right, its feet on
> the same ground line in every cell of a row; no shadow, no ground, no text, no numbers, no grid lines. The sheet holds two moves of twelve frames each, read like a book: frames 1 to 6 on the first row of the move, frames 7 to 12 on the row below. The
> motion is smooth and even: each frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. The dog **stays inside its own cell** even when it runs or leaps, as on a treadmill. It is
> exactly the same dog in every frame: the same size, the same build, the same coat and marks, the same collar, four legs and one tail, the two far legs a shade darker than the near ones. Only the dog: no person, no leash, no enemy, no other animal, no
> motion lines, no sound lines, no glow. Where it bites, it bites the empty air in front of it.

## 1. The war dog (`war_dog`)

<!-- paint-style: war dog -->

> The animal is **a mercenary company's war dog: a mongrel, clever, rangy and scruffy, nobody's breed and everybody's favourite**. It stands **as high as a man's knee and a hand more**, light on its feet. Seen from the side: a **deep narrow chest, a belly
> tucked up high, long straight legs**, big hairy feet; a long lean neck held **up**, never slung low like a wolf's; a **long, square-ended muzzle with a wiry beard and moustache** and bushy eyebrows that give it a worried, knowing look. **One ear stands up,
> the other folds over at the tip and flops** when it moves; half of the standing ear's edge is gone, chewed off long ago. Its coat is **rough, broken and wiry, sticking out in tufts** along the neck, the back and the elbows, like a worn-out broom. Its
> colour is **pale straw and dirty cream, with one big patch of fox-red like a saddle slipped to one side** over the back and the near flank, a fox-red cheek round the near eye, and mud-brown legs up to the elbow as if it had just crossed a ditch. The
> tail is **long and thin, curled up over the back like a sickle, with a ragged white tip like a paintbrush**, the first thing one sees moving. The nose is black, the eye **dark brown and bright**. What belongs to it alone: **a wide collar of black boiled
> leather with a row of dull iron studs, and tied to it a knotted rag of madder red**, its two short ends flying: the company's dog, so nobody shoots it by mistake. Lean and scarred, a little comic, and in earnest.
>
> It must not look like: a wolf (no grey, no thick ruff, no hanging bushy tail, no low head, no yellow eyes); a husky, a German shepherd or any tidy modern breed; the bull mastiff (this one is thin, shaggy, pale and long in the leg); a greyhound (it is
> rough-haired and rougher made); a fox; a poodle; a pretty pet with a smile; a cartoon dog; a monster.

**The design still.** One big picture of the dog, standing: look at it before painting any sheet.

<!-- paint: art_source/gemini/beasts/war_dog_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the war dog's design: one big still, no wolf attached -->

> One single animal, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels, the same dark
> outline, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the animal: there is no boar here. The dog fills two thirds of the picture's width, seen exactly from the side,
> facing right, standing on all four legs, the neck up, the good ear pricked at something ahead, the tail curled over its back, the mouth just open.
>
> [the war dog above]

**Sheet A: the idle and the run.**

<!-- paint: art_source/gemini/beasts/war_dog_a.png | attach: art_source/gemini/beasts/war_dog_design.png; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the war dog's sheet A, from its design still -->

> [the dog sheet above]
>
> The dog is **exactly the one in the first attached picture**: the same body, the same coat and patches, the same collar and red rag, the same colours, every frame. Draw it smaller, filling about three quarters of its cell's width. The second attached
> picture is another beast's sheet of this game: use it **only for how big a beast stands in its cell**, not for the animal and not for the number of cells.
>
> [the war dog above]
>
> Rows 1 and 2: **waiting for the word**, a loop (frame 12 leads straight back into frame 1). All four feet stay planted; it cannot keep the rest still. Frames 1 to 3: it breathes, the ribs opening a little, the tail's white tip swinging slowly from back
> to front; the good ear turns forward. Frames 4 to 6: the head lifts and tilts a fraction, the nose working, the loose ear flopping over the other way, the weight shifting onto the front feet. Frames 7 to 9: the mouth opens, two short pants, the
> red tongue showing between the beard's hairs, the chest quick. Frames 10 to 12: the mouth shuts, the head settles back to where it began, the tail's tip swings back, the rag's ends coming to rest.
>
> Rows 3 and 4: **a flat-out run, in place**, a loop (frame 12 leads back into frame 1), **two whole bounds**, one a row. The hind feet land together ahead of the front ones, the back rounded like a drawn bow (frames 1 and 7); the hind legs drive, the
> body opens (2 and 8); fully stretched in the air, long as an arrow, front legs reaching, hind legs trailing, the ears blown back (3 and 9); the front feet touch, one after the other (4 and 10); the body folds over them (5 and 11); gathered in the air,
> all four feet bunched under the belly (6 and 12). The head stays **level and up**, eyes ahead; the tail streams out behind and lashes for balance; the red rag flies straight back from the collar.

**Sheet B: the bite and the death.**

<!-- paint: art_source/gemini/beasts/war_dog_b.png | attach: art_source/gemini/beasts/war_dog_a.png; art_source/gemini/beasts/war_dog_design.png | prefix: Create an image, 16:9. | note: the war dog's sheet B: bite and death -->

> [the dog sheet above]
>
> The dog is **exactly the one in the attached pictures**, the same size in its cell as in the first of them: the same coat and patches, the same collar and red rag. Two new moves, not the ones attached.
>
> [the war dog above]
>
> Rows 1 and 2: **the bite**, a leaping snap at a man's thigh. Frame 1: standing as in the attached sheet's first frame. Frame 2: the ears go flat, the lips curl off the teeth. Frame 3: it sinks back on its haunches, the front feet spread. Frame 4: the hind
> legs drive, the front feet leave the ground. Frame 5: in the air, stretched up and forward, the jaws wide open. Frame 6: **the jaws clash shut** at the height of a man's thigh, the whole body behind them (the blow). Frame 7: hanging on that instant, the head
> wrenched to one side, the rag whipped round. Frame 8: it lets go and drops, the front feet reaching for the ground. Frame 9: landing low, elbows bent. Frame 10: a quick hop backwards, eyes up, still showing teeth. Frame 11: rising, the ears coming up.
> Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying**. Frame 1: standing. Frame 2: a blow from the right **knocks the head and shoulders back**, the eyes screwed shut, the mouth open in a yelp. Frame 3: the front legs splay, the back arches. Frame 4: it catches itself,
> trembling, the head low. (These four are used alone for a wound that does not kill: in frame 4 it could still stand up.) Frame 5: a front leg folds. Frame 6: it goes down on its elbows, the tail uncurling for the first time. Frame 7: the hindquarters
> sink. Frame 8: it rolls slowly onto its side, away from us, the legs sliding out toward us. Frame 9: on its side, the head lifted a little, looking back to the left, where its handler is. Frame 10: the head sinks. Frame 11: the head on the ground, the
> side falling. Frame 12: **still**, flat on its side on the ground line, the eye closed, the loose ear over it, the red rag spread on the ground beside the collar. A plain, quiet death: no pool of blood, no wound drawn, no tongue lolling like a joke.

**The death again** (2026-12-24). In sheet B the last frames came as a dog **running, its legs off the ground**, and the last frame is the body that stays on the field. Only that move is painted again, on a sheet of its own; the cut takes the bite from sheet B and the death from here.

<!-- paint: art_source/gemini/beasts/war_dog_death.png | attach: art_source/gemini/beasts/war_dog_b.jpeg; art_source/gemini/beasts/war_dog_design.jpeg | prefix: Create an image, 16:9. | note: the war dog's death alone, two rows: it must end lying on its side -->

> [the dog sheet above]
>
> **This sheet has only 2 rows of 6 cells**, not four: one move of twelve frames. The dog is **exactly the one in the attached pictures**, the same size in its cell as in the first of them.
>
> [the war dog above]
>
> **Struck, and dying. It never runs, jumps or stretches out in this sheet: from frame 5 on it only goes down, and what touches the ground stays on the ground.** Frame 1: standing. Frame 2: a blow from the right knocks the head and shoulders back, the eyes shut, the mouth open, all four feet
> planted. Frame 3: the front legs splayed, the back arched. Frame 4: it catches itself, trembling, the head low, still on four feet. Frame 5: the front legs fold and **the chest is on the ground**, the rump still up. Frame 6: the rump comes down: it lies on its belly like a dog by a fire, the head up.
> Frame 7: it tips over **onto its side, its back to us no longer seen, its belly and the insides of its four legs turned toward us**. Frame 8: lying **flat on its side on the ground line, the whole length of its body touching the ground**, the four legs lying loosely out toward us one over the other, bent, the
> head still lifted a hand's breadth, looking back to the left. Frame 9: the same, the head sinking. Frame 10: the cheek on the ground. Frame 11: the same, the side fallen in, the tail straight and slack on the ground behind it. Frame 12: **quite still, flat on its side**, the eye closed, the loose ear over
> it, the red rag spread beside the collar.
>
> In frames 8 to 12 the dog is **no higher than a third of its standing height**, a long low shape lying on the ground. It must not look like a dog running, leaping, swimming, creeping or stretching; no leg points down as if it carried weight, no paw is under the body. No blood, no wound drawn.

**Its own action: Worry the heels.**

<!-- paint: art_source/gemini/beasts/actions/war_dog_a.png | attach: art_source/gemini/beasts/war_dog_a.png; art_source/gemini/beasts/war_dog_design.png | prefix: Create an image, 16:9. | note: the war dog's action: worry the heels, two rows only -->

> [the dog sheet above]
>
> **This sheet has only 2 rows of 6 cells**, not four: one move of twelve frames. The dog is **exactly the one in the attached pictures**, the same size in its cell.
>
> [the war dog above]
>
> **Worry the heels**: not a bite to wound but a cattle dog's trick, in and out round a man's feet until he cannot take a step in peace. Everything happens **at the height of a man's ankle, close to the ground**. Frame 1: standing as in the attached sheet's
> first frame. Frame 2: it drops flat, elbows on the ground, the rump and the curled tail high, like a dog asking to play, but the eyes hard. Frame 3: it creeps forward on its elbows, the beard brushing the ground. Frame 4: a feint: the head darts to the left
> and stops short. Frame 5: the head swings low to the right, the jaws opening sideways. Frame 6: **a quick sideways nip at a heel**, the teeth closing just above the ground, the head turned flat on its side (the blow). Frame 7: it tugs once, backwards,
> the front feet braced, the neck stretched, the rag flying. Frame 8: it lets go and springs aside, all four feet off the ground at once. Frame 9: landing crouched, already looking for the other heel. Frame 10: a second, smaller snap that closes on air.
> Frame 11: backing off, the head low, the tail's tip lashing. Frame 12: standing as in frame 1.
>
> It must not look like the plain leaping bite of its other sheet, nor like a wolf slashing at a man's hamstring: lower, quicker, almost playful.

## 2. The bull mastiff (`bull_mastiff`)

<!-- paint-style: bull mastiff -->

> The animal is **a bull mastiff of the Heartlands, bred by butchers to take a bull by the nose and hold it until it is dead**: a **block of a dog, as wide as it is high**, heavier than a grown man. Seen from the side: a **huge square head, a third of its whole
> length**, the skull flat, the brow and cheeks **falling in deep loose folds**, a **short blunt black muzzle** as broad at the end as at the root, the lower jaw **jutting out** so that two short lower teeth always show, the lips hanging in heavy flaps with
> a thread of spit; **ears cropped to two small stubs**. Hardly any neck: the head goes straight into a **hump of shoulder**. A **chest like a barrel**, hung low between **short, thick, bowed front legs**, broad feet turned out; the back level, the
> hindquarters smaller than the front. Its coat is **short and smooth, close as a horse's**, so every muscle and fold shows: the colour of **wet clay and old honey, a warm dull fawn, dark tiger stripes of brown** down the ribs and thighs, and a **coal-black
> mask** over the whole face up to the eyes. The tail is **short, thick at the root, straight, and carried low**, never curled. The eyes are small, **dark, red-lidded and patient**. What belongs to it alone: **a white, puckered scar as long as a hand
> on its near shoulder**, in the shape of the bull's horn that made it, and **an iron collar three fingers wide with six blunt spikes**, a broken end of chain of three links hanging from it. It does not look angry. It looks as if it had all day.
>
> It must not look like: a wolf or any pointed-nosed dog; the war dog (this one is smooth, dark-faced, low and enormous in front); a modern bulldog (not a dwarf: it stands as high as a man's thigh); a pug; a bear; a boar (no snout disc, no bristles, no tusks);
> a hellhound with red eyes and foam; a cartoon guard dog.

**The design still.**

<!-- paint: art_source/gemini/beasts/bull_mastiff_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the mastiff's design: one big still, no dog attached -->

> One single animal, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels, the same dark
> outline, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the animal: there is no boar here. The dog fills two thirds of the picture's width, seen exactly from the side,
> facing right, planted on all four legs like a table, the great head level and a little forward, the mouth closed but for the two lower teeth, the three links of chain hanging straight down.
>
> [the bull mastiff above]

**Sheet A: the idle and the run.**

<!-- paint: art_source/gemini/beasts/bull_mastiff_a.png | attach: art_source/gemini/beasts/bull_mastiff_design.png; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the mastiff's sheet A, from its design still -->

> [the dog sheet above]
>
> The dog is **exactly the one in the first attached picture**: the same body, the same huge head, the same stripes, mask, scar, collar and chain, every frame. Draw it smaller, filling about three quarters of its cell's width. The second attached picture
> is another beast's sheet of this game: use it **only for how big a beast stands in its cell**, not for the animal and not for the number of cells.
>
> [the bull mastiff above]
>
> Rows 1 and 2: **standing its ground**, a loop (frame 12 leads straight back into frame 1). It is almost a statue; the slowness is the threat. All four feet stay planted. Frames 1 to 4: one long breath in, the barrel chest swelling, the scar on the
> shoulder stretching, the chain's links lifting a pixel. Frames 5 to 6: a slow blink, the folds of the brow sinking. Frames 7 to 9: the breath goes out, the flaps of the lips puff once, the thread of spit lengthens. Frames 10 to 12: the head turns
> a very little, as if following somebody, and comes back; one cropped ear twitches.
>
> Rows 3 and 4: **a charge at a heavy gallop, in place**, a loop (frame 12 leads back into frame 1), **one single great bound over the twelve frames**. Frames 1 to 3: the hind legs, close together, dig in and shove, the rump low, the shoulders rising. Frames 4 to
> 6: a short, low flight, the body hardly leaving the ground, the thick front legs reaching out side by side, the lips and the skin of the face blown back so that all the teeth show. Frames 7 to 9: the front feet come down like two hammers and the whole
> front of the dog sinks onto them, the folds of the neck rolling forward over the collar, the chain flung up. Frames 10 to 12: the hindquarters swing in under it for the next shove. The head stays low and dead level the whole time, like a ram's. It
> must feel **twice as heavy as a wolf's run**, and nothing about it is light or springy.

**Sheet B: the bite and the death.**

<!-- paint: art_source/gemini/beasts/bull_mastiff_b.png | attach: art_source/gemini/beasts/bull_mastiff_a.png; art_source/gemini/beasts/bull_mastiff_design.png | prefix: Create an image, 16:9. | note: the mastiff's sheet B: bite and death -->

> [the dog sheet above]
>
> The dog is **exactly the one in the attached pictures**, the same size in its cell as in the first of them: the same head, stripes, mask, scar, collar and chain. Two new moves, not the ones attached.
>
> [the bull mastiff above]
>
> Rows 1 and 2: **the bite**, a short crushing lunge at a man's hip, more a blow with the head than a snap. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head draws back into the shoulders, the folds of the neck piling up. Frame 3: the
> hindquarters sink, the claws spread. Frame 4: it throws its chest forward, the front feet just off the ground. Frame 5: the jaws open, **as wide as a bucket**, the red inside showing against the black mask. Frame 6: **they shut**, the whole head jolting
> (the blow). Frame 7: a grinding half-turn of the head, the cheeks bulging. Frame 8: the front feet land. Frame 9: it lets go, a string of spit breaking. Frame 10: it leans back over its hind legs. Frame 11: the lips fall shut, the chain swings. Frame 12:
> standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying**. Frame 1: standing. Frame 2: a blow from the right lands: **the head snaps back only a little**, the skin of the face shaking like water, the eyes shut. Frame 3: one step back with a front foot. Frame 4: it lowers its head
> and stands, swaying. (These four are used alone for a wound that does not kill: in frame 4 it still stands.) Frame 5: the hind legs give way and it **sits down**, heavily, the front legs still straight. Frame 6: sitting, the head sinking between the
> shoulders. Frame 7: the front feet slide forward. Frame 8: the chest comes down on the ground. Frame 9: lying upright on its belly like a dog by a door, the head still up. Frame 10: the chin comes down on the front paws. Frame 11: the whole body leans
> and settles to one side. Frame 12: **still**, half on its side, the big head on its paws, the eyes closed, the chain lying in a curl. It dies like something very tired. No pool of blood, no wound drawn, no legs in the air.

**Its own actions: Take the arm, and To the knees.**

<!-- paint: art_source/gemini/beasts/actions/bull_mastiff_a.png | attach: art_source/gemini/beasts/bull_mastiff_a.png; art_source/gemini/beasts/bull_mastiff_design.png | prefix: Create an image, 16:9. | note: the mastiff's actions: take the arm, to the knees -->

> [the dog sheet above]
>
> The dog is **exactly the one in the attached pictures**, the same size in its cell as in the first of them. Two new moves, not the ones attached. **No man and no arm are drawn**: the jaws close on empty air, where an arm would be.
>
> [the bull mastiff above]
>
> Rows 1 and 2: **take the arm**: it goes **up**, at the arm that holds the weapon, and hangs its whole weight on it. Frame 1: standing as in the attached sheet's first frame. Frame 2: the small eyes lift, the head tips up. Frame 3: it sinks onto its thick hind
> legs. Frame 4: it rears, the front feet leaving the ground, the pale chest showing. Frame 5: upright on its hind legs, **as tall as a man's chest**, the front paws reaching, the jaws open to the sky. Frame 6: **the jaws close**, high up, the head level,
> the teeth clenched (the blow). Frame 7: it lets its weight drop, the hind legs bending, the head held up by what it holds, the neck stretched long, all the loose skin sliding down. Frame 8: hanging so, one jerk downward. Frame 9: a second, the chain
> flung out. Frame 10: the front feet come down, the jaws still shut. Frame 11: the head low, still clenched, looking up from under its brow. Frame 12: standing as in frame 1, the jaws shut tight.
>
> Rows 3 and 4: **to the knees**: it has him, and now it pulls him down, as it would a bull by the nose. The jaws are **shut from the first frame to the last but one**. Frame 1: standing as in the attached sheet's first frame, the jaws clenched. Frame 2: the front
> legs brace wide apart. Frame 3: the rump goes down and back, like a man on a rope. Frame 4: the first heave **backwards**, the back rounded, the claws scraping. Frame 5: the head begins to twist, the near ear going down toward the ground. Frame 6: **the
> wrench**: the head turned right over, throat outward, dragged down to the ground, the shoulder hump over it (the blow). Frame 7: held there, trembling with the effort. Frame 8: a last tug backwards, a whole paw's length. Frame 9: the head rolls back upright, still
> low. Frame 10: the front legs come together. Frame 11: the jaws open at last, the thread of spit falling. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: the first goes **up**, on its hind legs; the second goes **back and down**, its chest on the ground.

## 3. The nine icons (`pets_icons/sheet_a`)

Until they are in, the actions borrow others' icons and the three passives show the Beast branch's emblem. `icon_lessons.md` is in the style below: nine cells, whole bodies or bodies cut by the cell's edge, no drawn rings.

| Cell | Name | File |
|---|---|---|
| 1-3 | Loose the animal, Call to heel, Worry the heels | `unleash`, `call_to_heel`, `worry_the_heels` |
| 4-6 | Fetch, Take the arm, To the knees | `fetch`, `take_the_arm`, `to_his_knees` |
| 7-9 | Underfoot, Dead weight, Faithful | `underfoot`, `dead_weight`, `faithful` |

<!-- paint-style: pets icon style -->

> A sheet of 9 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 3x3 grid of equal square cells separated by thin near-black lines. Each cell is one small scene, centred, with a clear margin all round so nothing touches the cell's
> edge but what comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two attached sheets (never pixel art): bold, simple silhouettes that read at a very small size (48 pixels), a dark outline around each thing,
> detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong,
> saturated accent colour of its own**, named in its cell, and no two cells share one. Grim, weathered, true to life. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow. **People:** a hand, an arm or a leg comes in from the
> cell's edge, where its body is; a head is seen from behind, behind a closed visor, or dim under a nasal bar with something of the face showing, never a flat black hole. **Ground:** a small patch of ground in the middle of the dark background, never reaching
> the cell's edges; dust is a few small puffs at the feet. Sound and danger are shown by what they do, never by drawn rings, waves or symbols.

<!-- paint: art_source/gemini/pets_icons/sheet_a.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/beasts/war_dog_design.png; art_source/gemini/beasts/bull_mastiff_design.png | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 3x3 | note: the dogs' icons; the last two attachments only show what the dogs look like -->

> [the pets icon style above]
>
> The first two attached sheets are the **style**. The last two are pixel-art figures of two dogs, attached **only to show what each dog looks like**: paint them in the style of the first two, larger and in full detail, never as pixels. The two are not alike,
> and neither is a wolf:
> - the **war dog**: a rangy, long-legged mongrel with a rough, wiry, pale straw coat, a fox-red patch over the back and one cheek, a bearded square muzzle, one ear up and one flopping, a thin tail curled over its back with a white tip; a black studded
>   leather collar with a knotted red rag;
> - the **mastiff**: a huge, low, smooth-coated dog the colour of clay and honey with dark tiger stripes, a great square wrinkled head in a coal-black mask, an underslung jaw with two lower teeth showing, cropped ears; an iron collar with six blunt spikes.
>
> The 9 icons, left to right, top to bottom:
>
> 1. **Loose the animal** (the handler lets it go; accent: madder red). At the left edge a gloved fist comes in, open, the fingers just spread, a **madder-red** leash whipping back out of it with its loose clip still swinging; at the right the war dog is away
>    already, seen from the side at full stretch, all four feet off the ground, two small puffs of dust where it stood. The leash is the brightest thing. It must not look like a man whipping a dog, or throwing a rope to catch one.
> 2. **Call to heel** (back at the handler's side; accent: brass yellow). A pair of worn boots and the skirt of a brown cloak come down from the top edge, standing still; pressed against the near leg sits the mastiff, seen from the front, looking **up**, and a
>    broad hand comes down with the cloak and rests flat on its great head; from two of its fingers hangs a small **brass-yellow** whistle on a cord. The only quiet picture of the nine. It must not look like a begging pet or a statue of a dog.
> 3. **Worry the heels** (the next step costs more; accent: straw yellow). Close to the ground: two iron-shod boots, cut off by the top edge above the calf, one lifted in mid-step and stumbling over the other; between them the war dog, flat on its elbows, its
>    rump high, nips sideways at the back of the lifted heel; its rough **straw-yellow** coat is lit full. No blood. It must not look like a wolf tearing a leg.
> 4. **Fetch** (brings back the fallen's weapon; accent: steel blue). The war dog trots straight at us, seen from the front and a little to one side, head high and very proud, a **long sword held crosswise in its jaws by the leather grip**, the blade
>    sticking far out to one side and shining **steel blue**, true to size, longer than the dog is wide; behind it on the dark ground a dropped round shield. It must not look like a dog with a stick or a bone, nor carry the blade by its edge.
> 5. **Take the arm** (holds whoever it bites; accent: blood red). An arm in a mail sleeve comes in from the right edge, still gripping an axe; the mastiff hangs from the forearm by its jaws, upright on its hind legs, seen from the side, its whole weight
>    pulling the arm down, its black-masked face calm; a little **blood red** runs down the mail. The axe points uselessly at the ground. It must not look like a wolf leaping at a throat.
> 6. **To the knees** (drags down whom it holds; accent: rust orange). A man in an iron helmet with a nasal bar, his dim face and clenched teeth showing under it, is on both knees on a patch of bare earth, seen from the front, bent forward, one hand flat on
>    the ground, his **rust-orange** cloak sliding over his shoulder; at the left the mastiff, braced backwards, has him by the sleeve and hauls. Man and dog are both whole. It must not look like a man petting or kissing a dog, or praying.
> 7. **Underfoot** (enemies next to it strike others less surely; accent: moss green). Seen from above and behind: a swordsman in a dented helmet and a **moss-green** hood, whole, his sword arm swung wide and his balance going, one foot in the air, because the war
>    dog is running between his legs, its head already out on one side and its curled tail on the other. Nearly funny. It must not look like a man riding a dog.
> 8. **Dead weight** (nothing but a wound makes it let go; accent: iron-hot orange). Close to: only the mastiff's head from the side, cut off by the left edge at the spiked collar, its jaws clamped on a **thick knotted rope** pulled taut from the right edge and
>    fraying; the folds of its face are pushed up, its small eye half shut and unmoved; the iron spikes catch an **ember-orange** light. It must not look like a snarling monster, nor like a toy tug-of-war.
> 9. **Faithful** (after whoever felled its handler; accent: cold violet). The war dog stands guard over a fallen man, seen from the side: he lies on his back along the ground, whole, helmeted, a **cold violet** cloak spread under him, one open hand toward us; the
>    dog stands with its front paws on either side of his chest, head low, teeth bare, every hair of its back on end, staring at something beyond the right edge. It must not look like a dog eating a body.

## 4. The kennel (`places/place_kennel`)

The strip at the top of the kennel's page, as the inn's, the smith's and the surgeon's in `settlement_places_prompts.md`: the page shows the town's own picture until it is in.

<!-- paint-style: kennel picture style -->

> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the attached picture of a tavern. Painted style: detailed but restrained, clear shapes, visible brushwork, a clear light side and
> shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood. Grim, bleak, weathered, crooked, sagging, lived in; nothing lush, bright, cheerful or heroic. A plain, worn
> medieval world, no magic. **Everything that matters lies in the middle band of the picture**, between a third and two thirds of its height: the game shows only a wide strip there, so the top is only sky, thatch or rafters and the bottom only mud. Everybody's
> head is whole and inside that band. Things have their true size against the hands and faces beside them. No text, no letters, no signs with writing, no borders, no frames.

<!-- paint: art_source/gemini/places/place_kennel.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create an image, 16:9. | note: the kennel's picture for its page -->

> [the kennel picture style above]
>
> **A war-dog breeder's yard against the inside of a town wall, early on a raw, foggy morning.** Along the back runs a line of low pens built of whatever came to hand: cart wheels, a church door sawn in two, wattle, barrel staves, all grey with weather; above
> them only fog and the foot of the wet stone wall. Breath and steam hang over the pens. In the middle of the picture, seen whole to the knees, stands the breeder: a tall, raw-boned woman past sixty with a long grey plait wound twice round her neck like a
> scarf, a man's sheepskin coat with the sleeves cut off, and forearms padded in **thick rolls of sacking, chewed to rags**; two fingers of her left hand are missing. She does not look at us. With her good hand she holds up the lip of an enormous
> clay-coloured mastiff with a black face, to show its teeth to a buyer, and it lets her, bored, its eyes on something else. The buyer, to the right, a stocky mercenary with a broken nose and a dented kettle helmet pushed back on his head, has bent down to
> look, and is just thinking better of it: his weight is already on his back foot. To the left a barefoot boy of nine staggers toward the pens with a bucket of tripe as big as himself, and five or six rough-haired pale dogs of no breed at all stand on their hind
> legs along the wattle to meet him, tongues out, one with its head stuck through a cart wheel; behind him a very small brindled puppy has hold of the hem of his shirt and is being pulled along through the mud on its belly. From a post at the far right hang
> collars, muzzles and chains in a row, each true to size, and on top of the post sits a one-eyed cat, entirely at ease. The light is cold, flat and pearl-grey; the only warm things are the pink of the tongues, the red of the bucket and the honey of the
> mastiff's coat.
>
> It must **not** look like: a dog fight or a pit with a crowd, a noble's hunting kennel with sleek hounds, a slaughterhouse, a pet shop, a cruel jailer with a whip; no wolves, no snarling at us, nobody bleeding.

# The breeds (step 43b): the elkhound, the wolfhound, the steppe sheepdog, the war hog and the caracal

One breed a region, sold beside the war dog. Until they are painted **the first two dogs, recoloured by code, stand in for them**: good enough to be told from the enemy, no more. **The five designs come first, and the icons.** Each animal's sheets A and B and its actions'
sheet are written once its design holds, so that they describe the animal as it came out, with whatever the designs teach (**all five: `breeds_sheets_prompts.md`**). No design attaches a dog (CLAUDE.md: Gemini copies the body of any kindred animal it is given): the brown boar is there for the pixels only, and for the
war hog, a kinsman of the boar, a wolf is.

**Heights on the board**, in pixels (the grey wolf is 40, the war dog 32, the mastiff 33): elkhound 30, wolfhound 44, steppe sheepdog 38, war hog 40 (the second design; the first was to be 36), caracal 27. To cut: `tools/still_from_design.py`, over the stand-ins in `art_source/pixellab/beasts/`.

<!-- paint-style: breed design -->

> One single animal, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels, the same thick near-black outline unbroken
> all round, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the animal: the animal in it must not appear, nor lend this one its shape, its coat or its pose. The animal fills two thirds of the picture's
> width, seen exactly from the side, facing right, standing on all four feet on one line, the two far legs a shade darker than the near ones. Its outline alone, filled with black, must be enough to know it by.

## 4. The elkhound (`elkhound`)

<!-- paint: art_source/gemini/beasts/elkhound_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the elkhound's design: one big still -->

> [the breed design above]
>
> The animal is **an elkhound of the North, a hunter's grey spitz that will stand a bull elk off for an hour and shout about it the whole time**. It is **square**: exactly as long as it is high, its back at a man's knee, short and straight and level; the neck thick and carried
> bolt upright; the chest deep and round as a keg, the legs straight and sturdy, the feet small and tight. Its fur is so **dense that it stands off the body like a brush**, longest in a great **ruff round the neck and shoulders that frames the face like a muff** and in breeches
> behind the thighs, short and smooth on the face and the fronts of the legs. The head is a **broad wedge**, the muzzle short and strong, **closed**, a little lifted, as if it had just stopped barking to hear what came back; the ears are **small, thick, sharply pricked triangles**
> turned forward; the eye is dark brown, round and full of its own opinion. The colour is **iron grey, every hair tipped with black** so that the saddle and the ruff look dusted with soot, paling to **silver** on the cheeks, the chest, the legs, the belly and the breeches, with a
> black muzzle and black ears and a dark line from the corner of the eye to the ear. What one sees first, and from the far side of a field: **the tail, thick as an arm, wound twice round on itself into a tight ring lying flat on the middle of its back**, silver on the inside. What
> belongs to it alone: **a collar plaited of birch bark, with a small bronze bell that has no clapper**, green with age. Snow is caught in the fur of its feet, a few hard white pixels.
>
> It must not look like: a wolf (no long legs, no hanging tail, no low head, no yellow eyes); a husky or a malamute (no blue eyes, no white mask); a German shepherd; the company's war dog, a lanky pale bearded mongrel; a fox; a fluffy toy or a smiling pet.

## 5. The wolfhound (`wolfhound`)

<!-- paint: art_source/gemini/beasts/wolfhound_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the wolfhound's design: one big still -->

> [the breed design above]
>
> The animal is **a wolfhound of the West, the kind that kings gave to kings: the tallest dog there is, and the quietest**. Its back is as high as a man's hip, and there is hardly anything of it: seen from the side it is **all arches and stilts**, a deep narrow chest like the keel of a
> boat, a **loin arched like a drawn bow, a belly tucked up almost to the spine**, very long legs with flat hard muscle at the top and nothing but bone and sinew below, long knuckled feet. The neck is long and strong and reaches **forward rather than up**, so the long narrow head
> hangs a little below the line of the back, as if it were too well-bred to stare. The coat is **harsh and wiry**, thin over the ribs, which can be counted, and wild at both ends: **shaggy brows that fall over the eyes, a ragged beard, a crest of rough hair along the neck, wisps at the
> elbows**. The ears are small and soft and **folded back along the neck** like a hare's. The eye is **amber, large and sorrowful**. The colour is a **slate-blue brindle**, dark bars over blue-grey like wet slate with rain running down it, going to charcoal on the face, the ears and the
> feet, with one **white blaze down the chest**. The tail is very long and thin and **hangs straight down to the hocks, its last hand's breadth curved like the point of a sabre**. What belongs to it alone: **a broad flat collar of silver plates with green enamel knotwork, one plate missing
> and mended with a twist of iron wire**: it was a present once, to somebody who has no more use for it.
>
> It must not look like: a greyhound (it is rough-haired and half as big again); a wolf; the war dog made larger (no curled tail, no patches, no pricked ear); a deer or a horse; a skeleton; a werewolf; a noble portrait of a dog sitting.

## 6. The steppe sheepdog (`steppe_sheepdog`)

<!-- paint: art_source/gemini/beasts/steppe_sheepdog_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the steppe sheepdog's design: one big still -->

> [the breed design above]
>
> The animal is **a flock-guard of the eastern steppe, a dog like a snowdrift that has decided to stand up**. It is as high as a man's waist and nearly as broad as it is long, planted on four legs like tent posts of which one sees only the feet. Its whole coat **hangs in long felted cords,
> as thick as a finger, from the spine to the ground on both sides like a heavy wet fringe**, swinging a little to the left as if it had just turned round; the cords on the crown fall **right over the face, so that no eye is seen at all**, only a **broad blunt muzzle, a large wet black nose
> and a strip of dark lip** coming out of them. There is no neck to speak of: the head, wide as a bear's, is set straight on the shoulders and held **low and level, pointed at something in the distance to the right**. The colour is not white but what white becomes: **yellowed ivory along the
> back, dirty snow on the flanks, clay-grey for the last hand's breadth of every cord**, with shadow between them in cold blue-grey, and a few dry burrs and one green leaf caught in the fringe. The tail is lost in the cords and shows only as a heavier hank at the back. What belongs to it alone:
> **a collar of leather set with long iron nails, points outward**, against wolves, half buried, its spikes breaking out through the cords round the throat; and hung beneath it, absurdly small, **a lamb's round brass bell**. Nothing about it threatens. Nothing about it moves aside, either.
>
> It must not look like: a sheep (it has a dog's muzzle, a dog's feet and a dog's weight); a Komondor combed for a show; a polar bear or a yeti; the bull mastiff (no bare skin, no black mask, no stripes); a mop or a joke; a Saint Bernard.

## 7. The war hog (`war_hog`)

**The first try** (`beasts/first/war_hog_design.jpeg`, 2026-12-24) was painted as asked, a huge pink farm boar with a hanging belly and flap ears; the owner: "It doesn't look war like by nature. It resembles too much a giant pig bred for eating". So it is a breed of its own now, **made for battle
over three hundred years**, and nothing on it is for the table. It is told from the wild boars, who are enemies, by its colours: black, one white band, a red mane.

<!-- paint: art_source/gemini/beasts/war_hog_design.png | attach: art_source/gemini/beasts/wolf_grey.png | prefix: Create a large, high-resolution image, 16:9. | note: the war hog's design AGAIN, bred for war; one big still; the wolf is there for the pixels only -->

> [the breed design above]
>
> The animal is **a war hog of the South, a breed made for one thing: to break a line of shields**. For three hundred years the legions of the old empire kept the ones that charged and ate the ones that turned aside; this is what was left. Everything on it is **neck, shoulder and will**. Whoever sees
> it knows at once that it was never meant for the table, and that it would like to be let go.
>
> **Its shape is a battering ram**: enormous in front, hard and spare behind. The **shoulders are the highest point of it, as high as a man's waist**, a great block of muscle under a shield of gristle as thick as a hand; the neck is as deep as the chest and runs into the head without a dent. From the
> shoulders the back **falls in one straight slope** to narrow, sinewy quarters, and **the belly is tucked up tight like a hunting hound's**, with clear daylight under it: one sees the ribs' curve and the long muscles of the flank, **not one fold of fat anywhere**. The legs are **long for a hog, straight
> and hard as fence posts**, the tendons standing out, the hooves black, split and sharp.
>
> **The head is a long straight wedge**, a third as long as the body, heavy as an anvil, the brow flat and scarred white from other hogs' tusks, ending in a small, hard, square snout; the jaw deep and corded with muscle. **The ears are small, pricked and torn**, laid half back. The eye is small, set high,
> **amber and fixed**, looking straight ahead at something it has chosen. From the lower jaw stand **two long tusks, curving forward and up past the snout, each sheathed for half its length in a sharp iron point held by a rivet**, rust at the seam and bright at the tip; two short upper ones whet
> against them.
>
> The hide is **short, tight, shining black bristle** like a blacking brush, close as a horse's coat, seamed with old scars, grey where they healed. Round the shoulders and down both forelegs goes **one broad clean band of bone white**, as if it had walked through a painted door: the mark of the breed, the first thing
> one sees from afar. And from the brow over the neck to the withers stands **a mane cut square by its handlers, stiff as a scrubbing brush, a hand high, and dyed brick red**, like the crest of an old empire's helmet: that belongs to it alone. **A brand in the shape of a rising sun** on the near ham, a thick
> brass ring through the edge of one ear, a short tasselled tail held straight out behind.
>
> **It stands as it stands before a charge**: the weight thrown forward over the braced forelegs, one forehoof just raking the ground, the hind legs set back and bent to drive, the head lowered until the tusks point at an enemy's knees, the lips drawn off the teeth at the corner. Quite silent. It waits
> for a word.
>
> It must **not** look like: a farm pig, a sow or anything one would eat (no pink skin, no rolls or hanging belly, no jowls, no flap ears, no snub or dished face, no curly tail, no sleepy or friendly look); the wild boar, the great boar or the razorback, all enemies in this game (no brown or grey shaggy
> coat, no mud plates, no wild crest: its mane is cut and dyed, its coat is short, and it wears the white band); a warthog; a rhinoceros or a bull; a pig in plate armour or with a saddle; a demon with glowing eyes; a cartoon; anything of the wolf in the attached picture.

## 8. The caracal (`caracal`)

<!-- paint: art_source/gemini/beasts/caracal_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the caracal's design: one big still -->

> [the breed design above]
>
> The animal is **a caracal of the Desert, the prince's hunting cat that takes birds out of the air**: the only cat among the company's animals, and nothing in its outline may be a dog's. It stands as high as a man's knee, **long and low and loaded like a spring**: the **hindquarters higher than the
> shoulders**, big round thighs over long hind feet, a hollow back, a deep slim chest, straight slender forelegs, broad silent paws, one forepaw **just lifted, hanging loose from the wrist**. The neck is short, the head **small, round and flat-browed** with a short neat muzzle, **turned nothing but the ears
> toward us**: the ears are the whole animal, **tall, narrow, black on the back, standing straight up, each ending in a black tuft as long again as the ear itself**, one tuft bent by the wind. The eye is a **long pale-green almond lined in black**, a black line running from its inner corner down to the nose
> and two short black marks above it like an actor's paint; white whisker-pads, a pink-brown nose, the mouth shut. The coat is **short, thick and plain as plush, without one spot or stripe: brick-red sand on the back, warm ochre on the flanks, chalk white on the chin, the chest, the belly and the inside
> of the legs**. The tail is **short, no longer than its foreleg**, held out and a little down, its tip twitched up. What belongs to it alone: **a narrow collar of turquoise beads with a cut thong of red leather, like a hawk's jess, trailing from it** and curling on the air behind the shoulder. It looks as if it
> had agreed to come, today.
>
> It must not look like: a lynx (no spots, no cheek ruff, no grey, no bobbed stump of a tail); a lion cub, a puma, a leopard or a cheetah; a house cat; a fox or any dog; a sphinx or an idol; anything cute, with big round eyes.

## 9. The breeds' icons (`pets_icons/sheet_b`)

Sixteen cells, four by four: each breed's two actions and its passive, and the kennel's collars and coats. Until they are in, the actions borrow others' icons and the passives show the Beast branch's emblem.

| Cell | Name | File |
|---|---|---|
| 1-4 | Bay, Nose down, Smells the grave, Run down | `bay`, `nose_down`, `smells_the_grave`, `run_down` |
| 5-8 | Turn the quarry, Long legs, Watch over, Stand him off | `turn_the_quarry`, `long_legs`, `watch_over`, `stand_him_off` |
| 9-12 | Thick ruff, Shoulder a gap, Squeal, Lard | `thick_ruff`, `shoulder_a_gap`, `squeal`, `lard` |
| 13-16 | Over their heads, Go for the hand, Lies flat, Collars and coats | `over_their_heads`, `go_for_the_hand`, `lies_flat`, `pet_gear` |

<!-- paint: art_source/gemini/pets_icons/sheet_b.png | attach: art_source/gemini/pets_icons/sheet_a.png; art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/beasts/elkhound_design.png; art_source/gemini/beasts/wolfhound_design.png; art_source/gemini/beasts/steppe_sheepdog_design.png; art_source/gemini/beasts/war_hog_design.png; art_source/gemini/beasts/caracal_design.png | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. This sheet has 16 icons, an exact 4x4 grid. | grid: 4x4 | note: the breeds' icons; the last five attachments only show what the animals look like -->

> [the pets icon style above]
>
> **This sheet has 16 cells, four rows of four, not nine.** The first two attached sheets are the **style**. The last five are pixel-art figures of five animals, attached **only to show what each looks like**: paint them in the style of the first two, larger and in full detail, never as pixels. No two are alike:
> - the **elkhound**: a square grey spitz, a sooty ruff like a muff, small pricked ears, a thick tail wound twice into a ring on its back, a birch-bark collar with a bronze bell;
> - the **wolfhound**: enormously tall and thin, slate-blue brindle, wiry brows and beard, ears folded back, a hanging sabre of a tail, a collar of silver and green enamel;
> - the **sheepdog**: a hill of ivory-white felted cords to the ground, no eyes seen, a big black nose, a collar of iron nails;
> - the **war hog**: a lean, high-shouldered black hog bred for battle, one broad bone-white band over its shoulders and forelegs, a stiff mane cut square and dyed brick red from brow to withers, a long straight scarred head, small pricked torn ears, long tusks tipped with iron, a hard tucked-up belly and narrow quarters; never a pink farm pig;
> - the **caracal**: a plain brick-red cat, white beneath, tall black-backed ears with long black tufts, a collar of turquoise beads.
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Bay** (everybody knows where the enemy is; accent: signal orange). The elkhound's head and ruff from the side, cut off by the left edge, muzzle thrown up and wide open, its breath a white puff; at the right, small, behind a bush, a helmeted archer whose nasal helmet and bow are lit hard **orange** by a torch
>    nobody holds near him, looking round in alarm. It must not look like a wolf howling at a moon: no moon.
> 2. **Nose down** (finds the hidden; accent: moss green). The elkhound seen from the front, its nose pressed to the ground between its forepaws, its rump and the ring of its tail high behind; right before its nose, sticking out from under a heap of **moss-green** ferns, the toe of a boot and four fingers. Nearly funny.
> 3. **Smells the grave** (no fear of the dead; accent: bone white on violet earth). The elkhound stands stiff-legged, the ruff on end, over a hole in dark **violet** earth out of which a skeleton's arm reaches up; it has the wrist between its teeth and is pulling as at a root.
> 4. **Run down** (the longer the run, the harder the bite; accent: hot copper). The wolfhound at full stretch from the side, thin as an arrow, all four feet off the ground, its jaws a hand's breadth from the flying **copper** cloak of a man running off at the right edge, seen from behind, whole, helmeted. Three small puffs of dust, evenly
>    spaced, behind it.
> 5. **Turn the quarry** (drives its prey toward the handler; accent: heather purple). Seen from above: a helmeted swordsman in a **heather-purple** cloak, twisting aside with one foot in the air; the wolfhound's long head snaps at his hip from the lower left, and from the upper right corner two gloved hands with a spear wait for him.
> 6. **Long legs** (two tiles free; accent: silver-blue). Only the wolfhound's four impossibly long legs, cut off by the top edge at the belly, striding over a fallen log and a helmet lying on the ground without touching them; the light **silver-blue** on the wet sinews.
> 7. **Watch over** (whoever strikes its friend is bitten; accent: cornflower blue). A wounded man in a **cornflower-blue** hood sits on the ground, seen from the front, whole, a bandage on his brow; behind and all round him, like a wall of snow, lies the sheepdog, its great blind head laid across his knees, black nose toward us.
> 8. **Stand him off** (not a step nearer; accent: rust red). From the side: the sheepdog's head, low, comes in from the left edge, lips just lifted from teeth like chisels; at the right a big man in a kettle helmet and a **rust-red** jacket, whole, has stopped with one foot in the air and his axe forgotten at his side, leaning back.
> 9. **Thick ruff** (the first wound is halved; accent: ivory). Very close: a sword's blade, come in from the upper right edge, stuck fast in a tangle of **ivory** felted cords as in a bale of wool, a few cut ends flying; one iron nail of the collar has notched the edge. No blood.
> 10. **Shoulder a gap** (a hole in their line; accent: ink black against yellow shields). Seen from the front: three round **yellow** shields side by side with three helmets above them; the middle shield and its man are being heaved aside, falling against his neighbour, and between them comes the war hog's long black scarred head, low, its brick-red mane bristling, its iron-tipped tusks first.
> 11. **Squeal** (beasts lose their nerve; accent: raw pink). The war hog's head from the front, small eyes burning, the torn ears laid flat, the red mane on end, the mouth a great **raw-pink** square with the iron points either side; in the two upper corners, small, the hindquarters of a wolf and of a horse making off, tails between their legs. No drawn sound.
> 12. **Lard** (no blow costs it AP; accent: bone white). From the side, close: the war hog's great shoulder with its broad **bone-white** band, planted like a rock, the forelegs braced; an iron mace that comes in from the right edge has struck it full on the shoulder and springs back, its haft bent, one flange broken
>    off and spinning away. The hog has not moved a hoof; only its amber eye has turned to see who that was. No fat, no folds: gristle and muscle.
> 13. **Over their heads** (leaps over whoever is in the way; accent: turquoise). From the side, high in the cell: the caracal in mid-leap, long and curved, forelegs reaching down at the right, the **turquoise** collar bright; beneath it two helmeted heads look up, seen from behind, whole to the shoulders at the bottom edge.
> 14. **Go for the hand** (an archer cannot shoot; accent: scarlet fletching). Close: a bare hand and forearm come in from the right edge, letting go of a bowstring; the caracal's paw, come in from the left, has it across the knuckles with four hooked claws; the arrow with its **scarlet** feathers drops, turning, in the air between.
> 15. **Lies flat** (begins hidden beside cover; accent: pale green eyes). A dark rock on a patch of sand; along its foot, pressed so flat that it is nearly its shadow, the caracal, chin on the ground, only the two tufted ears and the long **pale-green** eyes giving it away.
> 16. **Collars and coats** (accent: brass). A small wooden stand like a saddler's horse: over it a quilted dog's coat with buckled straps, a mail one folded beside it catching the light, and hung on the peg above a collar of short iron spikes and one bound in **brass**. No animal, nobody.
