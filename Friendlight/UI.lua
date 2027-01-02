-- Who is a friend, in the guild, or was in a group with the player before. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
ns.VERSION = "0.5.2"
function Friendlight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
function ns.readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local readable = ns.readable
local function ask(fn, ...) -- a question to the game that may not exist, or not answer
	if not fn then return nil end
	local ok, v = pcall(fn, ...)
	if ok then return readable(v) end
end
local DEFAULTS = { friend = true, guild = true, met = true, plates = true, role = true, marks = false, word = true, tip = true, kin = true, bad = true, names = false, city = true, size = 20, edge = true, last = true, clan = true, color = "class", mini = true, frame = true }
local SIGNS = "Interface\\AddOns\\Friendlight\\signs"
local KINDS = { friend = { 0, "Friend", "ffff8aa8" }, guild = { 1, "Guild", "ff78e070" }, met = { 2, "Played together", "ff86c4ff" }, bad = { 0, "Bad experience", "ffff6050" } }
local WARNING = "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew" -- the game's own warning sign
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
			p.name = ns.FullName(unit) or p.name
			with[id] = true
		end
	end
	here = with
	if added then tidy(people) end
end
-- The game keeps a list of its own, "Recent Allies" in the friends window, also from before this addon was there. Of its kinds of
-- meetings these are a group (Enum.RolodexType): party, kill, dungeon, delve, arena, battleground. Not raids, trades or whispers.
local GROUP = { [1] = true, [11] = true, [12] = true, [15] = true, [16] = true, [17] = true }
local function latest(d, at, where) -- -> when and where, if the game knows of a later time than that
	local l = type(d) == "table" and type(d.interactionData) == "table" and d.interactionData.interactions
	local found = false
	for _, e in ipairs(type(l) == "table" and l or {}) do
		local t, kind = readable(e.timestamp), readable(e.type)
		if type(t) == "number" and (kind == nil or GROUP[kind]) and t > (at or 0) + (found and 0 or LONG) then
			local c = type(e.contextData) == "table" and readable(e.contextData.locationName)
			at, where, found = t, c and c ~= "" and c or readable(e.description) or nil, true
		end
	end
	return at, where, found
end
-- What it knows is taken over into our notes whenever it has been loaded.
function ns.Learn()
	local A = C_RecentAllies
	if not (FriendlightAccount and ask(A and A.IsRecentAllyDataReady)) then return end
	local ok, l = pcall(A.GetRecentAllies)
	if not ok or type(l) ~= "table" then return end
	local people = FriendlightAccount.people
	for _, d in ipairs(l) do
		local id = type(d) == "table" and type(d.characterData) == "table" and readable(d.characterData.guid)
		if id then
			local p = people[id]
			local at, where, found = latest(d, p and p.at, p and p.where)
			if found then people[id] = { n = p and p.n or 1, at = at, where = where, name = p and p.name or readable(d.characterData.name) } end
		end
	end
	tidy(people)
	return true
end
-- The game has it ready after the login, or once its Recent Allies tab has been open. Asking for it is forbidden to addons
-- (TryRequestRecentAlliesData: a "blocked" message, seen live), so this only listens.
do
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "RECENT_ALLIES_DATA_READY", "RECENT_ALLIES_CACHE_UPDATE" }) do pcall(f.RegisterEvent, f, e) end
	local due = false
	f:SetScript("OnEvent", function()
		if not FriendlightAccount or not ns.db or due then return end -- it comes in bursts
		due = true
		C_Timer.After(1, function()
			due = false
			if not ns.Learn() then return end
			ns.Refresh()
			if ns.Count then ns.Count() end
		end)
	end)
end
-- The last time together, by our own notes or by the game's list, whichever is newer. -> when, where, how often
local function together(id)
	local p = FriendlightAccount.people[id]
	local at, where, n = p and p.at, p and p.where, p and p.n
	local A = C_RecentAllies
	local ok, d = pcall(A and A.GetRecentAllyByGUID or tostring, id)
	if ok then at, where = latest(d, at, where) end
	return at, where, n
end
local function ago(at)
	local d = math.floor((now() - at) / 86400)
	return d < 1 and "today" or d == 1 and "yesterday" or d < 60 and ("%d days ago"):format(d) or ("%d months ago"):format(math.floor(d / 30))
end
ns.Ago = ago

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
	local bad = ns.Bad(id, ns.FullName(unit))
	if bad then out[1] = "bad" end
	if ns.db.friend and isFriend(id) then out[#out + 1] = "friend" end
	if ns.db.guild and ask(UnitIsInMyGuild, unit) then out[#out + 1] = "guild" end
	local at, where, n = nil, nil, nil
	if ns.db.met then
		at, where, n = together(id)
		if at then out[#out + 1] = "met" end
	end
	if #out > 0 then return out, at, where, n, bad end
end
ns.Know = know

---------------------------------------------------------------- over their heads
-- A plate grows and shrinks with the distance. Without this a text goes up and down in whole steps and a picture jumps from
-- pixel to pixel, and it looks choppy while one is running. The game sets it for its own names.
local function smooth(o)
	if o.SetSmoothScaling then pcall(o.SetSmoothScaling, o, true) end
	if o.SetSnapToPixelGrid then pcall(o.SetSnapToPixelGrid, o, false) end
	if o.SetTexelSnappingBias then pcall(o.SetTexelSnappingBias, o, 0) end
	return o
end
-- Smooth scaling breaks up ordinary letters (so says the game's own documentation): the letters move one by one and shimmer.
-- Only the game's fonts for plates ("slug") are drawn sharp at every size. SetFont would lose that, so the size is set by itself.
local function letters(o, size, edge)
	if o.size == size and o.edge == edge then return end
	o.size, o.edge = size, edge
	local font = edge and SystemFont_NamePlate_Outlined or not edge and SystemFont_NamePlate
	if font and o.SetFontObject and o.SetFontHeight then
		o:SetFontObject(font)
		o:SetFontHeight(size)
	else
		o:SetFont(STANDARD_TEXT_FONT, size, edge and "OUTLINE" or "")
	end
	smooth(o)
end
local marks, spare = {}, {} -- plate unit -> its sign; signs free to use
local function release(unit)
	local m = marks[unit]
	if m then m:Hide(); marks[unit] = nil; spare[#spare + 1] = m end
end
-- Tank or healer, of the own group only. The game tells it where roles were given: by the group finder or a role check.
local ROLES, ART = { TANK = { 0, "Tank", "ff8cbcff" }, HEALER = { 1, "Healer", "ff8cf07c" } }, "Interface\\AddOns\\Friendlight\\roles"
local function mate(unit) return ask(UnitInParty, unit) == true or ask(UnitInRaid, unit) ~= nil end
local function check(unit)
	if type(unit) ~= "string" then return end
	local kinds = ns.db.plates and know(unit)
	if ns.db.plates and ns.db.names and readable(UnitIsPlayer(unit)) == true and mate(unit) then
		for i = #(kinds or {}), 1, -1 do if kinds[i] == "met" then table.remove(kinds, i) end end -- everybody in the group is that
		local r = ns.db.role and ask(UnitGroupRolesAssigned, unit)
		if ROLES[r] then kinds = kinds or {}; table.insert(kinds, 1, r) end
		if kinds and #kinds == 0 then kinds = nil end
	end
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
			for i = 1, 5 do
				m.icons[i] = smooth(m:CreateTexture(nil, "OVERLAY"))
				m.icons[i]:SetSize(20, 20)
				m.icons[i]:SetTexture(SIGNS)
			end
			m.word = smooth(m:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"))
			letters(m.word, 10, true)
			m.word:SetPoint("BOTTOM", m, "TOP", 0, 1)
		end
		m:SetParent(plate)
		m.on = false
		marks[unit] = m
	end
	local t = ns.Text(unit)
	if t ~= m.on then
		m.on = t
		m:ClearAllPoints()
		if t then m:SetPoint("BOTTOM", t, "TOP", 0, 3) else m:SetPoint("BOTTOM", m:GetParent(), "TOP", 0, 2) end
	end
	for i, t in ipairs(m.icons) do
		local k = kinds[i]
		if k then
			local r = ROLES[k]
			local at, wide = (r or KINDS[k])[1], r and 2 or 4
			t:SetTexture(k == "bad" and WARNING or r and ART or SIGNS)
			if k == "bad" then t:SetTexCoord(0, 1, 0, 1) else t:SetTexCoord(at / wide, (at + 1) / wide, 0, 1) end
			t:ClearAllPoints()
			t:SetPoint("CENTER", ((i - 1) - (#kinds - 1) / 2) * 20, 0) -- side by side round the middle
		end
		t:SetShown(k ~= nil)
	end
	local top = ROLES[kinds[1]] or KINDS[kinds[1]]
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
-- Their names. The game writes them small, white and with a black edge; so its own are made invisible and ours stand in their place:
-- as large as wanted, in the colour wanted, with or without the edge, with or without the last name.
local CLASS = "nameplateUseClassColorForFriendlyPlayerUnitNames" -- until 0.2.0 we changed this setting of the game; it is put back
local COLORS = { class = "Names: colour of the class", game = "Names: blue, as without plates", white = "Names: white" }
local texts, free, hooked = {}, {}, false -- plate unit -> our text on it
local function tint(unit)
	if ns.db.color == "class" then
		local _, class = UnitClass(unit)
		local c = readable(class) and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
		if c then return c.r, c.g, c.b end
	elseif ns.db.color == "game" then
		local r, g, b = UnitSelectionColor(unit)
		r, g, b = readable(r), readable(g), readable(b)
		if g and g > (b or 0) then return r or 0, g, b or 0 end -- ready for PvP
		-- The game answers with a pure dark blue, but writes names in 96, 96, 255. The black edge makes it look darker.
		if ns.db.edge then return 0.51, 0.51, 1 end
		return 96 / 255, 96 / 255, 1
	end
	return 1, 1, 1
end
local function erase(unit)
	local t = texts[unit]
	if not t then return end
	if t.of and t.of.name then t.of.name:SetAlpha(1) end
	t:Hide()
	texts[unit], t.of = nil, nil
	free[#free + 1] = t
end
local function write(f) -- f: the game's frame on the plate
	if type(f) ~= "table" or f.IsForbidden and f:IsForbidden() then return end
	local unit = f.unit
	if type(unit) ~= "string" or not unit:find("^nameplate") or not f.name then return end
	if not (ns.db.names and f.showOnlyName and readable(UnitIsPlayer(unit)) and readable(UnitIsFriend("player", unit))) then return erase(unit) end
	local str = f.name:GetText()
	local plain = readable(str)
	if plain == "" or str == nil then return erase(unit) end
	local t = texts[unit]
	if t and t.of ~= f then erase(unit); t = nil end
	if not t then
		t = table.remove(free)
		if not t then
			t = CreateFrame("Frame")
			t:SetSize(1, 1)
			t.str = smooth(t:CreateFontString(nil, "OVERLAY", "GameFontNormal"))
			t.str:SetPoint("BOTTOM")
			t.clan = smooth(t:CreateFontString(nil, "OVERLAY", "GameFontNormal"))
			t.clan:SetPoint("TOP", t.str, "BOTTOM", 0, -1)
		end
		t:SetParent(f)
		t:ClearAllPoints()
		t:SetPoint("BOTTOM", f.name, "BOTTOM", 0, 0) -- it grows upwards, away from what stands below
		t.of, texts[unit] = f, t
	end
	for s, k in pairs({ [t.str] = 1, [t.clan] = 0.9 }) do
		letters(s, ns.db.size * k, ns.db.edge and true or false)
		s:SetShadowColor(0, 0, 0, ns.db.edge and 0 or 0.7) -- a soft shadow, or it is lost on light ground
		s:SetShadowOffset(1, -1)
	end
	if plain then plain = plain:match("^[^\n]+") or plain; str = plain end
	if not ns.db.last and plain then str = plain:match("^(%S+)") or plain end
	t.str:SetText(str)
	t.str:SetTextColor(tint(unit))
	local guild = ns.db.clan and ask(GetGuildInfo, unit)
	t.clan:SetText(type(guild) == "string" and guild ~= "" and "<" .. guild .. ">" or "")
	t.clan:SetTextColor(tint(unit))
	t:SetPoint("BOTTOM", f.name, "BOTTOM", 0, type(guild) == "string" and guild ~= "" and ns.db.size * 0.9 + 2 or 0) -- the guild takes the place of the name, not of the head
	f.name:SetAlpha(0)
	t:Show()
end
local function color() -- all of them anew
	if ns.db.before and ns.db.before[CLASS] and not (InCombatLockdown and InCombatLockdown()) then
		cvar(CLASS, ns.db.before[CLASS])
		ns.db.before[CLASS] = nil
	end
	if ns.db.names and not hooked and hooksecurefunc and CompactUnitFrame_UpdateName then hooked = pcall(hooksecurefunc, "CompactUnitFrame_UpdateName", write) end
	for _, plate in ipairs(C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlates() or {}) do write(plate.UnitFrame) end
	ns.Refresh()
end
-- In the large cities there are too many of them: off there, if wanted, and on again outside.
function ns.Text(unit) return texts[unit] and texts[unit].str or nil end
function ns.Write(unit) -- a new plate
	erase(unit)
	local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
	if not ok or type(plate) ~= "table" then return end
	write(plate.UnitFrame)
	if texts[unit] then -- the game may hear the guild of somebody new a moment later
		C_Timer.After(1, function() local t = texts[unit]; if t and t.of and t.of.unit == unit then write(t.of) end end)
	end
end
ns.Erase = erase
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
	if not now then cvar("nameplateShowOnlyNameForFriendlyPlayerUnits", "1") end -- something else may have brought the bars back
end
function ns.Names(on)
	if InCombatLockdown and InCombatLockdown() then print("|cff86c4ffFriendlight:|r not during a fight."); return false end
	if on then
		ns.db.before = ns.db.before or {}
		for k, v in pairs(CVARS) do ns.db.before[k] = ns.db.before[k] or cvar(k); cvar(k, v) end
	else
		for k, v in pairs(ns.db.before or {}) do cvar(k, v) end
		ns.db.before = nil
		cvar("nameplateShowFriendlyPlayers", "0") -- off is off: "as before" could mean bars over everybody, left on by another addon
	end
	ns.db.names = on
	color()
	gates(true)
	return true
end

---------------------------------------------------------------- in the tooltip
-- In Forever everybody has a last name, and some share it by chance.
local function family(unit)
	local ok, first, last = pcall(UnitName, unit)
	first, last = ok and readable(first), ok and readable(last)
	if type(last) == "string" and last ~= "" then return last end
	return type(first) == "string" and first:match("^%S+ (.+)$") or nil
end
local function kin(unit)
	if not ns.db.kin or readable(UnitIsPlayer(unit)) ~= true or readable(UnitIsUnit(unit, "player")) ~= false then return end
	local name = family("player")
	return name and family(unit) == name and name or nil
end
local function tooltip()
	local P, T = TooltipDataProcessor, Enum and Enum.TooltipDataType
	if not (P and P.AddTooltipPostCall and T and T.Unit) then return end
	P.AddTooltipPostCall(T.Unit, function(tip)
		if not (ns.db.tip and tip == GameTooltip) or tip.IsForbidden and tip:IsForbidden() then return end
		local ok, _, unit = pcall(tip.GetUnit, tip)
		unit = ok and readable(unit)
		if type(unit) ~= "string" then return end
		local kinds, at, where, n, bad = know(unit)
		for _, k in ipairs(kinds or {}) do
			local i, name, color = KINDS[k][1], KINDS[k][2], KINDS[k][3]
			local icon = ("|T%s:14:14:0:0:256:64:%d:%d:0:64|t "):format(SIGNS, i * 64, i * 64 + 64)
			local more = ""
			if k == "met" then
				more = ": " .. (where and where .. ", " or "") .. ago(at) .. (n and n > 1 and (" (%d times)"):format(n) or "")
			end
			if k == "bad" then
				icon, more = ("|T%s:14:14|t "):format(WARNING), ": " .. bad.why .. (bad.where and ", " .. bad.where or "") .. ", " .. ago(bad.at or 0)
			end
			ns.AddLine(tip, ("%s|c%s%s%s|r"):format(icon, color, name, more))
		end
		local name = kin(unit)
		if name then ns.AddLine(tip, ("Another %s, like you"):format(name), 1, 0.82, 0.5) end
	end)
end

---------------------------------------------------------------- the options
-- key, text, page
local LIST = {
	{ "friend", "Friends (a heart)", 1 }, { "guild", "Guild members (a green banner)", 1 }, { "met", "People I have been in a group with (two blue people)", 1 }, { "bad", "People I had a bad experience with (a warning sign)", 1 }, { "plates", "Show the sign over their head", 1 }, { "word", "With a word above the sign", 1 }, { "role", "Tank and healer of my group", 1 }, { "marks", "In dungeons: a small button that marks them", 1 },
	{ "names", "Name plates for other players, as names only", 2 }, { "city", "But not in the large cities", 2 }, { "last", "Last names too", 2 }, { "clan", "Guild names below", 2 }, { "edge", "Black edge round the letters", 2 },
	{ "tip", "Say it in the tooltip, with where and when", 3 }, { "kin", "Say in the tooltip who shares my last name", 3 }, { "mini", "Menu button by the minimap", 3 }, { "frame", "Frame like the game's own windows", 3 },
}
local options
local function make()
	options = CreateFrame("Frame", "FriendlightOptions", UIParent)
	options:SetSize(400, 370)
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
	t:SetText("The signs over their heads need name plates for other players. That is a setting of the game: the first tick under Names turns it on and off.")
	local pages = ns.Tabs(options, { "Signs", "Names", "More" }, 400, -72)
	local line = { 0, 0, 0 }
	for _, o in ipairs(LIST) do
		local p = o[3]
		line[p] = line[p] + 1
		local c = CreateFrame("CheckButton", nil, pages[p], "UICheckButtonTemplate")
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, -76 - line[p] * 26)
		c:SetChecked(ns.db[o[1]])
		c:SetScript("OnClick", function(self)
			local on = self:GetChecked() and true or false
			if o[1] == "names" then
				if not ns.Names(on) then self:SetChecked(ns.db.names) end
			else ns.db[o[1]] = on end
			if o[1] == "city" then gates(true) elseif o[1] == "last" or o[1] == "edge" or o[1] == "clan" then color() end
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			all()
			ns.Markers()
		end)
		local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		s:SetPoint("LEFT", c, "RIGHT", 4, 0)
		s:SetText(o[2])
	end
	local turn = CreateFrame("Button", nil, pages[2], "UIPanelButtonTemplate")
	turn:SetSize(260, 20)
	turn:SetPoint("TOPLEFT", 16, -240)
	turn:SetText(COLORS[ns.db.color])
	turn:SetScript("OnClick", function(self)
		if InCombatLockdown and InCombatLockdown() then return print("|cff86c4ffFriendlight:|r not during a fight.") end
		ns.db.color = ns.db.color == "class" and "game" or ns.db.color == "game" and "white" or "class"
		self:SetText(COLORS[ns.db.color])
		color()
	end)
	options.turn = turn
	local size = pages[2]:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	size:SetPoint("TOPLEFT", 78, -271)
	local function set(d)
		ns.db.size = math.max(9, math.min(28, ns.db.size + d))
		size:SetText(("Size of the names: %d"):format(ns.db.size))
		if d ~= 0 then color() end
	end
	for i, d in ipairs({ -1, 1 }) do
		local b = CreateFrame("Button", nil, pages[2], "UIPanelButtonTemplate")
		b:SetSize(26, 20)
		b:SetPoint("TOPLEFT", 16 + (i - 1) * 30, -268)
		b:SetText(d < 0 and "-" or "+")
		b:SetScript("OnClick", function() set(d) end)
	end
	set(0)
	options.set = set
	local who = CreateFrame("Button", nil, pages[3], "UIPanelButtonTemplate")
	who:SetSize(100, 20)
	who:SetPoint("TOPLEFT", 16, -218)
	who:SetText("My groups")
	who:SetScript("OnClick", function() ns.TogglePeople() end)
	local count = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	count:SetPoint("BOTTOMLEFT", 16, 16)
	local v = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -14, 16)
	v:SetText("v" .. ns.VERSION)
	function ns.Count()
		local n = 0
		for _ in pairs(FriendlightAccount.people) do n = n + 1 end
		count:SetText(("People remembered from your groups: %d"):format(n))
	end
	options:SetScript("OnShow", function() ns.Learn(); ns.Count() end)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "FriendlightOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options:SetShown(not options:IsShown())
end

---------------------------------------------------------------- in a dungeon
-- There the game lets no addon touch the plates of the own group. Its own markers do show over their heads, for everybody in
-- the group; only a click may set them. So: one button, there only until the tank has the blue square and the healer the green triangle.
local mark, away
local SQUARE, TRIANGLE = 6, 4
function ns.Markers(fight)
	if InCombatLockdown and InCombatLockdown() then return end
	if not IsInInstance then return end
	local _, kind = IsInInstance()
	if readable(kind) ~= "party" then away = nil end
	local text = {}
	if not fight and not away and ns.db and ns.db.marks and readable(kind) == "party" then
		for _, u in ipairs({ "player", "party1", "party2", "party3", "party4" }) do
			local r = readable(UnitExists(u)) and ask(UnitGroupRolesAssigned, u)
			local want = r == "TANK" and SQUARE or r == "HEALER" and TRIANGLE
			if want and ask(GetRaidTargetIndex, u) ~= want then text[#text + 1] = ("/tm [@%s] !%d"):format(u, want) end
		end
	end
	if #text == 0 then if mark then mark:Hide() end return end
	if not mark then
		mark = CreateFrame("Button", "FriendlightMarkers", UIParent, "SecureActionButtonTemplate") -- small and faint, until the mouse is on it
		mark:SetSize(24, 24)
		mark:SetAlpha(0.5)
		for i = 0, 1 do -- the shield and the cross
			local t = mark:CreateTexture(nil, "ARTWORK")
			t:SetTexture(ART)
			t:SetSize(16, 16)
			t:SetPoint(i == 0 and "TOPLEFT" or "BOTTOMRIGHT")
			t:SetTexCoord(i / 2, (i + 1) / 2, 0, 1)
		end
		mark:SetMovable(true)
		mark:SetClampedToScreen(true)
		mark:RegisterForClicks("AnyUp", "AnyDown")
		mark:RegisterForDrag("LeftButton")
		mark:SetAttribute("type1", "macro")
		mark:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
		mark:SetScript("OnDragStop", function(self)
			if InCombatLockdown() then return end
			self:StopMovingOrSizing()
			local x, y = self:GetCenter()
			if x then ns.db.markAt = { x, y } end
		end)
		mark:HookScript("OnMouseUp", function(_, b) if b == "RightButton" then away = true; ns.Markers() end end)
		mark:SetScript("OnEnter", function(self)
			self:SetAlpha(1)
			GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
			ns.TipText(GameTooltip, "Mark tank and healer")
			ns.AddLine(GameTooltip, "A blue square over the tank, a green triangle over the healer. Everybody in the group sees them.\nDrag: move the button\nRight click: not in this dungeon", 1, 1, 1, true)
			GameTooltip:Show()
		end)
		mark:SetScript("OnLeave", function(self) self:SetAlpha(0.5); GameTooltip:Hide() end)
		local at = ns.db.markAt
		if at then mark:SetPoint("CENTER", UIParent, "BOTTOMLEFT", at[1], at[2]) else mark:SetPoint("TOP", UIParent, "TOP", 0, -120) end
	end
	mark:SetAttribute("macrotext1", table.concat(text, "\n"))
	mark:Show()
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
	if e ~= "PLAYER_LOGIN" and not e:find("^NAME_PLATE") then ns.Markers(e == "PLAYER_REGEN_DISABLED") end
	if e == "RAID_TARGET_UPDATE" or e == "PLAYER_REGEN_DISABLED" then return end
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
		for _, n in ipairs({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "GROUP_ROSTER_UPDATE", "GROUP_LEFT", "PLAYER_ROLES_ASSIGNED", "ROLE_CHANGED_INFORM", "RAID_TARGET_UPDATE", "PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_REGEN_ENABLED", "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED", "PLAYER_GUILD_UPDATE", "RECENT_ALLIES_CACHE_UPDATE" }) do pcall(f.RegisterEvent, f, n) end
		if not ns.db.size20 then ns.db.size20 = true; if ns.db.size == 15 then ns.db.size, ns.db.edge = 20, true end end -- 15 without an edge was the start until 0.3.5
		if not ns.db.hello then
			ns.db.hello = true
			print("|cff86c4ffFriendlight:|r point at players to see whether you know them. For signs over their heads, turn on name plates in its options.")
		end
		ns.OfferMenus()
		note()
		ns.Learn()
		C_Timer.After(8, ns.Learn) -- not always there at once
		FriendlightAccount.ask, ns.db.markers = nil, nil -- of older versions
	elseif e == "NAME_PLATE_UNIT_ADDED" then release(unit); ns.Write(unit); check(unit)
	elseif e == "NAME_PLATE_UNIT_REMOVED" then release(unit); ns.Erase(unit)
	elseif e == "GROUP_ROSTER_UPDATE" or e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA" then
		note()
		ns.Warn()
		gates()
		soon()
	elseif e == "ZONE_CHANGED" or e == "ZONE_CHANGED_INDOORS" then gates()
	elseif e == "PLAYER_REGEN_ENABLED" then if waiting then gates(true) end
	else soon() end
end)
local function tex(i) return { i / 4, (i + 1) / 4, 0, 1 } end
ns.HELP = { title = "Friendlight help",
	{ head = "Signs over other players, and in their tooltip" },
	{ icon = SIGNS, tex = tex(0), "On your friends list" },
	{ icon = SIGNS, tex = tex(1), "In your guild" },
	{ icon = SIGNS, tex = tex(2), "You have been in a group together. The tooltip says where and when" },
	{ icon = WARNING, "You noted a bad experience with this player" },
	{ icon = ART, tex = { 0, 0.5, 0, 1 }, "The tank of your group" },
	{ icon = ART, tex = { 0.5, 1, 0, 1 }, "The healer of your group" },
	{ head = "A bad experience" },
	{ mark = "|cffffd100Right click|r", "On a player: note it, with a reason, or take it away again" },
	{ mark = "|cffffd100My groups|r", "In the options: the same for players who have left" },
	{ mark = "", "Only you can see these notes. Nothing is sent to anybody." },
	{ head = "No signs over anybody?" },
	{ mark = "", "They need name plates for other players: a tick in the options. In dungeons the game doesn't allow them." },
}
ns.Menu({ name = "Friendlight", order = 8, db = function() return ns.db end, { "Groups", function() ns.TogglePeople() end }, { "Options", function() ns.ToggleOptions() end }, { "Help", function() ns.ShowHelp() end } })
