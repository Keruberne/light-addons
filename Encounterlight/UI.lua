-- The window: one boss at a time, the list of dungeons and the options.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local readable = ns.readable
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.14.3"
local DEFAULTS = { stats = true, ready = true, trash = true, way = true, target = true, mana = true, alert = true, kick = true, sound = true, alertMobs = true, record = true, mini = true, frame = true, lock = false, scale = 1 } 
local W, PAD = 420, 14
local TANKS = { DRUID = true, WARRIOR = true, PALADIN = true }

function ns.Say(msg) print("|cffe0a060Encounterlight:|r " .. msg) end

local function frame(name, parent, w, h, title, close)
	local f = CreateFrame("Frame", name, parent)
	f:SetSize(w, h)
	f:SetClampedToScreen(true)
	f:EnableMouse(true)
	ns.GameFrame(f, title, close)
	return f
end
local function text(parent, font, w)
	local s = parent:CreateFontString(nil, "OVERLAY", font)
	if w then s:SetWidth(w); s:SetJustifyH("LEFT"); s:SetSpacing(2) end
	return s
end
local function press(parent, str, w, fn)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w, 18)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end

local win = frame("EncounterlightFrame", UIParent, W, 100, "Encounterlight", function() ns.Toggle() end)
win:SetFrameStrata("MEDIUM")
win:SetMovable(true)
win:RegisterForDrag("LeftButton")
win:Hide()
win:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
local function hold() -- by its top left corner, so that only the lower edge moves with the text
	local x, y = win:GetLeft(), win:GetTop()
	if not (x and y) then return end
	win:ClearAllPoints()
	win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	ns.db.at = { x, y }
end
win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); hold(); ns.Refresh() end)
local head = text(win, "GameFontNormalSmall", W - 2 * PAD - 196)
head:SetPoint("TOPLEFT", PAD, -31)
local title = text(win, "GameFontNormal", W - 2 * PAD)
title:SetPoint("TOPLEFT", PAD, -54)
local body = text(win, "GameFontHighlightSmall", W - 2 * PAD)
body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
local stat = text(win, "GameFontDisableSmall", W - 2 * PAD) -- the run so far (Run.lua)
stat:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -6)
local ready = text(win, "GameFontHighlightSmall", W - 2 * PAD)
ready:SetPoint("BOTTOMLEFT", PAD, 35)
local mana = text(win, "GameFontHighlightSmall", W - 2 * PAD) -- the healer's; never measured, for its text may be secret
mana:SetPoint("BOTTOMLEFT", PAD, 35)
mana:SetHeight(14)
local manaOn = false
press(win, "Options", 58, function() ns.ToggleOptions() end):SetPoint("TOPRIGHT", -PAD + 2, -28)
press(win, "Dungeons", 66, function() ns.ToggleList() end):SetPoint("TOPRIGHT", -PAD - 60, -28)
local toLoot = press(win, "Journal", 56, function() local at = ns.look or ns.db.run; ns.OpenJournal(at.part, math.min(at.page, #ns.All[at.part])) end)
toLoot:SetPoint("TOPRIGHT", -PAD - 130, -28)

---------------------------------------------------------------- what is on it
-- Reading at home: ns.look = { part, page }. In a dungeon: ns.db.run.
local function place()
	if ns.look then return ns.look end
	if ns.inside then return ns.db.run end
end
local function turn(d)
	local at = place()
	if not (at and at.part) then return end
	at.page = math.max(0, math.min(#ns.All[at.part] + 1, at.page + d))
	ns.Refresh()
end
local back = press(win, "Back", 50, function() turn(-1) end)
back:SetPoint("BOTTOMLEFT", PAD, 11)
local on = press(win, "Next", 50, function() turn(1) end)
on:SetPoint("BOTTOMLEFT", PAD + 53, 11)
local dead = press(win, "It is dead", 76, function()
	local at = ns.inside and not ns.look and ns.db.run
	if at and at.part and ns.All[at.part][at.page] then ns.Killed(at.part, at.page); ns.Refresh() end
end)
dead:SetPoint("BOTTOMRIGHT", -PAD, 11)
local as = press(win, "", 112, function() local at = place(); ns.TurnRole(at and at.part and ns.All[at.part].raid); ns.Refresh() end) -- whose advice it gives
as:SetPoint("BOTTOMLEFT", PAD + 108, 11)
local toWay = press(win, "On the way", 84, function() ns.db.way = not ns.db.way; ns.Refresh() end) -- opens and closes the small window
toWay:SetPoint("BOTTOMLEFT", PAD + 224, 11)

local KIND = { opt = "optional", rare = "rare, not always there", event = "only with its quest" }
local function mine(s, raid) -- the notes say {you} for the tank who has the enemy
	local me = ns.Role(raid) == "Y"
	return (s:gsub("{your}", me and "your" or "the tank's"):gsub("{you}", me and "you" or "the tank"))
end
local raiding = false -- whether the page is about a raid
local function line(color, label, s) return ("|cff%s%s|r %s"):format(color, label, mine(s, raiding)) end
local BASICS = {
	Y = "Wait until the healer has mana. Hit every enemy once, so that none runs to the healer.",
	H = "Drink whenever you can, and say so when you need a moment. An enemy on you? Go to the tank, don't run away.",
	O = "Know before the pull which enemy is yours, and taunt when it is your turn. Else do damage, but below the main tank's threat.",
	S = "Let the tank hit first, and attack what the tank attacks. An enemy on you? Go to the tank, don't run away.",
}
local PLAIN = { Y = "Nothing special.", O = "Nothing special: do damage and be ready to take over.", H = "Nothing special: keep the tank healed.", S = "Nothing special: attack what the tank attacks." }
-- -> title, lines
function ns.Page(part, page, fight)
	local d = ns.All[part]
	local out = {}
	raiding = d.raid
	local role = ns.Role(d.raid)
	local called = d.raid and role == "Y" and "Main tank" or ns.RoleName[role]
	if page < 1 then
		out[1] = line("4de06a", called .. ":", BASICS[role])
		for _, s in ipairs(ns.Tools()) do out[#out + 1] = line("66ccff", "Yours -", s) end
		for _, s in ipairs(d.before) do out[#out + 1] = s end
		for _, s in ipairs(ns.db.trash and not ns.db.way and d.trash or {}) do out[#out + 1] = line("ff8040", "-", s) end
		if not d.checked then out[#out + 1] = "|cff999999These tips come from the original game. Some things may be different in Forever.|r" end
		return "Before you start", out
	end
	local b = d[page]
	if not b then
		local left, maybe = {}, {}
		for i, o in ipairs(d) do if not ns.Dead(part, i) then local t = o.kind and o.kind ~= "opt" and maybe or left; t[#t + 1] = o.name end end
		out[1] = ns.Role() == "Y" and "Well tanked!" or "Well done!"
		if not ns.look and #left > 0 then out[1] = out[1] .. " Still standing: " .. table.concat(left, ", ") .. "." end
		local told = not ns.look and ns.db.stats and ns.RunLine()
		if told then out[2] = "|cffffd100This run:|r " .. told .. "." end
		if not ns.look and #maybe > 0 then out[#out + 1] = "|cff999999Not always there, and I did not see it die: " .. table.concat(maybe, ", ") .. ".|r" end
		return "The end", out
	end
	if not fight then
		if b.W then out[#out + 1] = line("66ccff", "Way:", b.W) end
		if b.C then out[#out + 1] = line("ff8040", "Careful:", b.C) end
	end
	if b.A then out[#out + 1] = line("ffd100", "Boss:", b.A) end
	out[#out + 1] = line("4de06a", "You:", b[role] or PLAIN[role])
	for _, s in ipairs(b.class and b.class[select(2, UnitClass("player"))] or {}) do out[#out + 1] = line("d98cff", "Your class:", s) end
	-- Two tanks have to know of each other.
	if d.raid and not fight and (role == "Y" or role == "O") then
		out[#out + 1] = line("999999", role == "Y" and "Off tank:" or "Main tank:", (b[role == "Y" and "O" or "Y"] or "-"))
	end
	return ("%s%s"):format(b.name, not ns.look and ns.Dead(part, page) and "  |cff999999dead|r" or b.kind and "  |cff999999" .. KIND[b.kind] .. "|r" or ""), out
end
local placed = false
local function drawReady()
	local s, good
	if ns.db.ready and ns.inside and not ns.look and not ns.fight and not (InCombatLockdown and InCombatLockdown()) then s, good = ns.Ready() end
	ready:SetText(s and ("|cff%s%s|r"):format(good and "4de06a" or "ff8040", s) or "")
end
local size = 0
local function fit() -- the window as high as its words
	local told = ns.inside and not ns.look and ns.db.stats and ns.RunLine()
	stat:SetText(told and "This run: " .. told or "")
	ready:SetPoint("BOTTOMLEFT", PAD, manaOn and 51 or 35)
	local h = (manaOn and 16 or 0) + 56 + title:GetStringHeight() + 5 + body:GetStringHeight() + (told and stat:GetStringHeight() + 6 or 0) + 40 + (ready:GetText() and ready:GetText() ~= "" and ready:GetStringHeight() + 6 or 0)
	if math.abs(h - size) > 0.5 then size = h; win:SetHeight(h) end
end
function ns.DrawMana() -- twice a second
	local was = manaOn
	manaOn = win:IsShown() and not ns.look and ns.ManaLine(mana) or false
	if not manaOn then mana:SetText("") end
	if was ~= manaOn then fit() end
end
local ticking = false
local function tick() -- once a second, only in a dungeon with the window open
	ticking = false
	if not win:IsShown() or not ns.inside or not (ns.db.ready or ns.db.stats) then return end
	drawReady()
	fit()
	ticking = true
	C_Timer.After(1, tick)
end
-- The enemies on the way to the bosses, in a small window of its own. Beside the big one until it is dragged away.
local WW = 270
local way = frame("EncounterlightWay", win, WW, 60, "On the way", function() ns.db.way = false; ns.Refresh() end)
way:SetMovable(true)
way:RegisterForDrag("LeftButton")
way:Hide()
local function put()
	way:ClearAllPoints()
	if ns.db.wayAt then way:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.wayAt[1], ns.db.wayAt[2])
	else way:SetPoint("TOPRIGHT", win, "TOPLEFT", -4, 0) end
end
ns.PlaceWay = put
way:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
way:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local x, y = self:GetLeft(), self:GetTop()
	if x and y then ns.db.wayAt = { x, y }; put() end
end)
-- A window beside the big one, on the side with room: where it was dragged to, else right, else left (past the enemies on the way).
function ns.Beside(f, w, at)
	f:ClearAllPoints()
	if at then return f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[1], at[2]) end
	if not win:IsShown() then return f:SetPoint("CENTER", UIParent, "CENTER") end
	local left, right = win:GetLeft(), win:GetRight()
	local wide = left and right and UIParent:GetWidth() * UIParent:GetEffectiveScale() / win:GetEffectiveScale()
	if wide and wide - right < w + 6 and left > wide - right then
		f:SetPoint("TOPRIGHT", way:IsShown() and not ns.db.wayAt and left > WW + w + 10 and way or win, "TOPLEFT", -4, 0)
	else f:SetPoint("TOPLEFT", win, "TOPRIGHT", 4, 0) end
end
local wayText = text(way, "GameFontHighlightSmall", WW - 2 * PAD)
wayText:SetPoint("TOPLEFT", PAD, -31)
local function drawWay(d)
	toWay:SetShown(d ~= nil and ns.db.trash and #d.trash > 0)
	-- Not against a boss: then only the boss counts.
	if not (d and ns.db.trash and ns.db.way and #d.trash > 0) or ns.fight and not ns.look then return way:Hide() end
	local out = {}
	for _, s in ipairs(d.trash) do out[#out + 1] = (mine(s, d.raid):gsub("^([^:%.]+:)", "|cffff8040%1|r")) end
	wayText:SetText(table.concat(out, "\n"))
	way:SetHeight(wayText:GetStringHeight() + 44)
	if not way:IsShown() then put(); way:Show() end
end
function ns.Refresh()
	if not ns.db then return end
	local at = place()
	if not at or ns.inside and not ns.look and ns.hidden then return win:Hide() end
	if at.part then
		local d = ns.All[at.part]
		local t, out = ns.Page(at.part, at.page, ns.fight and not ns.look)
		head:SetText(d.name)
		title:SetText((at.page >= 1 and at.page <= #d and "|cff999999" .. at.page .. "/" .. #d .. "|r  " or "") .. t)
		body:SetText(table.concat(out, "\n"))
	else -- a dungeon with several parts
		head:SetText("Which part?")
		title:SetText("Which part are you in?")
		body:SetText("Pick it under Dungeons, or target the first boss: then it knows.")
	end
	drawWay(at.part and ns.All[at.part])
	toLoot:SetShown(at.part ~= nil)
	ns.DrawJournal()
	local raid = at.part and ns.All[at.part].raid
	local role, auto = ns.Role(raid)
	as:SetText((auto and "Auto: " or "") .. (raid and role == "Y" and "Main tank" or ns.RoleName[role]))
	back:SetEnabled(at.part ~= nil and at.page > 0)
	on:SetEnabled(at.part ~= nil and at.page <= #ns.All[at.part])
	dead:SetShown(ns.inside and not ns.look and at.part ~= nil and ns.All[at.part][at.page] ~= nil and not ns.Dead(at.part, at.page))
	drawReady()
	win:Show()
	fit()
	if not placed then placed = true; hold() end
	if not ticking then tick() end
end

---------------------------------------------------------------- the list of dungeons
local list, options
local rows = {}
local function choose(i)
	local mine = false
	for _, p in ipairs(ns.inside and ns.parts or {}) do mine = mine or p == i end
	if mine then
		ns.look = nil
		if ns.db.run.part ~= i then ns.db.run.part, ns.db.run.page = i, 0 end
	else ns.look = { part = i, page = 0 } end
	ns.hidden = false
	list:Hide()
	ns.Refresh()
end
function ns.ToggleList()
	if list and list:IsShown() then return list:Hide() end
	if options then options:Hide() end
	if not list then
		local half = math.ceil(#ns.All / 2)
		list = frame("EncounterlightList", UIParent, 490, 70 + half * 20, "Dungeons and raids", function() list:Hide() end)
		list:SetFrameStrata("HIGH")
		list.over = press(list, "Start this dungeon over", 160, function() ns.StartOver(); ns.look = nil; list:Hide(); ns.Refresh() end)
		list.over:SetPoint("BOTTOMLEFT", PAD, 11)
		for i in ipairs(ns.All) do
			local b = CreateFrame("Button", nil, list)
			b:SetSize(228, 18)
			b:SetPoint("TOPLEFT", PAD + (i > half and 234 or 0), -31 - ((i - 1) % half) * 20)
			b.str = text(b, "GameFontHighlightSmall")
			b.str:SetPoint("LEFT")
			local glow = b:CreateTexture(nil, "HIGHLIGHT")
			glow:SetAllPoints()
			glow:SetColorTexture(1, 1, 1, 0.1)
			b:SetScript("OnClick", function() choose(i) end)
			rows[i] = b
		end
	end
	ns.Beside(list, 490)
	list:SetScale(ns.db.scale)
	local level = readable(UnitLevel("player")) or 1
	for i, d in ipairs(ns.All) do
		local here = false
		for _, p in ipairs(ns.inside and ns.parts or {}) do here = here or p == i end
		local color = here and "66ccff" or level < d.low and "ff6040" or level > d.high and "999999" or "4de06a"
		rows[i].str:SetText(("|cff%s%s|r |cff999999%s%s|r"):format(color, d.name, d.raid and "raid" or d.levels, here and ", you are here" or ""))
	end
	list.over:SetShown(ns.inside and true or false)
	list:Show()
end

---------------------------------------------------------------- the options
-- The game's own pings as macros, for an action bar or a mouse button. Used with a key they point at what is under the mouse.
function ns.PingMacros()
	if InCombatLockdown and InCombatLockdown() then return ns.Say("not during a fight.") end
	if not (CreateMacro and GetMacroIndexByName) then return ns.Say("this game can't make macros.") end
	for _, m in ipairs({ { "PingAttack", "attack", "Ability_DualWield" }, { "PingWarning", "warning", "Ability_Creature_Cursed_02" }, { "PingHelp", "assist", "Spell_Holy_PrayerOfHealing" }, { "PingOnMyWay", "onmyway", "Ability_Rogue_Sprint" } }) do
		local at = readable(GetMacroIndexByName(m[1])) or 0
		local ok, id = true, at
		if at == 0 then ok, id = pcall(CreateMacro, m[1], m[3], "/ping " .. m[2]) end
		if not (ok and id) then return ns.Say("could not make the macros: the macro list may be full.") end
	end
	ns.Say("made four macros: PingAttack, PingWarning, PingHelp and PingOnMyWay. Drag them from the macro window (General) to an action bar.")
end
function ns.ToggleOptions()
	if options and options:IsShown() then return options:Hide() end
	if list then list:Hide() end
	if not options then
		options = frame("EncounterlightOptions", UIParent, 326, 458, "Encounterlight options", function() options:Hide() end)
		options:SetFrameStrata("HIGH")
		for i, o in ipairs({ { "auto", "Open by itself in a dungeon" }, { "ready", "Say when the group is ready, or I need to drink" }, { "stats", "Time, experience and money of this run" }, { "trash", "Tips for the enemies on the way" },
			{ "target", "Jump to the boss I target" }, { "mana", "Healer's mana, and a warning when it is almost gone" }, { "alert", "Big warning when a boss casts" }, { "sound", "With a sound" }, { "alertMobs", "Also when other enemies cast (needs name plates)" }, { "kick", "Tell me whether I interrupted a cast" }, { "record", "Note when bosses cast, for later warnings" }, { "mini", "Menu button by the minimap" }, { "frame", "Frame like the game's own windows" }, { "lock", "Lock the window in place" } }) do
			local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
			c:SetSize(22, 22)
			c:SetPoint("TOPLEFT", 12, -6 - i * 24)
			c:SetChecked(ns.db[o[1]])
			c:SetScript("OnClick", function(self) ns.db[o[1]] = self:GetChecked() and true or false; if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end ns.Listen(); ns.Refresh() end)
			local s = text(c, "GameFontHighlightSmall")
			s:SetPoint("LEFT", c, "RIGHT", 4, 0)
			s:SetText(o[2])
			if o[1] == "sound" then ns.Bell(options, "sound", 1, -14, -17 - i * 24) end
		end
		local num = text(options, "GameFontHighlightSmall")
		num:SetPoint("BOTTOMLEFT", 76, 18)
		local function set(d)
			ns.db.scale = math.max(0.7, math.min(2.5, math.floor((ns.db.scale + d) * 10 + 0.5) / 10))
			num:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
			ns.Place()
		end
		press(options, "-", 24, function() set(-0.1) end):SetPoint("BOTTOMLEFT", 14, 14)
		press(options, "+", 24, function() set(0.1) end):SetPoint("BOTTOMLEFT", 42, 14)
		press(options, "Reset position", 100, function() ns.db.at, ns.db.wayAt, ns.db.journalAt = nil, nil, nil; ns.Place(); ns.PlaceWay(); ns.Refresh() end):SetPoint("BOTTOMLEFT", 142, 14)
		num:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
		press(options, "Ping macros", 100, function() ns.PingMacros() end):SetPoint("BOTTOMLEFT", 14, 62)
		press(options, "Test and move the warning", 170, function() ns.TestAlert() end):SetPoint("BOTTOMLEFT", 14, 38)
		press(options, "Copy boss times", 116, function() ns.ShowTimes() end):SetPoint("BOTTOMLEFT", 190, 38)
		local v = text(options, "GameFontDisableSmall")
		v:SetPoint("BOTTOMRIGHT", -12, 17)
		v:SetText("v" .. ns.VERSION)
	end
	ns.Beside(options, 326)
	options:Show()
end
function ns.Place()
	win:SetScale(ns.db.scale)
	win:ClearAllPoints()
	if ns.db.at then win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.at[1], ns.db.at[2])
	else win:SetPoint("LEFT", UIParent, "LEFT", 60, 160); placed = false end
end
function ns.Toggle(quiet)
	if not ns.db then return end
	if win:IsShown() then
		ns.look, ns.hidden = nil, true
		win:Hide()
		if list then list:Hide() end
		if options then options:Hide() end
		if not quiet then ns.Say(ns.Pad and "hidden. The addon list by the minimap brings it back." or ns.db.mini and Minimap and "hidden. The minimap button brings it back." or "hidden. /encounterlight brings it back.") end
	elseif ns.inside then ns.hidden = false; ns.Refresh()
	else ns.ToggleJournal() end -- outside: to read
end

---------------------------------------------------------------- when to look
local function enter()
	local was = ns.inside
	if ns.Enter() then
		ns.RunIn()
		if not was then ns.hidden, ns.look = not ns.db.auto, nil end
	else
		ns.RunOut()
		if was then ns.look, ns.fight = nil, nil; win:Hide() end
	end
	ns.Listen()
	ns.Refresh()
end
local function show(p, i) -- the page of a boss
	local run = ns.db.run
	if run.part == p and run.page == i then return false end
	run.part, run.page = p, i
	return true
end
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e, a, b, c, d, g)
	if e == "PLAYER_LOGIN" then
		EncounterlightDB = EncounterlightDB or {}
		ns.db = EncounterlightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		-- Until 0.4.0 it was for tanks only, and stayed closed for the other classes.
		if ns.db.auto == nil or not ns.db.forAll and not TANKS[select(2, UnitClass("player"))] then ns.db.auto = true end
		ns.db.forAll = true
		ns.WearFrames()
		ns.Place()
		ns.PlaceButton()
		if C_AddOns and C_AddOns.IsAddOnLoaded and select(2, pcall(C_AddOns.IsAddOnLoaded, "Tanklight")) == true then
			ns.Say("this is the new name of Tanklight. The old one is still running: delete the folder Tanklight.")
		end
		for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "ENCOUNTER_START", "ENCOUNTER_END", "UNIT_DIED", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "CHAT_MSG_SYSTEM", "PLAYER_ROLES_ASSIGNED", "GROUP_ROSTER_UPDATE", "UPDATE_MOUSEOVER_UNIT", "LOOT_OPENED", "START_LOOT_ROLL", "CHAT_MSG_LOOT" }) do pcall(f.RegisterEvent, f, n) end
		enter()
	elseif e == "PLAYER_ROLES_ASSIGNED" or e == "GROUP_ROSTER_UPDATE" then if win:IsShown() then ns.Refresh() end
	elseif e == "PLAYER_ENTERING_WORLD" then
		enter()
		C_Timer.After(2, enter) -- the game may name the dungeon a moment late
	elseif e == "CHAT_MSG_SYSTEM" then -- "Wailing Caverns has been reset."
		a = readable(a)
		if type(a) == "string" and INSTANCE_RESET_SUCCESS and not ns.inside then
			local name = a:match("^" .. INSTANCE_RESET_SUCCESS:gsub("([%.%-%(%)])", "%%%1"):gsub("%%s", "(.+)") .. "$")
			if name then ns.db.run = nil end
		end
	elseif not ns.inside then return
	elseif e == "ENCOUNTER_START" then
		local p, i = ns.Find(readable(a), readable(b))
		if p then show(p, i); ns.fight, ns.look = true, nil; ns.Refresh() end
	elseif e == "ENCOUNTER_END" then
		ns.fight = nil
		local p, i = ns.Find(readable(a), readable(b))
		local won = readable(g)
		if p and (won == 1 or won == true) then ns.Killed(p, i) end
		ns.Refresh()
	elseif e == "UNIT_DIED" then
		if ns.Death(a) then ns.fight = nil; ns.Refresh() elseif readable(a) == nil and ns.Body("target") then ns.Refresh() end
	elseif e == "UPDATE_MOUSEOVER_UNIT" then if ns.Body("mouseover") then ns.Refresh() end
	elseif e == "LOOT_OPENED" then if ns.Loot() then ns.Refresh() end
	elseif e == "START_LOOT_ROLL" then if GetLootRollItemLink and ns.Looted(GetLootRollItemLink(a)) then ns.Refresh() end
	elseif e == "CHAT_MSG_LOOT" then if ns.Looted(a) then ns.Refresh() end
	elseif e == "PLAYER_TARGET_CHANGED" then
		if ns.Body("target") then return ns.Refresh() end
		if not ns.db.target or ns.fight or not readable(UnitExists("target")) then return end
		local p, i = ns.Find(nil, readable((UnitName("target"))))
		if p and not ns.Dead(p, i) and show(p, i) then ns.Refresh() end
	else -- a fight begins or ends: the ready line
		if e == "PLAYER_REGEN_ENABLED" then ns.Body("target") end -- names can be read again
		ns.Refresh()
	end
end)
if not ns.Pad then
	SLASH_ENCOUNTERLIGHT1 = "/encounterlight"
	SLASH_ENCOUNTERLIGHT2 = "/encounter"
	SlashCmdList.ENCOUNTERLIGHT = function() ns.Toggle() end
end
function Encounterlight_OnCompartment() ns.Toggle() end -- the game's own addon list by the minimap
ns.HELP = { title = "Encounterlight help",
	{ head = "In a dungeon" },
	{ mark = "|cffffd100Small window|r", "The next boss: what you do as tank, healer or damage. It opens by itself" },
	{ mark = "|cffffd100On the way|r", "Dangerous enemies between the bosses" },
	{ mark = "|cff7fd4ffHealer's mana|r", "In the small window, so that you wait before the next pull" },
	{ mark = "|cffff5040Big words|r", "A boss casts something now: do what they say" },
	{ mark = "|cff5fe05fInterrupted!|r", "You stopped a spell" },
	{ head = "At home" },
	{ mark = "|cffffd100Journal|r", "All dungeons with their bosses, tactics and loot. Green names fit your level" },
	{ mark = "|cffffd100Ping macros|r", "In the options: buttons for the game's pings: attack, warning, help, on my way" },
}
ns.Menu({ name = "Encounterlight", order = 5, db = function() return ns.db end,
	{ function() return ns.inside and (win:IsShown() and "Hide" or "Show") end, function() ns.Toggle(true) end },
	{ "Journal", function() ns.ToggleJournal() end }, { "Options", function() ns.ToggleOptions() end }, { function() return not ns.inside and "Help" end, function() ns.ShowHelp() end } })
