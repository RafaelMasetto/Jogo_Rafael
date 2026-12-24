# The breeds in motion: the elkhound, the wolfhound, the steppe sheepdog, the caracal and the war hog (step 43b)

**Painted, cut and in the game (2026-12-24).** `elkhound` with `30 0.93 grid=65,34,1219,688`, `wolfhound` with `44 0.88 grid=24,0,1295,756`, `steppe_sheepdog` with `38 0.965 skip=12`, `caracal` with `27 0.93`, `war_hog` with `40 0.93`; the actions with the same white.

Their designs hold and stand in the game as stills (2026-12-24, `pets_prompts.md`, 4 to 8). Here are their animation sheets, eighteen pictures, each describing the animal **as it came out**. Until an animal's sheets are in, it glides and lunges without moving its legs.

| Picture | What is on it | Rows |
|---|---|---|
| `beasts/<look>_a` | the idle and the run | 4 |
| `beasts/<look>_b` | the bite (the caracal's: a blow of the paw; the war hog's: its tusks) and the death; the hit is cut from the death's first frames | 4 |
| `beasts/actions/<look>_a` | two actions of its own: the elkhound's *Bay* and *Nose down*, the wolfhound's *Turn the quarry* and *End of the course*, the sheepdog's *Stand him off* and *Drive them off*, the caracal's *Over their heads* and *Go for the hand*, the war hog's *Shoulder a gap* and *Squeal* | 4 |
| `beasts/actions/<look>_b` | the elkhound's *Hold at bay*, the caracal's *Out of the air*, the war hog's *Rake the line*: learned late, so painted last | 2 |

*Run down* is the wolfhound's run and its bite, and *Watch over* only needs the sheepdog's idle: no sheet.

**When they are in** (Claude): `tools/cut_beast_sheet.gd -- "<look>_a.jpeg,<look>_b.jpeg" <look> <folder> <height>` (folders `dog_3_elkhound` 30, `dog_4_wolfhound` 44, `dog_5_sheepdog` 38, `cat_1_caracal` 27, `hog_1_war` 40; a stricter white, 0.965, for the pale sheepdog), then
`tools/cut_beast_actions.gd -- actions/<look>_a.jpeg <look> bay,nose_down` and so on, `tools/clean_specks.py <look>`, the two importers; the look comes off `STILL_LOOKS` in `tests/factions_test.gd` and each action gets its own name as its `"motion"`. The wolfhound at full stretch is
nearly as wide as the cutter's canvas (96 pixels): look at its run's nose and tail.

**What the first two dogs' sheets taught** is in the text below: a death must not end in a running pose nor on its back, and the last frame is the body that stays on the field.

## The shared text

<!-- paint-style: breed sheet -->
> Crisp pixel art for a 2D tactical game: big square pixels, a thick near-black outline **unbroken all round the animal**, a few flat shades with hard edges, the light from the upper left. The sheet: on a flat pure white background (#FFFFFF) and nothing else, exactly 6 columns
> of equal cells, one frame in each, the rows evenly spaced from the top to the bottom with clear white above every ear and tail; the animal the same size in every cell, seen exactly from the side and facing right, its feet on the same ground line in every cell of a row; no
> shadow, no ground, no text, no numbers, no grid lines. **Each move has twelve frames on two rows**, read like a book: frames 1 to 6 on its first row, frames 7 to 12 on the row below. The motion is smooth and even: each frame moves only a little further than the one before it,
> like the frames of a film, never a jump, and no frame repeats another. The animal **stays inside its own cell** even when it runs or leaps, as on a treadmill, with clear white before its nose and behind its tail.
>
> It is **exactly the animal of the attached design in every frame, only moved, never redesigned**: the same build, the same coat and marks, the same collar with what hangs from it, four legs and one tail, the two far legs a shade darker than the near ones. Only the animal: no person,
> no leash, no enemy, no other animal, no motion lines, no sound lines, no glow. Where it bites or strikes, it bites or strikes the empty air in front of it.

<!-- paint-style: breed death -->
> **Of the death, above all:** the first four frames are used alone for a wound that does not kill, so in frame 4 the animal still stands on its feet. **From frame 5 on it only goes down, and what touches the ground stays on the ground.** It never runs, leaps, crawls or stretches out as if at full gallop; it never rolls
> on its back and no leg ever points into the air. In frames 10 to 12 it lies with **its whole body on the ground line, no higher than a third of its standing height**, no leg under it as if it carried weight. **The last frame is the body that stays on the battlefield for the rest of the fight**: plain, quiet and
> heavy. No blood, no wound drawn, no tongue lolling like a joke.

# The elkhound (`elkhound`)

<!-- paint-style: elkhound -->
> The animal is **the elkhound of the attached design**: a square, sturdy grey spitz, as long as it is high, the neck thick and bolt upright, the back short and level. Iron-grey fur standing off the body, a black saddle, silver cheeks, chest, legs and breeches, white toes; a black muzzle and black, small, sharply pricked ears; a dark
> brown eye. **Its tail is a tight silver ring wound up on its rump**, thick as an arm, with a small gap in the middle. Round its neck a **tan collar plaited of birch bark with a small green bronze bell** hanging at the throat. It is proud, stubborn and never silent, and it holds itself like a small soldier.
>
> It must not look like: a wolf (no long legs, no hanging tail, no low head), a husky, a German shepherd, a fox, a fluffy toy.

## Elkhound, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/elkhound_a.png | attach: art_source/gemini/beasts/elkhound_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the elkhound's idle and run -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, about three fifths of its cell's width when it stands. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, nor for the number of cells.
>
> [the elkhound above]
>
> Rows 1 and 2: **on watch**, a loop (frame 12 leads straight back into frame 1). All four feet stay planted; the ring of the tail stays wound. Frames 1 to 3: it breathes in, the ruff opening like a brush pressed on a table, the head rising a pixel. Frames 4 to 6: one ear turns backward, then forward again; the nostrils work. Frames 7 to 9: **it almost barks**: the
> chest swells, the muzzle lifts, the lips part, and it thinks better of it. Frames 10 to 12: it lets the breath go through its nose, the ruff sinks, the bell under its chin swings once and hangs still.
>
> Rows 3 and 4: **a fast bounding run, in place**, a loop (frame 12 leads back into frame 1), two whole bounds, one a row. It runs as it is built, **short, round and springy, like a thrown ball**: gathered, all four feet bunched under the round body (1 and 7); the hind legs drive (2 and 8); stretched, but never long, the front legs reaching (3 and 9); the front feet
> touch, one after the other (4 and 10); the body folds over them (5 and 11); gathered again in the air (6 and 12). The neck stays upright, the head high, the ears pricked. **The tail's ring stays on its back** and only bounces, a pixel late.

## Elkhound, sheet B: the bite and the death

<!-- paint: art_source/gemini/beasts/elkhound_b.png | attach: art_source/gemini/beasts/elkhound_a.png; art_source/gemini/beasts/elkhound_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the elkhound's bite and death. Look at the last frame: it lies on its side -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the elkhound above]
>
> Rows 1 and 2: **the bite**, in and out like a boxer's jab: it has kept elk busy all its life and never stays where the hoof will come down. Frame 1: standing as in the attached sheet's first frame. Frame 2: the ears go flat, the ruff stands on end. Frame 3: it rocks back over its hind legs. Frame 4: it hops forward, the front feet off the ground. Frame 5: the neck shoots
> out of the ruff, the jaws open, small white teeth in a black muzzle. Frame 6: **they snap shut** at the height of a man's knee (the blow). Frame 7: still holding, one hard jerk of the head downward. Frame 8: it lets go and is already leaning back. Frame 9: a hop backward, all four feet just off the ground. Frame 10: it lands, elbows bent, eyes up. Frame 11: the head
> comes up, one bark with the jaws half open. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the head flies up, the eyes shut, the mouth open. Frame 3: it is pushed back onto its hind legs, the front feet scraping. Frame 4: it stands, legs wide, head low, the ruff in disorder. Frame 5: the hind legs give and it sits. Frame 6: sitting, the muzzle lifted to bark once more, the
> mouth open. Frame 7: the front legs slide forward, the chest comes down. Frame 8: it leans over toward us, onto its near side. Frame 9: its side is on the ground, the legs loose and bent before it, the head still up a little. Frame 10: the head goes down. Frame 11: **the ring of the tail slowly comes undone**, for the first time. Frame 12: **still**, on its side, the eye
> closed, the tail lying straight out behind it on the ground, the green bell beside its throat.
>
> [the breed death above]

## Elkhound, its actions: Bay, and Nose down

<!-- paint: art_source/gemini/beasts/actions/elkhound_a.png | attach: art_source/gemini/beasts/elkhound_a.png; art_source/gemini/beasts/elkhound_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the elkhound's actions: Bay, Nose down -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the elkhound above]
>
> Rows 1 and 2: **bay**: it has seen him, and now the whole valley shall know. It is **a bark, straight ahead and up, never a wolf's howl at the moon**. Frame 1: standing as in the attached sheet's first frame. Frame 2: it goes stiff, the ears and the eye fixed on one point. Frame 3: the front feet are planted wide, the chest filling. Frame 4: the head goes back into the
> ruff. Frame 5: **the first bark**: the head thrown forward and up, the jaws wide, the whole body jolted, the front feet off the ground by a pixel (the blow). Frame 6: the jaws half shut, the feet down again. Frame 7: **the second bark**, bigger, the ruff on end all round. Frame 8: half shut. Frame 9: **the third**, the longest, the throat a straight line from the chest to
> the chin, the bell flung out. Frame 10: the jaws close. Frame 11: it listens, one ear forward and one back, the head tilted. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **nose down**: somebody lies hidden near here. Frame 1: standing as in the attached sheet's first frame. Frame 2: the nose twitches and pulls the head down after it. Frame 3: the neck stretches forward and low, **the muzzle a finger above the ground**, the back still level. Frame 4: it snuffles to the left, one front paw lifted. Frame 5: to the right, the other
> paw lifted. Frame 6: the nose pushed right into the ground, the rump up, the ears forward. Frame 7: **it has it**: everything stops, the body one tense line. Frame 8: the head comes up slowly, the eye wide. Frame 9: **it points**: one front paw hanging, the neck stretched straight ahead, the muzzle dead level, like an arrow on the string (the blow). Frame 10: it holds it,
> only the ring of the tail trembling. Frame 11: the paw goes down. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: the first is all **up and loud**, the second all **low and silent**.

# The wolfhound (`wolfhound`)

<!-- paint-style: wolfhound -->
> The animal is **the wolfhound of the attached design**: the tallest dog there is, **all arches and stilts**: very long legs, a deep narrow chest, the ribs to be counted, a belly tucked up high, a long neck carried **forward rather than up**, a long narrow head with shaggy brows, a wisp of beard and an amber, sorrowful eye; small charcoal ears folded back. A harsh **slate-blue
> coat with darker brindle bars**, a ragged fringe of hair along the neck and the back, one white blaze on the chest. **A long thin tail that hangs to the hocks and curves up at its end like a sabre.** Round its neck a **broad collar of silver plates with green enamel**. It is quiet, courteous and terribly fast, and it does nothing it does not need to do.
>
> It must not look like: a greyhound (it is rough-haired and bigger), a wolf, a horse or a deer, a skeleton, a werewolf.

## Wolfhound, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/wolfhound_a.png | attach: art_source/gemini/beasts/wolfhound_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the wolfhound's idle and run. Look that no nose or tail is cut at full stretch -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, **no longer than three fifths of its cell's width when it stands**, so that it still fits its cell, nose, tail and all, when it runs at full stretch. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast
> stands in its cell**, not for the animal, nor for the number of cells.
>
> [the wolfhound above]
>
> Rows 1 and 2: **waiting, as at the side of a throne**, a loop (frame 12 leads straight back into frame 1). All four feet stay planted. Frames 1 to 4: one very slow breath, the ribs opening like a fan and closing. Frames 5 to 7: the head sinks a little, the eye half closes, the wisps at the throat stir. Frames 8 to 9: it has heard something far off: the head lifts, the ears rise
> from the neck, the eye opens. Frames 10 to 12: it was nothing; the ears fold, the head comes back, the sabre at the end of the tail swings once.
>
> Rows 3 and 4: **the fastest run in the game, in place**, a loop (frame 12 leads back into frame 1), **one single enormous bound over the twelve frames**. Frames 1 to 2: folded double, the back arched up like a bridge, the hind feet landing **in front of** the front ones. Frames 3 to 4: the hind legs drive, the arch snaps straight. Frames 5 to 6: **stretched flat in the air, one line from
> the nose to the tip of the tail**, the front legs straight ahead, the hind legs straight behind, the belly lower than the back by nothing. Frames 7 to 8: the front feet reach down, one, then the other. Frames 9 to 10: the body pours over them, the shoulders rising. Frames 11 to 12: it folds again, all four feet off the ground and crossed under it. The head stays dead level the whole time, the ears flat,
> the tail a rudder. It must feel long and silent: a bow that shoots itself.

## Wolfhound, sheet B: the bite and the death

<!-- paint: art_source/gemini/beasts/wolfhound_b.png | attach: art_source/gemini/beasts/wolfhound_a.png; art_source/gemini/beasts/wolfhound_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the wolfhound's bite and death -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the wolfhound above]
>
> Rows 1 and 2: **the bite**: it does not leap, it **reaches**. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head draws back along the neck like a heron's. Frame 3: the shoulders sink, one front foot slides forward. Frame 4: the neck begins to uncoil, the lips lift off long teeth. Frame 5: the whole neck shot out straight, the narrow jaws open like shears.
> Frame 6: **they close**, at the height of a man's elbow (the blow). Frame 7: held, the head turned a quarter on its side. Frame 8: one long pull backward, the hind legs bending, the front legs straight. Frame 9: it lets go. Frame 10: the neck folds back. Frame 11: the lips fall, the foot is drawn back under it. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: the long neck whips back over the shoulders, the eyes shut. Frame 3: it staggers, the front legs crossing. Frame 4: it stands on spread stilts, the head hanging to the knees. Frame 5: the hind legs fold under it, one after the other, like a camp stool. Frame 6: the front legs fold: it lies on its chest, the
> back still arched, the head up on the long neck. Frame 7: it looks back over its shoulder, to the left, where its handler is. Frame 8: the neck begins to sink. Frame 9: the hips roll over toward us and the long legs lie loose beside each other, bent. Frame 10: the chest follows, the shoulder on the ground. Frame 11: **the neck is laid down along the ground, slowly, like something put away with care**.
> Frame 12: **still**, on its side, long and flat as a folded cloak, the eye closed, the tail behind it, the silver collar catching a last light.
>
> [the breed death above]

## Wolfhound, its actions: Turn the quarry, and End of the course

<!-- paint: art_source/gemini/beasts/actions/wolfhound_a.png | attach: art_source/gemini/beasts/wolfhound_a.png; art_source/gemini/beasts/wolfhound_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the wolfhound's actions: Turn the quarry, End of the course -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached. **No man is drawn**: the jaws close on empty air.
>
> [the wolfhound above]
>
> Rows 1 and 2: **turn the quarry**: it steers whoever it hunts, with a snap at the flank and a shove of its long body, as one shuts a gate. Frame 1: standing as in the attached sheet's first frame. Frame 2: a light step forward, the head low and level. Frame 3: a second step, longer, the body beginning to bend like a bow, away from us. Frame 4: the shoulder drops, the jaws open sideways. Frame 5: **a
> quick flat snap to the right**, the head on its side at the height of a man's hip (the blow). Frame 6: at once the shoulder comes round after it. Frame 7: **the whole long flank leans in and pushes**, the hind feet digging, the front feet crossing. Frame 8: it follows through, the head already past, looking where he must go now. Frame 9: it swings back, the tail out for balance. Frame 10: two light steps
> backward. Frame 11: the head comes up, the ears still flat. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **the end of the course**: he is run down, and now it is over. Frame 1: standing as in the attached sheet's first frame, but the head low and the eye fixed. Frame 2: it sinks on its hind legs. Frame 3: it rises. Frame 4: **it stands up on its hind legs, as tall as the tallest man**, the long front legs reaching out over his shoulders, the tail straight down. Frame 5: the neck bent down from
> above, the jaws wide open. Frame 6: **they close**, high up, where a neck would be (the blow). Frame 7: its whole weight goes forward and down, the front legs over the empty air. Frame 8: falling with it, the hind feet leaving the ground. Frame 9: it lands on its front feet, the head low, the jaws shut, holding something down on the ground. Frame 10: held; only the ribs move. Frame 11: it lets go and
> lifts its head, licking its lips once. Frame 12: standing as in frame 1, the head turned a very little away.
>
> The two must be told apart at a glance: the first goes **along**, low and sideways; the second goes **up and over**, on two legs.

# The steppe sheepdog (`steppe_sheepdog`)

<!-- paint-style: steppe sheepdog -->
> The animal is **the steppe sheepdog of the attached design**: a huge, heavy flock-guard, broad as a bear, under a coat of **long, thick, felted cords of yellowed ivory and dirty cream that hang from its back to its knees**, with grey-blue shadow between them and a few dry burrs and a green leaf caught in them. The cords fall over the forehead so that **no eye is ever seen**: only a broad blunt muzzle, a
> large black nose and a strip of dark lip. A hanging ear lost in the hair, a neck as wide as the head, thick legs ending in big shaggy feet, a heavy brush of a tail carried low. Round the throat a **dark collar set with long iron nails, points outward, and under it one small round brass bell**. Nothing hurries it. **Every cord swings a little later than the body**, like a wet curtain: that is how one sees its weight.
>
> **Its coat is almost as pale as the background, so the near-black outline goes all round it without one gap**, round every hanging cord's end too, and nothing in the coat is pure white.
>
> It must not look like: a sheep, a polar bear, a poodle, a mop with legs, a Saint Bernard, a friendly puppy.

## Sheepdog, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/steppe_sheepdog_a.png | attach: art_source/gemini/beasts/steppe_sheepdog_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the steppe sheepdog's idle and run -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, about two thirds of its cell's width when it stands. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, nor for the number of cells.
>
> [the steppe sheepdog above]
>
> Rows 1 and 2: **standing guard**, a loop (frame 12 leads straight back into frame 1). It is a snowdrift that breathes. All four feet stay planted. Frames 1 to 4: a long breath in, the whole coat lifting and spreading by a pixel, the nails of the collar turning outward. Frames 5 to 8: the breath goes out, the cords sink back one after another from the shoulder to the rump; a small puff stirs the hair before
> the mouth. Frames 9 to 10: the big head turns a little, as if it had heard one lamb out of a hundred. Frames 11 to 12: it comes back; the bell swings once.
>
> Rows 3 and 4: **a heavy rolling gallop, in place**, a loop (frame 12 leads back into frame 1), one great bound over the twelve frames. Frames 1 to 3: the hind feet dig in, the rump sinks, **the coat hangs back**. Frames 4 to 6: a short low flight, the big front feet reaching out together, all the cords streaming backward, so that for once the shape of the body under them shows. Frames 7 to 9: it lands like a
> sack of wet sand, and **the coat, a moment late, pours forward over the shoulders and the head like a breaking wave**. Frames 10 to 12: the hindquarters come in under it, the cords swinging back. The head stays low and level. One should feel the ground shake.

## Sheepdog, sheet B: the bite and the death

<!-- paint: art_source/gemini/beasts/steppe_sheepdog_b.png | attach: art_source/gemini/beasts/steppe_sheepdog_a.png; art_source/gemini/beasts/steppe_sheepdog_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the steppe sheepdog's bite and death -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the steppe sheepdog above]
>
> Rows 1 and 2: **the bite**: out of a heap of wool comes, without a warning, a wolf-killer's mouth. Frame 1: standing as in the attached sheet's first frame. Frame 2: nothing moves but the lip, which lifts from one long tooth. Frame 3: the head sinks under the shoulders. Frame 4: it surges forward, the front feet off the ground, the cords flung back from the muzzle. Frame 5: **the jaws open, enormous, dark red
> and white in all that pale hair**. Frame 6: they shut at the height of a man's belt, the collar's nails thrust forward under them (the blow). Frame 7: one shake, the whole coat whirling to the left. Frame 8: one shake to the right. Frame 9: the front feet come down. Frame 10: it lets go; the cords fall back over the face. Frame 11: they swing. Frame 12: standing as in frame 1, as if nothing had happened.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: a dent runs through the whole coat like a stone thrown into snow, the head knocked aside. Frame 3: one heavy step back. Frame 4: it stands, lower, the head hanging, the cords touching the ground. Frame 5: the front knees bend. Frame 6: the chest is on the ground, the rump still up. Frame 7: the rump comes down after it; it
> lies like a dog across a threshold, the head up. Frame 8: the head sinks, by itself, a little at a time. Frame 9: the body leans over toward us. Frame 10: it lies on its side, the big feet loose before it, half covered by the hair. Frame 11: the cords go on settling, though nothing under them moves. Frame 12: **still: a long low drift of dirty snow** with a black nose at its right end, the nails of the collar
> sticking out, and the little bell on the ground beside them.
>
> [the breed death above]

## Sheepdog, its actions: Stand him off, and Drive them off

<!-- paint: art_source/gemini/beasts/actions/steppe_sheepdog_a.png | attach: art_source/gemini/beasts/steppe_sheepdog_a.png; art_source/gemini/beasts/steppe_sheepdog_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the steppe sheepdog's actions: Stand him off, Drive them off -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the steppe sheepdog above]
>
> Rows 1 and 2: **stand him off**: it puts itself in the way and growls, and that is enough. It does not bite. Frame 1: standing as in the attached sheet's first frame. Frame 2: one slow step forward. Frame 3: the other foot, set down hard. Frame 4: the front legs wide apart, the head coming down to the height of the knees. Frame 5: **the coat begins to rise**, along the neck first. Frame 6: **every cord on the
> neck and the shoulders stands off the body**, so that it looks half as big again; the lips peeled back from both rows of teeth, the jaws closed (the blow). Frame 7: it holds it, trembling with the growl. Frame 8: it leans forward by a hand, without moving a foot. Frame 9: it holds. Frame 10: the lips fall. Frame 11: the coat sinks, from the back to the front. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **drive them off**: too many, too near: it throws them all back at once. Frame 1: standing as in the attached sheet's first frame. Frame 2: it crouches, gathering itself, the head drawn in, the coat closing round it like a bud. Frame 3: lower still. Frame 4: it bursts up, the front feet leaving the ground. Frame 5: **half reared up, it twists its great body**, the head flung to the left. Frame 6: **and
> to the right, the whole coat whirling out flat round it like a skirt, cords, nails and all** (the blow). Frame 7: the coat still flying, the front feet coming down. Frame 8: they land with a stamp, wide apart. Frame 9: the coat wraps itself round the body the wrong way and hangs. Frame 10: one deep bark, the head thrust forward. Frame 11: it shakes itself straight. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: in the first the feet stay on the ground and **only the hair rises**; the second is **all turning**. Neither is the bite.

# The caracal (`caracal`)

<!-- paint-style: caracal -->
> The animal is **the caracal of the attached design**: the desert princes' hunting cat, long, low and loaded like a spring, **the hindquarters higher than the shoulders**, big round thighs, slender forelegs, broad silent paws. A plain coat, short as plush, **brick-red sand on the back, warm ochre on the flanks, chalk white on the chin, the chest and the belly**, without one spot or stripe. A small, flat-browed head
> with a pale-green eye lined in black and a black line down to the nose. **The ears are the whole animal: tall, narrow, black behind, each ending in a long black tuft.** A short tail, no longer than a foreleg, its tip turned up. Round the neck a **narrow collar of turquoise beads from which one cut thong of red leather trails**. It moves like a cat in every frame, never like a dog: from the shoulder blades, without a sound, and not one
> movement too many.
>
> It must not look like: a lynx (no spots, no cheek ruff, no stump of a tail), a puma, a leopard, a lion cub, a house cat, a fox, any dog.

## Caracal, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/caracal_a.png | attach: art_source/gemini/beasts/caracal_design.jpeg; art_source/gemini/beasts/boar_brown.png | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the caracal's idle and run -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, about three fifths of its cell's width when it stands, clear white above the tufts of its ears. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, nor for the number of cells.
>
> [the caracal above]
>
> Rows 1 and 2: **waiting, bored and wide awake**, a loop (frame 12 leads straight back into frame 1). In frame 1 all four paws are on the ground. The body hardly moves: **the ears and the tail do the talking**. Frames 1 to 3: a shallow breath; one ear turns right round to the back. Frames 4 to 6: the other ear flicks, its tuft whipping; the tip of the tail curls up. Frames 7 to 9: the eye narrows to a line and opens again, very slowly;
> a shoulder blade rises under the skin as the weight goes from one forepaw to the other. Frames 10 to 12: both ears come forward together, the tail's tip taps down once.
>
> Rows 3 and 4: **a low, quick run, in place**, a loop (frame 12 leads back into frame 1), two whole bounds, one a row. **The belly stays close to the ground and the back makes no noise**: gathered, the hind paws set down outside the front ones, the spine a high arch (1 and 7); the great thighs drive (2 and 8); stretched long and flat, the forepaws spread open (3 and 9); the forepaws land, one after the other, soft as a hand on a
> table (4 and 10); the shoulder blades rise above the back (5 and 11); gathered in the air (6 and 12). The head stays level, the ears laid back so that the tufts trail, the red thong streaming behind, the tail held out as a rudder.

## Caracal, sheet B: the blow and the death

<!-- paint: art_source/gemini/beasts/caracal_b.png | attach: art_source/gemini/beasts/caracal_a.png; art_source/gemini/beasts/caracal_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the caracal's blow with the paw and its death -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the caracal above]
>
> Rows 1 and 2: **the blow: two strokes of one paw, quicker than one sees**. It does not bite. Frame 1: standing as in the attached sheet's first frame. Frame 2: the ears go flat, the lips draw back in a silent hiss. Frame 3: the weight goes onto the hind legs, the near forepaw lifts. Frame 4: it is drawn back beside the ear, the toes spreading. Frame 5: **four white hooked claws are out**. Frame 6: **the paw comes down and
> across from the upper left to the lower right**, the arm at full length, at the height of a man's thigh (the blow). Frame 7: the paw is past, the shoulder turned after it. Frame 8: it comes back the other way, a short hooking pull toward the chest. Frame 9: both forepaws on the ground, crouched, looking up. Frame 10: one light step back. Frame 11: the claws go in, the ears rise. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: it flinches into a sideways arch, the eyes shut, the mouth open, the ears flat. Frame 3: it slides back on its paws. Frame 4: it stands, crouched, one forepaw held off the ground. Frame 5: it sits down, slowly, straight, as if it had decided to. Frame 6: sitting, the head sinks, the tufts droop forward. Frame 7: the forepaws walk
> out in front of it until the chest is down. Frame 8: it lies crouched, the chin still up. Frame 9: it lets itself over onto its near side. Frame 10: on its side, the legs loose and a little bent, the head on the ground. Frame 11: one ear turns, once, toward nothing. Frame 12: **still, curled on its side in a loose half circle**, the short tail along the thigh, the eye closed, the ears fallen back, the red thong in a curve on
> the ground.
>
> [the breed death above]

## Caracal, its actions: Over their heads, and Go for the hand

<!-- paint: art_source/gemini/beasts/actions/caracal_a.png | attach: art_source/gemini/beasts/caracal_a.png; art_source/gemini/beasts/caracal_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the caracal's actions: Over their heads, Go for the hand. The leap needs its white above -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached. **No man, no bow and no hand is drawn.**
>
> [the caracal above]
>
> Rows 1 and 2: **over their heads**: a leap over whoever stands in the way, and down on the one behind him. **It rises inside its own cell by half its own height, no more**, and is whole in every frame, ears and all. Frame 1: standing as in the attached sheet's first frame. Frame 2: it looks up, measuring. Frame 3: it sinks until the belly touches the ground, the thighs packed like fists. Frame 4: **the hind legs go off**: the body
> at a steep slant, the forepaws tucked to the chest, the hind paws just leaving the ground. Frame 5: rising, stretched out long. Frame 6: at the top, **curved like a bridge over something**, all four paws gathered under the white belly, the ears flat. Frame 7: tipping over, the forepaws reaching down. Frame 8: falling, the paws spread, the claws out. Frame 9: **both forepaws strike downward**, at the height of a man's head (the
> blow). Frame 10: the forepaws are on the ground, the hindquarters still high. Frame 11: it lands, all four paws close together, deep in the knees. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **go for the hand**: it hooks the hand that holds the bowstring, as it hooks a bird. Frame 1: standing as in the attached sheet's first frame. Frame 2: it sits back on its haunches, the eye on something above it. Frame 3: it sits up like a hare, the forepaws hanging before the chest. Frame 4: it rises straight up on its hind legs. Frame 5: both forepaws shoot up and forward, wide apart, the claws out. Frame 6:
> **they clap together, one from each side, high up** (the blow). Frame 7: they hold, crossed at the wrists, the head pulled in between the shoulders. Frame 8: it hangs back with its whole weight, dragging downward. Frame 9: down on its haunches, the paws still together at its chest. Frame 10: it opens them and looks, as if something were in them. Frame 11: the forepaws go down. Frame 12: standing as in frame 1.
>
> The two must be told apart at a glance: the first **leaves the ground**, long and curved; in the second the **hind paws never do**, and it stands upright like a little man. Neither is the slash of its other sheet.

# The war hog (`war_hog`)

Its design was painted twice; this is the second, the owner's choice (2026-12-24): bred for war, nothing of a farm pig. It stands **40** pixels high on the board (folder `hog_1_war`), its hump and mane above a mastiff's back.

<!-- paint-style: war hog -->
> The animal is **the war hog of the attached design**, a breed made to break lines of shields: **a battering ram, enormous in front, hard and spare behind**. The great shoulders are its highest point, the back slopes down to narrow, sinewy quarters, the belly is firm and tucked up, the legs are long and hard, the hooves black and split. A **long straight wedge of a head**, carried low; small pricked torn ears, a **gold ring** in the near one; a small,
> fixed amber eye. A short, tight **black** coat seamed with pale scars; **one broad bone-white band round the shoulders and down the near foreleg**; from the brow over the neck to the shoulders **a stiff, square-cut mane dyed brick red**; a pale scarred **brand of a rising sun** on the near ham; a thin straight tail with a tuft. **Two long lower tusks, sheathed in bright iron points**, curve up past the snout, two short ivory ones behind them.
> It is heavy, sober and quick, and it never backs away.
>
> It must not look like: a farm pig (no pink, no hanging belly, no flap ears, no curly tail), a wild boar (no shaggy brown coat), a warthog, a rhinoceros, a bull.

## War hog, sheet A: the idle and the run

<!-- paint: art_source/gemini/beasts/war_hog_a.png | attach: art_source/gemini/beasts/war_hog_design.jpeg; art_source/gemini/beasts/wolf_grey.png | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the war hog's idle and run -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The first attached picture is the animal: draw it smaller, about two thirds of its cell's width when it stands. The second is another beast's sheet of this game: use it **only for how crisp the pixels are and how a beast stands in its cell**, not for the animal, nor for the number of cells.
>
> [the war hog above]
>
> Rows 1 and 2: **held back, waiting for the word**, a loop (frame 12 leads straight back into frame 1). It wants to go. The hind feet and one forefoot stay planted. Frames 1 to 3: a deep breath, the block of the shoulders swelling, the red mane rising a pixel. Frames 4 to 6: **the near forehoof rakes the ground once, slowly, backwards**, and is set down again. Frames 7 to 9: the breath goes out, the head sinks a
> little, the lower jaw grinds sideways, whetting the iron points against the short tusks. Frames 10 to 12: one ear turns back to its handler and forward again, the tuft of the tail flicks, the head comes back to where it was.
>
> Rows 3 and 4: **the charge, in place**, a loop (frame 12 leads back into frame 1), two whole bounds, one a row. **The head is down the whole time, the tusks dead level at the height of a man's knees, and does not move by a pixel**; everything else drives it. Gathered, the hind hooves under the belly (1 and 7); the hard quarters shove, the back a straight slope (2 and 8); a low, flat, short flight, the forelegs folded tight under
> the chest (3 and 9); the forehooves strike, one just after the other (4 and 10); the great shoulders roll over them (5 and 11); the hind legs swing in (6 and 12). The mane shakes stiffly all in one piece, the ears are flat, the tail straight out. Quick for its weight, and nothing on it wobbles: it is all muscle.

## War hog, sheet B: the tusks and the death

<!-- paint: art_source/gemini/beasts/war_hog_b.png | attach: art_source/gemini/beasts/war_hog_a.png; art_source/gemini/beasts/war_hog_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the war hog's blow with the tusks and its death -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached.
>
> [the war hog above]
>
> Rows 1 and 2: **the blow: the tusks ripped upward**. It does not bite. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head goes down until the snout nearly touches the ground. Frame 3: the weight sinks onto the hind legs. Frame 4: a half step forward, the shoulder dropping, the points almost along the ground. Frame 5: the neck begins to swing up. Frame 6: **the head is thrown up and to the right with the whole
> shoulder behind it, the iron points tearing upward from a man's knee to his hip**, the forefeet just off the ground (the blow). Frame 7: the top of the swing, the throat showing, the mane laid back. Frame 8: the forefeet land. Frame 9: a second, short hook of the head to the left. Frame 10: the head comes down, the small eye looking up from under the brow. Frame 11: it shakes its mane straight. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **struck, and dying.** Frame 1: standing. Frame 2: a blow from the right: **the head hardly moves**, only the eye shuts and a shudder runs back along the coat. Frame 3: it plants its forefeet wider. Frame 4: it stands, breathing, the tusks lowered. Frame 5: one foreleg gives; it is on one knee, still facing what struck it. Frame 6: both knees on the ground, the tusks resting on it, the quarters still up and still pushing. Frame 7: the
> hind legs slide back and the belly comes down. Frame 8: it lies on its chest, the head up by a last effort. Frame 9: the head sinks. Frame 10: the heavy body leans over toward us, onto its near side. Frame 11: the legs, loose and bent, settle one on the other before it. Frame 12: **still**, on its side like a felled tree, the back of the mane against the ground, the eye closed, one iron point catching the light.
>
> [the breed death above]

## War hog, its actions: Shoulder a gap, and Squeal

<!-- paint: art_source/gemini/beasts/actions/war_hog_a.png | attach: art_source/gemini/beasts/war_hog_a.png; art_source/gemini/beasts/war_hog_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x4 | note: the war hog's actions: Shoulder a gap, Squeal -->
> [the breed sheet above]
>
> **This sheet has exactly 6 columns and 4 rows: two moves.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. Two new moves, not the ones attached. **No man and no shield is drawn.**
>
> [the war hog above]
>
> Rows 1 and 2: **shoulder a gap**: it goes in between two shields as a wedge goes into a log. The tusks are not used: this is **the shoulder**. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head goes down and is tucked in to the chest, the brow forward. Frame 3: it leans back, all four legs bent. Frame 4: a low rush of one bound begins, the hind legs driving. Frame 5: the forefeet land far forward, the near shoulder
> first. Frame 6: **the whole white-banded shoulder slams into the empty air before it**, the body hard aslant behind it, the hind hooves digging (the blow). Frame 7: it does not stop: it heaves, the head coming up like a lever. Frame 8: a heave to the left, the mane bent over by the strain. Frame 9: a heave to the right. Frame 10: it stands in the gap it has made, legs wide, filling it. Frame 11: one snort, the head turned a little to
> each side of the way. Frame 12: standing as in frame 1.
>
> Rows 3 and 4: **the squeal**: every beast that hears it wants to be somewhere else. Frame 1: standing as in the attached sheet's first frame. Frame 2: it stops chewing; the ears go flat. Frame 3: a breath so deep that the ribs show. Frame 4: the head begins to rise. Frame 5: the jaws open, the throat **raw red** behind the iron points. Frame 6: **the head is flung straight up, the jaws as wide as they go, every bristle of the red mane on
> end, the whole body stiff as a trumpet** (the blow). Frame 7: held, trembling. Frame 8: held, the head shaken to the left, the forehooves stamping. Frame 9: and to the right. Frame 10: the jaws half close. Frame 11: the head comes down, the mane settling. Frame 12: standing as in frame 1, listening to the quiet.
>
> The two must be told apart at a glance: the first is **low, forward and all shoulder**, the mouth shut; in the second the **feet stay where they are and the head goes up**.

# Learned late: three sheets of two rows

## Elkhound: Hold at bay

<!-- paint: art_source/gemini/beasts/actions/elkhound_b.png | attach: art_source/gemini/beasts/elkhound_a.png; art_source/gemini/beasts/elkhound_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x2 | note: the elkhound's third action, two rows only -->
> [the breed sheet above]
>
> **This sheet has only 2 rows of 6 cells: one move of twelve frames.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them.
>
> [the elkhound above]
>
> **Hold at bay**: as it held the elk in the snow: always just out of reach, always there. It dances, and never bites. Frame 1: standing as in the attached sheet's first frame. Frame 2: it drops its forelegs flat, the rump and the ring of the tail high. Frame 3: **one bark into his face**, the jaws wide (the blow). Frame 4: it springs back, all four feet just off the ground. Frame 5: it lands on stiff legs, the head low. Frame 6:
> it swings its forequarters to the left. Frame 7: and to the right, the front feet crossing. Frame 8: down on its elbows again. Frame 9: a second bark, from lower down, the ruff on end. Frame 10: a hop back. Frame 11: standing square across the way, the legs wide, the head level with the back, the eye fixed. Frame 12: standing as in frame 1.
>
> It must not look like its bite (the jaws never close on anything), nor like its bay (that one stands still and barks upward), nor like a dog asking to play: the eyes are hard and the ears are flat.

## Caracal: Out of the air

<!-- paint: art_source/gemini/beasts/actions/caracal_b.png | attach: art_source/gemini/beasts/caracal_a.png; art_source/gemini/beasts/caracal_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x2 | note: the caracal's third action, two rows only; the leap needs its white above -->
> [the breed sheet above]
>
> **This sheet has only 2 rows of 6 cells: one move of twelve frames.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them, with a cell's half of clear white above it.
>
> [the caracal above]
>
> **Out of the air**: an arrow is only a thin bird. No arrow is drawn. Frame 1: standing as in the attached sheet's first frame. Frame 2: both ears snap forward, the eye opens round. Frame 3: it crouches, the head following something quick from the right. Frame 4: it goes **straight up**, all four paws off the ground, the body upright. Frame 5: at the top, stretched to its full length, one forepaw thrown up over the head. Frame 6: **the
> paw swats flat across from the right to the left** (the blow). Frame 7: the swing turns the whole body half round its own length, the red thong making a loop. Frame 8: falling, the back arched, the paws already finding the ground. Frame 9: it lands without a sound. Frame 10: it puts one forepaw down on something small on the ground. Frame 11: it looks at it, without interest, the tail's tip tapping. Frame 12: standing as in frame 1.
>
> It must not look like *Over their heads*, which goes forward and long: this one goes **straight up and comes straight down**.

## War hog: Rake the line

<!-- paint: art_source/gemini/beasts/actions/war_hog_b.png | attach: art_source/gemini/beasts/war_hog_a.png; art_source/gemini/beasts/war_hog_design.jpeg | prefix: Create a large, high-resolution image, 16:9. | grid: 6x2 | note: the war hog's third action, two rows only -->
> [the breed sheet above]
>
> **This sheet has only 2 rows of 6 cells: one move of twelve frames.** The animal is exactly the one in the attached pictures, the same size in its cell as in the first of them. No man is drawn.
>
> [the war hog above]
>
> **Rake the line**: three men stand side by side, and it mows them at the shins, as a scythe takes barley. The tusks go **from side to side, low, never upward**. Frame 1: standing as in the attached sheet's first frame. Frame 2: the head goes down and is **turned far to the left, away from us**, the neck wound up like a rope. Frame 3: the forelegs spread, the chest almost on the ground. Frame 4: the swing begins, the points a hand above the ground.
> Frame 5: straight ahead, at full speed, the mane streaming away to the left. Frame 6: **the end of the first sweep, the head far round toward us**, so that both iron points and the whole scarred brow are seen from the front, the hindquarters slewed out the other way (the blow). Frame 7: the hooves scrape for a hold. Frame 8: **back again**, the head swinging away from us. Frame 9: straight ahead. Frame 10: the end of the second sweep. Frame 11: it
> stands, legs wide, blowing. Frame 12: standing as in frame 1.
>
> It must not look like its blow with the tusks, which rips **upward**, nor like *Shoulder a gap*, which goes **forward**: this one goes **across**.
