# World map art: Gemini prompt sheet

Prompts for the world map icons (settlements and lairs), for the *World art* step of `docs/todo.md`.
Terrain tiles stay with PixelLab (tilesets); these icons go through Gemini to save PixelLab generations.

## Workflow

1. Paste the **shared style** block, then one icon prompt, into Gemini (image generation).
2. Keep the original image in `art_source/gemini/world/<id>.png` (Godot ignores `art_source/`).
3. Convert it into a real sprite (absolute paths):

   ```
   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sprite_converter.gd -- INPUT assets\world\<id>.png 24
   ```

   The converter removes the magenta background, finds the size of the AI's "pixels", reduces the palette
   and redraws the outline in the game's outline colour.
4. Check the result at the target size below. If the converter misjudges the pixel size, pass it as the
   4th argument (`... OUTPUT 24 8`).
5. The art pass then hooks `assets/world/` into `PixelArt.settlement_texture()` and `PixelArt.lair_texture()`,
   keeping the code-drawn icons as the fallback.

Target sizes are in art pixels. The map tile is 32 screen pixels, and icons are drawn at 2x, so a
24x20 icon covers 1.5 tiles.

## Shared style (put this first in every prompt)

> Pixel art game icon for a medieval low-fantasy strategy world map. Three-quarter top-down view, seen from
> slightly above and to the south, like a map icon in a classic tactics game. Clean, readable silhouette at a
> small size, chunky pixels, a limited palette of muted earthy colours, a dark 1-pixel outline around the whole
> shape, no anti-aliasing, no text, no shadow on the ground. A single object centred on a flat solid magenta
> background (#FF00FF), with nothing else in the image.

## Settlements

Castles, and later the bigger settlements, show the owning noble house's banner. Draw it in **flat pure red
(#FF0000) with a flat pure yellow (#FFFF00) mark**, with no shading, so the game can repaint it in the house's colours.

| Id | Target size | Prompt |
|---|---|---|
| `village` | 24x20 | A small farming hamlet: two or three timber-and-wattle cottages with thatched straw roofs, a tiny vegetable plot and a wooden fence. Humble and rustic. |
| `town` | 32x28 | A market town: a cluster of half-timbered houses with red tile roofs around a small stone church tower, a low wooden palisade on one side. |
| `city` | 40x32 | A walled city: grey stone walls with two round towers and a gatehouse in front, many red and grey roofs packed inside, a tall cathedral spire in the middle. Prosperous and crowded. |
| `castle` | 36x36 | A stone castle keep on a small rocky rise: a square keep with crenellations, a curtain wall with two corner towers, and one tall banner pole on the keep with a hanging banner (flat pure red #FF0000 with a simple flat pure yellow #FFFF00 shape in the middle). |

### Regional variants (optional, later)

The same four icons, with the region's look added to the prompt:

- **North** (Norse): "dark timber longhouses with turf roofs, dusted with snow".
- **West** (Celtic): "round stone houses with conical thatched roofs, inside a ring of standing stones".
- **East** (Slavic): "log houses with carved gables and onion-domed wooden church".
- **South** (Greco-Roman): "whitewashed stone houses with terracotta roofs and a small columned temple".
- **Desert**: "sand-coloured adobe houses with flat roofs, a palm tree and a well".

## Lairs

| Id | Target size | Prompt |
|---|---|---|
| `bandit_camp` | 24x20 | A bandit camp in the wild: two patched brown canvas tents, a campfire with a thin wisp of smoke, a crude wooden lookout post and a few stolen crates. |
| `orc_warcamp` | 28x24 | An orc war camp: crude hide tents on bone poles, a spiked wooden palisade with sharpened stakes, a tall pole topped with a horned skull, smoky red campfire. Brutal and menacing. |
| `goblin_den` | 24x20 | A goblin den dug into a rocky hillside: a dark cave mouth framed by crooked wooden beams, junk and bones piled outside, a tattered green rag flag on a stick. |
| `undead_barrow` | 24x20 | An ancient burial mound: a grassy barrow with a stone doorway of three huge slabs, leaning runestones around it, a faint pale blue glow from the dark entrance. Eerie and cold. |
| `wolf_den` | 24x20 | A wolf den: a hollow under the roots of a huge old tree among boulders, scattered gnawed bones, a pair of yellow eyes glinting in the dark opening. |
| `spider_nest` | 24x20 | A giant spider nest: two dead trees wrapped in thick white webs, silk cocoons hanging from the branches, a dark hole in the ground at their roots. |

## Tips

- If Gemini adds a ground patch or shadow under the object, ask again with "no ground, no shadow, the object
  floats on the flat magenta background".
- If the result is too detailed to read at the target size, add "very simple shapes, few details, readable at
  24 pixels wide".
- Keep the same chat for a whole set (all settlements, then all lairs), so the style stays consistent; start
  each follow-up with "Same style as before:".
