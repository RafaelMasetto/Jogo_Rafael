# The dwarves' actions: prompts ready to paste (step 25d, 2026-12-16)

Every sheet left of the dwarf man, and every sheet of the dwarf woman, in the order to paint them, each with its file name,
the pictures to attach (in that order: the first attached is always the set's own bare sheet, except for the bare sheet
itself) and the whole prompt, ready to paste as it is. The rules behind them are in `figures_prompts.md`.

**How to paint each one:** a new Gemini chat, Hydrogen, thinking on High; attach the pictures; paste the prompt. One
sheet per chat (a sheet must never build on another edit). Look at the picture before keeping it (below).

**Saving:** right-click the picture in the chat, *Save image as...*, and save it under the name given, in the folder given.
PNG is best; if Gemini only gives its big JPEG (2688 by 1512), save that, with the same name and `.jpg`: Claude turns it
into the PNG the import needs (1344 by 756) before baking. **The bare sheet first**: every other sheet of the set is made
from it, so attach the bare sheet exactly as you saved it.

**Look before keeping:** the figure the same size and in the same place as on the bare sheet; nothing else changed; the
background pure white (once it came back green); a weapon only in its rows, never in row 5 (the death); a shield always
on the side of the LEFT fist, never at the end of the punching arm. If Gemini answers with text ("cannot edit images"),
ask again in a new chat.

The folders: `art_source/gemini/figures/dwarf_male/` and `art_source/gemini/figures/dwarf_female/` (make it). The
references: `art_source/gemini/figures/refs/`.

## 1. The dwarf man's last sheet

**`dwarf_male/shield-buckler.png`**  attach: `dwarf_male/actions_bare.png`, then `refs/buckler_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the small round buckler of the second attached picture, held by its grip in his LEFT fist only, in rows 1 and 2 only. His left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of his belly, on the right-hand side of the figure, and it barely moves. His right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the buckler never touches it and never travels out along it. So the buckler stays in nearly the same place in all twelve frames, close in front of his left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the buckler stays back against his chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across his chest after the thrust, the buckler stays in the left fist at his left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no buckler. Change nothing else. Keep the background pure white.

Then the dwarf man is whole: Claude bakes him (`tools/import_figure_actions.gd dwarf_male`) and tests it.

## 2. The dwarf woman (38 sheets)

Her set has the dwarf man's few worn things: a gambeson, wool trousers, leather boots, a hood, and four hair looks
(auburn braids, many black braids, a blond crown braid, loose copper hair). Her references were made on 2026-12-16
(`tools/figure_refs.gd dwarf_female`: `refs/dwarf_female_*.png`).

**She is the first set with the new row 3** (*Fixes for the next sheets*, 2: the two-handed swing). Her bare sheet copies
rows 1, 2, 4 and 5 from the dwarf man's and paints row 3 from a description; look at her row 3 closely before going on:
from frame 3 to frame 5 the fists must only move down and forward, toward the lower right.

### The bare sheet (first)

**`dwarf_female/actions_bare.png`**  attach: `refs/dwarf_female_bare.png`, then `dwarf_male/actions_bare.png` (the pose guide)

> Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in the first attached picture, exactly as drawn there: a short, broad dwarf woman, bald, with tanned skin, strong thick arms, wide hips and a sturdy body, wearing only a plain dark grey cloth top and a dark grey loincloth; crisp pixel art with a dark outline. Copy the second attached picture's layout, cell sizes and poses exactly, frame for frame, only with the dwarf woman of the first picture instead of the dwarf man, keeping her own short, stocky build (her head large, her legs short), except row 3, which is new (below). In every frame she is seen exactly as in the first picture: a three-quarter view from slightly above, her body turned towards the lower right, the same size, her feet on the same ground line in every cell of a row. Her hands close on nothing, as if gripping. Row 1, a one-handed slash: right fist raised high, wound back, swung down and forward, follow through, recover, stand. Row 2, a one-handed thrust: right fist drawn back at the hip, then driven straight forward to the lower right, and back. Row 3 is NOT copied from the second picture: paint it from this description. A two-handed overhead chop toward the lower right, one smooth arc from high behind her to low in front of her, both fists always together, one just above the other, on one long grip as if it were a big axe handle. Frame 1, guard: fists together at her belly, forearms level, the grip pointing up and forward to the lower right. Frame 2, wind-up: fists lifted high above and behind her right shoulder, elbows up, body leaning back, weight on the back foot. Frame 3, top of the swing: fists straight above her head, arms stretched up, body upright, about to come down. Frame 4, the blow: fists swept down in front of her to waist height toward the lower right, body leaning forward, front knee bent, weight on the front foot. Frame 5, follow-through: fists low beside her front knee, back bent forward, the blow finished. Frame 6, recover: standing again, fists back at her belly as in frame 1. From frame 3 to frame 5 the fists only ever move down and forward, never back to the left. Row 4, a bow shot: left fist held out to the lower right as if holding a bow, right hand draws back to the cheek, holds, releases, lowers. Row 5, a death: struck, staggering back, falling, landing on her back, lying still (6 frames). Flat pure white background, no shadow, no ground, no text, no grid lines. Keep the background pure white.

### What she wears (8; attach her bare sheet, then the reference named)

**`dwarf_female/top-gambeson.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_top-gambeson.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the quilted gambeson that she wears in the second attached picture, in every frame, following her body as it moves. Change nothing else. Keep the background pure white.

**`dwarf_female/bottoms-wool-trousers.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_bottoms-wool-trousers.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the wool trousers that she wears in the second attached picture, in every frame, following her legs as it moves. Change nothing else. Keep the background pure white.

**`dwarf_female/shoes-leather-boots.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_shoes-leather-boots.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the leather boots that she wears in the second attached picture, in every frame, following her feet as it moves. Change nothing else. Keep the background pure white.

**`dwarf_female/head-hood.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_head-hood.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the hood that she wears in the second attached picture, in every frame, following her head as it moves. Change nothing else. Keep the background pure white.

**`dwarf_female/hair-hair-1-auburn-braids.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_hair-hair-1-auburn-braids.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: her hair as in the second attached picture (two thick auburn braids), in every frame, following her head as it moves, the hair swinging with her. Change nothing else. Keep the background pure white.

**`dwarf_female/hair-hair-2-many-black-braids.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_hair-hair-2-many-black-braids.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: her hair as in the second attached picture (many long black braids gathered back), in every frame, following her head as it moves, the hair swinging with her. Change nothing else. Keep the background pure white.

**`dwarf_female/hair-hair-3-blond-crown-braid.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_hair-hair-3-blond-crown-braid.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: her hair as in the second attached picture (a blond braid wound round her head like a crown), in every frame, following her head as it moves, the hair swinging with her. Change nothing else. Keep the background pure white.

**`dwarf_female/hair-hair-4-loose-copper.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dwarf_female_hair-hair-4-loose-copper.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: her hair as in the second attached picture (loose copper hair), in every frame, following her head as it moves, the hair swinging with her. Change nothing else. Keep the background pure white.

### Her weapons (24; attach her bare sheet, then the weapon's reference)

**`dwarf_female/weapon-short_sword.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/short_sword.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the short sword of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no short sword. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-hand_axe.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/hand_axe.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the hand axe of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no hand axe. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-cleaver.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/cleaver.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the cleaver of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no cleaver. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-club.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/club.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the wooden club of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no wooden club. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-hammer.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/hammer.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the war hammer of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no war hammer. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-flail.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/flail.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the flail of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no flail. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-undead_flanged_mace.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/undead_flanged_mace.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the rusted flanged mace of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no rusted flanged mace. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-orc_cleaver.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/orc_cleaver.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the crude black-iron orc cleaver of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no crude black-iron orc cleaver. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-orc_axe.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/orc_axe.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the crude orc axe of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no crude orc axe. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-orc_spiked_club.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/orc_spiked_club.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the orc spiked club of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no orc spiked club. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-undead_rusted_sword.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/undead_rusted_sword.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the rusted old sword of the second attached picture, gripped in her right fist, only in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with no rusted old sword. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-spear.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/spear.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the spear of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no spear. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-dagger.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/dagger.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the dagger of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no dagger. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-goblin_shiv.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/goblin_shiv.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the goblin shiv of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no goblin shiv. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-goblin_spear.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/goblin_spear.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the goblin spear of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no goblin spear. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-goblin_sickle.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/goblin_sickle.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the goblin sickle of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no goblin sickle. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-undead_old_spear.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/undead_old_spear.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the old rusted spear of the second attached picture, gripped in her right fist, only in row 2 (the one-handed thrust), its point driven forward to the lower right with the fist in each of its six frames. Rows 1, 3, 4 and 5 stay exactly as they are, with no old rusted spear. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-greatsword.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/greatsword.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the greatsword of the second attached picture, gripped in both her fists together, only in row 3 (the two-handed chop), the blade above the fists, pointing up and back in frames 2 and 3, swept down to the lower right in frames 4 and 5, back in front of her in frames 1 and 6. Rows 1, 2, 4 and 5 stay exactly as they are, with no greatsword. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-war_axe.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/war_axe.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the two-handed war axe of the second attached picture, gripped in both her fists together, only in row 3 (the two-handed chop), the axe head above the fists, pointing up and back in frames 2 and 3, swept down to the lower right in frames 4 and 5, back in front of her in frames 1 and 6. Rows 1, 2, 4 and 5 stay exactly as they are, with no two-handed war axe. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-shortbow.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/shortbow.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the short bow of the second attached picture, held upright in her left fist, only in row 4 (the bow shot), its string drawn back to her cheek by her right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no short bow. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-orc_horn_bow.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/orc_horn_bow.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the orc horn bow of the second attached picture, held upright in her left fist, only in row 4 (the bow shot), its string drawn back to her cheek by her right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no orc horn bow. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-goblin_bow.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/goblin_bow.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the goblin bow of the second attached picture, held upright in her left fist, only in row 4 (the bow shot), its string drawn back to her cheek by her right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no goblin bow. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-crossbow.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/crossbow.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the crossbow of the second attached picture, only in row 4 (the shot), held level and aimed to the lower right, its stock in her left fist and its butt drawn back to her cheek by her right hand, which pulls the trigger, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no crossbow. Change nothing else. Keep the background pure white.

**`dwarf_female/weapon-undead_bearded_axe.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/undead_bearded_axe.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the rusted bearded axe of the second attached picture, in rows 1 and 3 only: in row 1 (the one-handed slash) gripped in her right fist, following the swing in each of its six frames; in row 3 (the two-handed chop) gripped in both her fists together, the axe head above the fists, pointing up and back in frames 2 and 3, swept down to the lower right in frames 4 and 5. Rows 2, 4 and 5 stay exactly as they are, with no axe. Change nothing else. Keep the background pure white.

### Her shields (5; attach her bare sheet, then the shield's reference)

**`dwarf_female/shield-wooden.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/wooden_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the round wooden shield of the second attached picture, strapped on her LEFT forearm only, in rows 1 and 2 only. Her left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of her belly, on the right-hand side of the figure, and it barely moves. Her right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of her left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the shield stays back against her chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across her chest after the thrust, the shield stays on her left arm at her left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no shield. Change nothing else. Keep the background pure white.

**`dwarf_female/shield-heater.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/heater_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the heater shield of the second attached picture, strapped on her LEFT forearm only, in rows 1 and 2 only. Her left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of her belly, on the right-hand side of the figure, and it barely moves. Her right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of her left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the shield stays back against her chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across her chest after the thrust, the shield stays on her left arm at her left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no shield. Change nothing else. Keep the background pure white.

**`dwarf_female/shield-tower.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/tower_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the tall tower shield of the second attached picture, strapped on her LEFT forearm only, in rows 1 and 2 only. Her left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of her belly, on the right-hand side of the figure, and it barely moves. Her right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of her left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the shield stays back against her chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across her chest after the thrust, the shield stays on her left arm at her left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no shield. Change nothing else. Keep the background pure white.

**`dwarf_female/shield-reinforced.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/reinforced_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the reinforced shield of the second attached picture, strapped on her LEFT forearm only, in rows 1 and 2 only. Her left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of her belly, on the right-hand side of the figure, and it barely moves. Her right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of her left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the shield stays back against her chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across her chest after the thrust, the shield stays on her left arm at her left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no shield. Change nothing else. Keep the background pure white.

**`dwarf_female/shield-buckler.png`**  attach: `dwarf_female/actions_bare.png`, then `refs/buckler_shield.png`

> Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same dwarf woman in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: the small round buckler of the second attached picture, held by its grip in her LEFT fist only, in rows 1 and 2 only. Her left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of her belly, on the right-hand side of the figure, and it barely moves. Her right arm is the weapon arm: it rises and swings down in row 1 and punches straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of her left side at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out, the shield stays back against her chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where the right fist is drawn back across her chest after the thrust, the shield stays on her left arm at her left side and the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no shield. Change nothing else. Keep the background pure white.

When her sheets are in, Claude bakes her (`tools/import_figure_actions.gd dwarf_female`), tests it, and shows what the game draws. The next set after her: the elves (the same way: references, then a file like this one).
