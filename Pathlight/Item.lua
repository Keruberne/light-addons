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
	local badge = f:CreateTexture(nil, "OVERLAY", nil, 2) -- the sign, small in the corner, where a face is shown
	badge:SetSize(24, 24)
	badge:SetPoint("BOTTOMRIGHT", 9, -8)
	badge:Hide()
	f:SetScript("OnMouseDown", function() icon:SetVertexColor(0.7, 0.7, 0.7) end)
	f:SetScript("OnMouseUp", function() icon:SetVertexColor(1, 1, 1) end)
	return icon, rim, badge
end
-- The face of somebody by name; false when nobody knows it. On a far place the game loads it a moment later.
local function face(t, who)
	local id = ns.db.face and ns.Face and ns.Face(who)
	if not (id and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, t, id)) then return false end
	t:SetTexCoord(0.13, 0.87, 0.13, 0.87) -- the game's picture is round: this is the square in it
	return true
end
-- Whoever is not in the list: his face from the click on, as he is the target then.
local function meet(t, who)
	if not (ns.db.face and SetPortraitTexture and readable(UnitExists("target")) and readable((UnitName("target"))) == who) then return false end
	if not pcall(SetPortraitTexture, t, "target") then return false end
	t:SetTexCoord(0.13, 0.87, 0.13, 0.87)
	return true
end

local b = CreateFrame("Button", "PathlightItemButton", UIParent, "SecureActionButtonTemplate")
b:SetSize(44, 44)
b:SetPoint("TOP", UIParent, "TOP", 90, -134)
b:SetMovable(true)
b:SetClampedToScreen(true)
b:RegisterForClicks("AnyUp", "AnyDown") -- the template acts on one of them, by the player's setting
b:RegisterForDrag("LeftButton")
b:Hide()
local icon, _, badge = dress(b)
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

-- Things in the bags that start a quest: quest -> { item, name }.
local starters, put = {}, {} -- put: a right click on the button: not now
local function look() -- -> whether it is different from before
	local C, new, same = C_Container, {}, true
	for bag = 0, C and C.GetContainerItemQuestInfo and C.GetContainerNumSlots and 4 or -1 do
		for slot = 1, tonumber(readable(C.GetContainerNumSlots(bag))) or 0 do
			local i = C.GetContainerItemQuestInfo(bag, slot)
			local q = type(i) == "table" and readable(i.questID)
			if q and q > 0 and readable(i.isActive) ~= true then
				local link = readable(C.GetContainerItemLink(bag, slot))
				local id = type(link) == "string" and tonumber(link:match("item:(%d+)"))
				if id then new[q] = { id, link:match("%[(.-)%]") or "?" } end
			end
		end
	end
	for q in pairs(new) do if not starters[q] then same = false end end
	for q in pairs(starters) do if not new[q] then same = false end end
	starters = new
	return not same
end
-- -> item, name; of this quest, or of any worth doing when none is named
function ns.Starter(q)
	local function open(q) return not ns.onQuest(q) and not ns.completed(q) end
	if q then
		local s = starters[q]
		if s and open(q) then return s[1], s[2] end
		return
	end
	for n, s in pairs(starters) do if open(n) and not put[n] and not ns.grey(n) then return s[1], s[2], n end end
end

local function pick()
	if not (ns.db.item and ns.Shown() and rows) then return nil end
	if ns.homeward then return 6948 end -- the Hearthstone, while the window suggests it (Travel.lua)
	local new = ns.Starter()
	if new then return new end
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
-- Done with somebody who still has our star and is still the target: one click takes it off. The game lets no addon do that alone.
local starred
local function leftover()
	if not (starred and ns.Shown() and GetRaidTargetIndex and readable(UnitExists("target"))) then return nil end
	return readable((UnitName("target"))) == starred and readable(GetRaidTargetIndex("target")) == 1 and "off:" .. starred or nil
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

local sign = 7
local function update()
	if fighting() then waiting = true; return end
	waiting = false
	local item = pick() or person() or leftover()
	if item ~= current then
		current = item
		local who = type(item) == "string" and item:sub(5) or nil
		b:SetAttribute("type2", nil)
		b:SetAttribute("type", who and "macro" or item and "item" or nil)
		b:SetAttribute("item", item and not who and "item:" .. item or nil)
		-- "!1": the star, and a second click does not take it off again. Nobody found: nobody marked.
		local off = who and item:sub(1, 4) == "off:"
		b:SetAttribute("macrotext", off and "/tm [exists] 0" or who and ("/cleartarget\n/targetexact %s"):format(who) .. (ns.db.star and "\n/tm [exists,noharm,nodead] !1" or "") or nil)
		local start = not who and item and item == ns.Starter()
		if start then b:SetAttribute("type2", "none") end
		name:SetText(off and "Take the star off" or who or start and "Starts a quest" or "")
		cd:SetShown(not who)
		if off then
			badge:Hide()
			icon:SetTexCoord(-0.15, 1.15, -0.15, 1.15)
			icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
		elseif who then
			local leg = ns.leg and ns.leg.npc and ns.leg
			sign = leg and (tostring(leg.key):find("^shop") and 6 or 7) or not leg and KIND[ns.nearKind] or 7
			local seen = face(icon, who)
			if not seen then art(icon, sign) end
			art(badge, sign)
			badge:SetShown(seen)
		elseif item then
			badge:Hide()
			icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			local get = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
			icon:SetTexture(get and get(item) or 134400) -- 134400: the question mark
		end
		b:SetShown(item ~= nil)
	end
	cooldown()
end

b:HookScript("PostClick", function(_, click)
	local new, _, q = ns.Starter()
	if click == "RightButton" and q and current == new then put[q] = true; return update() end -- until the next login
	local who = type(current) == "string" and current:sub(5)
	if who and current:sub(1, 4) == "npc:" then starred = ns.db.star and who or nil end
	if who and current:sub(1, 4) == "npc:" and ns.db and not (ns.Face and ns.Face(who)) and meet(icon, who) then badge:Show() end
end)
function ns.NewFace() current = nil; update() end -- after its options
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
local aimed, rim, star = dress(find)
rim:SetVertexColor(0.55, 1, 0.45) -- green: the one that hunts
local SHOT = "Interface\\Icons\\Ability_Hunter_SniperShot"
star:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
star:SetSize(18, 18)
local function aim(who)
	local seen = face(aimed, who)
	star:SetShown(seen)
	if not seen then aimed:SetTexCoord(0.07, 0.93, 0.07, 0.93); aimed:SetTexture(SHOT) end
end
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
			local last = "\n/cleartarget [dead]" .. (ns.db.star and "\n/tm [exists,nodead] !1" or "")
			for _, n in ipairs(names) do
				-- The next name only if the one before found nobody alive. The game takes 255 letters.
				local more = "\n/targetexact [noexists][dead] " .. n
				if #text + #more + #last <= 255 then text = text .. more end
			end
			find:SetAttribute("macrotext", text .. last)
			aim(names[1])
			prey:SetText(names[1] .. (names[2] and " +" .. #names - 1 or "")) -- the others: in the tooltip
		end
		find:SetShown(names ~= nil)
	end
end
-- A ping the first time it finds one of the rare ones; not again for the same animal.
local heard, before = {}, false
find:HookScript("PostClick", function()
	if names and ns.db and not (ns.Face and ns.Face(names[1])) and meet(aimed, names[1]) then star:Show() end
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

-- The names stand below the buttons; above them low on the screen, where the action bars are.
local function labels()
	local _, y = b:GetCenter()
	local low = type(y) == "number" and y * b:GetEffectiveScale() < UIParent:GetHeight() * UIParent:GetEffectiveScale() * 0.35
	for f, t in pairs({ [b] = name, [find] = prey }) do
		t:ClearAllPoints()
		t:SetPoint(low and "BOTTOM" or "TOP", f, low and "TOP" or "BOTTOM", 0, low and 7 or -7)
	end
end
function ns.PlaceItem()
	if fighting() then waiting = true; return end
	local p = ns.db.itemAt
	b:SetScale(ns.db.itemScale)
	find:SetScale(ns.db.itemScale)
	b:ClearAllPoints()
	if p then b:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else b:SetPoint("TOP", UIParent, "TOP", 90, -134) end
	labels()
end
function ns.ResetItem() ns.db.itemAt = nil; ns.PlaceItem() end

b:SetScript("OnDragStart", function(self) if not ns.db.lock and not fighting() then self:StartMoving(); self.moving = true end end)
b:SetScript("OnDragStop", function(self)
	if not self.moving or fighting() then return end
	self.moving = nil
	self:StopMovingOrSizing()
	local p, _, rp, x, y = self:GetPoint(1)
	ns.db.itemAt = { p, rp, x, y }
	labels()
end)
find:SetScript("OnEnter", function(self)
	if not (names and names[2] and GameTooltip) then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText(names[1])
	for i = 2, math.min(#names, 8) do GameTooltip:AddLine(names[i], 1, 0.82, 0) end
	GameTooltip:Show()
end)
find:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
find:SetScript("OnDragStart", function() b:GetScript("OnDragStart")(b) end) -- they move together
find:SetScript("OnDragStop", function() b:GetScript("OnDragStop")(b) end)
b:SetScript("OnEnter", function(self)
	if type(current) == "number" and GameTooltip and GameTooltip.SetItemByID then
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetItemByID(current)
		if current == ns.Starter() then ns.AddLine(GameTooltip, "Click: start the quest\nRight click: not now", 1, 0.82, 0) end
		GameTooltip:Show()
	end
end)
b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

local f = CreateFrame("Frame")
f:RegisterEvent("BAG_UPDATE_DELAYED")
f:RegisterEvent("BAG_UPDATE_COOLDOWN")
pcall(f.RegisterEvent, f, "PORTRAITS_UPDATED")
pcall(f.RegisterEvent, f, "RAID_TARGET_UPDATE")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:SetScript("OnEvent", function(_, e)
	if not (ns.db and ns.steps) then return end
	if e == "RAID_TARGET_UPDATE" or e == "PLAYER_TARGET_CHANGED" then if starred and not fighting() then update() end
	elseif e == "PORTRAITS_UPDATED" then -- pictures may change at any time, in a fight too
		if type(current) == "string" and badge:IsShown() then face(icon, current:sub(5)) end
		if shownNames and star:IsShown() then face(aimed, shownNames[1]) end
	elseif e == "BAG_UPDATE_COOLDOWN" then cooldown()
	elseif e == "BAG_UPDATE_DELAYED" then
		if look() and not fighting() then ns.Refresh() end
		update()
	elseif e == "PLAYER_REGEN_DISABLED" then
		-- A drag cut short by a fight: let go while it is still allowed.
		if b.moving then b.moving = nil; b:StopMovingOrSizing() end
	else
		if waiting then ns.PlaceItem(); ns.Refresh(); update() end
		if late then seek() end
	end
end)
