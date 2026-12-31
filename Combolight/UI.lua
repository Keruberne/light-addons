-- Combo points as five lights. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.1.0"
function Combolight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
local class = select(2, UnitClass("player"))
if class ~= "ROGUE" and class ~= "DRUID" then return end -- nothing to count: no frame, no event

local DEFAULTS = { energy = false, number = false, always = false, mini = true, frame = true, scale = 1 }
local PATH = "Interface\\AddOns\\Combolight\\"
local SIZE, GAP, MAX, ENERGY, CAT = 30, 4, 5, 3, 1
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end

---------------------------------------------------------------- the lights
local bar = CreateFrame("Frame", "CombolightFrame", UIParent)
bar:SetSize(MAX * SIZE + (MAX - 1) * GAP, SIZE)
bar:SetFrameStrata("MEDIUM")
bar:SetClampedToScreen(true)
bar:SetMovable(true)
bar:EnableMouse(false) -- in the middle of the screen: clicks go through, but while the options are open
bar:RegisterForDrag("LeftButton")
bar:Hide()
-- A light is a status bar from one point less to its own: the game fills it or not. So the number need not be known here,
-- and may be one the game keeps to itself in a fight.
local lights = {}
local function light(i, picture, from, to, size, level)
	local b = CreateFrame("StatusBar", nil, bar)
	b:SetSize(size, size)
	b:SetPoint("CENTER", bar, "LEFT", SIZE / 2 + (i - 1) * (SIZE + GAP), 0)
	b:SetFrameLevel(bar:GetFrameLevel() + level)
	b:SetStatusBarTexture(PATH .. picture)
	b:SetMinMaxValues(from, to)
	b:SetValue(from)
	lights[#lights + 1] = b
	return b
end
for i = 1, MAX do
	local s = bar:CreateTexture(nil, "BACKGROUND")
	s:SetSize(SIZE, SIZE)
	s:SetPoint("CENTER", bar, "LEFT", SIZE / 2 + (i - 1) * (SIZE + GAP), 0)
	s:SetTexture(PATH .. "socket")
	light(i, "orb", i - 1, i, SIZE, 1):SetStatusBarColor(1, 0.74, 0.18)
	light(i, "hot", MAX - 1, MAX, SIZE * 1.3, 2) -- over the others, all at once with the fifth
end
local power = CreateFrame("StatusBar", nil, bar)
power:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, -3)
power:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -2, -3)
power:SetHeight(6)
power:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
power:SetStatusBarColor(1, 0.9, 0.25)
local ground = power:CreateTexture(nil, "BACKGROUND")
ground:SetPoint("TOPLEFT", -1, 1)
ground:SetPoint("BOTTOMRIGHT", 1, -1)
ground:SetColorTexture(0.05, 0.04, 0.03, 0.9)
local count = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
count:SetPoint("RIGHT", bar, "LEFT", -8, 0)

local options
local function placing() return options and options:IsShown() end
local function call(fn, ...) -- what the game answers, hidden or not; nil when it refuses
	local ok, v = pcall(fn, ...)
	if ok then return v end
end
local function fits() -- a rogue, or a cat
	return class == "ROGUE" or readable(call(GetShapeshiftFormID or tostring)) == CAT
end
local function enemy()
	if not readable(call(UnitExists, "target")) then return false end
	return readable(call(UnitCanAttack, "player", "target")) ~= false and readable(call(UnitIsDead, "target")) ~= true
end
local function fill()
	if not bar:IsShown() then return end
	local v = 3 -- to look at, while it is put in its place
	if not placing() then v = call(GetComboPoints, "player", "target") end
	if type(v) ~= "number" then v = 0 end -- the type of a hidden number is told
	for _, b in ipairs(lights) do b:SetValue(v) end
	if ns.db.number then count:SetText(v) end
	if ns.db.energy then
		local most, now = call(UnitPowerMax, "player", ENERGY), call(UnitPower, "player", ENERGY)
		if type(most) == "number" and type(now) == "number" then power:SetMinMaxValues(0, most); power:SetValue(now) end
	end
end
function ns.Refresh()
	if not ns.db then return end
	bar:SetShown(placing() or fits() and (ns.db.always or enemy()) or false)
	power:SetShown(ns.db.energy)
	count:SetShown(ns.db.number)
	fill()
end
function ns.Place(reset)
	if reset then ns.db.at = nil end
	bar:SetScale(ns.db.scale)
	bar:ClearAllPoints()
	local at = ns.db.at
	if at then bar:SetPoint("CENTER", UIParent, "CENTER", at[1] / ns.db.scale, at[2] / ns.db.scale)
	else bar:SetPoint("CENTER", UIParent, "CENTER", 0, -150 / ns.db.scale) end
end
bar:SetScript("OnDragStart", bar.StartMoving)
bar:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local x, y = self:GetCenter()
	local mx, my = UIParent:GetCenter()
	if x and mx then ns.db.at = { x * ns.db.scale - mx, y * ns.db.scale - my } end -- its middle stays where it is when the size changes
	ns.Place()
end)

---------------------------------------------------------------- the options
local LIST = { { "energy", "Energy bar below" }, { "number", "Show the number too" }, { "always", "Show without an enemy too" }, { "mini", "Menu button by the minimap" },
	{ "frame", "Frame like the game's own windows" } }
local function make()
	options = CreateFrame("Frame", "CombolightOptions", UIParent)
	options:SetSize(300, 84 + #LIST * 26 + 34)
	options:SetPoint("CENTER", 0, 140)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "Combolight", function() options:Hide() end)
	local t = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	t:SetPoint("TOPLEFT", 16, -34)
	t:SetWidth(268)
	t:SetJustifyH("LEFT")
	t:SetText("Drag the lights to where you want them. They stay put when this window is closed.")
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
		s:SetText(o[2])
	end
	local size = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	size:SetPoint("BOTTOMLEFT", 78, 18)
	local function set(d)
		ns.db.scale = math.max(0.5, math.min(3, math.floor((ns.db.scale + d) * 10 + 0.5) / 10))
		size:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
		ns.Place()
	end
	local function press(str, w, x, fn)
		local b = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
		b:SetSize(w, 20)
		b:SetPoint("BOTTOMLEFT", x, 14)
		b:SetText(str)
		b:SetScript("OnClick", fn)
	end
	press("-", 26, 14, function() set(-0.1) end)
	press("+", 26, 44, function() set(0.1) end)
	press("Reset position", 110, 172, function() ns.Place(true) end)
	set(0)
	local function turn() bar:EnableMouse(options:IsShown()); ns.Refresh() end
	options:SetScript("OnShow", turn)
	options:SetScript("OnHide", turn)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "CombolightOptions") end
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
		CombolightDB = CombolightDB or {}
		ns.db = CombolightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		ns.Place()
		ns.PlaceButton()
		for _, n in ipairs({ "PLAYER_TARGET_CHANGED", "COMBO_TARGET_CHANGED", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do pcall(f.RegisterEvent, f, n) end
		for _, n in ipairs({ "UNIT_POWER_FREQUENT", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER" }) do pcall(f.RegisterUnitEvent, f, n, "player") end
		pcall(f.RegisterUnitEvent, f, "UNIT_FACTION", "target") -- a duel begins, or a friend turns
		return ns.Refresh()
	end
	if e == "UNIT_POWER_FREQUENT" or e == "UNIT_POWER_UPDATE" then return fill() end
	ns.Refresh()
end)
if not ns.Pad then
	SLASH_COMBOLIGHT1 = "/combolight"
	SlashCmdList.COMBOLIGHT = function() ns.ToggleOptions() end
end
ns.Menu({ name = "Combolight", order = 6, db = function() return ns.db end, { "Options", function() ns.ToggleOptions() end } })
