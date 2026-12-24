# The centaurs' own slots: barding and hooves (step 45)

The owner (2026-12-24): "they must have somewhat different slots than others". **Settled: both slots, barding and hooves**, in place of the legs and the feet. The rest below was proposed with them (the Gallop's price, the
saddlebags, the four kinds of shoe) and the owner had nothing against it; every number is a first guess. **45a is in the game** (2026-12-24, save version 80): the slots, the bardings, the shoes, where they are sold, and their icons. **45c too** (2026-12-24): the barding shows on the figure.

## What is wrong today

A centaur has every slot people have but the legs and the feet (`GameData.BODY_TYPES`), and nothing in their place. So:

- **Less armor**: in Masterwork heavy gear a person has 306 points on the body, a centaur 232 (no greaves, no sabatons).
- **The wrong armor skills**: the branches go by the Load (Medium from 22, Heavy from 36), and two pieces of it are missing.

| Kit | A person's Load | A centaur's today | A centaur's with barding of the same grade |
|---|---|---|---|
| Gambeson, hood, leather gloves | 8, light | 3, light | 8, light |
| Boiled jack, helmet, leather gloves | 16, light | 11, light | 16, light (padded trapper) |
| Chainmail, kettle hat, mail mittens | 31, medium | **19, light** | 32, medium (mail trapper) |
| Riveted mail, barbute, mail mittens | 35, medium | 22, medium by a hair | 35, medium (mail trapper) |
| Coat of plates, closed helmet, plate gauntlets | 48, heavy | **30, medium** | 48, heavy (plate barding) |
| Knight's plate, great helm, plate gauntlets | 59, heavy | 41, heavy | 59, heavy (plate barding) |

(The kits are those of `docs/armor_by_weight.md`, the people's with their legs and feet on.)

## The slots

The centaur's body: right hand, left hand, head, chest, **barding**, **hooves**, hands, accessory, usable item. Nine, as many as people have. In Portuguese: **Barda** and **Cascos**; the shoes are **ferraduras**.

Two new keys, `barding` and `hooves`, not the legs and feet under other names: then no trouser fits a horse and no barding a man without a single exception in the rules (`item_fits` goes by the slots a body has), and the skeletons raised
from a dead centaur take only what they can wear.

### Barding: the horse's back, flanks and rump

One path of five grades (`ARMOR_PATHS["barding"]`). Each piece is worth **a person's legs and feet of that grade together**, in armor and in weight.

| Grade | Piece | Armor | Fatigue | Price | |
|---|---|---|---|---|---|
| Common | Padded trapper | 27 | 5 | 80 | quilted linen, a blue patch on the flank |
| Quality | Boiled leather barding | 38 | 9 | 155 | |
| Professional | Mail trapper | 50 | 13 | 280 | |
| Masterwork | Plate barding | 74 | 18 | 550 | **Gallop: 1 free tile, not 2** |
| Named | The Fordkeeper | 90 | 16 | 1500 | plate too, and the same price in tiles |

- **The Fordkeeper** (*O Guarda-Vau*), its story: "Made for a mare of the eastern steppe who stood in a ford for a day and a night, alone, while her herd crossed behind her. The river left its line on the steel, and no smith has been able to polish it out."
- **Plate takes one of the Gallop's two free tiles** (`Battle.gallop_steps`), and nothing else: the tiles free by a skill (Light step) or a leader stay. This is the choice of the slot: a fast centaur or a walking wall.
- **Saddlebags** (Common, 60 gold, armor 3, fatigue 2; on no path, as the quivers are): the bag holds **5 items instead of 3**. Taken off, or lost for a trapper, with more than 3 in the bag: what is over goes to the stash. Not in a battle,
  where armor cannot be changed.
- **Its points are the body's**, with the chest's, the hooves' and the hands': no hit zone of the horse's own. Worn down in this order: chest, barding, hooves, hands.
- It counts in the Load, wears, is mended, bought, sold, looted and upgraded as any armor.
- **The dead's and the orcs' and goblins' makes have none.**

### Hooves: the shoes

Almost no armor. **Each does one thing**, so they are kinds and not grades; one summary line and one tooltip each say it.

| Shoes | Armor | Fatigue | Price | What they do |
|---|---|---|---|---|
| Plain shoes | 0 | 0 | 0 | what every centaur is born in, as people are in their boots: never sold, bought or looted |
| Light shoes | 0 | 0 | 90 | each tile costs 1 fatigue less (3, not 4) |
| Spiked shoes | 3 | 1 | 110 | nothing pushes them back or swings them round (`Battle.immovable`) |
| War shoes | 6 | 2 | 160 | whoever their **Trample** pushes is off balance too; for one who has not learned Trample, only the armor, and the tooltip says so |

**To watch**: *Endless stride* already makes the Gallop's tiles cost no fatigue, so for who has it the light shoes count only from the tiles after; and spiked shoes give for 110 gold what *Deck legs* and *Rooted* give for a skill point. If everybody
buys the spiked ones, they should hold a push once a turn.

## What does not change

- **Chest, helmet, gloves and accessories are everybody's**, as now. The two painted chest pieces and the seventeen prompts of `centaur_gear_2_prompts.md` stand as they are: a chest piece's skirt falls **over** the barding.
- Centaurs take one tile, and their price to hire is the same.

## Where it is found

- **Settlements of centaurs**: their armourer, as other armor by grade and wealth; the **Harness camp** (an attachment that already speaks of "straps, girths and barding") always has a piece or two. Shoes at their smith or market.
- **Elsewhere hardly ever**: one piece now and then in cities and castles. With no centaur in the company the stock would be dead weight for most players, so it must not take the place of a piece people can wear.
- The market's line *Nobody in the company can wear it* covers the rest.
- **Not to be mixed up**: the company supply *Centaur harness* (`centaur_harness`, the mule and the cart carry more) is another thing. Never call barding "harness".

## To paint

**Written and in the queue** (2026-12-24): `art_source/gemini/centaur_barding_prompts.md`, seven pictures.

- **Six on the figures**: the five bardings and the saddlebags, the man and the woman in each, over the green mannequins of `centaur/gear/refs/`, as the chest pieces, in the same materials (oxblood boiled leather, the chainmail's rings, the knight's
  plate with its brass edges). No saddle: they carry nobody. **The hem stops just under the belly**, not at the knees: a piece is painted once, standing, and laid along the gallop, where cloth over a knee would stay hanging in the air.
- **One sheet of ten icons**: those six and the four shoes (the plain ones too, for the Company screen's row). The shoes are icons only: a horseshoe is not a pixel tall on the figure.
- **The two chest pieces that were painted are cut and in the game** (2026-12-24): `tools/cut_centaur_gear.py` cuts the barding too. What is left for 45c is laying it along the horse in the three moves (and the death), under the chest's layer: the chest pieces' skirts only go with the waist.
- Until painted, the barding is an icon and does not show on the figure.

## Parts

- ~~**45a, the slots, the barding and the shoes**: the items, the rules, the Company screen, the market, the save, the tooltips, both languages, the tests~~ (done 2026-12-24). As built, all as designed above, and: the owner had painted the icons already, so they are in; the shoes are sold in the markets; the pieces a centaur alone can wear are laid out **on top**
  of every stock on dice of their own (`Town.lay_barding`), so no market changed for anybody else; The Fordkeeper lies in a hoard only for a company that has a centaur; whoever gets gear by grade (the pit's fighters, `--company-gear`) gets a barding of it from Quality up. The militia and the recruits come as before: people have no leg
  armor there either. **Measured**, eight of level 7 in Professional gear against *Very strong* bandits, twelve battles each: Load 17 before, 30 now, as people; 10 won before and after, with 4.7 standing before and 5.9 now (people: 11 won, 5.7). So they are even with people, and still have their Gallop. **To weigh in play**: whether everybody buys
  the spiked shoes (then they should hold one push a turn), whether plate is ever worth a tile, whether a company without a centaur minds a trapper in the stock one time in five.
- ~~**45b, the prompts**: the six pictures and the icons' sheet, into the paint queue~~ (done 2026-12-24).
- ~~**45c, on the figure**: cut, fitted to the moves, drawn under the chest~~ (done 2026-12-24). All six pictures came right at the first try, on the grid. As built (`tools/lay_barding.gd`): on each frame the line of the horse's back is held against the one at rest, and the piece goes with it, stretched from the rump to the waist; the near arm passes before it, and
  the hole it left in the painting is filled with the piece's own stuff. **Not yet**: the death, which the centaurs have painted but the game does not play yet; when `import_centaurs.gd` learns it, the barding has to be laid along it too, and there the horse goes down, so the line of the back may not be enough.

## Notes for 45a

Where the slots are named one by one today, all to learn the two new ones:

- `GameData`: `GEAR_SLOTS`, `SLOT_NAMES`, `BODY_TYPES`, `LOAD_SLOTS`, `ARMOR_PATHS`, `ARMOR_KIND_NAMES`, `UPGRADES`, `basic_pair` (plain shoes for a centaur; `put_on_basic_pair` already skips the slots a body lacks), `priced_by_armor`, `armor_kind`, the grade's tooltip.
- `Combatant`: `WEAR_ORDER`, `UPGRADE_ORDER` (**the new slots last**, so seeded warbands stay the same), the bag's size (`BAG_SIZE` is read in the bag, the Company screen and the glossary: make it a function of the fighter), `from_dict`.
- `Battle`: `ITEM_DROP_CHANCE`, `gallop_steps`, `immovable`, Trample's push, `_dress_build` (it puts legs and feet on centaurs too, which `set_gear` does not refuse: an earlier run with `--company-armor` counted them); `BattleMechanics`: the raised dead's gear. `Trade.item_ware`: the trapper is cloth, leather barding, saddlebags hides, the rest iron.
- `MarketView`: the order of the slots. `Paperdoll.WORN_ORDER` and `SLOT_PREFIX` in 45c.
- **The save**: a new version. A centaur of an older save gets plain shoes and no barding.
- **Co-op**: the gear orders go by slot, so they should follow; `coop_test` says.
- **Centaurs the player does not lead**: if any band, escort or ally fields them, they must come with barding by their grade, or they are the only ones still short of armor. To check first.
- **Balance**: a few runs with `--company-race=centaur` before and after. They cost x1.7 to hire and were short of 74 points until now: with them, and two free tiles, they may be too good.
