-- The journal: all dungeons, each with its bosses on the left and, on the right, what the boss does and what he drops. To read at home
-- or beside the small window of a run. Lootlight has the numbers and the judgement (Lootlight.Boss), Pathlight the quests
-- (PathlightDungeon). Nothing is worked out while it is closed.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local W, H, LEFT, ROW, THING = 760, 500, 250, 46, 34
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local win, draw
local at = { part = nil, page = 0, quests = false } -- part nil: the list of dungeons
local tries = 0

local function text(parent, font, w)
	local s = parent:CreateFontString(nil, "OVERLAY", font)
	if w then s:SetWidth(w); s:SetJustifyH("LEFT"); s:SetSpacing(3) end
	return s
end
local function press(str, w, fn)
	local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	b:SetSize(w, 20)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end
local function pane(name, x, w)
	local ground = win:CreateTexture(nil, "BORDER")
	ground:SetPoint("TOPLEFT", x, -66)
	ground:SetSize(w, H - 78)
	ground:SetColorTexture(0, 0, 0, 0.35)
	local scroll = CreateFrame("ScrollFrame", name, win, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", x + 6, -72)
	scroll:SetSize(w - 36, H - 90)
	local page = CreateFrame("Frame", nil, scroll)
	page:SetSize(w - 36, 10)
	scroll:SetScrollChild(page)
	return page, scroll
end

-- The rows on the left: dungeons or bosses.
local left = {}
local function item(i)
	if left[i] then return left[i] end
	local r = CreateFrame("Button", nil, win.left)
	r.pick = r:CreateTexture(nil, "BACKGROUND")
	r.pick:SetAllPoints()
	r.pick:SetColorTexture(0.55, 0.32, 0.1, 0.55)
	local glow = r:CreateTexture(nil, "HIGHLIGHT")
	glow:SetAllPoints()
	glow:SetColorTexture(1, 1, 1, 0.08)
	r.face = r:CreateTexture(nil, "ARTWORK")
	r.face:SetSize(38, 38)
	r.face:SetPoint("LEFT", 3, 0)
	r.name = text(r, "GameFontNormal")
	r.name:SetJustifyH("LEFT")
	r.name:SetWidth(LEFT - 90)
	r.sub = text(r, "GameFontDisableSmall")
	r:SetScript("OnClick", function(self) self.act(); tries = 0; draw() end)
	left[i] = r
	return r
end
local function face(t, b)
	local id
	for npc in pairs(b and b.npc or {}) do id = id or ns.Faces[npc] end
	t:SetTexCoord(0, 1, 0, 1)
	if id and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, t, id) then return end
	t:SetTexture(SKULL)
end
-- The things on the right.
local things = {}
local function thing(i)
	if things[i] then return things[i] end
	local r = CreateFrame("Button", nil, win.right)
	r:SetSize(W - LEFT - 70, THING - 2)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(28, 28)
	r.icon:SetPoint("LEFT")
	r.name = text(r, "GameFontHighlight")
	r.name:SetPoint("TOPLEFT", 36, -2)
	r.odds = text(r, "GameFontDisableSmall")
	r.odds:SetPoint("TOPRIGHT", -2, -4)
	r.say = text(r, "GameFontNormalSmall", W - LEFT - 110)
	r.say:SetPoint("TOPLEFT", 36, -18)
	r.say:SetWordWrap(false)
	r:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink(self.link)
		if self.boss then ns.AddLine(GameTooltip, "Click: go to this boss", 0.5, 0.83, 1) end
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	r:SetScript("OnClick", function(self) if self.boss then GameTooltip:Hide(); at.page = self.boss; tries = 0; draw() end end)
	things[i] = r
	return r
end
function ns.HasLoot() return type(Lootlight) == "table" and Lootlight.Boss ~= nil end
local function loot(d) -- -> the things of this boss, or what is better for the player in the whole dungeon; whether some are still coming
	local list, late = {}, false
	for i, b in ipairs(ns.HasLoot() and d or {}) do
		if i == at.page or at.page == 0 then
			local got, more = Lootlight.Boss(b.npc, b.enc)
			late = late or more
			for _, e in ipairs(got) do
				if i == at.page or e.kind == "up" then e.boss, e.from = i ~= at.page and i or nil, i ~= at.page and b.name or nil; list[#list + 1] = e end
			end
		end
	end
	table.sort(list, function(a, b)
		if (a.kind == "up") ~= (b.kind == "up") then return a.kind == "up" end
		if a.kind == "up" and a.pct ~= b.pct then return a.pct > b.pct end
		return a.id < b.id
	end)
	return list, late
end
local STATE = { done = "|cff66bb66Done|r", ready = "|cff5fe05fReady to hand in|r", log = "|cffffd100In your log|r", later = "|cff999999From level %d|r", open = "" }
local function quests(d)
	local ok, list = pcall(PathlightDungeon or tostring, d.name)
	return ok and type(list) == "table" and list or nil
end

function draw()
	if not (win and win:IsShown()) then return end
	local d = at.part and ns.All[at.part]
	local level = readable(UnitLevel("player")) or 1
	local n, high = 0, 0
	local function add(h, name, sub, picked, act, boss)
		n = n + 1
		local r = item(n)
		r:SetSize(LEFT - 40, h - 2)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 0, -high)
		high = high + h
		r.face:SetShown(boss ~= nil)
		if boss then face(r.face, boss) end
		r.name:ClearAllPoints()
		r.name:SetPoint("TOPLEFT", boss and 48 or 8, sub and (boss and -8 or -3) or -6)
		r.sub:ClearAllPoints()
		r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2)
		r.name:SetText(name)
		r.sub:SetText(sub or "")
		r.pick:SetShown(picked)
		r.act = act
		r:Show()
	end
	if not d then
		for i, x in ipairs(ns.All) do
			local color = level < x.low and "ff6040" or level > x.high and "999999" or "4de06a"
			add(36, ("|cff%s%s|r"):format(color, x.name), x.raid and "raid" or "Level " .. x.levels, false, function() at.part, at.page, at.quests = i, 0, false; win.scrollL:SetVerticalScroll(0) end)
		end
	else
		add(30, "The whole dungeon", nil, at.page == 0 and not at.quests, function() at.page, at.quests = 0, false end)
		for i, b in ipairs(d) do
			local dead = ns.inside and ns.Dead(at.part, i)
			add(ROW, b.name, dead and "dead" or b.kind == "opt" and "optional" or b.kind == "rare" and "rare, not always there" or b.kind == "event" and "only with its quest" or " ", i == at.page and not at.quests, function() at.page, at.quests = i, false end, b)
		end
	end
	for i = n + 1, #left do left[i]:Hide() end
	win.left:SetHeight(math.max(high, 10))

	win.head:SetText(d and d.name or "Choose a dungeon")
	win.sub:SetText(d and (d.raid and "raid" or "Level " .. d.levels) or "")
	win.back:SetShown(d ~= nil)
	local asked = d and quests(d)
	win.quests:SetShown(asked ~= nil)
	win.follow:SetShown(at.quests and asked ~= nil)
	local shown, late, y = {}, false, 8
	local boss = d and not at.quests and d[at.page]
	win.face:SetShown(boss and true or false)
	if boss then face(win.face, boss) end
	win.title:ClearAllPoints()
	win.title:SetPoint("TOPLEFT", boss and 66 or 4, boss and -22 or -6)
	y = boss and 66 or 32
	if not d then
		win.title:SetText("Dungeon journal")
		win.body:SetText("Green: right for your level. Red: too hard for now. Grey: below you.")
	elseif at.quests then
		win.title:SetText("Quests for this dungeon")
		local out = {}
		for _, q in ipairs(asked or {}) do
			local s = STATE[q.state] or ""
			out[#out + 1] = ("|cffffd100%s|r |cff999999[%s]|r  %s"):format(q.title, q.level or "?", q.state == "later" and ns.T(s):format(q.from or 0) or ns.T(s))
			if q.state ~= "done" and q.who then out[#out + 1] = "   |cffbbbbbb" .. (q.state == "ready" and "Hand in: " or "From: ") .. q.who .. (q.zone and ", " .. q.zone or "") .. "|r" end
			if q.good and q.state ~= "done" then out[#out + 1] = "   |cff4de06a" .. q.good .. "|r" end
		end
		win.body:SetText(out[1] and table.concat(out, "\n") or "Nothing here for you.")
	else
		local t, lines = ns.Page(at.part, at.page)
		win.title:SetText(t)
		win.body:SetText(table.concat(lines, "\n"))
		shown, late = loot(d)
	end
	win.body:SetPoint("TOPLEFT", 4, -y)
	y = y + win.body:GetStringHeight() + 16
	win.loot:SetShown(d ~= nil and not at.quests)
	win.loot:SetPoint("TOPLEFT", 4, -y)
	win.loot:SetText(not ns.HasLoot() and "With Lootlight you see here what drops." or at.page == 0 and (#shown > 0 and "Better than what you wear" or late and "One moment ..." or "Nothing here is better than what you wear, as far as I know.")
		or #shown > 0 and "Loot" or late and "One moment ..." or "I don't know what this boss drops yet.")
	y = y + 20
	for i, e in ipairs(shown) do
		local r = thing(i)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 4, -y)
		y = y + THING
		r.link, r.boss = e.link, e.boss
		r.icon:SetTexture(e.icon)
		r.name:SetText(e.link)
		r.odds:SetText(e.odds)
		r.say:SetText((e.from and "|cff999999" .. e.from .. ":|r " or "") .. "|c" .. e.color .. e.text .. "|r")
		r:Show()
	end
	for i = #shown + 1, #things do things[i]:Hide() end
	win.right:SetHeight(y + 10)
	if late and tries < 8 then -- the game fetches the names of things it hasn't seen
		tries = tries + 1
		C_Timer.After(0.5, draw)
	end
end
local function build()
	win = CreateFrame("Frame", "EncounterlightJournal", UIParent)
	win:SetSize(W, H)
	win:SetPoint("CENTER")
	win:SetFrameStrata("HIGH")
	win:SetToplevel(true)
	win:SetClampedToScreen(true)
	win:EnableMouse(true)
	win:SetMovable(true)
	win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
	win:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		if x and y then ns.db.journalAt = { x, y } end
	end)
	ns.GameFrame(win, "Dungeon journal", function() win:Hide() end)
	win.head = text(win, "GameFontNormalLarge")
	win.head:SetPoint("TOPLEFT", 102, -30)
	win.sub = text(win, "GameFontDisableSmall")
	win.sub:SetPoint("TOPLEFT", win.head, "BOTTOMLEFT", 0, -2)
	win.back = press("Dungeons", 82, function() at.part, at.page, at.quests = nil, 0, false; draw() end)
	win.back:SetPoint("TOPLEFT", 12, -32)
	win.quests = press("Quests", 76, function() at.quests = not at.quests; draw() end)
	win.quests:SetPoint("TOPRIGHT", -14, -32)
	local rolls = press("Who rolled what", 120, function() if type(Lootlight) == "table" and Lootlight.Rolls then Lootlight.Rolls() end end)
	rolls:SetPoint("TOPRIGHT", -96, -32)
	rolls:SetShown(type(Lootlight) == "table" and Lootlight.Rolls ~= nil)
	win.follow = press("Show me the way", 120, function() local d = ns.All[at.part]; if d and PathlightDungeon then PathlightDungeon(d.name, true); win:Hide() end end)
	win.follow:SetPoint("TOPRIGHT", -222, -32)
	win.left, win.scrollL = pane("EncounterlightJournalList", 12, LEFT)
	win.right = pane("EncounterlightJournalPage", LEFT + 20, W - LEFT - 32)
	win.face = win.right:CreateTexture(nil, "ARTWORK")
	win.face:SetSize(56, 56)
	win.face:SetPoint("TOPLEFT", 2, -2)
	win.title = text(win.right, "GameFontNormalLarge")
	win.body = text(win.right, "GameFontHighlight", W - LEFT - 76)
	win.loot = text(win.right, "GameFontNormal", W - LEFT - 76)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "EncounterlightJournal") end
	win:Hide()
end
-- part, page: where to open it; nothing: where it was, or the dungeon the player is in.
function ns.OpenJournal(part, page)
	if not win then build() end
	if part then at.part, at.page, at.quests = part, page or 0, false end
	tries = 0
	win:SetScale(ns.db.scale)
	local p = ns.db.journalAt
	win:ClearAllPoints()
	if p then win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", p[1], p[2]) else win:SetPoint("CENTER") end
	win:Show()
	draw()
end
function ns.ToggleJournal()
	if win and win:IsShown() then return win:Hide() end
	local run = ns.inside and ns.db.run
	ns.OpenJournal(run and run.part, run and 0)
end
function ns.DrawJournal() draw() end
