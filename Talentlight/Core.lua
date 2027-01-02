-- Talentlight: which talent and which Legacy point to take next. It reads and tells; it never spends a point.
-- Copyright (C) 2026. GPL-3.0-only, see LICENSE.
local _, ns = ...
-- Whether the game's own controller interface is on. It opens and closes windows and the chat box together with
-- actions no addon may touch: an addon command typed in chat, or an addon that opens a window of the game, can
-- block the controller. With it on, the addon keeps to its own frames. Changing it reloads the interface.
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
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local function num(v) return tonumber(readable(v)) or 0 end
local function try(fn, ...) -- the result, or nil when the function is missing or fails
	if not fn then return nil end
	local ok, v = pcall(fn, ...)
	if ok then return readable(v) end
end

-- Legacy: name, up to which rank, why. The order matters: later ones need points in their tree.
local THRILL = { "Thrill of Adventure", 5, "Health and mana back after each kill, so you rest less." }
ns.Legacy = {
	{ key = "level", name = "Levelling", THRILL, { "Well Rested", 5, "Rested experience builds up faster." },
		{ "Talented", 5, "Talent points come up to five levels earlier." }, { "Field Medicine", 1, "Bandage again sooner." } },
	{ key = "craft", name = "Levelling + crafting", THRILL, { "Working Overtime", 5, "More skill-ups in your professions." },
		{ "Field Guide", 3, "Camp features are ready sooner. Opens Frequent Flier." }, { "Field Medicine", 2, "Bandage again sooner." },
		{ "Frequent Flier", 1, "Cheaper and faster flights." } },
	{ key = "gather", name = "Gathering", { "Bountiful Harvest", 5, "More rare materials from gathering." }, { "Bartering", 2, "Vendors are cheaper." },
		{ "Performance Bonus", 3, "More Merchant's Favor from crates." }, { "Dedicated Study", 1, "A free skill point about once a day." },
		{ "Reinforce", 5, "Less damage to your gear when you die." } },
	{ key = "dungeon", name = "Dungeons at 60", { "Gourmand", 3, "Food buffs last longer." }, { "The Quick and the Dead", 2, "Faster while dead." },
		{ "Reinforce", 5, "Less damage to your gear when you die." }, { "Permanence", 2, "Long group buffs last longer." },
		{ "Reagent Economy", 1, "Spells need no bought reagents." }, { "Diplomat", 3, "More reputation." } },
}
local LEGACY_TREES = { 1188, 1187, 1189 } -- Adventure, Professions, Resourcefulness

-- The builds of the player's class: { { key, name, column, { spell, rank, max, name, why }... }... }
function ns.Parse(class)
	local src = ns.Builds[class]
	if not src then return nil end
	local list = { tree = src[1], column = {} } -- column: talent -> 1, 2 or 3
	for line in src[2]:gmatch("[^\n]+") do
		local f = {}
		for v in (line .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = v end
		if f[1] == "T" then for n in f[3]:gmatch("[^;]+") do list.column[n] = tonumber(f[2]) end
		elseif f[1] == "B" then list[#list + 1] = { key = f[2], name = f[3], column = tonumber(f[4]) }
		else
			local b = list[#list]
			b[#b + 1] = { spell = tonumber(f[2]), rank = tonumber(f[3]), max = tonumber(f[4]), name = f[5], why = f[6] ~= "" and f[6] or nil }
		end
	end
	return list
end

local function config()
	local S = C_SpecializationInfo
	local group = S and try(S.GetActiveSpecGroup)
	local c = group and try(S.GetCombatConfigIDForSpecGroup, group)
	return c or C_ClassTalents and try(C_ClassTalents.GetActiveConfigID)
end

local function entry(cfg, info) -- the spell and name of a talent
	local id = info.activeEntry and info.activeEntry.entryID or info.entryIDs and info.entryIDs[1]
	local e = id and try(C_Traits.GetEntryInfo, cfg, id)
	local d = e and e.definitionID and try(C_Traits.GetDefinitionInfo, e.definitionID)
	if not d then return nil end
	local name = d.overrideName
	if (not name or name == "") and d.spellID then name = C_Spell and try(C_Spell.GetSpellName, d.spellID) end
	return d.spellID, name
end

-- Every talent of a tree: node -> { rank, max, spell, name }. Names are looked up once per tree.
local known = {}
local function readTree(cfg, tree)
	local ids = cfg and C_Traits and try(C_Traits.GetTreeNodes, tree)
	if type(ids) ~= "table" or #ids == 0 then return nil end
	local names = known[tree] or {}
	known[tree] = names
	local out, total, any = {}, 0, false
	for _, id in ipairs(ids) do
		local info = try(C_Traits.GetNodeInfo, cfg, id)
		if type(info) == "table" and num(info.ID) ~= 0 then
			any = true
			local n = names[id]
			if not n then
				local spell, name = entry(cfg, info)
				n = { spell = spell, name = name }
				if name then names[id] = n end
			end
			local rank = num(info.currentRank or info.activeRank)
			-- open: whether the game lets it be taken now; nil when it does not say.
			local open = readable(info.canPurchaseRank)
			out[id] = { rank = rank, max = num(info.maxRanks), spell = n.spell, name = n.name, open = open, groups = info.groupIDs }
			total = total + rank
		end
	end
	if not any then return nil end
	return out, total
end

local function unspent(cfg, tree)
	local list = try(C_Traits.GetTreeCurrencyInfo, cfg, tree, false)
	local c = type(list) == "table" and list[1]
	return type(c) == "table" and num(c.quantity) or nil
end

-- "Bear and cat": Feral Instinct and Thick Hide stand early in the plan only to open the next row of the tree. Whoever has opened it
-- with other points (five in Furor, say) takes the better talents first, and these two when nothing better is open.
local ROW = { ["Savage Fury"] = 3, ["Sharpened Claws"] = 3, ["Feral Charge"] = 3, ["Lacerate"] = 4, ["Blood Frenzy"] = 4, ["Predatory Strikes"] = 4, ["Leader of the Pack"] = 5,
	["Natural Instinct"] = 5, ["Rend and Tear"] = 6, ["Primal Bite"] = 7, ["Ferocity"] = 1, ["Feral Swiftness"] = 2 }
local FILL = { ["Thick Hide"] = true, ["Feral Instinct"] = true }
local function better(rows, spent) -- spent: the points in the tree so far
	local out, used = {}, {}
	local had = {} -- a talent that comes twice: only what its second part adds
	local function put(i)
		local r = rows[i]
		used[i], out[#out + 1] = true, r
		local from = math.max(r.rank, had[r.name] or 0)
		spent = spent + math.max(0, r.to - from)
		had[r.name] = math.max(from, r.to)
	end
	for _ = 1, #rows do
		local good, fill
		for i, r in ipairs(rows) do
			if not used[i] then
				if FILL[r.name] then fill = fill or i
				elseif ROW[r.name] then if not good then good = i end
				elseif not good and not fill then good = i end -- the other trees: after all of this one
			end
		end
		if good and ROW[rows[good].name] and spent < 5 * (ROW[rows[good].name] - 1) and rows[good].rank < rows[good].to and fill then good = nil end
		local i = good or fill
		if not i then break end
		put(i)
	end
	return #out == #rows and out or rows
end
-- The state of a plan. rows: { name, rank (have), to, max, why, node }; take: what to spend the points on.
local function follow(rows, free)
	local left, take, had = free or 0, {}, {}
	local next
	for _, r in ipairs(rows) do
		if r.rank < r.to then
			next = next or r
			-- A talent can come twice, first a part of it and later the rest.
			local have = math.max(r.rank, had[r.name] or 0)
			if left > 0 and have < r.to then
				local n = math.min(left, r.to - have)
				take[#take + 1] = { row = r, from = have, to = have + n }
				left = left - n
			end
		end
		had[r.name] = r.to
	end
	return { rows = rows, free = free, next = next, take = take, over = left }
end

-- Talent -> which tree it stands in (1, 2 or 3), as the game shows it.
local function columns(tree, live)
	local list = try(C_Traits.GetGroupDisplayInfoByTreeID, tree)
	local at, out = {}, {}
	if type(list) ~= "table" then return out end
	for _, g in ipairs(list) do
		for _, b in ipairs(ns.list) do if b.name == readable(g.displayName) then at[g.groupID] = b.column end end
	end
	for id, n in pairs(live or {}) do
		for _, g in ipairs(n.groups or {}) do out[id] = out[id] or at[g] end
	end
	return out
end

-- The game has the last word: when the first talent of the plan cannot be taken yet, the first one that can.
local function check(s, live)
	local some = false
	for _, n in pairs(live or {}) do if n.open then some = true; break end end
	if not some or #s.take == 0 then return s end
	local function open(row) local n = row.node and live[row.node]; return n and n.open end
	if open(s.take[1].row) then return s end
	for _, r in ipairs(s.rows) do
		if r.rank < r.to and open(r) then
			s.next, s.take = r, { { row = r, from = r.rank, to = r.rank + 1 } }
			return s
		end
	end
	s.blocked, s.take = s.take[1].row.name, {}
	return s
end

local function talents()
	local list = ns.list
	if not list then return nil, "There are no builds for this class." end
	if not C_Traits then return nil, "The game does not show its talents to addons." end
	local cfg = config()
	local info = cfg and try(C_Traits.GetConfigInfo, cfg)
	local tree = type(info) == "table" and info.treeIDs and info.treeIDs[1] or list.tree
	local live, total = readTree(cfg, tree)
	-- A talent by its name or spell: the numbers and places change when the game does.
	local byName, bySpell = {}, {}
	for id, n in pairs(live or {}) do
		if n.name then byName[n.name] = id end
		if n.spell then bySpell[n.spell] = id end
	end
	local function find(p)
		local id = byName[p.name] or p.spell > 0 and bySpell[p.spell]
		if id then return id, live[id] end
	end
	-- The build: the chosen one, else the tree with the most points in it, else the best for levelling.
	local build, auto = nil, true
	for _, b in ipairs(list) do if b.key == ns.db.build then build, auto = b, false end end
	if not build then
		local best, points, column = 0, { 0, 0, 0 }, columns(tree, live)
		for id, n in pairs(live or {}) do
			local c = column[id] or list.column[n.name or ""]
			if c then points[c] = points[c] + n.rank end
		end
		-- Two for the same tree (a druid as cat or bear): the one whose beginning is more like the points spent.
		local spent, like = 0, -1
		for _, n in pairs(live or {}) do spent = spent + n.rank end
		for _, b in ipairs(list) do
			local top = points[b.column]
			if top > best then best, like = top, -1 end
			if top == best and top > 0 and b.key ~= "both" then -- "bear and cat" only by choice
				local left, same, had = spent, 0, {}
				for _, p in ipairs(b) do
					local id, n = find(p)
					local add = math.min(p.rank - (had[p.name] or 0), left)
					if id then same = same + math.max(0, math.min(n.rank, (had[p.name] or 0) + add) - (had[p.name] or 0)) end
					had[p.name], left = (had[p.name] or 0) + add, left - add
					if left <= 0 then break end
				end
				if not build or build.column ~= b.column or same > like then build, like = b, same end
			end
		end
		build = build or list[1]
	end
	local rows, inside, lost = {}, 0, 0
	local counted = {}
	for _, p in ipairs(build) do
		local id, n = find(p)
		if live and not id then lost = lost + 1
		else
			local max = n and n.max > 0 and n.max or p.max
			local to = math.min(p.rank, max)
			rows[#rows + 1] = { name = n and n.name or p.name, rank = n and n.rank or 0, to = to, max = max, why = p.why, node = id }
			if id then counted[id] = to end
		end
	end
	for id, to in pairs(counted) do local n = live and live[id]; inside = inside + (n and math.min(n.rank, to) or 0) end
	if build.key == "both" and live then
		local spent, column = 0, columns(tree, live)
		for id, n in pairs(live) do if (column[id] or list.column[n.name or ""]) == build.column then spent = spent + n.rank end end
		rows = better(rows, spent)
	end
	local s = check(follow(rows, live and unspent(cfg, tree) or nil), live)
	s.extra = {} -- where the points beyond the build are
	for id, n in pairs(live or {}) do
		local over = n.rank - (counted[id] or 0)
		if over > 0 and n.name then s.extra[#s.extra + 1] = { name = n.name, n = over, more = counted[id] ~= nil } end
	end
	table.sort(s.extra, function(a, b) return a.name < b.name end)
	s.build, s.auto, s.config, s.lost, s.outside, s.live = build, auto, cfg, lost, (total or 0) - inside, live ~= nil
	return s
end

local function legacy()
	local plan, auto = nil, true
	for _, p in ipairs(ns.Legacy) do if p.key == ns.db.legacyPlan then plan, auto = p, false end end
	if not plan then plan = (num(UnitLevel("player")) >= 60) and ns.Legacy[4] or ns.Legacy[1] end
	local byName, all, free, spent, live = {}, {}, nil, 0, false
	for _, tree in ipairs(LEGACY_TREES) do
		local cfg = C_Traits and try(C_Traits.GetConfigIDByTreeID, tree)
		local t, total
		if num(cfg) ~= 0 then t, total = readTree(cfg, tree) end
		if t then
			live, spent = true, spent + total
			for id, n in pairs(t) do all[id] = n; if n.name then byName[n.name:lower()] = { id, n, cfg, tree } end end
			free = math.max(free or 0, unspent(cfg, tree) or 0) -- all three draw on the same points
		end
	end
	local rows, inside, configs = {}, 0, {}
	for _, p in ipairs(plan) do
		local hit = byName[p[1]:lower()]
		local n = hit and hit[2]
		rows[#rows + 1] = { name = n and n.name or p[1], rank = n and n.rank or 0, to = p[2], max = n and n.max > 0 and n.max or p[2], why = p[3], node = hit and hit[1], tree = hit and hit[4] }
		if n then inside = inside + math.min(n.rank, p[2]); configs[hit[3]] = true end
	end
	local s = check(follow(rows, free), all)
	s.plan, s.auto, s.configs, s.outside, s.live = plan, auto, configs, spent - inside, live
	return s
end

function ns.Read()
	ns.talents, ns.why = talents()
	ns.legacy = legacy()
end

-- "Ferocity 5/5, Heart of the Wild 1/5": the rank each will then have.
function ns.TakeText(s)
	local t, last = {}, {}
	for _, e in ipairs(s.take) do last[e.row.name] = e end -- a talent that comes twice is named once
	for _, e in ipairs(s.take) do
		local name = e.row.name
		e, last[name] = last[name], nil
		if e then
			if #t == 3 then t[4] = "..."; break end
			t[#t + 1] = ("%s |cffffffff%d/%d|r"):format(name, e.to, e.row.max)
		end
	end
	return table.concat(t, ", ")
end

function ns.Start(class)
	ns.list = ns.Parse(class)
	ns.Builds = nil -- the other classes are not needed
end
