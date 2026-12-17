# PixelLab variant sets

What exists on PixelLab and in this folder, so art can be found, re-exported and extended.
Humanoids: v3, 48 px, low top-down, single black outline, medium detail, 8 directions.
Beasts: Pro Flash, 64x64, 8 directions, styled after the human man's south view (style anchor, palette not copied).
Rule: at least 4 looks per race/monster, 8 for the most common ones (see docs/world_lore.md).

## How a humanoid's looks are built
1. A clothed character is generated from text (gambeson, wool trousers, leather boots; crude gear for monsters).
2. `create_character_state(paperdoll_base=true)` makes a bald, bare copy, and the outfit comes back as items.
3. A state edit of that bare copy makes the **master**: men bare-chested in briefs and clean-shaven (beards are
   layers), women unmistakably female and attractive (curvy, full bust in a simple bra, briefs, feminine face).
   When a woman's paperdoll base stayed flat, the master was made instead from the human woman's curvy master
   ("turn her into an elf/orc woman"), which also means human women's armor should fit those women.
   The skeleton needs no edit: its paperdoll base (bare bones) is the master.
4. The looks are `hair` items made on the master (hair, beards, crests, war paint, moss), recoloured for free.
   Skin tones will be recoloured by the game.
5. Armor and clothing items are made on the same master, so they fit every look of that race and sex.

Making an item grows the canvas (48 -> 68..80) so hair is not cut off; each master has its own canvas size.
`export_asset(format="outfit")` (or `https://api.pixellab.ai/mcp/characters/<id>/outfit`) gives the base and every
layer on one shared canvas. Local copies: `bases/<set>/x/` (`bare/`, `dressed/`, `items/<slot>-<name>-<hash>/`,
each with `rotations/<direction>.png`). The ZIPs themselves are not committed.
Beasts: `https://api.pixellab.ai/mcp/characters/<id>/download`, extracted in `beasts/<set>/x/Idle/rotations/`.

Previews: `previews/*.png`, south-east view, made with the Godot scripts in `tools/`:
```
tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path tools -s variants_sheet.gd -- --out=OUT.png --scale=4 SET_DIR/x ...
tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path tools -s beasts_sheet.gd -- --out=OUT.png --scale=3 BEAST/x ... --row BEAST/x ...
```
Each row of a looks sheet starts with the bare master, then the master with each hair layer.

## Masters (PixelLab character ids)

| Set (folder) | Clothed source | Paperdoll base | **Master** | Looks |
|---|---|---|---|---|
| Human man (`human_male`) | 968c0588-825f-4c76-be5f-a20e086ef300 | 0ede43ae-1f69-4c28-b5d5-6a49065070ee | 6d6a245d-62fe-4842-a22e-184e413234ea | 8 |
| Human woman (`human_female`) | e1b237a2-6546-4f0c-9486-f0db8ff6e736 | adcc0200-c479-449d-ac72-ec195549140f | 204fdbd9-51c9-4151-af00-691de7cd884a | 8 |
| Dwarf man (`dwarf_male`) | b9bee45f-c935-4045-8197-857589be2736 | 9798b58a-4dc8-4f56-bd2a-8c646ce62e73 | 6049c386-cf91-4dbb-9910-f54d5fd27155 | 4 |
| Dwarf woman (`dwarf_female`) | e8b3b5ed-f96e-40b0-948c-adcabfabd998 | 67eb4044-9074-4390-8cbc-68c62c49c9e8 | 6fd07711-611e-4a38-852a-422067fc6ff6 | 4 |
| Elf man (`elf_male`) | ea3ad2f6-fb19-4917-b9c9-661403e66bb1 | 3e510298-7238-4821-bfc2-ec054c15ab50 | da95dd2d-cb9e-47f8-82eb-0f2882cf5e81 | 4 |
| Elf woman (`elf_female`) | 2f74939b-1143-4066-9c1b-5a2e248abcbb | bdd95d73-1499-40f0-a394-e3082406d931 | 58d0bad3-2364-4f43-9293-a1aba3797a10 (from the human woman) | 4 |
| Winged man (`winged_male`) | dfed9f2c-cf55-45b3-a622-ef36987158f5 | fcd2c429-3abc-491c-93db-103d724b9623 | 31e9b1ed-ba7b-4e52-80a1-46524554c2fa | plain + 3 |
| Winged woman (`winged_female`) | 0fd395a7-bca6-4943-bfad-3d77fb921a1d | a6a34da6-ae8c-4f67-bf2d-4001d7ddfca9 | 35a8d0b6-d6d0-440f-aabd-c8aab1d7a658 | plain + 3 |
| Orc man (`orc_male`) | 98b2398f-1c55-4c06-aa5b-f528be363293 | cb36efb7-3689-431b-a118-810898b1391f | f092b88b-cd3f-4d5d-9bf0-6e540207b412 | 8 |
| Orc woman (`orc_female`) | 283fcac9-a246-4d75-8418-ada812f7eaf5 | 9f4393c5-c2c9-4022-970f-7c9b6f3f972a | 21c7118c-dc65-4f40-9be8-aab57849d141 (from the human woman) | 4 |
| Goblin man (`goblin_male`) | 3d3d8c8b-0016-4b92-ab07-ebdafbba53ae | b0302d75-c63d-4955-8fe4-faa1e22dd12d | 617c6c7f-cc0f-4613-9c20-fa8b69bfe9c2 | 8 |
| Goblin woman (`goblin_female`) | b066cd5e-c831-44d5-9aaa-0e4660e1f268 | 2012cb20-97ef-4bef-b60b-102bf9fba801 | 73e5ca25-d8f5-4b53-ad1d-005ea4873706 | 4 |
| Skeleton (`skeleton`) | 6ce965f1-5ba0-4122-a364-e108564d4c74 | aafcad35-7b65-4cad-8de7-3a83b418be13 | = paperdoll base | 4 |
| Draugr man (`draugr_male`) | 5e4b5502-61be-40d4-802a-767e19b82cf8 | d894b59a-bb14-4a7a-bd66-e42bae798cee | 7556731f-129b-49c9-9257-055f8e07c408 (in a loincloth) | 4 |

The skeleton's export also holds the items its clothed source was taken apart into (rusty chainmail shirt,
shoulder armour, arm bindings, loincloth, boots, backpack): undead gear that already fits it. The draugr's
taken-apart items (rusted mail shirt, wool trousers, boots, belt, long white hair) sit on its paperdoll base,
not on the master.

Rejected tries (kept on PixelLab, not used): human woman 1c10d534 (less curvy), elf woman d89e3c99, 504a679a,
f48bca07 (too flat), orc woman 0c88a5fd (too brutish), human man e3ab5893 (beard baked in).

## Beasts (each look is its own character, no gear yet)

| Set | Folder: character id |
|---|---|
| Wolves (8) | `wolf_1_grey` b1918fc2-fc6d-42cc-947a-a9ee47090795 · `wolf_2_black` 60270452-9e52-4994-9032-f1136527cfb5 · `wolf_3_snow` 0ad42863-15d1-4bf2-b86a-f44a44138cf3 · `wolf_4_red` af9a7137-1edc-4076-a822-5d07770aae3e · `wolf_5_scarred` b0e16c91-03ed-49fe-b479-213f5af0e538 · `wolf_6_mangy` 03bfd3be-eee5-4871-a9db-5a471c72da04 · `wolf_7_warg` 9cdb1dec-04f3-4e8c-a2c4-e60acfbb68af · `wolf_8_brindled` e546e1ef-a06b-4ae3-b43b-e9959089c627 |
| Giant spiders (4) | `spider_1_black` 61045726-fcd2-4356-b1e8-9e74bac7338d · `spider_2_cave` fc36472e-6f0f-4777-918c-50bf5b7825f5 · `spider_3_venom` 13580c39-0f99-4024-840c-8d001b24cc32 · `spider_4_skullback` 4f96d071-ec02-4948-ac9c-ea9f5ccff5b2 |
| Late beasts (step 23d) | `spider_5_spitting`: no PixelLab character, one picture facing right (the battle's only view), Pixflux at 1 generation; the dire wolf's first picture (80x80, job 0bf238ac-ee0e-43af-adad-1f1c0aec7533) is replaced: its three looks `wolf_9_dire`, `wolf_10_dire_tawny`, `wolf_11_dire_pale` and their animations come from Gemini's sheets (`art_source/gemini/beast_sprites_prompts.md`, the owner's call), cut by `tools/cut_beast_sheet.gd`; the spider at 64x64 from text (job 0ab7e969-0210-4308-85df-92dc88c5edf1, `east_pixellab.png`) with its venom sacs and drip painted by hand (`east.png`). Monthly generations were spent: 6 of the daily bonus (two tries from the warg's and the venom spider's pictures kept their colours, so drawn from text). Their own lines in the creatures' design sheet (`art_source/gemini/event_pictures_prompts.md`). No animations: a Pixflux picture can be animated with `animate_image` later. |

Wolves use the dog template (they can be animated with skeleton clips); spiders use the custom template
(animate them with mode v3 from a text action).

## Looks per set

| Set | Looks |
|---|---|
| Human woman (8) | long brown braid · short cropped black · long wavy red · platinum high ponytail · twin Nordic braids · dark bun · warrior braid with shaved sides · long straight chestnut with fringe |
| Human man (8) | short brown + short beard · black ponytail + full beard · bald + red handlebar moustache · curly blond + stubble · grey veteran · long brown + braided beard · messy dark brown, shaven · black topknot + goatee |
| Dwarf man (4) | bald + long braided red beard · short black + forked beard · blond braids + ringed beard · grey topknot + long beard |
| Dwarf woman (4) | auburn braids · many small black braids · blond crown braid · loose copper with temple braids |
| Elf man (4) | long pale blond · long black with side braids · silver low ponytail · short swept-back copper |
| Elf woman (4) | long silver · golden braid · black high topknot · long wavy auburn |
| Winged man (4) | plain head · tall feather crest · brown owl tufts · braided feather tassels with bone beads |
| Winged woman (4) | plain head · white plume crest · beaded feather tassels · short spiky dark crest |
| Orc man (8) | black topknot · braids + braided beard · mohawk · bald + white skull paint · grey warchief · shaggy mane + red paint · bone-bead braids · ponytail + scar |
| Orc woman (4) | long black braids · braided mohawk · low ponytail + white paint · wild red mane |
| Goblin man (8) | scraggly black tufts · greasy red tuft · stringy white · bone topknot · bald + blue woad · orange mohawk · hairy ears + bushy brows · feathered braids |
| Goblin woman (4) | black pigtails · orange pixie cut · long white braid · purple ponytail with bones |
| Skeleton (4) | white hair wisps · beard remnant · moss + roots · painted runes |
| Draugr (4) | white hair + beard · grey Norse braids · torn scalp · matted black |
| Wolves (8) | grey timber · black · snow · red-brown · scarred · mangy · warg · brindled |
| Giant spiders (4) | black · pale cave · red-and-black venom · brown skull-back (Arachne's brood) |

## Gear on the masters

Made with `character_equipment make_item` (6 generations each), on the master itself, so each piece fits every
look of that race and sex. They come out in the outfit export as `items/<slot>-<name>-<hash>/`.
Order used: legs and feet first, then chest, then head (worn hair taken off first, for free, so it is not baked in).

| Set | Items (slot) |
|---|---|
| All eight race masters (human, dwarf, elf, winged; both sexes) | `wool_trousers` (bottoms), `leather_boots` (shoes), `gambeson` (top), `hood` (head) |
| Orc man | the starting `wool_trousers`, `leather_boots`, plus the orc set below |
| Orc man and woman | `orc_hide_leggings` (bottoms), `orc_fur_boots` (shoes), `orc_bone_armor` (top), `orc_horned_helmet` (head) |
| Goblin man | the starting `wool_trousers`, `leather_boots`, plus the goblin set below |
| Goblin man and woman | `goblin_patched_trousers` (bottoms), `goblin_foot_wraps` (shoes), `goblin_patched_jerkin` (top), `goblin_red_cap` (head) |
| Skeleton | its taken-apart items (rusty chainmail shirt, shoulder armour, arm bindings, loincloth, boots, backpack) plus `undead_rusted_helmet` (head) |
| Draugr man | `draugr_tattered_trousers` (bottoms), `draugr_wrapped_boots` (shoes), `draugr_rusted_mail` (top), `draugr_spectacle_helm` (head) |

Women's gear is fitted on the female masters, so it follows their figure.
Previews: `previews/gear_*.png` (columns: bare, + legs and feet, + chest, + a hair look, + headwear), made with
```
tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path tools -s gear_sheet.gd -- --out=OUT.png --scale=3 [--items=orc-,goblin-] SET_DIR/x ...
```

Known issues, for the game to handle:
- **Hair under headwear.** Long hair and tall crests poke out of hoods and helmets (high ponytail, feather crests,
  the skeleton's wisps). The game should hide or clip long hair under headwear; `fit_hair` (paid) can redraw a
  worn hair under worn headwear where that matters.
- **Colour drift.** The same item is a slightly different shade on each master (the human man's trousers are a
  lighter brown). `recolour` is free if it shows in the game.

## The missing gear and its price (2026-12-10)

From `tools/paperdoll_sheet.gd -- --missing`. Each piece is one `character_equipment make_item` on one master:
**6 generations** (PixelLab's own estimate, asked again on 2026-12-10 for a chainmail top on the human man). Since
step 10 the animations cost nothing more: code fits every layer to each frame. `transfer_outfit` is no cheaper (10
a call) and bakes the gear into the figure, so it is not a way around this.

| Piece (slot) | Sets that lack it | Pieces |
|---|---|---|
| Leather cuirass (top) | human, dwarf, elf, winged (both sexes) | 8 |
| Chainmail (top) | those 8 + orc and goblin (both sexes) | 12 |
| Plate cuirass (top) | those 8 + orc and goblin | 12 |
| Iron helmet (head) | the 8 + goblin (both sexes) | 10 |
| Closed helmet (head) | the 8 + orc and goblin | 12 |
| Hood (head) | orc (both sexes), skeleton, draugr | 4 |
| Leather leggings, mail chausses, hobnailed boots (bottoms, shoes) | all 14 sets, each | 42 |
| **All of it** | | **100 pieces, 600 generations** |

By group of sets:

| Group | Pieces | Generations |
|---|---|---|
| A. Human man and woman: leather, chainmail, plate, iron and closed helmets, leggings, chausses, hobnailed boots | 16 | **96** |
| B. Dwarf, elf and winged, both sexes: the same eight pieces each | 48 | 288 |
| C. Orc and goblin, both sexes: chainmail, plate, closed helmet, the three legs and feet, a hood (orcs) or an iron helmet (goblins) | 28 | 168 |
| D. Skeleton and draugr: hood and the three legs and feet | 8 | 48 |

The allowance is 2000 generations a month (147 left on 2026-12-10, 51 after group A on 2026-12-11, 27 after the weapons and shields, 3 after the four group C pieces, until 2027-01-07, and 5 free a day). So the
whole list takes about a third of a month; group A fits this month. Other missing art, outside this list: the war axe
and the greatsword (6 each, as objects), the two shields (6 each), the three accessories' icons (done with Pixel Engine, 2026-12-13), the centaur and
undead women masters with their three animations each (a master, then about 3 for the animations, then their own
gear), the bridges and fords (done with Pixel Engine, 2026-12-13).

### Made so far

| Piece | Set | Item id | Generations | Notes |
|---|---|---|---|---|
| `chainmail` (top) | human man (`6d6a245d-62fe-4842-a22e-184e413234ea`) | `ef528bca-6af4-4012-ba0c-df19bc9c1010` | 6 | the test, 2026-12-10: approved look; not yet imported into the game |
| `leather_armor` (top) | human man | `446460c8-d89e-4716-8219-5ce10388973e` | 6 | group A, 2026-12-11 |
| `plate_armor` (top) | human man | `c3e9e3b2-0dac-40f9-8f80-31b3eaca48ab` | 6 | group A |
| `helmet` (head) | human man | `d1c9c418-c1aa-42b9-bbad-4a1b0461d2f8` | 6 | group A |
| `chainmail` (top) | human woman (`204fdbd9-51c9-4151-af00-691de7cd884a`) | `6f3bac4c-0161-47f0-a3b5-e87cd05ca7c8` | 6 | group A |
| `leather_armor` (top) | human woman | `0644d30a-f90d-4925-89f2-29f6bb672772` | 6 | group A |
| `plate_armor` (top) | human woman | `7757113c-a899-465d-9191-9e5f452fe97d` | 6 | group A |
| `closed_helmet` (head) | human man | `1975c0b6-c12e-4934-8a53-86782d43044c` | 6 | group A |
| `leather_leggings` (bottoms) | human man | `e61d6e82-e380-45c6-8532-bb9f99d40d42` | 6 | group A |
| `mail_chausses` (bottoms) | human man | `bf9d02c3-26bb-40eb-8069-bf6c1bb9ec35` | 6 | group A |
| `hobnailed_boots` (shoes) | human man | `26e01308-adf7-45e8-ae80-622090c10fdb` | 6 | group A |
| `helmet` (head) | human woman | `fd69b6ec-a040-4e80-984e-43215d740853` | 6 | group A |
| `closed_helmet` (head) | human woman | `5262cd5b-019a-47f6-9715-f3c3870fb69b` | 6 | group A |
| `leather_leggings` (bottoms) | human woman | `44de2a6b-585e-446e-9ab6-113565eb595f` | 6 | group A |
| `mail_chausses` (bottoms) | human woman | `6fcf1c16-8264-499a-931a-e9638f9eef25` | 6 | group A |
| `hobnailed_boots` (shoes) | human woman | `6cafa249-0c25-48b4-81dd-ffb8aa600e0b` | 6 | group A |
| `chainmail` (top) | orc man (`f092b88b-cd3f-4d5d-9bf0-6e540207b412`) | `90b57dee-2dee-49e0-a1b5-f2c555a73916` | 6 | group C, 2026-12-11: the Orc Warlord's |
| `chainmail` (top) | orc woman (`21c7118c-dc65-4f40-9be8-aab57849d141`) | `a62069d6-7875-4258-a424-eb96f4e09e4f` | 6 | group C |
| `helmet` (head) | goblin man (`617c6c7f-cc0f-4613-9c20-fa8b69bfe9c2`) | `7c29caa5-044e-47a2-8002-bd752e0fd4ce` | 6 | group C: the Goblin Boss's |
| `helmet` (head) | goblin woman (`73e5ca25-d8f5-4b53-ad1d-005ea4873706`) | `ac69d2fd-8ad5-4357-b8aa-4b0c2c918617` | 6 | group C |

**Group A is complete (2026-12-11): 16 pieces, 96 generations.** Their layers are in
`art_source/pixellab/bases/human_male/x/items/` and `human_female/x/items/` (added to the unpacked outfit export,
the other folders untouched); both masters wear the starting kit again. **In the game since 2026-12-11** (imported, animated, and used through
`Paperdoll.set_layers`, which takes a set's own layer named after the item over a recoloured stand-in); the
`--missing` list no longer names the human sets. The next groups go the same way: their layers in the set's
`x/items/`, then the two imports and `--import`.
How each was made: the slot's worn piece taken off first (and the gambeson and trousers too for the legs, so they
are drawn whole), the hood off for the tops and helmets; women's descriptions add "tailored to her curvy feminine
figure" as their gambeson's did. A few stray cyan pixels (PixelLab's cool shading) show in these layers as in the
old ones; nothing new to fix.

**Four pieces of group C are in the game too (2026-12-11)**, the enemy leaders' gear that borrowed a stand-in in
almost every warband: the orcs' chainmail (Orc Warlord) and the goblins' iron helmet (Goblin Boss). Made the same
way: the orc's `orc_bone_armor` and `orc_horned_helmet`, or the goblin's `goblin_red_cap`, taken off first and worn
again after. The orcs' description: *"a worn, mended mail hauberk of dark grey iron rings with short sleeves,
stretched over a huge muscular orc chest and reaching the upper thighs, over a quilted padded dirty brown gambeson
whose sleeves show beneath it, a wide crude leather belt with an iron buckle at the waist and a ragged fur strip
over one shoulder; dull, weathered, rusty in places, plundered human mail refitted by an orc warlord, detailed
shading"* (the woman's: *tailored to her curvy feminine figure*, *cinched at her waist*). The goblins': *"a plain
round iron skullcap helmet with a short nasal bar, dented and a little too big, worn by a goblin, its rim sitting low
above the eyes, cut-outs letting the big pointed ears stick out on both sides; dull dark grey iron with rust spots
and a scrap of red cloth tied at the back, detailed shading"*. After them the month's allowance was spent (3 left).

### What next, by how often it is seen

The daily free generations (5 a day) go here, a piece (6) at a time, in this order, once the beasts' animations are done
(*Beasts' animations* below; the owner chose them first on 2026-12-13):
1. **The company's other peoples (group B), the common gear first**: leather cuirass, iron helmet and chainmail on
   the dwarf, elf and winged masters, both sexes (18 pieces): recruits of those races wear them from the first towns;
2. group B's plate, closed helmet, leggings, chausses and hobnailed boots (30 pieces);
3. the rest of group C (orc and goblin plate, closed helmets, legs and feet, goblin chainmail, the orcs' hood:
   only seen when the player dresses an orc or goblin recruit in looted gear);
4. group D (the undead: hood, legs and feet), which no kit wears today.


How the test was made, for the rest: on the master, the worn `gambeson` (top) and `hood` (head) taken off first
(free), so the new top is drawn on the bare chest and its shoulders are not hidden; then `make_item`, `slot="top"`;
then the hood and the gambeson worn again (free), so the master's worn outfit stays the starting kit. The chainmail's
description, a model for the others: *"a worn, mended mail hauberk of dark grey iron rings with short sleeves,
reaching the upper thighs, over a quilted padded off-white gambeson whose long sleeves and hem show beneath it, a
plain brown leather belt at the waist; dull, weathered, slightly rusty, a plain mercenary's mail, detailed
shading"*. It fits the game's layers as it is (76x76, aligned with `bare.png`), at 2x looks far better than the
tinted gambeson, and sits well under the hood and on a bare head.

## Weapons (separate 8-direction objects)

**Since 2026-12-17 new weapons are painted in Gemini** (`art_source/gemini/weapons_prompts.md`, `tools/cut_weapon_sheet.gd`);
the ones below stay as they are, but are shrunk to the figures' scale in the game (2026-12-17,
`tools/shrink_weapons.gd` and the import, the lengths in `tools/weapon_art.gd`); their sources here stay full size.

PixelLab has no weapon slot, so weapons are objects the game draws at the hand. Pro Flash, 48x48 (spears 48x64),
low top-down, styled after the human man's south view (outline, shading and detail copied, palette not), drawn
upright with the grip at the bottom, at the size a 48 px character holds them. Each one cost 6 generations.
When the side views came out tilted, the object was re-rotated from its good south frame (`first_frame_url`, 1 generation).
Download: `https://api.pixellab.ai/mcp/objects/<id>/download`, extracted in `weapons/<name>/rotations/<direction>.png`.

| Set | Folder: object id |
|---|---|
| Common (low tier) | `short_sword` d04a0ca8-322d-4e72-9a1b-d8ec6ff62ee1 · `dagger` cf947a9f-cf79-4302-97c0-38fc3c9d3ea0 · `hand_axe` f622bda5-a30a-4593-8369-4fa8ed129f6b · `cleaver` 5839dd87-a9a8-4a4d-bdcb-f3fcf0295ad6 · `flail` 81c80ebc-df8a-45d3-a5cd-8c0115792364 · `club` d6018aec-92d0-40b7-9be6-418ca42127bc · `hammer` 71b9c1a2-aa0c-4b84-9347-9aaf8525af71 · `spear` 998a53e9-95dc-4e83-a6fb-dff7db724b02 · `shortbow` 25258c23-c703-4325-a944-cdc6549c3bdd · `crossbow` f61aa777-27db-4aba-9b19-3f1bcf4d11fd |
| Orc | `orc_cleaver` c11c263c-7dee-4fe2-bdde-3a9b82b7cc07 · `orc_axe` 610ddd03-1bab-47d5-a752-3a4e6afb33ec · `orc_spiked_club` 194f5d86-79f1-4562-badb-c9c3c8501c49 · `orc_horn_bow` 5059e5d3-2421-48ce-a12e-a55a227a53fe |
| Goblin | `goblin_shiv` 0cf8cd3d-be5c-43f0-99a5-1781ceb25f62 · `goblin_spear` ae5bdcc8-6999-4b04-80ea-35483475dafa · `goblin_sickle` 144a9b58-f344-4912-9c38-f677c1b58d6b · `goblin_bow` da8f410f-77d0-401c-8fa9-77308b0b666d |
| Undead | `undead_rusted_sword` 71a3ae23-9fb7-4358-875d-122e6612daaa · `undead_bearded_axe` 796d17ae-64cf-4103-a2f5-6dabb26be40f · `undead_old_spear` aaf9588f-14c7-4f1f-960e-957a4aac7984 · `undead_flanged_mace` d15bc2e2-4557-4929-8136-f6f6b59a710b |
| Better (2026-12-11) | `war_axe` c750983b-b887-47e0-a7a6-69fe57cdb3e8 (48x48; came out double-bladed) · `greatsword` bfebc345-9ff9-44c0-9413-2ef90b9b057c (asked 48x64, came back 64x64) |
| Shields (2026-12-11) | `wooden_shield` 59f3872e-a178-4b95-a916-aa568e9fa8d1 · `reinforced_shield` 62266494-c44a-4f90-865f-4b7b185cbbe3 (asked 24x28, came back 32x32; front view, styled after a 24x28 crop of the man's torso; about 20x24 drawn, bigger than the 13x17 code shields) |

Rejected tries (kept on PixelLab, not used): dagger 4441a232 and goblin shiv a184a070 (tilted side views),
undead old spear 22068cf9 (side views broken apart). Their south frames are the ones re-rotated above.
Preview: `previews/weapons.png` (rows: common, orc, goblin, undead), made with
```
tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path tools -s beasts_sheet.gd -- --out=OUT.png --scale=3 --sub=rotations weapons/short_sword ... --row weapons/orc_cleaver ...
```

## In the game
Since 2026-12-08 the game draws every humanoid from these layers (`scripts/art/paperdoll.gd`; README, *Figures*).
`tools/import_paperdoll.gd` copies the south-east view of each set's bare master and items, and of each weapon,
into `assets/units/paperdoll/` and `assets/units/weapons/`, with a `manifest.json`. Re-run it (then
`--headless --import`) after adding or re-exporting art. `tools/paperdoll_sheet.gd` draws every set in several
outfits with the hands marked.
- Used as made: the bare masters, every hair look, the starting clothing (trousers and boots for everyone, the
  gambeson and hood), the orc, goblin, skeleton and draugr pieces, and the 22 weapons (the dagger, club, cleaver,
  hammer, flail, crossbow and goblin sickle became new weapons in the game).
- Not used yet: the skeleton's backpack, and the orc and goblin men's wool trousers and leather boots (they wear
  their own faction pieces).
- Stand-ins until there is art: leather, chainmail and plate are the gambeson recoloured; the iron and closed
  helmets are the hood as a mail coif; shields are drawn in code; the greatsword and war axe are the undead sword
  and bearded axe turned to clean steel; the broadsword, war spear and longbow use the short sword, spear and
  shortbow. Hair poking out under headwear is cut off above the headwear's top edge.

## Still missing
- Centaurs (both sexes): v3 from text draws only humanoids; needs a Pro Flash horse-body sprite first.
- Fairies (milestone 9), and the regional monsters in docs/world_lore.md beyond this first wave
  (nachzehrer, trolls, redcaps, kobolds, harpies, ghuls, ...).
- Female undead (draugr woman, skeleton is sexless) if the roster needs them.
- Better gear (leather armor, chainmail, plate, helmets, leggings, hobnailed boots, accessories) on each master;
  shields as separate objects; the better weapons (broadsword, war spear, war axe, longbow, greatsword).
- Animations: none yet (idle breathing will be done by the game).

## Animations (step 10)

Every master above has three south-east animations on PixelLab (2026-12-09/10, 1 generation each): `idle`
(template `breathing-idle`, 4 frames), `walk` (template `walking-8-frames`) and `hit` (v3 from the rotation,
`frame_count=6`, prompt: *flinches from a blow to the chest: the torso rocks back a little and the shoulders hunch
for a moment, then recovers to the same standing pose; head stays upright and level, arms stay low at the sides,
feet stay planted*; the winged add *wings stay folded*). The human man's are named `test_breathing`, `test_walk`
and `test_hit_custom`. Download: `https://api.pixellab.ai/mcp/characters/<master id>/download?states=<master id>`;
the frames go to `anims/<set>/<idle|walk|hit>/`, then `tools/import_animations.gd` (see the README, *Animated
figures*).

## Beasts' animations (2026-12-13)

Only the **east** view (the one the battle uses), 1 generation per clip, **3 per look**. All three looks came out right at
the first try; frames on an 80x80 or 76x76 canvas, the still figure in its middle, its colours and ground line kept.

| Clip | How (`animate_character`, `directions=["east"]`) | Frames |
|---|---|---|
| `idle` | `template_action="idle breathing"` (PixMiniMax) | 8, the first is the still figure |
| `walk` | `template_action="running"` (PixMiniMax): a gallop, as a wolf crosses a tile in 0.16 s | 8, loops |
| `hit` | `mode="v3"`, `frame_count=6`, the prompt below | 7, the first is the still figure |

The hit's prompt: *the wolf flinches from a blow to the shoulder: it recoils backwards a little, head ducking and ears flat,
back hunched for a moment, then recovers to the same standing pose facing the same way; paws stay planted on the same spot,
the tail dips and comes back*.

Made and in the game: `wolf_grey`, `wolf_black`, `warg` (9 generations; sheet: `previews/beast_anims.png`, each look's rows
idle, walk, hit, the still figure first). Download: the character's `/download` ZIP, `Idle/animations/<clip>/east/`; the
frames go to `anims_beasts/<look>/<clip>/`, then `tools/import_beast_animations.gd` (README, *Animated figures*).

**Left: 9 looks, 27 generations**, in this order: `wolf_red`, `wolf_scarred`, `wolf_mangy`, `wolf_brindled` (every pack has
some), `spider_black`, `spider_cave`, `spider_venom`, `spider_skullback`, `wolf_snow`. The spiders need their own words for the
walk and the hit (eight legs, no tail or ears): try one before the rest.
