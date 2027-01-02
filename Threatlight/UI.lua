-- Threatlight: the options, and when to begin. The work is done in Plates.lua. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
ns.VERSION = "0.2.1"
function Threatlight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
ns.PATH = "Interface\\AddOns\\Threatlight\\"
local DEFAULTS = { on = false, meter = true, meterLock = false, meterSay = true, meterSound = false, plates = true, tank = "form", words = true, percent = true, aim = true, health = true, marks = true, quest = true, far = true, faces = false, faceTarget = false, mini = true, frame = true }
function ns.readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
function ns.call(fn, ...) -- what the game answers, hidden or not; nil when it refuses
	if not fn then return end
	local ok, v = pcall(fn, ...)
	if ok then return v end
end
local readable, call = ns.readable, ns.call
function ns.Resting() return not ns.db.on end
function ns.Refresh()
	if ns.db and ns.Plates then ns.Plates() end
	if ns.db and ns.Meter then ns.Meter() end
end
-- Two addons on the same plates fight over them.
local OTHERS = { "BlizzThreatPlates-Forever", "BlizzThreatPlates", "ForeverThreatPlates", "ForeverThreatPlate", "LightThreatPlates", "TidyPlates_ThreatPlates", "Plater", "Platynator" }
local function rival()
	for _, n in ipairs(OTHERS) do if C_AddOns and readable(call(C_AddOns.IsAddOnLoaded, n)) == true then return n end end
end
local options
local function switch(quiet)
	ns.db.on = not ns.db.on
	ns.Refresh()
	if options then options.sync() end
	if ns.db.on then
		local n = rival()
		if n then print(("|cffe0605aThreatlight:|r %s dresses the plates too. Turn one of them off."):format(n))
		elseif not quiet then print("|cffe0605aThreatlight:|r on. Press V if you see no plates over your enemies.") end
	elseif not quiet then print("|cffe0605aThreatlight:|r off. The plates are the game's own again.") end
end
ns.Switch = switch

-- key, text, page (none: above the pages)
local LIST = { { "on", "Threatlight on, for this character" },
	{ "plates", "Colour of the threat on the plates", 1 }, { "words", "Words below the bar", 1 }, { "percent", "My threat in percent", 1 }, { "aim", "Whom the enemy looks at, in a group", 1 }, { "health", "Health on the plates", 1 },
	{ "marks", "Mark elite and rare", 1 }, { "quest", "Mark enemies for my quests", 1 }, { "far", "Plates from farther away", 1 }, { "faces", "Faces beside the plates", 1 }, { "faceTarget", "Face only on my target", 1 },
	{ "meter", "Open by itself in a fight with others", 2 }, { "meterLock", "Lock the meter in place", 2 }, { "meterSay", "Tell me when I get too much threat", 2 }, { "meterSound", "With a sound", 2 },
	{ "mini", "Menu button by the minimap", 3 }, { "frame", "Frame like the game's own windows", 3 } }
local NEXT, SAYS = { form = "always", always = "never", never = "form" }, { form = "I am the tank: by my form", always = "I am the tank: always", never = "I am the tank: never" }
local function make()
	options = CreateFrame("Frame", "ThreatlightOptions", UIParent)
	options:SetSize(340, 424)
	options:SetScript("OnShow", function() if ns.DrawMeter then ns.DrawMeter() end end)
	options:SetScript("OnHide", function() if ns.DrawMeter then ns.DrawMeter() end end)
	options:SetPoint("CENTER", -300, 60)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "Threatlight", function() options:Hide() end)
	local ticks = {}
	local pages = ns.Tabs(options, { "Plates", "Meter", "More" }, 340, -64)
	local line = { 0, 0, 0 }
	for i, o in ipairs(LIST) do
		local p = o[3]
		if p then line[p] = line[p] + 1 end
		local c = CreateFrame("CheckButton", nil, p and pages[p] or options, "UICheckButtonTemplate")
		ticks[i] = c
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, p and -68 - line[p] * 26 or -32)
		if o[1] == "meterSound" then ns.Bell(pages[p], "meterSound", 1, -14, -80 - line[p] * 26) end
		c:SetScript("OnClick", function(self)
			if o[1] == "on" then return switch() end
			ns.db[o[1]] = self:GetChecked() and true or false
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			ns.Refresh()
		end)
		c.str = c:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormal" or "GameFontHighlight")
		c.str:SetPoint("LEFT", c, "RIGHT", 4, 0)
		c.str:SetText(o[2])
	end
	local who = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
	who:SetSize(312, 22)
	who:SetPoint("BOTTOMLEFT", 14, 34)
	who:SetScript("OnClick", function()
		ns.db.tank = NEXT[ns.db.tank] or "form"
		who:SetText(SAYS[ns.db.tank])
		ns.Refresh()
	end)
	options.who = who
	local function press(str, x, fn)
		local b = CreateFrame("Button", nil, pages[2], "UIPanelButtonTemplate")
		b:SetSize(150, 22)
		b:SetPoint("TOPLEFT", x, -206)
		b:SetText(str)
		b:SetScript("OnClick", fn)
	end
	press("Open or close it", 14, function() ns.OpenMeter() end)
	press("Reset position", 172, function() ns.ResetMeter() end)
	local v = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -14, 14)
	v:SetText("v" .. ns.VERSION)
	function options.sync()
		for i, o in ipairs(LIST) do
			ticks[i]:SetChecked(ns.db[o[1]])
			ticks[i]:SetAlpha((i == 1 or ns.db.on or o[1] == "mini" or o[1] == "frame") and 1 or 0.5)
		end
		who:SetText(SAYS[ns.db.tank] or SAYS.form)
	end
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "ThreatlightOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options.sync()
	options:SetShown(not options:IsShown())
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e)
	if e == "PLAYER_LOGIN" then
		ThreatlightDB = ThreatlightDB or {}
		ns.db = ThreatlightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		ns.PlaceButton()
		ns.StartPlates()
		f:RegisterEvent("PLAYER_ENTERING_WORLD")
	end
	ns.Refresh()
end)
ns.HELP = { title = "Threatlight help",
	{ head = "You are not the tank" },
	{ bar = { 0.5, 0.17, 0.14 }, word = "calm", "The enemy is on somebody else. All is well" },
	{ bar = { 0.96, 0.62, 0.16 }, word = "62%", "Careful: you come close to the tank's threat. Hit less for a moment" },
	{ bar = { 1, 0.2, 0.16 }, word = "on you", "The enemy is on you. Go to the tank, don't run away" },
	{ head = "You are the tank" },
	{ bar = { 0.31, 0.77, 0.42 }, word = "on you", "As it should be" },
	{ bar = { 0.96, 0.62, 0.16 }, word = "slipping away", "You are losing it: hit this one now" },
	{ bar = { 1, 0.2, 0.16 }, word = "lost", "It attacks somebody else: taunt" },
	{ bar = { 0.3, 0.6, 0.95 }, word = "other tank", "Another tank has it" },
	{ head = "The meter" },
	{ mark = "|cffffffff84%|r", "How close each one is to pulling the enemy. At 100% it turns round" },
	{ mark = "|cfff58020Orange bar|r", "Close to the tank: hit less for a moment" },
	{ mark = "|cffffffffWhite line|r", "That is you. Drag the meter to where you want it, then lock it in the options" },
	{ mark = "|cffffd100Meter|r", "The button in our menu opens the meter at any time. Its cross closes it" },
	{ head = "Signs" },
	{ bar = { 1, 0.8, 0.3 }, word = "ELITE", "A gold edge: elite, much stronger than others of its level" },
	{ bar = { 0.82, 0.88, 0.96 }, word = "RARE", "A silver edge: a rare one" },
	{ icon = "Interface\\GossipFrame\\AvailableQuestIcon", "One of your quests needs it" },
	{ head = "No plates over the enemies?" },
	{ mark = "|cffffd100V|r", "Press V: the game turns them on and off" },
}
ns.Menu({ name = "Threatlight", order = 6.5, db = function() return ns.db end, { function() return ns.db.on and "Turn off" or "Turn on" end, function() switch() end }, { "Meter", function() ns.OpenMeter() end }, { "Options", function() ns.ToggleOptions() end } })
