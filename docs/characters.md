# Characters: backgrounds, races, traits, Prowess and skills

The foundation for who a character is, decided with the owner on 2026-12-09. It replaces the classes
(swordsman, spearman, archer...) and the races' stat changes. The step that builds it is step 12 of
`docs/todo.md`. Numbers marked *draft* are starting points to tune in play.

## The five parts of a character

| Part | What it decides | Rolled or fixed |
|---|---|---|
| **Background** (farmer, retired mercenary, raider, fisherman...) | the range of each starting stat, flat stat bonuses, which stats are likely to get Prowess, background skills, how many skills the character's tree holds, price and wage, starting gear | chosen by what the tavern offers; the stats rolled inside its ranges |
| **Race** (human, dwarf, elf, centaur, winged...) | **no stats at all**; the race's fixed traits, the race's chance traits, race skills, looks and names | the race is rolled by the settlement; its chance traits are rolled |
| **Traits** (Farsighted, Iron Jaw, Dimwitted...) | small lasting quirks, good, bad or neutral | 2 random ones, plus the race's |
| **Prowess** | a natural gift for 3 to 5 stats, 1 to 3 stars each: how much those stats grow on a level up | random, weighted by the background |
| **Skills** (until now called talents) | what the character learns as they level, from a personal pool | the pool is drawn at creation; the player picks from it |

There are **no classes**. What a character is good at comes from the rolled stats, their Prowess, their gear
and the skills the player picks. The title shown under a name is the background ("Fisherman"), not a role.

## Backgrounds

Each background gives:

- **Stat ranges**: a min and max for each of the seven stats (Health, Attack, Aim, Defense, Ranged Def.,
  Initiative, Resolve). A new recruit rolls each stat inside its range.
- **Flat bonuses** (if any): a fixed number added to a stat at creation, on top of the roll. A bonus shifts the
  whole range, so it is kept for what the background clearly trains (a retired soldier's Resolve).
- **Prowess weights**: how much more likely each stat is to get Prowess (see below).
- **Skill pool size**: how many skills the character's tree holds, from about **20 for the untrained** (farmer,
  beggar) to about **40 for the highly trained** (retired knight, sellsword captain) *(draft)*.
- **Background skills**: skills only this background can draw.
- Price, wage, starting gear, and where it shows up (a fisherman in coastal villages, a retired soldier in towns).

First list to build *(draft)*: farmer, fisherman, hunter, woodcutter, miller, blacksmith, shepherd, beggar,
thief, raider, deserter, retired mercenary, militiaman, squire, monk, sellsword. Enemies and allies come from
backgrounds too (a raider is a *raider* background in raider gear; militia are *militiaman*), with their gear
given by the warband or settlement rather than by a class. Built in 12a as *kits* (`GameData.KITS`, the old
classes): each keeps its own tuned stats for now, and the kits of people name their background; moving their
stats onto the background ranges is a balance pass for later. A recruit's price moves with how well they rolled
inside the ranges (up to 40% either way).

## Races

A race no longer changes any stat (the old `mods` go: no +6 Health for dwarves, no +10 Aim for elves). It gives:

- **Fixed race traits**: every member has them. They come from the body or the nature of the race:
  Flight (winged), Gallop (centaurs), Undead (never shaken, never flees), Nimble (goblins).
- **Chance race traits**: rolled at creation, each with its own chance, so two dwarves can differ (Thick skin,
  Stubborn, Keen-eyed elves, Versatile humans...).
- **Race skills**: skills only that race can draw into its pool.
- Looks, names, how often it shows up where; more later (the owner will decide what else race affects).

## Traits

Lasting quirks a character is born with, shown on the sheet and in the tavern before hiring.

- Every character rolls **2 traits** from the common list, plus their race's fixed traits and any chance race
  traits that came up.
- Traits are **positive, negative or neutral**, so a cheap recruit with a bad trait is a real choice.
- Two traits that contradict each other never come together (Farsighted and Shortsighted).
- Examples to start from *(draft)*: Farsighted / Shortsighted (bow range and accuracy at distance), Athletic
  (cheaper moves or more AP), Iron Jaw (resists being stunned or shaken by blows to the head), Iron Lungs (tires
  less), Dimwitted / Bright (less or more XP), Brave / Craven (Resolve in morale checks), Tough / Frail (Health),
  Quick / Slow (Initiative), Lucky, Clumsy, Steady hands, Bloodthirsty, Pacifist (neutral flavour or mixed).
- Today's race traits (Versatile, Thick skin, Forest-born, Gallop, Flight, Undead, Nimble) move into this system.
- Built in 12b (`GameData.TRAITS`): 20 common traits and the 7 race traits; their bonuses count like talents that
  always work. Fixed race traits: Gallop, Flight, Undead, Nimble (goblins), Thick skin (orcs). Chance race traits:
  Versatile (humans, 50%), Thick skin (dwarves, 60%), Forest-born (elves, 60%). More race traits come in 12e.

## Prowess

A natural gift for a stat, rolled at birth. **It decides how much a stat grows on a level up**, not where it
starts.

- Every character has Prowess in **3 to 5 stats** (mostly 3; four and five are rarer since 2026-12-12), each with **1 to 3 stars**.
- On a level up the player still picks stats to raise; a stat's rise depends on its Prowess:

  | Prowess | Rise per level up |
  |---|---|
  | none | the base rise (*draft*: 1 for Attack, Aim and Defense; 1-2 for the rest, as today) |
  | ★ | 1-2 |
  | ★★ | 2-3 |
  | ★★★ | 3-4 |

  (The numbers fit the stats that grow slowly, like Attack; stats on bigger scales, like Initiative or Health,
  may scale them up. To check against today's `LEVEL_UP_STATS`.)
- Prowess is random, but each background **weights** some stats so its people are more likely to have Prowess
  there (a hunter's Aim, a blacksmith's Health, a monk's Resolve). Weights raise the odds, never guarantee.
- Shown as stars beside each stat on the sheet, in the tavern and on the level-up buttons.
- Built in 12c (`GameData.PROWESS_RISE`): the rises per stat are in the table above as a range for no Prowess,
  ★, ★★ and ★★★ (Attack, Aim, Defense 1 / 1-2 / 2-3 / 3-4; Health, Ranged Def., Resolve one higher; Initiative two
  higher). One gift in two has one star, one in three two, one in eight three. Only the company has Prowess.

The owner's name for it, *Prowess* ("Proeza" in Portuguese), fits: it reads as a natural gift, and it keeps
clear of *Skills* and *Traits*.

## Skills (formerly talents)

What a character learns as they level. The tree screen, the code and the saves say "talents" today and are
renamed **Skills** ("Habilidades"); the save keeps reading the old field. (The stats called `melee_skill` and
`ranged_skill` in the code are shown as Attack and Aim and stay as they are.)

- Three pools of skills: **basic** (anyone can draw them: weapon, armor and role skills, like today's tree),
  **background** skills and **race** skills.
- At creation each character **draws their own pool**: as many skills as the background allows (20 to 40),
  from the basic pool plus their background's and race's skills. Two characters of the same background have
  different trees.
- Each skill keeps a **level requirement** (its tier: levels 2, 4, 6 today) but **no longer needs the skill
  before it** in its branch: any skill in the pool can be learned once its level is reached.
- One skill point per level, as today. With about 10 levels to gain, a character learns a fraction of their
  pool: the pool is the menu, the points are the choice.
- Branches stay as a way to group and display skills (Swords, Shields, Vanguard...) and to say when a skill
  works (wielding a sword, carrying a shield).
- Built in 12e, before 12d: 51 basic skills in 17 branches, two skills for each of the 20 backgrounds and three
  for each playable race, each in a branch only they see; more traits (every playable race has three or more).
  A human sellsword has 56 skills open, so even the largest pool (40) is a choice.
- Built in 12d (`Combatant.skill_pool`, save version 24): talents are skills everywhere (*habilidades* in
  Portuguese); each company member draws their pool at birth, always holding their background's and race's skills,
  the background's suggested branches three times as likely, at least five first-tier skills; only the level gates
  a skill. Kits (enemies, allies) have no pool.
- Built in 12f: a Techniques branch of three ability skills (Aimed shot, Shield bash, Wide swing), used in battle
  like Shield Wall; targeted ones are picked on the board. Painted icons and unlearning wait. Step 17a took the
  branch away again: its three abilities became actions of the gear (Aimed shot on bows, Shield bash on shields,
  Wide swing as the war axe's Roundhouse; `docs/actions.md`), and whoever had learned one got its point back.

## Skills, the second look (step 18, designed)

Talked over with the owner on 2026-12-11, in four rounds. What was settled, then Claude's drafts, then what is
still open.

### Settled with the owner

- **Everything is reworked**: the weapon branches, the fighting styles, the role branches, and the background
  and race skills too.
- **A branch per weapon type** (swords, spears, axes, maces, daggers, bows, crossbows), working **for one-handed and
  two-handed weapons of that type alike**. It makes the wielder better with that weapon: surer to hit, **less
  fatigue per attack** (step 19), the weapon's plain and special actions better overall.
- **Bows and crossbows are two branches**, as they fight differently: bows work best against light armour,
  crossbows against heavy (bows go through less armour, crossbows more; the weapons' numbers for it come with the
  armour of step 20a).
- **Eight tiers per branch** (three today): small, steady improvements you can feel as a mercenary gains
  experience. The high tiers (6 to 8) do something striking: one of them **opens the weapon type's third action**,
  its specialty, which only that skill unlocks. So **every weapon in the game gets a third action**.
- **Branches for fighting styles**, not tied to one weapon's actions but to the way of fighting: **One hand and
  shield**, **Two-handed**, **Duelist** (one-handed with the other hand free) and **Two weapons**.
- **The Shield branch stays, for defence.** One hand and shield is a style of its own beside it, a mix of attack
  and defence, so three ways to fight one-handed: the **Duelist** (nothing in the other hand) for all-out attack;
  one hand and shield with the **Shield** branch for a front-line tank; one hand and shield with the **One hand and
  shield** branch for a mix of both.
- **Levels go to 99.** One skill point a level up to level 11; after that, one every three levels (the owner,
  changed from 10 to 11 in the fifth round). **Above level 10 a character is a veteran**: each level up
  every stat rises a fixed +1, and Prowess makes it 1-2 (★), 1-3 (★★) or 1-4 (★★★) instead.
- **Recruits draw whole branches** into their pool, their background weighing which weapon types, armour and so on
  they get.
- **Fatigue (step 19) comes before step 18's code**, as these skills lean on it.
- **War cry turns on the enemy**: enemies within 3 tiles roll Resolve or lose a step of morale (Rally is the one for
  allies).
- **Two weapons** (the only way a weapon goes in the left hand): every one-handed weapon fits the left hand. Step by
  step: the left weapon's actions join the bar; an extra free blow from the other weapon (use the left weapon's
  action and it comes from the right, and the other way round), a weak one, about **30% damage**; Defense from the
  second weapon; and at a high tier, **standing against two enemies without the surrounded penalty** (today every
  other enemy next to a target gives +10% to hit it, `Battle.surround_bonus`; the skill makes the second one free).
- **The armour-ignoring skills are reworked now** (Impale, Armor breaker, Find the gap, Crushing force, Precise
  strikes, Clean kill, Fight dirty, Ancestral steel), although step 20a looks at armour again.
- **Skills that give actions give a new kind of choice in battle**, not a weapon's action on more weapons. The
  owner liked every idea in the first draft: Sidestep, Trade places, Taunt, Brace, First aid. **Every action has a
  fatigue cost** (step 19).
- **Rally** (was "Bannerman"): the character sounds a war horn. Allies get the Resolve bonus, and **every ally rolls
  to improve their morale one step, the fleeing too**.
- **Skills outside battle**, mostly the background ones (a woodcutter gathers wood in woodland, a herbalist herbs,
  mushrooms, fruit and berries), **wait for the trade and economy system as a whole**, a step of its own (the
  owner's wish: trade between the players, the world's powers and the settlements).

### Draft: the shape of a weapon branch

*(Claude's draft.)* Eight tiers, one skill each, in this rhythm (the numbers are first guesses for balance):

| Tier | What it does | Example, swords |
|---|---|---|
| 1 | The plain blow surer | Slash +5 to hit |
| 2 | Less fatigue | Sword attacks cost 2 fatigue less |
| 3 | The special action better | Parry costs 1 AP less |
| 4 | Surer still, every action of the type | +5 to hit with every sword action |
| 5 | The special action better again | Parry +5 more, and against arrows too |
| 6 | **The third action** | Riposte (see below) |
| 7 | The plain blow stronger | Slash costs 1 AP less |
| 8 | The mastery | A Parry that turns a blow aside gives a free Slash back |

**Third actions, a draft per type** (a weapon with its own list, like the greatsword, the war spear and the war
axe, keeps its type's third action unless it says otherwise):

- **Swords: Riposte**, a stance: the first blow that misses them until their next turn gets a free blow back.
- **Spears: Pinning thrust**: a hit roots the target; it cannot step away on its next turn.
- **Axes: Shield splitter**: a hit splits the target's shield, which defends half for the rest of the battle.
- **Maces: Skull-cracker**: a hit to the head shakes them: the target's morale drops a step on a failed Resolve roll.
- **Daggers: Coup de grâce**: heavy damage against a target that is dazed, off balance or below a quarter of its
  Health; weak against anyone else.
- **Bows: Rain of arrows**: at a tile; everyone on it and next to it is shot at, at -20 to hit, friends too.
- **Crossbows: Bolt through**: the bolt goes through the first target and on to the one behind it.

**Built in 18b** (2026-12-12): the seven branches as above, with names of our own and some effects changed for what plays
better; the tables are in the README (*Skills*, and the actions' table). Where it differs from the draft: the third
actions' names (`docs/actions.md`); tiers 3 and 5 better whichever special action the weapon has (the Parry and the
greatsword's Headsman's cut, the Hook shield and the Roundhouse); tier 7 is 1 AP less for swords and daggers only, more
damage for the others; the masteries (tier 8) are not the Parry's free blow, which is what Answering steel does, but
something for each weapon. **The armour-ignoring weapon skills** (Impale, Armor breaker, Find the gap) are gone: the dagger's
and the crossbow's tier 5 better the action that deals with armour, the mace's mastery dents it for everyone, bows do more
against light armour and crossbows against heavy. The others of that list go with their branches: Crushing force (18c),
Precise strikes (18f), Clean kill, Fight dirty, Ancestral steel and 22b's Rock breaker and Soft spots (18g).

### Draft: the style branches

Also eight tiers; they work only while the hands hold that style (as "when" does today).

- **Shield** (today's Shields branch, eight tiers, all defence): Shield Wall and Shove better and cheaper, the
  shield defends more, Shield brother's guard for the allies next to them; high tiers: a Shield Wall that covers the
  ally beside them, a counter-shove. The tank's branch.
- **One hand and shield** (the mix): the weapon's blows surer and cheaper while the shield is up, an attack straight
  after a Shove or a Wall, less fatigue for carrying both; high tiers: strike from behind the Wall without dropping
  it.
- **Two-handed**: the heavy actions (Overhead cut, Roundhouse, Sweep) wait less and miss less, less fatigue per
  blow; high tiers: blows that knock a foe back, a sweep through two enemies.
- **Duelist** (one hand, the other free): Defense and Initiative while dueling one foe, the free hand to grab or
  shove; high tiers: a feint that opens the foe's guard for the next blow.
- **Two weapons** as settled above: 1 the left weapon's actions on the bar; 2 the 30% free blow; 3 Defense from the
  second weapon; then the free blow stronger, less fatigue, no surrounded penalty from the second enemy, and at 8 a
  whirl that strikes with both at once.

**Built in 18c** (2026-12-12): **Shields**, **Shield and steel** (one hand and shield), **Two-handed** and **Free hand**
(the Duelist, with a name of our own), eight tiers each; the table is in the README (*Skills*). Where it differs from the
draft: the free hand's grab is **By the collar**, which trades places with the enemy, and its feint **False blow**, both
actions of their own; its mastery reads the blows that miss. The armour-ignoring Crushing force now costs the target an AP,
and Precise strikes adds damage (so that one is done here, not in 18f, with the old Riposte, which is gone). Shield and steel
strikes from behind the Wall through *The wall stands*: the wall stays up for its fatigue each turn, with no AP, until they
move.

**Two weapons, built in 18d** (2026-12-12), as settled above, the table in the README: the left weapon's actions on the bar
come with any skill of the branch (so no skill of it is wasted without the first), tier 2 is the 30% free blow, tier 5 makes
it 50%, tier 6 is the second enemy, tier 8 the whirl, **Whirl of steel**. The free blow's share is taken after armour, or it
would do nothing against any.

### Draft: skills that give actions

Each an action on the bar, with AP, fatigue (step 19) and maybe a wait. Branches are first guesses.

- **Sidestep** (Footwork): one tile without drawing free attacks, 2 AP. Replaces today's Sidestep (+5 Ranged Def.).
- **Trade places** (Vanguard): swap places with an ally next to them; neither draws free attacks; 3 AP, waits 2
  turns.
- **Rally** (Leadership): the war horn. Every ally gets +10 Resolve until their next turn and rolls to improve
  their morale one step, the fleeing too; 5 AP, once a battle.
- **Taunt** (Vanguard): an enemy next to them must attack them on its next turn.
- **Brace** (Survivor): no push, no daze, no off balance until their next turn.
- **First aid** (Survivor): stop an ally's bleeding and give back a little Health (ties in with step 20's injuries).
- **War cry** (Veteran) does today what Rally does, without the roll: Claude suggests it turns on the enemy instead
  (enemies within 3 tiles roll Resolve or lose a step of morale), so the two do not overlap.

**Built in 18e** (2026-12-12), with names of our own (`docs/identity.md`): *Slip past*, *Trade places*, *Sound the horn*, *Call them
out*, *Heels in the mud* and *Bind the wound*, in the branches above, between the skills those have today; the War Cry turned on
the enemy. First guesses: calling out needs no roll; a wound is bound once a person a battle (there is no bleeding yet: step
20); heels in the mud also hold against a stake and the collar, and go with any stance.

### Draft: the role, background and race skills

- Role branches: the skills that copy each other get new effects (Flanker and Battle sense; Sentinel and Keep at
  bay's old free-attack bonus; Light step and Sprinter; Sturdy and Second wind). Riposte the skill becomes the
  sword's third action; Duelist the role becomes the style branch.
- Background and race skills: each gets one that fits its life before the company, in battle or out of it; the
  out-of-battle ones wait for the economy step. To list one by one with the owner in their part.

**The roles, built in 18f** (2026-12-13): six branches of **eight tiers**, as settled for every branch, so 25 skills are new; the
table is in the README (*Skills*). The copies of the draft: *Sentinel* takes AP (Keep at bay keeps the chance), *Battle sense*
counts as two round an enemy (Flanker keeps its +10), *Second wind* is only the breath (Sturdy keeps the Health), and it is *Light
step* that changed, to tiles without fatigue, so *Sprinter* keeps the free tile. Others found on the way: *Stubborn* (+10
Resolve, as Heart of oak, and the name of a trait) is *Back to the wall*; *Watchful eye* (Shieldmate's guard) helps the allies hit;
*Steady voice* (two small numbers) is heard by the others; *Brute force* (worked only with two hands, in a branch that always
works) grows with the enemies beside them. What the masteries do: stop whoever steps away, vanish after a kill, frighten with a
name, come back from the dead, bring a friend's blow, walk for half the AP. **The armor branches keep their three skills** for
now: they get their eight in step 20a, which changes what armor is, with a Medium branch beside them (the owner, 2026-12-13;
`docs/fatigue_and_injuries.md`, *Light, medium and heavy*). All numbers are first guesses for 18h. The backgrounds' and races'
copies (Run for it, Grass sea, Light-footed...) go in 18g.

**The backgrounds and races, settled for 18g** (2026-12-13): the whole list, gone through with the owner one by one, is in
`docs/background_skills.md`. Built in two parts: 18g-1, everything without a button, and 18g-2, the new actions (both 2026-12-13).

### The last questions

Nothing left to decide before the code; the numbers are balanced in the parts. Settled in the fourth round
(2026-12-11, the owner: "everything else is alright"):

1. **The points**: one a level up to level 11, then one every three levels from there (levels 14, 17 ... 98): 10
   points by level 11, 39 by level 99 (the owner moved the change from 10 to 11, a fifth round the same day).
2. **The tiers' levels**: tiers 1 to 8 open at levels 2, 3, 4, 5, 6, 7, 9 and 11, so the third action (tier 6) comes
   at level 7 and one branch can be mastered as a veteran begins.
3. **The XP to level 99 keeps getting dearer** (the owner): each veteran level costs more than the one before, as
   today's table does (each step about 50 XP more than the last); the exact table in 18a.
4. **A recruit draws 3 to 5 whole branches** (weapon, style, armour, role), weighed by background, besides their
   background's and race's skills.
5. **The third actions** as drafted above.

## Older saves

A character in an old save keeps their stats as they are. Their class becomes the nearest background
(swordsman and spearman: retired mercenary; archer: hunter), they get 2 random traits and the race traits, a
Prowess roll, and a skill pool that includes every talent they already learned.

## Open questions

- The final list of backgrounds, traits and skills, and their numbers.
- How much of a recruit the tavern shows before hiring (all traits? Prowess stars? only some, the rest found
  out once hired?).
- Whether gear stays given by the background for recruits, or recruits come with little and the market
  equips them.
- What else race affects (the owner will decide).
