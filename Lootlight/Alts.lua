-- The player's other characters: who can use what this one can't. Each is noted when it logs in with the addon on.
local _, ns = ...
local print = ns.print or print
local readable = ns.readable
local LINES = { 165, 197, 202, 164, 171, 333, 182, 186, 393, 185, 129, 356 }
local GATHER = { [182] = "Herbalism", [186] = "Mining", [393] = "Skinning" }

local function old() return (readable((UnitName("player"))) or "?") .. "-" .. (GetRealmName and readable(GetRealmName()) or "") end
-- In Forever a name has two parts, and only both together are one character's own.
local function last()
	local l = readable((select(2, UnitName("player"))))
	return type(l) == "string" and l ~= "" and l or nil
end
local function me() local l = last(); return l and old() .. "-" .. l or old() end
-- How many places the four worn bags have; 0: no bag there, false: one for special things. nil: the game does not say now.
function ns.WornBags()
	local C = C_Container
	if not (C and C.GetContainerNumSlots and C.ContainerIDToInventoryID) or (tonumber(readable(C.GetContainerNumSlots(0))) or 0) == 0 then return nil end
	local t = {}
	for b = 1, 4 do
		local n = tonumber(readable(C.GetContainerNumSlots(b))) or 0
		local ok, at = pcall(C.ContainerIDToInventoryID, b)
		local link = ok and at and readable(GetInventoryItemLink("player", at))
		if not link and n > 0 then return nil end
		if link then
			local class, sub = select(6, C_Item.GetItemInfoInstant(link))
			t[b] = readable(class) == 1 and readable(sub) == 0 and n > 0 and n
		else t[b] = 0 end
	end
	return t
end
function ns.NoteBags()
	local c = LootlightAccount and LootlightAccount.chars and LootlightAccount.chars[me()]
	if c then c.bags = ns.WornBags() or c.bags end
end
-- The smallest of them, which a bag of this size would replace; nil: none is smaller.
function ns.SmallBag(bags, size)
	local least
	for b = 1, 4 do local n = bags[b]; if n and n < size and (not least or n < least) then least = n end end
	return least
end
function ns.NoteSelf(leaving)
	LootlightAccount = LootlightAccount or {}
	local all = LootlightAccount
	all.chars = all.chars or {}
	local spec, class, token = ns.Spec(), UnitClass("player")
	if not spec then return end
	local c = { name = readable((UnitName("player"))), last = last(), class = readable(class), token = token, level = readable(UnitLevel("player")) or 1, side = UnitFactionGroup and readable((UnitFactionGroup("player"))),
		spec = spec.key, skills = {}, gear = {}, arms = ns.Arms(), ranks = {}, seen = not leaving or nil }
	local before = all.chars[me()] or all.chars[old()]
	c.bags = not leaving and ns.WornBags() or before and before.token == token and before.bags or nil
	before = before and before.token == token and before.gear or {}
	for slot = 1, 18 do
		local link = readable(GetInventoryItemLink("player", slot))
		-- The game can know that something is worn before it can name it.
		local id = not link and GetInventoryItemID and readable(GetInventoryItemID("player", slot))
		if id then link = before[slot] and before[slot]:find("item:" .. id .. ":", 1, true) and before[slot] or "item:" .. id end
		c.gear[slot] = link
	end
	if token == "HUNTER" and not c.gear[18] then c.gear[18] = before[18] end -- one without a bow is one not read well
	local fn = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	for _, line in ipairs(fn and LINES or {}) do
		local ok, i, r, m = pcall(fn, line)
		if ok and type(i) == "table" then r, m = i.rank or i.skillLevel, i.maxRank end
		if ok and (tonumber(readable(m)) or 0) > 0 then c.skills[line], c.ranks[line] = true, tonumber(readable(r)) end
	end
	if c.name then
		-- While logging out the game may no longer say: nothing read is no reason to forget what was.
		local was = all.chars[me()] or all.chars[old()]
		if was and was.token == c.token then
			if not next(c.skills) then c.skills, c.ranks = was.skills or {}, was.ranks or {} end
			-- On the way out some slots, the weapons above all, read as empty. Every change of gear was noted when it was made.
			if (leaving or not next(c.gear)) and was.gear and next(was.gear) then c.gear = was.gear end
			if leaving then
				c.seen = was.seen
				for line in pairs(was.skills or {}) do
					if not c.skills[line] then c.skills[line], c.ranks[line] = true, was.ranks and was.ranks[line] end
				end
			end
			c.arms = c.arms or was.arms
		end
		if last() then all.chars[old()] = nil end -- as it was noted before 0.14.0, without the last name
		all.chars[me()] = c
	end
end
-- One line about it in the chat: at a login always, after a reload only when something is new.
function ns.SayNoted(login)
	ns.NoteSelf()
	local all = LootlightAccount
	local c = all and all.chars and all.chars[me()]
	if not c or not ns.db.noted then return end
	local n, p = 0, {}
	for slot = 1, 18 do if c.gear[slot] and slot ~= 4 then n = n + 1 end end -- a shirt is no gear
	for _, line in ipairs(LINES) do if c.skills[line] then p[#p + 1] = GATHER[line] or ns.LineName(line) end end
	local text = ("%s is up to date for your other characters: %d pieces of gear"):format(c.name, n)
	if c.token == "HUNTER" then
		local bow = ns.Shoots(c)
		text = text .. (bow and ", shoots with " .. (bow:find("|H", 1, true) and bow or readable((C_Item.GetItemInfo(bow))) or "a weapon I can't name yet") or ", |cffff6060but I can't see a bow or gun|r")
	end
	text = text .. (#p > 0 and ", " .. table.concat(p, ", ") or ", no professions") .. "."
	all.said = all.said or {}
	if login or all.said[me()] ~= text then print("|cffffd100Lootlight:|r " .. text) end
	all.said[me()] = text
end
-- The others of the same side, the highest first.
local function others()
	local list, self = {}, me()
	local side = UnitFactionGroup and readable((UnitFactionGroup("player")))
	for key, c in pairs(LootlightAccount and LootlightAccount.chars or {}) do
		if key ~= self and key ~= old() and c.name and (not side or not c.side or c.side == side) then list[#list + 1] = c end
	end
	table.sort(list, function(a, b) return a.level == b.level and a.name < b.name or a.level > b.level end)
	return list
end
-- Whom it knows, in words: a character is only known once it has been played with the addon on.
function ns.OthersText()
	local t = {}
	for _, c in ipairs(others()) do
		local p = {}
		for _, line in ipairs({ 165, 197, 202, 164, 171, 333, 182, 186, 393 }) do if (c.skills or {})[line] then p[#p + 1] = GATHER[line] or ns.LineName(line) end end
		t[#t + 1] = ("%s %d%s"):format(c.name, c.level, #p > 0 and " (" .. table.concat(p, ", ") .. ")" or "")
	end
	if #t == 0 then return "I know none of your other characters yet. Log in once with each, then I can tell what to send them." end
	return "I know " .. table.concat(t, ", ") .. ". Someone or a profession missing? Log in with that one once."
end
function ns.NoOthers() return #others() == 0 end
local function called(c) return ("%s (%s)"):format(c.name, (c.class or c.token):lower()) end

-- Who of them would want it, the one with most use for it first: { char, why } or nil.
-- kind: what it is; lines: the professions that use it, or the classes.
-- Of several pieces in the bags that are good for the same character in the same place, only the best is for it.
local PLACE = { INVTYPE_WEAPON = "hand", INVTYPE_WEAPONMAINHAND = "hand", INVTYPE_2HWEAPON = "hand", INVTYPE_ROBE = "INVTYPE_CHEST",
	INVTYPE_RANGEDRIGHT = "INVTYPE_RANGED", INVTYPE_SHIELD = "off", INVTYPE_HOLDABLE = "off", INVTYPE_WEAPONOFFHAND = "off" }
local beaten -- item link -> characters that get something better out of these bags; nil: to be worked out again
function ns.Stale() beaten = nil end
local function onWay(c, link) return c.sent and c.sent[link:match("item:(%d+)")] end
local function rivals()
	beaten = {}
	local best, C = {}, C_Container
	for _, link in ipairs(ns.LooseGear and ns.LooseGear() or {}) do
		local _, _, _, _, min, _, _, _, loc = C_Item.GetItemInfo(link)
		min = readable(min) or 0
		for _, c in ipairs(others()) do
			local v = min <= c.level + 4 and not onWay(c, link) and ns.JudgeFor(c, link)
			if v and v.kind == "up" and not v.slight then
				local l = best[c] or {}
				best[c] = l
				local place = PLACE[loc] or loc
				l[place] = l[place] or {}
				local gain = v.gain or 0
				-- About equal: a hunter hits rarely up close, and then a two-hander's one blow counts for more.
				if c.token == "HUNTER" and loc == "INVTYPE_2HWEAPON" then gain = gain * 1.1 end
				table.insert(l[place], { link = link, gain = gain, later = min > c.level })
			end
		end
	end
	for c, places in pairs(best) do
		for place, l in pairs(places) do
			-- What can be worn now goes before what has to wait.
			table.sort(l, function(a, b) if a.later ~= b.later then return b.later end if a.gain ~= b.gain then return a.gain > b.gain end return a.link < b.link end)
			for i = (place == "INVTYPE_FINGER" or place == "INVTYPE_TRINKET") and 3 or 2, #l do
				beaten[l[i].link] = beaten[l[i].link] or {}
				beaten[l[i].link][c] = true
			end
		end
	end
end
function ns.CastsSpells(s) return s and (s.sp or 0) >= 1 and not s.dps end
function ns.ForOther(link, kind, sub, min, lines)
	if kind == "gear" and not beaten then rivals() end
	local list = {}
	for at, c in ipairs(others()) do
		local gain, does = nil, nil -- what it brings them; the words after the name
		local later = min > c.level and ", from level " .. min or ""
		if kind == "ammo" then
			local held = ns.Shoots(c)
			local bow = held and select(13, C_Item.GetItemInfo(held))
			local fits = bow == nil or sub == 2 and (bow == 2 or bow == 18) or sub == 3 and bow == 3
			if c.token == "HUNTER" and fits then gain, does = 1, " shoots them" .. later end
		elseif kind == "drink" then
			local good, _, _, much = ns.Boost(link, ns.SpecOf(c))
			if good and min <= c.level then gain, does = much, " can use it" end
		elseif kind == "bag" and not onWay(c, link) then
			if not c.bags then gain, does = 0.5, " may want it, but I haven't seen which bags are worn. Log in there once to let me look"
			else
				local least = ns.SmallBag(c.bags, sub)
				if least then gain, does = sub - least, least == 0 and " has room for one more bag" or (" wears a smaller one, with %d slots"):format(least) end
			end
		elseif kind == "feather" then
			if c.token == "MAGE" or c.token == "PRIEST" then gain, does = 1, c.token == "MAGE" and " needs them for Slow Fall" or " needs them for Levitate" end
		elseif kind == "page" then -- the gloves are soulbound: who casts spells, and is not past them, collects the pages
			if ns.CastsSpells(ns.SpecOf(c)) and c.level <= 40 then gain, does = 20 - math.abs(c.level - 23) / 10, " casts spells, and the gloves are for that" .. (c.level < 23 and ", from level " .. 23 or "") end
		elseif kind == "class" then
			if lines:find(c.token:lower(), 1, true) then gain, does = 1, " can use it" .. later end
		elseif kind == "craft" then
			-- Who gets points from it now comes first, then who will later; who is past it needs none.
			local id = tonumber(link:match("item:(%d+)"))
			local function craft(line) -- "Tailoring (Phoenix Bindings)", when it is for one or two things only
				for _, m in ipairs(ns.Makes(id)) do
					if m[1] == ns.LineName(line) and m[3] <= 2 then return ("%s (%s)"):format(m[1], (m[2]:gsub("|", ", "))) end
				end
				return ns.LineName(line)
			end
			for _, line in ipairs(lines or {}) do
				local n, w = nil, nil
				if c.skills[line] then
					local from, to = ns.Span(id, line)
					local r = c.ranks and c.ranks[line]
					if not to then n, w = 1, " has " .. ns.LineName(line)
					elseif not r then n, w = 0.5, " has " .. ns.LineName(line) .. ", but I don't know how far. Log in there once before you send it"
					elseif r < from - 25 then n, w = 2, (" can use it for %s from %d (now %d)"):format(craft(line), from, r)
					-- Everybody can learn First Aid: a tailor goes before that.
					elseif r < to then n, w = line == 129 and 2.5 or 3, (" gets %s points from it (now %d)"):format(ns.LineName(line), r) end
				end
				if n and n > (gain or 0) then gain, does = n, w end
			end
		elseif kind == "gear" and min <= c.level + 4 and not onWay(c, link) and not (beaten[link] and beaten[link][c]) then -- none on its way, and nothing better here
			local v = ns.JudgeFor(c, link)
			local loc = select(9, C_Item.GetItemInfo(link))
			if v and v.kind == "up" and c.token == "HUNTER" and (loc == "INVTYPE_RANGED" or loc == "INVTYPE_RANGEDRIGHT") and not ns.Shoots(c) then
				-- Every hunter shoots with something: nothing noted means it was not seen.
				gain, does = 0.5, " may want it, but I haven't seen which bow or gun is worn. Log in there once to let me look"
			elseif v and v.kind == "up" and PLACE[loc] == "hand" and not c.gear[16] and not c.seen and c.level >= 5 then -- noted before 0.22.7: it may have been lost
				gain, does = 0.5, " may want it, but I haven't seen which weapon is worn. Log in there once to let me look"
			elseif v and v.kind == "up" and not v.slight then gain, does = v.pct or 40, ": " .. v.text:gsub("yours", "the one worn"):gsub("you have", "has") end
		end
		if gain then list[#list + 1] = { c = c, gain = gain, does = does, at = at } end
	end
	if #list == 0 then return nil end
	table.sort(list, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.at < b.at end)
	local top = list[1]
	if kind == "bag" and top.gain > 0.5 then while list[#list].gain == 0.5 do list[#list] = nil end end
	-- The others it is good for as well: in one breath when the same goes for them, else after it. Three names at most.
	local names, also = called(top.c), nil
	for i = 2, math.min(3, #list) do
		if list[i].does == top.does and kind ~= "gear" then names = names .. " or " .. called(list[i].c)
		else also = (also and also .. ", " or ". Also for ") .. called(list[i].c) end
	end
	return top.c, names .. top.does .. (also or ""), kind == "gear" and #list or nil, top.gain == 0.5
end
