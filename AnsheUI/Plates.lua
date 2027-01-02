-- The same file in Threatlight and An'she UI. Where both are, Threatlight does it.
-- The game's own plates of enemies, dressed: the colour of the threat, a face, and a mark for elite and rare.
-- Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame
local readable, call = ns.readable, ns.call
local GREEN, ORANGE, RED, CALM, PURPLE, BLUE = { 0.31, 0.77, 0.42 }, { 0.96, 0.62, 0.16 }, { 1, 0.2, 0.16 }, { 0.5, 0.17, 0.14 }, { 0.75, 0.38, 1 }, { 0.3, 0.6, 0.95 }
local WHITE = { 1, 1, 1 }
local GOLD, SILVER, PLAIN = { 1, 0.8, 0.3 }, { 0.82, 0.88, 0.96 }, { 0.66, 0.53, 0.28 }
local FACE, NEAR = 30, 5 -- the size of a face, and its distance from the bar
local BEAR, DIRE, DEFENSIVE = 5, 8, 18
local dressed = setmetatable({}, { __mode = "k" }) -- by the game's health bar, as the game uses those again and again
local units = {} -- what is on the screen
local tank, grouped, alone = false, false, true

ns.QUEST = "Interface\\GossipFrame\\AvailableQuestIcon"
function ns.ForQuest(unit) -- the game itself knows whether a quest in the log asks for it
	return ns.db.quest and C_QuestLog and readable(call(C_QuestLog.UnitIsRelatedToActiveQuest, unit)) == true or false
end
-- The game's own letters for plates are drawn sharp at every size; others break up as the plate grows and shrinks.
local FONT = SystemFont_NamePlate_Outlined and "SystemFont_NamePlate_Outlined" or "GameFontHighlightSmallOutline"
local function smooth(t) -- or it goes up and down in whole steps as the plate grows, and looks choppy while one is running
	if t.SetSmoothScaling then pcall(t.SetSmoothScaling, t, true) end
	if t.SetSnapToPixelGrid then pcall(t.SetSnapToPixelGrid, t, false) end
	if t.SetTexelSnappingBias then pcall(t.SetTexelSnappingBias, t, 0) end
end
local function dress(bar)
	local d = dressed[bar]
	if d then return d end
	d = CreateFrame("Frame", nil, bar)
	d:SetSize(FACE, FACE)
	d:SetFrameLevel(bar:GetFrameLevel() or 1)
	local function piece(layer, grow, picture)
		local t = d:CreateTexture(nil, layer)
		t:SetPoint("TOPLEFT", -grow, grow)
		t:SetPoint("BOTTOMRIGHT", grow, -grow)
		if picture then t:SetTexture(ns.PATH .. picture) end
		return t
	end
	d.crown = piece("BACKGROUND", 9, "crown")
	d.crown:SetTexCoord(1, 0, 0, 1) -- its spikes on the outer side
	d.face = piece("BORDER", 0)
	d.ring = piece("ARTWORK", 3, "ring")
	d.star = d:CreateTexture(nil, "OVERLAY")
	d.star:SetSize(18, 18)
	d.star:SetPoint("CENTER", d, "TOPRIGHT", -4, -4)
	d.star:SetTexture(ns.PATH .. "star")
	-- Over the part of the bar that the game has filled: how much that is need not be known.
	local fill = bar:GetStatusBarTexture()
	d.paint = bar:CreateTexture(nil, "ARTWORK", nil, 3) -- surely above the game's own colour, which lies in the same layer
	d.paint:SetAllPoints(fill or bar)
	-- One flat colour: a shaded picture in a bar of a few pixels shimmers as it moves. And the game's own red below is made
	-- invisible while ours lies on it: it shone through along the edge, now and then, and the bar seemed to change its colour.
	d.paint:SetTexture("Interface\\Buttons\\WHITE8X8")
	d.fill = type(fill) == "table" and fill.SetAlpha and fill or nil
	smooth(d.paint)
	if d.fill then smooth(d.fill) end
	d.word = bar:CreateFontString(nil, "OVERLAY", FONT, 2)
	smooth(d.word)
	d.word:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, -4) -- where the cast bar lies over it while something is cast: inside are the numbers
	d.aim = bar:CreateFontString(nil, "OVERLAY", FONT, 2)
	smooth(d.aim)
	d.aim:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -2, -4)
	d.quest = bar:CreateTexture(nil, "OVERLAY", nil, 2)
	d.quest:SetSize(24, 24)
	d.quest:SetPoint("RIGHT", bar, "LEFT", -3, 0)
	d.quest:SetTexture(ns.QUEST)
	d.part = bar:CreateFontString(nil, "OVERLAY", FONT, 2)
	smooth(d.part)
	d.part:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
	d.value = bar:CreateFontString(nil, "OVERLAY", FONT, 2)
	smooth(d.value)
	d.value:SetPoint("RIGHT", d.part, "LEFT", -6, 0)
	-- Elite and rare: a word past the level and an edge round the bar. On the plate itself, so that it is there without the face as well.
	d.rank = bar:CreateFontString(nil, "OVERLAY", FONT, 2)
	smooth(d.rank)
	-- A frame of our own, whole: the game's is round and brown, and looked out from behind ours at the corners and below.
	d.ground = bar:CreateTexture(nil, "BACKGROUND", nil, 2)
	d.ground:SetAllPoints(bar)
	d.ground:SetTexture("Interface\\Buttons\\WHITE8X8")
	d.ground:SetVertexColor(0.06, 0.05, 0.05, 0.85)
	d.ground:Hide()
	d.edge = {}
	for i, at in ipairs({ { "TOPLEFT", -2, 2, "TOPRIGHT", 2, 0 }, { "BOTTOMLEFT", -2, -2, "BOTTOMRIGHT", 2, 0 }, { "TOPLEFT", -2, 2, "BOTTOMLEFT", 0, -2 }, { "TOPRIGHT", 2, 2, "BOTTOMRIGHT", 0, -2 } }) do
		local t = bar:CreateTexture(nil, "OVERLAY", nil, 1)
		t:SetPoint(i == 2 and "BOTTOMLEFT" or i == 4 and "TOPRIGHT" or "TOPLEFT", bar, at[1], at[2], at[3])
		t:SetPoint(i == 2 and "TOPRIGHT" or i == 4 and "BOTTOMLEFT" or "BOTTOMRIGHT", bar, at[4], at[5], at[6])
		t:SetTexture("Interface\\Buttons\\WHITE8X8")
		t:Hide()
		d.edge[i] = t
	end
	dressed[bar] = d
	return d
end
-- While the enemy casts, the name of the spell stands where our words are: they make room until it is over.
local function room(d, casting)
	d.word:SetAlpha(casting and 0 or 1)
	d.aim:SetAlpha(casting and 0 or 1)
end
local function watch(d, cast)
	if d.cast or type(cast) ~= "table" or not cast.HookScript then return end
	d.cast = cast
	call(cast.HookScript, cast, "OnShow", function() room(d, true) end)
	call(cast.HookScript, cast, "OnHide", function() room(d, false) end)
end
local function strip(d)
	if not d then return end
	d:Hide()
	d.paint:Hide()
	if d.fill then d.fill:SetAlpha(1) end
	d.quest:Hide()
	d.word:SetText("")
	d.aim:SetText("")
	d.rank:SetText("")
	for _, t in ipairs(d.edge) do t:Hide() end
	d.ground:Hide()
	for _, t in ipairs(d.theirs or {}) do t:SetAlpha(1) end
	d.part:SetText("")
	d.value:SetText("")
	if d.class then d.class:SetAlpha(1) end
end

-- Is this friend a tank? By the role; without roles only what is certain: a bear has rage, and nobody in cloth is one. nil: not known.
local CLOTH, RAGE = { PRIEST = true, MAGE = true, WARLOCK = true }, 1
local function tanks(u)
	local r = readable(call(UnitGroupRolesAssigned, u))
	if r == "TANK" then return true elseif r == "HEALER" or r == "DAMAGER" then return false end
	local ok, _, class = pcall(UnitClass, u)
	class = ok and readable(class)
	if class == "DRUID" then return readable(call(UnitPowerType, u)) == RAGE end
	if class and CLOTH[class] then return false end
end
local function has(u, unit)
	local s = readable(call(UnitThreatSituation, u, unit))
	return type(s) == "number" and s >= 2
end
local function holder(d, unit) -- which friend it is on: most often the same as the last time
	if d.on and has(d.on, unit) then return d.on end
	d.on = nil
	local raid = readable(call(IsInRaid)) == true
	for i = 1, raid and (readable(call(GetNumGroupMembers)) or 40) or 4 do
		local u = (raid and "raid" or "party") .. i
		if has(u, unit) then d.on = u; return u end
	end
end

-- Who has it: a colour and a word, or nothing when nobody fights it or the game keeps it to itself.
local function threat(d, unit)
	d.safe = nil -- it is on a tank: nobody has to read whose name that is
	local s = call(UnitThreatSituation, "player", unit)
	if type(s) ~= "nil" and readable(s) == nil then return end -- hidden
	if alone then
		if s and s >= 2 then return GREEN, "on you" end
		return
	end
	if not s and readable(call(UnitAffectingCombat, unit)) ~= true then return end
	if tank and s and s >= 2 then
		local lead = readable(call(UnitThreatLeadSituation, "player", unit)) -- how near the next one is
		if s == 2 or type(lead) == "number" and lead > 0 then return ORANGE, "slipping away" end
		return GREEN, "on you"
	end
	if s and s >= 2 then return RED, "on you" end
	local u = holder(d, unit)
	local t
	if u then t = tanks(u) end
	d.safe = t
	if tank then
		if t then return BLUE, "on another tank" end
		if s or u then return RED, "on a friend" end
		return
	end
	if t == false then return PURPLE, "on a friend" end
	if s == 1 then return ORANGE, "careful" end
	if s or u then return GREEN, "" end
end
-- Before a fight: gold is for a quest; else dark red attacks, sand leaves you alone. For a quest the ring and a word tell which of the two it is.
local QUEST, ENEMY, NEUTRAL = { 1, 0.82, 0.08 }, { 0.95, 0.3, 0.25 }, { 0.66, 0.6, 0.44 }
local function mood(unit, quest)
	if readable(call(UnitIsTapDenied, unit)) then return end
	local foe = (readable(call(UnitReaction, unit, "player")) or 4) <= 3
	if quest then return QUEST, foe and "enemy" or "neutral", foe and ENEMY or NEUTRAL end
	return foe and CALM or NEUTRAL
end
function ns.Mood(unit) return mood(unit, ns.ForQuest(unit)) end
local function percent(unit)
	local ok, a, b, c = pcall(UnitDetailedThreatSituation or tostring, "player", unit)
	if ok and UnitDetailedThreatSituation then return a, b, c end
end
-- Whom it looks at, when that is not the player, a tank or itself (a healer). Alone there is nobody else.
local function aim(unit)
	local d = units[unit]
	if not d then return end
	local who = unit .. "target"
	local show = ns.db.aim and not alone and not d.player and not d.safe and readable(call(UnitAffectingCombat, unit)) ~= false and readable(call(UnitIsUnit, who, "player")) ~= true and readable(call(UnitIsUnit, who, unit)) ~= true
	local name = show and call(UnitName, who)
	if type(name) == "string" or show and name ~= nil and readable(name) == nil then d.aim:SetText(name) else d.aim:SetText("") end
end
local function colour(unit)
	local d = units[unit]
	if not d then return end
	local c, word, ring
	if ns.db.plates and not d.player then -- the colours of the classes stay
		c, word = threat(d, unit)
		ring = c
		if not c then c, word, ring = mood(unit, d.wanted) end
	end
	local calm = c == GREEN and word == "on you" -- all is well: the green says it, and words for everybody are a mess in a crowd
	if calm then word = "" end
	if c then d.paint:SetVertexColor(c[1] * 0.85, c[2] * 0.85, c[3] * 0.85) end
	d.paint:SetShown(c and true or false)
	if d.fill then d.fill:SetAlpha(c and 0 or 1) end
	local said = ns.db.words and word or ""
	local part = ns.db.percent and not calm and not d.player and c and word and select(3, percent(unit)) -- may be hidden: only handed on
	if type(part) == "number" and (readable(part) == nil or readable(part) > 0) then d.word:SetFormattedText("%s %.0f%%", ns.T(said), part) else d.word:SetText(said) end
	ring = ring or PLAIN
	local w = ring == PLAIN and WHITE or ring
	d.word:SetTextColor(w[1], w[2], w[3])
	d.ring:SetVertexColor(ring[1], ring[2], ring[3])
end
-- The game's own marks (a star, a skull) stand where our quest sign is: above the name instead. The game puts them back now and then.
local function above(u)
	local m, name = u.RaidTargetFrame, u.name
	if not (m and name and m.SetPoint) or u.IsShowOnlyName and readable(call(u.IsShowOnlyName, u)) == true then return end
	m:ClearAllPoints()
	m:SetPoint("BOTTOM", name, "TOP", 0, 2)
end
local lifted, ours = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function lift(u)
	ours[u] = true
	call(above, u)
	if lifted[u] or not (hooksecurefunc and u.UpdateAnchors) then return end
	lifted[u] = true
	call(hooksecurefunc, u, "UpdateAnchors", function(self) if ours[self] then call(above, self) end end)
end
local function quest(unit)
	local d = units[unit]
	if not d then return end
	d.wanted = not d.player and ns.ForQuest(unit)
	d.quest:SetShown(d.wanted)
end
-- The game can write the health itself (its own setting for plates): then it is not written twice.
local theirs
local function ask()
	local I, get = Enum and Enum.NamePlateInfoDisplay, C_CVar and C_CVar.GetCVarBitfield
	theirs = I and (readable(call(get, "nameplateInfoDisplay", I.CurrentHealthPercent)) == true or readable(call(get, "nameplateInfoDisplay", I.CurrentHealthValue)) == true) or false
end
local function health(unit) -- the numbers are hidden: they are only handed on
	local d = units[unit]
	if not d then return end
	local show = ns.db.health and not theirs
	local part = show and call(UnitHealthPercent, unit, true, CurveConstants and CurveConstants.ScaleTo100)
	local now = show and call(UnitHealth, unit)
	if type(part) == "number" then d.part:SetFormattedText("%.0f%%", part) else d.part:SetText("") end
	if type(now) == "number" then d.value:SetText(now) else d.value:SetText("") end
end
local function aimed(unit) -- whether it is the player's target
	local same = readable(call(UnitIsUnit, unit, "target"))
	if same == nil then -- hidden in some places: then by the plate itself
		local get = C_NamePlate.GetNamePlateForUnit
		same = call(get, "target") ~= nil and call(get, "target") == call(get, unit)
	end
	return same and true or false
end
local DARK = { 0.05, 0.04, 0.04 }
local function frame(unit) -- white round the target, gold and silver for elite and rare, dark for the others
	local d = units[unit]
	if not d then return end
	local own = ns.db.plates and true or false
	local c = aimed(unit) and WHITE or d.metal or DARK
	for _, t in ipairs(d.edge) do t:SetVertexColor(c[1], c[2], c[3]); t:SetShown(own) end
	d.ground:SetShown(own)
	for _, t in ipairs(d.theirs) do t:SetAlpha(own and 0 or 1) end
end
local function face(unit)
	local d = units[unit]
	if not d then return end
	local show = ns.db.faces
	if show and ns.db.faceTarget then show = aimed(unit) end
	d:SetShown(show and true or false)
	local kind = ns.db.marks and readable(call(UnitClassification, unit)) or "normal"
	local elite, rare = kind == "elite" or kind == "rareelite" or kind == "worldboss", kind == "rare" or kind == "rareelite"
	local m = rare and SILVER or GOLD
	d.quest:SetPoint("RIGHT", d.quest:GetParent(), "LEFT", (elite or rare) and -7 or -3, 0)
	d.crown:SetShown(elite)
	d.crown:SetVertexColor(m[1], m[2], m[3])
	d.star:SetShown(rare)
	d.rank:SetText(show and "" or ns.T(kind == "worldboss" and "BOSS" or elite and rare and "RARE ELITE" or elite and "ELITE" or rare and "RARE" or ""))
	d.rank:SetTextColor(m[1], m[2], m[3])
	d.metal = (elite or rare) and m or nil
	frame(unit)
	if d.class then d.class:SetAlpha(ns.db.marks and (show or elite or rare) and 0 or 1) end -- the game's own small mark: ours is there
	if show then call(SetPortraitTexture, d.face, unit) end
end
local dirty, waiting = {}, false
local function work()
	waiting = false
	for unit in pairs(dirty) do dirty[unit] = nil; colour(unit); aim(unit) end
end
local function later(unit) -- many at once in a big fight: each plate at most ten times a second
	if unit then if not units[unit] then return end dirty[unit] = true else for u in pairs(units) do dirty[u] = true end end
	if not waiting and next(dirty) then waiting = true; C_Timer.After(0.1, work) end
end

local function add(unit)
	local plate = call(C_NamePlate.GetNamePlateForUnit, unit)
	local u = type(plate) == "table" and plate.UnitFrame
	if not u or u.IsForbidden and u:IsForbidden() then return end
	local bar = u.HealthBarsContainer and u.HealthBarsContainer.healthBar or u.healthBar
	if not bar then return end
	strip(dressed[bar])
	ours[u] = nil
	-- The number of the level jumps about in its box: the only text of the plate that the game forgot to set smooth.
	local number = u.PlayerLevelDiffFrame and u.PlayerLevelDiffFrame.playerLevelDiffText
	if number and number.SetSmoothScaling then call(number.SetSmoothScaling, number, true) end
	if readable(call(UnitCanAttack, "player", unit)) ~= true then return end
	local d = dress(bar)
	if ns.db.quest then lift(u) end
	d.class = u.ClassificationFrame
	d.theirs = {}
	for _, t in ipairs({ bar.bgTexture or false, bar.selectedBorder or false, u.PlayerLevelDiffFrame and u.PlayerLevelDiffFrame.selectedBorder or false }) do
		if type(t) == "table" and t.SetAlpha then d.theirs[#d.theirs + 1] = t end
	end
	-- On the right, past the level: the left is taken by the game's raid marks and the quest signs and numbers of other addons.
	local level = u.PlayerLevelDiffFrame
	d:ClearAllPoints()
	if level and readable(call(level.IsShown, level)) then d:SetPoint("LEFT", level, "RIGHT", NEAR, 0) else d:SetPoint("LEFT", bar, "RIGHT", NEAR, 0) end
	d.rank:ClearAllPoints()
	if level and readable(call(level.IsShown, level)) then d.rank:SetPoint("LEFT", level, "RIGHT", 6, 0) else d.rank:SetPoint("LEFT", bar, "RIGHT", 7, 0) end
	d.player = readable(call(UnitIsPlayer, unit)) == true
	d.on = nil
	local cast = u.CastBarsContainer and u.CastBarsContainer.castBar or u.castBar
	watch(d, cast)
	room(d, type(cast) == "table" and readable(call(cast.IsShown, cast)) == true)
	units[unit] = d
	quest(unit)
	colour(unit)
	health(unit)
	face(unit)
	later(unit) -- once more in a moment: the game may not know everything about it yet
end
local function remove(unit)
	strip(units[unit])
	units[unit] = nil
end

local function role()
	local form = readable(call(GetShapeshiftFormID))
	local class = select(2, UnitClass("player"))
	if ns.db.tank == "always" then tank = true
	elseif ns.db.tank == "never" then tank = false
	elseif class == "DRUID" or class == "WARRIOR" then tank = form == BEAR or form == DIRE or form == DEFENSIVE
	else tank = readable(call(UnitGroupRolesAssigned, "player")) == "TANK" end
	grouped = readable(call(IsInGroup)) == true
	alone = not grouped and readable(call(UnitExists, "pet")) ~= true
end
local cache = {}
function ns.Threat(unit) -- for the bar of the target
	role()
	cache.on = nil
	return threat(cache, unit)
end
local f = CreateFrame("Frame")
local EVENTS = { "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_TARGET", "CVAR_UPDATE", "UNIT_THREAT_LIST_UPDATE", "UNIT_PORTRAIT_UPDATE", "UNIT_CLASSIFICATION_CHANGED", "UNIT_FACTION", "PLAYER_TARGET_CHANGED",
	"UPDATE_SHAPESHIFT_FORM", "GROUP_ROSTER_UPDATE", "QUEST_LOG_UPDATE", "PLAYER_ROLES_ASSIGNED", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }
f:SetScript("OnEvent", function(_, e, unit)
	if e == "UNIT_HEALTH" or e == "UNIT_MAXHEALTH" then return health(unit)
	elseif e == "UNIT_TARGET" then return aim(unit)
	elseif e == "CVAR_UPDATE" then
		if unit == "nameplateInfoDisplay" then ask(); for u in pairs(units) do health(u) end end
		return
	elseif e == "UNIT_THREAT_LIST_UPDATE" or e == "UNIT_THREAT_SITUATION_UPDATE" then return later(e == "UNIT_THREAT_LIST_UPDATE" and unit or nil)
	elseif e == "NAME_PLATE_UNIT_ADDED" then return add(unit)
	elseif e == "NAME_PLATE_UNIT_REMOVED" then return remove(unit)
	elseif e == "UNIT_PORTRAIT_UPDATE" or e == "UNIT_CLASSIFICATION_CHANGED" then if units[unit] then face(unit) end return
	elseif e == "UNIT_FACTION" then if unit == "player" then return later() elseif units[unit] or type(unit) == "string" and unit:find("^nameplate") then remove(unit); return add(unit) end return
	elseif e == "PLAYER_TARGET_CHANGED" then for u in pairs(units) do if ns.db.faces and ns.db.faceTarget then face(u) else frame(u) end end return end
	if e == "QUEST_LOG_UPDATE" then -- it comes many at a time
		if not f.quests then
			f.quests = true
			C_Timer.After(0.5, function() f.quests = nil; for u in pairs(units) do quest(u); colour(u) end end)
		end
		return
	end
	if e == "GROUP_ROSTER_UPDATE" then for _, d in pairs(units) do d.on = nil end end
	role()
	later()
end)
-- From how far plates are seen is the game's own setting. Where it takes a higher number, it gets one; the old one is kept for when this is turned off.
local DIST = "nameplateMaxDistance"
local function distance() return C_CVar and tonumber(readable(call(C_CVar.GetCVar, DIST))) end
local function far()
	if InCombatLockdown() then return end
	local now = distance()
	if not now then return end
	if ns.db.far and not (ns.Resting and ns.Resting()) then
		if now >= 60 or ns.db.farTried then return end
		ns.db.farTried, ns.db.farOld = true, now
		for _, yards in ipairs({ 60, 41 }) do
			if yards > now then call(C_CVar.SetCVar, DIST, yards) end
			if (distance() or 0) > now then return end
		end
	elseif ns.db.farTried then
		if ns.db.farOld then call(C_CVar.SetCVar, DIST, ns.db.farOld) end
		ns.db.farTried, ns.db.farOld = nil, nil
	end
end
function ns.Tanking() role(); return tank end
function ns.Distance() local d = distance(); return d and math.floor(d * 0.9144 + 0.5) end -- in metres
local on
function ns.StartPlates() role() end
function ns.Plates() -- after a change in the options
	far()
	local rest = ns.Resting and ns.Resting() -- turned off as a whole, or another one of ours does it
	local want = not rest and (ns.db.plates or ns.db.faces or ns.db.quest or ns.db.health) and C_NamePlate and C_NamePlate.GetNamePlateForUnit and true or false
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
	ask()
	if next(units) then for u in pairs(units) do quest(u); colour(u); aim(u); health(u); face(u) end
	else for i = 1, 40 do local u = "nameplate" .. i; if readable(call(UnitExists, u)) then add(u) end end end
end
