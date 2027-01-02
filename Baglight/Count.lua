-- How many of a thing each of the player's characters has, in the tooltip; and what is in the guild's bank. Copyright (C) 2026, GPL-3.0-only.
-- It only reads what Bags.lua noted. A list of numbers is made once for each character, when a tooltip first asks.
local _, ns = ...
local readable, call = ns.readable, ns.call
local index = {} -- whose -> item -> { bags =, bank =, worn = }
function ns.Noted(key) index[key] = nil end
local function guilds()
	BaglightAccount.guilds = BaglightAccount.guilds or {}
	return BaglightAccount.guilds
end
function ns.GuildOf(look) return type(look) == "string" and look:sub(1, 6) == "guild:" and guilds()[look:sub(7)] or nil end
function ns.GuildTabs(g)
	local out = {}
	for i = 1, 8 do
		local t = g.tabs[i]
		if t and #t > 0 then
			local l = {}
			for k, e in ipairs(t) do l[k] = e end
			out[#out + 1] = { t.name and t.name ~= "" and t.name or ("Tab %d"):format(i), l }
		end
	end
	return out
end
function ns.Forget(look)
	if look:sub(1, 6) == "guild:" then guilds()[look:sub(7)] = nil else BaglightAccount.chars[look] = nil end
	index[look] = nil
end
local function add(t, place, l)
	for _, e in ipairs(l or {}) do
		local id = tonumber(e[1]:match("item:(%d+)"))
		if id then
			t[id] = t[id] or {}
			t[id][place] = (t[id][place] or 0) + e[2]
		end
	end
end
local function of(key)
	if index[key] then return index[key] end
	local t, g = {}, ns.GuildOf(key)
	index[key] = t
	if g then for i = 1, 8 do add(t, "guild", g.tabs[i]) end return t end
	local c = BaglightAccount.chars[key]
	add(t, "bags", c.bags)
	add(t, "bank", c.bank)
	add(t, "worn", c.worn)
	return t
end
local RACE = { scourge = "undead" }
local function face(c) -- the game's small picture of the race, else of the class
	local function there(a) return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(a) and ("|A:%s:14:14|a "):format(a) end
	local race = type(c.race) == "string" and c.race:lower()
	return race and there(("raceicon-%s-%s"):format(RACE[race] or race, c.sex == 3 and "female" or "male")) or c.class and there("classicon-" .. c.class:lower()) or ""
end
local WORDS = { { "bags", "Bags %d" }, { "bank", "Bank %d" }, { "worn", "Worn %d" } }
-- -> lines { left, right }, the sum
function ns.Counts(id)
	local mine = ns.Fresh()
	local own = BaglightAccount.chars[mine]
	local l, sum, worth = {}, 0, false
	for key, c in pairs(BaglightAccount.chars) do
		local n = (not own or not own.side or not c.side or own.side == c.side) and of(key)[id]
		if n then
			local all, parts = (n.bags or 0) + (n.bank or 0) + (n.worn or 0), {}
			for _, w in ipairs(WORDS) do if n[w[1]] then parts[#parts + 1] = "|cff999999" .. w[2]:format(n[w[1]]) .. "|r" end end
			local k = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class or ""]
			local color = k and ("|cff%02x%02x%02x"):format(k.r * 255, k.g * 255, k.b * 255) or "|cffffffff"
			l[#l + 1] = { face(c) .. color .. (c.name or key) .. "|r", table.concat(parts, "  ") .. "  " .. all, n = all, me = key == mine }
			sum = sum + all
			worth = worth or key ~= mine or n.bank
		end
	end
	for key, g in pairs(guilds()) do
		local n = of("guild:" .. key)[id]
		if n then l[#l + 1] = { ("Guild bank: %s"):format(g.name), tostring(n.guild), n = -1 }; worth = true end
	end
	if not worth then return {}, sum end -- only in the own bags: that one sees
	table.sort(l, function(a, b)
		if a.me ~= b.me then return a.me or false end
		if a.n ~= b.n then return a.n > b.n end
		return a[1] < b[1]
	end)
	return l, sum
end
local function tell(tip, data)
	if not (ns.db and ns.db.counts and ns.db.on) or tip ~= GameTooltip and tip ~= ItemRefTooltip then return end
	local id = type(data) == "table" and readable(data.id)
	if type(id) ~= "number" or id == 6948 then return end -- everybody has a Hearthstone
	local ok, l, sum = pcall(ns.Counts, id)
	if not ok or #l == 0 then return end
	local n = 0
	for i, e in ipairs(l) do
		if e.n > 0 then n = n + 1 end
		if i <= 10 then ns.AddTwo(tip, e[1], e[2], 1, 0.82, 0, 1, 1, 1) end
	end
	if n > 1 then ns.AddTwo(tip, "All together", tostring(sum), 1, 0.82, 0, 1, 1, 1) end
end
if TooltipDataProcessor and Enum and Enum.TooltipDataType then pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, tell) end

---------------------------------------------------------------- the guild's bank: the game's own window; what is in it is noted
local f = CreateFrame("Frame")
for _, e in ipairs({ "GUILDBANKFRAME_OPENED", "GUILDBANKFRAME_CLOSED", "GUILDBANKBAGSLOTS_CHANGED", "PLAYER_INTERACTION_MANAGER_FRAME_SHOW", "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" }) do pcall(f.RegisterEvent, f, e) end
local open, asked, waiting = false, {}, false
local function write()
	waiting = false
	if not open then return end
	local name, _, _, realm = GetGuildInfo("player")
	name = readable(name)
	if type(name) ~= "string" then return end
	local key = name .. "-" .. (readable(realm) or readable(GetRealmName()) or "")
	local g = guilds()[key] or { tabs = {} }
	g.name = name
	guilds()[key] = g
	for i in pairs(asked) do -- only those the game was asked for: the others look empty
		local t = { name = readable((GetGuildBankTabInfo(i))) }
		for slot = 1, 98 do
			local link = readable(GetGuildBankItemLink(i, slot))
			local s = type(link) == "string" and link:match("|H(item:[^|]+)|h")
			if s then t[#t + 1] = { s, tonumber(readable((select(2, GetGuildBankItemInfo(i, slot))))) or 1 } end
		end
		g.tabs[i] = t
	end
	index["guild:" .. key] = nil
end
local function start()
	if open then return end
	open, asked = true, {}
	for i = 1, math.min(8, tonumber(call(GetNumGuildBankTabs)) or 0) do
		C_Timer.After(0.4 * i, function() -- one after the other
			if not open then return end
			local ok, _, _, may = pcall(GetGuildBankTabInfo, i)
			if ok and readable(may) and pcall(QueryGuildBankTab, i) then C_Timer.After(1, function() if open then asked[i] = true; write() end end) end
		end)
	end
end
f:SetScript("OnEvent", function(_, e, kind)
	if not ns.db or not ns.db.on then return end
	local guild = Enum and Enum.PlayerInteractionType and Enum.PlayerInteractionType.GuildBanker
	if e == "GUILDBANKFRAME_OPENED" or e == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" and guild and readable(kind) == guild then start()
	elseif e == "GUILDBANKFRAME_CLOSED" or e == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" and guild and readable(kind) == guild then open = false
	elseif e == "GUILDBANKBAGSLOTS_CHANGED" and open and not waiting then waiting = true; C_Timer.After(0.3, write) end
end)
