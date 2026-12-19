# Step 33g: warbands by step (built 2026-12-19; see docs/todo.md, Done)

The owner, 2026-12-18: an enemy people does not just carry better weapons as it gets stronger; **each step is its own kind of
warband**, with its own name and its own fighters. Bandits go from lowly thugs to raiders to professional outlaws and on.
Early orcs are not late orcs with sharper axes. Orcs carry no daggers, crossbows or bows; goblins no mauls; the undead keep
their full range until their lore is decided.

Drafted 2026-12-19 from the game as it is, then reworked with the owner's answers the same day. **Nothing is built until
the owner settles it, and 33e (armor, shields and accessories on their paths) comes first.**

## How it works today

- A people's warband has six strengths (`GameData.FACTIONS[...]["tiers"]`): 0 Weak, 1 Normal, 2 Strong, 3 Very strong,
  4 Deadly, 5 Legendary. The world's stage decides which roam (`WorldState.STAGE_BAND_TIERS`): Early days 0-2, Hard times
  1-3, Dark times 2-5. A lair's garrison is one strength above the bands it sends out.
- Each strength is a list of fighters (kits), mostly the same kits at every strength, only more of them.
- Every fighter is born with its kit's gear; then `Combatant.upgrade_gear` rolls each piece up its line
  (`GameData.UPGRADES`) with a chance by strength (0%, 20%, 40%, 60%, 75%, 90%; twice at Legendary). So a Strong band is
  a dice roll: one raider in Masterwork, the next in Common.
- From Deadly up, the chief carries a Named piece (`Game.UNIQUE_MIN_TIER`).

## The owner's answers (2026-12-19)

1. **Six warbands, one for each strength**, not four steps over six.
2. The names of the first draft stand (two more per people are new below).
3. **Not every warband has a clear leader**: leaders start appearing from the Professional step (Very strong) on.
4. **33e comes before 33g**: the armor, shield and accessory paths are settled first, so each warband wears its grade.
5. **A lair stays on its own step, with more fighters**; a few fighters of another strength may be thrown in, for fun.

## The proposal

**Six warbands per people, one per strength**, each its own kind of band with its own name and fighters:

| Strength | Grade the fighters carry and wear | Leader |
|---|---|---|
| 0 Weak | Common | none: the toughest of them shows on the map |
| 1 Normal | Common, a few Quality | none |
| 2 Strong | Quality | none |
| 3 Very strong | Professional | a leader, one grade up (Masterwork) |
| 4 Deadly | Masterwork | a leader with a Named piece (as today from Deadly up) |
| 5 Legendary | Masterwork, a few Named | a great leader and his lieutenants; the leader's gear Named |

Every fighter's gear is **fixed by its warband**, with a choice among the weapons of that grade (as a kit's `"weapons"`
list does today), and the random `upgrade_gear` goes. So a Strong band always looks and fights like a Strong band, and the
player learns to read a band by its name on the map. Each enemy people has four-grade weapon lines (`UPGRADES`), Common to
Masterwork, so a warband takes the weapon of its grade from each line; its armor the piece of its grade from 33e's paths.

**Lairs** keep their own warband, with more fighters (as the garrison grows with the stage today), plus one or two of
another strength now and then: a veteran of the next band up, or hangers-on of the one below.

## Bandits

| Strength | Warband | Who is in it | What they carry |
|---|---|---|---|
| 0 Weak | **Thugs** (village toughs out for a purse) | thugs (new) | clubs, daggers, hatchets, the woodcutter's axe, pitchforks; no helmets |
| 1 Normal | **Brigands** (poachers and runaways who have done this before) | thugs, poachers (new), a brute | the same, a few better; plain bows; hoods |
| 2 Strong | **Raiders** (road raiders on stolen horses) | raiders, raider archers, brutes | horseman's axes, choppers, hammers, barbed javelins; hunting bows |
| 3 Very strong | **Outlaws** (deserters who sell their skill) | the outlaw captain (new), deserters, crossbowmen, brutes | winged spears, broadswords, battle axes, glaives; crossbows; mail and helmets |
| 4 Deadly | **Robber knights** (a lord's men gone bad) | the robber baron, sworn blades (new), crossbowmen, deserters | knight's swords, captain's axes, halberds, morning stars; arbalests; plate |
| 5 Legendary | **The renegade company** (a whole free company turned brigand) | its captain, robber knights as lieutenants, men-at-arms, arbalesters | the same, the captain and lieutenants with Named pieces |

## Orcs (no daggers, crossbows or bows: the orc archers go, their bows with them)

| Strength | Warband | Who is in it | What they carry |
|---|---|---|---|
| 0 Weak | **Whelp pack** (young orcs out to prove themselves) | whelps | spiked clubs, orc cleavers, heavy javelins; hide scraps |
| 1 Normal | **Raiding pack** (grown warriors with whelps at their heels) | warriors, whelps, a spear hurler | orc cleavers, black-iron axes, stone hammers, heavy javelins, throwing axes |
| 2 Strong | **War party** (a raid in earnest) | warriors, shield-tusks, spear and axe hurlers | butcher's slabs, hewers, iron-banded clubs, pick-hammers, barbed javelins, hurling axes |
| 3 Very strong | **Blood host** (the berserkers come out) | a warlord, bloodragers, skullbreakers, shield-tusks, hurlers | great cleavers, twin-moon axes, iron-shod mauls, iron spits, skull hatchets |
| 4 Deadly | **Ironback horde** (a warchief's iron-masked veterans) | a warchief, ironbacks, bloodragers, skullbreakers | headtakers, gutrippers, worldsplitters, gatebreakers, chief's skewers, Bloodmoons; iron masks, door shields |
| 5 Legendary | **The great horde** (the clans gathered under one warchief) | a great warchief, warlords as lieutenants, ironbacks, bloodragers | the same, the warchief and warlords with Named pieces (the Toll-taker, the Tusk of the First Chief) |

## Goblins (no mauls)

| Strength | Warband | Who is in it | What they carry |
|---|---|---|---|
| 0 Weak | **Tunnel rats** (scavengers out of a burrow) | skirmishers, snarers | shivs, sickles, darts; rags and red caps |
| 1 Normal | **Snare gang** (the burrow's trappers) | skirmishers, snarers, netters, archers | shivs, sickles, scrap swords, spears, darts; goblin bows |
| 2 Strong | **Raiding gang** (the gang's brutes) | cutthroats, netters, skirmishers, archers | notched knives, hookblades, sawbacks, hook spears, barbed darts; recurve bows |
| 3 Very strong | **Boss's crew** (the gang's tricks) | a boss, poisoners, pole-hands, cutthroats, sharpshooters | wyrmtooth knives, gutting hooks, fang swords, barbed pikes, gutting glaives, wasp darts; crank crossbows |
| 4 Deadly | **Overseer's horde** (the goblin king's slave-drivers) | an overseer, bosses, cutthroats, pole-hands, sharpshooters | night-blades, Reaper's Grins, Grinning Edges, King's stings, moonhooks, widow's kisses; deathwhistles, widowmakers |
| 5 Legendary | **The King's Teeth** (the goblin king's own guard) | a goblin king (new), overseers as lieutenants, cutthroats, sharpshooters | the same, the king and overseers with Named pieces |

## The undead (their full range for now)

| Strength | Warband | Who is in it | What they carry |
|---|---|---|---|
| 0 Weak | **Restless bones** (skeletons out of an old field) | skeletons | rusted swords, barrow spears |
| 1 Normal | **Hollow ranks** (the bones keep an old order) | skeletons, grave javelineers, skeleton archers | rusted swords, barrow spears, grave pila; bone bows |
| 2 Strong | **Grave legion** (a buried legion in its ranks) | grave legionaries, javelineers, skeleton archers, a draugr | barrow blades, legion spears, legion pila, rusted greatswords; barrow bows; legion shields |
| 3 Very strong | **Barrow guard** (the draugr wake) | a draugr lord, draugr, huscarls, reavers, barrow wardens | legion swords, barrow pikes, draugr war axes, barrow mauls, long-axes, barrow pila |
| 4 Deadly | **Court under the hill** (a barrow king and his champions) | a barrow king, draugr champions, reavers, huscarls | grave-king's blades, deathless spears, doom axes, deathknells, kingswords, deathless pila; wraith bows |
| 5 Legendary | **The host of the dead kings** (every barrow of a land opened) | a barrow king, draugr lords as lieutenants, champions, legionaries | the same, the king and lords with Named pieces (the Bell of the Barrow) |

## What changes in the code (once settled)

- `FACTIONS[...]["tiers"]` rewritten, a warband per strength, with each warband's name (`"bands"`), shown on the map's
  tooltip and in the battle's title; the new kits (thug, poacher, outlaw captain, man-at-arms, the renegade captain, the
  goblin king, the great warchief); a warband with no leader shows its toughest fighter on the map.
- Each kit's gear given by its warband instead of rolled; `Combatant.upgrade_gear` and `GEAR_UPGRADE_CHANCE` removed.
- Lairs: their own warband, more fighters as the stage grows, one or two of another strength now and then.
- The orcs' archers and bows removed (`orc_archer`; horn bow, great bow, black-horn bow, thunder-horn). Old saves (save
  version bump): an orc bow in the stash becomes the orc throwing weapon of its grade.
- Tests: each warband's fighters carry and wear their grade; no orc carries a bow, dagger or crossbow, no goblin a maul;
  no leader below Very strong; lairs keep their warband; old saves load.
- 33h's balance runs then check each warband against young and late companies.

## Still open

- The two new names per people (Brigands, Raiding pack, Snare gang, Hollow ranks; the renegade company, the great horde,
  the King's Teeth, the host of the dead kings).
- "Leaders from the Professional step on": read here as from Very strong (whose fighters are Professional). If the owner
  meant from Deadly on, the Blood host, the Boss's crew, the Barrow guard and the Outlaws lose their leaders.
