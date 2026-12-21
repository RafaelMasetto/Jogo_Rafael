# The beasts' own actions: Gemini prompts (each monster's special moves animated)

The owner, 2026-12-21: "monsters have specific actions of their own. We need to give each monster their own animations for
such actions." Today every beast plays its plain bite (or gore, or spit) for all its actions. The battle already plays an
action's own clip when the figure has one (an action's `"motion"`, as the Shield shove plays its punch; else the plain
attack), so each special action gets a clip of its own, painted here, and its `"motion"` in the code (step 37, see
`docs/todo.md`).

| Action | Who | The clip (`motion`) |
|---|---|---|
| Hamstring (a slash at the legs: the target is slowed) | wolves, dire wolves | `hamstring` |
| Drag down (seize and haul down: off balance) | wargs, dire wolves | `drag_down` |
| Web (a net of silk thrown at the one beside it) | the spiders, the broodmother | `web` |
| Blinding spit (venom sprayed in the eyes) | the spitting spider | `blinding_spit` |
| Bowl over (a heave of the head: thrown back and down) | every boar | `bowl_over` |
| Headlong charge (the first blow after a run) | every boar | `charge` |
| Lock jaws (bite and hold: gripped) | the ant soldier, the ant queen | `lock_jaws` |

**The sheets.** Twelve frames a clip, like the gold ants' (played at half the time a frame), on white, the beast facing
right, read like a book. A sheet of **two** clips is 6 by 4 (rows 1-2 the first, rows 3-4 the second); a sheet of **one**
clip is 6 by 2. Every clip **starts and ends in the beast's standing pose**, and **its blow lands on frame 6 or 7**: the
battle decides the hit at the clip's middle. Saved as `art_source/gemini/beasts/actions/<look>.png`.

**One full prompt per kind, then variations** (as the red ant was the gold ant's sheet recoloured): the grey wolf's, the
black spider's and the brown boar's sheets are painted first; every other look of the kind attaches that kept sheet (the
moves, frame for frame) and its own animation sheet (the animal: its colours, marks and build). The wolf's sheet serves the
warg and the dire wolves too: their own sheets give the bigger bodies.

**Cut by `tools/cut_beast_sheet.gd`** once it learns the action sheets (step 37): each frame shrunk by the scale that
stands the clip's first frame as tall as the look's still, set where the still stands.

<!-- paint-style: action sheet -->

> Crisp pixel art for a 2D tactical game, exactly like the attached sheets: big square pixels, a dark outline, a few flat
> shades with hard edges, the light from the upper left. On a flat pure white background (#FFFFFF) and nothing else: a
> grid of equal cells, 6 columns, one frame in each, the beast the same size in every cell, filling about two thirds of
> its cell's width, seen exactly from the side and facing right, its feet on the same ground line in every cell of a row;
> no shadow, no ground, no text, no numbers, no grid lines. Each move has twelve frames, read like a book: frames 1 to 6
> on its first row, frames 7 to 12 on the row below. Every move **starts in frame 1 and ends in frame 12 standing still,
> exactly as in the first frame of the attached animal's sheet**, and its blow **lands on frame 6 or 7**. The motion is
> smooth and even: each frame moves only a little further than the one before it, like the frames of a film, never a
> jump, and no frame repeats another. The beast is exactly the same in every frame: the same size, the same build, the
> same colours and marks. Only the beast: no enemy, no person, no other animal is drawn; where it bites or strikes, it
> strikes the empty air in front of it, at the height of a man's leg or arm.
## The wolves: hamstring and drag down (6 by 4)

### `wolf_grey`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/wolf_grey.png | attach: art_source/gemini/beasts/wolf_grey.png | prefix: Create an image, 16:9. | note: the wolves' actions, the first: hamstring and drag down -->

> [the action sheet above]
>
> The beast is **exactly the wolf in the attached sheet**: a lean grey timber wolf, pale grey and cream under the jaw and
> belly, a darker saddle along the back, yellow eyes; the same size, build and colours. Use the attached sheet for the
> wolf and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve frames each.
>
> Rows 1 and 2: **hamstring**, a quick, low, cunning strike at the back of a man's leg. Frame 1: standing as in the
> attached sheet's first frame, ears forward. Frame 2: it drops low, the chest almost to the ground, ears flattening,
> the tail straight out behind. Frame 3: creeping forward low, the head lowered to knee height, the lips drawing back off
> the teeth. Frame 4: the back legs bunching under it. Frame 5: it **darts forward and low**, the body stretched long,
> the head turned a little sideways, the jaws opening. Frame 6: **the slash**: the jaws snap shut at the height of a
> man's knee, the head **twisting and ripping sideways** (the blow). Frame 7: it **wrenches its head back and away**, a
> few drops of red flying from its teeth. Frame 8: it **springs back** on its hind legs, the front feet leaving the ground.
> Frame 9: it lands, crouching low, already turned a little away. Frame 10: it circles back, low and watchful, lips still
> drawn back. Frame 11: rising, the ears coming up. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **drag down**, a heavy seizing leap that hauls a man to the ground. Frame 1: standing as in frame 1, the
> head lowered, hackles rising along the back. Frame 2: it crouches deep, the hackles up, the haunches gathered. Frame 3:
> it **leaps up and forward**, the front legs reaching, the jaws wide. Frame 4: at the top of the leap, the body almost
> upright, **the jaws clamping at a man's shoulder height**. Frame 5: still upright on its hind legs, its weight hanging
> from its clamped jaws, the front paws pressing down on the empty air. Frame 6: **it throws its weight back and down**,
> the head wrenching down and to the left, hauling (the blow). Frame 7: **dragging backward**, all four feet braced, the
> head low and twisting, the jaws still clamped. Frame 8: it shakes its head hard, side to side, as if worrying prey.
> Frame 9: it **lets go**, springing back. Frame 10: landing, crouched, the hackles still up. Frame 11: rising, the
> hackles settling. Frame 12: standing as in frame 1.

### The other wolves (each attaches the grey wolf's action sheet kept, then its own sheet)
<!-- paint: art_source/gemini/beasts/actions/wolf_black.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/wolf_black.png | prefix: Create an image, 16:9. | note: wolf_black: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a jet-black wolf, glossy blue-black, heavier in the chest, amber eyes**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_red.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/wolf_red.png | prefix: Create an image, 16:9. | note: wolf_red: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a red-brown wolf, fox-coloured back, dark brown saddle and tail tip, cream throat and legs, a narrow muzzle**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_scarred.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/wolf_scarred.png | prefix: Create an image, 16:9. | note: wolf_scarred: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a grey wolf covered in old wounds: red half-healed gashes on the shoulder and flank, a torn ear, patchy fur**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_mangy.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/wolf_mangy.png | prefix: Create an image, 16:9. | note: wolf_mangy: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a starved brown wolf with mange: thin, ribs showing, bald patches of grey skin, a ragged tail, head held low**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_brindled.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/wolf_brindled.png | prefix: Create an image, 16:9. | note: wolf_brindled: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a dark brown wolf with a brindled coat, black streaks over tawny brown, a dark mask over the eyes, pale legs**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/warg.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/warg.png | prefix: Create an image, 16:9. | note: warg: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a monstrous dark-grey warg, lean and bony, a bristling ridge of grey fur from neck to tail, long yellowed fangs, small pale eyes; bigger than a wolf**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/dire_wolf_scarred.png | prefix: Create an image, 16:9. | note: wolf_dire: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the rust dire wolf, scarred: a huge, heavy wolf with a shaggy mane, rust and soot fur, old scars; far bigger and heavier than the grey wolf**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_tawny.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/dire_wolf_tawny.png | prefix: Create an image, 16:9. | note: wolf_dire_tawny: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the tawny old dire wolf: huge, a grizzled tawny mane, a blind eye; far bigger and heavier than the grey wolf**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_pale.png | attach: art_source/gemini/beasts/actions/wolf_grey.png; art_source/gemini/beasts/dire_wolf_pale.png | prefix: Create an image, 16:9. | note: wolf_dire_pale: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the drag down), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the pale winter dire wolf: huge, pale grey-white with an iron-grey mane; far bigger and heavier than the grey wolf**. Keep its own size, build, colours and marks in every frame (a bigger
> beast fills more of its cell); its moves are the grey wolf's.

## The spiders: web (6 by 2) and the blinding spit (6 by 2)

### `spider_black`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/spider_black.png | attach: art_source/gemini/beasts/spider_black.png | prefix: Create an image, 16:9. | note: the spiders' web, the first -->

> [the action sheet above]
>
> The beast is **exactly the spider in the attached sheet**: a giant black widow-like spider, a glossy black round body
> on long black legs, a blood-red hourglass on the abdomen, red fangs; the same size, build and colours. Use the attached
> sheet for the spider and its pixel art; this sheet has **2 rows** of 6, one new move of twelve frames, in **tall cells**
> (the spider rears high).
>
> Rows 1 and 2: **web**, a net of sticky silk flung over the one beside it. Frame 1: standing as in the attached sheet's
> first frame. Frame 2: it **turns its abdomen forward**, curling it down and under its body so the spinnerets at its tip
> point ahead, the front legs rising. Frame 3: the abdomen pumps, **a white bead of silk** swelling at the spinnerets.
> Frame 4: it **rears up** on its back legs, the front four legs spread wide like a hand opening. Frame 5: a **thick white
> rope of silk** bursts from the spinnerets, shooting forward. Frame 6: **the web**: the rope blooms ahead of it into a
> **wide, open net** of white strands, round as a cast fishing net, at a man's height (the blow). Frame 7: the net
> spreads wider and starts to fall, the strands thin and sticky, a few loose threads trailing back to the spinnerets.
> Frame 8: the net sags down out of the frame's front edge; the spider pulls the last strand taut with a back leg.
> Frame 9: it bites the strand through, the thread snapping. Frame 10: it settles back down onto all eight legs, the
> abdomen uncurling. Frame 11: the front legs coming down, testing the ground. Frame 12: standing as in frame 1. The silk
> is **pure white with a faint grey shadow**, never green, never glowing.

### The other web spiders (each attaches the black spider's web sheet kept, then its own sheet)
<!-- paint: art_source/gemini/beasts/actions/spider_cave.png | attach: art_source/gemini/beasts/actions/spider_black.png; art_source/gemini/beasts/spider_cave.png | prefix: Create an image, 16:9. | note: spider_cave: the black spider's web, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the web), the same poses, the same white silk, in
> the same tall cells, 2 rows of 6. **Change only the spider**, to the one in the second attached sheet, exactly as it is
> there: **a blind pale cave spider, ghostly white and glassy, no eyes, long thin translucent legs, a small body; nothing green on it**. Keep its own size, build, colours and marks in every frame; its move is the black spider's.

<!-- paint: art_source/gemini/beasts/actions/spider_venom.png | attach: art_source/gemini/beasts/actions/spider_black.png; art_source/gemini/beasts/spider_venom.png | prefix: Create an image, 16:9. | note: spider_venom: the black spider's web, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the web), the same poses, the same white silk, in
> the same tall cells, 2 rows of 6. **Change only the spider**, to the one in the second attached sheet, exactly as it is
> there: **a red-and-black striped spider, a bulbous striped abdomen, striped legs, dripping fangs**. Keep its own size, build, colours and marks in every frame; its move is the black spider's.

<!-- paint: art_source/gemini/beasts/actions/spider_skullback.png | attach: art_source/gemini/beasts/actions/spider_black.png; art_source/gemini/beasts/spider_skullback.png | prefix: Create an image, 16:9. | note: spider_skullback: the black spider's web, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the web), the same poses, the same white silk, in
> the same tall cells, 2 rows of 6. **Change only the spider**, to the one in the second attached sheet, exactly as it is
> there: **the broodmother: a big brown hairy spider, thick hairy legs, a pale skull-shaped pattern on its round abdomen, many black eyes; bigger than the others**. Keep its own size, build, colours and marks in every frame; its move is the black spider's.

### `spider_spitting`: the blinding spit (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/spider_spitting.png | attach: art_source/gemini/beasts/spider_spitting.png | prefix: Create an image, 16:9. | note: the spitting spider's blinding spit -->

> [the action sheet above]
>
> The beast is **exactly the spider in the attached sheet**: the spitting spider, bone-white on long legs with black
> bands, its swollen abdomen showing **yellow-green venom sacs** through the skin, a green thread of venom at its fangs;
> the same size, build and colours. Use the attached sheet for the spider and its pixel art; this sheet has **2 rows** of
> 6, one new move of twelve frames, in tall cells. Its plain spit (in the attached sheet) is one glob lobbed far; this is
> different: **a wide, hissing spray aimed at the eyes, close in**.
>
> Rows 1 and 2: **blinding spit**. Frame 1: standing as in the attached sheet's first frame. Frame 2: it lowers its front,
> the fangs spreading apart. Frame 3: the venom sacs **swell and glow brighter yellow-green** through the skin. Frame 4:
> it **rears up high** on its back legs, the front legs raised, the head tilting up to a man's face height. Frame 5: the
> abdomen **clenches**, the sacs squeezing, the fangs gaping. Frame 6: **the spray** (the blow): a **wide fan of fine
> yellow-green droplets** bursts from its fangs straight ahead, spreading like a sneeze, a mist rather than a glob. Frame 7:
> the spray thins, the last droplets flying, a few drops dripping from the fangs. Frame 8: it shakes its head, flinging
> the last drops. Frame 9: it drops back down onto its front legs. Frame 10: the sacs shrink back, duller. Frame 11:
> settling, the fangs closing. Frame 12: standing as in frame 1. The venom is **yellow-green and wet**, never a glowing
> magic beam.

## The boars: bowl over and the charge (6 by 4)

### `boar_brown`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_brown.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the boars' actions, the first: bowl over and the charge -->

> [the action sheet above]
>
> The beast is **exactly the wild boar in the attached sheet**, the same size, build, bristles, tusks and colours. Use
> the attached sheet for the boar and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve frames.
>
> Rows 1 and 2: **bowl over**, a heave of the head and shoulders that throws a man back off his feet. Frame 1: standing
> as in the attached sheet's first frame. Frame 2: it lowers its head, **the snout almost to the ground**, the bristles
> along its spine rising. Frame 3: it paws the ground once with a front hoof, a puff of dirt. Frame 4: it lunges forward
> **low**, head down, the shoulders driving. Frame 5: the snout and tusks **scoop in under** at a man's knee height.
> Frame 6: **the heave** (the blow): the head and the whole front of its body **jerk up and forward**, the tusks sweeping
> high, the front hooves leaving the ground. Frame 7: the head at its highest, the neck stretched up, a shower of dirt
> thrown up ahead. Frame 8: it comes down on its front hooves, heavily. Frame 9: it shakes its head, snorting, spittle
> flying. Frame 10: it backs a step, head low and swinging. Frame 11: settling, the bristles lying down. Frame 12: standing
> as in frame 1.
>
> Rows 3 and 4: **the charge**, the end of a headlong run, the blow it lands as it arrives. Frame 1: standing as in frame
> 1, head low. Frame 2: it springs forward into a gallop, ears flat, the tail up straight. Frame 3: the gallop, all four
> hooves gathered under it. Frame 4: the gallop, legs stretched out, **head down like a ram**, dirt kicked up behind.
> Frame 5: the last stride, the whole weight thrown behind the head. Frame 6: **the impact** (the blow): the head drives
> into the empty air ahead at a man's thigh height, the tusks **ripping upward**, the body jolting to a stop, the back
> legs skidding forward under it. Frame 7: the tusks rip up and to the side, the head twisting. Frame 8: it rebounds a
> little, back on its haunches. Frame 9: it shakes its head hard. Frame 10: it backs off a step, snorting, steam from the
> snout. Frame 11: the head coming up. Frame 12: standing as in frame 1.

### The other boars (each attaches the brown boar's action sheet kept, then its own sheet)
<!-- paint: art_source/gemini/beasts/actions/boar_black.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_black.png | prefix: Create an image, 16:9. | note: boar_black: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a black wild boar, coarse black bristles**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_grizzled.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_grizzled.png | prefix: Create an image, 16:9. | note: boar_grizzled: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a grizzled old boar, grey-flecked bristles, scarred snout**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_red.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_red.png | prefix: Create an image, 16:9. | note: boar_red: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a red-brown wild boar, rusty bristles**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_great.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_great.png | prefix: Create an image, 16:9. | note: boar_great: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the great boar, the sounder's leader: far bigger and heavier, a hump of muscle on the shoulders, great curling tusks**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_great_black.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_great_black.png | prefix: Create an image, 16:9. | note: boar_great_black: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the great black boar: far bigger and heavier, black, a hump of muscle on the shoulders, great curling tusks**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_razorback.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_razorback.png | prefix: Create an image, 16:9. | note: boar_razorback: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the razorback: huge, a razor-edged ridge of bristles along its back, long blade-like tusks**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_white.png | attach: art_source/gemini/beasts/actions/boar_brown.png; art_source/gemini/beasts/boar_white.png | prefix: Create an image, 16:9. | note: boar_white: the brown boar's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **the white razorback: huge and pale, a razor ridge along its back, long blade-like tusks**. Keep its own size, build, colours and marks in every frame (a bigger beast
> fills more of its cell); its moves are the brown boar's.

## The ant soldier and queen: lock jaws (6 by 2)

<!-- paint: art_source/gemini/beasts/actions/ant_soldier.png | attach: art_source/gemini/beasts/ant_soldier3_b.jpeg; art_source/gemini/beasts/ant_soldier_design.jpeg | prefix: Create an image, 16:9. | note: the ant soldier's lock jaws -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant soldier in the attached pictures**: near-black brown, a square helmet of a head
> with a ridge across it, red eyes, great hooked mandibles with teeth along their inner edges; the same size, build and
> colours as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames. Its plain bite (in
> the first attached sheet) snaps and lets go; this one **seizes and holds**.
>
> Rows 1 and 2: **lock jaws**. Frame 1: standing as in the first attached sheet's first frame. Frame 2: it sinks low, the
> great jaws **opening wide**, wider than its head. Frame 3: it creeps forward, the feelers pointing ahead. Frame 4: it
> lunges, the body driving forward behind the head. Frame 5: the jaws **slam shut** at a man's leg height, crossing deep.
> Frame 6: **locked** (the blow): the jaws clamped, **the whole body braced back** against the pull, every leg dug in.
> Frame 7: it **wrenches its head down**, still clamped. Frame 8: it **wrenches up**, the front legs lifting off the ground.
> Frame 9: it holds, straining, trembling. Frame 10: still holding, the gaster lifting behind for balance. Frame 11: the
> jaws still clamped, the body settling low to hold on. Frame 12: as frame 1, but **the jaws still closed**: it does not
> let go.

<!-- paint: art_source/gemini/beasts/actions/ant_queen.png | attach: art_source/gemini/beasts/ant_queen3_b.jpeg; art_source/gemini/beasts/ant_queen_design.jpeg | prefix: Create an image, 16:9. | note: the ant queen's lock jaws -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant queen in the attached pictures**: her enormous gaster hooped in deep gold and dark
> brown, lying on the ground, a small bronze front with torn wing stumps, a small gilded head; the same size, build and
> colours as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames, in cells as wide
> as hers. Too heavy to lunge, **she draws her prey in**.
>
> Rows 1 and 2: **lock jaws**. Frame 1: resting as in the first attached sheet's first frame. Frame 2: her feelers sweep
> forward and touch the air ahead. Frame 3: the front of her body **rears up** on her front legs, the gaster pressing down.
> Frame 4: the small head lunges forward and down, the short jaws wide. Frame 5: the jaws **clamp shut** at a man's leg
> height. Frame 6: **locked** (the blow): she **heaves backward**, her front legs dragging, pulling toward her gaster.
> Frame 7: she pulls again, the gaster rocking back. Frame 8: the wing stumps lift and quiver with the effort. Frame 9: she
> holds, her head low, the jaws clamped. Frame 10: a shudder runs through the gaster, gold dust shaken loose. Frame 11:
> settling, still holding. Frame 12: resting as in frame 1, **the jaws still closed**.