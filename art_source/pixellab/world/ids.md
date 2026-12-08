# World map art: PixelLab ids

The originals of `assets/world/` (before `tools/snap_palette.gd`), with the PixelLab ids to fetch them again.
Tilesets: `https://api.pixellab.ai/mcp/tilesets/<id>/image?inline=true` and `.../metadata`.
Map objects: `https://api.pixellab.ai/mcp/map-objects/<id>/download`.

## In use

| File | PixelLab id | Made with |
|---|---|---|
| `water_grass_grim.png/.json` → `assets/world/water_grass` | tileset `31a02865-f58d-43ad-9abe-bd9c470f340b` | pro, 32 px, transition 0.25, the grimdark palette; "dark murky lake water under an overcast sky" / "dull olive-green moorland grass, sparse, weathered and windswept" / "low bank of dark wet mud and peat" |
| `forest_1.png` | object `1a4a9441-6b14-41d3-9a36-675e3c5346cc` | 32x32, "a dense clump of dark gnarled pine and oak trees..." |
| `forest_2.png` | object `e613d1e3-d1ee-4833-a49b-78edba7d80a4` | 32x32, "a small grove of twisted half-dead trees..." |
| `forest_3.png` | object `3893d60b-c9a4-4666-bb47-cae6559f354b` | 32x32, "a tight cluster of three tall dark fir trees..." |
| `hills_1.png` | object `f8e80eea-3c54-4373-9d72-6c8d0d78de45` | 32x32, "a low grassy knoll of withered olive moorland with a grey rocky outcrop..." |
| `mountain_1.png` | object `48c23100-c4ed-46ff-8cf7-0b8df1b0e0ed` | 32x40, "a jagged dark slate-grey mountain peak..." |
| `mountain_2.png` | object `cadddb8f-2010-486c-9695-09a939e4fe92` | 32x40, "a pair of sharp dark grey rocky crags with scree slopes..." |
| `village.png` | object `9fec1728-5210-458b-8f0c-6c954c08410e` | 48x40, "a poor grim medieval hamlet..." |
| `town.png` | object `98336d47-514f-416a-be87-53185ff5f9be` | 64x56, "a grim walled medieval market town..." |

All map objects: basic mode, high top-down, medium shading, medium detail.

## Not used

| File | PixelLab id | Why |
|---|---|---|
| `water_grass_standard.png/.json` | tileset `f600cf39-0537-4fad-b1b0-e90486afdaf0` | first test (standard, bright meadow); pro looked richer |
| `water_grass_pro.png/.json` | tileset `d1b831b8-3659-40f8-8dbb-e5efc648536c` | first test (pro, bright meadow); too cheerful for the grimdark tone |
| `hills_rejected.png` | object `4b6e3589-90fa-45e9-9647-49c4061b0bf5` | a green blob that reads as a face |
| `hills_rejected_orange.png` | object `4b31dd4b-63dc-4ae2-bdd9-ea02b4f2b697` | orange mounds that read as haystacks |

## Cost

The Heartlands test patch used 41 PixelLab generations (515 left before, 474 after): 31 for the three
tilesets (1 standard, 2 pro) and 10 for the map objects. The commit message of 3286825 says 47 by mistake.
