-- Combo points as five lights. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.4.0"
function Combolight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
local class = select(2, UnitClass("player"))
if class ~= "ROGUE" and class ~= "DRUID" then return end -- nothing to count: no frame, no event

local DEFAULTS = { bleeds = true, energy = false, number = false, always = false, forms = true, mini = true, frame = true, lock = true, scale = 1 }
local PATH = "Interface\\AddOns\\Combolight\\"
local SIZE, GAP, MAX, ENERGY, CAT = 30, 4, 5, 3, 1
local function readable(v) if issecretvalue and issecretvalue(v) then return nil end return v end

---------------------------------------------------------------- the lights
local bar = CreateFrame("Frame", "CombolightFrame", UIParent)
bar:SetSize(MAX * SIZE + (MAX - 1) * GAP, SIZE)
bar:SetFrameStrata("MEDIUM")
bar:SetClampedToScreen(true)
bar:SetMovable(true)
bar:EnableMouse(false) -- in the middle of the screen: clicks go through, unless it is unlocked to be moved
bar:RegisterForDrag("LeftButton")
bar:Hide()
-- A light is a status bar from one point less to its own: the game fills it or not. So the number need not be known here,
-- and may be one the game keeps to itself in a fight.
local lights = {}
local function light(i, picture, from, to, size, level)
	local b = CreateFrame("StatusBar", nil, bar)
	b:SetSize(size, size)
	b:SetPoint("CENTER", bar, "LEFT", SIZE / 2 + (i - 1) * (SIZE + GAP), 0)
	b:SetFrameLevel(bar:GetFrameLevel() + level)
	b:SetStatusBarTexture(PATH .. picture)
	b:SetMinMaxValues(from, to)
	b:SetValue(from)
	lights[#lights + 1] = b
	return b
end
for i = 1, MAX do
	local s = bar:CreateTexture(nil, "BACKGROUND")
	s:SetSize(SIZE, SIZE)
	s:SetPoint("CENTER", bar, "LEFT", SIZE / 2 + (i - 1) * (SIZE + GAP), 0)
	s:SetTexture(PATH .. "socket")
	light(i, "orb", i - 1, i, SIZE, 1):SetStatusBarColor(1, 0.74, 0.18)
	light(i, "hot", MAX - 1, MAX, SIZE * 1.3, 2) -- over the others, all at once with the fifth
end
local power = CreateFrame("StatusBar", nil, bar)
power:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, -3)
power:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -2, -3)
power:SetHeight(6)
power:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
power:SetStatusBarColor(1, 0.9, 0.25)
local ground = power:CreateTexture(nil, "BACKGROUND")
ground:SetPoint("TOPLEFT", -1, 1)
ground:SetPoint("BOTTOMRIGHT", 1, -1)
ground:SetColorTexture(0.05, 0.04, 0.03, 0.9)
local count = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
count:SetPoint("RIGHT", bar, "LEFT", -8, 0)

local options
local function placing() -- to look at: the options are open, or it is unlocked and nothing is going on
	return options and options:IsShown() or not ns.db.lock and not (UnitAffectingCombat and readable(UnitAffectingCombat("player")) == true)
end
local function call(fn, ...) -- what the game answers, hidden or not; nil when it refuses
	local ok, v = pcall(fn, ...)
	if ok then return v end
end
local function fits() -- a rogue, or a cat
	return class == "ROGUE" or readable(call(GetShapeshiftFormID or tostring)) == CAT
end
local function enemy()
	if not readable(call(UnitExists, "target")) then return false end
	return readable(call(UnitCanAttack, "player", "target")) ~= false and readable(call(UnitIsDead, "target")) ~= true
end
local function fill()
	if not bar:IsShown() then return end
	local v = 3 -- to look at, while it is put in its place
	if not placing() then v = call(GetComboPoints, "player", "target") end
	if type(v) ~= "number" then v = 0 end -- the type of a hidden number is told
	for _, b in ipairs(lights) do b:SetValue(v) end
	if ns.db.number then count:SetText(v) end
	if ns.db.energy then
		local most, now = call(UnitPowerMax, "player", ENERGY), call(UnitPower, "player", ENERGY)
		if type(most) == "number" and type(now) == "number" then power:SetMinMaxValues(0, most); power:SetValue(now) end
	end
end

---------------------------------------------------------------- a druid's mana: enough to change into a bear or a cat (again)?
-- The mana is hidden from addons. But the game itself lays it on a curve of ours, which says 1 or 0, and that goes on to the sign as
-- it is: seen or not seen. So nothing here knows the number.
local MANA, BEAR, DIRE, BEARS, CATS = 0, 5, 8, { 9634, 5487 }, { 768 }
local SPELLS = { 774, 8921 } -- Rejuvenation, Moonfire: a spell between two changes
local hold, low, near, last, curves, watched
if class == "DRUID" then
	hold = CreateFrame("Frame", "CombolightMana", UIParent)
	hold:SetSize(240, 24)
	hold:SetClampedToScreen(true)
	hold:SetMovable(true)
	hold:EnableMouse(false)
	hold:RegisterForDrag("LeftButton")
	hold:SetFrameStrata("MEDIUM")
	hold:Hide()
	local function sign(r, g, b)
		local f = CreateFrame("Frame", nil, hold)
		f:SetAllPoints()
		f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		f.text:SetPoint("CENTER", 14, 0)
		f.text:SetTextColor(r, g, b)
		f.text:SetShadowOffset(1, -1)
		f.icon = f:CreateTexture(nil, "ARTWORK")
		f.icon:SetSize(24, 24)
		f.icon:SetPoint("RIGHT", f.text, "LEFT", -6, 0)
		f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		f:SetAlpha(0)
		return f
	end
	low, near = sign(1, 0.3, 0.25), sign(1, 0.82, 0.2)
end
local function knows(list)
	for _, id in ipairs(list) do if readable(call(IsPlayerSpell or C_SpellBook and C_SpellBook.IsSpellKnown or tostring, id)) == true then return id end end
end
local function cost(spell)
	for _, c in ipairs(spell and C_Spell and call(C_Spell.GetSpellPowerCost, spell) or {}) do
		if readable(c.type) == MANA then return readable(c.cost) end
	end
end
local function steps(...) -- a curve of steps: from, value, from, value
	local c = C_CurveUtil.CreateCurve()
	c:SetType(Enum.LuaCurveType.Step)
	for i = 1, select("#", ...), 2 do c:AddPoint((select(i, ...)), (select(i + 1, ...))) end
	return c
end
local function mana()
	if not (hold and hold:IsShown()) or placing() then return end
	if curves then
		local a, b = call(UnitPowerPercent, "player", MANA, false, curves[1]), call(UnitPowerPercent, "player", MANA, false, curves[2])
		if type(a) == "number" and type(b) == "number" then
			low:SetAlpha(a)
			near:SetAlpha(b)
			return
		end
	end
	local ok, _, short = pcall(C_Spell and C_Spell.IsSpellUsable or tostring, watched) -- without a curve only the last step is known
	low:SetAlpha(ok and readable(short) == true and 1 or 0)
	near:SetAlpha(0)
end
local wounds
local function forms()
	if not hold then return end
	local now = readable(call(GetShapeshiftFormID))
	local bear, cat = knows(BEARS), knows(CATS)
	local spell = (now == BEAR or now == DIRE) and bear or now == CAT and cat or nil
	if spell then last = spell end
	local inside = spell ~= nil
	spell = spell or last or bear or cat
	local fight = readable(call(UnitAffectingCombat, "player")) == true
	local show = ns.db.forms and spell and readable(call(UnitIsDeadOrGhost, "player")) ~= true and (fight or inside and readable(call(IsResting)) ~= true)
	show = placing() and ns.db.forms or show
	hold:SetShown(show and true or false)
	if not show then return end
	if not hold.moving then
		local at = ns.db.manaAt -- a place of its own, or below the lights
		hold:ClearAllPoints()
		hold:SetScale(ns.db.scale)
		if at then hold:SetPoint("CENTER", UIParent, "CENTER", at[1] / ns.db.scale, at[2] / ns.db.scale)
		else hold:SetPoint("TOP", bar, "BOTTOM", 0, ns.db.energy and -16 or -8) end
	end
	watched = spell or 5487
	local name = call(C_Spell and C_Spell.GetSpellName or tostring, watched)
	local icon = call(C_Spell and C_Spell.GetSpellTexture or tostring, watched)
	low.icon:SetTexture(icon)
	near.icon:SetTexture(icon)
	if inside or placing() then low.text:SetText("No mana to change back") else low.text:SetFormattedText("No mana for %s", name) end
	if inside then near.text:SetText("Mana to change back, but for no spell") else near.text:SetFormattedText("Last mana for %s: change now", name) end
	curves = nil
	local price, most = cost(spell), readable(call(UnitPowerMax, "player", MANA))
	if type(price) == "number" and type(most) == "number" and most > 0 and price > 0 and price < most and C_CurveUtil and Enum and Enum.LuaCurveType then
		local more = 0
		for _, id in ipairs(SPELLS) do more = math.max(more, cost(call(C_Spell.GetSpellName, id)) or 0) end -- by its name: the rank that is used
		if more == 0 then more = most * 0.1 end
		local a, b = price / most, math.min(1, (price + more) / most)
		local ok, x, y = pcall(function() return steps(0, 1, a, 0), steps(0, 0, a, 1, b, 0) end)
		if ok then curves = { x, y } end
	end
	if placing() then low:SetAlpha(1); near:SetAlpha(0) end
	mana()
end
function ns.Refresh(lights) -- lights: only them, as when the target changes
	if not ns.db then return end
	if lights ~= true then forms() end
	bar:SetShown(placing() or not ns.db.lock or fits() and (ns.db.always or enemy()) or false)
	power:SetShown(ns.db.energy)
	count:SetShown(ns.db.number)
	fill()
	if wounds then wounds() end
end
function ns.Place(reset)
	if reset then ns.db.at, ns.db.manaAt = nil, nil end
	bar:SetScale(ns.db.scale)
	bar:ClearAllPoints()
	local at = ns.db.at
	if at then bar:SetPoint("CENTER", UIParent, "CENTER", at[1] / ns.db.scale, at[2] / ns.db.scale)
	else bar:SetPoint("CENTER", UIParent, "CENTER", 0, -150 / ns.db.scale) end
end
for key, w in pairs({ at = bar, manaAt = hold }) do
	w:SetScript("OnDragStart", function(self) self.moving = true; self:StartMoving() end)
	w:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		self.moving = nil
		local x, y = self:GetCenter()
		local mx, my = UIParent:GetCenter()
		if x and mx then ns.db[key] = { x * ns.db.scale - mx, y * ns.db.scale - my } end -- its middle stays where it is when the size changes
		ns.Place()
		ns.Refresh()
	end)
end
function ns.Lock() -- locked, clicks go through to the game
	bar:EnableMouse(not ns.db.lock)
	if hold then hold:EnableMouse(not ns.db.lock) end
end

---------------------------------------------------------------- a cat's bleeds: a picture above the lights when one is missing or nearly over
-- In a fight the game hides what lies on the enemy. So the time is counted from the own claw; where the game does tell, that counts.
if class == "DRUID" then
	local WARN = 2.5 -- seconds before the end
	local RAKE, RIP = { id = 1822, ids = { 1822, 1823, 1824, 9904 }, usual = 9 }, { id = 1079, ids = { 1079, 9492, 9493, 9752, 9894, 9896 }, usual = 12 }
	local over = {} -- enemy -> spell -> when it ends
	local BLOODLESS = { Elemental = true, Mechanical = true }
	local ticker
	local function picture(make, x)
		local b = make()
		b:SetSize(28, 28)
		b:SetPoint("BOTTOM", bar, "TOP", x, 8)
		b:Hide()
		return b
	end
	RAKE.box = picture(function() return CreateFrame("Frame", "CombolightRake", UIParent) end, -18)
	RAKE.icon = RAKE.box:CreateTexture(nil, "ARTWORK")
	RAKE.icon:SetAllPoints()
	RAKE.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	RAKE.left = RAKE.box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	RAKE.left:SetPoint("CENTER")
	-- Rip only with five points, and that number is hidden: a status bar from four to five with the picture as its filling shows itself.
	RIP.box = picture(function() return CreateFrame("StatusBar", "CombolightRip", UIParent) end, 18)
	RIP.box:SetMinMaxValues(MAX - 1, MAX)
	for _, s in ipairs({ RAKE, RIP }) do s.box:SetFrameStrata("MEDIUM"); s.box:EnableMouse(false) end
	local function who() return readable(call(UnitGUID, "target")) or "?" end
	local function nameOf(s)
		s.name = s.name or C_Spell and readable(call(C_Spell.GetSpellName, s.id)) or nil
		return s.name
	end
	local function length(id, s)
		local text = readable(call(C_Spell and C_Spell.GetSpellDescription or tostring, id))
		return tonumber(type(text) == "string" and text:match("over (%d+) sec")) or s.usual
	end
	local function rest(s) -- how long it still bleeds
		local a = C_UnitAuras and nameOf(s) and call(C_UnitAuras.GetAuraDataBySpellName, "target", s.name, "HARMFUL|PLAYER")
		local e = type(a) == "table" and readable(a.expirationTime)
		local t = over[who()]
		if type(e) == "number" and e > 0 then return e - GetTime() end
		return (t and t[s.id] or 0) - GetTime()
	end
	local function show(s, on)
		if on and not s.art then
			s.art = call(C_Spell and C_Spell.GetSpellTexture or tostring, s.id)
			if s.icon then s.icon:SetTexture(s.art) else s.box:SetStatusBarTexture(s.art or "Interface\\Icons\\Ability_GhoulFrenzy") end
		end
		s.box:SetShown(on)
	end
	function wounds()
		local test = placing() and ns.db.bleeds
		local fight = ns.db.bleeds and readable(call(UnitAffectingCombat, "player")) == true and fits() and enemy() and not BLOODLESS[readable(call(UnitCreatureType, "target")) or ""]
		for _, s in ipairs({ RAKE, RIP }) do
			local left = fight and knows(s.ids) and rest(s) or 99
			show(s, test or fight and left <= WARN or false)
			if s.box:IsShown() then
				s.box:SetScale(ns.db.scale)
				if s.left then s.left:SetText(not test and left > 0 and ("%d"):format(math.ceil(left)) or "") end
				if s == RIP then
					local v = test and MAX or call(GetComboPoints, "player", "target")
					s.box:SetValue(type(v) == "number" and v or 0)
				end
			end
		end
		if fight and not ticker then ticker = C_Timer.NewTicker(0.25, function() wounds() end)
		elseif not fight and ticker then ticker:Cancel(); ticker = nil end
	end
	local g = CreateFrame("Frame")
	pcall(g.RegisterUnitEvent, g, "UNIT_SPELLCAST_SUCCEEDED", "player")
	g:RegisterEvent("PLAYER_TARGET_CHANGED")
	g:RegisterEvent("PLAYER_REGEN_ENABLED")
	g:SetScript("OnEvent", function(_, e, _, _, id)
		if not ns.db then return end
		if e == "PLAYER_REGEN_ENABLED" then over = {}
		elseif e == "PLAYER_TARGET_CHANGED" then over["?"] = nil -- who it is isn't told: then it counts as somebody new
		else
			id = readable(id)
			local name = id and readable(call(C_Spell and C_Spell.GetSpellName or tostring, id))
			for _, s in ipairs({ RAKE, RIP }) do
				if name and name == nameOf(s) then
					local t = over[who()] or {}
					over[who()] = t
					t[s.id] = GetTime() + length(id, s)
				end
			end
		end
		wounds()
	end)
end
---------------------------------------------------------------- the options
local LIST = { { "lock", "Lock it in place" }, { "energy", "Energy bar below" }, { "number", "Show the number too" }, { "always", "Show without an enemy too" }, { "forms", "Warn when mana is too low to change form" }, { "mini", "Menu button by the minimap" },
	{ "bleeds", "Remind me of Rake, and of Rip at five points" }, { "frame", "Frame like the game's own windows" } }
if class ~= "DRUID" then for i = #LIST, 1, -1 do if LIST[i][1] == "forms" or LIST[i][1] == "bleeds" then table.remove(LIST, i) end end end
local function make()
	options = CreateFrame("Frame", "CombolightOptions", UIParent)
	options:SetSize(350, 84 + #LIST * 26 + 34)
	options:SetPoint("CENTER", 0, 140)
	options:SetFrameStrata("DIALOG")
	options:SetClampedToScreen(true)
	options:SetMovable(true)
	options:EnableMouse(true)
	options:RegisterForDrag("LeftButton")
	options:SetScript("OnDragStart", options.StartMoving)
	options:SetScript("OnDragStop", options.StopMovingOrSizing)
	options:Hide()
	ns.GameFrame(options, "Combolight", function() options:Hide() end)
	local t = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	t:SetPoint("TOPLEFT", 16, -34)
	t:SetWidth(318)
	t:SetJustifyH("LEFT")
	t:SetText(class == "DRUID" and "To move the lights or the mana warning: take away the lock, drag them, and lock again." or "To move the lights: take away the lock, drag them, and lock again.")
	for i, o in ipairs(LIST) do
		local c = CreateFrame("CheckButton", nil, options, "UICheckButtonTemplate")
		c:SetSize(24, 24)
		c:SetPoint("TOPLEFT", 12, -46 - i * 26)
		c:SetChecked(ns.db[o[1]])
		c:SetScript("OnClick", function(self)
			ns.db[o[1]] = self:GetChecked() and true or false
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() elseif o[1] == "lock" then ns.Lock() end
			ns.Refresh()
		end)
		local s = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		s:SetPoint("LEFT", c, "RIGHT", 4, 0)
		s:SetText(o[2])
	end
	local size = options:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	size:SetPoint("BOTTOMLEFT", 78, 18)
	local function set(d)
		ns.db.scale = math.max(0.5, math.min(3, math.floor((ns.db.scale + d) * 10 + 0.5) / 10))
		size:SetText(("Size %d%%"):format(ns.db.scale * 100 + 0.5))
		ns.Place()
	end
	local function press(str, w, x, fn)
		local b = CreateFrame("Button", nil, options, "UIPanelButtonTemplate")
		b:SetSize(w, 20)
		b:SetPoint("BOTTOMLEFT", x, 14)
		b:SetText(str)
		b:SetScript("OnClick", fn)
	end
	press("-", 26, 14, function() set(-0.1) end)
	press("+", 26, 44, function() set(0.1) end)
	press("Reset position", 110, 222, function() ns.Place(true); ns.Refresh() end)
	set(0)
	local function turn() ns.Refresh() end
	options:SetScript("OnShow", turn)
	options:SetScript("OnHide", turn)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "CombolightOptions") end
end
function ns.ToggleOptions()
	if not ns.db then return end
	if not options then make() end
	options:SetShown(not options:IsShown())
end

---------------------------------------------------------------- when to look
local f = CreateFrame("Frame")
local waiting, dirty = false, false
local function tick()
	waiting = false
	if dirty then dirty = false; mana() end
	fill()
end
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, e, _, kind)
	if e == "PLAYER_LOGIN" then
		CombolightDB = CombolightDB or {}
		ns.db = CombolightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		ns.Place()
		ns.Lock()
		ns.PlaceButton()
		for _, n in ipairs({ "PLAYER_TARGET_CHANGED", "COMBO_TARGET_CHANGED", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "PLAYER_UPDATE_RESTING", "PLAYER_DEAD" }) do pcall(f.RegisterEvent, f, n) end
		for _, n in ipairs({ "UNIT_POWER_FREQUENT", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER" }) do pcall(f.RegisterUnitEvent, f, n, "player") end
		pcall(f.RegisterUnitEvent, f, "UNIT_FACTION", "target") -- a duel begins, or a friend turns
		return ns.Refresh()
	end
	if e == "UNIT_POWER_FREQUENT" or e == "UNIT_POWER_UPDATE" then
		-- Energy ticks with every picture on the screen: looked at ten times a second at most. Points at once. Mana only when it is mana.
		kind = readable(kind)
		if kind == "COMBO_POINTS" then return fill() end
		if kind == nil then mana(); return fill() end
		if kind ~= "MANA" and not bar:IsShown() or kind == "MANA" and not hold then return end
		if kind == "MANA" then dirty = true end
		if not waiting then waiting = true; C_Timer.After(0.1, tick) end
		return
	end
	ns.Refresh(e == "PLAYER_TARGET_CHANGED" or e == "COMBO_TARGET_CHANGED")
end)
if not ns.Pad then
	SLASH_COMBOLIGHT1 = "/combolight"
	SlashCmdList.COMBOLIGHT = function() ns.ToggleOptions() end
end
ns.Menu({ name = "Combolight", order = 6, db = function() return ns.db end, { "Options", function() ns.ToggleOptions() end } })
