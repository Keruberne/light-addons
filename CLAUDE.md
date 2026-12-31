# Light addons: how to work on them

Five addons for World of Warcraft: Forever (Horde, English client): Pathlight, Lootlight, Professionlight, Talentlight, Encounterlight. This repository is public: no names of people, characters or places from the owner's life in code, tests, comments or commits.

## Start
1. `bash dev/setup.sh` lays out `/home/claude/build`, where the work is done. Polestar goes to `/home/claude/src/polestar` (setup says how).
2. Edit there. Never edit data files by hand when a script builds them.
3. Raise the version in the `.toc`, in the code (`ns.VERSION`: Options.lua in Pathlight and Lootlight, UI.lua in the others) and in README.txt (all but Pathlight).
4. `bash publish.sh "what changed"` runs every test and pushes to `main`. The updaters (`update.sh` for Linux, `update.ps1` for Windows PowerShell 5.1 and newer) take `main` as it is, so only finished work goes there.
5. Tell the owner whether `/reload` is enough. A new file or a changed `.toc` list needs a restart of the game.

## The game client
- Interface 16001, the modern API, Lua 5.1.
- Secret values: in fights (health and mana always) the game gives values that may only be passed on: `SetText`, `SetFormattedText`, `SetAlpha`, curves. No `if v`, no comparing, no joining. Use `ns.readable()` first. Names, GUIDs and spells of enemies can be secret too.
- Characters have surnames; shared data is keyed name-realm-surname. `*DB` is per character, `*Account` is shared.
- World x is north and y is west. `NS.F[map]` = continent, left, right, top, bottom.
- `ns.Menu` in Menu.lua is the same file in all five and is loaded first.
- `GetItemCount(id, true)` counts the bank too.

## What builds what
| Script | Makes |
|---|---|
| convert.py (with dungeons, caves, gather, hunts, spread, walk) | Pathlight/Routes.lua and Walk.lua |
| inside.py, streets.py, stand.py, books.py | parts of Pathlight's Engine, Walk, Stand and Travel |
| keep.py (with food.py) | Lootlight/Keep.lua |
| prof.py, made.py | Professionlight/Data.lua. Its last block, `ns.DishText`, was made from food.py by hand: keep it when prof.py is run again |
| live.py, talents.py, train.py | Talentlight |
| tank.py, with Encounterlight/source/*.txt | Encounterlight/Data.lua |
| sv/extract.py | a list of an addon's texts, for a translation |
| nav.py | Polestar's walking router, offline |

## Wishes that hold for everything
- Light on the computer, no clutter, nothing that pops up without being wanted.
- Every feature can be turned off in Options. Menus and buttons, not commands. Windows can be locked.
- Distances in metres. Plain, short English on screen.
- Pathlight: no grey quests; dungeon and group quests off by default; no routes through enemies far above the player's level.
- Never buy, sell or delete without a click or an option for it.
- Look at a screenshot before guessing. Say what was only tried in the pretend game.
