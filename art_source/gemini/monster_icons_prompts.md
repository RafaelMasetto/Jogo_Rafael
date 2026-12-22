# The monsters' own actions and passives: icons (step 38)

Every monster has actions and passives of its own since step 38 (`docs/monster_kits.md`). Until its picture is painted an
action borrows another's and a passive shows the Beast branch's emblem. One sheet a kind, as its kit comes into the game;
**sheet A: the gold ants** (38b), with *Cut them free* (38a); **sheet B: the wolves** (38c), with *Scatter the bones*; **sheet C: the
spiders** (38d), with two of the boars'; **sheet D: the boars** (38e); **sheets E and F: the undead** (38f), their actions and their passives.

The style is the skill icons' (`skill_pictures_repairs_prompts.md`), its rules `icon_lessons.md`. The ants' shapes and colours
are their lines in the creatures' design sheet (`event_pictures_prompts.md`, *The creatures*) and their own battle sheets.

**To cut** (Claude, once it is in): `tools/cut_icon_sheet.gd` with `--grid=4x4 --size=48` into `assets/ui/skill_icons/`, the
names in the table's order; then each action's `icon` in `GameData.ACTIONS` takes its own id, and the six passives come off
`TO_PAINT` in `tests/progression_test.gd`.

| Cell | Name | File |
|---|---|---|
| 1-4 | Formic spray, Haul away, Burrow, Swarm | `formic_spray`, `haul_away`, `burrow`, `swarm` |
| 5-8 | Alarm scent, Crushing hold, Lock jaws, Shield the brood | `alarm_scent`, `crushing_hold`, `lock_jaws`, `shield_the_brood` |
| 9-12 | Helmet head, Soldier caste, Rally scent, Call the brood | `helmet_head`, `soldier_caste`, `rally_scent`, `call_the_brood` |
| 13-16 | Mark for the brood, Heart of the hill, Heavy with eggs, Cut them free | `mark_for_the_brood`, `heart_of_the_hill`, `heavy_with_eggs`, `cut_free` |

## The style

<!-- paint-style: monster icon style -->
> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal square cells
> separated by thin near-black lines. Each cell is one small scene or emblem, centred, with a clear margin all round so
> nothing touches the cell's edge, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two
> attached sheets (never pixel art): bold, simple silhouettes that read at a very small size (48 pixels), a dark outline
> around each thing, detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the
> upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that
> **each icon has one strong, saturated accent colour of its own**, named in its cell, and no two cells share one, so the
> sixteen are told apart by colour as well as by shape. Each icon shows what the action does, as one telling moment. Grim,
> bleak, weathered, violent. No text, no letters, no numbers, no runes that read as writing, no frames or borders inside the
> cells, no magical glow. **People:** a face is behind a closed visor, dim under a nasal bar, or the head is seen from
> behind; the inside of a helmet is never a flat black shape; every body has its head or is cut off by the cell's own edge.
> A hand, an arm or a leg comes in from the cell's edge, where its body is. **Ground:** each scene stands on a small patch of
> ground in the middle of the dark charcoal background; sand, dust, mist or light never fill a cell to its edges. Scent and
> sound are shown by what they do (drifting motes, lifted feelers), never by drawn rings, waves or symbols.

## Sheet A: the gold ants (painted and in, 2026-12-21)

<!-- paint: art_source/gemini/monster_icons/sheet_a.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/beasts/ant_gold_a.jpeg; art_source/gemini/beasts/ant_soldier_design.jpeg; art_source/gemini/beasts/ant_queen_design.jpeg | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 4x4 | note: the gold ants' icons; the last three attachments only show what the ants look like -->
> [the monster icon style above]
>
> The first two attached sheets are the **style**. The last three are pixel-art figures of three ants, attached **only to
> show what each ant looks like**: paint them in the style of the first two, larger and in full detail, never as pixels and
> never in rows of poses. The three are not alike:
> - the **worker**, as big as a fox: low and long, a big round gaster behind, a pinched waist, a broad wedge of a head, six
>   thin jointed legs, two elbowed feelers; a glossy amber-brown shell going black at the joints, tawny hairs and grains of
>   gold dust in every seam; small scissor jaws;
> - the **soldier**, as big as a large dog: a square, heavy head as big as its whole gaster, like an old iron helmet, a ridge
>   across its top; a dull near-black shell, scratched and chipped like armour plate; small red eyes; hooked, toothed
>   mandibles as long as a forearm;
> - the **queen**, bigger still and long: an enormous swollen gaster banded in burnished gold and dark brown like a hooped
>   cask, a small head, short straining legs, torn stumps of smoky glass wings.
> None of them is a beetle, a spider, a bee or a scorpion: six legs, elbowed feelers, a pinched waist.
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Formic spray** (acid that goes through armour; accent: acid yellow-green). A worker seen from the side, reared up on its
>    back legs, its gaster curled forward under its body between them, its tip aimed at the right of the cell; from it a thin
>    hard jet of **acid yellow-green** strikes the edge of a round iron shield that comes in from the right edge on a
>    gauntleted forearm, and the iron there smokes and runs like wax. It must not look like fire or like a snake spitting.
> 2. **Haul away** (drags a caught man out of his line; accent: madder red). A man in a mail shirt lies on his back, dragged
>    feet first to the left: his iron nasal helmet, his dim jaw under it, his heels off the ground. A worker walks backwards
>    at the left, its jaws closed on his boot, its legs braced. His **madder-red** cloak trails behind him, and his fingers
>    leave four furrows in a strip of pale sand.
> 3. **Burrow** (digs itself into the ground; accent: ochre orange). A worker going head first down a hole, seen from behind and
>    above: only its round gaster and two kicking back legs still show, in a cone of fresh **ochre-orange** earth, clods
>    flying up on both sides, one gold nugget rolling down the slope. A mound on the dark ground, not a landscape.
> 4. **Swarm** (surer the more of them there are; accent: amber). Seen from straight above: the top of one man's dented iron
>    helmet and his shoulders in the middle, his sword arm out, and four workers closing on him from the four corners like the
>    points of a cross, heads inward, the light **amber** on their round backs. One man, four ants, no more.
> 5. **Alarm scent** (a wounded ant warns the rest; accent: hot pink). One worker in front with a deep crack across its gaster,
>    from which a drift of tiny **hot-pink** motes rises and spreads; behind it, small and dark, the heads of two others have
>    just snapped round toward it, their feelers straight up. The motes are the brightest thing in the cell.
> 6. **Crushing hold** (a slow squeeze that ruins armour; accent: steel blue). Close up: the soldier's two long hooked mandibles
>    coming in from the left, closed round a man's plated forearm that comes in from the right edge; the plate, **steel blue**
>    where it is bright, folds and buckles between them, a rivet springing off. The jaws, the buckling plate, nothing else.
> 7. **Lock jaws** (a bite that holds; accent: blood red). The soldier's whole square head from the front, low to the ground,
>    its mandibles locked round a greaved shin that stands in the middle of the cell, the leg cut off by the top edge at the
>    knee; the boot's heel has dug a groove trying to pull free; a thread of **blood red** runs down the greave. The leg is
>    whole and held, not cut: unlike cell 6, no buckling metal.
> 8. **Shield the brood** (takes a blow meant for another; accent: royal purple). A soldier in profile facing right, planted
>    wide, its helmet of a head raised to meet a sword that comes down from the right edge and stops on the head's ridge in a
>    burst of sparks; pressed safe behind it, half its size, a worker carrying a pale egg. A torn **royal-purple** ribbon hangs
>    from the sword's hilt.
> 9. **Helmet head** (its head is its shield; accent: rust). The soldier's head alone, straight from the front, filling the
>    cell's middle like a battered great helm: the ridge like a comb, plates scored by old blades, one broken arrow standing
>    in the brow, streaks of **rust** in every dent, two small red eyes low at the sides. Alive, not an empty helmet.
> 10. **Soldier caste** (never wavers for its queen; accent: crimson). Three soldiers in a rank, seen from the front and a
>    little above, shoulder to shoulder, the same height, mandibles open the same way, like halberdiers at a gate; behind
>    them only the curve of a great gold-banded gaster; their eyes six points of **crimson**.
> 11. **Rally scent** (makes the brood braver; accent: turquoise). The queen's gaster from the side, raised, its tip open like
>    a flower, and from it a slow ribbon of **turquoise** haze that runs down to three small workers at its foot, whose heads
>    and feelers lift where it touches them. The haze is thin and stays inside the cell.
> 12. **Call the brood** (more come up out of the ground; accent: straw gold). A strip of dark ground cracked open in three
>    places; from the cracks three workers climb at once, one only its feelers, one its head and front legs, one half out,
>    grains of **straw-gold** sand pouring off them. Up, toward us: not digging in, unlike cell 3.
> 13. **Mark for the brood** (one man they all go for; accent: orange). A man-at-arms seen from behind from the waist up, his
>    kettle hat and mail collar, looking over his shoulder in alarm so the brim hides his eyes; on his back a wet splash of
>    bright **orange** dust in the shape of nothing at all, a stain, and in the dark round him three pairs of ant feelers
>    pointing straight at it. No target, no cross, no sign: a stain.
> 14. **Heart of the hill** (while she lives they never break; accent: rose). A cut through an ant hill, like a cut loaf: a
>    round chamber in the middle, in it the queen curled about a heap of pale eggs, small, and the only warm light of the
>    cell, a soft **rose**, falls on her from the eggs' thin shells; tunnels run out from the chamber into the dark.
> 15. **Heavy with eggs** (slow, and nothing moves her; accent: ivory white). The queen from the side, her short legs
>    straining, dragging her huge banded gaster along the ground and leaving a deep smooth trough in the sand; through its
>    stretched skin the round shapes of eggs show **ivory white**. Weight is the whole picture.
> 16. **Cut them free** (a friend out of a cocoon; accent: sky blue). A man's shape wrapped from head to foot in dirty grey-white
>    silk, standing, seen from the front; a gauntleted hand from the right edge has slit the silk with a knife from the brow to
>    the chest, and in the slit a dim living face under a mail coif, gasping, and a strip of his **sky-blue** tabard. Silk in
>    thick threads, not bandages: never a mummy.

## Sheet B: the wolves (12 cells, 4 across and 3 down; painted and in, 2026-12-21)

38c's: the wolf, the warg and the dire wolf, and the last of the actions the moment opens to anyone (*Scatter the bones*, 38a).
**Cut** with `--grid=4x3 --size=48` (Hide like iron with `--bg=1b1b1b`, its scene covers the corners), then as sheet A; the four passives come off `TO_PAINT`.

| Cell | Name | File |
|---|---|---|
| 1-4 | Harry, Circle the prey, Scent of blood, Lunge | `harry`, `circle_the_prey`, `scent_of_blood`, `lunge` |
| 5-8 | Call the hunt, Pack leader, Bone-breaker, Dread howl | `call_the_hunt`, `pack_leader`, `bone_breaker`, `dread_howl` |
| 9-12 | Shake and fling, Bloodlust, Hide like iron, Scatter the bones | `shake_and_fling`, `bloodlust`, `hide_like_iron`, `scatter_bones` |

<!-- paint: art_source/gemini/monster_icons/sheet_b.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/beasts/wolf_black.png; art_source/gemini/beasts/warg.png; art_source/gemini/beasts/dire_wolf_scarred.png | prefix: Create an image, 4:3, painted in exactly the same style as the first two attached sheets. | grid: 4x3 | note: the wolves' icons; the last three attachments only show what the beasts look like -->
> [the monster icon style above]
>
> **This sheet has 12 icons, not 16: exactly 4 across and 3 down**, equal square cells, everything else as said above. The
> first two attached sheets are the **style**. The last three are pixel-art figures of three beasts, attached **only to show
> what each looks like**: paint them in the style of the first two, larger and in full detail, never as pixels and never in
> rows of poses. The three must never be taken for one another:
> - the **wolf**: lean, high on its legs, a narrow muzzle, a rough soot-black coat, ribs showing; an ordinary hungry wolf;
> - the **warg**: half again as big, dark iron-grey, long and low, a heavy head with **long fangs** that show even with the
>   mouth shut, a torn ear, a ridge of stiff hair down its back;
> - the **dire wolf**: as tall as a man's chest, hulking in front and low behind, scorched **rust-brown fur going to soot
>   black** on the legs, a massive blunt head with a heavy underslung jaw, a **dark mane like a lion's**, old bone-white claw
>   scars across the flank.
> None is a clean grey-and-white husky, a werewolf on two legs or a hellhound; no eyes that glow.
>
> The 12 icons, left to right, top to bottom:
>
> 1. **Harry** (a bite, and away before the answer; accent: lemon yellow). A wolf leaping **backwards**, off the ground, its head
>    still turned to the right with a torn strip of **lemon-yellow** cloth in its teeth; from the right edge a sword's blade
>    comes down through the empty place where it stood, its point in the dirt. The gap between them is the picture.
> 2. **Circle the prey** (round to his blind side; accent: sea green). Seen from straight above: the top of a man's iron helmet and
>    his shoulders in a **sea-green** cloak in the middle, his spear pointing to the bottom of the cell; round him, in trampled
>    dust, a curved line of paw prints half the way round, and at its end, behind his back, the long dark back of one wolf.
> 3. **Scent of blood** (surer against whoever bleeds; accent: scarlet). A wolf's head in profile, low, close to the ground, the nose
>    almost touching a trail of three **scarlet** drops on a grey flat stone, the nostril wide, the ear forward, one dim eye fixed
>    ahead. Only the head and neck, cut off by the left edge.
> 4. **Lunge** (a leap in a straight line; accent: electric blue). The warg in full stretch in mid-air from left to right, body like a
>    thrown spear, front claws out, long fangs bared, over a broken cart wheel on the ground; ahead of it at the right edge
>    the rim of a round shield, painted **electric blue**, only half raised. All four feet off the ground.
> 5. **Call the hunt** (its howl sends the pack forward; accent: pale violet). The warg on a flat rock, seen from the side, its head
>    thrown back, its breath a short plume of frost touched with **pale violet**; below it, small and dark, three wolves already
>    running to the right, one behind the other. No moon anywhere.
> 6. **Pack leader** (none of them runs while it lives; accent: antique gold). The warg from the front, standing, its head level,
>    looking at us, **antique-gold** eyes; close at its two sides, a little behind and half its height, the heads of two wolves
>    pressed against its shoulders, looking the same way. Calm and close: nobody howls, nobody leaps, unlike cell 5.
> 7. **Bone-breaker** (a slow bite that breaks a limb; accent: ice white). Close up: the dire wolf's great blunt jaws from the left,
>    closed on a man's bracered forearm coming in from the right edge, bent where no arm bends, the leather split, and in the
>    split one clean **ice-white** end of bone. The rust fur and the dark mane fill the left side.
> 8. **Dread howl** (a howl that breaks men's nerve; accent: sickly green). A row of three pikes and a kettle hat dropped on the ground
>    in front, abandoned, a man's **sickly-green** scarf still tied to one shaft; behind them, big and dark, the maned head and
>    throat of the dire wolf thrown back, jaws wide to the sky. The dropped arms tell the fear. No moon.
> 9. **Shake and fling** (seizes a man and throws him; accent: tangerine). A man in mail in the air, upside down, arms and legs loose,
>    his nasal helmet on, his **tangerine** surcoat flying up round his chest; under him at the left the dire wolf, its head just
>    swung over its shoulder, jaws open from letting go. He is whole, thrown like a sack.
> 10. **Bloodlust** (each kill drives it to the next; accent: deep crimson). The dire wolf's head and chest from the front, coming
>    straight at us, the head lowered, the whole muzzle and the bottom of the mane wet with **deep crimson**; behind it on the
>    ground, small, a man's boots and an empty hand of someone lying still.
> 11. **Hide like iron** (its wounds do not bleed; accent: copper). The dire wolf's scarred flank and shoulder, filling the middle
>    like a landscape of rust fur; across it a cleaver blade is stopped with its edge **chipped and bent**, a bright **copper**
>    spark where it struck; the cut under it a dry pale line, not a drop of blood. The cleaver's hand comes in from the right edge.
> 12. **Scatter the bones** (the dead kept from rising; accent: moss green). A heavy hobnailed boot, the leg cut off by the top edge,
>    a **moss-green** wrapping round its shin, kicking through a heap of yellowed bones; a jawless skull, two ribs and a finger
>    bone fly to the right, a rusted sword hilt stays in the dust. Bones only: not a snake, not a whole skeleton.

## Sheet C: the spiders, and two of the boars' (12 cells, 4 across and 3 down; painted and in, 2026-12-21)

38d's: the giant spider, the spitting spider, the broodmother and her young; the last two cells are the boars' (38e), so that
sheet comes out even. **Cut** with `--grid=4x3 --size=48` (Scuttle back and Blind rage with `--bg=1d1d1d`), then as sheet A; the passives come off `TO_PAINT`.

| Cell | Name | File |
|---|---|---|
| 1-4 | Pounce, Reel in, Eight eyes, Acid spatter | `pounce`, `reel_in`, `eight_eyes`, `acid_spatter` |
| 5-8 | Scuttle back, Corrosive, Spawn spiderlings, Cocoon | `scuttle_back`, `corrosive`, `spawn`, `cocoon` |
| 9-12 | Silk the ground, Mother of the brood, Bristling, Blind rage | `silk_the_ground`, `mother_of_the_brood`, `bristling`, `blind_rage` |

<!-- paint: art_source/gemini/monster_icons/sheet_c.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/beasts/spider_black.png; art_source/gemini/beasts/spider_spitting.png; art_source/gemini/beasts/spider_skullback.png; art_source/gemini/beasts/spiderling_design.jpeg; art_source/gemini/beasts/boar_razorback.png | prefix: Create an image, 4:3, painted in exactly the same style as the first two attached sheets. | grid: 4x3 | note: the spiders' icons and two of the boars'; the last five attachments only show what the beasts look like -->
> [the monster icon style above]
>
> **This sheet has 12 icons, not 16: exactly 4 across and 3 down**, equal square cells, everything else as said above. The
> first two attached sheets are the **style**. The other five are figures of five beasts, attached **only to show what each
> looks like**: paint them in the style of the first two, larger and in full detail, never as pixels and never in rows of
> poses. They are, in order:
> - the **giant spider**: glossy black, a round body, long thin legs, small red eyes;
> - the **spitting spider**: bone-white, high on very long legs, pale swollen venom sacs showing under its skin;
> - the **broodmother**: huge, brown and hairy, a pale mark like a skull on the back of her great round abdomen;
> - the **spiderling**: her young, no bigger than a cat, all legs, fuzzy, grey-brown;
> - the **razorback**: a boar as high as a man's chest, slate-grey and scarred, a ridge of long stiff bristles like blades
>   down its spine, two pairs of yellowed tusks, the lower ones curling back almost into rings.
> Every spider has exactly eight legs, no feelers and no pinched waist: none is an ant, a crab or a tick.
>
> The 12 icons, left to right, top to bottom:
>
> 1. **Pounce** (a leap from far off onto one man; accent: vermilion). Seen from below and in front, as the man under it would:
>    the giant spider in the air coming down at us, all eight legs spread wide like a hand, fangs open in the middle of the
>    cell, a **vermilion** hourglass mark on its belly. Nothing under it but a few falling leaves.
> 2. **Reel in** (drags a caught man along its silk; accent: pearl white). A man on his side, in a leather jack and an iron nasal
>    helmet, his legs wound in web, slides over the dirt from right to left on a taut **pearl-white** thread, his fingers
>    clawing at a root; at the left edge only two black front legs and the end of the thread between them.
> 3. **Eight eyes** (sees all round itself; accent: ruby). The giant spider's face alone, straight from the front, very close: two
>    great **ruby** eyes, two smaller beside them and four little ones above, wet and round; in the two biggest a tiny
>    reflection of a man with a raised sword, one in each. Dark hair round them, the tops of the fangs below.
> 4. **Acid spatter** (a splash that eats at everyone near; accent: lime green). A round iron shield lying face up on a patch of
>    dirt, a splash of **lime green** burst across it like a dropped egg, drops flying out to the four sides, each eating a smoking
>    hole where it lands: one in the shield's rim, one in a leather glove beside it. No spider in the cell.
> 5. **Scuttle back** (away before anyone can strike; accent: cobalt blue). The spitting spider seen from the side running
>    **backwards** to the left, its long white legs a tangle, its face still toward the right; in front of it an axe has just
>    bitten into the empty ground, a **cobalt-blue** rag tied round its haft, held by a fist from the right edge.
> 6. **Corrosive** (its spit ruins armour; accent: verdigris). A steel breastplate standing on the ground, seen from the front, empty
>    and set down on its lower rim like a bell, half eaten away: a hole with ragged edges in its middle, green trails running
>    from it down the steel, everything round the hole turned to flaking **verdigris**. Unlike cell 4: one thing, no splash.
> 7. **Spawn spiderlings** (her young pour out of her; accent: honey yellow). The broodmother from behind, her great abdomen with its
>    pale skull mark filling the upper half; from under it five or six fuzzy spiderlings spill toward us down a small heap of
>    torn **honey-yellow** egg silk, the nearest one largest, all legs.
> 8. **Cocoon** (a man wrapped and out of the fight; accent: dusty rose). A man-sized bundle of white silk hanging head up from a
>    bare branch at the top of the cell, turning a little, wrapped tight and closed: only the toe of one boot and a corner of a
>    **dusty-rose** cloak stick out at the bottom; one long brown hairy leg from the left edge still lays a thread on it.
> 9. **Silk the ground** (webbed ground that holds whoever stops on it; accent: silver). Seen from above at a slant: a patch of dark
>    grass covered by a wide, sagging sheet of web, **silver** with dew along its threads; an iron-shod boot, the leg cut off by
>    the top edge, stuck in the middle and pulling the web up in a tent.
> 10. **Mother of the brood** (they are brave while she lives; accent: warm brown gold). The broodmother from the front, low, her front
>    legs curved out round a cluster of five spiderlings that huddle under her face, their small eyes and hers lit the same
>    **warm brown gold**. Close and guarding: unlike cell 7, nobody comes out of anybody.
> 11. **Bristling** (a wound makes its next blow harder; accent: fire red). The shoulder and neck of an ordinary **brown boar** from the
>    side, one arrow stuck in it, every bristle on the ridge standing straight up like a brush, their tips **fire red** in the
>    light; its small eye rolled back toward the arrow. Not the razorback: short bristles, brown hide.
> 12. **Blind rage** (hurt, it stops at nothing; accent: burnt orange). The razorback's head from the front, crashing through a wall
>    of split wooden palings straight at us, both eyes screwed shut and streaming, its curled tusks full of splinters, its
>    breath a cloud lit **burnt orange**. The broken wood flies out toward the edges.

## Sheet D: the boars (9 cells, 3 across and 3 down)

38e's, all but *Bristling* and *Blind rage* (sheet C). **To cut**: `--grid=3x3 --size=48`, then as sheet A; `sire_of_the_sounder`
comes off `TO_PAINT`. The boar's Trample is saved as **`boar_trample`** (`trample` is the centaurs' skill, painted already), and
`GameData.ACTIONS["trample"]`'s `icon` takes that name.

| Cell | Name | File |
|---|---|---|
| 1-3 | Charge, Toss, Trample | `charge`, `toss`, `boar_trample` |
| 4-6 | Stand at bay, Shoulder barge, Sire of the sounder | `stand_at_bay`, `shoulder_barge`, `sire_of_the_sounder` |
| 7-9 | Razor sweep, Gouging run, Shake it off | `razor_sweep`, `gouging_run`, `shake_it_off` |

<!-- paint: art_source/gemini/monster_icons/sheet_d.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/boar_great.png; art_source/gemini/beasts/boar_razorback.png | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 3x3 | note: the boars' icons; the last three attachments only show what the beasts look like -->
> [the monster icon style above]
>
> **This sheet has 9 icons, not 16: exactly 3 across and 3 down**, equal square cells, everything else as said above. The first
> two attached sheets are the **style**. The last three are figures of three beasts, attached **only to show what each looks
> like**: paint them in the style of the first two, larger and in full detail, never as pixels and never in rows of poses.
> The three must never be taken for one another:
> - the **wild boar**: brown, compact, a short bristly ridge, short yellow tusks; an ordinary boar of the woods;
> - the **great boar**: twice its bulk, dark brown, a thick neck, a mane of coarse bristles, old scars, **tusks as long as
>   daggers**;
> - the **razorback**: as high as a man's chest, slate-grey and half bald, a ridge of **long stiff bristles like iron blades**
>   down the whole spine, two pairs of yellowed tusks, the lower ones curling back almost into rings.
> None is a rhinoceros, a warthog, a pink pig or a demon with glowing eyes; all have tusks, never horns.
>
> The 9 icons, left to right, top to bottom:
>
> 1. **Charge** (a straight run that ends in the tusks; accent: bright orange). The wild boar from the side at full gallop from left
>    to right, head down, all four feet bunched under it, clods flying behind; before it, at the right edge, the lower half of
>    a man bracing, one boot sliding back, a **bright orange** sash whipping from his belt. A long furrow behind the boar.
> 2. **Toss** (throws a man over its back; accent: turquoise blue). The wild boar from the side, front legs braced, the head just flung
>    up and back; above it, in the air over its back, a man in a leather jack and an iron nasal helmet turns heels over head, his
>    **turquoise blue** neck cloth hanging upward past his face. The boar small and low, the man high.
> 3. **Trample** (straight through a line of men; accent: mustard yellow). The great boar from the front and a little above, coming at
>    us out of its own dust between two men who fall away to the two sides, each cut off by a side edge, a kite shield painted
>    **mustard yellow** split under its front hoof. It does not look at either of them.
> 4. **Stand at bay** (whoever steps up is gored first; accent: forest green). The great boar backed against a fallen, **forest-green**
>    mossy trunk, facing us low, hooves dug in, foam on its tusks; in the dirt before it three spearheads point in from the
>    bottom edge and stop short, none touching it. It stands and waits: nothing moves.
> 5. **Shoulder barge** (its whole weight sends a man back; accent: brick red). Seen from the side: the great boar's shoulder, turned
>    sideways, has just struck a man in mail whose helmeted body bends round it, both feet off the ground, driven to the right
>    into a second man's **brick-red** shield behind him. The shoulder strikes, not the tusks: the head is turned away from us.
> 6. **Sire of the sounder** (the others strike surer near it; accent: hazel gold). The great boar standing in profile, huge and still,
>    on a small rise; pressed along its flank and under its chin three wild boars less than half its height, all facing the same
>    way as it, their eyes and its eye one **hazel gold**. A family, not a fight.
> 7. **Razor sweep** (slashes everyone round it; accent: carmine). Seen from straight above: the razorback's long grey back with its
>    ridge of blades in the middle, its head swung hard to the right, and round it from left to right a broad half ring of cut
>    grass and **carmine** drops, with the toes of three men's boots just outside it. The curve of the slash is the picture.
> 8. **Gouging run** (through one man and out behind him; accent: ultramarine). The razorback from behind, running **away** from us into
>    the dark, its ridge standing; in front of us, where it has passed, a man on his knees seen from behind, helmet bowed, one
>    hand to his side, his long **ultramarine** cloak ripped from hem to shoulder.
> 9. **Shake it off** (breaks every net and grip; accent: seafoam). The razorback from the front, its whole body twisted in a violent
>    shake, water and mud flying in a ring; a torn rope net the pale green of **seafoam** bursts into pieces round it, one shred
>    still on a tusk, a snapped wooden stake in the air. Its eyes shut, its ears flung out.

## Sheet E: the undead's actions (16 cells, 4 across and 4 down)

38f's sixteen: the ranks' signatures, the lords' three each, and **Wrench it free**, the living's answer to a pilum in the shield.
**To cut**: `--grid=4x4 --size=48`, then as sheet A: each action's `icon` in `GameData.ACTIONS` takes its own id.

| Cell | Name | File |
|---|---|---|
| 1-4 | Heap of bones, Grave-cold arrow, Lock shields, Pilum in the shield | `heap_of_bones`, `grave_cold_arrow`, `lock_shields`, `pilum_in_the_shield` |
| 5-8 | None shall pass, Grave grip, Sworn swap, Raider's rush | `none_shall_pass`, `grave_grip`, `sworn_swap`, `raiders_rush` |
| 9-12 | Champion's challenge, Raise the fallen, Command of the dead, Grave chill | `champions_challenge`, `raise_the_fallen`, `command_of_the_dead`, `grave_chill` |
| 13-16 | Wake the host, Word of the king, Crown's due, Wrench it free | `wake_the_host`, `word_of_the_king`, `crowns_due`, `wrench_free` |

<!-- paint: art_source/gemini/monster_icons/sheet_e.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/pixellab/anims/skeleton/idle/frame_000.png; art_source/pixellab/anims/draugr_male/idle/frame_000.png | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 4x4 | note: the undead's actions; the last two attachments only show what a skeleton and a draugr look like -->
> [the monster icon style above]
>
> The first two attached sheets are the **style**. The last two are tiny pixel figures of a skeleton and a draugr, attached
> **only to show their colours and build**: paint them in the style of the first two, larger and in full detail, never as pixels.
> The dead are of two kinds, and must never be taken for one another:
> - the **skeletons**: bare, dry, **yellowed bone** stained brown at the joints, no skin, no flesh, deep black sockets with one
>   tiny cold **pale-blue** point of light in each, worn gear of a forgotten legion: a dark green-bronze helm with broad
>   cheek-guards and a ragged crest of black horsehair, rust-black mail, rotted leather straps, a curved oblong shield;
> - the **draugr**: drowned northmen, big and heavy, **whole and fleshed**: tight **slate-blue, leathery skin** over hard muscle,
>   hollow cheeks, a grey braided beard, small dead white eyes, black nails; a round iron helm with two "spectacle" eye-guards
>   and a curtain of rusted mail, a hauberk crusted with grave rust, earth and roots caught in it.
> None is a green rotting zombie, a ghost, a mummy, a red-eyed demon, a robed necromancer or a clean anatomy model; nothing
> trails coloured smoke or magic light. Living people are mercenaries in leather, mail and iron helmets, faces dim under a
> nasal bar or turned from us.
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Heap of bones** (it falls apart on purpose, and is hard to cut; accent: pale lemon yellow). A low, tidy **mound** of yellowed
>    bones on a patch of trodden earth: ribs, long bones and a hand, and on top the skull, upright, its two pale-blue points
>    awake and watching us. A sword blade coming in from the right edge has slid off the ribs and struck only the ground; a
>    scrap of **pale lemon** cloth is caught between the bones. Collapsed, yet alert: not a grave, not scattered bones.
> 2. **Grave-cold arrow** (its hit slows a man; accent: ice blue). Close: a mail-clad upper arm and shoulder, cut off by the left and top
>    edges, with a black arrow standing in it, its grey feathers ragged; from the wound a thick crust of **ice-blue** hoarfrost
>    spreads over the mail rings in jagged ferns, and short icicles hang from the shaft. No bow, no bone in this cell.
> 3. **Lock shields** (two of the rank become a wall; accent: deep crimson). Seen straight from the front: **two** curved oblong legion
>    shields side by side, their edges overlapping, faded **deep crimson** paint worn to the wood; over the rims two bronze helms
>    with skulls in them, dim bone between the cheek-guards, and three arrows broken on the boards. The shields fill the cell.
> 4. **Pilum in the shield** (a thrown spear that spoils it; accent: grass green). A living man's round wooden shield, painted **grass
>    green**, seen three-quarters, dragged down to the ground by a long **pilum** stuck through its middle, the thin iron shank
>    **bent** under its own wooden shaft's weight, the butt in the mud; the man's leather-sleeved forearm, coming from the left
>    edge, still in the straps and pulled down with it.
> 5. **None shall pass** (whoever steps up is struck and stopped; accent: bright orange). A skeleton in rust-black mail and a bronze helm,
>    seen from the front, whole, feet wide apart between **two leaning standing stones** spotted with **bright orange** lichen, a
>    huge rusted two-handed sword held level across its body from stone to stone like the bar of a gate. Still, square, shut.
> 6. **Grave grip** (a cold hand that takes a man's strength; accent: violet). Very close: a **slate-blue** draugr's hand with black nails,
>    its forearm coming from the right edge in a rusted mail sleeve, clenched round a living man's bare forearm that comes from
>    the left edge; under the fingers his skin is dead white and round them bruised **violet**, the veins dark up to his elbow; his
>    own fingers hang open and slack.
> 7. **Sworn swap** (a guard takes his comrade's place; accent: marigold yellow). Seen from a little above: a big draugr with a raised round
>    shield painted **marigold** strides to the front, seen from the front; past his hip, going the other way and half hidden by
>    him, a skeleton steps back into the dark, its back to us. Two sets of footprints in the mud cross in an X between them.
> 8. **Raider's rush** (runs in and chops from far off; accent: turquoise). Seen from the side, low: a draugr in full run from left to right,
>    leaning far forward, mud flying, a **very long two-handed axe** swung out ahead of him at the full length of its haft, a
>    **turquoise** wool cloak streaming flat behind; the axe head alone reaches the right edge. Speed and length are the picture.
> 9. **Champion's challenge** (names one man, who may fight no one else; accent: royal blue). A towering draugr in green-aged bronze plate and
>    spectacle helm, seen from the front from the waist up, one arm stretched straight toward us, pointing a great rusted
>    greatsword over our heads by its hilt so its point comes at us, foreshortened; a torn **royal blue** baldric across the
>    breastplate. A man called out, not a man struck.
> 10. **Raise the fallen** (a dead man stands up against his friends; accent: blood red). A **slate-blue** hand, palm up, fingers curling, hangs
>    in from the top right edge at the end of a mailed arm; below it, from a patch of churned mud, a slain mercenary is
>    getting up on one elbow and one knee: his own iron nasal helmet and quilted jack, a **blood-red** scarf at the neck, but
>    the face under the nasal is **bare skull** and the hand on the ground is bone. One body, half risen, in a living man's gear.
> 11. **Command of the dead** (one of his moves at his word; accent: emerald green). A draugr lord's head and shoulders from behind at the
>    lower left, cut by the bottom edge, his arm out, the hand in a rusted mail mitten with one finger pointing right; at the
>    end of the gesture, small and whole, a skeleton in a bronze helm lunges the way he points, spear forward, a strip of
>    **emerald** cloth on its shaft. The order goes from the large hand to the small figure.
> 12. **Grave chill** (every hand near him stiffens; accent: cyan). Seen from above at a slant: an iron-shod draugr's boot, cut by the top
>    edge, planted in the middle of a patch of dark grass; from it the grass is frozen stiff in a **star of white-cyan rime**, and at
>    the patch's rim three living men's dropped weapons, a sword, an axe and a spear, lie furred with the same frost. Frost on
>    things, no mist, no drawn ring.
> 13. **Wake the host** (three dead claw up round their king; accent: ochre gold). A bare burial mound, dark earth, seen from the front: out
>    of three cracks in it come, at three different heights, a bony arm gripping a rusted sword, a skull in a bronze helm
>    with one shoulder through, and a skeleton out to the waist pushing itself up on both hands; on the mound's top, thrust
>    into the soil, a king's **ochre-gold** banner pole with a rag on it. Three at once is the picture: unlike cell 10.
> 14. **Word of the king** (one word and men freeze with dread; accent: magenta). Seen from the front: a living soldier alone, whole, rigid,
>    arms clamped to his sides, his sword fallen at his feet, his dim face under the nasal bar wide-eyed with the mouth open;
>    his **magenta** cloak and the dust round his boots are blown straight back, away from us, as by a great voice from where we
>    stand. At the bottom edge, near us and dark, only the three broken points of an old crown.
> 15. **Crown's due** (he takes a man's life for his own; accent: ruby). Very close: a draugr king's armoured hand in green-aged bronze plate,
>    coming from the top right edge, laid flat on a living man's mailed chest, which is cut off by the left and bottom edges;
>    between the fingers thin threads of **ruby** blood run **upward**, along the bronze and into the seams of the gauntlet, whose
>    dead blue wrist has turned a living pink. No fangs, no goblet.
> 16. **Wrench it free** (a man pulls the pilum out of his shield; accent: warm tan). The living man's answer to cell 4: seen from the side, a
>    mercenary in a **warm tan** quilted jack and an iron helmet, whole, one boot braced against the front of his plain dark
>    shield lying on the ground, both hands on the shaft, wrenching the bent pilum out in a burst of splinters; its barbed
>    point is just coming free. Effort and splinters, not a throw.

## Sheet F: the undead's passives (15 cells, 5 across and 3 down)

38f's fourteen, and the emblem of their branch. **To cut**: `--grid=5x3 --size=48` into `assets/ui/skill_icons/`; the fourteen come off
`TO_PAINT` in `tests/progression_test.gd`, and `GameData.SKILL_BRANCHES["undead"]`'s `icon` takes `undead_branch`.

| Cell | Name | File |
|---|---|---|
| 1-5 | Reassemble, Dogged, Ranked volley, Legion drill, Over the ranks | `reassemble`, `dogged`, `ranked_volley`, `legion_drill`, `over_the_ranks` |
| 6-10 | Grave oath, Unfeeling, Lord's shield, Long reach, Deathless | `grave_oath`, `unfeeling`, `lords_shield`, `long_reach`, `deathless` |
| 11-15 | Lord of the barrow, Bound to him, The dead march at his word, Throne-sitter, the branch's emblem | `lord_of_the_barrow`, `bound_to_him`, `dead_march`, `throne_sitter`, `undead_branch` |

<!-- paint: art_source/gemini/monster_icons/sheet_f.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/pixellab/anims/skeleton/idle/frame_000.png; art_source/pixellab/anims/draugr_male/idle/frame_000.png | prefix: Create an image, wide 5:3, painted in exactly the same style as the first two attached sheets. | grid: 5x3 | note: the undead's passives; the last two attachments only show what a skeleton and a draugr look like -->
> [the monster icon style above]
>
> **This sheet has 15 icons, not 16: exactly 5 across and 3 down**, equal square cells, everything else as said above. The first
> two attached sheets are the **style**. The last two are tiny pixel figures of a skeleton and a draugr, attached **only to show
> their colours and build**: paint them in the style of the first two, larger and in full detail, never as pixels.
> The dead are of two kinds, and must never be taken for one another:
> - the **skeletons**: bare, dry, **yellowed bone** stained brown at the joints, no skin, no flesh, deep black sockets with one
>   tiny cold **pale-blue** point of light in each, worn gear of a forgotten legion: a dark green-bronze helm with broad
>   cheek-guards and a ragged crest of black horsehair, rust-black mail, rotted leather straps, a curved oblong shield;
> - the **draugr**: drowned northmen, big and heavy, **whole and fleshed**: tight **slate-blue, leathery skin** over hard muscle,
>   hollow cheeks, a grey braided beard, small dead white eyes, black nails; a round iron helm with two "spectacle" eye-guards
>   and a curtain of rusted mail, a hauberk crusted with grave rust, earth and roots caught in it.
> None is a green rotting zombie, a ghost, a mummy, a red-eyed demon, a robed necromancer or a clean anatomy model; nothing
> trails coloured smoke or magic light. Living people are mercenaries in leather, mail and iron helmets, faces dim under a
> nasal bar or turned from us.
>
> The 15 icons, left to right, top to bottom:
>
> 1. **Reassemble** (cut down, its bones stand up again; accent: teal). A skeleton **half rebuilt**: the legs, hips and spine already stand on
>    a patch of earth, and its own right arm, joined at the shoulder, is setting the skull back on the neck; the left arm's
>    bones still lie at its feet beside a broken sword, a **teal** rag round the hips. Upright and mending itself, never a mound.
> 2. **Dogged** (it follows whoever steps away; accent: rust orange). Seen from behind a fleeing man at knee height: his **rust-orange** cloak and
>    one running boot leave by the right edge; right behind him, a whole step nearer to us than he would like, a skeleton walks
>    after him in profile, unhurried, one bony hand closed on the cloak's hem. No blow: only that it will not let go.
> 3. **Ranked volley** (many bows on one man; accent: scarlet). One round target shield of a living man lying against a stump on a patch of
>    ground, seen from the front, with **five** black arrows standing in it so close together that they touch, all from the
>    same slant, their fletching **scarlet**; a sixth just arriving from the upper left. No archer in the cell.
> 4. **Legion drill** (each comrade beside it makes it safer; accent: bronze green). Seen from the side in a strict row: three skeleton
>    legionaries, whole, one behind the other's shoulder, helms, spears and shields at **exactly the same angle** as if one man
>    were painted three times, left feet forward, the shields' faces **bronze green**. A march, open ranks: not a wall of shields.
> 5. **Over the ranks** (it throws over its own side's heads; accent: sky blue). Seen from the side: at the bottom the tops of three bronze
>    helms with black crests, cut off by the bottom edge; high over them a long pilum in flight from left to right, a strip
>    of **sky-blue** cloth fluttering from its shaft, and at the left edge the bony arm that has just let it go, fingers open.
> 6. **Grave oath** (its neighbour's fall makes it stronger; accent: amber). A skeleton warden on one knee in profile, mail and helm, its forehead
>    against the pommel of a great rusted sword planted upright, one bony hand laid on a comrade's skull on the ground
>    before it, a string of **amber** beads wound round that hand. Grief and a promise: the head is bowed, nothing moves.
> 7. **Unfeeling** (the first wound does nothing; accent: moss green). A draugr's bare **slate-blue** chest and shoulders from the front, cut off by
>    the edges below the neck and at the ribs, a living man's sword run in to half its blade just under the collarbone: **no
>    blood**, only a trickle of dry earth, and **moss green** growing round older holes; his own hand, thumb and one finger, holds
>    the blade as one picks off a burr.
> 8. **Lord's shield** (safer beside his lord; accent: imperial purple). A draugr huscarl from the front at the right, his round iron-bossed shield
>    held out **not before himself but across** the left half of the cell, where behind it only an old lord's **purple** cloak and the
>    hilt of his sword show, cut by the left edge. The guard looks at us, the lord is hidden.
> 9. **Long reach** (its axe strikes from two paces off; accent: copper). Seen from the side: a very long axe haft runs level across the whole
>    cell from a draugr's two slate-blue hands at the left edge to a broad bearded blade of bright **copper**-edged iron at the
>    right, and under its middle a living man's short sword, thrust from the right edge, ends in the empty air far short of
>    the hands. The length of the one against the other is the picture.
> 10. **Deathless** (a killing blow leaves him standing; accent: fire red). A draugr champion from the front, whole, on one knee and **getting
>    up**, plate split open from shoulder to hip, three broken spears and an axe standing in him, one gauntlet on the ground
>    and the other already on his greatsword; behind the spectacle guards his white eyes are open, a **fire-red** sash hangs cut
>    in two. In the foreground two living men's boots step back.
> 11. **Lord of the barrow** (the dead near him strike surer; accent: antique gold). The **stone doorway** of a barrow, seen from the front: two
>    uprights and a lintel under turf; in it, filling it, a draugr lord standing with his hands on the pommel of a mace, a heavy
>    **antique-gold** ring round his neck; on either side of the door a skeleton stands to attention, turned toward him, half
>    his height. A lord at home, at rest.
> 12. **Bound to him** (when he falls, the skeletons falter; accent: hot pink). A draugr's **slate-blue** fist, coming down from the top edge, holds a
>    bundle of **hot-pink** cords, dyed sinew; each runs down to the wrist or the neck of one of three small skeletons below;
>    **one cord has snapped**, and its skeleton is sagging apart at the knees while the other two still stand straight.
> 13. **The dead march at his word** (all of them faster at the start; accent: lime green). Seen from low in front: many bony feet and shin bones
>    in rotted sandals, all striding at us in step over a patch of mud, the first foot huge and lifted, spear butts between
>    them, the bodies cut off by the top edge above the knees; crushed under the nearest heel a **lime-green** sprig of fern.
> 14. **Throne-sitter** (unmoved, his armor mends; accent: lapis blue). A barrow king from the front, whole, seated on a high-backed seat of rough
>    stone slabs, green-aged bronze plate, a helm with a mask of beaten gold, a mace across the knees; roots have grown over
>    his feet and round the arms of the seat, and on his breastplate a great dent is closing, its edges drawn together with
>    bright new metal; a **lapis-blue** mantle on the shoulders. He has not moved in a thousand years.
> 15. **The emblem of the undead** (the sign of the whole kind; accent: bone white). No scene: one bold emblem, centred. A skull from the front in
>    an old bronze legion helm with broad cheek-guards, a pale-blue point deep in each socket, over two crossed rusted swords,
>    points down, with a sprig of dry grave ivy through the teeth. Simple and heavy: the **bone white** face is the brightest thing on
>    the sheet and must read at the smallest size.
