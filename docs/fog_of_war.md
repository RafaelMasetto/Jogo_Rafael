# Step 34: a fog of war in battle (settled with the owner, 2026-12-19; built 2026-12-19 and 20, see docs/todo.md, Done)

The owner, 2026-12-19, while settling 33e: closed helmets should cost **ranged accuracy and vision range**, the vision
range "with Fog of War in battle". The accuracy is in (33e: -10 to hit with a shot, -5 for a Masterwork or Named closed
helmet). This step gives battles a sight to take away.

Drafted 2026-12-19 from the game as it was, then settled with the owner's answers the same day. Before the fog, the
owner had the board made bigger (step 34-0, below).

## The owner's answers (2026-12-19)

0. **First, a bigger board**: twice as wide and twice as tall (24 by 16), for the late fights' many fighters; the whole
   board at half size or close up at full size, the camera following whoever acts; the armies deployed nearer the
   middle, their front lines 11 tiles apart. Built as **step 34-0**.
1. **Sight 7** is fine.
2. Hidden enemies **vanish until seen again**: no outline where they were last seen.
3. **"Spotted!" stops a move**, for both sides.
4. **An archer shoots what they see themselves**: if nothing blocks their view of the target, they can shoot. Another
   fighter seeing it is not enough.
5. **The AI plays fair**: it sees only what its side sees.
6. **Night is in this step.** Who sees in the dark: **the undead only** (asked 2026-12-20).
7. The beasts' senses as proposed (wolves and boars smell, spiders feel); no others for now.
8. **Hiding and surprise** get a step of their own, after 34.
9. **No Options switch**: the fog is a feature of the game.

## How it works (after 34-0)

- The board is **24 by 16 tiles**; distance is counted in steps along the grid (Manhattan: 3 across and 2 down is 5).
- Each side deploys nearer the middle, three columns deep: the front lines start **11 tiles apart** (columns 6 and 17).
- A fighter has 9 action points; a step costs 2, so **4 tiles a turn**.
- Ranges: most melee reaches 1 (two-handed spears and polearms 2), thrown weapons 3-4, bows and crossbows 5-7, a longbow with
  Eagle eye 8.
- Trees and rocks already **block shots** (`BattleGrid.clear_line`), except trees for the Forest-born.
- Today **every fighter sees the whole field**, and so does the AI.
- The turn order across the top shows every fighter's portrait, enemies included. Holding Alt shows the tiles every
  enemy can reach and strike.
- The world has an hour (`Game.hour()`), but a battle does not use it. There is no weather.

## The design

### Sight

Each fighter has a **sight**: how many tiles away (counted as distance is) they see, along a line that trees and rocks
do not block. The same line as a shot, so "I can see him" and "I could shoot him" agree. A side sees what **any** of its
fighters sees (the company and its allies together), and the board shows the player that.

| | Sight |
|---|---|
| Everyone | **7** |
| A closed helmet (spangenhelm, closed helmet, bascinet, great helm, the faction visors) | **-2** (-1 at Masterwork and Named, as the shot) |
| Farsighted, Keen-eyed, Sharp-eyed | +1 |
| Shortsighted | -2 |
| The cliff lookout's calling (a skill there, "Sees far") | +2 |
| Eagle eye (bows) | +1 |
| Night | -3 |
| Dawn and dusk | -1 |
| Never less than | 2 |

With the front lines 11 apart, the two sides **start out of each other's sight** and meet in the second or third round on
open ground; in the forest and at a lair, trees cut the lines and a fighter may stay hidden much longer.

A fighter **always sees the tiles next to them**, whatever the line, the helmet or the night.

The **flying** (the winged, and flying beasts) see over trees, as they shoot over people today.

### What stays known

**The ground is always known**: trees, rocks, fences and roads are drawn as now. Only the fighters hide.

**The number of enemies is known** (the map's tooltip told the band): the turn order keeps a place for every enemy, an
enemy out of sight shown there as a **dark hooded "?" portrait**: you know someone acts, not who or where.

### What is hidden

- Tiles out of the side's sight are **dimmed** (a dark veil over them, soft at its edge).
- An enemy out of sight is **not drawn**, with its health bar, and **leaves no mark**: it vanishes until seen again.
- An enemy's turn out of sight is **quick**: no walking to watch, no waiting. The log says "Something moves beyond
  sight." in place of its name.
- An enemy who strikes or shoots **is seen** at that moment, and stays seen until the end of its next turn (a shot gives
  away where it came from): "An arrow from the trees! Mara is hit. A goblin archer is seen."
- Holding Alt shows the reach of the enemies in sight only.

### Attacking

- **A shot needs the shooter's own sight of the target**: in their sight range, and nothing in the way (the clear line
  a shot needs today). An ally seeing the target is not enough.
- A blow in melee is at a fighter next to you, always seen.
- **A Rain of arrows falls on a tile the shooter sees** (it was aimed at a tile already); the volley may hit hidden
  enemies standing round it.
- A free attack (leaving an enemy's side, a spear wall, a whirl, a hook) comes from a hidden enemy too: the enemy is
  next to you, so it is seen at once.

### Spotted!

A move **stops when a new enemy comes into sight**: the fighter halts on that tile, keeps the action points of the steps
not taken, and the log says "Spotted: two orc warriors!". For the company and the AI alike.

### The AI by the same rule

The enemy sees by the same sight.

- It **chooses targets only among those its side sees**; it remembers where it last saw the company, to go there (a
  memory for its moves only: the player sees nothing of it).
- Seeing nobody, it **advances toward the company's side** (it knows where the company came from), its shooters behind.
- **A lair's garrison holds** near its ground until it sees someone, is struck, or a few rounds pass.
- **The beasts' senses**: wolves and boars **smell** the company within 3 tiles, through trees and in the dark; spiders
  **feel** anyone who moved within 4. A sense finds where you are, for the beast; it does not let it shoot.

### Night

The battle takes the world's hour: **night** (21:00 to 5:00) costs 3 sight, dawn and dusk 1. The board is drawn darker
at night (a blue-black tint), a little at dawn and dusk. **The undead see in the dark** and lose nothing; **they alone**
(the owner, 2026-12-20: not the goblins, not the dwarves). Dawn is 5:00 to 7:00, dusk 18:00 to 21:00. Built in 34d.

### On screen and in the tooltips

- **Sight** on the side panel and on the company screen's sheet, with its tooltip: what it is, the number and where it
  comes from ("Sight 4: 7, great helm -2, night -3, keen-eyed +1, at least 2") and what changes it.
- The closed helmets' tooltips say "-2 sight" beside the shot.
- A dimmed tile's tooltip: "Out of sight: no one of the company sees here" (and why: too far, trees in the way).
- A test-only `--no-fog` (not an option for the player) keeps the older tests' battles as they were where they need it.

### Saves

A battle is not saved halfway, so the fog itself needs no save field.

## Parts

- **34-0. The bigger board**: 24 by 16, the camera, the armies nearer the middle (done, see docs/todo.md).
- **34a. Sight and the veil**: the sight number (base, helmets, traits, skills) with its tooltips, the side's sight
  through trees and rocks, the dimmed tiles, enemies out of sight hidden (board, health bars, turn order as "?", hover),
  shots only at what the shooter sees, a striker seen, the quick unseen turns and their log lines, Alt for the seen.
  The AI still sees everything in this part (said so in *Where things stand*).
- **34b. Spotted**: a move stops at a new enemy in sight, for both sides.
- **34c. The AI by the same rule**: targets among the seen, the last-seen places, advancing when blind, the garrisons
  holding, the beasts' senses.
- **34d. Night**: the battle's hour, the darker board, who sees in the dark.
- **34e. Balance runs** with the fog (the AI plays both sides by it), young and late companies, field, forest and lair.

After 34: **hiding and surprise**, a step of their own (a fighter standing still by trees seen only from nearer; a band
that ambushes the company starting unseen in cover; a camp caught asleep).
