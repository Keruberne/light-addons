-- Encounterlight: which dungeon this is, which bosses are dead and what comes next. Copyright (C) 2026, GPL-3.0-only.
-- The game tells an addon no place inside a dungeon: everything here goes by the bosses.
local _, ns = ...
local function readable(v)
	if v ~= nil and issecretvalue and issecretvalue(v) then return nil end
	return v
end
ns.readable = readable
-- Whether the game's own controller interface is on. It opens and closes windows and the chat box together with
-- actions no addon may touch, so an addon command typed in chat can block the controller. With it on, the addon
-- keeps to its own frames. Changing it reloads the interface.
local function pad()
	local kind = Enum and Enum.InputDeviceInterfaceType and Enum.InputDeviceInterfaceType.Gamepad
	if not kind then return false end
	local style = C_InputInterfaceStyle and C_InputInterfaceStyle.GetCurrentStyle
	if style then return style() == kind end
	local get = C_CVar and C_CVar.GetCVar or GetCVar
	return get and tonumber(get("InputDeviceInterfaceStyle")) == kind or false
end
do
	local ok, on = pcall(pad)
	ns.Pad = ok and on or false
end


local function split(line, by)
	local f = {}
	for v in (line .. by):gmatch("([^" .. by .. "]*)" .. by) do f[#f + 1] = v end
	return f
end
local function plain(name) return (name:lower():gsub("^the ", ""):gsub("[^%a%d]", "")) end

-- The dungeons: { name, maps, levels, checked, names, before = {}, trash = {}, [1..n] = bosses }
-- a boss: { name, names, enc, kind, npc = { id = true when its death is needed }, W, C, A, and what to do: Y, O, H, S by role, class }
ns.All = {}
do
	local d, b
	for l in ns.Text:gmatch("[^\n]+") do
		local k, v = l:sub(1, 1), l:sub(3)
		if k == "D" then
			local f = split(v, "\t")
			d = { name = f[1], maps = {}, levels = f[3], checked = f[4] ~= "O", raid = f[4] == "R", names = { [plain(f[1])] = true }, before = {}, trash = {} }
			for id in f[2]:gmatch("%d+") do d.maps[tonumber(id)] = true end
			for n in (f[5] or ""):gmatch("[^;]+") do d.names[plain(n)] = true end
			d.low = tonumber(f[3]:match("^%d+"))
			d.high = tonumber(f[3]:match("%d+$"))
			ns.All[#ns.All + 1], b = d, nil
		elseif k == "I" then d.before[#d.before + 1] = v
		elseif k == "T" then d.trash[#d.trash + 1] = v
		elseif k == "B" then
			local f = split(v, "\t")
			b = { names = {}, enc = {}, kind = f[3] ~= "" and f[3] or nil, npc = {} }
			for n in f[1]:gmatch("[^;]+") do 
				local with = n:match("^&(.+)")
				b.name = b.name and (with and b.name .. " & " .. with or b.name) or n
				b.names[plain(n)] = true
			 end
			for id in f[2]:gmatch("%d+") do b.enc[tonumber(id)] = true end
			local star = f[4]:find("*", 1, true)
			local first = f[4]:match("%d+")
			for s, id in f[4]:gmatch("(%*?)(%d+)") do b.npc[tonumber(id)] = star and s == "*" or not star and id == first end
			d[#d + 1] = b
		elseif k == "K" then
			local who, what = v:match("^([^\t]+)\t(.+)$")
			for c in who:gmatch("%u+") do b.class = b.class or {}; b.class[c] = b.class[c] or {}; table.insert(b.class[c], what) end
		else b[k] = v end
	end
	ns.Text = nil
end

-- The dungeon the character stands in: all its parts, when it has several.
function ns.Here()
	if not (IsInInstance and GetInstanceInfo) then return nil end
	local inside, kind = IsInInstance()
	inside, kind = readable(inside), readable(kind)
	if not inside or kind ~= "party" and kind ~= "raid" then return nil end
	local name, _, _, _, _, _, _, map = GetInstanceInfo()
	name, map = readable(name), readable(map)
	local found = {}
	for i, d in ipairs(ns.All) do if map and d.maps[map] then found[#found + 1] = i end end
	if #found == 0 and type(name) == "string" and name ~= "" then
		for i, d in ipairs(ns.All) do if d.names[plain(name)] then found[#found + 1] = i end end
	end
	return found, map or 0
end

---------------------------------------------------------------- the run
-- ns.db.run = { at = parts, part = index or nil, dead = { ["part:boss"] = true }, page = n, map, left = time }
-- Page 0 is what to know before; #bosses + 1 is the end.
function ns.Enter()
	local found, map = ns.Here()
	local run = ns.db.run
	if not found or #found == 0 then
		if run and not run.left then run.left = time() end
		ns.inside = false
		return false
	end
	-- A dungeon left for an hour is a new one; a raid stays as it is for days.
	local keep = ns.All[found[1]].raid and 5 * 86400 or 3600
	if not run or run.map ~= map or run.left and time() - run.left > keep then
		run = { map = map, dead = {}, page = 0, part = #found == 1 and found[1] or nil }
		ns.db.run = run
	end
	run.left = nil
	ns.inside, ns.parts = true, found
	return true
end
function ns.StartOver()
	local run = ns.db.run
	if run then
		run.dead, run.page, run.left = {}, 0, ns.inside and nil or run.left
		run.spent, run.xp, run.money, run.loot, run.came = nil, nil, nil, nil, run.came and time() or nil
	end
end
function ns.Dead(part, i) return ns.db.run and ns.db.run.dead[part .. ":" .. i] or false end

-- The page after a kill: the next boss that still stands, else one left behind, else the end.
function ns.NextPage(part, from)
	local d = ns.All[part]
	for i = from + 1, #d do if not ns.Dead(part, i) then return i end end
	for i = 1, from do if not ns.Dead(part, i) and not d[i].kind then return i end end
	return #d + 1
end

-- Finds a boss by what the game says of it, first in the chosen part. -> part, boss
function ns.Find(enc, name, npc)
	if not (ns.inside and ns.db.run) then return nil end
	name = type(name) == "string" and name ~= "" and plain(name) or nil
	local order = { ns.db.run.part }
	for _, p in ipairs(ns.parts) do if p ~= ns.db.run.part then order[#order + 1] = p end end
	for _, p in ipairs(order) do
		for i, b in ipairs(ns.All[p]) do
			if enc and b.enc[enc] or name and b.names[name] or npc and b.npc[npc] ~= nil then return p, i end
		end
	end
end
function ns.Killed(part, i)
	local run = ns.db.run
	if ns.Dead(part, i) then return false end
	run.dead[part .. ":" .. i] = true
	run.part = part
	run.page = ns.NextPage(part, i)
	return true
end
-- A death by its id, for bosses whose encounter is not known: some need two.
local fallen = {}
local function npcOf(guid)
	guid = readable(guid)
	return type(guid) == "string" and tonumber((select(6, strsplit("-", guid)))) or nil
end
function ns.Death(guid, npc)
	npc = npc or npcOf(guid)
	if not npc then return false end
	local p, i = ns.Find(nil, nil, npc)
	if not p then return false end
	local b = ns.All[p][i]
	if next(b.enc) or not b.npc[npc] then return false end
	fallen[npc] = time()
	for id, needed in pairs(b.npc) do if needed and not (fallen[id] and time() - fallen[id] < 900) then return false end end
	return ns.Killed(p, i)
end
-- In a dungeon the game often keeps secret who died. These are found another way: the body, or loot only they have.
local LOOT = { -- item -> the rare one that drops it
	[5243] = 5912, [6632] = 5912, -- Deviate Faerie Dragon
	[6641] = 3872, [6642] = 3872, -- Deathsworn Captain
	[9455] = 6228, [9456] = 6228, [9457] = 6228, -- Dark Iron Ambassador
	[6688] = 4842, [6689] = 4842, -- Earthcaller Halmgar
	[6695] = 4425, [6696] = 4425, [6697] = 4425, -- Blind Hunter
	[17741] = 12237, [17742] = 12237, [17767] = 12237, -- Meshlok the Harvester
}
-- Found later than it happened: the page being read stays, unless it is this one or the end.
local function late(fn, ...)
	local run = ns.db.run
	local part, page = run.part, run.page
	if not fn(...) then return false end
	if part and run.part == part and page <= #ns.All[part] and not (page > 0 and ns.Dead(part, page)) then run.page = page end
	return true
end
function ns.Looted(link) -- an item somebody got or rolls for
	link = readable(link)
	local npc = type(link) == "string" and LOOT[tonumber(link:match("item:(%d+)"))]
	return npc and late(ns.Death, nil, npc) or false
end
function ns.Body(unit) -- a dead enemy under the mouse or targeted
	if ns.fight or not readable(UnitExists(unit)) or not (UnitIsDead and readable(UnitIsDead(unit))) or readable(UnitIsPlayer(unit)) then return false end
	if late(ns.Death, UnitGUID and UnitGUID(unit)) then return true end
	local p, i = ns.Find(nil, readable((UnitName(unit))))
	if not p then return false end
	local n = 0
	for _ in pairs(ns.All[p][i].names) do n = n + 1 end
	return n == 1 and late(ns.Killed, p, i) or false -- of a pair one may still stand
end
function ns.Loot() -- the bodies an open loot window belongs to
	local new = false
	for slot = 1, GetLootSourceInfo and GetNumLootItems and tonumber(readable(GetNumLootItems())) or 0 do
		local ok, guid = pcall(GetLootSourceInfo, slot)
		if ok and late(ns.Death, guid) then new = true end
	end
	return new
end

---------------------------------------------------------------- the player's role: "Y" tank (in a raid: main tank), "O" off tank, "H" healer, "S" damage
local GIVEN = { TANK = "Y", HEALER = "H", DAMAGER = "S" }
local USUAL = { DRUID = "Y", WARRIOR = "Y", PALADIN = "Y", PRIEST = "H" } -- without a group; all others do damage
ns.RoleName = { Y = "Tank", O = "Off tank", H = "Healer", S = "Damage" }
-- In a raid with the game's marks for main tanks: whether that is somebody else.
local function second()
	local is = GetPartyAssignment
	if not is then return false end
	local ok, me = pcall(is, "MAINTANK", "player")
	if not ok or readable(me) then return false end
	for i = 1, 40 do
		local ok2, v = pcall(is, "MAINTANK", "raid" .. i)
		if ok2 and readable(v) then return true end
	end
	return false
end
function ns.Role(raid) -- -> role, whether it was found out by itself. Main and off tank only where it is about a raid.
	if ns.db.role == "O" and not raid then return "Y", false end
	if ns.db.role then return ns.db.role, false end
	local given = UnitGroupRolesAssigned and readable(UnitGroupRolesAssigned("player"))
	local role = GIVEN[given] or USUAL[select(2, UnitClass("player"))] or "S"
	if raid and role == "Y" and second() then role = "O" end
	return role, true
end
function ns.TurnRole(raid) -- automatic, tank, (off tank), healer, damage
	ns.db.role = ({ Y = raid and "O" or "H", O = "H", H = "S" })[ns.db.role or ""] or not ns.db.role and "Y" or nil
end
-- What this character has learned that helps a group: { what it is good for, the spells }
local TOOLS = {
	{ "Interrupt", { 2139, 1766, 72, 6552, 8042, 15487 } },
	{ "Hold one enemy", { 118, 6770, 9484, 710, 2637, 1499 } },
	{ "Stun", { 853, 5211, 408 } },
	{ "Remove curses", { 475, 2782 } },
	{ "Remove magic", { 527, 4987 } },
	{ "Cure poison", { 526, 8946, 2893, 1152 } },
	{ "Cure disease", { 2870, 528, 1152 } },
	{ "Against fear and sleep", { 8143 } },
}
function ns.Tools()
	local S, out = C_SpellBook, {}
	for _, t in ipairs(TOOLS) do
		local names = {}
		for _, id in ipairs(t[2]) do
			local ok, has = pcall(S and S.IsSpellKnown or IsPlayerSpell or tostring, id)
			local ok2, name = pcall(C_Spell and C_Spell.GetSpellName or tostring, id)
			if ok and readable(has) == true and ok2 and readable(name) then names[#names + 1] = readable(name) end
		end
		if #names > 0 then out[#out + 1] = t[1] .. ": " .. table.concat(names, ", ") end
	end
	return out
end

---------------------------------------------------------------- ready to pull?
local function part(cur, max)
	cur, max = readable(cur), readable(max)
	if type(cur) ~= "number" or type(max) ~= "number" or max <= 0 then return nil end
	return cur / max
end
-- -> a line and whether all is well; nil when there is nothing to say
function ns.Ready()
	local raid = IsInRaid and readable(IsInRaid()) and true or false
	local role = ns.Role(raid)
	if role == "O" then return nil, true end
	if role ~= "Y" then -- only about oneself: the pull is the tank's
		local mana = readable((UnitPowerType("player"))) == 0 and part(UnitPower("player", 0), UnitPowerMax("player", 0))
		if mana and mana < (role == "H" and 0.6 or 0.35) then
			return ("Your mana is %d%%: %s"):format(mana * 100, role == "H" and "drink, and ask the tank to wait" or "drink"), false
		end
		return nil, true
	end
	local bad, seen = {}, false
	local class, level = select(2, UnitClass("player")), readable(UnitLevel("player")) or 0
	local form = GetShapeshiftFormID and readable(GetShapeshiftFormID())
	if class == "DRUID" and level >= 10 and GetShapeshiftFormID and form ~= 5 and form ~= 8 then bad[1] = "you are not in Bear Form" end
	if class == "WARRIOR" and level >= 10 and GetShapeshiftFormID and form ~= 18 then bad[1] = "you are not in Defensive Stance" end
	local units = { "player" }
	for i = 1, raid and 40 or 0 do
		local u = "raid" .. i
		if readable(UnitExists(u)) and not readable(UnitIsUnit(u, "player")) then units[#units + 1] = u end
	end
	for i = 1, raid and 0 or 4 do if readable(UnitExists("party" .. i)) then units[#units + 1] = "party" .. i end end
	for _, u in ipairs(units) do
		local name = u == "player" and "you" or readable((UnitName(u))) or "somebody"
		local role = UnitGroupRolesAssigned and readable(UnitGroupRolesAssigned(u))
		local health = part(UnitHealth(u), UnitHealthMax(u))
		if readable(UnitIsDeadOrGhost(u)) then bad[#bad + 1] = name .. (u == "player" and " are dead" or " is dead"); seen = true
		elseif u ~= "player" and readable(UnitIsConnected(u)) == false then bad[#bad + 1] = name .. " is offline"
		else
			if health then
				seen = true
				if health < (u == "player" and 0.8 or 0.6) then bad[#bad + 1] = ("%s %d%% health"):format(name, health * 100) end
			end
			if u ~= "player" and readable((UnitPowerType(u))) == 0 then
				local mana = part(UnitPower(u, 0), UnitPowerMax(u, 0))
				if mana and mana < (role == "HEALER" and 0.7 or raid and 0 or 0.4) then bad[#bad + 1] = ("%s %d%% mana"):format(role == "HEALER" and name .. " (healer)" or name, mana * 100) end
			end
		end
	end
	if #bad > 0 then
		if #bad > 3 then bad[4] = "more"; for i = #bad, 5, -1 do bad[i] = nil end end
		return "Wait: " .. table.concat(bad, ", "), false
	end
	return seen and "Ready to pull" or nil, true
end
