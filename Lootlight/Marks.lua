-- Item levels on gear: the character window, the inspect window and the bags (the game's own and Bagnon's).
-- In the bags also an arrow on what is better than what is worn, by the same verdict as the tooltip: not the item
-- level decides, but what the spec uses. And "BoE" on what binds when it is put on and is not bound yet. Green for the spec now, yellow when the level is still too low, blue for the second talent set,
-- purple for another character, where it can still be sent;
-- red and down for what is worse or not for the class; a red cross for what is bound and not for the class: nobody can use it. None: about as good, a matter of taste, or a tool.
local _, ns = ...
local readable = ns.readable
local NONE = { [""] = true, INVTYPE_NON_EQUIP = true, INVTYPE_NON_EQUIP_IGNORE = true, INVTYPE_BAG = true, INVTYPE_QUIVER = true, INVTYPE_AMMO = true, INVTYPE_BODY = true, INVTYPE_TABARD = true }
local marks = setmetatable({}, { __mode = "k" }) -- button -> its number, its arrow and how to draw it again; nothing is written on the game's buttons
local verdicts = {} -- link -> "up", "second", "soon", "alt", "down" or false, until the gear changes

local function other() -- Simple Item Levels writes the same numbers in the same windows: then it is left to do it
	local on = C_AddOns and C_AddOns.IsAddOnLoaded
	local ok, _, done = pcall(on or error, "SimpleItemLevel")
	return ok and readable(done) == true
end
local function verdict(link, free) -- nil: not loaded yet
	local key = free and link .. "+" or link
	local had = verdicts[key]
	if had ~= nil then return had end
	local ok, v = pcall(ns.Judge, link)
	if not ok then return false end
	if v == false then return nil end
	local r = false
	if v and v.kind == "up" and not v.slight then
		local min, level = readable((select(5, C_Item.GetItemInfo(link)))), readable(UnitLevel("player"))
		r = (v.later or min and level and min > level) and "soon" or "up"
	elseif v then
		local ok2, w, _, has = pcall(ns.JudgeSecond, link)
		if ok2 and w and not has and w.kind == "up" and not w.slight and not w.later then r = "second"
		elseif v.kind == "no" or v.kind == "down" and not (ok2 and w and (has or w.kind ~= "down" and w.kind ~= "no")) then
			local class, sub = select(6, C_Item.GetItemInfoInstant(link))
			class, sub = readable(class), readable(sub)
			if not (class == 2 and (sub == 14 or sub == 20)) then r = v.kind == "no" and not v.later and not free and "never" or "down" end -- skinning knives, picks, hammers and fishing poles are not for fighting
		end
	end
	if free and (r == false or r == "down") then -- the list says who
		local ok3, k = pcall(ns.Keep, link, 1, false)
		if ok3 and k == false then return nil end
		if ok3 and k and k.act == "send" then r = "alt" end
	end
	verdicts[key] = r
	return r
end
local function level(link) -- nil: not gear. Second result: its quality
	local loc = readable((select(4, C_Item.GetItemInfoInstant(link))))
	if not loc or NONE[loc] then return nil end
	local ok, n = pcall(C_Item.GetDetailedItemLevelInfo or error, link)
	local _, _, quality, plain = C_Item.GetItemInfo(link)
	n = ok and tonumber(readable(n)) or tonumber(readable(plain))
	return n or false, readable(quality)
end
local function clear(m) m.text:SetText(""); m.up:Hide(); if m.boe then m.boe:Hide() end end
local TINT = { up = { 0.25, 1, 0.1 }, soon = { 1, 0.9, 0.1 }, second = { 0.35, 0.7, 1 }, alt = { 0.85, 0.45, 1 }, down = { 1, 0.2, 0.15 }, never = { 1, 1, 1 } }
local ARROW, CROSS = "Interface\\AddOns\\Lootlight\\arrow.tga", "Interface\\RaidFrame\\ReadyCheck-NotReady"
ns.CROSS = CROSS
ns.TINT = TINT -- the help shows them too
local draw
-- where: which option it goes by. judge: whether an arrow belongs there. free: the game says that it is not bound.
function draw(button, link, where, judge, free, try)
	local m = marks[button]
	link = readable(link)
	local on = ns.db and ns.db[where] and type(link) == "string" and not other()
	local n, quality
	if on then n, quality = level(link) end
	if n == nil then
		if m then clear(m); m.link, m.last, m.where, m.judge, m.free = nil, link, where, judge, free end
		return
	end
	if not m then
		m = { text = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal"), up = button:CreateTexture(nil, "OVERLAY", nil, 7) }
		m.text:SetPoint("BOTTOMRIGHT", -2, 2)
		m.up:SetPoint("BOTTOMLEFT", 0, 1)
		-- The arrow is white with a black edge (arrow.py): the game's own was lost on a green glow
		marks[button] = m
	end
	m.link, m.last, m.where, m.judge, m.free = link, link, where, judge, free
	m.text:SetText(n and n > 1 and n or "")
	local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality or 1]
	if c then m.text:SetTextColor(c.r, c.g, c.b) else m.text:SetTextColor(1, 1, 1) end
	local v = false
	if judge then v = verdict(link, free) end
	m.up:SetShown(v and true or false)
	m.up:SetTexture(v == "never" and CROSS or ARROW)
	m.up:SetSize(16, v == "never" and 16 or 19)
	m.up:SetRotation(v == "down" and math.pi or 0)
	local t = TINT[v or "up"]
	m.up:SetVertexColor(t[1], t[2], t[3])
	local boe = free and ns.db.boe and readable((select(14, C_Item.GetItemInfo(link)))) == 2
	if boe and not m.boe then
		m.boe = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
		m.boe:SetPoint("TOPRIGHT", -1, -2)
		m.boe:SetTextColor(0.5, 0.83, 1)
		m.boe:SetText("BoE")
	end
	if m.boe then m.boe:SetShown(boe and true or false) end
	if (v == nil or n == false) and (try or 0) < 4 then -- the game is still fetching it
		C_Timer.After(0.5, function() if m.link == link then draw(button, link, where, judge, free, (try or 0) + 1) end end)
	end
end
Lootlight = Lootlight or {}
Lootlight.Mark = function(button, link, judge, free) draw(button, link, "marks", judge, free) end -- for Baglight
local function all() for b, m in pairs(marks) do if m.last then draw(b, m.last, m.where, m.judge, m.free) end end end

-- After a change in the options: what was never drawn on comes with the next look into the window.
local hooks = {}
function ns.Marks()
	all()
	if CharacterFrame and CharacterFrame:IsShown() and hooks.doll then hooks.doll() end
	if hooks.bags then hooks.bags() end
	if Bagnon and Bagnon.Frames and Bagnon.Frames.Update then pcall(Bagnon.Frames.Update, Bagnon.Frames) end
end
local function hook(name, t, f, fn) -- once each; a failing drawing never reaches the game's own code
	if hooks[name] or not hooksecurefunc then return end
	local safe = function(...) pcall(fn, ...) end
	if t and not t[f] then return end
	if t then hooks[name] = pcall(hooksecurefunc, t, f, safe)
	elseif type(_G[f]) == "function" then hooks[name] = pcall(hooksecurefunc, f, safe) end
end
local function bagFrames()
	local list = {}
	for _, b in ipairs(ContainerFrameContainer and ContainerFrameContainer.ContainerFrames or {}) do list[#list + 1] = b end
	if ContainerFrameCombinedBags then list[#list + 1] = ContainerFrameCombinedBags end
	return list
end
local function bag(frame)
	for _, b in frame:EnumerateValidItems() do
		local i = C_Container.GetContainerItemInfo(b:GetBagID(), b:GetID())
		draw(b, i and i.hyperlink, "marks", true, i and readable(i.isBound) == false)
	end
end
local function look() -- some of these windows are loaded only when they are opened
	hook("own", nil, "PaperDollItemSlotButton_Update", function(b)
		local slot = b:GetID()
		if b.IsBackpack and b:IsBackpack() or not slot or slot < 1 or slot > 18 then return end
		draw(b, GetInventoryItemLink("player", slot), "levels")
	end)
	hook("inspect", nil, "InspectPaperDollItemSlotButton_Update", function(b)
		local unit = InspectFrame and InspectFrame.unit
		draw(b, unit and GetInventoryItemLink(unit, b:GetID()), "levels")
	end)
	for i, f in ipairs(bagFrames()) do hook("bag" .. i, f, "UpdateItems", bag) end
	if Bagnon and Bagnon.Item then
		hook("bagnon", Bagnon.Item, "Update", function(b)
			local away = true -- another character's, or a bank looked at from afar: no arrow there
			local ok, cached = pcall(b.IsCached, b)
			if ok then away = cached and true or false end
			draw(b, b.info and b.info.hyperlink, "marks", not away, b.info and readable(b.info.isBound) == false)
		end)
	end
end
hooks.bags = function() for _, f in ipairs(bagFrames()) do if f:IsShown() then pcall(bag, f) end end end
hooks.doll = function()
	for _, n in ipairs({ "Head", "Neck", "Shoulder", "Back", "Chest", "Wrist", "Hands", "Waist", "Legs", "Feet", "Finger0", "Finger1", "Trinket0", "Trinket1", "MainHand", "SecondaryHand", "Ranged" }) do
		local b = _G["Character" .. n .. "Slot"]
		if b then draw(b, GetInventoryItemLink("player", b:GetID()), "levels") end
	end
end
look()
local f, waiting = CreateFrame("Frame"), false
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "TRAIT_CONFIG_UPDATED", "SKILL_LINES_CHANGED" }) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, e)
	if e == "ADDON_LOADED" or e == "PLAYER_LOGIN" then return look() end
	if waiting then return end
	waiting = true -- other gear, other verdicts: once for a whole set
	C_Timer.After(0.5, function() waiting = false; ns.NewVerdicts() end)
end)
function ns.NewVerdicts() verdicts = {}; all() end -- also after another spec was chosen in the options
