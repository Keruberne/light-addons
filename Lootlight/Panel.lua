-- The list shown while loot is rolled for or lies in the loot window. It never rolls for you.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local readable = ns.readable
local W, ROW, MAX = 380, 34, 6

local panel = CreateFrame("Frame", "LootlightFrame", UIParent)
panel:SetSize(W, 60)
panel:SetPoint("TOP", UIParent, "TOP", 0, -190)
panel:SetFrameStrata("HIGH")
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:RegisterForDrag("LeftButton")
panel:Hide()
local bg = panel:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0.04, 0.05, 0.07, 0.9)
local head = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
head:SetPoint("TOPLEFT", 8, -7)
local opt = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
opt:SetSize(62, 18)
opt:SetPoint("TOPRIGHT", -5, -4)
opt:SetText("Options")
opt:SetScript("OnClick", function() ns.ToggleOptions() end)
local past = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
past:SetSize(50, 18)
past:SetPoint("TOPRIGHT", -70, -4)
past:SetText("Rolls")
past:SetScript("OnClick", function() ns.ToggleRolls() end)

-- Held by its top left corner, so it only grows downwards.
local function hold()
	local x, y = panel:GetLeft(), panel:GetTop()
	if not (x and y) then return end
	panel:ClearAllPoints()
	panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	ns.db.at = { x, y }
end
panel:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
panel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); hold() end)
function ns.Lock() panel:EnableMouse(not ns.db.lock) end
function ns.Place(reset)
	if reset then ns.db.at = nil end
	panel:ClearAllPoints()
	if ns.db.at then panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.at[1], ns.db.at[2])
	else panel:SetPoint("TOP", UIParent, "TOP", 0, -190) end
end

local rows = {}
local asked = {} -- rolls the group was asked about
local function row(i)
	if rows[i] then return rows[i] end
	local r = CreateFrame("Button", nil, panel)
	r:SetSize(W - 12, ROW - 2)
	r:SetPoint("TOPLEFT", 6, -26 - (i - 1) * ROW)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(28, 28)
	r.icon:SetPoint("LEFT", 2, 0)
	r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	r.name:SetPoint("TOPLEFT", 36, -3)
	r.name:SetWidth(W - 54); r.name:SetJustifyH("LEFT"); r.name:SetWordWrap(false)
	r.say = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	r.say:SetPoint("TOPLEFT", 36, -17)
	r.say:SetWidth(W - 54); r.say:SetJustifyH("LEFT"); r.say:SetWordWrap(false)
	r:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink(self.link)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	r.ask = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
	r.ask:SetSize(50, 18)
	r.ask:SetPoint("RIGHT", -2, 0)
	r.ask:SetScript("OnClick", function() if ns.Ask(r.link) then asked[r.key] = true; r.ask:SetText("Asked"); r.ask:Disable() end end)
	rows[i] = r
	return r
end

local quest -- { link, count } of each reward to choose from
local giving, given, givenAt = nil, {}, 0 -- gear the open quest gives without a choice; the same once it is handed in
local rolls, looted, example = {}, {}, nil -- roll id -> link; links in the loot window; links shown as a test
local rang, tries, waiting = {}, 0, false
local rolled = {} -- item numbers that were rolled for from this loot: they lie in the loot window as well, and once is enough
local function number(link) return tonumber(tostring(link):match("item:(%d+)")) end

-- The same in the chat, to read back later. Only the player sees it. Of several rewards only the one to take.
local told = {}
local function tell(e)
	if not ns.db.chat or example then return end
	if quest and not (e.v.kind == "up" or e.v.kind == "sell") then return end
	local key, now = e.link .. e.v.text, GetTime()
	if told[key] and now - told[key] < 60 then return end
	told[key] = now
	print("|cffffd100Lootlight:|r " .. e.link .. " |c" .. ns.COLOR[e.v.kind] .. e.v.text .. "|r")
end

local function draw()
	if not ns.db then return end
	local list, late = {}, false
	local function add(link, key, only)
		local v = ns.Judge(link)
		if v and v.kind ~= "up" and (ns.Spec() or {}).key ~= "both" then -- good for the second talent set?
			local w, name, has = ns.JudgeSecond(link)
			if w and w.kind == "up" and not has then
				if only ~= "roll" then v = { kind = "up", slight = true, text = "For " .. name .. ": " .. w.text }
				elseif ns.PlaysSecond() then v = { kind = "up", slight = true, text = "For " .. name .. ", your role here: " .. w.text }
				else v = { kind = "maybe", text = "Greed, or ask first: only for your " .. name .. " set" } end -- who plays that role now comes first
			end
		end
		if v == nil and only and ns.db.recipes then -- a recipe?
			local r = ns.Recipe(link, only == "roll")
			if r == false then late = true elseif r then list[#list + 1] = { link = link, v = r, key = key } end
			return
		end
		-- In a group Need is for the own kind of armour; a druid leaves cloth to those who have nothing else.
		local light = only == "roll" and v and v.kind == "up" and ns.db.own and ns.Lighter(link)
		if light then v = { kind = "maybe", text = v.text .. ", but " .. light .. ": others first" } end
		if v == false then late = true
		elseif v and (not only or v.kind == "up" or only == "roll" and (ns.db.every or v.kind ~= "down" and v.kind ~= "no")) then
			list[#list + 1] = { link = link, v = v, key = key, greed = only == "roll" and (v.kind == "down" or v.kind == "no" or v.kind == "same" or light and true) or nil } -- silence at a roll looks like a fault
		end
	end
	if example then for i, l in ipairs(example) do add(l, "test" .. i) end
	elseif quest then
		local r = ns.Rewards(quest)
		if not (QuestFrame and QuestFrame:IsShown()) then quest = nil
		elseif r then list = r else late = true end
	else
		local ids = {}
		for id in pairs(rolls) do ids[#ids + 1] = id end
		table.sort(ids)
		for _, id in ipairs(ids) do add(rolls[id], id, "roll") end
		for i, it in ipairs(given) do
			local r = ns.Given(it, "given" .. givenAt .. i)
			if r then list[#list + 1] = r elseif r == nil then late = true end
		end
		for i, l in ipairs(looted) do if not rolled[number(l) or 0] then add(l, "loot" .. i .. l, true) end end -- of plain loot only what is better
	end
	if late and tries < 10 and not waiting then
		waiting, tries = true, tries + 1
		C_Timer.After(0.3, function() waiting = false; draw() end)
	end
	if #list == 0 then panel:Hide(); return end
	head:SetText(((quest or (#given > 0 and not next(rolls) and #looted == 0)) and not example and "Quest reward for " or "Loot for ") .. ns.Spec().name)
	local n = math.min(#list, MAX)
	for i = 1, n do
		local e, r = list[i], row(i)
		r.link, r.key = e.link, e.key
		local roll = ns.db.ask and rolls[e.key] and IsInGroup and readable(IsInGroup()) and true or false
		r.ask:SetShown(roll)
		r.ask:SetText(asked[e.key] and "Asked" or "Ask")
		r.ask:SetEnabled(not asked[e.key])
		r.name:SetWidth(W - (roll and 108 or 54))
		r.say:SetWidth(W - (roll and 108 or 54))
		r.icon:SetTexture(C_Item.GetItemIconByID(tonumber(e.link:match("item:(%d+)"))))
		r.name:SetText(e.link)
		r.say:SetText((e.greed and "|cffffd100Greed:|r " or "") .. "|c" .. ns.COLOR[e.v.kind] .. e.v.text .. "|r")
		r:Show()
		if not e.greed then tell(e) end
		if e.v.kind == "up" and not e.v.slight and not rang[e.key] and not example and not quest then
			rang[e.key] = true
			if ns.db.sound then PlaySound(SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959) end
		end
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	panel:SetHeight(32 + n * ROW)
	panel:Show()
end
ns.Draw = draw

-- Your own gear as an example, to place the list and see how it looks.
function ns.Test()
	if example then example = nil; return draw() end
	example = {}
	for _, slot in ipairs({ 16, 5, 7, 8 }) do
		local l = readable(GetInventoryItemLink("player", slot))
		if l and #example < 3 then example[#example + 1] = l end
	end
	tries = 0
	draw()
end

local last, dressing, learning = 0, false, false
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
local fresh -- a login, not a reload
f:SetScript("OnEvent", function(_, e, a, b)
	if e == "PLAYER_EQUIPMENT_CHANGED" then -- which gear goes with which talent set
		if not dressing then dressing = true; C_Timer.After(1, function() dressing = false; ns.Talents(true); ns.NoteSelf() end) end
		return
	end
	if e == "SKILL_LINES_CHANGED" then -- a profession learned
		if not learning then learning = true; C_Timer.After(3, function() learning = false; ns.NoteSelf() end) end
		return
	end
	if e == "PLAYER_ENTERING_WORLD" then fresh = fresh or readable(a) == true; return end
	if e == "PLAYER_LOGIN" then
		ns.class = select(2, UnitClass("player"))
		LootlightDB = LootlightDB or {}
		ns.db = LootlightDB
		for k, v in pairs({ history = true, ask = true, notes = true, rolls = true, quest = true, loot = true, tip = true, source = true, makes = true, keep = true, shop = true, beside = true, under = true, levels = true, marks = true, boe = true, bare = true, frame = true, sell = true, never = true, scrap = true, room = true, recipes = true, mini = true, post = true, noted = true, bank = true, auction = true, purse = true, junk = true, repair = true, learn = true, wear = true, drop = true, bless = true, market = true, chat = true, sound = true, lock = false, every = true, own = true }) do
			if ns.db[k] == nil then ns.db[k] = v end
		end
		if not ns.Pad then
			SLASH_LOOTLIGHT1 = "/lootlight"
			SlashCmdList.LOOTLIGHT = function(s) if tostring(s):lower():find("help") then ns.ToggleHelp() else ns.ToggleOptions() end end
		end
		ns.PlaceButton()
		if not ns.Specs[ns.class] then
			print("|cffffd100Lootlight:|r it does not know this class yet, so it stays off here.")
			return
		end
		ns.Place(); ns.Lock(); ns.HookTips()
		C_Timer.After(5, function() ns.SayNoted(fresh) end) -- when the game knows talents and skills
		pcall(f.RegisterEvent, f, "PLAYER_LOGOUT")
		pcall(f.RegisterEvent, f, "SKILL_LINES_CHANGED")
		for _, ev in ipairs({ "START_LOOT_ROLL", "CANCEL_LOOT_ROLL", "LOOT_READY", "LOOT_OPENED", "LOOT_CLOSED",
			"QUEST_DETAIL", "QUEST_COMPLETE", "QUEST_FINISHED", "QUEST_TURNED_IN", "QUEST_ACCEPTED", "PLAYER_EQUIPMENT_CHANGED" }) do pcall(f.RegisterEvent, f, ev) end
	elseif e == "PLAYER_LOGOUT" then ns.NoteSelf(true)
	elseif e == "QUEST_COMPLETE" then
		quest, giving = nil, {}
		draw()
		if ns.db.quest then
			local function take(kind, i)
				local link = readable(GetQuestItemLink(kind, i))
				local _, _, count = GetQuestItemInfo(kind, i)
				if link then giving[#giving + 1] = { link = link, count = tonumber(readable(count)) } end
			end
			for i = 1, GetNumQuestRewards() or 0 do take("reward", i) end
			if GetNumQuestChoices() == 1 then take("choice", 1) end
		end
		-- Only when there is a choice to make, and only while its window is open: another addon may
		-- hand the quest in at once, so look a moment later.
		if ns.db.quest and (GetNumQuestChoices() or 0) > 1 then
			C_Timer.After(0.2, function()
				if not (QuestFrame and QuestFrame:IsShown()) then return end
				local items = {}
				for i = 1, GetNumQuestChoices() or 0 do
					local link = readable(GetQuestItemLink("choice", i))
					local _, _, count = GetQuestItemInfo("choice", i)
					if link then items[#items + 1] = { link = link, count = tonumber(readable(count)) } end
				end
				if #items > 1 then quest, tries, example = items, 0, nil; draw() end
			end)
		end
	elseif e == "QUEST_FINISHED" or e == "QUEST_TURNED_IN" or e == "QUEST_ACCEPTED" or e == "QUEST_DETAIL" then
		if quest then quest = nil; draw() end
		if e == "QUEST_DETAIL" then giving = nil
		elseif e == "QUEST_TURNED_IN" and giving and #giving > 0 then
			given, giving, givenAt, tries, example = giving, nil, givenAt + 1, 0, nil
			local mine = givenAt
			draw()
			C_Timer.After(15, function() if mine == givenAt then given = {}; draw() end end)
		end
	elseif e == "START_LOOT_ROLL" then
		if not ns.db.rolls then return end
		local link = readable(GetLootRollItemLink(a))
		if not link then return end
		rolls[a], tries, example = link, 0, nil
		rolled[number(link) or 0] = GetTime()
		draw()
		C_Timer.After((tonumber(readable(b)) or 60000) / 1000 + 1, function() rolls[a] = nil; rang[a] = nil; draw() end)
	elseif e == "CANCEL_LOOT_ROLL" then rolls[a] = nil; rang[a] = nil; asked[a] = nil; draw()
	elseif e == "LOOT_READY" or e == "LOOT_OPENED" then
		if not ns.db.loot then return end
		local found = {} -- quick auto-loot empties the window between the two events
		for i = 1, GetNumLootItems() or 0 do
			local link = readable(GetLootSlotLink(i))
			if link then found[#found + 1] = link end
		end
		for id, at in pairs(rolled) do if GetTime() - at > 5 and not next(rolls) then rolled[id] = nil end end -- another body
		if #found > 0 then looted, tries, example, last = found, 0, nil, last + 1; draw() end
	elseif e == "LOOT_CLOSED" then
		-- Auto-loot shuts the window at once: what was better stays to be read for a while.
		last = last + 1
		local mine = last
		C_Timer.After(8, function() if mine == last then looted, rang = {}, {}; draw() end end)
	end
end)

-- Whether a tooltip is about the very item that is worn, and not another one like it.
local function isWorn(tip, data)
	local id = type(data) == "table" and readable(data.guid)
	if id and C_Item and C_Item.GetItemGUID and ItemLocation then
		for i = 1, 23 do -- the last five: the bags
			local slot = i
			if i > 18 then
				local fine, at = pcall(C_Container and C_Container.ContainerIDToInventoryID or tostring, i - 18)
				slot = fine and tonumber(readable(at)) or 0
			end
			local ok, worn = pcall(function()
				local at = ItemLocation:CreateFromEquipmentSlot(slot)
				return C_Item.DoesItemExist(at) and C_Item.GetItemGUID(at)
			end)
			if ok and readable(worn) == id then return true end
		end
		return false
	end
	local owner = tip.GetOwner and tip:GetOwner()
	local name = owner and owner.GetName and owner:GetName()
	return type(name) == "string" and (name:find("^Character.+Slot$") or name:find("^Character.*Bag%d.*Slot$")) ~= nil
end

-- One line in every item's tooltip.
function ns.HookTips()
	local P, T = TooltipDataProcessor, Enum and Enum.TooltipDataType
	if not (P and P.AddTooltipPostCall and T and T.Item) then return end
	local function whose(v, link) -- two rings or trinkets are worn: which of them should go
		local loc = v.kind == "up" and v.worn and select(4, C_Item.GetItemInfoInstant(link))
		local name = (loc == "INVTYPE_FINGER" or loc == "INVTYPE_TRINKET") and C_Item.GetItemInfo(v.worn)
		return name and (" |cff9d9d9d(instead of %s)|r"):format(name) or ""
	end
	-- The game draws an open tooltip anew several times a second: the same thing is judged once a second at most.
	local kept = {}
	local function both(link)
		local now = GetTime()
		if kept.link == link and now - kept.at < 1 and kept.spec == ns.db.spec and kept.spec2 == ns.db.spec2 then return kept.v, kept.w, kept.name, kept.has end
		local v, w, name, has = ns.Judge(link), nil, nil, nil
		if v then w, name, has = ns.JudgeSecond(link) end
		if v ~= false then kept.link, kept.at, kept.spec, kept.spec2, kept.v, kept.w, kept.name, kept.has = link, now, ns.db.spec, ns.db.spec2, v, w, name, has end
		return v, w, name, has
	end
	P.AddTooltipPostCall(T.Item, function(tip, data)
		if not (ns.db.tip or ns.db.source) or (tip ~= GameTooltip and tip ~= ItemRefTooltip) then return end
		if tip.IsForbidden and tip:IsForbidden() then return end
		local get = TooltipUtil and TooltipUtil.GetDisplayedItem or tip.GetItem
		local ok, _, link = pcall(get, tip)
		link = ok and readable(link)
		-- For a recipe the game names what is made with it: the tooltip's own number says which item it is.
		local id = type(data) == "table" and tonumber(readable(data.id))
		if id and link and tonumber(link:match("item:(%d+)")) ~= id then
			local own = readable(data.hyperlink)
			if type(own) ~= "string" or tonumber(own:match("item:(%d+)")) ~= id then own = readable((select(2, C_Item.GetItemInfo(id)))) end
			link = type(own) == "string" and own or nil
		end
		if not ns.db.tip then return ns.SourceTip and ns.SourceTip(tip, id or link and tonumber(link:match("item:(%d+)"))) end
		local v, w, name, has
		if link then v, w, name, has = both(link) end
		if v and not isWorn(tip, data) then
			ns.AddLine(tip, "|cffffd100" .. ns.Spec().name .. ":|r |c" .. ns.COLOR[v.kind] .. v.text .. "|r" .. whose(v, link))
		end
		if v then
			if w and (has or w.kind == "up") and not (v.kind == "up" and name:find(" form$")) then ns.AddLine(tip, "|cffffd100" .. name .. ":|r |c" .. ns.COLOR[w.kind] .. w.text .. "|r" .. whose(w, link)) end
		end
		local class = link and v == nil and select(6, C_Item.GetItemInfoInstant(link))
		local worn = (class == 1 or class == 11) and isWorn(tip, data) -- a bag in use needs no advice
		if link and v ~= false and not worn then ns.BagTip(tip, link, v ~= nil, data) end
		if ns.db.source and ns.SourceTip then ns.SourceTip(tip, id or link and tonumber(link:match("item:(%d+)"))) end
	end)
end
