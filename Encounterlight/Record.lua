-- Notes when a boss casts, so that later warnings can come at the right time. Nothing runs outside a boss fight, and in it only
-- when the game tells of a cast. A fight becomes one line of text; the last few of each boss are kept (EncounterlightTimes).
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local FIGHTS, CASTS = 6, 200 -- kept for each boss; noted in each fight
local KIND = { UNIT_SPELLCAST_START = "s", UNIT_SPELLCAST_CHANNEL_START = "c", UNIT_SPELLCAST_SUCCEEDED = "i" }

local f, g = CreateFrame("Frame"), CreateFrame("Frame")
local now -- the fight that is going on
local function cast(_, e, unit, _, spell)
	unit = readable(unit)
	if not now or type(unit) ~= "string" or #now.list >= CASTS then return end
	if unit == "target" then -- stands in for the boss when the game names none
		if readable(UnitExists("boss1")) or not (UnitCanAttack and readable(UnitCanAttack("player", "target"))) then return end
	end
	local t = GetTime() - now.start
	local who = unit:match("%d") or "t"
	local id = readable(spell) or "?" -- the spell may be a secret: then only the time is known
	-- What was cast ends as "succeeded" too: noted once. The same again at once is an echo.
	local key = who .. id
	if e == "UNIT_SPELLCAST_SUCCEEDED" and now.begun[key] then now.begun[key] = nil; return end
	if now.last[key] and t - now.last[key] < 0.5 then return end
	now.last[key] = t
	if e == "UNIT_SPELLCAST_START" then now.begun[key] = true end
	now.list[#now.list + 1] = ("%.1f%s%s:%s"):format(t, KIND[e], who, id)
end
local function begin(id, name)
	f:UnregisterAllEvents()
	g:UnregisterAllEvents()
	now = nil
	if not (ns.db and ns.db.record and id) then return end
	now = { id = id, name = name or "?", start = GetTime(), list = {}, last = {}, begun = {} }
	for e in pairs(KIND) do
		pcall(f.RegisterUnitEvent, f, e, "boss1", "boss2", "boss3", "boss4")
		pcall(g.RegisterUnitEvent, g, e, "boss5", "target")
	end
end
local function done(won)
	f:UnregisterAllEvents()
	g:UnregisterAllEvents()
	local n = now
	now = nil
	if not n or #n.list == 0 then return end
	EncounterlightTimes = type(EncounterlightTimes) == "table" and EncounterlightTimes or {}
	local b = EncounterlightTimes[n.id] or { name = n.name }
	EncounterlightTimes[n.id] = b
	b[#b + 1] = ("%s %.0f %s"):format(won and "won" or "lost", GetTime() - n.start, table.concat(n.list, " "))
	while #b > FIGHTS do table.remove(b, 1) end
end
f:SetScript("OnEvent", cast)
g:SetScript("OnEvent", cast)
local w = CreateFrame("Frame")
w:RegisterEvent("ENCOUNTER_START")
w:RegisterEvent("ENCOUNTER_END")
w:SetScript("OnEvent", function(_, e, id, name, _, _, won)
	if e == "ENCOUNTER_START" then begin(readable(id), readable(name)) else done(readable(won) == 1) end
end)

function ns.Times() -- all of it as text; and how many fights
	local out, n, ids = {}, 0, {}
	for id in pairs(type(EncounterlightTimes) == "table" and EncounterlightTimes or {}) do ids[#ids + 1] = id end
	table.sort(ids)
	for _, id in ipairs(ids) do
		local b = EncounterlightTimes[id]
		out[#out + 1] = ("# %s %s"):format(id, b.name)
		for _, s in ipairs(b) do out[#out + 1], n = s, n + 1 end
	end
	return table.concat(out, "\n"), n
end
local paper
function ns.ShowTimes()
	local s, n = ns.Times()
	if n == 0 then return ns.Say("no boss fights noted yet.") end
	if not paper then
		paper = CreateFrame("Frame", "EncounterlightTimesFrame", UIParent)
		paper:SetSize(420, 300)
		paper:SetPoint("CENTER")
		paper:SetFrameStrata("DIALOG")
		paper:EnableMouse(true)
		local bg = paper:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0.04, 0.05, 0.07, 0.97)
		local t = paper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		t:SetPoint("TOPLEFT", 10, -12)
		t:SetText("Press Ctrl+C to copy, then Escape")
		local scroll = CreateFrame("ScrollFrame", "EncounterlightTimesScroll", paper, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 10, -32)
		scroll:SetPoint("BOTTOMRIGHT", -30, 10)
		local e = CreateFrame("EditBox", nil, scroll)
		e:SetMultiLine(true)
		e:SetFontObject("GameFontHighlightSmall")
		e:SetWidth(370)
		e:SetAutoFocus(false)
		e:SetScript("OnEscapePressed", function() paper:Hide() end)
		scroll:SetScrollChild(e)
		paper.edit = e
	end
	paper:Show()
	paper.edit:SetText(s)
	paper.edit:SetFocus()
	paper.edit:HighlightText()
end
