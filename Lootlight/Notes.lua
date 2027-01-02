-- The notebook: what the game shows that our data doesn't know, or knows differently. Written only at the moment something is opened,
-- looted or landed; it stays on this computer until the player copies it. No names of players.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
-- From here to "the same" this is the same in every addon that takes notes.
LightNotes = type(LightNotes) == "table" and LightNotes or { list = {} }
if not LightNotes.Show then
	local paper
	function LightNotes.Text()
		local out = {}
		for _, e in ipairs(LightNotes.list) do
			local s = e.text()
			if s ~= "" then out[#out + 1] = "## " .. e.name .. "\n" .. s end
		end
		for id, b in pairs(type(EncounterlightTimes) == "table" and EncounterlightTimes or {}) do
			out[#out + 1] = ("## Boss %s %s\n%s"):format(id, b.name or "?", table.concat(b, "\n"))
		end
		return table.concat(out, "\n")
	end
	function LightNotes.Show()
		if not paper then
			paper = CreateFrame("Frame", "LightNotesFrame", UIParent)
			paper:SetSize(430, 320)
			paper:SetPoint("CENTER")
			paper:SetFrameStrata("DIALOG")
			paper:EnableMouse(true)
			ns.GameFrame(paper, "Notes", function() paper:Hide() end)
			local t = paper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			t:SetPoint("TOPLEFT", 14, -30)
			t:SetText("Press Ctrl+C to copy, then Escape")
			local scroll = CreateFrame("ScrollFrame", "LightNotesScroll", paper, "UIPanelScrollFrameTemplate")
			scroll:SetPoint("TOPLEFT", 14, -48)
			scroll:SetPoint("BOTTOMRIGHT", -32, 14)
			local e = CreateFrame("EditBox", nil, scroll)
			e:SetMultiLine(true)
			e:SetFontObject("GameFontHighlightSmall")
			e:SetWidth(370)
			e:SetAutoFocus(false)
			e:SetScript("OnEscapePressed", function() paper:Hide() end)
			scroll:SetScrollChild(e)
			paper.edit = e
		end
		local s = LightNotes.Text()
		paper:Show()
		paper.edit:SetText(s ~= "" and s or "Nothing noted yet.")
		paper.edit:SetFocus()
		paper.edit:HighlightText()
	end
end
local function npc(unit) -- number and name of a creature
	local guid = readable(UnitGUID(unit))
	local id = type(guid) == "string" and guid:match("^Creature%-.*%-(%d+)%-%x+$")
	return tonumber(id), readable((UnitName(unit)))
end
local function place()
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local map = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	return ("%s:%s %s"):format(c or "?", map or "?", x and y and ("%.0f,%.0f"):format(x, y) or "?"), x, y, c
end
local function size(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function sorted(t) local k = {} for i in pairs(t) do k[#k + 1] = i end table.sort(k, function(a, b) return tostring(a) < tostring(b) end) return k end
---------------------------------------------------------------- the same
-- Drops: for each enemy how many bodies were looted, and in how many of them each thing was.
local BODIES, THINGS = 800, 80
local function notes()
	LootlightNotes = type(LootlightNotes) == "table" and LootlightNotes or {}
	for _, k in ipairs({ "drops", "vendor", "trainer" }) do LootlightNotes[k] = LootlightNotes[k] or {} end
	return LootlightNotes
end
local function entry(key, name)
	local t = notes().drops
	if not t[key] then
		if size(t) >= BODIES then -- the one seen least makes room
			local least
			for k, e in pairs(t) do if not least or e.n < t[least].n then least = k end end
			t[least] = nil
		end
		t[key] = { n = 0, items = {} }
	end
	t[key].name = name or t[key].name
	return t[key]
end
local seen, count = {}, 0
local function add(e, id)
	if e.items[id] or size(e.items) < THINGS then e.items[id] = (e.items[id] or 0) + 1 end
end
local function body()
	if not GetLootSourceInfo or IsFishingLoot and readable(IsFishingLoot()) then return end
	local fresh = {}
	for slot = 1, tonumber(readable(GetNumLootItems())) or 0 do
		local link = readable(GetLootSlotLink(slot))
		local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
		local from = { GetLootSourceInfo(slot) }
		for i = 1, #from, 2 do
			local guid = readable(from[i])
			local who = type(guid) == "string" and tonumber(guid:match("^Creature%-.*%-(%d+)%-%x+$"))
			if who and not seen[guid] then
				fresh[guid] = fresh[guid] or { who = who, items = {} }
				if id then fresh[guid].items[id] = true end
			end
		end
	end
	for guid, b in pairs(fresh) do
		count = count + 1
		if count > 3000 then seen, count = {}, 1 end
		seen[guid] = true -- what is skinned or looked at again isn't counted twice
		local e = entry(b.who, readable(UnitGUID("target")) == guid and readable((UnitName("target"))) or nil)
		e.n = e.n + 1
		for id in pairs(b.items) do add(e, id) end
	end
	if next(fresh) and ns.SourceStale then ns.SourceStale() end
end
-- What a boss leaves for the group to roll for; he is counted when he falls, looted or not.
local boss
local function won(_, id, name, _, _, good)
	id, name = readable(id), readable(name)
	if not id or readable(good) ~= 1 then return end
	boss = { e = entry("boss " .. id, name), at = GetTime() }
	boss.e.n = boss.e.n + 1
end
local function roll(_, n)
	local link = boss and GetTime() - boss.at < 120 and GetLootRollItemLink and readable(GetLootRollItemLink(n))
	local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
	if id then add(boss.e, id) end
end
-- -> how often it was in how many, and of whom: the one that gave it most often
function ns.Counted(id)
	local best, e
	for _, d in pairs(type(LootlightNotes) == "table" and LootlightNotes.drops or {}) do
		local n = d.items[id]
		if n and d.name and (not best or n > best) then best, e = n, d end
	end
	if best then return best, e.n, e.name end
end
local function vendor() -- recipes, bags, and what there is only a few of
	local id, name = npc("npc")
	local t, out = notes().vendor, {}
	if not id or size(t) >= 500 then return end
	for i = 1, tonumber(readable(GetMerchantNumItems())) or 0 do
		local link, price, left = readable(GetMerchantItemLink(i)), nil, nil
		if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
			local m = C_MerchantFrame.GetItemInfo(i)
			if m then price, left = readable(m.price), readable(m.numAvailable) end
		elseif GetMerchantItemInfo then
			local _, _, p, _, n = GetMerchantItemInfo(i)
			price, left = readable(p), readable(n)
		end
		local item, _, _, _, _, class = (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(link or 0)
		if item and (class == 9 or class == 1 or (left or -1) > 0) then out[#out + 1] = ("%d:%s:%s"):format(item, price or "?", left or "?") end
	end
	if out[1] then t[id] = ("%s %s | %s"):format(tostring(name), (place()), table.concat(out, " ")) end
end
local function trainer()
	if not (IsTradeskillTrainer and readable(IsTradeskillTrainer())) then return end
	local id, name = npc("npc")
	local t, out = notes().trainer, {}
	if not id or size(t) >= 120 then return end
	for i = 1, tonumber(readable(GetNumTrainerServices())) or 0 do
		local what, kind = GetTrainerServiceInfo(i)
		if readable(what) and readable(kind) ~= "header" then
			local _, rank = GetTrainerServiceSkillReq(i)
			out[#out + 1] = ("%s:%s:%s"):format(readable(what), tostring(readable(rank)), tostring(readable(GetTrainerServiceCost(i))))
		end
	end
	local old = t[id]
	if out[1] and (not old or old.n < #out) then t[id] = { n = #out, s = ("%s %s | %s"):format(tostring(name), (place()), table.concat(out, "; ")) } end
end
local on = { LOOT_OPENED = body, ENCOUNTER_END = won, START_LOOT_ROLL = roll, MERCHANT_SHOW = vendor, TRAINER_SHOW = function() C_Timer.After(0.5, function() pcall(trainer) end) end }
local f = CreateFrame("Frame")
for e in pairs(on) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, e, ...) if ns.db and ns.db.notes then pcall(on[e], e, ...) end end) -- a note is never worth an error
LightNotes.list[#LightNotes.list + 1] = { name = "Lootlight " .. (ns.VERSION or ""), text = function()
	local out, n = {}, notes()
	for _, k in ipairs(sorted(n.drops)) do
		local e, s = n.drops[k], {}
		for _, id in ipairs(sorted(e.items)) do s[#s + 1] = id .. ":" .. e.items[id] end
		out[#out + 1] = ("D %s %s %d | %s"):format(k, e.name or "?", e.n, table.concat(s, " "))
	end
	for _, k in ipairs(sorted(n.vendor)) do out[#out + 1] = "V " .. k .. " " .. n.vendor[k] end
	for _, k in ipairs(sorted(n.trainer)) do out[#out + 1] = "T " .. k .. " " .. n.trainer[k].s end
	return table.concat(out, "\n")
end }
