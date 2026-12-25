# Working on Lâminas de Aluguel

The owner works on this project from more than one PC (work and home), sometimes with different Claude accounts.
**The home PC is the main one** (the owner, 2026-12-17; before that it was the work PC): it has Godot, Python and
PixelLab, and a real graphics card. No PC has a `GEMINI_API_KEY`, and none needs one: the owner paints all Gemini art by
hand (the owner, 2026-12-17). The work PC is the second one (no Python, a weak graphics card).
**The repository is the only shared memory**: everything needed to carry on must be in git and pushed.

## Starting a session

1. `git pull` first: the other PC may have pushed work.
2. Read the top of `docs/todo.md` (*Where things stand*): the step in progress, what is left of it, and the next one.
3. The README is the reference for the game as it is (controls, rules, files, tester options, tests).

## The workflow

- The plan is `docs/todo.md`, in numbered steps split into parts (7a, 7b...). Work one part at a time, in order,
  unless the owner says otherwise.
- A part is finished when:
  - all nine test suites pass (commands below), with tests added for what changed;
  - every new text the player sees goes through `tr()` (or `Loc.t()` in static code) and has its Brazilian
    Portuguese translation in `locale/pt_BR.po` (the translation test fails otherwise);
  - everything new the player sees and should understand (a stat, a term, a number, a mark, a button) has a
    tooltip: what it is, its number and where it comes from, and what changes it (step 21 of the todo, the
    owner's ask of 2026-12-10);
  - windows that changed still fit: `tools\window_shots.ps1 -Windows NAME -Shapes 16x9,1366x768` and look at
    the pictures, in both languages (the README's *Interface layout* has the rules);
  - the README describes it (controls, rules, Options, files, tester options, tests) and `docs/todo.md` has its
    entry under *Done*, its part crossed off, and *Where things stand* brought up to date;
- **then commit and push without asking** (the owner's standing instruction): the message starts with
  `Step 7c: ...` (or `Docs: ...`, `Art: ...`, `Build: ...`) and explains what changed and why, ending with the
  test results. Commit on `main`, as the history does.
- Work left half done at the end of a session: commit and push it anyway, and say in *Where things stand*
  exactly what is done and what is not, so the other PC can carry on.

## Tests

Run them one after another, never in parallel (they share the test save folder):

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

Each ends with `... TEST: PASSED (N checks)`.

**Run them through `tools\run_tests.ps1`** (all nine, or `-Suites factions_test,combat_test`): headless Godot often
does not quit after a script error and waits forever with no output, which looked like a stuck session again and again
(the owner, 2026-12-15). The runner gives each suite a time limit (`-TimeoutSec`, 420 by default), stops only the Godot it
started, prints the script errors and failed checks, and ends with one line per suite. Also:

- Never wait in silence: anything longer than a couple of minutes (the balance runs, all nine suites) runs in the
  background, and the owner hears in one line what is running and about how long it takes.
- Before a long run, check for another session's Godot (`Get-Process Godot*`): two runs of the tests at once share the
  save folder. Never stop a Godot you did not start.
- A balance run of `tools\balance_runs.ps1` takes about 30 seconds a battle: 3 seeds x 2 strengths x 6 factions is about
  20 minutes. Keep them small (`-Factions`, `-Strengths`) and say the expected time.

## Conventions

- Godot 4.7.2, GDScript, statically typed where it helps. Comments and docs in plain English; the game is in
  English and Brazilian Portuguese.
- A change to what a save holds bumps the save version (`SaveSystem`) and loads older saves; say which version
  in the *Done* entry.
- Test-only command-line options (`--open-menu=...`, `--hold-alt`...) are listed in the README, *Test options*.
- New pixel art follows the direction in `docs/world_art_prompts.md` (*Art direction*, step 10 of the todo).
- **Painted art comes from Gemini prompts** (the owner's rule, 2026-12-10): skill icons, portraits, the
  backgrounds of places (settlement, tavern, market, encounter and lair windows) and event pictures. Claude writes
  the prompts into `art_source/gemini/` (one file per set, like `skill_icons_prompts.md`: a shared style block,
  sheets of several pictures for small ones, where to save each file, what to attach to each prompt). **The owner
  paints them in Gemini by hand** and saves them in that folder (the owner, 2026-12-16: Claude driving Gemini through
  Claude in Chrome spent too much of the Claude limits; this way Claude works on other systems while the owner paints).
  **Claude does not paint through Claude in Chrome** any more, unless the owner asks for a given batch. The prompt file
  says, for each picture: its file name, the pictures to attach (an earlier sheet as the style, a reference), and the
  text to paste, ready as it is (the owner's Gemini: Helium, thinking on High). Claude cuts, shrinks and snaps them (`tools/snap_palette.gd --size=WxH`) and
  wires them into the game. Don't paint these with PixelLab or through `tools/gemini_image.ps1`. PixelLab stays
  only for the map's pixel art: tiles, map pieces and the battlefield's pieces (and Gemini is being tried for those too: the owner,
  2026-12-22, `art_source/gemini/map_pilot_prompts.md` and `world_map_1_prompts.md`; no new PixelLab pieces meanwhile); figures, their gear and their animations
  come from Gemini too (below, the owner, 2026-12-20).
- **The paint queue** (the owner, 2026-12-19: make the hand painting quicker, never at the cost of quality): the owner
  paints from `tools\paint_queue.ps1`, a window that shows the next picture, pastes its attachments and prompt into Gemini
  with one key (F9, since 2026-12-24), and files the downloads under their names, sorted all together and confirmed by the owner. **Every new prompt file must work in it**: name the file in
  `art_source/gemini/paint_queue.txt` (in painting order; take it out once its last picture is in), and above each
  picture's blockquote put `<!-- paint: art_source/gemini/<folder>/<name>.png | attach: <path>; <path> | prefix: Create
  an image, 16:9. | grid: 5x3 -->` (paths from the repository's root; `prefix` is anything the owner would otherwise
  type, the size first; `note` a word to the owner), and `<!-- paint-style: NAME -->` above a shared style's blockquote
  so "[the NAME above]" is filled in. The figure files written by `figures_12_prompts.ps1` need no markers. Check with
  `tools\paint_queue.ps1 -List` and `-Show NAME`. The owner paints several at once: each copied prompt starts with the
  picture's name (`armor/sheet_a`), which Gemini is asked to write as its reply's first line, and with more than one
  picture "in Gemini" the downloads it does not surely know wait for *Sort the downloads* (the known ones file themselves, 2026-12-25). It checks each picture's shape, size and flat background
  against its prompt, so **say them in the usual words**: `16:9` or `1:1`, `large, high-resolution`, `pure white background` (or magenta,
  or chroma green). Those that ask for `large, high-resolution` are offered first, since Gemini soon gives only small ones: ask it only of
  pictures that need it. **Hardly any do** (measured 2026-12-24): the small download (1024 square, 1344x756) holds the map's sheets (256 pixels
  across), the centaurs' gear, the animals' sheets, icon sheets and the 1080-wide strips with nothing lost. It is for sheets of people whose
  small faces must read (the orc man's body came as a smudge). After changing the tool run its `-SelfTest` and `tools\paint_queue_window_test.ps1`. Gemini can paint up to
  four pictures in one chat, but with the queue the owner paints one picture a chat, several chats at once (2026-12-19):
  no need for a four-in-one copy. Never fake or skip a painted layer to save pictures (the owner turned
  down hair copied by code: Gemini's hair moves with each frame).
- **Weapons from Gemini** (the owner, 2026-12-17): the pictures the figures hold and the market shows (one upright picture
  per weapon) are painted in Gemini by the owner, sheets of a dozen on chroma green, from
  `art_source/gemini/weapons_prompts.md`, and cut by `tools/cut_weapon_sheet.gd`; no more PixelLab weapon objects.
- **Figures, gear and animations from Gemini** (the owner, 2026-12-20, after the pilot of
  `art_source/gemini/gemini_figures_pilot_prompts.md`: Gemini's chainmail and helmet sat beside PixelLab's as well as its
  own, and its ant came clean with no PixelLab start). **No more PixelLab for figures or gear**: no first sprites, no
  paper-doll layers, no animations. All painted by the owner from Claude's prompts, as the painted art above:
  - **Beasts and monsters** (whole figures with nothing to swap): no first sprite; Gemini designs the creature straight
    into its animation sheet from its line in the creatures' design sheet, an existing beast's sheet attached for the
    pixel art only. **New ones in 12-frame clips** (the owner, 2026-12-20, the people's idea): two sheets of 6 by 4 on
    white, two clips each read like a book, A the idle and the move, B the attack and the death (the hit is cut from the
    death's first frames and back); the gold ant is the first. The older looks keep their 30-frame sheets (6 by 5: idle,
    walk, run, attack, two flinches and a death, `art_source/gemini/beast_sprites_prompts.md`), cut by
    `tools/cut_beast_sheet.gd`, which learns the 12-frame layout with the ant. Gemini also paints **variations** (new
    looks of a beast) from a kept sheet. **A new creature's attachments** (2026-12-21, the ant soldier and queen came out
    as the worker twice): never attach a kindred creature's sheet, even "for the pixel art only" (Gemini copies its body
    and poses); attach an unrelated beast's for the style, and for a creature unlike any painted yet, paint a **design
    still** first (one big picture), which the sheets then attach.
  - **Paper-doll gear**: each piece's still layer is painted over the peoples' mannequins, **seven peoples a picture**
    (the owner, 2026-12-20): one piece worn by the six men (with the skeleton and the draugr when they wear it), then by
    the six women with the men's picture attached, so it looks the same on everyone; the same peoples in their own
    clothes are attached for the style. **The women's must follow each woman's body** (the owner, twice: 2026-12-21 and 22): run
    `gear_layers.gd -- fit` and look at the picture before cutting; what is too wide or boxy goes to `first_women/` and back in the
    queue with its fault said in `REPAINT`. `tools/gear_layers.gd` makes the sheets, writes the prompts from
    `art_source/gemini/gear_layers/pieces.md` (a new piece gets its description there) and cuts each picture into
    `top-<item>`, `bottoms-`, `shoes-` or `head-<item>`, fitted to the idle, walk and hit. One figure alone is cut by
    `tools/cut_still_layer.gd` (the pilot's way). Then the piece goes on the set's action sheets (below); until it
    does, those clips keep its recoloured stand-in.
    **Paint a piece only on those who can wear it** (the owner, 2026-12-22, `GameData.fits_race`): orcs and goblins wear only their
    own make and nobody else wears theirs; the undead's armor (but the grave wrappings and cap) fits the free peoples too. The
    same for the action sheets and for the catching up on the new bodies. The orcs' and goblins' pieces go on sheets of that
    people alone, several pieces a picture, once their new bodies are in (not tried yet: begin with one).
  - **People's bodies**: the sets made keep PixelLab's bare body and its idle, walk and hit. A new people's bare body,
    and its idle, walk and hit, are Gemini's too (not tried yet: begin with a pilot, as the gear's).
  - **Attacks and deaths** (step 25), a layer at a time: the set's bare actions sheet, then "the same sheet with only X
    added" for each worn layer, weapon and shield (`art_source/gemini/figures_prompts.md`, baked by
    `tools/import_figure_actions.gd`). **From the elf woman's sheet 4 on, the layers are painted over the mannequin** (the
    owner, 2026-12-18): once a bare sheet is in, Claude (or the owner, by the paint queue's *Make the mannequin* button) turns it into `actions_mannequin.png` (`tools/make_mannequin.gd`,
    a flat green figure) and every layer attaches that instead; the bake sees the green and cuts each thing by its
    colour, far cleaner. A green thing (an elven cloak) would need a mannequin of another key colour. **Hair goes over a dressed mannequin** (2026-12-24: Gemini refused hair alone on an undressed one lying down, as "unsafe"): paint the
    clothes first, then `tools/dress_mannequin.py FOLDER` makes `actions_mannequin_dressed.png` from them, green too, and `DRESSED = $true` on the sheet in `figures_12_prompts.ps1` attaches it. Call the figure a "costume dummy", never a body. **Where the figure lies down, hair goes on a wig stand** (the same evening: the green coat read as none and Gemini refused again): `dress_mannequin.py --stand FOLDER` (head, arms, a quilted top, no legs) and `--stand-refs SET`, `STAND = $true` on the sheet, and the prompt speaks of a wig.
- **A shield turns with the arm** (the owner, 2026-12-25, of five painted over the flat dummy: "doesn't look natural in the animation, just pasted there"): never attach
  its front-on market picture to an action sheet, but `refs/<shield>_held.png` (`tools/shield_views.py`), and give the sheet its `VIEWS`: which side of the board is seen
  in each frame (`$SHIELD_RULES` in `figures_12_prompts.ps1`).
- **Corrections carry forward** (the owner, 2026-12-18: "keep our corrections throughout our generations, so we keep
  improving"): whatever a painted sheet teaches (a blade cut at the cell's top, a sweep shown flat-on that would slap
  with its flat, a blade tipping back after the blow started) goes into the **shared text** of its prompt generator, not
  only into that sheet's repair: `$WEAPON_RULES` and `$GRID` in `art_source/gemini/figures_12_prompts.ps1`, so every
  later sheet, and every later set, is written with it. For **icons and small scenes on a sheet** (skills, actions,
  items, supplies) the shared text is `art_source/gemini/icon_lessons.md` (2026-12-20: no headless bodies, no floating
  parts, no light ground filling a cell, say which way a body faces, no drawn sun discs, repeat a creature's design):
  read it before writing such a prompt and add what each new sheet teaches.
- **Every Gemini prompt is extremely fleshed out** (the owner's rule, 2026-12-11), for every picture of every set
  (events, places, portraits, icons, anything painted): **the art must be splendid, creative, unique and
  detailed, and every picture as unlike every other as it can be.** A short prompt gets Gemini's average picture,
  the same one each time; only detail makes a picture its own. So never "a pale figure", "a grey shape", "a
  merchant", "a tavern": write a full paragraph or more that names
  - the main subject, where it stands in the frame and what it is doing at that moment;
  - its size and silhouette, its face and expression, its skin, hair or material, its clothes and their wear;
  - the one object or detail that belongs to it alone and makes the picture memorable;
  - the people around it: who they are, what each does, how they react;
  - the place: the ground, the weather, the time of day, the light and where it falls, the colours;
  - what it must **not** look like, when Gemini is likely to drift (a creature like another, a cliché);
  and look at it against the other prompts of the set: if two could be swapped, rewrite one.
  **Creatures and monsters must look nothing alike**: each has a line in
  the design sheet of `art_source/gemini/event_pictures_prompts.md` (*The creatures*), with its own silhouette,
  size, skin, colours and object, and a *must not look like* list; a new creature gets its line there first,
  unlike every other. Gemini otherwise paints every spirit as the same gaunt grey ghoul.
- **Other peoples in the pictures, now and then** (the owner, 2026-12-24: the art "usually only have humans appear"; "it helps with immersion if every now and then other races
  show up"): events, places, icons, portraits. Where it suits the scene, somebody in it is a dwarf, an elf, a centaur or one of the winged, **and often more than one people at once** (the owner, the same day, after seeing the first: they "really do flesh the world out";
  "I see no problem seeing a few dwarves, elves or whatever here and there"): a few dwarves at a table, an elf and a winged man in a crowd. A crowd, a market, a tavern, a camp or the company on the march has two or three peoples in it as a matter of course. **No quota** still: a scene
  of two or three people, or one that is about somebody, stays as it is, and nobody stands in a row of one of each. **How many of whom is Claude's to judge, scene by scene** (the owner, the same day: "more or less of a given people, or only a given people, feel free to do so"): an
  all-dwarf hall, a camp of centaurs alone, a village with nobody but humans. Always
  with their people's line from *The peoples* in `art_source/gemini/event_pictures_prompts.md` (the winged have a **hawk's head**; "a winged man" alone came out as a gargoyle), and `art_source/gemini/peoples/winged.png` or `centaurs.png` attached.
- **Every monster its own kit** (the owner, 2026-12-21): a stronger monster of a kind never does the weaker one's actions
  with bigger numbers. Every beast has three actions no other monster has (besides its plain blow), one to three
  passives (at least one its own), and a role of its own within its kind; the armed peoples (undead, orcs, goblins) one
  signature action and one passive of their own on top of their gear, their leaders full kits. Toughness is a number,
  not a passive.
  A new monster gets its kit in `docs/monster_kits.md` first, with the answer the player can find to each mechanic.
- **At least three kinds in every group, more if possible** (the owner, 2026-12-25: "much like we have the wolf, warg and direwolf"; "a general rule for most things"): a new group of enemies, beasts and monsters included, comes with three kinds from the first day, each its own creature with its own role,
  actions, passives and answer (*Every monster its own kit*, above), not one kind and its leader. The exceptions have a reason: the lore, or a one-of-a-kind boss or creature. The same thinking goes for most things made in sets: three or more, truly different.
- **Almost everything can be fought again** (the owner, 2026-12-25: "for the loot, for crafting at some point"): a boss's story and its unique treasure come once, with the first one beaten, whenever that is; the monster itself returns after some months, as hard, and leaves stuff that can be won again. Only what cannot come back by
  its own nature (Koschei) is fought once. `docs/chudo_yudo.md`, *The monster returns, its story does not*.
- **And looks as well** (the same day): at least three for each kind of beast or monster (a kit's `"art"`), each with a silhouette, a mark or a dress of its own and not only another colour, and a name of its own (`GameData.BEAST_LOOK_NAMES`); bodies, faces, hair and gear do it for the armed peoples. `factions_test`
  counts both; the older kinds still short of looks are in its `OWED_LOOKS`, and come off it as they get theirs.
- **A battle must play the same on every PC** (step 40c, `docs/coop.md`): no dice but the battle's own (`Battle.rng`); nothing in a rule that
  depends on frames, on what is drawn, on an option, or on a **name or any translated text** (each PC has its own language; use
  `Battle.number_of`). Whatever moves, hides or fells a fighter calls `settle_fog()` right after. A new thing the player can do in battle is a kind of
  `BattleOrder`. `coop_test` plays battles again and says where they come apart. After changing how a battle takes orders, or `scripts/net/`, run
  `tools\net_try.ps1` too (two games playing together on this PC, about a minute; only this PC can reach them).
- **A button that changes the campaign** is marked with `UIStyle.deed(button)`, last, after its text, tooltip and wiring (step 40e): it is the captain's
  alone, greyed out for a friend on another PC. If a friend may press it (step 40f), it asks through `Requests.ask(kind, values)`, with its kind in
  `Requests.GEAR` or `TRADE` and in `carry_out`, and `deed(button, kind, fighter)` marks it. `coop_test` presses the buttons of every window as such a friend, and fails if anything
  changes. Nothing may save the campaign without asking `Game.can_save()`: the friend's PC would write the captain's over their own.
- **Stage and commit only your own files** (`git add PATH`, never `git add -A` or `git commit -a`), and look at
  `git diff --cached --stat` before committing: another session may be working in the same folder, and a plain
  `git commit` takes whatever it has staged.

## Per-machine setup (not in git)

- **Godot**: put `Godot_v4.7.2-stable_win64.exe` and `..._console.exe` in `tools/godot/` (see the README).
- **The negotiator's AI** (step 28d, optional): `tools\get_negotiator_ai.ps1` puts the NobodyWho plugin in
  `addons/nobodywho/` (145 MB, not in git; then `--import`); the model (2.5 GB) downloads from the game's Options. Without
  them the game and the nine suites run as before. Set up on the home PC 2026-12-17.
- **Gemini**: nothing to set up. The owner paints by hand in Gemini; `tools/gemini_image.ps1` (which would need a
  `GEMINI_API_KEY`) is not used. A desktop shortcut "Paint queue" opens the paint queue: target `powershell.exe -NoProfile
  -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "<repo>\tools\paint_queue.ps1"`, start in the repo. Made on the
  home PC 2026-12-19.
- **PixelLab** (art, only the map's tiles and pieces since 2026-12-20): its MCP server has to be connected in that PC's
  Claude app; the art sources and prompts are in `art_source/` and `art_source/pixellab/variants.md`.
- The work PC has no Python: edit files with the editor tools or PowerShell, not Python scripts.
- **A second Claude account** (both PCs): a second instance of the Claude desktop app, open beside the first, from
  `tools\launch_claude_second.ps1`, after https://chadtimbl.in/writings/files/multi-account-claude-setup-guide.md
  (its Windows appendix). The app is the Microsoft Store (MSIX) install, so the script starts it through its alias
  `%LOCALAPPDATA%\Microsoft\WindowsApps\claude-desktop.exe` (running `app\Claude.exe` from WindowsApps is refused,
  "Access denied"), with its own profile (`--user-data-dir=%APPDATA%\Claude-Second`) and its own `LOCALAPPDATA`
  (`%USERPROFILE%\.claude-second-localappdata`), otherwise the app's single-instance lock in
  `%LOCALAPPDATA%\Claude-Data` hands it to the first instance and nothing opens. A desktop shortcut "Claude Second"
  runs it: target `powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "<repo>\tools\launch_claude_second.ps1"`.
  Sign in to the second account in that window once. `~\.claude` (Claude Code settings, history) is shared by both;
  MCP servers such as PixelLab are per account and must be connected again in the second one. Set up on the home PC
  2026-12-17.
  **A third account** (or more): the same script with `-Name Third`, which gives it its own `Claude-Third` profile and
  `.claude-third-localappdata`. Its desktop shortcut "Claude Third" is the second's target with ` -Name Third` at the
  end. Set up on the home PC 2026-12-23.
