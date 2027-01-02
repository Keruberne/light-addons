# Light addons: how to work on them

Ten addons for World of Warcraft: Forever (Horde, English client): Pathlight, Lootlight, Professionlight, Talentlight, Encounterlight, Combolight, An'she UI (folder AnsheUI), Friendlight, Threatlight, Baglight. This repository is public: no names of people, characters or places from the owner's life in code, tests, comments or commits.

## Start
0. New work is on the branch `test`, released work on `main`: `git checkout test` before anything else.
0. The to-do list and what was agreed are in the owner's project, doc `claude/start-here.md`. Read only that one; `claude/handover.md` is the long history, to be searched.
1. `bash dev/setup.sh` lays out `/home/claude/build`, where the work is done. Polestar goes to `/home/claude/src/polestar` (setup says how).
2. Edit there. Never edit data files by hand when a script builds them.
3. Raise the version in the `.toc`, in the code (`ns.VERSION`: Options.lua in Pathlight and Lootlight, UI.lua in the others) and in README.txt (all but Pathlight).
4. `bash publish.sh "what changed"` runs every test and pushes to `test`, which only the owner's own updater takes (`--admin` / `-Admin`). `bash release.sh yes` moves `main` up to `test`, and then everybody gets it: only when the owner has said so in his own words, never because tests are good. `bash release.sh` alone shows what would go out. The updaters (`update.sh` for Linux, `update.ps1` for Windows PowerShell 5.1 and newer) can run by themselves (`--auto` / `-Auto`). An'she UI is optional in them: asked once, `--anshe` / `--no-anshe`, and kept up to date where the folder is.
5. Tell the owner whether `/reload` is enough. A new file or a changed `.toc` list needs a restart of the game.

## The game client
- Interface 16001, the modern API, Lua 5.1.
- Secret values: in fights (health and mana always) the game gives values that may only be passed on: `SetText`, `SetFormattedText`, `SetAlpha`, curves. No `if v`, no comparing, no joining. Use `ns.readable()` first. Names, GUIDs and spells of enemies can be secret too.
- Characters have surnames; shared data is keyed name-realm-surname. `*DB` is per character, `*Account` is shared.
- World x is north and y is west. `NS.F[map]` = continent, left, right, top, bottom.
- `ns.Menu` in Menu.lua is the same file in all ten and is loaded first.
- `GetItemCount(id, true)` counts the bank too.
- Plates: AnsheUI dresses the game's own (`plate.UnitFrame.HealthBarsContainer.healthBar`), it never replaces them. The threat of the player on a plate is mostly not secret; loss of control always is: hand the duration object on.
- Notes.lua in Pathlight and Lootlight is the notebook: what the game shows that our data lacks (PathlightNotes, LootlightNotes). Its head is the same in both (notes_test.py). To use it: the owner sends the saved files, or pastes "Copy notes". Check a note before it goes into the data.
- Plates.lua is the same file in Threatlight and AnsheUI (threat_test.py checks it); where both are, Threatlight does the plates.
- Auras (dots, buffs) of others can't be read in a fight. The game's own container shows them: `CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")`, see `row` in AnsheUI/Bars.lua. Call `UpdateAllAuras` when the target changes.
- Also in Menu.lua: `ns.Tabs` (pages in an options window), `ns.Ring` and `ns.Bell` (a sound of the game, chosen and tested in the options; kept in `db.bells`). Lines too long for an options window are made smaller by themselves (`fit`).
- Help windows: `ns.HELP` in each addon, drawn by `ns.ShowHelp` in Menu.lua; a "?" comes by itself on every window whose name ends in Options.
- Baglight's items are the game's own buttons: never write a field on one (taint, and then nothing can be used in a fight); keep what you know in tables. It follows the game's bag windows, which stand out of sight.
- Rare.lua in Pathlight asks only on events (name plate, mouse, target, the game's own marks), never in a loop.
- Whether a hidden number is above a limit: a curve of steps (`UnitPowerPercent(unit, type, false, curve)`) gives 1 or 0, also hidden, straight into `SetAlpha`: `mana` in Combolight/UI.lua.
- A number that may be secret can still be shown: a status bar from n-1 to n lights up by itself (Combolight). The game's own interface code: https://github.com/Gethe/wow-ui-source, branch `forever`.

## What builds what
| Script | Makes |
|---|---|
| convert.py (with dungeons, caves, gather, hunts, spread, walk) | Pathlight/Routes.lua and Walk.lua |
| ways.py (4 minutes, needs Walk.lua) | Pathlight/Ways.lua: the real way to each pass. The arrow only bends round mountains (`approach` in Travel.lua); in open land it points straight, as the owner dodges enemies himself |
| ground.py (`all` and then `all fastest`, about 25 minutes each, then `lua` joins them: a way only the second finds counts as slow) | Pathlight/Ground.lua: where one can walk, in cells of 32 yards. `hill` in Travel.lua works out the way to a quest from it and points at the farthest place that can be walked to straight |
| tunnels.py (1 minute, needs caves.json) | Pathlight/Caves.lua: the ways inside caves, as a tree from each mouth. `tunnel` in Travel.lua follows it while `IsIndoors()`. Where the router finds only a way over the roof, `BACK` walks it from within; `DOOR` is the portal of a dungeon |
| faces.py (needs classic-db) | Pathlight/Faces.lua: who looks like what, for the button |
| roam.py (needs classic-db, as drops.py) | Pathlight/Roam.lua: strong named enemies and where they walk |
| inside.py, streets.py, stand.py, books.py | parts of Pathlight's Engine, Walk, Stand and Travel |
| keep.py (with food.py, and ally.py: what only recipes of the Alliance ask for) | Lootlight/Keep.lua |
| drops.py (says at its top what it needs: classic-db and pfQuest) | Lootlight/Drops.lua |
| recipes.py (needs classic-db) | Lootlight/Recipes.lua: what each material is used for. New recipes of Forever are added by hand in MORE |
| skins.py (needs classic-db) | the line SKINNED in Professionlight/UI.lua: who gives leather without being a beast |
| prof.py, made.py | Professionlight/Data.lua. Its last block, `ns.DishText`, was made from food.py by hand: keep it when prof.py is run again |
| live.py, talents.py, train.py | Talentlight |
| hybrid.py | nothing: works out the order of the druid's "bear and cat" plan, which stands in live.py |
| tank.py, with Encounterlight/source/*.txt | Encounterlight/Data.lua |
| arrow.py | Lootlight/arrow.tga |
| button.py | Pathlight/button.tga: the frame and signs of the button for people and items |
| icons.py (uses button.py and friend.py) | icon.tga of every addon, for the game's addon list |
| friend.py (uses button.py) | Friendlight/signs.tga |
| ansheart.py | the pictures in AnsheUI |
| guides.py (spellnames.py before it) | Talentlight/Guides.lua: how each class and plan fights, for the class journal. Every ability has one of few phrases (`SAY`), so that the Swedish stays small |
| sv/build.py, from sv/txt/*.txt | Svenska.lua in every addon |
| nav.py | Polestar's walking router, offline |

`dev/setup.sh` names the Polestar commit the data is from, `dev/data.txt` its time. Raise both when the data is built again: the updater's `--data` and the monthly check compare with them.

## Swedish
- The code thinks and writes English. `Menu.lua` translates on the way to the screen (`ns.T`), piece by piece, with `ns.SvText`. Use `ns.CreateFrame`, `ns.print`, `ns.AddLine`, `ns.TipText`, `ns.AddTwo` (the top of each file does the first two).
- A new or changed text needs its line in `sv/txt/<addon>.txt` (English, tab, Swedish; `%s` and `%d` as in the code, `{2}` to change the order; no colour codes), then `python3 sv/build.py`. Without it the text stays English.
- `bash sv/miss.sh` runs all tests and lists what has no Swedish. `python3 sv/way.py` does it for the notes of the starting zones. Names of quests, enemies, items and places stay English. Short, simple sentences: a child reads them.

## The voice
- `Pathlight_Voice` is an addon of its own on the branch `voice`, with nothing else on it: one `.ogg` a tip and `Index.lua`. The updaters fetch it only with `--voice` / `-Voice` or where the folder is already, and only when its version is higher.
- `python3 voice/make.py <folder> bella <section> ...` makes the missing sounds from the English tips (about 2.5 times as fast as they play). A changed tip needs a new sound: the name of the file is a hash of the text (`voiceKey` in Pathlight/UI.lua). Name ALL sections every time: sounds of others are removed. Raise the version in its `.toc`.
- So far: horde/troll/01-durotar horde/tauren/01-mulgore class/hunter/taming-the-beast-horde class/druid/bear-form. How names are said: `SAY` in make.py.

## Wishes that hold for everything
- It is an adventure game: help when it gets hard, and leave the rest to the player.
- Few, large updates: collect small things in the to-do list and build them together, unless something is broken.
- Light on the computer, no clutter, nothing that pops up without being wanted.
- Every feature can be turned off in Options. Menus and buttons, not commands. Windows can be locked.
- Distances in metres. Plain, short English on screen.
- Pathlight: no grey quests; dungeon and group quests off by default; no routes through enemies far above the player's level.
- Never buy, sell or delete without a click or an option for it.
- Look at a screenshot before guessing. Say what was only tried in the pretend game.
