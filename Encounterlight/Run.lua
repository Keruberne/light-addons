-- The story of a dungeon run: how long, experience, money, and what the loot is worth. Kept with the run (ns.db.run), so a reload
-- changes nothing. Time outside doesn't count.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local readable = ns.readable
local xp, most, money -- as they were a moment ago
local function look()
	xp, most = readable(UnitXP and UnitXP("player")), readable(UnitXPMax and UnitXPMax("player"))
	money = readable(GetMoney and GetMoney())
end
local function add(what, n)
	local run = ns.db.run
	if run and n and n > 0 then run[what] = (run[what] or 0) + n end
end
local f = CreateFrame("Frame")
local mine -- how a line about the player's own loot begins
local function worth(link, n)
	if type(Lootlight) == "table" and Lootlight.Worth then
		local ok, v = pcall(Lootlight.Worth, link)
		if ok and v then return v * n end
	end
	return (tonumber(readable((select(11, C_Item.GetItemInfo(link))))) or 0) * n
end
f:SetScript("OnEvent", function(_, e, a)
	if e == "PLAYER_LOGOUT" then return ns.RunOut(true) end
	if not ns.inside then return end
	if e == "PLAYER_XP_UPDATE" then
		local was, full = xp, most
		look()
		if was and xp then add("xp", xp >= was and xp - was or full and full - was + xp) end
	elseif e == "PLAYER_MONEY" then
		local was = money
		look()
		if was and money then add("money", money - was) end -- what is spent isn't taken off
	elseif e == "CHAT_MSG_LOOT" then
		a = readable(a)
		mine = mine or { (LOOT_ITEM_SELF or "You receive loot: %s."):match("^(.-)%%s"), (LOOT_ITEM_PUSHED_SELF or "You receive item: %s."):match("^(.-)%%s") }
		if type(a) ~= "string" or a:sub(1, #mine[1]) ~= mine[1] and a:sub(1, #mine[2]) ~= mine[2] then return end
		local link, n = a:match("(|c.-|h|r)x?(%d*)")
		if link then add("loot", worth(link, tonumber(n) or 1)) end
	end
end)
function ns.RunIn() -- in the dungeon, or back in it
	local run = ns.db.run
	if not run or run.came then return end
	run.came = time()
	look()
	for _, e in ipairs({ "PLAYER_XP_UPDATE", "PLAYER_MONEY", "CHAT_MSG_LOOT", "PLAYER_LOGOUT" }) do pcall(f.RegisterEvent, f, e) end
end
function ns.RunOut(quiet)
	local run = ns.db and ns.db.run
	f:UnregisterAllEvents()
	if not (run and run.came) then return end
	run.spent = (run.spent or 0) + time() - run.came
	run.came = nil
	-- A ghost on the way back to its body isn't done yet.
	if quiet or not ns.db.stats or run.spent < 300 or UnitIsDeadOrGhost and readable(UnitIsDeadOrGhost("player")) then return end
	local s = ns.RunLine()
	if s then ns.Say("this run: " .. s .. ".") end
end
local function coins(n)
	local g, s, c = math.floor(n / 10000), math.floor(n / 100) % 100, n % 100
	return (((g > 0 and g .. "g " or "") .. (s > 0 and s .. "s " or "") .. (c > 0 and g == 0 and c .. "c" or "")):gsub(" $", ""))
end
function ns.RunLine() -- "42 min, 5320 XP, 1g 20s found, loot worth 85s"
	local run = ns.db and ns.db.run
	if not run then return nil end
	local t = (run.spent or 0) + (run.came and time() - run.came or 0)
	local out = { t >= 3600 and ("%d h %d min"):format(t / 3600, t % 3600 / 60) or ("%d min"):format(t / 60) }
	if run.xp then out[#out + 1] = ("%d XP"):format(run.xp) end
	if run.money then out[#out + 1] = ("%s found"):format(coins(run.money)) end
	if run.loot then out[#out + 1] = ("loot worth %s"):format(coins(math.floor(run.loot))) end
	return table.concat(out, ", ")
end
