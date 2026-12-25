# The centaurs' blows and shots: Gemini prompts (2026-12-25)

Until these are in, a centaur who strikes slides forward and back like a chessman, his arms at his sides. **Fourteen pictures**: seven ways of fighting, the man and the woman, twelve frames each, bare, over their clean stills, as their gallop was.

| Clip (`art_source/gemini/centaur/<sex>_<clip>`) | Whose blow | Lands on frame |
|---|---|---|
| `thrust` | spears, one-handed and two-handed, polearms | 7 |
| `shoot` | bows | 8 |
| `cut` | swords, axes, maces, flails, cleavers and daggers in one hand | 7 |
| `heavy` | everything swung in two hands | 7 |
| `throw` | javelins, throwing axes, knives | 7 |
| `crossbow` | crossbows | 6 |
| `hooves` | no weapon at all, and later a kick of their own | 7 |

**Why one picture is enough for a move**: whatever a centaur wears is laid along the painted body by `tools/import_centaurs.gd`, told where the waist, the hands and the elbows are on each frame. So there are no layers to paint for the nineteen chest pieces, the helmets, the hair and the bardings.
**The weapon** is the game's own picture of it, turned in the fist by the angle told for each frame (`"aim"`): a sword or a spear is a stiff thing, and only turns. If that does not look right on some of them (a bow's string will not bend, a flail's chain will not swing), those weapons are painted over these sheets as they are for the elf woman: the bodies serve either way.

**In this order**: the spear and the bow first, which most of their people carry. **Try the man's thrust before the rest**: if the arms come right there, they will elsewhere. Each woman's sheet attaches the man's, for the timing.

**What to look at before keeping one**: twelve frames, four legs in each; **the same hand strikes in all twelve** (the one on the LEFT of the picture is their right hand); no weapon drawn, but fists closed as if on one; the chest toward us, never the back; nobody grown or shrunk; the first frame and the last like the still.

**Once one is in** (Claude): `python tools/cut_centaur_sheets.py` cuts whichever are there; the poses of the move are read off the frames into `BLOWS` in `tools/import_centaurs.gd`; then `import_centaurs.gd -- --sex=male --moves=thrust` and `--import`. The battle plays each clip as soon as it is there, and slides as before for the others.

# The shared text

<!-- paint-style: crisp pixels -->
> **How it is drawn, before anything else: true pixel art, perfectly crisp.** The whole picture is built from square blocks, all exactly the same size, all sitting on **one single
> grid**, as if a tiny picture had been enlarged without any smoothing. **Every block is one flat colour.** There are no half blocks, no blocks of another size, no
> slanted or curved edges finer than a block, no blur, no glow, no soft gradient, no anti-aliasing, no in-between shades where two colours meet, no texture inside a
> block, no compression smears. An edge goes from one colour to the next in one step. The outline is **one block thick, near black (#0e0202)**, unbroken round the
> whole figure, and inside it dark lines only where one part passes in front of another. Shading is **placed by hand in clean flat shapes of three or four tones**, the light from
> the upper left: no dithering, no speckle, no lone stray blocks. The only colours in the picture are these and nothing between them:
> skin #e9a985 lit, #be7a5e shade, #8b4f3e deep shade; coat #c9a873 lit, #a07f50 middle, #75583a shade, #4a3626 deep shade; dark legs, tail and back stripe
> #5b4a40 lit, #3a2d28 middle, #241a18 dark; hooves #8a8072 lit, #55504a shade; the outline #0e0202; the background pure white #ffffff.

<!-- paint-style: centaur sheet -->
> A sprite sheet for a 2D tactical game: **exactly 4 columns and 3 rows of equal cells, twelve frames of ONE move**, read like a book (frames 1 to 4 on the top row, 5 to 8 on the middle row, 9
> to 12 on the bottom row), on a flat pure white background and nothing else: no grid lines, no ground, no shadow, no dust, no motion lines, no numbers, no text. In every cell is **the centaur of the first attached
> picture, that very one**: the same face, the same body, the same coat with the same markings in the same places, the same colours, the same size, the same
> view. **He is not redesigned, he is only moved.** He fills about four fifths of the cell's height in every cell, whole from the crown to the hooves and from the tail to the fists, touching no edge. The
> blocks of the pixel art are the same size in all twelve cells.
>
> The motion is smooth and even, like the frames of a film: each frame goes only a little further than the one before it, never a jump, and no two frames are alike. Count the legs in
> every frame: **four**, each joined to the body, each with its knee or hock and its hoof, the two right ones nearer and lighter, the two left ones further and darker. The horse's **knees bend
> forward and its hocks bend back**, as a horse's do. The human half stays the size it is, faces the same way in every frame, and never turns around. Bald, with bare hands holding nothing: hair, clothes,
> armour and weapons are drawn on separately and must fit over this body, so the arms hang a little away from the sides and nothing covers the waist.

<!-- paint-style: centaur blow -->
> **This is a blow, and nothing is drawn of what strikes.** The hands are empty, **but closed as if round a shaft or a grip**, in every frame where the text says they hold something: the weapon is laid
> into them afterwards. Where two hands hold one shaft, **both fists always lie on one straight line**, as far apart as the text says, and that line is the weapon: it turns as a whole and never bends.
> Leave the white free where the weapon would be: no arm crosses in front of the face, and no fist hides behind the head or behind the horse.
>
> **Which hand is which.** The centaur faces the viewer and the lower right, so the **RIGHT hand is the one on the LEFT side of the picture**, nearer to us, and the **LEFT hand is the one on the right
> side**, further off. The same hand does the same work in all twelve frames; they never trade places. **The enemy stands at the lower right**, a horse's length away, and is not drawn: every blow goes
> there, a little downward, for a centaur stands higher than a man.
>
> **The chest stays toward us.** The upper body bends, leans and turns from the waist by no more than an eighth of a circle; neither the back nor a shoulder blade ever shows. Once the blow has begun it
> keeps going the same way until it lands: it never swings back the way it came.
>
> **The horse strikes too.** What sets this people apart is that the blow begins in four legs: the weight goes back over the hocks before it, and forward over the forelegs with it. But he does not
> travel: **the hind hooves stay where they are in frame 1**, and a front hoof that lifts comes down again within a hand's breadth of its place. The waist moves by no more than five blocks from where it
> was.
>
> Frame 1 is exactly the first attached picture. Frame 12 is nearly so again, on the way home, so that he can stand still after it or strike once more.

# The thrust

## The man: the thrust

<!-- paint: art_source/gemini/centaur/male_thrust.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: TRY THIS ONE FIRST. the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a thrust with a long spear, both hands on the shaft**, from low beside the hip, straight at the chest of somebody who thought he was out of reach. It is not a poke of the arms: it is a
> door-ram, a whole horse behind one point.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists come up to hold a level shaft at the height of the waist: the right fist at his right hip, on the left side of the picture; the left fist two forearms' lengths ahead of it, out
> toward the lower right, its elbow bent. The line through the two fists points at the enemy, a little downward. His chin goes down.
> - Frame 3: the horse sits back: the rump sinks, the hocks bend, the forelegs stretch before him.
> - Frame 4: the right fist is drawn back past the hip to the flank, the elbow behind him; the left one comes back with it, by as much, along the same line.
> - Frame 5, the wind-up: the furthest back, everything coiled, the shoulder on the left of the picture low, **the near front hoof lifted by its own height**.
> - Frame 6: the hind legs drive; the waist goes forward and down; both fists start along the line.
> - Frame 7, **the blow**: the near front hoof strikes the ground and **the shaft shoots out**: the left arm long and straight toward the lower right at the height of the enemy's ribs, the right fist in
> front of his own belly, the shoulders thrown in after it, the head low between them, teeth bared.
> - Frame 8: two blocks further, leaning on it with the weight of the horse, the rump high, both hind legs straight.
> - Frame 9: the wrench: both fists turn over and jerk back by a hand.
> - Frame 10: drawn back along the same line to the hip, the horse's weight rolling back level.
> - Frame 11: the shaft's line rises; he looks along it for whether that was enough.
> - Frame 12: nearly as frame 1, the fists still closing at his sides.
>
> It must **not** look like: a man paddling a boat, a pool player, a lancer with one arm (both hands are on the shaft), a jump, a stab from above, arms that push while the body stands still.

## The woman: the thrust

<!-- paint: art_source/gemini/centaur/female_thrust.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_thrust.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a thrust with a long spear, both hands on the shaft**, from low beside the hip, straight at the chest of somebody who thought he was out of reach. It is not a poke of the arms: it is a
> door-ram, a whole horse behind one point.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists come up to hold a level shaft at the height of the waist: the right fist at his right hip, on the left side of the picture; the left fist two forearms' lengths ahead of it, out
> toward the lower right, its elbow bent. The line through the two fists points at the enemy, a little downward. His chin goes down.
> - Frame 3: the horse sits back: the rump sinks, the hocks bend, the forelegs stretch before him.
> - Frame 4: the right fist is drawn back past the hip to the flank, the elbow behind him; the left one comes back with it, by as much, along the same line.
> - Frame 5, the wind-up: the furthest back, everything coiled, the shoulder on the left of the picture low, **the near front hoof lifted by its own height**.
> - Frame 6: the hind legs drive; the waist goes forward and down; both fists start along the line.
> - Frame 7, **the blow**: the near front hoof strikes the ground and **the shaft shoots out**: the left arm long and straight toward the lower right at the height of the enemy's ribs, the right fist in
> front of his own belly, the shoulders thrown in after it, the head low between them, teeth bared.
> - Frame 8: two blocks further, leaning on it with the weight of the horse, the rump high, both hind legs straight.
> - Frame 9: the wrench: both fists turn over and jerk back by a hand.
> - Frame 10: drawn back along the same line to the hip, the horse's weight rolling back level.
> - Frame 11: the shaft's line rises; he looks along it for whether that was enough.
> - Frame 12: nearly as frame 1, the fists still closing at his sides.
>
> She does it otherwise: **quicker, longer and lower, like a heron**. In frame 5 she sinks deeper on her long hind legs than he does; in frames 7 and 8 her left arm and her neck make one line, and she
> goes a block or two further out; by frame 10 she is gone again. No bared teeth: her mouth is shut and her eyes are wide.
>
> It must **not** look like: a man paddling a boat, a pool player, a lancer with one arm (both hands are on the shaft), a jump, a stab from above, arms that push while the body stands still.

# The shot

## The man: the shot from a bow

<!-- paint: art_source/gemini/centaur/male_shoot.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a shot with a short, strong bow of the steppe.** His people were born with it: the horse stands like a table, and only the man moves. The bow would be in the LEFT hand, on the right side
> of the picture; the arrow and the string in the RIGHT.
>
> - Frame 1: the attached picture.
> - Frame 2: the left fist rises, the arm half bent, out in front of him; the right hand goes back over his own right hip, two fingers and the thumb closed on something thin.
> - Frame 3: the right hand comes forward to the left one, the two almost touching at the height of the breastbone: the arrow is on the string.
> - Frame 4: both rise together to the height of the chin; he turns his face along the left arm.
> - Frame 5: **the draw begins**: the left arm goes straight toward the lower right, level with the shoulder; the right fist starts back toward the cheek, the elbow lifted high and out on the left side
> of the picture.
> - Frame 6: the right fist at the corner of the jaw, the two shoulders and both arms in one straight line, the chest open wide; the horse's four legs braced, not a hair moving, the tail still.
> - Frame 7: held, one breath: the right elbow two blocks further back; one eye half shut.
> - Frame 8, **the shot**: the right hand springs open and flies back past the ear, the fingers spread; the left arm jolts up by one block.
> - Frame 9: the left arm still out, he watches it go; the right hand open behind his ear; the tail swings.
> - Frame 10: both arms sinking, the left elbow bending.
> - Frame 11: the hands at the height of the waist; the near front hoof stamps once, one block up and down.
> - Frame 12: nearly as frame 1.
>
> The left hand is a fist round a grip from frame 2 to frame 11, upright, its thumb on top.
>
> It must **not** look like: a boxer, a man pointing, somebody playing a violin, a bow held in the hand on the left side of the picture, a gallop, a man leaning back to shoot at the sky.

## The woman: the shot from a bow

<!-- paint: art_source/gemini/centaur/female_shoot.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_shoot.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a shot with a short, strong bow of the steppe.** His people were born with it: the horse stands like a table, and only the man moves. The bow would be in the LEFT hand, on the right side
> of the picture; the arrow and the string in the RIGHT.
>
> - Frame 1: the attached picture.
> - Frame 2: the left fist rises, the arm half bent, out in front of him; the right hand goes back over his own right hip, two fingers and the thumb closed on something thin.
> - Frame 3: the right hand comes forward to the left one, the two almost touching at the height of the breastbone: the arrow is on the string.
> - Frame 4: both rise together to the height of the chin; he turns his face along the left arm.
> - Frame 5: **the draw begins**: the left arm goes straight toward the lower right, level with the shoulder; the right fist starts back toward the cheek, the elbow lifted high and out on the left side
> of the picture.
> - Frame 6: the right fist at the corner of the jaw, the two shoulders and both arms in one straight line, the chest open wide; the horse's four legs braced, not a hair moving, the tail still.
> - Frame 7: held, one breath: the right elbow two blocks further back; one eye half shut.
> - Frame 8, **the shot**: the right hand springs open and flies back past the ear, the fingers spread; the left arm jolts up by one block.
> - Frame 9: the left arm still out, he watches it go; the right hand open behind his ear; the tail swings.
> - Frame 10: both arms sinking, the left elbow bending.
> - Frame 11: the hands at the height of the waist; the near front hoof stamps once, one block up and down.
> - Frame 12: nearly as frame 1.
>
> The left hand is a fist round a grip from frame 2 to frame 11, upright, its thumb on top.
>
> She does it otherwise: **higher and calmer**: her back is straighter, her chin up, the right fist comes to the cheekbone and not to the jaw, and in frame 8 only the fingers open: nothing else of her
> moves at all. In frame 9 her ear, not her eye, seems to follow the arrow.
>
> It must **not** look like: a boxer, a man pointing, somebody playing a violin, a bow held in the hand on the left side of the picture, a gallop, a man leaning back to shoot at the sky.

# The cut

## The man: the cut with one hand

<!-- paint: art_source/gemini/centaur/male_cut.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a downward cut with a one-handed weapon**, a sword, an axe or a mace, from over the right shoulder, delivered from the height of a rider: the arm falls and the whole man falls after it,
> over the horse's shoulder. The weapon would be in the RIGHT hand, on the left side of the picture. **The LEFT arm is the shield arm**: in all twelve frames its fist is held bent before the chest, on
> the right side of the picture, and moves only as the body does.
>
> - Frame 1: the attached picture.
> - Frame 2: the left fist comes up before the chest; the right fist rises to the right shoulder, the elbow low, as if holding a blade upright.
> - Frame 3: the right fist beside the ear, the elbow lifting out to the left of the picture; the horse's weight goes back.
> - Frame 4: the right fist above and a little behind the head, the forearm upright.
> - Frame 5, the top: **the fist at its highest**, the arm nearly straight up, the ribs on that side stretched, **the near front hoof lifted by its own height**; his eyes on the enemy.
> - Frame 6: the elbow leads: the fist is still higher than the brow, but in front of it now; the waist begins to go down and forward.
> - Frame 7, **the blow**: the arm long, the fist at the height of the enemy's head, far out toward the lower right, the near front hoof coming down hard, the head thrust forward.
> - Frame 8: through and past it: the fist low beside the horse's shoulder, on the right side of the near foreleg, the body doubled over the withers.
> - Frame 9: the lowest: the fist swung on under the horse's chest line, the shoulder on that side down; the shield arm still up.
> - Frame 10: he heaves himself upright by the back; the fist trails up along the horse's shoulder.
> - Frame 11: the fist at the hip; the shield arm sinks.
> - Frame 12: nearly as frame 1.
>
> It must **not** look like: a man throwing a ball, a tennis serve, a level swing round the body, a dance, a cut with the arm on the right side of the picture, a rider waving a hat.

## The woman: the cut with one hand

<!-- paint: art_source/gemini/centaur/female_cut.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_cut.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a downward cut with a one-handed weapon**, a sword, an axe or a mace, from over the right shoulder, delivered from the height of a rider: the arm falls and the whole man falls after it,
> over the horse's shoulder. The weapon would be in the RIGHT hand, on the left side of the picture. **The LEFT arm is the shield arm**: in all twelve frames its fist is held bent before the chest, on
> the right side of the picture, and moves only as the body does.
>
> - Frame 1: the attached picture.
> - Frame 2: the left fist comes up before the chest; the right fist rises to the right shoulder, the elbow low, as if holding a blade upright.
> - Frame 3: the right fist beside the ear, the elbow lifting out to the left of the picture; the horse's weight goes back.
> - Frame 4: the right fist above and a little behind the head, the forearm upright.
> - Frame 5, the top: **the fist at its highest**, the arm nearly straight up, the ribs on that side stretched, **the near front hoof lifted by its own height**; his eyes on the enemy.
> - Frame 6: the elbow leads: the fist is still higher than the brow, but in front of it now; the waist begins to go down and forward.
> - Frame 7, **the blow**: the arm long, the fist at the height of the enemy's head, far out toward the lower right, the near front hoof coming down hard, the head thrust forward.
> - Frame 8: through and past it: the fist low beside the horse's shoulder, on the right side of the near foreleg, the body doubled over the withers.
> - Frame 9: the lowest: the fist swung on under the horse's chest line, the shoulder on that side down; the shield arm still up.
> - Frame 10: he heaves himself upright by the back; the fist trails up along the horse's shoulder.
> - Frame 11: the fist at the hip; the shield arm sinks.
> - Frame 12: nearly as frame 1.
>
> She does it otherwise: **with the wrist and the turn of the hips, not with weight**. Her fist goes up closer to her head, she is a block taller in frame 5, up on the tips of the far front hoof, and in
> frame 8 her arm is already bending again where his is still falling. Her long tail swings round with the blow, to the right.
>
> It must **not** look like: a man throwing a ball, a tennis serve, a level swing round the body, a dance, a cut with the arm on the right side of the picture, a rider waving a hat.

# The great blow

## The man: the blow with both hands

<!-- paint: art_source/gemini/centaur/male_heavy.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a blow with a great weapon swung in both hands**, a greatsword, a great axe or a maul, straight down, as one splits a trunk. He brings it up by standing up, and down by coming down: **the
> horse's forehand rises and falls with it, and that is where the terror of it is.** Both fists on one shaft, a hand's breadth apart, the right one above the left.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists together before the belly.
> - Frame 3: they rise before the chest, elbows bent; the horse gathers its hind legs under it.
> - Frame 4: the fists at the height of the brow; **both front hooves leave the ground**, barely.
> - Frame 5: **the top**: both arms up, the fists above and a little behind the crown of the head, the elbows beside the ears; the body stretched like a bow; the front hooves lifted as high as his hocks
> **and no higher**, folded; the whole weight on two bent hind legs.
> - Frame 6: it tips: the fists come over, still higher than the head, the belly draws in, the forelegs unfold.
> - Frame 7, **the blow**: both front hooves hit the ground together and both arms come down with them, long, the fists at the height of his own waist and far out toward the lower right, the back round,
> the head down between the arms.
> - Frame 8: the shock runs back through him: knees bent deep, the fists a hand lower, the rump thrown up, the tail straight up.
> - Frame 9: held there: he leans on it, breathing out.
> - Frame 10: he drags it free: the fists pulled back toward the horse's chest, the shoulders heaving.
> - Frame 11: upright, the fists at the belly.
> - Frame 12: nearly as frame 1.
>
> The whole of him must stay inside his cell in frame 5: he is drawn no smaller for it, only the cell's empty top is used.
>
> It must **not** look like: a proud rearing horse on its hind legs in a circus, a jump, a man chopping while the horse stands asleep under him, one hand letting go, a golf swing, a level sweep.

## The woman: the blow with both hands

<!-- paint: art_source/gemini/centaur/female_heavy.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_heavy.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a blow with a great weapon swung in both hands**, a greatsword, a great axe or a maul, straight down, as one splits a trunk. He brings it up by standing up, and down by coming down: **the
> horse's forehand rises and falls with it, and that is where the terror of it is.** Both fists on one shaft, a hand's breadth apart, the right one above the left.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists together before the belly.
> - Frame 3: they rise before the chest, elbows bent; the horse gathers its hind legs under it.
> - Frame 4: the fists at the height of the brow; **both front hooves leave the ground**, barely.
> - Frame 5: **the top**: both arms up, the fists above and a little behind the crown of the head, the elbows beside the ears; the body stretched like a bow; the front hooves lifted as high as his hocks
> **and no higher**, folded; the whole weight on two bent hind legs.
> - Frame 6: it tips: the fists come over, still higher than the head, the belly draws in, the forelegs unfold.
> - Frame 7, **the blow**: both front hooves hit the ground together and both arms come down with them, long, the fists at the height of his own waist and far out toward the lower right, the back round,
> the head down between the arms.
> - Frame 8: the shock runs back through him: knees bent deep, the fists a hand lower, the rump thrown up, the tail straight up.
> - Frame 9: held there: he leans on it, breathing out.
> - Frame 10: he drags it free: the fists pulled back toward the horse's chest, the shoulders heaving.
> - Frame 11: upright, the fists at the belly.
> - Frame 12: nearly as frame 1.
>
> The whole of him must stay inside his cell in frame 5: he is drawn no smaller for it, only the cell's empty top is used.
>
> She does it otherwise: **she has less weight and uses all of it**. She rises higher at the shoulders than he does (not at the hooves), her back more arched in frame 5, and in frames 7 and 8 she comes
> down so far that her brow is at the height of the horse's back; it takes her frames 9 and 10 to get her breath.
>
> It must **not** look like: a proud rearing horse on its hind legs in a circus, a jump, a man chopping while the horse stands asleep under him, one hand letting go, a golf swing, a level sweep.

# The throw

## The man: the throw

<!-- paint: art_source/gemini/centaur/male_throw.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a throw with the right hand**, a javelin, an axe or a knife: overhand, off the back leg, and over in a moment. The thing would be in the RIGHT hand, on the left side of the picture; the
> LEFT arm points at whom it is for.
>
> - Frame 1: the attached picture.
> - Frame 2: the right fist comes up to the shoulder, palm up, as if a shaft lay across it, pointing at the enemy; the left hand opens.
> - Frame 3: the left arm goes out toward the lower right, the open hand pointing, the fingers together; his eyes along it.
> - Frame 4: the right fist travels back past the ear, the elbow leading; the horse leans back onto its hocks.
> - Frame 5, the furthest back: the right arm long behind him, out to the left of the picture at the height of the head, the fist closed, the wrist bent back; the chest stretched open; the near front
> hoof off the ground.
> - Frame 6: the elbow comes forward first, high beside the head, the fist still behind it; the left arm begins to fold in to the ribs.
> - Frame 7, **the throw**: the arm whips over, long, toward the lower right, at the height of the brow, **the hand just opened**, the fingers pointing after what has gone; the near front hoof strikes
> the ground.
> - Frame 8: the arm falls on across the body to the horse's far shoulder, the back bent after it.
> - Frame 9: the lowest, the hand hanging open, one hind leg nearly straight.
> - Frame 10: he comes up out of it, looking.
> - Frame 11: the right hand goes to his hip, for another.
> - Frame 12: nearly as frame 1.
>
> It must **not** look like: a stone put from the shoulder, an underarm bowl, a man waving goodbye, a cut with a sword (the hand opens here), a throw with the hand on the right side of the picture.

## The woman: the throw

<!-- paint: art_source/gemini/centaur/female_throw.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_throw.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a throw with the right hand**, a javelin, an axe or a knife: overhand, off the back leg, and over in a moment. The thing would be in the RIGHT hand, on the left side of the picture; the
> LEFT arm points at whom it is for.
>
> - Frame 1: the attached picture.
> - Frame 2: the right fist comes up to the shoulder, palm up, as if a shaft lay across it, pointing at the enemy; the left hand opens.
> - Frame 3: the left arm goes out toward the lower right, the open hand pointing, the fingers together; his eyes along it.
> - Frame 4: the right fist travels back past the ear, the elbow leading; the horse leans back onto its hocks.
> - Frame 5, the furthest back: the right arm long behind him, out to the left of the picture at the height of the head, the fist closed, the wrist bent back; the chest stretched open; the near front
> hoof off the ground.
> - Frame 6: the elbow comes forward first, high beside the head, the fist still behind it; the left arm begins to fold in to the ribs.
> - Frame 7, **the throw**: the arm whips over, long, toward the lower right, at the height of the brow, **the hand just opened**, the fingers pointing after what has gone; the near front hoof strikes
> the ground.
> - Frame 8: the arm falls on across the body to the horse's far shoulder, the back bent after it.
> - Frame 9: the lowest, the hand hanging open, one hind leg nearly straight.
> - Frame 10: he comes up out of it, looking.
> - Frame 11: the right hand goes to his hip, for another.
> - Frame 12: nearly as frame 1.
>
> She does it otherwise: **like a whip**: her arm is loose and late: in frame 6 her elbow is already past her ear and her hand is still far behind; in frame 8 it has swung further across her than his.
> Her hips and shoulders wind up and unwind; her horse hardly stirs, but for the far front hoof, which taps the ground in frame 7.
>
> It must **not** look like: a stone put from the shoulder, an underarm bowl, a man waving goodbye, a cut with a sword (the hand opens here), a throw with the hand on the right side of the picture.

# The crossbow

## The man: the shot from a crossbow

<!-- paint: art_source/gemini/centaur/male_crossbow.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a shot with a crossbow, and the first half of winding it again.** Nothing could be less like his people's own bow: it is a machine, and he handles it as one. Both hands hold one straight
> stock: the RIGHT, on the left side of the picture, at the trigger; the LEFT, on the right side, under the fore-end, a forearm's length and a half ahead, on the same line.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists come up together before the belly, level.
> - Frame 3: at the height of the chest, the right elbow out.
> - Frame 4: **the stock goes to the cheek**: the right fist under the jaw, the left arm half bent ahead; the head tips over it, one eye shut. The line of the two fists points at the enemy, a little
> downward.
> - Frame 5: he breathes out and holds; the horse's four legs set; one finger of the right hand closes.
> - Frame 6, **the shot**: a hard short kick: both fists and the right shoulder driven back by two blocks, the head jolted up; nothing else.
> - Frame 7: he looks over it.
> - Frame 8: the fore-end drops: the left fist sinks toward the horse's chest, the right rises: the line of the two points steeply down.
> - Frame 9: **the near front hoof lifts and is set as if into a stirrup** at the end of that line; the back bends.
> - Frame 10: the right hand has let go and hauls something up along the line from the left fist to his own ribs, elbow high, teeth clenched.
> - Frame 11: hauled: he straightens, the hoof goes back to its place.
> - Frame 12: nearly as frame 1.
>
> It must **not** look like: a man with a rifle in a modern uniform, a bow being drawn, a man rowing, a spear thrust, a telescope.

## The woman: the shot from a crossbow

<!-- paint: art_source/gemini/centaur/female_crossbow.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_crossbow.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: a shot with a crossbow, and the first half of winding it again.** Nothing could be less like his people's own bow: it is a machine, and he handles it as one. Both hands hold one straight
> stock: the RIGHT, on the left side of the picture, at the trigger; the LEFT, on the right side, under the fore-end, a forearm's length and a half ahead, on the same line.
>
> - Frame 1: the attached picture.
> - Frame 2: both fists come up together before the belly, level.
> - Frame 3: at the height of the chest, the right elbow out.
> - Frame 4: **the stock goes to the cheek**: the right fist under the jaw, the left arm half bent ahead; the head tips over it, one eye shut. The line of the two fists points at the enemy, a little
> downward.
> - Frame 5: he breathes out and holds; the horse's four legs set; one finger of the right hand closes.
> - Frame 6, **the shot**: a hard short kick: both fists and the right shoulder driven back by two blocks, the head jolted up; nothing else.
> - Frame 7: he looks over it.
> - Frame 8: the fore-end drops: the left fist sinks toward the horse's chest, the right rises: the line of the two points steeply down.
> - Frame 9: **the near front hoof lifts and is set as if into a stirrup** at the end of that line; the back bends.
> - Frame 10: the right hand has let go and hauls something up along the line from the left fist to his own ribs, elbow high, teeth clenched.
> - Frame 11: hauled: he straightens, the hoof goes back to its place.
> - Frame 12: nearly as frame 1.
>
> She does it otherwise: **exactly, and with distaste**: she holds it a hand further from her face, her back straight as a post; the kick in frame 6 moves her shoulder and not her head; in frame 10 she
> hauls with both the arm and one long pull of the back, her lips pressed together.
>
> It must **not** look like: a man with a rifle in a modern uniform, a bow being drawn, a man rowing, a spear thrust, a telescope.

# The hooves

## The man: the hooves

<!-- paint: art_source/gemini/centaur/male_hooves.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create an image, 16:9. | grid: 4x3 | note: the right hand is the one on the left; no weapon is drawn -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: he strikes with the front hooves.** He has nothing in his hands and does not need anything. This is what a wild stallion does to a wolf: up, and down, the near hoof first, then the far
> one, like two hammers on one anvil. The arms only help him keep his balance: the fists closed and **empty**, not as if round anything.
>
> - Frame 1: the attached picture.
> - Frame 2: his head goes down, the fists clench; the weight slides back.
> - Frame 3: the hocks bend deep, the rump sinks; the forelegs grow light, the knees just bending.
> - Frame 4: **the forehand goes up**: both front hooves off the ground to the height of the hocks, folded tight; his arms go out sideways, elbows bent.
> - Frame 5: the highest: the near front hoof drawn up to the height of the horse's own chest, the knee pointing at the enemy; the far one a little lower; the man leaning back against it by as much as
> the horse leans up, never more than half upright.
> - Frame 6: **the near foreleg shoots out**, toward the lower right.
> - Frame 7, **the blow**: that leg long and straight, the hoof flat forward at the height of a man's ribs; the man thrown forward over it, fists at his flanks.
> - Frame 8: the near hoof going down, the far one already coming over the top of it, at the same height: the second hammer.
> - Frame 9: both down, the near one a hand ahead of the other, the knees giving, the rump flung up, the tail with it.
> - Frame 10: the near hoof scrapes once backward, a furrow's length.
> - Frame 11: the weight comes level; he tosses his head as a horse does.
> - Frame 12: nearly as frame 1.
>
> The hind hooves never leave their places. The body stays the size it is, and whole inside its cell in frame 5.
>
> It must **not** look like: a heraldic horse standing upright, a circus horse, a dancing dressage horse, a gallop, a jump over a fence, a kick with the HIND legs, a man boxing with his fists.

## The woman: the hooves

<!-- paint: art_source/gemini/centaur/female_hooves.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_hooves.png | prefix: Create an image, 16:9. | grid: 4x3 | note: after the man's: it attaches his for the timing -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture, in its plain grey linen undershirt, the same in every frame, its greys as they are
> there. The second attached picture is the same move by a man of her people: take from it **only the timing and where the hands are, frame for frame**, and nothing of his body.)
>
> [the crisp pixels above]
>
> [the centaur blow above]
>
> **The move: he strikes with the front hooves.** He has nothing in his hands and does not need anything. This is what a wild stallion does to a wolf: up, and down, the near hoof first, then the far
> one, like two hammers on one anvil. The arms only help him keep his balance: the fists closed and **empty**, not as if round anything.
>
> - Frame 1: the attached picture.
> - Frame 2: his head goes down, the fists clench; the weight slides back.
> - Frame 3: the hocks bend deep, the rump sinks; the forelegs grow light, the knees just bending.
> - Frame 4: **the forehand goes up**: both front hooves off the ground to the height of the hocks, folded tight; his arms go out sideways, elbows bent.
> - Frame 5: the highest: the near front hoof drawn up to the height of the horse's own chest, the knee pointing at the enemy; the far one a little lower; the man leaning back against it by as much as
> the horse leans up, never more than half upright.
> - Frame 6: **the near foreleg shoots out**, toward the lower right.
> - Frame 7, **the blow**: that leg long and straight, the hoof flat forward at the height of a man's ribs; the man thrown forward over it, fists at his flanks.
> - Frame 8: the near hoof going down, the far one already coming over the top of it, at the same height: the second hammer.
> - Frame 9: both down, the near one a hand ahead of the other, the knees giving, the rump flung up, the tail with it.
> - Frame 10: the near hoof scrapes once backward, a furrow's length.
> - Frame 11: the weight comes level; he tosses his head as a horse does.
> - Frame 12: nearly as frame 1.
>
> The hind hooves never leave their places. The body stays the size it is, and whole inside its cell in frame 5.
>
> She does it otherwise: **faster and with less rising**: the forelegs are longer, and she never lifts higher than she must: the hooves flick out from the knee, left, right, like a boxer's fists, in
> frames 6 to 8; her arms stay close to her ribs. In frame 10 she does not scrape: she steps lightly back into her place.
>
> It must **not** look like: a heraldic horse standing upright, a circus horse, a dancing dressage horse, a gallop, a jump over a fence, a kick with the HIND legs, a man boxing with his fists.
