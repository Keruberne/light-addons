-- What is in the bags: keep it, use it, or let it go, and why. It never sells or destroys anything itself.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local readable = ns.readable

---------------------------------------------------------------- what quests want
local function find(text, id) -- the line of an id in a long text, split at its tabs
	local _, from = text:find("\n" .. id .. "\t", 1, true)
	if not from then return nil end
	local f = {}
	for v in (text:sub(from + 1, text:find("\n", from + 1, true) - 1) .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = v end
	return f
end
local function bit(mask, n) return mask == nil or n and math.floor(mask / 2 ^ (n - 1)) % 2 == 1 end
local quests = {}
local function quest(q)
	if quests[q] == nil then
		local f = find(ns.QuestText, q)
		quests[q] = f and { q = q, title = f[1], level = tonumber(f[2]) or 0, min = tonumber(f[3]) or 0, class = tonumber(f[4]), race = tonumber(f[5]), again = f[6] == "r" } or false
	end
	return quests[q] or nil
end
local function mine(e) -- whether this character can ever do it
	return bit(e.class, readable((select(3, UnitClass("player"))))) and bit(e.race, readable((select(3, UnitRace("player")))))
end
local function asks(name, q)
	local fn = C_QuestLog and C_QuestLog[name]
	if not fn then return false end
	local ok, v = pcall(fn, q)
	return ok and readable(v) and true or false
end
local function on(q) return asks("IsOnQuest", q) end
local function done(q) return asks("IsQuestFlaggedCompleted", q) end
-- -> now: { quest, count } on the log; soon: one still to come; over: one that is done; other: some quest or other
local function wanted(id, level)
	local f = find(ns.WantText, id)
	if not f then return {} end
	local r = {}
	local grey = level - 5 - math.floor(level / 10)
	for q, n in f[1]:gmatch("(%d+):(%d+)") do
		local e = quest(tonumber(q))
		if e then
			local it = { e = e, n = tonumber(n) }
			if on(e.q) then
				if not r.now or it.n > r.now.n then r.now = it end
			elseif mine(e) then
				if done(e.q) and not e.again then r.over = r.over or it
				elseif e.level > grey and math.max(e.min, e.level - 3) <= level + 6 then
					if e.again then r.again = r.again or it
					elseif not r.soon or e.level < r.soon.e.level then r.soon = it end
				else r.other, r.open = r.other or it, r.open or it end
			else r.other = r.other or it end
		end
	end
	for q in f[2]:gmatch("%d+") do
		local e = quest(tonumber(q))
		if e and mine(e) and not on(e.q) then
			if done(e.q) then r.over = r.over or { e = e, n = 1 } else r.starts = r.starts or e end
		end
	end
	return r
end

-- A quest in the log that this item belongs to, by what the game says: its item to use, or its name in what is to do.
local function inLog(id, name)
	local Q, near, nearId = C_QuestLog, nil, nil
	name = name:lower()
	local words = {} -- the words that count: "Letter to Jin'Zil" is "Darsok's letter to Jin'Zil" in the quest
	for w in name:gmatch("[^%s%-]+") do if #w >= 4 then words[#words + 1] = w end end
	for i = 1, Q and Q.GetInfo and Q.GetNumQuestLogEntries and tonumber(readable((Q.GetNumQuestLogEntries()))) or 0 do
		local ok, e = pcall(Q.GetInfo, i)
		if ok and type(e) == "table" and not readable(e.isHeader) and readable(e.questID) then
			local title = readable(e.title)
			local fine, link = pcall(GetQuestLogSpecialItemInfo or tostring, i)
			link = fine and readable(link)
			if type(link) == "string" and link:find("item:" .. id .. ":", 1, true) then return title, readable(e.questID) end
			local got, list = pcall(Q.GetQuestObjectives, e.questID)
			local read, story, todo = pcall(GetQuestLogQuestText or tostring, i)
			local short = {}
			local function add(t) t = readable(t); if type(t) == "string" then short[#short + 1] = t:lower() end end
			add(title)
			if read then add(todo) end
			for _, o in ipairs(got and type(list) == "table" and list or {}) do add(o.text) end
			local all = table.concat(short, "\n")
			story = read and readable(story)
			if all:find(name, 1, true) or type(story) == "string" and story:lower():find(name, 1, true) then return title, readable(e.questID) end
			local n = 0
			for _, w in ipairs(words) do if all:find(w, 1, true) then n = n + 1 end end
			if not near and n >= 2 and n == #words then near, nearId = title, readable(e.questID) end
		end
	end
	return near, nearId
end

---------------------------------------------------------------- the professions
local SKILL = { Leatherworking = 165, Tailoring = 197, Engineering = 202, Blacksmithing = 164, Cooking = 185, Alchemy = 171, ["First Aid"] = 129, Enchanting = 333, Fishing = 356 }
local MATS = { [1] = { "Engineering" }, [2] = { "Engineering" }, [3] = { "Engineering" }, [5] = { "Tailoring", "First Aid" }, [6] = { "Leatherworking" }, [7] = { "Blacksmithing", "Engineering" },
	[8] = { "Cooking" }, [9] = { "Alchemy" }, [12] = { "Enchanting" }, [10] = { "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Leatherworking", "Tailoring" } }
local BOOKS = { "Leatherworking", "Tailoring", "Engineering", "Blacksmithing", "Cooking", "Alchemy", "First Aid", "Enchanting", "Fishing" }
function ns.LineName(line) for name, l in pairs(SKILL) do if l == line then return name end end end
local function has(name) -- true, false, or nil when the game can't say
	local fn = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	if not fn then return nil end
	local ok, i, _, m = pcall(fn, SKILL[name])
	if not ok then return nil end
	if type(i) == "table" then m = i.maxRank end
	return (tonumber(readable(m)) or 0) > 0
end
-- From and to which skill a material brings points in a profession; nil when the plan has no use for it.
function ns.Span(id, line)
	local row = ns.UseText:match("\n" .. id .. "\t([^\t\n]*)")
	local a, b = ("," .. (row or "")):match("," .. line .. ":(%d+):(%d+)")
	return tonumber(a), tonumber(b)
end
local function rank(p) -- the skill in it, nil when the game can't say
	local fn = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	local ok, i, r = pcall(fn or tostring, SKILL[p])
	if ok and type(i) == "table" then r = i.rank or i.skillLevel end
	return tonumber(readable(r))
end
-- Cloth, leather, metal and stone the character's skill has left behind.
local function past(id, p, sub)
	if sub ~= 5 and sub ~= 6 and sub ~= 7 then return false end
	local _, to = ns.Span(id, SKILL[p])
	local r = to and rank(p)
	return r ~= nil and r ~= false and to ~= nil and r >= to
end
-- What the camp things of the character's own professions take of it: how many, and which.
local function camp(id)
	local n, what = 0, nil
	local row = ns.UseText:match("\n" .. id .. "\t[^\t\n]*\t([^\n]*)") or ""
	for line, k, name, made in row:gmatch("(%d+):(%d+):([^,:]+):([%d/]*)") do
		local ready = false -- one lies in the bags already
		for item in made:gmatch("%d+") do ready = ready or (C_Item.GetItemCount and tonumber(readable(C_Item.GetItemCount(tonumber(item), true))) or 0) > 0 end
		local ok, i, _, m = pcall(C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID or tostring, tonumber(line))
		if ok and type(i) == "table" then m = i.maxRank end
		if not ready and ok and (tonumber(readable(m)) or 0) > 0 then n, what = n + tonumber(k), what and "the camp" or name end
	end
	return n, what
end
-- What the player's own recipes use, read when a profession window is open: item -> profession and what is made of it.
function ns.LearnRecipes()
	local T = C_TradeSkillUI
	if not (T and T.GetAllRecipeIDs and T.GetRecipeInfo and T.GetRecipeSchematic and ns.db) then return end
	for _, f in ipairs({ T.IsTradeSkillLinked, T.IsTradeSkillGuild, T.IsNPCCrafting }) do -- somebody else's
		local ok, v = pcall(f)
		if ok and readable(v) then return end
	end
	local ok, base = pcall(T.GetBaseProfessionInfo or tostring)
	local p = ok and type(base) == "table" and (readable(base.parentProfessionName) or readable(base.professionName))
	if not p or not SKILL[p] then return end
	local ok2, all = pcall(T.GetAllRecipeIDs)
	local found = {}
	for _, id in ipairs(ok2 and type(all) == "table" and all or {}) do
		local ok3, i = pcall(T.GetRecipeInfo, id)
		if ok3 and type(i) == "table" and readable(i.learned) and readable(i.name) then
			local ok4, s = pcall(T.GetRecipeSchematic, id, false)
			for _, slot in ipairs(ok4 and type(s) == "table" and s.reagentSlotSchematics or {}) do
				for _, r in ipairs(slot.reagents or {}) do
					local item = tonumber(readable(r.itemID))
					if item then
						found[item] = found[item] or {}
						if #found[item] < 9 then table.insert(found[item], i.name) end
					end
				end
			end
		end
	end
	if not next(found) then return end
	ns.db.uses = ns.db.uses or {}
	ns.db.uses[p] = found
end
-- Two scales that only special patterns ask for: until which skill, and for what.
local SCALES = { [6470] = { 125, "a cloak (%d of them, skill %d), gloves (%d, skill %d) and a belt (%d, skill %d)", 8, 65, 6, 80, 10, 90 }, [6471] = { 140, "Deviate Scale Gloves (%d of them, skill %d) and Belt (%d, skill %d)", 2, 80, 10, 90 } }
local function madeOf(id, sub) -- "First Aid: Anti-Venom"
	local out = {}
	for p, items in pairs(ns.db.uses or {}) do
		local l = items[id]
		if l and has(p) ~= false and not past(id, p, sub) then
			out[#out + 1] = p .. ": " .. table.concat(l, ", ", 1, math.min(2, #l)) .. (#l > 2 and " and " .. #l - 2 .. " more" or "")
		end
	end
	table.sort(out)
	return #out > 0 and table.concat(out, ". ") or nil
end
-- When and for what the kitchen needs it: ": Roasted Kodo Meat, from skill 35 to 115. The recipe: Wunna Darkmane, Mulgore".
local foods
local function cook(id)
	if not foods then
		foods = {}
		for name, from, to, where, items in ns.FoodText:gmatch("([^\n\t]+)\t(%d+)\t(%d+)\t([^\t\n]*)\t([^\n]+)") do
			for i in items:gmatch("%d+") do
				i = tonumber(i)
				foods[i] = foods[i] or {}
				table.insert(foods[i], { name = name, from = tonumber(from), to = tonumber(to), where = where })
			end
		end
	end
	local list, r = foods[id], rank("Cooking")
	if not list or not r then return "" end
	local now, later
	for _, e in ipairs(list) do
		if r >= e.from and r < e.to and (not now or e.to > now.to) then now = e end
		if r < e.from and (not later or e.from < later.from) then later = e end
	end
	local e = now or later
	if not e then return ". It gives you no more points there" end
	local uses = ns.db.uses and ns.db.uses.Cooking
	local knows = e.where:find("from the start", 1, true) ~= nil
	for _, n in ipairs(uses and uses[id] or {}) do knows = knows or n == e.name end
	local source = e.where ~= "" and readable(UnitFactionGroup("player")) ~= "Alliance" and e.where or nil
	if not now then return (": %s, from skill %d (you have %d)"):format(e.name, e.from, r) .. (source and not knows and ". The recipe: " .. source or "") end
	return (": %s. %s. It gives points until skill %d (you have %d)"):format(e.name,
		knows and "You can cook it now" or "You can learn it now" .. (source and ": " .. source or ""), e.to, r)
end
-- What the item's own tooltip says of it.
function ns.BagSize(link) -- how many slots an ordinary bag has
	local ok, data = pcall(C_TooltipInfo and C_TooltipInfo.GetHyperlink or tostring, link)
	for _, l in ipairs(ok and type(data) == "table" and data.lines or {}) do
		local t = readable(l.leftText)
		local n = type(t) == "string" and t:lower():match("^(%d+) slot bag$")
		if n then return tonumber(n) end
	end
end
local function says(link, what)
	local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
	for _, l in ipairs(ok and type(data) == "table" and data.lines or {}) do
		local t = readable(l.leftText)
		if type(t) == "string" and t:find(what, 1, true) then return true end
	end
	return false
end

-- The skill a recipe needs, when it is more than the player has: ", from skill 150 (you have 98)".
local function needs(link, p)
	local fn = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	local ok, i, rank = pcall(fn or tostring, SKILL[p])
	if ok and type(i) == "table" then rank = i.rank or i.skillLevel end
	rank = tonumber(readable(rank))
	local ok2, data = pcall(C_TooltipInfo.GetHyperlink, link)
	for _, l in ipairs(ok2 and type(data) == "table" and data.lines or {}) do
		local t = readable(l.leftText)
		local want = type(t) == "string" and tonumber(t:match(p .. " %((%d+)%)"))
		if want then return rank and rank < want and (", from skill %d (you have %d)"):format(want, rank) or "" end
	end
	return ""
end
-- A recipe that drops: for the player, or for another character of theirs. nil when for neither or not a recipe.
function ns.Recipe(link, rolling)
	local name, _, _, _, _, _, _, _, _, _, _, class = C_Item.GetItemInfo(link)
	if not readable(name) then return false end
	if readable(class) ~= 9 then return nil end
	local v = ns.Keep(link, 1)
	if not v then return false end
	local id = tonumber(link:match("item:(%d+)"))
	local count = C_Item.GetItemCount or GetItemCount
	local ok, n = pcall(count or tostring, id, true) -- the bank too
	-- At a roll the item is not in the bags yet; in the loot window neither.
	local have = ok and (tonumber(readable(n)) or 0) > 0
	if v.learn and not have then
		local text = v.text:gsub("^Learn it, for", "new recipe for")
		if not rolling then return { kind = "up", text = (text:gsub("^new", "New")) } end
		-- Too hard for now: who can learn it at once comes first.
		if text:find("from skill", 1, true) then return { kind = "maybe", text = "Need only if nobody can learn it now: " .. text:gsub("^new recipe ", "") } end
		return { kind = "up", text = "NEED: " .. text }
	end
	if v.learn then return rolling and { kind = "maybe", text = "Greed: you have one already, not learned yet" } or nil end
	if rolling and v.act == "go" and says(link, ITEM_SPELL_KNOWN or "Already known") then return { kind = "maybe", text = "Greed: you know it already" } end
	if v.act == "send" then return { kind = "maybe", text = (rolling and "Greed: " or "Keep it: ") .. v.text:gsub("^Send it: ", ""):gsub("%. Or the Auction House.*$", "") } end
end

---------------------------------------------------------------- the verdict
local TOOLS = {} -- skinning knife, mining pick, hammers, rods, fishing poles, flint, Hearthstone, totems...
for id in ("6948,7005,2901,5956,6256,6365,6366,6367,12225,19022,19970,6219,10498,4471,4470,6218,6339,11130,11145,16207,5175,5176,5177,5178,5060,9149"):gmatch("%d+") do TOOLS[tonumber(id)] = true end
local asked = {} -- food whose text the game had not fetched: how often it was looked at
-- Waylaid Crates: a crate is read, filled with one of the bundles on its label, and brought to the camp outside the Crossroads for
-- Merchant's Favor. Its own text says what goes in; what one has of it is counted, the bank too.
ns.DOKIMI = { name = "Dokimi", map = 1413, x = 50.1, y = 29.32, npc = true }
function ns.Sealed(id) return id and id >= 248765 and id <= 248779 end
function ns.Crate(id, link)
	if not id or id < 248549 or id > 248779 or readable(UnitFactionGroup("player")) ~= "Horde" then return end
	if id == 248549 then return "use", "Right-click it to read what it wants" end
	if ns.Sealed(id) then return "use", "Full: bring it to Dokimi, outside the west gate of the Crossroads, for Merchant's Favor" end
	if id < 248682 or id > 248713 or id == 248700 or id == 248701 then return end
	local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
	local list, count = {}, C_Item.GetItemCount or GetItemCount
	for _, l in ipairs(ok and type(data) == "table" and data.lines or {}) do
		local t = readable(l.leftText)
		for line in (type(t) == "string" and t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[^:]*:", ""):gsub("|r", ""):gmatch("[^\n]+") do
			local n, name = line:match("^%- (%d+) (.+)$")
			if n then
				if (tonumber(readable(count(name, true))) or 0) >= tonumber(n) then return "use", ("You can fill it: %s %s. Then to Dokimi at the Crossroads"):format(n, name) end
				list[#list + 1] = n .. " " .. name
			end
		end
	end
	return "ask", #list > 0 and ("Fill it with %s, and bring it to Dokimi at the Crossroads for Merchant's Favor. Or sell it at the Auction House"):format(table.concat(list, " or ")) or "Fill it, and bring it to Dokimi at the Crossroads for Merchant's Favor. Or sell it at the Auction House"
end
local KNOWN = { [211527] = { "keep", "Your own bed: a minute in it and you earn more experience. Never sell it" },
	[281040] = { "go", "What was left of Traditions of the Bluff: only for show. Burn it for fun, or delete it" } }
---------------------------------------------------------------- Mangletooth's blessings for Blood Shards
local BLESS = { -- quest, name, what, its stat and how much, minutes
	{ q = 5042, name = "Agamaggan's Strength", short = "Strength", what = "+10 Strength", stat = "str", n = 10, min = 30 },
	{ q = 5043, name = "Agamaggan's Agility", short = "Agility", what = "+10 Agility", stat = "agi", n = 10, min = 30 },
	{ q = 5044, name = "Wisdom of Agamaggan", short = "Wisdom", what = "+10 Intellect", stat = "int", n = 10, min = 30 },
	{ q = 5045, name = "Rising Spirit", short = "Rising Spirit", what = "+25 Spirit", stat = "spi", n = 25, min = 30 },
	{ q = 5046, name = "Razorhide", short = "Razorhide", what = "+25% armor, hurts who hits you", stat = "armor", min = 10 },
}
-- The best three for the way the character plays: the tank's when it is down as one in the group.
function ns.Blessings()
	local spec = ns.PlaysSecond() and ns.Second() or ns.Spec()
	if not spec then return {} end
	local armor = UnitArmor and select(2, UnitArmor("player"))
	armor = tonumber(readable(armor)) or 500
	local l, best = {}, 0
	for i, b in ipairs(BLESS) do
		local worth = (spec[b.stat] or 0) * (b.n or armor * 0.25)
		l[i] = { b = b, worth = worth, i = i }
		if b.stat ~= "armor" then best = math.max(best, worth) end -- a tank's armor counts so much that nothing else would be left
	end
	table.sort(l, function(x, y) if x.worth ~= y.worth then return x.worth > y.worth end return x.i < y.i end)
	local out = {}
	for _, e in ipairs(l) do if #out < 3 and e.worth > best * 0.3 then out[#out + 1] = e.b end end
	return out, spec.name
end
local bless -- the note beside his window
local running = {} -- quest -> until when
local function blessText()
	local l, who = ns.Blessings()
	if #l == 0 then return nil end
	local shards = tonumber(readable(C_Item.GetItemCount and C_Item.GetItemCount(5075))) or 0
	local out, left = { ("|cffffd100For %s, with your %d Blood Shard%s:|r"):format(who, shards, shards == 1 and "" or "s") }, shards
	if not readable(C_QuestLog.IsQuestFlaggedCompleted(5052)) then
		out[#out + 1] = "|cffffb84dFirst hand in Blood Shards of Agamaggan, for one shard. Then he offers them.|r"
	end
	local short, brief = false, false
	for _, b in ipairs(l) do
		brief = brief or b.min == 10 and #l > 1
		local on = running[b.q] and running[b.q] > GetTime()
		local ok = on or left >= 4
		if ok and not on then left = left - 4 end
		short = short or not ok
		out[#out + 1] = ("%s%s|r  |cff999999%s, %d minutes%s|r"):format(on and "|cff66b3ff" or ok and "|cff40ff40" or "|cff808080", b.name, b.what, b.min, on and ", running" or "")
	end
	if short then out[#out + 1] = "|cff999999Four shards each. The quilboar in the Barrens drop them.|r" end
	if left >= 10 then out[#out + 1] = "|cff999999Enough left for Spirit of the Wind: 30% faster for 5 minutes.|r" end
	out[#out + 1] = "The time starts at once: take them right before you fight" .. (brief and ", Razorhide last." or ".")
	return table.concat(out, "\n")
end
ns.BlessText = blessText
local function atHim()
	local id = UnitGUID and readable(UnitGUID("npc"))
	return type(id) == "string" and id:match("-3430%-%x+$") ~= nil
end
local function window() return GossipFrame and GossipFrame:IsShown() and GossipFrame or QuestFrame and QuestFrame:IsShown() and QuestFrame or nil end
function ns.ShowBless()
	local at = ns.db and ns.db.bless and ns.Specs[ns.class] and atHim() and window()
	local text = at and blessText()
	if not text then if bless then bless:Hide() end return end
	if not bless then
		bless = CreateFrame("Frame", "LootlightBless", UIParent)
		bless:SetWidth(300)
		bless:SetFrameStrata("HIGH")
		bless:SetClampedToScreen(true)
		local b = bless:CreateTexture(nil, "BACKGROUND")
		b:SetAllPoints()
		b:SetColorTexture(0.04, 0.05, 0.07, 0.95)
		bless.text = bless:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		bless.text:SetPoint("TOPLEFT", 10, -10)
		bless.text:SetWidth(280)
		bless.text:SetJustifyH("LEFT")
		bless.text:SetSpacing(3)
	end
	bless.text:SetText(text)
	bless:SetHeight(bless.text:GetStringHeight() + 20)
	bless:ClearAllPoints()
	bless:SetPoint("TOPLEFT", at, "TOPRIGHT", 8, -10)
	bless:Show()
end
local pig = CreateFrame("Frame")
for _, e in ipairs({ "GOSSIP_SHOW", "GOSSIP_CLOSED", "QUEST_GREETING", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED", "QUEST_TURNED_IN" }) do pcall(pig.RegisterEvent, pig, e) end
pig:SetScript("OnEvent", function(_, e, q)
	if e == "QUEST_TURNED_IN" then
		for _, b in ipairs(BLESS) do if b.q == readable(q) then running[b.q] = GetTime() + b.min * 60 end end
	end
	if e == "GOSSIP_SHOW" or e:find("^QUEST") and not e:find("FINISHED", 1, true) or bless and bless:IsShown() then C_Timer.After(0.2, ns.ShowBless) end
end)
function ns.Librarian()
	if readable(UnitFactionGroup("player")) == "Alliance" then return "Garion Wendell in Stormwind, Mage Quarter", "Stormwind City", { name = "Garion Wendell", map = 1453, x = 37.8, y = 80.3, npc = true } end
	return "Owen Thadd in the Undercity, Magic Quarter", "Undercity", { name = "Owen Thadd", map = 1458, x = 73.4, y = 33, npc = true }
end
-- How many books were handed in, and how many more until the next of the four rewards.
function ns.BooksDone()
	local n = 0
	for _, q in pairs(ns.Books or {}) do if readable(C_QuestLog.IsQuestFlaggedCompleted(q)) then n = n + 1 end end
	for _, goal in ipairs({ 10, 20, 25, 35 }) do if n < goal then return n, goal - n end end
	return n
end
-- In the librarian's city with books in the bags: said once a visit.
local reminded = false
local function books()
	local who, city = ns.Librarian()
	if readable(GetRealZoneText and GetRealZoneText()) ~= city then reminded = false; return end
	if reminded or not (ns.db and ns.db.keep) then return end
	local n = 0
	for id, q in pairs(ns.Books or {}) do
		if (tonumber(readable(C_Item.GetItemCount and C_Item.GetItemCount(id, true))) or 0) > 0 and not readable(C_QuestLog.IsQuestFlaggedCompleted(q)) then n = n + 1 end
	end
	reminded = true
	if n > 0 then print(("|cffffd100Lootlight:|r you have %d library book%s, in your bags or bank, for %s. My bags shows the way, under Use now."):format(n, n == 1 and "" or "s", who)) end
end
local guide = CreateFrame("Frame")
guide:RegisterEvent("ZONE_CHANGED_NEW_AREA")
guide:RegisterEvent("PLAYER_ENTERING_WORLD")
guide:SetScript("OnEvent", function() C_Timer.After(4, books) end)
local SPEED = { [2459] = true, [287975] = true, [288898] = true }
local function vendor(price) return price > 0 and "vendor pays " .. ns.Coins(price) or "a vendor gives nothing" end
-- link, how many, whether it is bound to the character, whether it can be opened
-- -> { act = "go", "send", "use", "ask" or "keep", text }, false while the game is loading it
-- What the spells of one class use up.
local REAGENTS = {}
for class, list in pairs({
	WARLOCK = { [6265] = "your demons, Healthstones and Soulstones", [5565] = "Inferno", [16583] = "Ritual of Doom" },
	SHAMAN = { [17030] = "Reincarnation, to come back to life", [17057] = "Water Breathing", [17058] = "Water Walking" },
	MAGE = { [17020] = "Arcane Brilliance", [17031] = "your teleports", [17032] = "your portals" },
	PRIEST = { [17028] = "Prayer of Fortitude", [17029] = "your group prayers" },
	DRUID = { [17034] = "Rebirth", [17035] = "Rebirth", [17036] = "Rebirth", [17037] = "Rebirth", [17038] = "Rebirth", [17021] = "Gift of the Wild", [17026] = "Gift of the Wild" },
	PALADIN = { [17033] = "Divine Intervention", [21177] = "your greater blessings" },
	ROGUE = { [5140] = "Vanish", [5530] = "Blind", [2928] = "your poisons", [2930] = "your poisons", [5173] = "your poisons", [8923] = "your poisons", [8924] = "your poisons" },
}) do for id, what in pairs(list) do REAGENTS[id] = { class, what } end end
-- What a key opens.
local KEYS = {
	[5020] = "Opens a Kolkar's Booty chest in the Barrens: 44, 38 (Lushwater Oasis), 43, 23 or 53, 42. The key is used up",
	[7146] = "Opens the doors to the Armory and the Cathedral of the Scarlet Monastery",
	[6893] = "Opens the back door of Gnomeregan",
	[11000] = "Opens the doors of Blackrock Depths",
	[13704] = "Opens Scholomance",
	[18249] = "Opens the doors of Dire Maul",
}
-- What one brings at the Auction House and how many days old that is, as Auctionator saw it; nil without it.
function ns.Market(link)
	local api = ns.db.market and type(Auctionator) == "table" and type(Auctionator.API) == "table" and Auctionator.API.v1
	if type(api) ~= "table" then return nil end
	local id = tonumber(link:match("item:(%d+)"))
	local function ask(name, what)
		local ok, n = pcall(api[name], "Lootlight", what)
		n = ok and tonumber(readable(n)) or nil
		return n
	end
	-- By the link first: "of the Bear" and "of the Owl" are not the same thing. Never by the number alone for those.
	local each = link:find("|H", 1, true) and api.GetAuctionPriceByItemLink and ask("GetAuctionPriceByItemLink", link)
	local suffix = tonumber(link:match("item:%d+:[^:|]*:[^:|]*:[^:|]*:[^:|]*:[^:|]*:(%-?%d+)")) or 0
	if not each and suffix == 0 and api.GetAuctionPriceByItemID then each = ask("GetAuctionPriceByItemID", id) end
	if not each or each <= 0 then return nil end
	return each, api.GetAuctionAgeByItemLink and link:find("|H", 1, true) and ask("GetAuctionAgeByItemLink", link) or api.GetAuctionAgeByItemID and ask("GetAuctionAgeByItemID", id) or nil
end
local function rough(n) -- a price from yesterday needs no copper
	return ns.Coins(n >= 10000 and math.floor(n / 100 + 0.5) * 100 or n >= 1000 and math.floor(n / 100 + 0.5) * 100 or n)
end
local CLOTH = { MAGE = true, PRIEST = true, WARLOCK = true }
local judge, whose
-- A stronger one in the bags for the very same stats, that can be used already: its link.
local function stronger(link, sub, raises, much, level)
	local C, best, most = C_Container, nil, much
	for bag = 0, C and C.GetContainerNumSlots and 4 or -1 do
		for slot = 1, tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local other = i and readable(i.hyperlink)
			if other and other:match("item:(%d+)") ~= link:match("item:(%d+)") then
				local _, _, _, _, min, _, _, _, _, _, _, class, kind = C_Item.GetItemInfo(other)
				if readable(class) == 0 and readable(kind) == sub and (tonumber(readable(min)) or 99) <= level then
					local good, same, _, more = ns.Boost(other)
					if good and same == raises and (more or 0) > (most or 0) then best, most = other, more end
				end
			end
		end
	end
	return best
end
function ns.Keep(link, count, bound, opens, spare) -- spare: the others have theirs already
	-- The player's own word comes first. Only a quest that needs it now comes before "always sell".
	local id = tonumber(link:match("item:(%d+)"))
	local word = ns.db.mine and ns.db.mine[id]
	if word == "keep" then return { act = "keep", text = "You said: always keep it", mine = word } end
	if word == "sell" and not wanted(id, readable(UnitLevel("player")) or 1).now then
		return { act = "go", text = "You said: always sell it. " .. vendor((ns.Price(link) or 0) * (count or 1)):gsub("^%l", string.upper), mine = word }
	end
	local v, bind = whose(link, count, bound, opens, spare)
	if not v or bound or bind == 1 then return v end
	local class = readable((select(12, C_Item.GetItemInfo(link))))
	local mat = v.act == "keep" and (class == 7 or class == 3)
	if v.act ~= "go" and v.act ~= "ask" and v.act ~= "send" and not mat then return v end
	local each, days = ns.Market(link)
	if not each then return v end
	count = count or 1
	-- The house keeps 5%, and the way there and the deposit should be worth it.
	local all, shop = each * count * 0.95, (ns.Price(link) or 0) * count
	local better = all > shop * 1.3 and all - shop >= 100
	local what = "Auction House about " .. rough(math.floor(all)) .. ((days or 0) > 7 and " (seen " .. days .. " days ago)" or "")
	if mat then -- kept, but good to know should the player rather have the money
		if better then v.text, v.worth = v.text .. ". " .. what, math.floor(all) end
		return v
	end
	-- The player's choice, the same for all characters: materials to the others, or for money when they bring that much.
	local least = LootlightAccount and tonumber(LootlightAccount.profit)
	if v.act == "send" and (class == 7 or class == 3) and least and better and all >= least then
		local text = v.text:gsub("%. Or the Auction House$", ""):gsub("^Send it: ", "Or send it: ")
		return { act = "go", text = what .. ". " .. text, ah = math.floor(all) }
	end
	if v.act == "send" then
		v.text = v.text:gsub("%. Or the Auction House$", "") .. (better and ". Or the " .. what or "")
		return v
	end
	local text, n = v.text:gsub(", or try the Auction House", "")
	local m
	text, m = text:gsub("try the Auction House first, ", "")
	if better then v.text, v.ah = what .. ". " .. text:gsub("^%l", string.upper), math.floor(all)
	else v.text = text .. (n + m > 0 and ", and the Auction House hardly more" or "") end
	return v
end
function whose(link, count, bound, opens, spare)
	local v, bind = judge(link, count, bound, opens)
	local function mine() -- nobody to send it to
		if v and v.orKeep then v.act, v.text, v.orKeep = "keep", "To use", nil end
		return v
	end
	if spare or not v or v.act ~= "go" and v.act ~= "ask" or bound or bind == 1 or v.own then return mine() end
	-- Not for this character: for another one of the player's?
	local id = tonumber(link:match("item:(%d+)"))
	local _, _, quality, _, min, _, _, _, _, _, _, class, sub = C_Item.GetItemInfo(link)
	quality, min, class, sub = readable(quality) or 1, readable(min) or 0, readable(class), readable(sub)
	local page = id >= 16645 and id <= 16656
	if quality == 0 or class == 12 and not page then return v end
	local kind, lines = nil, nil
	local classes = class ~= 2 and class ~= 4 and ns.ClassLine(link)
	if page then kind = not asks("IsQuestFlaggedCompleted", 6504) and "page" or nil
	elseif REAGENTS[id] then kind, lines = "class", REAGENTS[id][1]:lower()
	elseif classes then
		if classes:find(ns.class:lower(), 1, true) then return v end
		kind, lines = "class", classes
	elseif class == 6 then kind = "ammo"
	elseif class == 1 and sub == 0 then sub = ns.BagSize(link); kind = sub and "bag"
	elseif class == 0 then kind = "drink"
	elseif id == 17056 then kind = "feather"
	elseif class == 2 or class == 4 then kind = "gear"
	elseif class == 9 then kind, lines = "craft", { SKILL[BOOKS[sub] or ""] }
	elseif class == 7 or class == 3 then
		kind, lines = "craft", {}
		for l in (ns.MatText:match(";" .. id .. ":([%d,]+)") or ""):gmatch("%d+") do lines[#lines + 1] = tonumber(l) end
		if #lines == 0 and sub ~= 10 then for _, p in ipairs(MATS[sub] or {}) do lines[#lines + 1] = SKILL[p] end end
	end
	if kind == "craft" and ns.AllyFood and ns.AllyFood[id] and readable(UnitFactionGroup("player")) == "Horde" then -- no cook of the Horde gets its recipe, the others neither
		for i = #lines, 1, -1 do if lines[i] == SKILL.Cooking then table.remove(lines, i) end end
		if #lines == 0 then return v end
	end
	local c, why, much, unsure = nil, nil, nil, nil
	if kind then c, why, much, unsure = ns.ForOther(link, kind, sub, min, lines) end
	if unsure then
		local price = kind == "gear" and ns.Price(link) or 0
		return { act = "ask", unsure = true, text = why .. (v.tail or "") .. (price > 0 and ". The vendor pays " .. ns.Coins(price) or "") }
	end
	if c then return { act = "send", text = "Send it: " .. why .. (v.orKeep and ". " .. v.text or "") .. (v.tail or "") .. (quality >= 2 and ". Or the Auction House" or ""), to = c, much = much } end
	return mine()
end
function judge(link, count, bound, opens)
	local id = tonumber(link:match("item:(%d+)"))
	local name, _, quality, _, min, _, _, _, _, _, price, class, sub, bind = C_Item.GetItemInfo(link)
	bind = readable(bind)
	if bind == 1 then bound = true end
	name, quality, min, price, class, sub = readable(name), readable(quality) or 1, readable(min) or 0, readable(price) or 0, readable(class), readable(sub)
	if not (id and name and class) then return false end
	local level = readable(UnitLevel("player")) or 1
	local function say(act, text) return { act = act, text = text }, bind end
	if TOOLS[id] then return say("keep", id == 6948 and "Your way home" or "A tool you need") end
	if KNOWN[id] then return say(KNOWN[id][1], KNOWN[id][2]) end
	if id == 5075 and readable(UnitFactionGroup("player")) ~= "Alliance" then
		local names, spec = {}, nil
		local l, who = ns.Blessings()
		for i, b in ipairs(l) do names[i], spec = b.short, who end
		return say("keep", "Mangletooth, in the cage in Camp Taurajo, gives blessings for them, 4 each" .. (spec and (". For %s: %s"):format(spec, table.concat(names, ", ")) or ""))
	end
	local act, what = ns.Crate(id, link)
	if act then return say(act, what) end
	local q = ns.Books and ns.Books[id]
	if q and not readable(C_QuestLog.IsQuestFlaggedCompleted(q)) then
		local who, city = ns.Librarian()
		local n, more = ns.BooksDone()
		local far = more and (" %d handed in, %d more to your next reward"):format(n, more) or ""
		if readable(GetRealZoneText and GetRealZoneText()) == city then return say("use", ("A library book for %s: you are in the right city.%s"):format(who, far)) end
		return say("keep", ("A library book for %s.%s. It can wait in the bank"):format(who, far))
	end
	local R = REAGENTS[id]
	if R and R[1] == ns.class then return say("keep", "For " .. R[2]) end
	if R then return say("go", ("Only %ss use it: %s"):format(R[1]:lower(), vendor(price * (count or 1)))) end
	if id == 17056 then -- Light Feather
		if ns.class == "MAGE" or ns.class == "PRIEST" then return say("keep", "For your Slow Fall or Levitate") end
		return say("ask", "Mages and priests need it for Slow Fall and Levitate: " .. vendor(price * (count or 1)) .. ", or send it to one")
	end
	-- What only some classes can use, such as the scrolls a mage deciphers.
	local classes, skill = nil, nil
	if class ~= 2 and class ~= 4 and class ~= 12 then classes, skill = ns.ClassLine(link) end
	if classes and quality > 0 then
		if not classes:find(ns.class:lower(), 1, true) then return say("go", ("Only for %s: %s%s"):format(classes, vendor(price * (count or 1)), not bound and ", or try the Auction House" or "")) end
		if name:find("^Scroll: ") then return say("use", "Decipher it with Comprehend Scroll" .. (skill and ", from Comprehension " .. skill or "")) end
	end
	if opens then return say("use", "Open it: there is something in it") end
	local page = id and id >= 16645 and id <= 16656 and id - 16644 or nil
	if page then -- twelve pages, four to a chapter, three chapters for The Lost Pages
		if asks("IsQuestFlaggedCompleted", 6504) then return say("go", "You have done The Lost Pages: " .. vendor(price * (count or 1)) .. (not bound and ", or try the Auction House" or "")) end
		local lack = {}
		for n = 1, 12 do
			local have = function(i) return (tonumber(readable((C_Item.GetItemCount or GetItemCount)(i, true))) or 0) > 0 end
			if not have(16644 + n) and not have(16642 + math.floor((n - 1) / 4)) and n ~= page then lack[#lack + 1] = n end
		end
		local rest = (#lack == 0 and "You have them all: right-click them" or "You lack " .. table.concat(lack, ", ")) .. ((count or 1) > 1 and ". One is enough" or "")
		local first = ("Page %d of %d for The Lost Pages. "):format(page, 12)
		local spec = ns.CastsSpells(ns.Spec()) and ns.Spec() or ns.CastsSpells(ns.Second()) and ns.Second()
		if not spec then return say(#lack <= 4 and "keep" or "ask", first .. "The gloves are best for casters, you get only experience. " .. rest) end
		local r = say(#lack <= 4 and "keep" or "ask", first .. ("Good for you (%s): gloves with %s. "):format(spec.name, CLOTH[ns.class] and "Intellect and Stamina" or "spell power") .. rest)
		r.own = true -- collected here, not sent away
		return r, bind
	end
	local w = wanted(id, level)
	if w.starts then return say(w.starts.min > level and "keep" or "use", ("Starts the quest %s%s"):format(w.starts.title, w.starts.min > level and ", from level " .. w.starts.min or ": right-click it")) end
	if w.now and w.now.n == 0 then local r = say("keep", "Use it for your quest " .. w.now.e.title); r.quest, r.q = w.now.e.title, w.now.e.q; return r end
	if w.now then local r = say("keep", ("Your quest %s wants %s"):format(w.now.e.title, w.now.n > 1 and w.now.n .. " of them" or "it")); r.quest, r.q = w.now.e.title, w.now.e.q; return r end
	local gear = class == 2 or class == 4
	if w.soon and not (gear and bound) then
		local e, n = w.soon.e, w.soon.n
		return say("keep", ("%s for the quest %s (level %d)%s"):format(n > 1 and "Keep " .. n or "Keep it", e.title, e.level, n > 0 and (count or 1) > n and ", the rest can go" or ""))
	end
	if w.again and not gear and class ~= 7 then return say("keep", ("For the quest %s, which you can do again and again"):format(w.again.e.title)) end
	if class == 12 then
		local title, q = inLog(id, name)
		if title then local r = say("keep", "For your quest " .. title); r.quest, r.q = title, q; return r end
		if w.over and w.open then return say("ask", ("The quest %s is done, but %s wants it too, and you have not done that"):format(w.over.e.title, w.open.e.title)) end
		if w.over then return say("go", ("Its quest is done: %s. Most likely safe to delete"):format(w.over.e.title)) end
		if w.other then return say("ask", ("For the quest %s, which you don't have"):format(w.other.e.title)) end
		return say("ask", "A quest item I can't place: keep it while you do quests around here")
	end
	local mine = class ~= 0 and class ~= 2 and class ~= 4 and madeOf(id, class == 7 and sub)
	if mine then
		local more = mine:match("^Cooking: [^:]*$") and cook(id)
		return say("keep", "For your " .. (more and more ~= "" and more:sub(1, 1) == ":" and "Cooking" .. more or mine))
	end
	if quality == 0 then return say("go", "Junk: " .. vendor(price * (count or 1))) end
	price = price * (count or 1)
	local trade = not bound and ", or try the Auction House" or ""
	if gear then
		if class == 2 and sub == 20 then return say("keep", "For fishing") end
		local v = ns.Judge(link)
		if v == false then return false end
		if not v then
			local T = C_TransmogCollection
			local ok, got = pcall(T and T.PlayerHasTransmog or tostring, id)
			if ok and readable(got) == true then return say("go", "Only for looks, and the look is in your collection already: " .. vendor(price)) end
			return say("ask", "Only for looks: wear it if you like it. " .. vendor(price):gsub("^%l", string.upper)) end
		local w, other, own = ns.JudgeSecond(link)
		if own then return say("keep", w.text) end
		if v.kind == "up" then return say(min > level and "keep" or "use", min > level and v.text or "Wear it: " .. v.text) end
		if w and w.kind == "up" then return say("keep", ("Keep it for %s: %s"):format(other, w.text)) end
		if v.kind == "maybe" then return say("ask", v.text) end
		if w and (w.kind == "maybe" or w.kind == "same") then return say("ask", ("For %s: %s"):format(other, w.text)) end
		if quality >= 2 and quality <= 4 and has("Enchanting") then
			local r = say("go", ("%s: disenchant it. Else %s%s"):format(v.text, vendor(price), trade))
			r.dust = true
			return r, bind
		end
		return say("go", ("%s: %s%s"):format(v.text, vendor(price), quality >= 2 and trade or ""))
	elseif class == 0 then
		if SPEED[id] then return say("keep", "Runs you out of trouble") end
		-- Camp and kitchen food: however little it heals, it makes levelling quicker.
		local xp, late, fed
		if level < 60 then xp, late, fed = ns.FoodXP(link) end
		if xp then return say("keep", ("Eat it before you hunt: %d%% more experience from kills%s"):format(xp, min > level and ", from level " .. min or "")) end
		if late then -- look again in a moment; never call it weak without having read it
			asked[id] = (asked[id] or 0) + 1
			if asked[id] <= 8 then return false end
			return say("keep", "To use")
		end
		if fed then return say("keep", "Eat it before you hunt: it makes you well fed") end
		local good, raises, lowers, much = ns.Boost(link)
		-- A healing potion far below the level is weak; an elixir that helps this very spec is used here before anybody else gets it.
		if min > 0 and min < level - (good and 40 or 20) then return say("go", "Weak for your level: " .. vendor(price)) end
		if good == false then
			local two = ns.Second()
			if two and ns.Boost(link, two) then return say("keep", "To use as " .. two.name) end
			return say("go", ("%s, nothing for %s: %s%s"):format(lowers and ("More %s but less %s"):format(raises, lowers) or "Only " .. raises, ns.Spec().name, vendor(price), trade))
		end
		local other = good and stronger(link, sub, raises, much, level)
		if other then -- the weaker one is for somebody else, if there is anybody; else it is used here after all
			local r = say("go", "You have a stronger one: " .. (other:match("%[(.-)%]") or "the other"))
			r.orKeep = true
			return r, bind
		end
		return say("keep", min > level and "To use from level " .. min or "To use")
	elseif class == 7 or class == 3 then
		local who, sure, needs, left = {}, true, MATS[sub], {}
		local own = ns.MatText:match(";" .. id .. ":([%d,]+)")
		if own then
			if ("," .. own .. ","):find(",0,", 1, true) then return say("keep", "For your camp") end
			needs = {}
			for p, line in pairs(SKILL) do if ("," .. own .. ","):find("," .. line .. ",", 1, true) then needs[#needs + 1] = p end end
			table.sort(needs)
			for _, p in ipairs(MATS[sub] or {}) do if sub ~= 10 and not table.concat(needs, ","):find(p, 1, true) then needs[#needs + 1] = p end end
		end
		for _, p in ipairs(needs or {}) do
			local h = has(p)
			if h and class == 7 and past(id, p, sub) then left[#left + 1] = ("%s (%d)"):format(p, rank(p))
			elseif h then who[#who + 1] = p elseif h == nil then sure = false end
		end
		-- Cooking alone, and nobody of the Horde sells or gives the recipe: no use here, unless it was learned some other way.
		local far = #who == 1 and who[1] == "Cooking" and ns.AllyFood and ns.AllyFood[id]
		local uses = far and ns.db.uses and ns.db.uses.Cooking and ns.db.uses.Cooking[id]
		if far and not (uses and #uses > 0) and readable(UnitFactionGroup("player")) == "Horde" then
			return say("go", ("Only for %s, a recipe of the Alliance. %s%s"):format(far, vendor(price):gsub("^%l", string.upper), trade))
		end
		local S = SCALES[id]
		if S and who[1] == "Leatherworking" and (rank("Leatherworking") or 0) < S[1] then
			return say("keep", "For your Leatherworking: " .. S[2]:format(unpack(S, 3)) .. ". You need the patterns; the belt's is a reward of Deviate Eradication in Wailing Caverns")
		end
		if #who > 0 then return say("keep", "For your " .. table.concat(who, " and ") .. (#who == 1 and who[1] == "Cooking" and cook(id) or "")) end
		if #left > 0 then
			local n, what = camp(id)
			if n > 0 and (count or 1) <= n then return say("keep", ("For %s"):format(what == "the camp" and "your camp" or "a " .. what)) end
			local r = say("ask", ("Your %s has outgrown it: %s%s"):format(table.concat(left, " and "), vendor(price), trade))
			r.tail = n > 0 and (". Keep %d for %s"):format(n, what == "the camp" and "your camp" or "a " .. what) or ""
			r.text = r.text .. r.tail
			return r
		end
		if not sure or not needs then return say("ask", "I don't know which profession uses it: " .. vendor(price) .. trade) end
		return say("go", ("You have no %s: try the Auction House first, %s"):format(sub == 10 and not own and "craft that uses it" or table.concat(needs, " or "), vendor(price)))
	elseif class == 9 then
		local p = BOOKS[sub]
		local h = p and has(p)
		if says(link, ITEM_SPELL_KNOWN or "Already known") then return say("go", "You know it already: " .. vendor(price) .. trade) end
		if h then
			local yet = needs(link, p)
			local r = say(yet == "" and "use" or "keep", "Learn it, for your " .. p .. yet)
			r.learn = true
			return r
		end
		if h == false then return say("go", ("For %s, which you don't have: %s%s"):format(p, vendor(price), trade)) end
		return say("ask", "A recipe or book. " .. vendor(price):gsub("^%l", string.upper))
	elseif class == 1 and sub == 0 and ns.BagSize(link) and ns.WornBags() then
		local size = ns.BagSize(link)
		local least = ns.SmallBag(ns.WornBags(), size)
		if least == 0 then return say("use", "Put it on: you have room for one more bag") end
		if least then return say("use", ("Put it on: %d slots, your smallest bag has %d"):format(size, least)) end
		-- The bank of Forever has places for bags too, each to be bought; what it holds was noted when it was open.
		local bank, sell = ns.db.bankBags, vendor(price):gsub("^%l", string.upper)
		local mine = (bound or bind == 1) and "Bound to you, so nobody else can use it. " or ""
		local small
		for _, n in ipairs(bank and bank.sizes or {}) do if n < size and (not small or n < small) then small = n end end
		if small then
			local r = say("use", small == 0 and ("Put it into the empty bag place in your bank: %d more slots"):format(size) or ("Put it into your bank: %d slots, the smallest bag there has %d"):format(size, small))
			r.bank = true
			return r
		end
		if bank and bank.cost then return say("ask", mine .. ("No bigger than the bags you have. One more bag place in your bank costs %s. "):format(ns.Coins(bank.cost)) .. sell) end
		if bank then return say(mine ~= "" and "go" or "ask", mine .. "No bigger than the bags you have. " .. sell) end
		return say("ask", mine .. "No bigger than the bags you wear. The bank may have room for a bag. " .. sell)
	elseif class == 1 or class == 11 then return say("ask", "A bag: bigger than one you wear? Then put it on. " .. vendor(price):gsub("^%l", string.upper))
	elseif class == 5 then return say("keep", "Spells use it up")
	elseif class == 6 then
		local c = ns.class
		if c == "HUNTER" or c == "WARRIOR" or c == "ROGUE" then return say("keep", "Ammunition") end
		return say("go", "Ammunition, and you don't shoot: " .. vendor(price) .. trade .. (not bound and ns.NoOthers() and ". A hunter of yours could use it? Log in with it once, so that I know it" or ""))
	elseif class == 13 then return say("keep", KEYS[id] or "A key")
	elseif class == 15 and (sub == 2 or sub == 5) then return say("use", "A pet or a mount: right-click it") end
	if name:find("[Ll]ockbox") or name:find("Strongbox") or says(link, LOCKED or "Locked") then return say("keep", "Locked: a rogue can open it for you") end
	if says(link, "Use:") then return say(quality >= 3 and "keep" or "ask", "It does something: read the green line" .. (quality >= 3 and ", and keep it if you like it" or ". " .. vendor(price):gsub("^%l", string.upper))) end
	if w.over then return say("go", ("Its quest is done: %s. %s"):format(w.over.e.title, (vendor(price):gsub("^%l", string.upper)))) end
	return say("ask", "I know no use for it: " .. vendor(price) .. trade)
end

---------------------------------------------------------------- the list
local GROUPS = { { "go", "Can go" }, { "send", "Send" }, { "use", "Use now" }, { "ask", "Not sure" }, { "keep", "Keep" } }
local COLOR = { go = "ffffb84d", send = "ffd98cff", use = "ff4de06a", ask = "ffffd100", keep = "ff7fd4ff" }
local PER, ROW, W, TOP, FOOT = 9, 44, 560, 76, 32 -- lines, their height, and what is above and below them
local box, tabs, rows, shown, page = nil, {}, {}, "go", 1
local function open(frame) return frame and frame:IsShown() and true or false end
local banking = false -- whether the bank is open: only then does the game say what lies in it
local function bankBags()
	local t = {}
	for name, i in pairs(Enum and Enum.BagIndex or {}) do
		if type(name) == "string" and type(i) == "number" and (name == "Bank" or name == "Reagentbank" or name:find("^BankBag_") or name:find("^CharacterBankTab_%d")) then t[#t + 1] = i end
	end
	if #t == 0 then t = { -1, 6, 7, 8, 9, 10, 11, 12 } end
	table.sort(t)
	return t
end
-- The bags in the open bank: the size of each, 0 for a place that is bought and empty; and what the next place costs.
local function noteBank()
	local B, kind, C = C_Bank, Enum and Enum.BankType and Enum.BankType.Character, C_Container
	if not (banking and B and kind and B.FetchPurchasedBankTabData and ns.db) then return end
	local bags = B.ShouldUsePlayerBagsInBank
	if not bags or readable(bags()) ~= true then return end
	local ok, tabs = pcall(B.FetchPurchasedBankTabData, kind)
	if not ok or type(tabs) ~= "table" or not tabs[1] then return end
	local t = { sizes = {} }
	for i = 2, #tabs do -- the first is the bank itself
		local n = tonumber(readable(C.GetContainerNumSlots(readable(tabs[i].ID) or -99)))
		if n then t.sizes[#t.sizes + 1] = n end
	end
	local fine, next = pcall(B.FetchNextPurchasableBankTabData or tostring, kind)
	t.cost = fine and type(next) == "table" and tonumber(readable(next.tabCost)) or nil
	ns.db.bankBags = t
end
-- Gear in the bags, and the open bank, that can be sent: each kind once.
function ns.LooseGear()
	local list, seen, C = {}, {}, C_Container
	local bags = { 0, 1, 2, 3, 4 }
	for _, bag in ipairs(banking and bankBags() or {}) do if bag < 0 or bag > 5 then bags[#bags + 1] = bag end end
	for _, bag in ipairs(bags) do
		for slot = 1, C and C.GetContainerNumSlots and tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local link = i and readable(i.hyperlink)
			if link and not seen[link] and not readable(i.isBound) then
				seen[link] = true
				local _, _, quality, _, _, _, _, _, _, _, _, class, _, bind = C_Item.GetItemInfo(link)
				if (class == 2 or class == 4) and (quality or 0) > 0 and bind ~= 1 then list[#list + 1] = link end
			end
		end
	end
	return list
end
local function collect()
	ns.Stale()
	ns.NoteBags()
	noteBank()
	local C, out, late, at = C_Container, { go = {}, send = {}, use = {}, ask = {}, keep = {} }, false, {}
	local bags = { 0, 1, 2, 3, 4, 5 } -- 5: the reagent bag
	for _, bag in ipairs(banking and bankBags() or {}) do if bag < 0 or bag > 5 then bags[#bags + 1] = bag end end
	for k, bag in ipairs(bags) do
		local bank = k > 6
		for slot = 1, C and C.GetContainerNumSlots and tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local link = i and readable(i.hyperlink)
			if link then
				local id = link:match("item:(%d+)")
				local gear = C_Item.GetItemInfo(link) and (select(12, C_Item.GetItemInfo(link)) == 2 or select(12, C_Item.GetItemInfo(link)) == 4)
				local key = (gear and link or id) .. (bank and " bank" or "") -- a pile in several slots is one line
				local n = tonumber(readable(i.stackCount)) or 1
				local free = not readable(i.isLocked) -- locked: it lies in a mail already
				local e = at[key]
				if e then e.piles[#e.piles + 1] = { bag = bag, slot = slot, free = free } end
				if e then
					at[key].n = at[key].n + n
					if free and not at[key].free then at[key].bag, at[key].slot, at[key].free = bag, slot, true end
				else at[key] = { link = link, n = n, bound = readable(i.isBound), opens = readable(i.hasLoot) and not readable(i.isLocked), icon = readable(i.iconFileID), bag = bag, slot = slot, free = free, gear = gear, bank = bank, piles = { { bag = bag, slot = slot, free = free } } }; at[#at + 1] = at[key] end
			end
		end
	end
	local sent = {} -- gear of which one is sent out of the bags already
	for k = 1, #at do -- of seven pants another character wants one: the rest can go
		local e = at[k]
		local v = e.gear and (#e.piles > 1 or banking) and ns.Keep(e.link, 1, e.bound, e.opens)
		if v and v.act == "send" then
			if sent[e.link] then e.spare, v = true, nil else sent[e.link] = true end
		end
		if v and v.act == "send" and #e.piles > (v.much or 1) then
			local much = v.much or 1
			table.sort(e.piles, function(a, b) -- what lies in the mail already is what is sent
				if a.free ~= b.free then return b.free end
				return a.bag * 100 + a.slot < b.bag * 100 + b.slot
			end)
			local rest = { link = e.link, n = #e.piles - much, bound = e.bound, icon = e.icon, gear = true, bank = e.bank, piles = {}, spare = true }
			for i, p in ipairs(e.piles) do
				local to = i <= much and e or rest
				if to == rest then rest.piles[#rest.piles + 1] = p end
				if i == 1 or i == much + 1 or p.free and not to.free then to.bag, to.slot, to.free = p.bag, p.slot, p.free end
			end
			e.n = much
			at[#at + 1] = rest
		end
	end
	for _, e in ipairs(at) do
		local v = ns.Keep(e.link, e.n, e.bound, e.opens, e.spare)
		if v then
			if e.bank and v.quest and v.act == "keep" and ns.Planned(v.q, v.quest) then v.act, v.text = "use", ("Take it with you: your quest %s needs it"):format(v.quest) end
			e.stay = v.bank -- its place is in the bank: dragged there by hand
			e.text, e.dust, e.to, e.ah, e.worth, e.mine = v.text, v.dust, v.to, v.ah, v.worth, v.mine
			e.price = (ns.Price(e.link) or 0) * e.n
			e.each = not e.bound and open(AuctionHouseFrame) and ns.Market(e.link) or nil
			table.insert(out[v.act], e)
		else late = true end
	end
	table.sort(out.go, function(a, b) return math.max(a.price, a.ah or 0) > math.max(b.price, b.ah or 0) end)
	if banking then -- what lies in the bank first: that is what one is here for
		for _, l in pairs(out) do
			for i, e in ipairs(l) do e.at = i end
			table.sort(l, function(a, b) if (a.bank or false) ~= (b.bank or false) then return a.bank or false end return a.at < b.at end)
		end
	end
	return out, late
end
ns.Collect = collect
-- For Baglight: what to do with the thing in each slot: bag * 1000 + slot -> go, send, use, ask or keep. And whether some aren't known yet.
Lootlight.Signs = function()
	local out, all, late = {}, collect()
	for act, l in pairs(all) do
		for _, e in ipairs(l) do for _, p in ipairs(e.piles or {}) do out[p.bag * 1000 + p.slot] = act end end
	end
	return out, late
end
Lootlight.List = function() ns.ToggleBags() end

---------------------------------------------------------------- selling what was replaced
-- Gear this character has worn, or that is bound to it, and has something better for now. Never blue or better, never what has an effect
-- of its own, belongs to the second set or an equipment set, or goes on and off again. An enchanter keeps the greens.
local worn = {}
local function look() for slot = 1, 18 do worn[slot] = readable(GetInventoryItemLink("player", slot)) end end
local function changed(slot)
	local old, new = worn[slot], readable(GetInventoryItemLink("player", slot))
	worn[slot] = new
	if old and old ~= new and ns.db then
		ns.db.off = ns.db.off or {}
		ns.db.off[old] = (ns.db.off[old] or 0) + 1
	end
end
local function inSet(id)
	local E = C_EquipmentSet
	local ok, sets = pcall(E and E.GetEquipmentSetIDs or tostring)
	for _, s in ipairs(ok and type(sets) == "table" and sets or {}) do
		local ok2, items = pcall(E.GetItemIDs, s)
		for _, i in pairs(ok2 and type(items) == "table" and items or {}) do if i == id then return true end end
	end
	return false
end
function ns.Replaced(link, bound)
	local _, _, quality, _, _, _, _, _, _, _, price, class, _, bind = C_Item.GetItemInfo(link)
	quality, price, class, bind = readable(quality), readable(price), readable(class), readable(bind)
	if not quality or quality > 2 or (price or 0) <= 0 or class ~= 2 and class ~= 4 then return false end
	if bound == true and ns.db.never then -- the red cross: bound and not for the class, so of no use to anybody
		local v = ns.Judge(link)
		if v and v.kind == "no" and not v.later then
			local k = ns.Keep(link, 1, true)
			return k and k.act == "go" and not k.dust and "never" or false
		end
	end
	-- Bound to the player: nobody else can have it. Of what is not bound only what it saw come off.
	local times = ns.db.off and ns.db.off[link] or 0
	local ah = not bound and ns.Market(link)
	if ah and ah * 0.95 > price * 1.3 and ah * 0.95 - price >= 100 then return false end -- worth more elsewhere
	if times > 1 or times == 0 and not (bound and (bind == 1 or bind == 2)) then return false end
	local v, k = ns.Judge(link), ns.Keep(link, 1, bound)
	-- Never worn, a quest's reward for example: only when it is clearly worse than what is worn, not just of no use.
	if times == 0 and bind == 1 and not (v and v.pct and v.pct <= -5) then return false end
	return v and v.kind == "down" and not v.special and k and k.act == "go" and not k.dust and not inSet(tonumber(link:match("item:(%d+)"))) or false
end
-- Just to know: what vendors paid and what repairs took, by day.
local function today() return date and date("%Y-%m-%d") or "?" end
local function count(what, n)
	if not ns.db or n == 0 then return end
	local m = ns.db.money or { sold = 0, repair = 0, since = today(), days = {} }
	ns.db.money = m
	local d = m.days[today()]
	if not d then
		d = { sold = 0, repair = 0 }
		m.days[today()] = d
		local all = {}
		for k in pairs(m.days) do all[#all + 1] = k end
		table.sort(all)
		for i = 1, #all - 14 do m.days[all[i]] = nil end
	end
	d[what], m[what] = d[what] + n, m[what] + n
	if ns.MoneyLine then ns.MoneyLine() end
end
local ours = false -- whether the addon sells right now, not the player
local autoSold = {} -- item -> sold by the addon since login
local function sell()
	local C, sold = C_Container, 0
	for bag = 0, 4 do
		for slot = 1, tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local link = i and readable(i.hyperlink)
			-- Ten at most: the vendor's buyback holds twelve.
			local why = link and sold < 10 and not readable(i.isLocked) and ns.Replaced(link, readable(i.isBound))
			if why and MerchantFrame:IsShown() then
				ours = true
				C.UseContainerItem(bag, slot)
				ours = false
				autoSold[tonumber(link:match("item:(%d+)"))] = true
				count("sold", ns.Price(link) or 0)
				sold = sold + 1
				if ns.db.off then ns.db.off[link] = nil end
				print("|cffffd100Lootlight:|r sold " .. link .. " for " .. ns.Coins(ns.Price(link) or 0) .. (why == "never" and ", nobody can use it." or ", you wear something better.") .. " The vendor's Buyback tab has it.")
			end
		end
	end
	return sold
end

local draw
local function dusty(r, e) -- the Disenchant button of a line: only the game's own kind of button may cast
	if InCombatLockdown() then return end
	-- With a vendor open the same click could sell it.
	local on = e and e.dust and not e.bank and not (MerchantFrame and MerchantFrame:IsShown())
	if on and not r.dust then
		local b = CreateFrame("Button", nil, box, "SecureActionButtonTemplate,UIPanelButtonTemplate")
		b:SetSize(80, 20)
		b:SetPoint("TOPRIGHT", r, "TOPRIGHT", -2, -1)
		b:SetFrameLevel(r:GetFrameLevel() + 3)
		b:SetText("Disenchant")
		b:RegisterForClicks("AnyUp", "AnyDown")
		b:SetAttribute("type", "spell")
		b:SetAttribute("spell", C_Spell and C_Spell.GetSpellName and readable(C_Spell.GetSpellName(13262)) or "Disenchant")
		r.dust, box.secure = b, true
	end
	if not r.dust then return end
	if on then r.dust:SetAttribute("target-bag", e.bag); r.dust:SetAttribute("target-slot", e.slot) end
	r.dust:SetShown(on or false)
end
-- What is to be used now, with one click. By its number, not by its place in the bag: a place would be sold at a vendor,
-- put into the mail or into the bank. And by the game's own kind of button, as only that may use things.
local USES = { { "^Open it", "Open" }, { "^Learn it", "Learn" }, { "^Put it on", "Put on" }, { "^Wear it", "Put on" }, { "^Starts the quest", "Start" }, { "^A pet or a mount", "Use" } }
local function useful(e)
	if not (e and e.free and shown == "use") or e.bank or e.stay then return nil end
	for _, u in ipairs(USES) do if e.text:find(u[1]) then return u[2] end end
end
local function using(r, e)
	if InCombatLockdown() then return end
	local word = useful(e)
	if word and not r.use then
		local b = CreateFrame("Button", nil, box, "SecureActionButtonTemplate,UIPanelButtonTemplate")
		b:SetSize(84, 20)
		b:SetPoint("RIGHT", r, "RIGHT", -2, 0)
		b:SetFrameLevel(r:GetFrameLevel() + 3)
		b:RegisterForClicks("AnyUp", "AnyDown")
		b:SetAttribute("type", "item")
		r.use, box.secure = b, true
	end
	if not r.use then return end
	if word then
		r.use.e = e
		r.use:SetAttribute("item", "item:" .. e.link:match("item:(%d+)"))
		r.use:SetText(word)
	end
	r.use:SetShown(word ~= nil)
end
local function say(t) print("|cffffd100Lootlight:|r " .. t) end
local function still(e) -- whether that pile is where the list says
	local i = C_Container.GetContainerItemInfo(e.bag, e.slot)
	return i and readable(i.hyperlink) == e.link and not readable(i.isLocked)
end
local mailed = {} -- gear put into the mail that is being written, and for whom
local addressee -- the game empties the name before it says that the mail is gone
local hooked = false
local function listen()
	if hooked or not (hooksecurefunc and SendMail) then return end
	hooked = pcall(hooksecurefunc, "SendMail", function(name) addressee = readable(name) end)
end
-- Gone: that character needs no second one. Forgotten when it logs in and is noted anew.
local function posted()
	for _, m in ipairs(mailed) do
		if type(addressee) == "string" and addressee:lower():find(m.c.name:lower(), 1, true) == 1 then m.c.sent = m.c.sent or {}; m.c.sent[m.id] = true end
	end
	mailed, addressee = {}, nil
end
-- Into the mail that is being written, with the name when there is none yet. Sending it stays the player's click.
local function attach(e)
	if not open(MailFrame) or not still(e) then return end
	if not open(SendMailFrame) and MailFrameTab2 then MailFrameTab2:Click() end
	if not open(SendMailFrame) then return say("open Send Mail first.") end
	-- A mail for one character of the player's is no place for what another one wants.
	local now = SendMailNameEditBox and readable(SendMailNameEditBox:GetText()) or ""
	local whom = now:match("^%S+")
	for _, c in pairs(whom and e.to and LootlightAccount.chars or {}) do
		if c.name and c.name:lower() == whom:lower() and c.name ~= e.to.name and not e.text:find(c.name, 1, true) then
			say(("this mail is for %s, and that is for %s. Send it first."):format(c.name, e.to.name))
			return true
		end
	end
	local id, max, place = e.link:match("item:(%d+)"), ATTACHMENTS_MAX_SEND or 7, 0
	local function free() -- the next empty place in the mail
		repeat place = place + 1 until place > max or not (HasSendMailItem and readable(HasSendMailItem(place)))
		return place <= max and place or nil
	end
	local put, left = 0, 0
	-- Every pile of it goes along; of gear one piece a click, for two may be meant for two characters.
	for _, p in ipairs(e.gear and { e } or e.piles) do
		local i = C_Container.GetContainerItemInfo(p.bag, p.slot)
		local link = i and readable(i.hyperlink)
		if link and link:match("item:(%d+)") == id and not readable(i.isLocked) then
			local at = free()
			if at then
				ClearCursor()
				C_Container.PickupContainerItem(p.bag, p.slot)
				ClickSendMailItemButton(at)
				if CursorHasItem and CursorHasItem() then ClearCursor(); return say("the mail does not take " .. e.link .. ".") end
				put = put + 1
			else left = left + 1 end
		end
	end
	if left > 0 then say("this mail is full. Send it, then go on with the rest.") end
	if put == 0 then return left > 0 end
	local c, to = e.to, SendMailNameEditBox
	if not (c and to) then return end
	if e.gear or select(6, C_Item.GetItemInfoInstant(e.link)) == 1 then mailed[#mailed + 1] = { c = c, id = e.link:match("item:(%d+)") } end
	local full = c.last and c.name .. " " .. c.last
	if (to:GetText() or "") ~= "" then return left > 0 end -- a name is there: the player's choice
	if full then to:SetText(full)
	else say(("I don't know %s's last name yet: log in with that character once, or type the name yourself."):format(c.name)) end
	return left > 0
end
local function together(l) for _, e in ipairs(l) do if attach(e) then return end end end -- all for one character, until the mail is full
local sure, arm
local function sellOne(e, b)
	if e.ah and not sure(e) then return arm(e, b) end -- worth more at the Auction House: asks once
	if not open(MerchantFrame) then return end
	local sold = 0 -- every pile of the line; twelve at most, as many as can be bought back
	for _, p in ipairs(e.piles) do
		local i = C_Container.GetContainerItemInfo(p.bag, p.slot)
		local link = i and readable(i.hyperlink)
		local same = link and (link == e.link or not e.gear and link:match("item:(%d+)") == e.link:match("item:(%d+)"))
		if same and not readable(i.isLocked) and sold < 12 then ours = true; C_Container.UseContainerItem(p.bag, p.slot); ours = false; sold = sold + 1; count("sold", (ns.Price(link) or 0) * (tonumber(readable(i.stackCount)) or 1)) end
	end
	if sold > 0 and shown == "ask" then ns.Learned(e.link) end -- the player decided what the addon could not
end
---------------------------------------------------------------- the player's own lists, and learning from what the player does
function ns.Mark(link, word) -- "keep", "sell" or nil
	local id = tonumber(link:match("item:(%d+)"))
	ns.db.mine = ns.db.mine or {}
	ns.db.mine[id] = word
	say(word == "keep" and "I keep " .. link .. " from now on. Undo it on the bag list, under Keep." or word == "sell" and "I sell " .. link .. " from now on, whenever you open a vendor. Undo it on the bag list, under Can go."
		or "I judge " .. link .. " by myself again.")
	draw()
end
local asking -- the question at the vendor
local function question(link, word, text)
	if not asking then
		asking = CreateFrame("Frame", "LootlightAsk", UIParent)
		asking:SetSize(320, 70)
		asking:SetFrameStrata("DIALOG")
		asking:SetClampedToScreen(true)
		asking:EnableMouse(true)
		local bg = asking:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0.04, 0.05, 0.07, 0.97)
		asking.text = asking:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		asking.text:SetPoint("TOPLEFT", 10, -10)
		asking.text:SetWidth(300); asking.text:SetJustifyH("LEFT")
		for i, t in ipairs({ "Yes, always", "No" }) do
			local b = CreateFrame("Button", nil, asking, "UIPanelButtonTemplate")
			b:SetSize(i == 1 and 100 or 60, 20)
			b:SetText(t)
			b:SetPoint("BOTTOMLEFT", i == 1 and 10 or 116, 8)
			b:SetScript("OnClick", function()
				asking:Hide()
				local q = asking.q
				if i == 1 then ns.Mark(q.link, q.word)
				else ns.db.asked = ns.db.asked or {}; ns.db.asked[q.word .. q.link:match("item:(%d+)")] = true end -- not again
			end)
		end
	end
	asking.q = { link = link, word = word }
	asking.text:SetText(text)
	asking:SetHeight(asking.text:GetStringHeight() + 48)
	asking:ClearAllPoints()
	if open(MerchantFrame) then asking:SetPoint("TOPLEFT", MerchantFrame, "BOTTOMLEFT", 10, -40) else asking:SetPoint("CENTER", UIParent, "CENTER", 0, 120) end
	asking:Show()
end
local visit = {} -- what was sold at this vendor: a pile or ten of it count once
function ns.Learned(link)
	local id = tonumber(link:match("item:(%d+)"))
	local db = ns.db
	if not db or not db.learn or not id or visit[id] or db.mine and db.mine[id] then return end
	local _, _, quality, _, _, _, _, _, _, _, price, class = C_Item.GetItemInfo(link)
	-- Greys go by themselves; of gear no two are alike; and nothing blue or better, nothing for quests.
	if not quality or quality < 1 or quality > 2 or class == 2 or class == 4 or class == 12 or (price or 0) <= 0 then return end
	visit[id] = true
	db.sold = db.sold or {}
	db.sold[id] = (db.sold[id] or 0) + 1
	if db.sold[id] < 3 or db.asked and db.asked["sell" .. id] then return end
	db.sold[id] = nil
	question(link, "sell", ("You have sold %s at three vendors now. Shall I always sell it for you?"):format(link))
end
local back, paid = {}, {} -- place at the buyback -> item, and what it costs
local owed = 0 -- what a repair costs right now
local function noteBack()
	for i = 1, 12 do
		back[i] = GetBuybackItemLink and readable(GetBuybackItemLink(i)) or nil
		paid[i] = back[i] and GetBuybackItemInfo and tonumber(readable((select(3, GetBuybackItemInfo(i))))) or 0
	end
	owed = GetRepairAllCost and tonumber(readable((GetRepairAllCost()))) or 0
end
local watching = false
local function watch()
	if watching or not hooksecurefunc then return end
	watching = true
	pcall(hooksecurefunc, C_Container, "UseContainerItem", function(bag, slot)
		if ours or not open(MerchantFrame) then return end
		local i = C_Container.GetContainerItemInfo(bag, slot)
		local link = i and readable(i.hyperlink)
		if link then
			count("sold", (ns.Price(link) or 0) * (tonumber(readable(i.stackCount)) or 1))
			ns.Learned(link)
		end
	end)
	pcall(hooksecurefunc, "RepairAllItems", function(guild)
		if not guild and owed > 0 and owed <= (tonumber(readable(GetMoney())) or 0) + owed then count("repair", owed) end
		owed = 0
	end)
	pcall(hooksecurefunc, "BuybackItem", function(i)
		local link = back[i]
		if link then count("sold", -(paid[i] or 0)) end
		local id = link and tonumber(link:match("item:(%d+)"))
		if not id or not ns.db or not ns.db.learn or not autoSold[id] or ns.db.asked and ns.db.asked["keep" .. id] or ns.db.mine and ns.db.mine[id] == "keep" then return end
		question(link, "keep", ("You bought %s back. Shall I always keep it?"):format(link))
	end)
end

---------------------------------------------------------------- what is done at a vendor without asking
local function goblin() -- another addon that does the same
	local on = C_AddOns and C_AddOns.IsAddOnLoaded
	for _, n in ipairs({ "PocketGoblinForever", "PocketGoblin" }) do
		local ok, _, done = pcall(on or tostring, n)
		if ok and done == true then return true end
	end
	return false
end
local function repair()
	if not (CanMerchantRepair and readable(CanMerchantRepair()) and GetRepairAllCost and RepairAllItems) then return end
	local cost, can = GetRepairAllCost()
	cost = tonumber(readable(cost)) or 0
	if cost <= 0 or not readable(can) then return end
	local have = tonumber(readable(GetMoney())) or 0
	if have < cost then return say("your gear needs repair, but that costs " .. ns.Coins(cost) .. ".") end
	owed = cost
	RepairAllItems()
	say("your gear is repaired for " .. ns.Coins(cost) .. ".")
end
local function clear(greys, total, sum, round) -- greys, and what the player always sells; some at a time
	local C, n = C_Container, 0
	for bag = 0, 5 do
		for slot = 1, tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local link = i and readable(i.hyperlink)
			local id = link and tonumber(link:match("item:(%d+)"))
			local word = id and ns.db.mine and ns.db.mine[id]
			if link and n < 8 and not readable(i.isLocked) and open(MerchantFrame) and (word == "sell" or greys and readable(i.quality) == 0) then
				local many = tonumber(readable(i.stackCount)) or 1
				local price = (ns.Price(link) or 0) * many
				local v = price > 0 and ns.Keep(link, many, readable(i.isBound))
				local fine = v and v.act == "go"
				if fine and word ~= "sell" then -- a grey sword can be the best one at level 3
					local g = ns.Judge(link)
					fine = g ~= false and not (g and g.kind == "up")
				end
				if fine then
					ours = true
					C.UseContainerItem(bag, slot)
					ours = false
					autoSold[id] = true
					n, total, sum = n + 1, total + 1, sum + price
					count("sold", price)
				end
			end
		end
	end
	if n > 0 and round < 15 then return C_Timer.After(0.35, function() clear(greys, total, sum, round + 1) end) end
	if total > 0 then say(("sold %d thing%s you don't need for %s."):format(total, total == 1 and "" or "s", ns.Coins(sum))) end
	-- Gear last: then the vendor's Buyback tab still has it.
	if ns.db.sell and open(MerchantFrame) then sell() end
end
function ns.AtVendor()
	if not open(MerchantFrame) then return end
	local other = goblin()
	if other and not ns.db.goblin and (ns.db.junk or ns.db.repair) then
		ns.db.goblin = true
		say("Pocket Goblin is on, so I leave repairs and grey junk to him. Turn him off in the AddOns list and I do it.")
	end
	if ns.db.repair and not other then repair() end
	clear(ns.db.junk and not other, 0, 0, 1)
end
function ns.VendorOpened() visit = {}; noteBack(); watch() end
local vf = CreateFrame("Frame")
vf:RegisterEvent("MERCHANT_UPDATE")
vf:RegisterEvent("MERCHANT_CLOSED")
vf:SetScript("OnEvent", function(_, e)
	-- A moment later: the hook of a purchase back must still see the list as it was.
	if e == "MERCHANT_UPDATE" then C_Timer.After(0.2, noteBack) elseif asking then asking:Hide() end
end)
-- Out of the bank, every pile of the line as far as there is room.
local function fetch(e)
	if not banking then return end
	local room = 0
	for bag = 0, 4 do room = room + (tonumber(readable((C_Container.GetContainerNumFreeSlots(bag)))) or 0) end
	if room == 0 then return say("your bags are full.") end
	for _, p in ipairs(e.piles) do
		local i = C_Container.GetContainerItemInfo(p.bag, p.slot)
		local link = i and readable(i.hyperlink)
		if link and link:match("item:(%d+)") == e.link:match("item:(%d+)") and not readable(i.isLocked) and room > 0 then
			ours = true
			C_Container.UseContainerItem(p.bag, p.slot)
			ours = false
			room = room - 1
		end
	end
end
-- Does the player come to this quest soon? Pathlight knows; without it every quest counts, but not those of dungeons and raids.
function ns.Planned(id, title)
	local soon
	if PathlightSoon then soon = PathlightSoon(id or title) end
	if soon ~= nil then return soon end
	local ok, tag = pcall(id and C_QuestLog and C_QuestLog.GetQuestTagInfo or tostring, id)
	tag = ok and type(tag) == "table" and readable(tag.tagID)
	return tag ~= 81 and tag ~= 62
end
-- What a quest in the log asks for and lies in the bank is named when the bank closes: once for each, until the next login.
local told = {}
local function forgotten()
	local Q, count, l = C_QuestLog, C_Item and C_Item.GetItemCount or GetItemCount, {}
	if not (ns.db and ns.db.bank and count) then return end
	for i = 1, Q and Q.GetInfo and Q.GetQuestObjectives and Q.GetNumQuestLogEntries and tonumber(readable((Q.GetNumQuestLogEntries()))) or 0 do
		local e = Q.GetInfo(i)
		if type(e) == "table" and not readable(e.isHeader) and readable(e.questID) and ns.Planned(readable(e.questID)) then
			for _, o in ipairs(Q.GetQuestObjectives(e.questID) or {}) do
				local text = readable(o.type) == "item" and readable(o.text)
				local name = type(text) == "string" and (text:match("^%d+/%d+ (.+)$") or text:match("^(.-):? *%d+/%d+$"))
				if name and not told[name] and (tonumber(readable(count(name, true))) or 0) > (tonumber(readable(count(name))) or 0) then
					told[name] = true
					l[#l + 1] = name .. " (" .. tostring(readable(e.title)) .. ")"
				end
			end
		end
	end
	if #l > 0 then ns.print(("|cffffd100Lootlight:|r still in the bank, for your quests: %s."):format(table.concat(l, ", "))) end
end
-- What is left of a finished quest: gone for good, so the first click only asks. The game takes one pile a click.
local armed, since = nil, 0
function arm(e, b)
	armed, since = e.link, GetTime()
	b:SetText("Sure?")
	C_Timer.After(5.1, function() draw() end)
end
function sure(e) return armed == e.link and GetTime() - since < 5 end
local function scrap(e, b)
	if not still(e) then armed = nil return end
	if not sure(e) then return arm(e, b) end
	armed = nil
	ClearCursor()
	C_Container.PickupContainerItem(e.bag, e.slot)
	local what, id = GetCursorInfo()
	if readable(what) == "item" and tostring(readable(id)) == e.link:match("item:(%d+)") then DeleteCursorItem() end
	if CursorHasItem() then ClearCursor(); return say("the game does not let me delete " .. e.link .. ". Drag it out of your bags yourself.") end
	say(e.link .. " deleted.")
end
-- Into the game's own auction form, which also looks up what others ask. The player checks the price and creates it.
local function auction(e)
	if not still(e) then return end
	local A = AuctionHouseFrame
	local ok, at = pcall(function() return ItemLocation:CreateFromBagAndSlot(e.bag, e.slot) end)
	local done = false
	if ok and at and A and A.SetPostItem then
		local fine, taken = pcall(A.SetPostItem, A, at)
		done = fine and taken ~= false
	end
	if done then say(e.link .. ": check the price and press Create Auction." .. (e.each and " Last seen for " .. ns.Coins(e.each) .. (e.n > 1 and " each" or "") .. "." or ""))
	else say("the auction form does not take " .. e.link .. ". Drag it in yourself.") end
end
-- The button at the end of a line: into the mail at a mailbox, away with it at a vendor.
local function handy(r, e)
	local what, fn = nil, nil
	if e and not e.bank and shown == "use" and PathlightTo and ns.Sealed(tonumber(e.link:match("item:(%d+)"))) then
		what, fn = "Show way", function() PathlightTo(ns.DOKIMI) end
	elseif e and not e.bank and shown == "use" and PathlightTo and ns.Books and ns.Books[tonumber(e.link:match("item:(%d+)"))] then
		what, fn = "Show way", function() PathlightTo((select(3, ns.Librarian()))) end
	elseif e and e.free and not useful(e) then
		if e.bank then if shown ~= "keep" and not e.stay then what, fn = "Take out", fetch end
		elseif shown == "send" and open(MailFrame) then what, fn = "Add to mail", attach
		elseif shown ~= "keep" and not e.bound and open(AuctionHouseFrame) and (e.ah or e.each) then what, fn = "Auction", auction
		elseif (shown == "go" or shown == "ask") and open(MerchantFrame) and e.price > 0 then what, fn = e.ah and sure(e) and "Sure?" or #e.piles > 1 and "Sell all" or "Sell", sellOne
		elseif shown == "go" and ns.db.scrap and e.price == 0 and e.text:find("delete", 1, true) then what, fn = sure(e) and "Sure?" or "Delete", scrap end
	end
	if what and not r.act then
		r.act = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
		r.act:SetSize(84, 20)
		r.act:SetPoint("RIGHT", -2, 0)
		r.act:SetScript("OnClick", function(self) self.fn(self.e, self); C_Timer.After(0.3, function() draw() end) end)
	end
	if r.act then
		if what then r.act.fn, r.act.e = fn, e; r.act:SetText(what) end
		r.act:SetShown(what ~= nil)
	end
	-- Always keep it, always sell it, or let the addon judge again.
	local word, tip
	if e and e.all then word, tip = ("All %d"):format(#e.all), ("Everything for %s into one mail. Sending it stays your click."):format(e.to.name)
	elseif e and e.free and shown ~= "send" then
		local class = readable((select(12, C_Item.GetItemInfo(e.link))))
		if e.mine then word, tip = "Undo", "Let Lootlight judge it again."
		elseif shown ~= "keep" then word, tip = "Keep", "Always keep it. It goes to the Keep list."
		elseif class ~= 12 and class ~= 13 and e.price > 0 then word, tip = "Junk", "Always sell it when you open a vendor. A quest that needs it still comes first." end
	end
	if word and not r.mark then
		r.mark = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
		r.mark:SetSize(46, 20)
		r.mark:SetScript("OnClick", function(self)
			if self.e.all then together(self.e.all); return C_Timer.After(0.3, function() draw() end) end
			ns.Mark(self.e.link, not self.e.mine and (self.word == "Keep" and "keep" or "sell") or nil)
		end)
		r.mark:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); ns.TipText(GameTooltip, self.tip, 1, 1, 1, 1, true); GameTooltip:Show() end)
		r.mark:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	local wide = what or useful(e) or e and e.dust and not e.bank -- something stands at the end already
	if r.mark then
		if word then
			r.mark.e, r.mark.word, r.mark.tip = e, word, tip
			r.mark:SetText(word)
			r.mark:ClearAllPoints()
			r.mark:SetPoint("RIGHT", wide and -88 or -2, 0)
		end
		r.mark:SetShown(word ~= nil)
	end
	for _, k in ipairs({ "name", "say" }) do r[k]:SetWidth(W - 72 - (wide and 88 or 0) - (word and 50 or 0)) end
end
local function press(parent, str, w, fn)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w, 20)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end
local function build()
	box = CreateFrame("Frame", "LootlightBags", UIParent)
	box:SetSize(W, TOP + PER * ROW + FOOT)
	box:SetFrameStrata("HIGH")
	box:SetClampedToScreen(true)
	box:SetMovable(true)
	box:EnableMouse(true)
	box:RegisterForDrag("LeftButton")
	box:SetScript("OnDragStart", function(self) if not (self.secure and InCombatLockdown()) then self:StartMoving() end end)
	box:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		if self.host then self.moved = true -- beside a window it is moved for this time only
		elseif x and y then ns.db.bagsAt = { x, y } end
	end)
	ns.GameFrame(box, "My bags", function() box:Hide() end)
	-- What vendors paid and repairs took: today beside the title, the rest when pointing at it.
	local purse = CreateFrame("Frame", nil, box)
	purse:SetSize(W - 84, 18)
	purse:SetPoint("TOPLEFT", 14, -25)
	purse:EnableMouse(true)
	purse.text = purse:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	purse.text:SetPoint("LEFT")
	purse:SetScript("OnEnter", function(self)
		local m = ns.db.money
		if not m then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		ns.TipText(GameTooltip, "Vendors and repairs")
		local all = {}
		for k in pairs(m.days) do all[#all + 1] = k end
		table.sort(all, function(a, b) return a > b end)
		for i = 1, math.min(7, #all) do
			local d = m.days[all[i]]
			ns.AddTwo(GameTooltip, all[i] == today() and "Today" or all[i], ns.Purse(d), 0.8, 0.8, 0.8, 1, 1, 1)
		end
		ns.AddTwo(GameTooltip, "Since " .. m.since, ns.Purse(m), 1, 0.82, 0, 1, 1, 1)
		GameTooltip:Show()
	end)
	purse:SetScript("OnLeave", function() GameTooltip:Hide() end)
	function ns.MoneyLine()
		local d = ns.db.money and ns.db.money.days[today()]
		purse:SetShown(ns.db.purse and ns.db.money ~= nil)
		purse.text:SetText(d and "|cffffd100Today:|r   " .. ns.Purse(d) or "|cffffd100Sold and repaired|r")
	end
	ns.MoneyLine()
	press(box, "Help", 50, function() ns.ToggleHelp() end):SetPoint("TOPRIGHT", -12, -24)
	for i, g in ipairs(GROUPS) do
		tabs[g[1]] = press(box, g[2], (W - 20) / 5, function() shown, page, box.picked = g[1], 1, true; draw() end)
		tabs[g[1]]:SetPoint("TOPLEFT", 9 + (i - 1) * ((W - 18) / 5), -47)
		local line = tabs[g[1]]:CreateTexture(nil, "OVERLAY") -- under the one that is open
		line:SetPoint("BOTTOMLEFT", 6, -4)
		line:SetPoint("BOTTOMRIGHT", -6, -4)
		line:SetHeight(2)
		line:SetColorTexture(1, 0.82, 0)
		tabs[g[1]].line = line
	end
	for i = 1, PER do
		local r = CreateFrame("Button", nil, box)
		r:SetSize(W - 20, ROW - 2)
		r:SetPoint("TOPLEFT", 10, -TOP - (i - 1) * ROW)
		local ground = r:CreateTexture(nil, "BACKGROUND")
		ground:SetAllPoints()
		ground:SetColorTexture(1, 0.9, 0.7, i % 2 == 1 and 0.07 or 0.025)
		local glow = r:CreateTexture(nil, "HIGHLIGHT")
		glow:SetAllPoints()
		glow:SetColorTexture(1, 0.82, 0, 0.1)
		r.icon = r:CreateTexture(nil, "ARTWORK")
		r.icon:SetSize(32, 32)
		r.icon:SetPoint("LEFT", 5, 0)
		for k, y in pairs({ name = -4, say = -18 }) do
			r[k] = r:CreateFontString(nil, "OVERLAY", k == "name" and "GameFontHighlight" or "GameFontHighlightSmall")
			r[k]:SetPoint("TOPLEFT", 44, y)
			r[k]:SetWidth(W - 68); r[k]:SetJustifyH("LEFT"); r[k]:SetWordWrap(k == "say")
			if r[k].SetMaxLines then r[k]:SetMaxLines(k == "say" and 2 or 1) end
		end
		r:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			ns.listing = true -- its own line comes below, once
			GameTooltip:SetHyperlink(self.link)
			ns.listing = false
			ns.AddLine(GameTooltip, self.why, 1, 0.82, 0, true) -- the whole reason, should it be cut off
			GameTooltip:Show()
		end)
		r:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rows[i] = r
	end
	box.sum = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	box.sum:SetPoint("BOTTOMLEFT", 14, 11)
	box.sum:SetWidth(W - 130); box.sum:SetJustifyH("LEFT")
	box.on = press(box, "Next", 50, function() page = page + 1; draw() end)
	box.on:SetPoint("BOTTOMRIGHT", -12, 8)
	box.back = press(box, "Back", 50, function() page = page - 1; draw() end)
	box.back:SetPoint("BOTTOMRIGHT", -66, 8)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "LootlightBags") end
end
-- Beside the window it is about: the vendor, the mail, the bank or the auctions. Else where the player has put it.
local function host()
	if not ns.db.beside then return nil end
	for _, w in ipairs({ MerchantFrame or false, OpenMailFrame or false, MailFrame or false, AuctionHouseFrame or false, banking and (BaglightBank and BaglightBank:IsShown() and BaglightBank or BankFrame) or false }) do
		if w and w:IsShown() and w.GetRight and readable(w:GetRight()) then return w end
	end
end
local function settle(anew)
	if InCombatLockdown() and box.secure then return end
	local w = host()
	if not anew and (w == box.host or box.moved and w) then return end
	if w ~= box.host then box.moved = nil end
	box.host = w
	box:ClearAllPoints()
	local at = ns.db.bagsAt
	if w then
		local k = w:GetEffectiveScale() / box:GetEffectiveScale() -- its places in our measure
		local right, left, wide = w:GetRight() * k, w:GetLeft() * k, UIParent:GetWidth() * UIParent:GetEffectiveScale() / box:GetEffectiveScale()
		if right + 8 + W > wide and left - 8 >= W then box:SetPoint("TOPRIGHT", w, "TOPLEFT", -8, 0) else box:SetPoint("TOPLEFT", w, "TOPRIGHT", 8, 0) end
	elseif at then box:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[1], at[2])
	else box:SetPoint("CENTER", -60, 40) end
end
local tries = 0
function draw()
	if not (box and box:IsShown()) then return end
	settle()
	ns.MoneyLine()
	local all, late = collect()
	if shown == "go" and not box.picked and not late and #all.go == 0 then -- all sold: on to what is left to decide, never an empty list
		for _, g in ipairs({ "go", "ask", "send", "use", "keep" }) do if #all[g] > 0 then shown, page = g, 1 break end end
	end
	for _, g in ipairs(GROUPS) do
		local b, n = tabs[g[1]], #all[g[1]]
		b:SetText(("|c%s%s (%d)|r"):format(COLOR[g[1]], g[2], n))
		b:SetAlpha(n == 0 and g[1] ~= shown and 0.55 or 1)
		b.line:SetShown(g[1] == shown)
	end
	local list = all[shown]
	if shown == "send" then -- what one character gets stands together, and can go in one click
		local of, first = {}, {}
		for i, e in ipairs(list) do
			e.at, e.all = i, nil
			if e.to then
				local l = of[e.to] or {}
				of[e.to], first[e.to] = l, first[e.to] or i
				if e.free and not e.bank then l[#l + 1] = e end
			end
		end
		table.sort(list, function(a, b)
			local x, y = a.to and first[a.to] or a.at, b.to and first[b.to] or b.at
			if x ~= y then return x < y end
			return a.at < b.at
		end)
		if open(MailFrame) then for _, l in pairs(of) do
			table.sort(l, function(a, b) return a.at < b.at end)
			if #l > 1 then l[1].all = l end
		end end
	end
	page = math.max(1, math.min(page, math.ceil(#list / PER)))
	for i = 1, PER do
		local e, r = list[(page - 1) * PER + i], rows[i]
		if e then
			r.link, r.why = e.link, e.text
			r.icon:SetTexture(e.icon)
			r.name:SetText(e.link .. (e.n > 1 and " x" .. e.n or "") .. (not e.free and " |cff66bb66(in the mail)|r" or "") .. (e.bank and " |cff66b3ff(bank)|r" or ""))
			r.say:SetText("|c" .. COLOR[shown] .. e.text .. "|r")
		end
		r:SetShown(e ~= nil)
		dusty(r, e)
		using(r, e)
		handy(r, e)
	end
	local sum, ah, some = 0, 0, 0
	for _, e in ipairs(all.go) do
		if e.ah then ah, some = ah + e.ah, some + 1 else sum = sum + e.price end
	end
	local kept = 0
	for _, e in ipairs(all.keep) do kept = kept + (e.worth or 0) end
	box.sum:SetText(shown == "keep" and kept > 0 and "The materials here: about " .. rough(kept) .. " at the Auction House" or shown == "send" and ns.OthersText() or #list == 0 and "Nothing here." or shown == "go" and (some > 0 and "The rest" or "All of it") .. " at a vendor: " .. (sum > 0 and ns.Coins(sum) or "nothing") .. (some > 0 and (". Auction House: about %s for %d"):format(rough(ah), some) or "") or "")
	if not (box.secure and InCombatLockdown()) then -- as high as it has to be, for the lines and for the words below them
		local words = tonumber(readable(box.sum:GetStringHeight())) or 12
		box:SetHeight(TOP + math.max(3, math.min(PER, #list)) * ROW + math.max(FOOT, words + 20))
	end
	box.back:SetShown(page > 1)
	box.on:SetShown(page * PER < #list)
	if late and tries < 10 then tries = tries + 1; C_Timer.After(0.3, draw) end
end
function ns.ShowBags(group)
	if not (ns.db and ns.Specs[ns.class]) then return end
	if InCombatLockdown() then print("|cffffd100Lootlight:|r your bags, after the fight."); return end
	if not box then build() end
	shown, page, tries, box.picked = group or "go", 1, 0, nil
	if not box:IsShown() or not box.host then box.moved = nil; settle(true) end
	box:Show()
	draw()
end
function ns.Redraw() if box and box:IsShown() and not InCombatLockdown() then draw() end end -- after a change in the options
function ns.PlaceBags() if box then box.moved = nil; settle(true) end end
function ns.ToggleBags() if box and box:IsShown() then box:Hide() else ns.ShowBags() end end
-- A button under the vendor's window, beside its tabs: the list opens by itself only when something can go.
local under, opened = nil, false -- opened: by itself or by this button, so it closes with the window beside it
function ns.VendorButton()
	if not MerchantFrame then return end
	if not under then
		if not ns.db.under then return end
		under = CreateFrame("Button", nil, MerchantFrame, "UIPanelButtonTemplate")
		under:SetSize(84, 22)
		if MerchantFrameTab2 then under:SetPoint("LEFT", MerchantFrameTab2, "RIGHT", 8, 0) else under:SetPoint("TOPRIGHT", MerchantFrame, "BOTTOMRIGHT", -8, -2) end
		under:SetText("My bags")
		under:SetScript("OnClick", function()
			if box and box:IsShown() then return box:Hide() end
			local all, tab = collect(), "keep"
			for _, g in ipairs({ "go", "ask", "send", "use" }) do if #all[g] > 0 then tab = g break end end
			opened = true -- and it goes with the vendor
			ns.ShowBags(tab)
		end)
	end
	under:SetShown(ns.db.under)
end

---------------------------------------------------------------- putting on what is clearly better
-- Only new things that are bound to the character already: never something that could still be sold or given away,
-- never what was taken off or out of the bank, nothing in place of an item with an effect of its own.
-- One exception, with an option of its own: where nothing is worn at all, ordinary armour that binds when it is put on.
local known, first = {}, true
-- Which thing it is: its number and its "of the ...". The whole link changes with the player's level.
local function which(link)
	local id, rest = link:match("item:(%d+)([%-:%d]*)")
	local f, i = nil, 1
	for v in (rest or ""):gmatch(":([%-%d]*)") do i = i + 1; if i == 7 then f = v end end
	return (id or link) .. ((f or "") ~= "" and f ~= "0" and ":" .. f or "")
end
local queue, busy = {}, false
local function away() -- a window is open through which old things come back
	return banking or open(MerchantFrame) or open(MailFrame) or open(TradeFrame) or false
end
local DEAR = 10000 -- copper: what brings a gold or more is left to be sold
local function bare(link, v) -- not bound yet: only on an empty place, and nothing rare or dear
	local _, _, quality, _, _, _, _, _, _, _, _, class = C_Item.GetItemInfo(link)
	return ns.db.bare and class == 4 and (readable(quality) or 9) <= 2 and not readable(GetInventoryItemLink("player", v.slot))
		and not (ns.db.mine and ns.db.mine[tonumber(link:match("item:(%d+)"))]) and (ns.Market(link) or 0) < DEAR
end
local binding -- the place that is being filled with something that binds: the game asks first
local function better(link, free) -- -> verdict when it is worth putting on by itself
	local _, _, _, _, min, _, _, _, loc = C_Item.GetItemInfo(link)
	if loc == "INVTYPE_TRINKET" or loc == "INVTYPE_RELIC" or ns.PlaysSecond() then return nil end
	local v = ns.Judge(link)
	if v == false then return false end
	if not v or v.kind ~= "up" or v.slight or not v.slot or v.pct and v.pct < 10 then return nil end
	if (tonumber(readable(min)) or 0) > (readable(UnitLevel("player")) or 1) or v.text:find(", learn ", 1, true) or v.text:find(", from level", 1, true) then return nil end
	if free and not bare(link, v) then return nil end
	for _, slot in ipairs(v.slot == 16 and { 16, 17 } or { v.slot }) do
		local old = readable(GetInventoryItemLink("player", slot))
		if old then
			if select(2, ns.Effect(old)) then return nil end
			local _, _, quality, _, _, _, _, _, _, _, _, class, sub = C_Item.GetItemInfo(old)
			if class == 2 and sub == 20 or (quality or 0) >= 4 then return nil end -- fishing
		end
	end
	return v
end
local function putOn()
	if busy or #queue == 0 or not ns.db.wear then if not ns.db.wear then queue = {} end return end
	if InCombatLockdown() or away() or readable(UnitIsDeadOrGhost("player")) then return end -- tried again after it
	local e = queue[1]
	local v = better(e.link, e.free)
	if v == false and e.tries < 5 then
		e.tries, busy = e.tries + 1, true
		return C_Timer.After(0.5, function() busy = false; putOn() end)
	end
	if not v then table.remove(queue, 1) return putOn() end
	local old = readable(GetInventoryItemLink("player", v.slot))
	local equip = C_Item.EquipItemByName or EquipItemByName
	if not equip then queue = {} return end
	e.tries, busy = e.tries + 1, true
	binding = e.free and v.slot or nil
	pcall(equip, e.link, v.slot)
	C_Timer.After(1, function()
		busy, binding = false, nil
		-- Bound now, its link may read a little differently: the same number will do.
		local on = readable(GetInventoryItemLink("player", v.slot))
		if on == e.link or e.free and on and on:match("item:(%d+)") == e.link:match("item:(%d+)") then
			if e.free and StaticPopup_Hide then pcall(StaticPopup_Hide, "EQUIP_BIND") end
			table.remove(queue, 1)
			local much = v.pct and (" (+%d%%)"):format(v.pct + 0.5) or ""
			print("|cffffd100Lootlight:|r |cff4de06aequipped|r " .. e.link .. much .. (old and " instead of " .. old or "") .. ".")
			if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, ns.T("Equipped " .. (e.link:match("%[(.-)%]") or "it") .. much), 0.3, 0.9, 0.4) end
		elseif e.free then table.remove(queue, 1) -- the game's own question stands there: the player answers it
		elseif e.tries >= 4 then
			table.remove(queue, 1)
			print("|cffffd100Lootlight:|r " .. e.link .. " is better than yours" .. (v.pct and (" (+%d%%)"):format(v.pct + 0.5) or "") .. ", but I could not put it on. Do it yourself.")
		end
		if #queue > 0 then C_Timer.After(e.tries > 0 and 1 or 0, putOn) end
	end)
end
local asked = CreateFrame("Frame")
pcall(asked.RegisterEvent, asked, "EQUIP_BIND_CONFIRM")
asked:SetScript("OnEvent", function(_, _, slot)
	if binding and readable(slot) == binding and EquipPendingItem then pcall(EquipPendingItem, binding) end -- only what was put on right here
end)
local function arrivals()
	if not ns.db or not ns.Specs[ns.class] or not C_Container then return end
	local C = C_Container
	-- What was there before a reload or the last logout is remembered: what came just then is new all the same.
	local had = first and type(ns.db.had) == "table" and ns.db.had or nil
	for slot = 1, 18 do
		local l = readable(GetInventoryItemLink("player", slot))
		if l then known[which(l)] = true end
	end
	for bag = 0, 4 do
		for slot = 1, C.GetContainerNumSlots and tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			local link = i and readable(i.hyperlink)
			if link and not known[which(link)] then
				known[which(link)] = true
				local _, _, _, _, _, _, _, _, loc = C_Item.GetItemInfo(link)
				local bound = readable(i.isBound)
				if ns.db.wear and (not first or had and not had[which(link)]) and not away() and (bound or ns.db.bare and bound == false) and loc ~= "" and #queue < 6 then queue[#queue + 1] = { link = link, tries = 0, free = not bound } end
			end
		end
	end
	ns.db.had = known
	putOn()
end
local wf, coming = CreateFrame("Frame"), false
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ALIVE", "PLAYER_UNGHOST", "MERCHANT_CLOSED", "MAIL_CLOSED" }) do pcall(wf.RegisterEvent, wf, e) end
local starting = false
pcall(wf.RegisterEvent, wf, "PLAYER_LOGOUT")
wf:SetScript("OnEvent", function(_, e)
	if e == "PLAYER_LOGOUT" then for _, q in ipairs(queue) do known[which(q.link)] = nil end return end -- not put on yet: then after it
	if e == "PLAYER_ENTERING_WORLD" then -- what is there at login is not new; the bags fill a moment late
		if first and not starting then starting = true; C_Timer.After(6, function() arrivals(); first = false end) end
		return
	end
	if first or coming then return end
	coming = true
	C_Timer.After(0.4, function() coming = false; arrivals() end)
end)

---------------------------------------------------------------- at a vendor, and in tooltips
local pending = false
local f = CreateFrame("Frame")
for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "MERCHANT_SHOW", "MERCHANT_CLOSED", "BAG_UPDATE_DELAYED", "MAIL_SHOW", "MAIL_CLOSED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "NEW_RECIPE_LEARNED", "MAIL_SEND_INFO_UPDATE", "MAIL_SEND_SUCCESS", "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED" }) do pcall(f.RegisterEvent, f, e) end
-- Said in good time that the bags fill up: at five free slots, at two, and when nothing fits any more.
local told -- the lowest step said already
local function room()
	local C, free, slots = C_Container, 0, 0
	if not (ns.db and ns.db.room and C and C.GetContainerNumFreeSlots) then return end
	for bag = 0, 4 do
		local n, kind = C.GetContainerNumFreeSlots(bag)
		if (readable(kind) or 0) == 0 then free, slots = free + (tonumber(readable(n)) or 0), slots + (tonumber(readable(C.GetContainerNumSlots(bag))) or 0) end
	end
	if slots < 6 then return end -- not read yet
	local step = free == 0 and 0 or free <= 2 and 2 or free <= 5 and 5 or nil
	if told and free > told + 2 then told = nil end -- room again
	if not step or told and step >= told then return end
	told = step
	-- What to be rid of: the junk worth least, and how much else can go.
	local junk, price, link, greys = nil, nil, nil, 0
	for bag = 0, 4 do
		for slot = 1, tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemInfo(bag, slot)
			if i and readable(i.quality) == 0 and readable(i.hyperlink) then
				greys = greys + 1
				local p = (ns.Price(readable(i.hyperlink)) or 0) * (tonumber(readable(i.stackCount)) or 1)
				if not junk or p < price then junk, price, link = true, p, readable(i.hyperlink) end
			end
		end
	end
	local text = free == 0 and "|cffff5040Your bags are full.|r" or ("|cffff9040%d free bag slot%s left.|r"):format(free, free == 1 and "" or "s")
	if greys > 0 then text = text .. (" %d junk to sell. Worth least: %s."):format(greys, link) end
	print("|cffffd100Lootlight:|r " .. text)
	if free == 0 then
		if RaidNotice_AddMessage and RaidWarningFrame then RaidNotice_AddMessage(RaidWarningFrame, ns.T("Your bags are full"), ChatTypeInfo and ChatTypeInfo.RAID_WARNING or { r = 1, g = 0.3, b = 0.1 }) end
		if ns.db.sound then ns.Ring("sound", 1) end
	end
end
-- A small window that makes room: the pile worth least of what can go. In a dungeon at two free slots, for a boss may drop
-- something for a quest; elsewhere only when nothing fits any more. It throws nothing away without two clicks.
local tiny, skipped, quiet = nil, {}, nil -- quiet: closed at that many free slots
local function freeSlots()
	local C, free, slots = C_Container, 0, 0
	for bag = 0, 4 do
		local n, kind = C.GetContainerNumFreeSlots(bag)
		if (readable(kind) or 0) == 0 then free, slots = free + (tonumber(readable(n)) or 0), slots + (tonumber(readable(C.GetContainerNumSlots(bag))) or 0) end
	end
	return free, slots
end
local function dungeon() -- its name, inside one
	if not (IsInInstance and GetInstanceInfo) then return nil end
	local inside, kind = IsInInstance()
	if not readable(inside) or readable(kind) ~= "party" and readable(kind) ~= "raid" then return nil end
	return readable((GetInstanceInfo())) or ""
end
function ns.StillNeeds(place) -- things the quests of a dungeon still want: they stand under its name in the quest log
	local Q, under, out = C_QuestLog, nil, {}
	for i = 1, Q and Q.GetInfo and Q.GetNumQuestLogEntries and tonumber(readable((Q.GetNumQuestLogEntries()))) or 0 do
		local ok, e = pcall(Q.GetInfo, i)
		if ok and type(e) == "table" then
			if readable(e.isHeader) then under = readable(e.title)
			elseif under == place and readable(e.questID) then
				local got, list = pcall(Q.GetQuestObjectives, e.questID)
				for _, o in ipairs(got and type(list) == "table" and list or {}) do
					local t = readable(o.text)
					if readable(o.type) == "item" and not readable(o.finished) and type(t) == "string" then
						out[#out + 1] = (t:gsub("^%s*%d+/%d+%s*", ""):gsub("%s*:%s*%d+/%d+%s*$", ""))
					end
				end
			end
		end
	end
	return out
end
function ns.Cheapest() -- the piles that can go, the one worth least first
	local list = {}
	for _, e in ipairs(collect().go) do
		local quality = readable((select(3, C_Item.GetItemInfo(e.link))))
		if not e.bank and not e.dust and (quality or 9) <= 2 then
			local each = math.max(e.price, e.ah or 0) / math.max(1, e.n)
			for _, p in ipairs(e.piles) do
				local i = C_Container.GetContainerItemInfo(p.bag, p.slot)
				if i and p.bag <= 4 and not readable(i.isLocked) and readable(i.hyperlink) then
					local n = tonumber(readable(i.stackCount)) or 1
					list[#list + 1] = { link = readable(i.hyperlink), bag = p.bag, slot = p.slot, n = n, worth = each * n, icon = e.icon, text = e.text }
				end
			end
		end
	end
	table.sort(list, function(a, b) if a.worth ~= b.worth then return a.worth < b.worth end return a.bag * 100 + a.slot < b.bag * 100 + b.slot end)
	return list
end
local function makeTiny()
	tiny = CreateFrame("Frame", "LootlightRoom", UIParent)
	tiny:SetSize(330, 110)
	tiny:SetFrameStrata("HIGH")
	tiny:SetClampedToScreen(true)
	tiny:SetMovable(true)
	tiny:EnableMouse(true)
	tiny:RegisterForDrag("LeftButton")
	tiny:SetScript("OnDragStart", tiny.StartMoving)
	tiny:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		if x and y then ns.db.roomAt = { x, y } end
	end)
	if ns.db.roomAt then tiny:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.roomAt[1], ns.db.roomAt[2]) else tiny:SetPoint("TOP", UIParent, "TOP", 0, -170) end
	local bg = tiny:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0.04, 0.05, 0.07, 0.95)
	tiny.head = tiny:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	tiny.head:SetPoint("TOPLEFT", 10, -9)
	tiny.head:SetWidth(310); tiny.head:SetJustifyH("LEFT")
	local r = CreateFrame("Button", nil, tiny)
	r:SetSize(310, 30)
	r:SetPoint("TOPLEFT", tiny.head, "BOTTOMLEFT", 0, -7)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(26, 26)
	r.icon:SetPoint("LEFT")
	for k, y in pairs({ name = -1, say = -15 }) do
		r[k] = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		r[k]:SetPoint("TOPLEFT", 32, y)
		r[k]:SetWidth(278); r[k]:SetJustifyH("LEFT"); r[k]:SetWordWrap(false)
	end
	r:SetScript("OnEnter", function(self)
		if not tiny.e then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink(tiny.e.link)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	tiny.row = r
	tiny.drop = press(tiny, "Throw away", 100, function(self)
		if InCombatLockdown() or not tiny.e then return end
		scrap(tiny.e, self) -- the first click only asks
		C_Timer.After(0.4, function() ns.Room() end)
		C_Timer.After(5.2, function() ns.Room() end)
	end)
	tiny.drop:SetPoint("BOTTOMLEFT", 10, 8)
	tiny.other = press(tiny, "Another", 70, function()
		if tiny.e then skipped[tiny.e.link] = true end
		ns.Room()
	end)
	tiny.other:SetPoint("BOTTOMLEFT", 114, 8)
	press(tiny, "Not now", 70, function() quiet = freeSlots(); tiny:Hide() end):SetPoint("BOTTOMRIGHT", -10, 8)
end
function ns.Room(boss) -- boss: one just died, so it asks again
	if not ns.db or not ns.Specs[ns.class] or not (C_Container and C_Container.GetContainerNumFreeSlots) then return end
	if InCombatLockdown() then return end -- it comes back after the fight
	local free, slots = freeSlots()
	local place = dungeon()
	if quiet and (free > quiet or free == 0 and quiet > 0 or boss and free == 0) then quiet = nil end
	if not ns.db.drop or quiet or slots < 6 or free > (place and 2 or 0) or open(MerchantFrame) or open(MailFrame) or banking then
		if free > 2 then skipped = {} end
		if tiny then tiny:Hide() end
		return
	end
	local list, e = ns.Cheapest(), nil
	for _, x in ipairs(list) do if not skipped[x.link] then e = x break end end
	if not e and list[1] then skipped, e = {}, list[1] end -- once around
	if not tiny then makeTiny() end
	tiny.e = e
	local needs = place and ns.StillNeeds(place) or {}
	tiny.head:SetText((free == 0 and "|cffff5040Your bags are full.|r" or ("|cffff9040%d free bag slot%s left.|r"):format(free, free == 1 and "" or "s"))
		.. (#needs > 0 and " You still need " .. table.concat(needs, ", ", 1, math.min(3, #needs)) .. (#needs > 3 and " and more" or "") .. "." or "")
		.. (e and " Worth least of what you can't use:" or " I see nothing you can spare: look for yourself."))
	tiny.row:SetShown(e ~= nil)
	tiny.drop:SetShown(e ~= nil)
	tiny.other:SetShown(#list > 1)
	if e then
		tiny.row.icon:SetTexture(e.icon)
		tiny.row.name:SetText(e.link .. (e.n > 1 and " x" .. e.n or ""))
		tiny.row.say:SetText("|cff999999" .. (e.worth >= 1 and "Worth " .. ns.Coins(math.floor(e.worth)) or "Worth nothing") .. "|r")
		tiny.drop:SetText(sure(e) and "Sure?" or "Throw away")
	end
	tiny:SetHeight(tiny.head:GetStringHeight() + (e and 37 or 0) + 48)
	tiny:Show()
end
local rf, soon = CreateFrame("Frame"), false
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD", "ENCOUNTER_END", "MERCHANT_SHOW", "MERCHANT_CLOSED", "MAIL_SHOW", "MAIL_CLOSED", "QUEST_LOG_UPDATE" }) do pcall(rf.RegisterEvent, rf, e) end
rf:SetScript("OnEvent", function(_, e, _, _, _, _, won)
	if e == "PLAYER_REGEN_DISABLED" then if tiny then tiny:Hide() end return end
	if e == "QUEST_LOG_UPDATE" and not (tiny and tiny:IsShown()) then return end
	if e == "ENCOUNTER_END" then if readable(won) == 1 then C_Timer.After(1, function() ns.Room(true) end) end return end
	if soon then return end
	soon = true
	C_Timer.After(0.6, function() soon = false; ns.Room() end)
end)
local learning, counting = false, false
f:SetScript("OnEvent", function(_, e, slot)
	if e == "MAIL_SEND_SUCCESS" then posted() elseif e == "MAIL_SHOW" then listen() elseif e == "MAIL_CLOSED" then mailed = {} end
	if e == "BAG_UPDATE_DELAYED" or e:find("BANK", 1, true) or e == "MAIL_SEND_SUCCESS" then ns.Stale() end
	if e == "BAG_UPDATE_DELAYED" and not counting then
		counting = true
		C_Timer.After(0.5, function() counting = false; room() end)
	end
	if e == "PLAYER_ENTERING_WORLD" then look()
	elseif e:find("^TRADE_SKILL") or e == "NEW_RECIPE_LEARNED" then
		if learning then return end
		learning = true -- the window sends many of these at once
		C_Timer.After(1, function() learning = false; ns.LearnRecipes() end)
	elseif e == "PLAYER_EQUIPMENT_CHANGED" then if type(slot) == "number" then changed(slot) end
	elseif e == "PLAYER_REGEN_DISABLED" then if box and box.secure then box:Hide() end -- it holds buttons the game locks in a fight
	elseif e == "MERCHANT_SHOW" then
		if ns.db and ns.Specs[ns.class] then
			ns.VendorButton()
			ns.VendorOpened()
			C_Timer.After(0.3, ns.AtVendor)
		end
		if box and box:IsShown() then C_Timer.After(0.5, draw) return end -- its buttons
		if not (ns.db and ns.db.shop) then return end
		C_Timer.After(0.9, function() -- after what other addons sell by themselves
			if not (MerchantFrame and MerchantFrame:IsShown()) then return end
			local all, tab = collect(), nil
			if #all.go > 0 then tab = "go" end
			-- Gear it isn't sure about: here is the place to decide.
			for _, e in ipairs(all.ask) do if not tab and e.gear and not e.bank and e.price > 0 then tab = "ask" end end
			if not tab then return end
			opened = true
			ns.ShowBags(tab)
		end)
	elseif e == "AUCTION_HOUSE_SHOW" then
		if box and box:IsShown() then C_Timer.After(0.6, draw) return end
		if not (ns.db and ns.db.auction) then return end
		C_Timer.After(0.8, function() -- only when something brings more here than at a vendor
			if not open(AuctionHouseFrame) then return end
			for _, i in ipairs(collect().go) do if i.ah and not i.bank then opened = true; return ns.ShowBags("go") end end
		end)
	elseif e == "AUCTION_HOUSE_CLOSED" then
		if opened and box and not (box.secure and InCombatLockdown()) then box:Hide() elseif box and box:IsShown() then C_Timer.After(0.1, draw) end
		opened = false
	elseif e == "BANKFRAME_OPENED" then
		banking = true
		if box and box:IsShown() then C_Timer.After(0.5, draw) return end
		if not (ns.db and ns.db.bank) then return end
		C_Timer.After(0.6, function() -- only when the bank holds something to take out
			local all = banking and collect()
			for _, g in ipairs({ "send", "use", "go" }) do
				if all and all[g][1] and all[g][1].bank then opened = true; return ns.ShowBags(g) end
			end
		end)
	elseif e == "BANKFRAME_CLOSED" then
		if banking then C_Timer.After(0.5, forgotten) end -- the event may come twice
		banking = false
		if opened and box and not (box.secure and InCombatLockdown()) then box:Hide() elseif box and box:IsShown() then C_Timer.After(0.1, draw) end
		opened = false
	elseif e == "MAIL_SHOW" then
		if box and box:IsShown() then C_Timer.After(0.5, draw) return end
		if not (ns.db and ns.db.post) then return end
		C_Timer.After(0.4, function()
			if not (MailFrame and MailFrame:IsShown()) or #collect().send == 0 then return end
			opened = true
			ns.ShowBags("send")
		end)
	elseif e == "MERCHANT_CLOSED" or e == "MAIL_CLOSED" then
		local left = false -- an enchanter can disenchant now that the vendor is gone
		if opened and e == "MERCHANT_CLOSED" and not InCombatLockdown() then for _, i in ipairs(collect().go) do left = left or i.dust end end
		if opened and box and not left and not (box.secure and InCombatLockdown()) then box:Hide() elseif box and box:IsShown() then C_Timer.After(0.1, draw) end
		opened = false
	elseif box and box:IsShown() and not pending then
		pending = true
		C_Timer.After(MerchantFrame and MerchantFrame:IsShown() and 0.7 or 0.2, function() pending = false; draw() end) -- while things are sold one after the other, not after each
	end
end)
-- Whether the tooltip says that the thing is bound to the character.
local function isBound(data)
	local lines = type(data) == "table" and data.lines
	for i = 2, math.min(6, type(lines) == "table" and #lines or 0) do
		if readable(lines[i].leftText) == (ITEM_SOULBOUND or "Soulbound") then return true end
	end
	return false
end
local function pages(tip, link) -- what the pages of the manual are for, in full
	local id = tonumber(link:match("item:(%d+)"))
	if not id or id < 16645 or id > 16656 then return end
	ns.AddLine(tip, ("All %d pages, from level %d, to Gurda Ragescar in Splintertree Post. One of:"):format(12, 23), 0.8, 0.8, 0.8, true)
	ns.AddLine(tip, ("Cloth gloves: %d Intellect, %d Stamina. For mage, priest, warlock"):format(6, 5), 0.8, 0.8, 0.8, true)
	ns.AddLine(tip, ("Leather gloves: %d spell power. For druids and shamans who heal or cast"):format(9), 0.8, 0.8, 0.8, true)
end
-- What is made of a material: { { profession, "Phoenix Bindings", how many recipes, whether it is the character's own }, ... }, the own ones first.
function ns.Makes(id)
	local row = ns.RecipeText and ns.RecipeText:match("\n" .. id .. "\t([^\n]+)")
	local out = {}
	for line, n, names in (row or ""):gmatch("(%d+):(%d+):([^;]+)") do
		local p = ns.LineName(tonumber(line)) or tonumber(line) == 186 and "Mining"
		if p then out[#out + 1] = { p, names, tonumber(n), p ~= "Mining" and has(p) == true } end
	end
	table.sort(out, function(a, b) if a[4] ~= b[4] then return a[4] end return a[1] < b[1] end)
	return out
end
local function makes(tip, link)
	local id = tonumber(link:match("item:(%d+)"))
	if not ns.db.makes or not id or SCALES[id] then return end
	-- The own professions with their recipes, the others by name alone. A single other one, or all while Shift is held: with recipes too.
	local all, others, full = ns.Makes(id), {}, IsShiftKeyDown and readable(IsShiftKeyDown())
	for _, m in ipairs(all) do if not m[4] then others[#others + 1] = m[1] end end
	for _, m in ipairs(all) do
		if m[4] or full or #others == 1 and #all == 1 then
			local names, k = m[2]:gsub("|", ", ")
			names = m[3] > k + 1 and ("%s and %d more"):format(names, m[3] - k - 1) or names
			local c = m[4] and 1 or 0.75
			ns.AddLine(tip, ("|cffffd100%s:|r %s"):format(m[1], names), c, c, c, true)
		end
	end
	if not full and #others > 0 and #all > 1 then ns.AddLine(tip, (#others < #all and "Also for: %s" or "Used for: %s"):format(table.concat(others, ", ")), 0.6, 0.6, 0.6, true) end
end
local function advice(tip, link, gear, data) -- for what is not gear, and gear a quest or another character wants
	if not ns.db.keep then return end
	-- As many as there are, so that it says the same as the list.
	local all = not gear and C_Item.GetItemCount and tonumber(readable(C_Item.GetItemCount(link)))
	local v = ns.Keep(link, all and all > 1 and all or 1, isBound(data))
	-- Seen at a shop, say: one like it may lie in the bank.
	if v and all == 0 then
		local stored = tonumber(readable(C_Item.GetItemCount(link, true))) or 0
		if stored > 0 then ns.AddLine(tip, ("You have %d in the bank"):format(stored), 0.4, 0.7, 1) end
	end
	if v and gear and v.act == "send" then ns.AddLine(tip, "|c" .. COLOR.send .. v.text:gsub("^Send it: ", "For ") .. "|r", 1, 1, 1, true)
	elseif v and gear and v.unsure then ns.AddLine(tip, "|c" .. COLOR.ask .. v.text .. "|r", 1, 1, 1, true)
	elseif v and not gear then ns.AddLine(tip, "|c" .. COLOR[v.act] .. (v.act == "go" and "Can go: " or "") .. (v.act == "keep" and v.text:gsub("%. Auction House about.*$", "") or v.text) .. "|r", 1, 1, 1, true)
	elseif v and gear and v.act == "keep" and v.text:find("quest", 1, true) then ns.AddLine(tip, "|c" .. COLOR.keep .. v.text .. "|r", 1, 1, 1, true) end
	if v then pages(tip, link) end
end
function ns.BagTip(tip, link, gear, data)
	if ns.listing then return end
	advice(tip, link, gear, data)
	if not gear then makes(tip, link) end
end
