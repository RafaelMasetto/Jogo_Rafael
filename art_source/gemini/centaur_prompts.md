# The centaurs: their bodies, from Gemini

The owner, 2026-12-23: "write the centaur prompts and add them to the queue. But let's do it as crisp as possible. I want perfection." The
centaurs have been hired and fought with since milestone 7, still as the 20 by 20 drawing in code, and all of them men. Here are the man's and the woman's bare bodies: how they
stand, gallop and take a blow. Eight pictures, **in this order, one at a time where the queue says "waiting"**:

| | Picture | What |
|---|---|---|
| 1 | `centaur/male_still` | the man, one big picture: his design, once and for all |
| | *(Claude cleans it: `male_still_clean.png`)* | |
| 2, 3, 4 | `centaur/male_idle`, `male_gallop`, `male_hit` | twelve frames each, over the cleaned still |
| 5 | `centaur/female_still` | the woman, after the man's cleaned still |
| | *(Claude cleans it: `female_still_clean.png`)* | |
| 6, 7, 8 | `centaur/female_idle`, `female_gallop`, `female_hit` | twelve frames each |

## How they are kept crisp

What the earlier bodies taught (`bodies_prompts.md`): 24 frames on a sheet leave each art pixel about five picture pixels wide, a face becomes a smudge, and Gemini
shades between the pixels. So, for these:

1. **One big still first.** A figure alone on a square picture has art pixels about 28 picture pixels wide: nothing to smudge.
2. **The top half is not Gemini's to invent.** The still starts from the game's own human man (and woman), pixel for pixel, at the place and size where it belongs
   (`centaur/refs/`, 72 by 72 art pixels, each enlarged 28 times). Gemini paints only the horse. So a centaur is on the other peoples' scale, faces as they do, and
   **helmets and gloves made for them should sit on him as they are**.
3. **Claude cleans the still by hand** before anything is painted from it: read back onto its 72 by 72 grid, one colour a square, the in-between shades gone, the human half put back
   exactly as it was. That clean picture is what every sheet attaches. **This is why the sheets wait.**
4. **One move a sheet, 4 columns by 3 rows**: a third more room for each frame than the peoples' sheets give.
5. **Few colours, named.** Each sheet is cut and then held to the clean still's own colours, so no frame can drift.

**Sizes** (art pixels): the human man is 46 tall. The man centaur is **59** from hoof to crown, his horse's back 33 from the ground, a small sturdy horse; the woman 58. About 46
wide, on a tile of 32: wider than a man, as the wolves and boars are.

**His looks later**: the coat keeps to four tones of its own, so grey, black and chestnut coats can be made by changing those four; the hair, beards, clothes and gear are
painted on separately, as everybody's.

**If a still comes back wrong**, in the same chat: *"Keep the man exactly as he was in my picture, every square of him, and redraw only the horse"* (he was
redrawn); *"Every square of the picture one flat colour, all squares the same size, on one grid, no shades between them"* (it is soft); *"The hindquarters are further
from us than the chest: shorten the barrel and set the hind hooves a little higher in the picture than the front ones"* (it stands side-on).

<!-- paint-style: crisp pixels -->
> **How it is drawn, before anything else: true pixel art, perfectly crisp.** The whole picture is built from square blocks, all exactly the same size, all sitting on **one single
> grid**, as if a tiny picture had been enlarged without any smoothing. **Every block is one flat colour.** There are no half blocks, no blocks of another size, no
> slanted or curved edges finer than a block, no blur, no glow, no soft gradient, no anti-aliasing, no in-between shades where two colours meet, no texture inside a
> block, no compression smears. An edge goes from one colour to the next in one step. The outline is **one block thick, near black (#0e0202)**, unbroken round the
> whole figure, and inside it dark lines only where one part passes in front of another. Shading is **placed by hand in clean flat shapes of three or four tones**, the light from
> the upper left: no dithering, no speckle, no lone stray blocks. The only colours in the picture are these and nothing between them:
> skin #e9a985 lit, #be7a5e shade, #8b4f3e deep shade; coat #c9a873 lit, #a07f50 middle, #75583a shade, #4a3626 deep shade; dark legs, tail and back stripe
> #5b4a40 lit, #3a2d28 middle, #241a18 dark; hooves #8a8072 lit, #55504a shade; the outline #0e0202; the background pure white #ffffff.

<!-- paint-style: centaur horse -->
> **The horse's half** is no parade horse. It is a **small, tough, wild horse of the steppe**, the kind that lives on dead grass and wind: a **deep, round barrel**, a **broad chest**, a
> short strong back, a **heavy rounded rump** falling away to a low-set tail, **short, thick, honest legs** with big flat knees and hocks and **broad round hooves, dark and
> chipped, never shod**. The coat is **dun, the yellow-brown of dry grass and dust**, palest along the belly, and it carries the old wild markings: a **dark stripe one or two blocks
> wide from the small of the man's back along the whole spine into the tail**, all four legs **dark from the knee and the hock down**, and **two short dark bars across each upper leg**, no
> more. The **tail** is thick, dark and ragged, hanging to the hocks, blown a little away from the body so that its outline reads. There is **no horse's neck, no horse's head and no
> mane**: where a horse's neck would rise, the person rises. No saddle, no blanket, no harness, no reins. The underside is plain smooth coat.

<!-- paint-style: centaur stance -->
> **How it stands in the picture.** Three-quarter view from slightly above, the whole creature turned toward the **lower right**, exactly as the human half is: the horse's **chest is nearest
> to us**, at the lower right under the human waist, and the barrel runs back from it **up and to the left**, foreshortened, so the rump is further from us and drawn a little
> smaller and higher. We see the chest from the front, all of its **right flank** (the side on the LEFT of the picture), and the top of the back. The human waist grows
> out **exactly where the horse's neck would be**, above the front legs, never from the middle of the back. **Four legs, no more and no fewer**: the two right legs, nearer to us, drawn whole and in the lit tones; the
> two left legs beyond them, in the shaded tones, showing past them. The front hooves stand lower in the picture than the hind hooves, by about one hoof's height, because they are nearer.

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

## 1. The man: his still

<!-- paint: art_source/gemini/centaur/male_still.png | attach: art_source/gemini/centaur/refs/male_top_half.png | prefix: Edit the attached picture and give it back as a large, high-resolution image, square 1:1. | note: one big still. The man's top half must come back exactly as it is in the attachment -->
> The attached picture is **the finished top half of a figure** from my game: a man down to his waist, with his arms and fists, enlarged so that each of its pixels is a big square block. The rest of the picture is empty and
> white, and it is waiting for the rest of him: **he is a centaur. Paint the horse he grows out of.**
>
> **Keep the man exactly as he is**, every block of him: the same place in the picture, the same size, the same face, the same colours, the same arms. Do not redraw him, smooth him, move him, enlarge him or
> give him hair. Everything you add is made of **blocks of exactly the same size as his, on the same grid**, so that nobody could tell where the old picture ends and the new one begins.
>
> [the crisp pixels above]
>
> [the centaur horse above]
>
> [the centaur stance above]
>
> **Where man and horse meet** is what makes or breaks a centaur, so take care of it. His belly does not sit on the horse like a rider or a cork in a bottle: **his waist widens into the horse's
> shoulders**. The muscles of his flanks run down into the great muscles of its chest; the skin gives way to coat along a **ragged, uneven line just under his navel, lower in the middle, higher over the hips**, a few
> blocks of short dun hair climbing into the skin. No belt, no cloth, no straight line, no gap and no sudden step in the outline there. His fists hang beside the horse's shoulders, in front of them, unhidden.
>
> **Its size against him**: the horse's back is a little higher than half of the whole figure's height, so the legs and barrel together are only a little taller than the man's own half above them. From the fists to the
> tip of the tail the figure is about four fifths as wide as it is high. The front hooves stand near the lower edge of the picture, under the man; the rump and tail fill the empty left side; there is white
> all round, and nothing touches the picture's edge.
>
> **How he stands**: at rest and ready, as one who could be gone in a breath. All four hooves are on the ground, the right front one a little ahead; the near hind leg takes the weight, so the rump is a touch lower
> on that side. The tail lifts a little to the left, as if in a wind.
>
> It must **not** look like: a man riding a horse, a man glued to a horse's back, a horse with a man's head, a pony toy, a carousel horse, a tall thin-legged racehorse, a knight's armoured
> charger, a satyr or a faun with two legs, a creature with five legs, a side-on heraldic beast, a smooth painting with a pixel pattern over it.

## 2. The man: standing (12 frames)

<!-- paint: art_source/gemini/centaur/male_idle.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean the still -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> **The move: standing, alive.** A loop: frame 12 leads straight back into frame 1. It is a quiet move, seen for minutes on end, so everything in it is **small**: nothing moves further than two or three blocks from
> where it was, and **the four hooves never leave their places** in any of the twelve frames.
>
> Two breaths go through him, the man's and the horse's, not quite together. Frame 1: exactly the attached picture. Frames 2 and 3: the man's chest fills, his shoulders rise by one block; the horse's barrel begins to swell a
> little lower down. Frame 4: his chest at its fullest, his chin lifting a hair; the tail starts to swing to the left. Frames 5 and 6: his shoulders sinking again; the barrel at its roundest; the tail out to the left, its tip curling. Frame 7: the weight
> slides from the near hind leg to the far one, the rump tilting by one block; the fists open a little. Frame 8: the tail falls back, a shiver runs over the coat of the near shoulder (one lit patch moves two blocks to the right).
> Frames 9 and 10: a second, shallower breath, the shoulders up one block and held; the tail swinging a little to the right. Frame 11: the breath let go, the fists closing. Frame 12: almost the attached picture, the tail not quite home.
>
> It must **not** have: a step, a lifted hoof, a nodding or turning head, arms that swing, a body that slides across its cell, twelve copies of one frame.

## 3. The man: the gallop (12 frames)

<!-- paint: art_source/gemini/centaur/male_gallop.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean the still. Count the legs -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> **The move: a short, gathered, pounding gallop toward the lower right**, one full stride, a loop: frame 12 leads straight back into frame 1. He gallops **in place**: the man's waist stays over the same spot of every cell, and only rises and
> falls, never by more than four blocks. It is a heavy little horse at speed over rough ground: powerful, low, close to the earth, no floating.
>
> **The order of the hooves is a real horse's, and it is the whole of the move.** The *near* legs are his right ones (lighter, on the left side of the body as we see it), the *far* legs his left ones (darker).
>
> - Frame 1: the **far hind** hoof comes down, reaching far forward under the belly. It is the only hoof on the ground; the near hind follows it in the air, both front legs are folded, just opening.
> - Frame 2: the weight sinks onto the far hind leg, its hock bent deep, the rump at its lowest; the near hind and the far front reach for the ground.
> - Frame 3: the **near hind and the far front land together**; three hooves are on the ground. The body is level and low.
> - Frame 4: the body rolls forward over those two; the far hind hoof peels off behind; the near front leg begins to swing out ahead.
> - Frame 5: the far hind is in the air and folding; the near front leg is stretched long and straight toward the lower right, its hoof about to strike.
> - Frame 6: the **near front hoof lands** far ahead; the near hind and the far front are still down but leaning back beneath him, about to leave.
> - Frame 7: they leave. **All the weight is on the near front leg**, straight as a post; the rump is at its highest, both hind legs trailing behind, folding.
> - Frame 8: he vaults over that one leg; the far front folds up tight under the chest; both hind legs begin to swing forward.
> - Frame 9: the near front hoof tears itself off the ground behind the chest. Nothing else touches it.
> - Frame 10: **all four hooves are off the ground**, gathered together under the belly, all the legs folded. The highest frame, by three or four blocks and no more.
> - Frame 11: still in the air, sinking; the hind legs unfold and reach forward under the belly, the far one ahead.
> - Frame 12: the far hind hoof a block or two above the ground, about to strike as in frame 1; the front legs still folded.
>
> **The rump and the shoulders rock like a see-saw**: the rump low in frames 1 to 3, high in frames 6 to 8. The **tail streams out behind**, up and to the left, a beat late: it lifts in frames 7 to 10 and drops in frames 1 to 4.
>
> **The man rides his own storm and stays calm.** His upper body leans forward by a hand's breadth through the whole stride, tips back a little in frames 1 to 3 and forward in frames 6 to 8; his **elbows are bent and his fists held in front of
> his ribs**, moving by no more than two blocks, never pumping like a runner's; his head is still and level, his eyes on the lower right.
>
> It must **not** look like: a trot with the legs moving in crossed pairs, a rocking horse with the front legs out ahead and the hind legs out behind at once, a rearing or jumping horse, a spider with too many
> legs, a horse sliding on stiff legs, a man running.

## 4. The man: struck (12 frames)

<!-- paint: art_source/gemini/centaur/male_hit.png | attach: art_source/gemini/centaur/male_still_clean.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean the still -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> **The move: struck by a heavy blow from the lower right, and holding.** The blow lands on the man, and the horse beneath him pays for it. No attacker, no weapon, no blood and no wound is drawn.
>
> Frame 1: exactly the attached picture. Frame 2: **the blow lands**: his head snaps back toward the upper left, his chest is knocked in, his teeth bared; the horse has not moved yet, but its front legs have locked straight. Frame 3: his upper
> body is bent back over his own withers, both arms flung up and open to the height of his ribs. Frame 4: the shock reaches the horse: its weight is thrown onto the hocks, the rump sinks, **both front hooves come off the ground by a hoof's height**.
> Frame 5: the furthest point back: the hind legs bent deep and set wide, the front legs folded, the front hooves as high as his hocks and **no higher** (a stagger, not a rearing horse); the tail clamped down. Frame 6: he fights it: his head comes forward, his shoulders
> hunch, his fists close. Frame 7: the forehand coming down, the near front leg reaching for the ground. Frame 8: the **near front hoof strikes** the ground a little to the left of where it had stood; his body jolts forward over it. Frame 9: the far front hoof
> comes down beside it, the knees giving; his chin nearly on his chest. Frame 10: the horse heaves itself level, the rump rising; he shakes his head once. Frame 11: nearly upright, the front hooves stepping back to their places, his jaw set, glaring at the lower right. Frame 12: as
> frame 1.
>
> The hind hooves stay where they stand in frame 1 all through the move. The body must stay whole in its cell in frame 5, at the size it has in frame 1.
>
> It must **not** look like: a proud rearing horse on its hind legs, a fall, a death, a man thrown from a saddle, a jump, a dance.

## 5. The woman: her still

<!-- paint: art_source/gemini/centaur/female_still.png | attach: art_source/gemini/centaur/refs/female_top_half.png; art_source/gemini/centaur/male_still_clean.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, square 1:1. | note: her top half must come back exactly as it is in the first attachment -->
> The first attached picture is **the finished top half of a figure** from my game: a woman in a plain grey linen undershirt, down to her waist, with her arms and fists, enlarged so that each of its pixels is a big square block. The rest of
> the picture is empty and white, and it is waiting for the rest of her: **she is a centaur. Paint the horse she grows out of.** The second attached picture is a man of her people, finished: he shows **the art, the size of the blocks, the view, the colours, how person and
> horse are joined, and how large the horse is**. She is of his folk, and she is **not his horse with a woman put on it**: her horse's half is her own, as said below.
>
> **Keep the woman exactly as she is in the first picture**, every block of her: the same place, the same size, the same face, the same shirt, the same arms. Do not redraw her, smooth her, move her, enlarge her or give her hair. Everything
> you add is made of **blocks of exactly the same size as hers, on the same grid**.
>
> [the crisp pixels above]
>
> (The shirt keeps the greys it has in the picture.)
>
> [the centaur horse above]
>
> [the centaur stance above]
>
> **How her horse differs from the man's**: it is **leaner and quicker, a runner where he is a ram**. The barrel is as long as his but **a little shallower, tucked up toward the flank**; the chest narrower; the rump rounder and set a little higher; **the legs a little longer
> and finer**, still strong, with neat hard hooves. The dark stripe down her back is narrower. Her tail is **longer and fuller, falling nearly to the ground**, and it is carried away from her with a lift. Her horse's back is as high as his.
>
> **Where woman and horse meet**: the shirt ends at her waist, and just below its hem the skin of her hips gives way at once to short dun hair, along an uneven line; her waist **widens into the horse's shoulders** in one unbroken curve on both sides. No belt, no skirt, no straight line, no gap.
>
> **How she stands**: collected and alert, lighter on the ground than he is, the weight even on both hind legs, **the far front hoof just resting on its tip**. The other three hooves stand flat. The tail lifts to the left.
>
> It must **not** look like: a woman riding a horse, a fairy-tale pony or a unicorn, a white mare, a thin-legged show horse, the man of the second picture with another head, a creature with five legs, a side-on
> heraldic beast, a smooth painting with a pixel pattern over it.

## 6. The woman: standing (12 frames)

<!-- paint: art_source/gemini/centaur/female_idle.png | attach: art_source/gemini/centaur/female_still_clean.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean her still -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she. She wears the plain grey linen undershirt of the picture, the same in every frame.)
>
> [the crisp pixels above]
>
> (The shirt keeps the greys it has in the picture.)
>
> **The move: standing, alive.** A loop: frame 12 leads straight back into frame 1. A quiet move, so everything in it is **small**: nothing but the tail moves further than two or three blocks. **Three hooves never leave their places**; the fourth, the far front one, rests on its tip.
>
> She is listening. Frame 1: exactly the attached picture. Frames 2 and 3: a light breath, her shoulders up by one block, the horse's flank filling after it. Frame 4: her chin lifts and turns by one block toward the lower right, as if she had heard something. Frame 5: held; the tail goes still.
> Frame 6: the breath let out, her shoulders down. Frames 7 and 8: the far front hoof lifts two blocks from the ground, hangs, and is set back on its tip; the near shoulder dips by one block. Frame 9: the long tail sweeps out to the left. Frame 10: it swings back across the hocks. Frame 11:
> a second small breath, her fingers opening and closing. Frame 12: almost the attached picture, the tail still settling.
>
> It must **not** have: a step, a nodding head, arms that swing, a body that slides across its cell, twelve copies of one frame.

## 7. The woman: the gallop (12 frames)

<!-- paint: art_source/gemini/centaur/female_gallop.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/male_gallop.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean her still, and for his gallop -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she, the centaur of the FIRST attached picture. She wears its plain grey linen undershirt, the same in every frame.)
>
> [the crisp pixels above]
>
> (The shirt keeps the greys it has in the picture.)
>
> **The move: her gallop toward the lower right.** The second attached picture is the gallop of a man of her people, twelve frames of one stride. Take from it **only the order and the timing of the legs, frame for frame**: which hoof is on the ground, which is in
> the air, when the rump is high and when all four hooves leave the earth (frame 10). Take **nothing of his body**: every frame shows her, her leaner barrel, her longer legs, her fuller tail, her face, her shirt.
>
> For certainty, his stride is: frame 1 the far hind hoof lands; frame 3 the near hind and the far front land together; frame 6 the near front lands far ahead; frame 7 all the weight on it, the rump high; frame 9 it leaves the ground; frame 10 all four in the air, gathered under the
> belly; frame 12 the far hind about to land again. The near legs are her right ones, lighter, on the left of the body as we see it.
>
> **She runs otherwise than he does**: where he pounds, she **skims**. Her stride is longer and lower: the front legs reach a block or two further, the rump rocks less, and she rises by only two or three blocks in frame 10. Her upper body leans further into the
> wind than his and hardly tips at all; her elbows are bent and close to her ribs, her fists still; her head is low and level, eyes on the lower right. Her long tail streams out nearly flat behind her, up and to the left, rippling, never hidden behind the rump.
>
> She gallops **in place**: her waist stays over the same spot of every cell. A loop: frame 12 leads straight back into frame 1.
>
> It must **not** look like: the man's sheet with another head, a trot with the legs in crossed pairs, a rocking horse with all four legs stretched out at once, a jump over a fence, a creature with five legs, a woman running.

## 8. The woman: struck (12 frames)

<!-- paint: art_source/gemini/centaur/female_hit.png | attach: art_source/gemini/centaur/female_still_clean.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: waits for Claude to clean her still -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she. She wears the plain grey linen undershirt of the picture, the same in every frame.)
>
> [the crisp pixels above]
>
> (The shirt keeps the greys it has in the picture.)
>
> **The move: struck by a heavy blow from the lower right.** She does not take it standing like a wall: she **goes with it, sideways and back, and is set again before the next one**. No attacker, no weapon, no blood and no wound is drawn.
>
> Frame 1: exactly the attached picture. Frame 2: **the blow lands** on her shoulder: that shoulder is driven back, her head whips round after it toward the upper left, her eyes shut. Frame 3: her upper body bends back and to the left, one arm flung up across
> her face, the other out for balance. Frame 4: the front legs skip: **both front hooves leave the ground, barely**, and swing toward the left of the picture. Frame 5: the furthest point: the hind legs crouched, the hocks nearly under the belly, the front hooves a hoof's height in the air, the tail
> whipped out to the right. Frame 6: the front hooves come down three or four blocks to the left of their places, the far one first, the knees giving. Frame 7: the whole body low over all four bent legs, the lowest frame, her raised arm dropping. Frame 8: her head comes up, her eyes open, on the
> lower right at once. Frame 9: the horse pushes itself up out of the crouch. Frame 10: the near front hoof steps back to its place. Frame 11: the far front hoof after it, her fists closing, her teeth set. Frame 12: as frame 1.
>
> The hind hooves stay where they stand in frame 1 all through the move. The body stays whole in its cell, at the size it has in frame 1.
>
> It must **not** look like: a proud rearing horse, a fall, a death, a woman thrown from a saddle, a faint, a dance.

## Once they are in (Claude)

- **Clean each still**: the grid read back (72 by 72), the most common colour of each square taken, snapped to the colours named above, the human half laid back over it from `centaur/refs/`, saved 28 times
  enlarged as `<sex>_still_clean.png`: `python tools/clean_centaur_still.py male`. **The man's is done** (2026-12-23: he came back untouched at the first try).
- **Cut the sheets**: 4 by 3 cells, the waist's middle as the anchor (not the feet: they gallop), one scale for all three, held to the clean still's colours. `tools/cut_body_sheet.gd` knows only the 6 by 4 sheets of the two-legged and has to learn this.
- **A centaur set** in `Paperdoll`: a canvas wider than the peoples' 76, no legs or feet slots, the helmets' and gloves' layers taken from the humans' sets, moved to where the human half stands. Then the hair, then the chest pieces, which must be painted for them: a coat's skirts
  end on a horse's shoulders.
