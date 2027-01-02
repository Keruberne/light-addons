-- The notebook: what the game shows that our data doesn't know, or knows differently. Written only at the moment something is opened,
-- looted or landed; it stays on this computer until the player copies it. No names of players.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
-- From here to "the same" this is the same in every addon that takes notes.
LightNotes = type(LightNotes) == "table" and LightNotes or { list = {} }
if not LightNotes.Show then
	local paper
	function LightNotes.Text()
		local out = {}
		for _, e in ipairs(LightNotes.list) do
			local s = e.text()
			if s ~= "" then out[#out + 1] = "## " .. e.name .. "\n" .. s end
		end
		for id, b in pairs(type(EncounterlightTimes) == "table" and EncounterlightTimes or {}) do
			out[#out + 1] = ("## Boss %s %s\n%s"):format(id, b.name or "?", table.concat(b, "\n"))
		end
		return table.concat(out, "\n")
	end
	function LightNotes.Show()
		if not paper then
			paper = CreateFrame("Frame", "LightNotesFrame", UIParent)
			paper:SetSize(430, 320)
			paper:SetPoint("CENTER")
			paper:SetFrameStrata("DIALOG")
			paper:EnableMouse(true)
			ns.GameFrame(paper, "Notes", function() paper:Hide() end)
			local t = paper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			t:SetPoint("TOPLEFT", 14, -30)
			t:SetText("Press Ctrl+C to copy, then Escape")
			local scroll = CreateFrame("ScrollFrame", "LightNotesScroll", paper, "UIPanelScrollFrameTemplate")
			scroll:SetPoint("TOPLEFT", 14, -48)
			scroll:SetPoint("BOTTOMRIGHT", -32, 14)
			local e = CreateFrame("EditBox", nil, scroll)
			e:SetMultiLine(true)
			e:SetFontObject("GameFontHighlightSmall")
			e:SetWidth(370)
			e:SetAutoFocus(false)
			e:SetScript("OnEscapePressed", function() paper:Hide() end)
			scroll:SetScrollChild(e)
			paper.edit = e
		end
		local s = LightNotes.Text()
		paper:Show()
		paper.edit:SetText(s ~= "" and s or "Nothing noted yet.")
		paper.edit:SetFocus()
		paper.edit:HighlightText()
	end
end
local function npc(unit) -- number and name of a creature
	local guid = readable(UnitGUID(unit))
	local id = type(guid) == "string" and guid:match("^Creature%-.*%-(%d+)%-%x+$")
	return tonumber(id), readable((UnitName(unit)))
end
local function place()
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local map = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
	return ("%s:%s %s"):format(c or "?", map or "?", x and y and ("%.0f,%.0f"):format(x, y) or "?"), x, y, c
end
local function size(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function sorted(t) local k = {} for i in pairs(t) do k[#k + 1] = i end table.sort(k, function(a, b) return tostring(a) < tostring(b) end) return k end
---------------------------------------------------------------- the same
local MOST = 500 -- of each kind
local function notes()
	PathlightNotes = type(PathlightNotes) == "table" and PathlightNotes or {}
	for _, k in ipairs({ "quest", "npc", "flight", "game" }) do PathlightNotes[k] = PathlightNotes[k] or {} end
	return PathlightNotes
end
local known = {}
local function inData(q)
	if known[q] == nil then
		known[q] = ns.Q[q] ~= nil
		for _, g in pairs(known[q] and {} or ns.G) do if g.q:find("," .. q .. ",", 1, true) then known[q] = true break end end
	end
	return known[q]
end
local last = {} -- the quest handed in last: what the same person offers next comes after it
local function quest(q)
	local t = notes().quest
	if not t[q] and size(t) >= MOST then return nil end
	t[q] = t[q] or {}
	return t[q]
end
local model
local function person() -- the one being talked to: somebody new, or standing elsewhere than our data says
	if IsInInstance and readable(IsInInstance()) then return end
	local id, name = npc("npc")
	if not (id and name) then return end
	local t, at, x, y, c = notes().npc, place()
	if t[id] or not x or size(t) >= MOST then return end
	local why = not (ns.Face and ns.Face(name)) and "new" or nil
	for _, r in ipairs(not why and ns.rows or {}) do
		local w = (r.goal.who == name or r.goal.npc == name) and ns.Points(r.goal)
		if w and w.c == c and w[1] then
			local best
			for i = 1, #w, 2 do local d = (w[i] - x) ^ 2 + (w[i + 1] - y) ^ 2; if not best or d < best then best = d end end
			if best > 1600 then why = "elsewhere" end
		end
	end
	if not why then return end
	t[id] = why .. " " .. name .. " " .. at
	-- The number of its picture, for the face on the button.
	pcall(function()
		model = model or CreateFrame("PlayerModel", nil, UIParent)
		model:SetUnit("npc")
		C_Timer.After(0.5, function()
			local ok, look = pcall(model.GetDisplayInfo, model)
			if ok and type(readable(look)) == "number" and look > 0 then t[id] = t[id] .. " face " .. look end
			pcall(model.ClearModel, model)
		end)
	end)
end
function ns.NoteFlight(from, to, s, usual)
	if ns.db.notes and (not usual or math.abs(s / usual - 1) > 0.1) then notes().flight[from .. ">" .. to] = math.floor(s + 0.5) end
end
-- What the game answers to addons inside a dungeon: once for each, in peace and in a fight.
local function inside(fight)
	local ok, name, kind, _, _, _, _, _, id = pcall(GetInstanceInfo)
	name, kind, id = ok and readable(name), ok and readable(kind), ok and readable(id)
	if not id or kind ~= "party" and kind ~= "raid" then return end
	local t, key = notes().game, id .. (fight and " fight" or "")
	if t[key] then return end
	local function say(fn, ...)
		if not fn then return "none" end
		local r = { pcall(fn, ...) }
		if not r[1] then return "error" elseif r[2] == nil then return "nil" elseif readable(r[2]) == nil then return "secret" end
		return "yes"
	end
	local M = C_Map or {}
	local map = M.GetBestMapForUnit and readable(M.GetBestMapForUnit("player"))
	local L = C_LootHistory or {}
	t[key] = ("%s position %s, map %s, on map %s, art %s, target id %s, name %s, rolls %s %s"):format(tostring(name), say(UnitPosition, "player"), tostring(map),
		map and say(M.GetPlayerMapPosition, map, "player") or "none", map and say(M.GetMapArtID, map) or "none", say(UnitGUID, "target"), say(UnitName, "target"),
		L.GetSortedInfoForDrop and "sorted" or "-", L.GetItem and "item" or "-")
end
local function items(kind, n)
	local out = {}
	for i = 1, n or 0 do
		local link = readable(GetQuestItemLink(kind, i))
		out[#out + 1] = type(link) == "string" and link:match("item:(%d+)") or "?"
	end
	return table.concat(out, ",")
end
local on = {}
function on.QUEST_DETAIL()
	person()
	local q = readable(GetQuestID())
	if not q or q == 0 or inData(q) then return end
	local e, id, name = quest(q), npc("npc")
	if not e then return end
	e.title, e.from = readable(GetTitleText()), id and ("%d %s %s"):format(id, tostring(name), (place())) or e.from or "no person " .. place()
	if last.q and last.npc == id and GetTime() - last.at < 120 then e.after = last.q end
	local level = C_QuestLog and C_QuestLog.GetQuestDifficultyLevel and readable(C_QuestLog.GetQuestDifficultyLevel(q))
	e.level = level and level > 0 and level or e.level
end
function on.QUEST_COMPLETE()
	person()
	local q = readable(GetQuestID())
	local id, name = npc("npc")
	last = { q = q, npc = id, at = GetTime() }
	if not q or q == 0 or inData(q) then return end
	local e = quest(q)
	if not e then return end
	e.title, e.to = readable(GetTitleText()), id and ("%d %s %s"):format(id, tostring(name), (place())) or "no person " .. place()
	e.xp, e.money = GetRewardXP and readable(GetRewardXP()), GetRewardMoney and readable(GetRewardMoney())
	e.choice, e.gets = items("choice", readable(GetNumQuestChoices())), items("reward", readable(GetNumQuestRewards()))
end
on.GOSSIP_SHOW, on.MERCHANT_SHOW, on.TRAINER_SHOW, on.QUEST_GREETING = person, person, person, person
function on.PLAYER_ENTERING_WORLD() C_Timer.After(6, function() if ns.db and ns.db.notes then inside(false) end end) end
function on.PLAYER_REGEN_DISABLED() if IsInInstance and readable(IsInInstance()) then inside(true) end end
local f = CreateFrame("Frame")
for e in pairs(on) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, e) if ns.db and ns.db.notes then pcall(on[e]) end end) -- a note is never worth an error
LightNotes.list[#LightNotes.list + 1] = { name = "Pathlight " .. ((C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("Pathlight", "Version")) or ""), text = function()
	local out, n = {}, notes()
	for _, q in ipairs(sorted(n.quest)) do
		local e, s = n.quest[q], { "Q " .. q }
		for _, k in ipairs({ "title", "level", "from", "to", "xp", "money", "choice", "gets", "after" }) do if e[k] and e[k] ~= "" then s[#s + 1] = k .. "=" .. tostring(e[k]) end end
		out[#out + 1] = table.concat(s, "|")
	end
	for _, k in ipairs({ "npc", "flight", "game" }) do for _, i in ipairs(sorted(n[k])) do out[#out + 1] = k .. " " .. i .. " " .. n[k][i] end end
	return table.concat(out, "\n")
end }
