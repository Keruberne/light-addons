# Light addons

Nine small addons for World of Warcraft: Forever (Horde, English game client). They are light on the computer, work together, and everything can be turned off in their options.

They speak English or Swedish: press the button by the minimap, then **Language**. Names of quests, enemies and items stay English, as in the game.

| Addon | What it does |
|---|---|
| **Pathlight** | Shows what to do next while levelling, with an arrow |
| **Lootlight** | Says what to keep, wear, sell, or send to your other characters |
| **Professionlight** | Says what to make, gather, cook or train next |
| **Talentlight** | Shows where the next talent point goes |
| **Encounterlight** | Dungeon tips for each boss, and a warning when enemies cast |
| **Combolight** | Combo points as five lights below your character, for rogues and druids in cat form; warns a druid when mana is too low to change form |
| **Friendlight** | Shows who is a friend, a guild member or somebody you have played with before: over their head and in the tooltip |
| **Threatlight** | A threat meter for groups, and colours on the name plates of enemies: who has the threat, which ones your quests want, elite and rare. Off until you turn it on |
| **Baglight** | All bags in one window, sorted into groups if you like, with Lootlight's signs on the items, and the bags of your other characters. Off until you turn it on |
| **An'she UI** (optional) | Bars for you and your target, threat colours, faces and marks on the plates of enemies, and clear signs when you are stunned or hidden |

## Install and update on Linux

Open a terminal and paste this line:

```
curl -fsSL https://raw.githubusercontent.com/Keruberne/light-addons/main/update.sh -o /tmp/light.sh && bash /tmp/light.sh --install
```

It finds the AddOns folder, puts the addons there, and makes an icon called **Update Light addons**. From then on, open that icon to get the newest version. Your settings in the game are not touched, and the version you had is kept in `~/.local/share/light-addons/before`.

If it can't find the folder, give it: `bash /tmp/light.sh --install --folder "/path/to/Interface/AddOns"`

## Install and update on Windows

Right-click the Start button, choose **Terminal** or **Windows PowerShell** (not as administrator), and paste this line:

```
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Keruberne/light-addons/main/update.ps1))) -Install
```

It does the same as on Linux and puts the icon **Update Light addons** on the desktop. The version you had is kept in `%LOCALAPPDATA%\LightAddons\before`.

If it can't find the folder, add it at the end of the line: `-Folder "C:\...\Interface\AddOns"`

## Updating by itself

Add `--auto` at the end of the Linux line, or `-Auto` at the end of the Windows line, once. Every four hours it looks whether there is something new, which takes a moment, and shows a message when it has updated. `--no-auto` or `-NoAuto` turns it off. The icon goes on working.

`--admin` or `-Admin` gets the test version, before it is released. It can have faults. `--no-admin` or `-NoAdmin` goes back.

## An'she UI is a choice

It changes how the game looks, so the updater asks once whether you want it. After a no, or if you remove it, the updater says no more about it. If you change your mind, run the updater once with `--anshe` to get it or `--no-anshe` to take it away. On Windows that is `-Anshe` and `-NoAnshe`.

```
bash ~/.local/share/light-addons/update.sh --anshe
```

## A voice that reads the tips aloud

Pathlight Voice reads Pathlight's tips in English when you press the speaker button. It is a separate, bigger download. Add `--voice` at the end of the Linux line, or `-Voice` at the end of the Windows line, once. After that, the icon keeps it up to date. To remove it, delete the folder `Pathlight_Voice`. The sounds are made with the open Kokoro voice model (Apache-2.0).

## Is there newer game data? (Linux)

The addons are built from open game data. Run the updater once with `--data`, and from then on it also says whether there is newer data than that. It only looks and changes nothing. `--no-data` turns it off.

```
bash ~/.local/share/light-addons/update.sh --data
```

## Install by hand

Press **Code**, then **Download ZIP**. Copy the addon folders you want into `Interface/AddOns`.

## For developers

`dev` holds the scripts that build the data and the tests, which run the addons in a pretend game. See `dev/README.md`.

## Licence and thanks

GPL-3.0: see the `LICENSE` in each addon. The routes and much of the data come from [Polestar](https://github.com/Polestar-Guides/polestar), Copyright (C) the Polestar authors, GPL-3.0. Each addon names its sources in its own files, such as `Pathlight/CREDITS.md`.

Not made or approved by Blizzard Entertainment.
