# Pets: war dogs, war hogs and tamed beasts (step 43)

The owner's ask (2026-12-23): animals a mercenary leads in **a slot of their own**, let loose in battle and **controlled by the player**, with levels, actions, passives and skill trees of
their own; a few different ones by region (war dogs, war hounds, perhaps war hogs); kennels in some settlements that sell them; and a **taming** system for beasts and perhaps monsters, not easy, and only for a few
backgrounds.

**The main lines are settled with the owner** (2026-12-23, the answers at the end); the numbers are first guesses. **All of it is in the game** (43a to 43f, 2026-12-23 and 24, save version 79): the slot, the leash, the kennel, the seven kinds, collars and coats, levels and skills, taming wolves and boars, the monsters, and the peoples' own. The README says how they are now.

## In short

1. An animal goes in the **usable-item slot**, where a quiver goes: one or the other. In it goes not an item but **an animal of its own**: a name, a level, Health, skills.
2. **On the leash** it gives its handler a small, steady help. **Loosed**, it is a fighter on the field, on its own turn, under the player's orders.
3. **Bought** in kennels: a war dog anywhere, and in each region a breed found nowhere else.
4. **Tamed**: caught alive in battle by one who knows how, then broken in over weeks. Wolves and boars are hard; monsters are harder.

What sets it apart from Battle Brothers' war dogs (`docs/identity.md`): theirs is an item that runs off and fights by itself. Ours is a member of the company that grows, that you command, and that you can call back.

## What the game has already

- Beasts are `Combatant`s with a kit, natural weapons, natural armor and skills, so a pet can be one too: Health, wounds, XP and saving come with it.
- `BattleMechanics.summon` puts a fighter on the field in the middle of a battle, with a number that is the same on every PC.
- Every wolf, boar, spider and ant has its painted sheets and its kit of three actions (step 38). **A tamed beast needs no new figure.**
- The animals the company owns now (the mule, the cart) are carriers. They stay apart.

What is missing: a sheet for an animal in the Company screen, animals that belong to a person, skill branches for animals, and the player's hand on a loosed beast.

## The slot and the leash

- **The usable-item slot, not a new one** (the owner): whoever leads an animal has no quiver there, nor any of the alchemist's flasks to come. So archers and crossbowmen will hardly ever have one, and everyone else has a choice to make.
  Thrown weapons need no quiver, so a javelin thrower may.
- **The slot stays taken while the animal is loose**, until it dies: otherwise an archer would loose the dog and take a quiver out of the bag.
- **No limit to how many the company has** (the owner): one to a handler, and any number resting with the wagon, all of them eating. Warbands scale with the company (`docs/company_size.md`), a pet counting as half a fighter.
- **A leashed animal is not on the field**: it stands at its handler's heel, cannot be hit, and gives its **leash gift** (the table below). So keeping it back is a choice too.
- One of the winged cannot fly with a hound on the leash. Loosed, they can.

## In battle

- **Loose** (the handler, 3 AP): the animal runs to a free tile within 3. It acts from the next round on, by its own Initiative, with 9 AP like everyone.
- **The player commands it** as any fighter: moves, bites, actions. A button on its card, **On its own**, hands it to the AI for those who want quick battles.
- **Call to heel** (the handler, 2 AP, the animal next to them): back on the leash, out of harm. The way to save a wounded dog.
- It surrounds, guards and holds tiles like a fighter. It carries nothing, opens nothing, holds no line by itself.
- **Its handler falls**: it tests its nerve, hard. If it holds, it fights on under the player's orders with +10 to hit whoever did it.
- **It falls: it is dead.** No throw for its life, no injuries (the owner). Its handler tests their nerve, and nobody else, and mourns it after the battle (mood). So calling it back in time is what keeps it alive.
- **A retreat**: an animal on the leash, or next to its handler, leaves with them. One left behind is lost.
- **The company's last people fall**: the battle is lost, whatever animals still stand.
- In co-op it belongs to its handler's player.

## The kennel's animals

Each has a plain bite, **two actions no other fighter in the game has**, a passive of its own, and a third action at the end of its own branch. The owner's rule for monsters holds: none is another with bigger numbers.

| Animal | Where | Price | Role |
|---|---|---|---|
| **War dog** | every kennel | 120 | cheap, willing, useful |
| **Bull mastiff** | the Heartlands | 300 | takes hold and does not let go |
| **Elkhound** | the North | 260 | finds and warns |
| **Wolfhound** | the West | 320 | runs down whoever breaks |
| **Steppe sheepdog** | the East | 300 | guards one person |
| **War hog** | the South | 380 | breaks a line |
| **Caracal** | the Desert | 340 | gets at the archers |

**War dog.** *Leash*: the camp is surprised less often. **Worry the heels**: a bite, and the target's next step costs 2 AP more. **Fetch**: runs to a fallen enemy within 5 and brings the
fallen's weapon into its handler's bag. *Underfoot*: enemies next to it are 10% less sure against anybody else.

**Bull mastiff.** *Leash*: enemies' free attacks on its handler are 10% less sure. **Take the arm**: hangs on the weapon arm; while it holds, the target cannot step and is 15% less sure. **To the knees**: only on one it holds: off balance, and the next blow on him goes to the
head. *Dead weight*: nothing makes it let go but a blow that wounds it.

**Elkhound.** *Leash*: its handler sees 1 tile farther. **Bay**: an enemy within 6 is seen by the whole company until its next turn, fog or no, and shots at him are 5% surer. **Nose down**: everyone hidden within 6 is found.
*Smells the grave*: the undead never shake it, and it does 2 more damage to them.

**Wolfhound.** *Leash*: its handler has +10 Initiative. **Run down**: up to 6 tiles in a straight line, and a bite with 1 more damage for each tile; the more so on the fleeing. **Turn the quarry**: snaps at a flank and drives the target one tile toward its
handler. *Long legs*: the first 2 tiles of a turn are free.

**Steppe sheepdog.** *Leash*: its handler has +5 Defense. **Watch over**: chooses a friend within 2; until its next turn, the first who strikes them is bitten at once. **Stand him off**: a growl at an enemy next to it: he cannot come nearer to the one it guards next
turn. *Thick ruff*: the first hit on it each round does half.

**War hog.** *Leash*: none; it eats for two, and its handler is never pushed. **Shoulder a gap**: pushes two enemies who stand side by side apart and takes the ground between. **Squeal**: beasts within 3 test their nerve, tame ones too. (The Megarians
sent pigs against war elephants.) *Lard*: a hit never takes AP from it nor dazes it.

**Caracal.** *Leash*: its handler moves off without a sound: hidden from 1 tile nearer. **Over their heads**: leaps up to 3 tiles over anyone in between and claws. **Go for the hand**: an archer it hits cannot shoot on his next turn. *Lies flat*: loosed
beside cover, it starts hidden.

**The peoples' own** (43f): sold only where that people lives, led by anybody, and best by one of them (5% surer, 10 Resolve).

| Animal | Whose | Price | Role | On the leash |
|---|---|---|---|---|
| **Mine badger** | the dwarves' | 330 | goes under the line, and will not be moved | no blow from hiding surprises its handler |
| **White hound** | the elves' | 380 | works on their nerve, and pulls them out of the line | 10 Resolve |
| **Hunting eagle** | the winged's | 360 | strikes from above and is gone | an ambush 12% less likely; it keeps nobody on the ground |
| **Coursers** | the centaurs' | 400 | two mouths, for two enemies or one | the first tile a turn free |

**Mine badger.** **Up from below**: underground to an enemy within 4, and no shield counts. **Go to ground**: no shot hits it, blows 20% less sure. *Loose skin*: whoever wounds it by hand is clawed at once, once a round. Third: **Rip the straps**, three times its claws in armor, no wound.

**White hound** (the hounds of the otherworld: loud when far, soft when near). **The far cry**: an enemy 4 to 8 tiles away tests his nerve, the harder the farther. **Lead astray**: if his nerve fails he follows it 2 tiles. *Treads on nothing*: no free attack on it. Third: **The third cry**, whoever is shaken loses a turn.

**Hunting eagle.** **Stoop**: 3 to 7 tiles, over anybody, 130%, and up again. **Wings in the face**: he gives nobody a free attack. *On the wing*. Third: **Drop a stone**, 5 to 9 whatever the armor, and 2 AP.

**Coursers** (two dogs, one sheet, two names). **One each**: a bite and a quarter at each of two enemies. **Between them**: everybody else's blows by hand 10% surer. *Two of them*: a plain bite, and another, above half their Health. Third: **Set the pace**, a friend's first 3 tiles free.

## Growing

- The people's XP table, for damage, kills and won battles, **up to level 11**. Its handler gets none of it.
- **Its numbers rise by themselves**, by its breed. No choosing three of eight for a dog: the choice is in the skills.
- **A skill point every second level**, five in all, for fifteen skills in three branches. So two mastiffs can differ.

| Branch | Whose | What is in it |
|---|---|---|
| **Bond** | every animal's | *Two on one* (its handler +5 to hit an enemy next to it), *Comes when called* (to heel from 3 tiles away, 1 AP), *One temper* (tests its nerve with its handler's Resolve if that is higher), *Eats from the hand* (its handler's mood falls half as much), *Will not leave them* (a fallen handler it stands beside lives more often) |
| **Drill** | every animal's | *Loosed running* (acts in the round it is loosed), *Low to the ground* (shots 10% less sure), *Used to steel* (coats do not slow it), *Knows the word* (its actions wait a turn less), *Old campaigner* (+15 Resolve, and its wounds heal faster) |
| **Its own** | each kind's | five that change how its own actions work; the fifth is its third action |

**Gear**: a collar and a coat (spiked collar, quilted coat, boiled leather, mail for a hog), from the kennel or the leatherworker. They count in full from the start; they show on the figure only when painted.

**Keep**: a mouth more to feed, two for a hog. No wages. Lost Health comes back by days like a person's; a kennel mends it at once, for gold.

## Taming

**Who can.** Anyone may lead a bought animal. Only these can catch and break in a wild one:

| Background | What they tame |
|---|---|
| **Hunter**, **Trapper** | wolves, boars |
| **Houndsman** (new; towns, cities) | the same. Joins with a war dog |
| **Bear-leader** (new; the East and the South, rare) | the same, and **monsters** |

**What else they know** (the owner: these backgrounds may carry skills that make companions stronger). A small branch of their own, **Handling**, beside each background's two skills, for these four only:

| Skill | What it does |
|---|---|
| *A voice they know* | loosing costs 1 AP, calling to heel nothing |
| *Raised by hand* | animals they lead learn a quarter faster |
| *Sic!* | once a turn, 2 AP: points at an enemy; their animal has +15 to hit him until its turn ends |
| *Second leash* | leads one more animal, in the accessory slot |
| *Whip and chain* | their half-wild animals never act for themselves |

The new two have their own pair besides, as every background: the Houndsman's *Reads the pack* (enemy beasts: the company sees whom each means to attack) and *Mends the paw* (gives a hurt animal 10 Health, once a battle); the Bear-leader's *Dancing bear*
(coin at every settlement, while they lead a tamed beast) and *Let them look* (the first time they loose a monster, enemies within 3 test their nerve).

**1. Catch it alive.** The company needs a *catch-pole and cage* (its kit, from a kennel). In battle, a beast under a third of its Health that is also held, netted or off balance can be **noosed** by a tamer next to it (5 AP). The chance is shown
before: about 25% for a wolf by a tamer of its level, 5 more or less for each level between them. A miss gets the tamer bitten. Killing it is always easier, and that is the point.

**2. Break it in.** It travels caged, eats double and fights for nobody. About 12 days for a wolf, 30 for a warg, less in camp. Every few days something happens: it bites its tamer (an injury), it will not eat, it howls and draws its kin at night. At the end, a last throw: it
takes the leash, needs more days, or is gone one morning. **Or sell it caged**: a kennel pays well for it, a trade in itself.

**3. Never quite tame.** It keeps its own kit of step 38, its three actions and passives, with *Bond* and a branch of its kind. But it is **half wild**: badly wounded, it tests its nerve, and if it fails, it acts for itself for a turn and goes for whoever is
nearest. Gone at level 6.

**The young.** A cleared den sometimes has a litter, a clutch or a grub. Raised over 40 days by a tamer, it is never half wild. It is the only way to the strongest.

| | Caught | Raised from young |
|---|---|---|
| Wolf, boar | hard | yes |
| Giant spider, gold ant | a bear-leader, very hard | a bear-leader |
| Warg, great boar, spitting spider, ant soldier | no | a bear-leader, late in the game |
| Dire wolf, razorback, broodmother, queen | never | never |

**People do not like it.** Dogs, hogs and cats go anywhere. A wolf is stared at. A spider waits outside the gate, with a guard who is paid extra. Room for events: a child who is not afraid of it; a lord who wants to buy it; a village whose sheep are gone.

## Balance

- What holds animals back: the slot, the price, the food, the AP to loose them, that they die for good, and that warbands grow with them.
- To aim at: **a dog is worth about half a fighter of its level**, a breed two thirds. Balance runs with none, two and eight, at three strengths.
- Enemies do not get dogs in this step. Later the houndsmen of bandits, and goblins with wolves on chains.

## To paint

- **Four pictures an animal** (a design still, sheets A and B in 12-frame clips, a sheet of its two actions): 28 for the seven. The war dog and the bull mastiff first. Until then a wolf's or a boar's sheet stands in.
- Skill icons: 10 shared and 5 a kind, 45 for the seven: three sheets of 15. The tamed kinds' own come with 43d and 43e. A portrait each on one sheet.
- Tamed beasts: nothing.

Each gets its line in the creatures' design sheet first (`event_pictures_prompts.md`), so no two dogs look alike: by build, coat, ears, tail and scars.

## Saves and co-op

Bumps the save version. The animal is saved inside its handler, those at rest in a list. Loosing, calling and noosing are actions, so they go through the *use* order as it is. `coop_test` plays battles with animals.

## The parts

- ~~**43a. The leash**: the usable-item slot, the animal's sheet, loosing, commanding and calling back; the kennel; the war dog and the bull mastiff~~ (done 2026-12-23; handing a loosed animal to the AI came with 44d).
- ~~**43b. The breeds**: the other five; collars and coats~~ (done 2026-12-24). As built: *Bay* makes shots 10% surer (5 was hardly felt); *Watch over* reaches 3 tiles (a dog standing behind its friend needs them); *Stand him off* also makes the strikes less sure; *Shoulder a gap* works on one enemy, his
  neighbour shoved along if both sides are taken; *Go for the hand* only against who can shoot or throw. Collars and coats are sold by kennels only, fitted to one animal. Balance, two of a kind beside five at Strong against a band one larger, six battles each: 5 or 6 won with any of the seven, 3 with none.
- ~~**43c. Growing**: levels, the shared branches and the kinds' own; balance runs~~ (done 2026-12-24). As built: the skills open one a level from 3 to 7 (so the third action at 7, not 11: few animals would live to see it); *Two on one* is 8% (5 was hardly felt with *Bay*); *Used to steel* also makes the coat a
  quarter better; its hide and its bite grow with its level, since it finds no better gear. The kinds' third actions: *Cold nose*, *Drag him out*, *Hold at bay*, *End of the course*, *Drive them off*, *Rake the line*, *Out of the air*. Balance, two of a kind beside five at level 7, *Strong*, bandits and orcs, six battles each: 3 won with
  none; 3 or 4 with a level 7 war dog, mastiff or caracal; 4 or 5 with level 11 ones of the other breeds and the mastiff. The AI uses all seven third actions.
- ~~**43d. Taming**: the two backgrounds, Handling, the noose, the cage, wolves and boars; then their young~~ (done 2026-12-24). As built: the noose is for a beast under a third of its Health **and** held, netted or off balance; a boar takes 14 days and 20%; a caught beast keeps its level up to 4; the days in camp count half as
  much again; the call brings a pack of its kin 8 tiles away; the last throw is 65%. The bear-leader's own, until there are monsters (43e): 10% more on the noose. *Dancing bear* and *Let them look* work with any tamed beast. A young one waits in the wagon without a tamer, and a kennel buys it. The third actions: *Two hunters* and *Under the
  rim*. Balance, two beside five at level 4, *Strong*, bandits, six battles each: 2 won with none, 5 with war dogs, 5 with tamed wolves, 6 with tamed boars, all at level 4; the wolves went wild in two of the six.
- ~~**43e. Monsters** on the leash, how settlements take it, events~~ (done 2026-12-24). As built: the spider's base chance is 5% and the ant's 10%, and the bear-leader's 10% comes on top; the great kinds are raised in 60 days, found only where one has died, from Hard times on, and count as a whole fighter to a band. Each has a gift on the
  leash and five skills, of which some turn its old bonds (the swarm, the pack, the sounder, the queen) to the company. A tamed boar is stared at like a wolf. Each people but the humans takes some kind as it comes. Balance, two beside five at level 4 against *Strong* bandits grown to match them (`--band-size=even`), six battles each: 2 won with none, 3 with war dogs, 2 with ant soldiers, 4 with wargs, 5 with spiders, gold ants and great boars, 6 with spitters; few battles, a first look.
- ~~**43f. The peoples' own animals**~~ (done 2026-12-24). As built: the coursers are one fighter drawn as two, so that co-op, saves and the one slot need nothing new; the eagle rises again after every Stoop (left among them it was dead by the fifth round, and won no more than nothing did). Balance, two beside five at level 4 against *Medium* bandits
  grown to match them, twelve battles each: 3 won with none and 3 with war dogs, 5 with eagles, 6 with white hounds, 7 with badgers and 7 with coursers; still few battles. **To weigh in play**: whether the far cry and the third cry together shut an enemy out of the fight, whether a badger under a shield wall is too good against shields, whether anybody
  travels to the elves for a dog.

## The order with the settlements (42) and the company's size (44)

~~44a, 44b → 42a → 43a → 44c, 44d → 42b → 43b → 43c → 42c → 42d → 43d → 43e → 42e → 42f → 43f~~. First the number of fighters, since every number after it is tuned against it; then the houses drawn, since the kennel is one; then the first dogs.

## The owner's answers (2026-12-23)

1. **How many animals?** No limit. The usable-item slot does the limiting: a quiver or an animal.
2. **Who can lead one?** Anyone. Only the four tame, and their skills may make companions stronger.
3. **Can an animal die for good?** Yes, always when it falls: no survival throw and no injuries.
4. **Is a tamed beast ever out of hand?** Yes, half wild until level 6.

Not answered in so many words, and going ahead as suggested unless the owner says otherwise: monsters can be tamed too, late and rare, by the bear-leader alone; one breed a region, with the war dog everywhere and a caracal for the Desert.
