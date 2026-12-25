# The peoples' own in motion: the mine badger, the white hound, the hunting eagle and the coursers (step 43f)

Their designs hold and stand in the game as stills (2026-12-24, `peoples_own_prompts.md`). Here are their animation sheets, sixteen pictures, each describing the animal **as it came out**. Until an animal's sheets are in, it glides and lunges without moving a limb.

| Picture | What is on it | Rows |
|---|---|---|
| `beasts/<look>_a` | the idle and the run (the eagle's: hanging in the air, and its flight) | 4 |
| `beasts/<look>_b` | the plain blow and the death; the hit is cut from the death's first four frames | 4 |
| `beasts/actions/<look>_a` | two actions of its own: the badger's *Up from below* (its first six frames go in, its last six come up elsewhere) and *Go to ground* (its last four are held while it lasts), the hound's *The far cry* and *Lead astray*, the eagle's *Stoop* and *Wings in the face*, the coursers' *One each* and *Between them* | 4 |
| `beasts/actions/<look>_b` | the badger's *Rip the straps*, the hound's *The third cry*, the eagle's *Drop a stone*, the coursers' *Set the pace*: learned last, so painted last | 2 |

**When they are in** (Claude): `tools/cut_beast_sheet.gd -- "<look>_a.jpeg,<look>_b.jpeg" <look> <folder> <height>` (folders `badger_1_mine` 20, `dog_6_white` 40 with a stricter white, 0.97, `eagle_1_hunting` 30 with `air=5`, `dog_7_coursers` 38), then
`tools/cut_beast_actions.gd -- actions/<look>_a.jpeg <look> CLIP,CLIP` with the same white (the eagle with `air=yes`), then `import_beasts.gd`, `import_beast_animations.gd`, `--import`. The clips: `burrow,go_to_ground` and `rip_the_straps`; `far_cry,lead_astray` and `the_third_cry`;
`stoop,wings_in_the_face` and `drop_a_stone`; `one_each,between_them` and `set_the_pace`. The game plays each as soon as it is there. Then add the four to `_test_beast_actions` (`tests/combat_test.gd`). The coursers at full stretch are nearly as wide as the canvas (96 pixels).

**Paint each animal's A before its other three**: they attach it. None of them needs the large size: on the board the biggest is 40 pixels high.

# The shared text

<!-- paint-style: own sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round the animal**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background
> (#FFFFFF) and nothing else, exactly 6 columns of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white between them; the animal the same size in every cell, seen exactly from the side and
> facing right; no shadow, no ground, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below. The motion is smooth and even: each
> frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. Its feet stand on the same ground line in every cell of a row, and it **stays inside its own cell** even
> when it runs, as on a treadmill, with clear white before its nose and behind its tail.
>
> It is **exactly the animal of the attached design in every frame, only moved, never redesigned**: the same build, the same coat and marks, the same thing worn, four legs and one tail, the two far legs a shade darker than the near ones.
> Only the animal: no person, no leash, no enemy, no prey, no other animal, no motion lines, no sound lines, no glow. Where it bites or strikes, it strikes the empty air in front of it.

<!-- paint-style: own death -->
> **Of the death, above all:** the first four frames are used alone for a wound that does not kill, so in frame 4 the animal still stands on its feet. **From frame 5 on it only goes down, and what touches the ground stays on the
> ground.** It never runs, leaps, crawls or stretches out as if at full gallop; it never rolls on its back and no leg ever points into the air. In frames 10 to 12 it lies with **its whole body on the ground line**, no leg under it as if
> it carried weight. **The last frame is the body that stays on the battlefield for the rest of the fight**: plain, quiet and heavy. No blood, no wound drawn, no tongue lolling like a joke.

<!-- paint-style: bird sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round the bird**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background
> (#FFFFFF) and nothing else, exactly 6 columns of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white between them; the bird the same size in every cell, seen exactly from the side and
> facing right; no shadow, no ground, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below. The motion is smooth and even: each
> frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. **It is in the air**: its body hangs at the same height in every cell, a little above the cell's middle,
> with clear white under its talons and above its wings; only its wings, its head, its tail and its legs move about that body. No feather of one frame reaches into the cell beside it, above it or below it.
>
> It is **exactly the bird of the attached design in every frame, only moved, never redesigned**: the same build and size of body, the same plumage, two wings, two feathered legs, the far wing and the far leg a shade darker than the near
> ones. Only the bird: no person, no glove, no perch, no branch, no prey, no other animal, no motion lines, no loose feathers, no glow. Where it strikes, it strikes the empty air in front of it.

<!-- paint-style: pair sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round both animals**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background
> (#FFFFFF) and nothing else, exactly 6 columns of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white between them; the two dogs the same size in every cell, seen exactly from the side and
> facing right; no shadow, no ground, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below. The motion is smooth and even: each
> frame moves only a little further than the one before it, like the frames of a film, never a jump, and no frame repeats another. Their feet stand on the same ground line in every cell of a row, and **both stay whole inside their one
> cell** even when they run, as on a treadmill, with clear white before the front one's nose and behind the back one's tail.
>
> **In every one of the frames there are exactly two dogs, the same two of the attached design, only moved, never redesigned**: the fawn sister nearer to us and half a body behind, the brindle brother beyond her and half a body ahead;
> two heads, two tails, **eight legs, each joined to its own dog**; the same crimson-and-white braided strap from her collar to his with the round bronze disc in its middle. Never one dog alone, never a third, never one dog with the
> other's coat. **They never move alike**: whatever one does, the other does a frame later or in its own way. Only the two dogs: no person, no centaur, no horse, no hand on the strap, no enemy, no quarry, no motion lines, no sound lines.
> Where they bite, they bite the empty air in front of them.

# The mine badger (`mine_badger`)

<!-- paint-style: badger -->
> The animal is **the mine badger of the attached design**: a wedge on four short bowed legs, twice as long as it is high, narrow at the nose and widening without any neck into enormous shoulders. A long coarse coat, slate grey streaked
> with silver on the back and flanks, soot black on the throat, the belly and the legs; a bone-white face with **one broad black stripe through each eye**, a small round ear rimmed with white, a small dark orange eye, a black nose, one
> lower tooth showing; a short brush of a tail, dirty white. **On each forefoot five long, blunt, ivory-pale digging claws.** Round its shoulders and chest a **harness of brown leather straps with copper rivets, and upright on its back a
> small copper lantern with a ring on top and a little orange flame behind its panes**: the flame burns in every frame, the lantern sits in the same place on the harness and never comes off. It is low, heavy and unhurried, and nothing
> has ever made it step back.
>
> It must not look like: a skunk, a raccoon, a mole, a bear cub, an anteater, a rat; a cartoon badger, or one that stands upright like a man.

## Mine badger, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/mine_badger_a.png | attach: art_source/gemini/beasts/mine_badger_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the mine badger's idle and run. The lantern sits still on its back -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, about three fifths of its cell's width, nose to tail. The second is another beast's sheet of this game: use it
> **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, its shape or its coat, nor for the number of cells.
>
> [the badger above]
>
> Rows 1 and 2: **at the mouth of a gallery, listening to the rock**, a loop (frame 12 leads straight back into frame 1). All four feet stay planted. Frames 1 to 3: one slow heavy breath, the loose hide along the flank swelling and
> sinking like a sack. Frames 4 to 6: the head sinks until the black nose is a finger above the ground and works, left, then right. Frames 7 to 8: one forefoot is drawn back a little and its five claws scrape once, slowly, over the
> floor. Frame 9: it stops: something is there. Frames 10 to 12: nothing is; the head comes back to where it was, the hide settles, the flame in the lantern stands straight again after leaning over.
>
> Rows 3 and 4: **a low rolling run, in place**, a loop (frame 12 leads back into frame 1), two whole bounds, one a row. It does not gallop like a dog: **it pours along like a barrel down a slope**, the belly close to the ground, the
> shoulders rolling, the claws clear of the floor only by their own length. Gathered, the round back highest, all four feet under it (1 and 7); the hind legs push (2 and 8); stretched long and flat, the snout straight ahead (3 and 9);
> the forefeet land, one after the other, claws spread (4 and 10); the weight rolls up over the shoulders and the hide slides forward over them (5 and 11); gathered again (6 and 12). The head stays low the whole time; the lantern leans
> back as it lands and forward as it pushes, never more than its own width.

## Mine badger, sheet B: the claws and the death

<!-- paint: art_source/gemini/beasts/mine_badger_b.png | attach: art_source/gemini/beasts/mine_badger_a.jpeg; art_source/gemini/beasts/mine_badger_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the badger's claws and its death. Look at the last frame: it lies flat on its belly, the flame out -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the badger above]
>
> Rows 1 and 2: **the claws**, a miner's stroke with a pick, not a cat's slap. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head draws in between the shoulders. Frame 3: the weight goes back over the hind legs.
> Frame 4: the near forefoot leaves the ground and rises, the claws spread like the teeth of a rake. Frame 5: the whole front of the body lifts after it, the foot now as high as its own ear. Frame 6: **it comes down and across**, all
> five claws leading, the shoulder thrown in behind them (the blow). Frame 7: they drag on through, low, toward its own chest. Frame 8: the foot hits the floor and the body drops after it. Frame 9: a grunt, the jaws half open, the lower
> tooth showing. Frame 10: the hide, a moment late, slides back into place. Frame 11: the head comes up out of the shoulders. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the snout is knocked up, the eye shut, the loose hide thrown into deep folds behind the shoulder. Frame 3: it is shoved back a hand's width, all
> its claws braked in the ground. Frame 4: it stands, wide-legged, lower than before, the head shaking. Frame 5: one foreleg folds. Frame 6: the other; the chest is on the ground, the rump still up. Frame 7: it tries to get the near
> forefoot under itself, the claws scrape once. Frame 8: the hind legs give and slide out behind. Frame 9: the belly is on the ground all along. Frame 10: the chin sinks between the two forefeet. Frame 11: **the flame in the lantern
> shrinks to one orange spot.** Frame 12: **still**, flat on its belly like a dropped sack, the claws spread before it on both sides of its chin, the eye closed, the lantern upright on its back and **dark, its panes grey**. It lies half
> as high as it stood.
>
> [the own death above]

## Mine badger, its actions: Up from below, and Go to ground

<!-- paint: art_source/gemini/beasts/actions/mine_badger_a.png | attach: art_source/gemini/beasts/mine_badger_a.jpeg; art_source/gemini/beasts/mine_badger_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the badger's actions: Up from below (it goes in, and comes up), Go to ground. In frames 6 and 7 of the first only a heap of earth is left -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the badger above]
>
> **In this sheet, and in it alone, there is earth**: a low heap of dark brown crumbs and grey stones that it throws up itself, drawn as crisply as the animal, on the ground line under it, and no other ground.
>
> Rows 1 and 2: **up from below.** The first row goes into the ground, the second comes out of it. Frame 1: standing as in the attached sheet's first frame, on bare white. Frame 2: the snout goes down between the forefeet and both feet
> strike in, the first crumbs flying backward. Frame 3: the head is gone to the ears in a heap of earth, the shoulders pumping, earth thrown out under the belly. Frame 4: the shoulders are under; the back slopes steeply down into the
> heap, the lantern at its edge. Frame 5: only the grey rump, the kicking hind feet and the white tail still stick out. Frame 6: **nothing but the heap of earth**, low and wide, its top trembling, no part of the animal. Frame 7: **the
> heap alone again, but bulging and cracked across the top, one thread of orange light in the crack.** Frame 8: the ten pale claws and the black-and-white snout break out of it, crumbs flying up. Frame 9: it bursts out to the shoulders,
> slanting up to the right, the jaws open, the lantern coming out behind its neck. Frame 10: it is out to the hips, both forefeet high and spread to strike. Frame 11: it drops onto all four feet over the flattened heap, earth sliding off
> its back. Frame 12: standing as in frame 1, two or three crumbs still falling.
>
> Rows 3 and 4: **gone to ground**: it makes itself a hollow and becomes a stone in it. Frame 1: standing as in the attached sheet's first frame. Frame 2: it sets its feet wide. Frames 3 and 4: both forefeet dig, quick and short, earth
> heaping up before its chest. Frame 5: it lowers itself into the hollow, the belly gone behind the rim. Frame 6: it turns its shoulders once from side to side, as in a bed, and the rim comes up to its elbows. Frame 7: the head draws in.
> Frame 8: **down to the ears**: over a low rampart of earth one sees the flat slate back like a boulder, the lantern, and the white-and-black forehead with the orange eye. **Frames 9 to 12 stay in the hollow and are a loop of their
> own** (12 leads back into 9): the boulder breathes, up a pixel, down a pixel; the eye moves to the right and back; one ear turns; the flame leans and stands. It does not come out again.
>
> The two must be told apart at a glance: the first **leaves the picture and comes back**, the second **sinks and stays**.

## Mine badger, its last action: Rip the straps

<!-- paint: art_source/gemini/beasts/actions/mine_badger_b.png | attach: art_source/gemini/beasts/mine_badger_a.jpeg; art_source/gemini/beasts/mine_badger_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the badger's last action: Rip the straps, two rows only -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The animal is exactly the one in the attached pictures, the same size in its cell as in
> the first of them. A new move, not one of those attached.
>
> [the badger above]
>
> **Rip the straps**: it has found the buckles. It does not want flesh; it works like somebody opening a crate. Frame 1: standing as in the attached sheet's first frame. Frame 2: the nose pushes forward and sniffs, once, at the height of
> a man's knee. Frame 3: it rears, **only its forefeet off the ground, never upright**, the body slanting up to the right like a ramp. Frame 4: both forefeet reach out side by side, the ten claws hooked like fingers. Frame 5: **they
> close on something in the air before it**, the snout turned aside out of the way. Frame 6: **the wrench**: the whole weight thrown back and down, the claws dragging toward its chest, the hide flung forward over its ears (the blow).
> Frame 7: a second wrench, one foot after the other now, as one rips cloth. Frame 8: the teeth take their turn, a short sideways tug of the head. Frame 9: it lets go all at once and lands on its forefeet. Frame 10: it shakes itself from
> the nose backward, the hide going round, the lantern swinging. Frame 11: it spits, a small black open mouth. Frame 12: standing as in frame 1. No buckle, no strap and no piece of armor is drawn: only its own harness.

# The white hound (`white_hound`)

<!-- paint-style: white -->
> The animal is **the white hound of the attached design**: a tall, slim, deep-chested hunting hound drawn in one long unbroken line, the back level, the legs long and fine, the neck long and arched, the head dry and noble with a
> straight nose and a black nose tip. The coat short and smooth, **pure white in the light and cold blue-grey in the shadow**, a few blue-grey ribs behind the shoulder, not one mark on it. **The ears are the only colour it has: red as
> fresh blood, soft, folded half back.** A pale silver-green eye, wide open. A long thin tail carried low, its tip curling up. Round its neck **no collar but a thin strand of dark green ivy with a leaf or two hanging under the throat**.
> **It is a white animal on white paper: its dark outline must close all the way round it in every frame, along the back, under the belly and down each leg, with no gap anywhere, and the shadows inside it stay blue-grey.** It is silent,
> courteous and wrong: everything it does is a little too smooth.
>
> It must not look like: a wolf, a husky, an arctic fox, a rough-haired wolfhound, a greyhound at a race; a ghost, transparent or glowing, or a mist about it; a hellhound with red eyes; it never shows its teeth in a snarl.

## White hound, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/white_hound_a.png | attach: art_source/gemini/beasts/white_hound_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the white hound's idle and run. The black outline must be closed everywhere, white on white -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, **no longer than three fifths of its cell's width when it stands**, so that it still fits its cell, nose, tail and
> all, when it runs at full stretch. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, its shape or its coat, nor for the number of
> cells.
>
> [the white above]
>
> Rows 1 and 2: **it stands and looks at you**, a loop (frame 12 leads straight back into frame 1). All four feet are on the ground and none ever moves. It hardly breathes: frames 1 to 4, the chest rises by one pixel and sinks by one.
> Frames 5 to 7: the red ears, and they alone, turn slowly forward, as if somebody had said its name. Frame 8: it listens; nothing on it moves at all. Frames 9 to 11: the ears fold back again, one after the other; the leaf under its
> throat turns over once, though there is no wind. Frame 12: the tip of the tail uncurls and curls. **The eye never blinks and the head never leaves its place.**
>
> Rows 3 and 4: **a run that makes no sound, in place**, a loop (frame 12 leads back into frame 1), one single long bound over the twelve frames. It is not effort but floating: **the feet seem to change their minds just before they
> touch**. Frames 1 to 2: gathered in the air, the back softly arched, the four long legs folded under it like a deer's. Frames 3 to 4: the hind legs open backward, slowly. Frames 5 to 6: stretched, one white line from the nose to the
> curl of the tail, the forelegs straight ahead, a hand above the ground. Frames 7 to 8: one forefoot comes down on its tip, then the other. Frames 9 to 10: the body slides over them like water over a stone. Frames 11 to 12: the hind
> feet pass between the forefeet and it lifts again. The head is held high and dead level the whole time, the eye on one point; the red ears lie back, streaming; the ivy's loose end flies behind.

## White hound, sheet B: the bite and the death

<!-- paint: art_source/gemini/beasts/white_hound_b.png | attach: art_source/gemini/beasts/white_hound_a.jpeg; art_source/gemini/beasts/white_hound_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the white hound's bite and its death: at the end it lies curled as if asleep -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the white above]
>
> Rows 1 and 2: **the bite**, without a growl and without anger, the way one takes a letter out of a hand. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head tilts, a very little. Frame 3: the neck draws back
> into an arch like a swan's. Frame 4: one step forward, the near foreleg long and straight. Frame 5: the neck unfolds, the long jaws open, narrow, a row of small even teeth. Frame 6: **they close**, at the height of a man's wrist, with
> the head turned sideways (the blow). Frame 7: it holds, quite still. Frame 8: one slow pull downward. Frame 9: it opens its mouth and lets go. Frame 10: the step taken back, the neck rising. Frame 11: it looks at the place. Frame 12:
> standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the head is thrown back, the eye for the first time shut, the red ears flying up. Frame 3: it sways backward, the forelegs stiff and slanting.
> Frame 4: it stands again, the head low, one forefoot held off the ground. Frame 5: the hind legs fold, neatly, one after the other. Frame 6: it sits, the long neck still upright, looking straight ahead. Frame 7: the forelegs slide
> forward, the chest comes down. Frame 8: it lies like a sphinx, the head up. Frame 9: the neck sinks. Frame 10: the body leans over toward us onto its hip. Frame 11: it draws the head round to its flank. Frame 12: **still**, lying on
> the ground in a half circle as if it slept by a hearth, the long muzzle on its own hind foot, the tail laid round it, the eye closed, **the two red ears the only colour on the white, and the ivy leaf brown and withered**. It lies a
> third as high as it stood.
>
> [the own death above]

## White hound, its actions: The far cry, and Lead astray

<!-- paint: art_source/gemini/beasts/actions/white_hound_a.png | attach: art_source/gemini/beasts/white_hound_a.jpeg; art_source/gemini/beasts/white_hound_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the white hound's actions: The far cry, Lead astray (it turns its head and walks on the spot, still facing right) -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the white above]
>
> Rows 1 and 2: **the far cry**, the one that is loudest over two valleys. It is **no wolf's howl**: no pointed snout at the moon, no sitting down; it is one long note, sung with a straight neck, and it costs the animal nothing. Frame 1:
> standing as in the attached sheet's first frame. Frame 2: the ears rise. Frame 3: it draws breath, the ribs opening one by one. Frame 4: the neck stretches forward and up, half way. Frame 5: the lips part. Frame 6: **the cry**: throat,
> jaw and back in one rising line, the mouth a small round black opening, the eye wide open (the blow). Frames 7 and 8: it holds the note; only the ivy leaf trembles and the ears slowly fold. Frame 9: the mouth narrows. Frame 10: it
> closes. Frame 11: the head comes down, tilted: **it listens for who has heard it**. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **lead astray**: come, it says, and one does. It walks on the spot, without leaving its cell, always facing right. Frame 1: standing as in the attached sheet's first frame. Frame 2: it lowers its head a little, politely.
> Frame 3: it lifts the near forefoot, bent at the wrist, and holds it. Frame 4: **the head turns toward us and half back over its shoulder, both pale eyes looking out of the picture**. Frame 5: one ear pricks, one stays folded. Frame 6:
> the lifted foot is put down, a step (the blow). Frame 7: the next foot, the shoulders sliding. Frame 8: the next, the tail lifting into a slow wave. Frame 9: it stops and looks back over its shoulder once more: are you coming? Frame
> 10: the head turns forward again. Frame 11: the tail sinks. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: the first is **one long line pointing up and away**, the second is **a head turned back toward us**.

## White hound, its last action: The third cry

<!-- paint: art_source/gemini/beasts/actions/white_hound_b.png | attach: art_source/gemini/beasts/white_hound_a.jpeg; art_source/gemini/beasts/white_hound_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the white hound's last action: The third cry, two rows only. It is a whisper, not a howl -->
> [the own sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The animal is exactly the one in the attached pictures, the same size in its cell as in
> the first of them. A new move, not one of those attached.
>
> [the white above]
>
> **The third cry**, the softest, that one hears at one's own shoulder. Nothing about it is loud: **the whole body goes low and close, as if it were telling a secret to somebody lying on the ground.** Frame 1: standing as in the attached
> sheet's first frame. Frame 2: it sets one forefoot forward without a sound. Frame 3: the shoulders sink between the shoulder blades. Frame 4: the forelegs bend, the chest comes down until it nearly touches the ground, the hips stay
> high. Frame 5: the long neck slides forward along the ground line, the chin a finger above it. Frame 6: **the lips open by one pixel, and it breathes the cry out** (the blow): the eye at its widest, both red ears laid straight forward,
> the only time they ever are. Frame 7: it does not move at all. Frame 8: only the tip of the tail curls, like a finger beckoning. Frame 9: the mouth is shut. Frame 10: the neck draws back. Frame 11: the forelegs straighten, the ears
> fold. Frame 12: standing as in frame 1.

# The hunting eagle (`hunting_eagle`)

Its sheets have no ground line but the death's: the cutter is told so (`air=`).

<!-- paint-style: eagle -->
> The bird is **the hunting eagle of the attached design**: a golden eagle, the body no bigger than a cat's between two enormous wings. Plumage dark walnut brown, each feather edged paler like scales of mail; **the crown and the nape old
> gold**; the undersides of the wings barred ash grey and brown, **every long finger-feather at their ends standing apart from the next**; a fan of a tail, grey with a broad dark band at its end. A flat scowling brow, an amber eye, a
> hooked beak, blue-grey with a yellow root. Two thick legs feathered like breeches, yellow feet, **four black hooks on each**. On each ankle a **cuff of sky-blue leather, and from the near one two thin blue thongs with a little silver
> bell**. It is all purpose: whatever its wings do, its eye stays on one point in front of it and below.
>
> It must not look like: a bald eagle, a vulture, a hawk, a parrot, an owl; an eagle on a coat of arms, flat and symmetrical; a phoenix or a griffin.

## Hunting eagle, sheet A: hanging in the air, and its flight

<!-- paint: art_source/gemini/beasts/hunting_eagle_a.png | attach: art_source/gemini/beasts/hunting_eagle_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the eagle's idle (hanging in the air) and flight. The body stays at one height, only the wings beat -->
> [the bird sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, so that with both wings up it fills about three quarters of its cell's height, and with both wings spread it still
> does not reach the cells beside it. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a sheet of this game is laid out**, not for the animal, its shape or its coat, nor for the number
> of cells.
>
> [the eagle above]
>
> Rows 1 and 2: **hanging on the wind over one spot**, a loop (frame 12 leads straight back into frame 1), **one single slow beat of the wings over the twelve frames**. Body upright and slanting as in the design, tail spread as a brake,
> the legs hanging half drawn up, the talons loosely closed. Frame 1: the wings high behind it, open, as in the design. Frames 2 to 4: they come forward and down, the finger-feathers bending **upward** with the weight of the air. Frame
> 5: level, both at the height of its shoulders. Frames 6 and 7: at their lowest, curved forward under its breast like two hands holding water, their tips no lower than the talons. Frames 8 to 10: they fold at the wrist and are drawn up
> close along the body, the feathers bending **downward**. Frame 11: the elbows are high, the hands still low. Frame 12: they open upward, almost as in frame 1. The head does not move a pixel through all of it: that is how an eagle looks
> at things. The bell swings a frame late.
>
> Rows 3 and 4: **flying fast and flat, in place**, a loop (frame 12 leads back into frame 1), two whole beats, one a row. **The body lies level now, like an arrow**: the beak first, the legs tucked back under the tail and out of sight
> but for the blue cuffs, the tail closed to a narrow wedge. Wings high (1 and 7); half down, driving (2 and 8); level, the feathers bent up (3 and 9); low, before the breast (4 and 10); folded in, coming up (5 and 11); opening again (6
> and 12). Harder and shorter beats than when it hangs. The two thongs with the bell stream out straight behind.

## Hunting eagle, sheet B: the talons and the death

<!-- paint: art_source/gemini/beasts/hunting_eagle_b.png | attach: art_source/gemini/beasts/hunting_eagle_a.jpeg; art_source/gemini/beasts/hunting_eagle_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the eagle's blow and its death: row 3 is still in the air, in row 4 it falls and lies on the ground -->
> [the bird sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The bird is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the eagle above]
>
> Rows 1 and 2: **the talons.** Frame 1: hanging with the wings high, as in the attached sheet's first frame. Frame 2: the wings are drawn back, the body tips upright. Frame 3: both legs swing back under the tail, the hooks closed like
> fists. Frame 4: the wings strike down and it slides forward. Frame 5: **the legs shoot out in front of the beak, all eight hooks open**. Frame 6: **they close on the air before it**, one foot above the other, the breast thrown back
> behind them, the wings straight up (the blow). Frame 7: it wrenches, the whole body turning about the closed feet. Frame 8: the beak comes down once between its own talons. Frame 9: the feet open. Frame 10: one hard beat, away and
> back. Frame 11: the legs sink. Frame 12: as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: hanging, the wings high. Frame 2: a blow from the right: the head is flung round, the eye shut, the near wing knocked back out of its line. Frame 3: it tumbles backward by half its own
> length, both wings thrown wide to catch itself, the tail bent under. Frame 4: it holds itself in the air again, crooked, one wing beating lower than the other. **From here on it comes down, and never up.** Frame 5: the near wing folds
> and does not open again. Frame 6: it hangs on the far wing alone, slanting, sinking. **Row 4 is on the ground: in frames 8 to 12 it lies at the very bottom of its cell.** Frame 7: it falls, both wings trailing up above it, just before
> the ground. Frame 8: it strikes, breast first, the wings slapping down on either side. Frame 9: it pushes itself up on its wrists, the head lifted, the beak open. Frame 10: the head sinks. Frame 11: the near wing slides open over the
> ground, feather by feather. Frame 12: **still**: a low brown heap, the breast on the ground, **the near wing spread out toward us like a fallen cloak, its finger-feathers fanned**, the golden head laid on its side on the front of it,
> the eye closed, the blue cuff with its bell sticking out behind. No higher than a third of its height with the wings up. It lies on its breast, never on its back, no foot in the air; no blood, no loose feathers.

## Hunting eagle, its actions: Stoop, and Wings in the face

<!-- paint: art_source/gemini/beasts/actions/hunting_eagle_a.png | attach: art_source/gemini/beasts/hunting_eagle_a.jpeg; art_source/gemini/beasts/hunting_eagle_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the eagle's actions: Stoop (folded like a falling stone), Wings in the face -->
> [the bird sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The bird is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the eagle above]
>
> Rows 1 and 2: **the stoop**: out of the sky like a stone, drawn in place, the body always about the middle of its cell. Frame 1: hanging with the wings high, as in the attached sheet's first frame. Frame 2: it looks down; the brow
> drops over the eye. Frame 3: **the wings shut**, folded tight along the back, the tail closed: suddenly it is only half as big. Frame 4: it tips over forward, the beak pointing steeply down to the right. Frame 5: **the fall**: one
> slanting teardrop from the golden head to the point of the tail, nothing sticking out. Frame 6: **at the last instant everything opens at once**: wings, tail, and both feet thrown forward past the beak, hooks spread, striking (the
> blow). Frame 7: the feet closed, the wings standing straight up from the jolt, the body doubled over its own talons. Frame 8: it tears loose. Frame 9: a great beat down, every finger-feather bent up. Frame 10: it climbs, the legs
> trailing. Frame 11: a second, easier beat. Frame 12: as in frame 1.
>
> Rows 3 and 4: **wings in the face**: it does not wound, it **blinds**: a storm of feathers in front of somebody's eyes. The body stays upright and in one place, leaning back, the head drawn in out of harm's way, the feet scrabbling
> before it. Frame 1: as in the attached sheet's first frame. Frame 2: it leans back on its tail. Frame 3: both wings swept behind it as far as they go. Frame 4: **the first slap**: both come forward together, flat, their barred
> undersides turned to the right like two great open hands. Frame 5: the tips meet in front of it. Frame 6: **the second and hardest, the near wing alone**, all its fingers spread, straight across the front (the blow). Frame 7: the far
> wing, on its heels. Frame 8: both at once again, the beak open in a scream. Frame 9: the near wing trails off. Frame 10: it pushes itself back and away with both. Frame 11: the wings rise, ruffled. Frame 12: as in frame 1.
>
> The two must be told apart at a glance: in the first it is **closed, small and falling**, in the second **as wide and as wild as it can be**.

## Hunting eagle, its last action: Drop a stone

<!-- paint: art_source/gemini/beasts/actions/hunting_eagle_b.png | attach: art_source/gemini/beasts/hunting_eagle_a.jpeg; art_source/gemini/beasts/hunting_eagle_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the eagle's last action: Drop a stone, two rows only. The stone is gone from frame 9 on -->
> [the bird sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The bird is exactly the one in the attached pictures, the same size in its cell as in
> the first of them. A new move, not one of those attached.
>
> [the eagle above]
>
> **Drop a stone.** In this sheet, and in it alone, it carries something: **one rough grey river stone, as big as its own head, with one white vein across it**, held in both feet under its breast. Frame 1: hanging with the wings high, as
> in the attached sheet's first frame, the feet empty. Frame 2: it reaches down with both legs. Frame 3: it has the stone, all eight hooks round it, and the weight pulls the whole bird a little lower. Frame 4: it beats down hard to lift
> it, the feathers bent like bows. Frame 5: up again, the stone drawn in close under its tail. Frame 6: **it looks past its own breast, straight down, first with one eye**. Frame 7: the head turned, with the other. Frame 8: **the feet
> open**: the stone hangs free a finger under them, the bell jumping (the blow). Frame 9: the stone is gone, out of the picture; the bird, suddenly light, is thrown upward, the wings half shut. Frame 10: it catches itself, the wings
> wide. Frame 11: it cranes its neck to see it land. Frame 12: as in frame 1, quite satisfied. No crack, no dust, no one below: only the bird and the one stone.

# The coursers (`coursers`)

<!-- paint-style: coursers -->
> The animals are **the brace of coursers of the attached design**, dry, light, short-haired racing dogs, alike as twins in build and nothing else. **The sister, near to us and behind, is fawn, the warm gold of ripe barley**, with a
> white blaze, throat, breast and four white socks, the head **high**, the ears pricked with their tips falling over, the mouth a little open, the long tail lifted like a whip with a white tip. **The brother, beyond her and ahead, is
> dark brindle, black bars over chestnut**, with a black mask, the head **low and stretched forward**, the ears laid flat, the tail hanging in a sickle between his hocks. Each wears a collar of **crimson and white braided horsehair, and
> one strap of the same braid joins the two collars, hanging in a curve between them, with a round bronze disc in the middle of it**. She sees the quarry; he watches her. They have been about to be let go for an hour.
>
> They must not look like: one dog drawn twice, one long dog with two heads, a dog with five or six legs; racing greyhounds with numbers or jackets; wolves, deer or foxes; sledge dogs; anything starved.

## Coursers, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/coursers_a.png | attach: art_source/gemini/beasts/coursers_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | grid: 6x4 | note: the coursers' idle and run. Count the dogs in every cell: two, eight legs, two tails -->
> [the pair sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the pair: draw them smaller, **the two together no longer than three quarters of the cell's width when they stand**, overlapping as they do
> there, so that both still fit the one cell at full stretch. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animals, their shape or their
> coats, nor for the number of cells.
>
> [the coursers above]
>
> Rows 1 and 2: **about to be let go**, a loop (frame 12 leads straight back into frame 1). All eight feet stay planted. Frames 1 to 3: she pants, the mouth opening a little and closing, her breast moving quickly; he stands as if carved.
> Frames 4 to 5: her ears go up as far as they can: there. Frame 6: he sees her see it, and one of his ears turns. Frames 7 to 8: a tremble runs down his thigh; his head sinks by a pixel, the strap between them draws a little straighter,
> the disc turns its edge to us. Frames 9 to 10: nothing after all; she licks her nose. Frames 11 to 12: the strap sags again, the disc swings back, her tail wags once, stiffly.
>
> Rows 3 and 4: **the double run, in place**, a loop (frame 12 leads back into frame 1), two whole bounds, one a row: **like two waves, the one always half a bound behind the other**. When she is gathered, he is stretched; when she is
> stretched, he is gathered. She: gathered (1 and 7), driving (2 and 8), stretched (3 and 9), forefeet down (4 and 10), folding (5 and 11), gathered again in the air (6 and 12). He, in those same frames: stretched, forefeet down,
> folding, gathered, driving, stretched again. Both run low and flat as thrown knives, the necks long, the ears back now, hers too; he keeps his half body's lead and neither ever gets away from the other. The strap flies up between them
> in a shallow bow, the disc flashing on top of it.

## Coursers, sheet B: the bite and the death

<!-- paint: art_source/gemini/beasts/coursers_b.png | attach: art_source/gemini/beasts/coursers_a.jpeg; art_source/gemini/beasts/coursers_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the coursers' bite and their death: he falls first, she lies down beside him -->
> [the pair sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The pair is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the coursers above]
>
> Rows 1 and 2: **the bite: he low, she high**, as they have hunted since they were pups. Frame 1: standing as in the attached sheet's first frame. Frame 2: she crouches; he is already leaning. Frame 3: he darts forward, his belly to the
> ground. Frame 4: she rises after him, her forefeet leaving the floor. Frame 5: his jaws open at the height of a man's ankle, hers at the height of his hip. Frame 6: **both snap shut**, one above the other, two white rows of teeth (the
> blow). Frame 7: he drags backward, she hangs on with her head turned. Frame 8: they let go, he first. Frame 9: she drops back onto her forefeet. Frame 10: he slinks backward under the strap. Frame 11: they are side by side again, the
> strap swinging. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying, the one after the other.** Frame 1: standing. Frame 2: a blow from the right: his head is thrown up against her neck, both have their eyes shut. Frame 3: they are pushed back together, eight feet
> scraping, the strap in a knot between them. Frame 4: both stand, legs wide, heads low, pressed side to side. Frame 5: **he goes down first**, his hind legs folding. Frame 6: he lies on his chest; she stands over him, the strap pulling
> her head down. Frame 7: his head sinks to the ground; she nudges his neck with her nose. Frame 8: she looks up, straight ahead, once. Frame 9: her hind legs fold. Frame 10: she lets herself down beside him, slowly. Frame 11: she lays
> her long neck across his. Frame 12: **still**: two bodies on their sides close together on the ground, the fawn before the brindle, her head over his shoulder, all eight legs loose and flat on the ground before them, both eyes closed,
> the strap slack between their throats and the bronze disc lying flat.
>
> [the own death above]
>
> Here all of that is meant for the two of them: in frame 4 both still stand; in frames 10 to 12 both lie, no higher than a third of the height they stood.

## Coursers, their actions: One each, and Between them

<!-- paint: art_source/gemini/beasts/actions/coursers_a.png | attach: art_source/gemini/beasts/coursers_a.jpeg; art_source/gemini/beasts/coursers_design.jpeg | prefix: Create an image, 16:9. | grid: 6x4 | note: the coursers' actions: One each (they part, he before, she behind), Between them (they dance round somebody's place) -->
> [the pair sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The pair is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the coursers above]
>
> **In this sheet the strap has been slipped**: in frames 2 to 11 it hangs from her collar alone, its loose end and the disc flying beside her neck; in frames 1 and 12 it joins them again. Both dogs still stay inside the one cell.
>
> Rows 1 and 2: **one each**: that one is yours. Frame 1: standing as in the attached sheet's first frame. Frame 2: she looks at him and he at her, nose to nose, for one instant. Frame 3: **they part**: he shoots forward and low, she
> swings up behind him. Frame 4: he is at the front edge of the cell, stretched, she is reared at its back edge on her hind legs. Frame 5: both jaws wide open, his straight ahead and low, hers high, over his back. Frame 6: **both bite,
> far apart from each other**: he ahead at a knee, she above him at an arm (the blow). Frame 7: each shakes what it has, he sideways, she downward. Frame 8: they let go. Frame 9: she comes down on her forefeet, turning. Frame 10: he
> springs back to her. Frame 11: they bump shoulders. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **between them**: nobody can look two ways at once. **They do not bite at all**: they dance, one coming as the other goes, and somebody we do not see turns his head from the one to the other until he is dizzy. Frame 1:
> standing as in the attached sheet's first frame. Frame 2: both go down on their elbows, rumps up, tails high, like pups at play, but the eyes are not playing. Frame 3: he hops forward with a bark, she back. Frame 4: she forward, he
> back, her bark higher. Frame 5: he again, with a feint to the left, the head low. Frame 6: **both at once, the two heads side by side, one high, one low, both barking** (the blow). Frame 7: they leap apart, he to the front of the cell,
> she to the back. Frame 8: she runs in under his chin. Frame 9: he turns round her, his body behind hers. Frame 10: they have come out as they went in, he ahead, she behind. Frame 11: both stand with their tongues out, waiting for what
> he will do now. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: in the first they are **far apart and biting**, in the second **close together, bowing and barking**, their mouths empty.

## Coursers, their last action: Set the pace

<!-- paint: art_source/gemini/beasts/actions/coursers_b.png | attach: art_source/gemini/beasts/coursers_a.jpeg; art_source/gemini/beasts/coursers_design.jpeg | prefix: Create an image, 16:9. | grid: 6x2 | note: the coursers' last action: Set the pace, two rows only: come on, run with us -->
> [the pair sheet above]
>
> **This sheet has exactly 6 columns and only 2 rows: one single move of twelve frames.** The two rows stand far apart, with much white between them. The pair is exactly the one in the attached pictures, the same size in its cell as in
> the first of them. A new move, not one of those attached.
>
> [the coursers above]
>
> **Set the pace**: run with us, it is easy. It is the one thing they do that is pure joy, and it is for a friend. They run on the spot, inside their cell, always facing right, joined by the strap. Frame 1: standing as in the attached
> sheet's first frame. Frame 2: she looks back over her shoulder, the mouth open as if she laughed. Frame 3: he paws the ground once, impatient. Frame 4: both spring off together, **for once in the very same step**, the forefeet lifted.
> Frame 5: gathered, side by side, two arched backs like one. Frame 6: **stretched, side by side, flat in the air, eight legs reaching, the strap a straight bright line between them with the disc in its middle** (the blow). Frame 7: they
> land, forefeet first. Frame 8: a second, shorter bound, she looking back again. Frame 9: he looks back too, the ears for once pricked. Frame 10: they fall into a trot. Frame 11: they stop, all their weight on their hind legs, the strap
> swinging forward. Frame 12: standing as in frame 1.
