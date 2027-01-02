-- The options menu: /lootlight, or the Options button on the list.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.42.4"
local W, ROW = 500, 24
local panel, host, y -- host: the page that is being filled
local refresh = {}

local function label(font, x, str)
	local t = host:CreateFontString(nil, "OVERLAY", font)
	t:SetPoint("LEFT", host, "TOPLEFT", x, y - ROW / 2)
	t:SetText(str)
	return t
end
local function button(str, width, x, fn)
	local b = CreateFrame("Button", nil, host, "UIPanelButtonTemplate")
	b:SetSize(width, 20)
	b:SetPoint("LEFT", host, "TOPLEFT", x, y - ROW / 2)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end
local function check(key, str, after)
	local b = CreateFrame("Button", nil, host)
	b:SetSize(W - 32, ROW)
	b:SetPoint("TOPLEFT", 16, y)
	local box = b:CreateTexture(nil, "BORDER")
	box:SetSize(24, 24); box:SetPoint("LEFT", -3, 0)
	box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
	local mark = b:CreateTexture(nil, "ARTWORK")
	mark:SetAllPoints(box)
	mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
	local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	t:SetPoint("LEFT", 26, 0)
	t:SetText(str)
	b:SetScript("OnClick", function()
		ns.db[key] = not ns.db[key]
		mark:SetShown(ns.db[key])
		if after then after() end
	end)
	refresh[#refresh + 1] = function() mark:SetShown(ns.db[key]) end
	y = y - ROW
end

local function build()
	panel = CreateFrame("Frame", "LootlightOptions", UIParent)
	panel:SetPoint("CENTER")
	panel:SetFrameStrata("DIALOG")
	panel:EnableMouse(true)
	ns.GameFrame(panel, "Lootlight options", function() panel:Hide() end)
	panel:SetSize(W, 400)
	local pages, deep = ns.Tabs(panel, { "Rolls", "Tooltips", "Bags", "Vendor, mail", "More" }, W, -32), 0
	local function page(i) host, y = pages[i], -68 end
	page(1)
	label("GameFontHighlightSmall", 18, "Judge loot for")
	local pick
	local function name()
		local s = ns.Spec()
		return s and ((ns.db.spec or #ns.Specs[ns.class] == 1) and "" or "Auto: ") .. s.name or "-"
	end
	pick = button("", 160, W - 176, function()
		-- Automatic, then each choice, then automatic again.
		local list, at = ns.Specs[ns.class], 0
		if not list or #list == 1 then return end
		for i, s in ipairs(list) do if s.key == ns.db.spec then at = i end end
		ns.db.spec = list[at + 1] and list[at + 1].key or nil
		pick:SetText(name())
		ns.Draw()
		if ns.NewVerdicts then ns.NewVerdicts() end
	end)
	refresh[#refresh + 1] = function() pick:SetText(name()) end
	y = y - ROW - 2
	label("GameFontHighlightSmall", 18, "And keep gear for")
	local pick2
	local function name2()
		local s = ns.Second()
		if ns.db.spec2 == "none" then return "Nothing else" end
		return (ns.db.spec2 and "" or "Auto: ") .. (s and s.name or ns.db.spec2 and "the same" or "2nd talent set")
	end
	pick2 = button("", 160, W - 176, function()
		-- By the second talent set, then each choice, then nothing.
		local list, at = ns.Specs[ns.class], 0
		if not list or #list == 1 then return end
		for i, s in ipairs(list) do if s.key == ns.db.spec2 then at = i end end
		if ns.db.spec2 == "none" then ns.db.spec2 = nil
		else
			local now, new = ns.Spec(), list[at + 1]
			if new and now and new.key == now.key then new = list[at + 2] end
			ns.db.spec2 = new and new.key or "none"
		end
		pick2:SetText(name2())
		ns.Draw()
		if ns.NewVerdicts then ns.NewVerdicts() end
	end)
	refresh[#refresh + 1] = function() pick2:SetText(name2()) end
	y = y - ROW - 2
	label("GameFontHighlightSmall", 18, "Materials others can use")
	local pick3
	local LEAST = { 500, 2000, 10000 } -- the same for all characters
	local function name3()
		local n = LootlightAccount and LootlightAccount.profit
		return n and "Sell if over " .. (n >= 10000 and n / 10000 .. "g" or n / 100 .. "s") or "Send them"
	end
	pick3 = button("", 160, W - 176, function()
		LootlightAccount = LootlightAccount or {}
		local at = 0
		for i, n in ipairs(LEAST) do if n == LootlightAccount.profit then at = i end end
		LootlightAccount.profit = LEAST[at + 1]
		pick3:SetText(name3())
		ns.Redraw()
	end)
	refresh[#refresh + 1] = function() pick3:SetText(name3()) end
	y = y - ROW - 8
	check("rolls", "Show the list when loot is rolled for")
	check("every", "At a roll, also say when it is not for me", ns.Draw)
	check("own", "At a roll, Need only for my own kind of armor", ns.Draw)
	check("ask", "\"Ask\" button at a roll: may I need it?", ns.Draw)
	check("history", "Remember who rolled what")
	check("quest", "Help me choose quest rewards")
	check("loot", "Show upgrades I find in a loot window")
	check("chat", "Say it in the chat too")
	ns.Bell(host, "sound", 1, -16, y - ROW / 2)
	check("sound", "Sound when it is an upgrade")
	deep = math.min(deep, y)
	page(2)
	check("tip", "Line in item tooltips")
	check("keep", "Also for other things: keep it or not, and why")
	check("source", "Who drops it, where and how often")
	check("notes", "Count what enemies drop, and show my own numbers")
	check("makes", "What a material is used for")
	check("recipes", "Tell me of recipes my professions can use")
	check("levels", "Item level on worn gear, also when I inspect", function() ns.Marks() end)
	check("marks", "Item level, and arrows for better or worse, in bags", function() ns.Marks() end)
	check("boe", "And BoE on gear that isn't bound yet", function() ns.Marks() end)
	deep = math.min(deep, y)
	page(3)
	check("beside", "The bag list beside the vendor, mail or bank", function() ns.PlaceBags() end)
	check("room", "Warn when the bags fill up")
	check("wear", "Put on clear upgrades that are bound to me")
	check("bare", "And BoE gear where I wear nothing at all")
	check("drop", "Bags full: show the cheapest thing to throw away")
	check("scrap", "Delete button for leftovers of finished quests")
	check("bless", "What to take for Blood Shards")
	check("bank", "Show what to take out when I open my bank")
	check("noted", "Say at login what my other characters now know")
	deep = math.min(deep, y)
	page(4)
	check("under", "\"My bags\" button under the vendor", ns.VendorButton)
	check("shop", "Show what can go when I open a vendor")
	check("sell", "Sell my worse gear when I open a vendor")
	check("never", "And gear that is bound and not for my class (red X)")
	check("junk", "Sell grey junk when I open a vendor")
	check("repair", "Repair my gear when a vendor can")
	check("learn", "Learn from what I sell and buy back")
	check("purse", "Count what I sell and pay for repairs", ns.Redraw)
	check("auction", "Show what to sell at the Auction House")
	check("market", "Auction House prices, if you have Auctionator")
	check("post", "Show what my other characters can use at a mailbox")
	deep = math.min(deep, y)
	page(5)
	check("lock", "Lock the list in place", ns.Lock)
	check("mini", "Menu button by the minimap", function() ns.ShareButton() end)
	check("frame", "Frame like the game's own windows", function() ns.WearFrames() end)
	deep = math.min(deep, y)
	host, y = panel, deep - 10
	button("Check my bags", 146, 16, function() panel:Hide(); ns.ShowBags() end)
	button("Who rolled what", 146, 176, function() panel:Hide(); ns.ToggleRolls() end)
	button("Help", 146, 336, function() panel:Hide(); ns.ToggleHelp() end)
	y = y - ROW - 4
	button("Show an example", 146, 16, ns.Test)
	button("Reset position", 146, 176, function() ns.Place(true) end)
	button("Copy notes", 146, 336, function() LightNotes.Show() end)
	y = y - 16
	local v = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -12, 12)
	v:SetText("v" .. ns.VERSION)
	panel:SetSize(W, -y + ROW + 12)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "LootlightOptions") end
end

function ns.ToggleOptions()
	if not ns.db then return end
	if panel and panel:IsShown() then return panel:Hide() end
	if not panel then build() end
	for _, f in ipairs(refresh) do f() end
	panel:Show()
end
-- The game's own addon list by the minimap.
function Lootlight_OnCompartment() if ns.db then ns.ToggleOptions() end end
ns.Menu({ name = "Lootlight", order = 3, db = function() return ns.db end,
	{ "My bags", function() ns.ToggleBags() end }, { "Options", function() ns.ToggleOptions() end }, { "Help", function() ns.ToggleHelp() end } })
