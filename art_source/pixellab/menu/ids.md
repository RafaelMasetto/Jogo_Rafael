# Main menu art: PixelLab ids

Downloads: `https://api.pixellab.ai/mcp/images/<id>/download`. The prompt is in `docs/world_art_prompts.md`
(*Main menu*).

| File | PixelLab id | Notes |
|---|---|---|
| `menu_background.png` → `assets/illustrations/menu_background.png` | image `a3da889b-9ec1-4780-8657-59c402bda29a` | `create_image_pro`, 320x180, no background, grimdark palette (passed through `snap_palette.gd`, unchanged colours) |
| `menu_background_rejected_flux7.png` | image `d62cd126-00fe-41a5-a9cc-fc5ce5ada059` | `create_image_pixflux`, seed 7: black letterbox bars |
| `menu_background_rejected_flux23.png` | image `2d79fff3-1ebd-485d-abc2-5977071925d1` | `create_image_pixflux`, seed 23: the castle right behind the menu panel, a bright yellow sky |

## Cost

12 generations (300 → 288): 10 for the pro picture and 1 for each pixflux try.
