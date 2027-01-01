-- One button for what the current step needs a click for: an item to use, or someone to talk to
-- (it targets them and puts a star over their head). Copyright (C) 2026, GPL-3.0-only.
-- Only a secure button may use an item, and the game lets nobody show, hide, move or set one in
-- combat: whatever changes then waits for the end of the fight.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable

-- The pictures are drawn by button.py: the frame, its light, its ground, and under them four signs.
local ART = "Interface\\AddOns\\Pathlight\\button"
local function art(t, i) t:SetTexture(ART); t:SetTexCoord(i % 4 / 4, i % 4 / 4 + 0.25, i < 4 and 0 or 0.5, i < 4 and 0.5 or 1) end
local function dress(f) -- -> the picture in the frame, and the frame
	local function part(layer, i, out)
		local t = f:CreateTexture(nil, layer)
		t:SetPoint("TOPLEFT", -out, out)
		t:SetPoint("BOTTOMRIGHT", out, -out)
		if i then art(t, i) end
		return t
	end
	part("BACKGROUND", 2, 4)
	local icon = part("ARTWORK", nil, 0)
	local rim = part("OVERLAY", 0, 5)
	part("HIGHLIGHT", 1, 5):SetBlendMode("ADD")
	f:SetScript("OnMouseDown", function() icon:SetVertexColor(0.7, 0.7, 0.7) end)
	f:SetScript("OnMouseUp", function() icon:SetVertexColor(1, 1, 1) end)
	return icon, rim
end

local b = CreateFrame("Button", "PathlightItemButton", UIParent, "SecureActionButtonTemplate")
b:SetSize(44, 44)
b:SetPoint("TOP", UIParent, "TOP", 90, -134)
b:SetMovable(true)
b:SetClampedToScreen(true)
b:RegisterForClicks("AnyUp", "AnyDown") -- the template acts on one of them, by the player's setting
b:RegisterForDrag("LeftButton")
b:Hide()
local icon = dress(b)
local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
cd:SetAllPoints()

local name = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
name:SetPoint("TOP", b, "BOTTOM", 0, -7)

local function fighting() return InCombatLockdown and InCombatLockdown() end

local rows, current, waiting = nil, nil, false

-- The item of a quest as the game's own quest log knows it.
local function logItem(q)
	local QL = C_QuestLog
	if not (GetQuestLogSpecialItemInfo and QL.GetLogIndexForQuestID) then return nil end
	local i = QL.GetLogIndexForQuestID(q)
	local link = i and i > 0 and readable(GetQuestLogSpecialItemInfo(i))
	return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end

local function pick()
	if not (ns.db.item and ns.Shown() and rows) then return nil end
	if ns.homeward then return 6948 end -- the Hearthstone, while the window suggests it (Travel.lua)
	local short = {} -- quests with something still to gather or buy: not yet time to use their item
	for _, r in ipairs(rows) do if r.goal.k == "C" and r.state == "open" then short[r.goal.q] = true end end
	for _, r in ipairs(rows) do
		if r.state == "open" and r.goal.k == "O" and not short[r.goal.q] and r.goal.item and ns.ItemCount(r.goal.item) > 0 then return r.goal.item end
	end
	for _, r in ipairs(rows) do
		local goal = r.goal
		if r.state == "open" and goal.k == "O" and not short[goal.q] and ns.onQuest(goal.q) then
			local item = logItem(goal.q)
			if item and ns.ItemCount(item) > 0 then return item end
		end
	end
	return nil
end

-- "npc:<name>" for the person close by to talk to. A name with anything a macro line could trip on is left out.
local function person()
	local n = ns.db.npcButton and ns.Shown() and ns.near
	return n and not n:find("[%c/;%[%]]") and "npc:" .. n or nil
end
local KIND = { A = 4, T = 5, C = 6 } -- a !, a ?, a purse; else a speech bubble

local function cooldown()
	if type(current) ~= "number" then return end
	local fn = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
	if not fn then return end
	local start, length = fn(current)
	start, length = readable(start), readable(length)
	if type(start) == "number" and type(length) == "number" then cd:SetCooldown(start, length) end
end

local function update()
	if fighting() then waiting = true; return end
	waiting = false
	local item = pick() or person()
	if item ~= current then
		current = item
		local who = type(item) == "string" and item:sub(5) or nil
		b:SetAttribute("type", who and "macro" or item and "item" or nil)
		b:SetAttribute("item", item and not who and "item:" .. item or nil)
		-- "!1": the star, and a second click does not take it off again. Nobody found: nobody marked.
		b:SetAttribute("macrotext", who and ("/cleartarget\n/targetexact %s\n/tm [exists,noharm,nodead] !1"):format(who) or nil)
		name:SetText(who or "")
		cd:SetShown(not who)
		if who then
			local leg = ns.leg and ns.leg.npc and ns.leg
			art(icon, leg and (tostring(leg.key):find("^shop") and 6 or 7) or not leg and KIND[ns.nearKind] or 7)
		elseif item then
			icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			local get = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
			icon:SetTexture(get and get(item) or 134400) -- 134400: the question mark
		end
		b:SetShown(item ~= nil)
	end
	cooldown()
end

function ns.ItemButton(r) rows = r; update() end

-- A second button, left of the first, for the animals or enemies of a hunt: it targets the nearest one
-- alive and puts a star over it.
local find = CreateFrame("Button", "PathlightFindButton", UIParent, "SecureActionButtonTemplate")
find:SetSize(44, 44)
find:SetPoint("RIGHT", b, "LEFT", -18, 0)
find:RegisterForClicks("AnyUp", "AnyDown")
find:RegisterForDrag("LeftButton")
find:SetAttribute("type", "macro")
find:Hide()
local aimed, rim = dress(find)
rim:SetVertexColor(0.55, 1, 0.45) -- green: the one that hunts
aimed:SetTexCoord(0.07, 0.93, 0.07, 0.93)
aimed:SetTexture("Interface\\Icons\\Ability_Hunter_SniperShot")
local prey = find:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
prey:SetPoint("TOP", find, "BOTTOM", 0, -7)
local names, shownNames, late = nil, nil, false
local function seek()
	if fighting() then late = true; return end
	late = false
	if names ~= shownNames then
		shownNames = names
		if names then
			local text = "/cleartarget"
			local last = "\n/cleartarget [dead]\n/tm [exists,nodead] !1"
			for _, n in ipairs(names) do
				-- The next name only if the one before found nobody alive. The game takes 255 letters.
				local more = "\n/targetexact [noexists][dead] " .. n
				if #text + #more + #last <= 255 then text = text .. more end
			end
			find:SetAttribute("macrotext", text .. last)
			prey:SetText(names[1] .. (names[2] and "\n" .. names[2] or "") .. (names[3] and "\n" .. (names[4] and "and " .. #names - 2 .. " more" or names[3]) or ""))
		end
		find:SetShown(names ~= nil)
	end
end
-- A ping the first time it finds one of the rare ones; not again for the same animal.
local heard, before = {}, false
find:HookScript("PostClick", function()
	if not (ns.db and ns.db.findSound and names and names.rare) then return end
	local who = readable(UnitExists("target")) and not readable(UnitIsDead("target")) and readable(UnitName("target"))
	local found = false
	for _, n in ipairs(names) do if n == who then found = true end end
	local id = found and UnitGUID and readable(UnitGUID("target"))
	local new = found and (id and not heard[id] or not id and not before) -- no id given: when there was none before
	before = found
	if id then heard[id] = true end
	if new and PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.MAP_PING or 3175, "Master") end
end)
function ns.FindButton(list) -- called five times a second: nothing to do unless it changed
	if not ns.db.findButton then list = nil end
	if list ~= names then names = list; seek() end
end

function ns.PlaceItem()
	if fighting() then waiting = true; return end
	local p = ns.db.itemAt
	b:SetScale(ns.db.itemScale)
	find:SetScale(ns.db.itemScale)
	b:ClearAllPoints()
	if p then b:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else b:SetPoint("TOP", UIParent, "TOP", 90, -134) end
end
function ns.ResetItem() ns.db.itemAt = nil; ns.PlaceItem() end

b:SetScript("OnDragStart", function(self) if not ns.db.lock and not fighting() then self:StartMoving(); self.moving = true end end)
b:SetScript("OnDragStop", function(self)
	if not self.moving or fighting() then return end
	self.moving = nil
	self:StopMovingOrSizing()
	local p, _, rp, x, y = self:GetPoint(1)
	ns.db.itemAt = { p, rp, x, y }
end)
find:SetScript("OnDragStart", function() b:GetScript("OnDragStart")(b) end) -- they move together
find:SetScript("OnDragStop", function() b:GetScript("OnDragStop")(b) end)
b:SetScript("OnEnter", function(self)
	if type(current) == "number" and GameTooltip and GameTooltip.SetItemByID then
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetItemByID(current)
		GameTooltip:Show()
	end
end)
b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

local f = CreateFrame("Frame")
f:RegisterEvent("BAG_UPDATE_DELAYED")
f:RegisterEvent("BAG_UPDATE_COOLDOWN")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, e)
	if not (ns.db and ns.steps) then return end
	if e == "BAG_UPDATE_COOLDOWN" then cooldown()
	elseif e == "BAG_UPDATE_DELAYED" then update()
	elseif e == "PLAYER_REGEN_DISABLED" then
		-- A drag cut short by a fight: let go while it is still allowed.
		if b.moving then b.moving = nil; b:StopMovingOrSizing() end
	else
		if waiting then ns.PlaceItem(); update() end
		if late then seek() end
	end
end)
