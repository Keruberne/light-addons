-- The game's own plates of enemies, dressed: the colour of the threat, a face, and a mark for elite and rare.
-- Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame
local readable, call = ns.readable, ns.call
local GREEN, ORANGE, RED, CALM = { 0.31, 0.77, 0.42 }, { 0.96, 0.62, 0.16 }, { 1, 0.2, 0.16 }, { 0.5, 0.17, 0.14 }
local GOLD, SILVER, PLAIN = { 1, 0.8, 0.3 }, { 0.82, 0.88, 0.96 }, { 0.66, 0.53, 0.28 }
local FACE, INSIDE = 30, 1 -- the size of a face; the game's own style where the name is inside the bar
local BEAR, DIRE, DEFENSIVE = 5, 8, 18
local dressed = setmetatable({}, { __mode = "k" }) -- by the game's health bar, as the game uses those again and again
local units = {} -- what is on the screen
local tank, grouped, alone = false, false, true

local function dress(bar)
	local d = dressed[bar]
	if d then return d end
	d = CreateFrame("Frame", nil, bar)
	d:SetSize(FACE, FACE)
	d:SetPoint("RIGHT", bar, "LEFT", -5, 0)
	d:SetFrameLevel(bar:GetFrameLevel() or 1) -- below the raid mark, which lies here too
	local function piece(layer, grow, picture)
		local t = d:CreateTexture(nil, layer)
		t:SetPoint("TOPLEFT", -grow, grow)
		t:SetPoint("BOTTOMRIGHT", grow, -grow)
		if picture then t:SetTexture(ns.PATH .. picture) end
		return t
	end
	d.crown = piece("BACKGROUND", 9, "crown")
	d.face = piece("BORDER", 0)
	d.ring = piece("ARTWORK", 3, "ring")
	d.star = d:CreateTexture(nil, "OVERLAY")
	d.star:SetSize(18, 18)
	d.star:SetPoint("CENTER", d, "TOPLEFT", 4, -4)
	d.star:SetTexture(ns.PATH .. "star")
	-- Over the part of the bar that the game has filled: how much that is need not be known.
	local fill = bar:GetStatusBarTexture()
	d.paint = bar:CreateTexture(nil, "ARTWORK", nil, 0)
	d.paint:SetAllPoints(fill or bar)
	d.paint:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
	d.word = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmallOutline", 2)
	d.word:SetPoint("LEFT", bar, "LEFT", 4, 0)
	dressed[bar] = d
	return d
end
local function strip(d)
	if not d then return end
	d:Hide()
	d.paint:Hide()
	d.word:SetText("")
	if d.class then d.class:SetAlpha(1) end
end

-- Who has it: a colour and a word, or nothing when nobody fights it or the game keeps it to itself.
local function threat(unit)
	local s = call(UnitThreatSituation, "player", unit)
	if readable(s) == nil then
		if s ~= nil or not tank or alone then return end -- hidden, or nothing for us in it
		if readable(call(UnitAffectingCombat, unit)) ~= true then return end
		for i = 1, 4 do -- never touched by the tank, and already on a friend
			local o = readable(call(UnitThreatSituation, "party" .. i, unit))
			if type(o) == "number" and o >= 2 then return RED, "on a friend" end
		end
		return
	end
	if type(s) ~= "number" then return end
	if alone then
		if s >= 2 then return GREEN, "on you" end
		return
	end
	if tank then
		if s < 2 then return RED, "on a friend" end
		local lead = readable(call(UnitThreatLeadSituation, "player", unit)) -- how near the next one is
		if s == 2 or type(lead) == "number" and lead > 0 then return ORANGE, "slipping away" end
		return GREEN, "on you"
	end
	if s >= 2 then return RED, "on you" end
	if s == 1 then return ORANGE, "careful" end
	return GREEN, ""
end
local function colour(unit)
	local d = units[unit]
	if not d then return end
	local c, word
	if ns.db.plates then
		if d.player then c = nil -- the colours of the classes stay
		else
			c, word = threat(unit)
			if not c and not readable(call(UnitIsTapDenied, unit)) and (readable(call(UnitReaction, unit, "player")) or 4) <= 3 then c = CALM end -- so that red means something
		end
	end
	if c then d.paint:SetVertexColor(c[1], c[2], c[3]) end
	d.paint:SetShown(c and true or false)
	d.word:SetText(ns.db.words and word and not (NamePlateSetupOptions and NamePlateSetupOptions.unitNameAnchorStyle == INSIDE) and word or "")
	local r = c and c ~= CALM and c or PLAIN
	d.ring:SetVertexColor(r[1], r[2], r[3])
end
local function face(unit)
	local d = units[unit]
	if not d then return end
	local show = ns.db.faces
	if show and ns.db.faceTarget then
		local same = call(UnitIsUnit, unit, "target")
		if readable(same) == nil then -- hidden in some places: then by the plate itself
			local get = C_NamePlate.GetNamePlateForUnit
			same = call(get, "target") ~= nil and call(get, "target") == call(get, unit)
		end
		show = same
	end
	d:SetShown(show and true or false)
	local kind = ns.db.marks and readable(call(UnitClassification, unit)) or "normal"
	local elite, rare = kind == "elite" or kind == "rareelite" or kind == "worldboss", kind == "rare" or kind == "rareelite"
	local m = rare and SILVER or GOLD
	d.crown:SetShown(elite)
	d.crown:SetVertexColor(m[1], m[2], m[3])
	d.star:SetShown(rare)
	if d.class then d.class:SetAlpha(show and ns.db.marks and 0 or 1) end -- the game's own small mark lies under the face
	if show then call(SetPortraitTexture, d.face, unit) end
end
local function add(unit)
	local plate = call(C_NamePlate.GetNamePlateForUnit, unit)
	local u = type(plate) == "table" and plate.UnitFrame
	if not u or u.IsForbidden and u:IsForbidden() then return end
	local bar = u.HealthBarsContainer and u.HealthBarsContainer.healthBar or u.healthBar
	if not bar then return end
	strip(dressed[bar])
	if readable(call(UnitCanAttack, "player", unit)) ~= true then return end
	local d = dress(bar)
	d.class = u.ClassificationFrame
	d.player = readable(call(UnitIsPlayer, unit)) == true
	units[unit] = d
	colour(unit)
	face(unit)
end
local function remove(unit)
	strip(units[unit])
	units[unit] = nil
end

local function role()
	local form = readable(call(GetShapeshiftFormID))
	tank = form == BEAR or form == DIRE or form == DEFENSIVE
	grouped = readable(call(IsInGroup)) == true
	alone = not grouped and readable(call(UnitExists, "pet")) ~= true
end
local dirty, waiting = {}, false
local function work()
	waiting = false
	for unit in pairs(dirty) do dirty[unit] = nil; colour(unit) end
end
local function later(unit) -- many at once in a big fight: each plate at most ten times a second
	if unit then if not units[unit] then return end dirty[unit] = true else for u in pairs(units) do dirty[u] = true end end
	if not waiting and next(dirty) then waiting = true; C_Timer.After(0.1, work) end
end

local f = CreateFrame("Frame")
local EVENTS = { "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_THREAT_LIST_UPDATE", "UNIT_PORTRAIT_UPDATE", "UNIT_CLASSIFICATION_CHANGED", "UNIT_FACTION", "PLAYER_TARGET_CHANGED",
	"UPDATE_SHAPESHIFT_FORM", "GROUP_ROSTER_UPDATE", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }
f:SetScript("OnEvent", function(_, e, unit)
	if e == "UNIT_THREAT_LIST_UPDATE" or e == "UNIT_THREAT_SITUATION_UPDATE" then return later(e == "UNIT_THREAT_LIST_UPDATE" and unit or nil)
	elseif e == "NAME_PLATE_UNIT_ADDED" then return add(unit)
	elseif e == "NAME_PLATE_UNIT_REMOVED" then return remove(unit)
	elseif e == "UNIT_PORTRAIT_UPDATE" or e == "UNIT_CLASSIFICATION_CHANGED" then if units[unit] then face(unit) end return
	elseif e == "UNIT_FACTION" then if unit == "player" then return later() elseif units[unit] or type(unit) == "string" and unit:find("^nameplate") then remove(unit); return add(unit) end return
	elseif e == "PLAYER_TARGET_CHANGED" then if ns.db.faces and ns.db.faceTarget then for u in pairs(units) do face(u) end end return end
	role()
	later()
end)
local on
function ns.StartPlates() role() end
function ns.Plates() -- after a change in the options
	local want = (ns.db.plates or ns.db.faces) and C_NamePlate and C_NamePlate.GetNamePlateForUnit and true or false
	if want ~= (on or false) then
		on = want
		for _, e in ipairs(EVENTS) do if want then pcall(f.RegisterEvent, f, e) else pcall(f.UnregisterEvent, f, e) end end
		if want then pcall(f.RegisterUnitEvent, f, "UNIT_THREAT_SITUATION_UPDATE", "player"); pcall(f.RegisterUnitEvent, f, "UNIT_PET", "player")
		else
			pcall(f.UnregisterEvent, f, "UNIT_THREAT_SITUATION_UPDATE")
			pcall(f.UnregisterEvent, f, "UNIT_PET")
			for u in pairs(units) do remove(u) end
		end
	end
	if not want then return end
	role()
	if next(units) then for u in pairs(units) do colour(u); face(u) end
	else for i = 1, 40 do local u = "nameplate" .. i; if readable(call(UnitExists, u)) then add(u) end end end
end
