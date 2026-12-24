# The monsters on the leash: 36 icons (step 43e)

**Painted, cut and in the game (2026-12-24).**

What the six monsters a bear-leader tames learn (`docs/pets.md`, *Monsters*): five skills each, the last of them an action nobody else has, and an emblem for each one's branch. **Three sheets of twelve**, four by three, two kinds a sheet, so that each animal
stays the same through its six cells. Until they are painted each borrows the beasts' emblem. `icon_lessons.md` is in the style of `taming_icons_prompts.md`, used here as it is.

| Sheet | Cells, left to right, top to bottom |
|---|---|
| `sheet_h` | `thicker_thread`, `a_longer_drop`, `slow_poison`, `feels_the_thread` / `silk_bandage`, `pet_tame_spider`, `a_truer_eye`, `more_where_that_came_from` / `down_to_the_bone`, `up_the_wall`, `eat_the_blade`, `pet_tame_spitter` |
| `sheet_i` | `carries_farther`, `a_new_hill`, `digs_deeper`, `ten_times_its_weight` / `undermine`, `pet_tame_ant`, `jaws_like_a_vice`, `any_friend_is_brood` / `slow_and_sure`, `its_own_queen`, `carry_them_out`, `pet_tame_ant_soldier` |
| `sheet_j` | `longer_bound`, `by_the_scruff`, `one_pack`, `they_all_come` / `cull_the_stray`, `pet_tame_warg`, `a_wider_path`, `resin_and_mud` / `a_ton_behind_it`, `sire_of_them_all`, `broadside`, `pet_tame_great_boar` |

Cut each with `tools/cut_icon_sheet.gd`, `--grid=4x3 --size=48 --bg=1c1c1c`, into `assets/ui/skill_icons/`; then take the names off `TO_PAINT` in `tests/progression_test.gd`, and the `"icon"` off the six branches in `GameData.SKILL_BRANCHES`.

<!-- paint-style: monster leash style -->
> A sheet of 12 skill icons for a grim, low-fantasy mercenary game, arranged as an exact grid of 4 columns and 3 rows of equal square cells separated by thin near-black lines. Each cell is one small scene, centred, with a clear margin all round so nothing touches the
> cell's edge but what comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two attached sheets (never pixel art): bold, simple silhouettes that read at a very small size (48 pixels), a dark outline around each thing,
> detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong, saturated accent colour
> of its own**, named in its cell. Grim, weathered, true to life. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no drawn lines for sound, speed or pain.
>
> **People:** an arm or a leg comes in from the cell's edge, where its body is; a body is either whole, head and all, or cut off by the cell's own edge. A face is dim under a nasal bar or a hood, with the nose, the cheek and the teeth showing, never a flat black hole; or
> we see the person from behind. **Ground:** a small patch of bare earth in the middle of the dark background, never reaching the cell's edges. **Legs are counted:** a spider has eight, four on each side, an ant has six, three on each side, and every one of them that can be seen is joined to the body in front of the
> belly, never to the belly. **A plain medieval world:** nothing in it is machine-made or modern.
>
> **These beasts are tame**, and each wears one thing that says so, named with the animal: it is the same in every cell. They are still dreadful to look at; nobody in the picture is hurt by them but the enemy.
>
> The first two attached sheets are the **style** alone: copy nothing from them. The others are pixel-art figures, attached **only to show what each animal looks like**: paint it in the style of the first two, larger and in full detail, never as pixels.

## 1. The spider and the spitting spider (`sheet_h`)

<!-- paint: art_source/gemini/pets_icons/sheet_h.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, landscape 4:3, painted in exactly the same style as the first two attached sheets. | grid: 4x3 | note: count the legs: eight, four on a side -->

> [the monster leash style above]
>
> **The spider** (cells 1 to 6): as big as a sheepdog and **velvet black**, thick-legged, the round belly marked with one **pale grey blotch like a thumbprint**, a cluster of small round eyes like wet currants, short brown fangs; a **blue-and-white checked kerchief**, very clean, is knotted round the narrow waist between head and belly.
> **The spitter** (cells 7 to 12): quite another animal, **sulphur yellow barred with soot**, flat and wide like a crab, front legs much longer than the rest and held up before it, a swollen throat under two long hollow fangs that point forward; it wears a **little cracked leather muzzle-strap, unbuckled and hanging** at one side.
>
> The 12 icons, left to right, top to bottom:
>
> 1. **Thicker thread** (its web is ready sooner; accent: ice blue). Close, no spider but the tip of one black leg at the top: a twisted cable of silk as thick as a wrist runs down through the cell, **ice blue** in the light, made of a hundred threads that part and join again; a two-handed sword has been brought down on it from the
>    right, and the cable has only bent, and the blade is stuck.
> 2. **A longer drop** (leaps farther; accent: dawn pink). From below, looking straight up: the spider falls toward us out of the dark with all eight legs flung wide, belly behind, the kerchief's ends standing up, on one long thread that goes back to a tiny square of **pink** sky at the top.
> 3. **Slow poison** (its venom works longer; accent: bruise violet). A forearm, bare, lies across the cell from the left edge, palm up; on the wrist two small neat holes, and from them, under the skin, **violet** veins branch up toward the elbow like the roots of a tree, darker at the start, still thin at the ends. The hand is
>    half closed on nothing.
> 4. **Feels the thread** (surer of whoever is caught; accent: silver). From the side: the spider sits with its back to us at the left, quite still, one foreleg resting on a taut **silver** thread as a musician rests a finger; the thread runs across to the right edge, where, very small, a man wound to the waist in web has just moved
>    his hand.
> 5. **Silk bandage** (closes a friend's wound; accent: clean white). Close: a mercenary's bare shoulder with a long red gash comes in from the right edge, his bearded jaw above it clenched, cut off by the top; two black velvet forelegs hold the arm still, as careful as a mother, and a third lays bands of **white** silk over the gash
>    in neat, slanting, overlapping turns.
> 6. **The spider**, the emblem of the branch (accent: the kerchief's blue). No scene: the spider seen from straight above, symmetrical, four legs to each side, bent like a crown, the thumbprint on its belly and the **checked kerchief** round its waist.
> 7. **A truer eye** (blinds more surely; accent: acid yellow-green). The spitter's face from the front, filling the cell, cocked a little to one side, one big eye shut and the other wide and round, exactly like an archer's; both long fangs level at us, a single bright drop of **yellow-green** at the tip of each.
> 8. **More where that came from** (spatters again sooner; accent: lime green). From the side: the spitter reared back on its hind legs, the throat blown up like a frog's to three times its size, so tight that the **lime green** inside shines through the skin; below its chin the ground still smokes from the last time.
> 9. **Down to the bone** (its acid burns deeper; accent: raw salmon red). Close: an iron breastplate lies on the ground, face up, with a hole eaten through it as big as a plate, its edges run like candle wax; through the hole one sees the leather under it eaten too, and under that three **salmon-red** ribs of a side of beef somebody
>    had stored there. Two last drops still hiss at the rim.
> 10. **Up the wall** (gets back farther; accent: brick orange). From below: a wall of rough **orange** brick in torchlight going up out of the picture, and the spitter already three quarters of the way up it, seen from behind and beneath, looking down over its shoulder at two spear points that come in from the lower edge and do not reach.
> 11. **Eat the blade** (a weapon does less from now on; accent: poisonous jade). Close: a good broad sword held upright by a mailed fist from the lower edge; halfway up, **jade-green** spittle hangs on it, and there the edge has gone to lace, pitted and thin as a rotten leaf, and the point above it has begun to lean over.
> 12. **The spitting spider**, the emblem of the branch (accent: sulphur yellow). No scene: the spitter from the front, low, symmetrical, both long forelegs raised like the arms of a priest, throat full, fangs forward, the unbuckled strap hanging at its left.

## 2. The gold ant and the ant soldier (`sheet_i`)

<!-- paint: art_source/gemini/pets_icons/sheet_i.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, landscape 4:3, painted in exactly the same style as the first two attached sheets. | grid: 4x3 | note: count the legs: six, three on a side; the soldier must not look like the worker -->

> [the monster leash style above]
>
> **The worker** (cells 1 to 6): a gold ant as big as a fox, slender, high on thin legs, a small round head with short shears of jaws and long elbowed feelers, a waist like a thread, its brown shell **dusted all over with fine gold** that has rubbed off on everything near; it carries a **tiny pannier of plaited straw** on each side.
> **The soldier** (cells 7 to 12): quite another shape, as big as a hound and **blood-black**, a huge square flat-fronted head **like a closed helmet, as big as the rest of the body**, hooked jaws as long as a forearm crossing in front of it, tiny feelers, thick short legs; round one jaw is a **green ribbon**, tied in a bow by somebody who
> meant it.
>
> The 12 icons, left to right, top to bottom:
>
> 1. **Carries farther** (its acid reaches farther; accent: vinegar yellow). From the side: the worker, its belly curled forward under itself between its legs, squirts one long thin **vinegar-yellow** arc that crosses the whole cell from the left and breaks, at the right edge, on the cheek-piece of a helmet whose owner has turned his head away.
> 2. **A new hill** (the company counts as its swarm; accent: hearth orange). From above: a neat hill of brown earth, and coming home to it, in one line one behind another, a gold ant, a dog, a booted leg cut off by the edge, a gold ant, another boot: all their tracks run in the same little road; the hole at the top glows **hearth
>    orange**, for somebody has made a fire in it.
> 3. **Digs deeper** (comes up farther off; accent: coal and one seam of turquoise). The ground cut open like a loaf: a thin crust of turf on top with a man standing on it, looking the wrong way, and under him, down through layers of brown, grey and one bright **turquoise** seam, a long tunnel that goes down, far under his feet, and up
>    again behind his back, where two feelers are just coming out of the grass.
> 4. **Ten times its weight** (hauls away more surely; accent: tomato red). From the side: the worker walks off to the left, not even bent, holding high over its head in its little jaws a whole knight in a **tomato-red** surcoat by the belt, folded over like a sack, arms and legs hanging down on both sides of it.
> 5. **Undermine** (takes the ground from under them; accent: pale sand). From the side, close: a big man in greaves has sunk to the knees in a funnel of sliding **pale sand** in the middle of hard ground, arms out, his face-plate looking down; at the bottom of the funnel, between his shins, two golden feelers and a pair of small shears.
> 6. **The gold ant**, the emblem of the branch (accent: pure gold). No scene: the worker from the side, heraldic, one foreleg lifted, feelers in two clean curves, the straw panniers on its sides and a single **gold** nugget in its jaws.
> 7. **Jaws like a vice** (locks on more surely; accent: rust red). Very close: the soldier's two hooked jaws from left and right have closed on an iron-shod shin in the middle of the cell, crossed behind it, and the greave has folded inward between them like paper, **rust red** along the crease.
> 8. **Any friend is brood** (guards whoever stands by it; accent: cornflower blue). From the front: the soldier stands square with its helmet of a head lowered to the ground like a door, and behind it, peering over the top, close together, three faces: a dog with one ear up, a small round woman in a **cornflower-blue** hood, and an old man
>    with a bandage. A mace has just broken on the door.
> 9. **Slow and sure** (crushes harder; accent: molten copper). Close: a round iron helmet, empty, between the soldier's jaws like a nut in a cracker, already oval, with a crack running over the crown in which the bent metal shines **copper**; behind, quite calm, one small black eye.
> 10. **Its own queen** (never wavers while its handler stands; accent: royal magenta). Seen from low behind the soldier, that stands in the foreground like a rock in a river: before it, on a camp stool, whole, facing us, sits a stout old bear-leader mending a sock, with a **magenta** shawl over the shoulders; arrows stand in the ground
>     all round, and neither of the two has moved.
> 11. **Carry them out** (runs with a wounded friend; accent: moon-pale blue). From the side, running to the left: the soldier with all six legs in motion, its terrible jaws closed as gently as two hands round a young mercenary's waist, who lies in them on his back like a child asleep, whole, one arm hanging, a **pale blue** cloak trailing in
>     the grass.
> 12. **The ant soldier**, the emblem of the branch (accent: the ribbon's grass green). No scene: the soldier's head alone, from the front, square and symmetrical as a great helm, jaws crossed below it like two sabres, the **green** bow on the left one.

## 3. The warg and the great boar (`sheet_j`)

<!-- paint: art_source/gemini/pets_icons/sheet_j.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, landscape 4:3, painted in exactly the same style as the first two attached sheets. | grid: 4x3 | note: the warg is no wolf: hunched like a hyena, heavy in front; the great boar is as big as a pony -->

> [the monster leash style above]
>
> **The warg** (cells 1 to 6), and it is no wolf: as high as a man's ribs, **heavy in front and low behind like a hyena**, a thick bent neck, a short blunt muzzle with the lower teeth outside the lip, small round ears, coarse **dark umber fur with a black crest** down the spine, dull red eyes; round its neck hangs a **child's wooden rattle on a
> cord**, from when it was small. **The great boar** (cells 7 to 12): **as big as a pony**, a hump of muscle over the shoulders, its head carried low, hide plated with cracked **ash-grey mud and amber resin**, one torn ear, tusks as long as daggers past the snout; on its back, much too small, is still tied the **red blanket** it was
> carried home in.
>
> The 12 icons, left to right, top to bottom:
>
> 1. **A longer bound** (leaps farther; accent: river teal). From the side: the warg at the top of its leap over a whole gully, stretched out from the left bank to the right, belly to the ground far below it, where a **teal** stream runs; its hind feet have not left the one edge out of sight, and its forefeet are already over the other.
> 2. **By the scruff** (pulls down more surely; accent: wine red). From the side: a tall warrior in a nasal helm, whole, bends backward over nothing, arms out, both feet leaving the ground; behind him the warg has his **wine-red** cloak and the collar under it bunched in its jaws, and is walking backward.
> 3. **One pack** (its handler and the other animals keep their nerve; accent: firelight gold). Seen from behind, sitting in a row on a ridge against a pale **golden** dusk: a small dog, a person in a hood with an arm over the next one's neck, and that is the warg, twice as high as either, and beyond it a hog with a bent ear. All four look the
>    same way.
> 4. **They all come** (its howl sends every animal at the prey; accent: horn white). The warg's head and crest from below, thrown back against the dark, mouth wide, the wooden rattle flung up; under it, small, streaming out of the dark from both sides toward the middle, a wolfhound, a caracal, a hog and a spider, side by side, with one
>    **white** eye each.
> 5. **Cull the stray** (takes whoever stands alone; accent: cold steel blue). From high above: a tight round knot of shields and spears at the lower left, seen from the top, and far from it at the upper right one single man with his shield, **steel blue** shadow all round him; and between the two, already past the knot, low, the warg,
>    who has not looked at them once.
> 6. **The warg**, the emblem of the branch (accent: dull red of the eyes). No scene: the warg's head and hunched shoulders in profile, facing right, crest up, lower teeth showing, the wooden rattle on its cord under the throat.
> 7. **A wider path** (runs farther through them; accent: trampled poppy red). From above and behind: a straight road a cart's width broad has been laid through a field of standing barley and **red** poppies, everything flat and combed the one way; along it lie two shields and a boot; at its far end, small, the red blanket is going away.
> 8. **Resin and mud** (armor; accent: glowing amber). Very close: the boar's shoulder fills the cell, plate over plate of cracked grey mud, pine needles in the cracks and thick **amber** resin welling between the plates, lit from behind like church glass; a broken knife blade is stuck in the resin like a fly.
> 9. **A ton behind it** (shoves more surely; accent: splintered yellow pine). From the side: the boar's hump and lowered head have gone through a barricade of fresh **yellow** planks as if it were a hedge; the beams stand out before it like straws, and in front of them two men in face-plates are sitting down in the air.
> 10. **Sire of them all** (its handler and the other animals strike more surely; accent: oak-leaf green). From the front: the boar stands on a mound under an oak bough whose **green** leaves crown its head, and pressed against its flanks and under its chin, looking out as from under a roof, sit a striped piglet, a mastiff and a thin
>     yellow dog.
> 11. **Broadside** (arrows miss whoever stands by it; accent: goose-quill white). From the side, filling the cell from edge to edge: the boar stands like a wall, a dozen **white**-feathered arrows sticking in the mud of its flank at every angle; below its belly, on the far side, one sees the four boots of two people sitting on the ground
>     with their backs against it, and a hand passing a bottle.
> 12. **The great boar**, the emblem of the branch (accent: blanket red). No scene: the great boar from the side, heraldic, facing left, hump, plates and long tusks in one black-and-ash shape, and on top of it the little square of **red** blanket, tied with string.
