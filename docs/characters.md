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

- Every character has Prowess in **3 to 5 stats**, each with **1 to 3 stars**.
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

## Skills, the second look (step 18, design in progress)

Talked over with the owner on 2026-12-11. What was settled, then the draft, then what is still open.

### Settled with the owner

- **Everything is reworked**: the weapon and shield branches, the role branches, and the background and race
  skills too, not only the weapons.
- **Weapon skills improve the actions** the gear brings (step 17): cheaper, surer, stronger, shorter waits,
  instead of plain +hit and +damage for every blow.
- **The skills that ignore armour are reworked now** (Impale, Armor breaker, Find the gap, Crushing force,
  Precise strikes, Clean kill, Fight dirty, Ancestral steel), even though step 20a will look at armour again.
- **Skills that give an action give a new kind of choice in battle**, not a weapon's action on more weapons (no
  "Shield bash with any shield"). The owner's examples: a **sidestep**; **trading places with an ally** to keep
  the formation in shape; a **bannerman** who helps allies keep or win back their morale. War cry is the one
  there is today.
- **A whole branch for fighting with two weapons** (the only way a weapon goes in the left hand), learned step by
  step: first the left weapon's actions join the bar; then an extra free blow from the other weapon (use the left
  weapon's action and the free blow comes from the right, and the other way round); then Defense from the second
  weapon; and so on.
- **Skills outside battle** belong in the trees too, mostly the background ones: a woodcutter gathers wood in
  woodland as the company travels, a herbalist finds herbs, mushrooms, fruit and berries. They need **trade
  goods**, which the game does not have yet: the owner wants a trade system between the players, the world's
  powers and the settlements (a step of its own, to plan). These skills wait for it.

### Draft: the weapon and shield branches

Tier 1 makes the weapon's plain blow surer, tier 2 improves its special action, tier 3 is the big one. Two skills
are renamed because actions have the same names (*Parry*, *Find the gap*). *(Claude's draft, for the owner.)*

| Branch | Tier 1 | Tier 2 | Tier 3 |
|---|---|---|---|
| Swords | Sword drills: Slash +5 to hit | **Guard** (was Parry): Parry costs 1 AP less and gives +5 more | Flurry: Slash costs 1 AP less |
| Spears | Spear drills: Thrust +5 | Keep at bay: Spearwall costs 1 AP less, its free attacks +15% to hit | Impale: a Thrust that hits pushes the target a tile back |
| Axes | Axe drills: Chop +5 | Hew: Hook shield loses its -10 and waits 1 turn less | Cleave: Chop +3 damage |
| Maces | Mace drills: Bash +5 | Bruiser: Daze costs no extra AP | Armor breaker: a Daze that hits takes 1 AP more, and waits 1 turn less |
| Daggers | Knife drills: Stab +5 | Quick stab: Stab costs 1 AP less | **Between the plates** (was Find the gap): the Find the gap action does full damage |
| Bows, crossbows | Arcing shot (as now) | Eagle eye (as now) | Deadeye: Aimed shot and Point blank wait 1 turn less and get +10 |
| Shields | Shieldbearer (as now) | Steady wall: Shield Wall +10%, Shove costs 1 AP less | Shield brother (as now) |
| Two-handed | Firm grip: the plain blow +5 | Sweeping blows: Overhead cut, Roundhouse and Sweep wait 1 turn less | Crushing force: Overhead cut's -15 to hit becomes -5 |

The armour branches stay as they are (Broad back changes in step 19b anyway).

### Draft: the two-weapon branch

*(Claude's draft from the owner's outline.)* Works while holding a one-handed weapon in each hand, no shield.

- Tier 1, **Two weapons**: a one-handed sword, axe, mace or dagger can go in the left hand; its actions join the bar
  after the right hand's.
- Tier 2, **Follow-up**: after an attack with one weapon, a free blow with the other on the same target (once a
  turn; the other weapon's plain blow).
- Tier 3, **Parrying blade**: the left weapon gives +5 Defense against blows (+10 if it is a dagger or a sword).
- More to settle with the owner: a fourth skill, or more than one at a tier.

### Draft: skills that give actions

The owner's three, and a few more of Claude's to choose from. Each is an action on the bar, with an AP cost and
maybe a wait.

- **Sidestep** (Footwork): move one tile without drawing free attacks, 2 AP. Replaces today's Sidestep (+5
  Ranged Def.).
- **Trade places** (Vanguard): swap places with an ally next to them, neither draws free attacks, 3 AP, waits 2
  turns.
- **Bannerman** (Leadership): allies within 3 tiles get +10 Resolve until their next turn, and a shaken ally among
  them steadies one step; 4 AP.
- **War cry** (Veteran): as now.
- Ideas for the owner: **Taunt** (an enemy next to them must attack them on its next turn), **Brace** (no push,
  no daze, until their next turn), **First aid** (stop an ally's bleeding, a little Health back; ties in with step
  20's injuries).

### Draft: the role, background and race skills

- Role branches: the skills that copy each other get new effects (Flanker and Battle sense; Sentinel, Riposte
  and Keep at bay's old free-attack bonus; Light step and Sprinter; Sturdy and Second wind).
- Background and race skills: each gets a skill that fits its life before the company, in battle or out of it;
  the out-of-battle ones wait for trade goods. To list one by one with the owner in their part.
- Fatigue skills (`docs/fatigue_and_injuries.md`) come with fatigue in step 19d, not here.

### Still open

1. The weapon table above: yes, or which rows to change.
2. The two-weapon branch: which weapons fit the left hand, how strong the free blow is, and what comes after
   tier 3.
3. Which action skills to keep, from the list above.
4. Trade goods: a new step in the todo, and where in the order.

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
