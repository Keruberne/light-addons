-- Walk, or fly there? Copyright (C) 2026, GPL-3.0-only.
-- Estimates between the flight points this character knows, with the real way round mountains taken
-- from Walk.lua: a few thousand additions
-- every other second while the arrow is on a far target, and nothing at all for a near one.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local RUN, FLY = 7, 25       -- yards a second; the flight's allows for its bends
local BOARD, SHIP = 25, 240  -- seconds: talking to the flight master; waiting for a ship and riding it
local NEAR = 500             -- yards: always walked
local sqrt, floor = math.sqrt, math.floor

local function far(x1, y1, x2, y2) local dx, dy = x1 - x2, y1 - y2; return sqrt(dx * dx + dy * dy) end

-- The place of Walk.lua nearest to a point. Remembered, as flight points and targets come back again.
local places, count = {}, 0
local function place(W, c, x, y)
	local key = c * 1e10 + floor(x + 5e4) * 1e5 + floor(y + 5e4)
	local at = places[key]
	if at then return at end
	local P, best = W[1], nil
	for i = 1, #P, 2 do
		local dx, dy = x - P[i], y - P[i + 1]
		local d = dx * dx + dy * dy
		if not best or d < best then best, at = d, (i + 1) / 2 end
	end
	if count > 200 then places, count = {}, 0 end
	places[key], count = at, count + 1
	return at
end

-- Yards on foot, round the mountains that a straight line goes through.
local function walked(c, x1, y1, x2, y2)
	local d, W = far(x1, y1, x2, y2), ns.Walks[c]
	if d <= NEAR or not W then return d end
	local i, j = place(W, c, x1, y1), place(W, c, x2, y2)
	if i == j then return d end
	if i < j then i, j = j, i end
	local b = W[2]:byte((i - 1) * (i - 2) / 2 + j)
	return d * (b == 126 and 3 or 1 + (b - 48) / 20)
end
ns.Walked = walked

-- The three nearest of the flight points in `known` (nil: all of them) on a continent.
local function nearest(c, x, y, known)
	local a, b, d, da, db, dd
	for id, n in pairs(ns.Taxi) do
		if n[1] == c and (not known or known[id]) then
			local w = far(x, y, n[2], n[3])
			if not a or w < da then a, da, b, db, d, dd = id, w, a, da, b, db
			elseif not b or w < db then b, db, d, dd = id, w, b, db
			elseif not d or w < dd then d, dd = id, w end
		end
	end
	return { a, b, d }, { da, db, dd }
end

-- Seconds from one place to another on a continent, and the flight that takes (from, to) or nil.
local function way(c, x, y, tx, ty, known, foot) -- foot: how far it is on foot, when that is known better
	local walk = foot or walked(c, x, y, tx, ty)
	local best, from, to = walk / RUN, nil, nil
	if walk <= NEAR then return best end
	local A, wa = nearest(c, x, y, known)
	local B, wb = nearest(c, tx, ty, known)
	for i = 1, 3 do
		local a, b = ns.Taxi[A[i] or 0], ns.Taxi[B[i] or 0]
		if a then wa[i] = walked(c, x, y, a[2], a[3]) end
		if b then wb[i] = walked(c, b[2], b[3], tx, ty) end
	end
	for i = 1, #A do
		for j = 1, #B do
			if A[i] ~= B[j] then
				local p, q = ns.Taxi[A[i]], ns.Taxi[B[j]]
				local s = (wa[i] + wb[j]) / RUN + BOARD + far(p[2], p[3], q[2], q[3]) / FLY
				if s < best then best, from, to = s, A[i], B[j] end
			end
		end
	end
	return best, from, to
end

-- Seconds in the air between two flight points: as this character flew it before, else from the length of
-- the way through the points it knows. ns.db.flown: { ["from>to"] = seconds, scale = own speed : usual speed }.
local function estimate(from, to)
	local best, done = { [from] = 0 }, {}
	while true do
		local u, d
		for id, s in pairs(best) do if not done[id] and (not d or s < d) then u, d = id, s end end
		if not u or u == to then return d end
		done[u] = true
		local hops = ns.Hops[u] or {}
		for i = 1, #hops, 2 do
			local v, s = hops[i], d + hops[i + 1] / 30 + 2
			if (v == to or ns.db.taxi[v]) and (not best[v] or s < best[v]) then best[v] = s end
		end
	end
end
function ns.FlightTime(from, to)
	local flown = ns.db.flown or {}
	if flown[from .. ">" .. to] then return flown[from .. ">" .. to], true end
	local s = estimate(from, to)
	return s and s * (flown.scale or 1)
end
-- From a town with a flight master: whether landing at `stop` on the way to `goal` costs little more time in the air.
local EXTRA = 75
function ns.Stopover(c, x, y, stop, goal)
	if not ns.db.fly or stop.c ~= c or goal.c ~= c then return false end
	local function at(px, py, within)
		local near = nearest(c, px, py, ns.db.taxi)[1]
		local n = near and ns.Taxi[near]
		return n and far(px, py, n[2], n[3]) < within and near or nil
	end
	local a = at(x, y, 400)
	if not a then return false end
	local b, d = at(stop[1], stop[2], 220), at(goal[1], goal[2], 400)
	if not (b and d) or a == b or b == d or a == d then return false end
	local one, two, straight = ns.FlightTime(a, b), ns.FlightTime(b, d), ns.FlightTime(a, d)
	return one and two and straight and one + two - straight <= EXTRA or false
end
-- Is this beside the flight master the player leaves from now, on the way to something far away?
function ns.Leaving(c, x, y, stop, goal)
	if not ns.db.fly or not stop or stop.c ~= c or not goal or goal.c ~= c or not goal[1] then return false end
	local a, b = nearest(c, x, y, ns.db.taxi)[1], nearest(c, goal[1], goal[2], ns.db.taxi)[1]
	local m, n = a and ns.Taxi[a], b and ns.Taxi[b]
	if not (m and n) or a == b or far(stop[1], stop[2], m[2], m[3]) > 220 then return false end
	local t = ns.FlightTime(a, b)
	return t and (far(x, y, m[2], m[3]) + far(n[2], n[3], goal[1], goal[2])) * 1.3 / 7 + t < far(x, y, goal[1], goal[2]) * 1.3 / 7 or false
end
function ns.Clock(s) s = floor(s + 0.5); return ("%d:%02d"):format(floor(s / 60), s % 60) end

-- The flight the player is on: noted when it is chosen, timed from take-off to landing.
local chosen, points, at
local function note()
	points, at = {}, nil
	local map = GetTaxiMapID and GetTaxiMapID()
	local nodes = map and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and C_TaxiMap.GetAllTaxiNodes(map)
	local here = Enum and Enum.FlightPathState and Enum.FlightPathState.Current or 0
	for _, n in ipairs(type(nodes) == "table" and nodes or {}) do
		if n.state == here then at = n.nodeID end
		if n.slotIndex then points[n.slotIndex] = n.nodeID end
	end
end
local function landed()
	local now, flown = ns.flying, ns.db.flown or {}
	ns.flying, ns.db.flown, ns.db.air = nil, flown, nil
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local to, s = ns.Taxi[now.to], GetTime() - now.start
	if not (x and y and to) or c ~= to[1] or far(x, y, to[2], to[3]) > 300 or s < 5 then return end -- it ended elsewhere
	local usual = estimate(now.from, now.to)
	if usual and usual > 20 then
		local scale = s / usual
		if math.abs(scale - (flown.scale or 1)) > 0.12 then flown = {}; ns.db.flown = flown end -- flies faster or slower now
		flown.scale = scale
	end
	flown[now.from .. ">" .. now.to] = floor(s + 0.5)
	if ns.NoteFlight then ns.NoteFlight(now.from, now.to, s, usual) end
end
local watch
local function follow() -- twice a second, from choosing a flight to landing
	local up = UnitOnTaxi and readable(UnitOnTaxi("player"))
	if ns.flying then
		if not up then landed(); ns.Refresh() end
	elseif chosen then
		if up then
			ns.flying = chosen
			ns.flying.start, ns.flying.total, ns.flying.known = GetTime(), ns.FlightTime(chosen.from, chosen.to)
			ns.db.air = { from = chosen.from, to = chosen.to, begun = GetServerTime and GetServerTime() } -- for a /reload on the way
			chosen = nil
			ns.Refresh() -- what to do where it lands
		elseif GetTime() - chosen.when > 10 then chosen = nil end
	end
	if watch and not (ns.flying or chosen) then watch:Cancel(); watch = nil end
end
if hooksecurefunc and TakeTaxiNode then
	hooksecurefunc("TakeTaxiNode", function(slot)
		local to = points and points[slot]
		if not (ns.db and at and to and ns.Taxi[at] and ns.Taxi[to]) or ns.flying then return end
		chosen = { from = at, to = to, when = GetTime() }
		if not watch then watch = C_Timer.NewTicker(0.5, function() follow() end) end
	end)
end
-- The druids' flight out of Nighthaven is chosen by talking: known by where it takes off (UI.lua sees it).
local PERCH = 63 -- that take-off's number in the game; no point of the flight map
ns.Hops[PERCH] = { 22, 16313 }
function ns.Boarded(x, y, c)
	if chosen or watch then return end
	local air = ns.db.air
	ns.db.air = nil
	if air and air.begun and ns.Taxi[air.to] then -- in the air already before a /reload: on with the same flight
		local gone, total, known = GetServerTime() - air.begun, ns.FlightTime(air.from, air.to)
		if gone >= 0 and gone < (total or 600) + 60 then
			ns.flying = { from = air.from, to = air.to, start = GetTime() - gone, total = total, known = known }
			ns.db.air = air
			watch = C_Timer.NewTicker(0.5, function() follow() end)
			return
		end
	end
	if c ~= 1 or far(x, y, 7787.7, -2404.1) > 200 then return end
	chosen = { from = PERCH, to = 22, when = GetTime() }
	watch = C_Timer.NewTicker(0.5, function() follow() end)
	follow()
end
-- Under the arrow while in the air: the time left, and where it lands.
function ns.InAir()
	local now = ns.db.flyTime and ns.flying
	if not now then return nil end
	local left = now.total and now.total - (GetTime() - now.start)
	return left and (left > 1 and ("Landing in %s%s"):format(now.known and "" or "about ", ns.Clock(left)) or "Landing any moment") or "In the air",
		"Flying to " .. ns.Taxi[now.to][5]
end

local function flight(from, to)
	local s, known = nil, nil
	if ns.db.flyTime then s, known = ns.FlightTime(from, to) end
	local time = s and (known and ", " or ", about ") .. ns.Clock(s) or ""
	local p, q = ns.Taxi[from], ns.Taxi[to]
	return { c = p[1], map = p[4], p[2], p[3], key = from .. ">" .. to, to = to, npc = p[6] ~= "" and p[6] or nil,
		text = ("Flight master: %s\n|cff999999fly to %s%s|r"):format(p[5], q[5], time),
		say = ("Fly from %s to %s"):format(p[5], q[5]) }
end

-- A flight point this character does not have yet, within a short detour of here.
local PICK, KEEP = 250, 330 -- yards: when to lead there, and when to give it up again
local passed = {} -- skipped by the player, until the next login
-- Or further off in the same zone, when it lies on the way to the goal.
local DETOUR = 220
local function newPath(x, y, c, now, target, gate)
	local best, id = nil, nil
	-- Moonglade: druids teleport in and Bunthen flies them out, so the flight point there is no use to them.
	local skip = select(2, UnitClass("player")) == "DRUID" and 69 or nil
	local here = target and target.c == c and C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	local beyond = here and ns.Beyond() -- with a waypoint before it, the way to the goal itself counts
	if beyond and beyond.c == c then target = beyond end
	local tx, ty, rest
	for i = 1, here and #target or 0, 2 do
		local d = far(x, y, target[i], target[i + 1])
		if not rest or d < rest then rest, tx, ty = d, target[i], target[i + 1] end
	end
	local long, spare = rest and rest > 1500, DETOUR
	if gate and rest then -- on to another zone: the way leads through its pass, and on a long way there is time for a bend
		tx, ty = gate[1], gate[2]
		rest = far(x, y, tx, ty)
		spare = long and 700 or math.max(DETOUR, math.min(700, rest * 0.37))
	end
	for i, n in pairs(ns.Taxi) do
		if n[1] == c and i ~= skip and not ns.db.taxi[i] and not passed[i] then
			local d = far(x, y, n[2], n[3])
			local near = d < (i == now and KEEP or PICK)
			-- New on this side of the sea, with a long way ahead: the first flight master is worth some steps more. It
			-- also shows which flights there are already.
			if not near and long and not ns.db.taxiSeen[c] and d < (i == now and 1000 or 800) then
				near = d + far(n[2], n[3], tx, ty) - rest < (i == now and 700 or 500) -- but not back again
			end
			if not near and rest and (ns.db.taxiSeen[c] or gate) and n[4] == here and d < rest + spare then
				near = d + far(n[2], n[3], tx, ty) - rest < (i == now and spare * 1.5 or spare)
			end
			if near and (not best or d < best) then best, id = d, i end
		end
	end
	return id
end
function ns.SkipPath()
	if ns.db.wish then ns.db.wish = nil; return true end
	if ns.homing then ns.away = ns.away or {}; ns.away[ns.homing.key], ns.homing = true, nil; return true end
	if ns.fetching then ns.away = ns.away or {}; ns.away[ns.fetching.key], ns.fetching = true, nil; return true end
	if ns.errand then ns.errand, ns.sold = nil, GetTime(); return true end
	if ns.book then ns.noBook = ns.noBook or {}; ns.noBook[ns.bookNow], ns.goneBook, ns.book = true, ns.bookAt, nil; return true end
	if not ns.picking then return false end
	passed[ns.picking], ns.picking = true, nil
	return true
end

-- A shop close by, before a long way: only when the bags are filling up or the gear is wearing out.
local shops
local function load() -- [continent] = { x, y, name, repairs, ... }
	shops = {}
	for c, x, y, name, r in ns.ShopText:gmatch("(%d+),(%-?%d+),(%-?%d+),([^,;]+),(r?);") do
		local t = shops[tonumber(c)] or {}
		shops[tonumber(c)] = t
		t[#t + 1], t[#t + 2], t[#t + 3], t[#t + 4] = tonumber(x), tonumber(y), name, r == "r"
	end
end
local function need() -- why to go, and whether only a repair helps
	local worst = 1
	for slot = 1, 18 do
		local now, full
		if GetInventoryItemDurability then now, full = GetInventoryItemDurability(slot) end
		now, full = readable(now), readable(full)
		if type(now) == "number" and type(full) == "number" and full > 0 then worst = math.min(worst, now / full) end
	end
	local B = C_Container
	local free, junk, slots = 0, 0, 0
	for bag = 0, B and B.GetContainerNumSlots and 4 or -1 do
		for slot = 1, tonumber(readable(B.GetContainerNumSlots(bag))) or 0 do
			local i = B.GetContainerItemInfo(bag, slot)
			slots = slots + 1
			if not i then free = free + 1
			elseif readable(i.quality) == 0 and not i.hasNoValue then junk = junk + 1 end
		end
	end
	if slots > 0 and free == 0 then return "your bags are full", false, true end
	local room = free == 1 and "1 free bag slot" or free .. " free bag slots"
	if worst < 0.5 then return ("your gear is worn (%d%% left)"):format(worst * 100), true end
	if slots == 0 then return nil end -- the game has not read the bags yet
	if junk >= 5 or junk >= 1 and free <= 8 then return ("%d junk to sell, %s"):format(junk, room), nil, nil, free <= 3 end
	if free <= 3 then return "only " .. room, nil, nil, true end
end
-- Back at the inn this section made its home, while the Hearthstone is set to somewhere else.
local function homing(x, y, c)
	if not ns.db.setHome or ns.again or not ns.steps or ns.KeepStone() then return nil end
	if InCombatLockdown and InCombatLockdown() then return ns.homing end
	local inn
	for i = 1, math.min(ns.db.pos or 1, #ns.steps) do
		for _, goal in ipairs(ns.steps[i]) do if goal.k == "H" and not goal.q then inn = goal end end
	end
	local w, bind = inn and ns.Points(inn), ns.Bind()
	if not (w and w[1] and bind) or w.c ~= c or far(x, y, w[1], w[2]) > (ns.homing and 180 or 130) then return nil end
	local key = "home" .. inn.text
	if ns.Home(inn.text) or ns.away and ns.away[key] then return nil end
	local set = ns.Inns[bind]
	if set and set[1] == c and far(w[1], w[2], set[2], set[3]) < 1000 then return nil end -- as good as here
	if ns.homing and ns.homing.key == key then return ns.homing end
	local who = inn.who or "the innkeeper"
	local leg = { c = c, map = w.map, w[1], w[2], key = key, npc = inn.who, up = false, place = inn.text,
		text = who .. "\n|cff999999make this inn your home again|r",
		say = ("Your Hearthstone is set to %s. Talk to %s to make %s your home again. Or press Skip."):format(bind, who, inn.text) }
	ns.Alert(("Your Hearthstone is still set to %s."):format(bind))
	return leg
end

-- In a town with a bank, and something for a quest that comes soon lies in it: there first.
local BANKS = { -- continent, x, y, who
	{ 1, 1627, -4376, "Karus" }, { 1, -1258, 20, "Torn" }, { 0, 1596, 240, "William Montague" }, { 1, -915, -3727, "Fuzruckle" }, { 1, -7206, -3830, "Gimblethorn" },
	{ 1, 6783, -4680, "Izzy Coppergrab" }, { 0, -14424, 528, "Viznik Goldgrubber" } }
local function fetch(x, y, c)
	if not ns.db.bank or not ns.steps then return nil end
	if InCombatLockdown and InCombatLockdown() then return ns.fetching end
	local at
	for _, b in ipairs(BANKS) do if b[1] == c and far(x, y, b[2], b[3]) < (ns.fetching and 500 or 400) then at = b; break end end
	if not at then return nil end
	for _, q in ipairs(ns.Soon().list) do
		local key = "bank" .. q
		local item = not (ns.away and ns.away[key]) and ns.InBank(q)
		if item then
			if ns.fetching and ns.fetching.key == key then return ns.fetching end
			local title = (C_QuestLog.GetTitleForQuestID and readable(C_QuestLog.GetTitleForQuestID(q))) or "your quest"
			ns.Alert(("%s is in the bank. Fetch it before you go: %s."):format(item, title))
			return { c = c, at[2], at[3], key = key, npc = at[4], text = ("Bank: %s\n|cff999999fetch %s|r"):format(at[4], item),
				say = ("First to the bank: fetch %s for %s. Or press Skip."):format(item, title) }
		end
	end
end

local WIDE = 800 -- yards, with full bags
local UNDER = { ["Sebastian Meloche"] = { 60, "in the crypt" } } -- shops below the ground: the mouth (ns.Mouths), in words
local function named(npc) return UNDER[npc] and npc .. " (" .. UNDER[npc][2] .. ")" or npc end
local gone, waited = {}, nil -- shops nobody was found at; since when the player stands where one should be
local function errand(x, y, c, target)
	if not ns.db.sell or ns.sold and GetTime() - ns.sold < 600 then return nil end
	if InCombatLockdown and InCombatLockdown() then return ns.errand end
	local why, repair, packed, tight
	if c == target.c then -- what comes next is right here: no need yet, but with full bags
		for i = 1, #target, 2 do
			if far(x, y, target[i], target[i + 1]) < 400 then
				why, repair, packed, tight = need()
				if not packed then return nil end
				break
			end
		end
	end
	if not shops then load() end
	local list, near = shops[c] or {}, false
	for i = 1, #list, 4 do if not gone[list[i + 2]] and far(x, y, list[i], list[i + 1]) < WIDE then near = true; break end end
	if not near then return nil end
	if not why then why, repair, packed, tight = need() end
	if not why then return nil end
	-- A while at the very spot and no shop opened: whoever sells here has walked off.
	local e = ns.errand
	if e and far(x, y, e[1], e[2]) < 8 and (not e.mouth or IsIndoors and readable(IsIndoors())) then
		waited = waited or GetTime()
		if GetTime() - waited > 10 then
			gone[e.npc], ns.errand, waited = true, nil, nil
			ns.Alert(("%s is not here. Looking for another shop."):format(e.npc))
		end
	else waited = nil end
	-- Nothing fits in any more: worth a real detour, unless there is a shop where the way leads, or that is far off.
	local there
	if packed then
		for i = 1, c == target.c and #target or 0, 2 do local d = far(x, y, target[i], target[i + 1]); if not there or d < there then there = d end end
		if not there or there > 2500 then packed = false end
		for i = 1, packed and there > 400 and #list or 0, 4 do if far(target[1], target[2], list[i], list[i + 1]) < 200 then packed = false; break end end
	end
	local best, at
	for i = 1, #list, 4 do
		local d = far(x, y, list[i], list[i + 1])
		local reach = false
		if tight and d < 500 and c == target.c and target[1] then -- hardly any room: a town beside the way is worth a bend
			reach = d + far(list[i], list[i + 1], target[1], target[2]) - far(x, y, target[1], target[2]) < (ns.errand and 350 or 250)
		end
		if list[i + 2] == (ns.errand and ns.errand.npc) then d = d - 200 end -- once chosen, it stays
		reach = reach or d < (packed and (there and there <= 400 and 300 or WIDE) or 130)
		if list[i + 3] then d = d - 90 end -- one that repairs is worth some more steps
		if (list[i + 3] or not repair) and reach and not gone[list[i + 2]] and (not best or d < best) then best, at = d, i end
	end
	if not at then return nil end
	if ns.errand and ns.errand.npc == list[at + 2] then ns.errand.why = why; return ns.errand end
	local what = repair and "Repair" or list[at + 3] and "Sell your junk and repair" or "Sell your junk"
	if not ns.reminded or GetTime() - ns.reminded > 600 then
		ns.reminded = GetTime()
		ns.Alert((packed and "Your bags are full. %s: %s is the nearest." or "%s before you go: %s is close by."):format(what, named(list[at + 2])))
	end
	local low = UNDER[list[at + 2]]
	return { c = c, mouth = low and low[1], low = low and low[2], list[at], list[at + 1], key = "shop" .. at, npc = list[at + 2], up = false, why = why,
		text = ("%s\n|cff999999%s before you go|r"):format(named(list[at + 2]), repair and "repair" or list[at + 3] and "sell and repair" or "sell your junk") }
end

-- The Hearthstone, when it is ready and worth its long cooldown: 4 minutes saved over any other way,
-- or 3 with two or more finished quests to hand in around that inn. -> the inn's name
local STONE = 6948
local function hearth(x, y, c, target, other)
	local bind = ns.Bind()
	local inn = bind and ns.Inns[bind]
	if not inn or ns.ItemCount(STONE) < 1 then return nil end
	if inn[1] == c and far(x, y, inn[2], inn[3]) < 300 then return nil end
	local fn = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
	local start, length = 0, 0
	if fn then start, length = fn(STONE) end
	start, length = readable(start), readable(length)
	if type(start) ~= "number" or type(length) ~= "number" or (start > 0 and length > 2) then return nil end
	if not other and c == target.c then
		for i = 1, #target, 2 do
			local w = walked(c, x, y, target[i], target[i + 1]) / RUN
			if not other or w < other then other = w end
		end
	end
	if inn[1] ~= target.c then return nil end
	local after
	for i = 1, #target, 2 do
		local s = way(inn[1], inn[2], inn[3], target[i], target[i + 1], ns.db.fly and ns.db.taxi or {})
		if not after or s < after then after = s end
	end
	local saved = (other or 900) - after - 15 -- no way there known: a quarter of an hour
	if saved >= 240 or (ns.homeward and saved >= 60) then return bind end
	if saved >= 180 and ns.HandInsNear(inn) >= 2 and not (inn[1] == c and far(x, y, inn[2], inn[3]) < 1200) then return bind end
	return nil
end

-- Druids: a teleport into Moonglade, and Bunthen Plainswind in Nighthaven, who flies them to Thunder
-- Bluff for nothing. He is spoken to, has no flight map and is no point of the flight network.
local TELEPORT, BLUFF = 18960, 22
local BUNTHEN = { c = 1, map = 1450, 7785.5, -2403.5, key = "bunthen", npc = "Bunthen Plainswind", free = true,
	text = "Bunthen Plainswind\n|cff999999free flight to Thunder Bluff|r",
	say = "Talk to Bunthen Plainswind in Nighthaven: he flies druids to Thunder Bluff for free." }
local function glade(c, x, y) return c == 1 and x > 6952 and x < 8492 and y < -1900 and y > -3300 end
local function druid(x, y, c, target)
	if select(2, UnitClass("player")) ~= "DRUID" then return nil end
	local from, to = glade(c, x, y), glade(target.c, target[1], target[2])
	if to and not from then
		local fn = IsPlayerSpell or IsSpellKnown
		if fn and readable(fn(TELEPORT)) then return nil, "Cast Teleport: Moonglade." end
	elseif from and not to then
		local n, tx, ty = ns.Taxi[BLUFF], target[1], target[2]
		local known = ns.db.taxi
		if target.c ~= 1 then -- over the sea: to the dock that is quickest from Thunder Bluff
			local best
			for _, s in ipairs(ns.Ships) do
				for e = 2, 3 do
					local a, b = s[e], s[5 - e]
					if a[1] == 1 and b[1] == target.c then
						local t = way(1, n[2], n[3], a[2], a[3], known) + way(b[1], b[2], b[3], target[1], target[2], known)
						if not best or t < best then best, tx, ty = t, a[2], a[3] end
					end
				end
			end
			if not best then return nil end
		end
		local plain = way(c, x, y, tx, ty, known)
		local free = walked(c, x, y, BUNTHEN[1], BUNTHEN[2]) / RUN + BOARD + far(BUNTHEN[1], BUNTHEN[2], n[2], n[3]) / FLY
			+ way(1, n[2], n[3], tx, ty, known)
		if free < plain * 1.1 then
			local s, flown = nil, nil
			if ns.db.flyTime then s, flown = ns.FlightTime(PERCH, BLUFF) end
			BUNTHEN.text = ("Bunthen Plainswind\n|cff999999free flight to Thunder Bluff%s|r"):format(s and (flown and ", " or ", about ") .. ns.Clock(s) or "")
			return BUNTHEN, BUNTHEN.say
		end
	end
end

local road, through -- further down
-- Who can walk unseen past enemies that are too strong: rogues, and druids once they have the cat.
-- In a group everybody has to: the others walk along.
local function sneaks()
	local function can(class, level) return class == "ROGUE" or class == "DRUID" and (tonumber(level) or 1) >= 20 end
	if not can(ns.class, ns.level) then return false end
	for i = 1, 4 do
		local u = "party" .. i
		if UnitExists and readable(UnitExists(u)) and not can(readable((select(2, UnitClass(u)))), readable(UnitLevel(u))) then return false end
	end
	return true
end
-- Flights and ships: where to go first, a line about it, and the seconds the whole way takes.
local function ride(x, y, c, target, now)
	local tx, ty, walk = target[1], target[2], nil
	if c == target.c then
		for i = 1, #target, 2 do
			local w = far(x, y, target[i], target[i + 1])
			if not walk or w < walk then walk, tx, ty = w, target[i], target[i + 1] end
		end
		if walk <= NEAR then return nil, nil, walk / RUN end
		walk = walked(c, x, y, tx, ty)
		-- A road through a zone that kills: its real length counts, and some more for the danger.
		local gate = through(x, y, c, target)
		-- By that river the way is short. Without it one goes round through the Barrens, and then flying may be quicker.
		if gate and gate.pass and (ns.level or 60) < 27 and not sneaks() and target.map == 1440 and y < -3500 then
			walk = math.max(walk, (far(x, y, gate[1], gate[2]) + far(gate.over[1], gate.over[2], 1357.7, -2257.7) + far(1357.7, -2257.7, tx, ty)) * 1.25)
		end
		local r = road(x, y, gate or target)
		if r and ns.db.danger and not r.say then
			local beyond = gate and far(gate[1], gate[2], tx, ty) or 0
			walk = math.max(walk, (far(x, y, r[1], r[2]) + r.rest) * 1.3 + beyond)
		end
	end
	local known = ns.db.taxi
	local best, from, to, ship, side
	if walk then best, from, to = way(c, x, y, tx, ty, known, walk) end
	for _, s in ipairs(ns.Ships) do
		for e = 2, 3 do
			local a, b = s[e], s[5 - e]
			if a[1] == c and b[1] == target.c and not (walk and walk < 6000) then
				local t1, f1, g1 = way(c, x, y, a[2], a[3], known)
				local total = t1 + SHIP + way(b[1], b[2], b[3], tx, ty, known)
				if not best or total < best then best, from, to, ship, side = total, f1, g1, s, e end
			end
		end
	end
	local leg
	if from then leg = flight(from, to) end
	if ship then
		local a, b = ship[side], ship[5 - side]
		local line = ("the %s from %s to %s"):format(ship[1], a[5], b[5])
		if leg then leg.key, leg.say = leg.key .. line, leg.say .. ", then take " .. line
		else
			leg = { c = a[1], map = a[4], a[2], a[3], key = line, say = "Take " .. line,
				text = ("The %s in %s\n|cff999999to %s|r"):format(ship[1], a[5], b[5]) }
			if a[6] then -- several leave from one tower: go by who stands at the dock
				leg.npc, leg.up = a[6], false
				leg.ship = { ship[2][6], side, b[5] }
				leg.text = ("%s, up on the tower\n|cff999999zeppelin to %s|r"):format(a[6], b[5])
				leg.say = leg.say .. ". It docks at " .. a[6]
				for _, s in ipairs(ns.Ships) do
					for e = 2, 3 do
						local o = s[e]
						if s ~= ship and o[1] == a[1] and far(o[2], o[3], a[2], a[3]) < 80 then
							leg.wrong = { o[2], o[3], text = ("Wrong side: this zeppelin goes to %s. Yours, to %s, docks at %s, about %d m from here."):format(s[5 - e][5], b[5], a[6], far(o[2], o[3], a[2], a[3]) * 0.9144) }
							leg.say = leg.say .. ("; the one at %s goes to %s"):format(o[6], s[5 - e][5])
						end
					end
				end
				leg.say = leg.say .. "."
			end
		end
	end
	if leg then
		-- Worth it only when it saves a good part of the walk.
		-- A very long walk: then also when it is no quicker, as one can lean back.
		local lazy = walk and walk > 1800 and 0.3 or 0
		if walk and best > ((now and 0.95 or 0.8) + lazy) * walk / RUN then return nil, nil, walk / RUN end
		if now and now.key == leg.key then return now, now.say, best end
		return leg, leg.say, best
	end
	-- Flights of this continent not read yet: say so when one could help.
	if walk and not ns.db.taxiSeen[c] then
		local s, f, g = way(c, x, y, tx, ty, nil)
		if f and s < 0.8 * walk / RUN then
			return nil, ("On foot for now. If you can already fly to %s, talk to any flight master once, so Pathlight learns your flights here."):format(ns.Taxi[g][5]), walk / RUN
		end
	end
	return nil, nil, walk and walk / RUN
end

-- On foot into another zone: the pass that leads there, not the mountains in between. A small map of the passes,
-- each with its two sides; zones that lie open to each other count as one.
local passes
local OPEN = { [1411] = 1413, [1416] = 1424, [1431] = 1429, [1436] = 1429 }
local function root(map) return OPEN[map] or map end
-- The lowest level of the zones that are no place to pass through long before it.
local HARSH = { [1417] = 30, [1418] = 35, [1419] = 45, [1422] = 50, [1423] = 53, [1425] = 40, [1427] = 43, [1428] = 50, [1434] = 30, [1435] = 35,
	[1443] = 30, [1444] = 40, [1445] = 35, [1446] = 40, [1447] = 45, [1448] = 48, [1449] = 48, [1451] = 55, [1452] = 53 }
local function danger(map, goal) -- yards worth going round it
	return map ~= goal and (HARSH[map] or 0) > (ns.level or 60) + 10 and 8000 or 0
end
-- By the river from Orgrimmar one comes out among the spiders and demons in the east of Ashenvale, up to 30.
local function river(p) return p.c == 1 and (far(p[1], p[2], 1998, -3610) < 20 or far(p[3], p[4], 1998, -3610) < 20) end
local function rough(p) return river(p) and (ns.level or 60) < 27 and not sneaks() and 6000 or 0 end
local function loadPasses()
	passes = {}
	for c, m, x, y, n, u, v, one in ns.PassText:gmatch("(%d),(%d+),([^,]+),([^,]+),(%d+),([^,]+),([^,]+),(%d);") do
		m, n = tonumber(m), tonumber(n)
		if root(m) ~= root(n) then
			x, y, u, v = tonumber(x), tonumber(y), tonumber(u), tonumber(v)
			passes[#passes + 1] = { c = tonumber(c), from = root(m), to = root(n), map = n, x, y, u, v }
			if one == "0" then passes[#passes + 1] = { c = tonumber(c), from = root(n), to = root(m), map = m, u, v, x, y } end
		end
	end
	-- Off the dam in Loch Modan, down into the river: only for somebody who stands on it.
	passes[#passes + 1] = { c = 0, from = 1432, to = 1437, map = 1437, jump = true, -4725, -3357, -4336, -3053 }
end
function through(x, y, c, target, now)
	if not ns.db.passes or c ~= target.c or not target.map then return nil end
	local here = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	if not here or root(here) == root(target.map) then return nil end
	if not passes then loadPasses() end
	if now and now.jump and far(x, y, now[1], now[2]) > 25 and far(x, y, now[1], now[2]) < 600 then return now end -- swimming to the bank
	local tx, ty, near = nil, nil, nil
	for i = 1, #target, 2 do
		local d = far(x, y, target[i], target[i + 1])
		if not near or d < near then near, tx, ty = d, target[i], target[i + 1] end
	end
	if near < 150 then return nil end -- just over the border
	-- By the fallen cart there is a hole in Thoradin's Wall: from both sides one simply follows the wall there.
	if c == 0 and near < 360 and far(tx, ty, -650, -1700) < 100 then return nil end
	if c == 0 and far(x, y, -665, -1720) < 110 and root(target.map) == 1424 then return nil end
	local cost, first, done, before = {}, {}, {}, {}
	for i, p in ipairs(passes) do
		if p.c == c and p.from == root(here) and (not p.jump or far(x, y, p[1], p[2]) < 60) then cost[i], first[i] = far(x, y, p[1], p[2]) + far(p[1], p[2], p[3], p[4]) + danger(p.to, root(target.map)) + rough(p), i end
	end
	local best, way, last
	while true do
		local i, d
		for k, v in pairs(cost) do if not done[k] and (not d or v < d) then i, d = k, v end end
		if not i or best and d >= best then break end
		done[i] = true
		local p = passes[i]
		if p.to == root(target.map) then
			local all = d + far(p[3], p[4], tx, ty)
			if now and now.pass == first[i] then all = all * 0.93 end -- no wavering between two
			if not best or all < best then best, way, last = all, first[i], i end
		end
		for k, q in ipairs(passes) do
			if q.c == c and q.from == p.to and not q.jump and not done[k] then
				local e = d + far(p[3], p[4], q[1], q[2]) + far(q[1], q[2], q[3], q[4]) + danger(q.to, root(target.map)) + rough(q)
				if not cost[k] or e < cost[k] then cost[k], first[k], before[k] = e, first[i], i end
			end
		end
	end
	if not way then return nil end
	local p = passes[way]
	-- In the pass itself: on to its far side.
	local inIt = far(x, y, p[1], p[2]) < 45 or far(x, y, p[3], p[4]) < far(p[1], p[2], p[3], p[4])
	local key = "pass" .. way .. (inIt and "b" or "a")
	if now and now.key == key then return now end
	local info = C_Map.GetMapInfo and C_Map.GetMapInfo(p.map)
	local via = {} -- all of them in order, for the map
	while last do table.insert(via, 1, passes[last]); last = before[last] end
	return { c = c, inIt and p[3] or p[1], inIt and p[4] or p[2], key = key, pass = way, over = { p[3], p[4] }, sneak = river(p) and (ns.level or 60) < 27 or nil, jump = p.jump, up = false, via = via,
		text = p.jump and "West bank of the river\n|cff999999jump down, and out before the waterfall|r" or ("Way into %s\n|cff999999the pass between the zones|r"):format(info and readable(info.name) or "the next zone") }
end

-- Enemies far above the player's level: said on the way in, and shown for as long as they are there.
local warned = {} -- [map] = when it was last said: along a border the zone changes with every few steps
function ns.Danger()
	if not ns.db.danger or UnitOnTaxi and readable(UnitOnTaxi("player")) then return nil end
	local map = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	local low = map and HARSH[map]
	if not low or low <= (ns.level or 60) + 8 then return nil end
	local before = warned[map]
	warned[map] = GetTime()
	if not before or GetTime() - before > 600 then
		ns.Alert("Dangerous zone: the enemies here are far above your level. Stay on the road.")
	end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local to = ns.leg
	if to and to.c == c and not to.road and not to.pass and to.map and root(to.map) ~= root(map) then return nil end -- on the border, and out of here
	for _, r in ipairs(x and y and not ns.leg and ns.rows or {}) do
		local w = r.state == "open" and ns.Points(r.goal)
		if w and w.c and w.c ~= c then return ("Danger: enemies of level %d and up around here."):format(low) end -- no arrow to follow
		if w and w[1] and w.c == c and far(x, y, w[1], w[2]) < 400 then
			return ("Danger: enemies of level %d and up. This place is off the road: look around you and keep your distance."):format(low)
		end
	end
	return (ns.leg and ns.leg.road and "Danger: enemies of level %d and up. The arrow follows the road here: stay on it."
		or "Danger: enemies of level %d and up. Stay on the road; the arrow points straight, across the fields."):format(low)
end
-- Roads for zones where the straight line kills, read off a player's own map: north,west from one end to the other.
local ROADS = {
	{ c = 0, map = 1417, "Thoradin's Wall", "Hammerfall", "-846,-1597 -1165,-1727 -1485,-2436 -1540,-2487 -1569,-2523 -1561,-2616 -1569,-2703 -1501,-2721 -1453,-2728 -1413,-2789 -1379,-2854 -1348,-2897 -1300,-2940 -1278,-2998 -1285,-3077 -1302,-3142 -1281,-3192 -1247,-3235 -1209,-3271 -1177,-3304 -1156,-3383 -1185,-3451 -1165,-3505 -1117,-3531 -1057,-3534 -1012,-3541" },
	{ c = 0, map = 1417, "Thandol Span", "Hammerfall", "-2272,-2501 -1609,-2487 -1569,-2508 -1569,-2537 -1561,-2616 -1569,-2703 -1501,-2721 -1453,-2728 -1413,-2789 -1379,-2854 -1348,-2897 -1300,-2940 -1278,-2998 -1285,-3077 -1302,-3142 -1281,-3192 -1247,-3235 -1209,-3271 -1177,-3304 -1156,-3383 -1185,-3451 -1165,-3505 -1117,-3531 -1057,-3534 -1012,-3541" },
	-- Not for danger but because it winds: the way through the rock from the Wetlands into Loch Modan.
	{ c = 0, map = 1437, also = 1432, near = 18, say = "follow the tunnel", "the Wetlands", "Loch Modan", "-4086,-2619 -4093,-2429 -4024,-2368 -4008,-2392 -4053,-2456 -4092,-2466 -4369,-2465 -4419,-2480 -4451,-2670 -4466,-2683 -4677,-2699 -4708,-2711" },
	{ c = 0, map = 1417, "Thandol Span", "Thoradin's Wall", "-2272,-2501 -1609,-2487 -1569,-2508 -1540,-2487 -1485,-2436 -1165,-1727 -846,-1597" },
}
function road(x, y, to, now)
	local here = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	if not here then return nil end
	local harsh = ns.db.danger and (HARSH[here] or 0) > (ns.level or 60) + 2
	local best, off, at, out
	for n, r in ipairs(ROADS) do
		if (here == r.map and harsh or r.also and (here == r.map or here == r.also)) and to.c == r.c then
			if not r.p then
				r.p = {}
				for a, b in r[3]:gmatch("(%-?%d+),(%-?%d+)") do r.p[#r.p + 1] = { tonumber(a), tonumber(b) } end
			end
			local p = r.p
			for e = 1, 2 do -- a road that ends where they want to go
				local last = p[e == 1 and 1 or #p]
				local tail, gone = far(to[1], to[2], last[1], last[2]), far(x, y, to[1], to[2])
				local pass = r.also and to.via and to.via[1]
				if pass and far(pass[3], pass[4], p[1][1], p[1][2]) + far(pass[1], pass[2], p[#p][1], p[#p][2]) < 80 then -- through it, back
					tail, gone = e == 1 and 0 or 9999, far(x, y, last[1], last[2])
				elseif pass and far(pass[1], pass[2], p[1][1], p[1][2]) + far(pass[3], pass[4], p[#p][1], p[#p][2]) < 80 then
					tail, gone = e == 2 and 0 or 9999, far(x, y, last[1], last[2])
				end
				if tail < 260 and gone > tail + 45 then -- and not past that end already
					local function look(from, till, reach) -- the stretch the player is on
						for k = math.max(1, from), math.min(#p - 1, till) do
							local a, b = p[k], p[k + 1]
							local dx, dy = b[1] - a[1], b[2] - a[2]
							local t = math.max(0, math.min(1, ((x - a[1]) * dx + (y - a[2]) * dy) / (dx * dx + dy * dy)))
							local d = far(x, y, a[1] + dx * t, a[2] + dy * t)
							if d < reach and (not off or d < off - 5) then best, off, at, out = n, d, k, e == 2 end
						end
					end
					-- A tunnel can cross itself, one above the other: on from where they were, if they still are.
					if r.also and now and now.line == p and (now.step == 1) == (e == 2) then
						local k = now.step == 1 and now.from - 1 or now.from
						look(k - 1, k + 1, 60)
					end
					if best ~= n then look(1, #p - 1, 9999) end
				end
			end
		end
	end
	if not best then return nil end
	local r = ROADS[best]
	if off > (r.also and 60 or 400) then return nil end
	local p, step = r.p, out and 1 or -1
	local k = out and at + 1 or at
	while p[k] and far(x, y, p[k][1], p[k][2]) < (r.near or 40) do k = k + step end
	if not p[k] then return nil end -- the end of it
	local key = "road" .. best .. (out and "+" or "-") .. k
	if now and now.key == key then return now end
	local rest, i = 0, k
	while p[i + step] do rest = rest + far(p[i][1], p[i][2], p[i + step][1], p[i + step][2]); i = i + step end
	return { c = r.c, map = r.map, p[k][1], p[k][2], key = key, up = false, road = true, say = r.say, via = to.via, line = p, from = k, step = step, rest = rest + math.min(260, far(p[i][1], p[i][2], to[1], to[2])),
		text = ("%s %s\n|cff999999%s|r"):format(r.say and "Tunnel to" or "Road to", out and r[2] or r[1], r.say or "stay on the road") }
end

-- To a pass, when mountains lie between: straight at the farthest point of the real way that can be walked to about
-- straight. No path to keep to: in open land it is the pass itself, and one goes round enemies as one likes.
local ways = {}
local function waysTo(leg)
	local id = ("%d,%d,%d\t"):format(leg.c, floor(leg[1] + 0.5), floor(leg[2] + 0.5))
	if ways[id] == nil then
		local _, a = (ns.Ways or ""):find("\n" .. id, 1, true)
		local all = a and {} or false
		for text in (a and ns.Ways:sub(a + 1, ns.Ways:find("\n", a, true) - 1) or ""):gmatch("[^;]+") do
			local p = {}
			local own, line, at = text:match("^(.-)>(%d+),(%d+)$")
			for u, v in (own or text):gmatch("(%-?%d+),(%-?%d+)") do p[#p + 1] = { tonumber(u), tonumber(v) } end
			for i = tonumber(at) or 1, line and #all[tonumber(line)] or 0 do p[#p + 1] = all[tonumber(line)][i] end
			all[#all + 1] = p
		end
		ways[id] = all
	end
	return ways[id]
end
local function off(x, y, a, b)
	local dx, dy = b[1] - a[1], b[2] - a[2]
	local l = dx * dx + dy * dy
	local t = l > 0 and math.max(0, math.min(1, ((x - a[1]) * dx + (y - a[2]) * dy) / l)) or 0
	return far(x, y, a[1] + dx * t, a[2] + dy * t)
end
-- From here along the nearest of the real ways: its line, and how far along it one can walk about straight.
local function bend(x, y, all, now, most, side, more, spare)
	local p, near, at
	for _, q in ipairs(all) do
		local less = now and now.line == q and 40 or 0 -- no wavering between two
		for k = 1, #q - 1 do
			local d = off(x, y, q[k], q[k + 1]) - less
			if not near or d < near then p, near, at = q, d, k end
		end
	end
	if not near or near > most then return nil end
	local held = now and now.line == p and now.from or 0
	local aim, long, last = at + 1, 0, nil
	local me = { x, y }
	last = me
	for k = at + 1, #p do
		long, last = long + far(last[1], last[2], p[k][1], p[k][2]), p[k]
		local straight, slack = far(x, y, p[k][1], p[k][2]), k <= held and 1.8 or 1
		if long <= straight * (1 + more * slack) + spare then
			local wide = math.max(side * slack, near + 20)
			local free = true
			for i = at + 1, k - 1 do if off(p[i][1], p[i][2], me, p[k]) > wide then free = false break end end
			if free then aim = k end
		end
	end
	if side < 100 and held > aim and held < #p and at < held then aim = held end -- near the end never back again
	if aim == #p then return nil end -- nothing in between: straight there
	return p, aim
end
local function rest(p, aim, x, y)
	local d = far(p[#p][1], p[#p][2], x, y)
	for i = aim, #p - 1 do d = d + far(p[i][1], p[i][2], p[i + 1][1], p[i + 1][2]) end
	return d
end
-- The last stretch to an outpost or a town, when a mountain lies between: the same.
local clear -- once it was straight on to a town, it stays so, unless they turn away from it: no wavering
local function outpost(x, y, goal, now)
	if not ns.db.passes or not goal or goal.ship or goal.line or goal.pass or goal.road or goal.street or not goal[1] or goal[3] then return nil end
	local d = far(x, y, goal[1], goal[2])
	if d < 60 or d > 1500 then return nil end
	for _, n in pairs(ns.Taxi) do
		if n[1] == goal.c and n[4] ~= 1454 and n[4] ~= 1456 and n[4] ~= 1458 and far(goal[1], goal[2], n[2], n[3]) < 120 then -- the cities have their streets
			local all = waysTo({ c = n[1], n[2], n[3] })
			local p, aim
			if not all then return nil end
			if clear and clear.at == all then
				if d < clear.d + 60 then clear.d = math.min(clear.d, d); return nil end
				clear = nil
			end
			p, aim = bend(x, y, all, now, 250, 45, 0.1, 15)
			if not p or far(p[aim][1], p[aim][2], goal[1], goal[2]) < 60 then
				if d < 400 then clear = { at = all, d = d } end
				return nil
			end
			-- That way runs below a cliff, or behind one: straight on then, and everybody finds his own way down.
			if rest(p, aim, goal[1], goal[2]) + far(x, y, p[aim][1], p[aim][2]) > d * 2 and ns.Ground and ns.Ground[goal.c] and not ns.Straight(goal.c, x, y, p[1][1], p[1][2]) then return nil end
			local key = ("town%d:%d,%d"):format(aim, floor(p[1][1]), floor(p[1][2]))
			if now and now.key == key then return now end
			local leg = {}
			for k, v in pairs(goal) do if goal.key then leg[k] = v end end
			leg.c, leg.map, leg[1], leg[2], leg.key, leg.up, leg.npc = goal.c, goal.map, p[aim][1], p[aim][2], key, false, nil
			leg.line, leg.from, leg.step, leg.rest = p, aim, 1, rest(p, aim, goal[1], goal[2])
			local all = leg.rest + far(x, y, leg[1], leg[2])
			leg.text = goal.key and goal.text or (all > d * 1.5 and all - d > 250 and "Way to %s\n|cff999999round the mountain|r" or "Way to %s"):format(n[5])
			return leg
		end
	end
end
-- To a quest place behind a hill. Ground.lua says where one can walk, in cells of 32 yards. From the goal the way is
-- worked out backwards to the player, a little each frame, once for each goal. Then the arrow points straight at the
-- farthest place on that way that can be walked to in a straight line: at the goal itself as soon as that is possible.
local CELL = 32
local blocks = {} -- continent -> where each block begins in the text
local function cellAt(c, i, j)
	local t = blocks[c]
	if not t then
		t = {}
		blocks[c] = t
		for a, b, at in (ns.Ground and ns.Ground[c] or ""):gmatch("\n(%-?%d+),(%-?%d+)\t()") do t[a * 1000 + b] = at end
	end
	local at = t[floor(i / 16) * 1000 + floor(j / 16)]
	return at and ns.Ground[c]:byte(at + (i % 16) * 16 + j % 16) - 35 or 0
end
-- How free the way is from a cell to one beside it: 0 none, 1 free, 2 slow.
local function step(c, i, j, di, dj)
	if dj < 0 or dj == 0 and di < 0 then i, j, di, dj = i + di, j + dj, -di, -dj end
	local v = cellAt(c, i, j)
	if dj == 0 then return v % 3 elseif di == 0 then return floor(v / 3) % 3 elseif di > 0 then return floor(v / 9) % 3 end
	return floor(v / 27) % 3
end
local function cell(v) return floor(v / CELL + 0.5) end
-- What a straight walk costs, in tenths of a cell; nil where something is in the way.
local function straight(c, x, y, u, v)
	local d = far(x, y, u, v)
	local n = math.ceil(d / 12)
	local i, j, cost = cell(x), cell(y), 0
	for k = 1, n do
		local a, b = cell(x + (u - x) * k / n), cell(y + (v - y) * k / n)
		if a ~= i or b ~= j then
			local s = step(c, i, j, a - i, b - j)
			if s == 0 then return nil end
			cost = cost + (a ~= i and b ~= j and 14 or 10) * (s == 2 and 2.5 or 1)
			i, j = a, b
		end
	end
	return cost
end
ns.Straight = straight
local KEY = 8192
local field -- the one that is worked on, or ready: goal, cost and next cell of each cell
local function flood(f)
	local c, queue, cost, next, done = f.c, {}, f.cost, f.next, 0
	local last = 0
	local function push(k, d, from)
		if d <= 2400 and d < (cost[k] or 1e9) then
			cost[k], next[k] = d, from
			local q = queue[d]
			if q then q[#q + 1] = k else queue[d] = { k } end
			if d > last then last = d end
		end
	end
	for n = 1, #f.goal, 2 do
		local i, j = cell(f.goal[n]), cell(f.goal[n + 1])
		if far(f.goal[n], f.goal[n + 1], f.x, f.y) < f.near * 1.6 + 200 then
			local hit = false
			for r = 0, 2 do -- a place in a hut or under a tree may have no way of its own
				for a = -r, r do for b = -r, r do
					if math.max(math.abs(a), math.abs(b)) == r then
						local open = false
						for e = -1, 1 do for g = -1, 1 do if (e ~= 0 or g ~= 0) and step(c, i + a, j + b, e, g) > 0 then open = true end end end
						if open then hit = true; push((i + a + 4096) * KEY + j + b + 4096, r * 14, -n) end
					end
				end end
				if hit then break end
			end
		end
	end
	local px, py, room = f.x, f.y, f.near * 2.2 + 700
	local d, stop = 0, nil
	while d <= last and not (stop and d > stop) do
		local q = queue[d]
		local m = 1
		while q and q[m] do
			local k = q[m]
			m = m + 1
			if cost[k] == d and not f.set[k] then
				f.set[k] = true
				local i, j = floor(k / KEY) - 4096, k % KEY - 4096
				if k == f.me then stop = d + 120 end -- and a little further, for somebody who strays
				local gx, gy = f.goal[f.at], f.goal[f.at + 1]
				if far(i * CELL, j * CELL, px, py) + far(i * CELL, j * CELL, gx, gy) <= room then
					for a = -1, 1 do for b = -1, 1 do
						if a ~= 0 or b ~= 0 then
							local s = step(c, i, j, a, b)
							if s > 0 then push((i + a + 4096) * KEY + j + b + 4096, d + (a ~= 0 and b ~= 0 and 14 or 10) * (s == 2 and 2.5 or 1), k) end
						end
					end end
				end
				done = done + 1
				if done % 250 == 0 and coroutine.running() then coroutine.yield() end
			end
		end
		queue[d] = nil
		d = d + 1
	end
	f.ready = true
end
local digger
local function dig(f)
	field = f
	digger = digger or CreateFrame("Frame", "PathlightDigger")
	local co = coroutine.create(flood)
	digger:SetScript("OnUpdate", function(self)
		local ok = coroutine.resume(co, f)
		if not ok then f.ready, f.cost = true, {} end
		if f.ready or field ~= f then self:SetScript("OnUpdate", nil) end
	end)
end
-- What lies in a cave: the way in first. The mouth next to the nearest of its places.
local function doorOf(goal, x, y)
	if goal.door ~= nil then return goal.door end
	goal.door = false
	local best, bx, by
	for i = 1, #goal, 2 do
		local d = far(x, y, goal[i], goal[i + 1])
		if not best or d < best then best, bx, by = d, goal[i], goal[i + 1] end
	end
	local near
	for _, id in ipairs(goal.doors) do
		local m = ns.Mouths[id]
		local d = m and m[1] == goal.c and far(bx, by, m[2], m[3])
		if d and d < 350 and (not near or d < near) then near, goal.door = d, { c = goal.c, map = goal.map, m[2], m[3] } end
	end
	return goal.door
end
-- On the hill over a cave whose inside is wanted: near on the map, but the way in is elsewhere. The game says when one is indoors;
-- of a cave where it doesn't, having been at the mouth counts as being inside, until one is far away.
local went, told = nil, false -- the mouth the player was at; whether the game has called that place indoors
function ns.Above(goal, x, y)
	if not (goal and goal.deep and goal.doors) then return false end
	local into = doorOf(goal, x, y)
	if not into then return false end
	if IsIndoors and readable(IsIndoors()) then went, told = into[1], true; return false end
	local d = far(x, y, into[1], into[2])
	if d < 20 then went, told = into[1], false; return false end
	if went == into[1] and not told and d < 350 then return false end
	went = nil
	return true
end
local function hill(x, y, goal, now)
	if not ns.db.hills or not goal or goal ~= ns.Goal or goal.ship or not ns.Ground or not ns.Ground[goal.c] then return nil end
	if IsIndoors and readable(IsIndoors()) then return nil end -- the cells know the open land only
	local into = goal.doors and (not goal.deep or ns.Above(goal, x, y)) and doorOf(goal, x, y) or nil
	goal = into or goal
	local function door() -- straight at the way in
		if now and now.door == into then return now end
		return { c = into.c, map = into.map, into[1], into[2], key = "door" .. into[1], up = false, hill = true, door = into, line = { { x, y }, { into[1], into[2] } }, from = 2, step = 1, rest = 0, text = "" }
	end
	local near, at = nil, nil
	for i = 1, #goal, 2 do
		local d = far(x, y, goal[i], goal[i + 1])
		if not near or d < near then near, at = d, i end
	end
	if not near or near < (into and 20 or 60) or near > 2000 or not into and ns.Amid(x, y) then return nil end
	local c, t = goal.c, GetTime()
	local s = straight(c, x, y, goal[at], goal[at + 1])
	if s and s <= near / CELL * 15 + 15 or into and near < 60 then return into and door() or nil end -- nothing in between
	local me = (cell(x) + 4096) * KEY + cell(y) + 4096
	local f = field
	if not f or f.goal ~= goal then
		dig({ goal = goal, c = c, x = x, y = y, near = near, at = at, me = me, cost = {}, next = {}, set = {}, born = t })
		return into and door() or nil
	end
	if not f.ready then return now and now.hill and now.field == f and now or into and door() or nil end
	-- From the cell here, or the best one beside it.
	local k, best = nil, nil
	for a = -1, 1 do for b = -1, 1 do
		local q = me + a * KEY + b
		local d = f.set[q] and f.cost[q] + ((a ~= 0 or b ~= 0) and (step(c, cell(x), cell(y), a, b) > 0 and 12 or 60) or 0)
		if d and (not best or d < best) then k, best = q, d end
	end end
	if not k then
		if t - f.born > 6 then field = nil end -- off the known way: once more from here
		return into and door() or nil
	end
	if now and now.field == f and now.hill and far(x, y, now[1], now[2]) > 45 then
		local s = straight(c, x, y, now[1], now[2])
		if s and s <= best + 30 then now.rest = now.left; return now end
	end
	local p, long = {}, 0
	while k and k > 0 and #p < 400 do p[#p + 1] = { (floor(k / KEY) - 4096) * CELL, (k % KEY - 4096) * CELL, f.cost[k] }; k = f.next[k] end
	local to = -(k or -at) -- which of the goal's places it ends at
	p[#p + 1] = { goal[to], goal[to + 1], 0 }
	local aim, miss = 1, 0
	for n = 2, #p do
		local s = straight(c, x, y, p[n][1], p[n][2])
		if s and s <= (best - p[n][3]) * 1.12 + 12 then aim, miss = n, 0 else miss = miss + 1 end
		if miss > 12 then break end
	end
	if aim == #p then return into and door() or nil end
	if far(x, y, p[aim][1], p[aim][2]) < 24 and aim < #p then aim = aim + 1 end
	local left = 0
	for n = aim, #p - 1 do left = left + far(p[n][1], p[n][2], p[n + 1][1], p[n + 1][2]) end
	left = left * 0.95 -- the corners of the cells
	if f.big == nil then -- worth saying only when it is far round
		local all = left + far(x, y, p[aim][1], p[aim][2])
		f.big = all > near * 1.5 and all - near > 250
	end
	return { c = c, map = goal.map, p[aim][1], p[aim][2], key = "hill" .. p[aim][1] .. "," .. p[aim][2], up = false, hill = true, big = f.big, field = f, line = p, from = aim, step = 1, rest = left, left = left, text = "" }
end
local function approach(x, y, leg, now, target)
	if not (leg and leg.pass and leg.over) then return outpost(x, y, leg or target, now) or not leg and hill(x, y, target, now) or nil end
	if leg.sneak or leg.jump or leg.key:sub(-1) ~= "a" then return nil end
	local all = waysTo(leg)
	if not all then return nil end
	local p, aim = bend(x, y, all, now, 300, 100, 0.2, 30)
	if not p then return nil end
	local key = leg.key .. "way" .. aim .. ":" .. floor(p[1][1]) .. "," .. floor(p[1][2])
	if now and now.key == key then return now end
	return { c = leg.c, map = leg.map, p[aim][1], p[aim][2], key = key, pass = leg.pass, over = leg.over, via = leg.via, up = false,
		line = p, from = aim, step = 1, rest = rest(p, aim, leg[1], leg[2]), text = leg.text }
end

function ns.GhostLeg(x, y, c, target, now)
	local leg = through(x, y, c, target, now)
	return road(x, y, leg or target, now) or approach(x, y, leg, now, target) or leg
end
-- Flagged for PvP while dead: a ghost cannot be attacked, so the time is best waited out as one.
function ns.Flagged()
	if not (UnitIsPVP and readable(UnitIsPVP("player"))) then return "" end
	local ms = GetPVPTimer and readable(GetPVPTimer())
	if type(ms) ~= "number" or ms <= 0 or ms > 300000 then return "" end -- switched on for good: no use in waiting
	return (" |cffff5040You are flagged for PvP (%s left). Stay a ghost until that is over: only then come back to life.|r"):format(ns.Clock(ms / 1000))
end
function ns.Sneaks() -- a rogue, or a druid who has learned Prowl
	local class, fn = select(2, UnitClass("player")), IsPlayerSpell or IsSpellKnown
	return class == "ROGUE" or class == "DRUID" and fn and readable(fn(5215)) and true or false
end

-- A druid far from home, with the goal in Kalimdor: the teleport and the free flight, when that is not much slower.
-- It costs nothing, is safe, and one can leave the keyboard.
function ns.GladeHome(c, target, cost)
	if c == 1 or target.c ~= 1 or select(2, UnitClass("player")) ~= "DRUID" then return false end
	local fn, n = IsPlayerSpell or IsSpellKnown, ns.Taxi[BLUFF]
	if not (fn and readable(fn(TELEPORT))) or glade(target.c, target[1], target[2]) then return false end
	local s = ns.FlightTime(PERCH, BLUFF) or 546
	return 60 + BOARD + s + way(1, n[2], n[3], target[1], target[2], ns.db.taxi) < cost * 1.25
end

-- BOOKS: item, quest, map, place, from which level it is wise, side, title, where, and in a cave its mouth and the place itself. Made by source/books.py.
ns.BookText = [==[
203755	79092	1429	65.4,70.1	8	A	Archmage Theocritus' Research Journal	in the Tower of Azora, on a table upstairs
203754	79091	1455	76.2,10.7	1	A	Archmage Antonidas: The Unabridged Autobiography	on the table in the Hall of Explorers
208860	79093	1436	52.7,53.8	10	A	Rumi of Gnomeregan: The Collected Works	in the inn, behind the innkeeper
209845	78142	1436	45.4,70.5	16		Bewitchments and Glamours	in the first house on the left in Moonbrook
209849	78147	1431	16.7,28.5	28		Crimes Against Anatomy	in the crypt below Raven Hill, among elite undead
209850	78148	1432	77.5,14.1	18		Runes of the Sorcerer-Kings	in the ogre cave, down the left path
209848	78146	1437	33.6,47.9	25		Goaz Scrolls	at the bottom of the excavation, in an urn
208185	79095	1420	59.5,52.3	1	H	The Apothecary's Metaphysical Primer	in the alchemist's house in Brill
210177	79096	1421	43.4,41.2	10	H	Ataeric: On Arcane Curiosities	in the crypt of The Sepulcher
209844	78127	1421	63.5,63.1	18		The Dalaran Digest	on a bookshelf in the town hall of Ambermill, among mages
209847	78145	1413	56.3,8.8	17		Arcanic Systems Manual	in the control room up on the oil rig
208800	79097	1413	62.7,36.3	10		Baxtan: On Destructive Magics	in Gazlowe's house in Ratchet
209846	78143	1413	46.0,36.5	18		Secrets of the Dreamers	scrolls at the far end of the cave, not in the dungeon	63,-620,-2375
209843	78124	1439	59.6,22.2	17		Nar'thalas Almanac	on the stairs down into the Ruins of Mathystra
209851	78149	1442	74.4,85.7	18		Fury of the Land	in a tent at Grimtotem Post
207972	79094	1454	38.6,78.4	1	H	The Lessons of Ta'zo	on the tablet in the Valley of Spirits
213165	79535	1434	41.5,50.9	33		Basilisks: Should Petrification be Feared?	on a table by the Crystalvein Mine
215683	79947	1441	34.2,40.0	30		Geomancy: The Stone-Cold Truth	in the largest hut up on Darkcloud Pinnacle
215815	79948	1416	48.4,57.6	34		Defensive Magics 101	in the ogre tower, behind the crates
215816	79949	1417	73.3,65.1	34		A Web of Lies: Debunking Myths and Legends	by a tent in Witherbark Village
215820	79951	1418	56.8,39.5	37		Mummies: A Guide to the Unsavory Undead	in the crypt on the hill, the way up is at 56, 45
215822	79952	1445	57.1,20.9	35		RwlRwlRwlRwl!	at the east end of the murloc camp
215817	79950	1443	55.1,26.2	35		Demons and You	on a bench in the main hall of Thunder Axe Fortress
220345	81947	1435	70.1,51.8	42		Sanguine Sorcery	high up at the back of the temple
220353	81956	1419	55.4,32.2	45		Conjurer's Codex	on the way between Dreadmaul Hold and Nethergarde
220352	81955	1427	37.8,49.5	43		A Mind of Metal	on a table in the dwarves' tent in the pit
220350	81954	1425	36.0,72.8	46		Venomous Journeys	at the first pyramid of Shadra'Alor, near elite trolls
228141	84402	1422	69.4,72.8	52		Necromancy 101	in the house on Caer Darrow, at the top
228132	84395	1422	38.3,54.6	50		Undead Potatoes	in Janice Felstone's farmhouse, up the stairs
228135	84398	1423	71.9,48.1	50		A Study of the Light	in Light's Hope Chapel, back left
228138	84400	1423	47.3,42.3	52		The Knight and the Lady	in the burnt house by the lake
220348	81952	1447	20.8,62.0	45		Everyday Etiquette	on a crate by a hut in the Haldarr camp
220346	81949	1446	72.6,47.8	44		Legends of the Tidesages	on a bookshelf in the middle house of Lost Rigger Cove
228134	84397	1448	65.2,3.2	50		Northern Kalimdor - A Comprehensive Guide	by the bridge in Timbermaw Hold
228136	84399	1452	60.7,37.7	50		Ka-Boom!	on the shelf behind the alchemist in Everlook
]==]
-- A library book beside the way that the character has not found yet.
local books, stood
local function shelf()
	if not books then
		books = {}
		local side = readable(UnitFactionGroup and UnitFactionGroup("player")) == "Alliance" and "A" or "H"
		for line in ns.BookText:gmatch("[^\n]+") do
			local item, q, map, px, py, min, who, title, where, cave = line:match("^(%d+)\t(%d+)\t(%d+)\t([%d.]+),([%d.]+)\t(%d+)\t(%a?)\t([^\t]+)\t([^\t]+)\t?(.*)$")
			local mouth, ix, iy = (cave or ""):match("(%d+),(%-?%d+),(%-?%d+)")
			local F = item and ns.F[tonumber(map)]
			if F and (who == "" or who == side) then
				books[#books + 1] = { c = F[1], map = tonumber(map), F[4] + (F[5] - F[4]) * py / 100, F[2] + (F[3] - F[2]) * px / 100,
					item = tonumber(item), q = tonumber(q), min = tonumber(min), title = title, where = where,
					px = tonumber(px), py = tonumber(py), mouth = tonumber(mouth), ix = tonumber(ix), iy = tonumber(iy) }
			end
		end
	end
	return books
end
local function missing(b) -- neither handed in nor in the bags or the bank
	if ns.completed(b.q) then return false end
	local fn = C_Item and C_Item.GetItemCount or GetItemCount
	return (fn and tonumber(readable(fn(b.item, true))) or 0) == 0
end
function ns.BooksOn(map) -- for the map: those still to find there
	local t = {}
	for _, b in ipairs(ns.db.books and ns.db.bookPins and ns.BookText and shelf() or {}) do
		if b.map == map and (ns.level or 1) >= b.min and missing(b) then t[#t + 1] = b end
	end
	return t
end
function ns.BookTo(b) -- asked for on the map
	if ns.noBook then ns.noBook[b.item] = nil end
	stood = nil
	return PathlightTo({ name = b.title, map = b.map, x = b.px, y = b.py })
end
function ns.BookBack() -- Back: one that was skipped, or given up, is led to again
	local b = ns.goneBook
	if not (b and ns.db.books and ns.noBook and ns.noBook[b.item] and missing(b)) then return false end
	ns.noBook[b.item], ns.goneBook, stood = nil, nil, nil
	ns.toldBook = {}
	return true
end
local function book(x, y, c, target)
	if not ns.db.books or not ns.BookText then return nil end
	if InCombatLockdown and InCombatLockdown() then return ns.book end
	local books, within = shelf(), IsIndoors and readable(IsIndoors()) and true or false
	local rest = c == target.c and target[1] and far(x, y, target[1], target[2])
	local best, bestD
	for _, b in ipairs(books) do
		if b.c == c and (ns.level or 1) >= b.min and not (ns.noBook and ns.noBook[b.item]) then
			local d, now = far(x, y, b[1], b[2]), ns.book and ns.bookNow == b.item
			if b.mouth and within then d = math.min(d, far(x, y, b.ix, b.iy)) end
			local go = d < (b.mouth and within and (now and 500 or 350) or now and 260 or 180) -- a cave can lead far away from both ends
			if not go and rest and d < 450 and not b.mouth then go = d + far(b[1], b[2], target[1], target[2]) - rest < (now and 300 or 200) end
			if go and (not best or d < bestD) and missing(b) then best, bestD = b, d end
		end
	end
	if not best then stood = nil; return nil end
	if best.mouth then bestD = within and far(x, y, best.ix, best.iy) or 99 end
	if bestD < 12 then -- long at the spot and still without it
		stood = stood or GetTime()
		if GetTime() - stood > 60 then ns.noBook = ns.noBook or {}; ns.noBook[best.item], ns.goneBook, stood = true, best, nil; return nil end
	else stood = nil end
	if ns.book and ns.bookNow == best.item then return ns.book end
	ns.bookNow = best.item
	if not (ns.toldBook and ns.toldBook[best.item]) then
		ns.toldBook = ns.toldBook or {}
		ns.toldBook[best.item] = true
		ns.Alert(("Library book close by: %s, %s."):format(best.title, best.where))
	end
	ns.bookAt = best
	return { c = c, map = best.map, best.ix or best[1], best.iy or best[2], mouth = best.mouth, title = best.title, low = best.mouth and "in the cave" or nil, key = "book" .. best.item, up = false,
		text = ("%s\n|cff999999library book|r"):format(best.title),
		say = ("Library book close by: %s, %s. Or press Skip."):format(best.title, best.where) }
end

---------------------------------------------------------------- out of a city, along its streets
-- Walk.lua knows the ways from everywhere in a city to its gates: places, and for each the one farthest on that lies
-- in a straight line. The arrow goes from one to the next, till the gate is behind the player.
local cities = {}
local function city(map)
	local t = ns.Streets and ns.Streets[map]
	if not t then return nil end
	local s = cities[map]
	if s then return s end
	s = { name = t[1], c = t[3] }
	local side, height = t[2]:match("^([<>])(%d+)$")
	height = tonumber(height)
	for i = 4, #t do
		local g = { name = t[i][1], t[i][2], t[i][3], x = {}, y = {}, aim = {}, left = {}, lift = {}, inside = {} }
		local n = 0
		for x, y, z, a, l in t[i][4]:gmatch("(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+)") do
			n, a = n + 1, tonumber(a)
			z = tonumber(z)
			g.x[n], g.y[n], g.aim[n], g.left[n], g.lift[n] = tonumber(x), tonumber(y), math.abs(a), tonumber(l), a < 0
			-- With one floor above the other: which of them is the city.
			g.inside[n] = side == nil or side == ">" and z > height or side == "<" and z < height
		end
		s[#s + 1] = g
	end
	cities[map] = s
	return s
end
local function nearest(g, x, y, within, less, more) -- the place next to the player: its number, how far off it is
	local best, bestD
	for i = 1, #g.x do
		if (within == nil or g.inside[i] == within) and (g.aim[i] ~= i or g.left[i] < 20) and (not more or g.left[i] >= less and g.left[i] <= more) then
			local d = (g.x[i] - x) ^ 2 + (g.y[i] - y) ^ 2
			if not bestD or d < bestD then best, bestD = i, d end
		end
	end
	return best, bestD and math.sqrt(bestD) or 1e6
end
local function street(x, y, c, target, leg, now)
	if not ns.db.streets then return nil end
	local here = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	local dest = leg or target
	if not dest[1] or leg and leg.npc and leg.up == nil and leg.map == here then return nil end
	-- Outside already, but still on the way from the gate: up from the lift, or along the river.
	local map = here and ns.Streets and ns.Streets[here] and here or now and now.street
	local s = map and city(map)
	if not s or s.c ~= c or dest.c and dest.c ~= c or dest.map == map then return nil end
	local two = ns.Streets[map][2] ~= ""
	local within = nil
	if two then within = here == map end
	local best, at, bestD, on
	for k, g in ipairs(s) do
		local i, off
		-- Where a ramp winds over itself the place alone does not tell the floor: on from where the player just was.
		if now and now.street == map and now.gate == k then i, off = nearest(g, x, y, within, math.min(now.left - 45, now.next - 5), now.left + 1) end
		local along = i and off <= 22
		if not along then i, off = nearest(g, x, y, within) end
		if i and off < (here == map and 120 or 45) then
			local beyond = far(g[1], g[2], dest[1], dest[2])
			if leg and leg.pass then beyond = math.min(beyond, far(g[1], g[2], leg.over[1], leg.over[2])) end
			-- A pass between zones that begins right here: just that one.
			local d = off + g.left[i] + (beyond < 30 and 0 or beyond * 1.35)
			if now and now.street == map and now.gate == k then d = d * 0.95 end
			if not bestD or d < bestD then best, at, bestD, on = k, i, d, along end
		end
	end
	if not best then return nil end
	local g = s[best]
	if g.left[at] < 20 or far(x, y, g[1], g[2]) < 25 then return nil end -- through the gate
	local to, lift = at, false
	for _ = 1, 12 do -- not to a place the player stands on
		local n = g.aim[to]
		if n == to then break end
		lift, to = g.lift[to], n
		if lift or far(x, y, g.x[to], g.y[to]) > 14 then break end
	end
	local key = "street" .. map .. ":" .. best .. ":" .. to .. (lift and "l" or "")
	local under = leg and leg.key or "-"
	-- Never back to a place already passed, as long as the player keeps to the street.
	if on and now.over == under and now.next < g.left[to] then now.left = g.left[at]; return now end
	if now and now.key == key and now.over == under then now.left = g.left[at]; return now end -- "next": how far it still is from there
	local line, k = { { g.x[to], g.y[to] } }, to -- the rest of the streets, for the map
	while g.aim[k] ~= k and #line < 80 do k = g.aim[k]; line[#line + 1] = { g.x[k], g.y[k] } end
	line[#line + 1] = { g[1], g[2] }
	return { c = c, left = g.left[at], next = g.left[to], line = line, from = 1, step = 1, out = { g[1], g[2] }, map = target.map, g.x[to], g.y[to], key = key, up = false, street = map, gate = best, over = under, under = leg, via = leg and leg.via, 
		text = ("%s %s\n|cff999999%s|r"):format(here == map and "Way out of" or "Way from", s.name, lift and "take the lift" or g.name) }
end
---------------------------------------------------------------- through caves
-- Caves.lua has the ways in each cave as a tree: every point knows the one before it, and the first is the mouth. From where the
-- player stands the way goes up the tree, and down again to what is wanted; or to the mouth, when that lies outside.
local caves = {}
local function cave(id)
	local t = caves[id]
	if t then return t end
	t = {}
	for x, y, b, e in (ns.Caves and ns.Caves[id] or ""):gmatch("(%-?%d+),(%-?%d+),(%d+),(%d)") do
		b = tonumber(b)
		local n = { tonumber(x), tonumber(y), up = b > 0 and b or nil, bend = e == "1" }
		n.deep = n.up and t[n.up].deep + far(n[1], n[2], t[n.up][1], t[n.up][2]) or 0
		t[#t + 1] = n
	end
	caves[id] = t
	return t
end
local function beside(t, x, y, was) -- the point next to a place; after a moment ago (was) only one that can be reached from there
	local best, bestD
	for i, n in ipairs(t) do
		local d = far(x, y, n[1], n[2])
		if (not bestD or d < bestD) and (not was or math.abs(n.deep - t[was].deep) < 45) then best, bestD = i, d end
	end
	return best, bestD or 1e6
end
local function trail(t, a, b) -- the points from a to b
	local up, seen, down = {}, {}, {}
	local k = a
	while k do up[#up + 1] = k; seen[k] = #up; k = t[k].up end
	k = b
	while k and not seen[k] do table.insert(down, 1, k); k = t[k].up end
	if not k then return nil end
	local p = {}
	for i = 1, seen[k] do p[i] = up[i] end
	for _, n in ipairs(down) do p[#p + 1] = n end
	return p
end
local inCave, atPoint -- the cave the player is in, and the point he was at
-- Two caves can lie above each other, and the game doesn't say how high one is: the one with what is wanted comes first, and a
-- large one before a niche of a few steps.
local function nearest(x, y, c, want)
	local id, at, off, worth
	for i in pairs(ns.Caves) do
		local m = ns.Mouths[i]
		if m and m[1] == c and far(x, y, m[2], m[3]) < 900 then
			local t = cave(i)
			local k, d = beside(t, x, y)
			if k and d < 25 then
				local v = d - math.min(#t, 20) / 2
				for n = 1, #want, 2 do
					local door = ns.Doors and ns.Doors[i]
					door = door and far(want[n], want[n + 1], door[3], door[4]) < 5
					if door or select(2, beside(t, want[n], want[n + 1])) < 12 then v = v - 30 break end
				end
				if not worth or v < worth then id, at, off, worth = i, k, d, v end
			end
		end
	end
	return id, at, off
end
-- What the arrow wants in this cave: nothing, when it stands outside (on the hill above, perhaps).
local NONE = {}
local function wanted(c, target, leg)
	if leg then return leg.mouth and leg.mouth == inCave and leg or NONE end
	if not target or target.c ~= c then return NONE end
	if target.outside then
		for _, door in pairs(ns.Doors or NONE) do
			for n = 1, #target, 2 do if far(target[n], target[n + 1], door[3], door[4]) < 5 then return target end end
		end
		return NONE
	end
	return target
end
local function tunnel(x, y, c, target, leg, now)
	if not (ns.db.tunnels and ns.Caves and IsIndoors and readable(IsIndoors())) then inCave, atPoint = nil, nil; return nil end
	local t, at, off
	local want = wanted(c, target, leg)
	if inCave then
		t = cave(inCave)
		at, off = beside(t, x, y, atPoint)
		if off > 22 then at, off = beside(t, x, y) end
		if off > 40 then inCave = nil
		elseif off > 12 then -- in another one all along?
			local id, k, d = nearest(x, y, c, want)
			if id and id ~= inCave and d < off - 6 then inCave, t, at, off = id, cave(id), k, d end
		end
	end
	if not inCave then
		inCave, at, off = nearest(x, y, c, want)
		t = inCave and cave(inCave)
	end
	if not inCave then atPoint = nil; return nil end
	if now and now.cave and now.within == inCave and far(x, y, now[1], now[2]) < 8 then at = now.n end -- at the bend it led to: on from there
	atPoint = at
	-- Is it in here? The place of it with the shortest way.
	local to, way
	want = wanted(c, target, leg)
	local door = ns.Doors and ns.Doors[inCave] -- to a dungeon: what is wanted lies behind its portal, at the end of the cave
	for i = 1, #want, 2 do
		local wx, wy = want[i], want[i + 1]
		if door and far(wx, wy, door[3], door[4]) < 5 then wx, wy = door[1], door[2] end
		local j, d = beside(t, wx, wy)
		if j and d < 25 and not (j == 1 and d > 12) then
			local p = trail(t, at, j)
			if p and (not way or #p < #way) then to, way = j, p end
		end
	end
	if way and #way <= 2 then return nil end -- right here
	local out = not way
	if out then to, way = 1, trail(t, at, 1) end
	if not way or out and far(x, y, t[1][1], t[1][2]) < 10 then return nil end
	-- The next bend, but not one that is reached already.
	local k = 1
	if way[2] and far(x, y, t[way[2]][1], t[way[2]][2]) <= far(t[at][1], t[at][2], t[way[2]][1], t[way[2]][2]) + 2 then k = 2 end
	while k < #way and (far(x, y, t[way[k]][1], t[way[k]][2]) < 8 or not t[way[k]].bend) do k = k + 1 end
	local aim, line, rest = t[way[k]], {}, 0
	for i = k, #way do
		line[#line + 1] = { t[way[i]][1], t[way[i]][2] }
		if i > k then rest = rest + far(t[way[i]][1], t[way[i]][2], t[way[i - 1]][1], t[way[i - 1]][2]) end
	end
	local key = "cave" .. inCave .. ":" .. way[k] .. (out and "o" or "i")
	if now and now.cave and now.within == inCave and now.goes == to then
		-- Keeps to the bend it chose while one comes closer to it, and doesn't turn back because another place is a step nearer.
		local d = far(x, y, now[1], now[2])
		now.close = math.min(now.close or d, d)
		if now.key == key or now.rest < rest and d >= 8 and d < now.close + 8 then now.under = leg; return now end
	end
	local m = ns.Mouths[inCave]
	return { c = c, map = target and target.map, aim[1], aim[2], key = key, up = false, cave = true, hill = not out or nil, within = inCave, goes = to, n = way[k], line = line, from = 1, step = 1, rest = rest,
		out = out and { m[2], m[3] } or nil, under = leg, text = not out and leg and leg.text or "Way out of the cave\n|cff999999follow the arrow from bend to bend|r" }
end
local plan
local SNEAK = { DRUID = "The short way, past enemies up to level 30: stay in cat form with Prowl, and go around them.",
	ROGUE = "The short way, past enemies up to level 30: stay in Stealth, and go around them." }
function ns.Leg(x, y, c, target, now)
	-- Out of the gate and on the way to the next zone: the game may call the strip between by a third zone's name.
	if now and now.street and now.under and now.under.pass and not UnitOnTaxi("player") then
		local here = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
		local s = here ~= now.street and street(x, y, c, target, now.under, now)
		if s then return s, now.under.sneak and SNEAK[ns.class] or nil end
	end
	local leg, say = plan(x, y, c, target, now and (now.street or now.cave) and now.under or now and not now.cave and now or nil)
	if UnitOnTaxi and readable(UnitOnTaxi("player")) then return leg, say end
	if leg == nil and ns.homeward then return leg, say end -- the Hearthstone needs no streets
	if leg and leg.mouth and not (IsIndoors and readable(IsIndoors())) then -- below the ground: to the way in, not to the spot above
		local m = ns.Mouths[leg.mouth]
		local key = "down" .. leg.mouth
		if now and now.key == key then now.under = leg; return now, say end
		return { c = c, map = leg.map, m[2], m[3], key = key, up = false, cave = true, under = leg, rest = 0, text = ("%s\n|cff999999%s: go in here|r"):format(leg.npc or leg.title, leg.low) }, say
	end
	local inside = target and target[1] and tunnel(x, y, c, target, leg, now)
	if inside then return inside, say end
	local s = target and target[1] and street(x, y, c, target, leg, now)
	if leg and leg.sneak then say = SNEAK[ns.class] or say end
	return s or leg, say
end
-- Where to go first on the way to `target` from here, or nil to walk straight on; and a line about it.
-- `now` is the present choice: it is kept unless another is clearly quicker, so the arrow does not waver.
function plan(x, y, c, target, now)
	ns.picking = nil
	if UnitOnTaxi and readable(UnitOnTaxi("player")) then ns.homeward, ns.errand, ns.homing, ns.book, ns.fetching = nil, nil, nil, nil, nil; return nil end
	local who = c == target.c and target[1] and ns.Escort(ns.cur)
	if who and far(x, y, target[1], target[2]) < 1500 then -- no shop, no book, nothing: he doesn't wait
		ns.homeward, ns.errand, ns.homing, ns.book, ns.fetching = nil, nil, nil, nil, nil
		return nil, ("Stay close to %s. Shops and other quests can wait."):format(who)
	end
	if ns.db.paths then
		local id = newPath(x, y, c, now and now.pick, target, through(x, y, c, target, now))
		if id then
			ns.picking = id
			local n = ns.Taxi[id]
			local first = not ns.db.taxiSeen[c]
			local say = (first and "Talk to the flight master in %s first: you get the flight point, and Pathlight sees which flights you have here. Or press Skip."
				or "New flight path on the way: %s. Talk to the flight master, or press Skip."):format(n[5])
			if n[4] == 1458 then say = say .. " He is inside the city: take the lift down." end
			if now and now.pick == id then return now, say end
			local along = road(x, y, { c = n[1], n[2], n[3] }, now)
			if along then return along, say end
			local leg = { c = n[1], map = n[4], n[2], n[3], pick = id, key = "pick" .. id, npc = n[6] ~= "" and n[6] or nil, 
				text = ("Flight master: %s\n|cff999999new flight path|r"):format(n[5]) }
			if n[4] == 1458 then leg.up = false end -- the city lies deep below: "higher up" would only confuse outside
			return leg, say
		end
	end
	local b = ns.Below(target)
	if b and b[1] == c and far(x, y, b[7], b[8]) < 700 then -- the way down first, until the game names the room
		local room = GetMinimapZoneText and readable(GetMinimapZoneText())
		if not (type(room) == "string" and room:find(b[9], 1, true)) then
			ns.homeward = nil
			local key = "below" .. b[9]
			return now and now.key == key and now or { c = c, map = target.map, b[7], b[8], key = key, up = false,
				text = ("Way down: %s\n|cff999999%s|r"):format(b[9], b[10]) }, ("%s is %s. First to %s."):format(ns.TargetName or "Who you look for", b[10], b[11])
		end
	end
	ns.homing = homing(x, y, c)
	if ns.homing then
		ns.homeward = nil
		return ns.homing, ns.homing.say
	end
	ns.fetching = fetch(x, y, c)
	if ns.fetching then
		ns.homeward = nil
		return ns.fetching, ns.fetching.say
	end
	ns.errand = errand(x, y, c, target)
	if ns.errand then
		ns.homeward = nil
		return ns.errand, (ns.errand.why == "your bags are full" and "First to a shop: stop at %s, %s. Or press Skip." or "A long way ahead: stop at %s first, %s. Or press Skip."):format(named(ns.errand.npc), ns.errand.why)
	end
	ns.book = book(x, y, c, target)
	if ns.book then
		ns.homeward = nil
		return ns.book, ns.book.say
	end
	local leg, say, cost = nil, nil, nil
	if ns.db.fly then
		leg, say = druid(x, y, c, target)
		if say then ns.homeward = nil; return leg, say end
	end
	if ns.db.fly then leg, say, cost = ride(x, y, c, target, now) end
	if ns.db.fly and cost and ns.GladeHome(c, target, cost) then
		ns.homeward = nil
		return nil, "Cast Teleport: Moonglade. From there Bunthen Plainswind flies you to Thunder Bluff for free."
	end
	if ns.db.hearth and not ns.KeepStone() then
		local home = hearth(x, y, c, target, cost)
		if home then ns.homeward = home; return nil, ("Use your Hearthstone: it brings you to %s."):format(home) end
	end
	ns.homeward = nil
	-- To a flight master or a ship in the next zone, out of one that kills: by the pass and the road as well.
	local here = leg and ns.db.danger and C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	if here and leg.c == c and (HARSH[here] or 0) > (ns.level or 60) + 2 then leg = through(x, y, c, leg, now) or leg end
	leg = leg or through(x, y, c, target, now)
	if not (leg and leg.ship) then leg = road(x, y, leg or target, now) or approach(x, y, leg, now, target) or leg end
	return leg, say
end

-- The flight map lists the points this character has. It is the only place the game tells.
local function learn()
	local map = GetTaxiMapID and GetTaxiMapID()
	local nodes = map and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and C_TaxiMap.GetAllTaxiNodes(map)
	local S = Enum and Enum.FlightPathState
	local here, there = S and S.Current or 0, S and S.Reachable or 1
	for _, n in ipairs(type(nodes) == "table" and nodes or {}) do
		local p = ns.Taxi[n.nodeID]
		if p and (n.state == here or n.state == there) then
			ns.db.taxi[n.nodeID], ns.db.taxiSeen[p[1]] = true, true
		end
	end
	ns.Refresh()
end

-- The flight master beside the player: talking to one always gives its own point.
local function here()
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) then return end
	for id, n in pairs(ns.Taxi) do
		if n[1] == c and far(x, y, n[2], n[3]) < 30 then ns.db.taxi[id] = true end
	end
end

-- The place on the open flight map that the plan flies to: its number there, if it can be reached.
local function slotOf(node)
	local map = GetTaxiMapID and GetTaxiMapID()
	local nodes = map and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and C_TaxiMap.GetAllTaxiNodes(map)
	for _, n in ipairs(type(nodes) == "table" and nodes or {}) do
		local i = n.nodeID == node and n.slotIndex
		if i and i >= 1 and i <= (NumTaxiNodes and NumTaxiNodes() or 0)
			and (not TaxiNodeGetType or TaxiNodeGetType(i) == "REACHABLE") then return i end
	end
end

local pin
function ns.FlightMap(shift, closed)
	if pin then pin:Hide() end
	if closed or not (NumTaxiNodes and NumTaxiNodes() > 0) then return end
	local leg = ns.leg
	local slot = leg and leg.to and slotOf(leg.to)
	if not slot then return end
	local button = _G["TaxiButton" .. slot]
	if ns.db.flyPin and button then
		if not pin then
			pin = CreateFrame("Frame")
			pin:SetSize(34, 34)
			local t = pin:CreateTexture(nil, "OVERLAY")
			t:SetAllPoints()
			t:SetTexture("Interface\\AddOns\\Pathlight\\pin")
			pin.label = pin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			pin.label:SetPoint("BOTTOM", pin, "TOP", 0, 1)
		end
		pin:SetParent(button)
		pin:SetFrameLevel((button:GetFrameLevel() or 1) + 5)
		pin:ClearAllPoints()
		pin:SetPoint("BOTTOM", button, "CENTER", 0, 2)
		pin.label:SetText(ns.Taxi[leg.to][5])
		pin:Show()
	end
	if ns.db.autoFly and not ns.Pad and not shift and not IsShiftKeyDown() then
		local cost = TaxiNodeCost and tonumber(TaxiNodeCost(slot)) or 0
		if cost > (GetMoney and GetMoney() or 0) then
			ns.Say("you can't afford the flight to " .. ns.Taxi[leg.to][5] .. ".")
		else
			TakeTaxiNode(slot)
		end
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("TAXIMAP_OPENED")
f:RegisterEvent("TAXIMAP_CLOSED")
f:RegisterEvent("UI_INFO_MESSAGE")
f:SetScript("OnEvent", function(_, e, _, msg)
	if not ns.steps then return end
	if e == "TAXIMAP_OPENED" then
		here(); learn(); note()
		local by = IsShiftKeyDown() -- held: no flight is taken for you
		C_Timer.After(0.2, function() ns.FlightMap(by) end) -- once the arrow has planned with what was learned
	elseif e == "TAXIMAP_CLOSED" then ns.FlightMap(nil, true)
	elseif ERR_NEWTAXIPATH and msg == ERR_NEWTAXIPATH then here(); ns.Refresh() end -- "New flight path discovered!"
end)

---------------------------------------------------------------- the Cozy Sleeping Bag's experience
-- Asks the game only when something on the player changes, and then waits for the end with one timer.
local BAG, RESTED, SOON = 211527, 429959, 300
local ends, turn, said = nil, 0, nil -- when the buff ends; the newest timer; which end was told about
local restCheck
local function restSay()
	if not ns.db or not ns.db.rested or not ends or said == ends then return end
	if (tonumber(readable(UnitLevel("player"))) or 1) >= 60 then return end
	if ((C_Item and C_Item.GetItemCount and tonumber(readable(C_Item.GetItemCount(BAG)))) or 0) < 1 then return end
	if InCombatLockdown() then return C_Timer.After(5, restSay) end
	local left = ends - GetTime()
	said = ends
	local get = C_Container and C_Container.GetItemCooldown or GetItemCooldown
	local from, long = 0, 0
	if get then from, long = get(BAG) end
	from, long = tonumber(readable(from)) or 0, tonumber(readable(long)) or 0
	local cd = long > 2 and from + long - GetTime() or 0
	ns.Alert(("Your sleeping bag's extra experience %s. %s"):format(left > 0 and ("ends in %d min"):format(math.max(1, math.floor(left / 60 + 0.5))) or "has ended",
		cd > 0 and ("The bag is ready again in %d min."):format(math.ceil(cd / 60)) or "Lie down for 3 minutes when you are somewhere safe."))
end
function restCheck()
	local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
	local ok, a = pcall(get or tostring, RESTED)
	a = ok and get and readable(a)
	local at = type(a) == "table" and tonumber(readable(a.expirationTime)) or nil
	if at and at <= 0 then at = nil end
	if not at then turn, ends = turn + 1, nil return end -- run out or taken off
	if ends and math.abs(at - ends) < 2 then return end
	ends, turn = at, turn + 1
	local mine = turn
	C_Timer.After(math.max(1, at - GetTime() - SOON), function() if mine == turn then restSay() end end)
end
local rest, due = CreateFrame("Frame"), false
rest:RegisterEvent("PLAYER_ENTERING_WORLD")
if rest.RegisterUnitEvent then rest:RegisterUnitEvent("UNIT_AURA", "player") else rest:RegisterEvent("UNIT_AURA") end
rest:SetScript("OnEvent", function(_, e, unit)
	if due or e == "UNIT_AURA" and unit ~= "player" then return end
	due = true
	C_Timer.After(2, function() due = false restCheck() end)
end)

---------------------------------------------------------------- when the zeppelin comes
-- Each sails a fixed round, so one ride tells all the later times. The game does not say where a ship is, but it shows
-- when it carries the player: they move without walking. Only Pathlight's own rides count; nothing is sent to anybody.
-- ns.db.sail: { [line] = { [side] = when it left there, trip = seconds from the first side to the second } }.
local ROUND = { Frezza = 356.284, ["Snurk Bucksquick"] = 303.463, ["Hin Denburg"] = 333.044 } -- seconds
local DOCKED, WEEK = 60, 604800
local shift -- from the game's own clock to the server's, which only gives whole seconds
local function clock()
	local s = GetServerTime()
	local d = s - GetTime()
	if not shift or d > shift or d < shift - 5 then shift = d end
	return GetTime() + shift
end
local function sailed(line) -- what is known, unless the servers went down for the week since
	local k = ns.db.sail and ns.db.sail[line]
	if not k then return nil end
	local left = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset and C_DateAndTime.GetSecondsUntilWeeklyReset()
	if type(left) == "number" and math.max(k[2] or 0, k[3] or 0) < clock() + left - WEEK then ns.db.sail[line] = nil; return nil end
	return k
end
-- Seconds until it leaves from that side, and whether that is half a guess; nil when not known.
function ns.Sails(line, side)
	local k, cycle = sailed(line), ROUND[line]
	if not k then return nil end
	local t, guess = k[side], false
	if not t then
		local other = 5 - side
		local trip = k.trip and (side == 3 and k.trip or cycle - 2 * DOCKED - k.trip)
		t, guess = k[other] + (trip or cycle / 2 - DOCKED) + DOCKED, not trip
	end
	return cycle - (clock() - t) % cycle, guess
end
function ns.LegText(leg)
	local s = leg.ship
	if not (s and ns.db.sailTime) then return leg.text end
	if ns.aboard == s[1] then return ("On the zeppelin\n|cff999999to %s|r"):format(s[3]) end
	local left, guess = ns.Sails(s[1], s[2])
	if not left then return leg.text end
	local about = guess and "about " or ""
	local say = left <= DOCKED and "|cff66ff66here, leaves in " .. about .. ns.Clock(left) .. "|r" or "|cffffd100comes in " .. about .. ns.Clock(left - DOCKED) .. "|r"
	return ("%s|cff999999, |r%s"):format(leg.text, say)
end

local ride_ = {} -- still: where and since when they stand; from: the dock they left; carried: when last moved by the ship
local function docks(c, x, y, reach) -- the zeppelin docks close by: { ship, side, distance }
	local out
	for _, s in ipairs(ns.Ships) do
		if ROUND[s[2][6] or ""] then
			for e = 2, 3 do
				local d = s[e][1] == c and far(x, y, s[e][2], s[e][3])
				if d and d < reach then out = out or {}; out[#out + 1] = { s, e, d } end
			end
		end
	end
	return out
end
local function came(c, x, y, reach) -- the line that leads here from the dock they left
	for _, d in ipairs(docks(c, x, y, reach) or {}) do
		for _, f in ipairs(ride_.from.docks) do
			if f[1] == d[1] and f[2] ~= d[2] then return d[1][2][6], f[2], d[2] end
		end
	end
end
local function keep(line)
	ns.db.sail = ns.db.sail or {}
	sailed(line)
	local k = ns.db.sail[line] or {}
	ns.db.sail[line] = k
	return k
end
function ns.SailWatch() -- one look; returns how long until the next
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local speed = GetUnitSpeed and readable((GetUnitSpeed("player")))
	local r, t = ride_, clock()
	if not (x and y and c and speed) or UnitOnTaxi and readable(UnitOnTaxi("player")) then r.still, r.from, ns.aboard = nil, nil, nil; return 3 end
	if r.from and t - r.from.at > 400 then r.from, ns.aboard = nil, nil end
	local near = docks(c, x, y, 60)
	if not (near or r.from) then r.still = nil; return 3 end
	local s = r.still
	if speed > 0 or IsFalling and readable(IsFalling()) then
		r.still = nil
		if r.from and near and far(x, y, r.from.x, r.from.y) < 15 then r.from, ns.aboard = nil, nil end -- only pushed about at the dock
	elseif not s or s.c ~= c or far(x, y, s.x, s.y) > 60 then -- the loading screen, or the jump half way
		r.still = { c = c, x = x, y = y, t = t, seen = t }
		if s and r.from then r.carried = t end
	elseif far(x, y, s.x, s.y) < 0.5 then
		s.seen = t
		if r.from and near and t - s.t >= 1.5 and r.carried and s.t - r.carried < 1 then -- it stopped at a tower: landed
			local line, a, b = came(c, x, y, 60)
			if line then
				local k = keep(line)
				k[b] = s.t + DOCKED
				if r.from.t then
					local trip = s.t - r.from.t
					if trip > 30 and trip < ROUND[line] - 2 * DOCKED - 30 then
						k[a], k.trip = r.from.t, a == 2 and trip or ROUND[line] - 2 * DOCKED - trip
					end
				end
				r.from, ns.aboard = nil, nil
			end
		end
	else -- moved, and not on their own feet
		if not r.from and near then
			r.from = { docks = near, at = t, x = x, y = y, t = s.seen - s.t >= 2 and s.seen or nil }
		end
		local f = r.from
		if f and not f.line then
			local leg = ns.leg and ns.leg.ship
			if leg and not ns.aboard and far(x, y, f.x, f.y) > 25 then
				for _, d in ipairs(f.docks) do if d[1][2][6] == leg[1] and d[2] == leg[2] then ns.aboard = leg[1] end end
			end
			local line, a = came(c, x, y, 1500)
			if line then -- now it is clear which one it is
				f.line = line
				if f.t then keep(line)[a] = f.t end
			end
		end
		r.carried = t
		r.still = { c = c, x = x, y = y, t = t, seen = t }
	end
	return 0.25
end
local waited, wait = 0, 0
function ns.SailStart()
	C_Timer.NewTicker(0.25, function()
		waited = waited + 0.25
		if waited < wait or not ns.db.sailTime then return end
		local ok, again = pcall(ns.SailWatch)
		waited, wait = 0, ok and again or 5
	end)
end
