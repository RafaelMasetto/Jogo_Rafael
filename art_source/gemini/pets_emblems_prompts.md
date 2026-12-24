# The animals' emblems (2026-12-24): fourteen, two sheets

**Painted, cut and in the game (2026-12-24).**

Twelve branches of the animals' own skills and the two handlers' all show the same paw print. **An emblem for each**, beside those the wild boar and the six monsters have (`pets_icons/sheet_g` to `sheet_j`): not a scene, one animal as a badge, known at 24 pixels.

| Sheet | Cells, left to right, top to bottom |
|---|---|
| `sheet_m` (4x2) | `pet_war_dog`, `pet_bull_mastiff`, `pet_elkhound`, `pet_wolfhound` / `pet_steppe_sheepdog`, `pet_war_hog`, `pet_caracal`, `bg_houndsman` |
| `sheet_n` (3x2) | `pet_mine_badger`, `pet_white_hound`, `pet_hunting_eagle` / `pet_coursers`, `pet_tame_wolf`, `bg_bear_leader` |

**When they are in** (Claude): `tools/cut_icon_sheet.gd`, `--grid=4x2` and `--grid=3x2`, `--size=48 --bg=1c1c1c`, into `assets/ui/skill_icons/`; then the `"icon": "beast"` off those fourteen in `GameData.SKILL_BRANCHES`, and their names into the emblems' check in `tests/progression_test.gd`.

<!-- paint-style: emblem style -->
> A sheet of emblems for the skills of a grim, low-fantasy mercenary game, arranged as an exact grid of equal square cells separated by thin near-black lines (how many columns and rows is said below). Each cell holds **one single emblem, no scene and no ground**: big, centred, filling four fifths of the cell, with a clear margin all round, on a plain, flat, very dark
> charcoal background. **Painted** style, as in the first two attached sheets, whose emblems (one animal alone, still as a badge) these belong beside; never pixel art: bold, simple silhouettes that must be told apart at the size of a fingernail, a dark outline, detailed but restrained shading, a clear light side and shadow side, warm firelight from the upper left. Weathered
> base colours, and **in each emblem one strong, saturated accent colour of its own**, named in its cell. The other attached pictures show what the animals look like (they are pixel art, there only for the shape, the coat and what each wears): paint those very animals, as the sheets are painted. Every animal whole or ending cleanly at the neck or shoulders in its own fur, with no wound.
> No text, no letters, no numbers, no frames, shields, wreaths or ribbons round them, no magical glow.
>
> **No two emblems alike**: some are a head, some a whole animal, some a part; the way each faces is said.

<!-- paint: art_source/gemini/pets_icons/sheet_m.png | attach: art_source/gemini/pets_icons/sheet_j.jpeg; art_source/gemini/pets_icons/sheet_i.jpeg; art_source/gemini/beasts/war_dog_design.jpeg; art_source/gemini/beasts/bull_mastiff_design.jpeg; art_source/gemini/beasts/elkhound_design.jpeg; art_source/gemini/beasts/wolfhound_design.jpeg; art_source/gemini/beasts/steppe_sheepdog_design.jpeg; art_source/gemini/beasts/war_hog_design.jpeg; art_source/gemini/beasts/caracal_design.jpeg | prefix: Create an image, 2:1, painted in exactly the same style as the first two attached sheets. | grid: 4x2 | note: eight emblems, 4 by 2; the last seven attachments only show what the animals look like -->
> [the emblem style above]
>
> **This sheet has 8 emblems: 4 columns and 2 rows.**
>
> 1. **The war dog** (accent: the neckerchief's scarlet). The whole dog, sitting bolt upright and seen from the front, its chest out like a sentry's: sandy and white, rough-haired, one ear up and **one ear folded over**, head a little on one side, the studded collar and the **scarlet** rag knotted under its chin. The curled tail makes a hook at its right.
> 2. **The bull mastiff** (accent: raw iron with one orange gleam). Its head alone, from the front, as broad as it is high, square as an anvil: tiger-striped fawn, black mask, wrinkled brow, heavy hanging lips and two lower teeth, the spiked collar below like a wall; its broken chain hangs down the middle, the last link glowing **orange** at its edge.
> 3. **The elkhound** (accent: the bell's green). The whole dog curled up, seen from above: thick grey and black fur in a perfect ring, the pale tail laid over the nose to close it, one dark eye open and looking up at us; the little **green** bell at the ring's middle.
> 4. **The wolfhound** (accent: enamel green-blue). Only the long head and the high arched neck, in profile, facing left, rising like the prow of a ship: rough slate-grey hair, a beard, a deep quiet eye; round the neck the broad collar of square plates in **green-blue** enamel.
> 5. **The steppe sheepdog** (accent: brass). The whole dog from the front, standing: a mountain of dirty-white cords that hides legs, eyes and all, wider than it is high; out of it come only the black nose, the ring of the collar's spikes like a crown fallen too low, and one **brass** bell under it.
> 6. **The war hog** (accent: the mane's red). The head and shoulders in profile, facing right, low and driving forward: black hide, the broad white band behind the ear, the iron points on its tusks, and all along the neck the bristling mane, dyed **red**, standing up like a cock's comb.
> 7. **The caracal** (accent: turquoise). The face alone, from the front, narrow and symmetrical, coming out of the dark: tawny, white chin, two black lines from the eyes to the nose, pale green eyes half shut, and **the two long black-tufted ears spread wide** like a pair of horns; below it the collar of **turquoise** beads.
> 8. **The houndsman**, who breeds and leads them (accent: oxblood red). No animal and no man: **three dog leashes of plaited leather, knotted together once in the middle**, their three loops above, their three brass clips hanging below, each clip of another size; the middle leash dyed **oxblood red**.

<!-- paint: art_source/gemini/pets_icons/sheet_n.png | attach: art_source/gemini/pets_icons/sheet_j.jpeg; art_source/gemini/pets_icons/sheet_i.jpeg; art_source/gemini/beasts/mine_badger_design.jpeg; art_source/gemini/beasts/white_hound_design.jpeg; art_source/gemini/beasts/hunting_eagle_design.jpeg; art_source/gemini/beasts/coursers_design.jpeg; art_source/gemini/beasts/wolf_grey.png | prefix: Create an image, 3:2, painted in exactly the same style as the first two attached sheets. | grid: 3x2 | note: six emblems, 3 by 2; the coursers are two heads on two necks, side by side -->
> [the emblem style above]
>
> **This sheet has 6 emblems: 3 columns and 2 rows.**
>
> 1. **The mine badger** (accent: the flame's copper-orange). Seen from the front and a little above, coming straight at us: the white face with its two black stripes makes a wedge pointing down, on both sides of it lie the two forepaws with their long ivory claws spread, and above, on its back, burns the small horn lantern, **copper-orange**.
> 2. **The white hound** (accent: the ears' deep red). The head and long neck in profile, facing right, held high and quite still: milk-white short coat with cold blue shadows, a pale silver-green eye without expression, and the long soft ear laid back, **deep red** from root to tip; one thin strand of ivy round the neck. The outline is unbroken, so that the white stands clear on the dark.
> 3. **The hunting eagle** (accent: sky blue). From the front, as it comes down: head low between the shoulders, amber eyes on us, the wings thrown up behind it in a narrow V whose tips stay inside the cell, and in front, larger than the head, **the two open feet with all their black hooks**, a cuff of **sky-blue** leather on each ankle. Not flat, not spread out like an eagle on a coat of arms.
> 4. **The coursers** (accent: crimson). Two heads on two long necks, side by side and both facing right, one a little before the other, in full run: the near one fawn with a white throat, her ears flying; the far one dark brindle with a black mask, his ears flat; the braided **crimson** and white strap joins their two collars in one shallow curve below.
> 5. **The wolf** (accent: the rope's straw gold). The head from the front, grey, lean, with a dark brow and a torn left ear, lowered, looking up at us from under it: not snarling, not tame either, making up its mind. Round its neck, half lost in the fur, a loop of **straw-gold** rope with a bitten-through end hanging down.
> 6. **The bear-leader** (accent: marigold yellow). No man and no whole animal: **the great brown forepaw of an old bear laid flat on a man's open hand**, both seen from the front, the paw three times the hand's size, its blunt claws resting on the wrist, the hand not closing and not drawing back; the arm and the leg come in from the cell's lower and upper edge; round the bear's wrist a frayed ruff of **marigold yellow** cloth.
