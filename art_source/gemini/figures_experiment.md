# Animating the paper dolls with Gemini: the experiment (2026-12-14)

The owner's ask: after the beasts, animate the people too, and try weapon actions ("attach the weapon to a character model
we have and make the animations"). The people are paper dolls: a bare body with gear stacked on it in layers
(`scripts/art/paperdoll.gd`, README *Figures*), so whatever they wear shows. A Gemini sheet of a dressed figure bakes the gear
in; the experiment was whether Gemini can give the body and each piece of gear apart, frame by frame.

## What was painted (the owner's personal account, Hydrogen on High, one chat)

1. `figures/human_male_bare_sheet.png`: the human man's bare body (`refs/human_male_bare.png`, the set's `bare.png` enlarged
   six times) as a 6x5 sheet in the game's own view (three-quarters from above, facing the lower right): row 1 idle, 2 walk,
   3 an overhead one-handed slash, 4 a thrust, 5 two flinches and a fall. The fists close on nothing in the attacks.
2. `figures/human_male_sword_sheet.png`: "edit the sheet you just made: keep everything exactly as it is ... add only a
   short arming sword in his right fist in every frame, its blade following each motion".
3. `figures/human_male_dressed_sheet.png`: "edit the first sheet ... dress him only, in every frame, in the clothes of the man
   attached" (`refs/human_male_dressed.png`: the set's own trousers, boots, gambeson and helmet stacked).

## What came out

- **Gemini keeps the poses when told to add one thing.** `tools/sheet_layer.gd` compares the two sheets cell by cell: with the
  sword added, 7% of the bare body's pixels changed (about what the blade covers). The check picture (the body in grey, what
  changed in colour) shows the sword alone, in the fist, turning with every swing, thrust and fall.
- **So a layer is the difference of two sheets** (`figures/layers/`): the sword, and the clothes (a finer tolerance, 0.06,
  and holes filled where the coat matched the skin under it). Cut onto the set's own canvas (`tools/cut_figure_sheet.gd`,
  each frame anchored by its legs: Gemini's figure drifts in its cell), body + clothes + sword stack into a dressed man who
  slashes, thrusts and falls with everything in place (`figures/cut/`). Flaw: the blade thins at full thrust.
- **The fitter (`tools/anim_fit.gd`) still serves the small moves**: PixelLab's own gear fitted on Gemini's bare walk sits
  well; on the slash it breaks (a doubled helmet, sleeves left behind), as it did on PixelLab's attacks: it slides blocks,
  it cannot turn them.

## What it would take (not started: the owner's call)

Per paper-doll set (15 of them): one bare "actions" sheet, then one edit sheet per piece of gear that must follow the attacks
and the fall (body armor, helmets, trousers, boots, hair looks, shields) and one per weapon (its own family's moves: a slash
for swords and axes, a thrust for spears, a draw for bows...). Idle, walk and hit can stay PixelLab's, fitted as today.
Roughly 15 sets x 50 pieces, some 750 sheets, at the two accounts' daily limits (the school one stopped after about 5 today):
weeks, best done set by set, the human man first. The game would then play attack and death clips for people (the battle
already plays a figure's own, step 23d) with each layer's frames stacked as today's idle and walk are.
