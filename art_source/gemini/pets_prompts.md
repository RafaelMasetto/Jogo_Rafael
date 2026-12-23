# The company's animals: Gemini prompts (step 43a, the war dog and the bull mastiff)

The two animals every kennel can sell since step 43a (`docs/pets.md`): **the war dog** (`war_dog`, everywhere) and **the bull mastiff** (`bull_mastiff`, the Heartlands). Three of the wolves' looks stood in for them at first, so
on the board a company's dog looked like an enemy's wolf: **that is what these pictures cure**. Their lines in the creatures' design sheet (`event_pictures_prompts.md`, *The creatures*) come first and are repeated here in full.

**Painted and in (2026-12-23)**: both designs, which hold as they are (attach them as they came), and the kennel. Until the sheets are in, the game shows the designs themselves shrunk to the board (`tools/still_from_design.py`), the war dog 32 pixels high, the mastiff 33.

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
