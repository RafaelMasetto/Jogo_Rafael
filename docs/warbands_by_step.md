# Step 33g: warbands by step (a draft, to settle with the owner)

The owner, 2026-12-18: an enemy people does not just carry better weapons as it gets stronger; **each step is its own kind of
warband**, with its own name and its own fighters. Bandits go from lowly thugs to raiders to professional outlaws and on.
Early orcs are not late orcs with sharper axes. Orcs carry no daggers, crossbows or bows; goblins no mauls; the undead keep
their full range until their lore is decided.

This draft is written 2026-12-19 from the game as it is. **Nothing is built until the owner settles it.**

## How it works today

- A people's warband has six strengths (`GameData.FACTIONS[...]["tiers"]`): 0 Weak, 1 Normal, 2 Strong, 3 Very strong,
  4 Deadly, 5 Legendary. The world's stage decides which roam (`WorldState.STAGE_BAND_TIERS`): Early days 0-2, Hard times
  1-3, Dark times 2-5. A lair's garrison is one strength above the bands it sends out.
- Each strength is a list of fighters (kits), mostly the same kits at every strength, only more of them.
- Every fighter is born with its kit's gear; then `Combatant.upgrade_gear` rolls each piece up its line
  (`GameData.UPGRADES`) with a chance by strength (0%, 20%, 40%, 60%, 75%, 90%; twice at Legendary). So a Strong band is
  a dice roll: one raider in Masterwork, the next in Common.
- From Deadly up, the chief carries a Named piece (`Game.UNIQUE_MIN_TIER`).

## The proposal

**Four steps over the six strengths**, one per grade below Named:

| Strength | Step | Grade the fighters carry | The leader carries |
|---|---|---|---|
| 0 Weak, 1 Normal | 1 | Common | Quality |
| 2 Strong | 2 | Quality | Professional |
| 3 Very strong | 3 | Professional | Masterwork |
| 4 Deadly, 5 Legendary | 4 | Masterwork | Masterwork; a Named piece (as today) |

Within a step, the higher strength is the same warband, bigger (Normal is a bigger band of thugs, not raiders). Every
fighter's gear is **fixed by its step**, with a choice among the weapons of that grade (as a kit's `"weapons"` list does
today), and the random `upgrade_gear` goes. So a Strong band always looks and fights like a Strong band, and the player
learns to read a band by its name on the map.

Every enemy people already has four-grade weapon lines (`UPGRADES`), so step N simply carries the Nth weapon of each line.

**Armor** follows the step by weight now (step 1 cloth or hide, 2 padded and leather, 3 mail, 4 plate or its people's
equal); its grade comes in once 33e has settled the armor paths.

## Bandits

| Step | Warband | Who is in it | What they carry |
|---|---|---|---|
| 1 | **Thugs** (village toughs, poachers, runaways) | thugs (new), a poacher (new) at Normal, the biggest thug leading | clubs, daggers, hatchets, the woodcutter's axe, pitchforks; a plain bow; no helmets |
| 2 | **Raiders** (road raiders on stolen horses) | raider chief, raiders, raider archers, a brute | horseman's axes, chopper, hammers, barbed javelins; hunting bows |
| 3 | **Outlaws** (deserters who sell their skill) | outlaw captain (new), deserters, crossbowmen, brutes | winged spears, broadswords, battle axes, glaives; crossbows; mail and helmets |
| 4 | **Robber knights** (a lord's men gone bad) | robber baron, men-at-arms (new), crossbowmen, deserters; a second knight at Legendary | knight's swords, captain's axes, halberds, morning stars; arbalests; plate |

## Orcs (no daggers, crossbows or bows: the orc archers go, their bows with them)

| Step | Warband | Who is in it | What they carry |
|---|---|---|---|
| 1 | **Whelp pack** (young orcs out to prove themselves) | whelps, warriors, a spear hurler | orc cleavers, spiked clubs, stone hammers, heavy javelins, throwing axes; hide |
| 2 | **War party** (a warlord's raiders) | warlord, warriors, shield-tusks, spear and axe hurlers | butcher's slabs, black-iron hewers, iron-banded clubs, pick-hammers, barbed javelins, hurling axes |
| 3 | **Blood host** (the berserkers come out) | warlord, bloodragers, skullbreakers, shield-tusks, hurlers | great cleavers and bonesplitters, twin-moon axes, iron-shod mauls, iron spits, skull hatchets |
| 4 | **Ironback horde** (a warchief's iron-masked veterans) | warchief, ironbacks, bloodragers, skullbreakers; a second warlord at Legendary | headtakers, gutrippers, worldsplitters, gatebreakers, chief's skewers, Bloodmoons; iron masks and door shields |

## Goblins (no mauls)

| Step | Warband | Who is in it | What they carry |
|---|---|---|---|
| 1 | **Tunnel rats** (scavengers out of a burrow) | skirmishers, snarers, archers | shivs, sickles, scrap swords, darts; goblin bows; rags and red caps |
| 2 | **Raiding gang** (a boss and the gang's brutes) | boss, cutthroats, netters, skirmishers, archers | notched knives, hookblades, sawbacks, hook spears, barbed darts; recurve bows |
| 3 | **Boss's crew** (the gang's tricks) | boss, poisoners, pole-hands, cutthroats, sharpshooters | wyrmtooth knives, gutting hooks, fang swords, barbed pikes, gutting glaives, wasp darts; crank crossbows, barb-arrow bows |
| 4 | **Overseer's horde** (the goblin king's own) | overseer, bosses, cutthroats, pole-hands, sharpshooters | night-blades, Reaper's Grins, Grinning Edges, King's stings, moonhooks, widow's kisses, nightfall knives; deathwhistles, widowmakers |

## The undead (their full range for now)

| Step | Warband | Who is in it | What they carry |
|---|---|---|---|
| 1 | **Restless bones** (skeletons out of an old field) | skeletons, grave javelineers | rusted swords, barrow spears, grave pila; bone bows |
| 2 | **Grave legion** (a buried legion in its ranks) | grave legionaries, skeleton archers, javelineers, a draugr | barrow blades, legion spears, legion pila, rusted greatswords; barrow bows; legion shields |
| 3 | **Barrow guard** (the draugr wake) | draugr lord, draugr, huscarls, reavers, barrow wardens | legion swords, barrow pikes, draugr war axes, barrow mauls, barrow long-axes, barrow pila |
| 4 | **Court under the hill** (a barrow king and his champions) | barrow king, draugr champions, reavers, huscarls; a second lord at Legendary | grave-king's blades, deathless spears, doom axes, deathknells, kingswords, Hel's Harvest, deathless pila; wraith bows |

## What changes in the code (once settled)

- `FACTIONS[...]["tiers"]` rewritten by step, with the new kits (thug, poacher, outlaw captain, man-at-arms) and each step's
  name (`"steps"`), shown on the map's tooltip and in the battle's title ("Raiders, strong").
- Each kit's gear given by step instead of rolled; `Combatant.upgrade_gear` and `GEAR_UPGRADE_CHANCE` removed.
- The orcs' archers and bows removed (`orc_archer`; horn bow, great bow, black-horn bow, thunder-horn). Old saves (save
  version bump): an orc bow in the stash becomes the orc throwing weapon of its grade.
- Tests: each step's fighters carry their grade; no orc carries a bow, dagger or crossbow, no goblin a maul; the strengths
  still grow; old saves load.
- 33h's balance runs then check each step against young and late companies.

## Open questions for the owner

1. Four steps over six strengths (as above), or six different warbands, one per strength?
2. The names of the steps.
3. Every fighter at its step's grade and the leader one above (as above), or a mix within a step?
4. Armor: by weight now and by grade after 33e (as above), or settle 33e's armor paths first?
5. Lairs: a lair's garrison one strength above its bands (as today), so a Very strong camp of Outlaws holds Robber knights?
   Or a lair keeps its own step, only more of them?
