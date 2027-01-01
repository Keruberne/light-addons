-- The player's own bar and the target's, on both sides below the character, in the place of the game's own frames.
-- Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame
local readable, call = ns.readable, ns.call
local GREEN, YELLOW, ORANGE, RED, GREY = { 0.3, 0.72, 0.28 }, { 0.93, 0.78, 0.2 }, { 0.95, 0.5, 0.12 }, { 0.86, 0.2, 0.16 }, { 0.55, 0.55, 0.55 }
local GOLD, SILVER, BRONZE = { 1, 0.8, 0.3 }, { 0.82, 0.88, 0.96 }, { 0.66, 0.53, 0.28 }
local WIDTH, FACE, SIDE, DOWN = 310, 66, 160, 0.21 -- a bar with its face; how far from the middle; how far down, as a part of the screen
local MANA, POWER = 0, { [0] = { 0.25, 0.48, 0.95 }, [1] = { 0.85, 0.24, 0.18 }, [2] = { 1, 0.55, 0.25 }, [3] = { 0.95, 0.8, 0.22 } }
local EASE = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut
local PATH = ns.PATH
local function there(v) return type(v) ~= "nil" end -- a hidden value may not even be asked whether it is nil
local bars, movers = {}, {}
local druid

local function text(f, font, size)
	local t = f:CreateFontString(nil, "OVERLAY", font)
	if size and t.SetFontHeight then t:SetFontHeight(size) end
	return t
end
local function strip(parent, height)
	local b = CreateFrame("StatusBar", nil, parent)
	b:SetHeight(height)
	b:SetStatusBarTexture(PATH .. "bar")
	local edge = b:CreateTexture(nil, "BACKGROUND", nil, -2)
	edge:SetPoint("TOPLEFT", -1, 1)
	edge:SetPoint("BOTTOMRIGHT", 1, -1)
	edge:SetColorTexture(0.36, 0.3, 0.2)
	local dark = b:CreateTexture(nil, "BACKGROUND", nil, -1)
	dark:SetAllPoints()
	dark:SetColorTexture(0.045, 0.04, 0.035)
	return b
end
local function under(b, a, flip, gap) -- b lies below a
	b:SetPoint("TOPLEFT", a, "BOTTOMLEFT", 0, -gap)
	b:SetPoint("TOPRIGHT", a, "BOTTOMRIGHT", 0, -gap)
end

---------------------------------------------------------------- icons of what lasts on the target
-- In a fight the game tells addons nothing about these any more. It fills a container of its own instead: here is only said what goes in and how it looks.
local function row(f, size, most, point, up)
	local ok, r = pcall(CreateFrame, "AuraContainer", nil, f, "CustomAuraContainerTemplate")
	if not ok or type(r) ~= "table" then return end
	local function dress(b)
		b:SetSize(size, size)
		local edge = b:CreateTexture(nil, "BACKGROUND")
		edge:SetPoint("TOPLEFT", -1, 1)
		edge:SetPoint("BOTTOMRIGHT", 1, -1)
		edge:SetColorTexture(0.36, 0.3, 0.2)
		local pic = b:CreateTexture(nil, "ARTWORK")
		pic:SetAllPoints()
		pic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		b:SetIcon(pic)
		local wheel = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
		wheel:SetAllPoints()
		wheel:SetHideCountdownNumbers(true)
		wheel:SetReverse(true)
		b:SetDurationCooldown(wheel)
		local top = CreateFrame("Frame", nil, b)
		top:SetAllPoints()
		top:SetFrameLevel((wheel:GetFrameLevel() or 1) + 2)
		b:SetDurationText(text(top, "GameFontHighlightSmallOutline"))
		local t = b:GetDurationText()
		if t then t:SetPoint("CENTER") end
	end
	local done = pcall(function()
		r:SetSize(size, size)
		r:SetFlowLayoutAnchorPoint(point)
		r:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Left, up and AnchorUtil.FlowDirection.Up or AnchorUtil.FlowDirection.Down)
		r:AddAuraGroup("all", "HARMFUL|PLAYER", { maxFrameCount = most, initializeFrame = dress, layout = { elementSpacing = 4 } })
		r:SetUnit("target")
	end)
	return done and r or nil
end
local function fill(r, filter)
	if not r then return end
	pcall(r.SetAuraGroupFilterString, r, "all", filter)
	pcall(r.UpdateAllAuras, r) -- it does not notice by itself that the target is another one
end

---------------------------------------------------------------- a bar
local function build(unit, flip)
	local f = CreateFrame("Button", unit == "player" and "AnsheUIPlayer" or "AnsheUITarget", UIParent, "SecureUnitButtonTemplate")
	f:SetSize(WIDTH, FACE)
	f:SetFrameStrata("LOW")
	f:SetAttribute("unit", unit)
	f:SetAttribute("*type1", "target")
	f:SetAttribute("*type2", "togglemenu")
	f:RegisterForClicks("AnyUp")
	f.unit, f.flip = unit, flip
	local near, far, out = flip and "RIGHT" or "LEFT", flip and "LEFT" or "RIGHT", flip and -1 or 1
	local face = CreateFrame("Frame", nil, f)
	face:SetSize(FACE, FACE)
	face:SetPoint(near)
	local function piece(layer, grow, picture)
		local t = face:CreateTexture(nil, layer)
		t:SetPoint("TOPLEFT", -grow, grow)
		t:SetPoint("BOTTOMRIGHT", grow, -grow)
		if picture then t:SetTexture(PATH .. picture) end
		return t
	end
	f.crown = piece("BACKGROUND", FACE * 0.27, "crown")
	f.face = piece("BORDER", 0)
	f.ring = piece("ARTWORK", FACE * 0.08, "ring")
	f.ring:SetVertexColor(BRONZE[1], BRONZE[2], BRONZE[3])
	f.star = face:CreateTexture(nil, "OVERLAY")
	f.star:SetSize(30, 30)
	f.star:SetPoint("CENTER", face, "TOPLEFT", 10, -10)
	f.star:SetTexture(PATH .. "star")
	f.mark = face:CreateTexture(nil, "OVERLAY", nil, 2)
	f.mark:SetSize(26, 26)
	f.mark:SetPoint("CENTER", face, "TOP", 0, 2)
	f.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
	if flip then f.crown:SetTexCoord(1, 0, 0, 1) end -- its spikes on the outer side
	f.crown:Hide(); f.star:Hide(); f.mark:Hide()
	f.quest = face:CreateTexture(nil, "OVERLAY", nil, 2)
	f.quest:SetSize(26, 26)
	f.quest:SetPoint("CENTER", face, flip and "BOTTOMRIGHT" or "BOTTOMLEFT", flip and -8 or 8, 10)
	f.quest:SetTexture(ns.QUEST)
	f.quest:Hide()

	local space = FACE + 10
	f.name = text(f, "GameFontHighlight", 14)
	f.name:SetPoint("TOP" .. near, out * space, 0)
	f.name:SetWidth(WIDTH - space - 76)
	f.name:SetWordWrap(false)
	f.name:SetJustifyH(near)
	f.word = text(f, "GameFontHighlightSmall", 12)
	f.word:SetPoint("TOP" .. far, 0, -1)
	f.health = strip(f, 26)
	f.health:SetPoint("TOP" .. near, out * space, -18)
	f.health:SetPoint("TOP" .. far, 0, -18)
	f.power = strip(f, 13)
	under(f.power, f.health, flip, 3)
	local over = CreateFrame("Frame", nil, f) -- the numbers, above both
	over:SetAllPoints()
	over:SetFrameLevel((f.health:GetFrameLevel() or 1) + 3)
	f.part = text(over, "GameFontHighlight", 14)
	f.part:SetPoint("LEFT", f.health, "LEFT", 8, 0)
	f.value = text(over, "GameFontHighlight", 14)
	f.value:SetPoint("RIGHT", f.health, "RIGHT", -8, 0)
	f.amount = text(over, "GameFontHighlightSmall", 11)
	f.amount:SetPoint("RIGHT", f.power, "RIGHT", -8, 0)
	if unit == "player" then
		f.mana = strip(f, 5) -- a druid's mana while in another form
		under(f.mana, f.power, flip, 3)
		f.mana:SetStatusBarColor(0.25, 0.48, 0.95)
		f.mana:Hide()
	else
		f.cast = strip(f, 15)
		under(f.cast, f.power, flip, 3)
		f.cast:SetStatusBarColor(0.9, 0.66, 0.2)
		f.cast.name = text(f.cast, "GameFontHighlightSmall", 11)
		f.cast.name:SetPoint("LEFT", 8, 0)
		f.cast:Hide()
		f.on = text(over, "GameFontHighlightSmall", 11) -- whom it looks at
		f.on:SetPoint("LEFT", f.power, "LEFT", 8, 0)
		f.bad = row(f, 28, 8, "BOTTOMRIGHT", true)
		if f.bad then f.bad:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -space, 8) end
		f.good = row(f, 20, 8, "TOPRIGHT")
		if f.good then f.good:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", -space, -18) end
	end
	f:SetScript("OnEnter", function(self)
		if not GameTooltip or not GameTooltip_SetDefaultAnchor then return end
		GameTooltip_SetDefaultAnchor(GameTooltip, self)
		if pcall(GameTooltip.SetUnit, GameTooltip, unit) then GameTooltip:Show() end
	end)
	f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
	bars[unit] = f
	return f
end

---------------------------------------------------------------- what they show; nearly all of it may be hidden, so it is only handed on
local curve
local function steps() -- green, orange below a half (yellow is the energy), red when it gets dangerous: the game itself looks the colour up
	if curve ~= nil then return curve or nil end
	curve = false
	pcall(function()
		local c = C_CurveUtil.CreateColorCurve()
		c:AddPoint(0, CreateColor(RED[1], RED[2], RED[3]))
		c:AddPoint(0.2, CreateColor(RED[1], RED[2], RED[3]))
		c:AddPoint(0.35, CreateColor(ORANGE[1], ORANGE[2], ORANGE[3]))
		c:AddPoint(0.5, CreateColor(GREEN[1], GREEN[2], GREEN[3]))
		c:AddPoint(1, CreateColor(GREEN[1], GREEN[2], GREEN[3]))
		curve = c
	end)
	return curve or nil
end
local function health(f)
	local u = f.unit
	local now, most = call(UnitHealth, u), call(UnitHealthMax, u)
	if type(now) == "number" and type(most) == "number" then
		f.health:SetMinMaxValues(0, most)
		if f.fresh or not EASE then f.health:SetValue(now) else f.health:SetValue(now, EASE) end -- a new target does not glide
		f.value:SetText(now)
	end
	local part = call(UnitHealthPercent, u, true, CurveConstants and CurveConstants.ScaleTo100)
	if type(part) == "number" then f.part:SetFormattedText("%.0f%%", part) else f.part:SetText("") end
	if f.steps then
		local c = steps() and call(UnitHealthPercent, u, true, curve)
		if not (type(c) == "table" and pcall(function() f.health:GetStatusBarTexture():SetVertexColor(c:GetRGB()) end)) then f.health:SetStatusBarColor(GREEN[1], GREEN[2], GREEN[3]) end
	end
end
local function put(b, unit, kind)
	local now, most = call(UnitPower, unit, kind), call(UnitPowerMax, unit, kind)
	if type(now) ~= "number" or type(most) ~= "number" then return end
	b:SetMinMaxValues(0, most)
	if EASE then b:SetValue(now, EASE) else b:SetValue(now) end
	return true, now
end
local function power(f)
	local ok, now = put(f.power, f.unit)
	if ok and not f.quiet then f.amount:SetText(now) else f.amount:SetText("") end
	if f.mana and f.mana.on then put(f.mana, "player", MANA) end
end
local function powerKind(f)
	local kind = readable(call(UnitPowerType, f.unit)) or 0
	local c = POWER[kind] or POWER[0]
	f.power:SetStatusBarColor(c[1], c[2], c[3])
	if f.mana then
		f.mana.on = druid and kind ~= MANA
		f.mana:SetShown(f.mana.on)
	end
	if f.unit == "target" then -- most beasts have none
		f.quiet = (readable(call(UnitPowerMax, "target")) or 0) <= 0 -- none, or hidden: then no number either
	end
	power(f)
end
local function tone(f) -- the colour of the target's health, and who has it
	local u = f.unit
	local c, word
	f.steps = false
	if u == "player" then f.steps = true
	elseif readable(call(UnitIsPlayer, u)) then
		local ok, _, class = pcall(UnitClass, u)
		class = ok and readable(class)
		local k = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
		c = k and { k.r, k.g, k.b } or GREEN
	elseif readable(call(UnitCanAttack, "player", u)) then
		if ns.Threat and ns.db.plates then c, word = ns.Threat(u) end
		if not c then
			if readable(call(UnitIsTapDenied, u)) then c = GREY
			else c = (readable(call(UnitReaction, u, "player")) or 4) <= 3 and RED or YELLOW end
		end
	else f.steps = true end
	if c then f.health:SetStatusBarColor(c[1], c[2], c[3]) end
	local r = word and word ~= "" and c or BRONZE
	f.ring:SetVertexColor(r[1], r[2], r[3])
	f.word:SetText(ns.db.words and word or "")
	f.word:SetTextColor(r[1], r[2], r[3])
end
local function portrait(f) call(SetPortraitTexture, f.face, f.unit) end
local function who(f)
	local u = f.unit
	local name, level = call(UnitName, u), readable(call(UnitLevel, u)) or 0
	if not there(name) then name = "" end
	f.name:SetFormattedText(level > 0 and "%s |cffffd100%d|r" or "%s |cffff4030??|r", name, level)
	if u == "target" then
		local kind = ns.db.marks and readable(call(UnitClassification, u)) or "normal"
		local elite, rare = kind == "elite" or kind == "rareelite" or kind == "worldboss", kind == "rare" or kind == "rareelite"
		local m = rare and SILVER or GOLD
		f.crown:SetShown(elite)
		f.crown:SetVertexColor(m[1], m[2], m[3])
		f.star:SetShown(rare)
		f.quest:SetShown(ns.ForQuest(u))
	end
	local index = call(GetRaidTargetIndex, u)
	f.mark:SetShown(there(index) and pcall(f.mark.SetSpriteSheetCell, f.mark, index, 4, 4) or false)
end
local function looks(f) -- whom the target looks at
	local seen = readable(call(UnitExists, "targettarget"))
	local name = call(UnitName, "targettarget")
	if seen and there(name) then f.on:SetFormattedText("> %s", name) else f.on:SetText("") end
end
local function casting(f)
	local u, ok = f.unit, false
	local name, clock, way = call(UnitCastingInfo, u), nil, 0
	if there(name) then clock = call(UnitCastingDuration, u)
	else
		name = call(UnitChannelInfo, u)
		if there(name) then clock, way = call(UnitChannelDuration, u), 1 end -- a channel runs out
	end
	if there(name) and clock then
		ok = pcall(f.cast.SetTimerDuration, f.cast, clock, Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate or 0, way)
		f.cast.name:SetText(name)
	end
	f.cast:SetShown(ok)
end
local function lasting(f)
	local foe = readable(call(UnitCanAttack, "player", "target"))
	fill(f.bad, foe and "HARMFUL|PLAYER" or "HARMFUL") -- my own on an enemy, everything bad on a friend
	fill(f.good, foe and "HELPFUL" or "HELPFUL|PLAYER") -- and the other way round
end
local function all(f)
	if f.unit == "target" and not readable(call(UnitExists, "target")) then f.cast:Hide(); return end
	f.fresh = true
	who(f); portrait(f); tone(f); health(f); powerKind(f)
	if f.unit == "target" then looks(f); casting(f); lasting(f) end
	f.fresh = nil
end

---------------------------------------------------------------- in the place of the game's own
local attic = CreateFrame("Frame")
attic:Hide()
local mice = {}
local function still(f) -- an invisible frame must not catch the mouse; the pet's frame, which hangs on it, stays as it is
	for _, c in ipairs({ f:GetChildren() }) do
		if c ~= PetFrame and c ~= PlayerBottomManagedFrameContainer and not (c.IsForbidden and c:IsForbidden()) then
			if c.IsMouseEnabled and c:IsMouseEnabled() then mice[#mice + 1] = c; c:EnableMouse(false) end
			still(c)
		end
	end
end
local gone
local function swap(on)
	if on == (gone or false) then return end
	gone = on
	if PlayerFrame then
		for _, c in ipairs({ PlayerBottomManagedFrameContainer or false, PetFrame or false }) do if c then call(c.SetIgnoreParentAlpha, c, on) end end
		PlayerFrame:SetAlpha(on and 0 or 1)
		if on then
			mice = { PlayerFrame }
			PlayerFrame:EnableMouse(false)
			still(PlayerFrame)
		else for _, c in ipairs(mice) do c:EnableMouse(true) end mice = {} end
	end
	if TargetFrame then TargetFrame:SetParent(on and attic or UIParent) end
end

---------------------------------------------------------------- their places
local function place()
	local s = ns.db.barScale
	for unit, f in pairs(bars) do
		local at = ns.db[unit .. "At"]
		f:SetScale(s)
		f:ClearAllPoints()
		if at then f:SetPoint("CENTER", UIParent, "CENTER", at[1] / s, at[2] / s)
		else
			local y = -(UIParent:GetHeight() or 768) * DOWN / s
			if unit == "player" then f:SetPoint("RIGHT", UIParent, "CENTER", -SIDE, y) else f:SetPoint("LEFT", UIParent, "CENTER", SIDE, y) end
		end
	end
end
local function mover(unit, label) -- a plain handle over the bar while the options are open
	local m = CreateFrame("Frame", nil, UIParent)
	m:SetFrameStrata("HIGH")
	m:SetMovable(true)
	m:SetClampedToScreen(true)
	m:EnableMouse(true)
	m:RegisterForDrag("LeftButton")
	local t = m:CreateTexture(nil, "BACKGROUND")
	t:SetAllPoints()
	t:SetColorTexture(0.95, 0.75, 0.25, 0.3)
	local s = text(m, "GameFontNormalLarge")
	s:SetPoint("CENTER")
	s:SetText(label)
	m:SetScript("OnDragStart", m.StartMoving)
	m:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetCenter()
		local mx, my = UIParent:GetCenter()
		if x and mx and not InCombatLockdown() then ns.db[unit .. "At"] = { x - mx, y - my } end
		ns.PlaceBars()
	end)
	m:Hide()
	movers[unit] = m
end
local function handles(fight)
	local show = not fight and ns.db.bars and ns.Placing() and not InCombatLockdown()
	if show and not movers.player then mover("player", "You"); mover("target", "Your target") end
	for unit, m in pairs(movers) do
		m:SetShown(show)
		if show then
			local s, at = ns.db.barScale, ns.db[unit .. "At"]
			m:SetSize(WIDTH * s, FACE * s)
			m:ClearAllPoints()
			if at then m:SetPoint("CENTER", UIParent, "CENTER", at[1], at[2])
			else
				local y = -(UIParent:GetHeight() or 768) * DOWN
				if unit == "player" then m:SetPoint("RIGHT", UIParent, "CENTER", -SIDE * s, y) else m:SetPoint("LEFT", UIParent, "CENTER", SIDE * s, y) end
			end
		end
	end
end
function ns.PlaceBars(reset)
	if reset then ns.db.playerAt, ns.db.targetAt = nil, nil end
	if not InCombatLockdown() then place() end
	handles()
end

---------------------------------------------------------------- when to look
local f = CreateFrame("Frame")
local BOTH = { "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER_FREQUENT", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER", "UNIT_PORTRAIT_UPDATE", "UNIT_NAME_UPDATE", "UNIT_LEVEL", "UNIT_FACTION", "UNIT_CLASSIFICATION_CHANGED" }
local HIS = { "UNIT_TARGET", "UNIT_THREAT_LIST_UPDATE", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
	"UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE" }
local PLAIN = { "PLAYER_TARGET_CHANGED", "PLAYER_ENTERING_WORLD", "PORTRAITS_UPDATED", "RAID_TARGET_UPDATE", "QUEST_LOG_UPDATE", "UPDATE_SHAPESHIFT_FORM", "GROUP_ROSTER_UPDATE", "PLAYER_LEVEL_UP" }
local DO = { UNIT_HEALTH = health, UNIT_MAXHEALTH = health, UNIT_POWER_FREQUENT = power, UNIT_MAXPOWER = powerKind, UNIT_DISPLAYPOWER = powerKind, UNIT_PORTRAIT_UPDATE = portrait, UNIT_NAME_UPDATE = who, UNIT_LEVEL = who,
	UNIT_CLASSIFICATION_CHANGED = who, UNIT_TARGET = looks, UNIT_THREAT_LIST_UPDATE = tone }
local due
f:SetScript("OnEvent", function(_, e, unit)
	if e == "PLAYER_REGEN_ENABLED" or e == "PLAYER_REGEN_DISABLED" then
		if e == "PLAYER_REGEN_ENABLED" and due then due = nil; ns.Bars() else
			handles(e == "PLAYER_REGEN_DISABLED") -- the game locks its frames a moment after it says so
			if bars.target and ns.db.bars and readable(call(UnitExists, "target")) then tone(bars.target) end
		end
		return
	end
	local b = bars[unit]
	if e:find("^UNIT_") then
		if not b then return end
		if e:find("SPELLCAST") then casting(b)
		elseif e == "UNIT_FACTION" then all(b)
		elseif DO[e] then DO[e](b) end
	elseif e == "PLAYER_TARGET_CHANGED" then all(bars.target)
	elseif e == "QUEST_LOG_UPDATE" then bars.target.quest:SetShown(readable(call(UnitExists, "target")) == true and ns.ForQuest("target"))
	elseif e == "RAID_TARGET_UPDATE" then who(bars.player); who(bars.target)
	else
		all(bars.player)
		all(bars.target)
		if e == "PLAYER_ENTERING_WORLD" then ns.PlaceBars() end
	end
end)
local on
function ns.Bars() -- after a change in the options
	local want = ns.db.bars and true or false
	if want ~= (on or false) then
		pcall(f.RegisterEvent, f, "PLAYER_REGEN_ENABLED")
		pcall(f.RegisterEvent, f, "PLAYER_REGEN_DISABLED")
		if InCombatLockdown() then due = true; return end -- the game lets nobody move its frames in a fight: right after it
		on = want
		druid = select(2, UnitClass("player")) == "DRUID"
		if want then
			if not bars.player then build("player"); build("target", true) end
			for _, e in ipairs(BOTH) do pcall(f.RegisterUnitEvent, f, e, "player", "target") end
			for _, e in ipairs(HIS) do pcall(f.RegisterUnitEvent, f, e, "target") end
			for _, e in ipairs(PLAIN) do pcall(f.RegisterEvent, f, e) end
			place()
			bars.player:Show()
			RegisterUnitWatch(bars.target)
		else
			f:UnregisterAllEvents()
			bars.player:Hide()
			UnregisterUnitWatch(bars.target)
			bars.target:Hide()
		end
		swap(want)
	end
	handles()
	if want then all(bars.player); all(bars.target) end
end
