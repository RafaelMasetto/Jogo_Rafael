# The gear's paper-doll layers: Gemini prompts (step 33f-2)

*Written by `tools/gear_layers.gd -- prompts` from `gear_layers/pieces.md` (each piece's description, in painting order)
and the gear still without art of its own: change those, not this file, and write it again.*

The owner, 2026-12-20: figures and gear come from Gemini (`CLAUDE.md`, *Figures, gear and animations from Gemini*), seven
peoples a picture. Each picture is one piece of armor worn by every people of a sheet at once, painted over their
mannequins (the bare bodies, flat green, `gear_layers/mannequins_<sheet>.png`), with the same peoples in their own clothes
attached for the style (`dressed_<sheet>.png`):

- **men**: the human, dwarf, elf, winged, orc and goblin men; **men and the dead** adds the skeleton and the draugr, for
  the pieces the dead wear too;
- **women**: the human, dwarf, elf, winged, orc and goblin women. The women's picture attaches the men's, painted first,
  so the piece is the same on everyone.

- **free men and the dead**, **free women** (the owner, 2026-12-22: orcs' and goblins' armor fits only their own, the
  undead's fits the free peoples too): the same peoples without the orc and the goblin, for the undead's armor.

An orcs' or goblins' piece not painted yet is not asked for here: only they wear it, so it waits for their new bodies and
a sheet of that people alone, several pieces a picture.

Painted in the paint queue (`tools\paint_queue.ps1`), one picture a chat. Then Claude cuts each into the layer of every
people that lacks it (the "Cut for" line), fitted to their idle, walk and hit, and writes a `_check.png` beside it:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/gear_layers.gd -- cut ID
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

The pieces are also worn by peoples who already have art for them (a human's chainmail); they are painted on everyone for
the likeness and cut only where they are missing. The painted blows (Gemini's action sheets) keep each piece's recoloured
stand-in until it is painted on them too. Gloves are not here: the figures draw no hands slot yet.
