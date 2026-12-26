# Lâminas de Aluguel (working title)

A tactical mercenary RPG in pixel art, made in **Godot 4.7**.
You lead a mercenary company: travel the world map, take contracts,
hire people in taverns and fight bandits, orcs, goblins, the undead and wild beasts in turn-based battles.

## How to play

- **`play.cmd`**: opens the game (main menu: *Continue*, *New campaign*, *Load*, *Quit*).
- **`tools/build_release.ps1`**: builds a copy that plays without Godot, packed as `export/LaminasDeAluguel.rar`
  (run `powershell -ExecutionPolicy Bypass -File tools/build_release.ps1`; needs WinRAR). Extract it anywhere and
  double-click `LaminasDeAluguel.exe`.
- **`editor.cmd`**: opens the project in the Godot editor. **F5** runs the game; with `scenes/battle.tscn` open, **F6** runs a single standalone battle.

The portable Godot lives in `tools/godot/` (outside git). If you clone the project on another PC,
download [Godot 4.7.2](https://godotengine.org/download/windows) and put both `.exe` files
(the normal one and the `_console` one) in `tools/godot/` so the `.cmd` files and the tests work,
or just open `project.godot` in an installed Godot 4.7.

### World map

| Action | How |
|---|---|
| Travel | Click on the map |
| Attack a warband | Click the warband (you will chase it) |
| Save a merchant's cart | Click the warband robbing it, before it is done |
| Attack a lair | Click the lair (camp, warcamp, den, barrow or nest) |
| Visit a settlement | Click the village, town, city or castle |
| Pause / resume travel (or close the tip shown) | `Space` |
| Camp (time passes and the wounded heal faster) | `R` |
| The night watch (who watches the camp at night) | `T` or the *Watch* button |
| Lie in wait for a band, in a forest, hills or a swamp (again: get up) | `L` or the *Ambush* button |
| Move the camera | `WASD`, arrow keys or drag with the right button |
| Zoom / center | Mouse wheel (3 steps; with a window open the wheel scrolls the window only) / `C` |
| Show or hide the lands of the noble houses | `B` |
| Company (gear, stash, leveling up) | `I` or the *View company* button |
| Contract (what to do, the target, who pays, days left, progress) | `J` or the contract button in the top bar |
| Glory and relations (the company's fame, standing with every house and settlement, latest deeds) | `H` or the ★ button in the top bar |
| Help (every tip, to read again) | `F1`, or in the menu |
| Point at a place, for a friend on another PC (step 40f) | `M` |
| Menu (save, load, players, help, main menu, quit) | `Esc` |

- **A new world every campaign.** *New campaign* opens the **world setup**:
  - presets (*Small*, *Medium*, *Large*, *Frozen North*, *Civilized*, *Wild Lands*) fill the sliders;
  - sliders set the map size (56x36, 80x50 or 110x70), water, snow, desert, forest and mountain shares,
    the number of rivers, cities, towns, villages, castles and noble houses, and how many enemies roam;
  - the **seed** repeats a world (*New seed* picks another);
  - a **preview** of the map updates as you change things;
  - **How many players?** one, or two sharing the company (see *Playing together*).
- **Climate and regions** follow the lore compass: snow in the north, desert in the south, and six regions
  (the Heartlands in the middle, the North, the West, the East, the South and the Desert). Names of settlements
  and houses come from their region (Norse names in the north, Celtic in the west, and so on).
- Time only passes while the company **travels or camps** (1 day ≈ 20 seconds).
- **Wages** are paid every day, member by member in the company's order while the gold lasts. Nobody leaves at
  once when it runs out: the unpaid lose mood (see *Mood*), and only someone already Ready to quit leaves.
- **Mood** (step 15a): every member has a mood from 0 to 100 (a new recruit 60), apart from battle morale: **Content**
  (60 and up), **Restless** (40-59), **Unhappy** (20-39) or **Ready to quit** (below 20). The Company screen shows it
  on the sheet ("Mood: Content (64)") and as a coloured dot on each row of the list; hover either for what moves it.
  The log says when someone sinks to Unhappy or Ready to quit. What moves it (*draft*, `Mood`):

  | Up | Down |
  |---|---|
  | wages paid +1; a battle won +5 (+8 against a tier 2 warband or more, or at a lair); contract pay shared out +3; a night at an inn +6; a new level +5 | a missed payday −20; a retreat −6; a defeat −10; each comrade killed −4; carried off wounded −5; each day past 7 without a settlement −1 |

  Each day it drifts 1 back toward 50. Traits change how far it moves: Hot-headed half again as far, Steady half
  as far; Grasping feel a missed payday half again as much, Thrifty half as much; the Brave take defeats and
  retreats at half. Nobody leaves because a payday was missed: a member who sinks to Ready to quit gets the
  desertion event instead (see *Events*), which always offers ways to keep them.
- **Events** (step 15b): small happenings with choices, on the road, at camp, on entering a settlement and on the
  field after a battle won. A window shows the event's painted picture (15f: all twelve of batch 1; an event of a
  later batch shows a stand-in until its own is painted), a title, the text and the choices, numbered (click one or press its number). The outcomes are
  hidden: a choice says only what the company does; some depend on chance, some on the member's stat (the fair's
  archer by their Aim). Then a result page: what happened and a plain list of what changed (gold, reputation,
  Glory, mood, XP, an injury, time lost, a newcomer, a place marked on the map), and *Continue*, or *To arms!* when
  it turns into a fight on the spot. Some events have a second page of choices. The log keeps a line for each.
  **Fourteen events have more than one picture** (2026-12-22): where the event opens on another scene (the widow's son found
  dead) or a choice turns the scene over (the ambush at the ditch, the officer in the tomb sitting up), that scene shows its own
  (`Events.picture()`; the event's first picture until it is painted).
  - **Choices from the company's people** (step 15c): some choices show only when a member has a background, trait
    or race that fits, and their button says who and why: *[Hunter] Ada knows wolves.*, *[Farsighted] Brokk watches
    the trees.*, in the member's form in Portuguese (*[Caçadora]*). That member is the one the choice is about: the
    XP, mood or wound go to them. A choice marked *distinct* never falls to the member the event already names (the
    one the bully picked on cannot be the one who stands up to him). Batch 1 has nine: the Blacksmith or Drover mends
    the axle, the Hunter or Trapper follows the stag, the Cliff lookout (or the Farsighted, Keen-eyed, Sharp-eyed,
    Woods-wise) sees the ambush in the ditch, the Hunter or Charcoal burner keeps the wolves off, the Border veteran
    drills the young ones, a Mummer tells the story better, the Thief watches the stranger's hands, the Rat-catcher
    knows the beggar child's game, the Fair champion takes on the bully, the Shepherd talks to the scavengers. A
    Stone-keeper opens choices in the folklore events (the Alp, the Leshy, the Banshee, the humming blade), a
    Herbalist where someone needs tending.
  - **How often** (*draft*, `Events`): never within a day of the last event; after that, on the road or at camp the
    chance grows with every day (about one every two to three days); entering a settlement or winning a battle
    rolls a 1 in 4. Each event has its own cooldown (20 to 40 days) and its own conditions (a road, forest, hills
    or snow nearby, far from any settlement, a town or a city, a tavern, a veteran and a young one in the company,
    the beaten faction, a warband with a chief, a village nearby). An event after a battle opens when the map comes
    back. Time stands still while the window is open; a journey carries on after it.
  - **The first twelve** (batch 1 of `docs/event_texts.md`, in English and Portuguese): the broken axle, fresh
    tracks and the man in the ditch (the road); eyes in the dark, stories by the fire and a stranger at the fire
    (camp); the beggar child, the local bully and fair day (settlements); mercy, the scavengers and the enemy's
    banner (after a battle).
  - **Batch 2, the company's people** (step 15c): a quarrel by the fire between two members; harvest home (a
    Farmer, Shepherd or Miller with the company 20 days or more asks to go home for the harvest); the desertion
    event (*In the grey before dawn*); someone in a settlement visited before (a sweetheart); an old crime (a
    Thief, Reaver, Turncloak or Trapper recognised in a settlement, never the starting one); the challenge (a
    stranger who signs with whoever beats them, or for the tavern's price); the Alp (camp, Heartlands only); an old
    wound (camp, snow or hills, a veteran); bad meat (camp, four members or more). Some are about one member
    (their background, mood, level, days with the company), some *once for each member*. Their texts fill in the
    worked-out amounts ({raise}, {bonus}, {fine}, {price}) and a choice the company cannot pay for is not shown.
  - **The desertion event**: only for a member below 20 (Ready to quit), at camp or on the road, weighing three
    times any other event, about the unhappiest. Offer a raise (a quarter more a day, at least 2), a bonus (a week's
    wage), remind them of their oath, threaten them, or let them go with what they are owed. Each can fail, hidden
    like any outcome, and the traits play in (a Grasping one listens to gold, a Brave one to shame, a Skittish one to
    threats). If it fails they **desert**: gone for good, with what they wear.
  - **Leaving for a while**: a blessing (the harvest, a marriage) or the watch taking someone away sends a member
    off for some days, kept with their gear, level and skills; not paid while away. When their day comes,
    their **return event** comes at the next camp, before any other (step 15d): back from the
    harvest with a gift from home; word from the married one's village (half the time they come back, half the time
    a brother or sister comes in their place, with their old kit for the stash); out of the lockup (bitter, maybe a
    lair revealed, or Cautious, Steady or Hot-headed); the sword-master's pupil (a skill point and the first skill of
    the master's weapon, and the master asks to join). A return whose event has not come in a week rejoins plainly,
    and the log says so. The **Company screen** lists those away under the roster (*Away*): faded, not to be picked,
    each with why they left and when they are due (*back in 5 days*, *due back any day*, *waiting for room*; the Wild
    Hunt's rider: *nobody knows when*), and a tooltip with the day they left and the day they are expected.
  - **Other effects**: a raise; a trait gained (one that clashes with it goes: a new Nervous drives out Steady; a
    race trait never goes, so a trait clashing with one is not gained); a stranger hired, free or for their price;
    sickness (a share of the Health, never below 1, healing as wounds do); a mark kept for later events (step 15d).
  - **Batch 3, chains and returns** (step 15d): the four returns above; a deserter let go on good terms (the
    desertion event's last choice) is kept, and 20 to 60 days later may sit on the tavern steps of a village or
    town asking to come back (at the old wage, a lower one, or not); the old master (camp, once a campaign: a
    member of level 3 or more with a sword, spear or axe goes to train for 25 to 35 days); the man from the field
    (the enemy spared in *Mercy*, who talked or ran off with a weapon, comes to the camp 8 days or more later,
    gives the weapon back, and asks to join: honest, or a scout who robs the stash's dearest item; a Thief can
    tell); the widow's son (a village; the next battle won against bandits finds him alive or dead; back at her
    door, her thanks); the smith's ore (a smith offers to better a weapon; ore from a battle won in the hills or
    mountains or against goblins; back at his forge, a sword becomes a broadsword, a spear a war spear, an axe a
    war axe, and for more gold a plain blade too; a Blacksmith can do it on the spot).
  - **Chains**: a mark (a flag) can be tied to a settlement, a member or something it carries; a chain's next link
    needs its flag set some days before (3, the spared raider 8) and comes **at once**, without the dice, where it
    belongs (the widow's village, the smith's town, after the right battle). Ending a chain clears its flags.
  - **Batch 4, folklore and the rest** (step 15e), which brings the game to fifty-two events. The regions'
    folklore: the Nøkk's fiddle at a northern ford or bridge (a member wades in; a Steady one holds them back and
    they come out Brave), the Leshy walking the company in circles in an eastern forest (days lost; a Forest-born
    one finds the path), the Wild Hunt over a Heartlands camp (rare, once a campaign: a member may ride off with it
    for 10 to 30 days and come back with XP and Brave or Reckless), the Banshee after a western battle in which
    someone fell or was hurt (a Brave one walks toward it, and a Skittish one loses Skittish), the legionary's tomb
    after a southern battle in the hills (a silver ring and gold, or the Dead Legion). On the road: a false toll at
    a bridge (10 gold for each member, or a fight; a Watchman calls the bluff), pilgrims (walk them to the nearest
    settlement, a third slower until there, where they are thanked), the peddler's amulet (real or not), the
    talking crow at a gallows near a settlement, a runaway soldier near a house's castle or city. Entering a
    settlement: the steward's dirty job against his house's rival, shut plague gates (going on skips the
    settlement's window), the saint's day. After a battle: the humming blade (a weapon better than any the company
    has, cursed or not), the captive guide (the faction's lair, or a trap with its own fighters), a proper burial
    for one who fell, the wounded wolf.
  - **Batch 5, supplies** (step 30f-2), fifty-seven events in all. Events can give and take supplies, and some need
    them carried: the farmer's cart on a road near a village (a sack of grain and bread for 20 gold, half with a
    Farmer or Miller, or take the cart), the smuggler's mule far from any settlement (a surgeon's chest for 25 gold,
    real or chalk; a Herbalist or Monk can tell), a wet sack at camp with 20 food (a quarter thrown out, or dried and
    maybe sickening; a Thrifty one or a Miller saves nearly all), rats in the grain (with 10 grain: sift half, burn
    it, eat it; a Rat-catcher saves most), empty bellies in a village with 30 food (give a quarter for reputation
    and Glory, sell some, or a Farmer, Shepherd or Monk teaches acorn bread). Older ones pay in supplies too: the
    stag (15 fresh meat), the scavengers' bread, the widow's village; bad meat needs salt pork, and throwing it out
    loses it; the stranger at the fire takes the last bread.
  - **The six of the swamps** (batch 8, step 41h), only beside one: lights over the water, a man dug out of the peat, a cradle in the reeds with a child in it or not, a camp that
    sinks, the master of the mire who asks for his rent, and the beaten band's chest going under. Bargemen, fishermen and the superstitious know their way about there.
  - **The four about beasts on the leash** (batch 7, step 43e): only while somebody leads a tamed wolf, boar or monster; *Taming* says which.
  - **The seven about trade** (batch 6, step 32f-2): three jars of wine cheap before the gates close (from an honest man in a hurry, or
    out of somebody's cellar), a village's grain hidden from its lord, two weavers and one contract, a dragonfly in amber (or in
    resin), a merchant's cart come home with nobody on it; and two about what the company carries: **grave goods** that will not lie
    still in the pack, and **stolen silver** that an old man knows. They give and take trade goods and valuables (the "goods" and
    "lose_goods" effects, the "goods" and "house" conditions); their pictures are to paint.
- **Seasons** (step 31, `Seasons`, `docs/seasons.md`): a year of four seasons of **60 days**, from early spring on day 1
  (summer on day 61, autumn on 121, **winter on 181**, spring again on 241), each in thirds (early, middle, late). The top
  bar reads "Day 12 · Spring, 06:00"; its tooltip names the part of the season, the year, the days to the next season and
  what this one does (the time of day's name is there too, to make room). The journal notes each new season. **31a**: in
  winter the **snow** creeps south over the temperate land from the North's snow, through winter's first third (a ragged
  line, the cells nearest the snow first), and melts back the other way through spring's; the map draws it with the
  North's snow art, and a battle fought on a snowed cell is fought on the snow battlefield (Winter-born and Salt-boiler
  feel it). Spring is a little greener and autumn golden. **31b**: the land and food by season: **foraging** 1 a night
  in spring, 1 or 2 in summer, 2 in autumn, **nothing in winter**; **hunting** 4 a hunter, 5 in autumn, **nothing in
  winter**; nothing either where snow still lies; **fresh food** (bread, fresh meat, roots and berries) keeps a day less
  in summer and twice as long in winter; **food** grows dear in winter and spring and cheap in autumn (since step 32e through
  what is made, *Wares*, below). The day's tooltip, the camp's and the market's food prices say so. **31c**: the march by season, off the roads (roads and tracks
  stay as they are): **spring mud** on temperate grass and forest (x1.25) and **fords running high** (x2); the
  **Desert's summer heat** (x1.2); in **winter** the snowed land travels as snow (x1.3) and the North x1.2 more, and **the
  North's rivers freeze** (drawn frozen only then) and can be crossed anywhere, as snow; at the thaw whoever stands on
  the ice is put on the nearest bank. The map's hover says what the season does to a cell; warbands go by the same
  costs. **31d**: the world by season: a lair sends its bands out sooner or later by its people and the season
  (`Seasons.BANDS`: in winter bandits and orcs x0.6, spiders x0.5, ants x0.4, wolves and the undead x1.6; in summer
  everyone a little more); free bands are wolf packs half the time in winter (a quarter otherwise). **Events** take a
  season: the harvest home in summer and autumn, the farmer's cart in summer and autumn, the stag's tracks and the Nøkk
  not in winter; and are likelier or rarer by season (the wolves at camp and the Wild Hunt twice as likely in winter,
  the hungry village in winter and spring, the wet sack in spring and autumn). **Cold nights**: each night in camp in
  winter, mood -1, not for the Winter-born (the inn is warm). The day's tooltip says what the season does on the roads.
- **Swamps** (step 41d): the wettest land beside lakes and rivers, in whole bodies of 10 to 30 tiles, none in the desert, no town or city beside one; frozen
  bogs in the snow. The *Swamps %* of a new world says how much of the land (4% as a rule, 7% in the Wild Lands); worlds from before save version 81 have none.
  - **The slowest land** (2.4 times open ground, hills 2.0); a road or track over it is a causeway, at a road's speed.
  - **Good to hide in**: an ambush there has a base of 40%, theirs or the company's own. A Hunter or Trapper finds game there; nothing to forage.
  - **Who likes it**: spiders above all, boars and the undead make their lairs there; bog-cutters, bog-iron diggers and eel weirs stand by it (`Trade.BOG_PLACES`).
  - **Its battlefield** (`BattleGrid`, "bog"): **pools** nobody can stand in, but everybody sees, shoots and reaches over, and flyers cross; **mud**, a step onto which
    costs a second tile's AP, to both sides (a quarter of the ground; the routes and the AI go round it where they can); a few drowned trees. Water at a man's back is no wall.
- **Terrain**: roads are fast and village tracks a bit slower; forests and hills slow you down, and so do
  snow and desert; mountains and lakes are impassable. **Rivers** can only be crossed at bridges (where a road
  crosses) and at slow **fords**.
- **Warbands** roam and chase you if you get close. Hover over them to see who they are and how strong.
  They belong to ten factions: bandits, orcs, goblins, the undead, wolves, giant spiders, wild boars, gold ants, the bronze birds of the swamps and the drowned of the mill-ponds (see *Enemies*).
- **A band that catches the company may have laid an ambush** (step 36c, `Ambush`, `docs/hiding_and_surprise.md`): never when the company
  attacks it, only bands of Medium strength and more, not in the first ten days, not within five days of another, not beside a
  settlement whose militia would come, nor by a band busy with a cart or an attachment.
  - **The chance**: a forest 45%, a swamp 40%, hills 35%, open ground 10%; +5% on a road, +15% at night; goblins and spiders +15%, orcs -20%, wolves,
    boars and ants half of it, the undead never.
  - **The company's eyes** take some of it away: 10% each for a Hunter, a Trapper, a Shepherd, a Watchman, a Woods-wise in a forest or
    anybody who sees 8 tiles (four of them at most), 25% for one Drover or Cliff lookout. Never under 5%. Hovering a band on the map says
    the chance it would have where the company stands; the window's title and text say how it adds up.
  - **Seen in time**: the window says who saw it and how, and the battle is the usual one. **Not seen**: "Ambush!", and what would have helped.
    A band that simply catches the company says "Attacked!".
  - **The battle** (`BattleAmbush`): the company starts in a column two wide in the middle of the field, a wagon and the shooters inside it;
    the enemy lies low beside cover on both sides, 3 to 7 tiles off, the chief behind. Each of the company tests Initiative (its value
    less 80, in %, from 10 to 90): whoever fails is **caught off guard**: acts last in the first round and has no defense until then. The
    ambushers shoot from hiding, or rush out of it, at once.
  - A beaten ambush is worth **a third more Glory**.
- **The company's own ambush** (step 36e; **L**, or the *Ambush* button, which stands in *Pause*'s place while the company is still in a
  forest, in hills or in a swamp): the company lies in wait and time passes. Not in the open, not alone, not with people or cargo to escort. Bands do not notice
  it, but those already chasing it come on.
  - **A band that comes within 6 tiles** may walk in: the same table (a forest 45%, a swamp 40%, hills 35%, a road +5%, night +15%), +20% for ground of the
    company's choosing, by the band's eyes (bandits and ants -10%, goblins and spiders -15%, wolves and boars -20%, orcs and the undead +15%), +5%
    for each who knows how to hide (a thief, a trapper, the Woods-wise in a forest, the Hill-bred in hills) and -5% for each in heavy
    armor, four of each at most; from 10 to 90% (`Ambush.laid_odds`). A band's tooltip and the button's say it. One that sees through
    it is on its guard for a day.
  - **They walk in**: a window asks whether to spring it or let them pass.
  - **The battle**: the band in a column in the middle, its slow caught off guard (as the company is in theirs), the company lying low on both sides.
    **You place your fighters first** (`Battle.State.PLACING`): click one (or Tab), then a blue tile: beside cover, 3 to 7 tiles from
    the band and farther than they are seen from (light armor from 3, heavy 6 or 7). They start together on one side. Any other tile says why not. Space begins. Allies
    place themselves.
- **The night watch** (step 36d, `NightWatch`; **T**, or the *Watch* button beside *Camp*): in camp from 21:00 to 5:00 **one in four of the
  company keeps watch** (rounded up). The company picks the freshest by itself (who watched longest ago, then the healthiest, not the injured), or
  you choose who, and how many. Whoever watches heals nothing that night and **until 21:00 the next evening begins battles with a tenth of
  their fatigue spent**. An inn needs no watch.
  - **A band that reaches the camp at night is seen coming** 60% of the time: +10% for each good pair of eyes on watch (the same as
    against ambushes), +10% on open ground, goblins and spiders -15%, orcs +20%, -20% for each watcher short of one in four; with nobody on
    watch, never. Never caught asleep in the first ten days, within five days of another surprise, or where no ambush could be.
  - **Seen** ("To arms!"): the usual lines, the fire kicked out: a night battle like any other.
  - **Caught asleep** (`BattleCamp`): the company lies round its fire, the watch on its feet at the edge of the light, the band 4 tiles off and more, from
    one side. Asleep they have no defense, see nothing and take no turn; **the first blow wakes them all**, but they have no
    defense until they are on their feet, and act **from the second round**, or at once when a friend beside them spends 2 AP to **Shake** them **awake**. Whoever slept in a body armor of the medium or
    heavy kinds has half of its points in that battle; light armor counts whole.
  - **The fire** lights 3 tiles round it: whoever stands there is seen as by day, by both sides; nobody stands on it, shots pass over it, and
    beside it one hides worse by a tile.
  - **A sleeping lair**: the garrison of a bandit camp, a goblin den or an orc warcamp attacked at night may be asleep by the same rules (the company creeps up to 3 tiles; its
    watch sees the company 60%, 75% and 40% of the time); the lair's window says the chance. After an attack it is on its guard for 3
    days. The undead and beasts never sleep.
- **The Chudo-Yudo** (step 46, `docs/chudo_yudo.md`): the first big monster, for the end of a campaign. In Dark times, once a company has **twelve fit to fight, of level 8 on average**, the next settlement tells of a bridge nobody crosses by night. The bridge is marked on the map
  and stands in the contracts journal. The elder of the village beside it asks for three nights there (and gives three fire pots): six heads, nine, twelve. **Be within two tiles of the bridge between 18:00 and 5:00** (camp there); the night lasts until six in the morning, and the
  day is yours. **A night lost, left or missed burns the village** as a sack does, and as many heads come again; after three lost nights it is gone, as it is if nobody helps within 30 days. The first one beaten leaves one of three named pieces (the Kladenets, the Bogatyr's Mace, the Coat of
  Twelve Necks: nowhere else to be had) and **the fiery finger** (no cold nights in winter; against another, a brand can be lit at it anywhere); every one leaves hide, teeth and fire glands, Glory and standing all over the East. Another comes after 60 to 90 days, as hard.
- **Lairs**: bandit camps, orc warcamps, goblin dens, undead barrows, wolf dens, spider nests, boar wallows, gold-ant hills, the bronze birds' roost (only in a swamp, one to a world) and the black mill-pond (beside a river or a lake, one to a world). Each one holds
  a **garrison** and sends out warbands of its faction, 1 or 2 at a time. Click a lair to attack it:
  - the battle is against the garrison, on a cramped battlefield full of rocks and trees;
  - destroying it wins its **hoard** (more gold the stronger it is) and it sends out no more warbands;
  - retreating leaves the survivors as its new garrison.

  Where they show up: goblins in hills and near mountains, barrows in the north and the snow, orc warcamps in
  the east, spiders in forests, wolves in forests and snow, gold-ant hills in the South and the Desert (they keep three
  times a lair's gold). New lairs appear over time far from the settlements.
  The *enemies* slider of the world setup sets how many there are. Hover over a lair to see its garrison.
- **How many enemies:** before a fight the game never gives a number, only a word: *Few* (1–3), *Some* (4–8),
  *Many* (9–14), *Lots* (15–20), *Throngs* (21–30), *Hordes* (31–50) and *Legions* (more). It shows under each
  warband on the map, in the tooltips (with the kinds of fighters, never how many of each), in the encounter
  windows and in the contracts (`GameData.SIZE_WORDS`). Beside it, how they stand to the company ("about twice the company"),
  and the word on the map is pale, amber (more than the company) or red (twice as many or more).
- **The company has no limit** (step 44b, the owner): as many as it can pay and feed. A fighter who joins with a name already taken is told apart by a
  number ("Simon Lightfoot II"). The side panel's list scrolls, and the Company screen's stands as they joined, by level, the wounded first, by weapon or by player.
- **Warbands grow with the company** (step 44a, `BandSize`, `docs/company_size.md`): a band's list of fighters is multiplied by the
  company's size over the size it was tuned for (5 up to Strong, 8 above), counted when they meet; half the list at the least, 80 at the
  most in one battle (`BandSize.MOST`). **Only their number grows, never their level or gear**, and a band has hardly more
  leaders: one for each doubling. Each band also has **a size of its own**, rolled when it appears and told by its tooltip:

  | Size | Of the usual number | How often | On the march |
  |---|---|---|---|
  | Stragglers | half | 15% | |
  | Small | three quarters | 20% | |
  | Usual | as many | 30% | |
  | Large | half again | 15% | a tenth slower |
  | Host | 2 to 2.5 times | 5% | a quarter slower |
  | Its own number | does not scale: 3 to 40, by its strength | 15% | slower from 18 and from 28 on |

  Hosts roam from day 10, never with their home within 14 tiles of the settlement where the campaign began, and never take a sleeping camp by
  surprise in the Early days. Garrisons scale too, with a size of their own, but none keeps to a number. **Whoever is left after a fight
  is not joined by others.** A contract pays for its band's size, but only for half of what the company's own adds. Events' fights scale without a size.
- **Who fights** (step 44d, the owner: choose each time, or go with everybody): the window before a battle has **Fight!**, with the whole company, and **Choose who fights**, a list to tick (*Everybody*, *Only the healthy*, *Nobody*). The band is as many as those who
  go call for, and the window says how that stands as it changes; one with a number of its own stays as it is. **Whoever stays guards the camp**: no risk, no XP, no share in the victory's mood, but a comrade's death is theirs too. A contract pays what it promised.
  If nobody who went comes back, the campaign goes on with the camp, and the band keeps whoever is left of it. Caught in an ambush, at night in the camp and in an event's fight there is no choosing. The choice is remembered until the game is closed. In co-op the captain chooses.
- **Camp followers** (step 44c, `Game.followers_pay`): a company of up to 10 looks after itself. Past that, cooks, wagoners and grooms follow it, and ask for **2% of the members' wages for each member more**: a fifth more with 20, two fifths with 30. They are paid
  with the wages, first when gold is short. The wages' tooltips have the sum, and a recruit's price in the tavern says what one more would cost in all. So ten live well, twenty is hard work, and thirty are for a famous company that fights often.
- **Settlements** come in four kinds:

  | Kind | Tavern | Market | Notes |
  |---|---|---|---|
  | Village | 1–2 recruits | 2–3 items, all Common but for the rare find | |
  | Town | 2–4 recruits | 4–6 items | a smith |
  | City | 3–5 recruits | 6–9 items | a smith, a surgeon; walled |
  | Castle | none (barracks) | the quartermaster: 4–6 better items | the house's surgeon; seat or vassal castle of a noble house |

  At villages, towns and cities you hire recruits at the tavern. Everywhere you can rest at the inn
  (heals everyone), take **contracts** and buy or sell gear. Each village, town and city has a **people**
  (see *Races*).
- **What a settlement has** (step 42a, `Facilities`, `docs/facilities.md`; the owner: settlements' facilities drawn at random, more with size and wealth). Besides the basics of its kind
  (the table above), each has **places drawn for it** when the world is made: fifteen kinds, likelier where the land and the people suit them (a mine an armourer, elves a bowyer), as many as it has room for:

  | | Poor | Getting by | Well off | Rich |
  |---|---|---|---|---|
  | Village | 0 | 0 | 1 | 2 |
  | Town | 2 | 3 | 4 | 5 |
  | City | 4 | 5 | 6 | 7 |
  | Castle | 1 | 2 | 2 | 3 |

  Its **wealth** comes from the ways that meet there, what it makes and a throw of the dice, and then it **moves** (below). Every kind stands somewhere in every world; the settlement where a campaign
  begins has a weaponsmith or a leatherworker. **All fifteen have a window** since 42f (about half the towns and some villages have a surgeon).
- **Wealth moves** (step 42e, `Fortunes`), a step at a time. What happens to a settlement is worth points, weighed every 20 days (not all on the same day): a **contract done for it** 3, robbers driven from what feeds it 3, a merchant's cart come in 0.3 (for both ends), each day 0.03 a ware in plenty; a cart robbed -2.5, an attachment burnt
  or held -4, each day -0.15 a ware it has none of, a **sack** -14; what it costs to live there, by its kind (`KEEP`), and 2 for each step it stands away from the wealth its land gave it, back toward it. At **+5** it is a step richer, at **-5** a step poorer; else half of the points are kept.
  - **Richer**, with room for one place more: the last one that shut opens again in 5 days, or a **new one is built**, open 20 days later. **Poorer**: the newest puts its **shutters** up, never the last of its kind in the land. The front page shows both as grey tiles ("Opens on day 43", "Shuttered"), and beside the wealth whether it is
    rising or sinking; the tooltip says from what, how much, and the day it is weighed next. The richer, the better the grades its shops sell (42b).
  - **The talk of it** travels like the news of fires (`Trade.news`): building, opened, shut. The map's tooltip tells what the company **saw** there last, changed by what it has heard since; asking the way in a tavern always names a place that is open.
  - **Measured** (`tools/fortune_sim.tscn`, 120 days of generated worlds with their carts and warbands): on a medium world a step somewhere every 14 days, about as many down as up on the large ones, a few more up on the smaller; a company that does a contract every 6 days for the three settlements round its start sees 4 steps up there in place of 1.
- **The settlement window** (step 42a, `TownPages`) opens on a **front page**: the picture, its standing and wealth, what stands around it, a **tile for each place** with what is worth knowing before going in
  ("3 looking for work", "Gear to mend: 40 gold"), the news and the contract board. A tile opens that place's own page; `Esc` goes back, and from the front page leaves.
- **The church, the bathhouse and the alchemist** (step 42c, `Comforts`, `Flasks`). All closed while the settlement is sacked; the first two are the captain's to pay.
  - **The church**, which each region has in its own way: a church in the Heartlands, a stave hall in the North, a stone circle in the West, a sky shrine in the East, a temple in the South, a house of lamps in the Desert. **A blessing** (8 gold a head): +8 Resolve for everybody in their next battle, +15 against the undead,
    kept up to 10 days; whoever guards the camp keeps theirs; the Resolve on the sheet says how much of it is the blessing. **A mass for the fallen** (30 gold, and 10 a name): the names of the company's dead of the last 30 days are read aloud, and everybody's mood rises 4 for each, 12 at most, what their death took. **Alms** (50 gold, once in 10
    days in each settlement): its standing +6 in a poor place, down to +3 in a rich one.
  - **The bathhouse** (towns and cities; 5 gold a head, once in 4 days): an evening of 4 hours, everybody's mood +8, and nobody is short of sleep after the night's watch any more.
  - **The alchemist** (towns and cities) is a shop like the arms shops: a few **flasks**, more where there are herbs and wealth, sold nowhere else. It pays **double** for venom glands, nest wax and a queen's scent gland. A flask goes in the usable-item slot, gives its action, and **is gone once used**; the next one can come out of the bag (3 AP).
- **Money, stables and training** (step 42d, `Trophies`, `Training`, `Goods.SHOP_BUYS`). All closed while the settlement is sacked.
  - **The trophy house** (towns and cities) buys whatever wolves, boars, spiders and ants leave for **half as much again** as a market, whatever the standing, and has one or two **orders**: so many of one thing, all at once, by a day 25 to 40 days off, for **twice** its worth. Nobody holds the company to one; new ones come every 10 days, and the map's tooltip of
    a settlement the company has been to lists them.
  - **The merchants' hall** (towns and cities) has 5 to 8 kinds of trade goods by the settlement's wealth, what is made hereabouts first, 2 to 5 loads each, new every 6 days; it pays nine tenths of its own price (a market four fifths). **What the carters say**: the nearest settlements its carts go to (five at most), what each is short of and has plenty of, and which goods would sell
    there for more than they cost here. A trip from there with room for 100 weight earns about 107 gold on average (95 with the plain market's goods).
  - **The goldsmith** (towns and cities) is a shop: rings, amulets and medallions by the settlement's wealth, as the arms shops, Common ones too. It buys what bandits, orcs, goblins and the undead leave for half as much again as a market (selling the dead's goods among dwarves and elves offends them there too).
  - **The stables** (anywhere) sells every beast of burden at any time, whatever the store of its ware: the mule and the cart, and two found nowhere else: a **pair of pack ponies** (carries 75, eats 2) and the **ox wagon** (carries 240, eats 3, and the whole company goes 8% slower). One of each kind at most, as ever.
  - **The training ground** (towns, cities, castles): a member **stays and trains**, 3 to 12 days, for 12 gold a day and half a gold for each XP, and rejoins the company by themselves a level higher, unpaid meanwhile; only up to two levels below the company's best. Or somebody **begins anew**: every skill forgotten and its point given back,
    the skill tree the same (40 gold and 20 a skill).
- **The fighting pit** (towns and cities, likelier in the South and the East; step 42f, `Pit`, `BattlePit`): **a bout for a wager**. Three of the pit's fighters wait, one a level below the company's best, one as good and one two levels above; and two beasts, for the company's animals. New ones every 6 days.
  - **One goes in alone**, picked on the pit's page: a person without any animal at their heel, or an animal, whose handler gives the orders from the rail. No monsters. Once a day each, and with at least half of their Health.
  - **It is a real battle** in a small ring of sand with the town around it, no cover and no fog. **The edges are blunted**: nobody dies, is injured or scarred. Whoever falls, loses their nerve or gives up (*Give up*, in the place of *Retreat*) has lost, and whoever fell gets up with 1 Health; the Health lost and the gear's wear are real.
  - **The wager** is one of three, by the settlement's wealth: 10 to 30 gold in a poor one, 50 to 200 in a rich one. **The house's odds** (`Pit.chance`) come from both fighters' numbers as they are now, Health, armor and weapon; it pays nine tenths of a fair wager, from a tenth of the stake to four times it. The tooltip tells the chance it gives.
  - A win gives a battle's XP, +5 mood and 1 Glory (3 when the house paid half as much again as the stake, or more); a loss -3 mood. Afterwards the company is still at the pit.
  - **Measured** (`tools/pit_sim.tscn`, about 440 bouts between AIs): fighters given 8%, 30%, 69% and 90% won 4%, 36%, 75% and 93% of theirs; a bout lasts some ten rounds. The beasts' odds are a little rougher.
- **The arms shops** (step 42b, `Facilities.TRADES`, `Town.shops`): a **weaponsmith** (melee weapons), an **armourer** (mail, plate, helmets, shields; heavy body armor in cities and castles only), a **leatherworker** (light armor, boots, gloves, leggings) and a **bowyer** (bows,
  crossbows, thrown weapons, always the great quivers). Each lays out **4 to 7 pieces, no two alike**, new ones every 5 days; only 2 where there is none of the ware it works. **By the settlement's wealth**: Quality everywhere, Professional too where well off, Masterwork too where
  rich (from Hard times on); the last two of the four sell Common as well. Prices are the market's. A shop buys only what is of its trade, at the market's half price.
  - **The common market sells Common gear** now, everywhere; one stock in twelve holds a single better piece (seldom a Professional one) at **half again** what a shop asks. It buys everything. Castles' quartermasters sell as they did.
- **The company's animals** (step 43a, `Pets`, `docs/pets.md`; the owner: war dogs loosed in battle and commanded by the player). A **kennel** sells them, one to four by the settlement's wealth, new ones every 10 days: the
  **war dog** anywhere (120 gold) and **one breed a region** (step 43b): the **bull mastiff** in the Heartlands (300), the **elkhound** in the North (260), the **wolfhound** in the West (320), the **steppe sheepdog** in the East (300), the **war hog** in the South (380; it eats for
  two) and the **caracal** in the Desert (340), at the prices of the company's standing there. It buys them back for half, and **tends** the company's at once (2 gold a Health).
  - **Who leads one**: anybody, **in the usable-item slot**: a quiver or an animal, never both (the quiver goes to the stash). On the Company screen the resting ones stand above the stash with **Lead**; the slot shows the animal, with **Sheet** (its own page: numbers, actions,
    what it gives on the leash) and **Rest** (to the wagon). There is no limit to how many the company has; each eats 1 food a night, before the beasts of burden, and unfed does not heal. They heal by days as people do, and at an inn. They earn no XP yet (43c).
  - **On the leash**: each **war dog** led (three at most count) makes the night watch 6% likelier to see a band coming; a **mastiff** makes free attacks at its handler 10% less sure; an **elkhound** lets its handler see a tile farther, a **wolfhound** gives them 10 Initiative, a **sheepdog** 5 Defense (against shots too), a **war hog** keeps anything from pushing them, and with a
    **caracal** they are seen from a tile nearer when they lie low. One of the winged cannot fly with one at the heel (but an eagle).
  - **The peoples' own** (step 43f; `"people"` in `Pets.KINDS`): four more, sold only by the kennels of settlements where that people lives: the dwarves' **mine badger** (330), the elves' **white hound** (380), the winged folk's **hunting eagle** (360; a collar, but no coat) and the centaurs' **brace of coursers** (400; two dogs in
    one slot, with two names, that act as one and eat for two). Anybody may lead one; **led by one of its own people** it is 5% surer to hit and has 10 more Resolve. **On the leash**: with a badger no blow from hiding surprises its handler; a white hound gives them 10 Resolve; coursers, the first tile they move each turn for no AP; an eagle, loosed or not,
    watches the road, and an ambush is 12% less likely (one counts, on top of the company's own eyes).
  - **Collars and coats** (step 43b, `Pets.GEAR`): a kennel sells them for each animal, which wears them from then on, one collar and one coat: a spiked collar (90: Defense +5, beasts 10% less sure of hitting it) or a brass-bound one (80: Resolve +10); a quilted coat (110: armor +10), boiled
    leather (230: armor +22, Initiative -6) or, for the mastiff and the war hog, mail (480: armor +38, Initiative -14). Half of what it wore is taken off the price of the next.
  - **They grow** (step 43c, `Pets.grow`): an animal that was loosed gains XP as the people do (damage, kills, won battles), on the same table, **up to level 11**; its handler gets none of it. There is nothing to pick: each level its breed's four gifts rise by themselves (a mastiff's Health most of all, a wolfhound's Attack, a
    caracal's Defense), its hide gives 2 armor more, and every third level its bite does 1 damage more. **A skill point at levels 3, 5, 7, 9 and 11**, five for fifteen skills in three branches, opening from level 3 to level 7: **Bond** and **Drill**, any animal's, and its breed's own, the last of which is **an action more**.
    The *Sheet* on the handler's page shows its level and opens its skill tree; ▲ on the handler's name says it has one to choose. A kennel gives 15% of its price more for each level.
  - **To a band, a led animal is half a fighter** (`Game.strength_in_numbers`): warbands grow by it.
- **Taming** (step 43d, `Taming`, `docs/pets.md`): a **wolf** or a **wild boar** caught alive in battle, broken in on the road, and led like any other animal. Only a **Hunter**, a **Trapper**, a **Houndsman** or a **Bear-leader** knows how.
  - **The kit**: the **catch-pole and cage** (150 gold, at any kennel, once and for good). One beast at a time. In battle it opens the **Noose** (*Animals*, below).
  - **Breaking it in**: 12 days for a wolf, 14 for a boar, while one of those four is with the company; a day in camp counts half as much again, a hungry one nothing (it eats double). Every 4 days something happens: it **bites** (an injury), **sulks** (2 days lost), **calls** (a pack of its kin comes up some
    8 tiles away) or **eats from the hand** (a day won). At the end one throw, 65% for a tamer of its level, 5% more or less a level, from 40 to 90: it **takes the leash**; else two times in three it needs 4 days more, and once the cage is empty in the morning. A beast keeps its level, up to 4, and its skill points to spend.
  - **Half wild until level 6**: under a third of its Health it tests its nerve (Resolve and 20) at the start of each turn, and if it fails it goes for whoever is nearest, friend or foe, for that turn.
  - **The young**: a cleared wolf den or boar wallow has one 35% of the time. Raised over 40 days (fewer with nights in camp) by the same people, for 1 food a night, it comes out *Faithful* and never half wild.
  - **On the leash** a wolf lets its handler find whoever lies low within 3 tiles, and a boar makes blows by hand at them 5% less sure.
  - **Monsters** (step 43e), a **bear-leader's alone**: a **giant spider** (5%, and the bear-leader's 10) and a **gold ant** (10%) can be noosed and broken in (25 and 20 days); a **warg**, a **great boar**, a **spitting spider** and a **gold-ant soldier** are only raised from a den's young, 60 days (a spider's or an ant's 45). The four
    beasts' dens have young ones; those of the great kind only where one of them has died, from Hard times on, half of the times. A band counts the four great ones as a whole fighter each, not half (`Pets.fighter_share`).
  - **On a monster's leash**: a spider, no net and no web catches its handler; a gold ant digs up 1 to 3 gold on each night in camp (three ants at most); a warg, beasts are 10% less sure of hitting them; a great boar, enemies round them gain nothing from one another; a spitter, their blade poisons; an ant soldier, what takes AP from them takes
    1 at most.
  - **How settlements take them** (`Taming.manner`, `arrive`; said on the front page and on the animal's page): dogs, hogs and cats go anywhere. A tamed wolf or boar is **stared at**: 2 standing lost, once in 20 days a settlement. A monster **waits outside the gate** with a guard, 5 gold a day each; without the gold, 4 standing. Elves think
    nothing of wolves and wargs, dwarves of gold ants, centaurs of wolves and boars, the winged of spiders.
  - **Four events** about a tamed beast somebody leads (`Events`, batch 7, `{beast}`): a child who is not afraid of it, a lord who wants to buy it, a village whose sheep are gone, and what it brings home at night. The wounded wolf after a battle can go into an empty cage.
  - The Company screen shows the cage and the young under the resting animals, with the days left, the chance, and **Let it go**; a kennel buys either as it is. No kennel sells a tamed one.
  - **Two new backgrounds**: the **Houndsman** (towns and cities) joins **with a war dog**, said in the tavern; the **Bear-leader** (the East and the South alone, rare) throws the noose 10% more surely. **Handling** is a branch of five skills that all four have beside their own two; hunters and trappers of older saves get it.
- **Finding a place**: the map's tooltip says a settlement's wealth and what it has **once the company has been there**; before that, only what it was told. In a tavern, **Ask the way** names the nearest settlement with
  what this one lacks, for nothing, and the map remembers it.
- **Contracts.** Each settlement's contract board posts offers (villages 1 or 2, towns and castles 2, cities 3):
  work for gold. An offer stays up for 5 days; the board posts new ones on a visit. The board only
  knows **rumours**: two neighbouring strengths and a word for how many ("medium to strong, few of them"), always
  including the truth but never exact. The company holds up to **3 contracts** at once, never two against the
  same target; each allows **4 to 10 days**, more for a farther target. Do each before the end of the last day,
  then go back to the settlement that gave it to get paid (the pay waits, however long it takes). If time runs
  out, or the target is never seen again, the contract ends without pay. A warband that loses every fighter
  counts as beaten, even if the company withdrew.
- **The contract giver** (step 28a, `Givers`). Each settlement has one person who hands out its contracts, kept for
  good (coming back means the same face): a **reeve** in a village, a **guild master** or a **merchant** in a town, a
  **steward** in a city, a **castellan** in a castle; a man or a woman, with a name and a **personality** (stingy, proud,
  nervous, desperate, cunning or kindly) that colours what they say, and a painted portrait (one for each role and sex).
  An offer's **Talk** opens the **opening talk**: the giver's greeting, then what they ask, the pay and the days in
  their own words; **1. Accept as offered** (the whole offer in its tooltip) opens the **signing** (step 28b): the
  contract's terms on a vellum indenture (its top edge cut in scallops, as a contract written twice on one skin and cut
  apart) and a line at its foot, where you **sign with the mouse** (hold the left button and write; a dot or a dash does
  not count). Once signed, the wax is poured beside the line; **1. Sign the contract** takes it, and the giver presses a
  **wax seal** with the mark of their office into it (a sheaf in beeswax, a hammer in green wax, a balance, a key or a
  tower in reds; step 28e) and answers; **2. Clear the
  signature**, **3. Back** (or `Esc`) to the talk. The signature is kept on the contract (small: its strokes as whole
  points) and shown under the giver in the journal. **2. Negotiate** opens the table (below); **3. Decline** (or `Esc`)
  leaves the offer on the board. **Collect** opens the **closing talk**, one contract at a time: the giver reacts to
  the deed and puts the pay on the table (**Take the pay**, or `Esc`). Hovering the giver's name or portrait says who they
  are and what the personality means.
- **The negotiation table** (step 28c, `Deal`). The opening talk's **2. Negotiate** sits you at the table: the giver puts
  the offer down in **money bags** on a counting table's green cloth (about five for the first offer; the bags put down
  this round stand fresh, coins spilling at their foot). **Type your case** in your own words, in English or
  Portuguese, and press Enter: three rounds, one line each. The game reads the line for the kinds of argument (the
  **danger** of a strong target, the company's **record**, **flattery**, a **threat**, an **insult**, **sympathy** for the
  victims, a **plea**, or nonsense) and the terms asked (**more pay**, **a third of the pay up front**, **more days**,
  keeping the loot, supplies), and **the game's own rules decide**, never the reader: by the giver's personality each
  argument adds bags or takes them back, up to a hidden ceiling (15% above the first offer for the stingy to 45% for the
  desperate, 10% more where the company is Liked or better) and down to a floor (80%). The danger of a weak target and a
  Nameless company's boasts move nobody; the same argument again counts half, then not at all. Threats, insults and
  nonsense wear the giver's **patience** (shown in a word); at its end, or after the third round, the talk is over and the
  table stands as it is (a nervous giver pays a threat off, the others take money back). A good argument, or a plain ask
  to a giver who is free with it, grants **a third paid at signing** and **two more days** (never more days against a
  raid) and **supplies** (step 30f-3: salt pork for every mouth and every day the contract allows, at most 120, and a
  roll of bandages, given at signing; a kindly or proud giver grants them to a plain ask, a sacked settlement never);
  the loot is the company's anyway, and the giver says so. **Accept these terms**
  goes to the signing (the parchment shows them); **Walk away** (`Esc`) keeps the table as it is on the offer, so the
  talk never starts over, and the board and the talk show the terms agreed. The third paid at signing comes off the pay
  at the end (the journal says how much is left). **A village pays in kind** (step 30f-3): half its offers (not
  escorts) pay a third of the pay in grain and herbs worth as much at market price, the gold less by it; the offer
  says so, and they come with the gold when the work is done.
- **The negotiator's AI** (step 28d, `NegotiatorAI`, an option: Options, *Negotiator's AI*, off by default). A small model
  on your own PC (Gemma 3 4B, through the NobodyWho plugin) reads your line at the table, with the same kinds of argument
  and terms as the keywords, and **speaks for the giver** in character and in your language. The game still decides
  every number by the same rules: the model may only write a placeholder where the gold goes (a pattern forces it, and
  any number of its own throws the reply away), and the game puts the amount in; a sum far above the offer is still
  absurd. The model loads as the table opens (a few seconds); while it thinks the table says "*the giver* weighs your
  words..." (a round takes 3 to 8 seconds on a graphics card such as an RX 580, up to half a minute without one). If it
  is slow (25 seconds) or fails, the keywords and the written lines answer. The plugin (145 MB) is not in git: a PC gets
  it with `tools\get_negotiator_ai.ps1` (without it, Options says it is not in this build). The model (2.5 GB) downloads
  from Options (*Download*, with its progress and *Cancel*; checked against its published checksum) into the game's own
  folder (`user://models/`); a copy from the speed test (`tools/llm_spike/models/`) is used if it is there.
- **Kinds of contract**, each with its own pay and marker on the map, the board and the journal
  (`ContractTypes`): a **warband** to beat (◆, any settlement); a **beast hunt** (▼, wolf packs and spider
  broods, villages and towns); a **bounty** (a ringed cross: the named chief must fall, and the contract is done
  even if the rest of the band gets away; towns, cities and castles); **clear a lair** (a square: destroy it;
  cities and castles); **stolen goods** (a coin: a band carried off a named treasure; beat it and carry the
  treasure home, or sell it in another settlement for more, which that settlement never forgets; towns and
  villages); **rescue** (a ring: a band or a lair holds people taken from a village; once freed they walk with
  the company, slowing it a little, until it brings them home). A board posts a kind not on it yet when it can.
- **Escorts.** Towns and cities post **caravan guard** contracts (a cart wheel: a merchant and 2-3 caravan guards),
  and towns, cities and castles **bodyguard** ones (a crown: a priest or a reeve in towns, a noble or a priest in
  cities, a noble at castles, with 1-2 men-at-arms), to another settlement 3 to 9 leagues away; one escort on a
  board, and one at a time for the company. The client and their guards walk with the company, slowing it a
  little, heal on the road like it does, and fight beside it in every battle on the way (see *Allies*). Word
  gets out: a warband of the road's watchers (bandits, orcs or goblins; only rumours about how strong) waits
  halfway. The pay comes on arrival, at once; a fallen client loses the contract at once (as a failed one), and
  so does running out of time. The destination carries the contract's marker on the map, and the journal shows
  the client, their health and guards, and the destination.
- **A settlement's own trouble** (step 32c) comes on top of a board's usual work, in any settlement: **drive them out** (a flame) and
  **bring goods** (a sack); see *Trouble at the attachments*.
- **Valuable cargo** (a strongbox: towns, cities and castles; one escort kind on a board at a time, by turns): carry
  a sealed strongbox, a load of silver, a relic and the like to another settlement 3 to 9 leagues away. It rides
  in a **wagon** that slows the company a little and stands among it in every battle, at the back: it cannot
  move or fight and takes no turn, and half of the enemy fighters go for it. If it is broken open, or the
  company retreats from a fight (or is routed), the cargo is lost and the contract with it. **Thieves** (bandits,
  orcs, goblins) hear of it: they notice the company and give chase from 1.6 times as far, and one of them waits
  on the road. Paid on arrival, at once.
- **Town defense** (a shield: villages and towns): now and then a settlement has news of a raid coming and
  posts it first on its board. Taking it sets the raiders (bandits, orcs or goblins; only rumours about how
  strong) marching from 4 to 6 leagues away, to fall on the settlement on the contract's last day; they are
  marked on the map and the settlement window and tooltip say when. Beat them anywhere: on the road, or at the
  walls (within a league of the settlement), where the fight is among its fences, huts and crates and its
  militia fight beside the company, whatever they think of it. Then collect the pay there. If the raiders reach
  the settlement with nobody to stop them, they **sack** it and ride off with the plunder: no recruits or market
  for 5 days, and the contract fails.
- **The contracts journal** (`J`, or the contract button in the top bar, which shows how many and the most
  urgent one's days left, and turns red on its last day) lists the contracts on the left; the chosen one shows
  what to do, the target (its faction, the rumours, how far it is and the nearest
  settlement; the chief, the treasure or the captives), who gave the contract, its kind, the reward, the days
  left and the progress: taken, the deed (beat the warband, kill the chief, destroy the lair... with how many the
  company has already cut down) and collect the pay. *Show on map* moves the map to the target or
  the settlement and marks it with pulsing rings (`C` brings the camera back). Without a contract it points to
  the nearest settlement.
- **Reputation.** The company has a standing, -100 to +100, with every settlement and noble house: Hated,
  Hostile, Distrusted, Neutral, Liked, Trusted or Honored. A contract paid raises the settlement (more for a
  dangerous one) and its house, and cools the house's rivals a little; a contract that runs out of time lowers
  them; destroying a lair raises every settlement within 6 leagues; selling a stolen treasure costs the owner
  dearly. Standing sets contract pay (×0.9 Distrusted to ×1.25 Honored) and what recruits and goods cost (and
  sold gear fetches) there; a Trusted settlement posts one more offer, and a Hostile or Hated one gives no work.
  The town window and the settlement tooltip show it; the **Relations** window (`H`, or its top bar button)
  lists every house with its rivals and allies, its settlements, the free ones and the latest deeds.
- **Militia.** A settlement where the company is Liked or better sends its people to any fight within a league
  of its walls, warband or lair: villages 2 militia, towns 3 (one with a bow), cities 4 (with a man-at-arms),
  castles 2 men-at-arms and an archer. They are of the settlement's people and fight as **allies** (see
  *Battle*). The encounter window says so before the fight, and the settlement tooltip says whose militia would
  come (`Allies`).
- **Glory**, the company's fame, only ever grows: from victories, destroyed lairs and contracts paid (more for
  dangerous ones and for bounties). Seven tiers, by how far the company's song has travelled (step 22d): Nameless,
  Talked of in taverns (25), Known on the roads (75), Named in the markets (175), Sung in the halls (350), Sung at court
  (650), A legend (1100). Each tier pays +8% more on contracts; very strong targets are offered from *Known on the roads*
  on, deadly ones from *Sung in the halls* and legendary ones to *A legend* (step 23a; castles: deadly from *Sung at court*); castles deal only with companies *Sung in the halls* (their very strong targets need *Sung at court*); from *Named
  in the markets* on, taverns offer more recruits who come with experience. The tier shows in the top bar, the company window and the Glory and
  relations window (`H`), and the journal tells each new tier.
  The company starts in a city or town of the Heartlands.
- **Noble houses** each have a seat (a castle), a name, colours and a sigil (lion, eagle, tower, boar, stag, wolf,
  ship or crown), shown on banners on the map. Extra castles serve the nearest house, and every other settlement
  belongs to the house of the nearest castle; villages far from any castle are free. Houses have **rivals** and
  allies among each other. Their lands are tinted in their colour on the map (`B`); the settlement window says who
  rules there.
- The wounded stay wounded after the battle. Those who fall in combat may be rescued alive, but **injured**
  (see *Battle*); those who die are gone for good.

### Playing together

Step 40a (`docs/coop.md`): **two people can play one company on the same PC**, passing the mouse around. Playing alone, none of this shows.

- *New campaign* asks **How many players?** and their names (14 letters; one left empty is *Player 1* or *Player 2*). A campaign
  already begun becomes a shared one, and back, from the menu (`Esc`, *Players*); the window also lists whose fighter is whose. A new company
  after a defeat keeps the same players.
- **Each fighter has a player**, who gives their orders in battle and spends their level-up points. The first four are shared out in turn;
  whoever joins (hired, or through an event) goes to the player with the fewest fighters (level, the captain's); somebody back from
  being away returns to their own player. *Hand to NAME*, on the Company screen's sheet, hands a fighter over at any time.
- Going from one player to two shares everybody out in turn, those away too; going back to one makes them all yours. A new name moves nobody.
- **Everything else is everybody's**: the gold, the stash, the supplies, the road. The first player is the **captain** and has the last word on the
  road, the contracts, the hiring and the retreat. **The game enforces none of it**: it only shows whose turn it is. The enemies are the same.
- **The colours**, the captain's blue and the other's pink (`Players.COLORS`): a stripe on the list and the name on the sheet in the
  Company screen; in battle the ring at the fighter's feet, a stripe under their portrait in the turn order, the name on the side panel and on
  the full sheet. The allies' green, the enemy's red and the gold of whoever must survive stay as they are.
- **In battle**, when the next fighter is another player's, their name comes up over the board in their colour ("Ana: Walter's turn") for
  a second, whatever the animation speed. It takes no clicks and nothing waits for it. The panicking are the AI's, as ever, and call nobody.
- **After a battle** the end window lists the level ups by player.
- A friend who is not there joins from their own PC (below), or shares the screen and the mouse with a program such as Parsec.

**With a friend on another PC** (steps 40d to 40f): the campaign is the captain's; the friend sees it live on a map of their own, and plays their
own fighters in its battles.

1. **The captain**, in the campaign: `Esc`, *Players*, **Let a friend join**. The window shows the address to give them. Windows may ask whether
   to allow the game on the network: it has to be allowed.
2. **The friend**, in the main menu: **Join a friend**, their name and that address.
3. The captain presses **Let in**. A company played alone is shared out then. After losing the connection the friend comes straight back.

- **The address**: in the same house, the one that begins with `192.168.`. From another house, either a private network of the two (Radmin VPN,
  Tailscale: the address it gives the captain's PC, shown in the window too), or the captain's internet address with **port 24515, UDP**,
  sent on to their PC by the router. Another port goes after a colon.
- **Both need the same copy of the game**: the windows show its version (`Net.version`, made from the battle's scripts), and another one is
  turned away with both named. A copy packed by `tools/build_release.ps1` and the project it was made from count as the same.
- **In battle** each gives the orders of their own fighters, on their own screen, at their own speed and in their own language. In the other's turn the
  bar says whose orders are awaited. **The retreat**, and the word to spring an ambush, are the captain's, in anybody's turn.
- **On the road** (step 40e) the friend's map shows the captain's campaign as it goes: the company and its way, the bands, the carts, the hour, the
  settlements, the journal. The bar says what the captain is doing. Every window opens (the company and its skill trees, contracts, relations,
  the watch), and the settlement the company is in with a click on it. A battle opens by itself, and the map comes back after it.
- **Who does what** (step 40f; what is not one's own is greyed out and says so):

  | | Whose |
  |---|---|
  | Gear, bag, levels and skills of a fighter | Their player's (the captain keeps out of a friend's while the friend is there, but may hand a fighter over) |
  | Buying, selling, the smith | Anybody's, in the settlement the company is in |
  | Stopping the company, and letting it go on (`Space`) | Anybody's |
  | The road, camp, ambushes, fights, contracts, hiring, the inn, the surgeon, the watch | The captain's |
  | An event | It opens on both screens; the friend clicks what they would do, which shows beside the choice, and the captain chooses |

  What a friend does is asked of the captain's PC, which does it if it still can (the last loaf goes to whoever asked first); the journal says who.
- **Time stands still while the friend has a window open** ("Waiting for Bia"); the captain's `Space` goes on without waiting.
- **Pointing**: `M` marks the place under the mouse with rings in the player's colour, on the map and on the battlefield, on both screens.
- Each reads it in their own language, but for what the campaign keeps as finished text: the journal and the names are in the captain's.
- **The captain's campaign is never saved on the friend's PC**, and the friend's own saves stay as they are (`Game.borrowed`).
- **The waiting screen** is there only when there is no map to show: a battle the friend is not in, or the captain gone.
- **The friend leaves**, or the connection falls: their fighters are the captain's to play at once, in the middle of a battle too, until they
  are back; whoever comes back during a battle joins the next. A PC that says nothing for twenty seconds counts as gone. **The captain leaves**: the friend is told, and the campaign waits in its save.
- **A friend who gives no orders** (gone from their PC): in their turn the captain has *Play on without them*, and plays their fighters to the end of that
  battle.
- **If the two games stop agreeing** about a battle (they compare every turn), the captain's goes on with the whole company and the friend waits for the
  next; both keep the battle in `came_apart.json`, beside the saves folder, to find the fault. The campaign is never touched.

**The same battle everywhere** (step 40c; nothing of it shows in the game). An online battle is played by every PC by itself, with only the
orders sent between them, so a battle has to come out the same on each from the same start and the same orders:

- **Every order of the player's goes through one function** (`Battle.give_order`), as plain data (`BattleOrder`: move, strike, use an action, the
  bag, wait, end, retreat, place, begin). It is checked again there, whoever sends it, and refused without changing anything: not an order, not
  their turn, another player's fighter, a tile or an enemy out of reach. The AI calls the battle directly: it decides the same everywhere.
- **Fighters have numbers** (`Battle.number_of`), given as they come onto the field. Orders name them by it.
- **The fog is worked out where something changes** (`Battle.settle_fog`: a step, a push, a fall, a fighter found), never on the frame.
- ***End the turn by itself*** gives the order to end; it is not a rule.
- **A battle is written down as it goes** (`BattleRecord`): how it began (the company, the band, the allies, the seed and what else it reads of the
  campaign), the orders, and a fingerprint of all the rules read at the end of each turn. The last battle played by hand stays in
  `last_battle.json`, beside the saves folder; `--replay=FILE` plays one again and says at which turn, and in what, it came apart, if it does.
- **On two PCs**: `tools\coop_check.ps1 -Record` on one writes nineteen battles into `tests/coop_records/` (every people, every way a battle
  begins); committed and pulled, `tools\coop_check.ps1` on the other plays them again and compares every turn. About a minute each.

### Progression

- **Experience (XP)**: each mercenary earns 1 XP per point of damage dealt, 20 per enemy slain
  and another 20 if still standing at the end of a victory. **Levels go up to 99** (step 18a), each dearer than the
  last: 100 XP to level 2, then 50 more each step (600 to reach 11, 650 to 12 ... 5000 to 99; about 252,000 in all;
  `GameData.XP_FOR_LEVEL`). Hover the XP line on the sheet for the level, the next one and the next skill point.
- **Leveling up, growing by doing** (step 22c): a level up raises **three stats**: the **two practised most** rise by
  themselves, and the player picks **one more**. A ▲ shows up next to the name; on the **Company** screen (`I`) the two
  are already pressed on the level-up panel, and one click picks the third (another click changes it). Each rise is
  rolled and the button shows the stat now and after ("Attack 59 → 62"); a top roll for its range is in gold. Several
  levels waiting: "+3" beside Confirm. Each level the wage goes up by 1 gold per day.
- **Practice** is gathered in battle, by what each one does (`GameData.PRACTICE_WORTH`, *draft*):

  | Stat | Practised by | Worth |
  |---|---|---|
  | Attack, Aim | each blow swung, each shot, hit or miss | 3 |
  | Defense, Ranged Def. | each blow, each shot that misses them | 4 |
  | Health | each point of damage taken and lived through | 0.5 |
  | Initiative | each round begun ahead of at least half the enemies still fighting | 2 |
  | Resolve | each morale roll passed, each rally | 6 |
  | Endurance | each point of fatigue spent | 0.08 |

  A battle gives at most 30 in one stat (`PRACTICE_BATTLE_CAP`), then **Prowess multiplies it** (1.5, 2 and 3 times for
  one, two and three flames). It counts for whoever lives through a victory or a retreat, before the XP. On a level up
  the two that rise start again from nothing and the others keep theirs, so what is neglected comes round in time. The
  sheet has a thin **bar under each stat** (in gold the two that lead now), and its tooltip says how much, from what,
  and whether it would rise. Whoever comes with levels they did not fight for here (a famous company's recruits, an
  event's XP) learned those two in the life before: by their background's bent and Prowess, at random, never Aim for a
  brawler nor Attack for an archer (`Combatant._past_lesson`). Each autoplay battle prints a `PRACTICE:` line with an
  average fighter's points, for tuning.
- **Veterans** (step 18a): above level 10 a level up has nothing to pick: **every stat rises by 1** at once, or by
  1-2, 1-3 and 1-4 with one, two and three flames of Prowess, whatever the stat (`GameData.VETERAN_RISE`); the XP line's
  tooltip lists the last rises. Kits grown past 10 rise the same way.
- **Prowess**: everyone in the company is born with a natural gift for **3 to 5 stats**, of 1 to 3 **flames** (stars
  before step 22c): three stats for three people in four, four for one in five, five for one in twenty
  (`GameData.PROWESS_COUNT_WEIGHTS`). They are shown beside the stat on the sheet, in the tavern and on the
  level-up buttons (hover them). A gifted stat gathers practice faster (above), so it rises more often, and it rises by
  more each time:

  | Stat | No Prowess | 1 flame | 2 flames | 3 flames |
  |---|---|---|---|---|
  | Attack, Aim, Defense | 1 | 1-2 | 2-3 | 3-4 |
  | Health, Ranged Def., Resolve | 1-2 | 2-3 | 3-4 | 4-5 |
  | Initiative, Endurance | 1-3 | 2-4 | 3-5 | 4-6 |

  It is random, but each background weights the stats its people tend to be gifted in (a hunter's Aim, a
  monk's Resolve, a thief's Initiative, a woodcutter's Endurance). One gift in two has one flame, one in three two,
  one in eight three (`GameData.PROWESS_RISE`, `roll_prowess`). The flame is a character of our own, drawn in code and
  added to the game's font (`Flames`, `scripts/ui/flames.gd`), so it can stand in any text.
- **Endurance** (step 19a), the eighth stat: the effort someone can give in a battle before tiring: it sets the
  most **fatigue** they can build up (see *Battle*, *Fatigue*). It is rolled at birth in the background's range (from 78-92 for monks up to
  98-113 for vineyard hands; `"endurance"` in `GameData.BACKGROUNDS`), plus the
  race's bonus (dwarves and centaurs +10, elves −5, the winged −8), and rises on level ups like the others. On the
  sheet and in the tavern (*Vigor* in Portuguese); hover it on the sheet, or the recruit's stats in the tavern, for
  where the number came from.
- **The fatigue pool** (step 19b): Endurance less the fatigue of everything worn and held (see *Gear*), never below
  30 (`Combatant.max_fatigue`). The sheet shows it beside Endurance ("92 (pool 72)"), and the tooltip says what the
  gear takes. *Broad back* halves the body armor's share. It is the most fatigue they can build up in a battle.
- **Skill tree**: **a skill point comes with each level up to level 11, then one every three levels** (14, 17 ...
  98): 10 by level 11, 39 by 99 (step 18a, `GameData.gives_skill_point`). After spending the stats, *Open skill tree*
  (or the *Skill tree* button on the sheet, any time) shows **their own skill pool** (skills were called talents
  before step 12d). Each character draws it when born: **3 to 5 whole branches** (step 18a; the background's
  `"pool_branches"`: 3 for a rat-catcher or farmer, 4 for a hunter or thief, 5 for a border veteran, castle guard or free lance), drawn from the 20 basic branches
  (weapons, fighting styles, armor and roles such as Survivor, Leadership and On the move), the
  branches their background suits three times as likely, and always their background's branch (2 skills) and their
  race's (3). So two farmers have different trees, and nobody learns another background's or race's skills. A
  branch has **eight tiers**, opening at levels **2, 3, 4, 5, 6, 7, 9 and 11** (step 18a). The seven weapon branches (step 18b), the
  five fighting styles (18c, 18d), the six roles (18f) and the three armor branches (20a-3) have a skill at each (the tables in
  *Skills*); the backgrounds' and the races' sit at tiers 1, 3 and 5 (levels 2, 4 and 6). The tree shows only the tiers that hold a skill (hover a column's level for its tier), and its
  window is wider than the sheet's, a skill's name on up to two lines. **Only the level gates a
  skill**: none needs the one before it. Weapon branches work only while wielding that type of weapon (the two-handed
  branch with any two-handed melee weapon; bows and crossbows take two hands too but work only their own branches), the fighting styles by what both hands hold, armor branches only in that armor, and the role,
  background and race branches always. Some skills raise a stat once (Sturdy: +10 Health). Each background has three branches that fit it (marked ◆), and the tree says which
  branches the gear in use turns on. Skills that the current gear switches off are greyed out.
  Each branch has a **painted icon** before its name (step 14a); hovering a skill shows the icon beside what it
  does, and the panel under the tree shows it large. Every skill has a picture of its own (2026-12-20, 16 sheets from
  `art_source/gemini/skill_pictures_*_prompts.md`); one without would show its branch's, marked with its tier (I to
  VIII). The battle actions (Shield Wall, War Cry, Aimed shot, Shield bash, and, since sheet
  E, the Roundhouse) have their own, also on their buttons in battle and in those buttons'
  tooltips. (The Techniques branch went with step 17a: its abilities came to the gear, and whoever had learned one
  got the skill point back when the save loaded.) The other actions name their pictures too (`GameData.ACTIONS`,
  "icon"), all painted since 2026-12-12 (`art_source/gemini/action_icons_prompts.md`): the sixteen of steps 18b to 18e are
  whole little scenes, and so are sheet E's sixteen (2026-12-16): the beasts' Bite, Gore, Spit, Hamstring, Drag down, Web,
  Blinding spit and Bowl over, the Throw, the Bag, the Roundhouse, the Medium armor, Beast and Orc emblems, and Venom and
  Blood fury. Sheet C (2026-12-17) gives the Bows, Crossbows, Shield and steel and Two weapons branches their emblems,
  and sheet D the six actions of step 18g-2 their pictures (Cast the net, Dirt in the eyes, Set a snare, Bitter draught,
  Play dead, Wind rider), cut as whole scenes too.
- **Gear**: each mercenary has **nine slots**: **right hand** (the weapon), **left hand** (a shield, if the
  weapon is one-handed), **head**, **chest** (body armor), **legs**, **feet**, **hands**, an **accessory** and, since step 23h-1, a
  **usable item** (the quivers, below; its row's tooltip says what it is for). The armor points of
  every piece add up into a second layer of health that blows wear down (step 20a-1, below the weapons' table). Every piece but the accessories, weapons and shields
  too, has a **fatigue** (step 19b, it was *weight*): together they take that much off the wearer's **fatigue pool**
  (see *Endurance*). The gear no longer lowers Initiative.
- **Accessories**: a bone amulet (Resolve +10), a silver ring (Initiative +10) and a bronze medallion (Resolve
  +15, Initiative +5). The bonus counts in battle (turn order and every morale check) and shows on the sheet
  ("68 (+15 gear)") and in the item's line. The raider chief wears a bone amulet and the strongest warbands now
  and then a medallion (both can be looted); markets of towns and up sell them, rarely. The figure does not show
  them yet.
- **Legs and feet**: everyone is born in their people's basic pair, with no fatigue and no armor: wool trousers
  and leather boots for the free peoples, hide leggings and fur boots for orcs, patched trousers and foot wraps
  for goblins, grave rags and rotted boots for the undead. They can be taken off (the figure shows bare legs),
  but no market sells or buys them and they never drop as loot. Leather leggings, mail chausses and hobnailed
  boots are better, and the figure shows what is worn (humans in their own art; the other peoples in their basic
  pieces recoloured until theirs is made).
- **Bodies**: the body decides the slots. People have nine; centaurs have as many, a barding and hooves in place of the legs and feet (below); beasts
  (wolves, spiders) change nothing and keep their fangs as a natural weapon. An item can be made to fit only some
  bodies.
- **The centaurs' own slots** (step 45a, `docs/centaur_gear.md`; the owner: "they must have somewhat different slots than others"): **barding** and **hooves** (`GameData.is_centaur_gear`), which nobody else can wear, as they wear no legs nor boots.
  - **Barding**, one path of five grades, each piece worth a person's legs and feet of its grade together, in armor and weight, so the same kit gives a centaur the same Load and armor as anybody: **padded trapper** (Common, armor 27, fatigue 5, 80 gold), **boiled leather** (38, 9, 155), **mail trapper** (50, 13, 280), **plate**
    (74, 18, 550) and the Named **The Fordkeeper** (90, 16). Plate, the Named one too, takes **one of the Gallop's two free tiles**. Its armor is the body's, worn down after the chest's. In the same slot, **saddlebags** (armor 3, 60 gold): the bag holds 5 things instead of 3; without them, what no longer fits goes to the stash.
  - **Shoes**, kinds and not grades: the plain ones everybody is born in; **light** (90 gold: each tile 1 fatigue less), **spiked** (110: nothing pushes, drags or swings them round), **war shoes** (160: whoever their Trample pushes is off balance too).
  - **Sold where centaurs live** (`Town.lay_barding`): in every market of theirs padded trappers, saddlebags and two kinds of shoes; at their armourers and leatherworkers a piece or two by the settlement's wealth. A harness camp at work puts one or two better bardings in its settlement's market. In other cities and castles, one piece one time in
    five. All of it on top of the stock, never in the place of a piece for everybody. The Fordkeeper lies only in the hoards found by a company that has a centaur.
  - They show on the figure (step 45c), under the chest piece, whose skirt falls over them, standing, galloping and struck. **Measured**: eight centaurs in Professional gear carried a Load of 17 where people had 30; now 30. Against *Very strong* bandits (12 battles) they won 10 before and after, with 5.9 of 8 standing at the end instead of 4.7 (people: 11, 5.7).
- **Whose armor fits whom** (the owner, 2026-12-22; `GameData.fits_race`): body armor, helmets, legs and boots are cut for a
  body. The company wears the free peoples' own and **the undead's** (they were people once), but for the rotted grave
  wrappings and grave cap; **orcs' and goblins' armor fits only orcs and goblins** (far too big, far too small) and is loot to
  sell. Weapons, shields, gloves and accessories are for anyone, whoever made them. The piece's tooltip says who can wear it, the
  stash says why not in place of what it would replace, the market *Nobody in the company can wear it*. An old save with
  somebody in such a piece loads with it in the stash, as worn as it was, and a line in the log.
- **Shield**: adds to Defense and Ranged Def. and brings its actions in battle (Shield Wall and Shield shove; the
  small **buckler** the Shield bash and no wall: step 17c).
  **Two-handed** weapons (war spear, war axe, woodcutter's axe, greatsword and bows) do not allow a shield:
  wielding one sends the shield to the stash.
- **Stash**: whatever nobody is using. On the Company screen the slots are compact rows with their icons (empty
  ones greyed; a hover shows an item's numbers whole). *Equip* swaps the piece (the old one goes back to the
  stash) and *Remove* stores what is in any slot but the right hand.
- **Bag** (step 23h-1): everyone with a usable-item slot (people and centaurs) carries a bag of **3 items of any kind**
  besides what they wear (`GameData.BAG_SIZE`), each as worn as it was put in (`Combatant.bag`). On the Company screen the
  bag is one row under the gear, a button per item (its numbers on hover): *To bag* on a worn piece or a stash item puts it
  in; a click on a bag item opens a menu: *Wear* swaps it with what is worn in its slot (for nothing, outside a fight),
  *To the stash* takes it out. A two-handed weapon from the bag puts the shield (or the
  second weapon) in the bag too, so it needs a free place. In battle the **Bag** action (3 AP, 3 fatigue:
  `GameData.BAG_SWAP_AP`) opens a window with the bag's items and what each replaces: only a weapon, a shield or the usable
  item comes out in a fight (`GameData.BAG_BATTLE_SLOTS`; armor is greyed, its button says why); the stances drop and the
  picked attack goes back to the plain blow if it left with the weapon. The bag's items mend on the road and at the smith,
  go to the stash with one who leaves for good, and are not for sale until put back in the stash (the market says how
  many the bags hold). The battle sheet lists the bag; its line and the Company screen's explain it (`Glossary`, "bag").
- **Quivers** (step 23h-2): a bow shoots only with arrows, a crossbow only with bolts, in the usable-item slot
  (`GameData.AMMO_FOR_FAMILY`). A **quiver of arrows** holds 12 shots a battle, a **great quiver** 20, a **case of bolts**
  10, a **great bolt case** 16; every shot and Aimed shot takes one, a Rain of arrows 3 (`GameData.RAIN_ARROWS`). Out of
  them, or with none (or the wrong ones), the weapon's actions are greyed out and say why, the AI plans no shot, and the
  side panel's weapon line counts what is left ("arrows 8 / 12", or "no arrows", its tooltip saying where they come
  from); the quiver is full again after the battle (`BattleUnit.shots`). Every kit and recruit born with a bow or a
  crossbow carries the plain one (`Combatant.supply_ammo`), and so do the company's archers of an older save. Every market
  sells the plain ones, cities and castles the great ones too, outside the market's dice (`Town.refresh_market`); they
  are not loot. On the Company screen a bow or crossbow with nothing to shoot shows in red. Their icons are drawn in code
  (`PixelArt.quiver_image`) until they have art; the figures don't show them. The same slot may hold **an animal** instead (step 43a, *The company's animals*). Or one of the alchemist's
  **flasks** (step 42c, `GameData.flasks()`), good for one use: **Adder oil** (3 AP; blades and points in the hand: whoever they wound for the rest of the battle is poisoned for 3 turns), a **Smoke pot** (4 AP, thrown 4 tiles, over five tiles for two rounds: nobody sees or shoots into it, out of it or through it but from the next
  tile, and whoever stands in it strikes nobody who walks away), a **Fire pot** (4 AP, 4 tiles, five tiles: 6 to 11 Health off everybody there, friend or enemy, whatever their armor and never the last one; beasts test their nerve; the ground burns to the end of the next round, 4 to 7 for whoever ends a turn there), **Waking salts** (2 AP, a
  friend beside them or their own nose: awake, no longer reeling, blinded or frozen, 40 fatigue less). Fighters played by the AI leave them alone: they are the player's to spend. The AI steps off burning ground, and acid, at the end of its turn when nobody is at its side.
- **Thrown weapons** (step 23h-3, `"family": "thrown"`): held in the **left hand** (`GameData.item_slot`), beside the
  weapon in the right, by anyone (no skill; no shield then, and not beside a two-handed weapon). The **Throw** action
  looses one from where they stand, by Aim, for the weapon's AP, a few times a battle (`"throws"`); after the last the hand
  is empty (the weapon lies on the field, `BattleUnit.thrown_away`) and a spare can come out of the bag; at the battle's
  end they are picked up (back in the hand, else the bag, else the stash). A thrown weapon is not a second weapon: no
  follow-up, no two-weapons skills, and a second weapon rolled for a kit takes its place. Men's **javelin** (2 throws, 8-14,
  range 4) and **throwing axe** (2, 9-13, range 3) are sold; the orcs' **heavy javelin** and **throwing axe** are heavier
  (11-17, 12-16), the goblins' **darts** (4 throws, 4-8) and **throwing knives** (3, 5-9) lighter, their own make, loot only.
  Raiders (when they have no shield), deserters, orc tuskers and whelps, and goblin sneaks carry them, most with a spare in
  the bag (a kit's `"bag"`); the AI draws the spare when its hand is empty and no enemy is next to it. The side panel shows
  the throws left. Pictures borrowed from the nearest weapon until painted.
- **Loot**: besides gold, defeated enemies sometimes leave weapons, armor, helmets, shields, leggings and boots
  (never anyone's basic trousers or boots), and accessories. Stronger warbands carry and wear better grades (step 33g,
  *Warbands by step*), leggings and boots included, and leave them behind.
- **Market**: the stock changes every 3 days. It buys whatever you sell for half the price, except the basic
  trousers and boots (*Not wanted*). **Gear is dear to buy** (the owner's price pass, 2026-12-19): a market asks a
  weapon's, armor's, shield's or accessory's worth **times 3 (Common), 3.5 (Quality) or 4 (Professional and up)**
  (`GameData.BUY_MARKUP`, `Game.buy_price`; the tunic and the hood 3), still divided by the standing's factor, and still
  pays half the worth for what it buys; quivers, supplies and beasts of burden keep their price. So **looting is the way
  to arm a company** (stronger enemies for stronger gear), or selling loot and doing contracts until a piece can be bought:
  a Common sword costs 240 and resells for 40, a starting company's 350 gold buys one. The Buy button's tooltip says why. Weapons, armor and shields are stocked by their grade (`Town.MARKET_GRADES`,
  below; armor since step 33e): common markets sell Common ones only (step 42b),
  castles' quartermasters favour Quality and Professional, and the rest is the arms shops' (*The arms shops*, above); accessories now and then in towns, cities and castles, the better ones by quartermasters. **Heavy body armor is sold only in cities
  and castles** (step 35c, `Town.HEAVY_ARMOR_KINDS`), at any grade; its tooltip says so.
- **Armor is priced by what it gives** (step 35c, the owner, 2026-12-21): body armor, helmets, gloves, leg armor and boots
  have no price band by grade (weapons, shields and accessories keep theirs, below). Their worth goes by the points they
  hold, each dearer on a heavier piece, and by how little they tire; so at each grade light body armor costs less than
  medium, and medium than heavy (Quality: 90, 190 and 420), and gloves and boots cost far less than before. The smith asks a share
  of the worth, so heavy armor costs more to mend too. The Buy button's tooltip says where the worth comes from.
- **Weapon grades** (step 33a, `GameData.GRADES`): every weapon has one of five grades, **Common, Quality,
  Professional, Masterwork, Named**, each a clear step up. A weapon people make sits on a **path** (`GameData.WEAPON_PATHS`,
  one hand and two hands for each type; thrown weapons three grades), at its grade; the peoples' own weapons take theirs
  from their place on their own ladder (Common to Masterwork); the named pieces are Named. The summary names the grade
  ("sword (Professional)"), and the tooltip says which of the five it is, where it is sold and the next weapon up its
  path. Prices sit in bands: Common up to 90, Quality 110 to 200, Professional 250 to 400, Masterwork 450 to 750, Named
  1100 and up. Every path is full since 33c; shields and accessories have theirs since 33e, armor its path but no band (step 35c) (*Armor, shields and
  accessories on paths*, below).
- **Supplies** (step 30a, `Supplies`, `docs/supplies.md`): the company carries **food**, **tools** and **medicine**,
  counted in units (a unit of food feeds one person for a day), as things in the stash: a sack of grain (30 food,
  spoils in 40 days), bread and cheese (10, 5 days), salt pork and dried fish (20, 60 days), hardtack (25, 120 days),
  fresh meat (from the land, 3 days); a tool roll (10 tools), a smith's kit (25), scrap iron (5, from the field);
  bandages (10 medicine), herbs and salves (15, 30 days), a surgeon's chest (30). The **top bar** shows the three
  counters beside their icons (food in days, for the company and an escort's people; red under 2 days), the **Company
  screen** lists each one after the gear in the stash, with what is left and when it spoils. A new company sets out
  with a sack of grain, bread and cheese, two tool rolls and bandages (40 food, 20 tools, 10 medicine); difficulty
  settings will set it later. The **market** has a *Supplies* section: each kind of settlement sells its own (grain in
  villages and castles, salt pork in towns and cities, hardtack in cities and castles, tools everywhere, the surgeon's
  chest in cities and castles, dried fish and herbs where there is enough of them), as many as you want; a sacked one
  sells no food and asks double for the rest. The price is the worth times the level of what the thing is made of
  (*Wares*, next), divided by the standing; selling pays half, by the units left.
- **Attachments, wares and trade** (step 32a, `Trade`, `Attachments`, `docs/trade.md`, settled with the owner): around every
  settlement stand its **attachments** (a village and a castle one, a town two, a city three), drawn on the map on tiles of
  their own (hover one for what it is). Each makes one of eight **wares**: grain, meat, fish, herbs, cloth, hides, timber or
  iron. The **land** decides the ware (woodcutters by a forest, a mine by the hills, a fishery on the shore) and **who lives
  there and where** the variety: 56 in all, for each ware an ordinary one, two of certain regions and one for each people (the
  dwarves' *Deep forge*, the elves' *Old grove*, the winged's *High loom*, the centaurs' *Great herd*). No dice: the same map
  always has the same ones, and a world hardly repeats itself.
  - Every settlement has each ware at one of four **levels**, which the market shows in a line of words: **Plenty** (what is
    made of it costs x0.7), **Enough** (x1), **Short** (x1.35) or **None** (x1.8 for what you sell there; nothing made of it is
    for sale). Grain goes into bread, grain and hardtack; meat into salt pork and the mule; fish into dried fish; herbs into
    herbs and the surgeon's chest; cloth into bandages; timber into the cart; iron into the tools.
  - **The gear follows too, gently** (step 32d, `Trade.item_ware`): blades, axes, maces, mail, plate and helmets are iron; bows,
    crossbows, arrows, shields, spears and polearms timber; leather armor, gloves, leggings and boots hides; tunics, gambesons and
    hoods cloth; accessories follow none. Bought and sold at x0.9 with Plenty, x1.15 when Short, x1.25 with None; and a market
    stocks twice as often what is made of a ware it has plenty of, half as often what is short, never what there is none of
    (arrows and bolts are always on sale).
  - **The seasons change what is made** (step 32e, `Trade.SEASON_MADE`): farms give twice their usual in autumn, next to nothing in
    spring and nothing in winter; herds most in autumn, little in winter; fisheries little in winter and nothing where the land is
    snow-bound; herb gardens most in summer; weavers in spring, woodcutters in winter; mines about the same all year. Everybody's own
    gardens and coops feed them more than they eat in autumn and hardly at all in winter. So food costs about x1.2 its usual in
    winter and spring and x0.75 in autumn, dearer still where no cart comes. An attachment's tooltip says what the season does to it. The
    carts rest three days between trips in winter, and two caravan contracts in three wait for spring.
  - **Each people's own attachment has a gift** (step 32d, `Gifts`, told in its tooltip), 32 in all and no two alike, while it is
    neither burnt nor held: six **supplies sold nowhere else** (goat's cheese, dried hare, smoked trout that lifts the mood, fish by
    the basket, bear-grease salve, nails by the barrel) and fresh venison; bread, fish and herbs that keep longer or for good;
    grain fields that know no winter, or grain a quarter less; a cheaper mule and cart; a settlement never short of grain, or whole
    neighbourhoods never short of fish; cheaper cloth, mail, shields or arrows; a piece of light armor, a bow or metal armor a grade
    above the market's own; more spears; a Masterwork blade a season from Hard times on; a smith's or a surgeon's work at half price, even in a village;
    and the company's **kit**.
  - **The kit** (`Game.kit`): six things bought once, for good, for everybody, shown beside the load on the Company screen: the
    **felt tent** (no cold nights in winter camps, 15% faster healing in camp), **stone-wool wraps** (food keeps half as long again),
    the **lichen flask** (poison works half as long on the company), **bark-tanned soles** (5% faster march), **fur cloaks** (15%
    faster over snow) and **centaur harness** (the mule and the cart carry half as much again); 90 to 160 gold.
  - Behind the word is a store in days of the settlement's needs, up to 20 (Short from 1.5, Enough from 5, Plenty from 12).
    What a place does not make runs down to Short and stays there, as people make do with less. A **sack** leaves a place with no food and little of the rest.
  - The settlement's window lists what stands around it; its tooltip on the map says what it makes and, once visited, how it
    was supplied when the company was last there. A new campaign begins with a month of trade behind it.
- **Trade goods** (step 32f, `Goods`): fourteen things made for nothing but trade (salt, wine, mead, amber, furs, spices, incense,
  silverwork, dyed cloth, glass, walrus ivory, beeswax, tin, fine linen), each made in one or two regions and wanted in others (its
  tooltip says which). Villages sell one kind their region makes, towns two, cities four and one from elsewhere, a few loads of each,
  new every six days; castles sell none and want fine things. A load costs x0.7 its worth where it is made and x1.35 where it is wanted
  (three settlements in four of such a region), drifting a little every ten days; the market pays four fifths of its own price, never
  more than it asks, and a little less for each load more sold there lately. Loads weigh with the supplies: a use for the mule's and
  the cart's empty room.
- **Valuables** (step 32f): what the beaten leave besides coin, four things for each enemy, finer with the band's strength: a purse of
  rings or a bishop's ring from bandits, hacked silver or a chief's torque from orcs, shiny rubbish or a child-king's crown from
  goblins, grave goods from the undead, pelts, tusks, silk and gold dust from the beasts. They take the place of part of the gold (more
  than half of a pack's, a quarter or so of a band's), so a battle is worth about what it was. They sell for the same in any market;
  half as much again to those who work with them (pelts where hides are made, spider silk to weavers, venom to herb gardens). A
  **lord's stolen banner** sold in a noble house's settlement is worth 5 standing with the house; **grave goods** sold in a dwarf or
  elf settlement cost 3 with it. Now and then a band of robbers also has a load of trade goods, and hides and timber off a robbed
  cart come as loads to sell. The Company screen counts the goods beside the load.
- **The merchants' carts** (step 32b, `TradeCart`, `Trade`): a town has one and a city two, each with a merchant of its own and 2 or
  3 guards. They cross the map (10 tiles a day on open ground; the company makes 18) to the place, up to three days away, where a round
  trip does the most good, with up to three wares out and three back; the markets change **when a cart arrives**. They rest between
  trips, three days in winter and one in spring. Hover one for whose it is, where it goes and what it carries.
  - **Bandits, orcs and goblins rob them**: a band that sees one within 6 tiles runs it down (never near the walls) and is busy with it
    for **half a day**, *Under attack!* over the cart; the journal says so if the company is within 9 tiles. **Attack the band in
    that time** and the merchant and the guards fight beside the company. Win, and the cart goes on: the merchant, if alive, pays 40
    gold and 25 more for each strength of the band above Weak, and the standing rises by 4 with the cart's settlement and 2 with the
    one it trades with. Withdraw, and they take the load.
  - **If nobody comes**, the robbers win 40% of the time when Weak, 65% Medium, 90% Strong, always from Very strong on; or else the
    guards drive them off, one robber fewer. A robbed cart goes home empty, and the place it was meant for goes without. The band
    carries what it took: beat it later and its food, medicine and tools are yours, and its hides and timber to sell.
  - **The caravan contract's caravan** is one of the settlement's own carts (when one is at home): the journal says what it carries,
    which reaches the other market with it. If the contract is lost, so is the cart, and another is built in 10 days.
- **Trouble at the attachments** (step 32c, `Trade.trouble`): from day 8 on, bandits, orcs and goblins now and then go for what
  stands around a settlement (at most one trouble for each nine settlements at a time). On the map: smoke while it burns, charred
  when burnt, a red flag over the band that holds it; the tooltips and the settlement's window say it in words.
  - **Burnt**: they set fire to it for half a day; beat them in that time and it is saved. If not, it makes nothing for **10 days** and
    the settlement has hardly any of its ware left.
  - **Held**: a band of Medium strength or more may settle in for up to 20 days; it makes nothing, and what was in store is gone in days.
    Beat them and it works again at once. Saving or freeing one unasked is worth 3 standing with its settlement.
  - **Two contracts**, on the board on top of its usual work: **Drive them out** (the band that holds one, paid like a warband and a
    little more) and **Bring goods** (a load of what the settlement has none of, or now and then is short of: 30 units of grain, 20 of
    meat, fish, cloth or iron, 15 of herbs for a village, half as much again for a town, twice for a city; about two and a half times
    their worth and 90 gold, within 8 days). Any supplies made of the ware will do; they are handed over in the settlement's window,
    and its market has them at once.
  - **The news travels** (`Trade.news_at`): what happens within 9 tiles the journal tells at once; the rest is heard in settlements, a
    day later for every 15 tiles, for 15 days: told once in the journal, and repeated in the settlement's window while it holds.
- **Tools** (step 30c): the daily mending on the road and in camp (*Armor* below) spends them, a unit for every 10
  points mended (twice as many with a **Blacksmith** in the company), the smallest entries first (scrap iron before a
  tool roll). When they do not reach, each piece mends less; with none, nothing mends until the company buys more or
  pays a smith, and the journal says so once (and once when they run out).
- **Medicine** (step 30d): healing on the road and in camp spends it, a unit for every **10 Health** healed (the
  company's and an escort's people) and a unit for **each day of an injury** (`Supplies.MEDICINE_HEALTH`,
  `MEDICINE_INJURY_DAYS`); a **Herbalist** in the company makes it go twice as far (and still heals a quarter faster).
  With none, **wounds heal at half speed** and **injuries do not heal** on the road: only a night at the inn (which needs
  no medicine) or the surgeon heals them. The journal says so once when someone is left to heal without it, and when it
  runs out.
- **Carrying** (step 30e): every supply has a **weight** (a sack of grain 15, salt pork and fresh meat 10, dried fish
  and hardtack 6, bread and cheese 4; a tool roll 5, a smith's kit 15, scrap iron 5; bandages 1, herbs 2, a surgeon's
  chest 8), less as it empties; gear does not count. The company carries **15 for each member**, plus **40 with a pack
  mule** (villages and towns, 90 gold) and **120 with a cart and horse** (towns and cities, 220 gold), one of each at
  most, sold back for half in the market's Supplies section. **Over the limit the march slows** by as much as the load
  is over (10% over, 10% slower), down to half pace; the top bar shows the load (red over it, *Traveling, overloaded*),
  the Company screen too, with the beasts. The beasts **eat** after everyone (the mule 1 unit a night, the cart's horse
  2), counted in the food's days, and graze when there is none. On a **retreat** from a battle the cart is left behind
  half the time and the mule a quarter (a journal line). A new company of four sets out with 30 of its 60.
- **Living off the land** (step 30f-1): a **won battle** leaves some of what the enemy carried, by faction and their
  number (`Supplies.LOOT`): bandits bread, salt pork, bandages and scrap iron; orcs fresh meat and scrap iron; goblins
  scrap iron and herbs; boars fresh meat; the undead, wolves, spiders and ants nothing (a journal line: *Supplies
  taken*). Each **night in camp**, a **Hunter** or **Trapper** (two at most) brings 4 fresh meat in a forest, the hills or a swamp
  out of the desert, and the company **forages** 1 or 2 *roots and berries* (10 a whole one, wilting in 2 days) on grass
  or in a forest of a temperate land; nothing in snow or sand. The camp button's and the camp's tooltips say what the
  land brings there.
- **Eating and hunger** (step 30b): each **midnight** everyone eats a unit of food, the company first (in its order),
  then an escort's people: a kind after another, the soonest to spoil first, so a stash of several kinds gives
  **variety** by itself. Those who ate have their mood moved each night by the kinds eaten over the last three nights:
  one kind -3, two nothing, three +1, four +2, five or more +3. Food is good through its day and **spoils** at the
  midnight after (thrown out, a journal line). The journal warns once under two days of food and once when it is gone.
  **Hunger is harsh**: a night without food drops the mood by 20 (as a missed payday), and the hungry do not heal; from
  the 2nd night they come to battle with 30% of their fatigue pool spent; from the 4th they lose 10% of full health each
  night (never below 1); from the 7th, one at 1 health dies in the night one time in four (their gear goes to the
  stash, the others grieve as for one fallen) and one Ready to quit deserts with no event to keep them. One meal ends
  it. The Company screen shows *Hungry: N nights* beside the mood (its tooltip: every stage); the food counter's tooltip
  the kinds eaten lately and who is hungry.

| Path | Common | Quality | Professional | Masterwork | Named |
|---|---|---|---|---|---|
| Light body armor | Padded gambeson (18, fatigue 2; 40) | Leather cuirass (36, fatigue 6; 90) | Boiled leather jack (54, fatigue 7; 190) | Duellist's brigandine (72, fatigue 8; 330) | The Red Jack (90, fatigue 7; 1100) |
| Medium body armor | Ring jerkin (42, fatigue 8; 100) | Scale coat (60, fatigue 9; 190) | Chainmail (84, fatigue 12; 330) | Riveted mail (108, fatigue 13; 540) | The Gilded Hauberk (132, fatigue 11; 1400) |
| Heavy body armor | Old breastplate (90, fatigue 18; 240) | Coat of plates (120, fatigue 20; 420) | Plate cuirass (165, fatigue 24; 720) | Knight's plate (210, fatigue 28; 1150) | The Iron Saint (246, fatigue 26; 2400) |
| Open helmet | Iron helmet (24, fatigue 3; 70) | Kettle hat (33, fatigue 4; 130) | Sallet (42, fatigue 5; 230) | Barbute (52, fatigue 6; 380) | The Bellman's Kettle (62, fatigue 5; 1100) |
| Closed helmet (-10 to hit with shots and throws, -5 Masterwork and Named) | Spangenhelm (33, fatigue 5; 90) | Closed helmet (45, fatigue 6; 190) | Bascinet (56, fatigue 7; 330) | Great helm (66, fatigue 9; 560) | The Houndskull (78, fatigue 8; 1300) |
| Hands (gloves, step 33e) | Leather gloves (9, fatigue 1; 30) | Riveted gloves (13, fatigue 2; 65) | Mail mittens (17, fatigue 3; 120) | Plate gauntlets (22, fatigue 4; 210) | The Saint's Hands (28, fatigue 3; 1100) |
| Legs | Leather leggings (15, fatigue 2; 45) | Splinted leggings (22, fatigue 5; 90) | Mail chausses (30, fatigue 8; 170) | Plate greaves (48, fatigue 12; 360) | The Marcher's Greaves (58, fatigue 11; 1100) |
| Feet | Hobnailed boots (12, fatigue 3; 35) | Iron-toed boots (16, fatigue 4; 65) | Splinted boots (20, fatigue 5; 110) | Sabatons (26, fatigue 6; 190) | The Long Road (32, fatigue 5; 1100) |
| Buckler (Shield bash, no wall) | Buckler (+5 / +5, fatigue 3; 50) | Steel buckler (+7 / +6, fatigue 3; 140) | Spiked buckler (+9 / +7, fatigue 4; 290) | Duellist's buckler (+11 / +9, fatigue 4; 520) | The Master's Buckler (+13 / +11, fatigue 3; 1100) |
| Round shield | Wooden shield (+10 / +10, fatigue 6; 60) | Iron-rimmed shield (+12 / +13, fatigue 8; 140) | Reinforced shield (+15 / +20, fatigue 12; 250) | Bossed war shield (+18 / +23, fatigue 12; 520) | The Sea-King's Board (+20 / +26, fatigue 11; 1150) |
| Heater | Board heater (+11 / +11, fatigue 6; 70) | Painted heater (+14 / +14, fatigue 7; 170) | Heater shield (+17 / +18, fatigue 9; 400) | Knight's heater (+20 / +21, fatigue 9; 560) | The Last Blazon (+23 / +24, fatigue 8; 1200) |
| Tower shield | Wicker pavise (+12 / +17, fatigue 13; 80) | Boarded pavise (+15 / +23, fatigue 14; 180) | Iron-faced pavise (+18 / +27, fatigue 16; 360) | Tower shield (+20 / +32, fatigue 18; 520) | The Doorward (+22 / +34, fatigue 15; 1300) |
| Amulet | Bone amulet (Resolve +10; 90) | Saint's pendant (Resolve +14; 160) | Oathstone (Resolve +18; 300) | Iron torc (Resolve +22; 460) | The Widow's Locket (Resolve +28; 1100) |
| Ring | Copper ring (Initiative +6; 60) | Silver ring (Initiative +10; 160) | Falconer's ring (Initiative +13; 300) | Gilded ring (Initiative +15, Resolve +5; 460) | Ring of the Drowned Queen (Initiative +20, Resolve +5; 1100) |
| Medallion | Tin medal (Resolve +5, Initiative +3; 70) | Silver medal (Resolve +8, Initiative +4; 170) | Bronze medallion (Resolve +15, Initiative +5; 280) | Gilded medallion (Resolve +18, Initiative +8; 500) | The Captain's Star (Resolve +22, Initiative +10; 1150) |

Step 33c: every path has a weapon at every grade, the Common's damage times 1.25, 1.55, 1.95 and 2.3 up the grades
(thrown weapons three grades); "p" is pierce. The AP: daggers 3, swords, cleavers, one-handed spears and blunt weapons 4, two-handed spears,
axes, flails, polearms and bows 5, two-handed swords, axes, cleavers, blunt weapons and flails and crossbows 6. Prices:
Common up to 90, Quality 170 (war spear 190, war axe and war maul 200, war hammer 120), Professional 340 (the old ones
kept), Masterwork 620 (the old ones kept), Named 1100 to 1300. The new weapons borrow pictures, tinted by grade (iron,
plain, steel, fine, gilded), until painted; the figures swing their type's clip (two-handed flails the war axe's).

**The late game's gear** (step 23b, `"late"` on the item): the Masterwork weapons above and the Masterwork armor, shields
and accessories (step 33e: the late flag goes with the grade, so the boiled leather jack and the heater shield are
Professional, no longer late). It is sold **from Hard times on** only, by castles' quartermasters and by the arms shops of rich settlements (step 42b), never in
villages (`Town.late_gear_sold`), and more often in Dark times. Enemies wear it only in the **deadly and legendary
warbands**: the gear upgrades (`GameData.UPGRADES`) go one step further (broadsword → knight's sword, war spear → partisan,
war axe → Dane axe, longbow → war bow, crossbow → arbalest, hammer → morning star, dagger → rondel dagger, war maul → knight's maul (and the mallet → war maul before it),
plate cuirass → knight's plate, closed helmet → great helm, mail chausses → plate greaves,
hobnailed boots → sabatons, mail mittens → plate gauntlets; 33e: armor climbs only its own path), but only at an upgrade chance of 75% or more
(`Combatant.LATE_UPGRADE_MIN`), and a legendary warband's gear may take two steps. The item's tooltip says where it is
found. The pictures are borrowed until they have their own: the common weapon in bright steel (`"art_tint": "fine"`), the
armor recoloured as plate; the heater and the tower shield are drawn in code (`Paperdoll._heater_or_tower_image`).

**Named pieces** (step 23c, `"unique"` on the item, with a `"story"`): twenty-four pieces of one of a kind (thirteen from step 23c,
eleven more weapons from step 33c: The Bridge-Warden, The Last Boar, Grandmother's Axe, Treefall, The Butcher of Veyle,
Red Harvest, The Ferry Hook, The Bishop's Rod, Anvil-Song, The Penitent, Threshing Day), each found **once in
a campaign** (`Game.found_uniques`, saved since version 45): Mercy of Saint Ilse (sword), The Toll-taker (two-handed axe),
The Long Answer (two-handed spear), Heron's Neck (bow, 2-8 tiles), Bell of the Barrow (mace, pierce 3), The Last Word
(dagger, +20 to hit, pierce 3), The Magistrate (crossbow), The Gilded Hauberk (medium, 44), The Iron Saint (heavy, 82),
the Crown-helm of Hrafn (26), The Doorward (a tower shield, +22 / +34), the Tusk of the First Chief (Resolve +25,
Initiative +5) and the Ring of the Drowned Queen (Initiative +20, Resolve +5). No market sells them. They turn up in the
**hoard of a deadly or legendary lair** when it is destroyed (one each, "In the lair's hoard: ..."), and on the **chief of
a deadly or legendary warband** (`Game.CHIEF_UNIQUE_CHANCE`, half the time; a slot that suits the chief: a bow only for a
bowman, a shield only beside a one-handed weapon), who **always leaves it behind** when beaten. They come whole, never
worn; their tooltip tells their story. A piece the company holds or has found never turns up again. Pictures: the
masterwork's, **gilded** (`"art_tint": "gilded"`).

(Step 20a-1 raised every weapon's damage by a tenth, to keep the battles short with armor that wears down.)
The **war axe and the flail split shields**: against them, the target's shield (and shield wall) does not count.
The dagger strikes three times a turn standing still.

**Armor that wears down** (step 20a-1; `docs/fatigue_and_injuries.md`): armor is a **second layer of health**. Each
piece has **armor points**, added up (with a beast's hide and skills such as Thick skin, Hardy and Iron hide). While
the armor has points, a blow is split: the weapon's **through** share lands on Health, and the rest **wears the
armor**, times the weapon's **vs. armor**; if that breaks the armor, what it could not hold lands on Health whole.
With no armor left, blows land whole. **Armor that holds** (step 33b-1, `GameData.ARMOR_CONDITIONS`,
`docs/cleaver_and_flail_skills.md`): each layer (the body's, the head's) has a **condition** by its points left of its
points whole (so armor left unmended starts a fight worn): **Whole** from 80%, **Scuffed** from 60%, **Worn** from 40%,
**Battered** from 20%, **Broken** below. Each **seals** off part of the through share, 60%, 45%, 30%, 15% and nothing:
only what is past the seal reaches Health (a mace's 30% gets through nothing until the armor is battered, then 15%),
and everything else wears the armor. So the armored take punishment before blows find flesh. The odds name the
target's condition, the armor's tooltip tells each layer's and what it lets through. **Every armor point was tripled**
with it (the owner, 2026-12-18): a gambeson 18, chainmail 84, plate 165, an iron helmet 24, a wolf's hide 24, Thick hide
+18; a point of mending is a point of a weapon's or shield's durability or 3 of armor (`GameData.ARMOR_SCALE`), so a piece
mends in the same days and tools as before; saves before version 55 have their armor wear tripled too. By weapon type (`GameData.WEAPON_ARMOR`; each point of *pierce* lets 5% more
through: the war hammer and spiked club 1, the flanged mace and crossbow 2, Point blank with Into the breastplate 2):

| Weapon type | Through | vs. armor |
|---|---|---|
| Sword | 20% | 1.0 |
| Spear | 25% | 1.0 |
| Axe | 15% | 1.3 |
| Blunt (club, hammer, maces) | 30% | 1.3 |
| Cleaver (step 33b-2) | 15% | 1.1 |
| Flail (step 33b-2; every flail ignores shields) | 30% | 1.3 |
| Polearm (step 33b-2) | 20% | 1.2 |
| Dagger | 20% (40% before step 33b-1) | 0.6 |
| Bow | 15% | 0.8 |
| Crossbow | 35% | 1.0 |
| Fangs and bites | 15% | 0.8 |

Find the gap goes all through and wears nothing, at -20 to hit (step 33b-1; it did half the damage); the Shield bash's
2-5 lands whatever the armor. Dent the plate wears 12 points more a blunt hit; Scar tissue gives back 9 points a hit, up to
27 a battle. The armor lost in a battle
**stays off the pieces** (the body's layer: the body armor first, then the legs and the feet; the head's: the helmet) until mended: **3 points of mending a day** for
each worn piece on the road, **8 in camp** (a point of mending is 3 of armor), spending **tools** (step 30c: a unit for every 10 points mended, 20 with a
Blacksmith in the company; fewer tools mend less, none mend nothing), and all at once by a **smith** in towns and cities, for half of each
piece's price for all of its points (the *Smith*'s page of the settlement window). The stash keeps each worn copy's wear
(`Game.stash_wear`), the gear rows and the stash say "worn: 16 of 28 armor left", a worn piece sells for less (a fifth
of its price at least, the rest by what it has left), and **loot comes worn** (20-70% of its points gone). A beast's
hide and the skills' points come back whole for every battle.

**Head hits and damage kinds** (step 20b). Armor has **two layers**: the **head** (the helmet's points) and the **body**
(everything else: body armor, legs, feet, hands (step 33e), a beast's hide, the skills' and traits' points). A hit lands on the **head 20%**
of the time in melee and **15%** for a shot (`GameData.HEAD_HIT_MELEE`, `HEAD_HIT_RANGED`), **40%** for the Headsman's cut
(its `"head_hit"`); beasts and the cargo wagon have no head to hit. A head hit does **a quarter more** (`HEAD_DAMAGE`) and
meets the helmet alone: with no helmet, or the helmet gone, it lands whole, while the body's layer still holds. "Head!"
floats over the fighter and the log says "hits X on the head". Every weapon **cuts** (swords, axes), **pierces** (spears,
daggers, bows, crossbows, fangs) or **crushes** (blunt weapons, the warg's jaws, the Shield bash) (`GameData.WEAPON_KINDS`;
a weapon's own `"kind"` wins): its summary says which. The kind picks the injuries of step 20c; how a weapon meets armor
stays its own through and vs. armor. *Rings that turn* takes every cut; *Spread the blow* keeps 1 point on the layer struck
and puts the rest of the wear on the other one.

**Weapons and shields wear too** (step 20a-2). Every weapon has a **durability** by its type (sword 60, spear and axe 50, blunt
70, dagger 40, bow 50, crossbow 60; two-handed ones 20 more; natural weapons never wear) and every shield its own (buckler 20,
wooden 30, reinforced 50). Each attack wears the weapon 1, and 1 more on armor still there (2 on a heavy Load, by its
strength: step 35a); each blow that
misses a shield's bearer wears the shield 1 (2 behind a Shield Wall). A **weapon worn out** does 25% less damage until mended
(the battle panel says so); a **shield worn out breaks** and is gone, its wall with it, in the middle of a fight too (the owner's
rule). They mend like armor (3 points of mending a day on the road, 8 in camp, the smith), the gear rows say "durability 23 of 60" with a tooltip
on what wears it, loot comes worn and a worn one sells for less (`GameData.item_points`, `Combatant.wear_gear`).

**Armor, shields and accessories on paths** (step 33e, `GameData.ARMOR_PATHS`, `docs/armor_paths.md`): the weapons' five
grades for everything worn (and price bands for shields and accessories; armor has none since step 35c), a path for each kind, each grade a clear step up (more armor, defense or
bonus). Body armor by weight: the next grade of a weight always beats the one below, and the **heavy path costs more
fatigue** (the owner: it keeps its armor and is more tiring to wear). **Closed helmets** (`"closed"`) give more armor but
cost their wearer **-10 to hit with every shot and throw** (-5 for a Masterwork or Named one: a better visor;
`GameData.helm_ranged_hit`; the hit chance's breakdown says so); their cost in sight comes with step 34's fog of war.
**Gloves and gauntlets** have a slot of their own (**Hands**, step 33e, save version 56), their armor counted with the
body's as the legs' and feet's is, worn down after the legs and feet; drawn as an icon until 33f's art, not yet on the
figures. The thick tunic and the hood stay below Common, as clothes, with the basic trousers and boots (no grade). **Every
path is full** since step 33f: 38 new pieces, ten of them Named with their stories (the Red Jack, the Bellman's Kettle,
the Houndskull, the Marcher's Greaves, the Long Road, the Master's Buckler, the Sea-King's Board, the Last Blazon, the
Widow's Locket, the Captain's Star); `UPGRADES` climb every path Common to Masterwork. The shields, gloves and accessories
have their own painted pictures (step 33f-2, Gemini, `art_source/gemini/armor_prompts.md`): every shield is held and shown
as its own (`"picture"`, `Paperdoll.shield_picture`), the peoples' shields as their kind's; the rest is borrowed until
painted: body armor, legs and feet wear the nearest piece's layers (`"art_as"`), helmets their kind's look, and a glove
shows on the figure only once its PixelLab layer is made. Each piece is in the table as name (armor or defense / ranged, fatigue; price):

| Path | Common | Quality | Professional | Masterwork | Named |
|---|---|---|---|---|---|
| Light body armor | Padded gambeson (18, fatigue 2; 40) | Leather cuirass (36, fatigue 6; 90) | Boiled leather jack (54, fatigue 7; 190) | *to make (33f)* | *to make (33f)* |
| Medium body armor | *to make (33f)* | Scale coat (60, fatigue 9; 190) | Chainmail (84, fatigue 12; 330) | Riveted mail (108, fatigue 13; 540) | The Gilded Hauberk (132, fatigue 11; 1400) |
| Heavy body armor | *to make (33f)* | Coat of plates (120, fatigue 20; 420) | Plate cuirass (165, fatigue 24; 720) | Knight's plate (210, fatigue 28; 1150) | The Iron Saint (246, fatigue 26; 2400) |
| Open helmet | Iron helmet (24, fatigue 3; 70) | Kettle hat (33, fatigue 4; 130) | *to make (33f)* | *to make (33f)* | *to make (33f)* |
| Closed helmet (-10 to hit with shots and throws, -5 Masterwork and Named) | *to make (33f)* | Closed helmet (45, fatigue 6; 190) | *to make (33f)* | Great helm (66, fatigue 9; 560) | *to make (33f)* |
| Hands (gloves, step 33e) | Leather gloves (9, fatigue 1; 30) | Riveted gloves (13, fatigue 2; 65) | Mail mittens (17, fatigue 3; 120) | Plate gauntlets (22, fatigue 4; 210) | The Saint's Hands (28, fatigue 3; 1100) |
| Legs | Leather leggings (15, fatigue 2; 45) | *to make (33f)* | Mail chausses (30, fatigue 8; 170) | Plate greaves (48, fatigue 12; 360) | *to make (33f)* |
| Feet | Hobnailed boots (12, fatigue 3; 35) | *to make (33f)* | *to make (33f)* | Sabatons (26, fatigue 6; 190) | *to make (33f)* |
| Buckler (Shield bash, no wall) | Buckler (+5 / +5, fatigue 3; 50) | *to make (33f)* | *to make (33f)* | *to make (33f)* | *to make (33f)* |
| Round shield | Wooden shield (+10 / +10, fatigue 6; 60) | *to make (33f)* | Reinforced shield (+15 / +20, fatigue 12; 250) | *to make (33f)* | *to make (33f)* |
| Heater | *to make (33f)* | *to make (33f)* | Heater shield (+17 / +18, fatigue 9; 400) | *to make (33f)* | *to make (33f)* |
| Tower shield | *to make (33f)* | *to make (33f)* | *to make (33f)* | Tower shield (+20 / +32, fatigue 18; 520) | The Doorward (+22 / +34, fatigue 15; 1300) |
| Amulet | Bone amulet (Resolve +10; 90) | *to make (33f)* | *to make (33f)* | Iron torc (Resolve +22; 460) | *to make (33f)* |
| Ring | *to make (33f)* | Silver ring (Initiative +10; 160) | *to make (33f)* | Gilded ring (Initiative +15, Resolve +5; 460) | Ring of the Drowned Queen (Initiative +20, Resolve +5; 1100) |
| Medallion | *to make (33f)* | *to make (33f)* | Bronze medallion (Resolve +15, Initiative +5; 280) | *to make (33f)* | *to make (33f)* |

The peoples' own armor, helmets and shields keep their four grades by their ladder (Common to Masterwork), their named
pieces Named (the Crown-helm of Hrafn, the Tusk of the First Chief). A Named piece is never sold.

#### Skills

**The weapon branches** (step 18b): one per weapon type, for its one- and two-handed weapons alike, with a skill at each of
the eight tiers, in one rhythm: the plain blow surer, less fatigue, the weapon's own action better, every blow surer, that
action better again, **the third action**, the plain blow stronger, and a mastery. The numbers are first guesses (18h
balances them).

| Level | Swords | Spears | Axes | Maces and hammers |
|---|---|---|---|---|
| 2 | Sword drills: Slash +5 to hit | Spear drills: Thrust +5 to hit | Axe drills: Chop and Downward strike +5 to hit | Mace drills: Bash +5 to hit |
| 3 | Loose wrist: 2 fatigue less an attack | Steady shaft: 2 less | Let the weight work: 3 less | Falling weight: 3 less |
| 4 | Quick guard: Parry and Headsman's cut 1 AP less | Heel on the shaft: Levelled spear and Sweep 1 AP less | Crooked bite: Hook shield and Roundhouse +10 to hit | Bell-ringer: Ring the helm 1 AP less |
| 5 | True edge: +5 to hit, every attack | Eye for distance: the same | Feller's eye: the same | Heavy hand: the same |
| 6 | The whole blade: Parry 5% more, arrows too; Headsman's cut +10 to hit | Keep at bay: free attacks +15 to hit; a Sweep takes 1 AP more | Hew: Hook shield and Roundhouse every turn; shields defend half against the axe | Long echo: Ring the helm takes 1 AP more, waits 1 turn less |
| 7 | **Answering steel** | **Stake down** | **Make kindling** | **Break their nerve** |
| 9 | Quick blade: attacks cost 1 AP less | Driven point: Thrust +3 damage | Deep bite: Chop and Downward strike +3 damage | Bruiser: Bash +3 damage |
| 11 | Sword song: each hit +5 Defense until the next turn, up to +15; Answering steel answers every miss | Hedge of points: the first to step into reach between turns is struck, with no stance; Stake down waits 1 turn less | Carry through: once a turn, a blow that fells someone is a free attack on another next to them | Dent the plate: each hit wears the target's armor 4 points more |

| Level | Daggers | Bows | Crossbows |
|---|---|---|---|
| 2 | Knife drills: Stab +5 to hit | Bow drills: the plain shot +5 to hit | Crossbow drills: the same |
| 3 | Light hand: 2 fatigue less an attack | Easy draw: 2 less | Steady crank: 2 less |
| 4 | Seam-finder: Find the gap +10 to hit | Held string: Aimed shot 1 AP less | Near enough: Point blank at 3 tiles too |
| 5 | Close work: +5 to hit, every attack | Deadeye: the same | Rested stock: the same |
| 6 | Between the plates: Find the gap -10 to hit instead of -20, every turn | Arcing shot: people in the way don't hinder; Aimed shot +5 to hit | Into the breastplate: Point blank a quarter more damage, 10% more of it through the armor |
| 7 | **Last kindness** | **Rain of arrows** | **Bolt through** |
| 9 | Quick stab: attacks cost 1 AP less | Soft marks: +3 damage with a bow, armor or not (step 20a-3) | Heavy bolts: bolts let 15% more through armor (step 20a-3) |
| 11 | Knife and smoke: after a hit, nobody next to them gets a free attack until their next turn; Last kindness doubles below half Health | Eagle eye: +1 range, half the distance penalty; the Rain spares friends | Dug in: +15 to hit without having moved; Bolt through goes on to a third |

**Cleavers, flails and polearms** (step 33b-2, `docs/cleaver_and_flail_skills.md`): three weapon types of their own, each
with its branch. The **cleaver** (the cleaver and the orcs' cleavers and great cleavers) chops (`Chop`, and **Open the
wound**) and opens **grievous wounds**: a blow that puts at least 6 Health into flesh bleeds as the wolves' bites do
(`Battle.grievous_min`, `open_grievous`; whole armor keeps it off the flesh). The **flail** keeps Bash and Ring the helm,
and every flail ignores shields. The **polearm** (the goblins' pole-cleavers, glaives and hooks, reach 2) has the
**Strike** and **Pull down**. Their third actions: **Hack away** (two chops, each 10% less sure; the second at another
enemy if the first falls), **Whirl** (a stance: every enemy who steps next to them draws a free blow, 15% less sure;
`Battle.whirl_threats`), **Cleave the helm** (2 AP more, lands on the head 60% of the time). The skill tree's version went
up (11): everyone's skill points come back.

| Level | Cleavers | Flails | Polearms |
|---|---|---|---|
| 2 | Butcher's hand: Chop +5 to hit | Flail drills: Bash +5 to hit | Pole drills: Strike +5 to hit |
| 3 | Swing from the shoulder: 2 fatigue less | Keep it moving: 3 less | Hands apart: 2 less |
| 4 | Find the meat: Open the wound 1 AP less, only -5 | Short chain: Ring the helm 1 AP less | Crook of the blade: Pull down +10 to hit |
| 5 | Steady chopping: +5 to hit, every attack | Feel the swing: the same | Second rank: the same |
| 6 | Let it run: grievous from 4 Health, a turn longer; Open the wound every turn | Wrap the weapon: Ring the helm wraps the weapon (-15 to hit until its next turn's end), 1 turn sooner | Off the horse: Pull down 1 AP more lost, 1 turn sooner |
| 7 | **Hack away** | **Whirl** | **Cleave the helm** |
| 9 | Heavy spine: +3 damage with the Chop | Iron head: +3 with the Bash | Weight of the head: +3 with the Strike |
| 11 | The butcher's block: a quarter more damage to the bleeding; Hack away 1 turn sooner | Never still: whirling after every flail attack, the free blows only -5 | Hedge and hook: once between turns, the first to step into reach is pulled down; Cleave the helm 1 turn sooner |

A skill betters a single action through its `"acts"` (`Combatant.act_mod`; `"plain"`: the weapon's own blow, its free
attacks too), or everything its branch works for through its `"mods"` (`Combatant.skill_mod`). The old armor-ignoring
weapon skills (Impale, Armor breaker, Find the gap) are gone: armor is now the business of Find the gap, Point blank,
Heavy bolts and Dent the plate.

**The fighting styles** (step 18c): four ways to fill both hands, for any weapon type, eight tiers each (first guesses too).
A one-handed fighter chooses: a shield as a wall (*Shields*), a shield as a second weapon (*Shield and steel*), both at
once, or no shield at all (*Free hand*, the old Duelist role).

| Level | Shields (with a shield) | Shield and steel (with a shield) | Two-handed (melee) | Free hand (one-handed melee, no shield) |
|---|---|---|---|---|
| 2 | Shieldbearer: the shield defends half again as much | Over the rim: the plain blow +5 to hit | Firm grip: the plain blow +5 to hit | Clean line: the plain blow +5 to hit |
| 3 | Strapped tight: Shield Wall, Shove and Bash 3 fatigue less | Used to the weight: 2 fatigue less an attack | Hips, not arms: 4 less | Nothing to carry: 2 less |
| 4 | Quick to the wall: Shield Wall 2 AP less | Board first: after a Shove or Bash that hits, +10 to hit until the next turn | Long swing: Headsman's cut, Roundhouse and Sweep +10 to hit | Measured stance: +5 Defense and Ranged Def., +10 Initiative |
| 5 | Steady wall: Shield Wall +10 | Rim and edge: +5 to hit, every attack, the shield's too | Sweeping blows: +2 damage | One at a time: with exactly one enemy beside, +10 Defense and +5 to hit |
| 6 | Shieldmate: allies next to them +5 Defense | Both hands busy: Shield Wall, Shove and Bash 1 AP less | No second thoughts: those three wait 1 turn less | Precise strikes: +2 damage |
| 7 | Room behind it: the Wall gives allies next to them +10 Defense and Ranged Def. | Rim to the teeth: once a turn, a plain blow that hits is followed by the shield, 2-5 damage whatever the armor | Room to swing: those three also push one tile back | **By the collar** (action) |
| 9 | Shoulder behind it: Shove and Bash +15 to hit, and a hit costs 2 AP | Full arm: the plain blow +3 damage | Crushing force: every hit costs the target 1 AP | **False blow** (action) |
| 11 | The wall pushes back: an enemy whose blow misses the Wall goes one tile back | The wall stands: the Wall stays up for its fatigue each turn, until they move | Two at a swing: the plain blow goes on into an enemy beside the first, at 10% less | Reads the arm: each miss against them +10 to hit until the end of their next turn, up to +30 |

**Two weapons** (step 18d, the fifth style) is the only way a weapon goes in the left hand: any one-handed melee weapon, for
whoever knows any skill of the branch. In the Company screen the stash then shows a *Left hand* button beside *Equip*. The
left weapon's actions (its third action too) join the battle bar after the right's, each at its own weapon's AP, fatigue,
damage and reach, with the skills of its own weapon type; two weapons of one type share their actions, at the right hand's
numbers. Only the right hand's plain blow walks to its target first. Both weapons weigh on the fatigue pool, and there is no
shield.

| Level | Two weapons |
|---|---|
| 2 | One in each hand: the plain blow of either +5 to hit |
| 3 | The other hand follows: after an attack with one weapon the other strikes the same enemy for free, if it reaches, for 30% of its damage (after armor) |
| 4 | Crossed steel: +10 Defense |
| 5 | Even load: 3 fatigue less an attack |
| 6 | No lesser hand: the free blow does 50% |
| 7 | Eyes on both sides: the second enemy beside them gives no surrounding bonus, only a third |
| 9 | Both arms: +2 damage |
| 11 | **Whirl of steel** (action): both weapons at every enemy next to them |

**The roles** (step 18f): six ways to be useful whatever the hands hold, always working, eight tiers each (first guesses too). No
two of their skills do the same thing. The skills in bold open an **action** (step 18e; the table of actions, *Battle*).

| Level | Vanguard: holds the enemy | Skirmisher: hits where it hurts, and gone | Veteran: experience and nerve |
|---|---|---|---|
| 2 | Sturdy: +10 max Health | Fleet-footed: free attacks against them −25 to hit | Quick learner: +20% XP |
| 3 | A wall of one: +3 Defense for each enemy beside them after the first, up to +9 | Running start: melee blows +10 to hit after moving 2 tiles in the turn | Up before dawn: +30 Initiative in the first round |
| 4 | Sentinel: their free attacks that hit cost the target 2 AP on its next turn | Flanker: +10 to hit in melee if an ally is already next to the target | Heart of oak: +10 Resolve, never flees |
| 5 | **Trade places** | Pick off the straggler: +3 damage against an enemy with nobody of its side beside it | Has their measure: each attack on the same enemy +5 to hit, up to +15, for the battle |
| 6 | Brute force: melee blows +1 damage for each enemy beside them, up to +3 | Mercy stroke: +30% damage below half Health | **War Cry** |
| 7 | **Call them out** | In and out: once a turn, after a hit in melee, the next tile is free | Nothing wasted: an attack that hits nobody gives half its fatigue back |
| 9 | Rides the blow: the first weapon's hit on them between two of their turns does a third less | First blood: +4 damage against full Health | Practised arm: the weapon never does less than the middle of its damage |
| 11 | Nobody gets past: once between their turns, an enemy that steps away is stopped even by a miss | Nobody saw a thing: a kill readies every action and gives no free attacks on them until their next turn | They know the name: those near an enemy they bring down roll their morale at 30 less |

| Level | Survivor: lives through it | Leadership: what those beside them do | On the move |
|---|---|---|---|
| 2 | Hardy: +24 armor points, 5 more fatigue back a turn | Watchful eye: allies beside them +5 to hit | Quick feet: +5 Initiative, a tile 1 fatigue less |
| 3 | **Bind the wound** | In step: allies who start their turn beside them get 3 more fatigue back | Moving target: after 2 tiles in a turn, +5 Defense and +10 Ranged Def. until the next |
| 4 | Back to the wall: below half Health, +10 Defense and Ranged Def. | Steady voice: allies within 3 tiles +10 Resolve on every morale roll | **Slip past** |
| 5 | **Heels in the mud** | That one first: an enemy they hit is +10% easier for their allies until their next turn | Walks it off: after a turn without an attack, 8 more fatigue back |
| 6 | Second wind: once a battle, half the fatigue back | Battle sense: beside an enemy they count as two for the surround bonus | Sprinter: the first tile each turn is free |
| 7 | Clots fast: 3 Health back at the start of a turn below half | **Sound the horn** | Through the gap: can pass through an enemy's tile (free attacks as ever) |
| 9 | Scar tissue: each weapon's hit gives back 9 armor points, up to 27 a battle | Nobody runs: no ally beside them flees, at worst shaken | Runs them ragged: a melee blow that misses them costs its striker 1 AP |
| 11 | Hard to bury: fallen, always found alive after a victory, half the time after a retreat | On my word: once a turn, an attack that hits brings a free attack from an ally next to that enemy | Seven-league stride: a tile costs 1 AP instead of 2 |

The tooltips of an attack name each of these that counts and its number; the side panel and the sheet show what lasts (a moving
target, a back to the wall, scars, a mark); the path's tooltip says who would let nobody past.

**The backgrounds and the races** (step 18g, gone through with the owner one by one: `docs/background_skills.md`): two skills for each
background and three for each race, always in their people's pool and in nobody else's, none like another. Each makes *this* person
worth having in the line. The six in bold open an **action** (18g-2; the table of actions, *Battle*).

| Background | Level 2 | Level 4 |
|---|---|---|
| Farmer | Dawn to dusk: From the fifth round of a battle on, their attacks cost 4 less fatigue | Harvest swing: Every attack after the first in the same turn does 2 more damage |
| Fisherman | Patient line: After waiting in a round, +10 to hit in that turn | **Cast the net** (action): thrown at an enemy up to 3 tiles away; a hit keeps it from moving on its next turn and makes it 10% easier to hit until then |
| Hunter | Downwind: +10 to hit with shots while no enemy is within 3 tiles | Blood trail: +10 to hit against anyone below half of their Health |
| Woodcutter | Notch and fell: +2 damage on an enemy they also hit with their last attack | Clear the stand: After bringing an enemy down, their weapon's next attack that turn costs 2 less AP |
| Miller | Sack-hauler: What they wear and hold takes 5 less off their fatigue pool | Grindstone: Enemies who start their turn next to them get 3 less fatigue back |
| Blacksmith | Sharpened last night: In the first two rounds of a battle, the whole company does 1 more damage (one blacksmith is enough) | Used to the heat: On a turn begun with more than half of their fatigue spent, +2 damage |
| Shepherd | Wolf chaser: +10 Defense against beasts, +3 against everyone else | Keeps the flock: Allies next to them who are below half of their Health get +10 Defense |
| Rat-catcher | Cellar-wise: +5 Defense for each tree, rock, fence or edge of the field beside them, up to +10 | Seen worse: An ally's death never makes them roll to keep their nerve |
| Thief | Light fingers: Whoever they bring down leaves their gear as loot twice as often | Out of the shadows: +10 to hit and +2 damage against an enemy who has not acted yet this round |
| Reaver | First over the side: The first enemy they bring down in a battle steadies every shaken ally | **Dirt in the eyes** (action): an enemy next to them; a hit makes it strike 20% less surely until the end of its next turn |
| Turncloak | Run for it: While fleeing nobody gets a free attack on them, and when they stop they are steady at once, not shaken | Knows both banners: +8 to hit against bandits and others of the free peoples, +3 against everyone else |
| Watchman | Raises the alarm: In the first round of a battle, every ally gets +10 Initiative | Halt!: Once between their turns, the first enemy to step next to them must stop there |
| Monk | Faith: Once a battle, a failed roll to keep their nerve is rolled again | Litany: The first ally to be shaken within 3 tiles of them in a battle is steady again at once |
| Border veteran | Held the marches: +10 Defense against orcs, +3 against everyone else | Not the same trick twice: Each hit an enemy lands on them gives them +5 Defense and Ranged Def. against that enemy, up to +15, for the rest of the battle |
| Castle guard | Gatehouse drill: A stance they also held the turn before costs half the AP | Hold the gate: +10 Defense while an ally, a tree, a rock or a fence stands on two opposite sides of them |
| Free lance | Paid by the head: Brings the company 5 gold for every enemy they bring down, unless the company is defeated | Killing stroke: An enemy their weapon's hit would leave with 3 Health or less falls |
| Barrow-warden | Grave calm: No War Cry and no blow at the nerve shakes them | Lays them to rest: A quarter more damage against the undead, 1 more against everyone else |
| Fair champion | Plays to the crowd: When they bring an enemy down, allies within 3 tiles get 5 fatigue back | Iron chin: Whatever takes AP from them takes 1 at most |
| Trapper | Hard to see: Shots from more than 3 tiles away hit them 10% less often | **Set a snare** (action): on a free tile next to them; the first enemy to step there stops and loses 2 AP |
| Houndsman (43d) | Reads the pack: The mouse over an enemy beast tells whom it means to go for next | **Mends the paw** (action, once a battle): one of the company's animals next to them gets 10 Health back |
| Bear-leader (43d) | Dancing bear: Leading a tamed beast, 8 to 24 gold in every settlement by its size, once in 5 days | Let them look: The first time in a battle they loose a tamed beast, enemies within 3 tiles of it test their nerve |
| Drover | Keeps them moving: Allies who start their turn next to them move the first tile free | Circle the wagons: In the first two rounds of a battle, allies next to them get +10 Ranged Def |
| Charcoal burner | Slow fire: Catch breath gives them 10 more fatigue back | Smoke and soot: Enemies next to them hit 5% less often, whoever they strike at |
| Tunnel-digger | Pit prop: Once a battle, a blow that would bring down an ally next to them leaves that ally with 1 Health | Against the wall: +3 damage to an enemy with a rock, a tree, a fence or the edge of the field right behind it |
| Stone-keeper | Standing stone: Each turn they end on the same tile as the last gives +2 Defense and Ranged Def., up to +8, until they leave it | Ward-marks: The first hit of a weapon on each ally next to them does 2 less damage, once between that ally's turns |
| Bargeman | Deck legs: Nothing pushes them back or swings them round | Long pole: Once a turn, a hit with a melee weapon that reaches 2 tiles pushes the target one tile back, if the tile is free |
| Steppe runner | Loose and run: Once a turn, after a shot, the next two tiles they move cost no AP | Parting shot: Can shoot at an enemy right next to them, at 10% less to hit |
| Cliff lookout | Calls the wind: Allies' shots hit 5% more often while they are within 3 tiles of them | Sees it coming: The first shot at them between their turns always misses |
| Vineyard hand | Pruning cut: An enemy they hit strikes 5% less surely until the end of its next turn | Row by row: Each different enemy they have wounded in the battle gives 1 more damage, up to +4 |
| Salt-boiler | Between fire and sun: Fatigue takes nothing off their Initiative | Salt in the wound: An enemy they hit cannot be healed or get any fatigue back until the end of its next turn |
| Mummer | Stage feint: The first blow at them between their turns hits 15% less often | **Play dead** (action): until their next turn no enemy strikes at them while it could reach someone else |
| Herbalist | **Bitter draught** (action): an ally next to them gets 20 fatigue back | Nightshade on the blade: Their weapon's hits poison: 2 Health lost at the start of each of the target's next two turns, never the last one. The undead feel nothing |

**Handling** (step 43d; `"backgrounds"` in `GameData.SKILL_BRANCHES`), for Hunters, Trappers, Houndsmen and Bear-leaders alike: *A voice they know* (level 2: loosing costs 1 AP, calling to heel nothing), *Whip and chain* (3: no half-wild animal of theirs acts for itself while they stand), *Raised by hand* (4: their
animals gain a quarter more XP), ***Sic!*** (5, an action, 2 AP: their loosed animals are 15% surer of hitting whom they point at, until the end of their next turn), *Second leash* (7: one more animal, in the accessory slot).

| Race | Level 2 | Level 4 | Level 6 |
|---|---|---|---|
| Human | Adaptable: What they do in battle teaches them half again as much (practice) | Gets back up: Shaken or fleeing, they can pull themselves together at the start of their turn even with an enemy next to them | Makes do: The first action with a wait that they use in a battle is ready again at once |
| Dwarf | Stonefoot: On a turn in which they have moved one tile at most, their attacks cost 2 less fatigue | Iron constitution: New injuries weigh half as much on them | Ancestral steel: A hit of their weapon never does less than 4 damage, whatever the armor |
| Elf | Sees the opening: +5 to hit with shots at an enemy who has one of their allies next to it | No twig snaps: Once a turn, stepping away from enemies gives them no free attack | The long war: From the third round of a battle on, +5 to hit, +5 Defense and +5 Ranged Def |
| Centaur | Endless stride: The tiles they move free of AP cost no fatigue either | Thundering charge: The first attack of a turn does 1 more damage for each tile moved before it, up to +4 | Trample: Once a turn, a melee hit after moving 3 tiles or more pushes the target one tile back, and they take its tile |
| Winged | Hawk's patience: Perched on a rock, a fence or crates, +10 Ranged Def. and +5 to hit | Diving strike: +4 damage with the first attack after flying over a tree, a rock or a person in the same turn | **Wind rider** (action): 4 more tiles that turn at no AP, if they can fly |

**Poison** (Nightshade on the blade) is the game's first lasting harm: 2 Health at the start of each of the next two turns, never
the last one, nothing to the undead; another hit starts it again. The spiders are to use the same rule (`BattleUnit.poison`).

**The armor branches** (step 20a-3, Claude's draft taken by the owner as it was; first guesses): three, eight tiers each.
**Since step 35a they work by the fighter's Load** (`docs/armor_by_weight.md`, settled with the owner), not by the chest
piece's type:

- The **Load** is the weight (`fatigue`) of all the armor worn: **body, head, legs, feet and hands**
  (`Combatant.armor_load`), the pieces' own weight whatever eases the fatigue. A gambeson kit weighs about 8, a mail kit
  31-35, a plate kit 48-59. It shows on the Company screen ("Load 31, medium") and in the battle's Armor tooltip, with
  each piece's share and how much of each branch works; each armor piece's details say what it adds.
- **Bands**: the Light skills work in full up to a Load of 21, the Medium from 22 to 35, the Heavy from 36 (25 and 43 at
  first; moved in 35b so the Quality kits fall where they look)
  (`GameData.LOAD_LIGHT_MAX`, `LOAD_HEAVY_MIN`). **Soft edges**: outside its band a skill fades over 10 points of Load, to
  nothing (`LOAD_FADE`, `Combatant.band_strength`).
- **Strength gives room**: each band widens on both sides by the fighter's **Room**, (Endurance - 100) / 5 within ±5
  (`load_room`): a strong fighter stays at full strength further past each edge, a slight one feels each edge sooner.
  Endurance only grows, so **nobody loses an armor tree by becoming stronger**.
- A skill with a number gives its share (Slip aside's +8 Defense is +6 at Load 23, +3 at 27, nothing at 31; Iron hide,
  Broad back, Second skin, Light step, Hard to pin, Rings that turn, Well oiled, Like hitting an anvil, Arrows glance
  off, No gap to find and The last plate the same); **one with none works as a chance** equal to its strength (Thin air,
  Only a scratch, A step aside, The mail takes it, Spread the blow, Rooted; `Battle.armor_skill_fires`; Rooted's is
  rolled at the push itself). The skill tree and the sheets say how much works ("70% at their Load").
- **Rhythm** (step 35b, the Light tree's tier 2, in *Not yet touched*'s place): **every attack that misses them adds a
  beat**, up to 5; each beat is **+3 to both Defenses**, times the skill's strength at their Load, **until an attack lands**
  on them (`GameData.RHYTHM_DEFENSE`, `RHYTHM_MOST`; `Battle._keep_rhythm`). It was first a free gift of the light Load; the
  owner made it a skill ("a free buff for the sake of it"). "Rhythm +6" floats up at each beat; the unit's marks and the
  odds' breakdown show it. A save that knew Not yet touched knows Rhythm (`GameData.RENAMED_SKILLS`).
- **The Light and Medium trees buffed** (step 35b, the owner: their edge must come from their skills, not from armor
  numbers): bigger numbers, and the Light tree some offense: **A step aside's opening** (a melee miss on them gives their
  next attack on that striker +10 to hit until the end of the next round; `Battle.opening_on`, shown in the odds) and
  **Quick reflexes' first strike** (+10% damage on a foe who has not acted yet this round; `Battle.yet_to_act`, shown on
  the damage line); Medium the fighter who keeps swinging and whose armor lasts.
- *At home in anything* lends the Light and Heavy skills the Medium ones' strength. The chest's `type` (light, medium,
  heavy) stays as its path's name. Both soft edges overlap a little: in a mail kit some of the Light or Heavy skills
  still work.

| Level | Light armor: not being there | Medium armor: a bit of both | Heavy armor: let them come |
|---|---|---|---|
| 2 | Slip aside: +8 Defense and Ranged Def. | Second skin: body armor and helmet take a third less off the fatigue pool | Broad back: body armor takes half as much off the fatigue pool |
| 3 | Rhythm: each miss on them +3 to both Defenses, up to 5 beats, until a hit lands | Well oiled: blows wear the armor a third less | Iron hide: the armor's points 15% more |
| 4 | Light step: tiles cost no fatigue, and one free tile each turn | Swings freely: attacks cost 3 fatigue less, +5 to hit | Unyielding: +10 Resolve |
| 5 | Quick reflexes: +20 Initiative; +10% damage on a foe who has not acted yet this round | Rings that turn: cuts let 20% less through, thrusts 10% | Like hitting an anvil: a melee blow the armor takes costs its striker 4 fatigue |
| 6 | Only a scratch: a hit that landed by 15 or less does half | Neither slow nor bare: +8 Defense, +10 Initiative | Arrows glance off: shots do a third less |
| 7 | A step aside: a melee miss on them gives +10 to hit that striker until the end of the next round; once between turns, one tile back from the striker with no free attack | The mail takes it: once between turns, a hit only wears the armor | Rooted: nothing pushes them or swings them round (as Deck legs, which stays) |
| 9 | Hard to pin: no surrounding bonus against them | Spread the blow: twice a battle, a blow that would break the layer it strikes leaves it 1 point; the other layer takes the rest | No gap to find: Find the gap goes through only half their armor |
| 11 | Thin air: once between turns, the first hit on them is rolled again | At home in anything: the Light and Heavy skills work in medium armor | The last plate: while half the armor is left, no hit takes more than a quarter of their Health |

The free
lance now suggests Medium armor. Old saves (version 42, `GameData.SKILL_TREE_VERSION` 10) get every point back and a new pool.

### Backgrounds

There are no classes. A recruit is a **background** (who they were before the company) and a **race**: *Dwarf
Farmer*, *Elf Hunter*, *Border veteran*... (the plan for traits, Prowess and skills is in `docs/characters.md`).
The background decides the starting stats: each one has a range for every stat, and a recruit rolls inside it
(some add a small flat bonus). It also decides the starting gear, the price (the better the rolls, the dearer;
the wage is a tenth of the price), the three skill branches that suit them and where they show up. Hover over a
recruit's name in the tavern to read the background, and what sets its people apart; the sheet says it too.

The everyday trades turn up everywhere. Others belong to a **region** or a **race** (step 22b, `"regions"`, `"races"`):
they come up **four times as often** at home (`GameData.HOME_MULT`), and those marked *only* are found nowhere else, so
a tavern in the North looks unlike one in the Desert, and every race has a calling of its own.

| Background | Trained? | Shows up in | Strong in | Starts with |
|---|---|---|---|---|
| Farmer, Miller | no | villages | Health | a club, spear or cleaver |
| Fisherman, Shepherd | no | villages | Initiative | a spear, club or dagger |
| Woodcutter | no | villages | Health, Attack | a woodcutter's axe |
| Hunter | some | anywhere | Aim, Initiative; **hunts at camp** (step 30f) | a bow, gambeson, hood |
| Blacksmith | some | towns, cities | Health (+3), Attack, Resolve | a war hammer, gambeson |
| Thief | some | towns, cities | Initiative, both Defenses | a dagger, gambeson, hood |
| Monk | some | anywhere, rarely | Resolve (+5) | a club, gambeson, hood |
| Rat-catcher | no | towns, cities | Initiative; very cheap; **+10 to hit goblins and beasts** | a dagger or club |
| Watchman | some | villages, towns | Defense (+2), Resolve | a spear, gambeson, hood, maybe a shield |
| Drover | some | towns, cities; the South and the Desert | Endurance, Initiative | a spear or club, gambeson |
| Trapper | some | villages; the North | Aim, Endurance; **hunts at camp** (step 30f) | a bow or crossbow, hood |
| Barrow-warden | no | anywhere, rarely; the North | Resolve; **+10 Resolve against the undead** | a club, hood |
| Reaver | yes | anywhere, rarely; the North | Attack | an axe, leather, hood |
| Turncloak | yes | anywhere, rarely | Attack; loses heart | a spear or axe, gambeson, helmet |
| Fair champion | yes | towns, cities | Attack, Health | a club or an axe |
| Border veteran | yes | towns, cities | Attack, Defense, Resolve | a spear or axe, leather, helmet, often a shield |
| Castle guard | yes | towns, cities | Defense, Resolve | a spear, gambeson, helmet, shield |
| Free lance | highly | cities | everything; the dearest | a sword, axe or spear, chainmail, helmet, often a shield |
| Mummer | some | towns, cities | Initiative; **+2 mood each night at camp to everyone less than Content** | a dagger |
| Herbalist | some | villages | Resolve; **wounds and injuries heal a quarter faster**, medicine goes twice as far | a dagger, hood |
| Charcoal burner | no | only the Heartlands | Endurance, Health | a woodcutter's axe |
| Tunnel-digger | some | only the North, and dwarves anywhere | Health, Endurance; **walking on hills costs no fatigue** | a war hammer |
| Stone-keeper | some | only the West, and elves anywhere | Resolve; **opens choices in folklore events** | a club, hood |
| Cliff lookout | some | only the West, and the winged anywhere | Ranged Defense, Initiative, Aim; **sees ambushes coming** (events) | a bow, hood |
| Bargeman | some | only the East | Health, Defense | a pitchfork (two-handed: his Long pole needs 2 tiles) |
| Steppe runner | some | only the East, and centaurs anywhere | Initiative, Aim | a bow |
| Vineyard hand | no | only the South | Endurance | a cleaver |
| Salt-boiler | no | only the Desert | Health, Endurance; **in snow, -5 Initiative and Resolve** | a club |

The untrained draw a skill tree of about 20 skills, the highly trained about 40 (step 12d). A new campaign starts
with **four people of the region it begins in** (`GameData.roll_start_company`): two different ones who have fought (a
Border veteran, Fair champion or Castle guard; in the North a Reaver too), a Watchman, and one of the region's own (in
the Heartlands, where every campaign begins today, a Charcoal burner or a Hunter). Enemies and allies are *kits* (raider, orc tusker,
militia...): ready-made fighters with their own gear; the kits of people name their background (see *Enemies*).

### Races

The race changes **no stat** but Endurance (see *Progression*): the background does. It changes the price, the
look and the names, and gives **race traits**: some every one of them has, some only by chance.

| Race | In the tavern | Price | Race traits |
|---|---|---|---|
| Humans | common | x1 | **Versatile** (half of them): +10% XP; Ambitious (25%): +5% XP, +5 Resolve; Resilient (20%): +5 Health |
| Dwarves | uncommon | x1.3 | **Thick skin** (60%): +24 armor points of their own; Headstrong (30%): +10 Resolve; Stocky (25%): +5 Health, −5 Initiative |
| Elves | rare | x1.6 | **Forest-born** (60%): trees do not block their ranged attacks; Keen-eyed (35%): +5 to hit with bows; Graceful (25%): +3 Defense, +5 Initiative |
| Centaurs | rare | x1.7 | **Gallop** (all): the first 2 tiles of each turn cost no AP; Powerful flanks (30%): +1 damage; Proud (25%): +10 Resolve |
| Winged | rare | x1.7 | **Flight** (all); Sharp-eyed (30%): +5 to hit with bows; Hollow-boned (30%): −5 Health, +5 Initiative |

Orcs always have thick skin, goblins are always slippery and the undead are always fearless.

### Traits

Everyone is born with **two traits** on top of their race's, rolled at random. Since step 22a (`docs/identity.md`)
**every common trait has two sides**, a gift and a cost, and most of them touch the game's own systems (the battle's
climate and ground, who the enemy is, who stands beside whom, the mood) rather than a bare stat. Their colour says
which side weighs more (green, red, grey-blue); hover one for both sides ("Gift: ... Cost: ..."). Two that
contradict each other never come together, race traits included (`"excludes"`, checked both ways by
`GameData.traits_clash`): Winter-born and Sun-baked, Brave and Skittish, Walks alone and Shoulder to shoulder, Strong as an ox
and Wiry, Grasping and Thrifty, Quick study and Slow but sure, Pious and Superstitious or Blood-hungry, Farsighted
(or Keen-eyed, Sharp-eyed) and Shortsighted, and others like them. Someone saved before a pair came to clash keeps
the first (their race's) and loses the other, with its Health. They show as coloured words in the tavern, on the
Company sheet and in battle. The undead and beasts have none but their race's. In Portuguese they take the woman's
form (*Teimosa*, *Mateira*).

| Trait | Gift | Cost |
|---|---|---|
| Winter-born | in snow: +5 Resolve, blows −2 and steps −1 fatigue | in the desert: −10 Initiative |
| Sun-baked | in the desert: the same | in snow: −10 Initiative |
| Woods-wise | in forest: +5 Defense; event choices (sees the ambush) | a night at an inn does nothing for their mood |
| Hill-bred | on hills: the first tile each turn costs no AP | on open ground: −5 Initiative |
| Deep breather | +3 fatigue back each turn | −5 Initiative |
| Stubborn | no morale check for being badly wounded | 10% less XP |
| Quick study | 15% more XP | −5 Resolve |
| Slow but sure | +5 Resolve | 15% less XP |
| Light-footed | the first tile each turn costs no AP | −5 Health |
| Charm-bearer | +3 to both Defenses | a comrade's death weighs three times on their mood |
| Brave | +10 Resolve; defeats and retreats weigh half on their mood | −5 Defense |
| Skittish | +5 Initiative; free attacks at them −10 to hit | −10 Resolve |
| Strong as an ox | +1 damage | each blow +2 fatigue |
| Wiry | blows and steps −1 fatigue | −1 damage |
| Grasping | contract pay lifts their mood twice as much | a quarter more pay; a missed payday hurts half again as much |
| Thrifty | a quarter less pay; a missed payday hurts half as much | mood −1 each day the company holds over 2000 gold |
| Pious | +10 Resolve against the undead | −5 to hit against bandits |
| Superstitious | +5 Defense against the undead; event choices (the Leshy) | −10 Resolve against the undead |
| Grudge-keeper | +10 to hit the faction that last wounded them | −5 Resolve against any other |
| Homesick | +5 Resolve in battles in their home region (where they joined) | mood −1 each day after 20 days away from it |
| Walks alone | +5 Defense with no ally beside them | −5 Defense with two or more |
| Shoulder to shoulder | +3 Defense for each ally beside them (up to +9) | −10 to morale checks with no ally beside them |
| Blood-hungry | mood +3 for each kill | mood −4 after a battle won without one |
| Drinker | a night at an inn lifts their mood twice as much | a long march sinks their mood three times as fast |
| Farsighted | +5 to hit with bows and crossbows | −3 to hit in melee |
| Shortsighted | +3 to hit in melee | −10 to hit with bows and crossbows |
| Hot-headed | +5 to hit in melee | −5 Resolve; their mood swings half again as far |
| Steady | +3 to hit with bows, +5 Resolve; their mood swings half as far | −5 Initiative |
| Nervous | +5 Initiative | −5 Resolve |
| Reckless | +5 to hit in melee | −5 Defense |
| Cautious | +5 Defense | −5 to hit in melee |

Traits work like skills that always count (`Combatant.skill_mod` adds them); a trait's `"place"` bonuses count only
in a battle fought there (`Combatant.battle_place`, set by the battle: its climate, its ground, `undead` or `people`
by the enemy, `GameData.TRAIT_PLACES`). Light-footed changes the sheet once, at birth. The Grudge-keeper remembers
the faction of the last battle in which they took damage (`grudge`); the Homesick's home is the region where they
joined (`home_region`, the days away in `days_from_home`). The table is `GameData.TRAITS`, the numbers beside it
(`GRUDGE_HIT`, `LONE_WOLF_DEFENSE`...) and in `Mood` (`BLOOD_KILL`, `DRINKER_INN_MULT`...) are drafts to tune in play.
**Older saves** (before version 31) map the old traits to the new (Iron Lungs → Deep breather, Iron Jaw → Stubborn,
Bright → Quick study, Dimwitted → Slow but sure, Athletic → Light-footed, Lucky → Charm-bearer, Craven → Skittish,
Strong → Strong as an ox, Weak → Wiry, Greedy → Grasping, Frugal → Thrifty; `GameData.OLD_TRAITS`); Tough, Frail, Quick, Slow
and Clumsy went for good and each is replaced by another common trait, on dice seeded by the name, their Health or
AP taken back.

- **Flight** (winged): flies over rocks, trees and other people, and can land on the low obstacles (a **rock**, a
  **fence**, **crates**), standing up on top; not on a tree or a hut, which are too tall, nor on anyone.
  Leaving an enemy's side still gives a free attack; if it hits up there, the winged lands on the next tile of the
  path where it can. Only flies in light armor (gambeson, leather or none): winged who would wear chainmail come in leather.
  In heavier armor, they go on foot (the sheet says so).
- **Gallop** (centaurs; 2 tiles, 1 in plate barding): the movement tooltip shows how many tiles are free. Centaurs take up 1 tile, like everyone else.
- **Settlements' people**: besides humans, each village, town and city has a more common race, which shows up
  **4 times more** in the tavern. It depends on the surrounding terrain: mountains draw dwarves, forests draw elves,
  hills draw the winged and open fields draw centaurs. Each race is the people of at least one settlement.
  The settlement window shows its people. Castles have only soldiers and servants.
- The starting company is human; so are the bandits. Orcs, goblins, skeletons and draugr are enemy races only.
- **Men and women**: half of the recruits of every race are women (40% of orcs and goblins), with their own
  names, and in Portuguese their titles and epithets take the woman's form (*Pescadora*, *Lavradora Anã*,
  *a Ruiva*). The undead are all men until they have a woman's art. Each person also has one of
  their race's looks (hair, beard, feathers or war paint): see *Figures* below.

### Enemies

Each faction has its own warbands, from weak (tier 0) to very strong (tier 3), then deadly (4) and legendary (5) in the
late campaign (step 23a), and its own chief. Stronger warbands are bigger and better armed.

**Warbands by step** (step 33g, the owner's design, `docs/warbands_by_step.md`): each people sends out **six different
warbands, one for each strength** (`GameData.FACTIONS[...]["bands"]`), each its own kind of band with its own fighters,
not the same fighters better armed. **Their gear is fixed by their strength**, no dice (the random gear upgrades are
gone): Weak and Normal carry and wear **Common** (Normal a few Quality pieces), Strong **Quality**, Very strong
**Professional**, Deadly **Professional with half its pieces Masterwork** (step 33h's balance runs), Legendary
**Masterwork** (`GameData.TIER_GRADE`, `TIER_GRADE_LIFT`, `Combatant.gear_to_grade`: each piece
becomes the one of that grade on its own path or its people's ladder; clothes put on leggings, boots, a gambeson or a
helmet from Quality up). **A leader only from Very strong on**, carrying a grade more (Masterwork at most); from Deadly on
a leader may carry a Named piece (as before). The map names the band ("Raiders"; "Blood host, under Gorbag") and its
tooltip says which of the six it is, its grade and whether it has a leader. **A people's lair holds the warband it sends
out, more of them** (half again), now and then a fighter of the band above or below, never another leader, and fights at
that step (`GameData.roll_garrison`, `garrison_step`); beasts' lairs as before. **The orcs shoot no bows** any more: their
archers and horn bows are gone (save version 57: an old save's orc bows become the orc throwing weapon of their grade, an
orc axe in a weapon hand; its orc archers spear hurlers).

| Strength (grade) | Bandits | Orcs | Goblins | The undead |
|---|---|---|---|---|
| Weak (Common) | **Thugs**: thugs (club, dagger, hatchet, woodcutter's axe, pitchfork; a tunic) | **Whelp pack**: whelps | **Tunnel rats**: skirmishers, snarers | **Restless bones**: skeletons |
| Normal (Common, a few Quality) | **Brigands**: a brute, thugs, poachers (bow) | **Raiding pack**: warriors, whelps, a spear hurler | **Snare gang**: a netter, skirmishers, snarers, an archer | **Hollow ranks**: javelineers, skeletons, an archer |
| Strong (Quality) | **Raiders**: a brute, raiders, raider archers | **War party**: shield-tusks, warriors, hurlers | **Raiding gang**: cutthroats, a netter, skirmishers, archers | **Grave legion**: a draugr, legionaries, a javelineer, archers |
| Very strong (Professional) | **Outlaws**, under an **outlaw captain**: a brute, deserters, crossbowmen, a raider | **Blood host**, under a warlord: bloodragers, a skullbreaker, a shield-tusk, a warrior, hurlers | **Boss's crew**, under a boss: a poisoner, pole-hands, a cutthroat, a netter, a sharpshooter, archers | **Barrow guard**, under a draugr lord: a huscarl, a reaver, a warden, a legionary, a javelineer |
| Deadly (Professional, half Masterwork) | **Robber knights**, under a robber baron: two **sworn blades** (plate, sword and shield), deserters, a crossbowman, a brute, a raider | **Ironback horde**, under a warchief: ironbacks, bloodragers, a skullbreaker, a shield-tusk, a warrior, hurlers | **Overseer's horde**, under an overseer and a boss: cutthroats, a poisoner, pole-hands, a netter, sharpshooters | **Court under the hill**, under a barrow king: a champion, a reaver, a huscarl, legionaries, a javelineer, an archer |
| Legendary (Masterwork, Named) | **The renegade company**, under a **renegade captain** and a robber baron: sworn blades, deserters, crossbowmen, brutes | **The great horde**, under a **great warchief** and a warlord: ironbacks, bloodragers, skullbreakers, a shield-tusk, hurlers | **The King's Teeth**, under the **goblin king** and two overseers: cutthroats, a poisoner, pole-hands, sharpshooters, a netter | **The host of the dead kings**, under a barrow king and a draugr lord: a champion, a reaver, a draugr, legionaries, a warden, archers |

**The campaign's three stages** (step 23a, `WorldState.stage`): *Early days*, *Hard times* and *Dark times*. A stage
comes with the days or with the company's Glory, whichever is first: Hard times from day 30 or *Known on the roads*, Dark
times from day 70 or *Sung in the halls*. New warbands are rolled from the stage's strengths (`STAGE_BAND_TIERS`: the
early days rabble and weak bands for ten days, mostly rabble (`EARLY_EASY_TIERS`), then mostly weak and medium, now and
then strong (step 23g); Hard times medium to very strong; Dark
times strong to legendary, mostly very strong and deadly), and every lair's garrison grows a strength in Hard times and
another in Dark times (`STAGE_LAIR_GROWTH`; rolled again, never while the company stands at its door; a lair's bands stay
a strength below it). The top bar's day says on hover which stage it is, what it brings and when the next comes.

**A young company's world** (step 23g; the owner: "Early companies should be really limited on what they actually can
face. Small packs of early beasts only, really rabble like bandits, and then slowly build up"). The world starts with
rabble and small packs only (`START_BAND_TIERS`, strengths 0 and 1), and each people starts to roam on its day
(`FACTION_OPEN_DAYS`): bandits, wolves and boars from the first, spiders from day 6, goblins from day 12, the undead from
day 18 and orcs from day 24, or all of them once Hard times come (by the days or by Glory; `WorldState.faction_open`).
Till then their lairs are there with their garrisons but send no band out, no board asks to clear them, and no escort's
road watchers nor raid on a settlement is of their people (`open_factions`). Orcs stay a menace once they come (the owner).

**No two enemies are alike** (step 13a). Every fighter of a kit (enemies and allies) is rolled like a recruit: each
stat inside a range, with two traits and Prowess, then grown to the kit's level, each level up spent on what the
kit fights with (Attack, Health and Defense; for bowmen Aim, Initiative and Ranged Def.), by as much as their
Prowess lets each stat rise. The ranges are the kit's background's (a raider is a raider) with the kit's own over
them (a raider archer trained the bow); monsters, beasts and the escorts' clients have ranges of their own. The rank
and file are born at level 1 or 2, chiefs, lords, the warg and the broodmother at 4 to 6 (their sheet says so),
with lower ranges, so that on average every kit is as strong as its old fixed numbers (`tools/kit_stats.gd` prints
the averages next to them). The old sellsword kits (swordsman, spearman, archer), left for the tests and the main
menu, stay at level 1. The table is `GameData.KITS` (`"background"`, `"stats"`, `"level"`, `"focus"`). Since step 18h
the people of a strong warband are more seasoned: those of a tier 2 warband are born a level above their kit's, those of
a tier 3 two, tier 4 three and tier 5 four (`GameData.TIER_LEVELS`; beasts not, who learn no skills), so the stronger warbands bring the trees' skills
and actions into the fight. Some of those with a one-handed weapon, no shield and a skill point carry a second weapon in
the left hand (`GameData.KIT_TWO_WEAPONS_CHANCE`, 35%; one of their kit's weapons, or another of their own), and their
first point goes to *One in each hand*, the skill that allows it. Their
Endurance (step 19a) is their background's range, or the kit's own `"endurance"` (wolves 105-120, the warg 115-130,
Endurance (step 19a) is their background's range, or the kit's own `"endurance"` (wolves 105-120, the warg 115-130,
spiders, the undead 100, which will never tire), or 85-100 for kits of no background, plus their race's bonus (orcs
+8, goblins −5); it is rolled on dice of its own, so a seeded world or battle makes the same fighters as before.

**They know skills** (step 13b). For each level above the first, a kit's fighter learns one skill that level
allows, as if it had learned as it grew, and only one its gear uses (`Combatant.learn_as_kit`): at random, its
weapon's skills likelier, then its armor's and shield's and its background's and race's, then the roles; never
the skills that only bring XP. The bandits' chiefs keep their War Cry on top. Beasts learn nothing. Their skills show on their
sheet (right click). Their actions come from their gear, as everyone's (step 17a), and the AI uses them (17d).
`tools/kit_stats.gd -- --skills` lists how many of each kit know each skill, and `-- --fatigue` each kit's pool
and how many blows it holds (step 19e).

| Faction | Who fights | What to expect |
|---|---|---|
| Bandits | raiders (axe, club, cleaver, war hammer or flail), raider archers (bow or crossbow), the raider chief; from strong warbands on **brutes** (two-handed axe or greatsword), **deserters** (spear and often a shield, scale coat), **crossbowmen**; leading the deadly and legendary ones the **robber baron** (broadsword, coat of plates, reinforced shield, level 7-9) | the old warbands; the chiefs know the war cry |
| Orcs | orc tuskers (cleaver, axe, spiked club or stone hammer), **shield-tusks** (a hide shield, a bone cap, level 2-3), **spear-hurlers** and **axe-hurlers** (heavy javelins or throwing axes, two spares in the bag, then a cleaver or axe) instead of archers, the orc tusk-lord (step 33g: the orc archers and their bows are gone); **whelps** (young, unarmored) in the strong bands, **bloodragers** (orc great cleaver or great axe, lots of Health, no guard), **skullbreakers** (a two-handed maul, scrap mail, level 3-5) and **ironbacks** (pot-iron plates and a door shield) later; the **orc warchief** (a two-handed Headtaker, pot-iron plates, level 8-10) leads the deadly and legendary, whose hordes are mostly bloodragers and ironbacks (step 23e-3) | tough and hard-hitting, but easy to hit; **thick skin** (+8 armor points); **blood fury** (+2 damage for each wound taken, up to +6); from very strong warbands on, **too stubborn to fall** (once a battle, a killing blow leaves 1 Health); their gear gets better with the warband, along their own ladder (step 23f, below). Since step 38g each rank has an action and a passive of its own (*The orcs' own*, below), and their three chiefs three actions each, in place of a War Cry |
| Goblins | goblin sneaks (shiv, spear, sickle or scrap sword), goblin archers, the goblin boss; and since step 23h-5 their wits (the backgrounds' tricks, given by the kits): **snarers** (Set a snare, darts) from the weakest gangs, **netters** (Cast the net, spear) from strength 1, **poisoners** (Nightshade on the blade: their blades and throwing knives poison) and **pole-hands** (a two-handed polearm that reaches 2 tiles and sweeps) from strength 2 or 3; **cutthroats** (very quick, hard to hit, Dirt in the eyes) from very strong gangs on, **sharpshooters** (crank crossbow) and the **goblin overseer** (barbed pike, lizard-scale coat, level 7-9) in the late ones | many of them, fast and weak; **slippery**: free attacks against them hit 15% less often. Since step 38h each kind has an action and a passive of its own (*The goblins' own*, below), and their three leaders three actions each, in place of a War Cry |
| Undead | skeletons (rusted sword or barrow spear), draugr (bearded axe), the draugr lord; since step 23h-6 **grave javelineers** (pila in the left hand, a spare in the bag, then a sword) from the weakest hosts, **draugr huscarls** (a legion shield, mace, axe or sword) from strength 2, **draugr reavers** (a two-handed long axe that splits shields, level 3-4) and **barrow wardens** (skeletons with a two-handed rusted greatsword) from strength 3; **skeleton archers** from strong hosts on, **grave legionaries** (spear, legion shield and barrow mail); **draugr champions** (barrow greatsword and plate) and the **barrow king** (flanged mace or barrow greatsword, barrow plate, level 8-10) in the late ones | **undead**: no fear, never shaken, never flee. Arrows do little against skeletons; draugr hit hard. Since step 38f each rank has an action and a passive of its own (*The undead's own*, below), and their two lords three actions each |
| Wolves | wolves, the warg (pack leader); two or three **dire wolves** (huge, a crushing bite that finds the joints of plate: a fifth of it past the armor, level 7-9) in the deadly and legendary packs (steps 23d, 23e-2) | fast packs that surround you, each with a kit of its own since step 38c. **Wolves**: **Hamstring** (no moving on your next turn), **Harry** (a bite and a tile back), **Circle the prey** (round to your other side, the next bite +10 to hit); **Pack hunter** (+10 beside a packmate) and **Scent of blood** (+10 against the bleeding and the badly hurt: bind your wounded). **Wargs**: **Drag down** (a hit costs AP), **Lunge** (leaps 3 tiles in a line), **Call the hunt** (the whole pack runs 2 tiles closer, once); **Tearing jaws** (a wound bleeds, below) and **Pack leader** (wolves near it are braver and do not run; its fall tests them all). **Dire wolves**: **Bone-breaker** (2 AP less every turn for the rest of the battle), **Dread howl** (everyone within 4 tests their nerve, once), **Shake and fling** (thrown a tile, off balance, and whoever you land on too); **Bloodlust** (4 AP for each kill) and **Hide like iron** (its wounds do not bleed) |
| Giant spiders | giant spiders, the broodmother (two in the late broods); one **spitting spider** in the very strong broods, three or four in the deadly and legendary ones (steps 23d, 23e-2); and the **spiderlings** she spawns in the fight (step 38d) | since step 38d each has a kit of its own; all their bites and spits carry **venom** (2 Health at the start of each of the next two turns, three from the broodmother), and their fangs **pierce** armor. **Giant spiders**: **Web** (no damage; no moving on your next turn, and easier to hit), **Pounce** (leaps 4 tiles onto one man, once), **Reel in** (drags a caught man a tile closer); **Eight eyes** (surrounding it gives no bonus). **Spitting spiders**: spit from up to 4 tiles, which ignores 2 points of armor, **Blinding spit** (half the damage, and the target strikes less surely), **Acid spatter** (a tile and those round it: burns, a condition off the armor, and the acid stays a round), **Scuttle back** (3 tiles, no free attack); **Corrosive** (every spit that hits takes a condition off the body armor). **The broodmother**: **Spawn spiderlings** (two, twice), **Cocoon** (wraps a caught man: out of the fight until a friend cuts him free), **Silk the ground** (three tiles of web before her); **Mother of the brood** (spiders near her are braver; when she falls they all test their nerve and her young run) |
| Gold ants | (step 29, the myrmekes of Herodotus) **gold ants** as big as foxes, many of them; **gold-ant soldiers** (dog-sized, a head like a helmet, level 3-5) from strength 1; the **gold-ant queen** (level 5-7, slow, a swollen gold-banded body) from very strong broods on, two in the legendary. The gold ant is painted (2026-12-21, Gemini's 12-frame clips); the red one, the soldier and the queen drawn in code until painted (`PixelArt.CODE_BEASTS`; `tools/code_beasts_sheet.gd` shows them beside a wolf) | since step 38b each has a kit of its own. **Workers**: quick bites (3 AP), surer the more ants are beside the prey (**Swarm**); **Formic spray** (2 tiles, a little damage, all of it past the armor), **Haul away** (drags a held or reeling man out of his line), **Burrow** (under the ground, up beside your archers the next turn); a wounded one speeds up those near it (**Alarm scent**). **Soldiers**: the hardest bite, **Lock jaws** (holds him for as long as it stays beside him: kill it, push it, daze it or knock it off balance), **Crushing hold** (cannot miss, ruins the armor), **Shield the brood** (takes a blow for the ant beside it: shoot instead); **Helmet head** (blows a third less from a lone attacker: get round it with two) and **Soldier caste** (never wavers with a queen on the field). **The queen**, no fighter: **Rally scent**, **Call the brood** (more workers, twice), **Mark for the brood** (every ant goes for one man); **Heart of the hill** (her ants never waver near her, and break when she falls) and **Heavy with eggs** (2 tiles a turn, nothing moves her). They carry **gold dust** (more gold than a pack of the same strength), and their **gold-ant hill** (the South and the Desert, open ground and hills) keeps **three times** a lair's hoard. A brood is a beast hunt; they roam from day 6 |
| Bronze birds | (step 41i, the Stymphalian birds) a flock out of the swamps, the first beasts that **fly and shoot**: **bronze birds** loose their feathers up to 4 tiles, rain them on a tile and those next to it (they stay in the ground, and cut whoever stops there), take wing when somebody gets at them, and go for whoever is wounded; from strength 2 on the **bronze shrike**, that dives on somebody 5 tiles off, carries people out of their line and drops them, and nails boots to the ground: it is deaf to a din, but **an arrow brings it down** for a turn, and it cannot lift heavy armor; and an **old bronze**, too heavy to fly: a beak that reaches 2 tiles, wings that throw everybody round it back, filth that poisons, and a clatter that gives the flock heart; arrows do it half their harm. **A din startles them**: anybody within 3 tiles can **Make a din** (3 AP), and a war cry or a shield's blow does as well: 15% less sure to hit, no rain, no wing, until the end of their next turn. Drawn by code until painted (`bronze_birds_prompts.md`) |
| The drowned | (step 41j, the vodyanoy of the eastern tales) what comes up out of a mill-pond. **Drowned** (five looks; undead: they feel no fear): they clutch somebody, dazed or not, and walk them a tile at a time to the water; clubs, points and arrows sink into them, **blades do not**. **Rusalki** from strength 2 on: a song that walks people toward the water, a comb that brings the water to those who will not come, a tickling that costs 3 AP and breath; everybody's first blow at one falters, but **away from water she takes half as much again**. The **pond master**: with water beside somebody (a pool, or ground he has flooded) he **drags them under**, 6 to 10 Health whatever the armor and their next turn; he goes into one water and comes out of another, opens the sluice round himself, and heals 6 a turn beside it. **Fight them on dry ground.** The Bolotnik's people, when he is insulted, are drowned too. Drawn by code until painted (`pond_folk_prompts.md`) |
| Wild boars | wild boars, the **great boar** (the sounder's leader, from strong sounders on); two or three **razorbacks** (huge, razor tusks that send a fifth of the blow past the armor, level 7-9) in the deadly and legendary sounders (step 26) | slower than wolves and harder to kill; they **gore** with their tusks (cutting), and since step 38e each has a kit of its own. **Wild boars**: **Bowl over** (70% of the damage, and the target off balance: AP off its next turn), **Charge** (runs up to 4 tiles straight at someone and gores; a levelled spear or a snare stops it), **Toss** (over its back, to its other side); **Headlong charge** (the turn's first attack does 1 more damage for each tile run, up to +4) and **Bristling** (+2 damage on its next blow after a wound). **The great boar**: **Trample** (3 tiles through whoever is in line: half the damage, off balance; no free tile behind you, no trample), **Stand at bay** (gores whoever steps up to it), **Shoulder barge** (2 tiles back, and into a friend both lose their balance); **Dies hard** (once a battle, a killing blow leaves it 1 Health) and **Sire of the sounder** (boars near it hit surer). **Razorbacks**: **Razor sweep** (everyone round it), **Gouging run** (through one man and out behind him), **Shake it off** (free of every net and grip, once); **Ripping tusks** (wounds **bleed**, as Tearing jaws), **Dies hard** and **Blind rage** (below half its Health: 2 more AP, never wavers, -10 Defense). They live in **boar wallows** (forests first; more in the Heartlands, the West and the South), and a sounder is a beast hunt |

- Orcs, goblins and the undead drop their weapons as loot (never sold in markets): orc cleaver and axe,
  spiked club, horn bow, goblin shiv, spear, sickle and bow, rusted sword, barrow spear, bearded axe (splits shields)
  and flanged mace.
- **Each faction's own gear** (step 23f; the owner: "We should never give them man made stuff"): orcs, goblins and the
  undead wear and carry only what their own people make (an item's `"faction"`; `GameData.RACE_MAKERS`), in four grades:
  low (their kits'), middle, high and legendary (`"late"`: the deadly and legendary warbands only). A strong warband's
  pieces step up their own ladder in `UPGRADES` (`Combatant.upgrade_gear` never crosses makers, so their legs and feet
  stay the race's own pair, and they get no bronze medallion); a kit's `"own_shield"` is the one its `"shield_chance"` brings.
  - Orcs (step 23h-4: every weapon line on its own four grades): orc cleaver, butcher's slab, flaying cleaver, Maw of the
    Clan (wide blows); orc axe, black-iron hewer, black crescent, Skullreaver; spiked club, iron-banded club, skull-crusher,
    Bonebreaker; stone hammer, iron pick-hammer, rivet-driver, Anvilfist (less damage, 2 to 5 points of armor ignored);
    two-handed: orc great cleaver, Headtaker, Bonesplitter, Gutripper; orc great axe, twin-moon axe, chieftain's axe,
    Worldsplitter (Downward strike and Roundhouse; they split shields, as the war axe); orc maul, iron-shod maul, ram's-head
    maul, Gatebreaker (2 to 5 points of armor ignored); thrown: heavy javelin, barbed orc javelin, iron spit, Chief's skewer;
    orc throwing axe, hurling axe, skull-splitter hatchet, Bloodmoon; (the horn bows are gone since step 33g); hide jerkin,
    scrap mail, pot-iron plates, black warplate; bone cap, horned helm, iron war-mask, dread helm; hide, iron-bound and
    door shields, the skull wall.
  - Goblins (step 23h-5: every weapon line on its own four grades): shiv, notched knife, wyrmtooth knife, night-blade;
    sickle, hookblade, gutting hook, Reaper's Grin; scrap sword, sawback sword, fang sword, Grinning Edge; goblin spear,
    hook spear, barbed pike, King's sting; two-handed polearms: pole-cleaver, crow's beak, gutting glaive, Moonhook
    (Thrust, Spearwall and Sweep); thrown: darts, barbed darts, wasp darts, Widow's kiss; throwing knives, balanced
    knives, whisper knives, Nightfall knives; goblin bow, recurve bow, barb-arrow bow, Widowmaker; crank crossbow,
    spitfire crossbow, rat-catcher crossbow,
    Deathwhistle; patched jerkin, scrap-ring shirt, lizard-scale coat, shadow mail; red cap, pot helm, spiked helm,
    crowned helm; pot-lid buckler, board, bone and troll-hide shields.
  - The undead (step 23h-6: every weapon line on its own four grades): rusted sword, barrow blade, legion sword,
    grave-king's blade; barrow spear, legion spear, barrow pike, deathless spear; bearded axe, draugr war axe, rime axe,
    doom axe; flanged mace, barrow maul, mourning mace, Deathknell; two-handed: rusted greatsword, barrow greatsword,
    gravewarden's sword, draugr kingsword; barrow long-axe, draugr broad-axe, wight's axe, Hel's Harvest (Downward strike
    and Roundhouse; they split shields); thrown: grave pilum, legion pilum, barrow pilum, deathless pilum; bone, barrow,
    legion and wraith bows; grave wrappings, barrow mail, barrow plate,
    deathless plate; grave cap, legion helm, barrow visor, death-mask helm; rotted, legion and barrow tower shields, the
    King's ward.
  - Loot only. The company may use their weapons and shields, and wear the undead's armor, never the orcs' or the goblins'
    (*Whose armor fits whom*, above). No art of their own yet: weapons borrow their nearest faction weapon's
    picture recoloured (`"art_tint"`), body armor the nearest piece's layers (`"art_as"`, `Paperdoll.worn_layers`),
    helmets and shields their `"look"`. A chief of theirs carries only a named piece of its own people (the Toll-taker and
    the Tusk of the First Chief, the orcs'; the Bell of the Barrow and the Crown-helm of Hrafn, the undead's).
- **Piercing** weapons let more of a blow through the armor (5% a point): the spiked club, the war hammer and spider
  fangs 1 point, the flanged mace, the crossbow and the broodmother's fangs 2.
- **Beasts** fight with bites, fangs and tusks, wear nothing and leave no items, only some gold for their pelts.
  Step 23e: each has a second action besides its bite (Hamstring, Drag down, Web, Blinding spit) and skills of its own from
  birth, in their own branch (*Beast*: Pack hunter, Venom, Thick hide), which no mercenary can learn; the AI weighs them as
  it does the company's. The actions have painted pictures of their own (sheet E of the action icons). A deadly pack's or brood's beasts are born 3 levels above their kit's, a legendary one's 4
  (`GameData.BEAST_TIER_LEVELS`): older, bigger beasts. A legendary warband's people are born 3 levels up, as a deadly one's
  (it was 4: no late company could beat one).
  Step 23e-2, the late beasts against plate (the owner's choice, 2026-12-15: bites for the gaps, toned down, harder bites,
  bigger packs, and other dangers than the bite): every beast of a deadly or legendary pack or brood is born an **Elder**
  (`GameData.BEAST_ELDER_TIER`): +4 damage and 2 points of armor ignored, so a wolf's bite sends a quarter past the armor
  and a dire wolf's 30% (a beast's is 15%). Wargs have **Tearing jaws**: a wound **bleeds** 3 Health at the
  start of each of the target's next two turns, 3 more a turn for each new wound (at most 9: `BLEED_DAMAGE`, `BLEED_TURNS`,
  `BLEED_MOST`), never the last Health; the undead do not bleed, and **Bind the wound** stops it (the AI binds whoever bleeds
  6 or more). The deadly packs have two dire wolves, the legendary three (9 and 11 beasts); the deadly broods three spitters,
  the legendary four (9 and 11). The sheet's *Bleeding* line says how much and for how long.
  They use ready-made PixelLab art (`assets/units/beasts/`), in several looks (grey, black or red wolves, and so on);
  the ring at their feet shows their side. Every look of every beast is animated (step 23d, from Gemini
  sheets): it breathes, runs, bites (the spitting spider rears up and spits), flinches and dies (*Animated figures* below).
  Step 26: the boars come in eight looks, each animated from its Gemini sheet (`art_source/gemini/beast_sprites_prompts.md`,
  *The boars*): the wild boar brown, black, grizzled or red; the great boar brown or black; the razorback slate grey, or
  the white boar of the Celtic tales. They trot, charge, gore, flinch and die.

### Saving and loading

- **`Esc`** on the map opens the menu: save to one of the **3 manual slots** or load any save.
- The **autosave** happens by itself every new day, when entering a town,
  before and after each battle, when going back to the menu and when closing the game.
  *Continue*, in the main menu, loads the most recent save.
- You cannot save in the middle of a battle. If the game closes during a fight,
  you go back to right before it.
- If the company is wiped out, the autosave is still the one from before the last battle.
- The files live in `%APPDATA%\Godot\app_userdata\Lâminas de Aluguel\saves\` (JSON, you can open them in Notepad).
- Saves from older versions still open: members of a class with a shield get theirs, each level
  already gained becomes a skill point to choose, everyone becomes human and each town gets its people.
- Version 6 translated the game to English; older saves are migrated automatically.
- Version 7 added the world settings, climate, rivers, settlement kinds and noble houses. Older saves load as
  the old 56x36 temperate map, with every town a free town.
- Version 21 took the classes away (step 12a): the company's swordsmen and spearmen load as retired mercenaries
  and its archers as hunters, with the stats, gear, level and skills they had.
- Version 22 added traits (step 12b): older saves roll each person's race and common traits when they load, the
  same every time (seeded by the name); Tough, Frail and Iron Lungs change their sheet then.
- Version 23 added Prowess (step 12c): older saves roll it for the company when they load, the same every time.
- Version 24 renamed talents to skills and gave each company member a skill pool (step 12d): older saves draw
  one when they load, the same every time, holding every skill already learned.
- Version 25 added the company's mood (step 15a): everyone in an older save starts at 60, as if the company had
  just left a settlement.
- Version 26 added events (step 15b): an older save has had none yet; their dice start from the campaign's.
- Version 27 added the company's people (step 15c): the day each member joined (an older save: the first day),
  the members away and when they come back, how often each settlement was entered, the marks for later events and
  who each once-each event was about; an older save has none of these yet.
- Version 28 added chains (step 15d): the deserters kept on good terms, and for those away the day they left and
  whether their return is due; an older save keeps no deserter, and those away count as having left 20 days
  before their day.
- Version 29 added Endurance (step 19a): older saves roll it for everyone when they load, the same every time
  (seeded by the name), and a level up waiting to be spent gets its Endurance roll.
- Version 30 gave the skill tree its new shape (step 18a): every company member saved on an older tree gets **every
  skill point back** when the save loads (what a skill did to the sheet, like Sturdy's Health, undone) and draws a
  new pool of whole branches, the same every time (seeded by the name), to choose again. Each combatant now saves
  the tree it learned on (`"skill_tree"`, `GameData.SKILL_TREE_VERSION`), so the later parts of step 18 can do the
  same when they rework the branches. Kits (enemies, allies, escorts) keep their skills.
- Version 66 (step 40a): who plays the campaign (`"players"`, their names) and each fighter's `"player"`; older saves are played alone.
- Version 47 (step 23h-2): bows and crossbows need their quivers; the company's archers of an older save (and those away)
  get the plain one as it loads.
- Version 46 (step 23h-1): each fighter's bag (`"bag"`: `[{"id", "lost"}]`) and the eighth slot, the usable item; older
  saves load with both empty.
- Version 45 (step 23c): the named pieces found in the campaign (`found_uniques`); older saves have found none.
- Version 44 (step 20e): an injury remembers whether a surgeon halved it (`treated`); older saves' injuries are untreated.
- Version 43 (step 20d): each fighter's lasting injuries (`scars`), their penalty already in the stats; older saves have none.
- Version 42 (step 20a-3): the armor branches of eight tiers and Medium armor: every point back and a new pool once more.
- Version 41 (step 20a-1): each fighter's armor pieces keep the points they lost (`armor_wear`), and the stash keeps its worn
  copies' (`stash_wear`); older saves' armor is whole.
- Version 40 gave six of them their actions (step 18g-2): the points back and a new pool once more.
- Version 39 gave the backgrounds and the races skills of their own (step 18g): the points back and a new pool; the Health that
  five of the old ones gave (Field hand, Iron constitution...) goes with its point.
- Version 38 gave the roles their branches of eight tiers (step 18f): the points back and a new pool, as the ones before; the
  10 Health Second wind used to give goes with its point (`GameData.OLD_SKILL_STATS`).
- Version 37 adds the skills that give actions (step 18e): the points back and a new pool, as the ones before.
- Version 36 lets a weapon sit in the left hand and adds the Two weapons branch (step 18d): again the points back and a new
  pool; a second weapon whose owner no longer has the skill for it goes to the stash.
- Version 35 gave the fighting styles theirs (step 18c), the same way: the points back, a new pool.
- Version 34 gave the weapon types their branches of eight tiers (step 18b), bows and crossbows apart: as with version 30,
  everyone in the company gets every skill point back, those of skills that are gone too, and draws a new pool.
- Version 71 brings the animals' collars and coats (step 43b): `"trappings"`. Older saves' animals wear none.
- Version 80 is for the centaurs' own slots (step 45a): `"barding"` and `"hooves"` in a centaur's `"equipment"`. An older save's centaurs get plain shoes and no barding.
- Version 79 is for the peoples' own animals (step 43f): four kinds more, which an older game would drop. Older saves need nothing.
- Version 78 is for the fighting pit (step 42f): a town's `"bouts"`, `"pit_day"` and `"pit_fought"`. Older saves' pits lay out their first bouts on the next visit.
- Version 77 is for wealth that moves (step 42e): a town's `"roots"`, `"fortune"`, `"fortune_day"`, `"works"`, `"shut"`, `"seen_places"` and `"seen_wealth"`. Older saves' settlements begin from the wealth and the places they have, all of them known where the company has been.
- Version 76 is for the monsters on the leash (step 43e): `"gate_days"` and `"stare_days"`, when each settlement last took notice of them. Older saves have none.
- Version 75 is for taming (step 43d): the `"cage"`, the `"young"`, `"danced"` (the day each settlement last paid to see a beast dance), a fighter's `"second_pet"` and an animal's `"raised"`. Older saves have none; their hunters and trappers get the *Handling* skills in their pool.
- Version 74 is for the houses of money, the stables and the training ground (step 42d): a town's `"orders"`, `"orders_day"`, `"hall"` and `"hall_day"`, and the `"xp"` somebody away is being taught. Older saves' trophy houses and halls lay out their first on the next visit.
- Version 73 is for the church, the bathhouse and the alchemist (step 42c): a fighter's `"blessed"` (the last day it holds), the campaign's `"unmourned"` (the fallen no mass has been said for) and `"bathed_day"`, a town's `"alms_day"`. Older saves have none of it.
- Version 72 lets the animals grow (step 43c), in the fields the people have (level, XP, skills). Older saves' animals begin at level 1.
- Version 70 brings the arms shops (step 42b): a settlement's `"shops"` (what each has laid out, and since when) and its market's `"find"`. An older save's shops lay out their first stock on the next visit.
- Version 69 brings the company's animals (step 43a): a fighter's `"pet"`, the resting `"pets"`, a settlement's `"kennel"` and `"kennel_day"`. Older saves have none; their kennels fill at the first visit.
- Version 68 gives settlements their wealth and the places drawn for them (step 42a): each has its `"wealth"`, `"facilities"` and `"heard"`. An older save draws them from its land when it loads, the same every time; about half its towns lose their surgeon.
- Version 67 lets warbands and garrisons scale with the company (step 44a): each has its `"size"`, `"share"`, `"own"` number and
  `"numbered"`. The bands and lairs of an older save keep the fighters they had; the new ones scale.
- Version 33 added practice (step 22c): each person's `"practice"`, `"practice_deeds"` and the `"level_lessons"` of a
  level up waiting. Older saves start with none, and a level up waiting gets its two stats from the life before, the same
  every time (seeded by the name).
- Version 32 gave the backgrounds our own names (step 22b): each old one becomes its heir (Beggar → Rat-catcher,
  Gravedigger → Barrow-warden, Caravan hand → Drover, Pit fighter → Fair champion, Retired mercenary → Border veteran,
  Squire → Castle guard, Sellsword → Free lance, Raider → Reaver, Deserter → Turncloak, Poacher → Trapper, Militiaman →
  Watchman; `GameData.OLD_BACKGROUNDS`), with the stats, traits, gear and skills they had.
- Version 31 gave the traits two sides (step 22a): the old common traits become the new ones (Iron Lungs → Deep
  breather...), and the five that went for good (Tough, Frail, Quick, Slow, Clumsy) are each replaced by another,
  the same every time (seeded by the name), their Health or AP taken back. Each person now saves a `"grudge"`, a
  `"home_region"` (older saves: where the company is when they load) and `"days_from_home"`.
- Version 8 added the enemy factions and their lairs. In older saves every warband stays a bandit warband,
  and lairs are placed when the save is loaded (the same ones every time).
- Version 9 added men and women and their looks, and the new weapons. Everyone in an older save is a man, with
  a look picked from their name (the same one every time).
- Version 10 added the skill tree. Skills learned before it are kept, even a level-4 or level-6 skill without
  the one before it in its branch.
- Version 11 gave contracts a deadline, the settlement that pays and rumours about the warband. A contract in an
  older save gets a fresh deadline from the day it is loaded.
- Version 12 let the company hold several contracts and the boards post several offers. Version 13 gave
  contracts a kind; contracts in older saves are against a warband.
- Version 14 added the standing with settlements and houses; an older save starts Neutral everywhere, except
  where it sold a stolen treasure.
- Version 15 added Glory; an older save gets 3 for each battle won.
- Version 18 gave everyone seven gear slots (one `equipment` list instead of a weapon, armor, helmet and shield
  field). An older save puts each piece in its slot and leaves legs, feet and accessory empty.
- Version 19 made legs and feet items. Everyone in an older save puts on their people's basic trousers and boots,
  so no stat moves. Version 20 added the accessories.

### Language

The game can be played in **English** or **Brazilian Portuguese**. Choose in **Options**, in the main menu or in
the pause menu (`Esc` on the map). The choice applies at once and is remembered in
`%APPDATA%\Godot\app_userdata\Lâminas de Aluguel\settings.cfg`, apart from the saves. The first time,
the game picks Portuguese if the computer is set to Portuguese, and English otherwise.

Names given when something is created stay in the language of that moment: mercenary epithets ("the Red" /
"o Ruivo"), warband names, castles and noble houses. Everything else (menus, items, the contract board, save
descriptions) follows the current language.

### Screen and window

The game draws its interface on a canvas of at least 1280x720 and scales it to the window. A screen of another
shape gets a bigger canvas instead of black bars: an ultrawide screen shows more map to the sides, a 16:10 one
more map above and below. The top bar, the side panel and the bottom bar stay on the screen's edges, and the
battle board sits in the middle of the room they leave.

**Options** (in the main menu, or in the pause menu: `Esc` on the map) has, besides the language:

- **Window**: *Windowed* or *Fullscreen*; fullscreen plays at the screen's own resolution, which its button names
  ("Fullscreen (1920×1080)"): Full HD, 1440p and 4K all work there, the interface scaled to fit.
- **Window size** (windowed): *Fit to screen*, the default, is the largest 16:9 window that fits the screen it
  is on (below the taskbar, with room for the title bar), centred; or a fixed size (1280x720, 1366x768,
  1600x900, 1920x1080, 2560x1440, 3840x2160). A size too big for a window on this screen (a 1920x1080 window on a
  1080p screen leaves no room for the title bar and the taskbar) is greyed out, its tooltip pointing to Fullscreen.
- **Interface size**: 100%, 90%, 80% or 70%. A smaller interface shows more of the map, and everything is drawn
  smaller. A size that would draw the canvas smaller than the screen's own pixels (too small to read) is greyed
  out: on a 1080p screen the smallest is 80% in a fitted window and 70% in fullscreen; on a 1366x768 one, 100%.
- **Battle**: *End the turn by itself when nothing is left to do* (yes by default), or wait for `Space`; and the
  *Animation speed*, 1× (the default), 2× or 4×, for everything that moves in a battle.

- **Tips**: *Yes* (the default), *No*, or *Show them all again* (see *Tips* below).

The choices apply at once and are remembered in `settings.cfg`, next to the language.

Every window stays inside the screen: when its content is taller than the room it gets, it scrolls. Long texts
wrap; a line that has to stay on one line (a name in the roster, a race trait) ends in "..." and shows the
whole text when you hover over it. Tooltips wrap at about a third of the screen's width.

**Tips** (step 39a, `Tips`, `TipView`, design in `docs/tutorial.md`): a small window explains a thing the first time it matters:
the map of a new campaign, a settlement, a contract giver's talk, a contract held, a warband within 7 tiles (or one you go after),
the first battle won. Step 39c added ten more: something to choose after a level, the wounded, those who fall, an event, food for
three days or less, gold for two days of wages or less, somebody unhappy, a market with goods to trade, the first change of season,
the first change of standing. Each comes once for the player, not once a campaign (`settings.cfg` keeps those read); those that do
not answer what has just happened wait half a day after the last one read, so they never come in a row. Step 39b added seven in
battle, on a turn of yours, over the foot of the side panel: an enemy in sight, one beside the fighter (the amber edge), a nerve
gone, armor struck, a clear shot, a shield from the second round on, nobody in sight; one a turn and four a battle at most
(`Tips.BATTLE_MOST`), taken away by a blow, a step or the turn's end. Over the map it stands
at the lower left and **time waits for it**; a settlement's or a talk's stands beside the window. `Space` or *Got it* closes it; so
does moving on (a journey, camp, another window) once it has been up a second. *No more tips* turns them off. The tests, the AI
playing by itself and the screenshots show none, but for `--tips=ID`. **Help** (`HelpView`: `F1` on the map, the pause menu, or its
button in the battle's key list) has every tip by group, to read again.

**Terms explain themselves** (step 21a): every game term (the stats, Action points, Range, Fatigue, Morale, Mood, Prowess,
XP, Glory, Standing, Wages, Armor, Injuries, Scarred for good) has one text, the same in every tooltip: what it is and what
changes it (`Glossary`, `scripts/data/glossary.gd`). The battle panel and sheet show it on every stat's name and value, the
Company screen on every stat's name (with its practice), the map panel on the wages, the top bar and the Company screen on
Glory, and the Prowess flames under their own numbers. In the battle log and in an event's list of changes, a term is
underlined: hover over it for its text (the first time it appears in a line).

**The Company screen explains every number** (step 21b). Each stat's tooltip opens with where it comes from, summing to the
number shown: "Defense 25: 15 own, +10 Wooden shield", with what traits and skills added once, the shield, the accessories,
the bonuses of traits, the background and skills, passing injuries and scars (`Combatant.stat_breakdown`); Attack and Aim
add the bonuses to hit that count only in battle. Then the stat's glossary text, then its practice. The title line explains
the wage (where it came from, what raises it), the XP line the level and what XP is. Each gear row's tooltip has the item's
full numbers and what it is (`GameData.item_details`); each stash item says, under it and in its tooltip, what it changes
from what is worn in its slot: "Against Spear: most damage +6, range -1, fatigue +1" (`GameData.item_compare`).

**The world explains itself too** (step 21c). The top bar: Gold (what fills and empties it, the day's wages), the time (when
it passes) and what the company is doing (and the key for the other). The side panel: each member's level, wage, Health,
injuries and mood. The map's hover: how much longer a tile takes to cross ("×2 the time of open ground"), a warband's
strength in numbers and what it means, what a lair does, what your standing pays and costs at a settlement. The settlement
window: what its kind offers, its people, the standing's levels (`Reputation.levels_tip`: each level's factor, no work at
Hostile and below, the militia from Liked, one more offer from Trusted, what deeds move it), a recruit's price and wage,
the inn's price, the contracts the company can hold. The market: each item's full numbers, what it changes for those who
wear something in its slot, grouped by what they wear (`MarketView.company_compare`), and where its price comes from. The
journal: each contract kind's task, how the reward is set and paid, what failing costs. The relations window: every Glory
tier and what wins Glory (`Glory.tiers_tip`), each house and each standing.

**And so does a battle** (step 21d). Every stat on the side panel and the full sheet opens its tooltip with its numbers and
where they come from (`BattleHUD.stat_tip`): the sheet's breakdown, then what this battle adds to a Defense (the Shield
Wall, a Parry, the Sword song, a split shield, the skills of the moment: `defense_parts`), the AP left this turn, the
weapon's range, the morale; Health on its bar. The weapon's line has the item's full numbers and their own blow with it;
the shield's line every mark, one a line, each saying what it does (`marks_tip`: Shaken and Fleeing in numbers, the Shield
Wall, and what a stance or a blow left). Hovering a unit with nothing else to say shows its marks; hovering a tree, a rock,
a fence, a hut or crates says what it does (nobody stands there, no shot or long reach passes it, the Forest-born shoot
through trees, a flyer can land on the low ones), and your own snares (`Battle.tile_tip`). The end window's columns say
what they count, XP in numbers (`BattleHUD.end_column_tips`).

**Menus and events too** (step 21e). The main menu's buttons, each preset of the world setup (`WorldSettings.PRESET_DESCS`)
and each slider (`FIELD_DESCS`), the seed and the preview, and every option say what they do. An event's choice says, on
hover, only who takes it (by name and what opens it to them, or how they are picked: "the best shot"; `Events.choice_tip`).
What a choice costs, its odds and what it may bring or cost stay hidden: the player finds out from the outcome (the owner,
2026-12-14).

**Nothing that names a term goes unexplained** (step 21f): the contracts test opens every window of the world for real
(the map's bars, a town, a castle, a village, the market, the Company screen, the journal, relations, the options, an
encounter, a lair, an event) and the battle input test the battle's panel, sheet and end window; every label that names a
game term must have a tooltip, on itself or on the row it sits in (`tests/tooltip_audit.gd`, which prints those that do
not). On the battle sheet, trait and skill descriptions show their terms hoverable too.

### Battle

| Action | How |
|---|---|
| Move | Click a blue tile |
| Pick an action (from the gear in hand: the weapon's blow first) | `1`, `2`... or its button at the bottom left (hover one: its AP and what it does). An attack stays picked, also on that fighter's next turns; its key again, `Esc` or a right click takes it back. A stance or a shout (Shield Wall, War Cry) or a Roundhouse happens at once |
| Attack | With an attack picked, click an enemy (red: those it strikes from here); with the weapon's own blow, an enemy out of reach is walked to first (a way past a free attack asks first). With nothing picked, a click on an enemy only says to pick an action |
| Pick the next / previous enemy you can strike this turn | `Tab` / `Shift+Tab` |
| Use the picked attack on the picked enemy (or the one under the mouse) | `Enter` |
| See hit chance / damage | Hover over the enemy (out of reach: the path to strike it from, and the AP left) |
| Everyone's odds and the enemies' reach | Hold `Alt` |
| A unit's full sheet (gear, trait, skills, wounds) | Right click on it or on its portrait in the turn order (`Esc` or any click closes it) |
| The whole board, or close up (step 34-0) | The mouse wheel (up: a step closer, where the mouse is; down: a step back, to the whole board) or `Z`; a large battle's board has a step between the two (44b) |
| Let fighters act on their own, or take them back (step 44d) | `O` or the *AI* button |
| Bring the view to a fighter (step 44b) | A click on their portrait in the turn order; `C` for whoever acts |
| Move the view, close up | The arrow keys, dragging with the right or middle mouse button, or the mouse at the window's edge |
| Wait (move your turn to the end of the round) | `W` or the *Wait* button |
| End turn (or close the tip shown) | `Space` or the *End turn* button |
| Hurry the enemies' and allies' turns | Hold `Space` while they act |
| Retreat from battle | *Retreat* button (asks for confirmation; `Esc` cancels) |
| Every battle key, and Help | `F1` or the `?` button by the hint |

- **Actions come from the gear** (step 17a, `GameData.ACTIONS`, design in `docs/actions.md`): everyone can use
  what they hold, with no skill. The weapon's own blow comes first, named by its family (Slash for swords, Thrust
  for spears, Chop for axes, Downward strike for the war axe and the woodcutter's axe, Bash for maces, Stab for daggers, Shoot for bows and
  crossbows), its button showing the weapon; then the weapon's other actions, the shield's, and last those a skill
  gives (War Cry). Each weapon and shield lists its actions in its summary (the market, the Company screen, the
  sheet). The first list (step 17b; the waits are first guesses, for 17e):

  | Action | Comes with | Cost | Wait | What it does |
  |---|---|---|---|---|
  | Parry | swords (not the greatsword) | 3 AP | | +20% defense against blows (not arrows) until their next turn |
  | Headsman's cut | the greatsword | a blow's AP + 1 | 2 | half again the damage, at 15% less to hit |
  | Levelled spear | spears | 4 AP | | until their next turn, a free attack on each enemy that steps into the spear's reach (once each); a hit stops a charge, at 1 tile too: it does not strike |
  | Sweep | the war spear | 4 AP | 3 | an enemy next to them: no damage, a hit costs them 3 AP on their next turn |
  | Hook shield | axes (not the war axe) | a blow's AP | 2 | a blow that ignores the shield, at 10% less to hit; a hit leaves it hooked aside (it counts for nothing, for anyone) until their next turn |
  | Roundhouse | the war axe and the woodcutter's axe | a blow's AP + 1 | 2 | a blow at every enemy next to them, each at 10% less to hit |
  | Ring the helm | maces and flails | a blow's AP + 1 | 3 | a hit also costs the target 2 AP on their next turn |
  | Open the wound (step 33b-2) | cleavers | a blow's AP + 1 | 2 | at 10% less to hit: meets the armor one condition more worn, and any Health into flesh bleeds |
  | Pull down (step 33b-2) | polearms | a blow's AP | 3 | the hook drags the target a tile closer (if free); a hit costs it 3 AP on its next turn |
  | Find the gap | daggers | a blow's AP | 2 | -20 to hit, but all of it goes straight to Health (step 33b-1) |
  | Aimed shot | bows | a shot's AP + 2 | 2 | a shot at an enemy in reach at +20% to hit |
  | Point blank | the crossbow | a shot's AP | 2 | a shot at an enemy exactly 2 tiles away, at +20% to hit |
  | **Answering steel** | swords, with its skill | 3 AP | | until their next turn, the first blow that misses them draws a free attack back, if the sword reaches |
  | **Stake down** | spears, with its skill | a blow's AP | 3 | a hit pins the target: it cannot move on its next turn (a push tears it loose) |
  | **Make kindling** | axes, with its skill | a blow's AP | 2 | a hit splits the target's shield: it defends half for the rest of the battle |
  | **Break their nerve** | maces, with its skill | a blow's AP + 1 | 3 | at 10% less to hit; after a hit the target holds on a Resolve roll or loses a step of morale |
  | **Last kindness** | daggers, with its skill | a blow's AP + 1 | 2 | double damage to whoever is reeling, staked down or below a quarter of their Health; half to anyone else |
  | **Rain of arrows** | bows, with its skill | a shot's AP + 2 | 3 | aimed at a tile: a shot at everyone on it and next to it, friends too, at 20% less to hit, over whatever is in the way |
  | **Bolt through** | the crossbow, with its skill | a shot's AP + 1 | 2 | a bolt that hits goes on to the enemy in line behind (up to 2 tiles), with a roll of its own |
  | **By the collar** | a one-handed weapon and no shield, with its skill (Free hand) | 3 AP | 2 | an enemy next to them: no damage; a hit trades their places and costs them 2 AP on their next turn |
  | **False blow** | the same, with its skill | 2 AP | 2 | an enemy in reach, +20% to hit: no damage; a hit opens their guard, no defense at all (stat, shield, wall or stance) against the next attack, whoever makes it |
  | **Whirl of steel** | two weapons, with its skill | the right hand's blow + 2 AP | 3 | both weapons strike every enemy next to them, each at 10% less to hit |
  | Shield Wall | shields | 4 AP | | +15% defense until their next turn |
  | Shield shove | shields | 3 AP | 2 | an enemy next to them pushed one tile straight back if it is free; no damage |
  | Shield bash | the buckler | 4 AP | | 2-5 damage to an enemy next to them whatever the armor, and a push one tile straight back if it is free |
  | Slip past | its skill (On the move) | 2 AP | once a turn | one tile to a free one beside them, with no free attack on them |
  | Trade places | its skill (Vanguard) | 3 AP | 2 | they and one of their own side next to them change tiles, no free attack on either |
  | Call them out | its skill (Vanguard) | 2 AP | 2 | an enemy next to them, no roll: on its next turn it can strike nobody else |
  | Heels in the mud | its skill (Survivor) | 2 AP | | until their next turn nothing pushes them, swings them round, stakes them down or costs them AP; it goes with a stance |
  | Bind the wound | its skill (Survivor) | 4 AP | | 6-10 Health back to one of their own side next to them or to themselves, and stops any bleeding (step 23e-2), each person once a battle |
  | Sound the horn | its skill (Leadership) | 5 AP | once a battle | every ally on the field +10 Resolve until their next turn; the shaken and fleeing roll to recover a step |
  | War Cry | its skill (Veteran) | 5 AP | once a battle | every enemy within 3 tiles rolls Resolve (+10) or loses a step of morale |
  | Cast the net | its skill (Fisherman) | 4 AP | once a battle | an enemy up to 3 tiles away in plain sight, whatever the weapon: no damage; a hit keeps it from moving on its next turn, and everyone hits it 10% more often until then |
  | Dirt in the eyes | its skill (Reaver; some raiders know it) | 2 AP | 2 | an enemy next to them: no damage; a hit makes it strike 20% less surely until the end of its next turn |
  | Set a snare | its skill (Trapper) | 3 AP | once a turn, twice a battle | on a free tile beside them: the first enemy to step (or be pushed) there stops and loses 2 AP |
  | Bitter draught | its skill (Herbalist) | 3 AP | once a battle | an ally next to them gets 20 fatigue back |
  | Play dead | its skill (Mummer) | 3 AP | once a battle | until their next turn no enemy strikes at them while someone else of their side is near enough to reach; they get no free attacks themselves |
  | Wind rider | its skill (Winged) | 0 AP | once a battle | 4 more tiles that turn at no AP, if they can fly |

  **The skills' actions** (step 18e): a *Slip past* is picked and then a tile beside them; *Trade places* and *Bind the wound*
  are picked and then one of their own side (the tiles light up in blue); the rest happen at once or at an enemy. The pick is
  taken back after those on a tile or a friend.

  **The third actions** (step 18b, the bold ones; `GameData.THIRD_ACTIONS`): one per weapon type, for every weapon of it,
  those with actions of their own too. Only who knows the skill at tier 6 of that weapon's branch has it: it comes
  after the weapon's other actions, and the weapon's summary names it ("with its skill: ..."). The Rain of arrows is
  picked like an attack, then aimed at a tile: the tiles it would fall on light up in orange under the mouse, the
  tooltip gives everyone's odds, and it asks before shooting at your own. An arrow that hits a friend earns nothing.

  One stance at a time (Shield Wall, Parry, Levelled spear, Answering steel); each ends at the fighter's next turn, and so does a hooked
  shield. AP lost to a Ring the helm or a Sweep comes off the start of the next turn (the log says so). The sheet and the
  side panel show the stance and what a blow left; a small badge by the health bar shows a Parry, a Levelled spear or an Answering steel, and a stake at the feet
  whoever is staked down; a split shield, dents and what a mastery gave are told there too.
  Hovering an enemy with
  an attack picked shows that attack's chance and damage (and for a shove, whether there is room to push). The bar
  keeps the board's width: from three actions the keys leave the labels (they stay in the tooltips, and still
  work), the turn buttons' too; from four a button with a picture shows only that, and from eight (two weapons, step 18d) they are narrower still, the more the narrower; `0` is the tenth's key.
- **Holding `Alt`** shows, over each enemy, the chance to hit them from where your man stands and the damage
  of a blow (a gold frame: he can strike them now), and tints red every tile the enemies could strike on
  their next turn (each walks what its AP allows while keeping enough for a blow, then reaches out with its
  weapon).
- Hovering a portrait in the turn order lights that unit up on the board; hovering a unit lights up its portrait.
- Under each health bar, a thin grey bar shows the armor left of its whole (step 20a-1), emptying as it wears; step 20b
  splits it in two, the head's (the helmet, a warmer grey, on the left, as wide as its share) and the body's. The panel and
  the sheet show `20/28, head 8/8` (on a line of its own over the other stats since step 23b, so the late game's armor fits), and the tooltip says where the points come from and how often the head is hit. The
  odds of an attack add a line for the body, `Armor: -6-9  (target armor: 20 of 28)`, and one for the head,
  `Head (20%): 9-13 damage, helmet -2-3 (8 of 8)` (or `no helmet`).
- `Tab` goes through the enemies your man can strike this turn: those in reach first (best chance first), then
  those he can walk to. The picked one shows its tooltip as if hovered, until the mouse moves.
- When your man has nothing left to do (no move, no blow, no ability), his turn ends by itself; with that option
  off (Options, *Battle*) he waits for `Space`.
- Before each enemy's or ally's blow, the striker and the struck light up and the board stops for a moment, so
  you can follow who strikes whom. The animation speed (Options, *Battle*) and holding `Space` shorten it, like
  every animation.
- The **combat log** gives each roll against the chance: "hits Theodore (69%, rolled 41): 14 damage", or "misses
  (65%, rolled 70)". Names are in their side's colour (blue the company, green its allies, gold the one to
  protect, red the enemy); hovering one lights up that unit on the board.
- A **heavy blow** (30% of the target's full health or more) flashes the target white and shakes the board a
  little. Floating words mark a kill (*Killed!*), a man who wavers (*Shaken!*) and one who breaks (*Fleeing!*).
- The **end window** lists every man of the company: damage dealt, kills, damage taken and the XP gained (▲: a
  new level; the dead and a defeat gain none), then who leveled up, the fallen, the allies and the loot.
- Each round, everyone acts once, in order of **Initiative**, less half the fatigue they have built up (step 19c;
  the gear takes nothing off it since 19b).
- On your turn, each combatant has **9 AP**. Moving costs **2 AP per tile** (1 with the Seven-league stride; centaurs move 2 for free; the winged fly);
  attacking costs the weapon's value.
- **Fatigue** (step 19c, `docs/fatigue_and_injuries.md`): besides AP, everything costs effort. A tile costs **4**
  (free tiles too: they are free of AP, not of effort); a weapon's blow **7** (dagger), **8** (bow, crossbow, a
  beast's bite), **10** (sword, spear), **13** (axe, mace) or **20** (a two-handed melee weapon; step 19e's numbers,
  up from 5, 6, 8, 10 and 15); the actions their own (Shield Wall,
  Levelled spear, Shield bash and Sweep 10, Parry and Shove 8, War Cry 15) or the blow's and a little more (Headsman's cut
  and Roundhouse +8, Aimed shot +4, Ring the helm +3, Hook shield +2; the third actions +4, Break their nerve +5, Rain of arrows +8, the
  Answering steel 10). It builds up to the **pool** (Endurance less the gear's
  fatigue, see *Progression*): an action that would take it past is greyed out ("Too tired: 8 fatigue needed, 5
  left."), the walk stops short, and at the most they are **exhausted** and can only catch their breath. **10**
  comes back at the start of each of their turns (15 before step 19e: a fighter who struck every turn never tired). **Catch breath** (every fighter's last action, 0 AP): it ends the
  turn and gives back **15** more at once; each enemy next to them gets a free attack first (the owner's rule).
  Fatigue resets every battle. **The undead never tire.** A thin amber bar under the health bars fills as it builds
  up (red when exhausted); the side panel and the sheet show "Fatigue 34 / 70" with a tooltip, and the tooltips of
  moves, blows and actions say what they cost and what is left. **The first fatigue skills** (step 19d): Hardy
  (survivor) gives back 5 more each turn, Quick feet (footwork) makes a tile cost 1 less, Hips, not arms (two-handed) a
  two-handed blow 4 less (and the actions built on it), and Second wind (survivor) gives back half the pool once a
  battle, at the start of a turn with three quarters of it spent; none makes a step or blow cheaper than 1 (but Light step, in light armor, makes
  a step free of it). Step 18f added In step, Walks it off and Nothing wasted. Waiting does not bring the breath back, nor wear
  a cooldown down, a second time in the round. The
  sheet's fatigue tooltip names the skills that change it. **The AI plans with it** (step 19d, `BattleAI`): every
  attack is weighed less its fatigue, dearer the more tired it would leave them (so a tired fighter takes the cheaper
  blow and keeps the heavy specials for a target worth them); it walks only as far as leaves the breath for its
  blow; it catches its breath at the start of its turn when it cannot strike anyone this turn and is half spent (or
  cannot afford its blow), and at the end of a turn with nobody next to it, when it has more fatigue than its next
  turn gives back; it takes a stance (Shield Wall, Parry, Levelled spear) only if it still leaves the breath for its
  blow at the start of its next turn (step 19e: otherwise a tired shield-bearer walled up with every breath that came
  back and never struck again). Catch breath has its painted icon (a sword planted in the mud, breath steaming over the hands on its pommel).
- Everyone **passes through their own side's people** (the company and its allies alike, enemies through enemies),
  but cannot stop on them; never through an enemy or a cargo wagon. A free attack that hits while passing through
  an ally lets the move go on to the next tile where it can stop.
- **Hit chance** = Attack − the target's Defense (with the shield) + weapon bonus. Each ally next to the target gives **+10%** (surround; +20% for one with Battle sense).
- **Bows** lose 5% per tile from 4 tiles away on.
- **Damage** (step 20a-1): the weapon's roll, split by the target's armor while it lasts (see *Armor that wears down*);
  at least 1 on Health. A hit on the head (step 20b: 20% in melee, 15% a shot) does a quarter more and meets the helmet alone.
- **Two-handed spears and polearms** reach 2 tiles: you can attack from behind an ally. A **one-handed spear** reaches 1 (the owner, 2026-12-24; every spear reached 2 before): the reach is what giving up the shield buys. In return its blow costs 4 AP, a two-handed one's 5.
- The battlefield depends on where the fight happens: a **forest** has many trees, **hills** many rocks, a **swamp** pools and mud,
  a **lair** is cramped with both, and a fight at a settlement's walls (a raid, see *World map*) is among
  its **fences, huts and crates**. However crowded, every battlefield leaves the melee a way through: at least
  three lanes that share no tile cross it from one deployment edge to the other (`BattleGrid.MIN_LANES`; six on the
  16 rows of today's board, `BattleGrid.min_lanes`), so one man standing in a gap never shuts a side out.
- **The board** (step 34-0, the owner, 2026-12-19: room for the late fights' many fighters) is **24 tiles by 16**, twice
  as wide and as tall as the first one (12 by 8). It opens on the whole board, at half size (on the 1280x720 canvas each
  art pixel is then one screen pixel, so the art stays sharp); the mouse wheel or `Z` brings it close up at full size,
  where the mouse is, and back. Close up, the view follows whoever acts (when they stand outside its middle) and moves
  with the arrow keys, a right or middle drag, or the mouse at the window's edge. The labels over the fighters (the odds
  under `Alt`, the floating words) keep their size at either zoom.
- **A larger battle has a larger board** (step 44b, the owner; `BattleGrid.size_for`, `Battle.map_size`): 24 by 16 up to 32 fighters, both sides and
  allies together, and about 12 tiles for each beyond that: 28 by 18 for 40, 34 by 22 for 60, 38 by 26 for 80, 54 by 36 for 160, 72 by 48 at the most. The front
  lines start as far apart as ever; the room goes to the sides and behind. It opens at half size on its middle, and the wheel has a step farther out, to
  the whole of it. Lines that three columns do not hold stand deeper.
- **On their own** (step 44d; **O**, or the *AI* button by the hint): the AI gives a fighter's orders, for this turn, until taken back, or for everybody; the turn order marks them. On your turn O opens the window again; while others act it takes everybody back, from
  their next turn on. An animal does as its handler. Each such turn is one order (`"auto"`, `BattleOrder`), so a friend's PC and a recorded battle follow it; who is on their own is only this PC's (`Battle.on_own`).
- **Animals** (step 43a, `Pets`, `BattleMechanics`): a led animal begins at its handler's heel, off the field, where nothing can touch it. **Loose the animal** (3 AP) puts it on a free tile within 3; from the next round it takes turns of its own,
  under the orders of its handler's player. **Call to heel** (2 AP, the animal next to them) takes it off again, as hurt and as tired as it was, to be loosed later. The slot stays taken until it dies.
  - **The Noose** (step 43d; 5 AP, whoever tames, with the kit and an empty cage): at a wolf or a wild boar next to them that is **under a third of its Health and held, netted or off balance**. 25% for a wolf and 20% for a boar of the tamer's level, 5% more or less for each level between them, 10% more for a
    bear-leader, never under 5 nor over 75; shown over the beast. Caught, it leaves the field, counts as brought down, and comes home from a won battle, or a retreat its catcher lived through. A miss, and it strikes at once. The AI never tries.
  - **The tamed ones** have their wild kind's three actions and two passives, *Bond* (not *Drill*) and a branch of their own. **Wolf**: *Bite and gone* (Harry ready sooner), *Cuts the string* (Hamstring 10% surer, nearly a full bite), *The blind side* (20% after Circle the prey, not 10), *One of the pack* (10% surer beside its handler's
    enemy), and the action *Two hunters*: a bite, and its handler strikes the same enemy too, if they reach. **Boar**: *A longer run* (Charge 2 tiles more), *Caked in mud* (armor +12), *Neck like an oak* (Toss 10% surer and sooner), *Worse when hurt* (Bristling 5, not 2), and the action *Under the rim*: past shield and wall, and the
    shield is useless until its bearer's next turn.
  - **The monsters** (step 43e), the same way: their wild kind's actions and passives, *Bond*, and five skills of their own, the fifth an action. **Spider**: *Thicker thread*, *A longer drop*, *Slow poison*, *Feels the thread*, **Silk bandage** (a friend's wound: 8 Health and no more blood). **Gold ant**: *Carries farther*, *A new hill* (Swarm counts
    anybody), *Digs deeper*, *Ten times its weight*, **Undermine** (an enemy within 3, no roll: stuck, and 2 AP lost). **Warg**: *A longer bound*, *By the scruff*, *One pack* (Pack leader reaches its handler and the company's animals), *They all come* (so does Call the hunt), **Cull the stray** (half as much damage again at whoever stands alone).
    **Great boar**: *A wider path*, *Resin and mud* (armor +15), *A ton behind it*, *Sire of them all*, **Broadside** (shots at friends beside it 30% less sure). **Spitting spider**: *A truer eye*, *More where that came from*, *Down to the bone*, *Up the wall*, **Eat the blade** (a weapon does a quarter less for the battle). **Ant soldier**: *Jaws like
    a vice*, *Any friend is brood*, *Slow and sure*, *Its own queen*, **Carry them out** (runs up to 3 tiles with a friend, away from the enemy, no free attacks).
  - **War dog**: *Worry the heels*, a bite for 70% that makes the target's next step cost 2 AP more; *Fetch* (4 AP), runs to a fallen enemy within 5 and back with their weapon, for its handler's bag (that weapon is no loot then); *Underfoot*, enemies next to it are 10% less sure
    against anybody else. **Bull mastiff**: *Take the arm*, a bite for 60% that holds (no step) and makes the held one 15% less sure; *To the knees*, only on one it holds: off balance, and the next blow lands on the head; *Dead weight*, only a wound, or
    being pushed off, opens its jaws. All of them: *Faithful*, below.
  - **The breeds** (step 43b), each with two actions and a passive no other fighter has. **Elkhound**: *Bay*, an enemy it sees within 6 is seen by all until the end of their next turn, and shots at them are 10% surer; *Nose down*, finds everybody hidden within 6; *Smells the grave*, no fear of the
    undead and 2 more damage to them. **Wolfhound**: *Run down*, up to 6 tiles straight at an enemy, 1 more damage a tile, 2 to who flees; *Turn the quarry*, half the damage and the target a tile toward its handler; *Long legs*, two free tiles a turn. **Steppe sheepdog**: *Watch over* a friend within 2:
    the first enemy to strike them by hand is bitten at once, if it can get to him in 3 tiles; *Stand him off*: until the end of his next turn he cannot step up to the one it guards and is 10% less sure; *Thick ruff*, the first wound of a round halved. **War hog**: *Shoulder a gap*, shoves an enemy (and
    their neighbour, if need be) aside and takes their ground, 40% of the damage and AP lost; *Squeal*, every other beast within 3 tests its nerve, the company's too; *Lard*, no blow costs it AP. **Caracal**: *Over their heads*, a leap of 3 over whoever is in the way, 25% likelier to the head; *Go for the
    hand*, an archer or thrower it hits cannot shoot on their next turn; *Lies flat*, loosed beside cover it begins hidden.
  - **The peoples' own** (step 43f). **Mine badger**: *Up from below*, underground to an enemy within 4, past anybody, and no shield counts; *Go to ground*, until its next turn no shot hits it and blows by hand are 20% less sure; *Loose skin*, whoever wounds it by hand is clawed at once, once a round. **White hound**: *The far cry*, an enemy 4 to
    8 tiles away tests their nerve, 5% harder for each tile beyond four; *Lead astray*, an enemy within 5 whose nerve fails follows it 2 tiles out of their line; *Treads on nothing*, no free attack on it, ever. **Hunting eagle**: *Stoop*, on an enemy 3 to 7 tiles away over anybody, 130% of its talons, and up again out of reach; *Wings in the face*,
    whoever is hit gives nobody a free attack until the end of their next turn; *On the wing*, it flies, and blows by hand are 10% less sure. **Coursers**: *One each*, a bite and a quarter at an enemy beside them and at another within 2; *Between them*, blows by hand at an enemy are 10% surer for everybody else; *Two of them*, a plain bite is followed by
    another, above half of their Health.
  - **What they learn** (step 43c; `GameData.SKILLS`, the branches `pet_...`; levels 3 to 7 in this order). **Bond**: *Two on one* (its handler 8% surer of an enemy beside it), *Comes when called* (to heel from 3 tiles, 1 AP), *One temper* (its handler's Resolve, if higher), *Eats from the hand* (what lowers its handler's
    mood does it half as much), *Will not leave them* (a handler who falls with it on the leash or within 2 tiles is found alive 25% more often). **Drill**: *Loosed running* (acts in the round it is loosed), *Low to the ground* (shots 10% less sure), *Used to steel* (a coat never slows it and gives a quarter more), *Knows the word*
    (longer waits a turn shorter), *Old campaigner* (+15 Resolve, heals twice as fast).
  - **Each breed's own**: four that better its gifts and actions, and a third action. **War dog**: Worry the heels at full damage, Fetch from farther for less, two dogs' worth on the night watch, Underfoot 18%; ***Cold nose***: a friend beside it takes heart by a step and sheds 15 fatigue. **Mastiff**: 4 Health a turn off whoever it
    holds, who is 25% less sure; 20% on the leash; To the knees surer and sooner; ***Drag him out***: backs away up to 2 tiles with whoever it holds. **Elkhound**: Bay from 9 tiles, worth 18%; its own bite 15% surer of whom it bayed at; 2 tiles of sight on the leash; ***Hold at bay***: an enemy beside it cannot move and is 20% less sure of
    it. **Wolfhound**: Run down 8 tiles, Turn the quarry 2, three free tiles, 20 Initiative on the leash; ***End of the course***: one and a half times a bite at somebody it has just run down or turned. **Sheepdog**: bites back two strikers, who lose 2 AP; two wounds halved; 10 Defense on the leash; ***Drive them off***: every enemy
    beside it pushed back a tile. **War hog**: Shoulder a gap harder, cheaper and sooner, Squeal over 5 tiles and worse to hear, +12 armor; ***Rake the line***: an enemy and both his neighbours off balance. **Caracal**: leaps 4 tiles, both paws at the hand, hidden again when it ends its turn beside cover, one mortal blow survived;
    ***Out of the air***: the first shot at it, or at a friend beside it, until its next turn, hits nobody.
  - **The peoples' own learn** (step 43f). **Mine badger**: digs 2 tiles farther, +12 armor, Up from below surer and sooner, claws back twice a round; ***Rip the straps***: no wound, but three times its claws' damage off the armor. **White hound**: the cry 3 tiles farther, 20 Resolve on the leash, its voice 15% harder to hold out against, led 3 tiles astray;
    ***The third cry***: an enemy already shaken loses their next turn, with no roll. **Hunting eagle**: Stoop harder, then sooner, 20% off an ambush, wings that make them strike 15% less surely; ***Drop a stone***: 5 to 9 Health within 8 tiles, whatever the armor, no roll, and 2 AP lost. **Coursers**: One each from 3 tiles, two free tiles on the leash, both
    bite down to a quarter of their Health, Between them 18%; ***Set the pace***: the first 3 tiles a friend within 3 moves on their next turn cost no AP.
  - **It falls: it is dead**, no throw and no injury. Its handler alone tests their nerve, and mourns it after (mood -8). **Its handler falls**: it tests its nerve, hard (one on the leash tears loose beside them first), and if it holds it is 10% surer of whoever did it; after the battle it goes with the wagon.
  - **A retreat** leaves behind one that is loose and not next to its handler (mood -5); a defeat loses them all. Animals alone hold no field: the last of the people down, the battle is lost.
  - Fighters played by the AI loose theirs when an enemy is within 8 tiles, and call one back under 35% Health. It never fetches.
- **Deploying** (step 34-0): each army stands **nearer the middle**, three columns deep (`BattleGrid.front_column`): the
  melee in the front column, the shooters behind, the reserve a step ahead; the front lines start **11 tiles apart**
  (`BattleGrid.DEPLOY_GAP`), so they meet in the second or third round, and behind each army is room to flank, fall
  back and flee (each side still flees through its own edge). The rows nearest the middle fill first. Trees and rocks
  keep off the front and back columns; the obstacles and the painted features are as many more as the bigger board has
  room for, so the ground is as crowded as before (`BattleGrid.obstacle_scale`).
- **The fog of war** (step 34a, settled with the owner, `docs/fog_of_war.md`): each fighter has a **Sight**, how many
  tiles away they see, counted as moves are, along the line a shot takes (trees and rocks block it; the Forest-born see
  through trees, the flying over them); the tiles next to them are always seen. **7 for everyone**; a closed helmet
  takes 2 away (1 with a Masterwork or Named visor), Farsighted, Keen-eyed and Sharp-eyed add 1, Shortsighted takes 2, a
  cliff lookout sees 2 farther (their background), Eagle eye 1; never less than 2 (`Combatant.sight`, `GameData.SIGHT_*`).
  It shows on the side panel and the Company screen, its tooltip saying where it comes from; a closed helmet's summary
  says "-2 sight".
  - **The company's side** (the company and its allies) sees what any of its fighters sees. The rest of the board is
    **dimmed** (softer at the edge of sight; the trees and rocks there darker), and its tooltip says it is out of sight.
    The ground is always known; only the fighters hide.
  - **An enemy out of sight is not drawn** and leaves no mark: it vanishes until seen again. The turn order keeps its
    place as a hooded **?** (someone acts, not who). Its turn goes by at once; the log says "Something moves beyond
    sight." (once a round) and leaves out what only the unseen do. Hovering, clicking, Tab and Enter treat its tile as
    empty; a way's warning names only the known threats (a hidden one still strikes). Alt shows the reach of the enemies
    in sight only.
  - **A shot needs the shooter's own sight of the target**: a bow shoots no farther than its archer sees (a closed
    helmet's 5 tiles cut a bow's 6). For both sides.
  - **An enemy who strikes is seen** ("... is seen as they strike"), until the end of their next turn.
  - **Spotted!** (step 34b): a move **stops on the tile where a new enemy comes into its side's sight** (the first tile
    it can stand on, for a flyer or someone passing through a friend); the steps not taken keep their action points.
    "Spotted!" floats over the one who saw them, and for the company the log names who ("Spotted: two raiders!"). The
    enemy's moves stop the same way, by what its own fighters see (`Battle.sighted_by`, `enemy_seen_cells`). A walk to
    strike that stops short does not strike.
  - **The AI by the same rule** (step 34c): the enemy (and whoever the AI plays) chooses only among the enemies its side
    sees, or saw striking (a company fighter who strikes is seen by the enemy too), and those it senses
    (`Battle.known_enemies`). It remembers where it last saw each (`last_seen`, forgotten once it sees that tile empty) and
    goes there; knowing nobody, it heads for the company's front column (`search_cells`). **Wolves and boars smell** the
    company within 3 tiles, through trees and in the dark; **spiders feel** the steps of anyone who moved within 4 (since
    their last turn); a sense finds someone for the beast's choices, it does not let it shoot (`Battle.SENSES`). **A lair's
    garrison holds its ground** until it sees someone, a blow is struck, or 3 rounds pass (`GARRISON_HOLD_ROUNDS`; "The
    garrison leaves its ground."). A Rain of arrows falls only on a tile the shooter sees, a net only at an enemy they see.
  - **Night** (step 34d): a battle is fought at the world's hour. **At night** (21:00 to 5:00) everyone sees **3 tiles less**,
    at **dawn** (5:00 to 7:00) and **dusk** (18:00 to 21:00) 1 less, never below 2; **the undead see in the dark** (the
    owner: they alone). The board is drawn darker (blue at night, dimmer in the half-light; the interface is not), the
    time shows beside the round with its tooltip, the log says it at the start, and the Sight's tooltip counts the dark
    (`GameData.light_sight`, `battle_sight`).
- **Lying low** (step 36a, `docs/hiding_and_surprise.md`): beside a tree, a rock, a hut or stacked crates (not a fence) a
  fighter has one more action, **Lie low** (3 AP, no fatigue). From then on **they are seen only from near**, along a clear line: from
  **2 tiles** with a light Load, **3** with a medium one, **5** with a heavy one. One tile farther on a road; one tile nearer
  for the Woods-wise in a forest, the Hill-bred in the hills, a Thief and the bandits' poachers anywhere; one nearer at night
  (not from the undead, who see in the dark); never under 1 (`Battle.hide_parts`, `hide_distance`, `GameData.HIDE_*`).
  - **It ends** when they move, strike, shoot, are hit or pushed, or do anything but catch their breath, use the bag or bind a
    wound (`QUIET_ACTIONS`). Nobody can lie low in the turn they struck, nor under the eyes of an enemy already that near.
  - **Each sees for themselves** (`Battle.sees_unit`): an enemy found by one fighter is shown to the whole side, but an archer
    farther off has no shot at them. Wolves and boars still smell them, spiders feel those who move. Beasts do not lie low.
  - **On the board**: they are half clear, with a **closed eye** beside the health bar; the eye is open and red once an enemy
    the company knows of sees them. Hovering them marks in orange the tiles they are seen from; the side panel and the mark's
    tooltip say from how far and why. An enemy lying low and not found is simply not there, as in the fog.
  - **The first blow from hiding** (step 36b) at someone whose side does not see them is a **surprise**: **+15% to hit, half as much
    damage again, no parry**, and a hit tests the target's Resolve as a wound below half their Health does (`Battle.from_hiding`,
    `GameData.SURPRISE_*`). One blow: a second target, the other hand or another shot is seen coming. A blow by hand
    may end **a rush of up to 3 tiles** out of hiding (`RUSH_FROM_HIDING`); a longer walk, or walking before a shot, spoils it. A wolf that smells them, or a spider that feels them, is not surprised. With Quick
    reflexes the bigger of the two bonuses counts whole and the other for half. The odds' tooltip names it and says how likely the
    target is to keep their nerve; the log says "never saw it coming".
  - **The enemy does it too** (`BattleAI.waits_in_hiding`): a shooter who knows of nobody and stands beside cover
    lies in wait, three turns a battle at most (its light melee fighters only in an ambush: step 36f); a lair's garrison that holds its ground holds it lying low, whatever the Load;
    never the undead. **A shooter with nobody in reach goes into cover on its way** (step 36b,
    `cover_pick`), if that costs it no more than a tile of ground, and lies low there for the first shot; it stays down while there is
    nobody it could walk to and shoot. The others wait to rush whoever comes within 6 tiles, and get up if nobody
    they know of is that near. It plays fair: it looks where it last saw someone, then along their side of the field, then beside every
    cover none of its own has stood next to lately (`search_cells`), so nobody hides for ever.

#### Zone of control

- Anyone with a melee weapon "pins" the tiles next to them (**amber** border on the blue tiles).
- **Leaving** one of those tiles gives that enemy a **free attack** (without spending their AP). If it hits,
  the move stops there (you only pay for the steps you took).
- Hover over a blue tile: the tooltip tells who attacks and with what chance, and the risky step shows in orange.
  The suggested path already goes around zones of control when it can.
- Bows and anyone fleeing do not pin anybody. The AI also avoids (or weighs) that risk.

#### Line of sight

- **Trees and rocks** block arrows and a 2-tile thrust (grazing the corner of a tile does not count).
  For **elves**, only rocks block.
- Each combatant (on either side) in the middle of the arrow's path takes **10%** off the hit chance.

#### Morale

- Each combatant has **Resolve**. At certain moments they make a morale check
  (passes if 1d100 ≤ Resolve + bonus):
  dropping **below half health** after a blow (+30), an **ally falling** within 3 tiles (+30)
  or the warband's **chief** falling (+10, the whole warband checks).
- Adjustments: +5 per adjacent ally, −5 per adjacent enemy, ±5 per combatant more or fewer than the other side (up to ±20).
- Failed: **Steady → Shaken** (−10% to hit and easier to be hit: +5%) **→ Fleeing**
  (does not attack, pins nobody, +20% to be hit and runs to their own map edge).
  Whoever flees and starts the turn on the edge **escapes** the battle (alive). Your fleeing men do not obey.
- At the start of the turn, anyone shaken or fleeing (with no adjacent enemy) may pull themselves together;
  seeing an enemy fall nearby also gives courage back to anyone shaken.
- Icons above the health bar: yellow **!** = shaken; **white flag** = fleeing.
- If **all remaining enemies** are fleeing, it is a victory. If all of yours are fleeing, the company **routs** (counts as a retreat).

#### Abilities

- **Shield Wall** (anyone with a shield; 4 AP, 2 with *Quick to the wall*): **+15%** Defense and Ranged Def.
  until their next turn. A small blue shield shows next to the health bar. Whoever flees drops the wall,
  and the war axe ignores it.
- **War Cry** (skill; 5 AP, once per battle): since step 18e it turns on the enemy: every enemy within 3 tiles holds its nerve
  on a Resolve roll (+10) or loses a step of morale. What it did for allies, the war horn does (*Sound the horn*). The **raider chief**, the **orc tusk-lord** and the **goblin boss**
  already know how to cry out.
- The AI (enemies, allies, and the company with `--autoplay`) cries out with two enemies or more near enough to frighten, sounds the horn when its
  side wavers, binds wounds below half the Health, digs its heels in with AP to spare, slips an archer out of melee and calls
  an enemy off a weaker friend. Since step 18h a fresh fighter with Trade places, from a quiet tile, takes the place of a friend
  beside them who is at the front below 40% of their Health (with 30% more of their own, and the AP for a blow after it); and a
  swordsman takes the Answering steel when an enemy beside them hits 65% of the time or less. It
  weighs every attack its gear brings like the plain blow (step 17d, `BattleAI.best_action`): the chance and the
  damage, plus what a hit leaves (each AP a daze or a sweep takes off is worth 2 points of damage, a hooked shield
  half its defense, a push a little), divided by the AP it costs; a Roundhouse adds up everyone it reaches. So a
  mace dazes, an axe hooks a big shield, a war axe between two enemies swings round, and a waiting cooldown sends
  it back to the plain blow. With AP to spare and an enemy within 4 tiles it takes a stance (`take_stance`): a
  Levelled spear if melee enemies are coming that its spear does not reach yet; otherwise the Shield Wall if an enemy
  archer is about (it counts against arrows), else a Parry; with the skill, Answering steel when someone beside it hits
  it 60% of the time or less. The third actions (18b) are weighed the same way: a stake is worth 4 points of damage (1
  against an archer), a split shield half its defense, a step of morale 8 by the chance to lose it, whoever a bolt goes
  on to their own share, and a Rain every tile near an enemy, a friend under it counting one and a half times against
  it (first guesses, 18h). By the collar is worth the AP it takes, and a False blow what the open guard adds to a blow
  they still have the AP for (18c); the other hand's blow counts with the attack it follows, and a Whirl twice for everyone
  around (18d). Enemies do not carry two weapons yet. It never spends its last AP on a Shield shove when it
  could take a stance instead (17e).

#### The monsters' mechanics

Built in step 38a (`scripts/battle/battle_mechanics.gd`) for the monsters' new kits (`docs/monster_kits.md`); **a monster uses
them once its kit is in**: every one of them: the beasts (38b to 38e), the undead (38f), the orcs (38g) and the goblins (38h). What each does, and the answer to it:

| Mechanic | What it does | The answer |
|---|---|---|
| Summon | new fighters come in, at the edge or beside the one who called; they act from the next round | reach the caller |
| Aura, bond | a leader near makes its kin braver or surer, or keeps them from running; its fall tests their nerve or costs them AP | bring the leader down |
| Stands guard | takes the first blow meant for the one beside it, and strikes back | shoot, or strike the guard |
| Burrow | under the ground (it digs itself in, and bursts out again) until its next turn, then up on a free tile within 5 | keep somebody beside the archers |
| Leap | lands beside its prey with no free attack | close ranks, no free tile beside him |
| Charge, trample | runs straight at someone, or through several | a Levelled spear, a snare, something in the way |
| Cocoon | out of the fight, poisoned each turn, neither acting nor struck; all wrapped, the battle is lost | **Cut them free**: a friend beside them, 4 AP, 3 with a blade |
| Web on the ground | a step onto it costs a second tile's AP; a turn ended on it nets you | walk round it, or fly |
| Acid on the ground | a turn ended on it: 2-4 Health (never the last) and the body armor drops a condition | step out of it; gone after the next round |
| Rising bones | the fallen stand up next round with a third of their Health, once (pale corners round the tile) | a blunt killing blow, or **Scatter the bones**: 3 AP, standing on them |

Tiles, sheets and odds say all of this under the mouse. The two actions show, after the others, only when they can be used,
as do **Wrench it free** and **Tear it down** (below).

#### The undead's own

Step 38f, on top of what their weapons and shields give them (`KITS[...]["actions"]` and `["skills"]`); the ranks have one action and one
passive each, the lords three actions. The skeletons all **Reassemble** (the rising bones above).

| Who | Its action | Its passive | The answer |
|---|---|---|---|
| Skeleton | **Heap of bones** (3 AP, once): to its next turn cuts, thrusts and arrows do half, blunt blows double; it holds nobody | **Dogged**: follows whoever steps away from it a tile, once between its turns | a blunt weapon |
| Skeleton archer | **Grave-cold arrow**: a hit costs 1 AP next turn and 10 Initiative next round | **Ranked volley**: +10 to hit for each other archer who shot the same target this round | break their line of sight |
| Grave legionary | **Lock shields** (4 AP, a stance) with one beside it: +15 Defense for both, no shot from the side they face | **Legion drill**: +5 Defense for each legionary beside it, up to +15 | push the rank apart, shoot from beside or behind |
| Grave javelineer | **Pilum in the shield**: 30% of the damage, and the shield counts for nothing until its bearer **wrenches it free** (3 AP) | **Over the ranks**: its own side is never in its way | wrench it free, or close in |
| Barrow warden | **None shall pass** (4 AP, a stance): a free blow at whoever steps up, who goes no farther, hit or miss | **Grave oath**: one of its own falls beside it: 3 more AP next turn, +10 to hit whoever did it | leave its neighbours for last |
| Draugr | **Grave grip** (3 AP): 15 fatigue, no breath back to the end of the next turn | **Unfeeling**: the first wound of the battle does nothing | a weak blow first |
| Draugr huscarl | **Sworn swap** (3 AP): changes places with one beside it, its shield up at once | **Lord's shield**: +10 Defense within 3 tiles of its lord or king | draw it away from him |
| Draugr reaver | **Raider's rush**: up to 3 tiles straight and a chop at +5 | **Long reach**: the rush strikes from 2 tiles away | a levelled two-handed spear, something in the way |
| Draugr champion | **Champion's challenge** (3 AP, in sight, 6 tiles, no roll): next turn they can strike nobody else | **Deathless**: once, a killing blow leaves it 1 Health, and enemies within 3 tiles test their nerve | keep a blow for after it |
| **Draugr lord** | **Raise the fallen** (5 AP, twice): the nearest body of a person within 4 tiles, of either side, stands up a skeleton in its own gear. **Command of the dead** (4 AP): one of his within 4 tiles has 4 more AP next turn. **Grave chill** (5 AP, once): enemies within 3 tiles 10% less to hit and -15 Initiative for three rounds | **Lord of the barrow**: +5 to hit for his within 5 tiles. **Bound to him**: his fall costs every skeleton 2 AP for two turns | stand on your dead; bring him down |
| **Barrow king** | **Wake the host** (6 AP, once): three skeletons. **Word of the king** (5 AP, once): enemies within 4 tiles roll Resolve or lose their next turn. **Crown's due** (4 AP): 8-12 Health past the armor, and he heals as much | **The dead march at his word**: 2 more AP for all of his in the first round. **Throne-sitter**: 10 armor back each turn he ends where he ended the last | come at him one or two at a time; push him |

#### The orcs' own

Step 38g, built the same way. All of them keep Thick skin and Blood fury.

| Who | Its action | Its passive | The answer |
|---|---|---|---|
| Whelp | **Prove yourself**: +15 to hit and 2 more damage at someone an older orc hit this round or the last | **Eager**: +10 Initiative | keep whoever was hit away from the whelps |
| Tusker | **Tusk butt** (3 AP): 30% of the damage, and dazed (2 AP) | **Thick skull**: blows to its head do a third less | aim for the body |
| Bloodrager | **Blood frenzy** (2 AP), to its next turn: +4 damage, -15 Defense, 5 Health back for each blow that wounds | **Feeds on pain**: below half its Health, 1 more AP a turn | strike it in its frenzy; do not leave it wounded |
| Ironback | **Iron advance** (2 AP): this turn free attacks on it do half and do not stop it | **Ironback**: nothing pushes, pulls, throws or swings it | a levelled spear, a snare; maces and axes on the plates |
| Shield-tusk | **Spiked ram** (4 AP, with a shield): a tile back and a wound (3 Health a turn, 2 turns) | **Wall of tusks**: +10 Defense beside another with a shield | push the two apart, hook a shield |
| Spear-hurler | **Pinning throw**: 70% of the damage, no moving on the next turn | **Strong arm**: throws 1 tile farther | close in: two throws a javelin |
| Axe-hurler | **Two at once**: both axes in one throw at 10 less to hit, at one enemy or two side by side | **Close throw**: +10 to hit within 2 tiles | do not bunch up; a shield |
| Skullbreaker | **Skull-splitter** (1 AP more): 40% more often on the head | **Trophy-taker**: each kill makes the enemies within 3 tiles test their nerve | a good helmet; the wounded out of its reach |
| **Tusk-lord** | **Bellowed order** (4 AP): an orc within 4 tiles strikes at once, a free blow at the weakest in its reach. **Blood oath** (5 AP, once): +4 damage for every orc within 4 tiles, this round and the next. **Make an example** (1 AP more, 5 less to hit): if it kills, enemies within 3 tiles test their nerve and the orcs there have +10 Resolve for two rounds | **Fear of the chief**: orcs within 5 tiles do not run | keep out of reach of more than one; bring him down |
| **Warchief** | **Drive them forward** (4 AP, once): every other orc with nobody at its side runs up to 2 tiles at the nearest enemy. **Throw down** (5 AP): 5 AP off the next turn. **Hunt the chief** (3 AP): every orc has +15 at the most seasoned of the enemy, this round and the next | **Warchief's due**: 5 Health back when an orc within 4 tiles kills. **Fear of the chief** | pull the hunted fighter back; fight him alone |
| **Great warchief** | **Gather the clans** (6 AP, once): two tuskers at the nearest edge. **Bone banner** (4 AP, once): the orcs within 3 tiles of it have +10 Resolve and never run. **Earth-shaker** (6 AP): everyone beside him, his own too, 3-6 damage past the armor and 3 AP lost | **Feared above all**: no orc runs while he lives; when he falls they all test their nerve at -20 | **Tear it down** (4 AP, next to the banner); do not crowd round him |

The most seasoned is the highest level, then the most Health. A tile with a banner says what it does.

#### The goblins' own

Step 38h, built the same way. Four of them keep the trick a background teaches as their action.

| Who | Its action | Its passive | The answer |
|---|---|---|---|
| Sneak | **Stab and scurry**: a blow, then a tile back with no free attack for it | **Greased**: free attacks hit it another 15% less often | corner it; strike on your own turn |
| Archer | **Shoot from behind** (1 AP more, a goblin beside it): over the heads in its way, and +15 against arrows to its next turn | **Small target**: +10 Defense against arrows and throws | bring down the one in front; go up to it |
| Cutthroat | Dirt in the eyes | **Knife in the back**: double damage to someone with one of its side straight behind them | a friend, a tree or a wall at your back |
| Sharpshooter | **Eye shot** (1 AP more, 10 less to hit): the target strikes 20% less surely to the end of its next turn | **Patient aim**: +10 to hit in a turn it has not moved | make it move |
| Netter | Cast the net | **Biggest first**: +10 to hit centaurs, orcs and heavy armor | someone light |
| Snarer | Set a snare | **Knows the ground**: its snares hold whoever steps in for the rest of the turn | watch for the red cord |
| Poisoner | Nightshade (on its blade and knives) | **Lingering**: its poison works a turn longer | bring it down first |
| Pole-hand | **Leg cut** (from exactly 2 tiles): 60% of the damage, off balance (3 AP) | **Behind the others**: +10 Defense while one of its side stands between it and the attacker | go right up to it |
| **Boss** | **Whip them on** (3 AP): a goblin within 3 tiles loses 3 Health for 3 more AP on its next turn, which comes at once if it has not acted yet. **Behind you, lads** (2 AP): the first attack on him lands on a goblin beside him. **Shiny ones first** (3 AP): every goblin has +10 at the best-armored, this round and the next | **Cowards' master**: goblins within 5 tiles do not run | clear the others from round him; a weak blow first |
| **Overseer** | **Crack the whip** (4 AP, once): goblins within 3 tiles lose 2 Health and have 2 more AP for two turns. **Loose!** (5 AP, once): every archer who can shoots at one mark, for nothing. **Net them!** (3 AP, once): new nets for the netters | **Counts the dead**: no goblin runs until half have fallen | get behind something; bring him down |
| **King** | **Throne of shields** (4 AP, a stance): +20 Defense, +10 for the goblins beside him. **Bring me its head!** (3 AP): every goblin has +15 at one mark for two rounds, and 4 AP for whoever brings it down. **The King's Teeth** (6 AP, once): three cutthroats at the nearest edge | **Royal coward**: once, below half his Health, he trades places with a goblin within 3 tiles | pull the marked one back; clear the others from round him |

The odds and the tooltips name whoever would take a blow meant for a boss.

#### Raised bodies, and a side that sees nobody

A raised mercenary is only a likeness: their own gear stays with them for the end of the battle, and the risen leave no loot.
**An enemy side that has lost sight of everyone** now goes through what it cannot see of the company's side of the field: a last
fighter hiding at the edge used to make a host stand still for a hundred rounds.

#### Allies

- Some fights bring **allies**: fighters on the company's side whom the AI leads (the militia of a friendly
  settlement, see *World map*; the client and guards of an escort). A **green ring** under them, green names in the
  log, a green frame in the turn order and *Ally* on their sheet.
- An escort's client is a **VIP**: a double **gold ring**, a gold name and *Ally, must survive* on their sheet. They
  may be shaken but never flee; they strike only at an enemy already in reach and otherwise keep away from the
  enemies, near their own side; the enemies go for them first. If they fall, the contract is lost.
- A cargo's **wagon** (an *object*: the cargo's gold ring, *Cargo, guard it* on its sheet) stands at the back of
  the company's side. It takes no turn, cannot move or strike, pins and surrounds nobody, feels no fear and is not
  a fighter (the battle never goes on for it alone). Its planks give 30 armor points; half of the enemy melee fighters
  make for it, and the enemies favour it as a target.
- They count as the company's side for every rule: they surround (+10%), pin (zone of control), guard, are
  counted in the morale of numbers, and their fall shakes the company nearby (and the other way round). A War
  Cry steadies them too.
- They take no orders, earn no XP, are never hired and leave after the fight. The end window says how many came
  through, and the journal how many fell.
- The battle follows the **company**: it is won when the enemies are beaten, and over when the company has no
  one left fighting, whatever its allies do. If all of the company fell but allies still fight, they carry the
  fallen off the field: it counts as a retreat (25% each to be rescued alive), not a defeat. When the company
  retreats, its allies withdraw with it (the enemies next to them get their free attack too).

#### Retreat, injuries and death

- **Retreat**: every enemy next to your men gets a free attack and the battle ends. No loot and no victory XP
  (the XP from damage and kills is kept). The warband stays on the map with whoever is left, and you get half a day of truce to get away.
- Whoever **falls** may have survived: **50%** chance in a victory, **25%** in a retreat, none in a total defeat (Hard to bury: always, and half the time).
  The survivor comes back with 1 health and an **injury**:

| Injury | Effect | Days to heal |
|---|---|---|
| Broken ribs | −8 max Health | 5-8 |
| Wounded arm | −10 Attack | 4-7 |
| Wounded leg | −15 Initiative | 4-7 |
| Concussion | −8 Defense | 3-6 |
| Swollen eye | −10 Aim | 3-6 |

- **Injuries during battle** (step 20c): a blow that takes **a quarter or more of the target's full Health** after the
  armor can injure on the spot: **25%** of the time at a quarter, rising to **75%** at half or more
  (`GameData.INJURY_AT`, `INJURY_SURE_AT`, `INJURY_CHANCE_LOW`, `INJURY_CHANCE_HIGH`); a beast only from half its Health;
  never the undead nor the wagon. The injury is picked by the blow's **damage kind** and the **part it hit** (step 20b;
  `GameData.BATTLE_INJURIES`), one they do not carry first:

| | Head | Body |
|---|---|---|
| **Cut** | Cut brow (−10 Aim, 2-4 days), Cut scalp (−10 Resolve, 2-4) | Slashed arm (−10 Attack, 3-5), Cut leg (−15 Initiative, 3-5) |
| **Pierce** | Pierced cheek (−5 Defense, 3-5) | Pierced side (−15 Endurance, 4-6), Pierced shoulder (−10 Aim, 3-5) |
| **Blunt** | Concussion (−8 Defense, 3-6), Swollen eye (−10 Aim, 3-6) | Cracked ribs (−15 Endurance, 4-7), Bruised arm (−8 Attack, 2-4) |

  It weighs at once, for the rest of the battle and after it until healed ("Injured!" floats, the log names it, an
  Endurance injury shrinks the fatigue pool there and then), and a new injury **tests Resolve** (in place of the test for
  dropping below half Health). The end window names who was injured. **The same injury twice** makes no second copy: the
  one carried keeps the worse penalty and the new days are added to it (the owner); different injuries stack. Any of these
  can also come to a rescued survivor.
- **Lasting injuries** (step 20d): scars **for good**, never healed, in their own colour on the sheets:

| Lasting injury | Effect | Comes from a blow on |
|---|---|---|
| Lost eye | −10 Aim, −5 Ranged Def. | the head, a cut or a thrust |
| Broken nose | −3 Resolve | the head, a crushing blow |
| Maimed hand | −8 Attack | the body, a cut |
| Ruined lung | −12 Endurance | the body, a thrust |
| Bad knee | −10 Initiative, −5 Endurance | the body, a crushing blow |

  **One in four** of the fallen who are rescued alive comes back scarred instead of with a passing injury (any of the five
  they do not carry yet), and **one blow in twenty** that takes half of full Health or more scars instead of injuring (by its
  part and kind; never a beast, the undead nor the wagon; "Scarred for good!", a log line, a Resolve test). A company member
  who gets one loses **10 mood**. Never the same one twice. In the tavern, **one recruit in twelve** comes scarred, and asks
  **a quarter less** for each scar (the wage follows). `GameData.LASTING_INJURIES`, `LASTING_BY_BLOW`, `LASTING_FOR_RESCUED`,
  `LASTING_FROM_BLOW`, `SCARRED_RECRUIT_CHANCE`, `SCARRED_PRICE`, `LASTING_MOOD`. Scars come **only from battle**: events
  never give one (step 20f, the owner: the player cannot steer an event's dice). The events' passing injuries include the new
  ones of step 20c (a tavern brawl's cut brow, bruised arm or cracked ribs).
- **The surgeon** (step 20e): every city and castle, and the towns and villages one was drawn for (step 42a), have one in the settlement window, a page of his own beside the inn and
  the smith. For each passing injury of the company: **Halve** (once an injury) halves the days left for **15 gold a day
  saved**, **Heal now** heals it at once for **30 gold a day left** (`Game.SURGEON_DAY_PRICE`, `SURGEON_NOW_FACTOR`); both
  divided by the settlement's price factor, like its goods. The treated fighter's mood rises 3. Scars for good are beyond any
  surgeon. **A castle's surgeon** treats only a company **Liked** or better by its house (the owner), at the town price;
  otherwise the window says the house's surgeon is not for hire.
- Injuries heal over time; **camping** or sleeping at the **inn** counts double. On the road each day of an injury spends a
  unit of **medicine** (step 30d); with none, injuries heal only at the inn or the surgeon.
  They show in red on the Company screen, the map panel and the battle sheet, with a tooltip on what they are and where
  they come from.

## Structure

```
project.godot                 settings (starting scene: main menu; Game autoload)
scenes/main_menu.tscn         main menu
scenes/world_map.tscn         world map
scenes/battle.tscn            battle
scenes/waiting.tscn           a friend's screen while there is no map of the captain's to show (step 40d)
scripts/
  autoload/game.gd            campaign state: company, gold, time, contracts, scene changes, save/load
  data/game_data.gd           weapons, armor, shields, backgrounds, kits, races, enemy factions, XP, skills, morale,
                              injuries, prices, names  ← balancing lives here
  data/combatant.gd           a combatant's sheet (stats, gear and shield, XP, levels and skills, injuries, wage)
  data/save_system.gd         save files (slots, safe reading/writing, version, old id migration)
  data/contract_types.gd      the kinds of contract: who posts them, their pay, their markers
  data/givers.gd              the contract givers (step 28a): roles, personalities, the talks' texts, portraits
  data/deal.gd                the negotiation table (step 28c): the keyword labeller, the giver's rules, the replies
  data/pets.gd                the company's animals (43a): the kinds a kennel sells, their prices, what they give on the leash, their texts and saving
  data/supplies.gd            the supplies (step 30a): food, tools and medicine, their kinds, units and spoiling, the
                              markets' prices (by the wares, step 32a), the counters, the drawn icons
  world/trade_cart.gd         a merchant's cart (step 32b): its trip, load, people, and the band upon it
  data/goods.gd               step 32f: trade goods and valuables, their prices and stock, what the beaten leave
  data/gifts.gd               step 32d: what each people's own attachment gives, and the company's kit
  data/attachments.gd         the 56 varieties of what stands around a settlement (step 32a): name, words, ware, whose
  data/seasons.gd             the seasons (step 31): the calendar from the day, the snow's cover, the tints, the words
  ai/negotiator_ai.gd         the negotiator's AI (step 28d): the model's reader and voice, its checks, its download
  data/reputation.gd          standing with settlements and houses: levels, price factors, what changes it
  data/glory.gd               the company's fame: tiers, the Glory each deed wins, what each tier opens
  data/mood.gd                the company's mood: its levels, what moves it and how traits change that
  data/events.gd              events with choices: their texts and conditions, the clock, outcomes and effects
  data/glossary.gd            one text per game term (step 21a), and terms made hoverable in rich text
  data/allies.gd              allies in battle: who a friendly settlement's militia are, how far they come
  data/world_names.gd         settlement and noble house names for each region
  data/loc.gd                 languages: the player's choice (Options) and Loc.t() for static functions
  data/display_settings.gd    window mode, window size and interface size (Options), kept in settings.cfg
  data/players.gd             who plays the company (step 40a): names, colours, sharing the fighters out, their marks
  data/tips.gd                the tips (step 39a): their texts, which were read, on or off, kept in settings.cfg
  data/battle_settings.gd     how battles play (Options: the turn ending by itself), kept in settings.cfg
  world/world_settings.gd     world setup: map size, terrain shares, settlement counts, presets
  world/world_state.gd        world map generation (terrain, climate, regions, rivers, settlements, roads,
                              noble houses and their lands), paths and travel
  world/world_map.gd          map scene: camera, time, clicks, encounters, house lands
  world/enemy_party.gd        enemy warbands of every faction (roaming, chasing)
  world/trophies.gd           the trophy house's orders (42d)
  world/taming.gd             taming (43d): the noose's chance, the cage, the young, their texts and saving
  world/training.gd           the training ground (42d): a stay for a level, skills forgotten
  world/comforts.gd           the church and the bathhouse (42c): blessings, masses, alms, an evening in hot water
  battle/flasks.gd            the alchemist's flasks in battle (42c): the oil, the smoke, the fire, the salts
  world/pit.gd                the fighting pit (42f): who waits there, the odds, the wager, what comes of a bout
  world/kalinov.gd            the Chudo-Yudo in a campaign (46d): when and where, the elder's terms, the three nights, a night lost, what it leaves, its kin
  world/fortunes.gd           wealth that moves (42e): what is weighed, what is built and what shuts, the talk of it
  world/facilities.gd         what settlements have (42a): the kinds of places, the draw, the wealth, what the company knows of them, asking the way
  world/trade.gd              settlements' wares (step 32a): their attachments chosen from the land, the stores and their
                              levels, the merchants' carts, the texts
  world/night_watch.gd        the night watch (36d): who watches, what they see, the sleeping lairs
  world/band_size.gd          how many a warband or garrison has against this company (44a): the rule, the sizes, the words
  world/ambush.gd             ambushes by bands (36c) and the company's own (36e): the chances, the eyes, the texts and tooltips
  world/lair.gd               lairs: kinds, where they show up, garrison, how many warbands they send out
  world/town.gd               settlements: villages, towns, cities and castles (recruits, market and contracts)
  world/noble_house.gd        noble houses (name, colours, sigil, seat, rivals and allies)
  world/map_token.gd          map tokens
  battle/battle.gd            turns, actions and rules (hits, damage, zone of control, morale, abilities, retreat,
                              allies)
  battle/battle_grid.gd       grid, terrain, paths (going around zones of control), line of sight, highlights
  battle/battle_unit.gd       visuals and animations of each combatant (including the morale and wall icons)
  battle/battle_mechanics.gd  the monsters' shared mechanics (step 38a, *The monsters' mechanics*; Battle.mech)
  battle/battle_camp.gd       a battle at a camp by night (36d): the fire, the sleepers, the attackers, waking
  battle/battle_pit.gd        a bout in the fighting pit (42f): the ring, who stands where, the crowd
  battle/battle_bridge.gd     the Kalinov bridge and the Chudo-Yudo on it (46a): the burning river, the body as ground, heads bound to it, the heave, the stumps that grow again, brands and braziers (46b); art/neck_art.gd draws the necks
  battle/battle_hut.gd        the third night there (46c): half the company asleep before the hut, which no noise of the fight wakes, and what is thrown at it
  battle/battle_ambush.gd     a battle that begins with an ambush (36c): the column, the hidden enemy, caught off guard
  battle/battle_order.gd      the player's orders as plain data (step 40c): their kinds, and what is no order
  battle/battle_record.gd     a battle written down (40c): its start, the orders, each turn's fingerprint, the file
  battle/battle_replay.gd     plays a written battle again and finds where it comes apart (40c)
  net/net.gd                  playing with a friend on another PC (step 40d): the door, joining, the messages, the waiting company
  net/campaign_link.gd        the captain's campaign on a friend's map (40e): the whole of it, then what changes, and the ticks
  net/requests.gd             what a friend may do in the campaign's windows, and whose it is (40f)
  net/battle_link.gd          one battle on two PCs (40d): the orders asked, numbered and played, the fingerprints compared
  battle/battle_ai.gd         combat AI (the enemies and the allies; fleeing, the actions weighed per AP, stances)
  art/pixel_art.gd            sprites drawn in code (placeholders), the beasts' art from assets/units/beasts
  art/paperdoll.gd            figures stacked from the PixelLab layers (see *Figures*), item icons
  art/world_art.gd            ready-made world map art from assets/world (the battle's ground tilesets, icons)
  art/settlement_art.gd       which picture each settlement, attachment and lair has, and what stands round a settlement (step 41g)
  art/land_painter.gd         the world map's land in one picture: fields from the tiles, what stands where, drawn off screen (step 41b)
  ui/ui_style.gd              shared interface style: the theme, title plaques, headers, parchment and ink, bars
  ui/ui_frame.gd              the painted frames (24b), each sliced in nine: windows, buttons, plaques, parchment,
                              rules, bars, tooltips
  ui/tip_view.gd              the small window of a tip (step 39a)
  ui/help_view.gd             the Help window: every tip, by group (step 39c)
  ui/players_picker.gd        *How many players?* and their names (step 40a): the new campaign's screen, the Players window
  ui/players_view.gd          the Players window, from the menu (step 40a), and the door for a friend (40d)
  ui/waiting_screen.gd        what a friend sees when there is no map to show (step 40d)
  ui/flames.gd                the mark of Prowess: a flame drawn in code and added to the font, for any text (22c)
  ui/skill_icons.gd           the painted skill icons: a skill's or ability's picture, the tier mark, the icon in
                              a tooltip (with ui/icon_tooltip_button.gd)
  ui/place_pictures.gd        the painted pictures of the places you enter: which one a settlement, warband or
                              lair shows, as a strip for its window (none if not painted yet)
  ui/main_menu.gd             main menu
  ui/save_slots_list.gd       list of save slots (main menu and pause menu)
  ui/options_view.gd          the Options window (main menu and pause menu)
  ui/town_pages.gd            the settlement window (42a): its front page with a tile for each place, and each place's page
  ui/world_hud.gd             world map interface (includes the pause menu)
  ui/company_screen.gd        company screen (gear, stash, leveling up, the skill tree)
  ui/away_list.gd             the Company screen's list of members away (why, and when they are due)
  ui/market_view.gd           town markets
  ui/quest_view.gd            the contracts journal (`J`)
  ui/signature_pad.gd         the line where the captain signs a contract with the mouse (step 28b), and a signature drawn
                              again small (the journal)
  ui/relations_view.gd        the Glory and relations window (`H`)
  ui/battle_hud.gd            battle interface
assets/units/paperdoll/       the PixelLab paper-doll layers: a folder per race and sex, and manifest.json
assets/units/weapons/         the weapons the figures hold (one PNG each, from PixelLab; new ones from Gemini sheets,
                              tools/cut_weapon_sheet.gd), and the shields' own pictures (<id>.png, step 33f-2, which
                              also replaced the wooden and reinforced ones), all at the figures' scale (about 4 cm a pixel,
                              a sword 27 px beside a 45 px man; the lengths in tools/weapon_art.gd)
assets/units/beasts/          wolves, wargs, dire wolves, giant and spitting spiders, boars and the cargo wagon (one PNG per look,
                              from PixelLab; tools/import_beasts.gd); the animated
                              looks' strips of frames in anim/<look>/; the five breeds (43b) are stills until painted: a design picture is
                              shrunk to one by tools/still_from_design.py (a row of looks: tools/split_looks.py); tools/clean_specks.py tidies cut frames
assets/world/map/             the world map's land (step 41b): pieces.png and .json, grounds.png, all from tools/cut_world_map.py
shaders/                      the world map's ground, what stands on it, and the light they share (step 41b)
assets/world/                 art from PixelLab: the battle's ground tilesets, icons;
                              the bridge and ford from Pixel Engine
assets/ui/facility_icons/     the settlement window's tiles, one PNG per place, 48x48 (Gemini, settlement_places_prompts.md)
assets/ui/item_icons/         the accessories' and gloves' icons, one PNG per item id, 32x32 (Gemini, armor sheets A and
                              B, step 33f-2; the Tusk of the First Chief from Pixel Engine)
assets/ui/goods_icons/        step 32f: the trade goods' and valuables' painted icons (by id; until painted, drawn): 46 of 48 in
assets/ui/supply_icons/       step 30g: the supplies' painted icons (kinds, types, load, beasts by id; until painted, drawn):
                              all 31 are in (sheets A to D)
assets/illustrations/         large pictures (the main menu backdrop)
assets/illustrations/places/  the painted pictures of the places you enter, 1080x360 JPEG strips (painted in
                              Gemini, cut from art_source/gemini/places/ by tools/cut_places.ps1)
assets/illustrations/events/  the events' painted pictures, the same strips, named after the event, or the event and a
                              scene of it (road_man_in_ditch_ambush; the event's first picture shows until painted; cut from
                              art_source/gemini/event_pictures/ by tools/cut_places.ps1 -Set events)
assets/illustrations/givers/  the contract givers' portraits, 512x512 JPEG, one for each role and sex ("reeve_m.jpg";
                              painted in Gemini from art_source/gemini/contract_givers_prompts.md, cut from
                              art_source/gemini/givers/ by tools/cut_givers.py; all ten are in; one missing would
                              be drawn as a bust)
assets/ui/skill_icons/        the painted skill icons, 48x48: one per skill branch (named after it), per battle
                              action and per skill (painted in Gemini, cut from art_source/gemini/skill_icons/,
                              action_icons/ and skill_pictures/)
assets/ui/negotiation/        step 28e: the giver's counting table and the contract (sliced in nine by UIFrame), the
                              money bags (bag_1-3 old, bag_4-6 just put down), the givers' wax seals (seal_<role>, and
                              seal_drop, the wax before it is pressed); painted in Gemini from
                              art_source/gemini/negotiation_prompts.md; drawn in code while one is missing
assets/ui/frames/              the interface's painted pieces (Gemini, cut from art_source/gemini/ui/ by
                              tools/cut_ui_frames.gd): window, plaque, button, page, strap, coin, trough, leather,
                              crest
assets/fonts/GrenzeGotisch.ttf the titles' face (Grenze Gotisch, Google Fonts, SIL Open Font License: its
                              GrenzeGotisch_OFL.txt beside it)
locale/pt_BR.po               Brazilian Portuguese translation of every text players see
art_source/                   original images from the AIs (Godot ignores this folder)
tools/sprite_converter.gd     turns an AI "pixel art style" image into a real sprite
tools/import_beasts.gd        copies the beasts' PixelLab figures from art_source/ to assets/units/beasts/
tools/import_beast_animations.gd  the beasts' animations, from art_source/ to assets/units/beasts/anim/
tools/import_paperdoll.gd     copies the paper-doll layers and weapons from art_source/ to assets/units/
tools/paperdoll_sheet.gd      draws every paper-doll set in several outfits, to check the layers line up;
                              with --missing, lists the gear that has no art of its own yet;
                              --weapons=a,b,... draws those weapons, one an outfit
tools/import_animations.gd    fits every paper-doll layer to a set's animations (art_source/pixellab/anims/) and
                              writes the strips the battle plays (see *Animated figures*)
tools/anim_fit.gd             the fitting itself (used by the two tools around it)
tools/anim_fit_test.gd        draws a sheet of one animation fitted with an outfit, to look at
tools/import_battle_pieces.gd copies the painted battlefield pieces from art_source/ to assets/world/battle_pieces/
tools/snap_palette.gd         snaps a picture's colours to the grimdark world palette
tools/paint_queue.ps1         the owner's painting window: the next Gemini picture to paint (from the prompt files named in
                              art_source/gemini/paint_queue.txt, skipping those already saved and holding back those whose
                              attachments are not made yet). **F9** in Gemini's box pastes its attachments, then its prompt,
                              and shows the next one (F8 or F7 if F9 is taken; Enter is the owner's; a pause between the two
                              pastes can be set). With one picture in Gemini its download is filed by itself; with several,
                              each whose Download was clicked in a chat it knows (Chrome, Brave or Edge) is filed by itself too,
                              if its checks find nothing wrong. The others wait, and *Sort the downloads* shows them side by side,
                              each with the picture it probably is (by that click, else by its shape, background, number of pieces
                              and likeness to the attached pictures), to correct and file all at once. *Show it* on a filed picture
                              of the list shows what came for it, to compare or undo. A redo is
                              numbered _2, or for a figure sheet replaces the old one, kept in art_source/gemini/_replaced/.
                              Shape, size and flat background are checked against the prompt; a grid, and a flicker against
                              the first attachment. What is in Gemini and what waits is remembered on this PC
                              (_paint_queue_state.json, not in git), and pictures downloaded while it was closed are offered.
                              Pictures whose prompt asks for a *large, high-resolution* one are offered first (a tick box):
                              Gemini gives large ones for a while, then only small ones. Then those that others wait for (a design,
                              a bare sheet), the one most wait for first (a tick box too). *Make the mannequin* appears when a bare
                              figure sheet is in and pictures wait for its mannequin: it shows the sheet, and makes the mannequin
                              in Godot (tools/make_mannequin.gd, half a minute) once the owner says the sheet is right.
                              -List prints the queue, -Show NAME a prompt as it is copied, -SelfTest checks the reading, the
                              checks and the filing (PAINT QUEUE TEST: PASSED)
tools/qwen_queue/            gear painted by an open model on the home PC, unattended, with its own window (its README.md);
                              the pieces' descriptions are in art_source/qwen/pieces.md
tools/paint_queue_watch.cs    the paint queue's eyes, compiled when its window opens: the clicks in Gemini's pages, each chat's
                              address and picture, and what a picture looks like. What was clicked, suggested and corrected is in
                              art_source/gemini/_paint_queue_log.txt (not in git)
tools/paint_queue_window_test.ps1  checks the window itself (the paste key, the sorting, undo, the memory) on made-up files, with
                              no real key, clipboard or picture touched; -Pictures FOLDER draws the two windows (PAINT QUEUE
                              WINDOW TEST: PASSED)
tools/cut_icon_sheet.gd       cuts a painted sheet of icons (a 4x4 grid from Gemini) into one picture per cell:
                              clears the background, crops to the drawing, shrinks (--size=48); see the script
tools/cut_place.gd            cuts a painted picture (16:9, Gemini) to a 3:1 strip at a chosen height and shrinks
                              it (Lanczos, kept painted) to 1080x360 JPEG
tools/cut_givers.py           cuts the contract givers' portraits (step 28a) from art_source/gemini/givers/ to 512x512
                              squares in assets/illustrations/givers/ (python tools/cut_givers.py; needs Pillow)
tools/cut_places.ps1          runs it over every painting in art_source/gemini/places/ into
                              assets/illustrations/places/ (with -Set events, the event pictures into
                              assets/illustrations/events/); keeps each strip's height and the renamed tries
tools/import_figure_actions.gd  bakes a paper-doll set's Gemini action sheets (bare, and one per layer, weapon or shield) into
                              its attack and death clips (step 25), sheet C (in <set>/c/) into its spear and polearm moves,
                              and sheet B (in <set>/b/) into its guards, brace,
                              shield punch and thrown back (step 27); for the sets painted from the man's poses it leaves
                              out the thrust's frame 5 and the two-handed swing's frames 3 and 6 (KEEP_FRAMES; a set may keep its own frames, in
                              its own order: KEEP_FRAMES_BY_SET); every sheet cut at 1344 wide, each frame keeping only
                              the thing's big pieces; sheet=12/axes bakes one sheet alone; pilot=DIR also cuts the
                              mannequin pilot's pictures (pilot-*) by colour and writes their strips to DIR, to compare
tools/cut_still_layer.gd      cuts a paper-doll layer Gemini painted over a set's still mannequin onto the set's canvas,
                              fitted to its idle, walk and hit (the figures pilot, 2026-12-20; see *Figures*)
tools/gear_layers.gd          step 33f-2's gear layers from Gemini, seven peoples a picture: make (the mannequin and
                              dressed sheets), prompts (gear_layers_prompts.md from gear_layers/pieces.md), fit
                              [ID...] (how far a women's piece stands outside each body), cut [ID...]
tools/still_layer.gd          the cutting both share: the stretch checked by the greens, each art pixel read from the
                              middle of its block, the layer fitted to the idle, walk and hit
tools/make_mannequin.gd       turns a 12-frame bare sheet into a flat green mannequin sheet (actions_mannequin.png); from
                              the elf woman's sheet 4 on every layer is painted over it, and the bake cuts any picture
                              painted over the mannequin (it sees the green) by colour instead of by its difference
                              ; it reads a sheet saved as PNG, JPEG or WebP, whatever its name, and of two sheets with one name (a .png and a .jpeg) bakes the newer and says so;
                              a weapon painted on past its row's top into the row above (a greatsword held straight up) is followed
                              across the edge, up to a quarter of a cell, and one flung out past its frame's right edge (a flail's ball at full reach) up to a third of a cell, every 12-frame clip keeping 32 pixels on each side of the canvas for it (anims.json "side"); a weapon or shield frame left (nearly) empty is named, to paint again;
                              the 12-frame sheets (in <set>/12/<folder>/: 6 by 4, two clips of 12 frames, SHEETS_12 in the tool,
                              art_source/gemini/figures_12frame_plan.md) bake the same way, at about half the frame time;
                              the big weapons' sheets (greatsword, great axe, maul, spears, polearms) hold one clip in 6 by 2
                              tall cells, the figure small in the lower half, and their clips keep 32 pixels over the canvas and on each side
                              for the blade held high or level (anims.json "above" and "side"; the battle draws them out into the frame's margin);
                              such a sheet is cut at twice the width, laid out first by tools/make_tall_sheet.gd; a clip
                              painted with one weapon for its kind (the maul's, Paperdoll.CLIP_WEAPON) lends it to every
                              weapon of that kind with no layer of its own there (every two-handed mace swings the maul);
                              a weapon with a layer of its own picture ("picture") swings that first (the elf woman's nine mauls)
tools/make_tall_sheet.gd        lays a big weapon's painted bare sheet (actions_painted.*, 6 by 2) into cells twice as wide and
                              tall, each frame at the bottom and to the side its PLACES letter says (L, C, R), away from its
                              blade, as actions_bare.png: the room Gemini would not leave
tools/sheet_to_png.gd           turns an actions sheet saved by hand from Gemini (its big JPEG, a WebP) into the 1344x756 PNG
                              the import reads, the background pure white again
tools/figure_clips_sheet.gd     a picture of people's attack clips as the battle draws them, one row per RACE:SEX:WEAPON[:LEFT[:CLIP]] (CLIP: an action, or guard)
                              (RACE:SEX:* for every weapon)
tools/clip_layers_sheet.gd      a set's baked clip drawn from the layers named, to look at a set before all its parts are painted
tools/sheet_rows.gd             one row cut from several actions sheets and stacked, to compare a set's weapons frame by frame
tools/figure_refs.gd            the references Gemini is shown for a set's action sheets: its bare body, and the body wearing
                              each of its layers, six times larger on white (art_source/gemini/figures/refs/)
tools/sheet_layer.gd            the paper-doll experiment: the difference of two Gemini sheets (bare, and with one thing added)
                              as that thing's layer, frame by frame (art_source/gemini/figures_experiment.md)
tools/cut_figure_sheet.gd      cuts a figure's Gemini sheet (or a layer of one) onto a paper-doll set's canvas, anchored by the legs
tools/cut_beast_sheet.gd       cuts a beast's Gemini animation sheet (6x5 frames on white) into the stills and frames
                              the beast importers read (step 23d, the dire wolf); two sheets A,B of 6x4 (the gold ant on)
                              give 12-frame clips (A idle and walk, B bite and death, the hit from the death's start),
                              which import_beast_animations.gd plays at half the time a frame; air=5 for one that flies
                              (the hunting eagle): it hangs that high, and its death falls to the ground
tools/cut_beast_actions.gd     cuts a beast's action sheet (Gemini, two rows of six a clip) into the clips of its own
                              actions, at its own size, a leap kept in the air; it can keep solid silk, stand a clip's last
                              frame in for a spoiled first one, cut two beasts apart at the gap between them, and shift a tinted coat to the look's own greys;
                              import_beast_animations.gd bakes them
tools/cut_body_sheet.gd        cuts a people's bare body painted in Gemini (6x4 on white: idle 6, walk 12, hit 6) into its
                              frames at its right height, on its set's canvas by the feet (art_source/gemini/bodies/<set>/),
                              and a comparison beside the human and the old body (<set>_compare.png); not in the game yet
tools/sheet_white.gd           the white cleared round a figure painted on white, a shrink with hard edges and the pale fringe
                              it leaves cleared: shared by the beast and body cutters
tools/cut_weapon_sheet.gd      cuts a Gemini sheet of weapons (upright on chroma green, art_source/gemini/weapons_prompts.md)
                              into assets/units/weapons/<id>.png: green cleared, each weapon found and stood upright, shrunk
                              to its height in pixels, widened, outlined; --preview sets them beside the old ones
tools/weapon_art.gd           the weapons' scale (LENGTHS, the PixelLab ones' heights) and the shrink and outline the two
                              tools below and import_paperdoll.gd share
tools/shrink_weapons.gd       writes the PixelLab weapons into assets/units/weapons/ at their LENGTHS from the full-size
                              sources (art_source/pixellab/weapons/, weapons_pixflux/); --preview shows old beside new
tools/cut_ui_frames.gd        cuts the interface's five Gemini pictures into assets/ui/frames/: white taken out,
                              cropped, shrunk (Lanczos, kept painted) to the size they are drawn at
tools/cut_negotiation.gd      step 28e: cuts the negotiation's four Gemini pictures (art_source/gemini/negotiation/)
                              into assets/ui/negotiation/: the table, six bags, the contract, five seals and the drop
tools/code_beasts_sheet.gd    step 29: every beast drawn in code (PixelArt.CODE_BEASTS) beside a grey wolf, each at its
                              battle scale, into a PNG: `-- OUT.png`
tools/loot_stats.gd           step 23e-5: what a won battle leaves on average, by faction and strength (gold, items as
                              sold worn, the late pieces among them and what they would cost to buy); `-- --rolls=100
                              --tiers=4,5 --factions=orcs` (about 4 minutes for all four factions at 100 rolls)
tools/march_sim.tscn          step 30g: a month's march of a new company through the game's own time (eating, hunger,
                              spoiling, mending, healing, hunting and foraging), a battle every few days and a market
                              topping up; a line a day and what each supply cost a day against the wages; `-- --days=30
                              --company=8 --terrain=forest --hunter --mule --battle-every=4 --hurt=0.7 --wear=0.6
                              --faction=undead --market-every=7 --quiet`, `--money=early|middle|late|famous` for a company's gold in and out by its size (44c), `--start-day=181` to start in winter (31e:
                              a line for each season in the summary; a few seconds a run, a year about a minute; saves
                              in user://saves_march)
tools/shop_sim.tscn           step 42b: the gear a company finds for sale as it goes from settlement to settlement, by grade and day; `-- --worlds=8 --days=90 --every=3`
tools/pit_sim.tscn            step 42f: how good the fighting pit's odds are: whole bouts played by the AI, the house's guess beside who won; `--bouts=40 --from=1 --animals`
tools/trade_sim.tscn          step 32: settlements' attachments and trade (the game's own Trade) on generated worlds: how many
                              places make each ware, how scarce each is with the carts and without, the carts on the road, how
                              often a level changes, how many carts the world's warbands attack and rob (32b), how often they
                              burn or take an attachment and how many settlements ask for goods (32c), the prices of food and of the
                              rest by season (32e, `--days=300` for a year); `-- --worlds=8 --presets=medium`, or `--one=medium:1` for one world
                              settlement by settlement (about ten seconds a preset; saves nothing)
tools/kit_stats.gd            prints every kit's average stats and level against its numbers before step 13a
                              (--rolls=N, --kits=a,b), or with --skills the skills they know, or with --fatigue
                              their Endurance, the gear's fatigue, the pool, the blow's cost, how many blows a fresh
                              pool holds and how many come back a turn (19e)
tools/balance_compare.py      compares setups of the standalone battle on the same seeds, many at once (36f; Python)
tools/balance_runs.ps1        plays standalone battles with the AI on both sides, every faction and strength, with
                              the actions and with --plain-ai, and sums up the wins and the actions used (17e), and
                              how each side tired (19e: the battle's FATIGUE line); since 18h with -CompanyLevel N
                              (--company-level) and every action and passive skill counted per side (the ACTIONS line);
                              since 23e a late company with -CompanySize N and -CompanyGear N
tools/gemini_image.ps1        paints a large illustration with Google's Gemini API (see *World map art*)
tools/coop_check.ps1          whether battles come out the same on two PCs (step 40c): records them on one, plays them again on the other
tools/net_try.ps1             two games on this PC playing one company together (step 40d), and all that can go wrong; -Shots for pictures
tools/window_shots.ps1        screenshots every window at every screen shape, in both languages
tools/clean_centaur_still.py  reads a centaur's still from Gemini back onto its 72 by 72 grid and lays the human half back (Python)
tools/import_centaurs.gd      puts the centaurs' bodies, their four moves and their gear (helmets and hair lent by the humans, chest pieces and bardings painted for them) into the paper dolls;
                              -- --only=top-chainmail,top-gambeson fits just those layers again; --sex=male --moves=death just that one's
                              move, every layer of it (the two can run side by side)
tools/lay_barding.gd         how a barding lies on the horse in every frame of its moves (step 45c); used by import_centaurs.gd
tools/cut_centaur_gear.py     cuts the gear painted over the centaurs' two mannequins into a layer for the man and one for the woman (Python)
tools/cut_centaur_sheets.py  cuts the centaurs' sheets (4 by 3, twelve frames of one move) into frames of true pixels, with a moving preview (Python)
tools/shield_views.py        lays four frames of the elf woman's sword sheet side by side, on the green dummy, as the reference each shield's
                             prompts attach (refs/<shield>_held.png): how it looks from the outside, the inside, tucked in, raised (Python)
tools/fit_layer.py           brings a layer whose dummy Gemini drew larger or smaller back to the mannequin's size and place, painting nothing again (Python)
tools/arrange_frames.py      puts a painted bare sheet's frames in another order, or a little to one side of their cells, painting nothing again (Python)
tools/cut_world_map.py       cuts the world map's painted sheets into assets/world/map/ and says which pieces make up each land (step 41b, Python;
                              `--look FOLDER` also writes a picture of each land's pieces); then `--import`
tools/land_shot.tscn          saves the land of a whole map as the game draws it (needs a window): `-- OUT.png --preset=medium --seed=7 --snow=0.6 --crop=X,Y,W,H --zoom=2`
tools/world_map_layout.py    cuts the world map's sheets from Gemini and lays out a range, a wood, a swamp and hills to look at (step 41a, Python)
tests/save_roundtrip.tscn     automated save and load test
tests/progression_test.tscn   automated test of XP, levels (kits' fighters rolled in ranges, grown to their
                              level and taught skills; step 18a: levels to 99, the points' rhythm, veterans,
                              pools of whole branches, the reset of a save on an older tree), the market (the price pass: gear at 3 to 4 times its worth by grade), Endurance (ranges, race bonus, level ups, old saves,
                              its tooltip), step 21b's breakdowns (every stat of forty recruits sums to the sheet, the
                              sources named, the gear compared, on the screen), the gear's fatigue and the fatigue pool (Broad back, flight, item
                              texts, the oldest saves' Initiative; fatigue in battle is in the combat and battle
                              input tests), gear (the slots, the bag (23h-1: its size, swaps and their
                              wear, two-handed weapons, the save, mending, the Company screen's buttons), the quivers
                              (23h-2: what each weapon needs, every archer kit and recruit armed, the reasons, the
                              market's), thrown weapons (23h-3: the left hand for anyone, not a second weapon, the
                              kits and their spares, Equip), bodies, legs and feet,
                              accessories, old saves), market, races in the tavern and the company screen, paper-doll
                              figures (every look, armor and helmet shows, breathing, the animations: every layer
                              fitted, frame sizes, idle, walk and recoil in battle), an icon for every item and the
                              list of art still missing, and a painted icon for every skill branch and ability (on
                              the tree and in its tooltips)
tests/combat_test.tscn        automated test of line of sight, the Load (35a: the five slots, the Room, the soft
                              edges, strength never taking a tree, a skill's share and chance), the fog of war (34a: sight and where it comes from, what a
                              fighter and the side see, the hidden, a shot only at what the shooter sees, a striker
                              seen), lying low (36a: from how near by the Load, the ground, who they are and the dark, the
                              cover, each seeing for themselves, the AI in wait and its search; 36b: who is surprised, the
                              odds, the damage, no parry, Quick reflexes), zone of control, morale,
                              injuries, shields, skills,
                              the battle's tooltips (21d: every stat, the Shield Wall, marks, the weapon, the tile, the
                              end window's columns),
                              races (flight, landing on rocks, fences and crates, gallop, thick skin, forest-born),
                              passing through allies, retreat, allies and the militia, heavy blows, each man's
                              deeds, the log's links to units, the blow's lean and the fallen (laid down under the
                              living, who bleeds), the painted pieces on the field (seeded, off blocked tiles and
                              each other, features in the middle, the grass share reached, the snow's and
                              desert's own sets, the forest's, hills' and settlement's
                              mixed in, a lair's leavings its faction's own), the battle's
                              marks (blood capped and seeded, the fallen's dropped weapon), the actions from the
                              gear (each weapon's and shield's, their order, costs, reach, cooldowns, once a
                              battle, the Techniques' points given back; 17b's: parry, overhead cut, find the gap,
                              hook shield, point blank, spearwall, the items' summaries; 17d's AI: the daze, the
                              hook, the roundhouse, a cooldown, the stances), fatigue (19c's costs, pool,
                              Initiative, the undead, the sheet; 19d's AI pricing its attacks and catching its
                              breath, and the fatigue skills: Hardy, Quick feet, Hips not arms, Second wind), the weapon
                              branches and the third actions (18b: every weapon's, the skills that better one action,
                              who each reaches and what it leaves, the AI with them), the fighting styles (18c:
                              the wall beside, the one foe, the open guard, the second blow, the AI's feint), two
                              weapons (18d: each action with its own hand's numbers and skills, what follows), the
                              skills' actions (18e: who each is for, the called out, the horn, the AI), the roles (18f: each
                              skill's number and when it counts, the start of a turn, no two alike), the backgrounds and
                              races (18g: the same, the poison, the nerve, who is stopped and who is not moved; 18g-2: the six
                              new actions, what stops them, the AI), head hits and damage kinds (20b: the two layers,
                              how often the head is hit and by what, a quarter more on the helmet alone, the wear kept
                              apart, the sheet and odds, Spread the blow and Rings that turn, every weapon's kind), injuries
                              during battle (20c: the chance by the blow's share, beasts and the undead, the injury
                              by kind and part, the same injury twice, Endurance, the tooltip), lasting injuries (20d: for good,
                              never twice, saved, by blow, the scarred recruits, the tooltip), bleeding (23e-2: more
                              with each wound up to 9, two turns, never the last Health, not the undead; 23e-3: Blood
                              fury up to +6, Too stubborn to fall once a battle), armor that holds (33b-1: the five
                              conditions and seals, the dagger and Find the gap, armor three times, the beasts' hide by
                              tier, mending, old saves), the cleaver, flail and polearm (33b-2: their numbers, the
                              weapons moved, grievous wounds, Open the wound, the butcher's block, Whirl, the hook,
                              Cleave the helm, the branches)
tests/coop_test.tscn          automated test of playing together (step 40a): names, fighters shared out, handed over and hired, a campaign
                              shared halfway and back, the save, older and broken saves, the new campaign's question, the
                              Players window, the marks in a real battle, the call of the next player, the level ups by
                              player; and none of it for somebody alone; orders that are none, or refused (40c); fifteen
                              battles, and a campaign's, recorded and played again the same turn by turn (tests/battle_bot.gd
                              gives the orders), at other speeds, in Portuguese and with the mouse wandering; what comes from
                              another PC looked at before it is used, and who gets in (40d); a friend looking on (40e): the
                              buttons of every window pressed and nothing changed, the captain's campaign never saved; what a friend
                              may ask for (40f), each request good, forged and too late, and every event told to another PC
tests/coop_check.tscn         not a suite: what tools/coop_check.ps1 runs (step 40c)
tests/net_try.tscn            not a suite: one side of what tools/net_try.ps1 runs (step 40d)
tests/coop_records/           the battles recorded for the other PC
tests/battle_input_test.tscn  automated test of the battle keys (Tab, Shift+Tab, Enter, F1, Esc) sent as real input,
                              the camera (34-0: the wheel, a right drag, a right click, the follow, Z) and the fog in a
                              real battle (34a: the veil, the hidden not drawn, the hooded ? in the turn order; 34b: a
                              walk stopped where an enemy comes into sight, its AP kept, the log's Spotted; 36a: Lie low's
                              button, cost and mark, found from near, what gives them away; 36b: the first blow spent, the
                              nerve it tests), the start of an ambushed battle (36c), a camp by night
                              (36d: the fire's light, the sleepers, shaking them awake, their armor, a garrison asleep), placing the
                              company (36e: where and why not, clicks, Tab, the start),
                              the Bag action and its window (step 23h-1: armor greyed, a swap's AP and fatigue, Esc),
                              a real shot spending an arrow and the side panel's count (23h-2), real throws emptying
                              the hand, the spare from the bag and the weapons given back (23h-3),
                              the animation speed, hurrying the AI with Space held, the rolls in the log and
                              hovering names in it, the action picked first (nothing without one, key 1 picks the
                              blow, it stays picked), what a hit leaves (a daze, a hooked shield, a shove; 33b-2: an open wound bleeding, Hack
                              away, Pull down dragging a tile closer, a whirling flail's free blow) and a
                              spearwall's blow in a real battle, four to fifteen action buttons fitting the
                              board's width, each with its icon, and the third actions played out in a second
                              battle (18b: staked, split, shaken, dented, answered, gone through, the Rain of
                              arrows aimed with a click and asked about friends) and the fighting styles in a third
                              (18c: shoved, pushed off the wall, the wall that stands, swung round, feinted, read; 18d: the
                              other hand, the whirl; 18e: every action of a skill, picked and clicked; 18f: stopped by a miss,
                              through the gap, the word given, a kill that frightens; 18g: halted, trampled,
                              poisoned, propped up, paid by the head; 18g-2: snared, netted, blinded, playing dead,
                              borne by the wind; 23e-2: torn by a dire wolf, the sheet's Bleeding, bound and stanched;
                              26: Dies hard, once a battle)
tests/world_test.tscn         automated test of the world generator (settings, reachability, rivers, noble houses,
                              same seed same world, old worlds, speed, the places' painted pictures), the surgeon (20e:
                              where, a castle's for friends of the house, the prices, halve once, heal now, the mood), the
                              world's tooltips (21c: standing levels, Glory tiers, the side panel, kinds of settlement,
                              the market against the company's gear, prices, a warband's strength, contract kinds), a
                              young company's world (23g: day one's rabble, each people on its day, the first ten
                              days' bands, early raiders and road watchers, the day's tooltip), the supplies (30a: a new
                              company's start, food in days, what each market sells by kind, region and sack, the
                              stand-in prices, buying and selling, spoiling days, the save and an older save's start,
                              the top bar's counters, the market's and the Company screen's supplies), eating and hunger
                              (30b: one each, the soonest to spoil first, a kind each, the variety's mood, spoiling,
                              the warnings, a night hungry, no healing, wasting, deserting and starving, the save),
                              tools (30c: a unit for every 10 points mended, the Blacksmith's 20, fewer tools mend
                              less, none nothing, the journal once, the smallest entries first, a night in camp),
                              medicine (30d: a unit for 10 Health and a day of an injury, half speed and no injury
                              healing without it, the inn's healing free, the journal once, the Herbalist's 20),
                              carrying (30e: weights, the limit, the slower march, the mule and the cart bought, sold,
                              fed and lost in a retreat, the save, the top bar's and the Company screen's load),
                              living off the land (30f-1: a battle's supplies by faction, a haul in whole entries,
                              hunting and foraging by terrain and climate, two hunters at most, a night in camp),
                              the supply icons (30g), the seasons (31a: the calendar, thirds, the snow's cover coming
                              and melting, snowed cells nearest the North first, never the Desert, battles on snow,
                              the journal's winter; 31b: foraging, hunting, spoiling and food prices by season, nothing
                              from the land in winter or under snow; 31c: mud, high fords, the Desert's heat, winter's
                              snow, the North's rivers frozen and crossed, the pathfinding refreshed, ashore at the thaw;
                              31d: bands by season, free wolf packs, events' seasons and weights, cold nights)
tests/factions_test.tscn      automated test of the enemy factions and lairs (warbands, looks, undead, piercing,
                              nimble, loot, where lairs show up, lair warbands, lair battles, old saves; 23e-2: the
                              late packs' Elders, Tearing jaws, the bigger late packs and broods; 26: the boars' kits,
                              actions, skills, sounders, wallow and token, Headlong charge, Bowl over, Ripping tusks;
                              23e-3: the orcs' Blood fury and Too stubborn to fall by tier, their weapons' upgrades,
                              the late hordes; 23h-4: every orc weapon line's four grades, the shield-tusks, hurlers
                              and skullbreakers, almost no bows; 23h-5: every goblin weapon line's four grades, the
                              netters, snarers, poisoners and pole-hands, a trick in every gang; 23h-6: every undead
                              weapon line's four grades, the javelineers, wardens, huscarls and reavers; 33a: every
                              weapon's grade and path, the price bands, the grade in the summary and tooltip, the
                              markets by grade; 33e: every armor, shield and accessory path, each grade a step up and
                              in its band, the heavy path's fatigue, the closed helmets' cost to shooting, the hands
                              slot worn, counted and saved, a village's market Common only)
tests/translation_test.tscn   automated test of the translations (every text translated, same placeholders) and of the
                              glossary (every term's tip, the stats' names, the hoverable terms, in both languages)
tests/contracts_test.tscn     automated test of ambushes (36c: the chance, the eyes, when there is none, the roll, the save, the
                              Glory), the night watch (36d: who, what it costs, the chances, the lairs, the save), the
                              company's ambush (36e: the chance, where not, the map's wait, the window) and of contracts (the days allowed, the rumours, retreats, victory, pay, time
                              running out, a vanished warband, old saves), each kind of contract (escorts too), the contracts journal
                              and the company's mood (paydays, battles, the inn, the long march, saves, the Company screen)
                              and the events (conditions, cooldowns, the clock, choices, pages, effects, saves, never a scar, the second scenes' pictures,
                              21e's choice tooltips: who, and nothing of the odds, costs or gains),
                              batch 2's events about the company's people (desertion, leaving and coming back,
                              raises, traits, the stranger, sickness, once for each member, saves) and batch 3's
                              chains (flags, the returns' events, the kept deserter, the spared raider, the widow's
                              son and the smith's ore link by link, the reforging, saves) and batch 4's (the new
                              conditions, {toll}, {rival}, {fallen}, the pilgrims, the better weapon, the rival's
                              reputation, losing a trait, the Wild Hunt's rider) and batch 5's (30f-2: supplies carried,
                              given and lost, the rats, the farmer's cart, the hungry village; 30f-3: supplies at the table and a
                              village's pay in kind), and step 28a's contract givers
                              (one for each settlement by its kind, kept, the same for an old save, saved; every
                              talk's text filled in both languages) and their talks (Talk, Accept as offered,
                              Decline and Esc, the closing paying one contract at a time, tooltips), and 28b's
                              signing (how much ink counts, the points kept, Clear and Back, the signature kept on
                              the contract, through the save and in the journal), and 28c's table (the labeller on
                              the eleven lines the model was tried on, every rule by personality, the ceiling, floor,
                              repeats, patience and rounds, the terms into the contract and the pay, the save, the
                              window), and 28d's AI without its model (what it is told, how its answers are checked,
                              the fallback, Options), and 28e's painted table, bags, contract and seals (each in,
                              drawn, and the wax poured once signed)
```

To create a new weapon or armor, all it takes is an entry in `GameData.WEAPONS` or `GameData.ARMORS`
(and, for its look, `"art"`: the PixelLab weapon picture in `assets/units/weapons/` the figures hold, or a
line in `Paperdoll.BODY_ART` / `HEAD_ART` for armor; the code drawings in `PixelArt.WEAPON_SPRITES` /
`BODY_ARMOR_SPRITES` / `SHIELD_SPRITES` are for a people with no figures yet).
A weapon with `"two_handed": true` is two-handed; with `"ignores_shield": true`, it splits shields.
A new skill is an entry in `GameData.SKILLS` with its branch and tier. A bonus that is only a number goes in
its `"mods"` (the keys in `GameData.SKILL_MOD_KEYS`, applied through `Combatant.skill_mod()`); anything else
needs its own rule (search for `has_skill`). A new branch is an entry in `GameData.SKILL_BRANCHES`: its
`"when"` is a weapon type (the `"family"` on each weapon), `"light"`, `"heavy"`, `"shield"` or `""` (always).
Backgrounds list the branches that suit them in `"branches"`.

### Figures (paper dolls)

Every humanoid with PixelLab art (human, dwarf, elf, winged, orc and goblin men and women, skeletons and draugr)
is stacked in the game from layers (`scripts/art/paperdoll.gd`), so whatever they wear and hold shows on them:

1. the bare body of their race and sex (`assets/units/paperdoll/<race>_<sex>/bare.png`);
2. what is in the legs and feet slots: each people's basic trousers and boots, or better ones (an empty slot
   shows the bare body);
3. the body armor, then their hair look (cut off above a hood or helmet, so crests don't poke through), then
   the headwear;
4. the shield in the far hand and the weapon in the near hand, held level towards the enemy (bows upright).

They face south-east; the battle mirrors the enemy's. Team colours are the rings at their feet. The upper body
sinks 1 px on half of a 1.4 s cycle, so everyone breathes, whatever they wear. The picture is cropped around the
body with its bottom row on the feet, at a whole 2x in battle (like the beasts; step 10f), so every art pixel is a clean
square: 2, 3 or 4 screen pixels on a 1280x720, 1920x1080 or 2560x1440 window (sizes in between scale it unevenly).
A figure, about 90 px tall, stands into the tile above its own; the health bars are slim, just over the head. On the
map, PixelLab figures and beasts keep their old size (`MapToken.PIXELLAB_SCALE`). The item icons on the Company screen come
from the same art.

**Animated figures** (step 10). A set can have real animations instead of the breathing: PixelLab animates only
its bare master, and every item layer is fitted to each frame in code, so all the gear follows for free. In battle
an animated figure loops its **idle**, plays its **walk** while it moves (instead of the hop) and its **hit**
recoil when struck (instead of the shake). Attacks and deaths are tweens of the dressed figure (step 10e),
for every unit animated or not: a blow winds up (a step back, leaning away), lunges leaning in, and after the hit
follows through a little past and settles back; the fallen stagger, topple ever faster onto their back, bounce once
and stay where they fell for the rest of the battle, darkened, under the living, with a pool of blood (not the
undead, nor the wagon), and no ring or bars. Every paper-doll set
is animated (idle 4 frames, walk 8, hit 7; **the centaurs** 12 each: they breathe, gallop, flinch and fall (2026-12-25): the man goes down over his
knees onto his side, the woman folds her legs and sinks forward; asleep they lie on their bellies; their blows wait for their paintings, `centaur_blows_prompts.md`, and until then they lunge); a code-drawn figure (a people with no art yet) is not,
and every beast look (idle 6, a run for the walk 6, hit 6, a bite 6 and a death 4: painted in Gemini as sheets of 30 frames (the gold ant in 12-frame clips at half the time a frame, from two sheets),
the look's still being the sheet's first frame, cut by `tools/cut_beast_sheet.gd`; PixelLab's first animations of the grey
and black wolves and the warg are replaced). A figure with an **attack** clip plays it instead of the lunge (the blow lands on its middle
frame), and one with a **death** clip plays it and lies on its last frame instead of toppling over (`BattleUnit.lunge()`,
`play_death()`); a shooter with one plays it before its missile flies (`play_shot()`: the spitting spider); the others lunge,
shoot and topple as before. **A beast's own actions** (step 37) play clips of their own, twelve frames, when its look has them (the
action's `motion` in `GameData.ACTIONS`): so far Hamstring for every wolf but the grey, the warg's Drag down, the black spider's Web and the spitting spider's
Blinding spit; a look whose clip is not painted yet plays its bite. **People's special moves** (step 25e, 2026-12-24) do too: `Paperdoll.SPECIAL_MOVES` names each action's clip by the
weapon's kind (Ring the helm, the Headsman's cut, the Roundhouse, Hook shield, Break their nerve, Find the gap, Last kindness...), and `STRIKE_FRAMES` the frame it lands on, as painted; `SPECIAL_GUARDS`
gives a stance its weapon's own guard (the sword's roof). An action plays its clip when all of the figure is painted for it, **the elf woman so far, her bow's shot and *Rain of arrows* among them**, and the plain blow until then; a sheet baked later plays
with nothing to change. The Roundhouse is one swing, striking each of them as it goes round. **People** (step 25): a paper-doll set may have Gemini's action clips (`attack_slash`,
`attack_thrust`, `attack_heavy`, `attack_shoot`, `death`, painted as "the same sheet with only X added" and baked by
`tools/import_figure_actions.gd` from `art_source/gemini/figures/<set>/`); a person plays their weapon's blow
(`Paperdoll.attack_clip()`) and their death when every part of them is painted for it, so far the human man in any of his armour, legwear, boots and
headwear, with any hair, with every weapon and every shield (step 25b), and the human woman likewise (step 25c), and the dwarf man and woman too (step 25d); the other sets are still to paint. The sets painted from the man's poses (the human man and woman, the dwarf man) thrust in 5 frames and swing a two-handed weapon in 4 (the human man in 5: his frame 3, the lower wind-up, plays before frame 2, the owner, 2026-12-17) (the owner, 2026-12-16: the left-out frames put the fist on the shield and swung the weapon backward); the sets painted after them get those rows from new descriptions and keep all six. **Sheet B** (step 27, `<set>/b/`; the code is in, the art not yet painted): `guard_one` or `guard_two` (`Paperdoll.action_clips()`: two-handed weapons take the second), `brace`, `shield_punch` and `thrown_back`. A stance (Parry, Levelled spear, Answering steel: the guard; Shield Wall, Heels in the mud: the brace) plays its clip, then loops its last three frames while it lasts, and is where the figure comes back to after a blow or a hit (`BattleUnit.pose`, `refresh_pose()`); a blow that misses a man in his guard is parried, one that misses a man with a shield blocked (the first three frames; `play_miss()`); the Shield shove and Shield bash play the shield punch (an action's `"motion"`); whoever they, a Sweep, Ring the helm or Bowl over hit is thrown back and down (`"throws_back"`). Without the clip each falls back to what it did before. **Sheet C** (`<set>/c/`, 2026-12-17; painted for the dwarf woman): the spears and polearms, `attack_thrust_two` (a two-handed spear's thrust), `attack_pole_cut`, `attack_thrust_over` (a one-handed spear thrust overhand over the shield), `attack_hook` and `brace_spear`. A spear plays the first of `Paperdoll.attack_clips()` drawn for every part of the person: the two-handed or overhand thrust, else sheet A's `attack_thrust` (the sets without sheet C); daggers keep sheet A's. The polearm cut, the hook and the spear brace are baked but nothing plays them yet. The dwarf woman's overhand thrust shows its hit twice (`KEEP_FRAMES_BY_SET`: her frame 4 crouches). A figure's animations are built only when a battle asks for them (about 0.1 s for each new look, then
cached); portraits and the Company screen use the still picture. The animations' frames share one size, cropped
around all of them, and stand on the feet like the still picture. Known flaws, small at battle size: a bare arm
swings out of the sleeve in the human woman's recoil, and a flash of bare leg shows where the elf woman's legs
cross.

How a set gets its animations (see `docs/world_art_prompts.md`, *The free way*):
1. In PixelLab, animate the set's master, south-east only: the `breathing-idle` and `walking-8-frames` templates
   (1 generation each), and the hit as a custom v3 animation started from the rotation, its prompt naming what
   stays still (head level, arms low, feet planted). Templates that bring their own stance, and attacks, break
   the gear.
2. Put the frames in `art_source/pixellab/anims/<set>/<idle|walk|hit>/frame_NNN.png`.
3. Run the import (after `import_paperdoll.gd`, and again whenever a set gets a new layer), then let Godot
   import the strips:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_animations.gd
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

It writes `assets/units/paperdoll/<set>/anim/<animation>/<layer>.png` (each layer as a strip of frames, the
trousers and boots trimmed to the legs) and `anim/anims.json` (the frame count, seconds per frame and where the
hands are on each frame, for the weapon and the shield). To look at one animation fitted with a given outfit:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/anim_fit_test.gd -- --frames=res://art_source/pixellab/anims/human_male/walk --clip=bottoms,shoes --zoom=5 --out=res://art_source/pixellab/step10/sheet.png
```

(the folder also needs the master's rotation as `rest.png`; the step 10 tests in `art_source/pixellab/step10/`
have it.)

**A beast's animations** are simpler: it wears nothing, so PixelLab animates the whole figure and nothing is fitted.
The battle faces beasts by the **east** view, so only that one is animated; the prompts and prices are in
`art_source/pixellab/variants.md` (*Beasts' animations*). Put the frames in
`art_source/pixellab/anims_beasts/<look>/<idle|walk|hit>/frame_NNN.png` (the look's id in the game: `wolf_grey`, `warg`),
then:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_beast_animations.gd
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

It writes a strip per animation and `anims.json` in `assets/units/beasts/anim/<look>/`, all of a look's frames cropped alike
with the standing figure in the middle, on its feet. `PixelArt.beast_animations()` finds them by the look's id: a look with
no folder stands still as before.

**Humans (man and woman) have their own art for all the armour** (2026-12-11): leather cuirass, chainmail, plate,
iron and closed helmets, leather leggings, mail chausses and hobnailed boots; the elf woman her own chainmail and iron
helmet, painted in Gemini (2026-12-20, the figures pilot). On the other peoples some gear has no
art yet, so it borrows the nearest layer, recoloured (`Paperdoll.BODY_ART` and `HEAD_ART`):
leather, chainmail and plate are the gambeson in brown, grey rings and dark steel; the iron and closed helmets are
the hood as a mail coif; leather leggings and mail chausses are the people's trousers in brown and grey rings, and
hobnailed boots their boots in iron grey;
the buckler is drawn in code. A weapon's `"picture"` (with `"picture_tint"`), when it has one, is what the still figure holds and its icon (`Paperdoll.still_art`); its `"art"` stays the layer the painted attack clips swing, so the woodcutter's axe, the orc great cleaver and the legion bow (PixelLab Pixflux pictures, 2026-12-16, sources in `art_source/pixellab/weapons_pixflux/`) hold their own picture but still attack with the bearded axe, war axe and horn bow until painted; since 2026-12-17 the eleven masterwork and late market weapons (broadsword to arbalest) hold their own Gemini picture (`art_source/gemini/weapons_prompts.md`, sheet A) and attack with their borrowed art too, and since 2026-12-19 68 more do (sheets B to H: the seven named weapons, the seven mauls, step 33c's fifty-two); a crossbow is held level by its family, whatever its picture is called (the war axe, greatsword, wooden and reinforced shields have their own PixelLab pictures since 2026-12-11; a shield's is `assets/units/weapons/<look>_shield.png`). Accessories are not shown on the figure; their icons are Pixel Engine pictures (2026-12-13; the Tusk of the First Chief 2026-12-16),
`assets/ui/item_icons/<item id>.png`, used as they come (not snapped, so the ring keeps its blue stone), with the old code
drawing for an accessory without one. **The centaurs** (2026-12-23) were painted in Gemini, their human half being the humans' own, pixel for pixel: they
wear the humans' helmets and hair (and, down to the waist, any chest piece not painted for them yet: `Paperdoll.missing_layers` names it), laid on their own bodies
by `tools/import_centaurs.gd`. **Their bardings** (step 45c) are painted over the same mannequins and laid along the horse by `tools/lay_barding.gd`: stretched from the rump to the waist and bent with the line of the back, frame by frame, so the pattern stays whole. **Their own chest pieces**, all nineteen (2026-12-24), are painted over their mannequins and cut by `tools/cut_centaur_gear.py`: the skirt falls over the horse's
shoulders, moves with the waist and passes behind the near arm. In small portraits they show their human half and the horse's front (`PixelArt.bust`).

**Adding art**: weapons are painted in Gemini since 2026-12-17 (`art_source/gemini/weapons_prompts.md`): cut a sheet with
`tools/cut_weapon_sheet.gd` (the command is in that file), let Godot import the pictures, and give each weapon
`"picture": "<id>"`. Put the PixelLab outfit export in `art_source/pixellab/bases/<race>_<sex>/x/` (the older weapons are in
`art_source/pixellab/weapons/<name>/`), then run the import and let Godot import the new pictures:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_paperdoll.gd
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

A set's own layer named after the item replaces a recoloured stand-in by itself (`Paperdoll.set_layers`):
`top-<item>` for the chest, `bottoms-` for the legs, `shoes-` for the feet and `head-<look>` for headwear, with `_`
written as `-` (`top-chainmail`, `head-closed-helmet`); the tables' untinted entries, such as an orc's bone armour for
any chest piece, are chosen looks and stay. Any other new layer is used once a table in `Paperdoll` names it (or,
for a weapon, its `"art"` in `GameData.WEAPONS`). After new layers, run `tools/import_animations.gd` too, so they
follow the idle, walk and recoil frames (see *Animated figures*).
**A layer painted in Gemini** (the figures pilot, 2026-12-20, `art_source/gemini/gemini_figures_pilot_prompts.md`): the
piece is painted over the set's still mannequin (`tools/make_mannequin.gd` on `art_source/gemini/figures/refs/<set>_bare.png`),
then `tools/cut_still_layer.gd` cuts it onto the set's canvas under the name above and fits it to the idle, walk and hit
itself (without rewriting `anims.json`); let Godot import the new pictures. The elf woman's chainmail and iron helmet are
the first (the helmet is the look's, so her kettle hat, sallet and barbute wear it too). Gemini's action clips keep the
recoloured stand-in for a piece until it is painted on their sheets too (`set_layers` with a clip), so the painted blows
are not lost:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_still_layer.gd -- art_source/gemini/pilot/elf_female_top-chainmail.jpeg art_source/gemini/pilot/elf_female_still_mannequin.png elf_female top-chainmail
```

**Orcs, goblins and the dead show the piece they wear** (2026-12-22, `Paperdoll.wears_own_make`): a piece of their own make painted on
them is drawn in place of the one look their people had for any (bone armour and a horned helmet, a patched jerkin and a red cap,
rusty mail); `OWN_LOOKS` are the pieces that look like that anyway. **A mixed sheet** (`MIXED` in `tools/gear_layers.gd`) is one people
or two in several pieces, a piece a figure, for armor few wear: `dead_chest`, cut with `-- cut dead_chest`. The check pictures
(`_check.png`) are worth a look after every cut: skin showing through steel, white in a gap, bits of the next figure.

**Only on those who wear it** (the owner, 2026-12-22): `Paperdoll.missing_layers()` asks for no layer on a people the piece never
fits, so orcs and goblins need only their own make and nobody else needs theirs. The undead's seven pieces have sheets of their
own (`free_men_dead`: the free peoples' men, the skeleton and the draugr; `free_women`), and the dead then show each in its own
layer instead of one rusty mail for all. The orcs' and goblins' pictures not painted yet wait for their new bodies. An orc's or
goblin's piece takes its icon from its maker's figure once it is painted there (`Paperdoll.MAKER_ICON_SETS`).

**The gear's layers** (step 33f-2, 2026-12-20) are painted seven peoples a picture: one piece worn by the six men (the
skeleton and the draugr too, for what the dead wear) on `art_source/gemini/gear_layers/mannequins_men.png` (or
`_men_dead`), then by the six women, the men's picture attached so the piece is the same on everyone
(`art_source/gemini/gear_layers_prompts.md`, written by `tools/gear_layers.gd -- prompts` from `gear_layers/pieces.md`:
edit the descriptions there). `-- fit` first measures how far each women's chest piece stands outside each woman's body ("TOO WIDE"
goes back to the queue). `tools/gear_layers.gd -- cut ID` cuts each painted picture into the layer of every people
still without art for the piece, fitted, and writes a `_check.png` beside it (`gear_layers/cut.json` keeps who was cut, so
a repainted picture cuts them again); `cut` alone cuts every picture not cut yet (one whose check picture is older than
it), `--again` every one. **A helmet's own layer** is `head-<item>` (`head-sallet`); without one, it wears its
look's (`head-helmet`), as before.

To check how every set looks in several outfits, with the hands marked:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/paperdoll_sheet.gd -- --out=C:\somewhere\sheet.png
```

To list the gear that still has no art of its own, by item and set, with what each borrows (the list of layers to paint
in Gemini, since 2026-12-20, over each set's still mannequin: see *A layer painted in Gemini* above):

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/paperdoll_sheet.gd -- --missing
```

How the PixelLab sets were made, and their ids, is in `art_source/pixellab/variants.md`.

### Converting an AI picture into a sprite

Pixel Engine (model `pe_image_v1`) already delivers real pixels, at the requested size and with no background.
Its early tests (a dwarf swordsman with breathing frames, and a Gemini version) are kept in `art_source/` and
`art_source/pixel_engine/`. Since 2026-12-13 it also drew the three accessory icons (32x32), the bridge
(48x24) and the ford (32x24), 6 credits each; their originals are in `art_source/pixel_engine/`. It suits single
objects that sit on no figure. Figures and their gear come from Gemini since 2026-12-20 (*Figures*).

To convert an image from another AI (flat magenta background), keep the original in `art_source/` and run:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/sprite_converter.gd -- INPUT OUTPUT.png
```

The converter figures out the AI's "pixel" size by itself, removes the background, reduces the palette (24 colors;
a 3rd argument changes that) and cleans up the outline.

### World map art

The world map's land is drawn from Gemini's painted sheets (step 41b, `LandPainter`), one art pixel per screen pixel (32 px tiles); its icons
and the battlefield's ground are PixelLab's, in `assets/world/`.

- **The land**: the rules live on tiles, the picture does not. The tiles become smooth fields (how many tiles deep inside the mountains, the woods,
  the hills or the lakes a point is, a little ragged), and everything is drawn from those:
  - **The ground** (`shaders/world_ground.gdshader`): each region's own earth (moor, snow, heath, steppe, dry ground, sand), rock under the mountains,
    needles or leaves under the woods, then roads, tracks, rivers and lakes, each breaking up into the next through a ragged edge.
  - **What stands on it**: painted pieces of many sizes, drawn from the back to the front, each with a shadow: great mountains and whole stretches of range
    in the depth of a range, peaks, crags and slopes to its rim; hills; woods tree by tree; tilled strips round towns and villages; trees, boulders
    and ruins on the open land (only to look at: they are no places). Each region, and the snow and the desert, has its own set.
  - **What must be read stays readable**: no mountain covers a road, a river or a lake, no tree a river or a ford, and settlements, what
    stands around them and lairs have clearings. A road through the woods runs between the trees, half under the crowns before it.
  - **Along the water** (step 41f): reeds, rushes and boulders on the banks, lilies and stones in the shallows (gone under winter's ice), beaches here and there, now and
    then a boat drawn up or a torn net; nothing at a ford or a bridge.
  - **Roads and tracks** (step 41f): a road has two ruts, a village track grass between its own; the South's roads are the old empire's flagstones, where they are not
    broken. Along them stand milestones, shrines, cairns and wayside crosses, each land's own (only to look at).
  - **Winter** lies on the same pieces: white on whatever faces the sky, the lakes frozen (rivers only in the North, where they can be crossed).
  - **It is drawn once**, off screen, into one picture, and kept while the game is open; again only when the snow line moves or a lair comes or goes. The
    same map always looks the same, and nothing is saved.
  - **To add or change pieces**: paint the sheet, name it in `tools/cut_world_map.py` (`SHEETS`, `LANDS`), run it, then `--import`. `--look FOLDER`
    shows each land's pieces side by side.
- **The battlefield's ground**: Wang tilesets, `<lower>_<upper>.png` plus PixelLab's `.json` (each tile's four corners and its place
  on the sheet), drawn on a grid shifted by half a tile: each ground tile sits on a cell corner, and its corners are the four cells around it.
  `WorldArt.GROUND_SETS` lists them.
- **Settlements, attachments and lairs** (step 41g, `SettlementArt`) are drawn into the land's picture, in its shadows, its light and its snow:
  - **Each settlement its own**: a base of its land (three villages, three towns, three castles and two cities each) or, one in three, of the people who live there with
    the humans; the least used so far, so no two neighbours are alike; harbours and islets only by water. Round it a few smaller **parts** that say what is true of it: a smithy
    where there is a smith, a chapel for a church, a mill or a bridge by the water, a warehouse for a merchants' hall, the rich man's house where there is
    wealth, tents and burnt posts where there is none or after a sack. The base never changes, the parts follow the place's fortune. (Only to look at.)
  - **Castles** fly their house's colours: the flag is cut in four marker colours (bright red, deep red, bright yellow, deep yellow), which `WorldArt.in_colours` repaints; grey
    where no house holds it.
  - **Attachments** each have their picture, or their ware's ordinary one until theirs is painted; burnt ones stand charred. **Lairs** have four looks each: two for the temperate
    lands, one in snow, one in the desert; a sunken chapel, a webbed tree or a wallow in a swamp.
  - **Not painted yet**: the West's, the East's and the Desert's parts, the cities of the West and the East (a town of theirs stands in), the attachments of the peoples. Once
    a sheet is in: `python tools/cut_world_map.py`, then `--import`; nothing else.
- **Bridges and fords**: each land has a bridge of its own (`world_map/bridges_a` and `_b`, painted 2026-12-26), drawn for the four ways a road can run;
  `WorldMap._draw_bridge` takes the one nearest the road's way (`bridge_way`) and never turns it. `bridge.png`, the one plank bridge there was, is no longer drawn; `ford.png` is Pixel Engine's.
  A bridge is laid once for each place a road or track crosses the river, from the bank cell before
  it to the bank cell after it; a long crossing gets several, end to end. A track sharing a crossing with a road adds no second bridge. A ford's
  stepping stones lie square across the river's flow.
- **Tokens**: `token_company.png` and `token_<faction>.png` (`bandits`, `orcs`, `goblins`, `undead`, `wolves`,
  `spiders`, `boars`; the gold ants' is not painted yet): the company and each warband shown as a small group, facing right, trimmed to their drawn pixels so
  they stand on their ring, and drawn one-to-one (`MapToken.native`). Without one, a token shows its leader's battle
  figure.
- **Battlefields**: the battle grid uses the same ground, drawn on the same shifted grid, at 2 screen pixels per art
  pixel (one 32 px tile per 64 px cell): moorland, snow or sand by the battle's climate, with a muddy road joined to
  each (`road_moor`, `road_snow`, `road_sand`). Trees and rocks are `battle_tree_<n>.png` and `battle_rock_<n>.png`,
  with `_snow` and `_desert` versions (falling back to the temperate ones), picked per cell and also mirrored. Where a
  picture is missing, the battle keeps its code tiles and code trees. On snow the move marks, path dots and hover
  outline are drawn darker, so they show on the white ground.
- **Painted pieces** (step 16): over the ground the battle scatters painted details that block nothing, under the
  obstacles and the people: puddles, hoof prints, boot prints and mud stains on the road; moss, dead flowers,
  pebbles, grit, straw, dry leaves, lichen, flattened and dead grass and feathers in the grass (about one tile in
  ten, tried again where a tree or rock is in the way); one or two features (a cold fire ring, a cart wheel, a
  plank, a broken arrow, a torn rag, a split grain sack, pottery shards, a horseshoe) away from the deployment
  columns; never on a blocked tile or on each other (`BattleGrid.scatter_pieces`). They have their own random numbers, seeded from the
  field's, so a battle always looks the same and its rolls do not change. The snow and the desert have sets of their own
  (ice puddles, a buried shield, a frozen cloak; dust stains, a bleached skull, a rusty dagger). The forest, the hills
  and a settlement mix a set of their own into the climate's (branches and pine cones; scree and a goat's skull; hay,
  sacks, a bucket and a pitchfork), and a lair shows its faction's leavings: its two to four features are the
  faction's own only (an orc trophy necklace, goblin scrap, a bony hand and chains, silk bundles and spider eggs),
  placed before the grass (`BattleGrid.field_set`). Pictures: `assets/world/battle_pieces/<set>/`, from
  `art_source/pixellab/battle_pieces/<set>/` through `tools/import_battle_pieces.gd`, which crops them, thins the
  edges of those drawn up to their canvas edge and writes `pieces.json` (each piece's size and kind). Some pieces are
  imported but never used (`KINDS`: "unused"): at 2x, anything tall, dark or hard-edged reads as an obstacle or a
  hole, so a piece must be flat, low-contrast and small.
- **The battle's marks** (step 16d): a blow that wounds one who bleeds (not the undead, nor the wagon) spatters
  blood on their tile, more after a heavy blow (at most 4 spatters a tile, 90 on the field); the fallen let go of
  their weapon, which lies beside the body (beasts drop nothing; the weapon is still theirs after the battle). Drawn
  over the painted pieces and under the bodies, with random numbers of their own (`BattleGrid.add_blood`,
  `add_dropped`, `BattleUnit.drop_weapon`).
- **Roads, tracks and rivers** are smooth curves (`LandPainter.smooth_line`): the path finder's staircase steps are eased into
  diagonals and the bends rounded.
- **Palette**: everything uses one grimdark palette of 32 muted colours. PixelLab's pro tilesets take it directly;
  other pictures (map objects, Gemini, Pixel Engine) are snapped to it, keeping the original in `art_source/`:

  ```
  tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/snap_palette.gd -- INPUT OUTPUT.png
  ```

  The desert ground and its groves add `--map=d4b46a:a8946c,b8873e:917a58` (before the files), which dulls the two
  brightest sand tones; the desert hills and mountains keep them, so they stand out from the sand. The city adds
  `--map=b8873e:8a4232,d4b46a:a8946c` (rust roofs, not firelight), and the castle `--banner`.
  A large painting is first shrunk to pixel-art size with `--size=WxH` (a full-screen picture at 2 screen pixels
  per art pixel is `--size=640x360`).
- **Main menu**: `assets/illustrations/menu_background.png`, a 320x180 PixelLab picture (a grim moor at dusk, a
  gibbet, a castle on a misty hill, a muddy road along the bottom) drawn at 4 screen pixels per art pixel; the
  company and a warband stand on its road. Without it, the menu draws a piece of code map.
- **The places you enter** (step 14b): a painted picture across the top of each window the company walks into:
  the settlement window (its kind and region: village, town, city or castle in the Heartlands, North, West,
  East, South or Desert style), a band of the tavern above its recruits, the market (a castle's quartermaster),
  the encounter with each faction's warband, each kind of lair and the company's end. 40 in all, painted by the
  owner in Gemini from `art_source/gemini/places_prompts.md` and saved in `art_source/gemini/places/`; then
  `powershell -ExecutionPolicy Bypass -File tools\cut_places.ps1` cuts each to a 3:1 strip (1080x360 JPEG, kept
  painted like the skill icons, not snapped to the palette) in `assets/illustrations/places/`. Its table
  `$Centers` raises a strip whose top was cut (a keep, a banner); `$Names` gives the game's name to a try saved
  under another. The windows show the strip covering their box, smoothly filtered (`PlacePictures`); a place not
  painted yet would show no picture; all 40 are painted. A better try: save it under the same name and run
  `tools\cut_places.ps1 NAME` (several: `NAME,NAME`).
- **Gemini**: `tools\gemini_image.ps1` paints large illustrations with Google's Gemini API (`-ListModels` lists the
  picture models; `-Prompt TEXT -Out FILE.png [-Model NAME] [-Aspect 16:9]` paints one and saves the prompt beside
  it). It reads the key from the `GEMINI_API_KEY` environment variable of the Windows user, never prints it and
  sends it only in a request header. Google's free tier allows no pictures through the API (a Google AI
  subscription covers only the AI Studio website), so the script needs Cloud Billing turned on for the key's
  project. Pictures made by hand in AI Studio or the Gemini app go through the same `snap_palette.gd` step.

The originals and the PixelLab ids are in `art_source/pixellab/world/` and `art_source/pixellab/menu/`;
the prompts are in `docs/world_art_prompts.md`.

Each part of the campaign knows how to convert itself for the save with `to_dict()` / `from_dict()`
(combatant, town, warband, world). When creating a new stat, include it there
(for the combatant, just add the name to `SAVE_FIELDS`).

### Translations

The code, comments and data are written in English. Every text players see goes through `tr("...")` (in
methods) or `Loc.t("...")` (in static functions); the data tables stay in English and are translated where they
are shown (`GameData.item_name()`, `Combatant.title()`, `skill_name()`...). The translations live in
`locale/<language>.po` (gettext: `msgid` is the English text, `msgstr` the translation), registered in
`project.godot` under `[internationalization]`.

- **A new text:** wrap it in `tr()` / `Loc.t()`, keeping the placeholders inside: `tr("Bought %s for %d gold.") % [name, price]`,
  not `"Bought " + name`. When another language needs the words in a different order, use named
  placeholders (`Loc.t("{race} {class}").format(...)`). Then run the translation test: it prints every
  text that is missing from a `.po` file, ready to paste and translate.
- **A new language:** add its code to `Loc.LANGUAGES` and `Loc.LANGUAGE_NAMES`, copy `locale/pt_BR.po` as a
  starting point, add it to `project.godot` and to `LOCALES` in `tests/translation_test.gd`.
- The test also checks that each translation keeps the same placeholders (`%d`, `%s`, `%%`, `{race}`), in the
  same order, so a translation can never break a text at run time.

### Interface layout

Portuguese texts run about a third longer than English ones, so a window must never take its width from a text:

- A text that can grow (a name, a description, a translated sentence) goes in `UIStyle.wrapped_label()`, which
  wraps, or in `UIStyle.trimmed_label()`, which stays on one line, ends in "..." and shows the whole text as its
  tooltip. A plain `UIStyle.label()` is only for short, fixed texts (a number, a title).
- The canvas is at least `UIStyle.SCREEN` (1280x720) but often bigger: lay out against `UIStyle.screen_size()`,
  never against `SCREEN`. Pin bars and panels to the screen edges with anchors (`set_anchors_preset()` and
  offsets) so they follow when the canvas changes size; anything placed by code listens to the viewport's
  `size_changed` (or the HUD root's `resized`) and places itself again.
- Map windows (`WorldHUD._open_modal()`) get a wished size; they grow to fit their content, up to the screen
  minus `UIStyle.MODAL_MARGIN`, and scroll beyond that. The battle's end window scrolls the same way. A map window
  always has room for its bar and `UIStyle.SCROLL_BAR_GAP` beside its content, whether it scrolls or not. **A window's width must never depend on
  its height**: when it was widened only for the bar, a text one line longer in the narrow window looped until the game crashed; scroll
  bars are drawn in the windows' wood and brass (`UIStyle.make_theme()`).
- Text is drawn smoothed (`UIStyle.smooth_text()` on each HUD's root): the project draws with the nearest pixel,
  and on a canvas scaled by a fraction (a 1366x768 screen, a window smaller than 1280x720) text drawn so loses
  rows and columns of pixels. Pixel art in the interface (a `TextureRect` of a figure, an item, a banner) sets
  `TEXTURE_FILTER_NEAREST` itself to stay sharp; painted pictures set `TEXTURE_FILTER_LINEAR`.
- Tooltips go through `UIStyle.set_tooltip_text()`, which wraps them at `UIStyle.TOOLTIP_MAX_WIDTH`.
- The look (steps 24a and 24b) comes from `UIStyle`, so a new window takes it by using it: a window's title in
  `UIStyle.title()` (on its plaque), a section's heading in `UIStyle.header()` (over an iron strap), words to read
  at length in `UIStyle.parchment()` then `UIStyle.ink()` (dark ink on the page), a bar framed by
  `UIStyle.frame_bar()`. Every `PanelContainer` is the oak war-chest frame (stitched leather below 64 pixels), whose
  border reaches 7 pixels outside it; every `HSeparator` is the strap with its coin, and needs 14 pixels.
- Titles and headings are in the titles' face, Grenze Gotisch (step 24c, `UIStyle.title_font()`; `UIStyle.display()`
  puts any label in it). It draws small: `title()` and `header()` add 4 and 3 points to the size asked for. A low bar
  along a screen's edge takes `UIFrame.Kind.STRIP`, the oak frame half as thick.
- No font below 12 px; body text is 13 to 15 px.
- Check a changed window in both languages with `--screenshot` and `--lang=en` / `--lang=pt_BR`, and at every
  screen shape with `tools\window_shots.ps1` (see [Test options](#test-options)).

## Test options

Run with arguments after `--`, for example:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --path . -- --auto-travel --autoplay --speed=8 --quit-after=120 --seed=7
```

- `--auto-travel`: on the map, the company hunts the nearest warband by itself
- `--autoplay`: the AI controls your company in battles
- `--seed=N`: always repeats the same map and the same combatants
- `--speed=N`: speeds up the game
- `--open-place=ID`: with `--open-town`, the page of that place (`tavern`, `inn`, `smith`, `surgeon`, `kennel`, `weaponsmith`, `armourer`, `leatherworker`, `bowyer`, `church`, `bathhouse`, `alchemist`, `trophy_house`, `merchants_hall`, `goldsmith`, `stables`, `training_ground`; step 42a)
- `--open-town`: opens the first town on startup; `--open-town=KIND` the first settlement of that kind
  (`village`, `town`, `city`, `castle`)
- `--quit-after=S`: closes after S seconds and prints a summary
- `--quit-on-end`: (standalone battle) closes when the battle ends
- `--screenshot=FILE.png --screenshot-delay=S`: saves a screenshot and closes
- `--new-game`: skips the main menu and starts a new campaign
- `--load=SLOT`: skips the menu and loads a save (`autosave`, `slot_1`, `slot_2`, `slot_3`)
- `--negotiator-ai`: the negotiator's AI on for this run only, the setting untouched (step 28d; it needs the plugin and
  the model). `tests/negotiator_ai_try.tscn` (not one of the nine suites) plays five rounds through the real model and
  prints what it read, what the rules did, what the giver said and the time
- `--save-dir=FOLDER`: uses another save folder (with `--auto-travel` the default is already `user://saves_teste`, so the bot does not overwrite your saves)
- `--open-menu=pause|save|load|company|skills|quest|setup|options|help`: opens that window on startup (useful with
  `--screenshot`); `skills` opens the company window on the skill tree; `quest` opens the contracts journal;
  `--open-town --open-menu=market` opens the first town's market; `--open-town --open-menu=contract_offer` the
  giver's talk about its board's first offer, `contract_paid` the closing talk (that offer taken and done; step 28a),
  `contract_sign` the signing with a sample signature on the line, `contract_signed` the same signed and sealed (28b;
  since 30f-3 with every term granted, the fullest page),
  `contract_table` the negotiation table after one round (28c; with `--negotiator-ai` the model reads and answers it:
  take the screenshot late, `--screenshot-delay=30`);
  `setup` is the new-world screen;
  `options` is the Options window (the main menu's, or with `--new-game` the pause menu's)
- `--open-menu=encounter:FACTION:caught` (or `:seen`): the encounter window of an ambush (step 36c)
- `--open-menu=encounter:FACTION:asleep` (or `:up`): the encounter window of a night attack on the camp; `--open-menu=watch`, the night
  watch's window (step 36d)
- `--chudo=NIGHT`: (standalone battle) a night on the Kalinov bridge, 1, 2 or 3: six, nine or twelve heads (steps 46a to 46c; on the third half the company starts asleep; meant for `--company-size=16 --company-level=9 --company-gear=3`)
- `--camp=asleep`, `up` or `lair`: (standalone battle, with `--battle-hour=23`) the company caught asleep, ready round its fire, or
  falling on a sleeping garrison (step 36d: the `battle_asleep` window shot, the balance runs)
- `--open-menu=laid:FACTION`: the window of a band walking into the company's ambush; `--open-menu=lying`, the company lying in wait in
  the nearest forest (step 36e)
- `--ambush=ours`: (standalone battle) the company's own ambush, placing its fighters first (step 36e: `battle_placing`; with
  `--autoplay` they place themselves)
- `--ambush`: (standalone battle) the company starts ambushed (step 36c: the `battle_ambush` window shot, the balance runs)
- `--open-menu=encounter[:FACTION]`, `lair[:KIND]`, `game_over`: with `--new-game`, opens the window of the first
  warband (of that faction: `bandits`, `orcs`, `goblins`, `undead`, `wolves`, `spiders`, `boars`, `ants`) or lair (of that kind:
  `bandit_camp`, `orc_warcamp`, `goblin_den`, `undead_barrow`, `wolf_den`, `spider_nest`, `boar_wallow`, `ant_hill`) on the map, or one made
  up for the picture if the map has none; `game_over` the company's end window. For screenshots of the places'
  pictures: `-- --new-game --open-menu=encounter:wolves`
- `--kalinov=STAGE`: with `--new-game --day=90 --company-size=16`, a Chudo-Yudo is at its bridge already and the company beside it: `word` (the rumour heard), `nights` (six in the evening is near; `nights2` and `nights3` the later ones), `won` (the morning after)
- `--event=ID`: with `--new-game`, opens that event on the map at once (`town_fair`, `road_man_in_ditch`...: the ids in
  `Events.EVENTS`; a settlement event happens at the first settlement); `--event-choice=N` then picks its choice N,
  to show the result page
- `--mood=N`: with `--new-game`, the company starts at mood N (0 to 100); `--mood=10 --event=camp_desertion` opens
  the desertion event
- `--hungry=N`: with `--new-game`, the company starts N nights hungry and with no food (step 30b; the window shots'
  `company_hungry`)
- `--day=N`: with `--new-game`, the campaign starts on day N (step 31a; the window shots' `map_snowfall` 187, `map_winter`
  210, `map_autumn` 130); the warbands and stages are as on day 1 until time passes
- `--tips=ID`: shows only that tip, at once (any over the map: `map`, `warband`, `signed`, `won`, `hurt`, `food`...; `strike`, `edge`, `gear`... in a battle; `town` and
  `goods` with `--open-town`; `contract` with `--open-town --open-menu=contract_offer`; `event` with `--event=ID`); a screenshot shows none otherwise (step 39a)
- `--show-tip=NAME`: shows the tooltip of the visible control of that name, as if hovered, in the HUD's own panel
  under it (Godot draws a real tooltip only for a real mouse); the window shots `tip_standing`, `tip_glory`, `tip_stat`
  and `tip_battle` use it for the longest tooltips
- `--replay=FILE`: with `res://scenes/battle.tscn`, plays a recorded battle again (step 40c) and prints whether it came out the same
- `--players=NAME,NAME`: a new campaign, or the standalone battle, shared between them (step 40a; in a screenshot the call of the next
  player stays up); `--open-menu=players` opens the Players window, `--open-menu=join` (main menu) *Join a friend*
- `--stash=IDS`: with `--new-game`, the stash starts with these items (comma-separated ids, e.g.
  `--stash=axe,wooden_shield,bone_amulet`; the Company screen's window shots use it; trade goods and valuables too, 32f)
- `--bag=IDS`: with `--new-game`, the first member's bag starts with these items (step 23h-1; the Company screen's window
  shots fill it: `--bag=greatsword,helmet,buckler`)
- `--away=WHY`: with `--new-game`, the company's last member is away for that reason (`harvest`, `married`,
  `held`, `training`, `hunt`) with their return due (the Company screen lists them under *Away*; window shots:
  `company_away`), or `keep`: a deserter kept on good terms 20 days ago (step 15d);
  `--away=training --event=return_training` and `--away=keep --event=town_deserter_back` open those events
- `--lang=CODE`: plays in that language this time only (`en`, `pt_BR`), without changing the saved choice
- `--world=PRESET`: the world preset for `--new-game` and the setup screen (`small`, `medium`, `large`,
  `frozen_north`, `civilized`, `wild_lands`; default `medium`)
- `--world-seed=N`: the world's seed (the same seed gives the same map)
- `--houses=N`: how many noble houses (adds castles if needed)
- `--retreat-round=N`: (with `--autoplay`) the company retreats on round N of each battle
- `--battle-log`: prints the combat log to the console
- `--seeds=1,2,3`: (standalone battle, with `--autoplay --quit-on-end`) plays one battle with each seed in one go; `--fast`: draws nothing and
  keeps no side panel, for headless runs (step 36f). Both leave the battles exactly as they were. **`tools/balance_compare.py`** (Python) uses
  them to play several setups on the same seeds, a dozen battles at once, and says how much each differs from the first and how sure that
  is: `python tools/balance_compare.py 1-24 "plain=--no-hiding;ambushed=--ambush;ours=--ambush=ours"`; `tools\balance_runs.ps1` draws nothing either
- `--plain-ai`: the AI fights as before step 17 (the plain blow, the Shield Wall and the War Cry only), to compare
  in the balance runs: `tools\balance_runs.ps1` plays standalone battles with `--autoplay` for each faction and
  strength over a few seeds, with every action and with `--plain-ai`, and prints the company's wins, the rounds,
  the enemies left and how often each action was used (step 17e), and how each side tired: every battle prints a
  `FATIGUE:` line after its `RESULT:` (per side: the turns of those who tire, how many began too tired for the plain
  blow or exhausted, the share of the pool spent at a turn's start on average and at the most, the breaths caught;
  step 19e), and an `ACTIONS:` line (step 18h): per side, how often each action was used and each passive skill acted
  (`halt`, `nobody_gets_past`, `poison`, `runs_them_ragged`, `answered`, `other_hand`). Pass lists to the script
  through `-Command` (`powershell -ExecutionPolicy Bypass -Command "& .\tools\balance_runs.ps1 -Strengths 2,3"`):
  with `-File` a list arrives as one number
- `--company-level=N`: (standalone battle) the company grows to level N and spends its skill points from its pools, as an
  enemy of a kit does, so the balance runs try the trees on both sides (`tools\balance_runs.ps1 -CompanyLevel 11`)
- `--company-race=R`: (standalone battle) the whole company of one people (`centaur`...); with `--new-game`, those `--company-size` adds
- `--company-size=N`: (standalone battle) the company has N people (1 to 200), the five backgrounds over again; with `--new-game`, a campaign that begins with N (step 44b) (step 23e;
  `tools\balance_runs.ps1 -CompanySize 8`)
- `--pets=KIND,KIND`: the first of the company who shoot nothing lead these animals (`war_dog`, `bull_mastiff`, `elkhound`, `wolfhound`, `steppe_sheepdog`, `war_hog`, `caracal`, `mine_badger`, `white_hound`, `hunting_eagle`, `coursers`), in the standalone battle and with `--new-game`; `--open-menu=pet` then opens the page of the
  first member's (step 43a) and `--open-menu=pet_skills` its skill tree. `KIND:LEVEL` gives one grown to a level, its skills at random, `KIND:LEVEL:SKILL+SKILL` with these first (step 43c)
- `--bout=N`: with `--open-town=city --open-place=fighting_pit`, the pit's bout N (0 to 2 people's, 3 and 4 animals', which need `--pets`) begins at once (step 42f, for the window shots)
- `--fortunes`: with `--new-game`, something is being built and something has shut in every settlement (step 42e, for the window shots)
- `--cage`: the company has the catch-pole and its cage empty, in the standalone battle (whose hunter knows how to use it) and with `--new-game`; `--cage=full`: a wolf is in it already, and a piglet is being raised (step 43d). `--pets` takes `tame_wolf` and `tame_boar` too, and the monsters (43e): `tame_spider`, `tame_ant`, `tame_warg`, `tame_great_boar`, `tame_spitter`, `tame_ant_soldier`
- `--flasks`: whoever shoots nothing and leads no animal carries one of the alchemist's flasks, and another in the bag, in the standalone battle and with `--new-game`; in battle, `--open-menu=pots` begins with smoke and fire on the field (step 42c)
- `--open-menu=muster[:FACTION]`: the window to choose who fights a band of that faction; in battle, `--open-menu=own`, the one that hands fighters to the AI (step 44d)
- `--band-size=KIND`: (standalone battle) the enemies are as many as a band of that size against this company (`stragglers`, `small`, `even`,
  `large`, `host`; without it, the list as it is; step 44a, `tools\balance_runs.ps1 -BandSize even`)
- `--company-gear=N`: (standalone battle) every piece the company wears and holds at grade N on its own path (step 23e;
  33h: 1 Quality, 2 Professional, 3 Masterwork), as a late company wears it: light or no body armor becomes mail (the
  medium path), a bare head a helmet (`tools\balance_runs.ps1 -CompanyGear 2`). Since 33h an autoplay battle past 150
  rounds prints who is still standing (`STALEMATE:`) and the company withdraws, so a run never hangs
- `--company-armor=B`: (standalone battle, with `--company-gear`) the company in a light, medium or heavy build at that
  grade (body on the build's path, open helmets or closed for heavy, the limbs at the grade, Common for light), its learned
  armor skills turned to the same tiers of that branch; with `--battle-log` each fighter's Load, Room and branch strengths
  are printed (`LOAD:`). `tools\balance_runs.ps1 -CompanyArmor heavy` (step 35b)
- The balance runs also take `-Terrain K` (`--battle-terrain`), `-Hour H` (`--battle-hour`) and `-NoFog` (`--no-fog`),
  to compare the same seeds with and without the fog of war, in the forest, at a lair or at night (step 34e)
- `--autoplay-rounds=N`: the AI plays for the company only in the first N rounds (to capture the middle of a fight)
- `--mouse=X,Y`: in battle and on the map, pretends the mouse is at that point of the screen (to capture the tooltips)
- `--map-zoom=Z`: the world map starts at zoom Z (`0.5`, `1` or `2`; `0.5` shows much more of the map)
- `--trouble`: a band in the start settlement's first attachment, the second burnt, and the contract to bring what it lacks
  taken (with `--open-town`, `--open-menu=quest` or `--open-menu=encounter`)
- `--cart-attack`: bandits upon a merchant's cart near the company, and another cart passing (with `--open-menu=encounter`, the
  robbers' window)
- `--map-focus=X,Y`: the world map camera starts on that cell and stays there (to capture the far north or south)
- `--enemies=FACTION[:TIER]`: (standalone battle) fights that faction (`bandits`, `orcs`, `goblins`, `undead`,
  `wolves`, `spiders`) at that strength (0 to 5; default 2)
- `--allies[=CLASS,CLASS...]`: (standalone battle) allies fight beside the company (`militia`,
  `militia_archer`, `man_at_arms`, or any kit; default two militia and a militia archer)
- `--skills=ID,ID...`: (standalone battle) everyone in the company knows these skills, to try them:
  `--skills=war_cry`, or a weapon's third action (`--skills=answering_steel,rain_of_arrows`)
- `--vip`: (standalone battle, with `--allies`) the first ally must survive, as an escort's client:
  `--allies=merchant,caravan_guard,caravan_guard --vip`, or a cargo's wagon: `--allies=cargo_wagon --vip`
- `--battle-climate=C`: (standalone battle) the battlefield's climate: `temperate` (default), `snow` or `desert`
- `--battle-terrain=K`: (standalone battle) the battlefield's kind: `field` (default, with a road), `forest`, `hills`, `bog`,
  `lair` or `settlement` (a village's fences, huts and crates)
- `--open-menu=retreat`: (battle) opens the retreat window on your first turn; `--open-menu=sheet`, the first
  enemy's full sheet; `--open-menu=keys`, the list of battle keys; `--open-menu=lie_low`, whoever acts lying low beside the nearest
  cover, the mouse over them (step 36a: the `battle_low` window shot); `--open-menu=first_blow`, the same with an enemy come within
  their reach and the mouse over it (step 36b: `battle_first_blow`)
- `--battle-hour=H`: (standalone battle) the hour it is fought at, 0 to 23 (step 34d; noon by default, 22 for a night
  battle: the `battle_night` window shot)
- `--no-fog`: (battle) no fog of war (step 34a): every fighter sees the whole field, as before. For tests only; the
  player has no such option (the owner: the fog is a feature of the game)
- `--no-hiding`: (battle) the AI never lies low (step 36a), to compare the same battles with and without it;
  `--no-hiding=company`, only the enemy does (step 36b)
- `--battle-zoom=Z`: (battle) opens close up (`1`) instead of on the whole board (step 34-0: the `battle_close` window shot)
- `--hold-alt`: (battle) acts as if `Alt` were held: the odds over the enemies and their reach, for screenshots
- `--take-contract[=N]`: a new campaign starts with N contracts already taken (1 by default, at most 3: the
  starting settlement's offers first, then the nearest ones'), to try the journal:
  `-- --new-game --take-contract=3 --open-menu=quest`
- `--glory=N`: a new campaign starts with N Glory (350 = Sung in the halls), to try the later tiers:
  `-- --new-game --glory=420 --open-menu=relations`
- `--reputation=N`: a new campaign starts with standing N (-100 to 100) with every settlement and house (10 is
  Liked, so their militia join the company's fights near their walls): `-- --new-game --reputation=30`
- `--contract-types=A,B` with `--take-contract`: only offers of those kinds, one of each (warband, hunt, bounty,
  lair, stolen, rescue, caravan, escort, cargo, defense): `-- --new-game --take-contract=3 --contract-types=bounty,lair,rescue --open-menu=quest`
- `--grant-xp=N`: a new campaign starts with N XP (and some practice) for every mercenary (450 XP is level 4, 1000 is level 6), to
  try level-ups and the skill tree without grinding battles; for example
  `-- --new-game --grant-xp=800 --open-menu=skills`
- `--window-size=WxH`: opens a window of that size this time only, ignoring the saved display settings (with
  `--screenshot` too: the picture has that size)
- `--ui-scale=F`: the interface size this time only (`1`, `0.9`, `0.8`, `0.7`); with `--screenshot` it is used
  even in a small window, so a 1280x720 picture shows the layout of a big screen with a small interface

To check every window at every screen shape in one go (16:9, 1366x768, 16:10, ultrawide and 16:9 at 70%
interface size), in English and Portuguese:

```
powershell -ExecutionPolicy Bypass -File tools\window_shots.ps1
```

It takes about 140 pictures (ten minutes or so) into `%TEMP%\laminas_window_shots` and writes `index.html`
there, with every window side by side at each shape. `-Shapes`, `-Windows` and `-Languages` take a part only.

To run only the standalone battle from the command line: `... --path . res://scenes/battle.tscn -- --autoplay`.

Automated tests (they use a separate folder and do not touch your saves):

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/save_roundtrip.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/progression_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/combat_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/world_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/factions_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/translation_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/contracts_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/battle_input_test.tscn
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/coop_test.tscn
```

Or all of them, each with a time limit, through `tools\run_tests.ps1` (step 23f; `-Suites a,b` for some, `-TimeoutSec N`):
headless Godot does not always quit after a script error and then waits forever with no output; the runner stops a suite
that runs past its limit (only the Godot it started), prints the script errors and the failed checks, warns when another
Godot is running tests, and ends with one line per suite (exit code 1 if any failed).

They should end with `SAVE/LOAD TEST: PASSED`, `PROGRESSION TEST: PASSED`, `COMBAT TEST: PASSED`,
`WORLD TEST: PASSED`, `FACTIONS TEST: PASSED`, `TRANSLATION TEST: PASSED`, `CONTRACTS TEST: PASSED`,
`BATTLE INPUT TEST: PASSED` and `COOP TEST: PASSED`. The tests
always run in English, whatever language is chosen in Options. Run the save, progression, combat, contracts and co-op
tests one after another, never at the same time: they share the test save folder. `tools\run_tests.ps1 -AtOnce 5` may run them side by side, because it gives each a folder of its own (its own `APPDATA`): all nine in about two minutes.
With `-- --showcase`, the progression test leaves a sample campaign in slot 3 of `saves_teste`
(levels and skills to spend, reinforced shield, mail chausses and a medallion, a wounded member, full stash with a ring and an amulet) for screenshots: `... -- --save-dir=user://saves_teste --load=slot_3 --open-menu=company`.
With `-- --showcase`, the contracts test leaves a contract whose warband lost fighters in a retreat in slot 1 and
a fulfilled one in slot 2, and three kinds of contract (a bounty, a lair to clear and a stolen treasure carried
home) in slot 4: `... -- --save-dir=user://saves_teste --load=slot_1 --open-menu=quest`.

## Setting

A mix of *low fantasy* and *mid fantasy*, with touches of *high fantasy*. Monsters, other races and magic exist,
but magic is powerful and fairly rare. That is why recruits with the magic gift are rare and much more expensive.

The tone is **grimdark-ish**: a bleak, weathered world under overcast skies, of mud, palisades, gibbets and dead
trees. The art keeps to one muted palette (see *World map art*).

- **Playable races**: humans (the majority), dwarves, elves, centaurs, winged (bird-folk) and fairies
  (tiny, 30 to 40 cm tall, all of them magical). More unusual races will come from a future brainstorm.
- **Enemy factions**: orcs, goblins and the undead.
- **Beasts**: wolves and giant spiders.
- **Magic**: starts with the basics, limited by charges or by MP, and some spells take time to cast.
  Later come other schools, such as blood magic and wild magic (which can get out of control).

## Next steps

Milestone 7 (playable races) is done: see *Races* above.
The working list, step by step, is in `docs/todo.md`.

### Milestone 8: Factions and monsters (in progress)

- Done: orcs, goblins, the undead, wolves and giant spiders, each with their own warbands, chief and way of
  fighting, and their lairs on the map (see *Enemies* and *World map*).
- Still to come: poison for the spiders (effects that last a few turns), and hunting and garrison contracts.

### Milestone 9: Magic and fairies

- **Magic system**: limited by charges or by MP (to be decided) and casting time for some spells.
- **Mages**: the recruitable mage is rare and expensive. A necromancer shows up among the undead.
- **Fairies**: tiny and magical by nature. Their magic is support (blessings, curses and healing), and they
  use their own gear (fairy wands and staves). They fly and can land on an ally's shoulder,
  sharing the tile with them: there no enemy can reach them in melee, and the ally gets +10 to hit.

### Later

- **World**: escort and village defense contracts, food.
- **Events with choices and the company's mood** (step 15, `docs/events.md`): happenings on the road, at camp,
  in settlements and after battles, with choices opened by the company's people, chains and a painted picture
  each; the mood is in since 15a (see *Mood*), the events are next.
- **Combat, part 2**: terrain height, actions from the gear (step 17: each weapon group its own), positioning
  before the fight.
- **Characters** (step 12, `docs/characters.md`): traits, Prowess and a personal skill pool for every character.
- **New races**: a brainstorm of more unusual, out-of-the-box races.
- **Final art and sound** (the current art is a placeholder and easy to swap).
- **Options**: volume, fullscreen, "ironman" mode (a single save, no going back).
