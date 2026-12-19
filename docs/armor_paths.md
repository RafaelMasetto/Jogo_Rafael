# Step 33e: armor, shields and accessories on paths (a draft, to settle with the owner)

The owner, 2026-12-18: armor of every kind, shields and accessories follow the weapons' logic of 33a: the same five grades
(Common, Quality, Professional, Masterwork, Named), a clear path through them for every kind, and every step up a
considerable step up. 33e settles the paths and puts the existing pieces on them (grades, prices, markets); 33f makes the
new pieces. Drafted 2026-12-19 from the game as it is. **Nothing is built until the owner settles it.**

The prices follow the weapons' bands (33a): Common up to 90, Quality 110 to 200, Professional 250 to 400, Masterwork 450 to
750, Named 1100 and up. "New" is a piece to make in 33f; its name is a suggestion. Numbers are armor points (already ×3,
33b-1) or, for shields, Defense / ranged Defense.

## The rule that keeps grades honest

Weight trades armor for fatigue; grade makes the same weight better. So **the next grade of a weight always beats the one
below it**, and a heavier piece of a lower grade gives more armor only at a clear cost in fatigue. Without it a Common heavy
coat would beat a Professional mail shirt for a third of the price.

## Body armor: three paths by weight (the thick tunic stays below Common, as clothes)

| Grade | Light (fatigue 2 to 8) | Medium (fatigue 9 to 13) | Heavy (fatigue 15 to 26) |
|---|---|---|---|
| Common | Padded gambeson (18) | **new**: ring jerkin, leather sewn with iron rings (42) | **new**: old breastplate, a dented soldier's plate on straps (75) |
| Quality | Leather cuirass (36) | Scale coat (60) | Coat of plates (105) |
| Professional | Boiled leather jack (54) | Chainmail (84) | Plate cuirass (140) |
| Masterwork | **new**: brigandine of the duellist, velvet over riveted plates (72) | Riveted mail (108) | Knight's plate (180) |
| Named | **new**, with a story (90) | The Gilded Hauberk (132) | The Iron Saint (220) |

The light and medium numbers are today's. The heavy path comes down a little (coat of plates 120 → 105, plate cuirass
165 → 140, Knight's plate 210 → 180, Iron Saint 246 → 220) so that its Common is not a bargain; or the heavy pieces keep
their numbers and their fatigue goes up instead (question 2).

## Helmets: open and closed (the hood stays below Common)

| Grade | Open (see well, less armor) | Closed (more armor, less sight: Initiative or ranged hit) |
|---|---|---|
| Common | Iron helmet (24) | **new**: spangenhelm with a mail aventail (33) |
| Quality | Kettle hat (33) | Closed helmet (45) |
| Professional | **new**: sallet (42) | **new**: bascinet with a visor (56) |
| Masterwork | **new**: barbute (52) | Great helm (66) |
| Named | **new**, with a story (62) | **new**, with a story (78; the Crown-helm of Hrafn is the undead's) |

## Legs and feet: one path each

| Grade | Legs | Feet |
|---|---|---|
| Common | Leather leggings (15) | Hobnailed boots (12) |
| Quality | **new**: splinted leggings (22) | **new**: iron-toed boots (16) |
| Professional | Mail chausses (30) | **new**: splinted boots (20) |
| Masterwork | Plate greaves (48) | Sabatons (24 → 26) |
| Named | **new**, with a story (58) | **new**, with a story (32) |

## Shields: four kinds

| Grade | Buckler (light, parries) | Round shield | Heater | Tower shield (heavy, arrows) |
|---|---|---|---|---|
| Common | Buckler (5/5) | Wooden shield (10/10) | **new**: plain heater of boards | **new**: wicker pavise |
| Quality | **new**: steel buckler | **new**: iron-rimmed round shield | **new**: painted heater | **new**: boarded pavise |
| Professional | **new**: spiked buckler | Reinforced shield (15/20) | Heater shield (17/18) | **new**: iron-faced pavise |
| Masterwork | **new**: duellist's buckler | **new** | **new** | Tower shield (20/32) |
| Named | **new**, with a story | **new**, with a story | **new**, with a story | The Doorward (22/34) |

## Accessories: three kinds

| Grade | Amulet (Resolve) | Ring (Initiative) | Medallion (both) |
|---|---|---|---|
| Common | Bone amulet (10) | **new**: copper ring | **new**: tin medal |
| Quality | **new**: saint's pendant | Silver ring (10) | **new** |
| Professional | **new** | **new** | Bronze medallion (15/5) |
| Masterwork | Iron torc (22) | Gilded ring (5/15) | **new** |
| Named | **new**, with a story (the Tusk of the First Chief is the orcs') | Ring of the Drowned Queen (5/20) | **new**, with a story |

## The peoples' own

The orcs', goblins' and undead's armor and shields keep their own lines, four grades each (Common to Masterwork), and
their own named pieces, as their weapons do; 33g dresses each warband in its grade.

## What 33e does in code (once settled)

- `ARMOR_PATHS` beside `WEAPON_PATHS`; `item_grade` for every armor, shield and accessory; the grade in the summary,
  the tooltip and the market, both languages; the upgrades along the paths.
- The existing pieces sorted onto the paths and priced into the bands (the "late" flag goes where the grade says it).
- The markets sell armor, shields and accessories by grade (`Town.MARKET_GRADES`, as the weapons).
- Tests (every path full once 33f is in, each grade a step up, prices in bands), README.

**The cost to weigh**: about 38 new pieces in 33f. Body armor, helmets, legs and feet are paper-doll layers: each needs
its PixelLab layer for every figure set, and its Gemini action layers (step 25). Shields and accessories are cheaper (a
picture each). 33f borrows recoloured art first, as 33c did, so the game works before the art.

## Questions for the owner

1. The kinds: three body weights, open and closed helmets, one path for legs and one for feet, four shield kinds, three
   accessory kinds. Too many, too few?
2. The heavy path: bring its armor down (as above), or keep its armor and raise its fatigue?
3. Closed helmets: should they cost something besides weight (a little Initiative, or ranged hit), so the open path has a
   reason to exist?
4. About 38 new pieces: all of them, or start with the body armor, helmets and shields and leave legs, feet and
   accessories with gaps for now?
