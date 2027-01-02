-- Combo points as five lights. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.5.2"
function Combolight_OnCompartment() if ns.ToggleOptions then ns.ToggleOptions() end end -- the game's own addon list by the minimap
local class = select(2, UnitClass("player"))
if class ~= "ROGUE" and class ~= "DRUID" then return end -- nothing to count: no frame, no event

local DEFAULTS = { bleeds = true, bleedBars = true, bleedSound = false, stay = true, energy = false, energyTop = true, number = false, always = false, forms = true, mini = true, frame = true, lock = true, scale = 1 }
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
local wounds, stay
local function below() return class == "DRUID" and ns.db.bleedBars and 28 or 0 end -- the room of the two bars for the bleeds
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
		else hold:SetPoint("TOP", bar, "BOTTOM", 0, (ns.db.energy and -16 or -8) - below()) end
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
	power:ClearAllPoints()
	local under = ns.db.energyTop and 0 or below() -- right below the lights, or below the bleeds
	power:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, -3 - under)
	power:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -2, -3 - under)
	if ns.PlaceBleeds then ns.PlaceBleeds(ns.db.energy and ns.db.energyTop and 9 or 0) end
	power:SetShown(ns.db.energy)
	count:SetShown(ns.db.number)
	fill()
	if wounds then wounds() end
	stay()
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

---------------------------------------------------------------- a cat's bleeds: a bar while one runs, and a reminder when it is time
-- In a fight the game hides what lies on the enemy. So the time is counted from the own claw; where the game does tell, that counts.
if class == "DRUID" then
	local WARN = 3 -- seconds before the end
	local RAKE = { id = 1822, ids = { 1822, 1823, 1824, 9904 }, usual = 9, key = "Rake", x = -44, color = { 0.85, 0.35, 0.19 } }
	local RIP = { id = 1079, ids = { 1079, 9492, 9493, 9752, 9894, 9896 }, usual = 12, key = "Rip", x = 44, color = { 0.72, 0.22, 0.42 } }
	local BITE = { 22568, 22827, 22828, 22829, 31018 } -- Ferocious Bite
	local over = {} -- enemy -> spell -> when it ends
	local BLOODLESS = { Elemental = true, Mechanical = true }
	local ticker
	local function pulse(f) -- slow and soft
		local ok, g = pcall(f.CreateAnimationGroup, f)
		if not ok or type(g) ~= "table" then return end
		pcall(function()
			g:SetLooping("BOUNCE")
			local a = g:CreateAnimation("Alpha")
			a:SetFromAlpha(1)
			a:SetToAlpha(0.45)
			a:SetDuration(0.5)
			a:SetSmoothing("IN_OUT")
		end)
		f.beat = g
	end
	local function beat(f, on)
		if not f.beat or f.beating == on then return end
		f.beating = on
		if on then f.beat:Play() else f.beat:Stop() end
	end
	-- The bars: only while the bleed is on the enemy.
	for i, s in ipairs({ RAKE, RIP }) do
		local b = CreateFrame("StatusBar", "Combolight" .. s.key .. "Bar", bar)
		b:SetHeight(12)
		b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
		local back = b:CreateTexture(nil, "BACKGROUND")
		back:SetPoint("TOPLEFT", -1, 1)
		back:SetPoint("BOTTOMRIGHT", 1, -1)
		back:SetColorTexture(0.05, 0.04, 0.03, 0.9)
		b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		b.name:SetPoint("LEFT", 4, 0)
		b.left = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		b.left:SetPoint("RIGHT", -4, 0)
		b:Hide()
		pulse(b)
		s.bar = b
	end
	function ns.PlaceBleeds(lower)
		for i, s in ipairs({ RAKE, RIP }) do
			s.bar:ClearAllPoints()
			s.bar:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, 9 - i * 14 - lower)
			s.bar:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", -2, 9 - i * 14 - lower)
		end
	end
	ns.PlaceBleeds(0)
	-- The boxes above the lights: what to press now, with a word above.
	local function box(name, parent, picture, points)
		local f = CreateFrame("Frame", name, parent)
		f:SetSize(32, 32)
		f:SetFrameStrata("MEDIUM")
		f:EnableMouse(false)
		if points then -- a status bar from four to five points with the picture as its filling shows itself: that number is hidden
			f.art = CreateFrame("StatusBar", nil, f)
			f.art:SetAllPoints()
			f.art:SetMinMaxValues(MAX - 1, MAX)
		else
			f.art = f:CreateTexture(nil, "ARTWORK")
			f.art:SetAllPoints()
			f.art:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		end
		if points then -- the word too, as a picture (words.py): the same trick
			f.says = CreateFrame("StatusBar", nil, f)
			f.says:SetSize(128, 16)
			f.says:SetPoint("BOTTOM", f, "TOP", 0, 3)
			f.says:SetMinMaxValues(MAX - 1, MAX)
		else
			f.word = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			f.word:SetPoint("BOTTOM", f, "TOP", 0, 3)
			f.word:SetShadowOffset(1, -1)
		end
		f.picture = picture
		return f
	end
	for _, s in ipairs({ RAKE, RIP }) do
		s.box = CreateFrame("Frame", "Combolight" .. s.key, UIParent)
		s.box:SetSize(32, 32)
		s.box:SetPoint("BOTTOM", bar, "TOP", s.x, 8)
		s.box:Hide()
		pulse(s.box)
	end
	RAKE.main = box("CombolightRakeNow", RAKE.box, RAKE.id)
	RIP.main = box("CombolightRipNow", RIP.box, RIP.id, true)
	RIP.bite = box("CombolightBite", RIP.box, BITE[1], true) -- in the place of Rip when the enemy won't live long enough for it
	for _, f in ipairs({ RAKE.main, RIP.main, RIP.bite }) do f:SetPoint("CENTER") end

	local function who() return readable(call(UnitGUID, "target")) or "?" end
	local function spellName(id) return C_Spell and readable(call(C_Spell.GetSpellName, id)) or nil end
	local function has(ids) -- also a rank with a number we don't know: the game answers for the name
		if knows(ids) then return true end
		local name = spellName(ids[1])
		local i = name and C_Spell.GetSpellInfo and call(C_Spell.GetSpellInfo, name)
		local id = type(i) == "table" and readable(i.spellID)
		return id and knows({ id }) and true or false
	end
	local function nameOf(s)
		s.name = s.name or spellName(s.id)
		return s.name
	end
	local function length(id, s)
		local text = readable(call(C_Spell and C_Spell.GetSpellDescription or tostring, id))
		return tonumber(type(text) == "string" and text:match("over (%d+) sec")) or s.usual
	end
	local function rest(s) -- how long it still bleeds, and of how long
		local a = C_UnitAuras and nameOf(s) and call(C_UnitAuras.GetAuraDataBySpellName, "target", s.name, "HARMFUL|PLAYER")
		local e = type(a) == "table" and readable(a.expirationTime)
		local t = over[who()]
		if type(e) == "number" and e > 0 then return e - GetTime(), readable(a.duration) or s.usual end
		t = t and t[s.id]
		return (t and t[1] or 0) - GetTime(), t and t[2] or s.usual
	end
	-- How much of its health an enemy must have for a bleed to be worth it. The health is hidden: the game lays it on our curve, and
	-- what comes out (1 or 0) goes straight into how much one sees of the box.
	local function worth(half)
		local kind, level = readable(call(UnitClassification, "target")), readable(call(UnitLevel, "target"))
		local part = (kind == "worldboss" or level == -1) and 0.08 or (kind == "elite" or kind == "rareelite") and 0.2 or 0.35
		return half and part / 2 or part
	end
	local stairs = {}
	local function health(part, below)
		if not (C_CurveUtil and Enum and Enum.LuaCurveType and UnitHealthPercent) then return below and 0 or 1 end
		local key = (below and "b" or "a") .. part
		if stairs[key] == nil then
			local ok, c = pcall(steps, 0, below and 1 or 0, part, below and 0 or 1)
			stairs[key] = ok and c or false
		end
		local v = stairs[key] and call(UnitHealthPercent, "target", true, stairs[key])
		if type(v) ~= "number" then return below and 0 or 1 end
		return v
	end
	local function paint(f, word, id)
		if not f.painted then
			f.painted = call(C_Spell and C_Spell.GetSpellTexture or tostring, f.picture) or "Interface\\Icons\\Ability_GhoulFrenzy"
			if f.art.SetStatusBarTexture then f.art:SetStatusBarTexture(f.painted) else f.art:SetTexture(f.painted) end
		end
		if f.word then f.word:SetText(word)
		elseif f.said ~= word then f.said = word; f.says:SetStatusBarTexture(PATH .. "word-" .. word) end
	end
	local function ping() if ns.db.bleedSound then ns.Ring("bleedSound", 2) end end
	function wounds()
		local test = placing()
		local cat = readable(call(UnitAffectingCombat, "player")) == true and fits() and enemy()
		local fight = (ns.db.bleeds or ns.db.bleedBars) and cat and not BLOODLESS[readable(call(UnitCreatureType, "target")) or ""]
		local points = test and MAX or call(GetComboPoints, "player", "target")
		if type(points) ~= "number" then points = 0 end
		for _, s in ipairs({ RAKE, RIP }) do
			local can = fight and has(s.ids)
			local left, whole = 0, s.usual
			if can then left, whole = rest(s) end
			if test then left, whole = s == RAKE and 2 or 8, s.usual end
			local runs = ns.db.bleedBars and (can or test) and left > 0 or false
			s.bar:SetShown(runs)
			if runs then
				local soon = left <= WARN
				s.bar:SetMinMaxValues(0, whole)
				s.bar:SetValue(left)
				if soon then s.bar:SetStatusBarColor(1, 0.2, 0.16) else s.bar:SetStatusBarColor(s.color[1], s.color[2], s.color[3]) end
				s.bar.name:SetText(nameOf(s) or s.key)
				s.bar.left:SetText(("%d"):format(math.floor(left)))
				beat(s.bar, soon)
			else beat(s.bar, false) end
			local now = ns.db.bleeds and (test or can and left <= WARN) or false
			s.box:SetShown(now)
			beat(s.box, now)
			if now then
				s.box:SetScale(ns.db.scale)
				local swedish = ns.T and ns.T("Apply %s") ~= "Apply %s" and "-sv" or ""
				paint(s.main, s == RIP and (left > 0 and "refresh" or "apply") .. swedish or (left > 0 and "Refresh %s" or "Apply %s"):format(nameOf(s) or s.key))
				s.main:SetAlpha(test and 1 or health(worth(s == RAKE)))
				if s == RIP then
					s.main.art:SetValue(points)
					s.main.says:SetValue(points)
					local bite = not test and has(BITE)
					s.bite:SetShown(bite and true or false)
					if bite then
						paint(s.bite, "bite")
						s.bite:SetAlpha(health(worth(), true))
						s.bite.art:SetValue(points)
						s.bite.says:SetValue(points)
					end
				end
			end
			-- One sound when it is time. For Rip only where the game tells the points.
			local due = now and not test and (s == RAKE or readable(points) == MAX) or false
			if due and not s.due then ping() end
			s.due = due
		end
		if fight and not ticker then ticker = C_Timer.NewTicker(0.1, function() wounds() end)
		elseif not fight and ticker then ticker:Cancel(); ticker = nil end
	end
	-- A miss: the game tells what happens to the target, a hit or a miss, at the same moment as the claw. Only a miss and no hit: then
	-- nothing bleeds. In doubt it counts as a hit.
	local MISS, seen = { MISS = true, DODGE = true, PARRY = true, IMMUNE = true, EVADE = true, DEFLECT = true, REFLECT = true }, {}
	local function claw(s, id)
		local t, name, at = over[who()] or {}, who(), GetTime()
		over[name] = t
		local before, mine = t[s.id], { at + length(id, s), length(id, s) }
		t[s.id] = mine
		C_Timer.After(0.25, function()
			local hit, miss = false, false
			for _, e in ipairs(seen) do
				if math.abs(e[1] - at) <= 0.2 then if MISS[e[2]] then miss = true else hit = true end end
			end
			if miss and not hit and t[s.id] == mine then t[s.id] = before; wounds() end
		end)
	end
	local g = CreateFrame("Frame")
	pcall(g.RegisterUnitEvent, g, "UNIT_SPELLCAST_SUCCEEDED", "player")
	pcall(g.RegisterUnitEvent, g, "UNIT_COMBAT", "target")
	g:RegisterEvent("PLAYER_TARGET_CHANGED")
	g:RegisterEvent("PLAYER_REGEN_ENABLED")
	g:SetScript("OnEvent", function(_, e, _, what, id)
		if not ns.db then return end
		if e == "UNIT_COMBAT" then
			if not ticker then return end
			what = readable(what)
			if type(what) == "string" and what ~= "HEAL" then
				table.insert(seen, 1, { GetTime(), what })
				seen[9] = nil
			end
			return
		end
		if e == "PLAYER_REGEN_ENABLED" then over, seen = {}, {}
		elseif e == "PLAYER_TARGET_CHANGED" then over["?"], seen = nil, {} -- who it is isn't told: then it counts as somebody new
		else
			id = readable(id)
			local name = id and spellName(id)
			for _, s in ipairs({ RAKE, RIP }) do if name and name == nameOf(s) then claw(s, id) end end
		end
		wounds()
	end)
end
---------------------------------------------------------------- staying in form
-- Another spell takes a druid out of the form, and without mana there is no way back in a fight. The game has a setting for that
-- (autoUnshift). It is off only while three things are true: a fight, a form, and too little mana for that form. The form's own button
-- still works. What the setting was before is put back at once, and after a crash at the next login.
local function unshift(v)
	local C = C_CVar or {}
	if v then pcall(C.SetCVar or SetCVar, "autoUnshift", v) end
	return readable(call(C.GetCVar or GetCVar or tostring, "autoUnshift"))
end
function stay(off)
	if class ~= "DRUID" or not ns.db then return end
	local keep = false
	if not off and ns.db.stay and readable(call(UnitAffectingCombat, "player")) == true then
		local now = readable(call(GetShapeshiftFormID))
		local form = (now == BEAR or now == DIRE) and knows(BEARS) or now == CAT and knows(CATS)
		if form then
			local ok, _, short = pcall(C_Spell and C_Spell.IsSpellUsable or tostring, form)
			keep = ok and readable(short) == true
		end
	end
	if keep and not ns.db.unshift then
		local was = unshift()
		if was ~= "1" then return end -- off already by his own choice, or the game doesn't have it
		if unshift("0") == "0" then ns.db.unshift = was end
	elseif not keep and ns.db.unshift then
		if unshift(ns.db.unshift) == ns.db.unshift then ns.db.unshift = nil end
	end
end
local ICON = "Interface\\Icons\\"
ns.HELP = { title = "Combolight help",
	{ head = "The lights" },
	{ icon = PATH .. "orb", color = { 1, 0.74, 0.18 }, "One light for each combo point on your target" },
	{ icon = PATH .. "hot", "All five burn: time for a finisher" },
}
if class == "DRUID" then
	for _, e in ipairs({
		{ head = "Your bleeds as a cat" },
		{ bar = { 0.85, 0.35, 0.19 }, word = "Rake  7", "Rake is on the enemy, for 7 more seconds. No bar: no bleed" },
		{ bar = { 1, 0.2, 0.16 }, word = "Rake  2", "Red and pulsing: nearly over" },
		{ icon = ICON .. "Ability_Druid_Disembowel", "A pulsing picture above the lights: use that now. Rip only shows at five points" },
		{ icon = ICON .. "Ability_Druid_FerociousBite", "Ferocious Bite instead of Rip: the enemy will die before Rip is done" },
		{ head = "Mana and forms" },
		{ mark = "|cffffd133Last mana|r", "Just enough mana to change into the bear or the cat" },
		{ mark = "|cffff4d40No mana|r", "You can't change back. Other spells don't take you out of the form then. The form's own button still does" },
	}) do table.insert(ns.HELP, e) end
end
---------------------------------------------------------------- the options
local LIST = { { "lock", "Lock it in place" }, { "energy", "Energy bar" }, { "energyTop", "Energy above the bleeds" }, { "number", "Show the number too" }, { "always", "Show without an enemy too" }, { "forms", "Warn when mana is too low to change form" }, { "mini", "Menu button by the minimap" },
	{ "stay", "Keep me in form when mana is out" }, { "bleedBars", "Bars for Rake and Rip while they bleed" }, { "bleeds", "Remind me of Rake, and of Rip at five points" }, { "bleedSound", "With a sound" }, { "frame", "Frame like the game's own windows" } }
if class ~= "DRUID" then for i = #LIST, 1, -1 do if LIST[i][1] == "forms" or LIST[i][1] == "stay" or LIST[i][1] == "energyTop" or LIST[i][1]:find("^bleed") then table.remove(LIST, i) end end end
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
		if o[1] == "bleedSound" then ns.Bell(options, "bleedSound", 2, -14, -58 - i * 26) end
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
	if dirty then dirty = false; mana(); stay() end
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
		for _, n in ipairs({ "PLAYER_TARGET_CHANGED", "COMBO_TARGET_CHANGED", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "PLAYER_UPDATE_RESTING", "PLAYER_DEAD", "PLAYER_LOGOUT" }) do pcall(f.RegisterEvent, f, n) end
		for _, n in ipairs({ "UNIT_POWER_FREQUENT", "UNIT_POWER_UPDATE", "UNIT_MAXPOWER" }) do pcall(f.RegisterUnitEvent, f, n, "player") end
		pcall(f.RegisterUnitEvent, f, "UNIT_FACTION", "target") -- a duel begins, or a friend turns
		return ns.Refresh()
	end
	if e == "PLAYER_LOGOUT" then return stay(true) end -- the game keeps the setting: never leave it changed
	if e == "UNIT_POWER_FREQUENT" or e == "UNIT_POWER_UPDATE" then
		-- Energy ticks with every picture on the screen: looked at ten times a second at most. Points at once. Mana only when it is mana.
		kind = readable(kind)
		if kind == "COMBO_POINTS" then return fill() end
		if kind == nil then mana(); stay(); return fill() end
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
ns.Menu({ name = "Combolight", order = 6, db = function() return ns.db end, { "Options", function() ns.ToggleOptions() end }, { "Help", function() ns.ShowHelp() end } })
