-- An'she UI: the signs beside the character, and the options. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.3.22"
function AnsheUI_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
ns.PATH = "Interface\\AddOns\\AnsheUI\\"
local DEFAULTS = { plates = true, tank = "form", bars = true, barScale = 1, far = true, quest = true, health = true, words = true, faces = false, faceTarget = false, marks = true, stun = true, stealth = true, lost = false, mini = true, frame = true, scale = 1 }
local SIZE, GAP = 64, 12
function ns.readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
function ns.call(fn, ...) -- what the game answers, hidden or not; nil when it refuses
	if not fn then return end
	local ok, v = pcall(fn, ...)
	if ok then return v end
end
local readable, call = ns.readable, ns.call

---------------------------------------------------------------- the signs
local home = CreateFrame("Frame", "AnsheUISigns", UIParent)
home:SetSize(SIZE * 2 + GAP, SIZE)
home:SetFrameStrata("MEDIUM")
home:SetClampedToScreen(true)
home:SetMovable(true)
home:EnableMouse(false) -- clicks go through, but while the options are open
home:RegisterForDrag("LeftButton")
local function sign(r, g, b)
	local f = CreateFrame("Frame", nil, home)
	f:SetSize(SIZE, SIZE)
	local edge = f:CreateTexture(nil, "BACKGROUND")
	edge:SetPoint("TOPLEFT", -3, 3)
	edge:SetPoint("BOTTOMRIGHT", 3, -3)
	edge:SetColorTexture(r, g, b)
	f.edge = edge
	local dark = f:CreateTexture(nil, "BORDER")
	dark:SetAllPoints()
	dark:SetColorTexture(0.04, 0.05, 0.12)
	f.icon = f:CreateTexture(nil, "ARTWORK")
	f.icon:SetAllPoints()
	f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	f.name:SetPoint("TOP", f, "BOTTOM", 0, -7)
	f:Hide()
	return f
end
local stun, hidden = sign(0.9, 0.24, 0.2), sign(0.5, 0.66, 1)
stun.name:SetTextColor(1, 0.55, 0.5)
stun.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
hidden.name:SetTextColor(0.68, 0.78, 1)
local wheel = CreateFrame("Cooldown", nil, stun, "CooldownFrameTemplate")
wheel:SetAllPoints()
wheel:SetHideCountdownNumbers(true) -- its own numbers can be turned off in the game: these here are always there
if wheel.SetDrawEdge then wheel:SetDrawEdge(false) end
local over = CreateFrame("Frame", nil, stun)
over:SetAllPoints()
over:SetFrameLevel((wheel:GetFrameLevel() or 1) + 2)
local left = over:CreateFontString(nil, "OVERLAY", "GameFontHighlightHuge")
left:SetPoint("CENTER")

local options, clock
local function placing() return options and options:IsShown() end
ns.Placing = placing
local function arrange() -- one place for both: side by side only when both are there
	hidden:ClearAllPoints()
	stun:ClearAllPoints()
	stun:SetPoint("LEFT")
	hidden:SetPoint("LEFT", stun:IsShown() and SIZE + GAP or 0, 0)
end
-- How long it lasts is hidden from addons: the game's timer is only handed on, to the wheel and to the text.
local function tick(self, gone)
	self.wait = (self.wait or 0) - gone
	if self.wait > 0 then return end
	self.wait = 0.1
	local s = clock and call(clock.GetRemainingDuration, clock)
	if type(s) == "number" then left:SetFormattedText("%.1f", s) else left:SetText("") end
end
local function stunned()
	local C = C_LossOfControl
	local n = ns.db.stun and C and readable(call(C.GetActiveLossOfControlDataCount))
	if placing() and ns.db.stun then
		clock = nil
		stun:SetScript("OnUpdate", nil)
		stun.icon:SetTexture("Interface\\Icons\\Spell_Frost_Stun")
		stun.name:SetText("Stunned")
		left:SetText("2.4")
		stun:Show()
	elseif type(n) == "number" and n > 0 then
		local d = call(C.GetActiveLossOfControlData, 1)
		if type(d) ~= "table" then d = nil end
		if not (d and pcall(stun.icon.SetTexture, stun.icon, d.iconTexture)) then stun.icon:SetTexture("Interface\\Icons\\Spell_Frost_Stun") end
		if not (d and pcall(stun.name.SetText, stun.name, d.displayText)) then stun.name:SetText("No control") end
		clock = call(C.GetActiveLossOfControlDuration, "player", 1)
		if not (clock and wheel.SetCooldownFromDurationObject and pcall(wheel.SetCooldownFromDurationObject, wheel, clock)) then wheel:Clear() end
		stun.wait = 0
		stun:SetScript("OnUpdate", clock and tick or nil) -- runs only while the sign is there
		if not clock then left:SetText("") end
		stun:Show()
	else
		clock = nil
		stun:SetScript("OnUpdate", nil)
		stun:Hide()
	end
	arrange()
end
local was, turn = false, 0
local druid
local function sneaking()
	local now = readable(call(IsStealthed)) == true
	local show = ns.db.stealth and (now or placing()) or false
	turn = turn + 1
	hidden.edge:SetColorTexture(0.5, 0.66, 1)
	hidden.name:SetText(druid and "Prowl" or "Stealth")
	if was and not now and ns.db.stealth and ns.db.lost and not show and C_Timer then
		local mine = turn
		hidden.edge:SetColorTexture(0.9, 0.24, 0.2)
		hidden.name:SetText("Seen!")
		C_Timer.After(1.2, function() if mine == turn then hidden:Hide(); arrange() end end)
		show = true
	end
	was = now
	hidden:SetShown(show)
	arrange()
end
-- The game has a sign of its own for this: two of them would be one too many.
local quiet
local function hush()
	local g = LossOfControlFrame
	if not g or (quiet or false) == ns.db.stun then return end
	quiet = ns.db.stun
	for _, e in ipairs({ "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE" }) do
		if quiet then pcall(g.UnregisterEvent, g, e)
		elseif GetCVarBool and GetCVarBool("lossOfControl") then pcall(g.RegisterUnitEvent, g, e, "player") end
	end
end
function ns.Resting() -- Threatlight is there: the plates are its own
	return C_AddOns and C_AddOns.IsAddOnLoaded and readable(call(C_AddOns.IsAddOnLoaded, "Threatlight")) == true or false
end
function ns.Refresh()
	if not ns.db then return end
	hush()
	stunned()
	sneaking()
	if ns.Plates then ns.Plates() end
	if ns.Bars then ns.Bars() end
end
function ns.Place(reset)
	if reset then ns.db.at = nil end
	local s = ns.db.scale
	home:SetScale(s)
	home:ClearAllPoints()
	local at = ns.db.at
	if at then home:SetPoint("LEFT", UIParent, "CENTER", at[1] / s, at[2] / s)
	else home:SetPoint("LEFT", UIParent, "CENTER", (UIParent:GetWidth() or 1365) * 0.085 / s, 0) end -- beside the character, whatever the size of the screen
end
home:SetScript("OnDragStart", home.StartMoving)
home:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local x, y, mx, my = self:GetLeft(), select(2, self:GetCenter()), UIParent:GetCenter()
	if x and y and mx then ns.db.at = { x * ns.db.scale - mx, y * ns.db.scale - my } end
	ns.Place()
end)

---------------------------------------------------------------- the options
local LIST = { { "bars", "Bars for me and my target" }, { "plates", "Colour of the threat on the plates" }, { "words", "Words on the plates too" }, { "health", "Health on the plates" }, { "far", "Plates from farther away" }, { "faces", "Faces beside the plates" }, { "faceTarget", "Face only on my target" },
	{ "marks", "Mark elite and rare" }, { "quest", "Mark enemies for my quests" }, { "stun", "Sign when you are stunned or asleep" }, { "stealth", "Sign when you are hidden" }, { "lost", "Flash red when you are no longer hidden" },
	{ "mini", "Menu button by the minimap" }, { "frame", "Frame like the game's own windows" } }
local function make()
	options = CreateFrame("Frame", "AnsheUIOptions", UIParent)
	options:SetSize(330, 84 + #LIST * 26 + 86)
	options:SetPoint("CENTER", -300, 60)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "An'she UI", function() options:Hide() end)
	local t = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	t:SetPoint("TOPLEFT", 16, -34)
	t:SetWidth(298)
	t:SetJustifyH("LEFT")
	t:SetText("Drag the bars and signs to where you want them. They stay put when this window is closed.")
	for i, o in ipairs(LIST) do
		local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, -46 - i * 26)
		c:SetChecked(ns.db[o[1]])
		c:SetScript("OnClick", function(self)
			ns.db[o[1]] = self:GetChecked() and true or false
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			ns.Refresh()
		end)
		local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		s:SetPoint("LEFT", c, "RIGHT", 4, 0)
		local function label()
			local m = o[1] == "far" and ns.Distance and ns.Distance()
			if m then s:SetFormattedText("Plates from farther away (now %d m)", m) else s:SetText(o[2]) end
		end
		label()
		if o[1] == "far" then c:HookScript("OnClick", label) end
	end
	local size = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	size:SetPoint("BOTTOMLEFT", 78, 18)
	local wide = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	wide:SetPoint("BOTTOMLEFT", 78, 44)
	local function set(d)
		ns.db.scale = math.max(0.5, math.min(3, math.floor((ns.db.scale + d) * 10 + 0.5) / 10))
		size:SetText(("Signs %d%%"):format(ns.db.scale * 100 + 0.5))
		ns.Place()
	end
	local function grow(d)
		ns.db.barScale = math.max(0.5, math.min(2, math.floor((ns.db.barScale + d) * 20 + 0.5) / 20))
		wide:SetText(("Bars %d%%"):format(ns.db.barScale * 100 + 0.5))
		if ns.PlaceBars then ns.PlaceBars() end
	end
	local function press(str, w, x, fn, y)
		local b = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
		b:SetSize(w, 20)
		b:SetPoint("BOTTOMLEFT", x, y or 14)
		b:SetText(str)
		b:SetScript("OnClick", fn)
	end
	local NEXT, SAYS = { form = "always", always = "never", never = "form" }, { form = "I am the tank: by my form", always = "I am the tank: always", never = "I am the tank: never" }
	local who = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
	who:SetSize(298, 22)
	who:SetPoint("BOTTOMLEFT", 14, 66)
	who:SetText(SAYS[ns.db.tank] or SAYS.form)
	who:SetScript("OnClick", function()
		ns.db.tank = NEXT[ns.db.tank] or "form"
		who:SetText(SAYS[ns.db.tank])
		ns.Refresh()
	end)
	options.who = who
	press("-", 26, 14, function() set(-0.1) end)
	press("+", 26, 44, function() set(0.1) end)
	press("Reset position", 110, 202, function() ns.Place(true) end)
	press("-", 26, 14, function() grow(-0.05) end, 40)
	press("+", 26, 44, function() grow(0.05) end, 40)
	press("Reset position", 110, 202, function() if ns.PlaceBars then ns.PlaceBars(true) end end, 40)
	set(0)
	grow(0)
	local function swap() home:EnableMouse(options:IsShown()); was = false; ns.Refresh() end
	options:SetScript("OnShow", swap)
	options:SetScript("OnHide", swap)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "AnsheUIOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options:SetShown(not options:IsShown())
end

---------------------------------------------------------------- when to look
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e)
	if e == "PLAYER_LOGIN" then
		AnsheUIDB = AnsheUIDB or {}
		ns.db = AnsheUIDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		if not ns.db.plain then ns.db.plain, ns.db.faces = true, false end -- since 0.3.7 the plates are plain; who wants the faces turns them on
		druid = select(2, UnitClass("player")) == "DRUID"
		hidden.icon:SetTexture(druid and ns.PATH .. "prowl" or "Interface\\Icons\\Ability_Stealth")
		ns.Place()
		ns.PlaceButton()
		for _, n in ipairs({ "LOSS_OF_CONTROL_ADDED", "LOSS_OF_CONTROL_UPDATE" }) do pcall(f.RegisterUnitEvent, f, n, "player") end
		for _, n in ipairs({ "UPDATE_STEALTH", "PLAYER_ENTERING_WORLD" }) do pcall(f.RegisterEvent, f, n) end
		if ns.StartPlates then ns.StartPlates() end
		return ns.Refresh()
	end
	if e == "UPDATE_STEALTH" then return sneaking() end
	if e == "PLAYER_ENTERING_WORLD" then was = false; ns.Place(); return ns.Refresh() end
	stunned()
end)
if not ns.Pad then
	SLASH_ANSHEUI1 = "/anshe"
	SlashCmdList.ANSHEUI = function() ns.ToggleOptions() end
end
ns.Menu({ name = "An'she UI", order = 7, db = function() return ns.db end, { "Options", function() ns.ToggleOptions() end } })
