-- Quests in a group: says when one is done that others have too, and what a shared quest is good for. Copyright (C) 2026, GPL-3.0-only.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local function ask(fn, ...)
	if not fn then return end
	local ok, a = pcall(fn, ...)
	if ok then return readable(a) end
end
local function grouped() return ask(IsInGroup) == true and ask(IsInRaid) ~= true end

---------------------------------------------------------------- "Done: [The Forgotten Pools]" in the party chat
-- Only when somebody else in the group is on the same quest: nobody else wants to read it.
local was, due = nil, false
local function shared(q)
	for i = 1, 4 do if ask(UnitExists, "party" .. i) and ask(C_QuestLog.IsUnitOnQuest, "party" .. i, q) == true then return true end end
	return false
end
local function look()
	due = false
	if not (ns.db and ns.db.announce and grouped()) then was = nil; return end
	local QL, new = C_QuestLog, {}
	for i = 1, tonumber(ask(QL.GetNumQuestLogEntries)) or 0 do
		local e = QL.GetInfo and QL.GetInfo(i)
		local q = type(e) == "table" and not readable(e.isHeader) and readable(e.questID)
		if q then
			local ready = ask(QL.ReadyForTurnIn, q) == true or ask(QL.IsComplete, q) == true
			new[q] = ready
			if was and ready and was[q] == false and shared(q) then
				local link = ask(GetQuestLink, q) or readable(e.title)
				local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
				local home = not (LE_PARTY_CATEGORY_HOME and IsInGroup) or ask(IsInGroup, LE_PARTY_CATEGORY_HOME) == true
				if link and send then pcall(send, "Done: " .. link, home and "PARTY" or "INSTANCE_CHAT") end
			end
		end
	end
	was = new
end
local f = CreateFrame("Frame")
f:RegisterEvent("QUEST_LOG_UPDATE")
f:SetScript("OnEvent", function()
	if due or not (ns.db and ns.db.announce) or not grouped() then return end -- it comes in bursts
	due = true
	C_Timer.After(1, look)
end)

---------------------------------------------------------------- a quest that somebody else shares
-- -> whether to take it, and what to say
local function judge(q)
	if ns.Wants(q) then return true end
	if ns.grey(q) then return false, "It is grey for you: almost no experience." end
	local best, id
	for k, g in pairs(ns.G) do
		if g.q:find("," .. q .. ",", 1, true) and (not g.r or g.r:find(ns.race, 1, true)) and (not g.c or g.c == ns.class) then
			if not best or (g.cat ~= "Dungeon" and best.cat == "Dungeon") or (g.cat == best.cat and g.a < best.a) then best, id = g, k end
		end
	end
	if not best then return false, "It is not in Pathlight's routes. Take it if you do it together." end
	if id == ns.db.id then return true, "It belongs to your path." end
	if best.cat == "Dungeon" then return false, ("It is for the dungeon %s. Take it if you go there together."):format(best.t) end
	return true, ("It belongs to your path: %s (%d-%d)."):format(best.t, best.a, best.b)
end
-- Called for every quest that is offered (Auto.lua). -> true when it came from another player and was dealt with here
function ns.Shared(q, accept)
	local who = ask(UnitIsPlayer, "questnpc") == true and "questnpc" or ask(UnitIsPlayer, "npc") == true and "npc"
	if not (who and ns.db.shared) then return false end
	local title = GetTitleText and readable(GetTitleText()) or "?"
	local take, why = judge(q)
	if select(2, ns.Wants(q)) then take, why = false, "It starts at once when you accept it: press Accept when you are ready." end
	if take then accept() end
	ns.Say(("%s: %s"):format((take and "took the shared quest " or "shared quest ") .. title, why or "It is the next one on your path."))
	return true
end
