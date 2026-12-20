# Step 36: armor branches by weight (draft, 2026-12-20)

The owner, 2026-12-20, after the research in `docs/armor_research_battle_brothers.md`: Battle Brothers and its Legends mod
**do not tie an armor perk to a type written on the piece; the perks read the armor's numbers** (its weight, its points).
Ours ties each armor branch to the `"type"` on the chest piece. This step makes our Light, Medium and Heavy armor
branches go by **what a fighter carries**, not by a word on one piece.

Drafted from the game as it is. **Nothing is built until the owner settles the questions at the end.**

## How it works today

- The chest piece carries a `"type"`: "light" (or none), "medium" or "heavy" (`Combatant.armor_type`). Nine chest pieces
  are heavy, nine medium, the rest light.
- **A skill of the Light, Medium or Heavy armor branch works only while the chest's type is its own**
  (`Combatant.branch_active`; At home in anything: in medium, the Light and Heavy skills work too). The helmet, the legs,
  the feet and the hands count for nothing.
- Two rules read the target's chest type: an edge wears **heavy** armor twice as fast (`GameData.ARMOR_EDGE_WEAR`), and
  the skill bonus keys `heavy_damage` / `light_damage` (no skill uses them yet).
- Every piece has a `"fatigue"`: what it takes off the fatigue pool (its weight, in effect).

What the tag gives today, that the weight would not: the Red Jack (Named, light: 90 armor, fatigue 7) is light for good
though it holds more than chainmail (84, fatigue 12); a ring jerkin (42, fatigue 8) is medium though it weighs what a
duellist's brigandine (72, fatigue 8, light) weighs; a great helm, plate greaves and sabatons on a gambeson leave the
Light skills untouched.

## Our weights

Each piece's `"fatigue"`, by slot (Common to Named):

| Slot | Light end | Heavy end |
|---|---|---|
| Body, light path | gambeson 2 | duellist's brigandine 8 |
| Body, medium path | ring jerkin 8 | riveted mail 13 |
| Body, heavy path | old breastplate 18 | knight's plate 28 |
| Head | hood 0, helmet 3 | great helm 9 |
| Legs | leather leggings 2 | plate greaves 12 |
| Feet | hobnailed boots 3 | sabatons 6 |
| Hands | leather gloves 1 | plate gauntlets 4 |

**Whole kits** (body, head, legs, feet, hands):

| Kit | Load |
|---|---|
| Gambeson, hood, leather leggings, hobnailed boots, leather gloves | 8 |
| Boiled jack, helmet, leather leggings, hobnailed boots, leather gloves | 16 |
| Duellist's brigandine, sallet, splinted leggings, splinted boots, riveted gloves | 25 |
| Chainmail, kettle hat, mail chausses, iron-toed boots, mail mittens | 31 |
| Riveted mail, barbute, mail chausses, splinted boots, mail mittens | 35 |
| Coat of plates, closed helmet, plate greaves, sabatons, plate gauntlets | 48 |
| Knight's plate, great helm, plate greaves, sabatons, plate gauntlets | 59 |

## Ours, not a copy

The owner, 2026-12-20: "use the overall idea, but different enough as to be ours and not a copy paste." What we take
is only the idea that **the skills read what the fighter actually carries, not a word on one piece**. The rest is ours:

- **The whole kit counts**: body, head, legs, feet and hands, our five armor slots. Both games count the body and the
  helmet only.
- **Our branches stay whole**: each of our three armor branches (eight skills each) switches on by the band, with At
  home in anything bridging them. Battle Brothers has no bands, only two perks with their own curves; Legends names its
  trees by type but gives each perk its own test.
- **Our skills stay ours**: Slip aside, Second skin, Iron hide and the rest keep their effects; nothing becomes a Nimble,
  a Battle Forged or a Lithe (no "up to 60% less damage", no "5% of the armor left", no 20-40 window).
- **And one thing neither game has (option B below): the load measured against the fighter's own strength.** Plate is
  heavy on a thin archer and only medium on a broad-backed veteran; a fighter's band is how the kit sits on them.

## The proposal

**A fighter's Load**: the sum of the `"fatigue"` of the armor they wear, **body, head, legs, feet and hands** (not the
weapons, the shield, the accessory or the bag). As in both games, it is the pieces' own weight: a skill that eases the
fatigue (Broad back, Second skin) does not lighten the Load.

**Option A, three bands of Load** decide which armor branch works:

| Band | Load | Branches that work |
|---|---|---|
| Light | 0 to 25 | Light armor |
| Medium | 26 to 42 | Medium armor (and Light and Heavy with At home in anything) |
| Heavy | 43 and up | Heavy armor |

With these edges the kits above fall where they should (a full light kit 8-25, mail 31-35, plate 48-59), and a fighter
moves between bands by what they put on: plate greaves on a light fighter can make them medium; a light fighter in a
great helm and mail chausses is medium. The edges are first guesses, for the balance runs to settle.

**Option B, the load on the fighter** (ours alone): the band is the Load **as a share of the fighter's Endurance**
(their stamina; about 85 to 115 at hire, median 95, growing with levels): Light up to 25%, Medium 26% to 45%, Heavy
over 45%. With an Endurance of 100 the kits fall as in option A (light kit 8-25%, mail 31-35%, plate 48-59%). But:
- a thin recruit (Endurance 84) in the duellist's kit (Load 25) is at 30%: medium for them;
- a broad veteran (Endurance 120) in the coat of plates kit (Load 48) is at 40%: medium for them, and only the
  knight's plate kit (59, 49%) makes them heavy;
- as a fighter's Endurance grows with their levels, the same armor sits lighter on them.
It ties the armor skills to our own fatigue system (Endurance already sets the fatigue pool the armor drains) and makes
the choice personal: which fighter can carry plate and still be "light enough" for the Light skills, and which needs
real plate to count as heavy. The cost: the band of a piece can't be read off the piece alone, only off the fighter in
it (the tooltips must say "for Aldric: 31 of 100, medium").

**Everything else that read the chest's type reads the band**: the edge's double wear on heavy armor (a Heavy band
target), the unused `heavy_damage` / `light_damage` keys.

**The `"type"` stays on the pieces** as their path's name (light, medium, heavy: the market and the armor paths sort by
it), no longer as the rule.

**On screen**:
- The Company screen: a **Load** row, "Load 31 (medium)", with its tooltip: the number, each worn piece's share, the
  bands' edges, and which armor branch works now.
- The battle's side panel: the Load in the Armor row's tooltip (the row stays as it is).
- The market and the stash: a piece's tooltip says how much it adds to the Load (its fatigue is already shown).
- Each armor skill's text: "in light armor" becomes "at a light Load (25 or less)", and so on; the branch's tooltip
  says the band.
- The glossary: a "Load" term.

**What it does not change**: no save change (the Load is worked out from what is worn); the armor's numbers stay; the
skills keep their effects.

## The other ways (for the owner to choose)

- **Body and helmet only** (as Battle Brothers and Legends): fewer pieces to think about, but our legs, feet and hands
  would weigh on the fatigue pool and count for nothing else. Bands would then be about 0-14, 15-22, 23 and up.
- **Soft edges instead of bands**: each skill fades as the Load leaves its band, no cliff at one point. Closer to how
  both games' perks behave, so less our own, and each armor skill then needs its own curve and a tooltip showing how much of it works now
  ("+5 Defense at Load 25 or less: +3 at 28"). Could come later, for a few skills only.
- **The heavy side by armor points left** (Battle Forged): a Heavy skill weakening as the armor is chewed down. Several
  of ours already read the armor left (Iron hide, The last plate); the band rule could stay for the rest.

## Parts, once settled

- **36a.** The Load and its bands, the armor branches by band, the edge's wear by band, the Load on the Company screen,
  the side panel and the tooltips, the skill texts, the glossary; tests.
- **36b.** Balance runs (young and late companies): the bands' edges tuned.

## Questions for the owner

1. **Option A or B**: the bands by the Load itself (A: light up to 25, medium 26-42, heavy 43 and up), or by the Load as
   a share of the fighter's Endurance (B: up to 25%, 26-45%, over 45%), so the same armor sits differently on each?
2. **What counts in the Load**: all five armor slots (proposed, and ours), or body and helmet only?
3. **Hard bands** (a skill works or not), or **soft edges** that fade?
4. **The name**: "Load" (or "Weight", "Burden")?
5. **When**: before step 35 (hiding and surprise, not designed yet), or after it?
