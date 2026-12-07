# English translation glossary (Phase 0, 2026-12-07)

The whole project moves to English: in-game text, comments, doc comments (##), prints, test messages, README.
Code identifiers were already English and stay. Internal string ids are renamed (table below); old saves are
migrated through `GameData.LEGACY_IDS` (old → new). Old Portuguese ids may appear ONLY in LEGACY_IDS and in
old-save fixtures inside tests.

## Rules for translators
- Do not change logic, numbers, signal names, node names, file paths (except the renamed art files), or code identifiers.
- Translate every string literal shown to players, every comment and doc comment, print/push_error text.
- Replace every Portuguese id literal by its English id from the tables (e.g. `"espadachim"` → `"swordsman"`,
  `Game.open_menu == "mercado"` → `"market"`).
- Keep `user://saves_teste` as is (other sessions rely on it).
- Natural, short English UI text. American spelling ("armor", "color", "defense").
- Titles: race adjective goes BEFORE the class: "Dwarf Swordsman", "Elf Archer" (Portuguese had it after).

## Ids
| Kind | Old → new |
|---|---|
| Classes | espadachim→swordsman, lanceiro→spearman, arqueiro→archer, saqueador→raider, atirador→raider_archer, chefe→raider_chief |
| Races | humano→human, anao→dwarf, elfo→elf, centauro→centaur, alado→winged |
| Weapons (id = sprite) | espada→sword, espada_larga→broadsword, lanca→spear, lanca_guerra→war_spear, machado→axe, machado_guerra→war_axe, arco→bow, arco_longo→longbow, espadao→greatsword |
| Armor | gibao→gambeson, couro→leather_armor, cota→chainmail, placas→plate_armor, capuz→hood, elmo→helmet, elmo_fechado→closed_helmet, escudo→wooden_shield, escudo_reforcado→reinforced_shield |
| Looks | capuz→hood, elmo→helmet, elmo_fechado→closed_helmet, madeira→wooden, reforcado→reinforced (mask, plume unchanged) |
| Injuries | costelas→broken_ribs, braco→wounded_arm, perna→wounded_leg, concussao→concussion, olho→swollen_eye |
| Traits | versatil→versatile, couro_grosso→thick_skin, filho_do_bosque→forest_born, galope→gallop, voo→flight |
| Talents | robusto→sturdy, aprendiz→quick_learner, costas_largas→broad_back, pes_ligeiros→fleet_footed, escudeiro→shieldbearer, tiro_por_cima→arcing_shot, destemido→fearless, sentinela→sentinel, olho_de_aguia→eagle_eye, forca_bruta→brute_force, executor→executioner, grito_de_guerra→war_cry |
| Battle map kinds | campo→field, floresta→forest, colinas→hills |
| Ground | grama→grass, flores→flowers, estrada→road |
| Obstacles | arvore→tree, pedra→rock |
| --open-menu values | pausa→pause, salvar→save, carregar→load, companhia→company, mercado→market, recuar→retreat |
| Battle abilities | parede→shield_wall, grito→war_cry |
| Flags | --vitrine→--showcase (all others already English) |
| Art files | assets/units/anao_espadachim*.png → dwarf_swordsman*.png |

## Terms
Companhia→Company · Bagagem→Stash · Mercado→Market · Taverna→Tavern · Estalagem→Inn · Cidade→Town ·
Contrato→Contract · Bando→Warband · Saque→Loot · ouro→gold · PA→AP · Vida→Health · Ataque→Attack ·
Pontaria→Aim · Defesa→Defense · Def. à distância→Ranged Def. · Iniciativa→Initiative · Determinação→Resolve ·
Armadura→Armor · Peso→Weight · Dano→Damage · Alcance→Range · duas mãos→two-handed · Moral→Morale ·
Firme/Abalado/Fugindo→Steady/Shaken/Fleeing · Parede de escudos→Shield Wall · Grito de guerra→War Cry ·
Ataque livre→Free attack · Ferimento→Injury · Ferido→Wounded · Nível→Level · Talento→Talent · Traço→Trait ·
Equipar→Equip · Tirar→Remove · Vender→Sell · Comprar→Buy · Recrutar/Contratar→Hire · Salário→Wage ·
Recuar→Retreat · Vitória→Victory · Derrota→Defeat · Turno→Turn · Rodada→Round · Esperar→Wait ·
Fim do turno→End turn · Acampar→Camp · Salvar/Carregar→Save/Load · Espaço de save→Save slot ·
Mapa-mundo→World map · Batalha→Battle · Casa (do grid)→Tile · Raça→Race · Ofício/Classe→Class
