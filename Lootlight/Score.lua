-- Lootlight: is this item better for me? Reads an item's tooltip, adds up its stats and compares.
local _, ns = ...
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
ns.readable = readable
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

-- What one point of a stat is worth, roughly, while levelling. dps: the weapon in hand; ranged: bow, gun or wand;
-- off: the weapon in the other hand. The first of a class is the one it starts with.
ns.Specs = {
	DRUID = {
		{ key = "feral", name = "Feral", dps = 14, str = 2, agi = 2, ap = 1, feralap = 1, crit = 18, hit = 18, haste = 8, sta = 0.8, int = 0.3, spi = 0.2, armor = 0.03 },
		{ key = "bear", name = "Bear tank", dps = 7, str = 1.2, agi = 1.6, ap = 0.5, feralap = 0.5, crit = 8, hit = 8, sta = 2, armor = 0.15, def = 2, dodge = 20, int = 0.2, spi = 0.1 },
		-- While levelling a druid is both, now the one and now the other: half way between them.
		{ key = "both", name = "Bear and cat", dps = 11, str = 1.6, agi = 1.8, ap = 0.75, feralap = 0.75, crit = 13, hit = 13, haste = 4, sta = 1.4, int = 0.3, spi = 0.15, armor = 0.09, def = 1, dodge = 10 },
		{ key = "balance", name = "Balance", sp = 1, nature = 0.5, arcane = 0.5, int = 0.6, spi = 0.35, sta = 0.4, scrit = 8, shit = 10, crit = 8, hit = 10, mp5 = 1.5, armor = 0.01 },
		{ key = "resto", name = "Restoration", heal = 1, sp = 1, int = 0.8, spi = 0.7, mp5 = 2.5, sta = 0.4, scrit = 6, crit = 6, armor = 0.01 },
	},
	HUNTER = {
		{ key = "ranged", name = "Hunter", ranged = 14, dps = 1, off = 0.5, agi = 2.5, ap = 1, rap = 1, crit = 20, hit = 20, haste = 8, sta = 0.8, int = 0.6, spi = 0.4, str = 0.3, armor = 0.02 },
	},
	WARLOCK = {
		{ key = "caster", name = "Warlock", ranged = 2, sp = 1, shadow = 1, fire = 0.2, int = 0.5, spi = 0.45, sta = 0.5, scrit = 7, shit = 12, crit = 7, hit = 12, haste = 4, mp5 = 1, armor = 0.01 },
		{ key = "fire", name = "Destruction (fire)", ranged = 2, sp = 1, shadow = 0.3, fire = 1, int = 0.5, spi = 0.45, sta = 0.5, scrit = 7, shit = 12, crit = 7, hit = 12, haste = 4, mp5 = 1, armor = 0.01 },
	},
	MAGE = {
		{ key = "any", name = "Mage", ranged = 2, sp = 1, frost = 0.7, fire = 0.7, arcane = 0.5, int = 0.5, spi = 0.3, sta = 0.4, scrit = 8, shit = 6, crit = 8, hit = 6, haste = 4, mp5 = 1, armor = 0.01 },
		{ key = "frost", name = "Frost mage", ranged = 2, sp = 1, frost = 1, fire = 0.1, arcane = 0.3, int = 0.5, spi = 0.3, sta = 0.4, scrit = 8, shit = 6, crit = 8, hit = 6, haste = 4, mp5 = 1, armor = 0.01 },
		{ key = "fire", name = "Fire mage", ranged = 2, sp = 1, fire = 1, frost = 0.1, arcane = 0.3, int = 0.5, spi = 0.3, sta = 0.4, scrit = 9, shit = 6, crit = 9, hit = 6, haste = 4, mp5 = 1, armor = 0.01 },
		{ key = "arcane", name = "Arcane mage", ranged = 2, sp = 1, arcane = 1, frost = 0.2, fire = 0.2, int = 0.6, spi = 0.35, sta = 0.4, scrit = 8, shit = 6, crit = 8, hit = 6, haste = 4, mp5 = 1, armor = 0.01 },
	},
	SHAMAN = {
		{ key = "enh", name = "Enhancement", dps = 14, str = 2, agi = 1.3, ap = 1, int = 1, sp = 1, nature = 0.5, crit = 20, hit = 20, haste = 8, sta = 0.8, spi = 0.4, mp5 = 1, armor = 0.02, block = 0.05 },
		{ key = "ele", name = "Elemental", sp = 1, nature = 1, fire = 0.2, frost = 0.1, int = 0.5, spi = 0.35, sta = 0.4, scrit = 8, shit = 6, crit = 8, hit = 6, haste = 4, mp5 = 1.5, armor = 0.01 },
		{ key = "resto", name = "Restoration", heal = 1, sp = 1, int = 0.8, spi = 0.5, mp5 = 2.5, sta = 0.4, scrit = 6, crit = 6, armor = 0.01 },
	},
	WARRIOR = {
		{ key = "dps", name = "Damage", dps = 14, off = 8, ranged = 0.5, str = 2, agi = 1.3, ap = 1, crit = 20, hit = 20, haste = 8, sta = 0.8, spi = 0.1, armor = 0.02 },
		{ key = "tank", name = "Tank", dps = 6, off = 3, ranged = 0.3, sta = 2, str = 1.2, agi = 1, ap = 0.4, def = 2.5, dodge = 20, parry = 20, block = 0.3, crit = 6, hit = 10, armor = 0.1 },
	},
	PALADIN = {
		{ key = "ret", name = "Retribution", dps = 14, str = 2, agi = 1, ap = 1, sp = 0.8, holy = 0.8, int = 0.6, crit = 20, hit = 20, haste = 8, sta = 0.8, spi = 0.3, mp5 = 1, armor = 0.02 },
		{ key = "prot", name = "Tank", dps = 5, sta = 2, str = 1.2, agi = 0.7, ap = 0.4, sp = 1, holy = 1, int = 0.7, def = 2.5, dodge = 20, parry = 20, block = 0.3, crit = 5, hit = 8, armor = 0.1 },
		{ key = "holy", name = "Healer", heal = 1, sp = 1, int = 0.9, spi = 0.4, mp5 = 2.5, sta = 0.4, scrit = 8, crit = 6, armor = 0.01 },
	},
	ROGUE = {
		{ key = "rogue", name = "Rogue", dps = 14, off = 7, ranged = 0.5, agi = 1.9, str = 1, ap = 1, crit = 20, hit = 20, haste = 8, sta = 0.7, dodge = 6, spi = 0.1, armor = 0.02 },
	},
	PRIEST = {
		{ key = "shadow", name = "Shadow", ranged = 3, sp = 1, shadow = 1, holy = 0.1, int = 0.45, spi = 0.5, sta = 0.4, scrit = 7, shit = 6, crit = 7, hit = 6, haste = 4, mp5 = 1, armor = 0.01 },
		{ key = "heal", name = "Healer", ranged = 1, heal = 1, sp = 1, int = 0.7, spi = 0.8, mp5 = 2.5, sta = 0.4, scrit = 5, crit = 5, armor = 0.01 },
	},
}

-- Item subclasses a class can use. Armor: 1 cloth, 2 leather, 3 mail. Weapons by the game's numbers.
local function set(...) local t = {} for i = 1, select("#", ...) do t[select(i, ...)] = true end return t end
local CAN = {
	DRUID = { armor = 2, relic = 8, weapons = set(4, 5, 6, 10, 13, 15) },
	HUNTER = { armor = 2, at40 = 3, dual = 20, weapons = set(0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18) },
	WARLOCK = { armor = 1, weapons = set(7, 10, 15, 19) },
	MAGE = { armor = 1, weapons = set(7, 10, 15, 19) },
	PRIEST = { armor = 1, weapons = set(4, 10, 15, 19) },
	ROGUE = { armor = 2, dual = 10, weapons = set(0, 2, 3, 4, 7, 13, 15, 16, 18) },
	SHAMAN = { armor = 2, at40 = 3, shield = true, relic = 9, weapons = set(0, 1, 4, 5, 10, 13, 15) },
	PALADIN = { armor = 3, at40 = 4, shield = true, relic = 7, weapons = set(0, 1, 4, 5, 6, 7, 8) },
	WARRIOR = { armor = 3, at40 = 4, shield = true, dual = 20, weapons = set(0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18) },
}
local KIND = { [1] = "cloth", [2] = "leather", [3] = "mail", [4] = "plate", [6] = "a shield" }
local SKILL = { [0] = "One-Handed Axes", [1] = "Two-Handed Axes", [2] = "Bows", [3] = "Guns", [4] = "One-Handed Maces", [5] = "Two-Handed Maces",
	[6] = "Polearms", [7] = "One-Handed Swords", [8] = "Two-Handed Swords", [10] = "Staves", [13] = "Fist Weapons", [15] = "Daggers", [16] = "Thrown", [18] = "Crossbows", [19] = "Wands" }
local ALIAS = { ["One-Handed Axes"] = "Axes", ["One-Handed Maces"] = "Maces", ["One-Handed Swords"] = "Swords" }

local SLOTS = {
	INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
	INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
	INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
	INVTYPE_WEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_2HWEAPON = { 16 },
	INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
	INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local ANY = set("INVTYPE_NECK", "INVTYPE_FINGER", "INVTYPE_TRINKET", "INVTYPE_CLOAK", "INVTYPE_HOLDABLE")

-- "+5 Strength", "Equip: +12 Attack Power."
local NAMES = {
	["strength"] = "str", ["agility"] = "agi", ["stamina"] = "sta", ["intellect"] = "int", ["spirit"] = "spi",
	["attack power"] = "ap", ["ranged attack power"] = "rap", ["spell power"] = "sp", ["spell damage"] = "sp",
	["spell damage and healing"] = "sp", ["damage and healing spells"] = "sp", ["healing spells"] = "heal", ["healing"] = "heal",
	["shadow spell damage"] = "shadow", ["fire spell damage"] = "fire", ["nature spell damage"] = "nature", ["arcane spell damage"] = "arcane",
	["frost spell damage"] = "frost", ["holy spell damage"] = "holy", ["shadow damage"] = "shadow",
	["frost damage"] = "frost", ["fire damage"] = "fire", ["nature damage"] = "nature", ["arcane damage"] = "arcane", ["holy damage"] = "holy", ["block"] = "block", ["defense"] = "def", ["armor"] = "armor",
}
-- Whole sentences: pattern, stat. The first that fits counts.
local LINES = {
	{ "^%+?(%d+) armor$", "armor" }, { "^(%d+) block$", "block" }, { "chance to parry an attack by (%d+)%%", "parry" },
	{ "block value of your shield by (%d+)", "block" },
	{ "%(([%d%.]+) damage per second%)", "weapon" },
	{ "attack power by (%d+) in cat", "feralap" }, { "%+(%d+) attack power in cat", "feralap" },
	{ "ranged attack power by (%d+)", "rap" }, { "attack power by (%d+)%.?$", "ap" },
	{ "critical strike with spells by (%d+)%%", "scrit" }, { "hit with spells by (%d+)%%", "shit" },
	{ "critical strike by (%d+)%%", "crit" }, { "chance to hit by (%d+)%%", "hit" }, { "chance to dodge an attack by (%d+)%%", "dodge" },
	{ "critical strike chance by (%d+)%%", "crit" }, { "hit chance by (%d+)%%", "hit" }, { "attack speed by (%d+)%%", "haste" },
	{ "^equip: haste.* by (%d+)%%", "haste" },
	{ "damage done by (%a+) spells and effects by up to (%d+)", "school" },
	{ "damage and healing done by magical spells and effects by up to (%d+)", "sp" },
	{ "healing done by up to (%d+) and damage done by up to (%d+)", "both" }, { "damage and healing done by up to (%d+)", "sp" },
	{ "healing done by spells and effects by up to (%d+)", "heal" }, { "spell power by (%d+)", "sp" },
	{ "^equip: increases healing [%a ]-(%d+)", "heal" }, { "^equip: increases your healing [%a ]-(%d+)", "heal" },
	{ "^equip: %+?(%d+) healing", "heal" },
	{ "restores (%d+) mana per 5 sec", "mp5" }, { "increased defense %+(%d+)", "def" }, { "defense by (%d+)", "def" },
}

-- -> stats, special (it has an effect that cannot be counted), classes ("Classes:" line) or nil when not loaded yet
local cache, cached = {}, 0
local function read(link)
	local hit = cache[link]
	if hit and not (hit.till and GetTime() > hit.till) then return hit end
	local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
	local lines = ok and type(data) == "table" and data.lines
	if type(lines) ~= "table" or #lines < 2 then return nil end
	local s = { stats = {} }
	for _, l in ipairs(lines) do
		local raw = readable(l.leftText)
		if type(raw) == "string" and raw ~= "" then
			local t = raw:gsub("|cn[^:]*:", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower()
			if t:find("retrieving item") then return nil end
			local list = t:match("^classes: (.+)")
			if list then s.classes = list end
			s.learned = s.learned or tonumber(t:match("^requires comprehension %((%d+)%)"))
			if t:find("^unique") then s.unique = true end
			if t:find("^use:") then s.use = true end
			if t:find("well fed", 1, true) then s.fed = true end
			s.xp = tonumber(t:match("experience gained from kills is increased by (%d+)%%")) or s.xp
			if t == "relic" then s.relic = true end
			-- Set bonuses and what only works on some enemies are not the item's own.
			if not t:find("^%(?%d*%)? ?set:") and not t:find(" against ") and not t:find("when fighting") then
				local found = false
				local n, what = t:match("^e?q?u?i?p?:? ?%+(%d+) ([%a ]+)%.?$")
				local stat = what and NAMES[what]
				-- What a relic does is for a spell or two, not for all of them.
				local single = s.relic and t:find("^equip:") and not t:find("spells and effects")
				if stat then s.stats[stat], found = (s.stats[stat] or 0) + tonumber(n), true
				else
					for _, p in ipairs(single and {} or LINES) do
						local a, b = t:match(p[1])
						if a then
							local key, v = p[2], tonumber(a)
							if key == "school" then key, v = a, tonumber(b)
							elseif key == "both" then -- the damage part counts for healing too
								s.stats.sp = (s.stats.sp or 0) + tonumber(b)
								key, v = "heal", v - tonumber(b)
							end
							if v then s.stats[key], found = (s.stats[key] or 0) + v, true end
							break
						end
					end
				end
				if not found and (t:find("^equip:") or t:find("^chance on hit:") or t:find("^use:")) then s.special = true; s.text = (s.text or "") .. " " .. t end
			elseif t:find("^equip:") then s.special = true end
		end
	end
	-- Food and potions: the game fetches what they do a moment after the rest. Without it nothing is known yet, nor kept.
	if not s.use and select(6, C_Item.GetItemInfoInstant(link)) == 0 then
		s.thin = true
		local ok, _, spell = pcall(C_Item.GetItemSpell or tostring, link)
		if ok and spell and C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, spell) end
		return s
	end
	-- The first text of a food can be only a part of it, without the experience (seen with Roasted Kodo Meat): looked at again.
	if s.use and not s.xp and select(6, C_Item.GetItemInfoInstant(link)) == 0 then s.till = GetTime() + 5 end
	if cached > 300 then cache, cached = {}, 0 end
	cache[link], cached = s, cached + 1
	return s
end

local function plain(link) -- the item without the enchant on it
	local id = link:match("item:[%-%d:]+")
	return id and id:gsub("^(item:%d+):%d*", "%1:") or link
end

-- Idols, totems and librams help single abilities instead of giving stats: whose they are, by words in the text.
local FERAL = { "shapeshift", "bear", "cat form", "maul", "swipe", "claw", "rake", "shred", "%f[%a]rip%f[%A]", "ferocious", "ravage", "pounce", "mangle", "lacerate", "energy", "%f[%a]rage%f[%A]", "faerie fire", "tiger's fury", "savage" }
local ABILITY = {
	DRUID = { feral = FERAL, bear = FERAL, both = FERAL,
		balance = { "wrath", "starfire", "moonfire", "hurricane", "insect swarm", "entangling", "thorns", "moonkin", "starsurge" },
		resto = { "healing touch", "rejuvenation", "regrowth", "tranquility", "lifebloom", "wild growth", "swiftmend", "innervate", "rebirth", "healing" } },
	SHAMAN = {
		enh = { "stormstrike", "windfury", "rockbiter", "flametongue", "frostbrand", "earth shock", "flame shock", "frost shock", "shock spells", "strength of earth", "grace of air", "lightning shield", "lava lash", "weapon" },
		ele = { "lightning bolt", "chain lightning", "earth shock", "flame shock", "frost shock", "shock spells", "lava burst", "nature damage", "searing totem", "magma totem" },
		resto = { "healing wave", "chain heal", "healing stream", "mana spring", "mana tide", "earth shield", "riptide", "water shield", "healing" } },
	PALADIN = {
		ret = { "judgement", "%f[%a]seal", "crusader strike", "exorcism", "blessing of might", "divine storm", "hammer of wrath" },
		prot = { "consecration", "holy shield", "%f[%a]block", "righteous", "devotion aura", "avenger", "hammer of the righteous", "blessing of sanctuary" },
		holy = { "flash of light", "holy light", "holy shock", "cleanse", "blessing of light", "lay on hands", "healing" } },
}
local function suits(spec, link) -- does the effect of a relic fit the way this character plays?
	local s = read(plain(link))
	local words = ABILITY[ns.class] and ABILITY[ns.class][spec.key]
	for _, w in ipairs(s and s.text and words or {}) do if s.text:find(w) then return true end end
	return false
end

-- Two relics that do the same in different strength: the numbers of the new one and the old one, or nil.
local function strength(new, old)
	local a, b = read(plain(new)), read(plain(old))
	a, b = a and a.text, b and b.text
	if not (a and b) or a:gsub("[%d%.]+", "#") ~= b:gsub("[%d%.]+", "#") then return nil end
	local x, y = a:gmatch("%d+%.?%d*"), b:gmatch("%d+%.?%d*")
	while true do
		local m, n = x(), y()
		m, n = m and tonumber(m), n and tonumber(n)
		if not (m and n) then return nil end
		if m ~= n then return m, n end
	end
end
local function itemLevel(link)
	local get = C_Item and C_Item.GetItemInfo or GetItemInfo
	return tonumber(readable((select(4, get(link)))))
end

-- What each talent tree means here. A tree that is not named goes with the first choice of the class.
local TREES = {
	DRUID = { balance = "balance", ["feral combat"] = "feral", feral = "feral", restoration = "resto" },
	MAGE = { arcane = "arcane", fire = "fire", frost = "frost" },
	SHAMAN = { elemental = "ele", ["elemental combat"] = "ele", enhancement = "enh", restoration = "resto" },
	WARRIOR = { arms = "dps", fury = "dps", protection = "tank" },
	PALADIN = { holy = "holy", protection = "prot", retribution = "ret" },
	PRIEST = { discipline = "heal", holy = "heal", shadow = "shadow" },
}
-- The tree with the most points in it, as the choice it stands for; nil without talents or when the
-- game does not say. Asked again after a few seconds, so that new talents count.
local function ofGroup(g) -- the talents of a set, by its number
	local S = C_SpecializationInfo
	if not (S and S.GetCombatConfigIDForSpecGroup and g) then return nil end
	local ok, c = pcall(S.GetCombatConfigIDForSpecGroup, g)
	return ok and readable(c) or nil
end
local function group() -- which of two talent sets is in use
	local S = C_SpecializationInfo
	if not (S and S.GetActiveSpecGroup) then return nil end
	local ok, g = pcall(S.GetActiveSpecGroup)
	g = ok and readable(g) or nil
	return (g == 1 or g == 2) and g or nil
end
local function readTrees(config)
	local trees = TREES[ns.class]
	config = trees and (config or ofGroup(group()) or C_ClassTalents.GetActiveConfigID())
	local info = config and C_Traits.GetConfigInfo(config)
	local tree = info and info.treeIDs and info.treeIDs[1]
	if not tree then return nil end
	local name, ids = {}, {}
	for _, g in ipairs(C_Traits.GetGroupDisplayInfoByTreeID(tree) or {}) do
		name[g.groupID] = tostring(g.displayName):lower()
		ids[#ids + 1] = g.groupID
	end
	if #ids == 0 then return nil end
	local sum, best = {}, nil
	for _, g in ipairs(C_Traits.GetGroupCurrencyInfo(config, ids) or {}) do
		local key = trees[name[g.traitNodeGroupID] or ""]
		for _, c in ipairs(key and g.currencyInfos or {}) do sum[key] = (sum[key] or 0) + (tonumber(c.spent) or 0) end
	end
	for _, s in ipairs(ns.Specs[ns.class]) do -- in the order of the choices, so that a tie is settled the same way
		local n = sum[s.key] or 0
		if n > 0 and (not best or n > sum[best]) then best = s.key end
	end
	return best
end
local tree, second, asked
-- What each talent set is for and what was worn with it is kept (ns.db.sets), so that the other set can be judged
-- against its own gear.
local function look()
	local now = GetTime()
	if asked and now - asked <= 3 then return end
	asked = now
	local ok, key = pcall(readTrees)
	if ok then tree = key end
	local g = group()
	second = nil
	if not g then return end
	ns.db.sets = ns.db.sets or {}
	local mine, other = ns.db.sets[g] or { gear = {} }, ns.db.sets[3 - g]
	ns.db.sets[g] = mine
	mine.key = tree or mine.key
	for slot = 1, 18 do mine.gear[slot] = readable(GetInventoryItemLink("player", slot)) end
	local config = ofGroup(3 - g)
	if config and config ~= ofGroup(g) then
		local fine, k = pcall(readTrees, config)
		if fine and k then second = k
		elseif other then second = other.key end
	end
end
function ns.Talents(now)
	if now then asked = nil end
	look()
	return tree
end
-- The other thing the character is geared for: the second talent set, or what the player picked. -> choice, its gear
function ns.Second()
	local want = ns.db.spec2
	if want == "none" or not ns.Specs[ns.class] then return nil end
	look()
	local g, now = group(), ns.Spec()
	for _, s in ipairs(ns.Specs[ns.class]) do
		if s.key == (want or second) and now and s.key ~= now.key then
			local set = g and ns.db.sets and ns.db.sets[3 - g]
			return s, set and set.key == s.key and next(set.gear) and set.gear or nil
		end
	end
end

local other -- the level of another character, while one is judged for
local twice -- asking for the other form
local as, gear -- judged for the other one: that choice, and what is worn with it
local function wears(slot)
	if gear then return slot == 18 and ns.Shoots({ gear = gear }) or gear[slot] end
	local link = readable(GetInventoryItemLink("player", slot))
	if slot == 18 and not link then return ns.Shoots({ gear = { [16] = readable(GetInventoryItemLink("player", 16)) } }) end
	return link
end
function ns.Spec()
	local list = ns.Specs[ns.class]
	if not list then return nil end
	if as then return as end
	local key = ns.db.spec or ns.Talents()
	for _, s in ipairs(list) do if s.key == key then return s end end
	return list[1]
end

-- -> percent, or nil and whether the game does not know the text yet
function ns.FoodXP(link) -- what was seen once is known for good. -> percent, text not there yet, food with a lasting effect
	local s, id = read(plain(link)), tonumber(link:match("item:(%d+)"))
	local all = LootlightAccount
	if all and id and s and s.xp then all.xp = all.xp or {}; all.xp[id] = s.xp end
	local xp = s and s.xp or all and all.xp and all.xp[id]
	return xp, not xp and (not s or s.thin), s and s.fed
end -- "experience gained from kills is increased by 5%"
function ns.Effect(link) local s = read(plain(link)); return s ~= nil, s and s.special or false end
local function score(link, slot)
	local s = read(plain(link))
	if not s then return nil end
	local w, sum = ns.Spec(), 0
	for k, v in pairs(s.stats) do
		if k == "weapon" then k = slot == 18 and "ranged" or slot == 17 and "off" or "dps" end
		sum = sum + v * (type(w[k]) == "number" and w[k] or 0)
	end
	return sum, s.special, s.classes
end

local function info(link)
	local name, _, quality, _, min, _, _, _, loc, icon, _, class, sub = C_Item.GetItemInfo(link)
	return readable(name), quality, readable(min) or 0, loc, icon, class, sub
end

-- Weapon skills this character has learned, or nil when the game does not say.
local LINE = { [0] = 44, [1] = 172, [2] = 45, [3] = 46, [4] = 54, [5] = 160, [6] = 229, [7] = 43, [8] = 55, [10] = 136, [15] = 173, [16] = 176, [18] = 226, [19] = 228 }
local function hasLine(id)
	local ok, i, rank = pcall(C_SkillInfo.GetSkillLineInfoByID, id)
	if not ok or i == nil then return false end
	if type(i) == "table" then rank = i.rank end
	return tonumber(readable(rank)) ~= 0
end
-- Those learned, by weapon type; nil when the game names none.
function ns.Arms()
	local t = nil
	if not (C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID) then return nil end
	for sub, id in pairs(LINE) do if hasLine(id) then t = t or {}; t[sub] = true end end
	return t
end
local arms -- those of another character, while one is judged for
local function learned(sub)
	if other then return not arms or not LINE[sub] or arms[sub] == true end
	if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
		if not LINE[sub] or hasLine(LINE[sub]) then return true end
		for _, id in pairs(LINE) do if hasLine(id) then return false end end
		return true -- it names no weapon skill at all: it cannot say
	end
	local want = SKILL[sub]
	if not want or not GetNumSkillLines or not GetSkillLineInfo then return true end
	local any = false
	for i = 1, GetNumSkillLines() or 0 do
		local name = GetSkillLineInfo(i)
		if name == want or name == ALIAS[want] then return true end
		for _, n in pairs(SKILL) do if n == name or ALIAS[n] == name then any = true end end
	end
	return not any
end

-- The verdict on an item, or nil (not gear), or false (not loaded yet).
-- { kind = "up"|"same"|"down"|"no"|"maybe", text, pct }
-- A gain too small to notice, whatever the percentage: under about one point of the spec's main stat at level 1,
-- two at 20, four at 60.
local function small(spec, level)
	return math.max(spec.str or 0, spec.agi or 0, spec.sp or 0, spec.heal or 0) * (1 + level / 20)
end

function ns.Judge(link)
	local spec = ns.Spec()
	if not spec or type(link) ~= "string" then return nil end
	local name, _, min, loc, _, class, sub = info(link)
	if not name then return false end
	local slots = SLOTS[loc]
	if not slots then return nil end
	local can = CAN[ns.class]
	local level = other or readable(UnitLevel("player")) or 1
	if class == 4 and not ANY[loc] then
		if sub and sub >= 1 and sub <= 4 and sub > can.armor then
			if sub ~= can.at40 then return { kind = "no", text = "Not for you: " .. KIND[sub] } end
			min = math.max(min, 40)
		elseif sub == 6 and not can.shield then return { kind = "no", text = "Not for you: a shield" }
		elseif sub and sub >= 7 and sub <= 10 and sub ~= can.relic then return { kind = "no", text = "Not for your class" } end
	elseif class == 2 and not can.weapons[sub] then
		return { kind = "no", text = "Not for you: " .. (SKILL[sub] or "this weapon type"):lower() }
	end
	-- A one-hander can go in either hand of someone who fights with two weapons.
	local main = wears(16)
	local mainLoc = main and select(4, info(main))
	local dual = can.dual and level >= can.dual
	if loc == "INVTYPE_WEAPONOFFHAND" and not dual then
		return { kind = "no", later = can.dual and true or nil, text = can.dual and "Not yet: two weapons from level " .. can.dual or "Not for you: you can't use two weapons" }
	end
	if loc == "INVTYPE_WEAPON" and dual and spec.off and mainLoc ~= "INVTYPE_2HWEAPON" then
		local off = wears(17)
		local offLoc = off and select(4, info(off))
		if offLoc ~= "INVTYPE_SHIELD" and offLoc ~= "INVTYPE_HOLDABLE" then slots = { 16, 17 } end
	end
	local new, special, classes = score(link, slots[1])
	if not new then return false end
	if classes and not classes:find(ns.class:lower(), 1, true) then return { kind = "no", text = "Not for your class" } end

	-- What it would replace: the weaker of two rings or trinkets; both hands for a two-hander.
	local old, worn, empty, first = nil, nil, false, new
	local into = slots[1]
	local twin = 0
	for _, slot in ipairs(slots) do
		local have = wears(slot)
		if have and plain(have) == plain(link) then twin = twin + 1 end
	end
	-- A second ring, trinket or one-hander like it can still go in the other place, unless it is unique.
	if twin > 0 and (twin == #slots or (read(plain(link)) or {}).unique) then return { kind = "same", worn = link, text = "Same as the one you wear" } end
	for _, slot in ipairs(slots) do
		local have = wears(slot)
		local v = 0
		if have then v = score(have, slot); if not v then return false end end
		local n = slot == slots[1] and first or score(link, slot)
		if not old or n - v > new - old then new, old, worn, empty, into = n, v, have, not have, slot end
	end
	if loc == "INVTYPE_2HWEAPON" then
		local off = wears(17)
		if off then local v = score(off, 17); if not v then return false end old = old + v; empty = false end
	elseif slots[1] == 17 and mainLoc == "INVTYPE_2HWEAPON" then
		-- It would cost the two-hander: worth a thought only when it makes up for a good part of that.
		local both = score(main, 16)
		if not both then return false end
		if new <= 0 then return { kind = "down", text = "Nothing on it for " .. spec.name } end
		if new < both * 0.35 then return { kind = "down", text = "Not worth giving up your two-hander for" } end
		return { kind = "maybe", text = "Good only if you also have a one-hander" }
	end

	local tail = ""
	if class == 2 and not learned(sub) then tail = ", learn " .. SKILL[sub]:lower() .. " first"
	elseif min > level then tail = ", from level " .. min end
	local v = { special = special, slot = into }
	if special and loc == "INVTYPE_RELIC" then
		local fits, had = suits(spec, link), worn and suits(spec, worn)
		v.worn = worn
		if empty then
			if fits then v.kind, v.text = "up", "Upgrade: you have nothing there" .. tail
			else v.kind, v.slight, v.text = "up", true, "Better than nothing there, but not made for " .. spec.name .. tail end
		elseif fits and not had then v.kind, v.text = "up", "Upgrade: its effect fits " .. spec.name .. ", yours doesn't" .. tail
		elseif had and not fits then v.kind, v.text = "down", "Keep yours: its effect fits " .. spec.name
		elseif fits then
			local m, n = strength(link, worn)
			local a, b = itemLevel(link), itemLevel(worn)
			if m and m > n then v.kind, v.text = "up", ("Upgrade: same effect, stronger (%g, yours %g)"):format(m, n) .. tail
			elseif m then v.kind, v.text = "down", ("Keep yours: same effect, weaker (%g, yours %g)"):format(m, n)
			else
				v.kind, v.text = "maybe", "Both fit " .. spec.name .. ": pick the effect you use most"
				if a and b and a ~= b then v.text = v.text .. (" (item level %d, yours %d)"):format(a, b) end
			end
		else v.kind, v.text = "down", "Its effect isn't made for " .. spec.name end
		return v
	end
	if new <= 0 and special and empty then -- a trinket, say: whatever it does, it is more than nothing
		v.kind, v.slight, v.text = "up", true, "Better than nothing there" .. tail
		return v
	end
	if new <= 0 then
		v.kind, v.text = special and "maybe" or "down", special and "Special effect: read it yourself" or ("Nothing on it for " .. spec.name)
		return v
	end
	local delta = new - old
	v.gain, v.later = delta, min > level + 3
	v.pct = old > 0 and delta / old * 100 or nil
	if empty then v.kind, v.text = "up", "Upgrade: you have nothing there" .. tail
	elseif not v.pct then v.kind, v.text = "up", "Upgrade" .. tail
	elseif v.pct >= 3 and delta < small(spec, level) then
		v.kind, v.slight, v.text = "up", true, "Slightly better" .. tail
		-- Lighter armour for a little more of something else: no bargain for somebody who is hit. Healers and casters stand behind.
		if class == 4 and not ANY[loc] and sub and sub >= 1 and sub < can.armor and loc ~= "INVTYPE_CLOAK" and (spec.armor or 0) > 0 and not ((spec.sp or 0) > 0 or (spec.heal or 0) > 0) then
			v.kind, v.slight, v.text = "same", nil, "About as good as yours, but " .. KIND[sub]
		end
	elseif v.pct >= 3 then v.kind, v.text = "up", (v.pct > 200 and "Big upgrade" or ("Upgrade +%d%%"):format(v.pct + 0.5)) .. tail
	elseif v.pct > -3 then v.kind, v.text = "same", "About as good as yours"
		if class == 4 and not ANY[loc] and sub and sub >= 1 and sub < can.armor and loc ~= "INVTYPE_CLOAK" then v.text = v.text .. ", but " .. KIND[sub] end
	else v.kind, v.text = "down", ("Worse than yours (%d%%)"):format(v.pct - 0.5) end
	if v.kind == "up" and v.pct and v.pct < 10 and not empty then
		if tail:find("^, learn") then -- a trip to the weapon master, and a skill to build up from nothing
			v.kind, v.slight, v.text = "same", nil, ("Only +%d%%: not worth learning %s for"):format(v.pct + 0.5, SKILL[sub]:lower())
		elseif (spec.key == "feral" or spec.key == "bear") and not twice then -- one druid in the same gear: does the other form gain as well?
			local was = as
			twice = true
			for _, s in ipairs(ns.Specs.DRUID) do if s.key == (spec.key == "feral" and "bear" or "feral") then as = s end end
			local ok, o = pcall(ns.Judge, link)
			as, twice = was, nil
			if ok and o and o.kind ~= "up" then
				v.slight, v.text = true, ("Slightly better (+%d%%) as a %s"):format(v.pct + 0.5, spec.key == "feral" and "cat, not as a bear" or "bear, not as a cat") .. tail
			end
		end
	end
	-- An effect makes up for a little, not for losing a third.
	if special and v.kind ~= "up" and (v.kind == "same" or v.pct > -30) then v.kind, v.text = "maybe", v.text .. ", but it has a special effect" end
	v.worn = worn
	return v
end

-- The same for the second talent set. -> verdict, its name, whether the item belongs to its gear already;
-- nil without a second set.
local seconds
function ns.JudgeSecond(link)
	local v, name, has = seconds(link)
	-- A bear is a cat as well, with the same talents, and hunts alone as one: what makes the cat better is no rubbish.
	if (not v or v.kind ~= "up" and not has) and not as and ns.class == "DRUID" and ns.db.spec2 ~= "none" and (ns.Spec() or {}).key == "bear" then
		as = ns.Specs.DRUID[1]
		local ok, w = pcall(ns.Judge, link)
		as = nil
		if ok and w and w.kind == "up" then return w, "Cat form" end
	end
	-- Chosen as both: what makes one of the two better is kept for an evening as just that one (a ring for the tank).
	if (not v or v.kind ~= "up" and not has) and not as and ns.class == "DRUID" and (ns.Spec() or {}).key == "both" then
		for _, s in ipairs(ns.Specs.DRUID) do
			if s.key == "bear" or s.key == "feral" then
				as, twice = s, true -- twice: the other form isn't asked again
				local ok, w = pcall(ns.Judge, link)
				as, twice = nil, nil
				if ok and w and w.kind == "up" then return w, s.key == "bear" and "Bear form" or "Cat form" end
			end
		end
	end
	return v, name, has
end
function seconds(link)
	local s, set = ns.Second()
	if not s then return nil end
	local id = type(link) == "string" and link:match("item:(%d+)")
	for _, l in pairs(set or {}) do if l == link or id and l:match("item:(%d+)") == id then return { kind = "same", text = "Part of your " .. s.name .. " gear" }, s.name, true end end
	as, gear = s, set
	local ok, v = pcall(ns.Judge, link)
	as, gear = nil, nil
	if ok and v ~= false then return v, s.name end
	return nil
end

-- The same for another character, as it was noted when last played (Alts.lua).
function ns.SpecOf(c) for _, s in ipairs(ns.Specs[c.token] or {}) do if s.key == c.spec then return s end end end
function ns.ClassLine(link) local s = read(plain(link)); if s then return s.classes, s.learned end end
-- What a character shoots with: in its own slot, or in the main hand as newer clients have it.
function ns.Shoots(c)
	if c.gear[18] then return c.gear[18] end
	local loc = c.gear[16] and select(9, C_Item.GetItemInfo(c.gear[16]))
	return (loc == "INVTYPE_RANGED" or loc == "INVTYPE_RANGEDRIGHT") and c.gear[16] or nil
end
function ns.JudgeFor(c, link)
	local mine, list, spec = ns.class, ns.Specs[c.token], nil
	for _, s in ipairs(list or {}) do if s.key == c.spec then spec = s end end
	if not spec then return nil end
	ns.class, as, gear, other, arms = c.token, spec, c.gear, c.level, c.arms
	local ok, v = pcall(ns.Judge, link)
	ns.class, as, gear, other, arms = mine, nil, nil, nil, nil
	return ok and v or nil
end

-- Whether the group has the character down for the role of its second set: a Feral druid who tanks, say.
local ROLE = { bear = "TANK", tank = "TANK", prot = "TANK", resto = "HEALER", heal = "HEALER", holy = "HEALER" }
function ns.PlaysSecond()
	local s = ns.Second()
	local role = UnitGroupRolesAssigned and readable(UnitGroupRolesAssigned("player"))
	return s and role and ROLE[s.key] == role or false
end

-- Armour lighter than the class's own ("cloth" for a druid), or nil. Cloaks are cloth for everybody.
function ns.Lighter(link)
	local _, _, _, loc, _, class, sub = info(link)
	local can = CAN[ns.class]
	if class ~= 4 or not can or not loc or ANY[loc] or not sub or sub < 1 or sub > 4 then return nil end
	local own = can.at40 and (readable(UnitLevel("player")) or 1) >= 40 and can.at40 or can.armor
	return sub < own and KIND[sub] or nil
end

-- What a vendor pays, in copper; nil while the item is not loaded.
-- For other addons (Pathlight asks it about quest rewards): the same verdict the tooltip gives.
Lootlight = Lootlight or {}
-- Whether a class can use a thing: nil when it is for it, else what is odd about it. Facts for the list of rolls.
function ns.Odd(token, link)
	local _, _, _, loc, _, class, sub = info(link)
	local can = CAN[token]
	if not can or not loc then return nil end
	if class == 4 and not ANY[loc] and sub then
		if sub >= 1 and sub <= 4 then
			if sub > can.armor and sub ~= can.at40 then return "can't wear it" end
			if sub < can.armor then return "not its own kind of armor" end
		elseif sub == 6 and not can.shield then return "can't wear it" end
	elseif class == 2 and not can.weapons[sub] then return "can't use it" end
end
-- What a thing brings: the Auction House price where it is known and the thing can be sold there, else what a vendor pays.
Lootlight.Worth = function(link)
	local bind = select(14, C_Item.GetItemInfo(link))
	local m = bind ~= 1 and ns.Market and ns.Market(link) or nil
	return math.max(tonumber(m) or 0, ns.Price(link) or 0)
end
Lootlight.Judge = function(link) return ns.Judge(link) end

function ns.Price(link)
	local name, _, _, _, _, _, _, _, _, _, price = C_Item.GetItemInfo(link)
	return name and (tonumber(readable(price)) or 0) or nil
end
function ns.Purse(m) -- "sold 1g 20s, repairs 35s"
	return (m.sold > 0 and "|cff66ff66sold " .. ns.Coins(m.sold) or "|cffb0b0b0sold nothing") .. "|r   " .. (m.repair > 0 and "|cffff9955repairs " .. ns.Coins(m.repair) or "|cffb0b0b0repairs nothing") .. "|r"
end
function ns.Coins(n)
	local g, s, c = math.floor(n / 10000), math.floor(n / 100) % 100, n % 100
	return (((g > 0 and g .. "g " or "") .. (s > 0 and s .. "s " or "") .. (c > 0 and c .. "c" or "")):gsub(" $", ""))
end

-- Quest rewards to choose from: { link, count } each. -> rows with a verdict, the one to take first in `best`;
-- nil while something is still loading.
-- A drink or scroll that raises some stats, and may lower others: whether that is any good for a spec.
-- -> nil when it is no such thing, else useful or not, what it raises, what it lowers, how much it helps.
local ATTR = { strength = "str", agility = "agi", stamina = "sta", intellect = "int", spirit = "spi" }
function ns.Boost(link, spec)
	spec = spec or ns.Spec()
	local ok, data = pcall(C_TooltipInfo and C_TooltipInfo.GetHyperlink or tostring, link)
	if not spec or not ok or type(data) ~= "table" then return nil end
	local up, down = {}, {}
	for _, l in ipairs(data.lines or {}) do
		local t = readable(l.leftText)
		t = type(t) == "string" and t:lower():match("^use: (.+)")
		if t and (t:find("increase", 1, true) or t:find("decrease", 1, true)) then
			local at = 1
			local sign = up
			while true do -- word by word: "increases your intellect by 4 and decreases your stamina by 5"
				local a, b, word = t:find("(%a+)", at)
				if not a then break end
				if word:find("^increas") then sign = up elseif word:find("^decreas") or word:find("^reduc") then sign = down
				elseif ATTR[word] then
					local n = tonumber(t:match("^%D-by (%d+)", b + 1))
					if n then sign[#sign + 1] = { ATTR[word], n, word:gsub("^%l", string.upper) } end
				end
				at = b + 1
			end
			if #up == 0 then
				if t:find("spell damage", 1, true) or t:find("magical spells", 1, true) then up[1] = { "sp", 1, "Spell damage" }
				elseif t:find("attack power", 1, true) then up[1] = { "ap", 1, "Attack power" } end
			end
		end
	end
	if #up == 0 then return nil end
	local best, net, good = 0, 0, false
	for _, k in pairs(ATTR) do best = math.max(best, spec[k] or 0) end
	for _, s in ipairs(up) do
		net = net + s[2] * (spec[s[1]] or 0)
		-- One of the stats it lives on, or more health, which is good for anybody.
		local w = spec[s[1]] or 0
		if w >= best * 0.45 or s[1] == "sta" or (s[1] == "ap" or s[1] == "sp") and w >= 0.4 then good = true end
	end
	for _, s in ipairs(down) do net = net - s[2] * (spec[s[1]] or 0) / 2 end -- a drink is taken when the bad side matters least
	local function names(l) local t = {}; for i, s in ipairs(l) do t[i] = s[3] end return table.concat(t, " and ") end
	return good and net > 0, names(up), #down > 0 and names(down) or nil, best > 0 and net / best or 0
end
local SPEED = { [2459] = true, [287975] = true, [288898] = true } -- Swiftness Potion, three items by one name
local function use(link) -- a potion, an elixir, food: what it is good for, or nil when it is none of them
	if readable((select(12, C_Item.GetItemInfo(link)))) ~= 0 then return nil end
	if not SPEED[tonumber(link:match("item:(%d+)"))] then
		return ns.Boost(link) == false and "Does nothing for " .. ns.Spec().name or "To use"
	end
	local done = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
	local bag = select(2, UnitClass("player")) ~= "ROGUE" and done and not readable(done(79976))
	return bag and "Runs you out of trouble, and the Cozy Sleeping Bag quest needs two" or "Runs you out of trouble", true
end
function ns.Rewards(items)
	local rows, best, dear, uses = {}, nil, nil, nil
	for i, it in ipairs(items) do
		local v, price = ns.Judge(it.link), ns.Price(it.link)
		if v == false or not price then return nil end
		local r = { link = it.link, key = "quest" .. i, v = v or { kind = "down", text = "Not gear" }, price = price * math.max(it.count or 1, 1) }
		rows[i] = r
		local good, first = nil, nil
		if not v then good, first = use(it.link) end
		if good then
			r.v.text = good
			if first or not uses and not good:find("^Does nothing") then uses = r end
			r.speed = first
		end
		if r.v.kind == "up" and (not best or (best.v.later and not r.v.later)
			or (not best.v.later == not r.v.later and (r.v.gain or 0) > (best.v.gain or 0))) then best = r end
		if not dear or r.price > dear.price then dear = r end
	end
	if not best then -- nothing for the one played now: then for the other
		for _, r in ipairs(rows) do
			local v, name = ns.JudgeSecond(r.link)
			if v and v.kind == "up" and (not best or (v.gain or 0) > (best.v.gain or 0)) then best = { row = r, v = v, name = name } end
		end
		if best then best.row.v = { kind = "up", gain = best.v.gain, text = "for " .. best.name .. ": " .. best.v.text }; best = best.row end
	end
	-- Potions and the like are for using: a few copper from a vendor is no reason to take one over another.
	if not best and uses and uses.speed then best = uses end
	local sell = not best and not uses and dear and dear.price > 0 and dear or nil
	for _, r in ipairs(rows) do
		local worth = r.price > 0 and "sells for " .. ns.Coins(r.price) or "can't be sold"
		if r == best then r.v = { kind = "up", text = "TAKE THIS: " .. r.v.text }
		elseif r == sell then r.v = { kind = "sell", text = #rows > 1 and ("TAKE AND SELL: %s, the most"):format(ns.Coins(r.price)) or "Sell it: " .. ns.Coins(r.price) }
		elseif r.v.kind == "up" then r.v = { kind = "same", text = "Good too: " .. r.v.text }
		else r.v = { kind = r.v.kind, text = r.v.text .. ", " .. worth } end
	end
	return rows, best or sell
end

-- A piece of gear a quest has just given, with nothing to choose: wear it or keep it.
-- nil while it loads, false when it is not gear or not worth a word.
function ns.Given(it, key)
	local v, price = ns.Judge(it.link), ns.Price(it.link)
	if v == false or not price then return nil end
	if not v then return false end
	price = price * math.max(it.count or 1, 1)
	local coins = price > 0 and ns.Coins(price) or nil
	local k, t = v.kind, v.text
	local w, name = nil, nil
	if k ~= "up" then w, name = ns.JudgeSecond(it.link) end
	if k == "up" then t = (v.later and "KEEP IT: " or "WEAR IT: ") .. t
	elseif w and w.kind == "up" then k, t = "up", ("KEEP IT for %s: %s"):format(name, w.text)
	elseif k == "down" or k == "no" or k == "same" then return false -- nothing to do now: the bag list has it at the next vendor
	else t = t .. (coins and ", sells for " .. coins or "") end
	return { link = it.link, key = key, v = { kind = k, text = t } }
end

ns.COLOR = { sell = "ffffb84d", up = "ff4de06a", same = "ffffd100", maybe = "ffffd100", down = "ffb0b0b0", no = "ff808080" }
