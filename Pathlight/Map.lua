-- Pathlight's pins on the world map. Copyright (C) 2026, GPL-3.0-only.
-- The map is only read and the pins are plain frames of Pathlight's own on its canvas: writing into
-- Blizzard's map (data providers, pin pools) taints it on this client. Method: Polestar's
-- Nav/MapCanvas.lua (GPL-3.0). All of it rests while the map is closed.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local MAX = 14 -- pins at once: the place to go and up to 13 others

local host, pins, caves, goals = nil, {}, {}, {}
local seen, stale = {}, true

local function makePin(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + (i == 1 and 2 or 1))
	local t = f:CreateTexture(nil, "OVERLAY")
	t:SetAllPoints()
	if i == 1 then
		f:SetSize(32, 32)
		t:SetTexture("Interface\\AddOns\\Pathlight\\pin")
		f.label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		f.label:SetPoint("BOTTOM", f, "TOP", 0, 1)
		f.label:SetShadowOffset(1, -1)
	else
		f.tex = t
	end
	pins[i] = f
	return f
end

local function makeCave(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + 3)
	f:SetSize(14, 14)
	local t = f:CreateTexture(nil, "OVERLAY")
	t:SetAllPoints()
	t:SetTexture("Interface\\AddOns\\Pathlight\\cave")
	local label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	label:SetPoint("TOP", f, "BOTTOM", 0, -1)
	label:SetShadowOffset(1, -1)
	label:SetText("Entrance")
	caves[i] = f
	return f
end

-- An arrow in a pass to the next zone, turned the way to go; the first one is the next to take.
local ways = {}
local function makeWay(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + 4)
	f:SetSize(i == 1 and 20 or 15, i == 1 and 20 or 15)
	f.tex = f:CreateTexture(nil, "OVERLAY")
	f.tex:SetAllPoints()
	f.tex:SetTexture("Interface\\AddOns\\Pathlight\\arrow")
	f.tex:SetVertexColor(1, i == 1 and 0.82 or 0.95, i == 1 and 0.1 or 0.6)
	f.label = f:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormalSmall" or "GameFontHighlightSmall")
	f.label:SetPoint("TOP", f, "BOTTOM", 0, -1)
	f.label:SetShadowOffset(1, -1)
	ways[i] = f
	return f
end
-- Small dots along a road that Pathlight knows, from here to its end.
local dots = {}
local function makeDot(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + 1)
	f:SetSize(5, 5)
	f.tex = f:CreateTexture(nil, "OVERLAY")
	f.tex:SetAllPoints()
	f.tex:SetTexture("Interface\\AddOns\\Pathlight\\dot")
	f.tex:SetVertexColor(1, 0.9, 0.2)
	dots[i] = f
	return f
end
-- Where to go first, when that is not the goal itself: the gate of the city, a flight master, a zeppelin. Corners of a road are none.
local first
local function stop()
	local leg = ns.leg
	if not leg or not leg[1] or leg.road or leg.hill or leg.pass then return nil end
	local at = leg.out or leg
	return at[1], at[2], leg.c, leg.text and leg.text:match("^[^\n]+")
end
local function makeFirst()
	first = CreateFrame("Frame")
	first:SetParent(host)
	first:SetFrameLevel(host:GetFrameLevel() + 5)
	first:SetSize(28, 28)
	local t = first:CreateTexture(nil, "OVERLAY")
	t:SetAllPoints()
	t:SetTexture("Interface\\AddOns\\Pathlight\\pin")
	first.label = first:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	first.label:SetPoint("BOTTOM", first, "TOP", 0, 1)
	first.label:SetShadowOffset(1, -1)
	return first
end
function ns.MapStale() stale = true end

-- A small pin: "!" or "?" for a quest to take or hand in, a dot for the rest.
local function dress(i, goal)
	local f = pins[i] or makePin(i)
	local sign = goal and ns.Sign(goal)
	f:SetSize(sign and 20 or 12, sign and 20 or 12)
	f.tex:SetTexture(sign or "Interface\\AddOns\\Pathlight\\dot")
end

-- A library book still to be found. Pointing at it says where it lies, a click leads there.
local books = {}
local function makeBook(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + 6)
	f:SetSize(18, 18)
	f:EnableMouse(true)
	local t = f:CreateTexture(nil, "OVERLAY")
	t:SetAllPoints()
	t:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.book.title)
		ns.AddLine(GameTooltip, "Library book: " .. self.book.where, 1, 1, 1, true)
		ns.AddLine(GameTooltip, "Click: the arrow leads there", 0.5, 0.83, 1)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:SetScript("OnMouseUp", function(self) ns.BookTo(self.book) end)
	books[i] = f
	return f
end

-- Where a rare enemy can turn up. Read once a map, only when wanted.
local rares, lairs, lairMap = {}, nil, nil
local function makeRare(i)
	local f = CreateFrame("Frame")
	f:SetParent(host)
	f:SetFrameLevel(host:GetFrameLevel() + 4)
	f:SetSize(14, 14)
	f:EnableMouse(true)
	local t = f:CreateTexture(nil, "OVERLAY")
	t:SetAllPoints()
	t:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(self.rare.name)
		ns.AddLine(GameTooltip, ("level %d, %s"):format(self.rare.level, self.rare.elite and "rare elite" or "rare"), 1, 1, 1)
		if self.rare.n > 1 then ns.AddLine(GameTooltip, ("Turns up at one of %d places"):format(self.rare.n), 0.7, 0.7, 0.7) end
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rares[i] = f
	return f
end
local function lair(map, b)
	if lairMap == map then return lairs end
	lairs, lairMap = {}, map
	if math.abs(b[3] - b[2]) > 15000 then return lairs end -- a whole continent: too many
	for c, level, name, elite, at in ns.RoamText:gmatch("(%d+)\t(%d+)\t([^\t]+)\t(%d)\tr\t%d+\t([^\n]+)\n") do
		if tonumber(c) == b[1] then
			local r = { name = name, level = tonumber(level), elite = elite == "1", n = 0 }
			for x, y in at:gmatch("(%-?%d+),(%-?%d+)") do r.n = r.n + 1; lairs[#lairs + 1] = { r, tonumber(x), tonumber(y) } end
		end
	end
	return lairs
end

-- Puts pin i at a world place on the shown map; false when that map does not show it.
local function place(i, canvas, b, c, wx, wy, scale, cave)
	if b[1] ~= c then return false end
	local x, y = (wy - b[2]) / (b[3] - b[2]), (wx - b[4]) / (b[5] - b[4])
	if x < 0 or x > 1 or y < 0 or y > 1 then return false end
	local f = cave == "rare" and (rares[i] or makeRare(i)) or cave == "book" and (books[i] or makeBook(i)) or cave == "first" and (first or makeFirst()) or cave == "dot" and (dots[i] or makeDot(i)) or cave == "way" and (ways[i] or makeWay(i)) or cave == true and (caves[i] or makeCave(i)) or not cave and (pins[i] or makePin(i))
	f:SetScale(scale)
	f:ClearAllPoints()
	-- The big pin's tip, not its middle, marks the place.
	f:SetPoint((i == 1 and not cave or cave == "first") and "BOTTOM" or "CENTER", canvas, "TOPLEFT",
		x * canvas:GetWidth() / scale, -y * canvas:GetHeight() / scale)
	f:Show()
	return true
end

local function draw(canvas, map, scale)
	for i = 1, #pins do pins[i]:Hide() end
	for i = 1, #caves do caves[i]:Hide() end
	for i = 1, #ways do ways[i]:Hide() end
	for i = 1, #dots do dots[i]:Hide() end
	for i = 1, #books do books[i]:Hide() end
	for i = 1, #rares do rares[i]:Hide() end
	if first then first:Hide() end
	local b = map and ns.MapBounds(map, false)
	if b and ns.db.map and ns.Shown() then
		for i, k in ipairs(ns.BooksOn(map)) do if place(i, canvas, b, k.c, k[1], k[2], scale, "book") then books[i].book = k end end
	end
	if b and ns.db.rarePins then
		local k = 0
		for _, l in ipairs(lair(map, b)) do if k < 120 and place(k + 1, canvas, b, b[1], l[2], l[3], scale, "rare") then k = k + 1; rares[k].rare = l[1] end end
	end
	if not b or #goals == 0 or not ns.db.map then return end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local n, main = 1, false
	for g, goal in ipairs(goals) do
		local w = ns.Points(goal)
		if w and w[1] then
			local best, at = nil, 1
			if g == 1 and x and y and c == w.c then
				for i = 1, #w, 2 do
					local d = (w[i] - x) ^ 2 + (w[i + 1] - y) ^ 2
					if not best or d < best then best, at = d, i end
				end
			end
			if g == 1 then
				if place(1, canvas, b, w.c, w[at], w[at + 1], scale) then
					main = true
					pins[1].label:SetText(ns.SignText(goal) .. (goal.who and goal.k == "C" and goal.who .. ": " .. goal.text or goal.who or goal.text))
				end
				for i = 1, #w, 2 do
					if i ~= at and n < MAX and place(n + 1, canvas, b, w.c, w[i], w[i + 1], scale) then n = n + 1; dress(n) end
				end
			elseif n < MAX and place(n + 1, canvas, b, w.c, w[1], w[2], scale) then
				n = n + 1
				dress(n, goal)
			end
		end
	end
	local sx, sy, sc, name = stop()
	-- On the map of a whole continent only when the goal is not on it.
	if sx and sc and (not main or math.abs(b[3] - b[2]) < 15000) and place(1, canvas, b, sc, sx, sy, scale, "first") then first.label:SetText(name or "") end
	local leg = ns.leg
	if leg and leg.line and x and y and c == leg.c then
		local gap, k, ax, ay = math.abs(b[3] - b[2]) / 75, 0, x, y -- as close together on every map
		local over, i = gap, leg.from
		while leg.line[i] and k < 90 do
			local bx, by = leg.line[i][1], leg.line[i][2]
			local d = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
			while over < d and k < 90 do
				if place(k + 1, canvas, b, c, ax + (bx - ax) * over / d, ay + (by - ay) * over / d, scale, "dot") then k = k + 1 end
				over = over + gap
			end
			over, ax, ay, i = over - d, bx, by, i + leg.step
		end
	end
	-- The passes on the way there.
	for i, p in ipairs(ns.leg and ns.leg.via or {}) do
		local long = (p[3] - p[1]) ^ 2 + (p[4] - p[2]) ^ 2 > 90000 -- a tunnel: its way in is what one looks for
		if place(i, canvas, b, p.c, long and p[1] or (p[1] + p[3]) / 2, long and p[2] or (p[2] + p[4]) / 2, scale, "way") then
			local info = C_Map.GetMapInfo and C_Map.GetMapInfo(p.map)
			ways[i].tex:SetRotation(math.atan2(p[4] - p[2], p[3] - p[1])) -- up is north, left is west
			ways[i].label:SetText("To " .. (info and readable(info.name) or "the next zone"))
		end
	end
	-- The ways in to what lies underground.
	if not ns.db.caves then return end
	local k, shown = 1, {}
	for _, goal in ipairs(goals) do
		for _, id in ipairs(goal.mouths or {}) do
			local m = ns.Mouths[id]
			if m and not shown[id] and place(k, canvas, b, m[1], m[2], m[3], scale, true) then
				shown[id], k = true, k + 1
			end
		end
	end
end

local wait = 0
local function update(_, dt) -- runs only while the map is open, 10 looks a second
	wait = wait + dt
	if wait < 0.1 then return end
	wait = 0
	local canvas = WorldMapFrame:GetCanvas()
	local map, w, es = WorldMapFrame:GetMapID(), canvas:GetWidth(), canvas:GetEffectiveScale()
	if not stale and seen.map == map and seen.w == w and seen.es == es then return end
	if not w or w <= 0 or not es or es <= 0 then return end
	stale, seen.map, seen.w, seen.es = false, map, w, es
	draw(canvas, map, UIParent:GetEffectiveScale() / es) -- the same size on screen at any zoom
end

local function attach()
	if host or not (WorldMapFrame and WorldMapFrame.GetCanvas and WorldMapFrame.GetMapID) then return end
	local canvas = WorldMapFrame:GetCanvas()
	host = CreateFrame("Frame") -- made with no parent, then moved: see the header
	host:SetParent(canvas)
	host:SetAllPoints(canvas)
	host:SetFrameLevel(math.min(9000, canvas:GetFrameLevel() + 5000))
	host:SetScript("OnUpdate", update)
	host:SetScript("OnHide", function() stale, wait = true, 1 end)
end

-- The step's open goals, the arrow's first.
function ns.MapGoals(rows)
	goals = {}
	for _, r in ipairs(rows or {}) do
		if r.state == "open" and not r.wait then goals[#goals + 1] = r.goal end
	end
	if not ns.Shown() then goals = {} end
	stale = true
	attach()
end

function ns.OpenMap()
	if InCombatLockdown and InCombatLockdown() then ns.Say("the map can be opened after combat, or press M."); return end
	local w
	for _, goal in ipairs(goals) do w = w or ns.Points(goal) end
	if not w then ns.Say("this step has no place to show."); return end
	if C_Map and C_Map.OpenWorldMap and not ns.Pad then C_Map.OpenWorldMap(stop() and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player")) or w.map) else ns.Say("open the map to see the pins.") end
end

---------------------------------------------------------------- one pin on the minimap: where the arrow leads
-- Yards from the middle of the minimap to its edge, for each zoom step; only for a client that does not say itself.
local OUT, IN = { 233, 200, 167, 133, 100, 67 }, { 150, 120, 90, 60, 40, 25 }
local mini, turns, edge
local function radius()
	local r = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
	if type(r) == "number" and r > 0 then return r end
	local z = (Minimap.GetZoom and Minimap:GetZoom() or 0) + 1
	return (IsIndoors and IsIndoors() and IN or OUT)[z] or 233
end
-- north, west: yards from the player to the place, or nil for no pin.
function ns.MiniPin(north, west, facing)
	if not north or not Minimap or not ns.db.miniPin then if mini then mini:Hide() end return end
	if not mini then
		mini = CreateFrame("Frame", nil, Minimap)
		mini:SetSize(18, 18)
		mini:SetFrameStrata("MEDIUM")
		mini:SetFrameLevel(Minimap:GetFrameLevel() + 12) -- above the other icons
		local t = mini:CreateTexture(nil, "OVERLAY")
		t:SetAllPoints()
		t:SetTexture("Interface\\AddOns\\Pathlight\\pin")
		mini:Hide()
		local ev = CreateFrame("Frame")
		for _, e in ipairs({ "MINIMAP_UPDATE_ZOOM", "CVAR_UPDATE", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
		ev:SetScript("OnEvent", function() edge = nil; ns.MiniStale() end)
	end
	if not edge then
		edge = radius()
		local get = C_CVar and C_CVar.GetCVar or GetCVar
		turns = get and get("rotateMinimap") == "1"
	end
	local up, right = north / edge, -west / edge
	if turns then
		local s, c = math.sin(facing), math.cos(facing)
		up, right = up * c - right * s, up * s + right * c
	end
	local square = GetMinimapShape and GetMinimapShape() == "SQUARE"
	local out = square and math.max(math.abs(up), math.abs(right)) or math.sqrt(up * up + right * right)
	if out > 0.93 then return mini:Hide() end -- further off the arrow does it
	local half = Minimap:GetWidth() / 2
	mini:ClearAllPoints()
	mini:SetPoint("BOTTOM", Minimap, "CENTER", right * half, up * half) -- its tip marks the place
	mini:Show()
end
