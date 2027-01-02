-- The window: one block for each profession, the shopping list and the options.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local readable = ns.readable
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.21.18"
local DEFAULTS = { beside = true, only = true, frame = true, go = true, shown = true, main = true, others = true, camp = true, quests = true, spots = true, alert = true, buy = true, skins = true, cost = true, mini = true, fish = false, lock = false, scale = 1 }
local W, PAD, TOP = 460, 14, 52 -- TOP: the title bar and the row of buttons
-- What one costs at the Auction House, as Auctionator saw it last: nil without a price, false without Auctionator.
function ns.Each(id)
	local api = ns.db.cost and type(Auctionator) == "table" and type(Auctionator.API) == "table" and Auctionator.API.v1
	if type(api) ~= "table" then return false end
	local ok, each = pcall(api.GetAuctionPriceByItemID, "Professionlight", id)
	each = id and ok and tonumber(readable(each)) or 0
	return each > 0 and each or nil
end
function ns.Coins(c)
	if c >= 1000 then c = math.floor(c / 100 + 0.5) * 100 end -- a price from the last scan needs no copper
	local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
	return "|cffffd100" .. (((g > 0 and g .. "g " or "") .. (s > 0 and s .. "s " or "") .. (k > 0 and k .. "c" or "")):gsub(" $", "")) .. "|r"
end
local function cost(m, before) -- of what is still missing; "" when nobody knows
	local each = m.from ~= "v" and m.id and ns.Each(m.id)
	return each and m.need > m.have and before .. ns.Coins(each * (m.need - m.have)) or ""
end
local function banked(m)
	local n = ns.Banked(m.id, m.need)
	return n > 0 and ("  |cff66b3ff(%d in the bank)|r"):format(n) or ""
end
local FROM = { v = "shop", g = "gather or Auction House", f = "fish it up, or Auction House", d = "drops, or Auction House", e = "disenchant or Auction House", a = "Auction House", s = "skin beasts, or Auction House", c = "a Reagent Bot at a camp, or Auction House" }

function ns.Say(msg) print("|cffe0a060Professionlight:|r " .. msg) end

local win = CreateFrame("Frame", "ProfessionlightFrame", UIParent)
win:SetSize(W, 80)
win:SetFrameStrata("MEDIUM")
win:SetClampedToScreen(true)
win:SetMovable(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:Hide()
ns.GameFrame(win, "Professionlight", function() ns.Toggle() end)
local docked = false -- beside the open profession window
local function visible() return docked or ns.db.shown end
win:SetScript("OnDragStart", function(self) if not ns.db.lock and not docked then self:StartMoving() end end)
local function hold() -- by its top left corner, so that only the lower edge moves with the text
	local x, y = win:GetLeft(), win:GetTop()
	if not (x and y) then return end
	win:ClearAllPoints()
	win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	ns.db.at = { x, y }
end
win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); if not docked then hold() end end)

local function press(parent, str, w, fn)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(w, 18)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end
press(win, "Shopping list", 104, function() ns.ToggleList() end):SetPoint("TOPLEFT", PAD - 2, -27)
press(win, "Options", 74, function() ns.ToggleOptions() end):SetPoint("TOPRIGHT", -PAD + 2, -27)

---------------------------------------------------------------- one profession in words
local function place(p) -- "Una, Thunder Bluff"
	if not p then return nil end
	local z = ns.Zone(p.map)
	return p.name .. (z and ", " .. z or p.map == 0 and ", inside a dungeon" or "")
end
local function train(t)
	local s
	if t.how == "b" then s = ("%s: read %s, sold by %s"):format(t.rank, t.extra ~= "" and t.extra or "the book", place(t.who) or "a vendor")
	elseif t.how == "q" then s = ("%s: do the quest of %s"):format(t.rank, place(t.who) or "the master")
	else s = ("Train %s: %s"):format(t.rank, place(t.who) or t.rank == "Artisan" and "Annora, inside Uldaman" or "a trainer") end
	if t.soon then return "|cffff8040" .. s .. " (from level " .. t.level .. ")|r" end
	return (t.now and "|cffffd100" or "|cff4de06a") .. s .. "|r"
end
-- -> the lines of a plan, the place it leads to, more for the tooltip
-- One profession alone is laid out in parts, each under its own heading.
local function heading(out, text) out[#out + 1] = (#out > 0 and "\n" or "") .. "|cffffd100" .. text .. "|r" end
local function picture(file) file = readable(file); return file and ("|T%s:16:16:0:0|t "):format(file) or "" end
local function entry(out, text, goal, npc, side) -- a line about a place: with its map and arrow; side: how far it is
	out[#out + 1] = goal and goal.map and goal.map > 0 and { text = text, goal = goal, npc = npc, side = side } or text
end
local function pic(id) -- of an item
	local ok, file = pcall(C_Item and C_Item.GetItemIconByID or tostring, id)
	return id and ok and file ~= tostring(id) and picture(file) or ""
end
local function made(spell) -- of what a recipe makes
	local ok, i = pcall(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo or tostring, spell)
	return ok and type(i) == "table" and picture(i.icon) or ""
end
ns.lacks = {} -- item -> how many a plan still wants, and what for
function ns.Words(p, big)
	local out, goal, more = {}, nil, {}
	if p.done then return { "|cff66bb66Finished: 300.|r" }, nil, more end
	if p.train and (p.train.now or not p.train.soon) then
		if big then heading(out, "Next rank") end
		if big then entry(out, "   " .. train(p.train), p.train.who, true) else out[#out + 1] = train(p.train) end
		if not p.train.soon then goal = p.train.who end
	end
	if p.train and p.train.now then
		out[#out + 1] = "|cff999999No more points before that.|r"
		return out, goal, more
	end
	if p.tool then out[#out + 1] = "|cffff8040You need: " .. p.tool .. "|r" end
	if p.disenchant then out[#out + 1] = ("Disenchant green items to %d"):format(p.disenchant) end
	if big and p.first and p.first[1] then heading(out, "Cook first") end
	for _, f in ipairs(p.first or {}) do
		if big then
			out[#out + 1] = ("   |cffffffff%d x %s|r  |cff999999to about %d|r"):format(f.n, f.name, f.to)
		else
		out[#out + 1] = ("|cff66bb66Cook first:|r |cffffffff%d %s|r  |cff999999to about %d|r"):format(f.n, f.name, f.to)
		end
		for _, m in ipairs(f.mats) do
			if m.have < m.need then out[#out + 1] = ("   |cffd0d0d0%d/%d %s|r  |cff999999shop|r"):format(m.have, m.need, m.name) end
		end
	end
	local c = p.craft
	if c then
		if big then
			heading(out, "Make now")
			out[#out + 1] = ("   %s|cffffffff%d x %s|r  |cff999999to skill %d|r"):format(made(c.spell), c.n, c.name, c.to)
		else out[#out + 1] = ("Make about |cffffffff%d %s|r  |cff999999to %d|r"):format(c.n, c.name, c.to) end
		if c.known == false and c.who then
			local text = (big and "   " or "") .. ("|cffff8040%s: %s|r"):format(c.sold and "Buy the recipe" or "Learn it first", place(c.who))
			if big then entry(out, text, c.who, true) else out[#out + 1] = text end
			goal = goal or c.who
		elseif c.known == nil and c.who then more[#more + 1] = (c.sold and "Recipe sold by " or "Recipe taught by ") .. place(c.who) end
		local shown, sale = {}, nil
		if big and #c.mats > 0 then heading(out, "Materials") end
		for _, m in ipairs(c.mats) do
			local enough = m.have >= m.need
			if not enough and m.id then
				local n, old = m.need - m.have, ns.lacks[m.id]
				if not old or n > old.n then ns.lacks[m.id] = { n = n, name = m.name, what = c.name, line = p.name, rank = c.to } end
			end
			local colour = enough and "ff66bb66" or "ffd0d0d0"
			local how = enough and "" or m.make and ((m.now or 0) > 0 and ("  |cff66bb66make %d now|r"):format(math.min(m.now, m.need - m.have)) or "  |cff999999make them yourself|r") or "  |cff999999" .. FROM[m.from] .. "|r" .. cost(m, ": ")
			-- Farm it, or the Auction House: the player's choice, for what this character can get itself.
			local spots = not enough and not m.make and m.from ~= "v" and ns.Places(m.id, m.name)
			local buy = ns.db.auction[p.line]
			if not enough and m.make and buy then how = how .. cost(m, "|cff999999, or buy for|r ") end
			if spots then
				p.choice = true
				if buy then
					local each, n = ns.Each(m.id), m.need - m.have
					sale = sale or { sum = 0, n = 0 }
					if each then
						sale.sum, sale.n = sale.sum + each * n, sale.n + 1
						how = "  " .. ns.Coins(each * n) .. (n > 1 and " |cff999999(" .. ns.Coins(each) .. "|cff999999 each)|r" or "")
					else how = "  |cff999999" .. (each == nil and "no price yet: scan" or "Auction House") .. "|r" end
					goal = goal or ns.Auction()
				else
					how = "  |cff999999" .. ((m.from == "s" or m.name:find("Leather$")) and "skin beasts" or m.from == "d" and "drops from" or "gather") .. cost(m, ", or buy for ") .. "|cff999999:|r"
				end
			elseif not enough and not m.make and m.from == "a" then goal = goal or ns.Auction() end
			if big then out[#out + 1] = ("   %s|c%s%d/%d %s|r%s%s"):format(pic(m.id), enough and colour or "ffffffff", math.min(m.have, m.need), m.need, m.name, banked(m), how)
			else out[#out + 1] = ("   |c%s%d/%d %s|r%s%s"):format(colour, math.min(m.have, m.need), m.need, m.name, banked(m), how) end
			if spots and not buy then
				for i = 1, math.min(2, #spots) do
					local s = spots[i]
					local key = s.name .. s.map
					if not shown[key] then
						shown[key] = true
						local far = s.far and (s.far < 1090 and ("%d m"):format(math.floor(s.far * 0.09144 + 0.5) * 10) or ("%.1f km"):format(s.far * 0.0009144)) or ""
						local text = (big and "      " or "") .. ("      |c%s%s|r|cff999999, %s (%s)%s|r"):format(s.hard and "ffff8040" or big and "ffd0d0d0" or "ffffffff", s.name, ns.Zone(s.map) or "?", s.lo == s.hi and s.lo or s.lo .. "-" .. s.hi,
							not big and far ~= "" and " " .. far or "")
						if big then entry(out, text, s, false, far) else out[#out + 1] = text end
					end
				end
				goal = goal or spots[1]
			end
			if not enough and m.from == "v" and #m.sellers > 0 then
				local at = ns.Nearest(m.sellers)
				goal = goal or at
				if big then entry(out, "            |cffd0d0d0" .. (place(at) or "shops") .. "|r", at, true)
				else more[#more + 1] = m.name .. ": " .. (place(at) or "shops") end
			end
		end
		if sale then
			local ah = ns.Auction()
			local text = "   |cff999999Auction House" .. (ah and ", " .. (ns.Zone(ah.map) or "?") or "") .. "|r" .. (sale.n > 1 and "|cff999999: in all|r " .. ns.Coins(sale.sum) or "")
			if big then entry(out, text, ah) else out[#out + 1] = text end
		end
		if c.note ~= "" and not (p.max > 75 and c.note:find("past 75", 1, true)) then more[#more + 1] = c.note end
	end
	if p.rare then out[#out + 1] = "The last points need a rare recipe from the Auction House: " .. p.rare .. "." end
	local g = p.gather
	if g then
		if big then heading(out, "What to do") end
		out[#out + 1] = (big and "   " or "") .. ("%s  |cff999999to %d|r"):format(g.title, g.to)
		if ns.db.spots then
			for i, s in ipairs(g.spots) do
				local level = s.lo == s.hi and s.lo or s.lo .. "-" .. s.hi
				local text = (big and "      " or "") .. ("   |c%s%s|r|cff999999, %s (%s)|r"):format(s.hard and "ffff8040" or i == 1 and "ffffffff" or "ffd0d0d0", s.name, ns.Zone(s.map) or "?", level)
				if big then entry(out, text, s) else out[#out + 1] = text end
			end
		end
		goal = goal or g.spots[1]
		if g.tip ~= "" then more[#more + 1] = g.tip end
	end
	if big and p.next and p.next[1] then
		heading(out, "Recipes to get")
		local last
		for i, n in ipairs(p.next) do
			out[#out + 1] = ("   %s|cffffffff%s|r  |cff999999from skill %d|r"):format(made(n.spell), n.name, n.from)
			local who, after = place(n.who), p.next[i + 1]
			if who and not (after and place(after.who) == who and after.sold == n.sold) then -- one teacher for several: said once, below them
				entry(out, ("            |cffd0d0d0%s %s|r"):format(n.sold and "sold by" or "taught by", who), n.who, true)
			end
		end
	end
	if big and p.train and p.train.soon then
		heading(out, "Next rank")
		entry(out, "   " .. train(p.train), p.train.who, true)
	end
	return out, goal, more
end
-- "choose: this (+1 Agility), that or those" -> one each
local function rewards(gives)
	local pick, rest = gives:match("^(choose): (.+)$")
	local t, deep, from = {}, 0, 1
	rest = (rest or gives):gsub(" or ", ", ")
	for i = 1, #rest + 1 do
		local c = rest:sub(i, i)
		if c == "(" then deep = deep + 1 elseif c == ")" then deep = deep - 1 end
		if c == "" or c == "," and deep == 0 then t[#t + 1] = rest:sub(from, i - 1); from = i + 2 end
	end
	return pick and true or false, t
end

-- Quests of the trainers: two in the window, the rest when pointing at it.
function ns.QuestWords(line, out, goal, more, big)
	if big then
		local list = ns.db.quests and ns.Quests(line) or {}
		if #list > 0 then heading(out, "Quests") end
		for i, e in ipairs(list) do
			if i > 2 then more[#more + 1] = ("|cffffd100!|r %s |cff999999(%d), %s|r"):format(e.title, e.level, place(e.who) or "a trainer")
			else
				out[#out + 1] = e.on and ("   |cffffd100?|r |cffffffff%s|r  |cff999999in your quest log|r"):format(e.title)
					or ("   |cffffd100!|r |cffffffff%s|r |cff999999(%d)|r"):format(e.title, e.level)
				if not e.on then entry(out, "            |cffd0d0d0" .. (place(e.who) or "a trainer") .. "|r", e.who, true) end
				if e.gives then
					local pick, each = rewards(e.gives)
					out[#out + 1] = "            |cff4de06a" .. (pick and "Reward, choose one:" or "Reward:") .. "|r"
					for _, g in ipairs(each) do out[#out + 1] = "               |cff999999" .. g .. "|r" end
				end
			end
			if not e.on then goal = goal or e.who end
		end
		return out, goal, more
	end
	for i, e in ipairs(ns.db.quests and ns.Quests(line) or {}) do
		local gives = e.gives and "\n    |cff4de06aReward:|r |cff999999" .. e.gives .. "|r" or ""
		local s = e.on and ("|cffffd100?|r %s  |cff999999in your quest log|r%s"):format(e.title, gives)
			or ("|cffffd100!|r %s |cff999999(%d), %s|r%s"):format(e.title, e.level, place(e.who) or "a trainer", gives)
		if i <= 2 then out[#out + 1] = s else more[#more + 1] = s end
		if not e.on then goal = goal or e.who end
	end
	return out, goal, more
end

function ns.CampWords(c)
	local out, goal, more = {}, nil, {}
	local shop
	local function mats(r)
		for _, m in ipairs(r.mats) do
			local enough = m.have >= m.need
			out[#out + 1] = ("   |c%s%d/%d %s|r%s"):format(enough and "ff66bb66" or "ffd0d0d0", math.min(m.have, m.need), m.need, m.name .. banked(m), enough and "" or "  |cff999999" .. (m.make and "make from " .. m.make or FROM[m.from]) .. "|r")
			local s = m.spot
			if s and ns.db.spots then
				out[#out + 1] = ("      |c%s%s|r|cff999999, %s (%s)|r"):format(s.hard and "ffff8040" or "ffffffff", s.name, ns.Zone(s.map) or "?", s.lo == s.hi and s.lo or s.lo .. "-" .. s.hi)
				goal = goal or s
			end
			if not enough and m.from == "v" and m.sellers and #m.sellers > 0 then
				local at = ns.Nearest(m.sellers)
				shop = shop or at
				more[#more + 1] = m.name .. ": " .. (place(at) or "shops")
			end
		end
	end
	if c.tool then out[1] = "|cffff8040You need: Flint and Tinder|r  |cff999999shop|r" end
	if not c.fire then -- one profession's part of it
	elseif c.fire.has > 0 then out[#out + 1] = ("|cff66bb66Campfire kits in your bags: %d|r"):format(c.fire.has)
	else out[#out + 1] = "Make |cffffffffBasic Campfire Kit|r"; mats(c.fire) end
	for _, r in ipairs(c.own) do
		if r.has > 0 then out[#out + 1] = ("|cff66bb66%s ready|r  |cff999999%s|r"):format(r.name, r.what)
		elseif r.boss then
			local what = r.line == 0 and ("room for %s camp items"):format(r.what) or r.what
			out[#out + 1] = ("|cffffffff%s|r  |cff999999%s|r"):format(r.name, what)
			out[#out + 1] = r.bag and "   |cff66bb66The blueprint is in your bags. Use it.|r" or "   |cffb060ffBlueprint:|r " .. r.boss
			local m = {}
			for i, e in ipairs(r.mats) do m[i] = e.need .. " " .. e.name end
			more[#more + 1] = r.name .. ": " .. table.concat(m, ", ")
		else
			local all = #r.mats > 0 and not (r.known == false and r.who)
			for _, m in ipairs(r.mats) do all = all and m.have >= m.need end
			out[#out + 1] = (all and "|cff66bb66You can make|r " or "Make ") .. ("|cffffffff%s|r  |cff999999%s|r"):format(r.name, r.line == 0 and ("room for %s camp items"):format(r.what) or r.what)
			if r.known == false and r.who then
				out[#out + 1] = "|cffff8040Learn it first: " .. place(r.who) .. "|r"
				goal = goal or r.who
			elseif r.known == nil and r.who then more[#more + 1] = r.name .. " taught by " .. place(r.who) end
			mats(r)
		end
	end
	goal = goal or shop
	for _, r in ipairs(c.later) do
		more[#more + 1] = ("Later: %s, %s %d%s"):format(r.name, r.line == 0 and "Cooking" or ns.Name[r.line], r.skill, r.boss and " (blueprint: " .. r.boss .. ")" or "")
	end
	more[#more + 1] = "One camp item for each player at a fire. Sit there for a minute, and everything placed helps you for an hour."
	return out, goal, more
end

-- A pin on the map, with the game's own marker. One the player set is replaced only by this click.
local function pinned(goal) -- whether the pin on the map is the one for this place
	local ok, p = pcall(function() return C_Map.GetUserWaypoint() end)
	local at = ok and p and p.position
	if not (goal and at and p.uiMapID == goal.map) then return false end
	return math.abs(at.x * 100 - goal.x) < 0.2 and math.abs(at.y * 100 - goal.y) < 0.2
end
function ns.Unpin()
	if pcall(function() C_Map.ClearUserWaypoint() end) then ns.Say("pin removed.") end
end
function ns.Go(goal)
	if pinned(goal) then return ns.Unpin() end
	if not (goal and goal.map and goal.map > 0) then return end -- nothing to walk to: then nothing is said either
	local ok = pcall(function()
		C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(goal.map, goal.x / 100, goal.y / 100))
		if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
	end)
	if ok then ns.Say(("pin set: %s, %s (%.0f, %.0f)."):format(goal.name, ns.Zone(goal.map) or "?", goal.x, goal.y))
	else ns.Say(("%s, %s, at %.0f, %.0f."):format(goal.name, ns.Zone(goal.map) or "?", goal.x, goal.y)) end
end

---------------------------------------------------------------- the blocks
-- One of two to choose from: solid green when chosen, dark when not. The game's red buttons can't show that.
local function choice(parent, str, w, fn)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w, 15)
	b.back = b:CreateTexture(nil, "BACKGROUND")
	b.back:SetAllPoints()
	b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	b.label:SetPoint("CENTER")
	b.label:SetText(str)
	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 1, 1, 0.15)
	b:SetScript("OnClick", fn)
	return b
end
local function choose(b, on)
	b.on = on
	if on then b.back:SetColorTexture(0.10, 0.55, 0.18, 1); b.label:SetTextColor(1, 1, 1)
	else b.back:SetColorTexture(0.20, 0.21, 0.24, 1); b.label:SetTextColor(0.72, 0.72, 0.72) end
end
local blocks = {}
local function block(i)
	local b = blocks[i]
	if b then return b end
	b = CreateFrame("Button", nil, win)
	b:SetWidth(W - 2 * PAD)
	b.title = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	b.title:SetPoint("TOPLEFT")
	b.rule = b:CreateTexture(nil, "ARTWORK") -- between one profession and the next
	b.rule:SetPoint("TOPLEFT", 0, 9)
	b.rule:SetPoint("TOPRIGHT", 0, 9)
	b.rule:SetHeight(2)
	if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("Options_HorizontalDivider") then b.rule:SetAtlas("Options_HorizontalDivider") else b.rule:SetColorTexture(0.5, 0.4, 0.25, 0.5) end
	b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	b.text:SetWidth(W - 2 * PAD)
	b.text:SetJustifyH("LEFT")
	b.text:SetSpacing(2)
	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 1, 1, 0.06)
	b.light = hl
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:SetScript("OnClick", function(self, which)
		if which == "RightButton" then ns.Unpin() else ns.Go(self.goal) end
		if GameTooltip and GameTooltip:IsShown() then self:GetScript("OnEnter")(self) end
	end)
	b:SetScript("OnEnter", function(self)
		if not GameTooltip then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		ns.TipText(GameTooltip, self.name)
		for _, l in ipairs(self.more) do ns.AddLine(GameTooltip, l, 0.8, 0.8, 0.8, true) end
		if self.goal then ns.AddLine(GameTooltip, (pinned(self.goal) and "Click to remove the pin: " or "Click for a pin on the map: ") .. self.goal.name, 0.4, 0.9, 0.4, true) end
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
	b.farm = choice(b, "Farm", 42, function() ns.db.auction[b.line] = nil; ns.Refresh() end)
	b.sale = choice(b, "Auction", 56, function() ns.db.auction[b.line] = true; ns.Refresh() end)
	b.sale:SetPoint("TOPRIGHT", 0, 2)
	b.farm:SetPoint("RIGHT", b.sale, "LEFT", -2, 0)
	b.buy = press(b, "Buy", 40, function(self) -- only at a vendor who has what is missing
		if not self.deal then return end
		self:Disable()
		ns.BuyDeal(self.deal)
		C_Timer.After(1, function() self:Enable(); ns.Offer() end)
	end)
	b.buy:SetScript("OnEnter", function(self)
		if not (GameTooltip and self.deal) then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		ns.TipText(GameTooltip, "Buy for " .. self.deal.title)
		for _, l in ipairs(ns.DealWords(self.deal)) do ns.AddLine(GameTooltip, l, 0.9, 0.9, 0.9, true) end
		GameTooltip:Show()
	end)
	b.buy:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
	b.buy:Hide()
	blocks[i] = b
	return b
end
-- One profession alone: every line stands by itself, so that a place can have its two buttons and long lines keep their margin.
local lines, used = {}, 0
local function little(row, file, name, fn)
	local b = CreateFrame("Button", nil, row)
	b:SetSize(17, 17)
	local t = b:CreateTexture(nil, "ARTWORK")
	t:SetAllPoints()
	t:SetTexture(file)
	b.pic = t
	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 1, 1, 0.3)
	b:SetScript("OnClick", function() fn(row) end)
	b:SetScript("OnEnter", function(self)
		if not GameTooltip then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		ns.TipText(GameTooltip, name)
		ns.AddLine(GameTooltip, row.goal.name, 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
	return b
end
function ns.ShowMap(goal) -- the map with a pin on it
	if not pinned(goal) then ns.Go(goal) end
	if InCombatLockdown and InCombatLockdown() then return ns.Say("the map can be opened after combat, or press M.") end
	if C_Map and C_Map.OpenWorldMap then C_Map.OpenWorldMap(goal.map) end
end
local function write(y, item)
	used = used + 1
	local row = lines[used]
	if not row then
		row = CreateFrame("Frame", nil, win)
		row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		row.text:SetJustifyH("LEFT")
		row.side = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		row.side:SetPoint("TOPRIGHT", -48, -1)
		row.side:SetTextColor(0.6, 0.6, 0.6)
		row.arrow = little(row, "Interface\\AddOns\\Pathlight\\arrow", "Pathlight's arrow leads you there", function(self)
			if PathlightTo({ name = self.goal.name, map = self.goal.map, x = self.goal.x, y = self.goal.y, npc = self.npc }) then
				ns.Say(("the arrow leads to %s."):format(self.goal.name))
			else ns.Say("Pathlight can't lead there now.") end
		end)
		row.arrow:SetPoint("TOPRIGHT", 0, 1)
		row.arrow.pic:SetVertexColor(1, 0.82, 0.2)
		row.map = little(row, "Interface\\Icons\\INV_Misc_Map_01", "Show it on the map", function(self) ns.ShowMap(self.goal) end)
		row.map:SetPoint("TOPRIGHT", -22, 1)
		lines[used] = row
	end
	local text, goal, side = item, nil, ""
	if type(item) == "table" then text, goal, row.npc, side = item.text, ns.db.go and item.goal or nil, item.npc, item.side or "" end
	row.side:SetText(side)
	row.goal = goal
	if text:sub(1, 1) == "\n" then y, text = y - 9, text:sub(2) end
	local pad = #text:match("^ *")
	pad = pad > 6 and 20 + (pad - 6) * 1.5 or pad * 3.3
	local file, _, flags = row.text:GetFont()
	if readable(file) then row.text:SetFont(file, 12, flags) end
	row.text:ClearAllPoints()
	row.text:SetPoint("TOPLEFT", pad, 0)
	row.text:SetWidth(W - 2 * PAD - pad - (goal and 46 or 0) - (side ~= "" and 52 or 0))
	row.text:SetText((text:gsub("^ +", "")))
	row.map:SetShown(goal ~= nil)
	row.arrow:SetShown(goal ~= nil and PathlightTo ~= nil)
	local h = math.max(row.text:GetStringHeight(), 12) + 4
	row:SetSize(W - 2 * PAD, h)
	row:ClearAllPoints()
	row:SetPoint("TOPLEFT", PAD, y)
	row:Show()
	return y - h
end
local function inside() return IsInInstance and readable((IsInInstance())) and true or false end
local placed = false
-- The profession open in the game's window, when ours stands beside it. nil: its overview, or none.
local function open()
	local w = docked and ns.db.only and ProfessionsFrame
	local line = w and not (type(w.BookPage) == "table" and w.BookPage:IsShown()) and readable(w.selectedSkillLine)
	return line and ns.Name[line] and line or nil
end
function ns.Refresh()
	if not ns.db then return end
	if not visible() or inside() and not docked then return win:Hide() end
	ns.lacks = {}
	local only = open()
	if only and not ns.Plan(only) then only = nil end
	local big = only ~= nil -- one alone has room for the larger letters
	local y, n = -TOP, 0
	used = 0
	local function add(name, title, out, goal, more, line)
		n = n + 1
		local b = block(n)
		b.name, b.goal, b.more = name, goal, more
		local file, _, flags = b.text:GetFont()
		if readable(file) then b.title:SetFont(file, big and 15 or 10, flags); b.text:SetFont(file, big and 12 or 10, flags) end
		b.text:SetSpacing(big and 3 or 2)
		b.text:SetPoint("TOPLEFT", 0, big and -24 or -15)
		b.rule:SetShown(n > 1)
		b.title:SetText(title)
		b.text:SetText(big and "" or table.concat(out, "\n"))
		b.line = line
		b.farm:SetShown(line ~= nil); b.sale:SetShown(line ~= nil)
		if line then
			choose(b.farm, not ns.db.auction[line])
			choose(b.sale, ns.db.auction[line] == true)
		end
		local h = 15 + b.text:GetStringHeight() + 14
		if big then
			local low = y - 24
			for _, item in ipairs(out) do low = write(low, item) end
			h = y - low + 12
		end
		b:SetHeight(h)
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", PAD, y)
		b.light:SetAlpha(goal and goal.map and goal.map > 0 and 1 or 0) -- lights up only when a click does something
		b:Show()
		y = y - h
	end
	for _, line in ipairs(ns.Order) do
		local want = ns.Secondary[line] and ns.db.others or not ns.Secondary[line] and ns.db.main
		if only then want = line == only end
		local p = want and ns.Plan(line)
		if p then
			local out, goal, more = ns.Words(p, big)
			out, goal, more = ns.QuestWords(line, out, goal, more, big)
			if line == 393 then
				more[#more + 1] = "What beasts give, by their level:"
				for _, s in ipairs(ns.Skins) do
					more[#more + 1] = ("%s Leather: %d to %s, best %d to %s. %s Hide: from %d"):format(s[8], s[3], s[6] > 60 and "60" or s[6], s[4], s[5] > 60 and "60" or s[5], s[8], s[7])
				end
			end
			add(p.name, ("%s |cff999999%d/%d|r"):format(p.name, p.rank, p.max), out, goal, more, p.choice and line or nil)
		end
	end
	local camp = ns.db.camp and ns.Camping()
	if camp and only then -- what this profession puts there; Cooking has the fire as well
		local function mine(list)
			local t = {}
			for _, e in ipairs(list) do if e.line == only or e.line == 0 and only == 185 then t[#t + 1] = e end end
			return t
		end
		camp.own, camp.later = mine(camp.own), mine(camp.later)
		if only ~= 185 then camp.fire, camp.tool = nil, nil end
		if not camp.fire and #camp.own == 0 then camp = nil end
	end
	if camp then add("Camping", "Camping", ns.CampWords(camp)) end
	for i = n + 1, #blocks do blocks[i]:Hide() end
	for i = used + 1, #lines do lines[i]:Hide() end
	if n == 0 then
		local b = block(1)
		b.farm:Hide(); b.sale:Hide()
		b.name, b.goal, b.more = "No professions yet", nil, { "Gathering ones, like Skinning or Mining, cost nothing and earn money while levelling." }
		b.title:SetText("No professions yet")
		b.text:SetPoint("TOPLEFT", 0, -15)
		b.rule:Hide()
		b.text:SetText("|cff999999Learn one at a trainer in any city, and it shows up here.|r")
		b:SetHeight(40)
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", PAD, y)
		b:Show()
		y = y - 40
	end
	win:SetHeight(-y + 2)
	win:Show()
	if not placed and not docked then placed = true; hold() end
	ns.BuyButtons()
	ns.DrawList()
end

---------------------------------------------------------------- the shopping list
local list, options
function ns.DrawList()
	if not (list and list:IsShown()) then return end
	local out = {}
	local only = open()
	for _, line in ipairs(ns.Order) do
		if only and line == only or not only and (ns.Secondary[line] and ns.db.others or not ns.Secondary[line] and ns.db.main) then
			local all, max = ns.Shopping(line)
			if #all > 0 then
				out[#out + 1] = ("|cffffd100%s, up to %d|r"):format(ns.Name[line], max)
				local sum, priced = 0, 0
				for _, from in ipairs({ "v", "g", "s", "d", "f", "e", "c", "a" }) do
					for _, e in ipairs(all) do
						if e.from == from then
							local each = from ~= "v" and ns.Each(e.id)
							if each then sum, priced = sum + each * e.need, priced + 1 end
							out[#out + 1] = ("  %d %s  |cff999999%s|r%s"):format(e.need, e.name, FROM[from], each and "|cff999999:|r " .. ns.Coins(each * e.need) or "")
						end
					end
				end
				if priced > 1 then out[#out + 1] = "  |cff999999All of these at the Auction House:|r " .. ns.Coins(sum) end
			end
		end
	end
	list.text:SetText(#out > 0 and table.concat(out, "\n") or "You have all you need up to your next rank.")
	list:SetHeight(list.text:GetStringHeight() + 46)
end
function ns.ToggleList()
	if list and list:IsShown() then return list:Hide() end
	if not list then
		list = CreateFrame("Frame", "ProfessionlightList", win)
		list:SetWidth(332)
		list:SetPoint("TOPLEFT", win, "TOPRIGHT", 8, 0)
		list:SetClampedToScreen(true)
		list:EnableMouse(true)
		ns.GameFrame(list, "Still to get", function() list:Hide() end)
		list.text = list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		list.text:SetPoint("TOPLEFT", 16, -30)
		list.text:SetWidth(300)
		list.text:SetJustifyH("LEFT")
		list.text:SetSpacing(2)
	end
	if options and options:IsShown() then options:Hide() end
	list:Show()
	ns.DrawList()
end

---------------------------------------------------------------- the options
function ns.ToggleOptions()
	if options and options:IsShown() then return options:Hide() end
	if list then list:Hide() end
	if not options then
		options = CreateFrame("Frame", "ProfessionlightOptions", win)
		options:SetSize(340, 474)
		options:SetPoint("TOPLEFT", win, "TOPRIGHT", 8, 0)
		options:SetClampedToScreen(true)
		options:EnableMouse(true)
		ns.GameFrame(options, "Options", function() options:Hide() end)
		for i, o in ipairs({ { "main", "Main professions" }, { "others", "Cooking, First Aid and Fishing" }, { "camp", "Camping" }, { "quests", "Quests of the profession trainers" }, { "spots", "Good places to gather" },
			{ "fish", "Cook fish instead of meat" }, { "alert", "Tell me when I can train the next rank" }, { "buy", "Buy button at a vendor for what is missing" }, { "skins", "Show in tooltips what beasts, ore, herbs and gear give" }, { "cost", "Auction House prices, if you have Auctionator" }, { "mini", "Menu button by the minimap" }, { "beside", "Button at the profession window" }, { "only", "Beside it: only the profession I open" }, { "go", "Map and arrow buttons at places" }, { "frame", "Frame like the game's own windows" }, { "lock", "Lock the window in place" } }) do
			local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
			c:SetSize(22, 22)
			c:SetPoint("TOPLEFT", 12, -6 - i * 24)
			c:SetChecked(ns.db[o[1]])
			c:SetScript("OnClick", function(self) ns.db[o[1]] = self:GetChecked() and true or false; if o[1] == "mini" then ns.ShareButton() end if o[1] == "beside" then ns.Place() end if o[1] == "frame" then ns.WearFrames() end ns.Refresh() end)
			local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			s:SetPoint("LEFT", c, "RIGHT", 4, 0)
			s:SetText(o[2])
			if o[1] == "alert" then ns.Bell(options, "alert", 2, -14, -17 - i * 24, true) end
		end
		local size = options:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		size:SetPoint("BOTTOMLEFT", 74, 16)
		local function set(d)
			ns.db.scale = math.max(0.7, math.min(2, math.floor((ns.db.scale + d) * 10 + 0.5) / 10))
			size:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
			ns.Place()
		end
		press(options, "-", 24, function() set(-0.1) end):SetPoint("BOTTOMLEFT", 12, 12)
		press(options, "+", 24, function() set(0.1) end):SetPoint("BOTTOMLEFT", 40, 12)
		press(options, "Reset position", 100, function() ns.db.at = nil; ns.Place() end):SetPoint("BOTTOMLEFT", 140, 12)
		size:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
		local v = options:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		v:SetPoint("BOTTOMRIGHT", -10, 14)
		v:SetText("v" .. ns.VERSION)
	end
	options:Show()
end
-- The game's profession window, if it is open.
local function bench()
	for _, n in ipairs({ "ProfessionsFrame", "TradeSkillFrame", "CraftFrame" }) do
		local w = _G[n]
		if w and w.IsVisible and w:IsVisible() and readable(w:GetRight()) then return w end
	end
end
-- How far the small tabs on its right edge stick out, whoever made them, and the lowest of them: its frame, place, size and the
-- way down to the next (all in the window's own measure, from its top right corner).
local knob
local function tabs(w)
	local s, right, top, low = w:GetEffectiveScale(), readable(w:GetRight()), readable(w:GetTop()), readable(w:GetBottom())
	if not (right and top and low and EnumerateFrames) then return 0 end
	right, top, low = right * s, top * s, low * s
	local out, all, b = 0, {}, EnumerateFrames()
	-- Each frame on its own: in and after fights some of them (name plates, health bars) hide even where they are, and asking
	-- is an error then. One of those must not end the search.
	local function look(f)
		if f == w or f == knob or f.IsForbidden and f:IsForbidden() or not f:IsVisible() then return end
		local l, r, t, d = readable(f:GetLeft()), readable(f:GetRight()), readable(f:GetTop()), readable(f:GetBottom())
		if not (l and r and t and d) then return end
		local e = f:GetEffectiveScale()
		l, r, t, d = l * e, r * e, t * e, d * e
		if r - l <= 80 * s and math.abs(l - right) <= 14 * s and t <= top and t >= low then
			out = math.max(out, r - right)
			if r - l >= 24 * s and t - d >= 24 * s and t - d <= 80 * s then all[#all + 1] = { f = f, l = l, t = t, w = r - l, h = t - d } end
		end
	end
	while b do
		pcall(look, b)
		b = EnumerateFrames(b)
	end
	local last
	for _, a in ipairs(all) do -- of frames in each other the outer one
		if not last or a.t - a.h < last.t - last.h - 1 or math.abs(a.t - a.h - last.t + last.h) <= 1 and a.w * a.h > last.w * last.h then last = a end
	end
	if not last then return out / s end
	local step
	for _, a in ipairs(all) do
		local d = a.t - last.t
		if d > last.h * 0.8 and d < last.h * 1.6 and (not step or d < step) then step = d end
	end
	local seen = {}
	for _, a in ipairs(all) do seen[a.f] = true end
	return out / s, { seen = seen, f = last.f, x = (last.l - right) / s, y = (last.t - top - (step or last.h + 2 * s)) / s, w = last.w / s, h = last.h / s }
end
-- The lowest of the game's own tabs there, by the names it gives them. Ours hangs on it, so nothing has to be measured.
local function own(w)
	local f = w.ProfessionsOverviewTab
	for _, t in ipairs(type(w.rightProfessionTabs) == "table" and w.rightProfessionTabs or {}) do if t:IsShown() then f = t end end
	return f and f:IsShown() and { f = f, hang = true, x = 0, w = f:GetWidth(), h = f:GetHeight() } or nil
end
-- The looks of another tab, for ours: its frame and glow, and where its icon sits.
local function copy(from, to, layer)
	local t = layer == "MASK" and knob:CreateMaskTexture() or knob:CreateTexture(nil, layer)
	local atlas = from.GetAtlas and readable(from:GetAtlas())
	local file = not atlas and readable(from:GetTexture())
	if atlas then t:SetAtlas(atlas)
	elseif file then
		t:SetTexture(file)
		if layer ~= "MASK" then t:SetTexCoord(from:GetTexCoord()) end
	else return nil end
	local l, top, w, h = to[1], to[2], to[3], to[4]
	t:SetSize(w, h)
	t:SetPoint("TOPLEFT", l, top)
	return t
end
local function dress(last)
	local m = last.f
	local k = m:GetEffectiveScale() / knob:GetEffectiveScale()
	local left, top = m:GetLeft(), m:GetTop()
	local function at(r) return { (r:GetLeft() - left) * k, (r:GetTop() - top) * k, r:GetWidth() * k, r:GetHeight() * k } end
	local icon, glow, back, mask
	for _, r in ipairs({ m:GetRegions() }) do
		local kind = r:GetObjectType()
		if kind == "MaskTexture" then mask = mask or r
		elseif kind == "Texture" then
			local atlas = r.GetAtlas and readable(r:GetAtlas())
			local n = atlas and atlas:lower() or ""
			if r == m.Icon or r == m.icon then icon = r
			elseif r == m.SelectedTexture or n:find("select", 1, true) or not glow and (n:find("glow", 1, true) or n:find("active", 1, true)) then glow = r
			elseif n:find("hover", 1, true) or n:find("highlight", 1, true) then -- ours has its own
			elseif atlas and not back or r == m.Background then back = r
			elseif not atlas and not icon and readable(r:GetTexture()) then icon = r end
		end
	end
	if not (back and icon) then return false end
	local b = copy(back, at(back), "BACKGROUND")
	if not b then return false end
	local p = at(icon)
	local cut = mask and copy(mask, at(mask), "MASK")
	if cut then knob.icon:AddMaskTexture(cut)
	else p = { p[1] + p[3] * 0.08, p[2] - p[4] * 0.08, p[3] * 0.84, p[4] * 0.84 } end -- clear of the corners
	knob.icon:ClearAllPoints()
	knob.icon:SetSize(p[3], p[4])
	knob.icon:SetPoint("TOPLEFT", p[1], p[2])
	knob.edge:Hide()
	knob.glow = glow and copy(glow, at(glow), "OVERLAY")
	if knob.glow then
		knob.light:Hide()
		local hover = copy(glow, at(glow), "HIGHLIGHT")
		if hover then hover:SetAlpha(0.5) end
	end
	return true
end
-- A tab of our own under the others: opens and closes the window here.
local function tab(w, last)
	if not knob then
		knob = CreateFrame("Button", "ProfessionlightTab", w)
		local edge = knob:CreateTexture(nil, "BACKGROUND")
		edge:SetAllPoints()
		knob.edge = edge
		local icon = knob:CreateTexture(nil, "ARTWORK")
		icon:SetPoint("TOPLEFT", 3, -3)
		icon:SetPoint("BOTTOMRIGHT", -3, 3)
		icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
		icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		knob.icon = icon
		local hl = knob:CreateTexture(nil, "HIGHLIGHT")
		hl:SetAllPoints()
		hl:SetColorTexture(1, 1, 1, 0.15)
		knob.light = hl
		knob:SetScript("OnClick", function()
			ns.db.open = not docked
			if docked then ns.db.shown = false end -- closed is closed, not back at its old place
			ns.Place()
			ns.Refresh()
		end)
		knob:SetScript("OnEnter", function(self)
			if not GameTooltip then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			ns.TipText(GameTooltip, "Professionlight")
			ns.AddLine(GameTooltip, docked and "Click to close" or "Click to see what to make next", 0.8, 0.8, 0.8, true)
			GameTooltip:Show()
		end)
		knob:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
	end
	-- No tab found: where it was the last time, else at the bottom of the edge, where it covers no other and none covers it.
	local at = last or knob.last or { x = 2, y = 50 - (tonumber(readable(w:GetHeight())) or 500), w = 40, h = 40 }
	if last and not last.hang then knob.last = { x = last.x, y = last.y, w = last.w, h = last.h } end
	local x, wide = at.x, at.w
	knob:SetParent(w)
	knob:SetSize(wide, at.h)
	knob:ClearAllPoints()
	if at.hang then knob:SetPoint("TOPLEFT", at.f, "BOTTOMLEFT", 0, -2)
	else knob:SetPoint("TOPLEFT", w, "TOPRIGHT", x, at.y) end
	if last and not knob.dressed and (knob.tries or 0) < 3 then
		knob.tries = (knob.tries or 0) + 1
		local ok, done = pcall(dress, last)
		knob.dressed = ok and done or nil
		local info = C_Texture and C_Texture.GetAtlasInfo
		if not knob.dressed and knob.tries == 3 and info and info("questlog-tab-side") then -- built some other way: the game's own side tab
			knob.edge:SetAtlas("questlog-tab-side")
			knob.icon:ClearAllPoints()
			knob.icon:SetPoint("TOPLEFT", last.w * 0.1, -last.h * 0.14)
			knob.icon:SetPoint("BOTTOMRIGHT", -last.w * 0.2, last.h * 0.14)
			knob.dressed = true
		end
	end
	if knob.glow then knob.glow:SetShown(ns.db.open and true or false)
	elseif knob.dressed then knob.icon:SetAlpha(ns.db.open and 1 or 0.7)
	elseif ns.db.open then knob.edge:SetColorTexture(1, 0.82, 0.2, 1)
	else knob.edge:SetColorTexture(0.35, 0.28, 0.18, 1) end
	knob:Show()
	return x + wide
end
local function dock(w, out)
	local side
	pcall(function() -- to the left only when it fits there and not to the right
		local s, mine, wide = w:GetEffectiveScale(), W * win:GetEffectiveScale(), UIParent:GetWidth() * UIParent:GetEffectiveScale()
		side = (w:GetRight() + out + 8) * s + mine > wide and w:GetLeft() * s - 8 >= mine
	end)
	-- An anchor's distance counts in the measure of the window that is moved.
	local k = w:GetEffectiveScale() / win:GetEffectiveScale()
	ok = pcall(function()
		if side then win:SetPoint("TOPRIGHT", w, "TOPLEFT", -8, 0) else win:SetPoint("TOPLEFT", w, "TOPRIGHT", out * k + 8, 0) end
	end)
	return ok and win:GetLeft() ~= nil
end
local hooked = {}
local function again() ns.Place(); ns.Refresh() end
local function hook()
	for _, n in ipairs({ "ProfessionsFrame", "TradeSkillFrame", "CraftFrame" }) do
		local w = _G[n]
		if w and w.HookScript and not hooked[w] then
			hooked[w] = true
			w:HookScript("OnShow", function() C_Timer.After(0, again) end)
			if w.RightTabSelected and hooksecurefunc then -- another profession, or the overview
				hooksecurefunc(w, "RightTabSelected", function() C_Timer.After(0, function() if docked then ns.Refresh() end end) end)
			end
			w:HookScript("OnHide", function() C_Timer.After(0.25, again) end) -- from one profession to the next it may close and open again
		end
	end
end
-- The overview of all professions opens without a word: the window is watched from the moment the game has built it.
function ns.Built() hook(); if ns.db and ns.db.beside and bench() then ns.Beside() end end
function ns.Beside() -- when a profession window opens or closes; the game may build it only now, and others add their tabs a moment later
	C_Timer.After(0.05, function() hook(); again() end)
	for _, t in ipairs({ 0.4, 1 }) do C_Timer.After(t, function() if ns.db.beside and bench() then again() end end) end
end
function ns.Place()
	win:SetScale(ns.db.scale)
	local w = ns.db.beside and bench()
	docked = w and ns.db.open or false
	local out = 0
	if w then
		local ok, far, last = pcall(tabs, w)
		out = ok and far or 0
		last = ok and last or nil
		local had, game = pcall(own, w)
		if had and game and not (last and last.f ~= game.f and last.seen[game.f]) then last = game end -- unless another addon has one below
		local fine, mine = pcall(tab, w, last)
		if fine then out = math.max(out, mine) end
	elseif knob then knob:Hide() end
	win:ClearAllPoints()
	if docked then
		if dock(w, out) then return end
		win:ClearAllPoints() -- it did not take: at its own place then
	end
	if ns.db.at then win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.at[1], ns.db.at[2])
	else win:SetPoint("LEFT", UIParent, "LEFT", 60, 120); placed = false end
end
function ns.Toggle(quiet)
	if not ns.db then return end
	local peek = docked -- the tab there brings it back
	if visible() then
		ns.db.shown = false
		if docked then ns.db.open = false; ns.Place() end
	else ns.db.shown = true end
	ns.Refresh()
	if not ns.db.shown and not quiet and not peek then ns.Say(ns.Pad and "hidden. The addon list by the minimap brings it back." or ns.db.mini and Minimap and "hidden. The minimap button brings it back." or "hidden. /professionlight brings it back.") end
end

---------------------------------------------------------------- at a vendor
-- What this shop sells and the plan still lacks, a line for each profession. Bought only when the button is pressed.
local function money(c)
	local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
	return (g > 0 and g .. "g " or "") .. (s > 0 and s .. "s " or "") .. ((k > 0 or c == 0) and k .. "c" or ""):gsub(" $", "")
end
local function wares() -- item -> { place in the shop's list, price of a pile, pile, how many are left }
	local t, M = {}, C_MerchantFrame
	for i = 1, tonumber(readable(GetMerchantNumItems and GetMerchantNumItems())) or 0 do
		local id = GetMerchantItemID and readable(GetMerchantItemID(i))
		local price, pile, left, other
		if M and M.GetItemInfo then
			local e = M.GetItemInfo(i)
			if e then price, pile, left, other = readable(e.price), readable(e.stackCount), readable(e.numAvailable), readable(e.hasExtendedCost) end
		elseif GetMerchantItemInfo then
			local _, _, p, s, n, _, _, x = GetMerchantItemInfo(i)
			price, pile, left, other = readable(p), readable(s), readable(n), readable(x)
		end
		if id and type(price) == "number" and price > 0 and not other then t[id] = { i = i, price = price, pile = math.max(1, pile or 1), left = left or -1 } end
	end
	return t
end
local function offers()
	local out, sells = {}, wares()
	local function look(title, mats, block)
		local e, at = { title = title, block = block or title, cost = 0 }, {}
		for _, m in ipairs(mats) do
			local w, short = m.from == "v" and sells[m.id], m.need - m.have
			if w and short > 0 then
				if at[m.id] then at[m.id].n = at[m.id].n + short
				else at[m.id] = { id = m.id, name = m.name, n = short, w = w }; e[#e + 1] = at[m.id] end
			end
		end
		for k = #e, 1, -1 do
			local b = e[k]
			b.n = math.ceil(b.n / b.w.pile) * b.w.pile
			if b.w.left >= 0 then b.n = math.min(b.n, b.w.left * b.w.pile) end
			if b.n <= 0 then table.remove(e, k) else b.cost = b.w.price * b.n / b.w.pile; e.cost = e.cost + b.cost end
		end
		if #e > 0 then out[#out + 1] = e end
	end
	for _, line in ipairs(ns.Order) do
		local want = ns.Secondary[line] and ns.db.others or not ns.Secondary[line] and ns.db.main
		local p = want and ns.Plan(line)
		for _, f in ipairs(p and p.first or {}) do look(f.name, f.mats, p.name) end
		if p and p.craft and p.craft.known ~= false then look(p.name, p.craft.mats) end
	end
	local camp, mats = ns.db.camp and ns.Camping(), {}
	if camp and camp.tool then mats[1] = { id = 4471, name = "Flint and Tinder", need = 1, have = 0, from = "v" } end
	local function camping(r) -- not what is ready, waits for a blueprint or has to be learned first
		if r and r.has == 0 and not r.boss and r.known ~= false then for _, m in ipairs(r.mats) do mats[#mats + 1] = m end end
	end
	camping(camp and camp.fire)
	for _, r in ipairs(camp and camp.own or {}) do camping(r) end
	if #mats > 0 then look("Camping", mats) end
	return out
end
local function buy(e)
	if not (MerchantFrame and MerchantFrame:IsShown()) then return end
	local sells, names = wares(), {}
	for _, b in ipairs(e) do
		local w, left = sells[b.id], b.n
		local most = w and GetMerchantItemMaxStack and tonumber(readable(GetMerchantItemMaxStack(w.i))) or w and w.pile or 1
		most = math.max(w and w.pile or 1, most)
		while w and left > 0 do
			local n = math.min(left, most)
			BuyMerchantItem(w.i, n)
			left = left - n
		end
		if w then names[#names + 1] = b.n .. " " .. b.name end
	end
	if #names > 0 then ns.Say(("bought %s for %s."):format(table.concat(names, " and "), money(e.cost))) end
end
ns.BuyDeal = buy
function ns.DealWords(e)
	local out, have = {}, tonumber(readable(GetMoney and GetMoney())) or 0
	for _, b in ipairs(e) do out[#out + 1] = ("%d %s  |cff999999%s|r"):format(b.n, b.name, money(b.cost)) end
	if #e > 1 then out[#out + 1] = "Together: " .. money(e.cost) end
	if e.cost > have then out[#out + 1] = "|cffff5040Not enough money|r" end
	return out
end
local function deals() return ns.db and ns.db.buy and MerchantFrame and MerchantFrame:IsShown() and offers() or {} end
-- A Buy button at each profession the open shop has something for: the first thing to make comes first.
function ns.BuyButtons()
	local now, have = deals(), tonumber(readable(GetMoney and GetMoney())) or 0
	for _, b in ipairs(blocks) do
		local deal
		for _, e in ipairs(now) do if e.block == b.name then deal = e; break end end
		b.buy.deal = deal
		b.buy:SetShown(deal ~= nil)
		if deal then
			b.buy:ClearAllPoints()
			if b.line then b.buy:SetPoint("RIGHT", b.farm, "LEFT", -4, 0) else b.buy:SetPoint("TOPRIGHT", 0, 2) end
			if deal.cost > have then b.buy:Disable() else b.buy:Enable() end
		end
	end
end
function ns.Offer() if win:IsShown() then ns.Refresh() end end
local till = CreateFrame("Frame")
for _, e in ipairs({ "MERCHANT_SHOW", "MERCHANT_UPDATE", "MERCHANT_CLOSED" }) do till:RegisterEvent(e) end
till:SetScript("OnEvent", function(_, e)
	if e == "MERCHANT_SHOW" then closed = false end
	if e == "MERCHANT_CLOSED" then C_Timer.After(0, ns.BuyButtons) return end
	C_Timer.After(0.4, ns.Offer) -- once the shop's list is in
end)

---------------------------------------------------------------- tooltips: what a beast's skin gives, and which beasts give a leather
local NOSKIN = { Spider = true, Scorpid = true, Crab = true } -- beasts without a skin
-- Hydras, dragonkin, worgen and others that give leather without being called beasts (made by skins.py).
local SKINNED = " 193 205 206 335 441 507 533 534 740 741 742 743 744 745 746 819 898 920 1042 1043 1044 1045 1046 1047 1048 1049 1050 1069 1134 1135 1137 1271 1388 1547 1548 1549 1749 1769 1770 1779 1782 1892 1893 1896 1924 1972 2248 2249 2250 2251 2447 2452 2529 2725 2726 3398 3529 3531 3533 3721 3774 3789 3791 3792 3815 3851 3853 3854 3855 3857 3859 3886 3914 3927 4016 4017 4066 4279 4323 4324 4328 4329 4331 4334 4339 4374 4678 4681 4685 4829 5276 5277 5278 5280 5283 5292 5293 5295 5296 5297 5299 5312 5314 5317 5319 5320 5346 5709 5718 5719 5720 5721 5722 5912 5993 6010 6109 6129 6130 6131 6140 6170 6347 6348 6349 6582 7040 7041 7042 7043 7044 7045 7046 7047 7048 7049 7125 7126 7333 7334 7435 7436 7437 7457 7458 7459 7460 7462 7997 8120 8196 8197 8198 8204 8280 8319 8437 8438 8479 8497 8596 8597 8598 8662 8675 8718 8921 8922 8964 8976 9042 9096 9568 10083 10162 10184 10196 10197 10202 10264 10296 10321 10339 10356 10363 10366 10371 10372 10442 10447 10659 10660 10661 10662 10663 10664 10667 10678 10740 10814 10929 11496 11981 11983 12017 12129 12207 12422 12435 12460 12461 12463 12464 12465 12467 12468 12474 12475 12476 12477 12478 12479 12496 12497 12498 12899 12940 13020 13976 14020 14022 14023 14024 14025 14272 14388 14398 14445 14473 14474 14475 14601 14750 14887 14888 14889 14890 14986 15185 15192 15316 15319 15320 15323 15325 15327 15336 15338 15378 15379 15380 15412 15718 "
local function leather(data) -- the game itself says so on the body
	local lines = type(data) == "table" and data.lines
	for i = 2, math.min(8, type(lines) == "table" and #lines or 0) do
		local t = readable(lines[i].leftText)
		if t and t == (UNIT_SKINNABLE_LEATHER or "Skinnable") then return true end
	end
end
local wanted = {} -- what the tooltip at hand names and a plan wants
local function want(id) if ns.lacks[id] then wanted[#wanted + 1] = ns.lacks[id] end return "" end
local function why(tip) -- on lines of their own: how many, and what for
	for i, w in ipairs(wanted) do
		if i <= 3 then ns.AddLine(tip, ("You need %d %s for %s (%s to %d)"):format(w.n, w.name, w.what, w.line, w.rank), 0.3, 0.88, 0.42, true) end
	end
	wanted = {}
end
-- What ten skins give, by five levels of the beast: { up to level, leather and how many of it ... ; hides, about one in twenty }.
-- Counted in the original game (Classic's loot tables), where Forever took them from.
local TEN = {
	{ 5, { { nil, "mostly Ruined Leather Scraps", 0 }, { 2318, "Light Leather", 1 } }, {} },
	{ 10, { { nil, "mostly Ruined Leather Scraps", 0 }, { 2318, "Light Leather", 4 } }, {} },
	{ 15, { { 2318, "Light Leather", 9 } }, { { 783, "Light Hide" } } },
	{ 20, { { 2318, "Light Leather", 7 }, { 2319, "Medium Leather", 2 } }, { { 783, "Light Hide" }, { 4232, "Medium Hide" } } },
	{ 25, { { 2318, "Light Leather", 6 }, { 2319, "Medium Leather", 5 } }, { { 4232, "Medium Hide" }, { 783, "Light Hide" } } },
	{ 30, { { 2319, "Medium Leather", 7 }, { 4234, "Heavy Leather", 2 } }, { { 4232, "Medium Hide" }, { 4235, "Heavy Hide" } } },
	{ 35, { { 4234, "Heavy Leather", 5 }, { 2319, "Medium Leather", 4 } }, { { 4232, "Medium Hide" }, { 4235, "Heavy Hide" } } },
	{ 40, { { 4234, "Heavy Leather", 8 }, { 4304, "Thick Leather", 2 } }, { { 4235, "Heavy Hide" }, { 8169, "Thick Hide" } } },
	{ 45, { { 4304, "Thick Leather", 5 }, { 4234, "Heavy Leather", 4 } }, { { 4235, "Heavy Hide" }, { 8169, "Thick Hide" } } },
	{ 50, { { 4304, "Thick Leather", 8 }, { 8170, "Rugged Leather", 2 } }, { { 8169, "Thick Hide" }, { 8171, "Rugged Hide" } } },
	{ 55, { { 8170, "Rugged Leather", 5 }, { 4304, "Thick Leather", 4 } }, { { 8169, "Thick Hide" }, { 8171, "Rugged Hide" } } },
	{ 99, { { 8170, "Rugged Leather", 7 }, { 4304, "Thick Leather", 1 } }, { { 8171, "Rugged Hide" } } },
}
function ns.SkinWords(level, skill)
	local out, rare = {}, {}
	for _, t in ipairs(TEN) do
		if level <= t[1] then
			for _, e in ipairs(t[2]) do out[#out + 1] = (e[3] > 0 and "about " .. e[3] .. " " or "") .. e[2] .. (e[1] and want(e[1]) or "") end
			for _, e in ipairs(t[3]) do rare[#rare + 1] = e[2] .. want(e[1]) end
			break
		end
	end
	local need = ns.SkinNeed(level)
	return "|cffe0a060Skinning:|r " .. table.concat(out, ", "):gsub(", about ", ", ") .. " in 10 skins" .. (#rare > 0 and "|cff999999. Rarely " .. table.concat(rare, " or ") .. "|r" or ""), need > skill and need or nil
end
local function onBeast(tip, data)
	wanted = {}
	if not (ns.db and ns.db.skins) or tip ~= GameTooltip or not UnitExists("mouseover") then return end
	local skill = ns.Skill(393)
	if not skill then return end
	local kind, level = readable(UnitCreatureType("mouseover")), readable(UnitLevel("mouseover"))
	local family = UnitCreatureFamily and readable(UnitCreatureFamily("mouseover"))
	if type(level) ~= "number" or level < 1 then return end
	if (kind ~= "Beast" or NOSKIN[family or ""]) and not leather(data) then
		local guid = readable(UnitGUID("mouseover"))
		local id = type(guid) == "string" and guid:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")
		if not id or not SKINNED:find(" " .. id .. " ", 1, true) then return end
	end
	if UnitPlayerControlled and readable(UnitPlayerControlled("mouseover")) then return end -- somebody's pet
	local words, need = ns.SkinWords(level, skill)
	ns.AddLine(tip, words, 1, 1, 1, true)
	why(tip)
	if need then ns.AddLine(tip, ("Needs Skinning %d, you have %d"):format(need, skill), 1, 0.3, 0.2) end
end
local function onLeather(tip, data)
	wanted = {}
	if not (ns.db and ns.db.skins) then return end
	local id = type(data) == "table" and readable(data.id)
	for _, s in ipairs(ns.Skins) do
		if id == s[1] or id == s[2] then
			local hide = id == s[2]
			ns.AddLine(tip, ("|cffe0a060Skinning:|r beasts of level %d to %d, best %d to %d"):format(hide and s[7] or s[3], math.min(60, s[6]), s[4], math.min(60, s[5])) .. (hide and ". About 1 in 20 skins" or "") .. want(id), 1, 1, 1, true)
			why(tip)
		end
	end
end
-- An ore vein, a herb or a pool of fish: what is in it, and the skill it takes.
local found
local function onNode(tip, data)
	wanted = {}
	if not (ns.db and ns.db.skins) or tip ~= GameTooltip or type(data) ~= "table" then return end
	local l = type(data.lines) == "table" and data.lines[1]
	local name = l and readable(l.leftText)
	if type(name) ~= "string" then return end
	if not found then
		found = {}
		for n, line, need, items, more in ns.NodeText:gmatch("([^\n\t]+)\t(%d+)\t(%d+)\t([^\n\t]*)\t([^\n\t]*)") do
			found[n] = { line = tonumber(line), need = tonumber(need), items = items, more = more }
		end
	end
	local e = found[name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")]
	local skill = e and ns.Skill(e.line)
	if not skill then return end
	local function list(s)
		local t = {}
		for id, n in s:gmatch("(%d+):([^,]+)") do t[#t + 1] = n .. want(tonumber(id)) end
		return table.concat(t, ", ")
	end
	ns.AddLine(tip, ("|cffe0a060%s:|r %s%s"):format(ns.Name[e.line], list(e.items), e.more ~= "" and " |cff999999now and then: " .. list(e.more) .. "|r" or ""), 1, 1, 1, true)
	why(tip)
	if e.need > skill then ns.AddLine(tip, ("Needs %s %d, you have %d"):format(ns.Name[e.line], e.need, skill), 1, 0.3, 0.2)
	elseif e.line ~= 356 and skill >= e.need + 100 then ns.AddLine(tip, "Gives no more skill points", 0.6, 0.6, 0.6) end
end
-- Green and blue gear for an enchanter: what it breaks into.
local breaks, dusts
local function onGear(tip, data)
	wanted = {}
	if not (ns.db and ns.db.skins) or not ns.Skill(333) then return end
	local get = TooltipUtil and TooltipUtil.GetDisplayedItem or tip.GetItem
	local ok, _, link = pcall(get, tip)
	link = ok and readable(link)
	if type(link) ~= "string" then return end
	local id = type(data) == "table" and tonumber(readable(data.id))
	if id and tonumber(link:match("item:(%d+)")) ~= id then return end -- a recipe: the game names what it makes
	local _, _, quality, level = C_Item.GetItemInfo(link)
	local class = select(6, C_Item.GetItemInfoInstant(link))
	if type(quality) ~= "number" or type(level) ~= "number" or not (quality == 2 or quality == 3) or not (class == 2 or class == 4) then return end
	if not breaks then
		breaks, dusts = {}, {}
		for c, q, lo, hi, loot in ns.DustText:gmatch("(%d+):(%d+):(%d+):(%d+):([^;]+)") do breaks[#breaks + 1] = { tonumber(c), tonumber(q), tonumber(lo), tonumber(hi), loot } end
		for id, n in ns.DustNames:gmatch("(%d+)=([^;]+)") do dusts[id] = n end
	end
	for _, b in ipairs(breaks) do
		if b[1] == class and b[2] == quality and level >= b[3] and level <= b[4] then
			local t = {}
			for id, chance, from, to in b[5]:gmatch("(%d+)%*([%d%.]+)%*(%d+)%*(%d+)") do
				if tonumber(chance) >= 3 then
					t[#t + 1] = ("%s%s %s%s"):format(from == to and from or from .. "-" .. to, "", dusts[id] or "?", want(tonumber(id))) .. (tonumber(chance) < 99 and (" |cff999999%d%%|r"):format(tonumber(chance) + 0.5) or "")
				end
			end
			ns.AddLine(tip, "|cffe0a060Disenchant:|r " .. table.concat(t, ", "), 1, 1, 1, true)
			why(tip)
			return
		end
	end
end
do
	local P, T = TooltipDataProcessor, Enum and Enum.TooltipDataType
	if P and P.AddTooltipPostCall and T then
		if T.Unit then P.AddTooltipPostCall(T.Unit, function(tip, data) pcall(onBeast, tip, data) end) end
		if T.Item then P.AddTooltipPostCall(T.Item, function(tip, data) pcall(onLeather, tip, data); pcall(onGear, tip, data) end) end
		if T.Object then P.AddTooltipPostCall(T.Object, function(tip, data) pcall(onNode, tip, data) end) end
	end
end

---------------------------------------------------------------- when to look
-- Said once for each rank: the trainer can take the character further.
local function tell()
	if not ns.db.alert then return end
	for _, line in ipairs(ns.Order) do
		local p = ns.Plan(line)
		local t = p and p.train
		if t and not t.soon and ns.db.told[line .. t.rank] == nil then
			ns.db.told[line .. t.rank] = true
			local who = place(t.who)
			local msg = ("%s %d: you can become %s now%s."):format(p.name, p.rank, t.rank, who and " (" .. who .. ")" or "")
			ns.Say(msg)
			if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, ns.T(msg), 1, 0.82, 0) end
			ns.Ring("alert", 2)
		end
	end
end
local waiting, skills = false, false
local function soon(train) -- however many events come at once, one look
	skills = skills or train
	if waiting then return end
	waiting = true
	C_Timer.After(0.5, function()
		waiting = false
		local t = skills
		skills = false
		ns.level = readable(UnitLevel("player")) or ns.level
		if t then tell() end
		ns.Refresh()
		if MerchantFrame and MerchantFrame:IsShown() then ns.Offer() end
	end)
end
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e, msg)
	if e == "PLAYER_LOGIN" then
		ProfessionlightDB = ProfessionlightDB or {}
		ns.db = ProfessionlightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		ns.db.told = ns.db.told or {}
		ns.db.auction = ns.db.auction or {} -- professions whose materials come from the Auction House
		ns.db.learned = ns.db.learned or {} -- camping blueprints
		ns.level, ns.race = UnitLevel("player"), select(2, UnitRace("player"))
		ns.WearFrames()
		ns.Place()
		ns.PlaceButton()
		ns.Built()
		local early = CreateFrame("Frame") -- the game builds that window when it is first opened
		early:RegisterEvent("ADDON_LOADED")
		early:SetScript("OnEvent", function(self, _, name) if name == "Blizzard_Professions" then self:UnregisterAllEvents(); ns.Built() end end)
		for _, n in ipairs({ "SKILL_LINES_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "NEW_RECIPE_LEARNED", "CHAT_MSG_SYSTEM", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE" }) do pcall(f.RegisterEvent, f, n) end
		soon(true)
	elseif e == "CHAT_MSG_SYSTEM" then -- "You have learned how to create a new item: Repair Bot."
		if not (issecretvalue and issecretvalue(msg)) and type(msg) == "string" and msg:find("learned", 1, true) then
			local name = msg:match(": (.-)%.?$")
			if name then ns.db.learned[name] = true; soon() end
		end
	elseif e == "TRADE_SKILL_SHOW" then ns.Beside()
	elseif e == "TRADE_SKILL_CLOSE" then C_Timer.After(0.25, again)
	elseif e == "BAG_UPDATE_DELAYED" or e == "TRADE_SKILL_LIST_UPDATE" then if win:IsShown() then soon() end
	else soon(e == "SKILL_LINES_CHANGED" or e == "PLAYER_LEVEL_UP") end
end)
if not ns.Pad then
	SLASH_PROFESSIONLIGHT1 = "/professionlight"
	SlashCmdList.PROFESSIONLIGHT = function() ns.Toggle() end
end
function Professionlight_OnCompartment() ns.Toggle() end -- the game's own addon list by the minimap
local function opened(fn) return function() if not visible() then ns.Toggle(true) end fn() end end -- they hang on the window
ns.HELP = { title = "Professionlight help",
	{ head = "The window" },
	{ mark = "|cffffd100Each profession|r", "What to make, gather or train next to get better" },
	{ mark = "|cffffd100Click it|r", "A pin on the map shows where. Click again, and it is gone" },
	{ mark = "|cffffd100Shopping|r", "What you still need for it, and what you have" },
	{ head = "At the profession's own window" },
	{ mark = "|cffff8040Orange|r", "Always makes you better" },
	{ mark = "|cffffff00Yellow|r", "Nearly always" },
	{ mark = "|cff40c040Green|r", "Now and then" },
	{ mark = "|cff808080Grey|r", "Never again" },
}
ns.Menu({ name = "Professionlight", order = 2, db = function() return ns.db end,
	{ function() return visible() and "Hide" or "Show" end, function() ns.Toggle(true) end },
	{ "Shopping", opened(function() ns.ToggleList() end) }, { "Options", opened(function() ns.ToggleOptions() end) } })
