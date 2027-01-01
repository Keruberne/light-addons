-- Who is a friend, in the guild, or was in a group with the player before. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
ns.VERSION = "0.2.0"
function Friendlight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
function ns.readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local readable = ns.readable
local function ask(fn, ...) -- a question to the game that may not exist, or not answer
	if not fn then return nil end
	local ok, v = pcall(fn, ...)
	if ok then return readable(v) end
end
local DEFAULTS = { friend = true, guild = true, met = true, plates = true, word = true, tip = true, names = false, city = true, color = "class", mini = true, frame = true }
local SIGNS = "Interface\\AddOns\\Friendlight\\signs"
local KINDS = { friend = { 0, "Friend", "ffff8aa8" }, guild = { 1, "Guild", "ff78e070" }, met = { 2, "Played together", "ff86c4ff" } }
local MOST, LONG = 400, 3600 -- people remembered; seconds until being in a group again counts as another time

---------------------------------------------------------------- what was played together
local function now() return GetServerTime and GetServerTime() or time() end
local function place() -- the dungeon, else the zone
	local name, kind = nil, nil
	if GetInstanceInfo then name, kind = GetInstanceInfo() end
	name, kind = readable(name), readable(kind)
	if name and kind and kind ~= "none" then return name end
	return GetRealZoneText and readable(GetRealZoneText()) or nil
end
local function tidy(people) -- the ones longest ago go first
	local l = {}
	for id, p in pairs(people) do l[#l + 1] = { id, p.at } end
	if #l <= MOST then return end
	table.sort(l, function(a, b) return a[2] < b[2] end)
	for i = 1, #l - MOST do people[l[i][1]] = nil end
end
local here = {} -- who is in the group already: counted once, however long it lasts
local function note() -- who is in the group now; not in a raid, where nobody knows everybody
	if not ns.db or (IsInRaid and IsInRaid()) then return end
	local people, added, with = FriendlightAccount.people, false, {}
	for i = 1, 4 do
		local unit = "party" .. i
		local id = readable(UnitExists(unit)) and readable(UnitIsPlayer(unit)) and ask(UnitGUID, unit)
		if id then
			local p, t = people[id], now()
			if not p then p = { n = 0, at = 0 }; people[id], added = p, true end
			if not here[id] and t - p.at > LONG then p.n = p.n + 1 end
			p.at, p.where = t, place() or p.where
			with[id] = true
		end
	end
	here = with
	if added then tidy(people) end
end
-- The last time together, by our own notes or by the game's list, whichever is newer. -> when, where, how often
local function together(id)
	local p = FriendlightAccount.people[id]
	local at, where, n = p and p.at, p and p.where, p and p.n
	local A = C_RecentAllies
	local ok, d = pcall(A and A.GetRecentAllyByGUID or tostring, id)
	local l = ok and type(d) == "table" and type(d.interactionData) == "table" and d.interactionData.interactions
	for _, e in ipairs(type(l) == "table" and l or {}) do
		local t = readable(e.timestamp)
		if type(t) == "number" and t > (at or 0) + LONG then
			local c = type(e.contextData) == "table" and readable(e.contextData.locationName)
			at, where = t, c and c ~= "" and c or readable(e.description) or nil
		end
	end
	return at, where, n
end
local function ago(at)
	local d = math.floor((now() - at) / 86400)
	return d < 1 and "today" or d == 1 and "yesterday" or d < 60 and ("%d days ago"):format(d) or ("%d months ago"):format(math.floor(d / 30))
end

---------------------------------------------------------------- who somebody is
local function isFriend(id)
	if ask(C_FriendList and C_FriendList.IsFriend, id) then return true end
	local ok, a = pcall(C_BattleNet and C_BattleNet.GetAccountInfoByGUID or tostring, id)
	return ok and type(a) == "table" and readable(a.isFriend) == true
end
-- -> the kinds that fit, the closest first; when, where, how often
local function know(unit)
	if readable(UnitIsPlayer(unit)) ~= true or readable(UnitIsUnit(unit, "player")) ~= false then return end
	local id = ask(UnitGUID, unit)
	if type(id) ~= "string" then return end
	local out = {}
	if ns.db.friend and isFriend(id) then out[1] = "friend" end
	if ns.db.guild and ask(UnitIsInMyGuild, unit) then out[#out + 1] = "guild" end
	local at, where, n = nil, nil, nil
	if ns.db.met then
		at, where, n = together(id)
		if at then out[#out + 1] = "met" end
	end
	if #out > 0 then return out, at, where, n end
end
ns.Know = know

---------------------------------------------------------------- over their heads
local marks, spare = {}, {} -- plate unit -> its sign; signs free to use
local function release(unit)
	local m = marks[unit]
	if m then m:Hide(); marks[unit] = nil; spare[#spare + 1] = m end
end
local function check(unit)
	if type(unit) ~= "string" then return end
	local kinds = ns.db.plates and know(unit)
	if not kinds then return release(unit) end
	local m = marks[unit]
	if not m then
		local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
		if not ok or type(plate) ~= "table" then return end
		m = table.remove(spare)
		if not m then
			m = CreateFrame("Frame")
			m:SetSize(20, 20)
			m.icons = {}
			for i = 1, 3 do
				m.icons[i] = m:CreateTexture(nil, "OVERLAY")
				m.icons[i]:SetSize(20, 20)
				m.icons[i]:SetTexture(SIGNS)
			end
			m.word = m:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			m.word:SetPoint("BOTTOM", m, "TOP", 0, 1)
		end
		m:SetParent(plate)
		m:ClearAllPoints()
		m:SetPoint("BOTTOM", plate, "TOP", 0, 2)
		marks[unit] = m
	end
	for i, t in ipairs(m.icons) do
		local k = kinds[i]
		if k then
			local at = KINDS[k][1]
			t:SetTexCoord(at / 4, (at + 1) / 4, 0, 1)
			t:ClearAllPoints()
			t:SetPoint("CENTER", ((i - 1) - (#kinds - 1) / 2) * 20, 0) -- side by side round the middle
		end
		t:SetShown(k ~= nil)
	end
	local top = KINDS[kinds[1]]
	m.word:SetText(ns.db.word and ("|c%s%s|r"):format(top[3], top[2]) or "")
	m:Show()
end
local function all()
	if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
	for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
		if plate.namePlateUnitToken then check(plate.namePlateUnitToken) end
	end
end
ns.Refresh = all

-- The plates of other players are a setting of the game. The tick turns them on as names only, and puts back what was there before.
local CVARS = { nameplateShowFriendlyPlayers = "1", nameplateShowOnlyNameForFriendlyPlayerUnits = "1" }
local function cvar(name, value)
	local get, set = C_CVar and C_CVar.GetCVar or GetCVar, C_CVar and C_CVar.SetCVar or SetCVar
	if value then return pcall(set, name, value) end
	return ask(get, name)
end
-- Their names are white on a plate. In the colour of the class the game does it itself; in the one they had without plates we do.
local CLASS = "nameplateUseClassColorForFriendlyPlayerUnitNames"
local COLORS = { class = "Names: colour of the class", game = "Names: blue, as without plates", white = "Names: white" }
local hooked = false
local function paint(f, white)
	if not (ns.db.names and (ns.db.color == "game" or white)) or type(f) ~= "table" or f.IsForbidden and f:IsForbidden() then return end
	local unit = f.unit
	if type(unit) ~= "string" or not unit:find("^nameplate") or not f.name then return end
	if readable(UnitIsPlayer(unit)) and readable(UnitIsFriend("player", unit)) then
		if white then return f.name:SetVertexColor(1, 1, 1) end
		local r, g, b = UnitSelectionColor(unit)
		-- The game answers with a pure dark blue, but writes names in 96, 96, 255. On a plate the black edge round thin letters makes that look darker, so lighter still. Green (ready for PvP) stays.
		if (readable(b) or 1) > (readable(g) or 0) then r, g, b = 0.51, 0.51, 1 end
		f.name:SetVertexColor(r, g, b)
	end
end
local function color()
	if not ns.db.names or InCombatLockdown and InCombatLockdown() then return end
	ns.db.before = ns.db.before or {}
	ns.db.before[CLASS] = ns.db.before[CLASS] or cvar(CLASS)
	cvar(CLASS, ns.db.color == "class" and "1" or "0")
	if ns.db.color == "game" and not hooked and hooksecurefunc and CompactUnitFrame_UpdateName then hooked = pcall(hooksecurefunc, "CompactUnitFrame_UpdateName", function(f) paint(f) end) end
	for _, plate in ipairs(C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlates() or {}) do paint(plate.UnitFrame, ns.db.color == "white") end
end
-- In the large cities there are too many of them: off there, if wanted, and on again outside.
local CITIES = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }
local inCity, waiting = nil, false
local function gates(again) -- again: also when nothing changed
	if not ns.db.names then inCity = nil; return end
	local map = C_Map and ask(C_Map.GetBestMapForUnit, "player")
	if not map and not again then return end -- between two places
	local now = ns.db.city and CITIES[map] or false
	if now == inCity and not again then return end
	if InCombatLockdown and InCombatLockdown() then waiting = true; return end
	waiting, inCity = false, now
	cvar("nameplateShowFriendlyPlayers", now and "0" or "1")
end
function ns.Names(on)
	if InCombatLockdown and InCombatLockdown() then print("|cff86c4ffFriendlight:|r not during a fight."); return false end
	if on then
		ns.db.before = ns.db.before or {}
		for k, v in pairs(CVARS) do ns.db.before[k] = ns.db.before[k] or cvar(k); cvar(k, v) end
	else
		for k, v in pairs(ns.db.before or {}) do cvar(k, v) end
		ns.db.before = nil
	end
	ns.db.names = on
	if on then color() end
	gates(true)
	return true
end

---------------------------------------------------------------- in the tooltip
local function tooltip()
	local P, T = TooltipDataProcessor, Enum and Enum.TooltipDataType
	if not (P and P.AddTooltipPostCall and T and T.Unit) then return end
	P.AddTooltipPostCall(T.Unit, function(tip)
		if not (ns.db.tip and tip == GameTooltip) or tip.IsForbidden and tip:IsForbidden() then return end
		local ok, _, unit = pcall(tip.GetUnit, tip)
		unit = ok and readable(unit)
		if type(unit) ~= "string" then return end
		local kinds, at, where, n = know(unit)
		for _, k in ipairs(kinds or {}) do
			local i, name, color = KINDS[k][1], KINDS[k][2], KINDS[k][3]
			local icon = ("|T%s:14:14:0:0:256:64:%d:%d:0:64|t "):format(SIGNS, i * 64, i * 64 + 64)
			local more = ""
			if k == "met" then
				more = ": " .. (where and where .. ", " or "") .. ago(at) .. (n and n > 1 and (" (%d times)"):format(n) or "")
			end
			ns.AddLine(tip, ("%s|c%s%s%s|r"):format(icon, color, name, more))
		end
	end)
end

---------------------------------------------------------------- the options
local LIST = { { "friend", "Friends (a heart)" }, { "guild", "Guild members (a green banner)" }, { "met", "People I have been in a group with (two blue people)" }, { "tip", "Say it in the tooltip, with where and when" },
	{ "plates", "Show the sign over their head" }, { "word", "With a word above the sign" }, { "names", "Name plates for other players, as names only" }, { "city", "But not in the large cities" }, { "mini", "Menu button by the minimap" }, { "frame", "Frame like the game's own windows" } }
local options
local function make()
	options = CreateFrame("Frame", "FriendlightOptions", UIParent)
	options:SetSize(400, 104 + #LIST * 26 + 68)
	options:SetPoint("CENTER", 0, 100)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "Friendlight", function() options:Hide() end)
	local t = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	t:SetPoint("TOPLEFT", 16, -34)
	t:SetWidth(368)
	t:SetJustifyH("LEFT")
	t:SetText("The signs over their heads need name plates for other players. That is a setting of the game: the tick below turns it on, and puts it back as it was.")
	for i, o in ipairs(LIST) do
		local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, -62 - i * 26)
		c:SetChecked(ns.db[o[1]])
		c:SetScript("OnClick", function(self)
			local on = self:GetChecked() and true or false
			if o[1] == "names" then
				if not ns.Names(on) then self:SetChecked(ns.db.names) end
			else ns.db[o[1]] = on end
			if o[1] == "city" then gates(true) end
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			all()
		end)
		local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		s:SetPoint("LEFT", c, "RIGHT", 4, 0)
		s:SetText(o[2])
	end
	local turn = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
	turn:SetSize(260, 20)
	turn:SetPoint("TOPLEFT", 16, -62 - (#LIST + 1) * 26 - 4)
	turn:SetText(COLORS[ns.db.color])
	turn:SetScript("OnClick", function(self)
		if InCombatLockdown and InCombatLockdown() then return print("|cff86c4ffFriendlight:|r not during a fight.") end
		ns.db.color = ns.db.color == "class" and "game" or ns.db.color == "game" and "white" or "class"
		self:SetText(COLORS[ns.db.color])
		color()
	end)
	options.turn = turn
	local count = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	count:SetPoint("BOTTOMLEFT", 16, 16)
	local v = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -14, 16)
	v:SetText("v" .. ns.VERSION)
	options:SetScript("OnShow", function()
		local n = 0
		for _ in pairs(FriendlightAccount.people) do n = n + 1 end
		count:SetText(("People remembered from your groups: %d"):format(n))
	end)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "FriendlightOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options:SetShown(not options:IsShown())
end

---------------------------------------------------------------- when to look
local f, due = CreateFrame("Frame"), false
local function soon() -- lists come in bursts: one look for all of them
	if due then return end
	due = true
	C_Timer.After(1, function() due = false; all() end)
end
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e, unit)
	if e == "PLAYER_LOGIN" then
		FriendlightDB = FriendlightDB or {}
		ns.db = FriendlightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		FriendlightAccount = FriendlightAccount or {}
		FriendlightAccount.people = FriendlightAccount.people or {}
		ns.PlaceButton()
		tooltip()
		color()
		gates(true)
		for _, n in ipairs({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "GROUP_ROSTER_UPDATE", "GROUP_LEFT", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_REGEN_ENABLED", "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED", "PLAYER_GUILD_UPDATE", "RECENT_ALLIES_CACHE_UPDATE" }) do pcall(f.RegisterEvent, f, n) end
		if not ns.db.hello then
			ns.db.hello = true
			print("|cff86c4ffFriendlight:|r point at players to see whether you know them. For signs over their heads, turn on name plates in its options.")
		end
		note()
	elseif e == "NAME_PLATE_UNIT_ADDED" then release(unit); check(unit)
	elseif e == "NAME_PLATE_UNIT_REMOVED" then release(unit)
	elseif e == "GROUP_ROSTER_UPDATE" or e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA" then
		note()
		gates()
		soon()
	elseif e == "ZONE_CHANGED" or e == "ZONE_CHANGED_INDOORS" then gates()
	elseif e == "PLAYER_REGEN_ENABLED" then if waiting then gates(true) end
	else soon() end
end)
ns.Menu({ name = "Friendlight", order = 8, db = function() return ns.db end, { "Options", function() ns.ToggleOptions() end } })
