# Monster kits: every monster its own actions and passives

*A design sheet, **approved by the owner as written** (2026-12-21). **38a, the shared mechanics,
is built** (2026-12-21, `scripts/battle/battle_mechanics.gd`); **All the beasts are in**: 38b, the ants, 38c,
the wolves, 38d, the spiders, and 38e, the boars (2026-12-21); of the armed peoples the undead (38f), the orcs (38g) and the goblins (38h) are in too (2026-12-22): **every monster has its kit**. Numbers are first guesses, to be tuned by the balance runs.*

## Why

The owner (2026-12-21): "I don't want a stronger monster of a kind to just have a stronger damage while doing the exact same
action." And: more mechanics from the monsters keep the player engaged, instead of the same thing in every battle; three
actions of their own each, plus passives, is fine.

What the game has today (`scripts/data/game_data.gd`, KITS and the natural weapons):

| Kind | Weakest | Middle | Strongest |
|---|---|---|---|
| Ants | Worker: bite, Pack hunter | Soldier: bite, Lock jaws, Pack hunter, Thick hide | Queen: **the soldier's bite and Lock jaws**, harder (15-22, through 1 armor), Thick hide, Dies hard |
| Wolves | Wolf: bite, Hamstring | Warg: bite, Drag down, Thick hide, Tearing jaws | Dire wolf: **the warg's kit plus Hamstring**, harder |
| Spiders | Giant spider: bite, Web, Venom | Spitting spider: spit, Blinding spit (its own) | Broodmother: **the giant spider's bite and Web**, plus Thick hide |
| Boars | Boar: Gore, Bowl over, Headlong charge | Great boar: **the same**, plus Thick hide, Dies hard | Razorback: **the same**, plus Ripping tusks |
| Undead | gear only, no skills | gear only | Draugr Lord, Barrow King: leaders with no skills of their own |

Also: Hamstring and Lock jaws are the same effect under two names (a stake: the target cannot move), and the queen, who
in nature is an egg-layer and no fighter, is the best biter of her brood.

## The rules

1. **Every beast has three actions no other monster has**, besides its plain blow (Bite, Gore, Spit). The plain blow
   can be shared within a kind. **The armed peoples** (undead, orcs, goblins), whose weapons already give them actions, get
   **one signature action and one passive of their own** on top of their gear; **their leaders keep full kits** (three
   actions of their own and passives). Settled with the owner, 2026-12-21.
2. **Beasts: one to three passives**, at least one its own. A passive shared within a kind is fine (the spiders' Venom); never
   one shared across kinds.
3. **A stronger monster of a kind has a different role**, not the weaker one's kit with bigger numbers. The numbers go up
   too, but the stronger one does other things.
4. **Toughness is a number, not a skill.** Thick hide (+18 armor) goes: its armor moves into `natural_armor`, so the
   passive slots go to behaviour.
5. **Every mechanic has an answer the player can find**: a blunt weapon finishes a skeleton, killing the queen breaks the
   brood, a gripped man's friend can make the soldier let go. The answer goes in the tooltip.
6. **The AI uses all of it**, and the tooltip says what each does, its numbers, and how to deal with it (step 21).
7. **Where an existing effect fits, use it** (net, grip, off balance, daze, push, pull, opened, swing round, dirt, nerve,
   bleed, poison); the new mechanics are listed below, built once and shared.

## New mechanics the kits need

Each is built once, in the battle, for every kit that uses it.

| Mechanic | What it does | Used by |
|---|---|---|
| **Summon** | puts new units on the field (at the edge, beside the summoner, or on a corpse) | queen, broodmother, Draugr Lord, Barrow King, Great Warchief, Goblin King |
| **Aura** | a passive on everyone of a side within N tiles | queen, warg, broodmother, Draugr Lord, Barrow King, great boar |
| **Bond** | when the leader dies, a test of nerve or a penalty for its kin | queen, warg, broodmother, Draugr Lord |
| **Interpose** | takes a blow meant for an ally next to it | ant soldier |
| **Burrow** | leaves the field and comes up elsewhere next turn | gold ant |
| **Leap** | moves to a tile and strikes, with no free attacks on the way | warg, giant spider |
| **Charge in a line** | runs straight, through or into a target | boar, great boar, razorback, draugr reaver |
| **Cocoon** | takes a man out of the fight until a friend cuts him free | broodmother |
| **Ground** | marks tiles (web, acid) that cost more to cross or harm who stands on them | spitting spider, broodmother |
| **Taunt** | the target can only attack the taunter next turn | draugr champion |
| **Rise again** | a fallen unit may stand up again unless finished in a given way | skeleton kin |
| **Armor wear** | knocks the target's armor down a condition (step 33b-1's conditions) | spitting spider, ant soldier |

## The gold ants

*The brood: many small workers that swarm, tunnel and haul; soldiers that are the real fighters; a queen who cannot fight
but holds the brood together. Kill the queen and the brood breaks.*

### Gold ant (worker, the red ant too)
Role: the swarm. Weak alone, a nuisance in numbers, and it drags the wounded away.
- Plain: **Bite** (3 AP, small and quick).
- **Formic spray**: 3 AP, range 2. A squirt of acid: little damage, all of it past the armor. Cooldown 2.
- **Haul away**: 4 AP. Seizes a man who is already gripped, netted or off balance and drags him one tile its way (the
  ant steps back). Pulls a man out of his line and into the brood. Cooldown 2.
- **Burrow**: 3 AP, once a battle. Digs into the ground and comes up on its next turn on any empty tile within 5. Flanks
  the line, gets at the archers.
- Passives: **Swarm** (+5 to hit for each other ant next to the target, at most +15; replaces Pack hunter, which stays the
  wolves'); **Alarm scent** (when an ant is wounded, the ants within 3 tiles get +10 Initiative next round).

### Gold-ant soldier
Role: the brood's fighter. Best melee skill and defense of the ants; holds, crushes and guards.
- Plain: **Bite** (4 AP, the hardest of the brood after the changes; the queen's goes down).
- **Lock jaws** (kept): the target cannot move while the soldier stays next to him. Cooldown 2.
- **Crushing hold**: 4 AP, only on the man it holds. A slow squeeze: cannot be dodged or blocked by a shield, a third past
  the armor, and the armor loses a condition. Cooldown 1.
- **Shield the brood**: 3 AP, a guard until its next turn: the first blow meant for an ant next to it (the queen first)
  hits the soldier instead, and it bites back at once.
- Passives: **Helmet head** (blows to its head do a third less: its head is its shield); **Soldier caste** (never wavers
  while a queen is on the field).

### Gold-ant queen
Role: no fighter. Huge, slow, armored, and the heart of the brood. The player wants to reach her; the soldiers are in
the way.
- Plain: **Bite** (weak: 8-12, -10 to hit; no Lock jaws).
- **Rally scent**: 4 AP. Every ant within 4 tiles: +10 to hit and +10 Resolve, and 10 fatigue back, until her next turn.
  Cooldown 3.
- **Call the brood**: 5 AP, twice a battle. Two workers come up out of the ground at the edge nearest her (one, in a
  weak brood).
- **Mark for the brood**: 3 AP, an enemy in sight. Every ant gets +15 to hit him for two turns, and the soldiers go for
  him. Cooldown 3.
- Passives: **Heart of the hill** (while she lives, the ants within 6 never waver; when she dies, every ant tests its nerve
  at -30, and the workers may flee); **Heavy with eggs** (moves at most 2 tiles a turn, cannot be pushed or thrown, never
  Off balance).
- Dies hard goes (it stays the boars'); her Health stays high.

## The wolves

*The pack: wolves harry and circle, the warg leads and leaps, the dire wolf is the terror of the pack.*

### Wolf
Role: the harrier. Bites and backs off, cripples, gets round the side.
- Plain: **Bite**.
- **Hamstring** (kept): the target cannot move. Cooldown 2.
- **Harry**: 4 AP. Bites and steps back a tile, with no free attack on it. Cooldown 2.
- **Circle the prey**: 2 AP. Moves up to 2 tiles while staying next to the same enemy, with no free attacks: the flank
  without paying for it. Cooldown 1.
- Passives: **Pack hunter** (kept, the wolves' alone); **Scent of blood** (+10 to hit a bleeding man or one under half
  Health).

### Warg
Role: the pack's leader. Leaps in, drags down, drives the pack.
- Plain: **Crushing bite**.
- **Drag down** (kept): off balance, loses AP. Cooldown 2.
- **Lunge**: 5 AP. Leaps up to 3 tiles in a line to a man and bites, with no free attacks on the way, +10 to hit. Cooldown 3.
- **Call the hunt**: 4 AP, once a battle. A howl: every wolf moves up to 2 tiles toward the warg's target at once, for
  free.
- Passives: **Tearing jaws** (kept, its own now); **Pack leader** (wolves within 5 get +10 Resolve and do not flee while it
  lives; when it dies, they test their nerve).

### Dire wolf
Role: the terror. Breaks bones and nerve; each kill feeds it.
- Plain: **Dire bite**.
- **Bone-breaker**: 5 AP, -10 to hit. A slow, crushing bite on a limb: the man loses 2 AP every turn for the rest of the
  battle, and the blow counts double for a lasting injury. Cooldown 3.
- **Dread howl**: 4 AP, once a battle. Every enemy within 4 tests his nerve; those who fail lose Resolve as from Break
  their nerve.
- **Shake and fling**: 5 AP. Bites, shakes and flings the man 1 tile away, off balance; a man it flings into another knocks
  him off balance too. Cooldown 2.
- Passives: **Bloodlust** (each kill gives it 4 AP at once); **Hide like iron** (no bleed: wounds do not bleed it).
- Hamstring, Drag down and Tearing jaws go: they are the wolf's and the warg's.

## The spiders

*The brood: spiders ambush and web; the spitter keeps its distance and eats armor; the broodmother breeds, wraps and
covers the ground in silk.*

### Giant spider
Role: the ambusher. Webs a man, leaps on him, reels him in.
- Plain: **Venom fangs**.
- **Web** (kept): netted. Cooldown 3.
- **Pounce**: 5 AP, once a battle. Leaps up to 4 tiles, over others, onto a man and bites at +15 to hit.
- **Reel in**: 3 AP, a webbed or netted man up to 3 tiles away: pulled 1 tile toward it, still netted. Cooldown 2.
- Passives: **Venom** (kept, the spiders'); **Eight eyes** (no flank bonus against it).

### Spitting spider
Role: the artillery. Keeps away, blinds, eats armor.
- Plain: **Spit**.
- **Blinding spit** (kept). Cooldown 2.
- **Acid spatter**: 6 AP, a tile in range. The tile and its neighbours: a little damage, and every armor there loses a
  condition; the acid stays a turn (who ends his turn there takes it again). Cooldown 3.
- **Scuttle back**: 3 AP. Up to 3 tiles away from the enemy, with no free attacks. Cooldown 2.
- Passives: **Venom**; **Corrosive** (each spit that hits takes a condition off the armor it hits).

### Spider broodmother
Role: the mother. Breeds, wraps the fallen, covers the field in web. Weak at the bite for her size, and the heart of the
brood as the queen is of the ants.
- Plain: **Brood-mother's fangs**.
- **Spawn spiderlings**: 5 AP, twice a battle. Two spiderlings come out of her (a new, tiny kit: one bite, 10 Health, very
  quick; they flee when she dies).
- **Cocoon**: 6 AP, a man next to her who is netted, webbed or down. Wrapped: out of the fight, poisoned each turn, until a
  friend next to him spends 4 AP to cut him free (a blade does it in 3). Cooldown 4.
- **Silk the ground**: 4 AP. Three tiles in a line in front of her are webbed: crossing one costs 2 AP more, and who ends
  his turn on one is netted. Cooldown 3.
- Passives: **Venom** (hers lasts three turns); **Mother of the brood** (spiders within 5 get +10 Resolve; when she dies,
  they test their nerve).
- Web goes: it is the giant spider's.

## The boars

*The sounder: the boar charges and tosses, the great boar tramples and stands at bay, the razorback is fury.*

### Wild boar
Role: the charger.
- Plain: **Gore**.
- **Bowl over** (kept): off balance, thrown back. Cooldown 2.
- **Charge**: 5 AP. Runs straight up to 4 tiles and gores the man at the end (Headlong charge counts every tile). Cooldown 2.
- **Toss**: 5 AP, -10 to hit. Gets its tusks under the man and throws him over its back to the tile behind it, off
  balance (swing round). Cooldown 3.
- Passives: **Headlong charge** (kept, the boars'); **Bristling** (when it is wounded, its next blow does +2).

### Great boar
Role: the sire of the sounder. Tramples through lines, and is deadliest when cornered.
- Plain: **Great tusks**.
- **Trample**: 6 AP. Runs straight up to 3 tiles through enemies: each it passes is struck at half damage and knocked off
  balance; it stops on the first empty tile. Cooldown 3.
- **Stand at bay**: 4 AP, a stance until its next turn: every enemy who steps next to it takes a free gore first.
- **Shoulder barge**: 4 AP. Pushes a man 2 tiles; if he hits another, both are off balance. Cooldown 2.
- Passives: **Dies hard** (kept, the great boar's and the razorback's); **Sire of the sounder** (boars within 4 get +5 to
  hit).
- Bowl over goes: it is the boar's.

### Razorback
Role: fury. Slashes everything round it and cannot be held.
- Plain: **Razor tusks**.
- **Razor sweep**: 6 AP, -10 to hit. A side-to-side slash at everyone next to it; each wound bleeds. Cooldown 3.
- **Gouging run**: 6 AP. Runs straight up to 3 tiles, gores the man in its way, and ends behind him. Cooldown 3.
- **Shake it off**: 3 AP, once a battle. Breaks free of every net, grip, snare, root and off balance, and gets 15 fatigue
  back.
- Passives: **Ripping tusks** (kept); **Dies hard**; **Blind rage** (under half Health: +2 AP a turn and never wavers, -10
  defense).
- Bowl over goes.

## The bronze birds (step 41i)

*The Stymphalian birds: a flock of the swamps, the first beasts that fly and shoot. The young ones are archers one cannot run down; the old one is the ground they come back to. **The answer is noise**, as it was for Heracles: metal on metal.*

### Bronze bird
Role: the archer in the air. Weak in the hand, never where it was.
- Plain: **Loose a feather** (4 AP, 1 to 4 tiles).
- **Bronze rain**: 6 AP, a tile in range. That tile and its neighbours: 2 to 4 Health with no roll, and the feathers stand in the ground two rounds: a step there costs a second tile's AP, a turn ended there as much Health again. Cooldown 3. *Answer: spread out.*
- **Take wing**: 3 AP. Up to 4 tiles, over everybody, no free attack. Cooldown 2. *Answer: a din first, then go at it.*
- **Pick the wound**: 4 AP, only at somebody beside it who bleeds or is below half their Health: 80% of the damage, all past the armor. Cooldown 2. *Answer: bind the wounded, or put them behind.*
- Passives: **Bronze wings** (it flies; wounded by hand it flutters a tile back, once a round), **Startled by a din** (its weakness).

### Bronze shrike (2026-12-25: the third kind; the owner: "much like we have the wolf, warg and direwolf")
Role: the butcher. Falls on somebody, or carries them off. Where the others fear a din and close steel, it fears arrows: so a flock asks for all three.
- Plain: **Bite** (4 AP, the hardest of the flying two).
- **Dive**: 5 AP, up to 5 tiles over everybody, 10% surer; a hit leaves no defense against the next blow. Cooldown 2.
- **Snatch up**: 5 AP, somebody beside it: up to 3 tiles off, as far as can be from their friends, 4 to 8 Health and off balance. Not heavy armor, not a centaur, not whoever keeps their feet. Cooldown 3.
- **Thorn feather**: 4 AP, 3 tiles, half the damage: nailed to the ground a turn. Cooldown 3.
- Passives: **Deaf as bronze** (no din, no clatter), **Arrows bring it down** (it flies; a wound from afar: no Dive and no Snatch up to the end of its next turn).

### Old bronze (leader)
Role: too heavy to fly. It holds ground, and the flock's nerve.
- Plain: **Bite** (4 AP, 2 tiles: a neck like a spear).
- **Wing of knives**: 5 AP, everybody next to it: half the damage and thrown a tile back. Cooldown 3.
- **Foul the ground**: 4 AP, the tiles within 2 of it for two rounds: whoever ends a turn there is poisoned two turns. Cooldown 4. *Answer: strike and step out.*
- **Clatter**: 4 AP. The birds within 6 shake off a fright and are 15% surer to hit. Cooldown 3. *Answer: it undoes one din, not two; or go for it first.*
- Passives: **Feathers of bronze** (shots do half: go up to it), **First of the flock** (+10 Resolve within 6; when it falls they test their nerve at -20).

**Make a din** (3 AP, cooldown 2) is open to everybody but beasts with a bird within 3 tiles that does not cower yet. A war cry, a shield bash, a spiked ram, a hog's squeal and an elkhound's bay do the same by the way. Startled: 15% less sure to hit, no Bronze rain, no Take wing, no fluttering, to the end of its next turn.

**Tuned by the runs** (AI on both sides, in a swamp, 4 battles each: few, enough for the direction only; won, and how many of the company stood at the end). Twice made harder: at first the flock was out of breath and silenced eleven times a battle, and the late ones hurt nobody. The fights are long, 17 to 21 rounds, for the birds keep away.

| Company | Birds | The drowned | Spiders, the same seeds |
|---|---|---|---|
| new, 5 (strength 1) | 3 of 4, 2.5 | 4 of 4, 2.8 | 4 of 4, 3.2 |
| middle, 8 (strength 3) | 4 of 4, 5.8 | 4 of 4, 6.8 | 4 of 4, 6.8 |
| late, 10 (strength 5) | 3 of 4, 6.2 | 4 of 4, 8.5 | 4 of 4, 7.2 |

## The mill-pond (step 41j)

*The vodyanoy, who keeps a pond and everybody who fell into it. **The answer is dry ground**: all three want people beside water, and are less without it. "Water" is a pool or flooded ground, on the tile or next to it (`Mechanics.by_water`).*

### Drowned
Role: slow hands. They hold, and walk whom they hold. Undead: no fear, no bleeding, no poison.
- Plain: **Clout** (4 AP).
- **Clutch**: half the damage; held until it is cut down or pushed a tile away. Cooldown 2.
- **Pull to the water**: 4 AP, whom it holds, a tile nearer to the water, no roll. *Answer: whoever keeps their feet; a friend with a blade.*
- **Lungful**: 3 AP, a chill: less Initiative and AP next turn. Cooldown 3.
- Passives: **Waterlogged** (blunt blows, points and arrows a third less: cut it), **Does not let go** (dazed or off balance, it still holds).

### Rusalka
Role: she brings people to the water, or the water to them. Weak in the hand.
- Plain: **Clout**.
- **Song over the water**: 4 AP, 6 tiles: a Resolve roll at -10, or up to 3 tiles toward the water. Cooldown 2. *Answer: Resolve; the fearless do not hear it.*
- **Comb the water**: 4 AP, 5 tiles, somebody dry: their tile and those next to it flooded for three rounds. Cooldown 3. *Answer: spread out, step out.*
- **Tickle**: 4 AP, a hit costs 3 AP and 15 breath. Cooldown 2.
- Passives: **Wet hair** (away from water she takes half as much again), **Nobody strikes her first** (each enemy's first blow or shot 20% less sure).

### Pond master (leader)
Role: the water itself.
- Plain: **Clout** (heavy).
- **Drag under**: 5 AP, somebody beside him with water beside them: 6 to 10 Health whatever the armor, and their next turn gone. Cooldown 3.
- **Through the water**: 3 AP, from beside one water to beside any other within 8 tiles. Cooldown 2.
- **Open the sluice**: 4 AP, the tiles within 2 of him flooded for three rounds. Cooldown 4.
- Passives: **Never dry** (6 Health back each turn begun beside water), **Keeper of the drowned** (the drowned within 6: +5 to hit; when he falls, 2 AP less for two turns).

## The armed peoples: undead, orcs and goblins

*Settled with the owner (2026-12-21): they fight with weapons, which already give them two actions each (three with a
shield), so each gets **one signature action and one passive of its own** on top of its gear, and a passive its whole
kind shares where it has one. **The leaders keep full kits**: three actions of their own and their passives, because a
commander must feel different from the ranks.* **Left open** (the owner, 2026-12-21): if in play they do not feel unique
enough to fight, the ranks go up to two signature actions and two passives each; to be worked out then. Bandits and the other men stay as they are: they fight as the player's
men do, from their gear and their skills.

### The undead

*Skeletons are brittle and relentless: they get up again unless broken, and they fight in rank. The draugr are strength
and grave-cold. The lords raise the dead and command them.*

Shared passives: the skeletons' **Reassemble** (slain by a blade, a point or an arrow, it stands up again next turn at a
third of its Health, once; a blunt blow, or a man who spends 3 AP standing on the bones, finishes it) and **Hollow ribs**
(kept: arrows pass through); the draugr's **Cold flesh** (kept: no bleed, no poison).

| Unit | Signature action | Passive of its own |
|---|---|---|
| Skeleton | **Heap of bones**: 3 AP, once a battle. Collapses into a heap until its next turn: blades and arrows do half, blunt blows double. | **Dogged**: when the man next to it steps away, it follows him a tile, for free. |
| Skeleton archer | **Grave-cold arrow**: +1 AP. The man loses 1 AP and 10 Initiative next turn. Cooldown 2. | **Ranked volley**: +10 to hit for each other skeleton archer that shot the same man this round. |
| Grave legionary | **Lock shields**: 4 AP, a stance: with another shielded legionary next to it, both get +15 defense and arrows from in front do nothing. | **Legion drill**: +5 defense for each legionary next to it, at most +15. |
| Grave javelineer | **Pilum in the shield**: a throw at a shielded man fouls his shield (no defense from it) until he spends 3 AP to wrench it free. Cooldown 2. | **Over the ranks**: its throws go over the heads of its own side. |
| Barrow warden | **None shall pass**: 4 AP, a stance: an enemy who steps next to it takes a free blow and stops there. | **Grave oath**: when an undead next to it falls, it gets 3 AP at once and +10 to hit the killer. |
| Draugr | **Grave grip**: 3 AP. A cold hand on the man's arm: +15 fatigue, and he cannot catch breath next turn. Cooldown 2. | **Unfeeling**: the first wound of a battle does nothing. |
| Draugr huscarl | **Sworn swap**: 3 AP. Trades places with an undead next to it and raises its shield at once (a shield wall). Cooldown 2. | **Lord's shield**: +10 defense while its leader is within 3. |
| Draugr reaver | **Raider's rush**: runs straight up to 3 tiles and chops, +5 to hit. Cooldown 3. | **Long reach**: its long axe reaches 2 tiles at the end of the rush. |
| Draugr champion | **Champion's challenge**: 3 AP, an enemy in sight: next turn he can attack only the champion (or no one). Cooldown 4. | **Deathless**: once a battle, a blow that would kill it leaves it at 1 Health, and every enemy within 3 tests his nerve. |

#### Draugr Lord (leader)
Role: the commander. Raises the fallen, drives his dead.
- **Raise the fallen**: 5 AP, twice a battle. A corpse within 4 tiles, of either side, stands up as a skeleton in that
  man's own gear. (A slain mercenary rising against his friends: the bodies are worth guarding.)
- **Command of the dead**: 4 AP. An undead within 4 gets 4 AP at once. Cooldown 2.
- **Grave chill**: 5 AP, once a battle. Every enemy within 3: -10 to hit and -15 Initiative for two turns.
- Passives: **Cold flesh**; **Lord of the barrow** (undead within 5 get +5 to hit); **Bound to him** (when he falls, his
  skeletons lose 2 AP for two turns: the binding falters).

#### Barrow King (Queen) (leader)
Role: the old king. Wakes the host, freezes men with a word, feeds on life.
- **Wake the host**: 6 AP, once a battle. Three skeletons claw up out of the ground around him.
- **Word of the king**: 5 AP, once a battle. Every enemy within 4 tests his nerve; who fails loses his next turn, frozen
  with dread.
- **Crown's due**: 4 AP, a man next to him: drains 8-12 Health past the armor and heals the king as much. Cooldown 2.
- Passives: **Cold flesh**; **The dead march at his word** (every undead gets +2 AP in the first round); **Throne-sitter**
  (+15 armor in any turn he did not move).

### The orcs

*Strength, rage and fear of the chief.*

| Unit | Signature action | Passive of its own |
|---|---|---|
| Orc whelp | **Prove yourself**: +15 to hit, +2 damage on a man an older orc hit this round. Cooldown 2. | **Eager**: +10 Initiative. |
| Orc warrior | **Tusk butt**: 3 AP, a headbutt: little damage, dazed. Cooldown 3. | **Thick skull**: blows to its head do a third less. |
| Orc bloodrager | **Blood frenzy**: 2 AP. Until its next turn: +4 damage, -15 defense, 5 Health back for each blow that wounds. Cooldown 3. | **Feeds on pain**: under half Health, +1 AP a turn. |
| Orc ironback | **Iron advance**: 2 AP. This turn it walks through blows: free attacks on it do half. Cooldown 2. | **Ironback**: cannot be pushed, pulled or thrown. |
| Orc shield-tusk | **Spiked ram**: a shield blow that pushes the man a tile and opens a wound that bleeds. Cooldown 2. | **Wall of tusks**: +10 defense beside another shield-tusk. |
| Orc spear hurler | **Pinning throw**: a javelin at the legs: he cannot move next turn. Cooldown 3. | **Strong arm**: +1 range to its throws. |
| Orc axe hurler | **Two at once**: 6 AP, throws two axes at -15, at one man or two next to each other. Cooldown 3. | **Close throw**: no penalty for throwing at a man next to it. |
| Orc skullbreaker | **Skull-splitter**: +1 AP, +40 chance to hit the head. Cooldown 2. | **Trophy-taker**: each kill makes every enemy within 3 test his nerve. |

#### Orc warlord (leader)
- **Bellowed order**: 4 AP. An orc within 4 gets 4 AP at once. Cooldown 2.
- **Blood oath**: 5 AP, once a battle. Every orc within 4: +4 damage for two turns.
- **Make an example**: +1 AP, -5 to hit. If it kills, every enemy within 3 tests his nerve and every orc within 3 gets
  +10 Resolve. Cooldown 3.
- Passives: **Fear of the chief** (orcs within 5 do not flee while it lives).

#### Orc warchief (leader)
- **Drive them forward**: 4 AP, once a battle. Every orc moves up to 2 tiles toward the enemy at once, for free.
- **Throw down**: 5 AP. Grabs a man next to it and slams him down: dazed and off balance. Cooldown 3.
- **Hunt the chief**: 3 AP. Every orc gets +15 to hit the enemy's leader (the player's captain) for two turns. Cooldown 4.
- Passives: **Warchief's due** (5 Health back each time an orc within 4 kills); **Fear of the chief**.

#### Great Warchief (leader)
- **Gather the clans**: 6 AP, once a battle. Two orc warriors come in at the nearest edge.
- **Bone banner**: 4 AP, once a battle. Plants its banner on a tile next to it: orcs within 3 of the banner get +10
  Resolve and never flee while it stands (an enemy next to it can tear it down for 4 AP).
- **Earth-shaker**: 6 AP. Its great cleaver into the ground: everyone next to it, friend or foe, is off balance and takes
  a little damage. Cooldown 3.
- Passives: **Feared above all** (orcs never flee while it lives; when it falls, every orc tests its nerve at -20).

### The goblins

*Small, many, cowardly and full of tricks. Four of them already have a trick from their background, which is their
signature.*

| Unit | Signature action | Passive of its own |
|---|---|---|
| Goblin skirmisher | **Stab and scurry**: its blow, then a free step back. Cooldown 2. | **Slippery**: +15 defense against free attacks. |
| Goblin archer | **Shoot from behind**: +1 AP. A shot over a goblin next to it, who shields it: +15 ranged defense until its next turn. Cooldown 2. | **Small target**: +5 ranged defense. |
| Goblin cutthroat | **Dirt in the eyes** (kept). | **Knife in the back**: double damage on a man it strikes from behind. |
| Goblin sharpshooter | **Eye shot**: +1 AP, -15 to hit: blinded (as dirt). Cooldown 3. | **Patient**: +10 to hit in a turn it did not move. |
| Goblin netter | **Cast the net** (kept). | **Biggest first**: +10 to hit the largest man (an orc, a man in plate). |
| Goblin snarer | **Set a snare** (kept). | **Knows the ground**: its own snares never catch a goblin. |
| Goblin poisoner | **Nightshade** (kept). | **Lingering**: its poison lasts a turn longer. |
| Goblin pole-hand | **Leg cut**: from 2 tiles, off balance. Cooldown 2. | **Behind the others**: +10 defense while a goblin stands between it and the man it strikes. |

#### Goblin boss (leader)
- **Whip them on**: 3 AP. A goblin within 3 gets 4 AP at once and loses 3 Health. Cooldown 2.
- **Behind you, lads**: 2 AP, a guard until its next turn: the first blow on it goes to a goblin next to it instead.
- **Shiny ones first**: 3 AP. Every goblin gets +10 to hit the best-armored enemy for two turns. Cooldown 4.
- Passives: **Cowards' master** (goblins within 5 do not flee while it lives).

#### Goblin overseer (leader)
- **Crack the whip**: 4 AP, once a battle. Every goblin within 3 gets +1 AP for two turns and loses 2 Health.
- **Loose!**: 5 AP, once a battle. Every goblin archer and sharpshooter shoots at once, for free, at the man it marks.
- **Net them!**: 3 AP. A goblin netter gets its net back (one more cast). Once a battle.
- Passives: **Counts the dead** (goblins do not flee until half of them have fallen).

#### Goblin King (Queen) (leader)
- **Throne of shields**: 4 AP, a stance: +20 defense, and every goblin next to it +10.
- **Bring me its head!**: 3 AP, an enemy in sight. Every goblin gets +15 to hit him; the one who kills him gets 4 AP.
  Cooldown 4.
- **The King's Teeth**: 6 AP, once a battle. Three goblin cutthroats come up out of the tunnels at the nearest edge.
- Passives: **Royal coward** (once a battle, under half Health, it trades places with any goblin within 3).

## The art this needs

Every new action wants a clip of its own in the Gemini sheets (step 37's way: 12-frame clips). Until one is painted, it
borrows the nearest clip it has (the attack, or the step 37 clip of the same family), as the weapons' actions do today.

**Step 37's prompts are rewritten for these kits** (2026-12-21, `art_source/gemini/beast_actions_prompts.md`, back in
the paint queue): every beast's clips, a sheet A of two clips and a sheet B of one per kind, the first look of a kind in
full and the others as variations, and the spiderling as a new creature (a design still, then its own sheets; its line
in the creatures' design sheet of `event_pictures_prompts.md`). Moves that only walk (Circle the prey, Scuttle back) play
the walk.

## The order of work (a draft)

- ~~**38a**: the shared mechanics (summon, aura, bond, interpose, burrow, leap, charge in a line, ground, cocoon, taunt, rise
  again, armor wear), each with tests.~~ Done 2026-12-21 (see below).
- ~~**38b**: the ants (they are the newest, and the clearest case).~~ Done 2026-12-21 (see below).
- ~~**38c**: the wolves~~ (done 2026-12-21, see below), ~~**38d** the spiders, **38e** the boars~~ (done 2026-12-21, see below).
- ~~**38f**: the undead (signatures, passives, the two lords' kits).~~ Done 2026-12-22 (see below).
- ~~**38g**: the orcs~~ (done 2026-12-22, see below), ~~**38h** the goblins~~ (done 2026-12-22, see below).
- **38i**: the beast action prompts rewritten for the new kits; then balance runs per kind.

Each part: tooltips with the numbers and the answer, translations, the AI, tests, the README.

## How 38a settled what the sheet left open

- **Interpose** takes a blow, not a shot: an archer is one answer to a guard.
- A **charge** or a **trample** pays its run with the action, but free attacks, a Levelled spear, a snare and a Halt! stop it
  as they stop a walk: the spear is the answer to a boar. A **leap** gives no free attack.
- **Burrow** leaves the field but still counts as standing for its side; it comes up at the start of its next turn.
- **In a cocoon** nobody can strike you and you hold nobody; if all of the company still in the fight is wrapped, the battle is
  lost. Poisoned each turn, never to death.
- A **web on the ground** lasts the battle and costs a second tile's AP; who ends a turn on it is netted, but not twice
  running, so they can walk off. **Acid** lasts the next round, 2-4 Health, never the last. Neither touches the side that laid
  it; flyers pass over the web.
- **Reassemble**: the bones rise at the start of the next round, on their tile or a free one beside it. With no other enemy
  standing the battle is won, bones or no bones.
- The **summoned** act from the next round, leave no loot, and do not march on with a warband that survives.
- **Auras** do not add up with the same one from a second leader, never reach the leader, and stop while it flees.
- (38b) A passive's name, description, picture (`assets/ui/skill_icons/`) and place in a kit come with the kit's own part.

## How 38b built the ants

- **Helmet head** changed: beasts have no head to be hit on in this game, so "blows to its head do a third less" would have
  done nothing. Instead, **while no more than one enemy stands next to it, blows do a third less**: it keeps its head to them.
  The answer is to get round it with two; a shot does not care. (The orc warrior's Thick skull is fine as written: orcs have
  heads.)
- **Lock jaws** now holds for as long as the soldier stays beside the target, as the sheet says (before, for one turn). It lets
  go when it is killed, pushed off, dazed, knocked off balance or fleeing.
- **Haul away** takes over a hold: a man gripped by the soldier is dragged off in the worker's own jaws, still held.
- **Crushing hold** cannot miss (100%). **Mark for the brood** lasts this round and the next. The queen's **Call** brings one
  worker in a brood below Very strong, two from there on.
- **The queen lets them come**: while others of her brood fight, she does not walk up to an enemy within 6 tiles.
- **Tuned by the runs**: the soldier's bite 10-15 (11-17 before), the spray 30% of the bite, the crush 60%. A new company against
  a Normal brood, 14 seeds: 8 won and 2.2 dead a battle, against 9 and 2.0 with the old ants. Very strong and Legendary broods:
  12 of 12 won as before, but in 16 rounds instead of 10, with 0.5 dead a battle instead of 0.1.

## How 38c built the wolves

- **Circle the prey** adds something the sheet did not say: **the next bite at the one it circled has +10 to hit that turn**.
  In this game a flank comes from friends beside the target, not from where the attacker stands, so going round would have
  brought nothing. The AI circles when it has the AP for one more bite but not two.
- **Harry** is the last bite of a wolf's turn: a tile back, so the man has to come to it.
- **Lunge** goes over people but not over trees and rocks, in a straight line, and needs a free tile beside its prey.
- **Call the hunt**: the prey is the nearest enemy; a wolf with an enemy at its side stays where it is.
- **Bone-breaker**'s 2 AP a turn count once a man, however many bones break. It is twice as likely to scar for good.
- **Shake and fling** into someone knocks both off balance and moves nobody.
- **Hide like iron**: no grievous wound and no tearing bleeds it (it still leaves blood on the ground: it is alive).
- **Tuned by the runs**: without Pack hunter the warg and the dire wolf had lost their aim, so it went into their numbers (warg:
  skill 62-68, Health 44-56; dire wolf: skill 70-76, Health 80-94) with Thick hide's 18 armor; a wolf bites for 10-15. The same
  18 battles: Normal and Very strong packs 12 of 12 won as before, with 0.3 dead a battle; Legendary 5 of 6 (6 of 6 before),
  12 rounds (8) and 0.7 dead (none).

## How 38d built the spiders

- **Reel in** and **Acid spatter** need no roll: the first works only on somebody already caught, the second is a splash. The
  spatter spares her own side; what it does at once is what the acid on the ground does later (2-4 Health, a condition).
- **Cocoon** is rolled (a netted man is 10% easier), on whoever is netted, held or off balance beside her.
- **Silk the ground** lies **across** her front: the tile picked and the two at its sides, also under people. Whoever ends a
  turn there is netted, and then she can wrap them.
- **Eight eyes** takes away the +10 for each friend beside it.
- **The spiderling** (`spiderling`): 10 Health, Initiative 130-145, a bite of 4-6 for 3 AP, no venom. Only ever spawned; they run
  as soon as no broodmother is left. Painted by the owner the same day (two 12-frame sheets), 17 pixels high beside the ants' 21.
- **Tuned by the runs**: more Endurance for all three (they were out of breath in long fights), the broodmother's bite 12-18 but
  surer, the spitter's Aim 64-72 and Health 50-60. The same battles: all won, as before, but a new company loses 0.4 men a
  battle to a Normal brood, a middle one 1.0 to a Very strong brood, a late one 0.6 to a Legendary one; the old spiders never
  killed anybody.

## How 38e built the boars

- **Headlong charge** is the wild boar's alone now, as the sheet has it; the great boar and the razorback have other ways to run.
- **Charge**, **Trample** and **Gouging run** are straight, along a row or a column, and what stops a walk stops them: free attacks, a
  Levelled spear, a snare. A run through people needs a free tile behind them: a second rank with no gap stops it.
- **The AI steps into line** first when it has the AP (`BattleAI.charge_setup`): without that a boar charged less than once a battle.
- **Toss** leaves the man on the boar's other side; if that tile is taken he only loses his balance.
- **Shoulder barge** does half the damage besides its push.
- **Stand at bay** is a stance: one gore for each enemy who steps up, and a hit stops them there.
- **Shake it off** also gives back the AP a daze or a sweep cost it that turn, and clears dirt from its eyes.
- **Tuned by the runs**: Razor sweep and Gouging run cost 5 AP (at 6 a plain gore was always the better deal); tusks 11-17, great
  tusks 15-23; skill 52-60, 64-70 and 72-78; Health up for the two big ones. The same 15 battles: all won, as before, now with 0.2
  dead a battle against a Normal and a Legendary sounder, none against a Very strong one (none at all before). **The boars are
  still the mildest of the beasts.**
- **Thick hide** is gone from the game with them (its 18 armor is in each hide).

## How 38f built the undead

- **Where it lives**: a kit's `"actions"` (on top of its gear's) and `"skills"`; the passives are a skill branch, `undead`, that nobody
  can learn. **Hollow ribs** and **Cold flesh** are the peoples' own traits, as before.
- **More AP comes on the next turn** (Grave oath, Command of the dead), not at once: a turn already over does not open again.
- **Locked shields** stop shots only from the side they face, and only while two stand locked beside each other. The legionary has to
  act to lock; its neighbour is locked with it.
- **Pilum in the shield** does 30% of a throw's damage besides, and costs the bearer 3 AP and 6 fatigue to wrench free.
- **Raider's rush** ends two tiles away when it can: the reaver strikes from there, out of a sword's reach.
- **Champion's challenge** needs no roll. The AI calls out whoever not beside it would hurt it the most, those who shoot
  first, and nobody already called out.
- **Raise the fallen** takes people's bodies only, the nearest first. The risen wear a copy of what the dead wore, are not raised
  twice, and leave no loot.
- **Grave chill** lasts this round and the next two. **Throne-sitter** mends 10 armor a turn instead of giving 15.
- **Tuned by the runs** (same seeds, old undead against new; won of fought):

  | Host | Old | New |
  |---|---|---|
  | Normal | 7 of 8 | 6 of 8 |
  | Strong | 5 of 5 | 5 of 5 |
  | Very strong | 0 of 5 | 1 of 5 |
  | Deadly | 2 of 5 | 2 of 5 |
  | Legendary | 4 of 5 (1.6 dead) | 3 of 5 (3.8 dead) |

  Switching parts off showed that the **lords' kits** decide the late battles (without them 4 of 4 were won, with them none), so the hosts
  they lead lost two bodies each, Command of the dead comes every fourth turn, Crown's due every third, and every undead has less Health
  and most less skill than before. **Very strong hosts were already the hardest of the five** against the runs' company, and still are.
- **A side that sees nobody** now searches the other side's ground: one run stood still from round 70 to 150 over a last man in a corner.

## How 38g built the orcs

- **The passives** are in the orcs' own skill branch, marked `"kit_only"`: only the kit gives them, no orc learns another rank's.
- **Prove yourself** counts a hit of the last round too: a whelp is Eager and goes before its elders.
- **Iron advance** also keeps free attacks from stopping it (half damage alone changed nothing: the first hit held it). A levelled spear,
  a snare or a Halt! still stops it. The AI uses it to get past the line to an archer or somebody badly hurt.
- **Two at once** costs a throw's AP and loses 10 to hit, not 6 AP and 15: a hurler has no more AP than that after closing in.
- **Close throw**: there was no penalty for a throw at someone beside it to take away, so it is +10 to hit within 2 tiles.
- **Bellowed order** is a free blow at once, not 4 AP: AP given out of turn would wait for the next turn, as the draugr lord's Command
  does, and the two lords would do the same thing.
- **Hunt the chief** goes for the highest level: the company has no captain in the rules.
- **The chiefs have no War Cry** any more: their own actions do the frightening.
- **The bone banner** blocks no tile; whoever stands on it or beside it can tear it down.
- **Tuned by the runs** (same seeds, old orcs against new; won of 5, dead a battle):

  | Horde | Old | New |
  |---|---|---|
  | Normal | 5 (0.4) | 5 (0.6) |
  | Strong | 5 (1.2) | 5 (1.6) |
  | Very strong | 0 (7.0) | 0 (4.6) |
  | Deadly | 1 (6.4) | 4 (3.4) |
  | Legendary | 4 (2.4) | 3 (4.8) |

  For that most orcs lost about a tenth of their Health and a little skill, and the great horde one body (its chief calls two more).

## How 38h built the goblins

- **Greased**, not Slippery: every goblin has the trait Slippery already (15% off free attacks); the sneak has as much again.
- **Small target** gives 10, not 5: 5 would not be felt.
- **Knife in the back**: nobody faces a way in the rules, so "from behind" is from straight across one of its own side.
- **Knows the ground**: no snare ever caught its own side, so instead the snarer's hold whoever steps in for the rest of that turn.
- **Biggest first**: a centaur, an orc, or anyone whose Load is at least half way to heavy.
- **Whip them on**: 3 AP on the next turn, not 4 at once, and that turn comes next if the goblin has not acted: the answer to
  the lords' other gifts of AP is to kill the giver, here it is to act before the one he whips.
- **Crack the whip** gives 2 AP a turn, not 1.
- **Net them!** gives every netter who has thrown its net a new one.
- **Eye shot** loses 10 to hit, not 15. The leaders have no War Cry any more, as the orcs'.
- **Tuned by the runs** (same seeds, old goblins against new; won of 5, dead a battle). Nobody's Health or skill changed:

  | Gang | Old | New |
  |---|---|---|
  | Normal | 5 (0.0) | 5 (0.0) |
  | Strong | 5 (0.4) | 5 (0.2) |
  | Very strong | 4 (1.2) | 5 (1.0) |
  | Deadly | 5 (1.0) | 5 (1.6) |
  | Legendary | 4 (2.6) | 3 (4.8) |

  **The goblins are still the mildest of the armed peoples** below Legendary. The king's throne is what made the last one harder.
