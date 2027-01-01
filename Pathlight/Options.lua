-- Pathlight's options. Copyright (C) 2026, GPL-3.0-only. Built the first time it is opened.
local ADDON, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.28.0"
local COL, GAP, ROW = 340, 20, 23 -- column width, space round the columns, row height
local W = COL * 2 + GAP * 3
local panel, x, y
local refresh = {} -- one per control: shows its saved value

local function text(font, left, str)
	local t = panel:CreateFontString(nil, "OVERLAY", font)
	t:SetPoint("TOPLEFT", left, y)
	t:SetText(str)
	return t
end

-- Text centred on the height of the current row.
local function label(font, left, str)
	local t = panel:CreateFontString(nil, "OVERLAY", font)
	t:SetPoint("LEFT", panel, "TOPLEFT", left, y - ROW / 2)
	t:SetText(str)
	return t
end

local function heading(str)
	text("GameFontNormal", x, str)
	y = y - 22
end

-- The game's own tick box: its frame is drawn thick enough to survive any UI scale.
local function check(key, str, note, after)
	local b = CreateFrame("Button", nil, panel)
	b:SetSize(COL, ROW)
	b:SetPoint("TOPLEFT", x, y)
	local box = b:CreateTexture(nil, "BORDER")
	box:SetSize(24, 24)
	box:SetPoint("LEFT", -3, 0)
	box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
	local mark = b:CreateTexture(nil, "ARTWORK")
	mark:SetAllPoints(box)
	mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
	local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	t:SetPoint("LEFT", 26, 0)
	t:SetText(str)
	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 1, 1, 0.08)
	b:SetScript("OnClick", function()
		ns.db[key] = not ns.db[key]
		mark:SetShown(ns.db[key])
		if after then after() else ns.Refresh() end
	end)
	refresh[#refresh + 1] = function() mark:SetShown(ns.db[key]) end
	y = y - ROW
	if note then
		text("GameFontHighlightSmall", x + 26, note):SetTextColor(0.65, 0.65, 0.65)
		y = y - 18
	end
end

local function button(str, width, left, fn)
	local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	b:SetSize(width, 20)
	b:SetPoint("LEFT", panel, "TOPLEFT", left, y - ROW / 2)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end

-- A value with - and + beside it.
local function stepper(key, str, low, high, step, show, after)
	label("GameFontHighlightSmall", x + 2, str)
	local value
	local function set(d)
		local v = math.max(low, math.min(high, ns.db[key] + d))
		ns.db[key] = math.floor(v * 100 + 0.5) / 100
		value:SetText(show(ns.db[key]))
		after()
	end
	button("-", 24, x + COL - 110, function() set(-step) end)
	button("+", 24, x + COL - 24, function() set(step) end)
	value = label("GameFontNormalSmall", x + COL - 86, "")
	value:SetWidth(62)
	refresh[#refresh + 1] = function() value:SetText(show(ns.db[key])) end
	y = y - ROW - 2
end

local memory
local function build()
	panel = CreateFrame("Frame", "PathlightOptions", UIParent)
	panel:SetPoint("CENTER")
	panel:SetFrameStrata("DIALOG")
	panel:SetClampedToScreen(true)
	panel:SetMovable(true)
	panel:EnableMouse(true)
	panel:RegisterForDrag("LeftButton")
	panel:SetScript("OnDragStart", panel.StartMoving)
	panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
	ns.GameFrame(panel, "Pathlight options", function() panel:Hide() end)

	-- Left column.
	local top = -34
	x, y = GAP, top
	heading("Quests")
	check("take", "Accept quests on my path")
	check("hand", "Hand in finished quests", "Hold Shift at an NPC to do it yourself.")
	check("groups", "Include group quests", nil, ns.Rescan)
	check("groupLog", "Show group quests I took myself", "Marked (group). Turned off, they are left out.", ns.Refresh)
	check("gain", "Say when a quest or its chain has an upgrade for me", "Needs Lootlight, which judges the gear.", ns.Refresh)
	stepper("low", "Take quests up to this far below me", 0, 9, 1,
		function(v) return v == 1 and "1 level" or v .. " levels" end, ns.Rescan)
	y = y - 12
	heading("Dungeons")
	check("dungeons", "Put dungeon quests on the levelling path", nil, ns.Rescan)
	check("hideIn", "Hide Pathlight inside dungeons and raids", "/path shows it anyway. A dungeon's own list stays.", ns.Refresh)
	check("prequests", "Grey quests that open dungeon quests", "Only in a dungeon's own list, under Sections.")
	y = y - 12
	heading("Travel")
	check("fly", "Use flights, zeppelins and boats when they are quicker")
	check("flyTime", "Flight times, and the time left in the air", nil, ns.Refresh)
	check("danger", "Warn in zones far above my level", nil, ns.Refresh)
	check("strong", "Name strong enemies close to my quest", nil, ns.Refresh)
	check("sailTime", "When the zeppelin comes (learned on your rides)", nil, ns.Refresh)
	check("flyPin", "Pin on the flight map where to fly")
	check("autoFly", "Take that flight for me", "Hold Shift at the flight master to choose yourself.")
	check("paths", "Pick up new flight paths I pass close by")
	check("streets", "Lead me along the streets out of a city", nil, ns.Refresh)
	check("passes", "Lead me to the pass when I walk to another zone", nil, ns.Refresh)
	check("hills", "Lead me round hills to a quest", nil, ns.Refresh)
	check("sell", "Stop at a shop close by before a long way", "When bags fill with junk or gear needs repair.", ns.Refresh)
	check("books", "Library books close to my path", "Any class can hand them in. Rewards after 10, 20, 25 and 35 books.", ns.Refresh)
	check("rested", "Remind me when my sleeping bag's bonus runs out", "5 minutes before, if you carry the bag.")
	check("setHome", "Remind me to make the route's inns my home", nil, ns.Refresh)
	check("hearth", "Suggest the Hearthstone when it saves a long way")
	local bottom = y

	-- Right column.
	x, y = GAP * 2 + COL, top
	heading("Showing the way")
	check("arrow", "Arrow")
	check("ring", "Ring instead of the arrow while I am in the quest area", nil, ns.Refresh)
	check("corpse", "Point the arrow to my corpse when I die")
	check("map", "Pins on the main map")
	check("miniPin", "Pin on the minimap where the arrow leads", nil, function() ns.MiniStale(); ns.Refresh() end)
	check("mini", "Menu button by the minimap", nil, function() ns.ShareButton() end)
	check("frame", "Frame like the game's own windows", nil, function() ns.WearFrames() end)
	check("caves", "Entrances to caves and mines on the main map")
	check("tips", "Tips under each step")
	if type(PathlightVoice) == "table" then check("speak", "Button that reads the tip aloud", "In English. Click again to stop.", ns.Voice) end
	check("odds", "How often things drop, as players counted it", nil, ns.Refresh)
	check("roam", "Hunt spread-out animals on the way to other work")
	check("first", "Finish nearby quests before going back to town", "Then you hand them all in at once.", ns.Refresh)
	check("passing", "Hand in finished quests when I come past", "Also when the route has them at a later stop.", ns.Refresh)
	check("item", "Button for quest items to use")
	check("findButton", "Button that targets the animals I hunt", "The nearest one that is alive.", ns.Refresh)
	check("findSound", "Ping when it finds one of few in a wide area", "Once for each animal.")
	check("alert", "Alerts: junk to sell, shop sold out, wrong zeppelin")
	y = y - 12
	heading("Who to talk to")
	check("npcButton", "Button that targets them")
	check("face", "Their face on the button, and that of animals I hunt", nil, function() ns.NewFace(); ns.FindButton(nil); ns.Refresh() end)
	check("star", "Put a star over them, and over animals I hunt", nil, function() ns.NewFace(); ns.FindButton(nil); ns.Refresh() end)
	check("npcPlate", "Symbol over their nameplate")
	check("beacon", "The game's own marker where they stand", "From 50 m away. Never replaces a pin you set.", ns.Refresh)
	y = y - 12
	heading("Size and place")
	check("lock", "Lock the window, arrow and item button in place", nil, ns.Lock)
	local percent = function(v) return ("%d%%"):format(v * 100 + 0.5) end
	stepper("winScale", "Window size", 0.6, 1.6, 0.1, percent, ns.Rescale)
	stepper("arrowScale", "Arrow size", 0.5, 2, 0.1, percent, ns.Rescale)
	stepper("itemScale", "Item button size", 0.5, 2, 0.1, percent, ns.PlaceItem)
	if ns.Language then -- for all the Light addons at once
		local lang
		lang = button(ns.Language(), 150, x + 2, function() ns.SwapLanguage(); lang:SetText(ns.Language()) end)
		refresh[#refresh + 1] = function() lang:SetText(ns.Language()) end
		y = y - ROW
	end

	y = math.min(bottom, y) - 12
	button("List my quests in chat", 170, GAP, ns.ListLog)
	button("Reset positions", 130, GAP + 180, ns.ResetPlaces)
	if ns.Pad then button("Make action bar macros", 160, GAP * 2 + COL, function() ns.MakeMacros() end)
	else button("Abandon grey quests...", 160, GAP * 2 + COL, function() ns.AskAbandon() end) end
	memory = label("GameFontDisableSmall", x, "")
	memory:SetWidth(COL)
	memory:SetJustifyH("RIGHT")
	panel:SetSize(W, -y + ROW + 12)
end

-- For a controller: Pathlight's two buttons as macros, to put on an action bar.
function ns.MakeMacros()
	if InCombatLockdown and InCombatLockdown() then return ns.Say("not during a fight.") end
	if not (CreateMacro and GetMacroIndexByName) then return ns.Say("this game can't make macros.") end
	for _, m in ipairs({ { "PathTarget", "PathlightFindButton", "Ability_Hunter_SniperShot" }, { "PathUse", "PathlightItemButton", "INV_Misc_Bag_08" } }) do
		-- Down and up: the button acts on one of the two, by the player's setting.
		local body = ("/click %s LeftButton 1\n/click %s LeftButton 0"):format(m[2], m[2])
		local at = readable(GetMacroIndexByName(m[1])) or 0
		local ok, id
		if at > 0 then ok, id = pcall(EditMacro, at, m[1], m[3], body) else ok, id = pcall(CreateMacro, m[1], m[3], body) end
		if not (ok and id) then return ns.Say("could not make the macros: the macro list may be full.") end
	end
	ns.Say("made two macros, PathTarget and PathUse. Drag them from the macro window (General) to an action bar.")
end

-- The grey quests, each with a box: ticked goes, and only once the button is pressed.
local greys, lineOf = nil, {}
local function count()
	local n = 0
	for _, l in ipairs(lineOf) do if l:IsShown() and l.e and not l.e.lock and l:GetChecked() then n = n + 1 end end
	greys.go:SetText(n == 0 and "Abandon" or ("Abandon %d"):format(n))
	greys.go:SetEnabled(n > 0)
end
-- What a quest gives in the end can take the game a moment to fetch: looked at again up to five times.
local function gains(tries)
	local more = false
	for _, l in ipairs(lineOf) do
		local e = l:IsShown() and l.e
		if e then
			local bag, late
			if not e.lock then bag, late = ns.BagReward(e.q) end
			if bag then -- the game only now knows the reward
				e.why, e.lock = bag, true
				l:SetChecked(false)
				l:SetEnabled(false)
				l:SetAlpha(0.35)
				l.str:SetText(e.title .. "  |cff66bb66" .. e.why .. "|r")
			end
			local best, waiting = ns.Gain(e)
			more = more or waiting or late
			if best and not (e.gain and e.gain.link == best.link) then
				if not e.why and not e.gain then l:SetChecked(false) end -- worth a second thought
				e.gain = best
				l.str:SetText(e.title .. "  " .. best.link .. (e.why and "  |cff" .. (e.lock and "66bb66" or "ffd100") .. e.why .. "|r" or ""))
			end
		end
	end
	count()
	if more and tries > 1 then C_Timer.After(0.8, function() if greys:IsShown() then gains(tries - 1) end end) end
end
function ns.AskAbandon()
	local list = ns.GreyQuests()
	if #list == 0 then return ns.Say("no grey quests in your log.") end
	if not greys then
		greys = CreateFrame("Frame", "PathlightGreys", panel)
		greys:SetPoint("CENTER")
		greys:SetFrameStrata("FULLSCREEN_DIALOG")
		greys:EnableMouse(true)
		local bg = greys:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0.05, 0.05, 0.07, 0.98)
		local t = greys:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		t:SetPoint("TOPLEFT", 16, -14)
		t:SetText("Grey quests in your log")
		local s = greys:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		s:SetPoint("TOPLEFT", 16, -34)
		s:SetText("Ticked ones are abandoned, with their quest items. Locked ones you still need. Hold the mouse over one for more.")
		local function press(str, left)
			local b = CreateFrame("Button", nil, greys, "UIPanelButtonTemplate")
			b:SetSize(120, 22)
			b:SetPoint("BOTTOMLEFT", left, 12)
			b:SetText(str)
			return b
		end
		greys.go = press("Abandon", 16)
		greys.go:SetScript("OnClick", function()
			local go = {}
			for _, l in ipairs(lineOf) do if l:IsShown() and l.e and not l.e.lock and l:GetChecked() then go[#go + 1] = l.e end end
			greys:Hide()
			ns.Abandon(go, function(n) ns.Say(("%d grey %s abandoned."):format(n, n == 1 and "quest" or "quests")) end)
		end)
		press("Cancel", 146):SetScript("OnClick", function() greys:Hide() end)
	end
	for i, e in ipairs(list) do
		local l = lineOf[i]
		if not l then
			l = CreateFrame("CheckButton", nil, greys, "UICheckButtonTemplate")
			l:SetSize(22, 22)
			l:SetPoint("TOPLEFT", 14, -52 - (i - 1) * 22)
			l:SetScript("OnClick", count)
			l:SetMotionScriptsWhileDisabled(true)
			l:SetHitRectInsets(0, -500, 0, 0) -- the whole line
			l:SetScript("OnEnter", function(self)
				local e = self.e
				if not (GameTooltip and e) then return end
				GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
				ns.TipText(GameTooltip, e.title)
				if e.part then ns.AddLine(GameTooltip, "Part of: " .. e.part, 1, 1, 1) end
				for _, t in ipairs(e.about) do ns.AddLine(GameTooltip, t, 0.7, 0.7, 0.7) end
				if e.to then ns.AddLine(GameTooltip, "Leads to: " .. e.to, 0.4, 0.9, 0.4) end
				if e.gain then
					ns.AddLine(GameTooltip, "Good for you: " .. e.gain.link .. " (" .. e.gain.text .. ")", 1, 1, 1)
					if e.gain.quest then ns.AddLine(GameTooltip, "You get it from: " .. e.gain.quest, 0.7, 0.7, 0.7) end
				end
				if not e.why then ns.AddLine(GameTooltip, "Opens nothing you still need.", 1, 0.82, 0)
				elseif e.trade and not e.lock then ns.AddLine(GameTooltip, ns.HasTrade(e.trade) and "A quest for your " .. e.trade .. "." or "A quest for " .. e.trade .. ", which you don't have.", 1, 0.82, 0)
				elseif not e.lock then ns.AddLine(GameTooltip, "Not in Pathlight's routes, so it can't say what it is for.", 1, 0.82, 0) end
				GameTooltip:Show()
			end)
			l:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
			l.str = l:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			l.str:SetPoint("LEFT", l, "RIGHT", 4, 0)
			lineOf[i] = l
		end
		l.e = e
		l:SetChecked(not e.why)
		l:SetEnabled(not e.lock)
		l:SetAlpha(e.lock and 0.35 or 1)
		l.str:SetText(e.title .. (e.why and "  |cff" .. (e.lock and "66bb66" or "ffd100") .. e.why .. "|r" or ""))
		l:Show()
	end
	for i = #list + 1, #lineOf do lineOf[i]:Hide() end
	greys:SetSize(580, 52 + #list * 22 + 48)
	greys:Show()
	gains(5)
end

function ns.HideOptions() if greys then greys:Hide() end if panel then panel:Hide() end end
function ns.ToggleOptions()
	ns.HideMenu()
	if not panel then build() elseif panel:IsShown() then panel:Hide(); return end
	for i = 1, #refresh do refresh[i]() end
	memory:SetText("v" .. ns.VERSION)
	if UpdateAddOnMemoryUsage and GetAddOnMemoryUsage then
		UpdateAddOnMemoryUsage()
		memory:SetText(("Memory in use: %.1f MB    v%s"):format(GetAddOnMemoryUsage(ADDON) / 1024, ns.VERSION))
	end
	panel:Show()
end
