-- Baglight: the options, and when to begin. The window is in Bags.lua. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
ns.VERSION = "0.2.0"
function Baglight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
local DEFAULTS = { on = false, groups = false, bank = true, counts = true, signs = true, glow = true, edge = true, junk = true, columns = 10, scale = 1, lock = false, mini = true, frame = true }
function ns.readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
function ns.call(fn, ...) -- what the game answers; nil when it refuses
	if type(fn) ~= "function" then return end
	local ok, v = pcall(fn, ...)
	if ok then return ns.readable(v) end
end
local function say(t) print("|cffc89650Baglight:|r " .. t) end

---------------------------------------------------------------- Bagnon does the same: one of the two
local ask
local function rival() return ns.call(C_AddOns and C_AddOns.IsAddOnLoaded, "Bagnon") == true end
local function offer()
	if not ask then
		ask = CreateFrame("Frame", "BaglightAsk", UIParent)
		ask:SetSize(360, 110)
		ask:SetPoint("CENTER", 0, 120)
		ask:SetFrameStrata("DIALOG")
		ask:EnableMouse(true)
		ns.GameFrame(ask, "Baglight", function() ask:Hide() end)
		local t = ask:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOP", 0, -34)
		t:SetWidth(330)
		t:SetText("Bagnon does the same. Turn Bagnon off for this character, and reload?")
		for i, b in ipairs({ { "Yes", function()
			for _, n in ipairs({ "Bagnon", "Bagnon_Config" }) do pcall(C_AddOns.DisableAddOn, n, UnitName("player")) end
			ns.db.on = true
			if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end
		end }, { "No", function() ask:Hide() end } }) do
			local f = CreateFrame("Button", nil, ask, "UIPanelButtonTemplate")
			f:SetSize(90, 22)
			f:SetPoint("BOTTOM", i == 1 and -50 or 50, 12)
			f:SetText(b[1])
			f:SetScript("OnClick", b[2])
		end
	end
	ask:Show()
end
local options
function ns.Switch()
	if not ns.db then return end
	if not ns.db.on and rival() then return offer() end
	if InCombatLockdown and InCombatLockdown() then return say("not during a fight.") end
	ns.db.on = not ns.db.on
	ns.Take()
	if options then options.sync() end
	say(ns.db.on and "on. Open your bags as always." or "off. The bags are the game's own again.")
end

---------------------------------------------------------------- the options
local LIST = { { "on", "Baglight on, for this character" }, { "groups", "Sort the items into groups" }, { "bank", "My bank in the same look" }, { "counts", "How many my other characters have, in tooltips" }, { "signs", "Lootlight's signs: can go, send, use now" }, { "glow", "Show what is new" }, { "edge", "Colour of the quality round the items" }, { "junk", "Grey junk a little darker" },
	{ "lock", "Lock the window in place" }, { "mini", "Menu button by the minimap" }, { "frame", "Frame like the game's own windows" } }
local function make()
	options = CreateFrame("Frame", "BaglightOptions", UIParent)
	options:SetSize(340, 60 + #LIST * 26 + 92)
	options:SetPoint("CENTER", -260, 60)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "Baglight", function() options:Hide() end)
	local ticks = {}
	for i, o in ipairs(LIST) do
		local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
		ticks[i] = c
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, -6 - i * 26 - (i > 1 and 8 or 0))
		c:SetScript("OnClick", function(self)
			if o[1] == "on" then ns.Switch(); self:SetChecked(ns.db.on); return end
			ns.db[o[1]] = self:GetChecked() and true or false
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			ns.Layout()
		end)
		local s = c:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormal" or "GameFontHighlight")
		s:SetPoint("LEFT", c, "RIGHT", 4, 0)
		s:SetText(o[2])
	end
	local function stepper(y, str, show, change)
		local t = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("BOTTOMLEFT", 80, y + 4)
		local function draw() t:SetText(str:format(show())) end
		for i, d in ipairs({ -1, 1 }) do
			local b = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
			b:SetSize(26, 20)
			b:SetPoint("BOTTOMLEFT", 16 + (i - 1) * 30, y)
			b:SetText(d < 0 and "-" or "+")
			b:SetScript("OnClick", function() change(d); draw(); ns.Layout() end)
		end
		draw()
	end
	stepper(66, "Items in a row: %d", function() return ns.db.columns end, function(d) ns.db.columns = math.max(6, math.min(20, ns.db.columns + d)) end)
	stepper(40, "Size %d%%", function() return ns.db.scale * 100 + 0.5 end, function(d) ns.db.scale = math.max(0.6, math.min(1.6, math.floor(ns.db.scale * 10 + d + 0.5) / 10)) end)
	local r = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
	r:SetSize(120, 20)
	r:SetPoint("BOTTOMLEFT", 16, 12)
	r:SetText("Reset position")
	r:SetScript("OnClick", function() ns.db.at, ns.db.bankAt = nil, nil; ns.Layout() end)
	local v = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -14, 16)
	v:SetText("v" .. ns.VERSION)
	function options.sync() for i, o in ipairs(LIST) do ticks[i]:SetChecked(ns.db[o[1]]) end end
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "BaglightOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options.sync()
	options:SetShown(not options:IsShown())
end
ns.HELP = { title = "Baglight help",
	{ head = "The buttons at the top" },
	{ mark = "|cffffd100Groups|r", "Sorts the items into groups: use now, can go, send, quests, food and so on. Once more: every slot in its place" },
	{ mark = "|cffffd100Tidy up|r", "The game itself puts your bags in order" },
	{ mark = "|cffffd100Characters|r", "Look into the bags and the bank of your other characters, and the guild bank as last seen. Log in on each of them once first, and open its bank once" },
	{ mark = "|cffffd100Search|r", "Write a part of a name, or a kind: leather, potion, quest" },
	{ head = "Signs on the items, with Lootlight" },
	{ icon = "Interface\\MoneyFrame\\UI-GoldIcon", "You don't need it: sell it" },
	{ icon = "Interface\\Minimap\\Tracking\\Mailbox", "One of your other characters can use it" },
	{ icon = "Interface\\RaidFrame\\ReadyCheck-Ready", "Use it now: put it on, learn it, open it or eat it" },
	{ mark = "|cff40ff1aArrow|r", "Gear: see Lootlight's own help" },
	{ head = "Tooltips and the bank" },
	{ mark = "|cffffffffBags 12  Bank 8|r", "Which of your characters have the item, and how many" },
	{ mark = "|cffffd100Bag places|r", "In the bank: the game's own window, to buy more places and put bags in" },
	{ head = "Good to know" },
	{ mark = "", "Clicks work as in the game's own bags. Nothing is sold or moved without your click." },
}
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	BaglightDB = BaglightDB or {}
	ns.db = BaglightDB
	for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
	BaglightAccount = BaglightAccount or {}
	BaglightAccount.chars = BaglightAccount.chars or {}
	ns.PlaceButton()
	if ns.db.on and rival() then ns.db.on = false; say("Bagnon is on and does the same, so Baglight rests. Turn it on in the menu to choose.") end
	ns.Start()
	ns.Take()
end)
ns.Menu({ name = "Baglight", order = 3.5, db = function() return ns.db end, { function() return ns.db.on and "Turn off" or "Turn on" end, function() ns.Switch() end }, { "Options", function() ns.ToggleOptions() end }, { "Help", function() ns.ShowHelp() end } })
