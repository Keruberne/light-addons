-- Professionlight: what to do next for each profession. Copyright (C) 2026, GPL-3.0-only.
-- Works out a plan from the skill, the bags and the level. Nothing runs in between: see UI.lua for when.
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

ns.Order = { 171, 164, 333, 202, 165, 197, 182, 186, 393, 185, 129, 356 } -- crafts, gathering, then the ones anybody can have
ns.Secondary = { [185] = true, [129] = true, [356] = true }

local function split(line, by)
	local f = {}
	for v in (line .. by):gmatch("([^" .. by .. "]*)" .. by) do f[#f + 1] = v end
	return f
end
local function ids(s) local t = {}; for n in (s or ""):gmatch("%d+") do t[#t + 1] = tonumber(n) end return t end

---------------------------------------------------------------- the data, read when first asked for
local items, people
local function item(id)
	if not items then
		items = {}
		for line in ns.Items:gmatch("[^\n]+") do
			local f = split(line, "\t")
			items[tonumber(f[1])] = { name = f[2], from = f[3], sellers = ids(f[4]) }
		end
	end
	return items[id] or { name = "item " .. id, from = "a", sellers = {} }
end
local function person(id)
	if not people then
		people = {}
		for line in ns.People:gmatch("[^\n]+") do
			local f = split(line, "\t")
			people[tonumber(f[1])] = { name = f[2], c = tonumber(f[3]), wx = tonumber(f[4]), wy = tonumber(f[5]), map = tonumber(f[6]), x = tonumber(f[7]), y = tonumber(f[8]) }
		end
	end
	return people[id]
end
local parsed = {}
local function area(a) -- a place to gather: map;x;y;level;from;to;how good;name;races;continent;north;west
	local v = split(a, ";")
	return { map = tonumber(v[1]), x = tonumber(v[2]), y = tonumber(v[3]), lo = tonumber(v[5]), hi = tonumber(v[6]), rate = tonumber(v[7]), name = v[8], race = v[9], c = tonumber(v[10]), wx = tonumber(v[11]), wy = tonumber(v[12]) }
end
local function data(line)
	if parsed[line] then return parsed[line] end
	local d, before = { ranks = {}, rows = {}, gather = {}, tools = {} }, {}
	for l in (ns.Data[line] or ""):gmatch("[^\n]+") do
		local f = split(l, "\t")
		if f[1] == "R" then
			d.ranks[#d.ranks + 1] = { name = f[2], need = tonumber(f[3]), cap = tonumber(f[4]), level = tonumber(f[5]), how = f[6], who = ids(f[7]), extra = f[8] }
		elseif f[1] == "C" or f[1] == "M" then
			local r = { from = tonumber(f[2]), to = tonumber(f[3]), spell = tonumber(f[4]), name = f[5], count = tonumber(f[6]), mats = {}, sold = f[8]:sub(1, 1) == "p", who = ids(f[8]), note = f[9], race = f[10], way = f[11] }
			for id, n in f[7]:gmatch("(%d+):(%d+)") do r.mats[#r.mats + 1] = { id = tonumber(id), n = tonumber(n) } end
			if f[1] == "M" then before[#before + 1] = r else r.before, before = before, {}; d.rows[#d.rows + 1] = r end
		elseif f[1] == "D" then d.rows[#d.rows + 1] = { from = tonumber(f[2]), to = tonumber(f[3]), disenchant = true }
		elseif f[1] == "T" then d.tools[#d.tools + 1] = { id = tonumber(f[2]), name = f[3] }
		elseif f[1] == "G" then
			local g = { to = tonumber(f[2]), title = f[3], tip = f[4], areas = {} }
			for a in (f[5] or ""):gmatch("[^|]+") do
				g.areas[#g.areas + 1] = area(a)
			end
			d.gather[#d.gather + 1] = g
		end
	end
	parsed[line] = d
	return d
end

---------------------------------------------------------------- the character
function ns.Skill(line) -- -> skill, the limit of the rank; nil when not learned
	local S = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	if S then
		local ok, i, r, m = pcall(S, line)
		if ok and type(i) == "table" then r, m = i.rank, i.maxRank end
		r, m = ok and tonumber(readable(r)), ok and tonumber(readable(m))
		if m and m > 0 then return r or 0, m end
	end
	if GetProfessions and GetProfessionInfo then
		local all = { pcall(GetProfessions) }
		for i = 2, 7 do
			if all[1] and all[i] then
				local ok, _, _, r, m, _, _, id = pcall(GetProfessionInfo, all[i])
				if ok and readable(id) == line then return tonumber(readable(r)) or 0, tonumber(readable(m)) or 0 end
			end
		end
	end
end
local function have(id)
	local fn = C_Item and C_Item.GetItemCount or GetItemCount
	return fn and tonumber(readable(fn(id, true))) or 0 -- the bank's too
end
-- How many of so many needed lie in the bank, when the bags alone don't have them.
function ns.Banked(id, need)
	local fn = C_Item and C_Item.GetItemCount or GetItemCount
	local bags = id and fn and tonumber(readable(fn(id))) or 0
	return id and bags < need and math.max(0, math.min(need, have(id)) - bags) or 0
end
local function known(spell) -- true, false, or nil when the game does not say (it may need the profession window once)
	for _, fn in ipairs({ C_SpellBook and C_SpellBook.IsSpellKnown or false, IsPlayerSpell or false }) do
		if fn then
			local ok, v = pcall(fn, spell)
			if ok and readable(v) then return true end
		end
	end
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo then
		local ok, r = pcall(C_TradeSkillUI.GetRecipeInfo, spell)
		if ok and type(r) == "table" then return readable(r.learned) and true or false end
	end
end
local function where()
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	if ok then return readable(x), readable(y), readable(c) end
end
local function nearest(list) -- of some people: the closest on this continent, else the first
	local x, y, c = where()
	local best, d
	for _, id in ipairs(list) do
		local p = person(id)
		if p then
			local e = x and p.c == c and math.sqrt((p.wx - x) ^ 2 + (p.wy - y) ^ 2) or 1e6
			if not best or e < d then best, d = p, e end
		end
	end
	return best
end
ns.Nearest = nearest
function ns.Zone(map)
	local i = map and map > 0 and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
	return i and readable(i.name) or nil
end
local function mine(list) return not list or list == "" or ("," .. list .. ","):find("," .. ns.race .. ",", 1, true) ~= nil end

---------------------------------------------------------------- the plan
-- Good places to gather for this level: near the character's own level, on this continent first, no two alike.
local function spots(g, few) -- few: some pieces to get, so close by counts for more than how good it is
	local x, y, c = where()
	local list = {}
	for _, a in ipairs(g.areas) do
		if mine(a.race) then
			local hard = math.max(0, a.hi - ns.level - 1)
			local easy = math.max(0, ns.level - a.hi - 6)
			local far = x and a.c == c and math.sqrt((a.wx - x) ^ 2 + (a.wy - y) ^ 2) or nil
			local s = math.min(a.rate, 40) / 40 - hard * 0.5 - easy * 0.03 + (far and 1.2 - math.min(far, 9000) / (few and 2500 or 9000) or few and -3 or 0)
			list[#list + 1] = { a = a, s = s, hard = hard > 0 }
		end
	end
	table.sort(list, function(p, q) return p.s > q.s end)
	local out, seen = {}, {}
	for _, e in ipairs(list) do
		if #out < 3 and not seen[e.a.name .. e.a.map] then
			seen[e.a.name .. e.a.map] = true
			out[#out + 1] = { name = e.a.name, map = e.a.map, x = e.a.x, y = e.a.y, lo = e.a.lo, hi = e.a.hi, hard = e.hard, far = x and e.a.c == c and math.sqrt((e.a.wx - x) ^ 2 + (e.a.wy - y) ^ 2) or nil }
		end
	end
	return out
end

-- What one of this character's own professions makes: item -> { mats }, else nil.
local recipes
local function own(id)
	if not recipes then
		recipes = {}
		for i, line, skill, spell, mats in ns.MadeText:gmatch("(%d+):(%d+):(%d+):(%d+):([^;]+)") do
			local e = { line = tonumber(line), skill = tonumber(skill), spell = tonumber(spell), mats = {} }
			for a, n in mats:gmatch("(%d+)%*([%d%.]+)") do e.mats[#e.mats + 1] = { id = tonumber(a), n = tonumber(n) } end
			recipes[tonumber(i)] = e
		end
	end
	local e = recipes[id]
	local rank = e and ns.Skill(e.line)
	if not rank or rank < e.skill or known(e.spell) == false then return nil end
	return e
end
local function needs(r, n) -- the materials for n crafts of a row: { name, need, have, from, seller }, what is made first apart
	local out = {}
	for _, m in ipairs(r.mats) do
		local need = math.ceil(m.n / r.count * n)
		local i, got = item(m.id), have(m.id)
		local e = { id = m.id, name = i.name, need = need, have = got, from = i.from, sellers = i.sellers }
		for _, b in ipairs(r.before or {}) do
			if b.name == i.name or i.name:find(b.name, 1, true) then
				e.make = b
				local left = math.max(0, need - got)
				if left > 0 then
					for _, s in ipairs(b.mats) do
						local j = item(s.id)
						out[#out + 1] = { id = s.id, name = j.name, need = math.ceil(s.n / b.count * left), have = have(s.id), from = j.from, sellers = j.sellers, into = b.name }
					end
				end
			end
		end
		local self = not e.make and need > got and own(m.id)
		if self then
			e.make = self
			for _, s in ipairs(self.mats) do
				local j, n = item(s.id), math.ceil(s.n * (need - got) - 0.001)
				local h = have(s.id)
				e.now = math.min(e.now or 1e6, math.floor(h / s.n + 0.001)) -- how many can be made right away
				out[#out + 1] = { id = s.id, name = j.name, need = n, have = h, from = j.from, sellers = j.sellers, into = i.name }
			end
		end
		out[#out + 1] = e
	end
	return out
end

local function current(d, rank)
	local way = ns.db.fish and "fish" or "meat"
	for _, r in ipairs(d.rows) do
		if rank < r.to and (r.disenchant or mine(r.race) and (r.way == nil or r.way == "" or r.way == way)) then return r end
	end
end

-- Dishes the player knows and has the main things for: those first, before going out for anything else.
local dishes
local function larder(rank, not_this)
	if not dishes then
		dishes = {}
		for l in ns.DishText:gmatch("[^\n]+") do
			local f = split(l, "\t")
			local e = { spell = tonumber(f[1]), name = f[2], sure = tonumber(f[4]), grey = tonumber(f[5]), mats = {} }
			for id, n, from, name in f[6]:gmatch("(%d+):(%d+):(%a):([^,]+)") do e.mats[#e.mats + 1] = { id = tonumber(id), n = tonumber(n), shop = from == "v", name = name } end
			dishes[#dishes + 1] = e
		end
	end
	local out, used = {}, {}
	for _ = 1, 2 do
		local best
		for _, e in ipairs(dishes) do
			if not used[e] and e.name ~= not_this and rank < e.grey then
				local n
				for _, m in ipairs(e.mats) do
					if not m.shop then n = math.min(n or 1000, math.floor(math.max(0, have(m.id) - (used[m.id] or 0)) / m.n)) end
				end
				if n and n > 0 and known(e.spell) == true then
					-- One point each while it is orange, then fewer and fewer.
					local r = rank
					for _ = 1, n do if r < e.grey then r = r + (r < e.sure and 1 or math.max(0, (e.grey - r) / (e.grey - e.sure)) * 0.75) end end
					r = math.floor(r)
					if r > rank and (not best or r > best.to) then best = { e = e, name = e.name, n = n, to = r } end
				end
			end
		end
		if not best then break end
		local e = best.e
		used[e], best.mats = true, {}
		for _, m in ipairs(e.mats) do
			used[m.id] = (used[m.id] or 0) + m.n * best.n
			if m.shop then best.mats[#best.mats + 1] = { id = m.id, from = "v", name = m.name, need = m.n * best.n, have = have(m.id) } end
		end
		out[#out + 1], rank = best, best.to
	end
	return out, rank
end
function ns.Plan(line)
	local rank, max = ns.Skill(line)
	if not rank then return nil end
	local d = data(line)
	local p = { line = line, name = ns.Name[line], rank = rank, max = max }
	if rank >= 300 then p.done = true; return p end
	for _, r in ipairs(d.ranks) do
		if r.cap > max then
			if rank >= r.need then
				p.train = { rank = r.name, level = r.level, soon = r.level > ns.level, how = r.how, extra = r.extra, who = nearest(r.who), now = rank >= max }
			end
			break
		end
	end
	for _, t in ipairs(d.tools) do if have(t.id) == 0 then p.tool = t.name end end
	if rank >= max then return p end -- nothing gives points before the next rank
	local r = current(d, rank)
	if line == 185 then
		local first, to = larder(rank, r and r.name)
		if #first > 0 then p.first, rank = first, math.min(to, max - 1); r = current(d, rank) or r end
	end
	if r and r.disenchant then p.disenchant = r.to
	elseif r then
		local from = math.max(rank, r.from)
		local n = math.max(1, math.ceil(r.count * (r.to - from) / math.max(1, r.to - r.from)))
		p.craft = { name = r.name, spell = r.spell, n = n, to = r.to, note = r.note, mats = needs(r, n), known = known(r.spell), sold = r.sold, who = nearest(r.who) }
	end
	-- The next recipes of the way that are not learned yet, as far as this rank goes.
	p.next = {}
	local seen, on = { [r and r.name or ""] = true }, false
	for _, s in ipairs(d.rows) do
		if s == r then on = true
		elseif on and s.name and not seen[s.name] and s.from <= max and mine(s.race) and (s.way == "" or s.way == (ns.db.fish and "fish" or "meat")) then
			seen[s.name] = true
			if known(s.spell) ~= true and #p.next < 3 then p.next[#p.next + 1] = { name = s.name, spell = s.spell, from = s.from, sold = s.sold, who = nearest(s.who) } end
		end
	end
	if not r and #d.rows > 0 then p.rare = line == 197 and "Runecloth Shoulders or Wizardweave Turban" or "one that is still orange or yellow" end
	for _, g in ipairs(d.gather) do
		if rank < g.to then p.gather = { title = g.title, to = g.to, tip = g.tip, spots = spots(g) }; break end
	end
	return p
end

-- The quests of this profession's trainers that can be taken now, nearest first, and those in the log.
local quests
function ns.Quests(line)
	local QL = C_QuestLog
	if not (QL and QL.IsQuestFlaggedCompleted and QL.IsOnQuest) then return {} end
	if not quests then
		quests = {}
		for l in ns.QuestText:gmatch("[^\n]+") do
			local f = split(l, "\t")
			quests[#quests + 1] = { line = tonumber(f[1]), q = tonumber(f[2]), title = f[3], level = tonumber(f[4]), min = tonumber(f[5]), pre = ids(f[6]), who = person(tonumber(f[7])), gives = f[8] }
		end
	end
	local out, me = {}, UnitLevel("player")
	-- Zephras Isle, where the Skyborne begin, is only for who is there already.
	local isle = select(3, where()) == 2991
	for _, e in ipairs(quests) do
		if e.line == line and not readable(QL.IsQuestFlaggedCompleted(e.q)) then
			local on, free = readable(QL.IsOnQuest(e.q)) and true or false, #e.pre == 0
			for _, p in ipairs(e.pre) do free = free or readable(QL.IsQuestFlaggedCompleted(p)) end
			if on or free and me >= e.min and (isle or not (e.who and e.who.c == 2991)) then
				out[#out + 1] = { title = e.title, level = e.level, who = e.who, gives = e.gives ~= "" and e.gives or nil, on = on }
			end
		end
	end
	return out
end

-- Camping: the campfire, and what this character's professions can put beside it.
local camp
local function campData()
	if camp then return camp end
	camp = {}
	for l in ns.CampText:gmatch("[^\n]+") do
		local f = split(l, "\t")
		local e = { line = tonumber(f[1]), skill = tonumber(f[2]), name = f[3], spell = tonumber(f[4]), mats = {}, what = f[6], boss = f[7], ids = ids(f[8]), print = tonumber(f[9]) }
		for id, n in f[5]:gmatch("(%d+):(%d+)") do e.mats[#e.mats + 1] = { id = tonumber(id), n = tonumber(n) } end
		camp[#camp + 1] = e
	end
	return camp
end
local FLINT = 4471
-- Where to gather something: hides by the level of the beasts, the rest by name.
local HIDE = { ["Light Leather"] = 125, ["Medium Leather"] = 175, ["Heavy Leather"] = 225, ["Rugged Leather"] = 300 }
local ORE = { ["Rough Stone"] = "Copper", ["Copper Bar"] = "Copper", ["Heavy Stone"] = "Iron", ["Iron Bar"] = "Iron", ["Iron Ore"] = "Iron", ["Dense Stone"] = "Thorium", ["Thorium Bar"] = "Thorium", ["Truesilver Bar"] = "Truesilver", ["Silver Bar"] = "Silver" }
local function whereabouts(name)
	if name == "Raw Brilliant Smallfish" then -- bites in the lakes of the first zones
		if not ns.Skill(356) then return end
		for _, s in ipairs(spots(data(356).gather[1], true)) do if s.name:find("Lake", 1, true) then return s end end
		return
	end
	local line = HIDE[name] and 393 or ORE[name] and 186 or 182
	if not ns.Skill(line) then return end
	local best
	for _, g in ipairs(data(line).gather) do
		if HIDE[name] and g.to == HIDE[name] or not HIDE[name] and g.title:find(ORE[name] or name, 1, true) then
			local s = spots(g)[1]
			if s and not s.hard then return s end
			best = best or s
		end
	end
	return best
end
-- Where to get a material oneself, best first: beasts to skin, enemies that drop it, ore and herbs. nil when this character can't.
-- What skinning gives by the level of the beast, as counted in Classic and seen in Forever: leather, hide, from, best from, best to, to, hides from.
ns.Skins = {
	{ 2318, 783, 6, 11, 20, 25, 11, "Light" }, { 2319, 4232, 16, 21, 30, 35, 16, "Medium" }, { 4234, 4235, 26, 31, 40, 45, 30, "Heavy" },
	{ 4304, 8169, 36, 41, 50, 60, 40, "Thick" }, { 8170, 8171, 46, 51, 63, 63, 46, "Rugged" },
}
local BEASTS = {}
for _, s in ipairs(ns.Skins) do BEASTS[s[1]], BEASTS[s[2]] = { s[4] - 2, s[5] }, { s[4], s[5] } end
function ns.SkinNeed(level) return level <= 10 and 1 or level <= 20 and (level - 10) * 10 or level * 5 end
local farms
function ns.Places(id, name)
	if not farms then
		farms = {}
		for l in ns.FarmText:gmatch("[^\n]+") do
			local i, list = l:match("^(%d+)\t(.+)$")
			if i then
				local g = { areas = {} }
				for a in list:gmatch("[^|]+") do g.areas[#g.areas + 1] = area(a) end
				farms[tonumber(i)] = g
			end
		end
	end
	local b = BEASTS[id]
	if b then
		local skill = ns.Skill(393)
		if not skill then return nil end
		local all, seen = { areas = {} }, {}
		for _, g in ipairs(data(393).gather) do
			for _, a in ipairs(g.areas) do
				local need = ns.SkinNeed(a.hi)
				local key = a.name .. a.map
				if a.hi >= b[1] and a.hi <= b[2] and need <= skill and not seen[key] then seen[key] = true; all.areas[#all.areas + 1] = a end
			end
		end
		b = spots(all, true)
	elseif farms[id] then b = spots(farms[id], true)
	else
		b = whereabouts(name)
		b = b and { b }
	end
	return b and #b > 0 and b or nil
end
-- The nearest Auction House, as a place for the pin.
function ns.Auction()
	local x, y, c = where()
	local best, d
	for a in ns.AuctionText:gmatch("[^|]+") do
		local v = split(a, ";")
		local e = x and tonumber(v[1]) == c and math.sqrt((tonumber(v[2]) - x) ^ 2 + (tonumber(v[3]) - y) ^ 2) or 1e6
		if not best or e < d then best, d = { name = "Auction House", map = tonumber(v[4]), x = tonumber(v[5]), y = tonumber(v[6]) }, e end
	end
	return best
end
local function makes(name, id) -- what one is made from, when one of this character's professions can make it
	for _, line in ipairs(ns.Order) do
		local rank = ns.Skill(line)
		if rank then
			for _, row in ipairs(data(line).rows) do
				for _, r in ipairs({ row, unpack(row.before or {}) }) do
					if r.name == name and r.from <= rank and r.mats[1] then
						local m = {}
						for i, x in ipairs(r.mats) do m[i] = item(x.id).name end
						return table.concat(m, ", ")
					end
				end
			end
		end
	end
	local self = id and own(id)
	if self then
		local m = {}
		for i, x in ipairs(self.mats) do m[i] = item(x.id).name end
		return table.concat(m, ", ")
	end
end
function ns.Camping() -- -> { fire, tool, own = { ... }, later = { ... } }; nil without Cooking, which makes the fire
	local cook = ns.Skill(185)
	if not cook then return nil end
	local out, wait = { own = {}, later = {}, tool = have(FLINT) == 0 }, {}
	local used = {} -- what an item further up the list already takes
	for _, e in ipairs(campData()) do
		local rank = e.line == 0 and cook or ns.Skill(e.line)
		if rank then
			local r = { name = e.name, skill = e.skill, what = e.what, has = 0, mats = {}, line = e.line, rank = rank }
			for _, id in ipairs(e.ids) do r.has = r.has + have(id) end
			if r.has > 0 and e.boss ~= "" then ns.db.learned[e.name] = true end
			if e.boss ~= "" and not ns.db.learned[e.name] then r.boss, r.bag = e.boss, have(e.print) > 0 end
			for _, m in ipairs(e.mats) do
				local i, got = item(m.id), math.max(0, have(m.id) - (used[m.id] or 0))
				r.mats[#r.mats + 1] = { id = m.id, name = i.name, need = m.n, have = got, from = i.from, make = got < m.n and i.from ~= "g" and makes(i.name, m.id) or nil, sellers = i.sellers, spot = got < m.n and not r.boss and whereabouts(i.name) or nil }
			end
			if e.spell then
				r.known = known(e.spell)
				local first = e.line ~= 0 and data(e.line).ranks[1]
				r.who = first and nearest(first.who)
			end
			if r.has == 0 and not r.boss and rank >= e.skill then
				for _, m in ipairs(e.mats) do used[m.id] = (used[m.id] or 0) + m.n end
			end
			if e.line == 0 and e.skill == 1 then out.fire = r
			elseif rank >= e.skill and not (r.boss and wait[e.line]) then
				if r.boss then wait[e.line] = true end -- one blueprint at a time
				out.own[#out.own + 1] = r
			else out.later[#out.later + 1] = r end
		end
	end
	return out
end

-- Everything still to get for a craft up to the limit of its rank: { name, need, from }, by where it comes from.
function ns.Shopping(line)
	local rank, max = ns.Skill(line)
	if not rank or rank >= 300 then return {}, max end
	local d, sum, order = data(line), {}, {}
	local way = ns.db.fish and "fish" or "meat"
	local function add(id, n) if not sum[id] then sum[id] = 0; order[#order + 1] = id end sum[id] = sum[id] + n end
	local made = {}
	for _, r in ipairs(d.rows) do made[r.name or ""] = true end
	for _, r in ipairs(d.rows) do
		if not r.disenchant and rank < r.to and r.from < max and mine(r.race) and (r.way == "" or r.way == way) then
			local from, to = math.max(rank, r.from), math.min(max, r.to)
			local part = (to - from) / math.max(1, r.to - r.from)
			local first = {}
			for _, b in ipairs(r.before) do first[b.name] = b end
			for _, m in ipairs(r.mats) do
				local n, b = m.n * part, first[item(m.id).name]
				if b then for _, s in ipairs(b.mats) do add(s.id, s.n / b.count * n) end
				elseif not made[item(m.id).name] then add(m.id, n) end -- what the route makes on the way is not bought
			end
		end
	end
	local k = 1 -- what one makes oneself is not bought: what goes into it is
	while order[k] do
		local id = order[k]
		local short, self = math.ceil(sum[id] - 0.001) - have(id), own(id)
		if self and short > 0 then
			for _, s in ipairs(self.mats) do add(s.id, s.n * short) end
			sum[id] = 0
		end
		k = k + 1
	end
	local out = {}
	for _, id in ipairs(order) do
		local i, need = item(id), math.ceil(sum[id] - 0.001) - have(id)
		if need > 0 then out[#out + 1] = { id = id, name = i.name, need = need, from = i.from } end
	end
	return out, max
end
