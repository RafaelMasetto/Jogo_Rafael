# Research: armor and armor perks in Battle Brothers and its Legends mod (2026-12-20)

Asked by the owner on 2026-12-20: how Battle Brothers (vanilla) and the Legends mod handle armor and the armor-type perks.
The owner's reading of it: **neither game ties an armor perk to a type tag on the piece; the perks read numbers (the
armor's weight, its points)**, while ours ties each skill branch to a type written on the chest piece. This file holds
what was found, how sure each part is, and what our game would gain or change by following them. Nothing here is
decided yet.

How sure: the Battle Brothers Fandom wiki and the Legends wiki refuse automated reads, so the vanilla numbers come from a
Steam perks guide and search snippets of the wiki; the Legends numbers come from **the Legends source code on GitHub**
(read file by file). Each point says where it comes from. Sources are listed at the end.

## Battle Brothers (vanilla)

### The armor itself

- A brother wears **two pieces: body armor and a helmet**. Each has **durability** (its armor points), a **maximum
  fatigue penalty** (its weight), and a helmet also a **vision penalty** (-1 to -3 tiles for the closed ones). A player
  example: a decayed great helm, 255 durability, -22 fatigue, -3 vision. (Steam discussion.)
- **No piece carries a light / medium / heavy tag.** "Light" and "heavy" are only how players talk about the weight.
- Players write a kit as "helmet/body", e.g. "120/95", and late kits reach about 300/300; famed (named) armor about
  350/350. (Perks guide.)

### The damage step (Perks guide, confirmed with a worked example)

1. Each weapon has an **armor damage %** (how hard it hits armor) and a **% of damage ignoring armor**.
2. The armor-ignoring share goes to hitpoints anyway; **10% of the remaining armor is subtracted** from that share.
   Example: a fighting spear, 25% ignoring armor, rolls 40: 10 goes through; the target has 70 body armor left, so 7 is
   taken off: 3 damage to hitpoints.
3. A **head hit** is a critical: **x1.5**, applied last, to hitpoints only. Example: 14 through, 100 head armor left:
   14 - 10 = 4, x1.5 = 6.
4. Heavy armor blunts the weapons that ignore little armor, not the ones that ignore much (the guide's conclusion).

### The armor perks: all read numbers, none reads a tag

- **Nimble** (tier 6): hitpoint damage taken **reduced by up to 60%**, **falling off exponentially with the combined
  fatigue penalty of body armor and helmet above 15**. (Wiki snippet; the exact curve was not readable.)
- **Battle Forged** (tier 6): **armor damage taken reduced by 5% of the current total armor** (body and head). The more
  armor you have left, the stronger it is; it weakens as the armor is chewed down. (Wiki snippet.)
- **Brawny**: the fatigue penalty of the armor and helmet is **reduced by 30%** (25% before the Blazing Deserts patch),
  and Initiative gains a point per fatigue point saved. (Perks guide.)
- **Steel Brow**: head hits are no longer critical (x1 instead of x1.5). (Perks guide.)
- **Colossus**: +25% hitpoints; often a better buy than Brawny. (Perks guide.)
- **Dodge**: 15% of current Initiative as melee and ranged defense, so **heavy armor (which lowers Initiative) weakens
  it** by the numbers, not by a rule. (Perks guide.)

**Players' trade-off** (perks guide, Steam): early and mid game, Nimble (light gear, more hitpoints taken less); late
game, Battle Forged on brothers who can wear 400+ total armor, Nimble on the rest. **Mixing a heavy body with a light
helmet can leave a brother in neither** (too heavy for Nimble, too little armor for Battle Forged), and **medium armor
has no perk of its own**, which several mods try to fix ("Stabilized", the Legends medium tree).

### Attachments (Warriors of the North)

Additional fur padding, bone platings, light padding replacement: small pieces fixed onto body armor. The guide says
the fur padding reduces the damage that ignores armor; the other two were not described in anything readable.
(From memory, not confirmed: bone platings absorb the first hit to the body each battle; the light padding lowers the
armor's fatigue penalty.)

## Legends (the mod)

### Layered armor (confirmed in the source code)

- **Body armor is a base piece plus layers**: the base (cloth: a gambeson, a robe...), and a slot each for **chain,
  plate, tabard, cloak and one attachment** (shoulderguards, pauldrons, a mail patch...). **A helmet is a base hood plus
  layers**: helm, top (a faceplate or crest), vanity, and a cosmetic-only extra vanity.
- **The piece's armor is the sum** of the base and its layers; **its weight is the sum of their stamina modifiers**,
  then multiplied by any layer's fatigue multiplier (metal plates and rivets: +25% weight). **A helmet's vision is the
  sum** of its layers' (a hunter's cap +1, a mountain helm -2).
- **A hit wears the layers from the outermost in**: each layer takes what it can hold, the rest goes to the next, the
  base last.
- Layers are put on and taken off in the inventory (drag a layer onto the piece; Shift+right-click strips them all), and
  each can be repaired on its own.
- **Layers with their own rules**, a few examples:

| Layer | Armor | Weight | What else |
|---|---|---|---|
| Tabard | 5 | 0 | +1 Resolve (old) |
| Cloak | 3 | -1 | |
| Unhold fur cloak | 25 | -2 | shots at the body do 20% less |
| Leather shoulderguards | 30 | -2 | |
| Mail patch | 20 | -4 | hitpoint damage -25%, shrinking as the body armor wears |
| Heavy pauldrons | 60 | -8 | hitpoint damage -40%, shrinking as the body armor wears |
| Double mail | 20 | 0 | armor damage -10%, but the armor weighs 20% more |
| Metal plates and rivets | 10 | 0 | armor damage -15%, but the armor weighs 25% more |
| Heraldic shoulderplates | 60 | -10 | +10 Resolve |
| Mountain helm (a helm layer) | 250 | -18 | vision -2 |

### The armor perk trees: named by type, working by weight

Legends gives each background some perk trees, among them **Light Armor** (Dodge, Relentless, Steel Brow, Nimble),
**Medium Armor** (Balance, Perfect Fit, Lithe, Swagger), **Heavy Armor** (Brawny, Steadfast, Battle Forged, Immovable
Object) and **Cloth Armor** (Himshaw, Recuperation, Evasion, Freedom of Movement). **The trees are named by type, but
every perk measures the armor's weight or points:**

- **Lithe** (medium, confirmed in code): all damage to armor and hitpoints **-30%** while body + helmet weigh **20 to
  40**; outside that window it falls steeply (1 - 0.01 x distance^2.6: at 15 or 45 weight about 34% of it is left, at 10
  or 50 none). The armor part shrinks to half as the armor wears.
- **Balance** (medium, code): +15 ranged defense; for every 5 points of body + helmet weight, 1 of it moves to melee
  defense (at most 15).
- **Immovable Object** (heavy, code): for every 10 points of **all** gear weight (weapons too), +1 Resolve and 1% less
  hitpoint damage; from 50 weight a stun becomes a daze; from 80, with Steel Brow, no knockback or grab.
- **Nimble** (light): as vanilla, up to 60% less hitpoint damage, falling off above 15 weight.
- **Battle Forged** (heavy): as vanilla, 5% of current armor off armor damage; never below 20%.
- **Evasion** (cloth): only while total armor weight is **30 or less**.
- **Perfect Fit** (medium): fatigue costs -15% and Initiative +30%, shrinking when the armor's weight passes half of the
  maximum fatigue.
- **Fashionable**: tabards, cloaks and helmet vanity layers weigh nothing (which counts for Nimble and Lithe).
- Brawny, Steel Brow as vanilla (their code is the base game's, not in the mod).

So in Legends **"medium armor" is a weight window (20-40), not a kind of piece**: any mix of layers that lands in it
works, and a cloak or a helmet can move a brother in or out.

## Our game, side by side

**How ours works now** (`Combatant.branch_active`, `armor_type`): the **chest piece carries a `"type"`** ("light",
"medium", "heavy"; a piece without one counts as light), and each armor branch works only while the chest's type is its
own (At home in anything: medium counts as light and heavy too). The helmet, legs, feet and hands count for nothing in
it. Two combat rules read the same tag on the target: the skills that add damage against light or heavy armor
(`heavy_damage` / `light_damage`), and the double armor wear of an edge on heavy armor (`ARMOR_EDGE_WEAR`).

**What the tag does that the numbers would not**: a Named light coat, the Red Jack (90 armor, fatigue 7), is "light"
for good, though it holds more than chainmail (84, fatigue 12); a ring jerkin (42, fatigue 8) is "medium" though it
weighs as much as a duellist's brigandine (72, fatigue 8, light). A great helm (66, fatigue 9) on a gambeson changes
nothing for the Light skills. The skill's rule is the piece's, not the fighter's load.

**Our weights today** (the `"fatigue"` of each piece): body light 2-8, medium 8-13, heavy 18-28; helmets 0-9; legs,
feet and hands a few points more. Body + helmet then runs from about 2 (gambeson and hood) to 37 (full plate and great
helm), close to Battle Brothers' and Legends' ranges.

**If the branches went by numbers, as in both games**, the choices would be:

1. **What counts**: body + helmet (as both games do), or **all worn armor** (body, head, legs, feet, hands), which suits
   our five slots and makes every piece part of the choice.
2. **Hard bands or soft curves**: bands (say light up to 12, medium 13-24, heavy 25 and up: numbers to set) keep our
   "in light armor: +5 Defense" skills as they are, only measured by weight; **curves** (Nimble's, Lithe's) let a skill
   fade as the load leaves its range, so there is no cliff at a single point, but every such skill needs its own curve
   and tooltip.
3. **Weight, points, or both**: Battle Brothers measures the light side by weight (Nimble) and the heavy side by armor
   points left (Battle Forged), so a heavy skill weakens as the armor is chewed down. Ours could do the same for the
   Heavy branch (Iron hide, The last plate already read the armor's points left).
4. **The target's armor** (the damage skills against light or heavy armor, the edge's wear): by the target's weight band
   instead of its chest's tag.
5. **What it would cost**: no save change (the tag is data; the weight is worked out), the item tooltips and the Company
   screen would show the fighter's armor weight and band, and every skill text that says "in light armor" would say
   what it measures. The `"type"` could stay as a word on the piece (what the market sorts by), no longer as the rule.

**Worth borrowing from Legends besides**: layers with their own small rules (a cloak cutting shots, pauldrons cutting
hitpoint damage while the armor holds, plates that make armor tougher but heavier) are close to what our five slots and
the hands slot already are; a cloak or tabard slot could be a later step.

## Prices and where armor is sold (read 2026-12-21, the owner's question after 35b)

**What Battle Brothers does** (the Legends source's item tables, `buildscript/python/armor/defs.py` and `helmet/defs.py`;
the shop scripts and the price multipliers are not in the public repository, so those come from the wiki's trade notes
and player reports, less sure):

- **The item is the tier**: no grade on a piece; a gambeson is a gambeson. Each armor has one worth, its durability and its
  fatigue.
- **Price grows much faster than armor.** Gold per point of durability, body armor: tunic about 1.3, gambeson 4, mail
  shirt and basic mail 8-10, hauberk and scale 18-21, full plate 28-29, a named southern plate 43. Plate holds about 8 times
  a tunic's points and costs about 20 times as much per point. Helmets the same: a leather cap 2 a point, a kettle helm 5,
  a full helm about 15. Heavy armor is a **gold sink**: the best protection is what a rich company pays for.
- **Worth follows condition**: a piece is worth its value times its condition left (`legend_armor.nut`, `getValue`), so
  worn loot sells for less and a repair restores its worth.
- **Named armor**: the same base with its durability and fatigue rolled in a range (a named full hauberk 125-150 against the
  plain 115), worth about twice the plain piece; mostly from loot and lairs, rarely in shops.
- **Where it is sold**: the marketplace sells cheap clothes and light armor; the **armorsmith**, a building only some
  settlements have (larger ones, military ones, more with a blast furnace or a similar place attached), sells mail and
  plate, the better pieces rarer; prices move with the settlement's size, its attached places, the company's relations
  (up to about 30%) and the economy difficulty.

**What ours does** (`GameData.ARMORS`, `Town.MARKET_GRADES`, `GameData.BUY_MARKUP`):

- **The grade is the tier, on every path**, and the price sits in the grade's band whatever the piece gives: Common up to
  90, Quality 110-200, Professional 250-400, Masterwork 450-750, Named 1100 and up. The market stocks by grade (villages
  Common, towns up to Professional, cities and castles favouring Quality and Professional).
- So **heavy armor is the cheapest protection there is**, the opposite of Battle Brothers. Gold per point of body armor:

  | Grade | Light | Medium | Heavy |
  |---|---|---|---|
  | Common | gambeson 18 for 40 (2.2) | ring jerkin 42 for 75 (1.8) | old breastplate 90 for 85 (0.9) |
  | Quality | leather cuirass 36 for 120 (3.3) | scale coat 60 for 160 (2.7) | coat of plates 120 for 200 (1.7) |
  | Professional | boiled jack 54 for 320 (5.9) | chainmail 84 for 280 (3.3) | plate cuirass 165 for 400 (2.4) |
  | Masterwork | duellist's brigandine 72 for 520 (7.2) | riveted mail 108 for 540 (5.0) | knight's plate 210 for 750 (3.6) |
  | Named | the Red Jack 90 for 1200 (13.3) | the Gilded Hauberk 132 for 1300 (9.8) | the Iron Saint 246 for 1500 (6.1) |

  A Quality coat of plates (120) costs less than a Professional boiled jack (54); at every grade heavy gives two to three
  times the armor for about the same gold, and is sold in the same markets. Only its fatigue holds it back, which is what
  35b's runs show.
- **The helmets, legs, feet and hands** already price closer to Battle Brothers within their path (gloves 5 to 22 a point),
  but between paths the same: a great helm (66) costs less than a barbute (52).

**Answered** (the owner, 2026-12-21): by what the piece gives, the grades kept (step 35c; the table above is from before it).
Gold per point of body armor now, light / medium / heavy: Common 2.2 / 2.4 / 2.7, Quality 2.5 / 3.2 / 3.5, Professional 3.5 / 3.9 / 4.4,
Masterwork 4.6 / 5.0 / 5.5; Named pieces stay dear for being Named. Ours climbs more gently than Battle Brothers' (1.3 to 28),
as the markup of 3 to 4 already makes the market dear. Heavy body armor is sold only in cities and castles.

- In-Depth Perks Guide (Of Flesh and Faith Updated), Steam: https://steamcommunity.com/sharedfiles/filedetails/?id=2001196860
- Battle Brothers wiki snippets (via search; the pages themselves refuse automated reads): https://battlebrothers.fandom.com/wiki/Perks, https://battlebrothers.fandom.com/wiki/Attributes
- Steam discussion, decayed great helm: https://steamcommunity.com/app/365360/discussions/0/4578439633208282682
- Stabilized perk mod (medium armor in vanilla): https://www.nexusmods.com/battlebrothers/mods/525
- Legends source: https://github.com/Battle-Brothers-Legends/Legends-public (branch development: `scripts/items/legend_armor/legend_armor.nut`, `legend_armor_upgrade.nut`, `armor_upgrades/*`, `cloak/*`, `scripts/items/legend_helmets/legend_helmet.nut`, `helm/legend_helmet_mountain_helmet.nut`, `vanity/legend_helmet_hunter_cap.nut`, `scripts/skills/perks/perk_legend_lithe.nut`, `perk_legend_balance.nut`, `perk_legend_immovable_object.nut`)
- Legends armor and helmet tables (prices, durability, fatigue, named ranges): https://github.com/Battle-Brothers-Legends/Legends-public/blob/development/buildscript/python/armor/defs.py, https://github.com/Battle-Brothers-Legends/Legends-public/blob/development/buildscript/python/helmet/defs.py, `scripts/items/legend_armor/legend_armor.nut`, `legend_named_armor.nut`
- Legends wiki (perk trees and perk texts): https://github.com/Battle-Brothers-Legends/Legends-public/wiki/Perk-Trees, https://github.com/Battle-Brothers-Legends/Legends-public/wiki/Perks
