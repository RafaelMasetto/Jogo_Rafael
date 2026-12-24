# The centaurs' own gear, and their deaths: Gemini prompts

The centaurs are in the game since 2026-12-23, wearing what was painted on the humans: helmets and hair as they are, and the chest pieces **cut off at the waist**, which leaves a bare line where a coat should fall over a horse's
shoulders. Here are those chest pieces painted for them, and the way they die (until then their legs give and they lie on their bellies).

**One piece a picture, on two figures only**, the man and the woman, so an art pixel is twelve picture pixels wide. Attached to each: the two green mannequins, and the same piece as the human man and woman wear it, so that it is the same piece.
**Here are the first two pieces and the two deaths.** Claude cuts them, and what they teach goes into the other seventeen pieces, which wait in `centaur_gear_2_prompts.md`, behind the map's pictures in the queue.

**The four are painted, and the two pieces are in the game** (2026-12-24): they came right at the first try, on the grid, not a block of the mannequins moved. To cut a piece: `python tools/cut_centaur_gear.py NAME` (look at `centaur/gear/cut/NAME_check.png`), then
`tools/import_centaurs.gd -- --only=top-NAME` (with `-` for `_`), which takes a painted piece in place of the lent one and fits it to the three moves, then `--import`. The deaths are cut (`tools/cut_centaur_sheets.py`), not in the game yet.

<!-- paint-style: centaur piece -->
> **The first attached picture redrawn exactly as it is**, pure white background: the same two figures in the same places and the same poses, block for
> block. They are mannequins of two centaurs, a man on the left and a woman on the right, flat silhouettes in two greens: bright green for the body,
> dark green for its outline and inner lines, seen three-quarters from above and facing the lower right.
>
> **Add only one thing, the same on both: the piece of armour or clothing described below.** The second attached picture shows that very piece on a
> human man and a human woman of this game: **from the neck to the waist take it exactly from there**: its colours, its marks, its wear, its sleeves,
> how close it sits. The centaurs' human halves are the same bodies at the same size. Copy nothing else from that picture: no head, no trousers, no
> boots, no legs.
>
> The woman's is made for her: narrower across the shoulders, shaped over the chest, drawn in at the waist, at most one block outside her green outline
> on either side.
>
> **True pixel art, perfectly crisp**: every block is one flat colour, all blocks are one size, **exactly the size of the mannequins' own**, on the same
> grid. No half blocks, no blur, no gradients, no shades between two colours, no texture finer than a block. A dark outline one block thick; three to
> five flat tones; the light from the upper left. Mail is a fine even checker of single grey blocks; scales are stepped rows of small rounded tiles;
> plate is broad smooth shapes with one bright highlight; leather is flat colour with a few creases; cloth is soft folds.
>
> Nothing on the piece is green: no green tint, reflection or rim, and no white outline round it. Where it covers a mannequin the green does not show
> through; everywhere else the mannequins stay exactly as they are: heads, hands, the horses' backs, barrels, legs and tails. Each one's RIGHT arm is
> the one on the LEFT side of the figure. No ground, no shadow, no text, no other figure, no saddle, no harness, no horse armour.

## The chest pieces

### 1. `chainmail`

<!-- paint: art_source/gemini/centaur/gear/chainmail.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/chainmail.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. | note: one of the first four: paint it before the rest -->
> [the centaur piece above]
>
> The thing to add, as it is worn by men: Chainmail, the hauberk of a sellsword who has worn it for years: a shirt of riveted iron rings from the
> shoulders to the middle of the thighs, split up the front of the skirt for striding, its **short sleeves ending just above the elbows**, the round
> neck close (no hood of mail). At this size the rings are a fine even texture of single pixels, dull steel grey on darker iron, never a smooth sheet, a
> cool blue-grey sheen on the shoulders and chest, darker where it bags at the waist. A plain **dark brown leather belt** with a square iron buckle; the
> hem and sleeve ends edged with **a row of brass rings, dulled and faintly green**; at the left hip a few rings broken and rust-brown. Professional. It
> must not look like scale, plate, a knitted jumper or shining silver.
>
> **Below the waist it is cut for a centaur**: where a man's would hang round his thighs, this one **opens at the front and at both sides into three
> broad flaps that lie on the horse's chest and over its two shoulders**, following their curve, their ends a hand's breadth below where the coat
> begins; the horse's back, barrel and legs stay bare. The near flap lies behind the near forearm and hand, never over them.

### 2. `gambeson`

<!-- paint: art_source/gemini/centaur/gear/gambeson.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/gambeson.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. | note: one of the first four: paint it before the rest -->
> [the centaur piece above]
>
> The thing to add, as it is worn by men: A gambeson, the padded coat every foot soldier owns: **undyed off-white linen, quilted in long upright
> lines**, thick and stiff, with **full sleeves to the wrist** and a low standing collar, closed down the front with a row of small cloth ties. Clean
> cream in the light, warm grey in its folds, a little grimed at the cuffs and the hem. Common, honest, well made. It must not look like a wool tunic
> (the quilting shows), a bathrobe or a modern jacket.
>
> **Below the waist it is cut for a centaur**: where a man's would hang round his thighs, this one **opens at the front and at both sides into three
> broad flaps that lie on the horse's chest and over its two shoulders**, following their curve, their ends a hand's breadth below where the coat
> begins; the horse's back, barrel and legs stay bare. The near flap lies behind the near forearm and hand, never over them.

## The deaths

Twelve frames of one move, 4 by 3, as their other moves (`centaur_prompts.md`); the shared text is that file's.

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

### The man falls

<!-- paint: art_source/gemini/centaur/male_death.png | attach: art_source/gemini/centaur/male_still_clean.png; art_source/gemini/centaur/male_hit.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: one of the first four. Look at the last frame: it stays on the field -->
> [the centaur sheet above]
>
> [the crisp pixels above]
>
> **The move: he is killed, and it does not lead back.** The second attached picture is how he takes a blow and holds: here he does not hold. It ends
> with him lying dead, and **the last frame stays on the battlefield for the rest of the fight**, so it matters most. No attacker, no weapon, no blood
> and no wound is drawn.
>
> He falls where he stands: the middle of his body stays over the same spot of the cell. In every frame he is whole in his cell, **at the size he has
> standing**: a lying horse is long, so he fills the cell's width and only the lower half of its height; if he would not fit, fold his legs more, never
> shrink him.
>
> Frame 1: as the attached still. Frame 2: **the blow**: his head thrown back, his arms jerked up, the horse's front legs locked. Frame 3: a hand
> clutched to his chest; the near front knee gives. Frame 4: both front knees buckle, the horse's chest drops, he pitches forward over it. Frame 5:
> **down on both front knees**, the rump still high, his arms hanging, his chin on his chest. Frame 6: the hind legs fold, the rump sinks to the left.
> Frame 7: the barrel meets the ground; the jolt goes up through him, his head snaps. Frame 8: the horse rolls onto its right side, toward us, the legs
> beginning to slide out toward the lower left. Frame 9: his human half falls after it, to the right, one arm flung out. Frame 10: his shoulder and head
> meet the ground at the right. Frame 11: the legs stretch and go slack, the tail settles. Frame 12: **dead**: the horse on its side with its back to
> the upper right, the four legs lying loose toward the lower left, crossed two and two, the hooves on the ground; the man stretched from its shoulders
> toward the right, on his side, his face to us, the eyes closed, one arm under him and one lying open, palm up. Nothing of him is upright any more.
>
> It must **not** look like: a sleeping horse with its legs tucked, a proud rearing horse, a man lying beside a horse, a horse on its back with its legs
> in the air, a creature with five legs, a body cut by the edge of its cell, a smaller figure in the last frames.

### The woman falls

<!-- paint: art_source/gemini/centaur/female_death.png | attach: art_source/gemini/centaur/female_still_clean.png; art_source/gemini/centaur/female_hit.png | prefix: Create a large, high-resolution image, 16:9. | grid: 4x3 | note: one of the first four. Look at the last frame: it stays on the field -->
> [the centaur sheet above]
>
> (This one is a **woman**: wherever the text says he or him, it is she. She wears the plain grey linen undershirt of the picture, the same in every
> frame; its greys are added to the colours.)
>
> [the crisp pixels above]
>
> **The move: she is killed, and it does not lead back.** The second attached picture is how he takes a blow and holds: here he does not hold. It ends
> with him lying dead, and **the last frame stays on the battlefield for the rest of the fight**, so it matters most. No attacker, no weapon, no blood
> and no wound is drawn.
>
> He falls where he stands: the middle of his body stays over the same spot of the cell. In every frame he is whole in his cell, **at the size he has
> standing**: a lying horse is long, so he fills the cell's width and only the lower half of its height; if he would not fit, fold his legs more, never
> shrink him.
>
> **She falls otherwise than he does**: he drops like a tower, she is caught in the middle of a turn. Frame 1: as the attached still. Frame 2: **the
> blow** takes her in the side: her body bends round it, her head goes to her shoulder. Frame 3: she tries to turn away to the left, the front hooves
> crossing. Frame 4: the crossed legs fail: the forehand drops toward the lower left, her arms reach out for balance. Frame 5: the hind legs run under
> her once, the hocks bent to the ground, the tail flung up. Frame 6: **she sits**, the rump down, the front legs still braced, looking up, for one
> frame almost at rest. Frame 7: the front legs slide forward; she sinks. Frame 8: the barrel is down, the legs folded beneath and to the side; her back
> is still straight. Frame 9: her head drops, her shoulders after it, forward along the horse's own shoulder. Frame 10: her arm slips down past the near
> front leg to the ground. Frame 11: the tail comes to rest in a curve round the hocks. Frame 12: **dead**: the horse lying on its belly and hip, the
> legs folded to the lower left, and she fallen forward and down over its near shoulder, her cheek on her outstretched arm on the ground, her face to
> us, the eyes closed. Low, folded, quiet; nothing of her is upright any more.
>
> It must **not** look like: the man's fall with another head, a sleeping foal, a proud rearing horse, a woman lying on a horse's back, a creature with
> five legs, a body cut by the edge of its cell, a smaller figure in the last frames.
