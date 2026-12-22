# The beasts' own actions: Gemini prompts (each monster's kit animated)

The owner, 2026-12-21: "monsters have specific actions of their own. We need to give each monster their own animations for
such actions" (step 37). Then the same day, step 38 (`docs/monster_kits.md`, approved as written): every beast gets three
actions no other monster has, and a stronger one of a kind does other things, not the weaker one's harder. **This file was
rewritten for those kits** (the first version painted Lock jaws for the queen, Hamstring and Drag down for the dire wolves,
Web for the broodmother and Bowl over for the great boars, all gone from them now; none of it had been painted).

The battle plays an action's own clip when the figure has one (the action's `"motion"`, as the Shield shove plays its
punch; else the plain attack). Actions that only move the beast play its walk or run, and get no sheet here: the wolf's
**Circle the prey** and the spitting spider's **Scuttle back**.

| Kind | Its actions with a clip (`motion`) | Sheets |
|---|---|---|
| Wolf (six looks) | Hamstring (`hamstring`), Harry (`harry`) | A |
| Warg | Drag down (`drag_down`), Lunge (`lunge`); Call the hunt (`call_the_hunt`) | A, B |
| Dire wolf (three looks) | Bone-breaker (`bone_breaker`), Shake and fling (`shake_and_fling`); Dread howl (`dread_howl`) | A, B |
| Giant spider (black, cave, red-striped) | Web (`web`), Pounce (`pounce`); Reel in (`reel_in`) | A, B |
| Spitting spider | Blinding spit (`blinding_spit`), Acid spatter (`acid_spatter`) | A |
| Spider broodmother | Spawn spiderlings (`spawn`), Cocoon (`cocoon`); Silk the ground (`silk_the_ground`) | A, B |
| Spiderling (new) | its idle, scurry, bite and death (a creature of its own) | design, A, B |
| Wild boar (four looks) | Bowl over (`bowl_over`), Charge (`charge`); Toss (`toss`) | A, B |
| Great boar (two looks) | Trample (`trample`), Shoulder barge (`shoulder_barge`); Stand at bay (`stand_at_bay`) | A, B |
| Razorback (two looks) | Razor sweep (`razor_sweep`), Gouging run (`gouging_run`); Shake it off (`shake_it_off`) | A, B |
| Gold ant (gold, red) | Formic spray (`formic_spray`), Haul away (`haul_away`); Burrow (`burrow`) | A, B |
| Gold-ant soldier | Lock jaws (`lock_jaws`), Crushing hold (`crushing_hold`); Shield the brood (`shield_the_brood`) | A, B |
| Gold-ant queen | Rally scent (`rally_scent`), Call the brood (`call_the_brood`); Mark for the brood (`mark_for_the_brood`) | A, B |

**The sheets.** Twelve frames a clip, like the gold ants' (played at half the time a frame), on white, the beast facing
right, read like a book. **Sheet A** holds two clips, 6 by 4 (rows 1-2 the first, rows 3-4 the second); **sheet B** holds
one, 6 by 2. Every clip **starts and ends in the beast's standing pose**, and **its blow lands on frame 6** (the battle
decides the hit at the clip's middle). **Burrow** is the one exception: frames 1-6 dig in (played where the ant was),
frames 7-12 come up (played where it comes up). A beast that leaps, runs or hauls **stays in its own cell**: the game
moves it across the tiles. Saved as `art_source/gemini/beasts/actions/<look>_a.png` and `<look>_b.png`.

**One full prompt per kind, then variations** (as the red ant was the gold ant's sheet recoloured): the first look of each
kind is painted from its own animation sheet; every other look of the kind attaches **that kept action sheet** (the moves,
frame for frame) and **its own animation sheet** (the animal). A kind never attaches another kind's action sheet: the
warg is no longer the grey wolf's variation, nor the broodmother the black spider's (CLAUDE.md: Gemini copies the body and
the poses of whatever it is given).

**Cut by `tools/cut_beast_actions.gd`** (step 37b), its rows found by where the beasts are, the whole sheet shrunk by the
scale that stands its first frame as tall as the look's still, a leap kept in the air; then baked by
`tools/import_beast_animations.gd`. The commands used:

| Sheet | Arguments after `--` |
|---|---|
| the wolves (black, red, scarred, mangy, brindled) | `.../actions/wolf_black_a.jpeg wolf_black hamstring,harry` |
| warg | `.../actions/warg_a.jpeg warg drag_down,lunge`; `warg_b.jpeg warg call_the_hunt silk=call_the_hunt scale=0.322` |
| dire wolves (rust, tawny; pale B) | `.../actions/wolf_dire_a.jpeg wolf_dire bone_breaker,shake_and_fling`; `wolf_dire_b.jpeg wolf_dire dread_howl silk=dread_howl scale=0.429` |
| black spider | `.../actions/spider_black_a.jpeg spider_black web,pounce rows=1,2,4,5 silk=web like=attack`; `spider_black_b.jpeg spider_black reel_in silk=reel_in like=attack` |
| spitting spider | `.../actions/spider_spitting_a.jpeg spider_spitting blinding_spit,acid_spatter silk=acid_spatter` |
| grey wolf | `.../actions/wolf_grey_a2.jpeg wolf_grey hamstring,harry tone=yes` |
| pale dire wolf A | `.../actions/wolf_dire_pale_a2.jpeg wolf_dire_pale bone_breaker,shake_and_fling scale=0.2145 stance=bone_breaker` |
| cave spider | `.../actions/spider_cave_a.jpeg spider_cave web,pounce silk=web,pounce solid=web,pounce like=attack`; `spider_cave_b.jpeg spider_cave reel_in silk=reel_in solid=reel_in like=attack` |
| venom spider | `.../actions/spider_venom_a.jpeg spider_venom web,pounce silk=web like=attack`; `spider_venom_b.jpeg spider_venom reel_in silk=reel_in like=attack` |
| broodmother | `.../actions/spider_skullback_a.jpeg spider_skullback spawn,cocoon silk=spawn,cocoon solid=spawn`; `spider_skullback_b.jpeg spider_skullback silk_the_ground silk=silk_the_ground solid=silk_the_ground` |
| wild boars (all four) | `.../actions/boar_brown_a.jpeg boar_brown bowl_over,charge silk=bowl_over,charge`; `boar_brown_b.jpeg boar_brown toss silk=toss` |
| great boar, razorback | `.../actions/boar_great_a.jpeg boar_great trample,shoulder_barge silk=trample,shoulder_barge` (the black one the same); `boar_great_b.jpeg boar_great stand_at_bay silk=stand_at_bay`; `boar_razorback_a.jpeg boar_razorback razor_sweep,gouging_run silk=razor_sweep,gouging_run`; `boar_razorback_b.jpeg boar_razorback shake_it_off silk=shake_it_off scale=0.466` |
| gold ant, soldier, queen | `.../actions/ant_gold_a.jpeg ant_gold formic_spray,haul_away silk=formic_spray`; `ant_soldier_a.jpeg ant_soldier lock_jaws,crushing_hold`; `ant_queen_a.jpeg ant_queen rally_scent,call_the_brood silk=rally_scent,call_the_brood`; the red ant as the gold one |
| the ants' B | `.../actions/ant_gold_b.jpeg ant_gold burrow silk=burrow` (the red one the same); `ant_soldier_b.jpeg ant_soldier shield_the_brood`; `ant_queen_b.jpeg ant_queen mark_for_the_brood silk=mark_for_the_brood scale=0.37` |
| white razorback | `.../actions/boar_white_a.jpeg boar_white razor_sweep,gouging_run silk=razor_sweep,gouging_run solid=razor_sweep,gouging_run`; `boar_white_b.jpeg boar_white shake_it_off silk=shake_it_off solid=shake_it_off scale=0.465` |

**The last batch** (2026-12-21, at night): the red ant and the white razorback (A, B), the black great boar's B, the gold ant's, the
soldier's and the queen's B: **the set is complete**, every sheet cut and baked. The queen's gaster reached into the next cell
in two frames: the cutter now cuts a row apart at the gaps between the beasts.

**The second batch** (2026-12-21, in the evening): twenty-four more sheets, all cut and baked. **Both repaints hold**: the grey wolf
(its coat came a little mauve: the cutter's `tone` shifts its greys to its own sheet's) and the pale dire wolf's A (ivory
again; its first frame's ears are cut off at the sheet's top, so the clip's last frame, the same stance, stands in). The cave and the
venom spiders (A, B; the venom one's A carries the black spider's red squiggle on its head, copied from the attached sheet, where
its own has a red diamond: hardly seen at the game's size), the broodmother (A, B), the four wild boars (A, B),
the great boar (A, B), the black one's A, the razorback (A, B), and the gold ant's, the soldier's and the queen's A. **The spiderling's sheets A and B hold** (its own animal, the
death curling up) and wait for step 38d, which brings the creature into the game (`tools/cut_beast_sheet.gd`). The shared text
now keeps the ears inside the sheet and the first sheet's marks out of a variation.

**The first batch** (2026-12-21). **In the game: the black, red, scarred, mangy and brindled wolves, the warg (A, B),
the rust and the tawny dire wolves (A, B), the pale one's howl (B), the black spider (A, B) and the spitting spider**, each its
own animal, the blow on frame 6 (the brindled and the scarred wolves a little paler than their own sheets: worth a look in
play). **The pale dire wolf's sheet A is to repaint** (`wolf_dire_pale_a2`, below): its moves are right, but its coat came a
cold blue-white, not its own ivory, and so white that it cuts away with the background. The black spider came with a row too many (six copies of its stance,
row 3, left out). **The grey wolf's moves hold, but not its animal**: paler and greyer than its own sheet, the dark
outline thin, so it would change its coat whenever it hamstrings; not cut, **its repaint is below** (`wolf_grey_a2`). Its
first sheet still gives the other wolves their moves. **The spiderling's design holds**: long legs, fuzzy, the thread and
the torn silk; its abdomen came as a big pale egg, not a small pea, and without the smudge: kept, it reads at once as a
hatchling unlike every other spider, and its text now says so. The shared text below learned from these: the rows counted
and evenly spaced, the outline and the colours held to the animal's own sheet.

<!-- paint-style: action sheet -->

> Crisp pixel art for a 2D tactical game, exactly like the attached sheets: big square pixels, a dark outline, a few flat
> shades with hard edges, the light from the upper left. On a flat pure white background (#FFFFFF) and nothing else: a
> grid of equal cells, 6 columns, one frame in each, the beast the same size in every cell, filling about two thirds of
> its cell's width, seen exactly from the side and facing right, its feet on the same ground line in every cell of a row;
> no shadow, no ground, no text, no numbers, no grid lines. Each move has twelve frames, read like a book: frames 1 to 6
> on its first row, frames 7 to 12 on the row below. Every move **starts in frame 1 and ends in frame 12 standing still,
> exactly as in the first frame of the attached animal's sheet**, and its blow **lands on frame 6**. The motion is smooth
> and even: each frame moves only a little further than the one before it, like the frames of a film, never a jump, and
> no frame repeats another. The beast **stays inside its own cell** in every frame, even when it leaps or runs: it moves in
> place, as on a treadmill, and never crosses into the next cell. The beast is exactly the same in every frame: the same
> size, the same build, the same colours and marks. **It is the animal of its own attached sheet, pixel for pixel in
> style**: the same depth of colour, never paler, greyer or softer, and the same **thick near-black outline**, unbroken all
> round it. The sheet has **exactly as many rows as said below, not one more**, evenly spaced from the top to the bottom, with
> clear white above the highest ear, leg or tail of every row: nothing is cut off. When the first attached sheet shows
> another animal, only its moves are taken: **none of that animal's marks** (a stripe, a scar, a pattern on the head).
> Only the beast: no enemy, no person, no other animal is drawn (unless
> the move says so); where it bites or strikes, it strikes the empty air in front of it, at the height the move gives. No
> motion lines, no sound lines, no glow, no magic sparkles.

## The wolves: hamstring and harry (sheet A)

*The wolf is the harrier: it cripples, nips and backs off.*

### `wolf_grey`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/wolf_grey_a.png | attach: art_source/gemini/beasts/wolf_grey.png | prefix: Create an image, 16:9. | note: the wolves' actions, the first: hamstring and harry -->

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
> Rows 3 and 4: **harry**, a quick nip and an instant leap back out of reach, a wolf testing its prey. It is **light and
> fast**, never a full lunge, and the bite is **high, at a man's thigh**, not at his knee. Frame 1: standing as in frame 1.
> Frame 2: it weaves a little, the head low and cocked, the eyes fixed ahead, the tail half raised. Frame 3: a quick
> short step in, the weight shifting onto the front legs. Frame 4: it **darts its head in**, the neck stretched long, the
> body staying back. Frame 5: the jaws open wide at a man's thigh height. Frame 6: **the nip** (the blow): the jaws snap
> shut, a short sharp bite, the ears flat. Frame 7: **already twisting away**, the head jerking back over its shoulder.
> Frame 8: it **springs backward** off its front legs, the body turning half away, the tail low. Frame 9: all four feet
> off the ground in the back-leap. Frame 10: landing, crouched, the lips curled in a snarl. Frame 11: panting, the tongue
> out, the eyes still on its prey. Frame 12: standing as in frame 1.

### `wolf_grey`, the repaint (its first sheet for the moves, its own sheet for the animal)

<!-- paint: art_source/gemini/beasts/actions/wolf_grey_a2.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.jpeg; art_source/gemini/beasts/wolf_grey.png | prefix: Create an image, 16:9. | note: the grey wolf again: the same moves, but in its own coat and outline -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **The first attached sheet is right in its moves but wrong in its
> animal**: its wolf is too pale, too plain grey, too soft, its outline too thin. **Take the wolf itself only from the
> second attached sheet**, exactly as it is there: a lean timber wolf of **warm, brownish mid-grey**, a **much darker,
> almost purple-black saddle** along the back and up the neck, dark ear tips, **warm cream** on the muzzle, the throat, the
> belly, the front of the near legs and the tail's tip, the far legs in dark brown shade, small yellow eyes, a long narrow
> muzzle; and round all of it a **thick, near-black outline, two big pixels wide**, unbroken along the back, the legs and
> the tail. The same big square pixels as the second sheet, the same few flat shades: no soft fur texture, no fine grey
> hairs. Laid beside the second attached sheet, no one could tell the two wolves apart.

### The other wolves (each attaches the grey wolf's sheet A kept, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/wolf_black_a.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.png; art_source/gemini/beasts/wolf_black.png | prefix: Create an image, 16:9. | note: wolf_black: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a jet-black wolf, glossy blue-black, heavier in the chest, amber eyes**. Keep its own
> size, build, colours and marks in every frame; its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_red_a.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.png; art_source/gemini/beasts/wolf_red.png | prefix: Create an image, 16:9. | note: wolf_red: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a red-brown wolf, fox-coloured back, dark brown saddle and tail tip, cream throat and
> legs, a narrow muzzle**. Keep its own size, build, colours and marks in every frame; its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_scarred_a.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.png; art_source/gemini/beasts/wolf_scarred.png | prefix: Create an image, 16:9. | note: wolf_scarred: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a grey wolf covered in old wounds: red half-healed gashes on the shoulder and flank, a
> torn ear, patchy fur**. Keep its own size, build, colours and marks in every frame; its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_mangy_a.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.png; art_source/gemini/beasts/wolf_mangy.png | prefix: Create an image, 16:9. | note: wolf_mangy: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a starved brown wolf with mange: thin, ribs showing, bald patches of grey skin, a ragged
> tail, head held low**. Keep its own size, build, colours and marks in every frame; its moves are the grey wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_brindled_a.png | attach: art_source/gemini/beasts/actions/wolf_grey_a.png; art_source/gemini/beasts/wolf_brindled.png | prefix: Create an image, 16:9. | note: wolf_brindled: the grey wolf's actions, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the hamstring, rows
> 3 and 4 the harry), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a dark brown wolf with a brindled coat, black streaks over tawny brown, a dark mask over
> the eyes, pale legs**. Keep its own size, build, colours and marks in every frame; its moves are the grey wolf's.

## The warg: drag down and lunge (sheet A), call the hunt (sheet B)

*The warg leads the pack: it leaps in, hauls men down, and howls the pack onto its prey. Its moves are heavier than a
wolf's: it is bigger, bonier, and it commits its whole weight.*

<!-- paint: art_source/gemini/beasts/actions/warg_a.png | attach: art_source/gemini/beasts/warg.png | prefix: Create an image, 16:9. | note: the warg's sheet A: drag down and lunge -->

> [the action sheet above]
>
> The beast is **exactly the warg in the attached sheet**: a monstrous dark-grey warg, lean and bony, a bristling ridge
> of grey fur from neck to tail, long yellowed fangs, small pale eyes, bigger than a wolf; the same size, build and
> colours. Use the attached sheet for the warg and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve
> frames each.
>
> Rows 1 and 2: **drag down**, a heavy seizing leap that hauls a man to the ground. Frame 1: standing as in the attached
> sheet's first frame, the head lowered, the ridge of fur rising along the back. Frame 2: it crouches deep, the ridge up,
> the haunches gathered. Frame 3: it **leaps up and forward**, the front legs reaching, the jaws wide. Frame 4: at the top
> of the leap, the body almost upright, **the jaws clamping at a man's shoulder height**. Frame 5: still upright on its
> hind legs, its weight hanging from its clamped jaws, the front paws pressing down on the empty air. Frame 6: **it throws
> its weight back and down**, the head wrenching down and to the left, hauling (the blow). Frame 7: **dragging backward**,
> all four feet braced, the head low and twisting, the jaws still clamped. Frame 8: it shakes its head hard, side to side,
> as if worrying prey. Frame 9: it **lets go**, springing back. Frame 10: landing, crouched, the ridge still up. Frame 11:
> rising, the ridge settling. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **lunge**, a long flat leap that ends in a bite, the warg flying at a man from three strides away. Unlike
> the drag down it **does not rear up**: it flies **low and flat, like a thrown spear**, and bites at the end of the
> flight. Frame 1: standing as in frame 1. Frame 2: it sinks, the haunches gathering, the pale eyes fixed ahead. Frame 3:
> lower still, the back legs coiled, the front claws digging in. Frame 4: **the spring**: the hind legs straighten, the body
> launching forward. Frame 5: **in full flight**, stretched long and flat, the front legs reaching forward, the jaws wide,
> every foot off the ground, still inside its cell. Frame 6: **the bite at the end of the leap** (the blow): the jaws close
> at a man's chest height, the whole weight behind them. Frame 7: the front legs come down, the jaws still shut, the body
> pitched forward. Frame 8: landing heavily on the front legs, the back legs swinging under. Frame 9: it skids to a stop,
> the claws scraping. Frame 10: it lets go and jerks its head back, snarling. Frame 11: straightening, the ridge of fur
> bristling. Frame 12: standing as in frame 1.

<!-- paint: art_source/gemini/beasts/actions/warg_b.png | attach: art_source/gemini/beasts/actions/warg_a.png; art_source/gemini/beasts/warg.png | prefix: Create an image, 16:9. | note: the warg's sheet B: call the hunt -->

> [the action sheet above]
>
> The beast is **exactly the warg in the attached sheets**, in the same pixel art, size and colours, its cells the same
> size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames, in **tall cells**
> (its head goes up high).
>
> Rows 1 and 2: **call the hunt**, the leader's howl that sets the pack running: **a long howl to the sky**. Frame 1:
> standing as in the first attached sheet's first frame. Frame 2: it lifts its head, the ears pricking, sniffing the air.
> Frame 3: it sits back on its haunches, the front legs straight. Frame 4: the head tips up, the throat stretching. Frame
> 5: the muzzle points **straight at the sky**, the mouth opening into a round O. Frame 6: **the howl at its loudest** (the
> call): the head thrown fully back, the bristling ridge standing straight up from neck to tail, the ribs drawn in, a faint
> puff of breath steam rising from the mouth. Frame 7: the howl held, the head rocking a little. Frame 8: the howl falling,
> the head coming a little down. Frame 9: the mouth closing, a last wisp of steam. Frame 10: it rises off its haunches.
> Frame 11: the head swings level toward the front, the eyes narrowing on its prey. Frame 12: standing as in frame 1.

## The dire wolves: bone-breaker and shake and fling (sheet A), dread howl (sheet B)

*The dire wolf is the terror of the pack: slow, crushing bites that break bones, a roar that breaks nerve. Nothing quick or
cunning: everything it does is heavy, deliberate and huge.*

### `wolf_dire` (the scarred rust one), the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_a.png | attach: art_source/gemini/beasts/dire_wolf_scarred.png | prefix: Create an image, 16:9. | note: the dire wolves' sheet A, the first: bone-breaker and shake and fling -->

> [the action sheet above]
>
> The beast is **exactly the dire wolf in the attached sheet**: a wolf as tall at the shoulder as a man's chest, hulking in
> front and low behind, a massive blunt head with a heavy underslung jaw, coarse fur scorched rust-brown going to soot
> black on the legs, old bone-white scars (three raked across the flank, one across the muzzle, a notch out of one ear), a
> heavy dark mane over the neck and shoulders almost like a lion's, amber eyes; the same size, build and colours. Use the
> attached sheet for the dire wolf and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve frames each.
>
> Rows 1 and 2: **bone-breaker**, a slow, crushing bite on a man's leg that breaks the bone. It is **slow and deliberate**,
> not a snap. Frame 1: standing as in the attached sheet's first frame. Frame 2: the huge head lowers, the mane bristling.
> Frame 3: it steps forward slowly, the shoulders rolling. Frame 4: the jaws **gape enormously wide**, the heavy underjaw
> dropping, every tooth showing. Frame 5: the head drives down to a man's shin height. Frame 6: **the crush** (the blow):
> the jaws slam shut, the whole head and neck clenching, the jaw muscles bulging, the shoulders hunched over the bite.
> Frame 7: it **grinds**: the head twists slowly to one side, the jaws still clenched, a small white chip flicking out
> from between the teeth. Frame 8: it twists the other way. Frame 9: it lets go, the head lifting, a drip of red from the
> lower jaw. Frame 10: it steps back, licking its muzzle. Frame 11: the mane settling. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **shake and fling**, a bite that seizes a man, shakes him like a rag and flings him away. Frame 1:
> standing as in frame 1. Frame 2: it lunges forward low. Frame 3: the jaws open at a man's waist height. Frame 4: the jaws
> clamp shut, the head low. Frame 5: **it shakes**: the head turned hard to the left, the mane flying out to the right.
> Frame 6: **the fling** (the blow): the head whips up and over to the right, the jaws opening at the top of the swing,
> throwing. Frame 7: the head high, the jaws open, a torn scrap of brown cloth flying away ahead of it. Frame 8: the front
> legs come down, planting. Frame 9: it snarls after what it threw, the lips peeled back. Frame 10: it shakes its head
> once. Frame 11: settling. Frame 12: standing as in frame 1.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_b.png | attach: art_source/gemini/beasts/actions/wolf_dire_a.png; art_source/gemini/beasts/dire_wolf_scarred.png | prefix: Create an image, 16:9. | note: the dire wolves' sheet B, the first: dread howl -->

> [the action sheet above]
>
> The beast is **exactly the dire wolf in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **dread howl**, a roar that makes men's knees go. **Not a howl to the sky** (the warg howls at the sky):
> the dire wolf roars **straight ahead at the enemy line**, low and huge, its mane flaring like a lion's ruff. Frame 1:
> standing as in the first attached sheet's first frame. Frame 2: it lowers its head, the mane rising. Frame 3: it leans
> forward, the shoulders up, the lips peeling back off the teeth. Frame 4: it draws a huge breath, the ribs swelling, the
> chest deep. Frame 5: the head thrusts forward at a man's chest height, the jaws opening. Frame 6: **the dread howl**:
> the mouth wide **straight ahead**, the mane fully standing up around the head like a great dark ruff, the amber eyes
> wide, a **cloud of breath steam blasting forward** from the jaws. Frame 7: the roar held, the head swinging slowly from
> left to right as if sweeping a line of men. Frame 8: the steam drifting and thinning. Frame 9: the jaws closing into a
> snarl. Frame 10: the mane beginning to settle. Frame 11: the head coming up. Frame 12: standing as in frame 1.

### The other dire wolves (each attaches the rust dire wolf's kept sheet, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_tawny_a.png | attach: art_source/gemini/beasts/actions/wolf_dire_a.png; art_source/gemini/beasts/dire_wolf_tawny.png | prefix: Create an image, 16:9. | note: wolf_dire_tawny: the rust dire wolf's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bone-breaker,
> rows 3 and 4 the shake and fling), the same poses, in the same cells. **Change only the animal**, to the one in the second
> attached sheet, exactly as it is there: **the tawny old dire wolf: huge, a grizzled tawny coat, a black mane, a blind
> milky eye**. Keep its own size, build, colours and marks in every frame; its moves are the rust dire wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_tawny_b.png | attach: art_source/gemini/beasts/actions/wolf_dire_b.png; art_source/gemini/beasts/dire_wolf_tawny.png | prefix: Create an image, 16:9. | note: wolf_dire_tawny: the rust dire wolf's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the dread howl), the same poses, the same breath
> steam, in the same cells, 2 rows of 6. **Change only the animal**, to the one in the second attached sheet, exactly as
> it is there: **the tawny old dire wolf: huge, a grizzled tawny coat, a black mane, a blind milky eye**. Keep its own
> size, build, colours and marks in every frame; its move is the rust dire wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_pale_a.png | attach: art_source/gemini/beasts/actions/wolf_dire_a.png; art_source/gemini/beasts/dire_wolf_pale.png | prefix: Create an image, 16:9. | note: wolf_dire_pale: the rust dire wolf's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bone-breaker,
> rows 3 and 4 the shake and fling), the same poses, in the same cells. **Change only the animal**, to the one in the second
> attached sheet, exactly as it is there: **the pale winter dire wolf: huge, pale grey-white with an iron-grey mane**. Keep
> its own size, build, colours and marks in every frame; its moves are the rust dire wolf's.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_pale_a2.png | attach: art_source/gemini/beasts/actions/wolf_dire_pale_a.jpeg; art_source/gemini/beasts/dire_wolf_pale.png | prefix: Create an image, 16:9. | note: the pale dire wolf's sheet A again: the same moves, in its own ivory coat -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bone-breaker,
> rows 3 and 4 the shake and fling), the same poses, in the same cells. **The first attached sheet is right in its moves but
> wrong in its colours**: its wolf is a cold blue-white with a green-grey mane. **Take every colour only from the second
> attached sheet**, exactly as it is there: a **warm ivory, cream-yellow coat**, clearly darker than the white background
> and never white or blue; a **dark purple-grey mane**, the lower legs and the far legs the same purple-grey; **three rust-red
> scars** raked across the flank and one on the shoulder, pale blue eyes; a thick near-black outline all round. Laid beside
> the second attached sheet, no one could tell the two wolves apart.

<!-- paint: art_source/gemini/beasts/actions/wolf_dire_pale_b.png | attach: art_source/gemini/beasts/actions/wolf_dire_b.png; art_source/gemini/beasts/dire_wolf_pale.png | prefix: Create an image, 16:9. | note: wolf_dire_pale: the rust dire wolf's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the dread howl), the same poses, the same breath
> steam, in the same cells, 2 rows of 6. **Change only the animal**, to the one in the second attached sheet, exactly as
> it is there: **the pale winter dire wolf: huge, pale grey-white with an iron-grey mane**. Keep its own size, build,
> colours and marks in every frame; its move is the rust dire wolf's.

## The giant spiders: web and pounce (sheet A), reel in (sheet B)

*The giant spider is the ambusher: it webs a man, leaps on him from far off, and reels him in on its silk.*

### `spider_black`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/spider_black_a.png | attach: art_source/gemini/beasts/spider_black.png | prefix: Create an image, 16:9. | note: the giant spiders' sheet A, the first: web and pounce -->

> [the action sheet above]
>
> The beast is **exactly the spider in the attached sheet**: a giant black widow-like spider, a glossy black round body
> on long black legs, a blood-red hourglass on the abdomen, red fangs; the same size, build and colours. Use the attached
> sheet for the spider and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve frames each, in **tall
> cells** (the spider rears and leaps high).
>
> Rows 1 and 2: **web**, a net of sticky silk flung over the one beside it. Frame 1: standing as in the attached sheet's
> first frame. Frame 2: it **turns its abdomen forward**, curling it down and under its body so the spinnerets at its tip
> point ahead, the front legs rising. Frame 3: the abdomen pumps, **a white bead of silk** swelling at the spinnerets.
> Frame 4: it **rears up** on its back legs, the front four legs spread wide like a hand opening. Frame 5: a **thick white
> rope of silk** bursts from the spinnerets, shooting forward. Frame 6: **the web**: the rope blooms ahead of it into a
> **wide, open net** of white strands, round as a cast fishing net, at a man's height (the blow). Frame 7: the net
> spreads wider and starts to fall, the strands thin and sticky, a few loose threads trailing back to the spinnerets.
> Frame 8: the net sags down out of the cell's front edge; the spider pulls the last strand taut with a back leg.
> Frame 9: it bites the strand through, the thread snapping. Frame 10: it settles back down onto all eight legs, the
> abdomen uncurling. Frame 11: the front legs coming down, testing the ground. Frame 12: standing as in frame 1. The silk
> is **pure white with a faint grey shadow**, never green, never glowing.
>
> Rows 3 and 4: **pounce**, a spring from far off, high over everything between, that lands on a man fangs first.
> Frame 1: standing as in frame 1. Frame 2: it **crouches flat**, all eight legs folding, the body pressed to the ground.
> Frame 3: the back legs draw in tight under it, trembling. Frame 4: **it springs**: up and forward, the back legs
> straightening behind it. Frame 5: **at the top of the leap**, high in its cell, all eight legs spread wide like an open
> hand, the red fangs out. Frame 6: **it lands on its prey** (the blow): coming down onto the empty air at a man's chest
> height, the front legs **clutching inward like a closing basket**, the fangs stabbing down. Frame 7: the legs closed
> round the empty air, the fangs sunk. Frame 8: it drops to the ground, the legs landing one after another. Frame 9: it
> skitters back a step. Frame 10: the legs spreading, settling. Frame 11: the fangs folding back. Frame 12: standing as in
> frame 1.

<!-- paint: art_source/gemini/beasts/actions/spider_black_b.png | attach: art_source/gemini/beasts/actions/spider_black_a.png; art_source/gemini/beasts/spider_black.png | prefix: Create an image, 16:9. | note: the giant spiders' sheet B, the first: reel in -->

> [the action sheet above]
>
> The beast is **exactly the spider in the attached sheets**, in the same pixel art, size and colours, its cells the same
> size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **reel in**, hauling a webbed man toward it on a line of silk, **hand over hand like a sailor hauling a
> rope**. A **single taut white thread** runs from the spider's front legs straight ahead, level, **out of the cell's
> front edge**, in every frame from 2 to 9. Frame 1: standing as in the first attached sheet's first frame. Frame 2: the
> thread appears, held in its front pair of legs, running out ahead. Frame 3: it plants its back legs wide and leans back.
> Frame 4: the front pair pulls the thread back toward its fangs. Frame 5: the second pair reaches forward and grips the
> thread while the first pair lets go. Frame 6: **the big haul** (the blow): the body leaning far back on its back legs,
> both front pairs hauling the thread taut and back, the abdomen low. Frame 7: hand over hand again, the hauled silk
> gathering into a **small white ball** under its body. Frame 8: again, the ball bigger. Frame 9: the thread goes slack;
> it bites it through. Frame 10: it pushes the silk ball away behind it with a back leg. Frame 11: settling on all eight
> legs. Frame 12: standing as in frame 1.

### The other giant spiders (each attaches the black spider's kept sheet, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/spider_cave_a.png | attach: art_source/gemini/beasts/actions/spider_black_a.png; art_source/gemini/beasts/spider_cave.png | prefix: Create an image, 16:9. | note: spider_cave: the black spider's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the web, rows 3 and
> 4 the pounce), the same poses, the same white silk, in the same tall cells. **Change only the spider**, to the one in the
> second attached sheet, exactly as it is there: **a blind pale cave spider, ghostly white and glassy, no eyes, long thin
> translucent legs, a small body; nothing green on it**. Keep its own size, build, colours and marks in every frame; its
> moves are the black spider's.

<!-- paint: art_source/gemini/beasts/actions/spider_cave_b.png | attach: art_source/gemini/beasts/actions/spider_black_b.png; art_source/gemini/beasts/spider_cave.png | prefix: Create an image, 16:9. | note: spider_cave: the black spider's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the reel in), the same poses, the same white thread
> and silk ball, in the same cells, 2 rows of 6. **Change only the spider**, to the one in the second attached sheet,
> exactly as it is there: **a blind pale cave spider, ghostly white and glassy, no eyes, long thin translucent legs, a
> small body; nothing green on it**. Keep its own size, build, colours and marks in every frame; its move is the black
> spider's.

<!-- paint: art_source/gemini/beasts/actions/spider_venom_a.png | attach: art_source/gemini/beasts/actions/spider_black_a.png; art_source/gemini/beasts/spider_venom.png | prefix: Create an image, 16:9. | note: spider_venom: the black spider's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the web, rows 3 and
> 4 the pounce), the same poses, the same white silk, in the same tall cells. **Change only the spider**, to the one in the
> second attached sheet, exactly as it is there: **a red-and-black striped spider, a bulbous striped abdomen, striped legs,
> dripping fangs**. Keep its own size, build, colours and marks in every frame; its moves are the black spider's.

<!-- paint: art_source/gemini/beasts/actions/spider_venom_b.png | attach: art_source/gemini/beasts/actions/spider_black_b.png; art_source/gemini/beasts/spider_venom.png | prefix: Create an image, 16:9. | note: spider_venom: the black spider's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the reel in), the same poses, the same white thread
> and silk ball, in the same cells, 2 rows of 6. **Change only the spider**, to the one in the second attached sheet,
> exactly as it is there: **a red-and-black striped spider, a bulbous striped abdomen, striped legs, dripping fangs**. Keep
> its own size, build, colours and marks in every frame; its move is the black spider's.

## The spitting spider: blinding spit and acid spatter (sheet A)

*The spitter is the artillery: it blinds close in and lobs acid that eats armor from afar. Its Scuttle back plays its
walk.*

<!-- paint: art_source/gemini/beasts/actions/spider_spitting_a.png | attach: art_source/gemini/beasts/spider_spitting.png | prefix: Create an image, 16:9. | note: the spitting spider's sheet A: blinding spit and acid spatter -->

> [the action sheet above]
>
> The beast is **exactly the spider in the attached sheet**: the spitting spider, bone-white on long legs with black
> bands, its swollen abdomen showing **yellow-green venom sacs** through the skin, a green thread of venom at its fangs;
> the same size, build and colours. Use the attached sheet for the spider and its pixel art; this sheet has **4 rows** of
> 6, two new moves of twelve frames each, in tall cells. Its plain spit (in the attached sheet) is one glob shot straight;
> these two are different: the first **a wide hissing spray at the eyes, close in**, the second **a big heavy glob lobbed
> high**.
>
> Rows 1 and 2: **blinding spit**. Frame 1: standing as in the attached sheet's first frame. Frame 2: it lowers its front,
> the fangs spreading apart. Frame 3: the venom sacs **swell brighter yellow-green** through the skin. Frame 4: it **rears
> up high** on its back legs, the front legs raised, the head tilting up to a man's face height. Frame 5: the abdomen
> **clenches**, the sacs squeezing, the fangs gaping. Frame 6: **the spray** (the blow): a **wide fan of fine yellow-green
> droplets** bursts from its fangs straight ahead, spreading like a sneeze, a mist rather than a glob. Frame 7: the spray
> thins, the last droplets flying, a few drops dripping from the fangs. Frame 8: it shakes its head, flinging the last
> drops. Frame 9: it drops back down onto its front legs. Frame 10: the sacs shrink back, duller. Frame 11: settling, the
> fangs closing. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **acid spatter**, one big heavy glob lobbed high, to burst on a crowd of men far off. Frame 1: standing as
> in frame 1. Frame 2: it plants its long legs wide, the body sinking low between them. Frame 3: the venom sacs **swell
> huge**, bulging out against the skin. Frame 4: it rocks back, the head tilting **up toward the sky**. Frame 5: it rocks
> forward, the fangs gaping, a **swelling bubble of yellow-green acid** between them. Frame 6: **the lob** (the blow): a
> **big round glob** the size of its own head flies **up and forward in a high arc** toward the upper right corner of the
> cell, trailing a few drops. Frame 7: the glob gone out of the cell's top corner; drops of acid fall from the fangs and
> **hiss in thin grey wisps** where they hit the ground. Frame 8: it shakes its head. Frame 9: the sacs flat and dull,
> half emptied. Frame 10: it rises back up on its legs. Frame 11: settling. Frame 12: standing as in frame 1. The venom is
> **yellow-green and wet**, never a glowing magic beam.

## The broodmother: spawn and cocoon (sheet A), silk the ground (sheet B)

*The broodmother is no ambusher: she is the mother. She breeds spiderlings, wraps the fallen, and covers the field in silk.
Slow, huge, and always surrounded by her young. Her sheets come after the spiderling's (below), whose design she attaches.*

### The spiderling (a new creature: a design still, then its sheets)

*The broodmother's young (`docs/monster_kits.md`, Spawn spiderlings; `event_pictures_prompts.md`, The creatures). Not its
mother made small: a baby, all legs, fuzzy, clumsy-quick. Its design still is painted first, attaching only an unrelated
beast for the pixel art (a kindred spider's sheet would make Gemini copy its body).*

<!-- paint-style: spiderling -->

> The **spiderling**: a giant spider's young, **the size of a cat**, all legs: a tiny body carried high on **eight legs
> twice too long for it**, thin and jointed, that bob and jerk like a crane fly's. Its head and front body are a small
> fuzzy ball; behind, its abdomen is a **big smooth pale egg**, cream and
> buttery yellow, bigger than the rest of its body, as if it still wore the egg it hatched from. It is **brown and fuzzy**, softer and lighter
> than a grown spider: **warm tan going to dark brown at the joints**, its hairs sticking out like thistledown. A cluster
> of **glossy black bead eyes**, far too big for its head, gives it an eager, hungry stare. Its own marks: **a single white silk thread
> trailing behind it**, as if still tied to its mother, and **specks of torn white egg-sac silk** stuck to its legs. It is
> **not** a grown spider shrunk, not black, not glassy white, not red-striped, not the bone-white spitting spider, not a
> tick, not a crab, never cute or cartoon-like: a small, quick, unpleasant thing.

<!-- paint: art_source/gemini/beasts/spiderling_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the spiderling's design: one big still, no spider attached -->

> One single creature, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other
> frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached picture (the same big square pixels,
> the same dark outline, the same few flat shades with hard edges, the light from the upper left); **use the attached
> picture only for that**, not for the animal: there is no boar here. The creature fills two thirds of the picture's width,
> seen exactly from the side, facing right, standing on all eight legs, its body held high, the silk thread trailing out
> behind it to the left edge.
>
> [the spiderling above]

**Sheet A: the idle and the scurry.**

<!-- paint: art_source/gemini/beasts/spiderling_a.png | attach: art_source/gemini/beasts/spiderling_design.png; art_source/gemini/beasts/ant_gold_a.jpeg | prefix: Create an image, 16:9. | note: the spiderling's sheet A, from its design still -->

> Crisp pixel art for a 2D tactical game, exactly like the attached pictures: big square pixels, a dark outline, a few
> flat shades with hard edges, the light from the upper left. On a flat pure white background (#FFFFFF) and nothing else:
> a grid of equal cells, **6 columns and 4 rows**, one frame in each, the creature the same size in every cell, seen
> exactly from the side and facing right, its feet on the same ground line in every cell of a row; no shadow, no ground,
> no text, no numbers, no grid lines. Read like a book: two moves of twelve frames, frames 1 to 6 on a row, 7 to 12 on the
> row below.
>
> [the spiderling above]
>
> The creature is **exactly the one in the first attached picture**: the same body, legs, eyes and colours, every frame,
> the silk thread trailing behind it. Draw it filling about **four fifths of its cell's width** (its legs are long). The
> second attached picture is another beast's sheet of this game: use it **only for the layout** (how big a beast stands in
> its cell, the cells' even spacing), not for the animal.
>
> Rows 1 and 2: standing, alive, a loop (frame 12 leads straight back into frame 1). It never keeps still: frames 1 to 3,
> it **bobs up and down** on its long legs, the body rising and sinking; frames 4 to 6, the front pair of legs lifts and
> **taps the air** ahead, twitchy; frames 7 to 9, it turns its big black eyes a little up and back down, the abdomen
> twitching; frames 10 to 12, a last bob, the front legs coming back down to where they began.
>
> Rows 3 and 4: a **quick, jerky scurry** forward, in place, a loop: the long legs flicking forward in fast ripples, the
> body bouncing high and low with each step, the silk thread swinging behind it. Frames 1 to 6 one ripple of the legs,
> frames 7 to 12 the next.

**Sheet B: the bite and the death.**

<!-- paint: art_source/gemini/beasts/spiderling_b.png | attach: art_source/gemini/beasts/spiderling_a.png; art_source/gemini/beasts/spiderling_design.png | prefix: Create an image, 16:9. | note: the spiderling's sheet B: bite and death -->

> Crisp pixel art for a 2D tactical game, exactly like the attached pictures: big square pixels, a dark outline, a few
> flat shades with hard edges, the light from the upper left. On a flat pure white background (#FFFFFF) and nothing else:
> a grid of equal cells, **6 columns and 4 rows**, one frame in each, the creature the same size in every cell, seen
> exactly from the side and facing right; no shadow, no ground, no text, no numbers, no grid lines. Read like a book: two
> moves of twelve frames.
>
> [the spiderling above]
>
> The spiderling is exactly the one in the first attached sheet, in the same pixel art, size and colours, its cells the
> same size.
>
> Rows 1 and 2: **the bite**, a frantic little jump at a man's ankle. Frame 1: standing as in the first attached sheet's
> first frame. Frame 2: it crouches on its long legs. Frame 3: the front legs rise, the tiny fangs opening. Frame 4: it
> hops forward. Frame 5: in the air, the legs spread. Frame 6: **the bite** (the blow): the fangs stab down at the empty air
> at a man's ankle height, the legs clutching. Frame 7: it clings, wriggling. Frame 8: it lets go and drops. Frame 9: it
> scrambles back. Frame 10: bobbing, the eyes fixed ahead. Frame 11: settling. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **the death**. Frame 1: standing. Frame 2: struck: it jerks back, the legs flying out. Frame 3: it
> staggers, two legs folding. Frame 4: it lurches sideways. Frame 5: the legs buckle. Frame 6: it tips over. Frame 7: it
> flips onto its back. Frame 8: the legs curl up and in, twitching. Frame 9: they curl tighter. Frame 10: a last twitch.
> Frame 11: still, the legs folded over its belly like a closed fist. Frame 12: the same, still; the silk thread lying
> loose beside it.

### The broodmother's actions

<!-- paint: art_source/gemini/beasts/actions/spider_skullback_a.png | attach: art_source/gemini/beasts/spider_skullback.png; art_source/gemini/beasts/spiderling_design.png | prefix: Create an image, 16:9. | note: the broodmother's sheet A: spawn and cocoon -->

> [the action sheet above]
>
> The beast is **exactly the broodmother in the first attached sheet**: a big brown hairy spider, thick hairy legs, a pale
> skull-shaped pattern on its round abdomen, many black eyes, bigger than the other spiders; the same size, build and
> colours. Use the first attached sheet for her and her pixel art. The second attached picture is **her young**, the
> spiderling, to draw tiny in the first move. This sheet has **4 rows** of 6, two new moves of twelve frames each, in
> **tall cells**.
>
> Rows 1 and 2: **spawn**, her young pouring out of her. Frame 1: standing as in the first attached sheet's first frame.
> Frame 2: her abdomen begins to **pulse**, the skull pattern stretching. Frame 3: the abdomen swells, the hairs parting
> along a seam. Frame 4: she lifts the abdomen high, trembling. Frame 5: a **lump of white egg-silk** bulges out of the
> seam on her back and splits. Frame 6: **the spawning** (the blow): a **burst of tiny spiderlings** pours out of the
> opening, a dozen of them, each **a tiny fuzzy brown thing on long legs, exactly like the second attached picture but
> no bigger than her eye**, spilling down her sides. Frame 7: the spiderlings run down her legs to the ground, trailing
> thin threads. Frame 8: they scurry forward and **out of the cell's front edge**. Frame 9: the last few go, the abdomen
> sinking back. Frame 10: shreds of torn white silk hanging from her back. Frame 11: she settles, the skull pattern still.
> Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **cocoon**, wrapping a fallen man in silk. Frame 1: standing as in frame 1. Frame 2: she rears up, the
> front legs spread. Frame 3: she curls her abdomen under her, the spinnerets aiming forward. Frame 4: **white ribbons of
> silk** stream forward from the spinnerets. Frame 5: her back legs pluck the silk, her front legs begin to wind it. Frame
> 6: **the wrapping** (the blow): her front legs whirl, a broad white ribbon of silk **winding round and round in the empty
> air ahead of her**, at the height of a man lying on the ground, forming a **loose open spiral** of loops; nothing inside
> it is drawn. Frame 7: more turns, the spiral thicker. Frame 8: she bites down into the spiral's middle, the fangs deep.
> Frame 9: she bites the silk off; the spiral **slides away out of the cell's front edge**. Frame 10: she settles on her
> legs. Frame 11: she cleans her fangs with her front legs. Frame 12: standing as in frame 1. The silk is **pure white with
> a faint grey shadow**, never green, never glowing.

<!-- paint: art_source/gemini/beasts/actions/spider_skullback_b.png | attach: art_source/gemini/beasts/actions/spider_skullback_a.png; art_source/gemini/beasts/spider_skullback.png | prefix: Create an image, 16:9. | note: the broodmother's sheet B: silk the ground -->

> [the action sheet above]
>
> The beast is **exactly the broodmother in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **silk the ground**, laying a carpet of sticky web on the earth ahead of her. Frame 1: standing as in the
> first attached sheet's first frame. Frame 2: she lowers her abdomen to the ground. Frame 3: the spinnerets touch the
> ground, a white patch spreading under her. Frame 4: she **sweeps her abdomen from side to side**, laying a broad flat mat
> of silk. Frame 5: she pushes the silk forward with her back legs, the mat creeping ahead of her along the ground. Frame
> 6: **the carpet** (the blow): a **wide flat sheet of white silk** spread along the ground in front of her, glistening,
> its strands catching up into little sticky peaks. Frame 7: she plucks its edge with a back leg, tightening it. Frame 8:
> the carpet **slides forward along the ground and out of the cell's front edge**, the last of it trailing. Frame 9: only a
> few threads left on the ground. Frame 10: she lifts her abdomen. Frame 11: settling. Frame 12: standing as in frame 1,
> no silk left in the cell.

## The wild boars: bowl over and the charge (sheet A), toss (sheet B)

*The boar is the charger: it runs in, heaves men off their feet, and tosses them over its back.*

### `boar_brown`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_brown_a.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the boars' sheet A, the first: bowl over and the charge -->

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

<!-- paint: art_source/gemini/beasts/actions/boar_brown_b.png | attach: art_source/gemini/beasts/actions/boar_brown_a.png; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the boars' sheet B, the first: toss -->

> [the action sheet above]
>
> The beast is **exactly the wild boar in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **toss**, the tusks under a man and a fling **up and backward, over its own back**. Not the bowl over
> (which heaves forward): here the head **twists and throws back over its shoulder**. Frame 1: standing as in the first
> attached sheet's first frame. Frame 2: it drops its head and pushes forward a step, the snout to the ground. Frame 3:
> the tusks low, at a man's knee height. Frame 4: it **digs in under**, the shoulder muscles bunching. Frame 5: the head
> scoops lower, the front of the body sinking. Frame 6: **the toss** (the blow): the head **flings up and back over its
> left shoulder**, the neck twisting, the whole front lifting, the tusks sweeping up and backward over its own back.
> Frame 7: the head at its highest, thrown back, a spray of dirt flying back over its rump. Frame 8: it comes down hard on
> its front hooves. Frame 9: it swings its head round to look back behind it. Frame 10: it turns its head back to the
> front. Frame 11: snorting, the bristles settling. Frame 12: standing as in frame 1.

### The other wild boars (each attaches the brown boar's kept sheet, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_black_a.png | attach: art_source/gemini/beasts/actions/boar_brown_a.png; art_source/gemini/beasts/boar_black.png | prefix: Create an image, 16:9. | note: boar_black: the brown boar's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a black wild boar, coarse black bristles**. Keep its own size, build, colours and marks
> in every frame; its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_black_b.png | attach: art_source/gemini/beasts/actions/boar_brown_b.png; art_source/gemini/beasts/boar_black.png | prefix: Create an image, 16:9. | note: boar_black: the brown boar's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the toss), the same poses, in the same cells, 2 rows
> of 6. **Change only the animal**, to the one in the second attached sheet, exactly as it is there: **a black wild boar,
> coarse black bristles**. Keep its own size, build, colours and marks in every frame; its move is the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_grizzled_a.png | attach: art_source/gemini/beasts/actions/boar_brown_a.png; art_source/gemini/beasts/boar_grizzled.png | prefix: Create an image, 16:9. | note: boar_grizzled: the brown boar's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a grizzled old boar, grey-flecked bristles, scarred snout**. Keep its own size, build,
> colours and marks in every frame; its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_grizzled_b.png | attach: art_source/gemini/beasts/actions/boar_brown_b.png; art_source/gemini/beasts/boar_grizzled.png | prefix: Create an image, 16:9. | note: boar_grizzled: the brown boar's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the toss), the same poses, in the same cells, 2 rows
> of 6. **Change only the animal**, to the one in the second attached sheet, exactly as it is there: **a grizzled old
> boar, grey-flecked bristles, scarred snout**. Keep its own size, build, colours and marks in every frame; its move is the
> brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_red_a.png | attach: art_source/gemini/beasts/actions/boar_brown_a.png; art_source/gemini/beasts/boar_red.png | prefix: Create an image, 16:9. | note: boar_red: the brown boar's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the bowl over, rows
> 3 and 4 the charge), the same poses, in the same cells. **Change only the animal**, to the one in the second attached
> sheet, exactly as it is there: **a red-brown wild boar, rusty bristles, a pale snout**. Keep its own size, build, colours
> and marks in every frame; its moves are the brown boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_red_b.png | attach: art_source/gemini/beasts/actions/boar_brown_b.png; art_source/gemini/beasts/boar_red.png | prefix: Create an image, 16:9. | note: boar_red: the brown boar's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the toss), the same poses, in the same cells, 2 rows
> of 6. **Change only the animal**, to the one in the second attached sheet, exactly as it is there: **a red-brown wild
> boar, rusty bristles, a pale snout**. Keep its own size, build, colours and marks in every frame; its move is the brown
> boar's.

## The great boars: trample and shoulder barge (sheet A), stand at bay (sheet B)

*The great boar is the sire of the sounder: as big as a pony, it runs **through** lines of men, barges them aside with its
mud-plated hump, and is deadliest when cornered. Its moves are slower and heavier than the boar's, all bulk and shoulder.*

### `boar_great`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_great_a.png | attach: art_source/gemini/beasts/boar_great.png | prefix: Create an image, 16:9. | note: the great boars' sheet A, the first: trample and shoulder barge -->

> [the action sheet above]
>
> The beast is **exactly the great boar in the attached sheet**: the wild boar's wedge as big as a pony, a hump of muscle
> over the shoulders, its head carried low like a ram, thick hide plated with **cracked grey mud and amber pine resin** over
> the shoulders and flanks, a torn ear, small red-rimmed eyes, tusks as long as daggers; the same size, build and colours.
> Use the attached sheet for the great boar and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve
> frames each.
>
> Rows 1 and 2: **trample**, a heavy gallop that goes on **through** a line of men, hooking left and right as it passes.
> It never rears like a horse. Frame 1: standing as in the attached sheet's first frame. Frame 2: it lowers its head, the
> hump rising. Frame 3: it breaks into a heavy gallop, the hooves pounding, dirt thrown up behind. Frame 4: the gallop, the
> legs stretched out, the whole bulk thrown forward. Frame 5: the legs gathered, the head swinging. Frame 6: **the
> trample** (the blow): the front hooves stamping down hard, the head **hooking to the left**, the tusks slashing at a
> man's thigh, dirt erupting under the hooves. Frame 7: the hooves stamping again, the head **hooking to the right**. Frame
> 8: it bulls on, still galloping, the head low. Frame 9: it slows, skidding, the back legs digging in. Frame 10: it turns
> its head to look back the way it came. Frame 11: it snorts, steam from the snout, the head swinging back to the front.
> Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **shoulder barge**, a shove of its whole mud-plated bulk that sends a man flying. The **shoulder and hump
> lead**, not the tusks: the head turns away. Frame 1: standing as in frame 1. Frame 2: it steps in, the shoulder
> dropping. Frame 3: the hump of muscle bunching, the head turning away to the left. Frame 4: it drives forward **shoulder
> first**. Frame 5: the hump forward, the front legs pushing. Frame 6: **the barge** (the blow): the whole bulk slams
> forward shoulder first, the front hooves leaving the ground, the **mud plates cracking**, flakes of grey mud and resin
> flying off. Frame 7: still pushing, the legs driving. Frame 8: it stops, planting all four hooves. Frame 9: it **shakes its
> whole body like a dog**, the last flakes of mud flying. Frame 10: it steps back. Frame 11: the head coming up. Frame 12:
> standing as in frame 1.

<!-- paint: art_source/gemini/beasts/actions/boar_great_b.png | attach: art_source/gemini/beasts/actions/boar_great_a.png; art_source/gemini/beasts/boar_great.png | prefix: Create an image, 16:9. | note: the great boars' sheet B, the first: stand at bay -->

> [the action sheet above]
>
> The beast is **exactly the great boar in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **stand at bay**, the cornered boar braced to meet anyone who comes near, and its slash at the first who
> does. Frame 1: standing as in the first attached sheet's first frame. Frame 2: it **backs a step**, the haunches lowering.
> Frame 3: it plants its front legs wide apart. Frame 4: the head goes low, the tusks forward, the bristles along the
> spine rising stiff. Frame 5: **froth at its mouth**, the small red-rimmed eyes glaring. Frame 6: **the slash** (the
> blow): still braced, it **rips its tusks up** at a man's thigh height, a short vicious upward hook, without stepping
> forward. Frame 7: the tusks back down, still braced. Frame 8: it snorts and paws the ground once. Frame 9: still braced,
> the head swinging slowly to the other side, watching. Frame 10: rising a little. Frame 11: the bristles settling. Frame
> 12: standing as in frame 1.

### `boar_great_black` (attaches the great boar's kept sheets, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_great_black_a.png | attach: art_source/gemini/beasts/actions/boar_great_a.png; art_source/gemini/beasts/boar_great_black.png | prefix: Create an image, 16:9. | note: boar_great_black: the great boar's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the trample, rows 3
> and 4 the shoulder barge), the same poses, in the same cells. **Change only the animal**, to the one in the second
> attached sheet, exactly as it is there: **the great black boar: as big as a pony, black, a hump of muscle on the
> shoulders, a long white scar down its snout, great curling tusks**. Keep its own size, build, colours and marks in every
> frame; its moves are the great boar's.

<!-- paint: art_source/gemini/beasts/actions/boar_great_black_b.png | attach: art_source/gemini/beasts/actions/boar_great_b.png; art_source/gemini/beasts/boar_great_black.png | prefix: Create an image, 16:9. | note: boar_great_black: the great boar's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the stand at bay), the same poses, in the same cells,
> 2 rows of 6. **Change only the animal**, to the one in the second attached sheet, exactly as it is there: **the great
> black boar: as big as a pony, black, a hump of muscle on the shoulders, a long white scar down its snout, great curling
> tusks**. Keep its own size, build, colours and marks in every frame; its move is the great boar's.

## The razorbacks: razor sweep and gouging run (sheet A), shake it off (sheet B)

*The razorback is fury: it slashes everything round it, rips through a man as it runs past, and nothing holds it.*

### `boar_razorback`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_razorback_a.png | attach: art_source/gemini/beasts/boar_razorback.png | prefix: Create an image, 16:9. | note: the razorbacks' sheet A, the first: razor sweep and gouging run -->

> [the action sheet above]
>
> The beast is **exactly the razorback in the attached sheet**: a monstrous boar, its shoulder as high as a man's chest, a
> mountain of a hump, slate-grey hide bald and scarred, along its whole spine **a ridge of long stiff bristles like a row
> of iron-grey blades** stained rust-red at the tips, **two pairs of tusks**, the lower ones curling back into almost full
> rings; the same size, build and colours. Use the attached sheet for the razorback and its pixel art; this sheet has **4
> rows** of 6, two new moves of twelve frames each.
>
> Rows 1 and 2: **razor sweep**, the head slashed side to side at everyone round it, standing its ground. Frame 1:
> standing as in the attached sheet's first frame. Frame 2: it plants all four hooves wide. Frame 3: the head swings far
> back to the left, coiled, the razor ridge rising. Frame 4: the head begins to sweep forward. Frame 5: the head sweeping
> across at a man's waist height, the ringed tusks leading. Frame 6: **the sweep** (the blow): the head whipped fully round
> to the right, the tusks slashing a wide arc, the razor ridge standing straight up. Frame 7: the head swings back to the
> left in a backhand slash. Frame 8: it finishes, the head low. Frame 9: it shakes its head, spittle flying. Frame 10: the
> ridge settling. Frame 11: a snort of steam. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **gouging run**, a short heavy run that rips through a man **and carries on past him**. Frame 1: standing
> as in frame 1. Frame 2: the head lowering. Frame 3: a heavy short run, the hooves pounding. Frame 4: running, the hump
> rolling. Frame 5: the head driving low, the tusks forward. Frame 6: **the gouge** (the blow): the tusks drive in at a
> man's hip height and **rip upward and through** as it runs on, the head twisting to the side, a spray of red. Frame 7: it
> carries on forward, the head coming up. Frame 8: still running past. Frame 9: slowing, skidding. Frame 10: it wheels its
> head round to look back over its shoulder. Frame 11: the head turns back to the front. Frame 12: standing as in frame 1.

<!-- paint: art_source/gemini/beasts/actions/boar_razorback_b.png | attach: art_source/gemini/beasts/actions/boar_razorback_a.png; art_source/gemini/beasts/boar_razorback.png | prefix: Create an image, 16:9. | note: the razorbacks' sheet B, the first: shake it off -->

> [the action sheet above]
>
> The beast is **exactly the razorback in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **shake it off**, breaking free of nets, ropes and snares with one furious shake. Frames 1 to 5 show **a
> torn net of brown rope** tangled over its head and hump; from frame 6 on it is gone. Frame 1: standing as in the first
> attached sheet's first frame, a brown rope net tangled over its head and hump. Frame 2: a shudder runs along its hide.
> Frame 3: it plants its hooves wide, the head down. Frame 4: it begins to **shake violently**, the head first, the net
> swinging. Frame 5: the shake runs down its body, the razor ridge rattling, the net tearing. Frame 6: **the shake at its
> height** (the moment it breaks free): the whole body twisting, **torn pieces of rope and net and clods of dirt flying off
> in every direction**. Frame 7: the last pieces flying away out of the cell. Frame 8: it stamps a front hoof once. Frame 9:
> it snorts a great cloud of steam. Frame 10: the head held high, defiant. Frame 11: the head lowering. Frame 12: standing as
> in frame 1, nothing on it.

### `boar_white` (attaches the razorback's kept sheets, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/boar_white_a.png | attach: art_source/gemini/beasts/actions/boar_razorback_a.png; art_source/gemini/beasts/boar_white.png | prefix: Create an image, 16:9. | note: boar_white: the razorback's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the razor sweep,
> rows 3 and 4 the gouging run), the same poses, in the same cells. **Change only the animal**, to the one in the second
> attached sheet, exactly as it is there: **the white razorback: huge and bone-white, red ears, pale pink eyes, a razor
> ridge along its back, long ringed tusks**. Keep its own size, build, colours and marks in every frame; its moves are the
> razorback's.

<!-- paint: art_source/gemini/beasts/actions/boar_white_b.png | attach: art_source/gemini/beasts/actions/boar_razorback_b.png; art_source/gemini/beasts/boar_white.png | prefix: Create an image, 16:9. | note: boar_white: the razorback's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the shake it off), the same poses, the same torn net
> in frames 1 to 5, in the same cells, 2 rows of 6. **Change only the animal**, to the one in the second attached sheet,
> exactly as it is there: **the white razorback: huge and bone-white, red ears, pale pink eyes, a razor ridge along its
> back, long ringed tusks**. Keep its own size, build, colours and marks in every frame; its move is the razorback's.

## The gold ants: formic spray and haul away (sheet A), burrow (sheet B)

*The worker is the swarm: it squirts acid, drags the held and the netted into the brood, and tunnels under the line.*

### `ant_gold`, the first (attach its own sheet)

<!-- paint: art_source/gemini/beasts/actions/ant_gold_a.png | attach: art_source/gemini/beasts/ant_gold_a.jpeg | prefix: Create an image, 16:9. | note: the gold ants' sheet A, the first: formic spray and haul away -->

> [the action sheet above]
>
> The beast is **exactly the gold ant in the attached sheet**: an ant as big as a fox, low and long, a big round gaster,
> a pinched waist, a broad wedge of a head, six thin legs splayed wide, two elbowed feelers, a hard glossy amber-brown
> shell going to black at the joints, gold dust caught in every seam; the same size, build and colours. Use the attached
> sheet for the ant and its pixel art; this sheet has **4 rows** of 6, two new moves of twelve frames each, in **tall
> cells** (it rears up).
>
> Rows 1 and 2: **formic spray**, a squirt of acid from the tip of its gaster, curled forward **under its own body** as
> real ants do. Frame 1: standing as in the attached sheet's first frame. Frame 2: it rears up on its four back legs, the
> front legs and feelers raised. Frame 3: it **curls its gaster forward and under** its body, the tip pointing ahead between
> its legs. Frame 4: the gaster clenches, the tip swelling. Frame 5: a first thin squirt. Frame 6: **the spray** (the
> blow): a **thin fine jet of pale straw-yellow acid** shoots from the gaster's tip, forward under its head, at a man's
> shin height. Frame 7: the jet breaking into droplets. Frame 8: a last drip from the tip. Frame 9: the gaster uncurls
> back behind it. Frame 10: it drops onto all six legs. Frame 11: the feelers waving. Frame 12: standing as in frame 1. The
> acid is **pale straw-yellow and clear**, never green (green is the spitting spider's), never glowing.
>
> Rows 3 and 4: **haul away**, seizing a man by the ankle and dragging him backward toward the brood. Frame 1: standing as
> in frame 1. Frame 2: it lunges forward. Frame 3: the small jaws open at a man's ankle height. Frame 4: the jaws clamp
> shut low. Frame 5: it braces backward, the legs digging in. Frame 6: **the haul** (the blow): it drags **backward** hard,
> the body leaning back, all six legs pulling, a small spray of sand kicked up ahead. Frame 7: one step backward, still
> hauling. Frame 8: another step backward, the gaster low. Frame 9: it lets go. Frame 10: it shakes its head. Frame 11: it
> cleans its feelers with a front leg. Frame 12: standing as in frame 1, back in the middle of its cell.

<!-- paint: art_source/gemini/beasts/actions/ant_gold_b.png | attach: art_source/gemini/beasts/actions/ant_gold_a.png; art_source/gemini/beasts/ant_gold_a.jpeg | prefix: Create an image, 16:9. | note: the gold ants' sheet B, the first: burrow -->

> [the action sheet above]
>
> The beast is **exactly the gold ant in the attached sheets**, in the same pixel art, size and colours, its cells the
> same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames. **This move is
> different**: the ant **digs down and vanishes** in the first half, and **comes up out of the ground** in the second half,
> so frame 6 shows no ant at all, only a heap of sand. A heap of **pale golden sand** sits on the ground line under it in
> frames 3 to 10.
>
> Rows 1 and 2: **burrow**. Frame 1: standing as in the first attached sheet's first frame. Frame 2: it digs fast with its
> front legs, sand flying back under its body. Frame 3: the head goes down into the ground, a heap of sand growing in front.
> Frame 4: half its body under, the gaster tilted up, the back legs kicking. Frame 5: only the gaster's tip and two back
> legs still showing. Frame 6: **gone**: only the heap of sand, a few grains still falling. Frame 7: the heap stirs and
> bulges. Frame 8: the **feelers poke up** out of the sand. Frame 9: the head pushes up, sand cascading off it. Frame 10: the
> body climbs out, the heap collapsing. Frame 11: it shakes the sand off, the gold dust glinting. Frame 12: standing as in
> frame 1, no sand left.

### `ant_red` (attaches the gold ant's kept sheets, then its own sheet)

<!-- paint: art_source/gemini/beasts/actions/ant_red_a.png | attach: art_source/gemini/beasts/actions/ant_gold_a.png; art_source/gemini/beasts/ant_red_a.jpeg | prefix: Create an image, 16:9. | note: ant_red: the gold ant's sheet A, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **move for move, frame for frame**: the same two moves (rows 1 and 2 the formic spray,
> rows 3 and 4 the haul away), the same poses, the same pale acid, in the same cells. **Change only the animal**, to the one
> in the second attached sheet, exactly as it is there: **the rust-red gold ant with black legs, gold dust in its seams**.
> Keep its own size, build, colours and marks in every frame; its moves are the gold ant's.

<!-- paint: art_source/gemini/beasts/actions/ant_red_b.png | attach: art_source/gemini/beasts/actions/ant_gold_b.png; art_source/gemini/beasts/ant_red_a.jpeg | prefix: Create an image, 16:9. | note: ant_red: the gold ant's sheet B, its own look -->

> [the action sheet above]
>
> Redraw the first attached sheet **frame for frame**: the same move (the burrow: down into the sand, gone in frame 6, up
> again), the same poses, the same heap of sand, in the same cells, 2 rows of 6. **Change only the animal**, to the one in
> the second attached sheet, exactly as it is there: **the rust-red gold ant with black legs, gold dust in its seams**.
> Keep its own size, build, colours and marks in every frame; its move is the gold ant's.

## The gold-ant soldier: lock jaws and crushing hold (sheet A), shield the brood (sheet B)

*The soldier is the brood's fighter: it seizes and holds, crushes what it holds, and takes the blows meant for its queen
on its helmet of a head.*

<!-- paint: art_source/gemini/beasts/actions/ant_soldier_a.png | attach: art_source/gemini/beasts/ant_soldier3_a.jpeg; art_source/gemini/beasts/ant_soldier_design.jpeg | prefix: Create an image, 16:9. | note: the ant soldier's sheet A: lock jaws and crushing hold -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant soldier in the attached pictures**: near-black brown, a square helmet of a head
> with a ridge across it, red eyes, great hooked mandibles with teeth along their inner edges; the same size, build and
> colours as in the first attached sheet. This sheet has **4 rows** of 6, two new moves of twelve frames. Its plain bite
> (a snap that lets go) is not here: both moves **seize and hold**.
>
> Rows 1 and 2: **lock jaws**. Frame 1: standing as in the first attached sheet's first frame. Frame 2: it sinks low, the
> great jaws **opening wide**, wider than its head. Frame 3: it creeps forward, the feelers pointing ahead. Frame 4: it
> lunges, the body driving forward behind the head. Frame 5: the jaws **slam shut** at a man's leg height, crossing deep.
> Frame 6: **locked** (the blow): the jaws clamped, **the whole body braced back** against the pull, every leg dug in.
> Frame 7: it **wrenches its head down**, still clamped. Frame 8: it **wrenches up**, the front legs lifting off the ground.
> Frame 9: it holds, straining. Frame 10: still holding, the gaster lifting behind for balance. Frame 11: the jaws still
> clamped, the body settling low to hold on. Frame 12: as frame 1, but **the jaws still closed**: it does not let go.
>
> Rows 3 and 4: **crushing hold**, squeezing what it already holds. It **starts with the jaws already closed and crossed**,
> as at the end of the lock jaws, and **never opens them** until frame 9. Frame 1: standing as in frame 1, the jaws closed
> and crossed. Frame 2: it braces, every leg digging in. Frame 3: the head lowers, the jaws still crossed. Frame 4: the
> muscles at the jaw hinges **bulge**, the head trembling. Frame 5: squeezing harder, the front legs lifting. Frame 6: **the
> crush** (the blow): it squeezes with everything, the whole body arched, the head clenched down, the jaws crossed deeper,
> **a few broken iron rings of mail and wooden splinters dropping** from between them. Frame 7: still squeezing, shuddering.
> Frame 8: it shakes its head from side to side, the jaws still shut. Frame 9: the jaws ease open a little. Frame 10: it
> settles low. Frame 11: the legs setting back under it. Frame 12: standing as in frame 1, the jaws closed again.

<!-- paint: art_source/gemini/beasts/actions/ant_soldier_b.png | attach: art_source/gemini/beasts/actions/ant_soldier_a.png; art_source/gemini/beasts/ant_soldier_design.jpeg | prefix: Create an image, 16:9. | note: the ant soldier's sheet B: shield the brood -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant soldier in the attached pictures**, in the same pixel art, size and colours, its
> cells the same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **shield the brood**, the soldier throwing its helmet of a head in the way of a blow and biting back at
> once (real soldier ants block their nest's door with their heads). Frame 1: standing as in the first attached sheet's
> first frame. Frame 2: it turns its head down so **the flat top of its great square head faces forward**, like a shield.
> Frame 3: it steps forward a pace, low. Frame 4: its legs splay wide, bracing. Frame 5: the head pressed down and forward,
> the jaws spread wide to either side. Frame 6: **the blow taken** (the moment it is struck): the head **jolts back a
> little**, a **small chip of shell flying off the ridge**, the whole body braced and unmoved. Frame 7: **at once it
> snaps forward**, the jaws biting at a man's knee height. Frame 8: the jaws close with a hard click. Frame 9: it pulls back.
> Frame 10: it raises its head, the feelers rising. Frame 11: settling. Frame 12: standing as in frame 1. No spark, no glow.

## The gold-ant queen: rally scent and call the brood (sheet A), mark for the brood (sheet B)

*The queen is no fighter: she does not bite in these moves at all. She commands with scent and with the ground itself.
Each move is unmistakably different: the scent goes **up from her gaster**, the call **down into the ground**, the mark
**forward from her head**.*

<!-- paint: art_source/gemini/beasts/actions/ant_queen_a.png | attach: art_source/gemini/beasts/ant_queen3_a.jpeg; art_source/gemini/beasts/ant_queen_design.jpeg | prefix: Create an image, 16:9. | note: the ant queen's sheet A: rally scent and call the brood -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant queen in the attached pictures**: her enormous gaster hooped in bright gold and dark
> brown, lying on the ground, a small bronze front with torn glassy wing stumps, a small gilded head; the same size, build
> and colours as in the first attached sheet. This sheet has **4 rows** of 6, two new moves of twelve frames, in cells as
> wide as hers and **tall**. She is too heavy to rush: everything she does is slow, and her gaster stays on the ground
> except where a move lifts it.
>
> Rows 1 and 2: **rally scent**, a cloud of scent fanned over the brood. Frame 1: resting as in the first attached sheet's
> first frame. Frame 2: she lifts the **tip of her gaster** off the ground. Frame 3: the gaster curves up higher behind
> her. Frame 4: her feelers spread wide and quiver. Frame 5: the torn wing stumps rise and start to fan. Frame 6: **the
> scent** (the moment it is given): the gaster tip held high and pulsing, **a soft puff of fine golden dust** rising from
> it and drifting forward over her head, the wing stumps fanning it on. Frame 7: more fanning, the gold dust drifting
> forward and thinning. Frame 8: the last of the dust gone out of the cell. Frame 9: the gaster lowering. Frame 10: the wing
> stumps folding. Frame 11: the feelers settling. Frame 12: resting as in frame 1. The dust is **fine gold sand**, never a
> glow, never sparkles or stars.
>
> Rows 3 and 4: **call the brood**, **drumming on the ground** to call her workers up out of the earth. Frame 1: resting as
> in frame 1. Frame 2: she presses her head down to the ground. Frame 3: her front legs lift. Frame 4: she **drums**: the
> front legs strike the ground, little puffs of sand. Frame 5: the gaster lifts a little and **slams down**, a puff of sand.
> Frame 6: **the drumming at its height** (the call): the gaster slamming down, the front legs drumming, **puffs of sand and
> gold dust leaping from the ground all around her**. Frame 7: another slam. Frame 8: another, smaller. Frame 9: she stops,
> holding still, her feelers **pressed flat to the ground, listening**. Frame 10: the sand settling. Frame 11: she lifts her
> head. Frame 12: resting as in frame 1.

<!-- paint: art_source/gemini/beasts/actions/ant_queen_b.png | attach: art_source/gemini/beasts/actions/ant_queen_a.png; art_source/gemini/beasts/ant_queen_design.jpeg | prefix: Create an image, 16:9. | note: the ant queen's sheet B: mark for the brood -->

> [the action sheet above]
>
> The beast is **exactly the gold-ant queen in the attached pictures**, in the same pixel art, size and colours, her cells
> the same size as in the first attached sheet. This sheet has **2 rows** of 6, one new move of twelve frames.
>
> Rows 1 and 2: **mark for the brood**, singling out one man for the whole brood: she **points at him with her feelers** and
> flings a spray of marking scent at him. Frame 1: resting as in the first attached sheet's first frame. Frame 2: her small
> head lifts high. Frame 3: **both feelers swing forward together**, pointing straight ahead. Frame 4: she rears her front
> up on her front legs, the head high, the gaster still on the ground. Frame 5: **she points**: the feelers rigid and
> straight ahead, the head craned forward. Frame 6: **the mark** (the moment it is given): her small jaws open wide and **a
> short spray of glistening amber droplets** flies straight ahead from her mouth, at a man's chest height. Frame 7: the
> feelers still pointing, the last droplets flying out of the cell. Frame 8: she holds the pose, still. Frame 9: her front
> comes down. Frame 10: the feelers relax. Frame 11: the head lowers. Frame 12: resting as in frame 1.
