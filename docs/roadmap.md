# English game, 7 equipment slots, and the road to layered characters

## Context

The 48 px PixelLab dwarf set the art direction. The user then decided the following.

- **Base body.** Each character is a bare base body in underwear. It depends only on **race** and **sex**.
- **Equipment.** Every piece of equipment gets its own art and changes the character's look.
- **Seven slots.** Right hand, Left hand, Head, Chest, Legs, Feet, Accessory.
  - Right hand holds the weapon. Left hand holds a shield or stays empty. Two-handed weapons take both hands.
  - Legs and feet add armor and weight. Accessories give a small bonus. There are 2 or 3 items of each.
  - Later, pieces get layers, as in the Legends mod for Battle Brothers.
- **Male and female characters.** The game gets both, of every race, for recruits and enemies.
- **New art arrives slowly**, as PixelLab credits allow. For a long time new-art and code-drawn characters will coexist. So:
  - rules and data must not depend on art existing;
  - adding art must mean dropping a PNG in a folder;
  - the game must list what art is still missing.
- **Everything in English from now on.** This covers in-game text, code comments, README, tests, plans, commit messages and the chat.
- **Tool choice.** PixelLab is the main and probably only art tool. Its paperdoll and equipment features fit this design. The user will pay for at least one month soon.
- **Who changes with gear.** Every unit does: player mercenaries, allies and enemies, and also creatures and beasts.
  - Pets such as wardogs, and beasts such as wolves, have their own, smaller set of slots: probably head, body and accessory.
  - They fight with natural attacks, not a hand-held weapon.
  - PixelLab handles four-legged characters (dog, horse, cat, bear, lion templates), and their equipment slots are tack, saddle, barding and legwear.

The repo today is in Portuguese: UI text, comments, README, test messages, and the internal ids (items, classes, races and so on). Code identifiers are already English.

There are 4 gear slots (weapon/body/head/shield) and no sex field; all names are male.

Characters are drawn in code at 16x20 and scaled 4x, layered by equipment. The dwarf swordsman is the exception: it uses a Pixel Engine PNG that ignores gear.

**Order:** Phase 0 (English) comes first, so Phase 1 is written in English from the start. Both phases touch almost every file, so they run one after the other in this session, not in parallel sessions.

---

## Phase 0: translate the game to English

### Preparation
1. Check `git status` and the linked sessions. Do not start while another session has uncommitted work in the repo, because a repo-wide rename would clash with it.
2. Write a glossary in the shared notes folder. Every translator uses it.

### Glossary: in-game terms
| Portuguese | English |
|---|---|
| Companhia | Company |
| Bagagem | Stash |
| Mercado | Market |
| Taverna | Tavern |
| PA | AP |
| Iniciativa | Initiative |
| Determinação | Resolve |
| Defesa | Defense |
| Def. à distância | Ranged Def. |
| Firme / Abalado / Fugindo | Steady / Shaken / Fleeing |
| Parede de escudos | Shield Wall |
| Grito de guerra | War Cry |
| ouro | gold |
| Saque | Loot |

### Glossary: internal ids (renamed too, with a save migration)
| Kind | Old → new |
|---|---|
| Classes | espadachim→swordsman, lanceiro→spearman, arqueiro→archer, saqueador→raider, atirador→raider_archer, chefe→raider_chief |
| Races | humano→human, anao→dwarf, elfo→elf, centauro→centaur, alado→winged |
| Weapons | espada→sword, espada_larga→broadsword, lanca→spear, lanca_guerra→war_spear, machado→axe, machado_guerra→war_axe, arco→bow, arco_longo→longbow, espadao→greatsword |
| Armor | gibao→gambeson, couro→leather_armor, cota→chainmail, placas→plate_armor, capuz→hood, elmo→helmet, elmo_fechado→closed_helmet, escudo→wooden_shield, escudo_reforcado→reinforced_shield |
| Other | traits, talents, injuries, morale and terrain/obstacle kinds (grama→grass, estrada→road, …) get English ids the same way |

### Glossary: names, flags and files
- **Names.** Fantasy names become English-flavored (Gualtério→Walter, Hildebrando→Hildebrand). Epithets are translated (Barba-de-Ferro→Ironbeard, o Ruivo→the Red).
- **Town names** are adapted in the same spirit.
- **Command-line flags** become English: `--vitrine`→`--showcase`, `--open-menu=companhia`→`--open-menu=company`, and so on. The `user://saves_teste` folder keeps its name, because other sessions rely on it.
- **Art files** are renamed to the new ids: `assets/units/dwarf_swordsman.png` and `dwarf_swordsman_idle.png`, plus the matching `art_source/` names and `.import` files.

### Work
1. **Data.** Translate `scripts/data/game_data.gd` (ids, names, descriptions) and add `GameData.LEGACY_IDS := {old: new}` for every renamed id.
2. **Save v6** (`scripts/data/save_system.gd`). Set `SAVE_VERSION` to 6 and keep `MIN_SAVE_VERSION` at 1.
   - On load, map every id through `LEGACY_IDS`: class, race, gear, talents, injuries, stash, market, town recruits, enemy party and favored race.
   - `Combatant.from_dict` already holds the v1/v3 migrations. The id mapping runs before them.
3. **The rest of the code.** Translate every `.gd` in `scripts/` (UI text, tooltips, logs, comments) and the `.tscn` texts.
4. **Tests, README and tools.** Translate `tests/`, `tools/` and the README.
   - The 25 scripts are about 9,500 lines, plus the README at 370 lines. That is too much for one pass.
   - So split the files across 3 or 4 subagents, each with the glossary. Then I review the result for consistent terms.
5. **Leftovers.** Grep for Portuguese: accents, and words like ` não `, ` de `, `ção`. Only `LEGACY_IDS` and the old-save branches may still contain it.

### Phase 0 done when
- All three test scenes pass.
- An old Portuguese-id save (a test fixture) loads with the right class, gear and stash.
- A game screenshot shows English UI.

---

## Phase 1: 7 slots and sex (written in English)

### Data model (`scripts/data/combatant.gd`)
- Replace `weapon_id/body_id/head_id/shield_id` with `var equipment := {}` (slot → item id) and add `var sex := "m"`.
- `gear(slot)` and a public `set_gear(slot, id)` read and write it.
- No aliases for the old field names. `BattleUnit.data` is typed, so any leftover becomes a parse error instead of a hidden bug.
- Accessors keep the rule code almost unchanged:
  - `weapon()` and `is_two_handed()` read `right_hand`;
  - `has_shield()` and `shield_defense()` read `left_hand`;
  - `can_fly()` reads `chest`;
  - `total_armor()` sums armor over all slots plus natural armor;
  - `gear_weight()` sums weight over all slots except `right_hand`.
- New: `gear_bonus(stat)`, `current_resolve()` and `gear_signature()`. `current_initiative()` adds the gear bonus.

### Slots (`scripts/data/game_data.gd`)
- `GEAR_SLOTS = ["right_hand","left_hand","head","chest","legs","feet","accessory"]`.
- `SLOT_NAMES` is Right hand, Left hand, Head, Chest, Legs, Feet, Accessory.
- `ARMORS` slot values change: `body`→`chest`, `shield`→`left_hand`. `item_slot()` returns `right_hand` for weapons.
- `CLASSES` gear keys become slot ids, so `create()` is a loop over `GEAR_SLOTS`.
- The two-handed rules stay as they are today: equipping one sends the left-hand item to the stash, and left-hand items are blocked while it is equipped.
- `ITEM_DROP_CHANCE` is per slot. The market sorts by `GEAR_SLOTS` order.

### New items (numbers tunable)
| id | slot | armor | weight | bonus | price |
|---|---|---|---|---|---|
| wool_trousers | legs | 0 | 0 | — | 15 (basic) |
| leather_leggings | legs | 1 | 1 | — | 90 |
| mail_chausses | legs | 2 | 5 | — | 280 |
| leather_boots | feet | 0 | 0 | — | 20 (basic) |
| hobnailed_boots | feet | 1 | 2 | — | 130 |
| bone_amulet | accessory | — | 0 | Resolve +10 | 110 |
| silver_ring | accessory | — | 0 | Initiative +10 | 150 |
| bronze_medallion | accessory | — | 0 | Resolve +15, Initiative +5 | 300 |

- **Basic items** are left out of the market and loot. Every class starts with wool trousers and leather boots. These add 0 armor and 0 weight, so class initiative numbers don't change.
- **The raider chief** starts with a bone amulet. His class resolve drops from 60 to 50, so his effective resolve stays 60.
- **Upgrades** for strong bandit groups: trousers→leggings, boots→hobnailed, amulet→medallion.
- **Accessory bonuses** live in an item field `"bonus": {stat: n}`. They apply only through `current_initiative()` and `current_resolve()`. Battle morale checks (`battle.gd`, around 762/797/827) switch to `current_resolve()`.
- **Flight** still checks chest weight only.
### Body types: which slots a unit has
Slot sets depend on the body, not on a special case per race. That gets the data ready for pets and beasts now, without adding any creature yet.

- **The table.** `GameData.BODY_TYPES` lists the slots each body type has:
  - `humanoid`: all 7 slots;
  - `centaur`: right_hand, left_hand, head, chest, accessory. There are no legs or feet; a horse-half barding slot can come later;
  - `quadruped`: head, chest, accessory, for wardogs and wolves later.
- **Who uses which.** Each race (and later each creature) has a `"body_type"`, `humanoid` by default. Centaurs use `centaur`.
- **What fits.** Items get an optional `"fits": [...]`, `["humanoid","centaur"]` by default. Dog barding or a spiked collar won't fit a human, and a human cuirass won't fit a dog.
- **The checks.** `can_equip` and `equip_block_reason` check two things: the slot exists for the unit's body type, and the item fits that body type.
- **Natural weapons.** A body type without `right_hand` attacks with a natural weapon from its race or creature entry (bite, claws). In Phase 1 there's only a hook: `weapon()` falls back to `race(...)["natural_weapon"]`. The beasts themselves come with milestone 8 (factions and monsters) and the pets feature.

### Sex
- `create()` rolls `sex` with `GameData.FEMALE_CHANCE := 0.4`. This one change covers recruits, enemies, the starting company and the main menu.
- Female name lists are global and per race, with a fallback to the global lists.
- Titles: in English most are neutral. Add an optional `title_f` only where needed: Swordsman→Swordswoman, Spearman→Spearwoman.
- `sex` is added to `SAVE_FIELDS`. Any other value loads as "m".
- Minimal code-drawn difference: a `LONG_HAIR` layer at the nape, drawn under head gear. Hoods cover it.

### Save v7
- `to_dict` writes a `"gear"` dictionary with the 7 slots.
- `from_dict` reads `"gear"`, or maps the old fields (weapon_id→right_hand, body_id→chest, head_id→head, shield_id→left_hand).
- The existing v1/v3 branches run only when there is no `"gear"`.
- The new step gives old saves the class's legs, feet and accessory. It adds their weight back to base initiative and subtracts their bonus from the base stat, so `current_*` values stay the same.
- Every slot is validated: the item must belong to the slot and the race must allow it. A two-handed weapon clears the left hand.

### Code-drawn art (`scripts/art/pixel_art.gd`)
- The cache key uses race, class, sex, team, hair and `gear_signature()`. `world_hud.gd` uses the same signature.
- New 16x20 layers: `LEG_SPRITES` (leggings, mail), `FEET_SPRITES` (hobnailed) and `ACCESSORY_SPRITES` (a gold pendant pixel for the amulet and medallion).
- An empty legs or feet slot shows skin. Centaurs are skipped.
- New item icons for legs, feet and accessory.
- The ready-made dwarf PNG stays for now.

### UI
- The Company screen lists 7 slots as compact one-line rows with 24 px icons, so they fit the panel.
- The "Remove" button shows on every slot except the right hand, and each button is named by its slot.

### Phase 1 done when
- **Updated tests.** Existing tests switch to `gear`/`set_gear` and `left_hand`. Fixtures for old saves get a `_legacy()` helper.
- **New tests:**
  - armor and weight with the new items;
  - the ring's initiative bonus and the amulet's resolve bonus in a morale check;
  - centaurs refuse legs and feet (through their body type);
  - an item whose `fits` leaves out a body type is refused;
  - two-handed weapons clear the left hand;
  - v6→v7 migration keeps `current_initiative()` and `current_resolve()`;
  - both sexes appear for every race and for enemies, with female names and titles;
  - sex survives a save;
  - the female sprite differs from the male;
  - every item has an icon;
  - basic items never show in the market;
  - the Company screen shows all 7 slots.
- **Manual check.** All three test scenes pass. Company screen screenshot taken with `--save-dir=user://saves_teste` and `--showcase`.
- **README.** Sections updated for Equipment, item tables, Loot, Races, Saving and Next steps.

---

## Phase 2 (sketch): layered characters from PNG art
**Done on 2026-12-08** (without the 7 slots of Phase 1): see the README, *Figures*, and `docs/todo.md`. The sketch
below is kept as it was written.

- **Body templates.** One 48x48 grid per body template: "medium" for human, elf and winged; "short" for dwarf; the centaur on its own; later one per four-legged creature (dog, wolf). Clothing and armor art is made per template, not per race.
- **Weapons and shields** are separate sprites, placed by hand anchor points for each template. PixelLab has no weapon or shield slot.
- **Rendering.** `PixelArt.unit_texture` stacks the layers in slot order when the base and every equipped item have art. If anything is missing, it falls back to the whole code-drawn character. The enemy blue→red recolor and the feet-origin conventions stay.
- **Breathing** is done by the game: the upper body moves 1 px on some frames. That way it works with any gear, and no layer needs its own animation.
- **Finding art.** Art is found by file name, with no table. A `tools/` script and a test check list, for each template, which bases (race × sex) and items are still missing. That list says where to spend credits next, starting with the starting gear of the common classes.
- **Transition.** The old `UNIT_ART` whole-figure PNG path is removed once the paper doll exists.

## Phase 3 (sketch): PixelLab art pilot (needs a paid plan, tier 1+)
- **Bare base.** `create_character_state(paperdoll_base=true)` on the 48 px dwarf costs 10 generations. It gives a bare base, and the dwarf's outfit comes back as separate items.
- **New items.** `character_equipment make_item` costs about 6 generations per item. Items are made on one base and don't carry over to another body shape.
- **Battle tiles.** Ground and obstacles move to 32 px at 2x. The cell stays 64 px on screen, so the grid logic doesn't change.
- **Check** the result in a real battle screenshot.

## Getting the most from the subscription month
The user will pay for PixelLab for at least a month. PixelLab becomes the main and probably only art tool. Every humanoid unit changes its look with its gear: player mercenaries, allies and enemies (raiders now; later orcs, goblins and undead).

**Before the month starts, finish Phases 0 to 2.** They are pure code and cost no credits, so none of the paid month is spent waiting on code. During the month, the missing-art list drives what gets made next:
1. **Pilot.** Dwarf paperdoll base and its taken-apart items, plus a human base, both sexes. Confirm the look in a battle before scaling up.
2. **Bases** for the rest: elf, winged, centaur (centaur probably needs PixelLab's pro mode), both sexes.
3. **Starting gear** of the player classes and the raiders:
   - wool trousers and leather boots;
   - gambeson, leather armor and chainmail;
   - hood, helmet and closed helmet.
4. **Weapons and shields** as separate sprites, then the better gear (plate, reinforced shield, leggings, hobnailed boots, accessories).
5. **Battle tiles and obstacles** at 32 px.

Pixel Engine stays in `.mcp.json` until the user says to remove it.

## Status
- 2026-12-07: Phase 0 (English) is done. Code, UI, tests and README are in English.
  - Save v6 translates old Portuguese ids on load (`GameData.LEGACY_IDS`).
  - The term list is in `docs/english_glossary.md`.
- Next: Phase 1 (7 slots and sex), then Phase 2 (paper-doll renderer), then Phase 3 (PixelLab art).
- 2026-12-09: Phase 1 is planned again as step 8 of `docs/todo.md` (8a to 8d). Men and women and the paper doll
  (Phase 2) came first, so the Phase 1 notes above are partly out of date: the save versions, the code-drawn
  layers and the sex roll no longer apply. Follow the step 8 plan.
