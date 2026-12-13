# Our own identity (step 22)

Started with the owner on 2026-12-11. The owner worried the game has too much in common with Battle Brothers.
The genre is not the problem: a mercenary company, a world map, contracts and turn-based battles belong to
nobody. What makes a player say "a Battle Brothers clone" is **systems and names that line up one for one**.
This step changes those, and leans on what is already ours: the races with their own mechanics (flight, Gallop,
the fairies on a shoulder), the folklore of many lands (`docs/world_lore.md`), the mood and the painted events.

Later, a second step (not this one) makes one core system play differently: height and the air (the flyers are
halfway there), a company of many races with bonds and grudges, or magic as an early pillar. This step is the
first, cheaper one: **rename and reshape the giveaways**, while little content hangs on them.

Status: **settled with the owner on 2026-12-11** (the answers are in *Decided with the owner*, at the end). 22a is
in the code (2026-12-11, see the todo's *Done*); 22b, 22c and 22d too (2026-12-12): all of step 22 is done.

## What lines up with Battle Brothers today

| Ours | How close |
|---|---|
| The backgrounds (Beggar, Gravedigger, Caravan hand, Pit fighter, Retired mercenary, Squire, Sellsword, Raider, Deserter, Poacher, Militiaman...) | the list, where they show up and what each is good at |
| Pick 3 of 8 stats on a level up, each rise rolled, stars (1 to 3) making it bigger | the same level-up and talent stars |
| Traits: Iron Lungs, Iron Jaw, Bright, Dimwitted, Athletic, Lucky, Brave, Craven, Quick, Tough, Clumsy, Greedy | many of the same names and effects |
| A starting company of four, two of them old mercenaries | close |
| Renown tiers | the idea only; our names are our own |
| Fatigue as Endurance less the gear's weight | close, but just built (step 19): kept, see *Left as they are* |
| Spearwall, Shield Wall, Aimed shot, the mace's Daze | common words; step 18 gives every weapon a third action of its own anyway |

## 22a. Traits with two sides

Today a trait is good, bad or neutral, and most are a flat number on a stat (Tough +5 Health, Brave +10 Resolve).
The proposal: **every trait has two sides**, a gift and a cost, and most of them touch **our** systems (the mood,
the events, the regions and their weather, the races, the folklore's creatures) instead of a bare stat. A
character reads as a person ("hardy, but homesick"), not a column of plusses and minuses, and the choice of
whom to hire gets harder.

The BB-named ones go: Iron Lungs, Iron Jaw, Bright, Dimwitted, Athletic, Lucky. The plain words that every RPG
has (Brave, Quick, Strong, Greedy) may stay as words, but get a second side.

Draft list (numbers are first guesses, for balance runs):

| Trait | Gift | Cost |
|---|---|---|
| **Winter-born** | in snow: −20% fatigue per action, +5 Resolve | in the desert: −10 Initiative |
| **Sun-baked** | in the desert: −20% fatigue per action, +5 Resolve | in snow: −10 Initiative |
| **Woods-wise** | in forest: +5 Defense, sees ambushes coming (opens event choices, like Farsighted) | mood −1 a day after 3 days in a town or city |
| **Hill-bred** | on hills: the first step each turn costs no AP | −5 Defense on open ground |
| **Deep breather** (was Iron Lungs) | +3 fatigue back each turn | −5 Initiative (slow to start) |
| **Stubborn** (was Iron Jaw) | no morale check when badly wounded | −10% XP: hard to teach |
| **Quick study** (was Bright) | +15% XP | −5 Resolve: thinks too much |
| **Slow but sure** (was Dimwitted) | +5 Resolve | −15% XP |
| **Light-footed** (was Athletic) | the first tile each turn is free | −5 Health |
| **Charm-bearer** (was Lucky) | +3 to both Defenses | mood −8 when a comrade falls next to them |
| **Brave** | +10 Resolve | −5 Defense: stands where they should not |
| **Skittish** (was Craven) | +5 Initiative, +10% Defense against free attacks when stepping away | −10 Resolve |
| **Brawny** (was Strong) | +1 damage | +10% fatigue per attack |
| **Wiry** (was Weak) | −10% fatigue per action | −1 damage |
| **Grasping** (was Greedy) | +3 mood whenever contract pay is shared out | a quarter more pay |
| **Thrifty** (was Frugal) | a quarter less pay | mood −1 a day while the company holds over 2,000 gold (it bothers them) |
| **Pious** | +10 Resolve against the undead and spirits | mood −5 after a choice that robs or shames (events) |
| **Superstitious** | sees omens: opens event choices with folklore | −10 Resolve against the undead and spirits |
| **Grudge-keeper** | +10% to hit the faction that last wounded them | −5 Resolve against any other |
| **Homesick** | +5 Resolve in their home region (where they were hired) | mood −1 a day after 20 days away from it |
| **Lone wolf** | +5 Defense with no ally next to them | −5 Defense with two or more |
| **Shoulder-to-shoulder** | +3 Defense for each ally next to them (up to +9) | −10 Resolve with no ally next to them |
| **Blood-hungry** | mood +3 for each kill | mood −4 after a battle won without a kill |
| **Drinker** | twice the mood from a night at an inn | sometimes wakes up late: an event can cost a day |

Race traits (Versatile, Thick skin, Forest-born, Gallop, Flight...) already belong to our world and stay as they
are. Traits that contradict still never come together (`traits_clash`): Winter-born and Sun-baked, Brave and
Skittish, Lone wolf and Shoulder-to-shoulder, Brawny and Wiry, Grasping and Thrifty, Quick study and Slow but
sure, Pious and Blood-hungry...

The tavern, the sheet and the battle keep showing traits as coloured words; with two sides, the colour says
which side is bigger, and the tooltip shows both (step 21).

**Old saves**: a new save version. Each old trait id becomes its new one (`iron_lungs` → `deep_breather`,
`bright` → `quick_study`...); the gone stat-only ones (Tough, Frail, Quick, Slow, Clumsy, Lucky...) are re-rolled,
seeded by the name, with their Health taken back where it changed the sheet.

## 22b. Backgrounds of our world

The everyday trades any medieval world has stay: Farmer, Miller, Fisherman, Shepherd, Woodcutter, Hunter,
Blacksmith, Thief, Monk. The ones that make the list read as BB's are replaced, and **every region and every race
gets backgrounds of its own**, so a company hired in the North looks unlike one hired in the Desert.

Replacements (same role in the game, our own people):

| Was | Becomes | Where | Strong in | Starts with |
|---|---|---|---|---|
| Beggar | **Rat-catcher**: cheap, quick, used to filth and bites | towns, cities | Initiative; +10% to hit goblins and beasts | a dagger, a club |
| Gravedigger | **Barrow-warden**: keeps the old mounds shut | the North, anywhere rarely | Resolve; +10 Resolve against the undead | a spade-club (a club), a hood |
| Caravan hand | **Drover**: walks herds and wagons between markets | towns, the South, the Desert | Endurance, Initiative | a spear or a club, gambeson |
| Pit fighter | **Fair champion**: wins the wrestling at every fair | towns | Attack, Health | a club or an axe |
| Retired mercenary | **Border veteran**: served on the marches against the orcs | castles, towns | Attack, Defense, Resolve | a spear or axe, leather, helmet, often a shield |
| Squire | **Castle guard**: a garrison soldier who wanted more pay | castles | Defense, Resolve | a spear, gambeson, helmet, shield |
| Sellsword | **Free lance**: fights for whoever pays, and has for years | cities | everything; the dearest | a sword, axe or spear, chainmail, helmet |
| Raider | **Reaver**: rowed with the northern clans | the North, anywhere rarely | Attack | an axe, leather |
| Deserter | **Turncloak**: left a noble house's banner | anywhere, rarely | Attack; loses heart | an axe or a spear, light armor |
| Poacher | **Trapper**: snares in the snow and the deep woods | the North, forests | Aim, Endurance | a bow or crossbow, hood |
| Militiaman | **Watchman**: walked a town's walls at night | villages, towns | Defense, Resolve | a spear, gambeson, hood, maybe a shield |

New, one or two for each region and race (the region's people turn up four times as often there, as races do):

| Background | Region or race | Strong in | Starts with |
|---|---|---|---|
| **Charcoal burner** | the Heartlands' forests | Endurance, Health | a woodcutter's axe |
| **Tunnel-digger** | dwarves; mountain towns | Health, Endurance; no fatigue cost on hills | a war hammer |
| **Stone-keeper**: tends the standing stones | the West; elves | Resolve; opens folklore event choices | a staff-club, a hood |
| **Bargeman**: poles boats down the great rivers | the East | Health, Defense | a spear |
| **Steppe rider** | centaurs; the East's grasslands | Initiative, Aim | a bow |
| **Cliff lookout** | the winged; hills | Ranged Defense, Initiative; sees ambushes coming | a bow, a hood |
| **Vineyard hand** | the South | Endurance | a cleaver |
| **Salt-boiler** | the Desert's coast | Health, Endurance; winter costs them | a club |
| **Mummer**: travelling player, juggler, story-teller | towns, any region | Initiative; +2 mood to the company each night at camp | a dagger |
| **Herbalist** | villages, forests | Resolve; tends the wounded (heal faster) | a dagger, a hood |

**The starting company**: four drawn from the region where the campaign starts (two who have fought, a watchman,
one of the region's own), instead of two retired mercenaries, a militiaman and a hunter.

**As built (2026-12-12)**: the Steppe rider became the **Steppe runner** (a centaur does not ride). Castles have no
tavern, so the Border veteran and the Castle guard turn up in towns and cities. The Mummer lifts only those less than
Content, so a camp cannot push everyone to the top. The Cliff lookout's region is the West (sea cliffs), besides the
winged. Every campaign starts in the Heartlands today (`docs/world_lore.md`), so only the Heartlands' starting company
is seen until a start can be chosen.

**Old saves**: a new save version; each old background id becomes its replacement (`beggar` → `rat_catcher`...),
keeping the character's stats, traits and skill pool as they are. The backgrounds' own skill branches are renamed
with them; step 18 reworks them anyway.

## 22c. Growing by doing

Today a level up is **pick 3 of 8 stats**, each rise rolled, bigger with Prowess (★ to ★★★). That is the part of
the game most like BB. The proposal: **a character grows in what they did.**

- In every battle each stat gathers **practice** from what the character did: blows swung → Attack, shots → Aim,
  blows that missed them → Defense, arrows that missed them → Ranged Defense, damage taken and survived → Health,
  morale rolls passed → Resolve, fatigue spent → Endurance, turns taken before the enemy → Initiative. Each kind
  counts a little, and practice is capped per battle so nobody farms it.
- On a level up, **the two most practised stats rise for sure**, and the player picks **one more**: the lesson
  they want them to learn. So the player still steers, but a bowman who never swung a sword does not grow into a
  swordsman by a click.
- **Prowess stays, and weighs far more** (the owner, 2026-12-11): it still sets the size of each rise, and it also
  **multiplies the practice** a stat gathers (first guess: ★ half again, ★★ twice, ★★★ three times), so a gifted
  stat grows faster *by doing* and comes out among the two most practised more often. Born gifts, weighted by
  background: ours. It shows as **flames** instead of stars (one to three; the owner's pick, open to a brainstorm,
  see the end).
- The sheet shows the practice gathered so far (a thin bar under each stat) and the tooltip says where it came
  from: "Defense practice: 14 blows missed them in the last 3 battles".
- Step 18's veteran levels (above 10, every stat +1 fixed) stay as settled.

Set aside for now:

- **Training in towns** (the owner: "could be implemented at some point", on top of growing by doing): a trainer
  in a town or castle (a swordmaster, an archery butt) turns coin and days into practice. A later step.
- **A smaller change** (keep the pick, 2 of 8): not taken.

**Old saves**: practice starts at zero; nothing else changes.

**As built (2026-12-12)**: the two lessons use up their practice and the others keep theirs, so a level up is not the same
two stats every time; the practice of a battle is capped at 30 a stat before Prowess. Over 32 autoplay battles Attack
led for three melee fighters in four, with Defense, Health and Endurance next. Those who come with levels learned them in
"the life before" (their background's bent). Veterans above level 10 rise in everything, so they show no practice.

## 22d. The renown tiers, and what is left

The Glory tiers (Nobodies, Sellswords, Known Blades, Proven, Renowned, Famous, Legendary) are already ours, but
could say more about our world. A proposal: **how far the company's song has travelled**: *Nameless*, *Talked of
in taverns*, *Known on the roads*, *Named in the markets*, *Sung in the halls*, *Sung at court*, *A legend*. The
same thresholds and the same rules.

Then a pass over every name the player reads (actions, skills, events, the README) for anything left that is BB's
word for BB's thing.

**As built (2026-12-12)**: the seven tiers as proposed. The pass renamed what was both BB's word and BB's thing (names
only; the ids stay, so saves do not change):

| Was | Is now | BB's |
|---|---|---|
| Lone wolf, Brawny (traits) | Walks alone, Strong as an ox | perks of those names |
| Nimble (goblins) | Slippery | perk |
| Dodge, Executioner, Backstab, Footwork (skills and a branch) | Slip aside, Mercy stroke, Knife in the crowd, On the move | perks |
| Fearless, Shield brother | Heart of oak, Shieldmate | a trait; its "brothers" |
| Spearwall, Overhead cut, Daze (actions) | Levelled spear, Headsman's cut, Ring the helm | skills |
| Orc Warrior, Orc Warlord, Goblin Skirmisher | Orc Tusker, Orc Tusk-lord, Goblin Sneak | enemies |

Kept as plain words any such game has: Shield Wall, Parry, Aimed shot, Riposte, Duelist, Brave, Shortsighted,
Superstitious, Raider. **For step 18's code**: its drafts (`docs/characters.md`, `docs/actions.md`) still say *Taunt*,
*Footwork*, *Duelist* and *Riposte*; give them names of our own when they are written. **18b did its own** (2026-12-12): Riposte
is *Answering steel*, Shield splitter (BB's Split Shield) *Make kindling*, Skull-cracker *Break their nerve*, Pinning thrust
*Stake down*, Coup de grâce *Last kindness*; the skills Flurry, Cleave and Impale are *Quick blade*, *Deep bite* and gone.
**18c**: the Duelist is *Free hand*, and the old branch's skill Riposte is gone. **18e**: Taunt is *Call them out*,
Sidestep (BB's Footwork) *Slip past*, Rally *Sound the horn*, Brace *Heels in the mud*, First aid *Bind the wound*; Trade places stays, a
plain description. **18f** named its new ones
the same way (Nobody gets past, Nobody saw a thing, Hard to bury, On my word, Seven-league stride...).

## Left as they are

- **Fatigue** (step 19): the pool from Endurance and the gear is close to BB, but it was just built and tuned, and
  it is common in the genre. Step 18 and step 20 lean on it. To look at again only if the second step (a system
  that plays differently) wants to.
- **Zone of control, morale, armour as a second bar**: common to tactics games; the second step is where the battle
  changes its feel.
- **Wages, mood, contracts, noble houses**: the genre's frame.

## Order

22a, 22b, 22c, 22d, each a part of its own, played, tested and committed, **before step 18's code** (the owner,
2026-12-11, on Claude's advice), so the new skill branches are written for our backgrounds, not the old ones. Step
18a (the levels to 99 and the veteran levels) was already being coded when this was decided; it touches neither
the traits nor the backgrounds, so it can land first, and 22a follows it.

## Decided with the owner (2026-12-11)

1. **Traits with two sides**: yes, "worth a try". The draft list stands, to be tuned in play.
2. **Backgrounds**: the everyday trades stay; the BB-like ones are replaced; every region and race gets its own;
   the starting company drawn from the starting region.
3. **The level up: growing by doing**, with Prowess weighing much more (it multiplies the practice, not only the
   rise). Training in towns perhaps later, on top.
4. **Prowess's mark: flames** for now, open to a brainstorm. Ideas so far: flames (a fire in them), embers (a
   gift that smoulders until used), notches on a blade, runes (a dwarf's or an elf's mark), a leaf or a sprig
   (growth), drops of blood. To settle when 22c is coded.
5. **The renown tiers**: the song's names.
6. **Order**: before step 18's code.
