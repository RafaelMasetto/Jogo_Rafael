# World map art: PixelLab ids

The originals of `assets/world/` (before `tools/snap_palette.gd`), with the PixelLab ids to fetch them again.
Tilesets: `https://api.pixellab.ai/mcp/tilesets/<id>/image?inline=true` and `.../metadata`.
Map objects: `https://api.pixellab.ai/mcp/map-objects/<id>/download`.

## In use

### Ground tilesets

All pro, 32 px, transition 0.25, high top-down, medium shading and detail, with the grimdark palette. They are a
chain: each reuses the grounds made before it (through `lower_base_tile_id` / `upper_base_tile_id`), so a ground is
the same in every set.

| File | PixelLab id | Grounds (lower / upper / bank) |
|---|---|---|
| `water_grass_grim.png/.json` → `assets/world/water_grass` | tileset `31a02865-f58d-43ad-9abe-bd9c470f340b` | "dark murky lake water under an overcast sky" / "dull olive-green moorland grass, sparse, weathered and windswept" / "low bank of dark wet mud and peat" |
| `moor_snow.png/.json` | tileset `0473c55f-0af9-48f4-ae4b-f66b378d56cb` | moorland (reused) / "dirty grey-white snow, trampled and wind-packed, with a few dark frozen tufts poking through" |
| `sand_moor.png/.json` | tileset `56a9e08e-9060-442f-9012-01127eb84dab` | "dry cracked ochre sand and pale dust, sun-bleached, harsh and bleak" / moorland (reused) |
| `ice_snow.png/.json` | tileset `f54a5bb0-5333-4e88-80e1-266e7772c05b` | "dark frozen lake ice, cracked grey-blue, with dull frost streaks under an overcast sky" / snow (reused) / "low bank of packed snow and frozen dark mud" |
| `water_sand.png/.json` | tileset `3148b51a-df3a-45fa-af44-55543ced877d` | water (reused) / sand (reused) / "low bank of dry cracked mud" |
| `road_moor.png/.json` | tileset `58b841fb-aedf-44ee-a58f-0ece7220d62e` | "a trampled muddy dirt road with wheel ruts, puddles and scattered stones" / moorland (reused); transition 0 |
| `road_snow.png/.json` | tileset `7a3827ee-5179-437d-9ee9-e950bf5105e5` | road (reused) / snow (reused); transition 0 |
| `road_sand.png/.json` | tileset `a2a99f00-4cca-4ace-95f8-a59357733b5c` | road (reused) / sand (reused); transition 0 |

Base tile ids, to chain more sets: water `9092fe16-8149-4513-bb6d-6cd3bacbeca8`, moorland
`e7256b46-7970-4d48-95cb-28952ce9f720`, snow `de9e06bb-bf55-4651-96ae-0572a267eeb0`, sand
`5c41ef10-61e2-4967-a404-15bb3371fc3d`, ice `c6491504-1ef3-4817-8d9c-7298822a5e5f`, road
`a3b12e88-f05e-4599-b01b-d7a9f0558a6d`.

`sand_moor`, `water_sand` and `road_sand` are snapped with `--map=d4b46a:a8946c,b8873e:917a58` (duller sand). The
road sets are for the battlefields (the map's roads are drawn in code). In `road_sand` a stray grey-blue line on rows
13-14 (x 0-6 and 96-113) was painted over with the sand above it and the road edge below it.

### Map objects

All basic mode, high top-down, medium shading, medium detail. Every description also ends with "muted overcast
colours, strategy map ... seen from above at an angle".

| File | PixelLab id | Size, description |
|---|---|---|
| `forest_1.png` | object `1a4a9441-6b14-41d3-9a36-675e3c5346cc` | 32x32, "a dense clump of dark gnarled pine and oak trees..." |
| `forest_2.png` | object `e613d1e3-d1ee-4833-a49b-78edba7d80a4` | 32x32, "a small grove of twisted half-dead trees..." |
| `forest_3.png` | object `3893d60b-c9a4-4666-bb47-cae6559f354b` | 32x32, "a tight cluster of three tall dark fir trees..." |
| `hills_1.png` | object `f8e80eea-3c54-4373-9d72-6c8d0d78de45` | 32x32, "a low grassy knoll of withered olive moorland with a grey rocky outcrop..." |
| `mountain_1.png` | object `48c23100-c4ed-46ff-8cf7-0b8df1b0e0ed` | 32x40, "a jagged dark slate-grey mountain peak..." |
| `mountain_2.png` | object `cadddb8f-2010-486c-9695-09a939e4fe92` | 32x40, "a pair of sharp dark grey rocky crags with scree slopes..." |
| `forest_snow_1.png` | object `3b0de2a9-7fbe-4835-b04f-39d84300057a` | 32x32, snow-laden dark firs |
| `forest_snow_2.png` | object `090310b9-0fc4-4274-a799-d535baa52ff0` | 32x32, bare dead trunks |
| `hills_snow_1.png` | object `ed95c247-801c-4f9e-989c-f4e9e8abab9b` | 32x32, a snow-capped rocky knoll |
| `hills_snow_2.png` | object `95d54dba-b5bd-4ae7-a0f6-533c09c84b0b` | 32x32, snow-capped boulders |
| `mountain_snow_1.png` | object `c05081d1-5221-4820-967a-fabf8e532ed8` | 32x40, a snow-streaked dark peak |
| `forest_desert_1.png` | object `12c09009-1dd0-4dea-8a11-e27ee7b24c0c` | 32x32, a dead tree on dust (snapped with the sand `--map`) |
| `forest_desert_2.png` | object `1329fddc-10b7-445f-94b5-4f2b41f4303a` | 32x32, a thorny acacia (sand `--map`) |
| `forest_desert_3.png` | object `abeb6a43-9b66-480b-bea4-6858f021e6cb` | 32x32, "two dead date palms with drooping brown fronds among dry thorny scrub bushes, harsh and barren" (sand `--map`) |
| `hills_desert_1.png` | object `8cfdc6d3-8ebe-4517-9c70-9868611447b4` | 32x32, "a low rounded rocky hill of dusty brown earth with grey stones and a few dry thorn bushes, harsh and barren" |
| `hills_desert_2.png` | object `2d9d7ade-b1e9-4064-87b9-6320fa8ca1fb` | 32x32, "a low weathered ochre sandstone outcrop half buried in dusty sand, harsh and barren" |
| `mountain_desert_1.png` | object `6cae410a-cd5e-4ac8-a77b-82abb9e41e34` | 32x40, "a tall weathered rock butte of dull brown-grey stone with layered ledges and shadowed cliffs, scree at its foot, harsh and barren" |
| `mountain_desert_2.png` | object `764c1b3c-c92c-41a9-8fd7-fc3f729f6622` | 32x40, "a pair of jagged dark red-brown rock spires with dusty scree, harsh and barren" |
| `village.png` | object `9fec1728-5210-458b-8f0c-6c954c08410e` | 48x40, "a poor grim medieval hamlet..." |
| `town.png` | object `98336d47-514f-416a-be87-53185ff5f9be` | 64x56, "a grim walled medieval market town..." |
| `city.png` | object `bd3a9b22-2869-48a3-a31c-65d79b2e6473` | 80x64, "a large grim walled city, its inside completely packed with dozens of crowded dark houses..." (snapped with `--map=b8873e:8a4232,d4b46a:a8946c`) |
| `castle.png` | object `7107594d-faf2-4f57-ae11-faf963d1b547` | 64x64, "a grim stone castle keep on a rocky rise... a large hanging banner in flat pure red #FF0000 with a simple flat pure yellow #FFFF00 shape..." (snapped with `--banner`) |
| `bandit_camp.png` | object `edaeafa7-be6d-405d-8813-d6838012b216` | 48x40, "a grim bandit camp in the wild..." |
| `orc_warcamp.png` | object `feb9d59c-f47a-457c-b3e2-9de381af516f` | 48x40, "a brutal orc war camp..." |
| `goblin_den.png` | object `707c2ad5-0689-4aac-8c89-416e573bef9e` | 48x40, "a goblin burrow: a dark cave hole dug into a mossy grey rock mound..." |
| `undead_barrow.png` | object `f682cff6-e109-4cba-b243-74ebacab218b` | 48x40, "an ancient burial mound..." |
| `wolf_den.png` | object `535d4034-1bbd-4cdf-945b-82db64b6cd57` | 48x40, "a wolf den: a hollow under the roots of a huge dead tree..." |
| `boar_wallow.png` | object `aa6696ed-e107-414a-86dd-4ee39c021a8d` | 48x40, "a boar wallow: a round churned pool of glossy black mud in a forest clearing, one big dark bristly wild boar lying half sunk in the mud with white tusks showing, hoof prints all around..." (step 26) |
| `spider_nest.png` | object `6f83f81e-0434-4be4-a857-de15bb35ec94` | 48x40, "a giant spider nest: a gnarled dead tree draped in thick white-grey spider webs..." |

### Regional settlement icons

Used for settlements in that region (`<kind>_<region>`); the Heartlands use the plain icons. Descriptions are in
`docs/world_art_prompts.md`. Castles are snapped with `--banner`, `city_south` with `--map=b8873e:8a4232`.

| Region | Village | Town | City | Castle |
|---|---|---|---|---|
| North | `c47dea3f-0371-400f-92ce-fb4704773170` | `4e46d852-d76d-4101-ad14-3e2d7ae8045f` | `d3841b78-a22f-45e5-9853-d47e0b7babb6` | `7a757213-95b8-46be-bb10-30021c6a7c60` |
| West | `95db0219-7d08-4453-9baa-abff4eaee52d` | `1e749025-aac2-4f8a-a53f-66f88fe55f5e` | `2bbe0db6-ee45-4efe-a089-736859a570e6` | `1fad1974-cfc0-458d-9298-62c03bed156a` |
| East | `d7c8a29c-1daa-4b51-804e-bf34bdb92b05` | `712e6c51-4e67-4b37-9c15-738f9c0a521f` | `9ac1a984-67b9-425c-9ee4-aed53242b794` | `e11b3a2b-2a73-4335-ba6a-f51ea88a7cea` |
| South | `54f9dfcf-a4c2-4cdf-88f7-c007f1ccbe71` | `95a38fba-8759-4be0-9457-42927376d630` | `dbee0453-65a2-4091-ac8a-05317b268613` | `ba53a7db-db15-4e78-a1a5-fb420520d4f9` |
| Desert | `918e3124-3606-462d-9cd5-f72a57c5e3c3` | `dca0f728-6bec-4e63-a1f8-d6d939f89f01` | `45b9a70d-9d5e-4abe-b5de-66ea27075d89` | `70631b28-8e0d-48d8-9ea6-69779a0bfaa0` |

### Map tokens

48x48, snapped plainly; all end with "muted overcast colours, strategy map token seen from above at an angle".

| File | PixelLab id | Description |
|---|---|---|
| `token_company.png` | object `c3cb78f2-5fc5-496c-a470-10566ad2581d` | a small band of three grim mercenaries in dull gambesons and leather with spears and a sword, one carrying a tattered grey company banner on a pole, marching |
| `token_bandits.png` | object `379f8d7f-c0df-4ed0-99ab-c5cc08e396fb` | a small band of three grim ragged bandits in hoods and patched leather with clubs and a bow, marching |
| `token_orcs.png` | object `e7355b1e-9d34-4878-a892-cb2806b252b7` | a small band of three brutal green-skinned orc warriors in crude hide and rusty iron armour with cleavers and axes, marching |
| `token_goblins.png` | object `9f82a709-0358-4e4d-aaf0-806ad16bbd20` | a small pack of four scrawny green goblins with big pointed ears and ragged clothes, carrying spears and knives, skulking |
| `token_undead.png` | object `6539fa9b-367e-4511-b2b4-96231821b2c6` | a small band of three undead skeleton warriors in rusted armour with old swords and spears, shambling, a faint cold blue glow in their eye sockets |
| `token_wolves.png` | object `7ff90767-da0d-4a2b-b6c5-21b4fa1e0261` | a pack of three gaunt grey wolves running together, bared fangs |
| `token_spiders.png` | object `cb76b50d-0eb9-4941-9e54-b7a9560d84b0` | two giant black hairy spiders with dull red markings crawling together, long legs |
| `token_boars.png` | object `aa19fa58-3e38-4d1b-9c04-1336770eb418` | two dark bristly wild boars with white tusks, running (asked for three; drawn facing left, mirrored; step 26) |

### Battlefield obstacles

Trees and rocks for the battle grid, by climate, drawn at 2 screen pixels per art pixel on the 64 px cells. Basic
mode, low top-down, medium shading and detail; trees 32x40, rocks 32x32. Snapped plainly (the desert ones with the
sand `--map`). Each description ends with "muted overcast colours, game obstacle".

| File | PixelLab id | Description |
|---|---|---|
| `battle_tree_1.png` | object `335cbe21-1516-4da9-9429-a7dd0fabfe19` | a gnarled leafless oak (came out a dead tree, kept) |
| `battle_tree_2.png` | object `a2556aa4-acc4-4742-accb-bacfb46d93e7` | a dark fir |
| `battle_rock_1.png` | object `afc25b49-caf1-438d-a3a0-21b2f83324ed` | a mossy grey boulder |
| `battle_tree_snow_1.png` | object `cf0f046f-54bc-4783-89f4-639a9b5dc327` | a snow-laden dark fir |
| `battle_tree_snow_2.png` | object `627aa617-8080-4dd0-9d96-093732bc851e` | a dead frosted tree |
| `battle_rock_snow_1.png` | object `9fab0cc5-43ea-414c-a927-ffd2b3441a7f` | a snow-capped boulder |
| `battle_tree_desert_1.png` | object `e84e517b-736f-4626-a09a-03b4ff983151` | a dead date palm |
| `battle_tree_desert_2.png` | object `51f6d036-e4a8-489d-a456-69070ea358af` | "a single twisted thorny acacia tree with sparse dull leaves, harsh and barren, grey-brown bark" |
| `battle_rock_desert_1.png` | object `b4d186da-a03b-45e1-852d-373badf1120e` | "a large weathered sandstone boulder, cracked and dusty, dull brown-grey, harsh and bleak" |

## Not used

| File | PixelLab id | Why |
|---|---|---|
| `water_grass_standard.png/.json` | tileset `f600cf39-0537-4fad-b1b0-e90486afdaf0` | first test (standard, bright meadow); pro looked richer |
| `water_grass_pro.png/.json` | tileset `d1b831b8-3659-40f8-8dbb-e5efc648536c` | first test (pro, bright meadow); too cheerful for the grimdark tone |
| `hills_rejected.png` | object `4b6e3589-90fa-45e9-9647-49c4061b0bf5` | a green blob that reads as a face |
| `hills_rejected_orange.png` | object `4b31dd4b-63dc-4ae2-bdd9-ea02b4f2b697` | orange mounds that read as haystacks |
| `mountain_snow_2_rejected.png` | object `5fcb6dae-1568-448c-89d6-eb3fdb59d0ed` | two purple cylinders that read as tree stumps |
| `mountain_snow_2_rejected2.png` | object `32399a22-5e2e-4527-b56b-f1945de915d0` | a narrow dark crag; stacked in a range it reads as a giant fir |
| `mountain_snow_2_rejected3.png` | object `5a199b3c-4703-4790-97b6-c785a9a59bfb` | one side sliced off square |
| `mountain_desert_1_rejected.png` | object `24671960-8fc8-4206-8cc8-c8ba4bf347c9` | a mesa whose purple shadows snap to black and whose faces snap to the sand colour |
| `hills_desert_1_rejected.png` | object `115bc4e9-395d-4f07-9978-2ab12f53edbf` | a flat sand blob that vanishes into the sand ground |
| `city_rejected.png` | object `cf7acd4c-836b-411b-8bc2-5ab569553c20` | a mostly empty walled yard, not a crowded city |
| `goblin_den_rejected.png` | object `77ef2c31-77d5-49f5-96d7-148afbff5b6a` | a bare doorframe on sand, no hillside |
| `spider_nest_rejected.png` | object `844062c3-4a8e-4fbf-90df-faf66aa31303` | a purple dead tree with no webs |
| `boar_wallow_rejected.png` | object `e27ae8a9-a7d0-4995-8c2c-c0caf9d810a6` | a red-brown lump in a puddle, no wallow to read (step 26) |
| `town_north_rejected.png` | object `bebe6782-ab5a-4347-836f-ad3e9eead7a5` | scattered fragments ("crowded ... houses") |
| `town_west_rejected.png` | object `fd209019-9acd-4abb-b18f-289eafd46ec6` | scattered fragments |
| `town_south_rejected.png` | object `adaf52fb-8c35-41bc-a08e-1d96d4a5f04c` | scattered fragments |
| `city_east_rejected.png` | object `51400aeb-4ea6-4dc1-a150-87d480217e3a` | an empty walled yard around one church |
| `city_south_rejected.png` | object `4694b1cb-3fd5-4a4d-9120-8585ddce1630` | ruined temple fragments, not a city |

## Cost

The Heartlands test patch used 41 PixelLab generations (515 left before, 474 after): 31 for the three
tilesets (1 standard, 2 pro) and 10 for the map objects. The commit message of 3286825 says 47 by mistake.

The snow and desert used 77 (474 → 397): 60 for the four pro tilesets and 17 for the map objects (5 of them rejected).

The city, castle and lair icons used 11 (397 → 386): 8 icons and 3 redone.

The regional settlement icons used 25 (386 → 361): 20 icons and 5 redone.

The map tokens used 7 (361 → 354).

The battlefields used 54 (354 → 300): 45 for the three road tilesets and 9 for the obstacles.
