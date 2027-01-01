-- One button by the minimap for Pathlight, Professionlight, Lootlight, Talentlight and Encounterlight together.
-- Each of them carries this file; the first one loaded makes the button, the others add their line to its menu.
local addon, ns = ...
local VERSION = 5
local M = LightMenu
if type(M) ~= "table" or (M.version or 0) < VERSION then
	M = type(M) == "table" and M or { list = {} }
	M.version = VERSION
	LightMenu = M
	local W, ROW = 330, 26
	local CreateFrame = function(...) return ns.CreateFrame(...) end
	local button, menu
	local rows = {}

	-- The place and whether it shows are kept by every one of them, so that any may be removed.
	local function each(fn) for _, e in ipairs(M.list) do local db = e.db(); if db then fn(db) end end end
	local function kept(key) local v; each(function(db) if v == nil then v = db[key] end end) return v end
	function M.Set(key, value) each(function(db) db[key] = value end); M.Place() end

	local function fill()
		local n = 0
		for _, e in ipairs(M.list) do
			if e.db() then
				n = n + 1
				local r = rows[n]
				if not r then
					r = { name = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlight") }
					r.name:SetPoint("TOPLEFT", 12, -34 - (n - 1) * ROW)
					for i = 1, 3 do
						local b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
						b:SetSize(66, 20)
						b:SetPoint("TOPLEFT", 116 + (i - 1) * 69, -31 - (n - 1) * ROW)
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
		menu:SetHeight(72 + n * ROW)
	end
	function M.Toggle()
		if not menu then
			menu = CreateFrame("Frame", "LightMenuFrame", UIParent)
			menu:SetWidth(W)
			menu:SetFrameStrata("DIALOG")
			menu:SetClampedToScreen(true)
			menu:EnableMouse(true)
			menu:Hide()
			local bg = menu:CreateTexture(nil, "BACKGROUND")
			bg:SetAllPoints()
			bg:SetColorTexture(0.04, 0.05, 0.07, 0.96)
			local t = menu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			t:SetPoint("TOPLEFT", 12, -10)
			t:SetText("Light addons")
			local x = CreateFrame("Button", nil, menu, "UIPanelCloseButton")
			x:SetSize(22, 22)
			x:SetPoint("TOPRIGHT", -3, -4)
			x:SetScript("OnClick", function() menu:Hide() end)
			local l = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
			l:SetPoint("BOTTOMLEFT", 12, 13)
			l:SetText("Language")
			menu.lang = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
			menu.lang:SetSize(90, 20)
			menu.lang:SetPoint("BOTTOMLEFT", 116, 9)
			menu.lang:SetScript("OnClick", function() M.Speak(not M.sv); fill() end)
			local again = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate") -- the same as /reload
			again:SetSize(90, 20)
			again:SetPoint("BOTTOMRIGHT", -12, 9)
			again:SetText("Reload")
			again:SetScript("OnClick", function() if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end end)
			again:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
				ns.TipText(GameTooltip, "Reload")
				ns.AddLine(GameTooltip, "Loads all addons again, the same as /reload. Press it after the updater has run.\nThe screen is gone for a few seconds. You stay in the game and nothing is lost.", 1, 1, 1, true)
				GameTooltip:Show()
			end)
			again:SetScript("OnLeave", function() GameTooltip:Hide() end)
			-- A click anywhere else closes it. It listens only while it is open.
			menu:SetScript("OnShow", function() pcall(menu.RegisterEvent, menu, "GLOBAL_MOUSE_DOWN") end)
			menu:SetScript("OnHide", function() menu:UnregisterAllEvents() end)
			menu:SetScript("OnEvent", function() if not menu:IsMouseOver() and not (button and button:IsMouseOver()) then menu:Hide() end end)
		end
		if menu:IsShown() then return menu:Hide() end
		fill()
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
		if e == "PLAYER_LOGIN" then f:UnregisterAllEvents() end
	end)
end
function ns.Language() return M.sv and "Language: Svenska" or "Language: English" end
function ns.SwapLanguage() M.Speak(not M.sv) end
-- The looks of the game's own windows: its metal frame and title bar, and the dark ground of its recipe list. Without it a plain one.
local panels = {}
local function atlas(name) return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) and true or false end
local function wear(p)
	local on = ns.db and ns.db.frame ~= false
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
		else p.failed = true end
	end
	if p.skin then p.skin:SetShown(on) end
	p.plain:SetAlpha(on and p.skin and 0 or 1)
end
function ns.GameFrame(f, title, close)
	local p = { f = f, plain = f:CreateTexture(nil, "BACKGROUND") }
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
	panels[#panels + 1] = p
	wear(p)
end
function ns.WearFrames() for _, p in ipairs(panels) do wear(p) end end
function ns.Menu(e)
	M.list[#M.list + 1] = e
	table.sort(M.list, function(a, b) return a.order < b.order end)
end
function ns.PlaceButton() M.Place() end
function ns.ShareButton() M.Set("mini", ns.db.mini) end -- after its tick in the options
