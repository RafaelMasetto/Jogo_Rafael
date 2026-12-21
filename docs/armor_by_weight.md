# Step 35: armor branches by weight (draft, 2026-12-20; was drafted as 36, moved ahead of hiding and surprise)

The owner, 2026-12-20, after the research in `docs/armor_research_battle_brothers.md`: Battle Brothers and its Legends mod
**do not tie an armor perk to a type written on the piece; the perks read the armor's numbers** (its weight, its points).
Ours ties each armor branch to the `"type"` on the chest piece. This step makes our Light, Medium and Heavy armor
branches go by **what a fighter carries**, not by a word on one piece.

Drafted from the game as it is, then settled with the owner on 2026-12-20 and 21 (*The owner's answers* below).
**Settled; built as 35a (2026-12-21, see docs/todo.md, Done).**

## The owner's answers (2026-12-20)

1. Option A or B: asked how B works, then B with a guard: **a fighter who spent skill points on an armor tree must not
   lose it by becoming stronger**. None of the first three guards pleased the owner; of three new directions he chose
   **"strength gives room"** (*The rule*, below): the bands by the Load itself, and Endurance only widening the edges.
   "Let's go with 2 for now. With play we can decide for sure later."
2. **All five armor slots count**, certainly.
3. **Soft edges** to start with (a skill fades as the Load leaves its band).
4. **Load** will do for now.
5. **Before hiding and surprise**: "much more important". It becomes step 35; hiding and surprise step 36.
6. (2026-12-21) **A skill with no number fades as a chance** equal to its strength.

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
- **And one thing neither game has: the fighter's own strength widens their bands** (*The rule*, below). A strong
  fighter stays at home a few points further past every edge; a slight one feels each edge sooner; and since strength
  only widens, nobody loses a tree by growing stronger.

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

**Option B, the Load on the fighter** (drafted; **not the rule chosen**, see *The rule* below, which keeps its point in
another way): the band is the Load **as a share of the fighter's Endurance** (the
stamina that already sets their fatigue pool; about 85 to 115 at hire, median 95, growing with levels and practice):
Light up to 25%, Medium 26% to 45%, Heavy over 45%. The same kits on three fighters:

| Kit (Load) | A thin recruit, Endurance 84 | An average one, 100 | A broad veteran, 120 |
|---|---|---|---|
| Boiled jack kit (16) | 19% light | 16% light | 13% light |
| Duellist's brigandine kit (25) | 30% medium | 25% light | 21% light |
| Riveted mail kit (35) | 42% medium | 35% medium | 29% medium |
| Coat of plates kit (48) | 57% heavy | 48% heavy | 40% medium |
| Knight's plate kit (59) | 70% heavy | 59% heavy | 49% heavy |

- **The same armor sits differently on each**: a broad veteran keeps the Light skills in a good brigandine; a thin
  recruit in it is already medium.
- **As a fighter grows stronger, armor sits lighter on them.** The catch: a very strong veteran (Endurance 140) in the
  knight's plate kit is at 42%, medium, and loses the Heavy skills in the heaviest armor there is. "Heavy" means heavy
  *for him*; At home in anything (a Medium skill) would keep his Heavy skills working.
- **The tooltips must name the fighter**: "Load 35 of Aldric's Endurance 100: 35%, medium", as a piece alone can no
  longer say its band.
- **A middle way**: Endurance moves the edges only halfway: share = Load / ((Endurance + 100) / 2). The veteran with 140
  in the knight's plate kit is then at 49%, heavy; the thin recruit (84) in the brigandine kit at 27%, just medium.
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

## The rule: strength gives room (chosen 2026-12-20, for now)

**The bands go by the Load itself**: Light up to 21, Medium 22 to 35, Heavy 36 and up (**moved in 35b**, 2026-12-21, the owner:
at first option A's 25 / 26-42 / 43, which left the Quality kits a band too light; the tables below use the first edges).
The two bands' fades now overlap more: a medium kit of 33 has the Heavy skills at 70%.

**Soft edges** (the owner's answer 3): an armor skill is at **full strength inside its band** and **fades over the next
10 points of Load outside it**, to nothing.

**The fighter's Endurance gives room**: each band's full-strength stretch is **widened on both sides by the fighter's
Room**, Room = (Endurance - 100) / 5, rounded, between -5 and +5 (first guesses, to settle in play). A strong fighter
stays at full strength a few points further past each edge; a slight one has narrower bands and sharper edges. The fade
of 10 starts where the widened stretch ends.

| Fighter | Room | Light full | Medium full | Heavy full |
|---|---|---|---|---|
| Slight, Endurance 84 | -3 | up to 22 | 29 to 39 | from 46 |
| Average, 100 | 0 | up to 25 | 26 to 42 | from 43 |
| Strong, 120 | +4 | up to 29 | 22 to 46 | from 39 |
| Very strong, 140 | +5 | up to 30 | 21 to 47 | from 38 |

- **Growing stronger never takes a tree away**: Endurance only grows with levels and practice, and Room only widens with
  it, so every band reaches as far as it did, or farther. (Only a fall in Endurance, from hunger's wasting, could narrow
  it, and that is not growth.)
- **The slight and the strong still differ in the same armor**: the duellist's brigandine kit (Load 25) is full Light
  for an average fighter, 70% for a slight one (3 past his 22), and comfortably Light for a strong one.
- **The strong get some overlap**: a very strong fighter in the riveted mail kit (35) has Medium at full and Heavy at
  70% (3 short of his 38). It is the reward for strength; the balance runs and play say if it is too much.
- A skill with a number fades with it, rounded: Slip aside's +5 Defense, for an average fighter, is +4 at Load 27, +2
  at 31, nothing at 35; Iron hide's 15% more armor points is 9% at 39. Its tooltip says how much works and why ("+4 of
  5: Load 27; light up to 25 for Aldric, Endurance 100").

**A skill with no number** (Thin air's roll again, Rooted's "nothing pushes them", The mail takes it, A step aside...)
cannot be partly on: it works **as a chance** equal to its strength (the owner, 2026-12-21): at 70% it works 7 times in
10 that it would, one roll each time, and its tooltip says so ("70%: Load 35; heavy from 38 for Aldric").

## Other ways, not taken (for the record)

- **Option B as drafted** (the band by the Load's share of Endurance): a fighter growing stronger would slide out of a
  heavier tree. The guards offered for it (the frame: Endurance at hire kept for life; strength only adds, two trees at
  once; the invested tree holds) did not please the owner, nor two other directions (race and traits shifting the
  bands; each armor skill known stretching its tree's band). The last could still come on top later.
- **Body and helmet only** (as Battle Brothers and Legends): not taken, the owner wants all five slots.
- **Hard bands**: not taken to start with; soft edges first.
- **The heavy side by armor points left** (Battle Forged): a Heavy skill weakening as the armor is chewed down. Several
  of ours already read the armor left (Iron hide, The last plate); it could come later for a few skills.

## Parts, once settled

- **35a.** The Load, its bands, the Room and the soft edges; the armor branches by them; the edge's wear by the target's
  band; the Load on the Company screen, the side panel and the tooltips; the skill texts; the glossary; tests.
- **35b.** Balance runs (young and late companies): the edges, the Room and the fade tuned.

## Settled (2026-12-21)

The skills with no number fade as a chance (the owner). Left to play and the balance runs:

- **The numbers** (the edges 25 / 26-42 / 43, the fade of 10, the Room of (Endurance - 100) / 5 within ±5): first
   guesses, to settle with the balance runs and in play?
## 35b: what the balance runs found (2026-12-21)

The runs' company can now be dressed in one build (`--company-armor`, `tools\balance_runs.ps1 -CompanyArmor`): the body on
the build's path at the grade, open helmets (closed for heavy), the limbs at the grade (Common for light), and its learned
armor skills turned to that branch. 3 seeds a line, four peoples:

| Build | Late: level 8, eight people, Professional, vs Deadly | Mid: level 5, six people, Quality, vs Strong |
|---|---|---|
| Heavy (Load 47 / 37) | 9 of 12, 4.5 left standing | 12 of 12, 5.8 left |
| Medium (Load 33 / 24) | 4 of 12, 2.5 left | 11 of 12, 4.7 left |
| Light (Load 18 / 16) | 3 of 12, 2.1 left | 9 of 12, 4.1 left |

**1. The edges fit the late kits, not the early ones.** The kits by grade (the limbs at the same grade; light keeps Common
limbs):

| Build | Common | Quality | Professional | Masterwork |
|---|---|---|---|---|
| Light | 11 | 16 | 18 | 20 |
| Medium | 17 (light) | 24 (light) | 33 | 41 |
| Heavy | 29 (medium) | 37 (medium) | 47 | 59 |

With the edges at 25 and 43, a Quality coat of plates kit counts as medium and the early mail kits as light. Edges at
**21 and 36** (light up to 21, medium 22-35, heavy 36 and up) would put the Quality kits where they look like they belong,
and the Professional and Masterwork ones too (a Masterwork mail kit with plate greaves, 41, would lean heavy: it is heavy).

**2. Heavy armor wins whatever the edges.** The heavy kits carry far more armor points, and a heavy Load costs nothing in a
fight but fatigue (no Initiative, no movement); the Light tree's numbers (+5 Defense, +15 Initiative...) do not make up
for it. Ways, for the owner (none built):
- **The Load weighs on the fighter**: Initiative falls with the Load (say 1 for every 2 points over 20), and/or a step
  costs more fatigue at a heavy Load, so the heavy act later and tire on the move;
- **a stronger Light tree**: bigger numbers, or a signature of its own;
- **both**, then the balance runs again.
### Rhythm, the light's signature (2026-12-21)

The owner: "give light a signature of its own first, without touching heavy yet", and of three (Footwork, Rhythm, Second
breath) chose **Rhythm**: every attack that misses a fighter at a light Load adds a beat, up to 4; each beat is +3 to both
Defenses, times their Light strength; an attack that lands ends it. No skill needed; enemies at a light Load have it too.

The runs again, before and with Rhythm (3 seeds, four peoples):

| Build | Late, before | Late, with Rhythm | Mid, before | Mid, with Rhythm |
|---|---|---|---|---|
| Heavy | 9 of 12 | 10 of 12 | 12 of 12 | 12 of 12 |
| Medium | 4 of 12 | 3 of 12 | 11 of 12 | 11 of 12 |
| Light | 3 of 12 | 5 of 12 (31 rounds, was 24) | 9 of 12 | 10 of 12 (4.8 left, was 4.1) |

Light now lasts longer and edges past medium late; heavy still leads. Still open: the edges (21 and 36) and whether a
heavy Load should cost something.
### The edges moved (2026-12-21)

The owner: move the edges. Light up to 21, Medium 22-35, Heavy from 36. The runs again (3 seeds, four peoples): late, heavy
11 of 12, medium 5, light 3; mid, heavy 12, medium 12, light 11. Within the noise of 3 seeds, light went back from 5 to 3
late (fewer light enemies keep their Rhythm too); heavy still leads. Open: a cost for a heavy Load.

### The Light and Medium trees buffed (2026-12-21)

The owner: "we actually need to buff medium and light. Since their advantage doesnt come from direct armor numbers, it
must come from other sources", and, of free gifts of the Load (a signature for each band): "a free buff for the sake of
it... I like Rythm idea, so lets make it into a skill"; for medium, "buff their skills, not a signature move".

- **Rhythm** is the Light tree's tier 2, in Not yet touched's place, up to 5 beats; nobody has it without the skill.
- **Light**: Slip aside +8/+8; Light step one free tile a turn; Quick reflexes +20 Initiative and +10% damage on a foe
  who has not acted yet this round; Only a scratch within 15; A step aside leaves an opening (+10 to hit the striker who
  missed, until the end of the next round); Hard to pin, no surrounding bonus.
- **Medium**: Second skin takes the helmet's third too; Well oiled a third less wear; Swings freely 3 fatigue less and +5
  to hit; Rings that turn, cuts 20%, thrusts 10%; Neither slow nor bare +8 Defense, +10 Initiative; Spread the blow twice
  a battle.

The runs again (3 seeds, four peoples): late, heavy 10 of 12, medium 7 (was 5), light 5 (was 3); mid, heavy 12, medium
12, light 11. Light now loses mostly to bandits and the undead, medium to orcs and the undead. Heavy still leads, but
these runs give every build armor of the same grade; ours prices by grade, so heavy is also the cheapest armor per point
(`docs/armor_research_battle_brothers.md`, *Prices*): priced by what it gives, the fair match would be equal gold, not
equal grade.

