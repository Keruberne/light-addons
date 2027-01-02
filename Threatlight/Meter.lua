-- The threat meter: a bar for everybody in the group on the enemy one fights, the most threat on top. Copyright (C) 2026, GPL-3.0-only.
-- At 100% the enemy turns round. The game itself counts it, also that those far away may have a little more than those close by.
-- By itself it comes only in a fight, in a group or with a pet. Opened by hand (meterOpen) it stays, also alone. It looks at most five times a second.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable, call = ns.readable, ns.call
local W, ROW, MOST, CLOSE = 240, 19, 6, 80 -- CLOSE: percent from which one has to be careful
local win, rows = nil, {}
local waiting, warned, watching, shut = false, false, false, false -- shut: closed by its cross, for the rest of this fight

local function looking() -- the options are open: to see it and to put it in its place
	return ThreatlightOptions and ThreatlightOptions.IsShown and ThreatlightOptions:IsShown() and true or false
end
local function make()
	win = CreateFrame("Frame", "ThreatlightMeter", UIParent)
	win:SetSize(W, 40)
	win:SetFrameStrata("MEDIUM")
	win:SetClampedToScreen(true)
	win:SetMovable(true)
	win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", function(self) self:StartMoving() end)
	win:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		if x and y then ns.db.meterAt = { x, y } end
	end)
	local ground = win:CreateTexture(nil, "BACKGROUND")
	ground:SetAllPoints()
	ground:SetColorTexture(0.04, 0.05, 0.07, 0.72)
	win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	win.title:SetPoint("TOPLEFT", 6, -4)
	win.title:SetWidth(W - 30)
	win.title:SetJustifyH("LEFT")
	win.title:SetWordWrap(false)
	local x = CreateFrame("Button", nil, win, "UIPanelCloseButton")
	x:SetSize(18, 18)
	x:SetPoint("TOPRIGHT", 0, 0)
	x:SetScript("OnClick", function() ns.db.meterOpen, shut = nil, true; ns.Meter() end)
	win.none = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	win.none:SetPoint("TOPLEFT", 6, -21)
	win.none:SetText("Fight an enemy to see the threat")
	for i = 1, MOST do
		local b = CreateFrame("StatusBar", nil, win)
		b:SetSize(W - 8, ROW - 3)
		b:SetPoint("TOPLEFT", 4, -18 - (i - 1) * ROW)
		b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
		b:SetMinMaxValues(0, 100)
		local back = b:CreateTexture(nil, "BACKGROUND")
		back:SetAllPoints()
		back:SetColorTexture(0, 0, 0, 0.5)
		b.me = b:CreateTexture(nil, "OVERLAY") -- a white line at the left of the own bar
		b.me:SetPoint("TOPLEFT", -3, 0)
		b.me:SetPoint("BOTTOMLEFT", -3, 0)
		b.me:SetWidth(3)
		b.me:SetColorTexture(1, 1, 1)
		b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		b.class = b:CreateTexture(nil, "OVERLAY")
		b.class:SetSize(ROW - 5, ROW - 5)
		b.class:SetPoint("LEFT", 2, 0)
		b.name:SetPoint("LEFT", 20, 0)
		b.name:SetWidth(W - 78)
		b.name:SetJustifyH("LEFT")
		b.name:SetWordWrap(false)
		b.part = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		b.part:SetPoint("RIGHT", -5, 0)
		rows[i] = b
	end
	win:Hide()
end
local function colour(unit, class)
	class = class or readable(select(2, UnitClass(unit)))
	local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
	if c then return c.r * 0.8, c.g * 0.8, c.b * 0.8 end
	return 0.45, 0.45, 0.5
end
-- The enemy: the target, or whom a friend in the target is fighting (a healer looks at the tank).
local function enemy()
	for _, u in ipairs({ "target", "targettarget" }) do
		if readable(call(UnitExists, u)) and readable(call(UnitCanAttack, "player", u)) == true and readable(call(UnitIsDead, u)) ~= true then return u end
	end
end
local function friends()
	local l = {}
	if readable(call(IsInRaid)) == true then
		for i = 1, readable(call(GetNumGroupMembers)) or 40 do l[#l + 1] = "raid" .. i end
		l[#l + 1] = "pet"
	else
		for _, u in ipairs({ "player", "pet", "party1", "partypet1", "party2", "partypet2", "party3", "partypet3", "party4", "partypet4" }) do l[#l + 1] = u end
	end
	return l
end
local EXAMPLE = { { "Tank", 100, "WARRIOR", true }, { "You", 84, nil, false, true }, { "Mage", 61, "MAGE" }, { "Healer", 23, "PRIEST" } }
local function gather(foe)
	local l, known = {}, true
	for i, u in ipairs(friends()) do
		if readable(call(UnitExists, u)) then
			local ok, tanking, _, part = pcall(UnitDetailedThreatSituation, u, foe)
			if ok and type(part) == "number" then -- a hidden number tells its kind, no more
				local n = readable(part)
				if n == nil then known = false end
				l[#l + 1] = { unit = u, at = i, part = part, n = n, tank = readable(tanking) == true, me = u == "player" or readable(call(UnitIsUnit, u, "player")) == true }
			end
		end
	end
	table.sort(l, function(a, b)
		if a.tank ~= b.tank then return a.tank end
		if known and a.n ~= b.n then return a.n > b.n end
		return a.at < b.at
	end)
	return l, known
end
local function draw()
	waiting = false
	if not ns.db then return end
	local test = looking()
	local open = ns.db.meterOpen and true or false
	local on = open or ns.db.on and ns.db.meter and not shut
	local fight = on and readable(call(UnitAffectingCombat, "player")) == true and (open or readable(call(IsInGroup)) == true or readable(call(UnitExists, "pet")) == true)
	local foe = fight and UnitDetailedThreatSituation and enemy()
	if not (on and (test or foe or open)) then
		if win then win:Hide() end
		warned = false
		return
	end
	if not win then make() end
	local l, known = {}, true
	if foe then l, known = gather(foe)
	elseif test then for i, e in ipairs(EXAMPLE) do l[i] = { name = e[1], part = e[2], n = e[2], class = e[3], tank = e[4], me = e[5], unit = "player" } end end
	if #l == 0 and not test and not open then win:Hide(); return end
	if #l > MOST then -- the own bar is always there
		for i = MOST + 1, #l do if l[i].me then l[MOST] = l[i] end end
	end
	win.title:SetText(test and not foe and "Threat (an example)" or "Threat")
	win.none:SetShown(#l == 0)
	if foe then
		local name = call(UnitName, foe)
		if name ~= nil then win.title:SetFormattedText("Threat: %s", name) end -- may be hidden: only handed on
	end
	local mine
	for i, b in ipairs(rows) do
		local e = l[i]
		b:SetShown(e ~= nil)
		if e then
			b:SetValue(e.part)
			local close = not e.tank and e.n and e.n >= CLOSE
			if close then b:SetStatusBarColor(0.96, 0.5, 0.12) else b:SetStatusBarColor(colour(e.unit, e.class)) end
			if e.name then b.name:SetText(e.name)
			else
				local name = call(UnitName, e.unit)
				local plain = readable(name)
				b.name:SetText(type(plain) == "string" and plain:match("^%S+") or name) -- the first name is enough
			end
			local kind = e.class or not e.name and readable(call(UnitIsPlayer, e.unit)) == true and readable(select(2, UnitClass(e.unit)))
			local sign = type(kind) == "string" and GetClassAtlas and readable(call(GetClassAtlas, kind:lower()))
			b.class:SetShown(sign and true or false)
			if sign then b.class:SetAtlas(sign) end
			b.part:SetFormattedText("%.0f%%", e.part)
			b.me:SetShown(e.me and true or false)
			if e.me then mine = e end
		end
	end
	win:SetHeight(22 + math.max(1, math.min(#l, MOST)) * ROW)
	win:EnableMouse(not ns.db.meterLock)
	if not win.placed then
		win.placed = true
		win:ClearAllPoints()
		local at = ns.db.meterAt
		if at then win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[1], at[2]) else win:SetPoint("CENTER", UIParent, "CENTER", 340, -120) end
	end
	win:Show()
	-- One word of warning each time one comes close, not before one is back below it.
	local near = foe and mine and mine.n and not mine.tank and mine.n >= 90 and not (ns.Tanking and ns.Tanking()) and readable(call(IsInGroup)) == true
	if near and not warned then
		warned = true
		if ns.db.meterSay and UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, ns.T and ns.T("Careful: too much threat. Hit less for a moment") or "", 1, 0.5, 0.1) end
		if ns.db.meterSound then ns.Ring("meterSound", 1) end
	elseif mine and mine.n and mine.n < CLOSE then warned = false end
end
ns.DrawMeter = draw
local function soon()
	if waiting then return end
	waiting = true
	C_Timer.After(0.2, draw)
end
function ns.ResetMeter()
	ns.db.meterAt = nil
	if win then win.placed = nil end
	draw()
end

local f = CreateFrame("Frame")
local EVENTS = { "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "GROUP_ROSTER_UPDATE", "UNIT_THREAT_LIST_UPDATE" }
f:SetScript("OnEvent", function(_, e, unit)
	if e == "PLAYER_REGEN_ENABLED" then shut = false end
	if e == "UNIT_THREAT_LIST_UPDATE" then
		unit = readable(unit)
		if unit and unit ~= "target" and unit ~= "targettarget" and not (win and win:IsShown()) then return end
	end
	soon()
end)
function ns.Meter() -- after a change in the options
	local want = ns.db and (ns.db.meterOpen or ns.db.on and ns.db.meter) and true or false
	if want ~= watching then
		watching = want
		for _, e in ipairs(EVENTS) do if want then pcall(f.RegisterEvent, f, e) else pcall(f.UnregisterEvent, f, e) end end
	end
	draw()
end
function ns.OpenMeter() -- the button in the menu: at any time, also with the rest of Threatlight turned off
	ns.db.meterOpen = not ns.db.meterOpen or nil
	shut = false
	ns.Meter()
end
