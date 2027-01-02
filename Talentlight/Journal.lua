-- The class journal: how a class and its talent plan fights, and all abilities of the class trainer. To read; nothing is worked out
-- while it is closed. The game itself gives names, pictures and the text of each spell. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local function call(fn, ...)
	if not fn then return end
	local ok, v = pcall(fn, ...)
	if ok then return readable(v) end
end
local W, H, LEFT, ROW = 720, 500, 220, 36
local CLASSES = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }
local NAMES = { DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", PALADIN = "Paladin", PRIEST = "Priest", ROGUE = "Rogue", SHAMAN = "Shaman", WARLOCK = "Warlock", WARRIOR = "Warrior" }
local win, draw
local at = { class = nil, page = nil } -- page: the key of a plan, or "all"

local function text(parent, font, w)
	local s = parent:CreateFontString(nil, "OVERLAY", font)
	if w then s:SetWidth(w); s:SetJustifyH("LEFT"); s:SetSpacing(3) end
	return s
end
local plans -- class -> list of { key, name, { kind, ... } }
local function read()
	if plans then return end
	plans = {}
	local p
	for line in ns.Guides:gmatch("[^\n]+") do
		local k, a, b, c, d = line:match("^(%a)\t([^\t]*)\t?([^\t]*)\t?([^\t]*)\t?([^\t]*)")
		if k == "B" then
			p = { key = b, name = c }
			plans[a] = plans[a] or {}
			table.insert(plans[a], p)
		elseif k then p[#p + 1] = { k, a, b, c, d } end
	end
end
-- The spells of the trainer, first ranks only: { id, level }, by level.
local function book(class)
	local out, seen = {}, {}
	for level, spells in (ns.Book and ns.Book[class] or ""):gmatch("(%d+)=([^;]*)") do
		for id, rank in spells:gmatch("(%d+):%d+:(%d+)") do
			if (rank == "0" or rank == "1") and not seen[id] then seen[id] = true; out[#out + 1] = { tonumber(id), tonumber(level) } end
		end
	end
	return out
end
local found = {}
local function spell(class, id, name) -- a new one of Forever whose number isn't in our list: looked for by its name
	id = tonumber(id) or 0
	if id > 0 then return id end
	if found[name] == nil then
		found[name] = false
		for _, e in ipairs(book(class)) do if C_Spell and call(C_Spell.GetSpellName, e[1]) == name then found[name] = e[1] end end
		if not found[name] then
			local i = C_Spell and call(C_Spell.GetSpellInfo, name)
			found[name] = type(i) == "table" and readable(i.spellID) or false
		end
	end
	return found[name] or nil
end
local function has(id, name) -- any rank: the game answers for the name with the one the player has
	local i = C_Spell and call(C_Spell.GetSpellInfo, name)
	return type(i) == "table" and call(IsPlayerSpell, readable(i.spellID)) or call(IsPlayerSpell, id) or false
end

local left, rows = {}, {}
local function item(i)
	if left[i] then return left[i] end
	local r = CreateFrame("Button", nil, win)
	r:SetSize(LEFT - 20, 28)
	r:SetPoint("TOPLEFT", 20, -70 - (i - 1) * 30)
	r.pick = r:CreateTexture(nil, "BACKGROUND")
	r.pick:SetAllPoints()
	r.pick:SetColorTexture(0.55, 0.32, 0.1, 0.55)
	local glow = r:CreateTexture(nil, "HIGHLIGHT")
	glow:SetAllPoints()
	glow:SetColorTexture(1, 1, 1, 0.08)
	r.name = text(r, "GameFontNormal")
	r.name:SetPoint("LEFT", 8, 0)
	r:SetScript("OnClick", function(self) self.act(); win.scroll:SetVerticalScroll(0); draw() end)
	left[i] = r
	return r
end
local function row(i)
	if rows[i] then return rows[i] end
	local r = CreateFrame("Frame", nil, win.page)
	r:SetSize(W - LEFT - 76, ROW - 2)
	r:EnableMouse(true)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(28, 28)
	r.icon:SetPoint("LEFT")
	r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	r.name = text(r, "GameFontHighlight")
	r.name:SetPoint("TOPLEFT", 36, -2)
	r.level = text(r, "GameFontDisableSmall")
	r.level:SetPoint("TOPRIGHT", -2, -4)
	r.say = text(r, "GameFontNormalSmall", W - LEFT - 116)
	r.say:SetPoint("TOPLEFT", 36, -18)
	r.say:SetWordWrap(false)
	r.head = text(r, "GameFontNormal")
	r.head:SetPoint("BOTTOMLEFT", 0, 6)
	r.long = text(r, "GameFontHighlight", W - LEFT - 80)
	r.long:SetPoint("TOPLEFT", 0, -2)
	r:SetScript("OnEnter", function(self)
		if not self.id then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if GameTooltip.SetSpellByID then pcall(GameTooltip.SetSpellByID, GameTooltip, self.id) end
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = r
	return r
end
function draw()
	if not (win and win:IsShown()) then return end
	read()
	local _, me = UnitClass("player")
	local level = readable(UnitLevel("player")) or 1
	local own = ns.talents and ns.talents.build and ns.talents.build.key
	local n = 0
	local function add(name, picked, act)
		n = n + 1
		local r = item(n)
		r.name:SetText(name)
		r.pick:SetShown(picked)
		r.act = act
		r:Show()
	end
	local plan
	if at.class then
		if not at.page then at.page = at.class == me and own or plans[at.class][1].key end
		for _, p in ipairs(plans[at.class]) do
			if p.key == at.page then plan = p end
			add((ns.T and ns.T(p.name) or p.name) .. (at.class == me and p.key == own and "  |cff4de06a" .. (ns.T and ns.T("yours") or "yours") .. "|r" or ""), p.key == at.page, function() at.page = p.key end)
		end
		add("All abilities", at.page == "all", function() at.page = "all" end)
	else
		for _, c in ipairs(CLASSES) do
			local k = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
			add(("|cff%02x%02x%02x%s|r"):format((k and k.r or 1) * 255, (k and k.g or 1) * 255, (k and k.b or 1) * 255, NAMES[c]), false, function() at.class, at.page = c, nil end)
		end
	end
	for i = n + 1, #left do left[i]:Hide() end
	win.back:SetShown(at.class ~= nil)
	win.head:SetText(at.class and NAMES[at.class] or "Choose a class")
	local m, y = 0, 6
	local function put(kind)
		m = m + 1
		local r = row(m)
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 4, -y)
		for _, k in ipairs({ "icon", "name", "level", "say" }) do r[k]:SetShown(kind == "A") end
		r.head:SetShown(kind == "H")
		r.long:SetShown(kind == "S")
		r.id = nil
		r:Show()
		return r
	end
	local function ability(id, lv, name, say)
		local r = put("A")
		y = y + ROW
		id = spell(at.class, id, name)
		r.id = id
		local real = id and C_Spell and call(C_Spell.GetSpellName, id) or name or "?"
		local mine = at.class == me and has(id or 0, real)
		r.icon:SetTexture(id and C_Spell and call(C_Spell.GetSpellTexture, id) or 134400)
		if r.icon.SetDesaturated then r.icon:SetDesaturated(at.class == me and not mine) end
		r.name:SetText((at.class == me and not mine and "|cff999999" or "|cffffffff") .. real .. "|r")
		r.say:SetText(say or "")
		lv = tonumber(lv) or lv
		r.level:SetText(mine and "" or lv == "t" and "a talent" or type(lv) == "number" and (at.class ~= me or lv > level) and ("from level %d"):format(lv) or type(lv) == "number" and "at your trainer" or "")
	end
	if not at.class then
		put("S").long:SetText("How each class fights: which ability to use when, for every talent plan. Choose one on the left.")
		y = y + 40
	elseif at.page == "all" then
		put("S").long:SetText("What the class trainer teaches, by level. Point at one to read what it does.")
		y = y + 26
		for _, e in ipairs(book(at.class)) do ability(e[1], e[2]) end
	else
		for _, l in ipairs(plan or {}) do
			if l[1] == "H" then
				put("H").head:SetText(l[2])
				y = y + ROW - 4
			elseif l[1] == "S" then
				local r = put("S")
				r.long:SetText(l[2])
				y = y + (tonumber(readable(r.long:GetStringHeight())) or 28) + 10
			else ability(l[2], l[3], l[4], l[5]) end
		end
		local r = put("S")
		r.long:SetText("|cff999999" .. (ns.T and ns.T("The list goes from the most important to the least: use the first one that is ready.") or "The list goes from the most important to the least: use the first one that is ready.") .. "|r")
		y = y + 34
	end
	for i = m + 1, #rows do rows[i]:Hide() end
	win.page:SetHeight(y + 10)
end
local function build()
	win = CreateFrame("Frame", "TalentlightJournal", UIParent)
	win:SetSize(W, H)
	win:SetPoint("CENTER")
	win:SetFrameStrata("HIGH")
	win:SetToplevel(true)
	win:SetClampedToScreen(true)
	win:EnableMouse(true)
	win:SetMovable(true)
	win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	ns.GameFrame(win, "Class journal", function() win:Hide() end)
	for _, g in ipairs({ { 12, LEFT }, { LEFT + 20, W - LEFT - 32 } }) do
		local t = win:CreateTexture(nil, "BORDER")
		t:SetPoint("TOPLEFT", g[1], -62)
		t:SetSize(g[2], H - 74)
		t:SetColorTexture(0, 0, 0, 0.35)
	end
	win.back = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	win.back:SetSize(82, 20)
	win.back:SetPoint("TOPLEFT", 12, -32)
	win.back:SetText("Classes")
	win.back:SetScript("OnClick", function() at.class, at.page = nil, nil; win.scroll:SetVerticalScroll(0); draw() end)
	win.head = text(win, "GameFontNormalLarge")
	win.head:SetPoint("TOPLEFT", 102, -34)
	win.scroll = CreateFrame("ScrollFrame", "TalentlightJournalPage", win, "UIPanelScrollFrameTemplate")
	win.scroll:SetPoint("TOPLEFT", LEFT + 28, -68)
	win.scroll:SetSize(W - LEFT - 68, H - 86)
	win.page = CreateFrame("Frame", nil, win.scroll)
	win.page:SetSize(W - LEFT - 68, 10)
	win.scroll:SetScrollChild(win.page)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "TalentlightJournal") end
	win:Hide()
end
function ns.ToggleJournal()
	if not ns.db then return end
	if win and win:IsShown() then return win:Hide() end
	if not win then build() end
	if not at.class then at.class = select(2, UnitClass("player")) end
	win:Show()
	draw()
end
