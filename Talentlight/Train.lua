-- What the class trainer can teach now and at the next levels. It reads and tells; it never buys anything.
local _, ns = ...
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local function try(fn, ...)
	if not fn then return nil end
	local ok, v = pcall(fn, ...)
	if ok then return readable(v) end
end
local list, byId, teachers = {}, {}, {}

function ns.StartTrain(class)
	local side = UnitFactionGroup and try(UnitFactionGroup, "player") == "Alliance" and "A" or "H"
	for level, spells in (ns.Spells[class] or ""):gmatch("(%d+)=([^;]*)") do
		for id, cost, rank, prev, races in spells:gmatch("(%d+):(%d+):(%d+):?(%d*):?(%d*)") do
			local e = { id = tonumber(id), level = tonumber(level), cost = tonumber(cost), rank = tonumber(rank), prev = tonumber(prev) or 0, races = tonumber(races) or 0 }
			list[#list + 1], byId[e.id] = e, e
		end
	end
	for npc, name, zone, c, x, y, f, classes, top in ns.Trainers:gmatch("(%d+)|([^|\n]+)|([^|]+)|(%d+)|(%-?%d+)|(%-?%d+)|(%u+)|([%u,]+)|(%d+)") do
		if f:find(side) and ("," .. classes .. ","):find("," .. class .. ",", 1, true) then
			teachers[#teachers + 1] = { npc = tonumber(npc), name = name, zone = zone, c = tonumber(c), x = tonumber(x), y = tonumber(y), top = tonumber(top) }
		end
	end
	ns.Book, ns.Spells, ns.Trainers = ns.Spells, nil, nil -- the spells of all classes stay for the class journal
	-- What the player's own trainer said: prices, and spells the list does not have.
	local own = ns.db.trainer or {}
	ns.db.trainer = own
	for id, s in pairs(own) do
		local e = byId[id]
		if not e then e = { id = id, rank = 0, prev = 0, races = 0 }; list[#list + 1], byId[id] = e, e end
		e.level, e.cost = s[1], s[2]
	end
	table.sort(list, function(a, b) return a.level == b.level and a.id < b.id or a.level < b.level end)
end

local function has(id)
	local S = C_SpellBook
	return try(S and S.IsSpellKnown, id) or try(IsPlayerSpell, id) or false
end
local function mine(e, race)
	return e.races == 0 or not race or math.floor(e.races / 2 ^ (race - 1)) % 2 == 1
end
local function label(e)
	local name = e.name or C_Spell and try(C_Spell.GetSpellName, e.id)
	e.name = name
	return name and (e.rank > 1 and name .. " " .. e.rank or name)
end
ns.SpellLabel = label

-- -> { now = {...}, cost, soon = { { level, spells, cost }, ... } }, at most two of the coming levels.
function ns.ReadTrain()
	local level = tonumber(readable(UnitLevel("player"))) or 1
	local race = UnitRace and tonumber(readable((select(3, UnitRace("player")))))
	local got = {}
	for _, e in ipairs(list) do
		if not got[e.id] and has(e.id) then -- a higher rank stands for the lower ones
			local at = e
			while at do got[at.id] = true; local p = at.prev; at = byId[p]; if not at and p ~= 0 then got[p] = true end end
		end
	end
	-- The rank before must be there or come from the trainer too: a talent's higher ranks need the talent.
	local function open(e, upTo, deep)
		if e.prev == 0 or got[e.prev] or has(e.prev) then return true end
		local p = byId[e.prev]
		return p and p.level <= upTo and deep < 15 and mine(p, race) and open(p, upTo, deep + 1) or false
	end
	local t = { now = {}, cost = 0, top = 0, soon = {} }
	local skip = ns.db.untaught or {}
	for _, e in ipairs(list) do
		if not got[e.id] and mine(e, race) and open(e, math.max(level, e.level), 0) then
			if e.level <= level then
				if skip[e.id] ~= level and label(e) then t.now[#t.now + 1] = e; t.cost = t.cost + e.cost; t.top = math.max(t.top, e.level) end
			else
				local s = t.soon[#t.soon]
				if not s or s.level ~= e.level then
					if #t.soon == 2 then break end
					s = { level = e.level, cost = 0 }
					t.soon[#t.soon + 1] = s
				end
				if label(e) then s[#s + 1] = e; s.cost = s.cost + e.cost end
			end
		end
	end
	ns.train = t
	return t
end

-- The nearest trainer who teaches this level: trainer, yards; nil where the game gives no place.
function ns.Nearest()
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not x or not y then return nil end
	local level, best, far = tonumber(readable(UnitLevel("player"))) or 1, nil, nil
	for _, n in ipairs(teachers) do
		if n.c == c and (n.top >= level or n.top == 60) then
			local d = math.sqrt((n.x - x) ^ 2 + (n.y - y) ^ 2)
			if not far or d < far then best, far = n, d end
		end
	end
	return best, far
end
function ns.WhereText()
	local n, d = ns.Nearest()
	local glade = has(18960) and not (n and n.zone == "Moonglade") -- a druid's Teleport: Moonglade
	if not n then return glade and "Teleport: Moonglade takes you to a trainer" or nil end
	return ("Nearest: %s, %s (%d m)%s"):format(n.name, n.zone, d * 0.9144 + 0.5, glade and d > 400 and "\nOr use Teleport: Moonglade" or "")
end
function ns.MoneyText(c)
	local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
	local t = {}
	if g > 0 then t[#t + 1] = g .. "g" end
	if s > 0 then t[#t + 1] = s .. "s" end
	if k > 0 or #t == 0 then t[#t + 1] = k .. "c" end
	return table.concat(t, " ")
end

-- At the class trainer: his own prices and levels count from now on, and what he does not offer is left out for this level.
function ns.AtTrainer()
	if not (GetNumTrainerServices and GetTrainerServiceInfo and C_TooltipInfo and C_TooltipInfo.GetTrainerService) then return end
	local guid = UnitGUID and try(UnitGUID, "npc")
	local npc, who = type(guid) == "string" and tonumber(guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")), nil
	for _, n in ipairs(teachers) do if n.npc == npc then who = n end end
	if not who then return end -- a weapon master, a profession, or someone unknown
	local offers, any = {}, false
	for i = 1, try(GetNumTrainerServices) or 0 do
		local ok, _, kind, _, req = pcall(GetTrainerServiceInfo, i)
		kind, req = ok and readable(kind), ok and tonumber(readable(req)) or 0
		local data = try(C_TooltipInfo.GetTrainerService, i)
		local id = type(data) == "table" and tonumber(readable(data.id))
		local cost = tonumber(try(GetTrainerServiceCost, i))
		if id and (kind == "available" or kind == "unavailable") then
			any = true
			if kind == "available" then offers[id] = true end
			local e = byId[id]
			if not e then
				-- One the list lacks. Only with a level: without one it may wait for something else.
				if req > 0 or kind == "available" then
					e = { id = id, rank = 0, prev = 0, races = 0, level = math.max(req, 1), cost = cost or 0 }
					list[#list + 1], byId[id] = e, e
					ns.db.trainer[id] = { e.level, e.cost }
				end
			elseif cost and cost > 0 and cost ~= e.cost or req > 0 and req ~= e.level then
				e.cost, e.level = cost and cost > 0 and cost or e.cost, req > 0 and req or e.level
				ns.db.trainer[id] = { e.level, e.cost }
			end
		end
	end
	if not any or GetTrainerServiceTypeFilter and not try(GetTrainerServiceTypeFilter, "available") then return end
	table.sort(list, function(a, b) return a.level == b.level and a.id < b.id or a.level < b.level end)
	local level = tonumber(readable(UnitLevel("player"))) or 1
	local skip = {}
	for id, at in pairs(ns.db.untaught or {}) do if at == level then skip[id] = at end end
	for _, e in ipairs(ns.ReadTrain().now) do
		-- A higher rank waits for the one before it, and the first trainers only teach the first levels.
		if not offers[e.id] and e.level <= who.top and (e.prev == 0 or has(e.prev)) then skip[e.id] = level end
	end
	for id in pairs(offers) do skip[id] = nil end
	ns.db.untaught = skip
end
