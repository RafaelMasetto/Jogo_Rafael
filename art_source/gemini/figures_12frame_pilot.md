# Pilot: 12-frame clips (the elf woman, bare)

The owner's plan (2026-12-17): every action clip in 10 to 12 frames instead of 6. Before writing a whole set that way,
this one sheet tests whether Gemini keeps 12 frames of one move coherent. Nothing here goes into the game yet: the bake
reads 6 by 5 sheets only, and learns the new layout once the pilot looks right.

**The layout**: 16:9, 6 columns by 4 rows, cells a little taller than on the 6-by-5 sheets. Each clip takes two rows,
read like a book: frames 1 to 6 on the first row, 7 to 12 on the second. This sheet holds two clips: the one-handed blow
(rows 1 and 2) and the two-handed chop (rows 3 and 4). Twelve columns would leave too narrow a cell for a weapon at full
reach.

**Save as**: `art_source/gemini/figures/pilot/elf_female_12.png` (outside her folder: the bake must not read it).
**Attach**: `refs/elf_female_bare.png` only.

**What to check** (paint it two or three times in new chats if needed; send Claude the best):
- 24 frames, 6 columns by 4 rows, on pure white, the same size of figure in every cell, her feet on one ground line in each row
- her face, skin, ears, build and grey top and briefs those of the reference, in every frame
- her chest toward the viewer in every frame: never her back or a shoulder blade
- rows 1 and 2: her left fist (on the RIGHT of the picture) bent in front of her chest in all twelve frames; her right fist
  travels guard, up, behind her head, over, forward, down, low, and back up, each frame a little further than the one before
- rows 3 and 4: her two fists together, touching, in every frame, as on one grip
- no frame repeats another except where asked, and no frame jumps: played in order, the twelve should read as one smooth move

**The prompt** (paste as it is):

> Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical
> game, of the figure in the attached picture: a tall, slender elf woman, bald, with long pointed ears swept back, pale
> ivory skin with a faint pink warmth, a narrow face with high cheekbones and large eyes, long thin arms and long legs,
> wearing only a plain dark grey cloth top and dark grey briefs; crisp pixel art with a dark outline. Take
> from the attached picture only, and exactly: her face, skin colour, ears, build, proportions and clothes: draw that elf
> and no one else. The sheet is exactly 6 columns and 4 rows of equal cells, one frame in each cell, the figure the same
> size in every cell, filling about four fifths of the cell's height, her feet on the same ground line in every cell of a
> row. In every frame she is seen as in the attached picture: a three-quarter view from slightly above, the body turned
> towards the lower right. Her body never turns around: in every frame her chest and belly face the viewer, only her arms
> reach toward the lower right; she never twists so far that her back or a shoulder blade shows, not even at the full
> reach of a blow, where she leans in and lunges instead of turning. The hands close on nothing, as if gripping. Which hand
> is which: she faces the viewer, so her RIGHT hand is the one on the LEFT side of the picture and her LEFT hand the one on
> the right side. The sheet holds two moves of twelve frames each, read like a book: frames 1 to 6 on the first row of the
> move, frames 7 to 12 on the row below. The motion is smooth and even: each frame moves only a little further than the one
> before it, like the frames of a film, never a jump.
>
> Rows 1 and 2: a one-handed overhead blow, for a weapon in her right hand and a shield on her left arm (neither is drawn).
> Her left arm is the guard arm: in all twelve frames its fist is held bent in front of her chest, on the right side of the
> picture, and it barely moves. Frame 1, guard: her right fist raised in front of her right shoulder, the elbow bent and
> low, as if holding a weapon upright and ready; knees bent, the weight even. Frame 2: the right fist rising to the height
> of her chin. Frame 3: the right fist beside her right ear, the elbow lifting out to the side. Frame 4: the right fist
> above her right shoulder, the elbow up beside her head, the weight starting onto her back foot. Frame 5: the right fist
> high above and behind her right shoulder, the elbow high, the weight on her back foot. Frame 6, the top of the wind-up:
> the right fist at its highest and furthest back, behind her head, her body coiled, her chest still toward the viewer.
> Frame 7: the right fist coming forward over the top of her head, her front foot starting to step forward. Frame 8: the
> right fist forward in front of her forehead, her front foot coming down. Frame 9: the right fist in front of her face,
> the arm reaching forward, the body leaning in. Frame 10, the blow: the right arm out long to the lower right at waist
> height, the body leaning in, the front knee bent, the weight on the front foot. Frame 11, the follow-through: the right
> fist low in front of her front thigh. Frame 12: the right fist rising back toward her chest, her weight even again, on
> the way back to the guard of frame 1.
>
> Rows 3 and 4: a two-handed overhead chop, for a heavy weapon gripped in both hands (not drawn). In all twelve frames her
> two fists are together, touching, one just above the other, as on one grip; they never part. Frame 1, guard: both fists
> low in front of her belly, the elbows bent, as if holding a heavy weapon upright in front of her; knees bent. Frame 2:
> both fists rising to the height of her chest. Frame 3: both fists beside her right shoulder. Frame 4: both fists above
> her right shoulder, beside her head. Frame 5: both fists high above her head, the arms raised, the weight on her back
> foot. Frame 6, the top: both fists high above and a little behind her head, her body stretched up, her chest still
> toward the viewer. Frame 7: both fists starting forward, above her forehead, her front foot starting to step. Frame 8:
> both fists in front of her face, the arms reaching forward. Frame 9: both fists at the height of her chest, out in front
> of her, the body leaning in. Frame 10, the blow: both fists low at the lower right at waist height, the arms long, the
> front knee bent, the weight on the front foot. Frame 11, the follow-through: both fists low beside her front knee.
> Frame 12: both fists rising back toward her belly, her weight even again, on the way back to the guard of frame 1.
>
> Keep the background pure white, nothing else drawn.

**If it fails** (fists drifting, frames jumping, the wrong arm): the other way is to keep the 6 key frames of the sheets as
they are and paint an *in-between* sheet for each: "the frame halfway between frames 1 and 2, then between 2 and 3...",
with the 6-frame sheet attached. Claude writes that prompt if the pilot shows it is needed.
