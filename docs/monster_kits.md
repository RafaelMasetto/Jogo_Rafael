# Monster kits: every monster its own actions and passives

*A design sheet for the owner to approve (2026-12-21). Nothing here is in the game yet. Numbers are first guesses, to be
tuned by the balance runs.*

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

1. **Every monster has three actions no other monster has**, besides its plain blow (Bite, Gore, its weapon's). The plain
   blow can be shared within a kind.
2. **One to three passives**, at least one its own. A passive shared within a kind is fine (the spiders' Venom); never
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
| **Summon** | puts new units on the field (at the edge, beside the summoner, or on a corpse) | queen, broodmother, Draugr Lord, Barrow King |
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

## The undead

*Skeletons are brittle and relentless: they get up again unless broken, and they fight in rank. The draugr are strength
and grave-cold. The lords raise the dead and command them.*

Their weapons keep their own actions (a skeleton's sword still slashes); these are theirs as well.

### Skeleton
- **Bone toss**: 3 AP, range 3. Hurls its own skull or a bone: little damage, a chance to daze. Cooldown 3.
- **Dogged**: 2 AP, a guard until its next turn: if the man next to it steps away, it follows him a tile, for free.
- **Heap of bones**: 3 AP, once a battle. Collapses into a heap until its next turn: blades and arrows do half, blunt
  blows do double.
- Passives: **Reassemble** (the skeletons': slain by a blade, a point or an arrow, it stands up again next turn at a third
  of its Health, once; a blunt blow, or a man who spends 3 AP standing on the bones, finishes it); **Hollow ribs** (kept:
  arrows pass through).

### Skeleton archer
- **Ranked volley**: its shot gets +10 to hit for each other skeleton archer that shot the same man this round.
- **Grave-cold arrow**: +1 AP. The man loses 1 AP and 10 Initiative next turn. Cooldown 2.
- **Rattle back**: 3 AP. Up to 2 tiles away, with no free attacks. Cooldown 2.
- Passives: **Reassemble**; **Hollow ribs**.

### Grave legionary
- **Lock shields**: 4 AP, a stance: with another shielded legionary next to it, both get +15 defense and arrows from in
  front do nothing.
- **Advance in step**: 3 AP. It and every legionary next to it move one tile the same way, together.
- **Hold the line**: 2 AP, a guard: it cannot be pushed, pulled or thrown, and an enemy who walks past it takes a free
  thrust.
- Passives: **Reassemble**; **Legion drill** (+5 defense for each legionary next to it, at most +15).

### Grave javelineer
- **Pilum in the shield**: throws a pilum at a shielded man: his shield is fouled (no defense from it) until he spends 3
  AP to wrench it free. Cooldown 2.
- **Over the ranks**: its throw goes over the heads of its own side, at -10. Cooldown 1.
- **Pin to the earth**: a pilum at a man who is down or off balance: rooted (he cannot move) until he spends 2 AP to pull
  it out. Cooldown 3.
- Passives: **Reassemble**; **Hollow ribs**.

### Barrow warden
- **Door-ward sweep**: its greatsword at everyone in front of it (three tiles), -10 to hit. Cooldown 3.
- **None shall pass**: 4 AP, a stance: an enemy who steps next to it takes a free blow and stops there.
- **Grave oath**: when an undead next to it falls, it gets 3 AP at once and +10 to hit its killer.
- Passives: **Reassemble**; **Ancient vigil** (no flank bonus against it, cannot be surprised).

### Draugr
- **Grave grip**: 3 AP. A cold hand on the man's arm: +15 fatigue and he cannot catch breath next turn. Cooldown 2.
- **Barrow stench**: 3 AP, everyone living next to it: -10 Resolve and +5 fatigue. Cooldown 3.
- **Corpse strength**: +1 AP. A blow that ignores the man's shield and throws him back a tile. Cooldown 2.
- Passives: **Cold flesh** (no bleed, no poison: kept as it is); **Unfeeling** (the first wound of a battle does nothing).

### Draugr huscarl
- **Sworn swap**: 3 AP. Trades places with an undead next to it and raises its shield at once (a shield wall).
- **Rim-hook**: pulls a man's shield down with the rim of its own: opened, his shield gives nothing until his turn.
  Cooldown 2.
- **Iron rim**: a shield blow that pushes the man 2 tiles. Cooldown 2.
- Passives: **Cold flesh**; **Lord's shield** (+10 defense while its leader is within 3).

### Draugr reaver
- **Split shield and arm**: its long axe on a shield: the shield loses half its durability and the arm behind it takes the
  blow's half. Cooldown 3.
- **Raider's rush**: runs straight up to 3 tiles and chops, +5 to hit. Cooldown 3.
- **Dead man's frenzy**: 2 AP. Until its next turn: +5 damage, -15 defense.
- Passives: **Cold flesh**; **Raider's reach** (its long axe reaches 2 tiles in the rush).

### Draugr champion
- **Champion's challenge**: 3 AP, an enemy in sight: next turn he can attack only the champion (or no one). Cooldown 4.
- **Grave cleave**: its greatsword at everyone next to it. Cooldown 3.
- **Deathless**: once a battle, a blow that would kill it leaves it at 1 Health, and every enemy within 3 tests his nerve.
- Passives: **Cold flesh**; **Tireless** (its blows cost no fatigue).

### Draugr Lord
Role: the commander. Raises the fallen, drives his dead.
- **Raise the fallen**: 5 AP, twice a battle. A corpse within 4 tiles, of either side, stands up as a skeleton in that
  man's own gear. (A slain mercenary rising against his friends: the bodies are worth guarding.)
- **Command of the dead**: 4 AP. An undead within 4 gets 4 AP at once. Cooldown 2.
- **Grave chill**: 5 AP, once a battle. Every enemy within 3: -10 to hit and -15 Initiative for two turns.
- Passives: **Lord of the barrow** (undead within 5 get +5 to hit); **Bound to him** (when he falls, his skeletons lose
  2 AP for two turns: the binding falters).

### Barrow King (Queen)
Role: the old king. Wakes the host, freezes men with a word, feeds on life.
- **Wake the host**: 6 AP, once a battle. Three skeletons claw up out of the ground around him.
- **Word of the king**: 5 AP, once a battle. Every enemy within 4 tests his nerve; who fails loses his next turn, frozen
  with dread.
- **Crown's due**: 4 AP, a man next to him: drains 8-12 Health past the armor and heals the king as much. Cooldown 2.
- Passives: **The dead march at his word** (every undead gets +2 AP in the first round); **Throne-sitter** (+15 armor in
  any turn he did not move).

## Orcs and goblins (open question)

They are peoples with gear: their weapons already give them two actions each, and some goblins have a background action
(the netter's net, the snarer's snare, the poisoner's nightshade, the cutthroat's dirt). **The owner to decide**: three
actions of their own each, as the monsters, or one signature action and one passive each, on top of their gear? A first
idea of the signatures:

| Unit | Signature action | Passive |
|---|---|---|
| Orc whelp | **Prove yourself**: +15 to hit the man an older orc just hit | Eager (+10 Initiative) |
| Orc warrior | **Tusk butt**: a headbutt, daze | Thick skull (blows to the head do less) |
| Orc bloodrager | **Blood frenzy**: +damage, -defense, heals 5 on each hit | Feeds on pain (wounded: +AP) |
| Orc ironback | **Iron advance**: walks through blows, takes half from free attacks | Ironback (cannot be pushed) |
| Orc shield-tusk | **Spiked shield ram**: push and bleed | Wall of tusks (+def beside another shield-tusk) |
| Orc spear/axe hurler | **Two at once**: throws two at -15 | Strong arm (+range) |
| Orc skullbreaker | **Skull-splitter**: head hit +40 | Trophy-taker (a kill frightens those near) |
| Orc warlord / warchief | **Bellowed order**: an orc acts again | Fear of the chief (orcs near do not flee) |
| Goblin skirmisher | **Stab and scurry**: blow and a free step back | Slippery (+defense against free attacks) |
| Goblin archer | **Shoot from cover**: +def behind an ally | Small target |
| Goblin cutthroat | (Dirt in the eyes, kept) **Knife in the back**: x2 from behind | Backstabber |
| Goblin sharpshooter | **Eye shot**: blinds | Patient (+hit if it did not move) |
| Goblin pole-hand | **Leg cut**: off balance from 2 tiles | Behind the others |
| Goblin boss / overseer / king | **Whip them on**: a goblin acts again, and loses Health | Cowards' master (goblins near do not flee) |

Bandits and the other men stay as they are: they fight as the player's men do, from their gear and their skills.

## The art this needs

Every new action wants a clip of its own in the Gemini sheets (step 37's way: 12-frame clips). Until one is painted, it
borrows the nearest clip it has (the attack, or the step 37 clip of the same family), as the weapons' actions do today.

**Step 37's sheets are held** (taken out of the paint queue, 2026-12-21, none painted yet): its queen sheet paints Lock
jaws, which she loses; the dire wolves' paint Hamstring and Drag down, which they lose; the broodmother's paints Web, the
great boar's and razorback's Bowl over. Once the kits are approved, `beast_actions_prompts.md` is rewritten for them
(three action clips a kind, one sheet per action pair) and goes back in the queue.

## The order of work (a draft)

- **38a**: the shared mechanics (summon, aura, bond, interpose, leap, charge in a line, ground, cocoon, taunt, rise again,
  armor wear), each with tests.
- **38b**: the ants (they are the newest, and the clearest case).
- **38c**: the wolves, **38d** the spiders, **38e** the boars.
- **38f**: the skeletons, **38g** the draugr and their lords.
- **38h**: orcs and goblins, once the owner decides how far.
- **38i**: the beast action prompts rewritten for the new kits; then balance runs per kind.

Each part: tooltips with the numbers and the answer, translations, the AI, tests, the README.
