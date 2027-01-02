-- A rare enemy close by: a small window with its face, a click targets it. Copyright (C) 2026, GPL-3.0-only.
-- Nothing looks around by itself. It is asked only when the game shows a new name plate, when the mouse or the target is on somebody,
-- or when the game puts a mark of its own on the minimap. So it costs next to nothing.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local AGAIN, STAY, LATE = 600, 60, 45 -- seconds: told again about the same one; the window stays; still told after a fight
local MOST, HIGH = 5, 62 -- cards at once, the height of one
local told = {}
local cards, list, due = {}, {}, {} -- the windows; who they show, the first on top; who waits for the end of a fight
local function ask(fn, ...)
	if not fn then return end
	local ok, a = pcall(fn, ...)
	if ok then return readable(a) end
end
local function fighting() return InCombatLockdown and InCombatLockdown() end

local redraw
local function make(n) -- all hang below the first: that one is where they stand
	local win = CreateFrame("Frame", n == 1 and "PathlightRare" or "PathlightRare" .. n, UIParent)
	win:SetSize(230, HIGH)
	win:SetFrameStrata("HIGH")
	win:SetClampedToScreen(true)
	win:SetMovable(true)
	win:Hide()
	local ground = win:CreateTexture(nil, "BACKGROUND")
	ground:SetAllPoints()
	ground:SetColorTexture(0.04, 0.05, 0.07, 0.9)
	for _, p in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 2 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 }, { "TOPLEFT", "BOTTOMLEFT", 2, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 } }) do -- a silver edge, as on rare plates
		local t = win:CreateTexture(nil, "BORDER")
		t:SetPoint(p[1])
		t:SetPoint(p[2])
		if p[3] > 0 then t:SetWidth(p[3]) else t:SetHeight(p[4]) end
		t:SetColorTexture(0.82, 0.88, 0.96, 0.9)
	end
	local b = CreateFrame("Button", "PathlightRareButton" .. (n == 1 and "" or n), win, "SecureActionButtonTemplate")
	b:SetAllPoints()
	b:RegisterForClicks("AnyUp", "AnyDown")
	b:RegisterForDrag("LeftButton")
	b:SetAttribute("type1", "macro")
	b:SetScript("OnDragStart", function() if not fighting() then cards[1]:StartMoving() end end) -- also when the other windows are locked: it comes and goes, and may lie in the way
	b:SetScript("OnDragStop", function()
		if fighting() then return end
		cards[1]:StopMovingOrSizing()
		local p, _, rp, x, y = cards[1]:GetPoint(1)
		ns.db.rareAt = { p, rp, x, y }
	end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		ns.TipText(GameTooltip, win.r and win.r.name or "")
		ns.AddLine(GameTooltip, "Click: target it, and put a star over it", 1, 0.82, 0)
		ns.AddLine(GameTooltip, "Drag: move it", 1, 0.82, 0)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	win.button = b
	local glow = b:CreateTexture(nil, "HIGHLIGHT")
	glow:SetAllPoints()
	glow:SetColorTexture(1, 1, 1, 0.08)
	win.face = win:CreateTexture(nil, "ARTWORK")
	win.face:SetSize(48, 48)
	win.face:SetPoint("LEFT", 8, 0)
	win.name = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	win.name:SetPoint("TOPLEFT", 64, -10)
	win.name:SetWidth(142)
	win.name:SetJustifyH("LEFT")
	win.name:SetWordWrap(false)
	win.what = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	win.what:SetPoint("TOPLEFT", win.name, "BOTTOMLEFT", 0, -4)
	local x = CreateFrame("Button", nil, win, "UIPanelCloseButton")
	x:SetSize(20, 20)
	x:SetPoint("TOPRIGHT", 0, 0)
	x:SetFrameLevel((b:GetFrameLevel() or 1) + 2)
	x:SetScript("OnClick", function() if not fighting() and win.r then ns.RareGone(win.r) end end)
	win.way = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	win.way:SetSize(72, 18)
	win.way:SetPoint("BOTTOMRIGHT", -6, 6)
	win.way:SetFrameLevel((b:GetFrameLevel() or 1) + 2)
	win.way:SetText("Show way")
	win.way:SetScript("OnClick", function() local r = win.r; if r and r.x then PathlightTo({ name = r.name, map = r.map, x = r.x, y = r.y }) end end)
	return win
end
local function portrait(t, r)
	t:SetTexCoord(0, 1, 0, 1)
	if r.unit and SetPortraitTexture and ask(UnitGUID, r.unit) == r.id and r.id and pcall(SetPortraitTexture, t, r.unit) then return end
	local id = ns.Face and ns.Face(r.name)
	if id and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, t, id) then return end
	t:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
end
local function paint(win, r)
	win.r = r
	win.name:SetText(r.name)
	win.what:SetText(r.level and ("level %d, %s"):format(r.level, r.elite and "rare elite" or "rare") or "rare")
	portrait(win.face, r)
	win.way:SetShown(r.x ~= nil)
	local safe = not r.name:find("[%c/;%[%]]")
	win.button:SetAttribute("macrotext1", safe and "/cleartarget\n/targetexact " .. r.name .. (ns.db.star and "\n/tm [exists,noharm][dead] 0; [exists] !1" or "") or "")
end
function redraw()
	if fighting() then return end -- the game lets nobody change such a button in a fight
	for i = 1, math.max(#list, #cards) do
		local r, c = list[i], cards[i]
		if r and not c then
			c = make(i)
			cards[i] = c
			if i == 1 then
				local p = ns.db.rareAt
				if p then c:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else c:SetPoint("TOP", UIParent, "TOP", 0, -190) end
			else c:SetPoint("TOP", cards[i - 1], "BOTTOM", 0, -4) end
		end
		if r then paint(c, r) else c.r = nil end
		c:SetShown(r ~= nil)
	end
end
function ns.RareGone(r)
	for i = #list, 1, -1 do if list[i] == r then table.remove(list, i) end end
	redraw()
end
function ns.ResetRare()
	ns.db.rareAt = nil
	if cards[1] and not fighting() then cards[1]:ClearAllPoints(); cards[1]:SetPoint("TOP", UIParent, "TOP", 0, -190) end
end
local function show(r)
	local key = r.id or r.name
	for i = #list, 1, -1 do if (list[i].id or list[i].name) == key then table.remove(list, i) end end
	list[#list + 1] = r
	if #list > MOST then table.remove(list, 1) end
	redraw()
	C_Timer.After(STAY, function() if not fighting() then ns.RareGone(r) end end)
end
local rang = -60
local function meet(r)
	local key, t = r.id or r.name, GetTime()
	if told[key] and t - told[key] < AGAIN then return end
	told[key] = t
	r.at = t
	local hard = r.level and ns.level and r.level >= ns.level + (r.elite and 1 or 4)
	ns.Say(("a rare one is close by: %s."):format(r.name .. (r.level and " (" .. r.level .. (r.elite and ", elite" or "") .. ")" or "")) .. (hard and " Careful, it is strong." or ""))
	if ns.db.rareSound and t - rang > 3 then rang = t; ns.Ring("rareSound", 1) end -- once for a whole group of them
	if fighting() then due[#due + 1] = r else show(r) end
end
local function unit(u)
	if not (ns.db and ns.db.rare) then return end
	local kind = ask(UnitClassification, u)
	if kind ~= "rare" and kind ~= "rareelite" then return end
	if ask(UnitIsDead, u) == true or ask(UnitPlayerControlled, u) == true or ask(UnitCanAttack, "player", u) == false then return end
	if IsInInstance and readable((IsInInstance())) then return end -- there Encounterlight has them
	local name, level = ask(UnitName, u), ask(UnitLevel, u)
	if type(name) ~= "string" then return end
	meet({ name = name, id = ask(UnitGUID, u), unit = u, level = type(level) == "number" and level > 0 and level or nil, elite = kind == "rareelite" })
end
local function mark(guid) -- a mark of the game's own: it also says where
	local V = C_VignetteInfo
	if not (ns.db and ns.db.rare and V and V.GetVignetteInfo) then return end
	local i = ask(V.GetVignetteInfo, guid)
	if type(i) ~= "table" or readable(i.isDead) or not tostring(readable(i.atlasName)):find("Kill") then return end
	local name = readable(i.name)
	if type(name) ~= "string" then return end
	local map = C_Map and ask(C_Map.GetBestMapForUnit, "player")
	local ok, at = pcall(V.GetVignettePosition or tostring, guid, map)
	local x, y = ok and type(at) == "table" and readable(at.x), ok and type(at) == "table" and readable(at.y)
	meet({ name = name, id = readable(i.objectGUID), x = x and x * 100 or nil, y = y and y * 100 or nil, map = map, elite = tostring(readable(i.atlasName)):find("Elite") and true or false })
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED", "VIGNETTE_MINIMAP_UPDATED", "PLAYER_REGEN_ENABLED" }) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, e, a, on)
	if e == "NAME_PLATE_UNIT_ADDED" then unit(a)
	elseif e == "UPDATE_MOUSEOVER_UNIT" then unit("mouseover")
	elseif e == "PLAYER_TARGET_CHANGED" then unit("target")
	elseif e == "VIGNETTE_MINIMAP_UPDATED" then if readable(on) then mark(a) end
	else
		for i = #list, 1, -1 do if GetTime() - list[i].at > STAY then table.remove(list, i) end end
		local l = due
		due = {}
		for _, r in ipairs(l) do if GetTime() - r.at < LATE then show(r) end end
		redraw()
	end
end)
ns.RareSeen = unit -- for the tests
