# Pathlight 0.9.0

An unofficial, light levelling guide for Horde characters in World of Warcraft: Forever.
It is a modified derivative of Polestar and is not made or supported by the Polestar team.
Licence: GPL-3.0-only (LICENSE). Changes made 27 December 2026.

- **Routes and step text** (`Routes.lua`): converted from Polestar 0.5.1 by the Polestar authors,
  https://github.com/Polestar-Guides/polestar, commit 9f56f01aac0498f838c356a80ffac883a151de69,
  GPL-3.0-only. Changed: Horde levelling guides plus Druid, Hunter and Warlock class guides only;
  walking paths, rewards and heights left out; some conditional travel hints left out.
- **Quest data behind them**: pfQuest, QuestieDB, CMaNGOS classic-db and others, as listed in
  LICENSE-DATA.txt, which comes unchanged from Polestar.
- **Dungeon quest lists** (`Routes.lua`, `dungeon/...`): put together from Polestar's open Forever database
  (`forever-db`, GPL-3.0) and its dungeon entrance and journal tables. Sources: DATABASE-NOTICE.md, unchanged,
  including EG Link data by Efficient Games (https://efficient.games), CC BY 4.0, reduced to quest facts.
- **Flight points, inns, boats and zeppelins** (`Routes.lua`): from Polestar's `Nav/TravelData.lua`, whose docks and
  timetable work goes back to Shortest Path Forever by Cillian Berragan (GPL-3.0-or-later).
- **Cave and mine entrances** (`Routes.lua`, `ns.Mouths`): found by running Polestar's walking router and walking maps
  (`Polestar_Nav`, GPL-3.0-or-later; router started from Shortest Path Forever by Cillian Berragan) over the quest
  places, checked against its `Nav/Chokepoints.lua`. Pathlight ships only the resulting positions.
- **Engine, window and arrow** (`Engine.lua`, `Map.lua`, `Travel.lua`, `Auto.lua`, `Item.lua`, `Plates.lua`, `UI.lua`, `Options.lua`, `*.tga`): written new for Pathlight. How the
  client is asked for positions and quest state follows Polestar's `Core/Compat.lua`,
  and drawing on the world map without writing into it follows its `Nav/MapCanvas.lua`.
- `source/` holds the scripts that made `Routes.lua`. The game does not load them.

Please report problems with Pathlight to whoever gave it to you, not to Polestar.
- **Passes between zones** (`Routes.lua`, `ns.PassText`): from Polestar's travel data, most of them originally from
  Carbonite Classic (https://github.com/IrcDirk/Carbonite-Classic, GPL-3.0).
