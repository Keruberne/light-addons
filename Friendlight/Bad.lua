-- People the player does not want to meet again: his own notes, with a reason. Copyright (C) 2026, GPL-3.0-only.
-- Only on this computer: nothing is sent to anybody, nobody else sees it, and it can always be taken back.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local readable = ns.readable
local WHY = { "Unfriendly", "Took loot unfairly", "Left the group", "Bad experience" }
local function call(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, a, b = pcall(fn, ...)
	if ok then return readable(a), readable(b) end
end
local function list() FriendlightAccount.bad = FriendlightAccount.bad or {}; return FriendlightAccount.bad end
local function now() return GetServerTime and GetServerTime() or time() end

-- -> the note about somebody, by his number or, where there is none, by his name
function ns.Bad(id, name)
	local l = FriendlightAccount and FriendlightAccount.bad
	if not (l and ns.db and ns.db.bad) then return nil end
	return id and l[id] or name and l["name:" .. name] or nil
end
function ns.FullName(unit)
	local first, last = call(UnitName, unit)
	if type(first) ~= "string" then return nil end
	return type(last) == "string" and last ~= "" and not first:find(" ", 1, true) and first .. " " .. last or first
end
function ns.Flag(id, name, why)
	local key = id or name and "name:" .. name
	if not key or id and id == call(UnitGUID, "player") then return end
	local p = id and FriendlightAccount.people[id]
	list()[key] = { why = why, at = now(), name = name, where = p and p.where or GetRealZoneText and call(GetRealZoneText) or nil }
	ns.Refresh()
	if ns.DrawPeople then ns.DrawPeople() end
	print(("|cff86c4ffFriendlight:|r noted for %s: %s. Only you can see this."):format(name or "?", why))
end
function ns.Forgive(id, name)
	if id then list()[id] = nil end
	if name then list()["name:" .. name] = nil end
	ns.Refresh()
	if ns.DrawPeople then ns.DrawPeople() end
end

-- A word of warning when such a player comes into the group: once for each group.
local told = {}
function ns.Warn()
	if not (ns.db and ns.db.bad) then return end
	local still = {}
	for i = 1, 4 do
		local u = "party" .. i
		if readable(UnitExists(u)) then
			local id, name = call(UnitGUID, u), ns.FullName(u)
			local b = ns.Bad(id, name)
			local key = id or name
			if b and key then
				still[key] = true
				if not told[key] then print(("|cff86c4ffFriendlight:|r |cffff6050%s is in your group. Your note: %s.|r"):format(name or b.name or "?", b.why)) end
			end
		end
	end
	told = still
end

-- In the menu of a right click on a player. The game offers a place for lines of addons there.
local function offer(_, root, data)
	if not (ns.db and ns.db.bad and FriendlightAccount and type(data) == "table") then return end
	local unit = readable(data.unit)
	local id, name
	if type(unit) == "string" then
		if call(UnitIsPlayer, unit) ~= true or call(UnitIsUnit, unit, "player") == true then return end
		id, name = call(UnitGUID, unit), ns.FullName(unit)
	else
		id = readable(data.guid) or readable(data.playerGUID)
		name = readable(data.name)
	end
	if type(id) ~= "string" then id = nil end
	if type(name) ~= "string" then name = nil end
	if not (id or name) then return end
	root:CreateDivider()
	root:CreateTitle("Friendlight")
	if ns.Bad(id, name) then root:CreateButton(ns.T and ns.T("Take the bad note away") or "Take the bad note away", function() ns.Forgive(id, name) end)
	else
		local sub = root:CreateButton(ns.T and ns.T("Note a bad experience") or "Note a bad experience")
		for _, w in ipairs(WHY) do sub:CreateButton(ns.T and ns.T(w) or w, function() ns.Flag(id, name, w) end) end
	end
end
function ns.OfferMenus()
	if not (Menu and Menu.ModifyMenu) then return end
	for _, tag in ipairs({ "PLAYER", "PARTY", "RAID_PLAYER", "FRIEND", "CHAT_ROSTER", "GUILD", "COMMUNITIES_GUILD_MEMBER" }) do pcall(Menu.ModifyMenu, "MENU_UNIT_" .. tag, offer) end
end

-- The window: who was in a group with the player lately, and everybody with a bad note.
local win, rows, from = nil, {}, 0
local MOST = 12
local function gather()
	local l, had = {}, {}
	for key, b in pairs(list()) do l[#l + 1] = { key = key, name = b.name or "?", at = b.at or 0, bad = b, where = b.where }; had[key] = true end
	for id, p in pairs(FriendlightAccount.people) do
		if p.name and not had[id] and not had["name:" .. p.name] then l[#l + 1] = { key = id, name = p.name, at = p.at, where = p.where } end
	end
	table.sort(l, function(a, b) if (a.bad ~= nil) ~= (b.bad ~= nil) then return a.bad ~= nil end return a.at > b.at end)
	return l
end
function ns.DrawPeople()
	if not (win and win:IsShown()) then return end
	local l = gather()
	from = math.max(0, math.min(from, #l - MOST))
	for i = 1, MOST do
		local r, e = rows[i], l[i + from]
		r:SetShown(e ~= nil)
		if e then
			r.e = e
			r.text:SetText((e.bad and "|cffff6050" or "|cffffffff") .. e.name .. "|r  |cff999999" .. (e.where and e.where .. ", " or "") .. ns.Ago(e.at) .. "|r")
			r.act:SetText(e.bad and (ns.T and ns.T(e.bad.why) or e.bad.why) or "Bad note")
			r.off:SetShown(e.bad ~= nil)
		end
	end
	win.none:SetShown(#l == 0)
end
function ns.TogglePeople()
	if not ns.db then return end
	if win and win:IsShown() then return win:Hide() end
	if not win then
		win = CreateFrame("Frame", "FriendlightPeople", UIParent)
		win:SetSize(470, 92 + MOST * 23)
		win:SetPoint("CENTER", 0, 60)
		win:SetFrameStrata("DIALOG")
		win:SetClampedToScreen(true)
		win:SetMovable(true)
		win:EnableMouse(true)
		win:RegisterForDrag("LeftButton")
		win:SetScript("OnDragStart", win.StartMoving)
		win:SetScript("OnDragStop", win.StopMovingOrSizing)
		win:EnableMouseWheel(true)
		win:SetScript("OnMouseWheel", function(_, d) from = from - d * 3; ns.DrawPeople() end)
		win:Hide()
		ns.GameFrame(win, "People from my groups", function() win:Hide() end)
		local t = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		t:SetPoint("TOPLEFT", 16, -32)
		t:SetWidth(438)
		t:SetJustifyH("LEFT")
		t:SetText("Click the button to note a bad experience, and again for another reason. Only you can see it, on this computer.")
		win.none = win:CreateFontString(nil, "OVERLAY", "GameFontDisable")
		win.none:SetPoint("CENTER")
		win.none:SetText("Nobody yet. Names are kept from now on.")
		for i = 1, MOST do
			local r = CreateFrame("Frame", nil, win)
			r:SetSize(440, 22)
			r:SetPoint("TOPLEFT", 16, -42 - i * 23)
			r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			r.text:SetPoint("LEFT")
			r.text:SetWidth(266)
			r.text:SetJustifyH("LEFT")
			r.text:SetWordWrap(false)
			r.act = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
			r.act:SetSize(136, 20)
			r.act:SetPoint("LEFT", 272, 0)
			r.act:SetScript("OnClick", function()
				local e, n = r.e, 0
				for k, w in ipairs(WHY) do if e.bad and e.bad.why == w then n = k end end
				if e.bad then e.bad.why = WHY[n % #WHY + 1]; ns.DrawPeople()
				else list()[e.key] = { why = WHY[1], at = e.at, name = e.name, where = e.where }; ns.Refresh(); ns.DrawPeople() end
			end)
			r.off = CreateFrame("Button", nil, r, "UIPanelCloseButton")
			r.off:SetSize(22, 22)
			r.off:SetPoint("LEFT", r.act, "RIGHT", 4, 0)
			r.off:SetScript("OnClick", function() ns.Forgive(r.e.key:find("^name:") and nil or r.e.key, r.e.name) end)
			rows[i] = r
		end
		if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "FriendlightPeople") end
	end
	from = 0
	win:Show()
	ns.DrawPeople()
end
