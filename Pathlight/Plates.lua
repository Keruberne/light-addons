-- A symbol over the nameplate of the people the step wants the player to talk to.
-- Copyright (C) 2026, GPL-3.0-only. Works on nameplate events alone; nothing runs in between.
-- (Friendly nameplates are the player's own setting; without one there is nothing to put it on.)
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable

local PIN = "Interface\\AddOns\\Pathlight\\pin"
local icons, spare = {}, {} -- nameplate unit -> frame; frames free to use

local function wanted(name)
	if not (ns.db and ns.db.npcPlate and ns.Shown()) then return false end
	if ns.leg and ns.leg.npc == name then return PIN end
	local sign
	for _, r in ipairs(ns.rows or {}) do
		if r.state == "open" and r.goal.npc == name then
			local s = ns.Sign(r.goal)
			if not s then return PIN end
			if not sign or (r.goal.k == "T" and not ns.Later(r.goal.q)) then sign = s end -- a finished quest first
		end
	end
	return sign or false
end

local function release(unit)
	local f = icons[unit]
	if f then f:Hide(); icons[unit] = nil; spare[#spare + 1] = f end
end

local function check(unit)
	local ok, name = pcall(UnitName, unit)
	name = ok and readable(name) or nil
	local sign = name and wanted(name)
	if not sign then return release(unit) end
	if icons[unit] then icons[unit].tex:SetTexture(sign); return end
	local got, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
	if not got or type(plate) ~= "table" then return end
	local f = table.remove(spare)
	if not f then
		f = CreateFrame("Frame")
		f:SetSize(30, 30)
		local t = f:CreateTexture(nil, "OVERLAY")
		t:SetAllPoints()
		f.tex = t
	end
	f.tex:SetTexture(sign)
	f:SetParent(plate)
	f:ClearAllPoints()
	f:SetPoint("BOTTOM", plate, "TOP", 0, 2)
	f:Show()
	icons[unit] = f
end

-- The step changed: look at the plates on screen again.
function ns.MarkPlates()
	if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
	for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
		local unit = plate.namePlateUnitToken
		if unit then check(unit) end
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
f:SetScript("OnEvent", function(_, e, unit)
	if e == "NAME_PLATE_UNIT_REMOVED" then release(unit)
	elseif ns.steps then check(unit) end
end)
