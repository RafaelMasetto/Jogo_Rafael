# The mill-pond and the bronze bird in motion (steps 41i and 41j)

The drowned man, the rusalka, the pond master and the bronze bird stand in the game as the owner painted them (2026-12-25), still. Here are their animation sheets, **sixteen pictures**, each describing the creature **as it came out**. Until a creature's sheets are in, it glides and lunges without moving a limb.

| Picture | What is on it | Rows |
|---|---|---|
| `beasts/<look>_a` | the idle and the walk (the bird's: hanging in the air, and its flight) | 4 |
| `beasts/<look>_b` | the plain blow and the death; the hit is cut from the death's first four frames | 4 |
| `beasts/actions/<look>_a` | two actions of its own: the drowned man's *Clutch* and *Pull to the water*, the rusalka's *Song over the water* and *Comb the water*, the pond master's *Drag under* and *Through the water*, the bird's *Bronze rain* and *Take wing* | 4 |
| `beasts/actions/<look>_b` | the third: *Lungful*, *Tickle*, *Open the sluice*, *Pick the wound* | 2 |

**Paint each creature's A before its other three**: they attach it. None needs the large size: the biggest is 71 pixels high on the board. **Begin with the drowned man**, whom one meets most.

**When they are in** (Claude): `tools/cut_beast_sheet.gd -- "<look>_a.jpeg,<look>_b.jpeg" <look> <folder> <height>`: `drowned_man pond_1_man 47`, `rusalka pond_3_rusalka 57 0.97` (a white face on white paper), `pond_master pond_2_master 71`, `bronze_bird bird_1_bronze 39` with `air=` (its name into `FLYING` in `tools/import_beast_animations.gd`). The canvas is 96 pixels wide: look at the
drowned man's wheel and the rusalka's hair first. Then `tools/cut_beast_actions.gd -- actions/<look>_a.jpeg <look> CLIP,CLIP` (the bird with `air=yes`), `import_beasts.gd`, `import_beast_animations.gd`, `--import`. The clips are the actions' motions: `clutch,pull_to_the_water` and `lungful`; `song_over_the_water,comb_the_water` and `tickle`; `drag_under,burrow` and
`open_the_sluice`; `bronze_rain,take_wing` and `pick_the_wound`. **In the code**: *Through the water* plays the clip named `burrow` (`BattleUnit.dig_in`, `come_up`: in on its first six frames, out on its last six, elsewhere), so cut it under that name: `drag_under,burrow`. *Take wing* is a leap (`Mechanics.leap`), which plays no clip of its own yet: wire it then. Then add the four to `_test_beast_actions` (`tests/combat_test.gd`).

# The shared text

<!-- paint-style: pond sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round the figure**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background
> (#FFFFFF) and nothing else, exactly 6 columns of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white between them; the figure the same size in every cell, seen from the side and facing
> right, exactly as in the attached design; no shadow, no ground, no pond, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below.
> The motion is smooth and even: each frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. The feet stand on the same ground line in every cell of a row, and the
> figure **stays inside its own cell** even when it walks, as on a treadmill, with clear white before its hands and behind its back.
>
> It is **exactly the figure of the attached design in every frame, only moved, never redesigned**: the same face, the same build, the same clothes in the same colours, the same things worn and held, two arms and two legs, **the left hand
> never changing places with the right**. Only that one figure: no enemy, no victim, no second person, no hand but its own, no motion lines, no sound lines, no notes of music, no glow. Where it seizes or strikes, it seizes the empty air
> in front of it. **Water, where the text names it, is drawn like everything else**: a few pale blue and white pixels with hard edges, never a mist, a splash of paint or a transparent veil.

<!-- paint-style: pond death -->
> **Of the death, above all:** the first four frames are used alone for a wound that does not kill, so in frame 4 the figure still stands on its feet. **From frame 5 on it only goes down, and what touches the ground stays on the ground**:
> it never gets up again, never floats, and is never drawn smaller. In frames 10 to 12 the whole body lies along the ground line. **The last frame is the body that stays on the battlefield for the rest of the fight**: plain, quiet and
> heavy, whole inside its cell. No blood, no wound drawn, no soul leaving, no skeleton underneath.

<!-- paint-style: bronze sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round the bird**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background
> (#FFFFFF) and nothing else, exactly 6 columns of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white between them; the bird the same size in every cell, seen exactly from the side and
> facing right; no shadow, no ground, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below. The motion is smooth and even: each
> frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. **It is in the air**: its body hangs at the same height in every cell, a little above the cell's middle,
> with clear white under its toes and above its wings; only its wings, its neck, its tail and its legs move about that body. No feather of one frame reaches into the cell beside it, above it or below it.
>
> It is **exactly the bird of the attached design in every frame, only moved, never redesigned**: the same lean body, the same beak, two wings, two legs, the far wing and the far leg a shade darker than the near ones. Only the bird: no
> person, no reeds, no nest, no prey, no other bird, no motion lines, no sparks, no glow. Where it strikes, it strikes the empty air in front of it.

# The drowned man (`drowned_man`)

<!-- paint-style: drowned -->
> The figure is **the drowned man of the attached design**: a miller's lad, heavy and round-shouldered, **swollen with water, the skin pale as candle wax**, the arms and hands thick and soft. A round smooth face, a round white eye with
> hardly anything in it that looks at nobody, the mouth a little open, **a thin thread of pale blue water running out of it in every frame**. Brown wet hair pasted to his head, a small ochre snail shell sitting in it over the ear. A
> grey-brown miller's smock to the hips, short in the sleeves, stuck to him in folds; torn dark brown breeches to the knee. **One foot is bare, the other wears a brown wooden clog: the bare one is the hind foot of the design, the clog
> the front one, and they never change over.** Round his waist an iron chain, and at its end behind him, on the left, **a cogwheel of oak as high as his knee, which drags after him on its rim and never leaves the ground**. Keep the chain
> short, so that wheel and all fit into the cell.
>
> He leans forward as if he walked against a current. He is never angry and never in a hurry; he only wants company. It must not look like: a rotting zombie with wounds or a hanging jaw; a skeleton; a green monster; a sleepwalker in a
> cartoon; a prisoner with an iron ball.

## Drowned man, sheet A: the idle and the walk

<!-- paint: art_source/gemini/beasts/drowned_man_a.png | attach: art_source/gemini/beasts/drowned_man_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the drowned man's idle and walk. The wheel behind him stays on the ground and inside the cell; the bare foot and the clog never change over -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the figure: draw it smaller, so that he stands about three quarters of his cell's height and, wheel and outstretched hands together, no wider than
> four fifths of it. The second is a beast's sheet of this game: use it **only for how crisp the pixels are and how a figure stands in its cell**, not for the animal, its shape or its colours, nor for the number of cells.
>
> [the drowned above]
>
> Rows 1 and 2: **he stands as things stand on the bottom of a pond**, a loop (frame 12 leads straight back into frame 1). Both feet stay where they are. He does not breathe: **he sways**, all in one piece, as weed does, a very little
> forward (frames 1 to 4) and a very little back (frames 5 to 9), the two arms held out before him rising and sinking by their own weight a moment later than the body. Frame 5: the thick fingers of the near hand open. Frame 7: they
> close, on nothing. Frame 8: the head turns a little toward us, though the eye finds no one. Frame 10: a drop gathers at his elbow; frame 11: it falls. Frame 12: he is where he began. The snail has moved by one pixel.
>
> Rows 3 and 4: **the walk, in place**, a loop (frame 12 leads back into frame 1), two steps over the twelve frames. **He wades**: every step is pushed through something heavy that is not there. Frames 1 and 2: the clog in front takes the
> weight, the body sinking over it. Frames 3 to 5: the bare hind foot comes loose with a jerk and is dragged forward along the ground, its toes trailing, never lifted higher than the ankle. Frame 6: it lands flat beside the clog. Frames 7
> and 8: the weight rolls over it, the shoulders lurching. Frames 9 to 11: the clog is swung round and forward, stiff, from the hip. Frame 12: it comes down in front, as in frame 1. The arms stay stretched out ahead the whole time,
> feeling the way, first one hand lower, then the other. The chain pulls straight at each step and the wheel turns by one cog.

## Drowned man, sheet B: the clout and the death

<!-- paint: art_source/gemini/beasts/drowned_man_b.png | attach: art_source/gemini/beasts/drowned_man_a.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the drowned man's blow and his death: at the end he lies on his face, his hand still open before him, the water running out -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in his cell as in the first of them. Two new moves, not the ones attached.
>
> [the drowned above]
>
> Rows 1 and 2: **the clout**: he does not hit, **he lets an arm fall on somebody**, and it weighs what a full bucket weighs. Frame 1: standing as in the attached sheet's first frame. Frame 2: the far arm sinks to his side. Frame 3: the near
> shoulder goes back. Frame 4: the near arm is hauled up behind it, slack, the hand hanging from the wrist. Frame 5: the arm stands above his head like a wet sack on a rope, the body already tipping. Frame 6: **it comes down**, straight and
> stiff, the flat of the hand first, all of him falling after it (the blow). Frame 7: the hand has gone on down to the height of his knee, and a ring of drops flies off it. Frame 8: he hangs over it, bent double. Frame 9: the water in him
> catches up and pushes him one short step forward, which the clog stops. Frame 10: the back straightens, slowly. Frame 11: both arms float up before him again. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and gone back to being dead.** Frame 1: standing. Frame 2: a blow from the right: the chest is dented like a cushion, **a gush of water jumps from his mouth**, the arms fly up. Frame 3: he is pushed back against his
> own wheel, the chain slack. Frame 4: he stands, crooked, one arm hanging, the face as empty as before. Frame 5: the knee over the bare foot folds. Frame 6: he is on both knees, the arms still reaching out to the right. Frame 7: water
> runs from his sleeves and he is a little thinner. Frame 8: he tips forward, all in one piece, like a plank. Frame 9: his palms and then his chest meet the ground. Frame 10: the face lies down on its side, toward us. Frame 11: the last of
> the water runs out of his mouth into a small flat puddle. Frame 12: **still**, lying on his front along the ground, the head on the right, **one arm stretched out before him with the hand open and palm up, as one asks for a hand**, the
> clog fallen off beside the foot, the oak wheel lying flat behind him at the end of its chain, the snail on his cheek. He lies a quarter as high as he stood.
>
> [the pond death above]

## Drowned man, his actions: Clutch, and Pull to the water

<!-- paint: art_source/gemini/beasts/actions/drowned_man_a.png | attach: art_source/gemini/beasts/drowned_man_a.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the drowned man's actions: Clutch (he closes both arms), Pull to the water (he walks backward, still facing right). Nobody is drawn in his arms -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in his cell as in the first of them. Two new moves, not the ones attached.
>
> [the drowned above]
>
> Rows 1 and 2: **clutch**: the embrace of somebody who is going down. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head lifts; he has felt somebody. Frame 3: both arms open wide, the near one toward us, the far one
> away, the thick fingers spread. Frame 4: he lets himself fall forward from the ankles. Frame 5: the arms swing in from both sides. Frame 6: **they close**, one over the other, on the air at the height of a man's ribs, the cheek pressed
> against what he holds (the blow). Frame 7: the fingers of each hand find the other's wrist and lock. Frame 8: he squeezes, and water is pressed out of his own sleeves. Frame 9: he hangs there with his whole weight, the knees bent. Frame
> 10: the arms loosen by a hand. Frame 11: they open and float out again. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **pull to the water**: he takes them home. **He faces right all through and goes backward, to the left**, on the spot. Frame 1: standing as in the attached sheet's first frame. Frame 2: both hands shut, close together, on
> something at the height of his chest, like hands on a rope. Frame 3: he leans back, the arms straight as bars. Frame 4: the bare hind foot is set further back. Frame 5: the heels dig in. Frame 6: **the haul**: everything in him goes
> backward at once, the body slanting to the left like a man in a tug of war, the clog scraping after (the blow). Frame 7: a second step back. Frame 8: a third, shorter; the wheel behind him is pushed along and rolls. Frame 9: he looks
> over his shoulder toward the water, for the only time. Frame 10: the hands let go. Frame 11: he comes upright, the arms rising. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: in the first **he falls onto somebody**, in the second **he leans away and drags**.

## Drowned man, his last action: Lungful

<!-- paint: art_source/gemini/beasts/actions/drowned_man_b.png | attach: art_source/gemini/beasts/drowned_man_a.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the drowned man's last action: Lungful, two rows only: a great gulp of pond water in somebody's face -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The figure is exactly the one in the attached pictures, the same size in his cell as in the
> first of them. A new move, not one of those attached.
>
> [the drowned above]
>
> **Lungful**: he gives somebody a share of what killed him. Frame 1: standing as in the attached sheet's first frame. Frame 2: the thread of water from his mouth stops; it is the only time it does. Frame 3: the shoulders go up round his
> ears. Frame 4: the belly under the smock swells like a wineskin, the chain round it creaking tight. Frame 5: the cheeks are blown out as round as two apples, the head thrown back, the white eye rolled up. Frame 6: **it comes**: head and
> neck shoot forward, the mouth a wide black ring, and out of it to the right goes **one thick bent jet of dark pond water, as long as his forearm, with a bit of green weed in it** (the blow). Frame 7: the jet breaks up into five or six
> heavy drops at the cell's right, falling. Frame 8: the belly is flat, the smock hanging loose. Frame 9: a last spurt down his chin. Frame 10: he shuts his mouth, politely. Frame 11: the thread begins to run again. Frame 12: standing as in
> frame 1. The water is water, brown-green and cold: not vomit, not a beam, not a breath of ice.

# The rusalka (`rusalka`)

<!-- paint-style: rusalka -->
> The figure is **the rusalka of the attached design**: a grown woman, slender and very upright, seen from the side. **Her hair is the greater part of her: very dark green, straight, wet and heavy, falling behind her like a cloak to the
> ground, with a few thin threads of pale blue water running down through it in every frame.** On her head a wreath of green lily leaves with two white water lilies and a yellow one. A face white as milk, a straight nose, dark brows, a
> large sea-green eye, the lips closed. She wears a long sleeveless overgown of dull sage green over a **cream linen shift with long sleeves, high at the neck and down to her ankles, a band of small faded red birds embroidered round its
> cuffs and its hem**. White bare feet. In the hand behind her head she holds **a pale comb of fishbone**; the other arm is stretched out to the right, palm up. She is fully dressed in every frame, and the skirt never lifts above the ankle.
> **The trailing end of the hair is short here, no longer on the ground behind her than her own foot**, so that all of her fits into the cell. **Her face, hands and feet are white on white paper: the dark outline must close all the way
> round them in every frame.**
>
> She is calm, exact and friendly, and that is what is wrong with her. It must not look like: a mermaid; a dancer in a show, a seductive pose, a bather; a witch, a banshee, a ghost; a princess; an elf; a child; and she never screams.

## Rusalka, sheet A: the idle and the walk

<!-- paint: art_source/gemini/beasts/rusalka_a.png | attach: art_source/gemini/beasts/rusalka_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the rusalka's idle (she combs her hair) and walk. The outline closed round the white face, hands and feet; the hair's end short enough for the cell -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the figure: draw her smaller, so that she stands about four fifths of her cell's height. The second is a beast's sheet of this game: use it **only
> for how crisp the pixels are and how a figure stands in its cell**, not for the animal, its shape or its colours, nor for the number of cells.
>
> [the rusalka above]
>
> Rows 1 and 2: **she combs her hair**, a loop (frame 12 leads straight back into frame 1), one single long stroke over the twelve frames. The feet do not move, the outstretched arm hardly: it sinks by a pixel and rises again. Frame 1: the
> comb at the crown, under the wreath, as in the design. Frames 2 to 7: it is drawn down through the hair, slowly, from the back of the head past the shoulder to the hip, the head giving way a very little to the pull; behind it the strands
> lie smooth and a run of water follows it down. Frame 8: the comb comes out of the hair at the hip, a drop on it. Frames 9 to 11: the hand rises again in a wide quiet arc behind the hair. Frame 12: it is set in at the crown. Once, in
> frame 6, the sea-green eye closes and opens.
>
> Rows 3 and 4: **the walk, in place**, a loop (frame 12 leads back into frame 1), two steps over the twelve frames, **the slowest dance there is**: as one walks into a hall on somebody's arm. The body is carried quite level, as if a full
> cup stood on the wreath. The near white foot comes out from under the hem, its toes pointed, and is set down toe first (frames 1 to 3); the weight glides over it (4 to 6); the far foot the same (7 to 9, and 10 to 12). The heavy gown
> swings a moment late, never higher than the ankle; **the hair sweeps behind like a train, its end sliding along the ground**. The comb is held still against the hair at her shoulder; the other hand is held out before her, palm up.

## Rusalka, sheet B: the white hand and the death

<!-- paint: art_source/gemini/beasts/rusalka_b.png | attach: art_source/gemini/beasts/rusalka_a.jpeg; art_source/gemini/beasts/rusalka_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the rusalka's blow and her death: at the end she lies on her side under her own hair, as if asleep -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in her cell as in the first of them. Two new moves, not the ones attached.
>
> [the rusalka above]
>
> Rows 1 and 2: **the white hand**: she strikes as one shuts a door, without any anger, and it is far stronger than it looks. Frame 1: standing as in the attached sheet's first frame. Frame 2: the outstretched hand turns over, palm down.
> Frame 3: it is drawn back to her own shoulder, the elbow lifted. Frame 4: she takes one long step forward. Frame 5: the shoulders turn, the hair beginning to swing after them. Frame 6: **the flat of the hand, straight out from the
> shoulder**, the arm long, the fingers together (the blow). Frame 7: it stays there, quite still. Frame 8: only now the weight of the hair arrives, swinging forward past her hip and flinging a line of drops. Frame 9: she looks at the place
> with her head on one side. Frame 10: the step is taken back. Frame 11: the hand turns over again, palm up. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the head is turned aside, the eye shut for the first time, one lily flying from the wreath. Frame 3: she sways back like a reed, the comb falling from
> her hand. Frame 4: she stands again, one hand laid flat on her breast, astonished. Frame 5: her knees give, under the gown, without a sound. Frame 6: she kneels, upright, the gown spreading round her. Frame 7: she puts one hand on the
> ground to the right. Frame 8: the head bows and the hair slides forward over her shoulder. Frame 9: she lies down on her side, slowly, as one lies down in grass. Frame 10: the hair settles over her, strand by strand. Frame 11: the water in
> it stops running. Frame 12: **still**, lying on her side along the ground, the head on the right on her own bent arm, the face calm, the eye closed, **covered from the shoulder to the ankles by her hair, no longer dark green but the grey
> brown of dry waterweed**, the wreath fallen forward, its lilies shut. Two bare feet show under the embroidered hem. She lies a quarter as high as she stood.
>
> [the pond death above]

## Rusalka, her actions: Song over the water, and Comb the water

<!-- paint: art_source/gemini/beasts/actions/rusalka_a.png | attach: art_source/gemini/beasts/rusalka_a.jpeg; art_source/gemini/beasts/rusalka_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the rusalka's actions: Song over the water (she sings and beckons), Comb the water (she wrings a flood out of her hair) -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in her cell as in the first of them. Two new moves, not the ones attached.
>
> [the rusalka above]
>
> Rows 1 and 2: **the song over the water**: she calls one of them by a name he has not told her. Nothing of the song is drawn, only what singing does to a throat. Frame 1: standing as in the attached sheet's first frame. Frame 2: the comb is
> lowered. Frame 3: she lifts her chin and draws breath, the shoulders sinking, not rising. Frame 4: the lips part. Frame 5: the outstretched hand opens. Frame 6: **the first note**: the neck long, the mouth a small round dark opening, the eye
> looking straight ahead and very wide (the blow). Frame 7: she holds it, and the hand begins to turn. Frame 8: **the fingers fold, one after the other, toward her: come.** Frame 9: they open and fold again; she takes half a step backward, as
> one makes room. Frame 10: the mouth closes on the last of it. Frame 11: she smiles, with her lips shut, and tilts her head to listen. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **comb the water**: she gives the ground some of what is in her hair. Frame 1: standing as in the attached sheet's first frame. Frame 2: she bends her neck and brings the whole rope of the hair forward over her near shoulder
> with one hand. Frame 3: the comb is set in high. Frame 4: she draws it down, hard this time. Frame 5: **water wells out before the comb**, a thick pale blue sheet of it, as from a squeezed cloth. Frame 6: **the comb is flung out to the
> right at the end of a straight arm**, and the water leaves the hair in one long curved ribbon as broad as her hand (the blow). Frame 7: the ribbon breaks into heavy drops, low, at the right of the cell. Frame 8: a thin flat sheet of water
> runs out along the ground from under her hem. Frame 9: it is gone; she shakes the comb once. Frame 10: the hair is laid back over her shoulder. Frame 11: the hand with the comb goes up. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: in the first **the hand beckons and the hair hangs still**, in the second **the hair is in front of her and pours**.

## Rusalka, her last action: Tickle

<!-- paint: art_source/gemini/beasts/actions/rusalka_b.png | attach: art_source/gemini/beasts/rusalka_a.jpeg; art_source/gemini/beasts/rusalka_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the rusalka's last action: Tickle, two rows only: quick white fingers, and the only time she laughs -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The figure is exactly the one in the attached pictures, the same size in her cell as in the
> first of them. A new move, not one of those attached.
>
> [the rusalka above]
>
> **Tickle**: in the old stories it is how they kill: somebody laughs until there is no breath left. Here it is the one quick thing she does, **like a heron's beak in shallow water, and as cold**. Frame 1: standing as in the attached sheet's
> first frame. Frame 2: she tucks the comb into her wreath. Frame 3: both hands come up before her breast, the fingers spread and a little bent, very long and white. Frame 4: she leans forward from the waist. Frame 5: the near hand darts
> out, low, at the height of a man's ribs. Frame 6: **both are there, and all ten fingers run**, each bent differently, like legs of two white crabs (the blow). Frame 7: they run on, a hand higher, the far one now in front. Frame 8: lower
> again, the near one in front; **her mouth is open, she laughs without a sound, her eye not laughing at all**. Frame 9: the hands stop, all at once, fingers in the air. Frame 10: they are drawn back. Frame 11: she takes the comb out of the
> wreath. Frame 12: standing as in frame 1. No claws and no nails: they are a girl's hands. Nobody is drawn before her.

# The pond master (`pond_master`)

<!-- paint-style: master -->
> The figure is **the pond master of the attached design**: an enormous old gentleman with a frog's body, as wide as he is high, standing on two short bowed legs with great webbed feet. A frog's broad flat head without a neck, moss green
> with darker spots, yellow under the wide shut mouth whose corners turn up politely; **a round golden eye standing up on top, the far one behind it**; from his lip to his waistcoat hangs a thick beard of green and brown pondweed, a small pale
> blue dragonfly on its right side. **A long old-fashioned coat of dark wine red, open; a plum-coloured waistcoat strained on one silver button; the bare belly under it huge, pale yellow and smooth.** One webbed hand lies on the belly: it is
> the near one. The far one is held out to the right with **a long black pipe with a silver lid**. From the coat's hind tail, on the left, a thread of water drips in every frame. **There is no puddle on this sheet**, only drops, and the
> pipe is held a little closer to him than in the design, so that he fits into his cell with white on both sides. No hand is ever lifted higher than the top of his head, unless the text says so.
>
> Everything he does is slow, heavy and courteous; the belly arrives a moment after the rest of him. It must not look like: a cartoon toad, a frog on all fours, a jumping frog; an ogre or a troll; a merman; he never roars, never shows
> teeth, and has none.

## Pond master, sheet A: the idle and the walk

<!-- paint: art_source/gemini/beasts/pond_master_a.png | attach: art_source/gemini/beasts/pond_master_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the pond master's idle (his two eyes never blink together) and walk. White on both sides of him in every cell -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the figure: draw him smaller, so that he stands about four fifths of his cell's height and, with the pipe, no wider than four fifths of it. The
> second is a beast's sheet of this game: use it **only for how crisp the pixels are and how a figure stands in its cell**, not for the animal, its shape or its colours, nor for the number of cells.
>
> [the master above]
>
> Rows 1 and 2: **he receives**, a loop (frame 12 leads straight back into frame 1). Both feet stay planted. Frames 1 to 4: he breathes in, and it is the belly that breathes, coming out by two pixels and carrying the hand with it, the silver
> button straining. Frame 4: the near golden eye shuts, from below, as a frog's does. Frames 5 to 8: he breathes out; the throat under the beard puffs up instead, round and yellow; frame 6: the near eye is open again and **the far one
> shuts**. Frame 9: the silver lid of the pipe lifts by itself and lets out one slow drop. Frame 10: the dragonfly opens its wings and closes them. Frames 11 and 12: he settles, and is where he began.
>
> Rows 3 and 4: **the walk, in place**, a loop (frame 12 leads back into frame 1), two steps over the twelve frames: **a very fat man crossing his own drawing room**. He rocks from side to side: the whole weight goes over onto one leg (frames
> 1 to 3), the other great webbed foot peels off the ground, heel first, and is set down flat, slapping, the toes spreading (4 to 6); then the same on the other side (7 to 12). The belly swings a moment late; the wet coat-tails swing later
> still. The pipe is carried level before him like a candle, and he looks where it points.

## Pond master, sheet B: the shovel hand and the death

<!-- paint: art_source/gemini/beasts/pond_master_b.png | attach: art_source/gemini/beasts/pond_master_a.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the pond master's blow and his death: he sits down, and at the end he is a wet hill under a red coat -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in his cell as in the first of them. Two new moves, not the ones attached.
>
> [the master above]
>
> Rows 1 and 2: **the shovel hand.** Frame 1: standing as in the attached sheet's first frame. Frame 2: he lifts the near hand from his belly and looks at it. Frame 3: the pipe is drawn in to his chest, out of harm's way. Frame 4: the near arm
> goes back and out to the left, the webs between the fingers opening like a fan. Frame 5: the whole of him turns after it from the feet up, the belly last. Frame 6: **the open hand comes round, low, flat and as wide as a door**, and stops at
> the height of a man's chest, far out on the right (the blow). Frame 7: the belly arrives and pushes the arm on by a hand. Frame 8: water flies off the fingers. Frame 9: he looks sorry about it. Frame 10: he wipes the palm on his coat. Frame
> 11: the pipe goes out again. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the belly takes it, a deep fold running across, both eyes shut together for the first time. Frame 3: he is rocked back on his heels, the toes off the
> ground, the dragonfly gone from the beard. Frame 4: he stands again, legs wide, one hand on the wound of his pride, the waistcoat. Frame 5: **the silver button flies off**, and the waistcoat opens. Frame 6: his legs bow further. Frame 7: he
> sits down, heavily, on his own coat-tails, the pipe still upright. Frame 8: the water that ran from the tail stops. Frame 9: the pipe tips out of his fingers. Frame 10: he sinks sideways to the left, the head going down on his own shoulder.
> Frame 11: he is lower and broader, as if something had been let out of him. Frame 12: **still**: **a low wide hill under a dark red coat**, lying on his side, the pale belly on the ground toward us, one great webbed foot sticking out on
> the right, the flat head at the left with its two eyes shut like two buttons, the weed of the beard spread and already dull, the black pipe on the ground before him. No higher than a third of what he was.
>
> [the pond death above]

## Pond master, his actions: Drag under, and Through the water

<!-- paint: art_source/gemini/beasts/actions/pond_master_a.png | attach: art_source/gemini/beasts/pond_master_a.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the pond master's actions: Drag under, Through the water (in its frames 6 and 7 only a flat ring of water is left, no part of him) -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The figure is exactly the one in the attached pictures, the same size in his cell as in the first of them. Two new moves, not the ones attached.
>
> [the master above]
>
> **In this sheet, and in it alone, there is a pool**: a flat oval of dark blue-green water with two or three pale rings on it, lying on the ground line, drawn as crisply as he is, and no other ground. It is there only in the frames that name
> it.
>
> Rows 1 and 2: **drag under**: he shows somebody the bottom. Frame 1: standing as in the attached sheet's first frame, on bare white. Frame 2: the pipe goes between his lips, so that both hands are free. Frame 3: he makes a small bow. Frame
> 4: both webbed hands reach out to the right, side by side, palms down. Frame 5: they shut on the shoulders of somebody who is not drawn. Frame 6: **he presses down**: the arms straight, all the weight of the belly on them, the knees bent
> deep, the hands at the height of his own knees, **the flat dark pool opened before his feet and the hands in it to the wrists** (the blow). Frame 7: he holds them there; three bubbles come up between his fingers. Frame 8: he waits, one eye
> shut, like a man counting. Frame 9: one more bubble. Frame 10: the hands come up out of the water, dripping. Frame 11: the pool is gone; he takes the pipe from his mouth. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **through the water.** The first row goes in, the second comes out of it. Frame 1: standing as in the attached sheet's first frame, on bare white. Frame 2: he looks down: the flat pool has opened under his feet. Frame 3:
> **he sinks into it straight down, upright and without any hurry, like a gentleman in a lift**: the feet and shins are gone. Frame 4: he is in it to the belly, the coat-tails floating out on both sides. Frame 5: only the flat head, the two
> golden eyes and the hand with the pipe held up out of the wet. Frame 6: **nothing but the pool**, one ring on it. Frame 7: **the pool alone again, trembling, a single golden eye looking out of the middle.** Frame 8: the silver lid of the
> pipe, then the head, weed and water streaming from it. Frame 9: he rises to the button. Frame 10: to the knees, water running out of both sleeves. Frame 11: he stands on the last of the pool, no wider now than his own feet. Frame 12:
> standing as in frame 1, on bare white. He never dives, never jumps, never swims.
>
> The two must be told apart at a glance: in the first **the pool is before him and his hands are in it**, in the second **it is under him and he is in it himself**.

## Pond master, his last action: Open the sluice

<!-- paint: art_source/gemini/beasts/actions/pond_master_b.png | attach: art_source/gemini/beasts/pond_master_a.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the pond master's last action: Open the sluice, two rows only: he claps his hands and the water comes up all round him -->
> [the pond sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The figure is exactly the one in the attached pictures, the same size in his cell as in the
> first of them. A new move, not one of those attached.
>
> [the master above]
>
> **Open the sluice**: he claps his hands, once, as one calls a servant, and the pond comes. Frame 1: standing as in the attached sheet's first frame. Frame 2: he puts the pipe between his lips. Frame 3: he shakes back his wet cuffs. Frame 4:
> both arms go wide apart, the webs of the hands spread, the coat falling open. Frame 5: they are as far apart as they go, the belly drawn in, for him, a good deal. Frame 6: **the clap**: the two great hands flat together before his
> breast, a ring of drops flying off them in a circle (the blow). Frame 7: he listens, the hands still together. Frame 8: **water stands up out of the ground round his feet**, a low pale blue rim on both sides of him, no higher than his
> ankles. Frame 9: it runs outward to the left and to the right, flat, and his coat-tails lift on it. Frame 10: it has run away to a line. Frame 11: he takes the pipe out of his mouth, well satisfied. Frame 12: standing as in frame 1, on
> bare white. No wave, no fountain, nothing higher than his knee: it comes up as water comes up through grass.

# The bronze bird (`bronze_bird`)

Its sheets have no ground line but the death's: the cutter is told so (`air=`).

<!-- paint-style: bronze -->
> The bird is **the bronze bird of the attached design**: a man-eating marsh bird, lean as a famine, built like a heron. Slate-grey body no bigger than a goose's, with a shaggy breast; **a long bare grey neck folded into a tight S**; a small
> flat head with a ragged crest of black quills laid back; **a round red eye**; **a beak as long as the neck, dead straight, pointed like an awl, bronze yellow**. Two wide wings, grey-brown near the body, **and every long feather at their
> edge a separate notched blade of dull orange-brown bronze, like a row of knives in a rack**, one short new one brighter than the rest. A short fan of bronze feathers for a tail. Two long thin dark legs trailing behind and below, the toes
> hanging open.
>
> It is all nerves and hunger, and cheap to startle. It must not look like: an eagle or any bird with a hooked beak; a stork, a flamingo, a swan, a crane on a lacquer screen; a phoenix or a golden bird; a machine with rivets or joints; a
> pterodactyl.

## Bronze bird, sheet A: hanging in the air, and its flight

<!-- paint: art_source/gemini/beasts/bronze_bird_a.png | attach: art_source/gemini/beasts/bronze_bird_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the bronze bird's idle (hanging in the air) and flight. The body stays at one height; it beats twice as fast as the eagle -->
> [the bronze sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the bird: draw it smaller, so that with both wings up it fills about three quarters of its cell's height, and from the point of the beak to the toes no
> more than four fifths of its width. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a sheet of this game is laid out**, not for the animal, its shape or its coat, nor for the number of
> cells.
>
> [the bronze above]
>
> Rows 1 and 2: **hanging over one spot**, a loop (frame 12 leads straight back into frame 1), **two nervous beats of the wings over the twelve frames, one a row**, nothing like the slow stroke of an eagle. The body is tilted, breast up, as in
> the design, the neck folded, the legs hanging. Frame 1: the wings high behind it, the blades fanned apart. Frame 2: they start down, the blades bending up. Frame 3: level. Frame 4: low, before the breast, the blades clashing together at
> their points. Frame 5: folded at the wrist, coming up edge first. Frame 6: nearly open again. Frames 7 to 12: the same beat once more, but **in frames 8 to 10 the head turns with a jerk toward us and back**, and the red eye looks. The legs
> pedal a little, one after the other, as if the ground were hot.
>
> Rows 3 and 4: **flying hard and straight, in place**, a loop (frame 12 leads back into frame 1), two whole beats, one a row. **The body lies level now, the neck still folded back, and the beak goes first like a thrown spear**; both legs stream
> out straight behind, toes together. Wings high (1 and 7); half down (2 and 8); level, every blade bent (3 and 9); low (4 and 10); folded in, coming up (5 and 11); opening (6 and 12). The body rises by two pixels on each stroke down and
> sinks by two on each stroke up.

## Bronze bird, sheet B: the loosed feather and the death

<!-- paint: art_source/gemini/beasts/bronze_bird_b.png | attach: art_source/gemini/beasts/bronze_bird_a.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the bronze bird's shot (no feather is drawn flying: the game does that) and its death: row 3 is still in the air, in row 4 it falls and lies on the ground -->
> [the bronze sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The bird is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the bronze above]
>
> Rows 1 and 2: **it looses a feather**, the way one flicks water from a hand. **The feather that flies is never drawn**: the game sends it. Frame 1: hanging with the wings high, as in the attached sheet's first frame. Frame 2: the red eye
> fixes on something to the right and below. Frame 3: the near wing is drawn far back to the left, folded at the wrist, its blades laid together like a shut fan. Frame 4: the neck goes back into its S as far as it will go. Frame 5: the whole
> body turns on its long axis, the near shoulder leading. Frame 6: **the wing cracks open like a whip**, straight out to the right, every blade standing apart and quivering, the wrist thrown past the beak (the blow). Frame 7: it is still
> open, and **between two blades there is a gap that was not there**. Frame 8: the recoil: the body is pushed back to the left by a hand, the legs swinging forward under it. Frame 9: one hurried beat to stay up. Frame 10: the wing folds and is
> shaken once. Frame 11: the blades slide over the gap and close it. Frame 12: as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: hanging, the wings high. Frame 2: a blow from the right: the long neck is whipped back over its own shoulders, the beak open. Frame 3: it tumbles backward by half its own length, the wings
> thrown wide, blades clashing. Frame 4: it holds itself in the air again, lopsided, one leg drawn up. **From here on it comes down, and never up.** Frame 5: the far wing folds and does not open again. Frame 6: it hangs crooked from the near
> wing, sinking, the neck hanging down like a rope. **Row 4 is on the ground: in frames 8 to 12 it lies at the very bottom of its cell.** Frame 7: it falls, both wings trailing up above it, just before the ground. Frame 8: it strikes, breast
> first, and the blades of both wings are driven into the ground on either side. Frame 9: the neck rises once in a wavering S. Frame 10: it comes down again, along the ground, to the right. Frame 11: the near wing slides slowly flat, blade
> after blade. Frame 12: **still**: a low heap of grey and dull bronze, the breast on the ground, **the near wing spread toward us like a dropped hand of knives**, the long neck laid out straight to the right with the beak on the ground, the
> eye shut, the thin legs folded behind. No higher than a third of its height with the wings up. It lies on its breast, never on its back, no foot in the air; no blood, no loose feathers.

## Bronze bird, its actions: Bronze rain, and Take wing

<!-- paint: art_source/gemini/beasts/actions/bronze_bird_a.png | attach: art_source/gemini/beasts/bronze_bird_a.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the bronze bird's actions: Bronze rain (both wings shaken out downward; no feather is drawn flying), Take wing (up and away) -->
> [the bronze sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The bird is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the bronze above]
>
> Rows 1 and 2: **bronze rain**: it empties both wings over somebody's head. **No feather is drawn in the air**: the game does that. Frame 1: hanging with the wings high, as in the attached sheet's first frame. Frame 2: it rears, the body
> upright, the legs drawn up against the belly. Frame 3: both wings go up over its back until their tips almost meet. Frame 4: they shudder there, every blade standing on end like the hair of a cat. Frame 5: the neck bends down between them
> and the beak points at the ground to the right. Frame 6: **both wings are flung down and forward together, wide open, all the blades pointing at the ground like the teeth of two rakes**, the whole bird bent double over them (the blow).
> Frame 7: it shakes them, the near one forward, the far one back. Frame 8: the other way about. Frame 9: the wings hang, spent, ragged, **four or five gaps along each edge**. Frame 10: it drops by its own height of a hand and catches itself
> with one heavy beat. Frame 11: the blades slide together over the gaps. Frame 12: as in frame 1.
>
> Rows 3 and 4: **take wing**: it has been frightened, or says so. Frame 1: hanging with the wings high, as in the attached sheet's first frame. Frame 2: the head snaps up, the crest on end. Frame 3: the wings are pulled in tight and the body
> drops a little, gathering itself. Frame 4: **one tremendous stroke**: the wings straight down on both sides, the body shot upward with the neck stretched out **long and straight to the upper right**, the only time it is unfolded. Frame 5: the
> legs snap back. Frame 6: the top: stretched thin from the beak to the toes, a slanting line, the wings half shut. Frame 7: it tips over and levels out. Frame 8: gliding, the wings stiff and flat, every blade humming. Frame 9: the legs come
> down and forward, feeling. Frame 10: it brakes, the wings thrown up and forward like two shields, the tail spread under it. Frame 11: the neck folds back into its S. Frame 12: as in frame 1, looking about it. **The bird rises in its cell by
> no more than a fifth of the cell's height at the top**, and stays whole inside it.
>
> The two must be told apart at a glance: in the first **everything points down**, in the second **everything points up and away**.

## Bronze bird, its last action: Pick the wound

<!-- paint: art_source/gemini/beasts/actions/bronze_bird_b.png | attach: art_source/gemini/beasts/bronze_bird_a.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the bronze bird's last action: Pick the wound, two rows only: the neck shoots out like a heron's -->
> [the bronze sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The bird is exactly the one in the attached pictures, the same size in its cell as in the first
> of them. A new move, not one of those attached.
>
> [the bronze above]
>
> **Pick the wound**: the heron's trick, and the only thing it does without hurry until the moment it does it. The wings only keep it up, in small quick beats; **the neck does everything**. Frame 1: hanging with the wings high, as in the
> attached sheet's first frame. Frame 2: the wings come half down and stay there, trembling. Frame 3: the head tilts, one red eye turned downward: it has seen where it bleeds. Frame 4: the neck is folded back, fold on fold, till the head lies
> between the shoulders. Frame 5: nothing moves at all. Frame 6: **the neck is out**: dead straight, twice as long as one thought, beak and neck and back one bronze-tipped line to the right and a little down (the blow). Frame 7: the beak
> opens by a finger. Frame 8: it shuts and twists. Frame 9: a short hard jerk backward. Frame 10: the neck runs back into its S. Frame 11: the head is thrown up and it swallows: one small lump goes down the thin grey neck. Frame 12: as in
> frame 1. Nothing is drawn in its beak, and no blood.
