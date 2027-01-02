-- All bags in one window. Copyright (C) 2026, GPL-3.0-only.
-- The items are the game's own buttons (ContainerFrameItemButtonTemplate), each below a frame with the number of its bag, so that a click
-- is the game's own click, in a fight as well. Nothing is ever written on them: what this file knows about a button stands in tables here.
-- When the bags are open is left to the game: its own windows open and close out of sight, and this one follows them.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable, call = ns.readable, ns.call
local TILE, TOP, LOW, SIDE = 41, 58, 30, 12
local KEYS = Enum and Enum.BagIndex and Enum.BagIndex.Keyring or -1
local HELD = { 0, 1, 2, 3, 4, 5 } -- 5: the reagent bag
local win, search, picker, money, space
local holders, buttons, art = {}, {}, {} -- bag -> its frame; bag -> slot -> button; button -> our pictures on it
local look = nil -- another character: its key in BaglightAccount.chars, or "bank" for the own bank as last seen
local order, pending, due = nil, false, false
local tries = 0
local wanted = "" -- what is searched for
local draw

local function slots(bag) return tonumber(call(C_Container and C_Container.GetContainerNumSlots, bag)) or 0 end
local function item(bag, slot)
	local ok, i = pcall(C_Container.GetContainerItemInfo, bag, slot)
	return ok and type(i) == "table" and i or nil
end

---------------------------------------------------------------- what every character has, to look at from afar
local function me()
	local first, last = UnitName("player")
	first, last = readable(first), readable(last)
	return (first or "?") .. (type(last) == "string" and last ~= "" and " " .. last or "") .. "-" .. (GetRealmName and readable(GetRealmName()) or "")
end
local function short(link) return type(link) == "string" and link:match("|H(item:[^|]+)|h") or nil end
local function read(bags)
	local l = {}
	for _, bag in ipairs(bags) do
		for slot = 1, slots(bag) do
			local i = item(bag, slot)
			local s = i and short(readable(i.hyperlink))
			if s then l[#l + 1] = { s, tonumber(readable(i.stackCount)) or 1 } end
		end
	end
	return l
end
local banking, dirty = false, true
local function bankTabs(shared)
	local l = {}
	for name, i in pairs(Enum and Enum.BagIndex or {}) do
		if type(name) == "string" and type(i) == "number" and i > 5 and (shared and name:find("^AccountBankTab_") or not shared and (name:find("^CharacterBankTab_") or name:find("^BankBag_"))) then l[#l + 1] = i end
	end
	table.sort(l)
	return l
end
local function note()
	if not (ns.db and BaglightAccount and slots(0) > 0) then return end -- on the way out the game may have nothing to say
	local key = me()
	local c = BaglightAccount.chars[key] or {}
	BaglightAccount.chars[key] = c
	c.name, c.class, c.at = key:match("^(.*)%-[^%-]*$") or key, readable(select(2, UnitClass("player"))), time and time() or 0
	c.side = UnitFactionGroup and readable((UnitFactionGroup("player"))) or c.side
	c.money = tonumber(call(GetMoney)) or c.money
	c.race, c.sex = UnitRace and readable(select(2, UnitRace("player"))) or c.race, UnitSex and readable((UnitSex("player"))) or c.sex
	c.bags = read(HELD)
	c.worn = {}
	for at = 1, 19 do
		local s = GetInventoryItemLink and short(readable(GetInventoryItemLink("player", at)))
		if s then c.worn[#c.worn + 1] = { s, 1 } end
	end
	local n = 0
	for _, b in ipairs(HELD) do n = n + slots(b) end
	c.room = n
	if banking then
		local t = bankTabs()
		local any = false
		for _, b in ipairs(t) do if slots(b) > 0 then any = true end end
		if any then c.bank = read(t) end
	end
	dirty = false
	if ns.Noted then ns.Noted(key) end
end
function ns.Fresh() if dirty then note() end return me() end -- the own notes, as of now: -> whose they are

---------------------------------------------------------------- one button
local function pictures(b)
	local a = art[b]
	if a then return a end
	a = { back = b:CreateTexture(nil, "BACKGROUND", nil, -7), sign = b:CreateTexture(nil, "OVERLAY", nil, 7) }
	a.back:SetAllPoints()
	a.back:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
	a.sign:SetSize(15, 15)
	a.sign:SetPoint("TOPLEFT", 1, -1)
	a.sign:Hide()
	art[b] = a
	return a
end
local function button(bag, slot, window)
	local h = holders[bag]
	if not h then
		h = _G.CreateFrame("Frame", nil, window or win)
		h:SetID(bag) -- the button asks the frame above it for the number of its bag
		h:SetAllPoints()
		holders[bag], buttons[bag] = h, {}
	end
	local b = buttons[bag][slot]
	if not b then
		-- the game's own CreateFrame: ours (Menu.lua) writes on what it makes
		b = _G.CreateFrame("ItemButton", ("BaglightItem%d_%d"):format(bag + 2, slot), h, "ContainerFrameItemButtonTemplate")
		b:SetID(slot)
		buttons[bag][slot] = b
		pictures(b)
	end
	return b
end
local SIGN = { go = "Interface\\MoneyFrame\\UI-GoldIcon", send = "Interface\\Minimap\\Tracking\\Mailbox", use = "Interface\\RaidFrame\\ReadyCheck-Ready" }
local function fits(link, name) -- by a part of the name, or the kind: "leather", "potion", "quest", "rare"
	if wanted == "" then return true end
	if not link then return false end
	local n, _, quality, _, _, kind, sub, _, loc = C_Item.GetItemInfo(link)
	for _, t in ipairs({ readable(n) or name or "", readable(kind) or "", readable(sub) or "", _G[readable(loc) or ""] or "", _G["ITEM_QUALITY" .. (readable(quality) or "") .. "_DESC"] or "" }) do
		if type(t) == "string" and t:lower():find(wanted, 1, true) then return true end
	end
	return false
end
local acts = {} -- bag * 1000 + slot -> what Lootlight says: go, send, use, ask, keep
local function paint(bag, slot)
	local b = buttons[bag] and buttons[bag][slot]
	if not b then return end
	local a, i = pictures(b), item(bag, slot)
	local link = i and readable(i.hyperlink)
	local quality = i and readable(i.quality)
	local icon = b.icon or b.Icon
	if icon then
		icon:SetTexture(i and readable(i.iconFileID) or nil)
		icon:SetShown(i ~= nil)
		if icon.SetDesaturated then icon:SetDesaturated(i and readable(i.isLocked) == true or false) end
		local dull = ns.db.junk and quality == 0
		icon:SetVertexColor(dull and 0.6 or 1, dull and 0.6 or 1, dull and 0.6 or 1)
	end
	local n = i and tonumber(readable(i.stackCount)) or 0
	if b.Count then b.Count:SetText(n > 1 and n or ""); b.Count:SetShown(n > 1) end
	local border = b.IconBorder
	if border then
		local c = ns.db.edge and quality and quality > 1 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
		border:SetShown(c and true or false)
		if c then
			border:SetTexture("Interface\\Common\\WhiteIconFrame")
			border:SetVertexColor(c.r, c.g, c.b)
		end
	end
	local q = i and call(C_Container.GetContainerItemQuestInfo, bag, slot)
	local mark = b.IconQuestTexture
	if mark then
		local starts = type(q) == "table" and readable(q.questID) and not readable(q.isActive)
		mark:SetShown(type(q) == "table" and (readable(q.questID) or readable(q.isQuestItem)) and true or false)
		mark:SetTexture(starts and (TEXTURE_ITEM_QUEST_BANG or "Interface\\ContainerFrame\\UI-Icon-QuestBang") or TEXTURE_ITEM_QUEST_BORDER or "Interface\\ContainerFrame\\UI-Icon-QuestBorder")
	end
	if b.Cooldown then
		local ok, start, length, on = pcall(C_Container.GetContainerItemCooldown, bag, slot)
		start, length, on = ok and tonumber(readable(start)), ok and tonumber(readable(length)), ok and readable(on)
		if i and start and length and length > 0 and on ~= 0 and on ~= false then b.Cooldown:SetCooldown(start, length); b.Cooldown:Show() else b.Cooldown:Hide() end
	end
	if b.BattlepayItemTexture then b.BattlepayItemTexture:Hide() end
	if b.JunkIcon then b.JunkIcon:Hide() end
	if b.NewItemTexture then
		local new = ns.db.glow and i and C_NewItems and call(C_NewItems.IsNewItem, bag, slot) == true
		b.NewItemTexture:SetShown(new and true or false)
		if b.newitemglowAnim then if new then b.newitemglowAnim:Play() else b.newitemglowAnim:Stop() end end
	end
	local act = ns.db.signs and i and acts[bag * 1000 + slot]
	a.sign:SetShown(SIGN[act] ~= nil)
	if SIGN[act] then a.sign:SetTexture(SIGN[act]) end
	if type(Lootlight) == "table" and Lootlight.Mark then pcall(Lootlight.Mark, b, link, true, i and readable(i.isBound) == false) end
	b:SetAlpha((not i and wanted ~= "" or i and not fits(link)) and 0.2 or 1)
end

---------------------------------------------------------------- where each one goes
local GROUPS = { { "use", "Use now" }, { "go", "Can go" }, { "send", "Send" }, { "ask", "Not sure" }, { "gear", "Gear" }, { "quest", "Quests" }, { "food", "Food and potions" }, { "goods", "Materials" }, { "recipe", "Recipes" }, { "other", "Other" }, { "keys", "Keys" }, { "free", "Free" } }
local KIND = { [0] = "food", [2] = "gear", [4] = "gear", [3] = "goods", [5] = "goods", [7] = "goods", [9] = "recipe", [12] = "quest" }
local function group(bag, slot, i)
	if bag == KEYS then return "keys" end
	local act = acts[bag * 1000 + slot]
	if act and act ~= "keep" then return act end
	local link = readable(i.hyperlink)
	if not act and readable(i.quality) == 0 then return "go" end
	local q = call(C_Container.GetContainerItemQuestInfo, bag, slot)
	if type(q) == "table" and (readable(q.questID) or readable(q.isQuestItem)) then return "quest" end
	local class = link and readable((select(6, C_Item.GetItemInfoInstant(link))))
	return KIND[class] or "other"
end
local function ask() -- Lootlight, once for all
	acts = {}
	if not (type(Lootlight) == "table" and Lootlight.Signs and (ns.db.signs or ns.db.groups)) then return end
	local ok, all, late = pcall(Lootlight.Signs)
	if ok and type(all) == "table" then acts = all end
	if ok and late and tries < 5 then -- the game is still fetching some of them
		tries = tries + 1
		C_Timer.After(0.8, function() draw() end)
	elseif not late then tries = 0 end
end
-- -> blocks { title, { { bag, slot }, ... } }
local function blocks()
	local out, free, first = {}, 0, nil
	if not ns.db.groups then
		local l, keys = {}, {}
		for _, bag in ipairs(HELD) do for slot = 1, slots(bag) do l[#l + 1] = { bag, slot }; if not item(bag, slot) then free = free + 1 end end end
		for slot = 1, slots(KEYS) do if item(KEYS, slot) then keys[#keys + 1] = { KEYS, slot } end end
		out[1] = { nil, l }
		if #keys > 0 then out[2] = { "Keys", keys } end
		return out, #l, free
	end
	local by, total = {}, 0
	for _, bag in ipairs({ 0, 1, 2, 3, 4, 5, KEYS }) do
		for slot = 1, slots(bag) do
			local i = item(bag, slot)
			if bag ~= KEYS then total = total + 1; if not i then free = free + 1 end end
			if i then
				local g = group(bag, slot, i)
				by[g] = by[g] or {}
				local name, _, quality = C_Item.GetItemInfo(readable(i.hyperlink) or "")
				table.insert(by[g], { bag, slot, name = readable(name) or "", quality = readable(quality) or 0 })
			elseif bag ~= KEYS and not first and bag ~= 5 then first = { bag, slot } end
		end
	end
	if first then by.free = { first } end -- one free place to drop things on
	for _, g in ipairs(GROUPS) do
		local l = by[g[1]]
		if l then
			table.sort(l, function(a, b)
				if not a.name then return false end
				if a.quality ~= b.quality then return a.quality > b.quality end
				if a.name ~= b.name then return a.name < b.name end
				return a[1] * 1000 + a[2] < b[1] * 1000 + b[2]
			end)
			out[#out + 1] = { g[2], l }
		end
	end
	return out, total, free
end
local heads, heads2 = {}, {} -- the titles in the bag window and in the bank
local function head(n, heads, win)
	if not heads[n] then
		heads[n] = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		heads[n]:SetJustifyH("LEFT")
	end
	return heads[n]
end
-- Small groups stand side by side. place(entry, x, y) puts one down. -> height used
local function lay(list, place, window)
	local heads = window and heads2 or heads
	local cols = ns.db.columns
	local x, y, high, n = 0, 0, 0, 0
	for _, b in ipairs(list) do
		local title, l = b[1], b[2]
		local said = title and (ns.T and ns.T(title) or title)
		local wide = math.min(cols, math.max(#l, said and math.ceil((#said * 6.5 + 4) / TILE) or 1))
		if x > 0 and x + wide > cols then x, y, high = 0, y + high, 0 end
		local up = title and 17 or 0
		if title then
			n = n + 1
			local h = head(n, heads, window or win)
			h:ClearAllPoints()
			h:SetPoint("TOPLEFT", SIDE + x * TILE, -TOP - y - 2)
			h:SetText(title)
			h:Show()
		end
		for i, e in ipairs(l) do
			place(e, SIDE + (x + (i - 1) % cols) * TILE, -TOP - y - up - math.floor((i - 1) / cols) * TILE)
		end
		high = math.max(high, up + math.ceil(#l / cols) * TILE + (title and 4 or 0))
		x = x + wide + (title and 0.5 or 0)
		if x >= cols then x, y, high = 0, y + high, 0 end
	end
	for i = n + 1, #heads do heads[i]:Hide() end
	return y + high
end

---------------------------------------------------------------- another character, or the own bank from afar: pictures only
local ghosts = {}
local function ghost(n)
	local g = ghosts[n]
	if g then return g end
	g = CreateFrame("Button", nil, win)
	g:SetSize(37, 37)
	local back = g:CreateTexture(nil, "BACKGROUND")
	back:SetAllPoints()
	back:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
	g.pic = g:CreateTexture(nil, "ARTWORK")
	g.pic:SetAllPoints()
	g.edge = g:CreateTexture(nil, "OVERLAY")
	g.edge:SetAllPoints()
	g.edge:SetTexture("Interface\\Common\\WhiteIconFrame")
	g.count = g:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	g.count:SetPoint("BOTTOMRIGHT", -2, 2)
	g:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetHyperlink(self.link)
		GameTooltip:Show()
	end)
	g:SetScript("OnLeave", function() GameTooltip:Hide() end)
	g:SetScript("OnClick", function(self)
		local full = readable((select(2, C_Item.GetItemInfo(self.link))))
		if full and HandleModifiedItemClick then HandleModifiedItemClick(full) end -- Shift: into the chat
	end)
	ghosts[n] = g
	return g
end
local function seen(c) -- -> blocks of somebody's things
	local out = {}
	local function add(title, l)
		if not (l and #l > 0) then return end
		local t = {}
		for i, e in ipairs(l) do t[i] = e end
		out[#out + 1] = { title, t }
	end
	if look ~= "bank" then add("Worn", c.worn); add("Bags", c.bags) end
	add("Bank", c.bank)
	return out
end

---------------------------------------------------------------- the window
local function coins(n) return n and (GetMoneyString and readable(GetMoneyString(n, true)) or math.floor(n / 10000) .. "g " .. math.floor(n / 100) % 100 .. "s " .. n % 100 .. "c") or "" end
local function press(str, w, fn, tip, window)
	local b = CreateFrame("Button", nil, window or win, "UIPanelButtonTemplate")
	b:SetSize(w, 20)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		ns.TipText(GameTooltip, tip)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return b
end
local function people() -- the own bags first, then the bank, then the others by name
	note()
	local l = { { nil, "My bags" } }
	local mine = BaglightAccount.chars[me()]
	if mine and mine.bank then l[2] = { "bank", "My bank, as last seen" } end
	local others, side = {}, mine and mine.side
	for key, c in pairs(BaglightAccount.chars) do
		if key ~= me() and c.name and (not side or not c.side or c.side == side) then others[#others + 1] = { key, c.name, c.class } end
	end
	table.sort(others, function(a, b) return a[2] < b[2] end)
	for _, o in ipairs(others) do l[#l + 1] = o end
	for key, g in pairs(BaglightAccount.guilds or {}) do l[#l + 1] = { "guild:" .. key, ("Guild bank: %s"):format(g.name) } end
	if #others == 0 then l[#l + 1] = { false, "Log in once on another character\nto see its bags here" } end
	return l
end
local function pick()
	if not picker then
		picker = CreateFrame("Frame", nil, win)
		picker:SetFrameStrata("DIALOG")
		picker:EnableMouse(true)
		local g = picker:CreateTexture(nil, "BACKGROUND")
		g:SetAllPoints()
		g:SetColorTexture(0.04, 0.05, 0.07, 0.97)
		picker.rows = {}
		picker:Hide()
	end
	if picker:IsShown() then return picker:Hide() end
	local l = people()
	for i, p in ipairs(l) do
		local r = picker.rows[i]
		if not r then
			r = CreateFrame("Button", nil, picker)
			r:SetSize(172, 20)
			r:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 20)
			r:SetScript("OnEnter", function(self)
				if type(self.key) ~= "string" or self.key == "bank" then return end
				GameTooltip:SetOwner(self, "ANCHOR_LEFT")
				ns.TipText(GameTooltip, "Click: look into it")
				ns.AddLine(GameTooltip, "Shift-right-click: forget what is noted here", 0.7, 0.7, 0.7)
				GameTooltip:Show()
			end)
			r:SetScript("OnLeave", function() GameTooltip:Hide() end)
			r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
			local glow = r:CreateTexture(nil, "HIGHLIGHT")
			glow:SetAllPoints()
			glow:SetColorTexture(1, 1, 1, 0.12)
			r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			r.text:SetPoint("LEFT", 6, 0)
			r:SetScript("OnClick", function(self, press)
				if self.key == false then return end
				if press == "RightButton" then
					if type(self.key) == "string" and self.key ~= "bank" and IsShiftKeyDown() then ns.Forget(self.key); if look == self.key then look = nil end picker:Hide(); order = nil; draw() end
					return
				end
				 look = self.key; picker:Hide(); order = nil; draw() end)
			picker.rows[i] = r
		end
		r.key = p[1]
		r.text:SetText(p[2])
		local c = p[3] and RAID_CLASS_COLORS and RAID_CLASS_COLORS[p[3]]
		r.text:SetTextColor(c and c.r or 1, c and c.g or 1, c and c.b or 1)
		r:Show()
	end
	for i = #l + 1, #picker.rows do picker.rows[i]:Hide() end
	picker:SetSize(180, 8 + #l * 20 + (l[#l][1] == false and 12 or 0))
	picker:ClearAllPoints()
	picker:SetPoint("TOPRIGHT", win.who, "BOTTOMRIGHT", 0, -2)
	picker:Show()
end
local function build()
	win = CreateFrame("Frame", "BaglightFrame", UIParent)
	win:SetFrameStrata("MEDIUM")
	win:SetToplevel(true)
	win:SetClampedToScreen(true)
	win:SetMovable(true)
	win:EnableMouse(true)
	win:RegisterForDrag("LeftButton")
	win:Hide()
	win:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
	win:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetRight(), self:GetBottom() -- it grows up and to the left, as bags do
		if x and y then ns.db.at = { x, y }; ns.Put() end
	end)
	ns.GameFrame(win, "Baglight", function() win:Hide() end)
	search = CreateFrame("EditBox", "BaglightSearch", win, "SearchBoxTemplate")
	search:SetSize(120, 20)
	search:SetPoint("TOPLEFT", SIDE + 6, -30)
	search:SetAutoFocus(false)
	search:HookScript("OnTextChanged", function(self)
		wanted = (readable(self:GetText()) or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
		draw(true)
		ns.DrawBank(true)
	end)
	win.who = press("Characters", 104, pick, "Look into the bags and the bank of your other characters")
	win.who:SetPoint("TOPRIGHT", -SIDE, -30)
	win.tidy = press("Tidy up", 62, function() if C_Container.SortBags and not (InCombatLockdown and InCombatLockdown()) then order = nil; C_Container.SortBags() end end, "The game puts your bags in order")
	win.tidy:SetPoint("RIGHT", win.who, "LEFT", -3, 0)
	win.sort = press("Groups", 62, function() ns.db.groups = not ns.db.groups; order = nil; draw() end, "Sort by what to do with each item, or show every slot in its place")
	win.sort:SetPoint("RIGHT", win.tidy, "LEFT", -3, 0)
	win.list = press("List", 40, function() if Lootlight and Lootlight.List then Lootlight.List() end end, "Lootlight's list: what can go, and why") -- Lootlight's own list, with the reasons
	win.list:SetPoint("BOTTOMLEFT", 92, 7)
	win.list:SetShown(type(Lootlight) == "table" and Lootlight.List ~= nil)
	win.none = win:CreateFontString(nil, "OVERLAY", "GameFontDisable")
	win.none:SetPoint("CENTER")
	money = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	money:SetPoint("BOTTOMRIGHT", -SIDE - 2, 11)
	space = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	space:SetPoint("BOTTOMLEFT", SIDE + 2, 11)
	win:SetScript("OnHide", function()
		if picker then picker:Hide() end
		look, order, pending, tries = nil, nil, false, 0
		if search.ClearFocus then search:ClearFocus() end
		ns.Closed()
	end)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "BaglightFrame") end
	ns.Put()
end
function ns.Put()
	if not win then return end
	win:SetScale(ns.db.scale)
	win:ClearAllPoints()
	local at = ns.db.at
	if at then win:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", at[1], at[2])
	else win:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -110, 130) end
end
-- soft: only how things look, not where they are. While the mouse is on the window in groups, nothing changes its place either: a click
-- that was meant for one thing must never hit another that has just moved there.
function draw(soft)
	if not (win and win:IsShown()) then return end
	local cols = ns.db.columns
	win:SetWidth(cols * TILE - 4 + SIDE * 2)
	win.who:SetText(look == "bank" and "My bank" or look and (BaglightAccount.chars[look] or ns.GuildOf(look) or {}).name or "Characters")
	win.sort:SetText(ns.db.groups and "All slots" or "Groups")
	for _, b in ipairs({ win.sort, win.tidy }) do b:SetShown(look == nil) end
	local other = look and (look == "bank" and BaglightAccount.chars[me()] or BaglightAccount.chars[look] or ns.GuildOf(look))
	if other then
		for bag, l in pairs(buttons) do if bag <= 5 then for _, b in pairs(l) do b:Hide() end end end
		local n = 0
		local list = other.tabs and ns.GuildTabs(other) or seen(other)
		local high = lay(list, function(e, x, y)
			n = n + 1
			local g = ghost(n)
			g.link = e[1]
			g:ClearAllPoints()
			g:SetPoint("TOPLEFT", x, y)
			g.pic:SetTexture(call(C_Item.GetItemIconByID, tonumber(e[1]:match("item:(%d+)"))) or 134400)
			g.count:SetText(e[2] > 1 and e[2] or "")
			local quality = readable((select(3, C_Item.GetItemInfo(e[1]))))
			local c = ns.db.edge and quality and quality > 1 and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
			g.edge:SetShown(c and true or false)
			if c then g.edge:SetVertexColor(c.r, c.g, c.b) end
			g:SetAlpha(fits(e[1]) and 1 or 0.2)
			g:Show()
		end)
		for i = n + 1, #ghosts do ghosts[i]:Hide() end
		win.none:SetText(n == 0 and "Nothing noted yet. Log in there once." or "")
		win:SetHeight(TOP + math.max(high, TILE * 2) + LOW)
		money:SetText(coins(other.money))
		space:SetText(look ~= "bank" and other.room and ("%d/%d"):format(#(other.bags or {}), other.room) or "")
		return
	end
	for _, g in ipairs(ghosts) do g:Hide() end
	win.none:SetText("")
	if not soft then ask() end
	local hold = order and ns.db.groups and win.IsMouseOver and win:IsMouseOver()
	if not order or not soft and not hold then
		for bag, l in pairs(buttons) do if bag <= 5 then for _, b in pairs(l) do b:Hide() end end end
		local list, total, free = blocks()
		order = {}
		local high = lay(list, function(e, x, y)
			local b = button(e[1], e[2])
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", win, "TOPLEFT", x, y)
			b:Show()
			order[#order + 1] = e
		end)
		order.total, order.free, pending = total, free, false
		win:SetHeight(TOP + high + LOW)
	elseif hold and not soft then
		if not pending then -- as soon as the mouse has gone
			pending = true
			local function again()
				if not pending or not win:IsShown() then pending = false; return end
				if win:IsMouseOver() then return C_Timer.After(0.5, again) end
				draw()
			end
			C_Timer.After(0.5, again)
		end
		local free = 0
		for _, bag in ipairs(HELD) do for slot = 1, slots(bag) do if not item(bag, slot) then free = free + 1 end end end
		order.free = free
	end
	for _, e in ipairs(order) do paint(e[1], e[2]) end
	money:SetText(coins(tonumber(call(GetMoney))))
	space:SetText(("%d/%d"):format(order.total - order.free, order.total))
	space:SetTextColor(1, order.free < 3 and 0.4 or 1, order.free < 3 and 0.3 or 1)
end
function ns.Layout() order = nil; ns.Put(); draw(); ns.BankSwitch() end

---------------------------------------------------------------- open and close with the game's own windows, which stand out of sight
local cage, home, hooked, quiet = nil, {}, false, false
local function theirs()
	local l = {}
	for _, f in ipairs(ContainerFrameContainer and ContainerFrameContainer.ContainerFrames or {}) do l[#l + 1] = f end
	if ContainerFrameCombinedBags then l[#l + 1] = ContainerFrameCombinedBags end
	return l
end
local function follow()
	due = false
	if not ns.db.on then return end
	local open = call(IsAnyStandardHeldBagOpen) == true
	if open == (win and win:IsShown() or false) then return end
	if open then
		if not win then build() end
		win:Show()
		draw()
		if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_BACKPACK_OPEN or 862) end
	else
		quiet = true
		win:Hide()
		quiet = false
	end
end
function ns.Closed() -- by its cross or Escape: then the game's are closed too
	if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_BACKPACK_CLOSE or 863) end
	note()
	if not quiet and call(IsAnyStandardHeldBagOpen) == true then pcall(CloseAllBags) end
end
local function soon() -- one press opens and closes several of them: looked at once, when all that is done
	if due then return end
	due = true
	C_Timer.After(0, follow)
end
function ns.Take() -- on or off
	if ns.db.on then
		if not cage then
			cage = CreateFrame("Frame")
			cage:SetAllPoints(UIParent) -- they still work out where they stand
			cage:Hide()
		end
		for _, f in ipairs(theirs()) do
			if f:GetParent() ~= cage then home[f] = f:GetParent(); f:SetParent(cage) end
		end
		if not hooked and hooksecurefunc then
			hooked = true
			for _, n in ipairs({ "ToggleAllBags", "OpenAllBags", "CloseAllBags", "ToggleBackpack", "OpenBackpack", "CloseBackpack", "ToggleBag", "OpenBag", "CloseBag", "OpenAllBagsMatchingContext" }) do
				if type(_G[n]) == "function" then pcall(hooksecurefunc, n, soon) end
			end
		end
	else
		if win and win:IsShown() then win:Hide() end
		for f, p in pairs(home) do f:SetParent(p); home[f] = nil end
	end
	ns.Listen()
	ns.BankSwitch()
end

---------------------------------------------------------------- the bank: a window of its own, with the same buttons
-- The game's bank window stays open, as the bank closes with it and a right click in the bags asks it where things go. It is only made
-- so small and clear that nobody sees it. "Bag places" brings it back: there one buys places and puts bags in.
local vault, theirSize, count = nil, nil, -1
local function small(on)
	if not BankFrame then return end
	if on then
		if not theirSize then theirSize = BankFrame:GetScale() end
		BankFrame:SetAlpha(0)
		BankFrame:SetScale(0.01)
	elseif theirSize then
		BankFrame:SetAlpha(1)
		BankFrame:SetScale(theirSize)
		theirSize = nil
	end
end
local function buildVault()
	vault = CreateFrame("Frame", "BaglightBank", UIParent)
	vault:SetFrameStrata("MEDIUM")
	vault:SetToplevel(true)
	vault:SetClampedToScreen(true)
	vault:SetMovable(true)
	vault:EnableMouse(true)
	vault:RegisterForDrag("LeftButton")
	vault:Hide()
	vault:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
	vault:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		if x and y then ns.db.bankAt = { x, y } end
	end)
	ns.GameFrame(vault, "Bank", function() if C_Bank and C_Bank.CloseBankFrame then C_Bank.CloseBankFrame() end end)
	local tidy = press("Tidy up", 74, function()
		if not (InCombatLockdown and InCombatLockdown()) and C_Container.SortBank and Enum.BankType then C_Container.SortBank(Enum.BankType.Character) end
	end, "The game puts your bank in order", vault)
	tidy:SetPoint("TOPLEFT", SIDE, -30)
	local own = press("Bag places", 92, function() ns.BankSwitch("theirs") end, "The game's own bank window: buy more places there, and put bags in", vault)
	own:SetPoint("LEFT", tidy, "RIGHT", 4, 0)
	vault.room = vault:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	vault.room:SetPoint("TOPRIGHT", -SIDE - 2, -35)
end
function ns.DrawBank(soft)
	if not (vault and vault:IsShown()) then return end
	local list, all, free = {}, 0, 0
	for i, tabs in ipairs({ bankTabs(), bankTabs(true) }) do
		local l = {}
		for _, bag in ipairs(tabs) do
			for slot = 1, slots(bag) do
				l[#l + 1] = { bag, slot }
				if not item(bag, slot) then free = free + 1 end
			end
		end
		all = all + #l
		if #l > 0 then list[#list + 1] = { i == 2 and "Shared bank" or nil, l } end
	end
	if not soft and count ~= all + ns.db.columns / 100 then -- as many places as before: nothing to move
		count = all + ns.db.columns / 100
		for bag, l in pairs(buttons) do if bag > 5 then for _, b in pairs(l) do b:Hide() end end end
		local high = lay(list, function(e, x, y)
			local b = button(e[1], e[2], vault)
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", vault, "TOPLEFT", x, y)
			b:Show()
		end, vault)
		vault:SetSize(ns.db.columns * TILE - 4 + SIDE * 2, TOP + math.max(high, TILE) + 10)
	end
	for _, b in ipairs(list) do for _, e in ipairs(b[2]) do paint(e[1], e[2]) end end
	vault.room:SetText(("%d/%d"):format(all - free, all))
end
function ns.BankSwitch(how) -- "theirs": the game's own window, until the bank is opened again
	local on = banking and ns.db.on and ns.db.bank and how ~= "theirs"
	if on then -- nothing in it that the game tells of: its own window then
		local n = 0
		for _, bag in ipairs(bankTabs()) do n = n + slots(bag) end
		on = n > 0
	end
	if vault and vault.theirs and how ~= "open" then on = false end
	if not on then
		if vault then vault.theirs = how == "theirs" or vault.theirs and banking; vault:Hide() end
		return small(false)
	end
	if not vault then buildVault() end
	vault.theirs = nil
	small(true)
	vault:SetScale(ns.db.scale)
	vault:ClearAllPoints()
	local at = ns.db.bankAt
	if at then vault:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[1], at[2]) else vault:SetPoint("LEFT", UIParent, "LEFT", 40, 60) end
	vault:Show()
	ns.DrawBank()
end

---------------------------------------------------------------- when to look
local f, waiting = CreateFrame("Frame"), false
local function later(soft)
	if waiting then if not soft then waiting = "all" end return end
	waiting = soft and "soft" or "all"
	C_Timer.After(0.1, function() local w = waiting; waiting = false; draw(w == "soft"); ns.DrawBank(w == "soft") end)
end
local LIVE = { "ITEM_LOCK_CHANGED", "BAG_UPDATE_COOLDOWN", "PLAYER_MONEY", "QUEST_ACCEPTED", "QUEST_REMOVED", "GET_ITEM_INFO_RECEIVED" }
function ns.Listen() -- only while it is on
	for _, e in ipairs(LIVE) do if ns.db.on then pcall(f.RegisterEvent, f, e) else pcall(f.UnregisterEvent, f, e) end end
end
function ns.Start()
	for _, e in ipairs({ "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "BANK_TABS_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LOGOUT" }) do pcall(f.RegisterEvent, f, e) end
	C_Timer.After(5, note)
	f:SetScript("OnEvent", function(_, e)
		if e == "PLAYER_LOGOUT" then return note()
		elseif e == "BANKFRAME_OPENED" then
			banking = true
			C_Timer.After(0, function() ns.BankSwitch("open") end)
			C_Timer.After(0.6, function() if banking then note(); ns.BankSwitch() end end) -- by then the game knows what is in it
			return
		elseif e == "BANKFRAME_CLOSED" then banking = false; return ns.BankSwitch() end
		if e == "BAG_UPDATE_DELAYED" or e == "PLAYER_EQUIPMENT_CHANGED" then dirty = true end
		if e == "BAG_UPDATE_DELAYED" and banking then note() end
		if not ns.db.on or not (win and win:IsShown() or vault and vault:IsShown()) then return end
		later(e ~= "BAG_UPDATE_DELAYED" and e ~= "QUEST_ACCEPTED" and e ~= "QUEST_REMOVED" and e ~= "BANK_TABS_CHANGED")
	end)
end
