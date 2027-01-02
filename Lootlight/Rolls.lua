-- Who rolled what: every thing the group rolled for, from the game's own history of it. Facts only, on this computer only, and the
-- last ones only. And for a dungeon guide: what a boss drops, each thing judged (Lootlight.Boss).
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local KEPT = 60
local STATE = { [0] = "need", [1] = "need", [2] = "greed", [3] = "greed", [5] = "pass" } -- 2: for its looks; 4: nothing chosen yet
local win
local function keep(enc, key)
	if not (ns.db and ns.db.history and C_LootHistory and C_LootHistory.GetSortedInfoForDrop) then return end
	local d = C_LootHistory.GetSortedInfoForDrop(enc, key)
	local link = d and readable(d.itemHyperlink)
	if not link then return end
	local list = ns.db.rolled or {}
	ns.db.rolled = list
	local id, at = enc .. ":" .. key .. ":" .. link, nil
	for i = #list, 1, -1 do if list[i].id == id and time() - list[i].at < 900 then at = list[i] break end end
	if not at then
		local boss = C_LootHistory.GetInfoForEncounter and C_LootHistory.GetInfoForEncounter(enc)
		at = { id = id, at = time(), link = link, boss = boss and readable(boss.encounterName) or nil, place = GetInstanceInfo and readable((GetInstanceInfo())) or nil }
		list[#list + 1] = at
		while #list > KEPT do table.remove(list, 1) end
	end
	at.who = {}
	for _, r in ipairs(d.rollInfos or {}) do
		local state, name = STATE[readable(r.state)], readable(r.playerName)
		if name then at.who[#at.who + 1] = { name = name, class = readable(r.playerClass), what = state, roll = readable(r.roll), won = readable(r.isWinner) or nil } end
	end
	if win and win:IsShown() then ns.DrawRolls() end
end
local f = CreateFrame("Frame")
pcall(f.RegisterEvent, f, "LOOT_HISTORY_UPDATE_DROP")
pcall(f.RegisterEvent, f, "LOOT_HISTORY_UPDATE_ENCOUNTER")
f:SetScript("OnEvent", function(_, e, enc, key)
	enc, key = readable(enc), readable(key)
	if not enc then return end
	if e == "LOOT_HISTORY_UPDATE_DROP" and key then pcall(keep, enc, key)
	elseif C_LootHistory and C_LootHistory.GetSortedDropsForEncounter then
		local ok, all = pcall(C_LootHistory.GetSortedDropsForEncounter, enc)
		for _, d in ipairs(ok and all or {}) do pcall(keep, enc, readable(d.lootListKey)) end
	end
end)
local function named(w)
	local c = RAID_CLASS_COLORS and w.class and RAID_CLASS_COLORS[w.class]
	return c and c.colorStr and "|c" .. c.colorStr .. w.name .. "|r" or w.name
end
-- -> the lines of one thing
function ns.RollLines(d)
	local out, by = {}, { need = {}, greed = {}, pass = {} }
	for _, w in ipairs(d.who or {}) do
		if w.won then out[1] = "|cff4de06aWon by|r " .. named(w) .. (w.roll and " (" .. w.roll .. ")" or "") end
		if w.what then
			local odd = w.what == "need" and w.class and ns.Odd(w.class, d.link)
			table.insert(by[w.what], { named(w) .. (w.what ~= "pass" and w.roll and " " .. w.roll or "") .. (odd and " |cffff8040(" .. odd .. ")|r" or ""), w.roll or 0 })
		end
	end
	for _, k in ipairs({ { "need", "Need:" }, { "greed", "Greed:" }, { "pass", "Pass:" } }) do
		local t = by[k[1]]
		table.sort(t, function(a, b) return a[2] > b[2] end)
		for i, x in ipairs(t) do t[i] = x[1] end
		if t[1] then out[#out + 1] = "|cffffd100" .. k[2] .. "|r " .. table.concat(t, ", ") end
	end
	return out
end
function ns.DrawRolls()
	local out, last = {}, nil
	local list = ns.db.rolled or {}
	for i = #list, 1, -1 do
		local d = list[i]
		local from = (d.boss or d.place or "?") .. "|cff999999, " .. date("%d %b %H:%M", d.at) .. "|r"
		if from ~= last then out[#out + 1] = (last and "\n" or "") .. "|cff66ccff" .. from end
		last = from
		out[#out + 1] = d.link
		for _, l in ipairs(ns.RollLines(d)) do out[#out + 1] = "   " .. l end
	end
	win.text:SetText(out[1] and table.concat(out, "\n") or "Nothing rolled for yet.")
	win.page:SetHeight(win.text:GetStringHeight() + 10)
end
function ns.ToggleRolls()
	if win and win:IsShown() then return win:Hide() end
	if not win then
		win = CreateFrame("Frame", "LootlightRolls", UIParent)
		win:SetSize(420, 360)
		win:SetPoint("CENTER")
		win:SetFrameStrata("DIALOG")
		win:SetClampedToScreen(true)
		win:EnableMouse(true)
		win:SetMovable(true)
		win:RegisterForDrag("LeftButton")
		win:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
		win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
		ns.GameFrame(win, "Who rolled what", function() win:Hide() end)
		local scroll = CreateFrame("ScrollFrame", "LootlightRollsScroll", win, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 12, -30)
		scroll:SetPoint("BOTTOMRIGHT", -32, 38)
		win.page = CreateFrame("Frame", nil, scroll)
		win.page:SetSize(370, 300)
		scroll:SetScrollChild(win.page)
		win.text = win.page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		win.text:SetPoint("TOPLEFT")
		win.text:SetWidth(366)
		win.text:SetJustifyH("LEFT")
		win.text:SetSpacing(3)
		local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
		b:SetSize(90, 20)
		b:SetPoint("BOTTOMLEFT", 12, 10)
		b:SetText("Empty it")
		b:SetScript("OnClick", function() ns.db.rolled = nil; ns.DrawRolls() end)
	end
	win:Show()
	ns.DrawRolls()
end
Lootlight.Rolls = ns.ToggleRolls
-- One click, one question to the group. Never by itself.
function ns.Ask(link)
	local inst = IsInGroup and LE_PARTY_CATEGORY_INSTANCE and readable(IsInGroup(LE_PARTY_CATEGORY_INSTANCE))
	local where = inst and "INSTANCE_CHAT" or IsInRaid and readable(IsInRaid()) and "RAID" or "PARTY"
	local say = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
	return say and pcall(say, ("Does anyone need %s? If not, may I need it?"):format(link), where) or false
end

-- What these enemies drop -> { id, link, icon, text, color, kind, pct, odds }, and whether some names are still on their way.
local index = {}
local function drops(npc)
	if index[npc] then return index[npc] end
	local t = {}
	for id, rest in ns.DropText:gmatch("\n(%d+)\t([^\n]*)") do
		local p, old = (";" .. rest):match(";" .. npc .. ":([%d%.]*)(c?)")
		if p then t[#t + 1] = { tonumber(id), tonumber(p) or 0, old ~= "" } end
	end
	index[npc] = t
	return t
end
Lootlight.Boss = function(npcs, encs)
	local out, seen, late = {}, {}, false
	local function add(id, p, old)
		if seen[id] then return end
		seen[id] = true
		local _, link, quality, _, _, _, _, _, _, icon, _, class = C_Item.GetItemInfo(id)
		if not link then
			late = true
			if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
			return
		end
		if (quality or 0) < 2 or class == 12 or class == 7 then return end -- junk, quest things and cloth
		local v = ns.Judge(link)
		if v == false then late = true return end
		if not v or v.kind ~= "up" then
			local w, name = ns.JudgeSecond(link)
			if w and w.kind == "up" then v = { kind = "up", text = "For " .. name .. ": " .. w.text, pct = 0 } end
		end
		local n, of = 0, 0
		for k in pairs(encs or {}) do
			local d = type(LootlightNotes) == "table" and LootlightNotes.drops and LootlightNotes.drops["boss " .. k]
			if d then n, of = n + (d.items[id] or 0), of + d.n end
		end
		out[#out + 1] = { id = id, link = link, icon = icon, text = v and v.text or "Not gear", kind = v and v.kind or "none", pct = v and tonumber(v.pct) or 0, color = v and ns.COLOR[v.kind] or "ffb0b0b0",
			odds = (n > 0 and ("you: %d of %d  "):format(n, of) or "") .. (p and p > 0 and p .. "%" .. (old and " (Classic)" or "") or "") }
	end
	for npc in pairs(npcs or {}) do for _, d in ipairs(drops(npc)) do if d[2] >= 1 then add(d[1], d[2], d[3]) end end end
	for k in pairs(encs or {}) do -- what was seen here and is in no list
		local d = type(LootlightNotes) == "table" and LootlightNotes.drops and LootlightNotes.drops["boss " .. k]
		for id in pairs(d and d.items or {}) do add(id) end
	end
	return out, late
end
