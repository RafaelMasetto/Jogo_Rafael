# World map art: prompt sheet

Prompts for the world map art (the *World art* step of `docs/todo.md`). The tone is **grimdark-ish**: bleak,
weathered, overcast; mud, palisades, gibbets, dead trees. Everything ends up in one muted palette of 32 colours
(`tools/snap_palette.gd`).

## Which tool

- **Ground**: PixelLab `create_topdown_tileset`, `mode="pro"`, 32 px tiles, with the grimdark palette passed as
  `palette` (the colours are listed in `tools/snap_palette.gd`). One tileset joins two terrains (today: water and
  moorland). 15 generations each.
- **Forests, hills, mountains, settlements, lairs, bridges**: PixelLab `create_map_object` (1 generation each),
  high top-down view, medium shading and detail. Then snap the colours to the palette:

  ```
  tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/snap_palette.gd -- INPUT OUTPUT.png
  ```

  Keep the original in `art_source/pixellab/world/` and add its id to `art_source/pixellab/world/ids.md`.
- **Large illustrations** (main menu background, settlement window headers, event pictures): Gemini, with the
  `GEMINI_API_KEY` saved for the user's account. Snap them to the palette too.

## Words that set the tone

Add some of these to every description: *grim, bleak, weathered, overcast, muted colours, soot-stained, muddy,
crooked, sagging, dark timber, cold*. Avoid *lush, bright, cheerful, vibrant*.

## Sizes

Art pixels, drawn one-to-one on the 32 px map tile.

| Piece | Canvas |
|---|---|
| Forest, hill | 32x32 (one tile) |
| Mountain | 32x40 (overlaps the tile above) |
| Village | 48x40 |
| Town | 64x56 |
| City | 80x64 |
| Castle | 64x64 |
| Lair | 48x40 |
| Bridge | 32x32 |

## Settlements

Castles (and later the bigger settlements) show the owning noble house's banner. Ask for it in **flat pure red
(#FF0000) with a flat pure yellow (#FFFF00) mark**, no shading, so the game can repaint it in the house's colours;
snap the rest of the picture to the palette, but not the banner.

| Id | Description |
|---|---|
| `village` (done) | a poor grim medieval hamlet: three small dark timber hovels with sagging soot-stained thatched roofs, a crooked wooden palisade, a muddy yard, a thin wisp of chimney smoke, muted overcast colours, strategy map icon seen from above at an angle |
| `town` (done) | a grim walled medieval market town: crowded dark half-timbered houses with dull red and grey roofs around a squat stone church tower, a rough wooden palisade with a gate, a gibbet by the road, muted overcast colours, strategy map icon seen from above at an angle |
| `city` | a grim walled city: dark grey stone walls blackened by soot, two squat round towers and a gatehouse, many dull red and slate roofs packed inside, a tall dark cathedral spire, crows over the walls, muted overcast colours, strategy map icon seen from above at an angle |
| `castle` | a grim stone castle keep on a rocky rise: a square crenellated keep of dark weathered stone, a curtain wall with two corner towers, one tall banner pole on the keep with a hanging banner in flat pure red #FF0000 with a simple flat pure yellow #FFFF00 shape, muted overcast colours, strategy map icon seen from above at an angle |

### Regional variants (later)

The same icons, with the region's look added to the description:

- **North** (Norse): "dark timber longhouses with turf roofs, dusted with grey snow".
- **West** (Celtic): "round stone houses with conical thatched roofs, inside a ring of standing stones".
- **East** (Slavic): "log houses with carved gables and a dark onion-domed wooden church".
- **South** (Greco-Roman): "cracked whitewashed stone houses with faded terracotta roofs and a ruined columned temple".
- **Desert**: "sun-bleached adobe houses with flat roofs, a dry well and a dead palm".

## Lairs

| Id | Description |
|---|---|
| `bandit_camp` | a grim bandit camp in the wild: two patched filthy canvas tents, a smoky campfire, a crude wooden lookout post, stolen crates and a body hanging from a tree |
| `orc_warcamp` | a brutal orc war camp: crude hide tents on bone poles, a palisade of sharpened stakes, a tall pole topped with a horned skull, a smoky red fire |
| `goblin_den` | a goblin den dug into a rocky hillside: a dark cave mouth framed by crooked rotten beams, junk and bones piled outside, a tattered rag flag on a stick |
| `undead_barrow` | an ancient burial mound: a dark grassy barrow with a doorway of three huge stone slabs, leaning runestones, a faint cold blue glow from the entrance |
| `wolf_den` | a wolf den: a hollow under the roots of a huge dead tree among boulders, scattered gnawed bones, a pair of yellow eyes glinting in the dark |
| `spider_nest` | a giant spider nest: two dead trees wrapped in thick grey webs, silk cocoons hanging from the branches, a dark hole in the ground at their roots |

## Tips

- Judge every piece on the map, at its real size, not in the thumbnail.
- If a picture reads as something else (a face, a haystack), make another one: it costs 1 generation.
- Forests, hills and mountains need few pictures: the game also uses each one mirrored, and nudges them off
  the grid.
