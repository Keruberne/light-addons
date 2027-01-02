-- A rare enemy close by: a small window with its face, a click targets it. Copyright (C) 2026, GPL-3.0-only.
-- Nothing looks around by itself. It is asked only when the game shows a new name plate, when the mouse or the target is on somebody,
-- or when the game puts a mark of its own on the minimap. So it costs next to nothing.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local AGAIN, STAY, LATE = 600, 60, 45 -- seconds: told again about the same one; the window stays; still told after a fight
local told = {}
local now, due -- who the window shows; who waits for the end of a fight
local win
local function ask(fn, ...)
	if not fn then return end
	local ok, a = pcall(fn, ...)
	if ok then return readable(a) end
end
local function fighting() return InCombatLockdown and InCombatLockdown() end

local function make()
	win = CreateFrame("Frame", "PathlightRare", UIParent)
	win:SetSize(230, 62)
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
	local b = CreateFrame("Button", "PathlightRareButton", win, "SecureActionButtonTemplate")
	b:SetAllPoints()
	b:RegisterForClicks("AnyUp", "AnyDown")
	b:RegisterForDrag("LeftButton")
	b:SetAttribute("type1", "macro")
	b:SetScript("OnDragStart", function() if not ns.db.lock and not fighting() then win:StartMoving() end end)
	b:SetScript("OnDragStop", function()
		if fighting() then return end
		win:StopMovingOrSizing()
		local p, _, rp, x, y = win:GetPoint(1)
		ns.db.rareAt = { p, rp, x, y }
	end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		ns.TipText(GameTooltip, now and now.name or "")
		ns.AddLine(GameTooltip, "Click: target it, and put a star over it", 1, 0.82, 0)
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
	x:SetScript("OnClick", function() if not fighting() then now = nil; win:Hide() end end)
	win.way = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	win.way:SetSize(72, 18)
	win.way:SetPoint("BOTTOMRIGHT", -6, 6)
	win.way:SetFrameLevel((b:GetFrameLevel() or 1) + 2)
	win.way:SetText("Show way")
	win.way:SetScript("OnClick", function() if now and now.x then PathlightTo({ name = now.name, map = now.map, x = now.x, y = now.y }) end end)
end
local function portrait(t, r)
	t:SetTexCoord(0, 1, 0, 1)
	if r.unit and SetPortraitTexture and ask(UnitGUID, r.unit) == r.id and r.id and pcall(SetPortraitTexture, t, r.unit) then return end
	local id = ns.Face and ns.Face(r.name)
	if id and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, t, id) then return end
	t:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
end
local function show(r)
	if not win then make() end
	now = r
	win.name:SetText(r.name)
	win.what:SetText(r.level and ("level %d, %s"):format(r.level, r.elite and "rare elite" or "rare") or "rare")
	portrait(win.face, r)
	win.way:SetShown(r.x ~= nil)
	local safe = not r.name:find("[%c/;%[%]]")
	win.button:SetAttribute("macrotext1", safe and "/cleartarget\n/targetexact " .. r.name .. (ns.db.star and "\n/tm [exists,noharm][dead] 0; [exists] !1" or "") or "")
	win:ClearAllPoints()
	local p = ns.db.rareAt
	if p then win:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else win:SetPoint("TOP", UIParent, "TOP", 0, -190) end
	win:Show()
	C_Timer.After(STAY, function() if now == r and not fighting() then now = nil; win:Hide() end end)
end
local function meet(r)
	local key, t = r.id or r.name, GetTime()
	if told[key] and t - told[key] < AGAIN then return end
	told[key] = t
	r.at = t
	local hard = r.level and ns.level and r.level >= ns.level + (r.elite and 1 or 4)
	ns.Say(("a rare one is close by: %s."):format(r.name .. (r.level and " (" .. r.level .. (r.elite and ", elite" or "") .. ")" or "")) .. (hard and " Careful, it is strong." or ""))
	if ns.db.rareSound and PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
	if fighting() then due = r else show(r) end -- the game lets nobody change such a button in a fight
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
		local r = due
		due = nil
		if r and GetTime() - r.at < LATE then show(r)
		elseif win and now and GetTime() - now.at > STAY then now = nil; win:Hide() end
	end
end)
ns.RareSeen = unit -- for the tests
