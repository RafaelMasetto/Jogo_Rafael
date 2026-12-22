# The monsters' own actions and passives: icons (step 38)

Every monster has actions and passives of its own since step 38 (`docs/monster_kits.md`). Until its picture is painted an
action borrows another's and a passive shows the Beast branch's emblem. One sheet a kind, as its kit comes into the game;
**sheet A: the gold ants** (38b), with *Cut them free* (38a); **sheet B: the wolves** (38c), with *Scatter the bones*.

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

## Sheet A: the gold ants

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

## Sheet B: the wolves (12 cells, 4 across and 3 down)

38c's: the wolf, the warg and the dire wolf, and the last of the actions the moment opens to anyone (*Scatter the bones*, 38a).
**To cut**: `--grid=4x3 --size=48`, then as sheet A; the four passives come off `TO_PAINT`.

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
