-- One button by the minimap for Pathlight, Professionlight, Lootlight, Talentlight and Encounterlight together.
-- Each of them carries this file; the first one loaded makes the button, the others add their line to its menu.
local addon, ns = ...
local VERSION = 17
local M = LightMenu
if type(M) ~= "table" or (M.version or 0) < VERSION then
	M = type(M) == "table" and M or { list = {} }
	M.version = VERSION
	LightMenu = M
	local W, ROW = 336, 26
	local CreateFrame = function(...) return ns.CreateFrame(...) end
	local button, menu
	local rows = {}

	-- The place and whether it shows are kept by every one of them, so that any may be removed.
	local function each(fn) for _, e in ipairs(M.list) do local db = e.db(); if db then fn(db) end end end
	function M.plain() local off = false; each(function(db) if db.frame == false then off = true end end); return off end
	local function kept(key) local v; each(function(db) if v == nil then v = db[key] end end) return v end
	function M.Set(key, value) each(function(db) db[key] = value end); M.Place() end

	-- What all of ours cost, as the game itself measures it. Only looked at while the menu is open.
	-- This window's own work would count for the addon whose copy of this file is in use: it is measured and taken off.
	local spent, tickNo, own = {}, 0, 0
	local function paid(ms) -- once a picture, as long as the window is open: the mean of the last sixty
		tickNo = tickNo % 60 + 1
		own = own + (ms - (spent[tickNo] or 0)) / 60
		spent[tickNo] = ms
	end
	local function work(name, now) return math.max(0, (C_AddOnProfiler.GetAddOnMetric(name, now) or 0) - (name == addon and own or 0)) end
	local function share(names) -- percent of the time of a frame, over the last 60 frames
		local P, now = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric and Enum.AddOnProfilerMetric.RecentAverageTime
		if not (P and now and P.GetAddOnMetric and P.IsEnabled and P.IsEnabled()) then return end
		local ours = 0
		for _, name in ipairs(names) do ours = ours + work(name, now) end
		local all = P.GetApplicationMetric(now) - P.GetOverallMetric(now) + ours -- counted as in the game's own list
		return all > 0 and ours / all * 100 or 0
	end
	local function percent(v) return v >= 10 and ("%.0f%%"):format(v) or v >= 0.1 and ("%.1f%%"):format(v) or v >= 0.01 and ("%.2f%%"):format(v) or "0%" end
	local function megs(names)
		local kb = 0
		for _, name in ipairs(names) do kb = kb + (GetAddOnMemoryUsage and GetAddOnMemoryUsage(name) or 0) end
		return ("%.1f"):format(kb / 1024)
	end
	local function ours()
		local names = {}
		for _, e in ipairs(M.list) do if e.addon and e.db() then names[#names + 1] = e.addon end end
		return names
	end
	local counted, busy -- when the memory was asked for; until when that work still stands in the numbers of the processor
	local function cost()
		if busy and GetTime() < busy then return end
		local v = share(ours())
		menu.cost:SetText(v and ("All of ours: %s CPU"):format(percent(v)) or "")
	end
	-- Asking for the memory of all addons is slow, and would count as our own work: only when the line is pointed at, once a minute.
	local function remember()
		local t = GetTime()
		if UpdateAddOnMemoryUsage and (not counted or t > counted + 60) then counted, busy = t, t + 2.5; UpdateAddOnMemoryUsage() end
	end
	-- A small window that stays: every addon, now and at its highest since the window was opened.
	local watch
	local function open(v) if issecretvalue and issecretvalue(v) then return nil end return v end
	local function spot() -- the zone, where in it, and the time
		local zone = GetRealZoneText and open(GetRealZoneText()) or "?"
		local ok, map = pcall(C_Map and C_Map.GetBestMapForUnit or tostring, "player")
		local fine, p = pcall(C_Map and C_Map.GetPlayerMapPosition or tostring, ok and map, "player")
		local x, y
		if fine and type(p) == "table" and p.GetXY then x, y = p:GetXY() end
		x, y = open(x), open(y)
		return zone .. (type(x) == "number" and type(y) == "number" and (" %.1f, %.1f"):format(x * 100, y * 100) or "") .. (date and date(" (%H:%M)") or "")
	end
	local function drop(what, v) -- the last five times that it went slowly
		local t = GetTime()
		if watch.dropAt and t < watch.dropAt + 10 then return end
		watch.dropAt = t
		watch.pend[#watch.pend + 1] = { t = t, drop = { what, spot() .. (UnitAffectingCombat and open(UnitAffectingCombat("player")) and ", fight" or ""), v } }
	end
	-- The highest waits for three seconds, as the lowest FPS does: in the background and on the way there nothing counts.
	local function most(key, v, who)
		local t = GetTime()
		if busy and t < busy or watch.away and t < watch.away + 3 then return end
		if v > (watch.top[key] or 0) then watch.top[key] = v; watch.pend[#watch.pend + 1] = { t = t, most = key, v = v, who = who } end
	end
	local function look()
		local n, all = 0, {}
		for _, e in ipairs(M.list) do
			if e.addon and e.db() then
				n = n + 1
				all[n] = e.addon
				local l = watch.lines[n]
				if not l then
					l = {}
					for i, at in ipairs({ 14, 150, 210 }) do
						l[i] = watch:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
						l[i]:SetPoint("TOPLEFT", at, -42 - n * 15)
					end
					watch.lines[n] = l
				end
				local v = share({ e.addon }) or 0
				most(e.addon, v)
				l[1]:SetText(e.name)
				l[2]:SetText(percent(v))
				l[3]:SetText(percent(watch.most[e.addon] or 0))
			end
		end
		local v = share(all) or 0
		most(1, v)
		watch.sum[2]:SetText(percent(v))
		watch.sum[3]:SetText(percent(watch.most[1] or 0))
		-- The others, for comparing: all together, and the one that works most.
		local P, now, top, name = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric and Enum.AddOnProfilerMetric.RecentAverageTime, 0, nil
		local rest = 0
		if P and now and P.GetAddOnMetric and P.GetOverallMetric and P.IsEnabled and P.IsEnabled() and C_AddOns and C_AddOns.GetNumAddOns then
			local mine, whole = {}, P.GetApplicationMetric(now)
			for _, a in ipairs(all) do mine[a] = true end
			for i = 1, C_AddOns.GetNumAddOns() do
				local a = C_AddOns.GetAddOnInfo(i)
				if a and not mine[a] and C_AddOns.IsAddOnLoaded(i) then
					local w = P.GetAddOnMetric(a, now) or 0
					rest = rest + w
					if w > top then top, name = w, a end
				end
			end
			rest, top = whole > 0 and rest / whole * 100 or 0, whole > 0 and top / whole * 100 or 0
		end
		local quiet = busy and GetTime() < busy
		most(2, rest)
		if name then most(3, top, name) end
		local fps = GetFramerate and GetFramerate() or 0
		-- In the background the game holds itself back to a number of its own (30, seen as 32): that is no drop, nor is the way there and back. So
		-- whatever is found waits for three seconds, and is forgotten when the player turns out to have left the game.
		local t, cvar = GetTime(), C_CVar and C_CVar.GetCVar
		local back = cvar and cvar("useMaxFPSBk") == "1" and tonumber(cvar("maxFPSBk") or "")
		if back and math.abs(fps - back) <= 4 then watch.away, watch.pend, watch.lowest, watch.top = t, {}, watch.low, {}; for k, v in pairs(watch.most) do watch.top[k] = v end end
		if not quiet and fps > 0 and not (watch.away and t < watch.away + 3) then
			if fps < (watch.lowest or 9999) - 0.5 then watch.lowest = fps; watch.pend[#watch.pend + 1] = { t = t, low = fps, at = spot() } end
			if watch.mean and fps < watch.mean * 0.5 then drop(("%.0f FPS"):format(fps), v) end
			watch.mean = (watch.mean or fps) * 0.9 + fps * 0.1
		end
		while watch.pend[1] and t >= watch.pend[1].t + 3 do
			local p = table.remove(watch.pend, 1)
			if p.most then watch.most[p.most] = p.v; if p.who then watch.topmost, watch.who = p.v, p.who end
			elseif p.low then watch.low, watch.at = p.low, p.at
			else table.insert(watch.drops, 1, p.drop); watch.drops[6] = nil end
		end
		for i, l in ipairs({ { "Other addons", percent(rest), percent(watch.most[2] or 0) }, { "  most: " .. (watch.who or "-"), "", percent(watch.topmost or 0) }, { "FPS", ("%.0f"):format(fps), ("lowest %.0f"):format(watch.low or watch.lowest or fps) }, { "  " .. (watch.at or ""), "", "" } }) do
			local t = watch.tail[i]
			for k = 1, 3 do t[k]:ClearAllPoints(); t[k]:SetPoint("TOPLEFT", ({ 14, 150, 210 })[k], -50 - (n + i) * 15); t[k]:SetText(l[k]) end
		end
		watch:SetHeight(162 + n * 15)
	end
	local function begin() watch.most, watch.topmost, watch.who, watch.low, watch.at, watch.mean, watch.drops, watch.dropAt, watch.pend, watch.lowest, watch.away, watch.top = {}, nil, nil, nil, nil, nil, {}, nil, {}, nil, nil, {} end
	function M.Watch()
		if not watch then
			watch = CreateFrame("Frame", "LightWatch", UIParent)
			watch:SetWidth(300)
			watch:SetPoint("TOP", 0, -120)
			watch:SetFrameStrata("HIGH")
			watch:SetClampedToScreen(true)
			watch:SetMovable(true)
			watch:EnableMouse(true)
			watch:RegisterForDrag("LeftButton")
			watch:SetScript("OnDragStart", watch.StartMoving)
			pcall(watch.RegisterEvent, watch, "PLAYER_ENTERING_WORLD") -- a loading screen is not a drop
			watch:SetScript("OnEvent", function() busy = GetTime() + 8 end)
			watch:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				ns.TipText(GameTooltip, "The last times it went slowly")
				for _, d in ipairs(watch.drops) do ns.AddTwo(GameTooltip, d[1], d[2] .. "  " .. percent(d[3]), 1, 0.82, 0, 1, 1, 1) end
				if not watch.drops[1] then ns.AddLine(GameTooltip, "None yet.", 1, 1, 1) else ns.AddLine(GameTooltip, "Less than half of the usual FPS, or a hitch. At the end: what our addons took just then.", 0.7, 0.7, 0.7, true) end
				GameTooltip:Show()
			end)
			watch:SetScript("OnLeave", function() GameTooltip:Hide() end)
			watch:SetScript("OnDragStop", function(self)
				self:StopMovingOrSizing()
				local x, y = self:GetCenter()
				if x then each(function(db) db.watchAt = { x, y } end) end
			end)
			watch:Hide()
			ns.GameFrame(watch, "Debug", function() watch:Hide(); each(function(db) db.watch = nil end) end, function() return not M.plain() end)
			local at = kept("watchAt")
			if type(at) == "table" then watch:ClearAllPoints(); watch:SetPoint("CENTER", UIParent, "BOTTOMLEFT", at[1], at[2]) end
			watch.lines, watch.sum, watch.tail = {}, {}, {}
			for i = 1, 4 do
				watch.tail[i] = {}
				for k = 1, 3 do watch.tail[i][k] = watch:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormalSmall" or "GameFontHighlightSmall") end
			end
			local zero = CreateFrame("Button", nil, watch, "UIPanelButtonTemplate")
			zero:SetSize(90, 18)
			zero:SetPoint("BOTTOMRIGHT", -12, 8)
			zero:SetText("Start again")
			zero:SetScript("OnClick", function() begin(); look() end)
			for i, at in ipairs({ { 14, "All of ours" }, { 150, "" }, { 210, "" } }) do
				watch.sum[i] = watch:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
				watch.sum[i]:SetPoint("TOPLEFT", at[1], -42)
				watch.sum[i]:SetText(at[2])
			end
			for i, at in ipairs({ { 150, "Now" }, { 210, "Highest" } }) do
				local h = watch:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
				h:SetPoint("TOPLEFT", at[1], -27)
				h:SetText(at[2])
			end
			local wait = 0
			watch:SetScript("OnUpdate", function(_, t) -- runs only while it is open
				if t > 0.15 and t < 5 and not (busy and GetTime() < busy) then drop(("stood still %.2f s"):format(t), 0) end
				wait = wait + t
				local from = wait >= 0.5 and debugprofilestop and debugprofilestop()
				if wait >= 0.5 then wait = 0; look() end
				paid(from and debugprofilestop() - from or 0)
			end)
		end
		if watch:IsShown() then each(function(db) db.watch = nil end); return watch:Hide() end
		each(function(db) db.watch = true end)
		begin()
		busy = GetTime() + 2 -- opening windows is work too
		look()
		ns.WearFrames()
		watch:Show()
	end

	function M.Again() -- it was open before the reload
		M.Again = nil
		if kept("watch") and not (watch and watch:IsShown()) then M.Watch() end
	end

	local function fill()
		local n = 0
		for _, e in ipairs(M.list) do
			if e.db() then
				n = n + 1
				local r = rows[n]
				if not r then
					r = { name = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlight") }
					r.name:SetPoint("TOPLEFT", 14, -38 - (n - 1) * ROW)
					for i = 1, 3 do
						local b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
						b:SetSize(66, 20)
						b:SetPoint("TOPLEFT", 116 + (i - 1) * 69, -35 - (n - 1) * ROW)
						b:SetScript("OnClick", function(self) menu:Hide(); self.act() end)
						r[i] = b
					end
					rows[n] = r
				end
				r.name:SetText(e.name)
				local at = 0
				for _, a in ipairs(e) do
					local label = a[1]
					if type(label) == "function" then label = label() end
					if label then
						at = at + 1
						r[at].act = a[2]
						r[at]:SetText(label)
						r[at]:Show()
					end
				end
				for i = at + 1, 3 do r[i]:Hide() end
			end
		end
		menu.lang:SetText(M.sv and "Svenska" or "English")
		menu:SetHeight(106 + n * ROW)
	end
	function M.Toggle()
		if not menu then
			menu = CreateFrame("Frame", "LightMenuFrame", UIParent)
			menu:SetWidth(W)
			menu:SetFrameStrata("DIALOG")
			menu:SetClampedToScreen(true)
			menu:EnableMouse(true)
			menu:Hide()
			-- Plain as soon as one of them has the game's frame turned off.
			ns.GameFrame(menu, "Light addons", function() menu:Hide() end, function() return not M.plain() end)
			local l = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
			l:SetPoint("BOTTOMLEFT", 14, 18)
			l:SetText("Language")
			menu.lang = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
			menu.lang:SetSize(90, 20)
			menu.lang:SetPoint("BOTTOMLEFT", 116, 14)
			menu.lang:SetScript("OnClick", function() M.Speak(not M.sv); fill() end)
			local again = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate") -- the same as /reload
			again:SetSize(90, 20)
			again:SetPoint("BOTTOMRIGHT", -15, 14)
			again:SetText("Reload")
			again:SetScript("OnClick", function() if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end end)
			again:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
				ns.TipText(GameTooltip, "Reload")
				ns.AddLine(GameTooltip, "Loads all addons again, the same as /reload. Press it after the updater has run.\nThe screen is gone for a few seconds. You stay in the game and nothing is lost.", 1, 1, 1, true)
				GameTooltip:Show()
			end)
			again:SetScript("OnLeave", function() GameTooltip:Hide() end)
			local c = CreateFrame("Button", nil, menu)
			c:SetSize(W - 130, 18)
			c:SetPoint("BOTTOMLEFT", 14, 38)
			local b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
			b:SetSize(90, 20)
			b:SetPoint("BOTTOMRIGHT", -15, 37)
			b:SetText("Debug")
			b:SetScript("OnClick", function() menu:Hide(); M.Watch() end)
			menu.cost = c:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
			menu.cost:SetPoint("LEFT")
			c:SetScript("OnEnter", function(self)
				remember()
				GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
				ns.TipText(GameTooltip, "What our addons cost")
				for _, e in ipairs(M.list) do
					if e.addon and e.db() then
						local one = { e.addon }
						ns.AddTwo(GameTooltip, e.name, megs(one) .. " MB", 1, 1, 1, 1, 0.82, 0)
					end
				end
				ns.AddLine(GameTooltip, "The memory they use. It does not slow the game.\nDebug: a small window that stays open and shows the work of each addon, now and at its highest. Below 1% you can't notice it.", 1, 1, 1, true)
				GameTooltip:Show()
			end)
			c:SetScript("OnLeave", function() GameTooltip:Hide() end)
			local wait = 0
			menu:SetScript("OnUpdate", function(_, t) -- runs only while the menu is open
				wait = wait + t
				if wait >= 1 then wait = 0; cost() end
			end)
			-- A click anywhere else closes it. It listens only while it is open.
			menu:SetScript("OnShow", function() pcall(menu.RegisterEvent, menu, "GLOBAL_MOUSE_DOWN") end)
			menu:SetScript("OnHide", function() menu:UnregisterAllEvents() end)
			menu:SetScript("OnEvent", function() if not menu:IsMouseOver() and not (button and button:IsMouseOver()) then menu:Hide() end end)
		end
		if menu:IsShown() then return menu:Hide() end
		fill()
		busy = math.max(busy or 0, GetTime() + 2) -- opening the menu is work too: not shown as what the addons cost
		menu.cost:SetText("All of ours: measuring...")
		ns.WearFrames()
		menu:ClearAllPoints()
		menu:SetPoint("TOPRIGHT", button, "BOTTOMLEFT", 6, 6)
		menu:Show()
	end

	local function put()
		local a, r = math.rad(kept("miniAt") or kept("angle") or 262), Minimap:GetWidth() / 2 + 5
		local px, py = math.cos(a) * r, math.sin(a) * r
		if GetMinimapShape and GetMinimapShape() == "SQUARE" then
			local k = r / math.max(math.abs(math.cos(a)), math.abs(math.sin(a))) / r
			px, py = px * k, py * k
		end
		button:ClearAllPoints()
		button:SetPoint("CENTER", Minimap, "CENTER", px, py)
	end
	function M.Place()
		if not Minimap then return end
		local off = false
		each(function(db) if db.mini == false then off = true end end)
		if off then if button then button:Hide() end if menu then menu:Hide() end return end
		if not button then
			button = CreateFrame("Button", "LightMinimapButton", Minimap)
			button:SetSize(31, 31)
			button:SetFrameStrata("MEDIUM")
			button:SetFrameLevel(8)
			local icon = button:CreateTexture(nil, "BACKGROUND")
			icon:SetTexture("Interface\\AddOns\\" .. addon .. "\\sun.tga") -- the sun between two horns; each of them carries it
			icon:SetSize(20, 20)
			icon:SetPoint("CENTER", 0, 1)
			local ring = button:CreateTexture(nil, "OVERLAY")
			ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
			ring:SetSize(53, 53)
			ring:SetPoint("TOPLEFT")
			button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
			button:RegisterForDrag("LeftButton")
			button:SetScript("OnClick", function() GameTooltip:Hide(); M.Toggle() end)
			button:SetScript("OnDragStart", function(self)
				if menu then menu:Hide() end
				self:SetScript("OnUpdate", function()
					local s, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
					local x, y = GetCursorPosition()
					local at = math.floor(math.deg(math.atan2(y / s - cy, x / s - cx)) % 360 + 0.5)
					each(function(db) db.miniAt = at end)
					put()
				end)
			end)
			button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
			button:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_LEFT")
				ns.TipText(GameTooltip, "Light addons")
				ns.AddLine(GameTooltip, "Click: the menu\nDrag: move the button\nTo hide it: the options of any of them", 1, 1, 1)
				GameTooltip:Show()
			end)
			button:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end
		put()
		button:Show()
	end
end
---------------------------------------------------------------- Swedish, if chosen
-- The addons think and write in English. On its way to the screen a text is looked up in ns.SvText (Svenska.lua), piece by
-- piece: colours, icons and line breaks stay, links and numbers are put back where they were. What is not found stays English.
local shown = setmetatable({}, { __mode = "k" }) -- what we wrote on -> its English text
local exact, forms, raw, cache, cached
local function escape(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
local function load()
	exact, forms, raw, cache, cached = {}, {}, {}, {}, 0
	for line in (ns.SvText or ""):gmatch("[^\n]+") do
		local en, sv = line:match("^([^\t]+)\t(.+)$")
		if en then
			if en:find("%", 1, true) then raw[en] = sv end
			if en:find("%s", 1, true) then
				local p, long = "", ""
				local e = en:gsub("%%s", "\2"):gsub("%%d", "\3"):gsub("%d+", "\3"):gsub("%%%%", "%%")
				for piece in e:gmatch("[^\2\3]+") do if #piece > #long then long = piece end end
				p = escape(e):gsub("\2", "(.-)"):gsub("\3", "(\1.)")
				forms[#forms + 1] = { p = "^" .. p .. "$", long = long, n = #e, sv = sv, weak = en:find("%%s.*%%s") and #e:gsub("[^%a]", "") <= 3 }
			else exact[(en:gsub("%%d", "\1"):gsub("%d+", "\1"):gsub("%%%%", "%%"))] = sv end
		end
	end
	table.sort(forms, function(a, b) return a.n > b.n end)
end
local function fill(sv, got) -- the pieces into the translation: in turn, or by {number}
	local i = 0
	local out = sv:gsub("%%%%", "\4"):gsub("%%[sd]", function() i = i + 1; return got[i] or "" end)
	return (out:gsub("{(%d)}", function(n) return got[tonumber(n)] or "" end):gsub("\4", "%%"))
end
local piece
local function inner(s, depth) -- numbers and links stand as "\1" and a letter
	local before, text, after = s:match("^([%s:,]*)(.-)(%s*)$") -- ": text" comes after a name in its own colour
	if text == "" or not text:find("%a%a") then return s end
	local marks = {}
	local e = exact[(text:gsub("\1(.)", function(m) marks[#marks + 1] = "\1" .. m; return "\1" end))]
	if e then return before .. fill(e, marks) .. after end
	if depth < 5 then
		for _, f in ipairs(forms) do
			if text:find(f.long, 1, true) then
				local got = { text:match(f.p) }
				if got[1] then
					local same = true
					for i, g in ipairs(got) do
						if #g > 2 then got[i] = inner(g, depth + 1) end
						if #g > 40 and got[i] == g and g:find("%l%l%l[^%.]*%.$") then return s end -- a tip without Swedish: not half of it
						if got[i] ~= g or g:find("\1", 1, true) then same = false end
					end
					-- "Of Coursers and Riders" is a name; "Mining and Skinning" is not.
					if not (f.weak and same) then return before .. fill(f.sv, got) .. after end
				end
			end
		end
	end
	return s
end
function piece(s)
	if not s:find("%a%a") then return s end
	local kept = {}
	local function keep(x) kept[#kept + 1] = x; return "\1" .. string.char(#kept + 64) end
	local t = s:gsub("|c[^|]-|H.-|h.-|h|r", keep):gsub("%d+", function(d) return #kept < 60 and keep(d) or nil end)
	local r = inner(t, 0)
	if M.miss and r == t then M.miss(s) end -- for the test that looks for what is not translated
	return (r:gsub("\1(.)", function(m) return kept[m:byte() - 64] end))
end
function ns.T(s) -- a text as it is to be shown
	if not M.sv or type(s) ~= "string" or issecretvalue and issecretvalue(s) then return s end
	if not exact then load() end
	local had = cache[s]
	if had then return had end
	local links = {}
	local t = s:gsub("|c[^|]-|H.-|h.-|h|r", function(l) links[#links + 1] = l; return "\5" .. string.char(#links + 64) end)
	local out, at = {}, 1
	local function add(p) if p ~= "" then out[#out + 1] = piece((p:gsub("\5(.)", function(m) return links[m:byte() - 64] end))) end end
	while true do
		local a, b, best
		for _, m in ipairs({ "\n", "|c%x%x%x%x%x%x%x%x", "|cn[^:]*:", "|r", "|T.-|t", "|A.-|a" }) do
			local x, y = t:find(m, at)
			if x and (not a or x < a) then a, b = x, y end
		end
		if not a then add(t:sub(at)); break end
		add(t:sub(at, a - 1))
		out[#out + 1] = t:sub(a, b)
		at = b + 1
	end
	local r = table.concat(out)
	if cached > 1500 then cache, cached = {}, 0 end
	cache[s], cached = r, cached + 1
	return r
end
local function format(f) -- what SetFormattedText gets: the game itself fills it in, perhaps with secrets
	if not M.sv then return f end
	if not exact then load() end
	local color, body = f:match("^(|c%x%x%x%x%x%x%x%x)(.-)|r$")
	local sv = raw[body or f]
	return sv and (color and color .. sv .. "|r" or sv) or f
end
local function adopt(o) -- a line or a button that shows what we write in the chosen language
	local set, form = o.SetText, o.SetFormattedText
	if set then
		o.SetText = function(self, s, ...)
			if type(s) ~= "string" or issecretvalue and issecretvalue(s) then shown[self] = nil; return set(self, s, ...) end
			shown[self] = s
			return set(self, ns.T(s), ...)
		end
		M.base = M.base or setmetatable({}, { __mode = "k" })
		M.base[o] = set
	end
	if form then o.SetFormattedText = function(self, f, ...) shown[self] = nil; return form(self, format(f), ...) end end -- what goes in may be secret
	return o
end
function ns.CreateFrame(kind, ...)
	local f = CreateFrame(kind, ...)
	local make = f.CreateFontString
	f.CreateFontString = function(self, ...) return adopt(make(self, ...)) end
	if kind == "Button" or kind == "CheckButton" then adopt(f) end
	return f
end
function ns.print(s, ...) return print(ns.T(s), ...) end
function ns.TipText(tip, s, ...) return tip:SetText(ns.T(s), ...) end
function ns.AddLine(tip, s, ...) return tip:AddLine(ns.T(s), ...) end
function ns.AddTwo(tip, a, b, ...) return tip:AddDoubleLine(ns.T(a), ns.T(b), ...) end
M.speak = M.speak or {}
M.speak[#M.speak + 1] = function()
	cache, cached = {}, 0
	for o, s in pairs(shown) do M.base[o](o, ns.T(s)) end
	for _, n in ipairs({ "DrawText", "Refresh" }) do if type(ns[n]) == "function" then pcall(ns[n]); break end end
end
function M.Speak(sv, quiet) -- for all of them at once
	M.sv = sv and true or false
	if not quiet then LightLang = { sv = M.sv, at = time and time() or 0 }; M.lang = LightLang end
	for _, fn in ipairs(M.speak) do fn() end
end
do -- each of them keeps the choice: the latest counts
	local f = CreateFrame("Frame")
	f:RegisterEvent("ADDON_LOADED")
	f:RegisterEvent("PLAYER_LOGIN")
	f:SetScript("OnEvent", function(_, e)
		if type(LightLang) == "table" and (not M.lang or (LightLang.at or 0) > (M.lang.at or 0)) then
			M.lang = LightLang
			if M.lang.sv ~= (M.sv or false) then M.Speak(M.lang.sv, true) end
		elseif M.lang then LightLang = M.lang end
		if e == "PLAYER_LOGIN" then
			f:UnregisterAllEvents()
			C_Timer.After(3, function() if M.Again then M.Again() end end)
		end
	end)
end
function ns.Language() return M.sv and "Language: Svenska" or "Language: English" end
function ns.SwapLanguage() M.Speak(not M.sv) end
-- The looks of the game's own windows: its metal frame and title bar, and the dark ground of its recipe list. Without it a plain one.
local panels = {}
local function atlas(name) return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) and true or false end
-- The corners of the metal are about 95 high. In a lower window their ends stuck out above and below: there they are cut, each
-- to its share of the height. ("frame" stands 16 above the window and 3 below it: NineSliceLayouts.lua of the game.)
local CORNERS = { TopLeftCorner = true, TopRightCorner = true, BottomLeftCorner = false, BottomRightCorner = false } -- true: at the top
local function trim(p)
	local nine, high = p.skin.NineSlice, p.f:GetHeight()
	if type(high) ~= "number" or high <= 0 then return end
	p.cut = p.cut or {}
	for name, top in pairs(CORNERS) do
		local t = nine[name]
		if type(t) == "table" and t.GetTexCoord and t.SetTexCoord and t.GetHeight then
			local c = p.cut[name]
			if not c then
				c = { h = t:GetHeight(), t:GetTexCoord() }
				p.cut[name] = c
			end
			if type(c.h) == "number" and c.h > 0 and #c == 8 then
				local half = math.floor((high + 19) / 2)
				local h = math.min(c.h, top and half or high + 19 - half)
				local k = h / c.h
				local ulx, uly, llx, lly, urx, ury, lrx, lry = unpack(c, 1, 8)
				if top then lly, lry = uly + (lly - uly) * k, ury + (lry - ury) * k else uly, ury = lly + (uly - lly) * k, lry + (ury - lry) * k end
				t:SetHeight(h)
				t:SetTexCoord(ulx, uly, llx, lly, urx, ury, lrx, lry)
			end
		end
	end
end
local function wear(p)
	local on = ns.db and ns.db.frame ~= false
	if p.on then on = p.on() end
	if on and not p.skin and not p.failed then
		local ok, skin = pcall(CreateFrame, "Frame", nil, p.f, "DefaultPanelTemplate")
		if ok and skin and skin.NineSlice and skin.Bg then
			skin:SetAllPoints()
			skin:EnableMouse(false)
			skin:SetFrameLevel(p.f:GetFrameLevel())
			if atlas("Professions-background-summarylist") then
				skin.Bg:SetHorizTile(false)
				skin.Bg:SetVertTile(false)
				skin.Bg:SetAtlas("Professions-background-summarylist")
				if skin.TopTileStreaks then skin.TopTileStreaks:Hide() end
			end
			p.skin = skin
			pcall(trim, p)
			if skin.HookScript then skin:HookScript("OnSizeChanged", function() pcall(trim, p) end) end
		else p.failed = true end
	end
	if p.skin then p.skin:SetShown(on) end
	p.plain:SetAlpha(on and p.skin and 0 or 1)
end
-- A line of the options that is too long for its window, as some are in Swedish, is written a little smaller instead of over the edge.
local function fit(f)
	local edge = f:GetRight()
	if type(edge) ~= "number" then return end
	local function look(o, depth)
		for _, c in ipairs({ o:GetChildren() }) do
			for _, r in ipairs({ c:GetRegions() }) do
				if r.SetTextScale and r.GetText and r:GetText() then
					r:SetTextScale(1)
					local a, b = r:GetLeft(), r:GetRight()
					if type(a) == "number" and type(b) == "number" and b > edge - 10 and a < edge - 40 then r:SetTextScale(math.max(0.6, (edge - 10 - a) / (b - a))) end
				end
			end
			if depth < 2 then look(c, depth + 1) end
		end
	end
	look(f, 0)
end
-- Pages in a window with a row of buttons above them. -> the pages, and turn(i)
function ns.Tabs(f, names, wide, y)
	local pages, tabs, each = {}, {}, (wide - 26) / #names
	local function turn(i)
		for n = 1, #names do
			pages[n]:SetShown(n == i)
			tabs[n].line:SetShown(n == i)
			tabs[n]:SetAlpha(n == i and 1 or 0.75)
		end
		pcall(fit, f)
	end
	for i, name in ipairs(names) do
		pages[i] = CreateFrame("Frame", nil, f)
		pages[i]:SetAllPoints()
		local b = ns.CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
		b:SetSize(each - 6, 20)
		b:SetPoint("TOPLEFT", 16 + (i - 1) * each, y)
		b:SetText(name)
		b:SetScript("OnClick", function() turn(i) end)
		b.line = b:CreateTexture(nil, "OVERLAY") -- under the open one
		b.line:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 3, -1)
		b.line:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -3, -1)
		b.line:SetHeight(2)
		b.line:SetColorTexture(1, 0.82, 0)
		tabs[i] = b
	end
	turn(1)
	return pages, turn, tabs
end
-- Sounds: the game's own, chosen for each thing that makes one. ns.Ring(key, usual) plays it; ns.Bell puts "Test" and the choice beside its line.
local BELLS = { { "Warning", "RAID_WARNING", 8959 }, { "Ping", "MAP_PING", 3175 }, { "Ready check", "READY_CHECK", 8960 }, { "Whisper", "TELL_MESSAGE", 3081 }, { "Alarm", "ALARM_CLOCK_WARNING_2", 12867 }, { "Chime", "UI_BNET_TOAST", 18019 }, { "Page", "IG_QUEST_LIST_OPEN", 875 } }
local function bell(key, usual) return ns.db and type(ns.db.bells) == "table" and BELLS[ns.db.bells[key]] and ns.db.bells[key] or usual end
function ns.Ring(key, usual)
	local b = BELLS[bell(key, usual)] or BELLS[1]
	if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT[b[2]] or b[3], "Master") end
end
function ns.Bell(parent, key, usual, x, y, short) -- short: no room for the choice; its right edge at x, its middle at y, from the top right of the parent
	local function press(w, at, fn)
		local b = ns.CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
		b:SetSize(w, 18)
		b:SetPoint("RIGHT", parent, "TOPRIGHT", at, y)
		b:SetFrameLevel((tonumber((parent:GetFrameLevel())) or 1) + 6)
		b:SetScript("OnClick", fn)
		return b
	end
	press(44, x, function() ns.Ring(key, usual) end):SetText("Test")
	if short then return end
	local pick
	pick = press(84, x - 46, function()
		if type(ns.db.bells) ~= "table" then ns.db.bells = {} end
		ns.db.bells[key] = bell(key, usual) % #BELLS + 1
		pick:SetText(BELLS[ns.db.bells[key]][1])
		ns.Ring(key, usual)
	end)
	pick:SetText(BELLS[bell(key, usual)][1])
	return pick
end
local sheet
function ns.GameFrame(f, title, close, on) -- on: who says whether, when it is not this addon alone
	if f.SetClampRectInsets then f:SetClampRectInsets(-7, 5, 6, -6) end -- the metal lies outside: it has to stay on the screen too
	local p = { f = f, on = on, plain = f:CreateTexture(nil, "BACKGROUND") }
	p.plain:SetAllPoints()
	p.plain:SetColorTexture(0.04, 0.05, 0.07, 0.92)
	local top = CreateFrame("Frame", nil, f) -- above the metal
	top:SetPoint("TOPLEFT")
	top:SetPoint("TOPRIGHT")
	top:SetHeight(20)
	top:SetFrameLevel(511)
	local t = top:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	t:SetPoint("TOP", 0, -5)
	t:SetText(title)
	local x = CreateFrame("Button", nil, top, "UIPanelCloseButton")
	x:SetFrameLevel(512)
	x:ClearAllPoints()
	x:SetPoint("TOPRIGHT", f, "TOPRIGHT", 1, 0)
	x:SetScript("OnClick", close)
	local called = f.GetName and f:GetName()
	if type(called) == "string" and called:find("Options$") then
		if f.SetToplevel then f:SetToplevel(true) end -- not half under the window of somebody else
		top:SetScript("OnShow", function()
			pcall(fit, f)
			if f.Raise and not (InCombatLockdown and InCombatLockdown()) then f:Raise() end
		end)
	end
	if ns.HELP and f ~= sheet and type(called) == "string" and called:find("Options$") then -- "?" in the corner of the options
		local q = CreateFrame("Button", nil, top, "UIPanelButtonTemplate")
		q:SetFrameLevel(512)
		q:SetSize(22, 18)
		q:SetPoint("TOPLEFT", 6, -2)
		q:SetText("?")
		q:SetScript("OnClick", function() ns.ShowHelp() end)
	end
	panels[#panels + 1] = p
	wear(p)
end
-- A help window for every one of them: ns.HELP = { title, { head }, { mark = "text", "what it means" }, { icon = picture, tex = { .. },
-- "what it means" }, { bar = { r, g, b }, word = "on the bar", "what it means" } }. Opened by a button, never on its own.
local function lay()
	local y = -34
	for _, r in ipairs(sheet.rows) do
		if r.head then y = y - 8; r.text:SetPoint("TOPLEFT", 16, y); y = y - 20
		else
			r.text:SetPoint("TOPLEFT", 128, y)
			if r.sign then r.sign:SetPoint("TOPLEFT", 18, y + (r.up or 0)) end
			local high = ns.readable and ns.readable(r.text:GetStringHeight()) or nil
			y = y - math.max(r.high or 19, (tonumber(high) or 12) + 7)
		end
	end
	sheet:SetHeight(-y + 14)
end
function ns.ShowHelp()
	local H = ns.HELP
	if not H then return end
	if sheet and sheet:IsShown() then return sheet:Hide() end
	if not sheet then
		local CreateFrame = ns.CreateFrame
		sheet = CreateFrame("Frame", addon .. "HelpWindow", UIParent)
		sheet:SetPoint("CENTER")
		sheet:SetWidth(500)
		sheet:SetFrameStrata("DIALOG")
		sheet:SetClampedToScreen(true)
		sheet:EnableMouse(true)
		sheet:SetMovable(true)
		sheet:RegisterForDrag("LeftButton")
		sheet:SetScript("OnDragStart", sheet.StartMoving)
		sheet:SetScript("OnDragStop", sheet.StopMovingOrSizing)
		ns.GameFrame(sheet, H.title, function() sheet:Hide() end)
		sheet.rows = {}
		for i, e in ipairs(H) do
			local r = { head = e.head, text = sheet:CreateFontString(nil, "OVERLAY", e.head and "GameFontNormal" or "GameFontHighlightSmall") }
			r.text:SetJustifyH("LEFT")
			r.text:SetWidth(e.head and 468 or 356)
			r.text:SetText(e.head or e[1])
			if e.icon then
				r.sign, r.up, r.high = sheet:CreateTexture(nil, "ARTWORK"), 4, 26
				r.sign:SetSize((e.wide or 1) * 22, 22)
				r.sign:SetTexture(e.icon)
				if e.tex then r.sign:SetTexCoord(e.tex[1], e.tex[2], e.tex[3], e.tex[4]) end
				if e.color then r.sign:SetVertexColor(e.color[1], e.color[2], e.color[3]) end
			elseif e.bar then
				r.sign, r.up, r.high = sheet:CreateTexture(nil, "ARTWORK"), 2, 24
				r.sign:SetSize(96, 15)
				r.sign:SetColorTexture(e.bar[1], e.bar[2], e.bar[3])
				local w = sheet:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				w:SetPoint("CENTER", r.sign, "CENTER")
				w:SetText(e.word or "")
			elseif e.mark then
				r.sign = sheet:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				r.sign:SetText(e.mark)
			end
			sheet.rows[i] = r
		end
		if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, addon .. "HelpWindow") end
	end
	lay()
	sheet:Show()
	if sheet.Raise then sheet:Raise() end
end
function ns.WearFrames() for _, p in ipairs(panels) do wear(p) end end
function ns.Menu(e)
	e.addon = addon -- the name of its folder
	M.list[#M.list + 1] = e
	table.sort(M.list, function(a, b) return a.order < b.order end)
end
function ns.PlaceButton() M.Place() end
function ns.ShareButton() M.Set("mini", ns.db.mini) end -- after its tick in the options
