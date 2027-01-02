-- Takes the quests of the open section and hands in finished ones. Copyright (C) 2026, GPL-3.0-only.
-- Runs only on the quest windows' own events. Shift held: hands off for that conversation.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable

local tried = {} -- a quest is asked for once in 5 seconds: a full log must not loop the window
local function fresh(q)
	local now = GetTime()
	if tried[q] and now - tried[q] < 5 then return false end
	tried[q] = now
	return true
end

local function wants(q) return ns.db.take and q and q ~= 0 and ns.Wants(q) end

-- The window listing an NPC's quests: finished ones first, then the section's.
local function gossip()
	local I = C_GossipInfo
	if not I then return end
	for _, info in ipairs(I.GetActiveQuests and I.GetActiveQuests() or {}) do
		if ns.db.hand and info.isComplete and fresh("t" .. info.questID) then I.SelectActiveQuest(info.questID); return end
	end
	for _, info in ipairs(I.GetAvailableQuests and I.GetAvailableQuests() or {}) do
		if wants(info.questID) and fresh(info.questID) then I.SelectAvailableQuest(info.questID); return end
	end
end

local function greeting()
	for i = 1, GetNumActiveQuests and GetNumActiveQuests() or 0 do
		local _, complete = GetActiveTitle(i)
		if ns.db.hand and complete and fresh("t" .. (GetActiveQuestID and GetActiveQuestID(i) or i)) then SelectActiveQuest(i); return end
	end
	if not GetAvailableQuestInfo then return end
	for i = 1, GetNumAvailableQuests and GetNumAvailableQuests() or 0 do
		local q = select(5, GetAvailableQuestInfo(i))
		if wants(q) and fresh(q) then SelectAvailableQuest(i); return end
	end
end

local function accept()
	if QuestGetAutoAccept and QuestGetAutoAccept() then
		if AcknowledgeAutoAcceptQuest then AcknowledgeAutoAcceptQuest() end
	else
		AcceptQuest()
	end
end
local function detail()
	local q = GetQuestID and readable(GetQuestID())
	if q and q ~= 0 and not (QuestFlagsPVP and QuestFlagsPVP()) and ns.Shared and ns.Shared(q, accept) then return end
	if ns.db.take and q and select(2, ns.Wants(q)) then -- an escort, or one against the clock
		return ns.Say("this quest starts as soon as you take it, so the click is yours. Ready? Press Accept.")
	end
	if not wants(q) or (QuestFlagsPVP and QuestFlagsPVP()) then return end
	accept()
end

local function progress()
	if ns.db.hand and IsQuestCompletable and IsQuestCompletable() and ns.onQuest(GetQuestID()) then CompleteQuest() end
end

local function complete()
	if not ns.db.hand or not ns.onQuest(GetQuestID()) then return end
	local choices = GetNumQuestChoices and GetNumQuestChoices() or 0
	if choices > 1 then
		local speed = GetQuestID() == 853 and ns.class ~= "ROGUE" and not ns.completed(79976) -- two of what the bag quest wants
		ns.Say("choose your reward to finish the hand-in." .. (speed and " The Swiftness Potions are what you need for the Cozy Sleeping Bag quest." or ""))
		return
	end
	if GetQuestMoneyToGet and (GetQuestMoneyToGet() or 0) > 0 then return end -- it costs money: the player's call
	GetQuestReward(choices)
end

-- How many of an item the open shop has left: -1 for no limit, nil when the shop's list is not in yet.
-- What is sold out is gone from the list, or stands there with 0.
local function stock(item)
	local n = tonumber(readable(GetMerchantNumItems and GetMerchantNumItems())) or 0
	if not GetMerchantItemID or n == 0 then return nil end
	for i = 1, n do
		if readable(GetMerchantItemID(i)) == item then
			local info = C_MerchantFrame and C_MerchantFrame.GetItemInfo and C_MerchantFrame.GetItemInfo(i)
			local left
			if info then left = info.numAvailable elseif GetMerchantItemInfo then left = select(5, GetMerchantItemInfo(i)) end
			return tonumber(readable(left)) or -1
		end
	end
	return 0
end

-- The shop of the step is sold out: on with the quest if the rest can be bought later, else to the Auction House.
local told
local function shop()
	for item in pairs(ns.db.sold or {}) do -- it has some again
		if (stock(item) or 0) ~= 0 then ns.db.sold[item] = nil; ns.Refresh() end
	end
	local step, goal = ns.cur and ns.steps[ns.cur]
	for _, r in ipairs(step and ns.rows or {}) do
		if r.state == "open" and not r.along then goal = r.goal; break end
	end
	if not (goal and goal.k == "C" and goal.who and goal.item) or readable(UnitName("npc")) ~= goal.who then return end
	if stock(goal.item) ~= 0 then return end
	local later
	for i = ns.cur + 1, math.min(ns.cur + 6, #ns.steps) do
		for _, g in ipairs(ns.steps[i]) do
			if g.k == "C" and g.item == goal.item and g.q == goal.q then later = (later == "shop" or g.who == goal.who) and "shop" or g.who == "Auction House" and "auction" or later end
		end
	end
	if told ~= goal then
		told = goal
		ns.Alert(goal.who .. " is sold out. " .. (later == "shop" and "On with the rest of the quest; try again on the way back."
			or later and "Next stop: the Auction House." or "Come back later, or use the Auction House."))
	end
	if later == "shop" then ns.Reached()
	elseif later then
		ns.db.sold = ns.db.sold or {}
		ns.db.sold[goal.item] = time()
		ns.Refresh()
	end
end
local function merchant()
	ns.errand, ns.sold = nil, GetTime() -- been to a shop: no need to send anyone to one for a while
	C_Timer.After(0.5, function() if ns.steps and ns.db then pcall(shop) end end) end

local on = { MERCHANT_SHOW = merchant, MERCHANT_UPDATE = merchant, GOSSIP_SHOW = gossip, QUEST_GREETING = greeting, QUEST_DETAIL = detail, QUEST_PROGRESS = progress,
	QUEST_COMPLETE = complete }
local f = CreateFrame("Frame")
for e in pairs(on) do f:RegisterEvent(e) end
f:RegisterEvent("CHAT_MSG_SYSTEM") -- "You won an auction for ..."
f:SetScript("OnEvent", function(_, e, msg)
	if not (ns.steps and ns.db) then return end
	if e == "CHAT_MSG_SYSTEM" then
		msg = readable(msg)
		if type(msg) == "string" then pcall(ns.Won, msg) end
		return
	end
	if IsShiftKeyDown() then return end
	on[e]()
end)
