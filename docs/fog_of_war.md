# Step 34: a fog of war in battle (draft, 2026-12-19)

The owner, 2026-12-19, while settling 33e: closed helmets should cost **ranged accuracy and vision range**, the vision
range "with Fog of War in battle". The accuracy is in (33e: -10 to hit with a shot, -5 for a Masterwork or Named closed
helmet). This step gives battles a sight to take away.

Drafted from the game as it is. **Nothing is built until the owner settles the questions at the end.**

## How it works today

- The board is **12 by 8 tiles**; distance is counted in steps along the grid (Manhattan: 3 across and 2 down is 5).
- Each side deploys on its own edge: the melee fighters in the front column (column 1, or 10 for the enemy), the shooters
  behind (column 0 or 11). The two front lines start **9 tiles apart**. There is no deployment phase.
- A fighter has 9 action points; a step costs 2, so **4 tiles a turn**.
- Ranges: most melee reaches 1 (spears and polearms 2), thrown weapons 3-4, bows and crossbows 5-7, a longbow with
  Eagle eye 8.
- Trees and rocks already **block shots** (`BattleGrid.clear_line`), except trees for the Forest-born. Forests and lairs
  are crowded with them (13-17 obstacles), the field and the hills less (6-13).
- **Every fighter sees the whole field**, and so does the AI: it picks targets among all of the company.
- The turn order across the top shows every fighter's portrait, enemies included.
- Holding Alt shows the tiles every enemy can reach and strike.
- The world has an hour (`Game.hour()`: before dawn, morning, afternoon, evening, night), but a battle does not use it.
  There is no weather.
- Traits about the eyes: Farsighted, Keen-eyed and Sharp-eyed (+5 with bows), Shortsighted (-10 with bows). The cliff
  lookout background has skills about seeing (Calls the wind, Sees it coming), and the bows branch has Eagle eye.

## The proposal

### Sight

Each fighter has a **sight**: how many tiles away (counted as distance is) they see, along a line that trees and rocks
do not block. The same line as a shot, so "I can see him" and "I could shoot him" agree. A side sees what **any** of its
fighters sees (the company and its allies together).

| | Sight |
|---|---|
| Everyone | **7** |
| A closed helmet (spangenhelm, closed helmet, bascinet, great helm, the faction visors) | **-2** (-1 at Masterwork and Named, as the shot) |
| Farsighted, Keen-eyed, Sharp-eyed | +1 |
| Shortsighted | -2 |
| The cliff lookout's calling (a skill there, "Sees far") | +2 |
| Eagle eye (bows) | +1 |
| Night (see *Night*) | -3 |
| Dawn and dusk | -1 |
| Never less than | 2 |

Why 7: the front lines start 9 apart, so the two sides **start out of each other's sight** and meet in the first round or
two on open ground. In the forest and at a lair, trees cut the lines and a fighter may stay hidden much longer. A bow
shoots about as far as its archer sees; a longbow with Eagle eye (8) needs someone nearer to see for it.

A fighter **always sees the tiles next to them**, whatever the line, the helmet or the night: nobody is surprised by the
man at their shoulder.

The **flying** (the winged, and flying beasts) see over trees, as they shoot over people today.

### What stays known

**The ground is always known**: the trees, rocks, fences and roads are drawn as now; the company looked at the field
before the fight. Only the fighters hide.

**The number of enemies is known**: the map's tooltip already told the band and its count. The turn order keeps a place
for every enemy, but an enemy out of sight shows as a **dark hooded "?" portrait** there: you know someone acts, not who
or where.

### What is hidden, and how it shows

- Tiles out of the side's sight are **dimmed** (a dark veil over them, soft at its edge).
- An enemy out of sight is **not drawn**, with its health bar.
- Where an enemy was **last seen**, a **faded outline** of it stays, with the round it was seen ("seen in round 3").
  Its tooltip: who it was, its Health then, and the round. It goes when the tile comes into sight again and is empty, or
  when the enemy shows elsewhere.
- An enemy's turn out of sight is **quick**: no walking to watch, no waiting. The log says "Something moves beyond
  sight." in place of its name.
- An enemy who strikes or shoots **is seen** at that moment, and stays seen until the end of its next turn (a shot gives
  away where it came from): "An arrow from the trees! Mara is hit. A goblin archer is seen."
- Holding Alt shows the reach of the enemies in sight, and of the outlines where they were last seen (marked as a
  guess).

### Attacking what you cannot see

- **A blow or a shot needs a target the side sees** (a spotter is enough: the archer at the back shoots what the man in
  front sees), and the shooter's own clear line, as today.
- **A Rain of arrows may fall on any tile in range**, seen or not: a volley into the trees where they were last seen.
  The same for other area attacks.
- A free attack (leaving an enemy's side, a spear wall, a whirl, a hook) comes from a hidden enemy too: the enemy is
  next to you, so it is seen at once.

### Spotted!

A move **stops when a new enemy comes into sight**: the fighter halts on that tile, keeps the action points of the steps
not taken, and the log says "Spotted: two orc warriors!". For the company and the AI alike. This is what makes a step
into the trees a choice: you may walk into a band you did not see.

### The AI by the same rule

The enemy sees by the same sight and remembers the company where it last saw it, as the player does.

- It **chooses targets only among those its side sees** (and walks toward the last-seen places).
- Seeing nobody, it **advances toward the company's edge** (it knows where the company came from), its shooters behind.
- **A lair's garrison holds** near its ground until it sees someone, is struck, or a few rounds pass: you go and find it.
- **The beasts' senses** (to settle): wolves and boars **smell** the company within 3 tiles, through trees and in the
  dark; spiders **feel** anyone who moved within 4. A sense finds where you are, not who you are.

### Night

The battle takes the world's hour: **night** (21:00 to 5:00) costs 3 sight, dawn and dusk 1. The board is drawn darker
at night (a blue-black tint), a little at dawn and dusk. Some **see in the dark** and lose nothing (to settle): the
undead, perhaps the goblins, perhaps the dwarves. Fighting at night then becomes a choice: the company that walks into
a camp at night sees less, as does the camp.

### On screen and in the tooltips

- **Sight** on the side panel and on the company screen's sheet, with its tooltip: what it is, the number and where it
  comes from ("Sight 4: 7, great helm -2, night -3, keen-eyed +1, at least 2") and what changes it.
- The closed helmets' tooltips say "-2 sight" beside the shot.
- A dimmed tile's tooltip: "Out of sight: no one of the company sees here" (and why: too far, trees in the way).
- An outline's tooltip, as above.
- **Options: "Fog of war in battle"**, on by default, for who wants the old way (and a `--no-fog` test option, so the
  older tests keep their battles).

### Saves

A battle is not saved halfway, so the fog itself needs no save field. The Options switch goes in the settings, not the
save.

## Parts

- **34a. Sight and the veil**: the sight number (base, helmets, traits, skills) with its tooltips, the side's sight
  through trees and rocks, the dimmed tiles, enemies out of sight hidden (board, health bars, turn order as "?",
  hover), blows and shots only at seen targets, a Rain at any tile, a striker seen, the Options switch and `--no-fog`.
  The AI still sees everything in this part (said so in *Where things stand*).
- **34b. Memory**: the outlines where last seen, the quick unseen turns and their log lines, Alt for the seen and the
  outlines.
- **34c. Spotted**: a move stops at a new enemy in sight, for both sides.
- **34d. The AI by the same rule**: targets among the seen, the last-seen places, advancing when blind, the garrisons
  holding, the beasts' senses.
- **34e. Night**: the battle's hour, the darker board, who sees in the dark.
- **34f. Balance runs** with the fog (the AI plays both sides by it), young and late companies, field, forest and lair.

## Questions for the owner

1. **Sight 7**, closed helmets -2 (-1 at Masterwork and Named)? Or another number (a shorter 5-6 makes every battle
   start blind and slower; a longer 8-9 leaves the fog mostly to the forests and lairs).
2. **Hidden enemies shown where last seen** (a faded outline), or gone entirely until seen again?
3. **"Spotted!" stops a move** for both sides?
4. **A spotter is enough to shoot** (an archer shoots what any ally sees), or must the archer see the target themself?
5. **The AI plays fair** (sees only what its side sees, remembers where), or does it keep seeing everything (an easier
   build, a harder game)?
6. **Night in this step**: -3 sight and a darker board? And who sees in the dark: the undead, the goblins, the dwarves,
   others?
7. **The beasts' senses**: wolves and boars smell within 3, spiders feel movement within 4? Others?
8. **Hiding and surprise** (for later, unless you want them now): a fighter standing still beside trees seen only from
   nearer; a band that ambushes the company starting unseen in cover, and a company that catches a band asleep starting
   with the first round. A step of their own after 34?
9. **An Options switch** to play without the fog, on by default?
