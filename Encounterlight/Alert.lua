-- A big line and a sound when a boss begins to cast. In a fight the game keeps the spell's name secret: it can be
-- shown, but not read. So nothing here may depend on it, unless it happens to be readable.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
-- Everyday bolts, when the name can be read: shown nowhere, they would only make noise.
local DULL = {}
for s in ("Lightning Bolt,Shadow Bolt,Fireball,Frostbolt,Arcane Bolt,Shoot,Throw,Wrath,Smite,Fire Bolt,Firebolt"):gmatch("[^,]+") do DULL[s] = true end
local UNITS = { "boss1", "boss2", "boss3", "boss4", "boss5" }

local box, name, stop, sub
local shownFor, heard, round = nil, 0, 0
local function build()
	box = CreateFrame("Frame", "EncounterlightAlert", UIParent)
	box:SetSize(420, 64)
	box:SetFrameStrata("HIGH")
	box:SetClampedToScreen(true)
	box:SetMovable(true)
	box:RegisterForDrag("LeftButton")
	box:SetScript("OnDragStart", box.StartMoving)
	box:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetCenter()
		if x and y then ns.db.alertAt = { x, y }; if EncounterlightMana then ns.PlaceMana() end end
	end)
	sub = box:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	sub:SetPoint("TOP", 0, 0)
	name = box:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
	name:SetPoint("TOP", 0, -18)
	name:SetTextColor(1, 0.35, 0.2)
	stop = box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	stop:SetPoint("TOP", 0, -44)
	stop:SetText("|cff4de06aCan be interrupted|r")
	box:Hide()
end
local function hide(n) if box and (n == nil or n == round) then shownFor = nil; box:EnableMouse(false); box:Hide() end end
local function put(unit, spell, who, seconds)
	if not box then build() end
	box:SetScale(ns.db.scale)
	box:ClearAllPoints()
	if ns.db.alertAt then box:SetPoint("CENTER", UIParent, "BOTTOMLEFT", ns.db.alertAt[1], ns.db.alertAt[2])
	else box:SetPoint("CENTER", UIParent, "CENTER", 0, 190) end
	sub:SetText(who)
	name:SetText(spell) -- takes a secret one too
	shownFor, round = unit, round + 1
	box:Show()
	local n = round
	C_Timer.After(seconds, function() hide(n) end)
end
local function sound()
	if not ns.db.sound or GetTime() - heard < 2.5 then return end -- not a storm of them
	heard = GetTime()
	if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
end

local function bosses() -- whether the game names bosses here
	for _, u in ipairs(UNITS) do if readable(UnitExists(u)) then return true end end
	return false
end
local function foe(unit) return UnitCanAttack and readable(UnitCanAttack("player", unit)) and true or false end
local function same(a, b) return UnitIsUnit and readable(UnitIsUnit(a, b)) and true or false end
-- Whose cast is told: -> whether, whether it is an ordinary enemy. The target stands in for the boss when the game names none.
-- Ordinary enemies are seen by their name plates; the target also without one.
local function counts(unit)
	if unit:find("^boss") then return ns.fight end
	local stand = ns.fight and not bosses()
	if unit == "target" then
		if stand then return foe(unit) end
		if ns.fight or not ns.db.alertMobs then return false end
		local P = C_NamePlate and C_NamePlate.GetNamePlateForUnit
		local ok, plate = pcall(P or type, "target")
		if P and ok and plate then return false end -- its plate tells it
		return foe(unit), true
	end
	if not ns.db.alertMobs or not foe(unit) then return false end
	if stand and same(unit, "target") then return false end
	for _, u in ipairs(UNITS) do if same(unit, u) then return false end end
	if UnitAffectingCombat and readable(UnitAffectingCombat(unit)) == false then return false end -- some other pack
	return true, true
end
local casting = {} -- who casts now, the latest last
local function forget(unit) for i = #casting, 1, -1 do if casting[i].unit == unit then table.remove(casting, i) end end end
local function present(c) -- -> whether the cast is still going on
	local info = c.channel and UnitChannelInfo or UnitCastingInfo
	if not info then return false end
	local ok, spell, _, _, _, _, _, cast, no = pcall(info, c.unit)
	if c.channel then no = cast end -- it has no cast id before it
	if not ok or type(spell) == "nil" then return false end
	local known = readable(spell)
	if known and DULL[known] then return false end
	local who, verb = UnitName(c.unit), c.channel and "channels" or "casts"
	put(c.unit, spell, (c.mob and "An enemy " or "The boss ") .. verb, 5)
	if type(who) ~= "nil" then pcall(sub.SetFormattedText, sub, "%s " .. verb, who) end -- takes a secret one too
	-- whether it can be stopped may be secret as well: then only the game may decide what is seen
	stop:SetAlpha(1)
	if issecretvalue and issecretvalue(no) then
		if stop.SetAlphaFromBoolean then pcall(stop.SetAlphaFromBoolean, stop, no, 0, 1) else stop:SetAlpha(0) end
	else stop:SetAlpha(no == false and 1 or 0) end
	return true, known
end
local function begin(unit, channel)
	if not (ns.db.alert and ns.inside) then return end
	local yes, mob = counts(unit)
	if not yes then return end
	local c = { unit = unit, channel = channel, mob = mob }
	local on, known = present(c)
	if not on then return end
	forget(unit)
	casting[#casting + 1] = c
	-- An ordinary enemy whose spell can't be read may only throw a bolt: seen, not heard.
	if known or not mob then sound() end
end
local function over(unit) -- this one is done: back to another who still casts
	forget(unit)
	if unit ~= shownFor then return end
	hide()
	while #casting > 0 do
		if present(casting[#casting]) then return end
		table.remove(casting)
	end
end
---------------------------------------------------------------- the healer's mana
-- The game keeps the number from addons, but it can compare it by itself: a curve that is 1 below the limit and 0 above
-- becomes how visible the line is. So it can be shown, but nothing else, such as a sound, can hang on it.
local LOW = 0.25
local HEAL = { PRIEST = true, PALADIN = true, SHAMAN = true, DRUID = true }
local low, limit, testing = nil, nil, 0
function ns.Healer() -- the unit that heals the group; not in raids, which have many
	if IsInRaid and readable(IsInRaid()) then return nil end
	if ns.Role() == "H" then return "player" end
	local one, many = nil, false
	for i = 1, 4 do
		local u = "party" .. i
		if readable(UnitExists(u)) then
			if UnitGroupRolesAssigned and readable(UnitGroupRolesAssigned(u)) == "HEALER" then return u end
			if HEAL[readable((select(2, UnitClass(u))))] then many, one = one ~= nil, one or u end
		end
	end
	return not many and one or nil -- no roles given: the only one who could
end
-- A secret value may only be handed on: no "if v", no "v or nil", no comparing. So whether there is one comes beside it.
local function ask(u, curve) -- -> whether, the share
	if not UnitPowerPercent then return false end
	local ok, v = pcall(UnitPowerPercent, u, 0, false, curve)
	return ok and type(v) == "number", v
end
local function percent(u)
	local C = CurveConstants and CurveConstants.ScaleTo100
	if not C then return false end
	return ask(u, C)
end
function ns.ManaLine(s) -- "Ateena (healer): 63% mana" into a line of the window; -> whether there is one
	local u = ns.inside and ns.db.mana and ns.Healer()
	if not u or u == "player" then return false end
	local has, p = percent(u)
	if not has then return false end
	return (pcall(s.SetFormattedText, s, "|cff66b3ff%s (healer): %.0f%% mana|r", UnitName(u), p))
end
local function visible(u) -- whether it can be told; 1 or 0, perhaps secret
	local have, all = readable(UnitPower(u, 0)), readable(UnitPowerMax(u, 0))
	if have and all then return true, all > 0 and have / all < LOW and 1 or 0 end
	if limit == nil then
		local C = C_CurveUtil and C_CurveUtil.CreateCurve
		limit = false
		pcall(function()
			local c = C()
			c:SetType(Enum.LuaCurveType.Step)
			-- For shares of one and of a hundred: either way it is the same step.
			c:AddPoint(0, 1) c:AddPoint(LOW, 0) c:AddPoint(1.001, 1) c:AddPoint(LOW * 100, 0)
			limit = c
		end)
	end
	if not limit then return false end
	return ask(u, limit)
end
local function place()
	if not low then
		low = CreateFrame("Frame", "EncounterlightMana", UIParent)
		low:SetSize(420, 24)
		low:SetFrameStrata("HIGH")
		low.text = low:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
		low.text:SetPoint("CENTER")
		low.text:SetTextColor(0.4, 0.7, 1)
	end
	low:SetScale(ns.db.scale)
	low:ClearAllPoints() -- always right under the big warning
	if ns.db.alertAt then low:SetPoint("CENTER", UIParent, "BOTTOMLEFT", ns.db.alertAt[1], ns.db.alertAt[2] - 48)
	else low:SetPoint("CENTER", UIParent, "CENTER", 0, 142) end
end
function ns.Mana()
	if GetTime() < testing then return end
	local u = ns.inside and ns.db.mana and ns.Healer()
	if not u or readable(UnitIsDeadOrGhost(u)) then if low then low:Hide() end return end
	local can, a = visible(u)
	if not can then if low then low:Hide() end return end
	place()
	local has, p = percent(u)
	local ok
	if u == "player" then
		if has then ok = pcall(low.text.SetFormattedText, low.text, "You are almost out of mana: %.0f%%", p) end
	elseif has then ok = pcall(low.text.SetFormattedText, low.text, "%s is almost out of mana: %.0f%%", UnitName(u), p)
	else ok = pcall(low.text.SetFormattedText, low.text, "%s is almost out of mana", UnitName(u)) end
	if not ok then low.text:SetText(u == "player" and "You are almost out of mana" or "The healer is almost out of mana") end
	low:SetAlpha(a)
	low:Show()
end
local watching
local function watch() -- twice a second, only in a dungeon
	local want = ns.inside and ns.db.mana and true or false
	if want and not watching then watching = C_Timer.NewTicker(0.5, function() ns.Mana(); if ns.DrawMana then ns.DrawMana() end end)
	elseif not want and watching then watching:Cancel(); watching = nil; if low then low:Hide() end end
end
local function testMana()
	if not ns.db.mana then return end
	place()
	low.text:SetText("Your healer is almost out of mana: 20%")
	low:SetAlpha(1)
	low:Show()
	testing = GetTime() + 8
	C_Timer.After(8.1, function() testing = 0; low:Hide(); ns.Mana() end)
end

---------------------------------------------------------------- did I interrupt it?
-- The game names who stopped a cast. In a fight that name may be secret: then it counts that the own stun or kick went off just
-- now, and the name is shown below, which the game allows. Everywhere, not only in dungeons: one has to practise.
local STOPS = {}
for s in ("Bash,War Stomp,Feral Charge,Feral Charge - Bear,Feral Charge - Cat,Maim,Pounce,Kick,Gouge,Kidney Shot,Cheap Shot,Blind,Sap,Pummel,Shield Bash,Concussion Blow,Intercept,Charge,Intimidating Shout,Counterspell,Polymorph,Silence,Psychic Scream,Earth Shock,Wind Shear,Hammer of Justice,Repentance,Fear,Howl of Terror,Death Coil,Spell Lock,Scatter Shot,Intimidation,Shockwave,Blackout"):gmatch("[^,]+") do STOPS[s] = true end
local AGO = 0.7 -- seconds between the own spell and the end of the cast
local kick, kicks, pressed, stopped, aimed = nil, 0, -9, -9, false
local function kicked(good, spell, by)
	if not kick then
		kick = CreateFrame("Frame", "EncounterlightKick", UIParent)
		kick:SetSize(420, 44)
		kick:SetFrameStrata("HIGH")
		kick.text = kick:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
		kick.text:SetPoint("TOP")
		kick.sub = kick:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		kick.sub:SetPoint("TOP", 0, -26)
		kick.sub:SetTextColor(0.9, 0.9, 0.9)
	end
	kick:SetScale(ns.db.scale)
	kick:ClearAllPoints() -- right above the big warning
	if ns.db.alertAt then kick:SetPoint("CENTER", UIParent, "BOTTOMLEFT", ns.db.alertAt[1], ns.db.alertAt[2] + 60)
	else kick:SetPoint("CENTER", UIParent, "CENTER", 0, 250) end
	kick.text:SetText(good and "Interrupted!" or "Not interrupted")
	if good then kick.text:SetTextColor(0.3, 0.9, 0.42) else kick.text:SetTextColor(0.96, 0.62, 0.16) end
	kick.sub:SetText("")
	if type(by) ~= "nil" then -- both may be secret: only handed on
		if type(spell) == "nil" or not pcall(kick.sub.SetFormattedText, kick.sub, "%s, by %s", spell, by) then pcall(kick.sub.SetFormattedText, kick.sub, "by %s", by) end
	elseif type(spell) ~= "nil" then pcall(kick.sub.SetText, kick.sub, spell) end
	kick:Show()
	kicks = kicks + 1
	local n = kicks
	C_Timer.After(2, function() if n == kicks then kick:Hide() end end)
end
local function spellName(id)
	local ok, v = pcall(C_Spell and C_Spell.GetSpellName or type, id)
	if ok and C_Spell then return v end
end
local function busy() -- whether the target casts something that can be stopped
	for i, info in ipairs({ UnitCastingInfo or false, UnitChannelInfo or false }) do
		if info then
			local ok, spell, _, _, _, _, _, a, b = pcall(info, "target")
			if ok and type(spell) ~= "nil" then return readable(i == 1 and b or i == 2 and a) ~= true end
		end
	end
	return false
end
local waits -- what ended just before the own spell was told: the two may come in any order
local function press(e, unit, a, b, c)
	local spell = readable(spellName(e == "UNIT_SPELLCAST_SENT" and c or b))
	if not (spell and STOPS[spell]) then return end
	if e == "UNIT_SPELLCAST_SENT" then aimed = busy(); return end
	pressed = GetTime()
	if waits and pressed - waits.at < 0.3 then
		local w = waits
		waits, stopped = nil, pressed
		return kicked(true, w.spell, w.by)
	end
	if not aimed then return end
	aimed = false
	local at = pressed
	C_Timer.After(0.6, function() if stopped < at - 0.3 then kicked(false) end end)
end
local function ended(e, unit, _, spell, by)
	unit = readable(unit)
	if type(unit) ~= "string" or not (unit == "target" or unit:find("^nameplate")) or not foe(unit) then return end
	local now = GetTime()
	if now - stopped < 0.3 then return end -- the same one by another name, or several at once
	local none = type(by) == "nil"
	local who = not none and readable(by)
	if who then
		if who ~= readable(UnitGUID("player")) and who ~= readable(UnitGUID("pet")) then return end -- somebody else did it
		stopped = now
		return kicked(true, spellName(spell))
	end
	if none and e == "UNIT_SPELLCAST_CHANNEL_STOP" and now - pressed > 0.3 then return end -- it came to its end
	local name
	if not none and UnitNameFromGUID then
		local ok, v = pcall(UnitNameFromGUID, by)
		if ok then name = v end
	end
	if now - pressed < AGO then
		stopped = now
		return kicked(true, spellName(spell), name)
	end
	waits = { at = now, spell = spellName(spell), by = name }
end
local K, P = CreateFrame("Frame"), CreateFrame("Frame")
K:SetScript("OnEvent", function(_, ...) ended(...) end)
P:SetScript("OnEvent", function(_, ...) press(...) end)
local kicking = false
local function kickListen()
	local want = ns.db.kick and true or false
	if want == kicking then return end
	kicking = want
	K:UnregisterAllEvents()
	P:UnregisterAllEvents()
	if not want then return end
	for _, e in ipairs({ "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_CHANNEL_STOP" }) do pcall(K.RegisterEvent, K, e) end
	for _, e in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED" }) do pcall(P.RegisterUnitEvent, P, e, "player") end
end

function ns.TestAlert() -- also the time to drag it somewhere else
	put("test", "Druid's Slumber", "Lord Cobrahn casts: drag me where you want me", 8)
	stop:SetAlpha(1)
	box:EnableMouse(true)
	heard = 0
	testMana()
	if ns.db.kick then kicked(true, "Druid's Slumber") end
	sound()
end

local f, g, h = CreateFrame("Frame"), CreateFrame("Frame"), CreateFrame("Frame")
local function event(self, e, unit)
	unit = readable(unit)
	if type(unit) ~= "string" or (self == h) ~= (unit:find("^nameplate") ~= nil) then return end
	if e == "UNIT_SPELLCAST_START" then begin(unit)
	elseif e == "UNIT_SPELLCAST_CHANNEL_START" then begin(unit, true)
	else over(unit) end
end
f:SetScript("OnEvent", event)
g:SetScript("OnEvent", event)
h:SetScript("OnEvent", event)
local listening = false
ns.PlaceMana = place
function ns.Listen() -- only in a dungeon
	watch()
	kickListen()
	local want = ns.inside and ns.db.alert and (ns.db.alertMobs and "all" or "boss") or false
	if want == listening then return end
	listening = want
	f:UnregisterAllEvents()
	g:UnregisterAllEvents()
	h:UnregisterAllEvents()
	casting = {}
	if not want then return hide() end
	for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_INTERRUPTED" }) do
		pcall(f.RegisterUnitEvent, f, e, "boss1", "boss2", "boss3", "boss4")
		pcall(g.RegisterUnitEvent, g, e, "boss5", "target")
		if want == "all" then pcall(h.RegisterEvent, h, e) end
	end
	if want == "all" then pcall(h.RegisterEvent, h, "NAME_PLATE_UNIT_REMOVED") end
end
