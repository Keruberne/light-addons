-- Pathlight engine. Copyright (C) 2026, GPL-3.0-only. Routes: Polestar (see CREDITS.md).
-- Works out the current step from the quest log. Runs only when the log, level or section
-- changes; there is no route planner, no walking map and no per-frame code here.
local _, ns = ...
local G = ns.G
local QL = C_QuestLog

-- Whether the game's own controller interface is on. It opens and closes windows and the chat box together with
-- actions no addon may touch: an addon command typed in chat, or an addon that opens a window of the game, can
-- block the controller. With it on, the addon keeps to its own frames. Changing it reloads the interface.
local function pad()
	local kind = Enum and Enum.InputDeviceInterfaceType and Enum.InputDeviceInterfaceType.Gamepad
	if not kind then return false end
	local style = C_InputInterfaceStyle and C_InputInterfaceStyle.GetCurrentStyle
	if style then return style() == kind end
	local get = C_CVar and C_CVar.GetCVar or GetCVar
	return get and tonumber(get("InputDeviceInterfaceStyle")) == kind or false
end
do
	local ok, on = pcall(pad)
	ns.Pad = ok and on or false
end

ns.turnedIn = {} -- quests handed in this session (the server flag can lag the event)

local function readable(v)
	if v ~= nil and issecretvalue and issecretvalue(v) then return nil end
	return v
end
ns.readable = readable

local function list(s) -- "1,2" -> { 1, 2 }
	if s == "" then return nil end
	local t = {}
	for n in s:gmatch("%d+") do t[#t + 1] = tonumber(n) end
	return t
end

local function split(line)
	local f, n = {}, 0
	for v in (line .. "\t"):gmatch("([^\t]*)\t") do n = n + 1; f[n] = v end
	return f
end

local function allows(names, mine) -- "" or "DRUID,HUNTER"
	return names == "" or names == nil or ("," .. names .. ","):find("," .. mine .. ",", 1, true) ~= nil
end

local chains = setmetatable({}, { __mode = "k" })

-- Reads one section into tables. Only the open section is ever held.
-- Quests with someone to walk along: gone from their place while another player has them.
local STAYS = { [28] = true, [1719] = true, [6022] = true } -- the giver of these does not walk
local LED = { [98252] = "Eye of Kilrogg" } -- the giver of these stays behind, and sends somebody else along
local walkers = setmetatable({}, { __mode = "k" }) -- section -> quest -> who walks along
local function escorts(steps)
	local walk, who = {}, {}
	walkers[steps] = who
	for _, step in ipairs(steps) do
		for _, g in ipairs(step) do if g.k == "O" and not g.num and g.text:find("^Finish ") then walk[g.q] = true end end
	end
	for _, step in ipairs(steps) do
		for _, g in ipairs(step) do
			if g.k == "A" and g.hands and g.who and walk[g.q] and not STAYS[g.q] then
				who[g.q] = LED[g.q] or g.who
				step.said = step.said or step.note -- what Pathlight Voice reads
				step.note = (step.note and step.note ~= "" and step.note .. " " or "") .. ("Is %s gone? Then another player is on this quest: press Skip here, and the arrow comes back in five minutes."):format(g.who)
				break
			end
		end
	end
end
local function row(f, step)
	local text, who = f[12]:match("^(.-)|(.*)$")
	return { group = step.flags:find("G", 1, true) and true or nil, k = f[1], q = tonumber(f[2]), num = tonumber(f[3]), min = tonumber(f[4]),
		pre = list(f[5]), all = list(f[6]), shut = list(f[7]), mapf = f[8], pts = f[9],
		text = text or f[12], who = who, class = step.class or f[10] ~= "", hands = f[13] == "x", item = tonumber(f[14]), roam = f[15] == "r", gather = f[15] == "g", area = (f[15] == "r" or f[15] == "H") and 110 or f[15] == "h" and 45 or nil, mouths = f[16] and list(f[16]), deep = f[16] and f[16]:sub(1, 1) == "*" or nil, npc = f[15] == "n" and (who or (text or f[12]):match("^Talk to (.+)$")) or nil }
end
function ns.Parse(id)
	local g = G[id]
	if not g then return nil end
	local steps, step = {}, nil
	for line in g.s:gmatch("[^\n]+") do
		local f = split(line)
		if f[1] == "S" then
			step = nil
			if allows(f[4], ns.class) and allows(f[5], ns.race) then
				step = { flags = f[2], cond = f[3] ~= "" and f[3] or nil, title = f[6], note = f[7],
					class = f[4] ~= "" }
				steps[#steps + 1] = step
			end
		elseif step and allows(f[10], ns.class) and allows(f[11], ns.race) then
			step[#step + 1] = row(f, step)
		end
	end
	escorts(steps)
	local opens = {} -- quest -> what it is needed for
	chains[steps] = opens
	for i = 1, #steps do
		for _, g in ipairs(steps[i]) do
			for _, l in ipairs(g.k == "A" and { g.pre or {}, g.all or {} } or {}) do
				for _, p in ipairs(l) do opens[p] = opens[p] or {}; table.insert(opens[p], g) end
			end
		end
	end
	return steps
end

local function completed(q)
	return ns.turnedIn[q] or (readable(QL.IsQuestFlaggedCompleted(q)) and true) or false
end
local function onQuest(q)
	return not ns.turnedIn[q] and readable(QL.IsOnQuest(q)) and true or false
end
ns.completed, ns.onQuest = completed, onQuest

-- The game's own signs: "!" a quest to take, "?" one to hand in, and a grey "?" for one not finished yet.
local SIGN = "Interface\\GossipFrame\\"
ns.STONE = "Interface\\Icons\\INV_Misc_Rune_01" -- the Hearthstone's own icon: an inn to make your home
function ns.Sign(goal)
	if goal.k == "H" then return ns.STONE end
	if goal.k == "A" then return SIGN .. "AvailableQuestIcon" end
	if goal.who == "Mailbox" then return "Interface\\Icons\\INV_Letter_15" end
	if goal.k == "C" and goal.who then return SIGN .. "VendorGossipIcon" end
	if goal.k == "T" then return SIGN .. (not ns.Later(goal.q) and "ActiveQuestIcon" or "IncompleteQuestIcon") end
end
function ns.SignText(goal)
	local s = ns.Sign(goal)
	return s and "|T" .. s .. ":14:14|t " or ""
end

local function objectives(q)
	local o = QL.GetQuestObjectives and QL.GetQuestObjectives(q)
	return type(o) == "table" and #o > 0 and o or nil
end

local function ready(q)
	if not onQuest(q) then return false end
	if (QL.ReadyForTurnIn and readable(QL.ReadyForTurnIn(q))) or (QL.IsComplete and readable(QL.IsComplete(q))) then
		return true
	end
	-- No lines: a delivery has only the flag above, and right after login the lines may not be in yet.
	local objs = objectives(q)
	if not objs then return false end
	for i = 1, #objs do if not objs[i].finished then return false end end
	return true
end

-- Grey to this character: Classic's own rule for the level where the experience is as good as gone.
local function questLevel(q)
	local n = ns.Q[q]
	if not n and QL.GetQuestDifficultyLevel then n = tonumber(readable(QL.GetQuestDifficultyLevel(q))) end
	return n and n > 0 and n or nil
end
local function grey(q)
	local n, l = questLevel(q), ns.level
	if not n or l < 6 then return false end
	return n <= (l < 40 and l - 5 - math.floor(l / 10) or l - 1 - math.floor(l / 5))
end
ns.questLevel, ns.grey = questLevel, grey

-- Class quests are never skipped for being grey, nor a dungeon's when the player asked for all of them.
local function greySkip(goal)
	if goal.class or ns.isClass or (ns.isDungeon and ns.db.prequests) then return false end
	return grey(goal.q)
end

-- Further below the character than wanted, though not grey: left out, unless it opens a later quest of
-- the section that is wanted.
local function below(goal)
	if goal.class or ns.isClass or ns.isDungeon or not goal.num or ns.level - goal.num <= ns.db.low then return false end
	if ns.level - goal.num > ns.db.low + 2 then return true end
	local opens = ns.steps and chains[ns.steps] and chains[ns.steps][goal.q]
	for i = 1, opens and #opens or 0 do
		local g = opens[i]
		if g.num and ns.level - g.num <= ns.db.low and not (g.min and ns.level < g.min)
			and not ns.completed(g.q) and not ns.onQuest(g.q) then return false end
	end
	return true
end

local function any(l, fn) for i = 1, #l do if fn(l[i]) then return true end end return false end

local itemCount
function ns.ItemCount(id) return itemCount(id) end
local SAME = { [2459] = { 2459, 287975, 288898 } } -- three items by the name of Swiftness Potion
function itemCount(id)
	local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
	local n = 0
	for _, i in ipairs(fn and (SAME[id] or { id }) or {}) do n = n + (tonumber(readable(fn(i))) or 0) end
	return n
end

-- A shop that was found sold out counts as such for three hours, or until it is seen with stock (Auto.lua).
function ns.SoldOut(item)
	local at = ns.db.sold and ns.db.sold[item]
	return at and math.abs(time() - at) < 10800 or false
end

-- What was won at the Auction House and not yet taken out of the mail: won.n of them, with won.have
-- in the bags at that time. Kept for a day, in case it is taken out unseen.
function ns.InMail(item)
	local won = ns.db.won and ns.db.won[item]
	if not won or math.abs(time() - won.at) > 86400 then return 0 end
	return math.max(0, won.have + won.n - itemCount(item))
end
function ns.Won(msg)
	local text = ERR_AUCTION_WON_S or "You won an auction for %s"
	local a, b = text:match("^(.-)%%%d?%$?s(.*)$")
	if not a or not (msg:find(a, 1, true) and msg:find(b, 1, true)) then return end
	for _, step in ipairs(ns.steps) do
		for _, goal in ipairs(step) do
			local item = goal.k == "C" and goal.who == "Auction House" and goal.item
			local info = item and (C_Item and C_Item.GetItemInfo or GetItemInfo)
			local name = info and readable((info(item))) or item and goal.text:gsub("^Buy ", "")
			if name and msg:find(name, 1, true) then
				local have, left = itemCount(item), ns.InMail(item)
				ns.db.won = ns.db.won or {}
				ns.db.won[item] = { at = time(), have = have, n = left + (tonumber(msg:match("x%s?(%d+)")) or 1) }
				return ns.Refresh()
			end
		end
	end
end

-- Whether the character has a profession (its skill line, 182 = Herbalism).
local function profession(id)
	local fn = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	if not fn then return false end
	local ok, a, rank = pcall(fn, id)
	if not ok then return false end
	if type(a) == "table" then rank = a.rank or a.skillLevel or a.skillRank end
	return (tonumber(readable(rank)) or 0) > 0
end

-- Whether a step applies to this character now.
local function applies(step)
	local db = ns.db
	if step.flags:find("D", 1, true) and not db.dungeons then return false end
	if step.flags:find("G", 1, true) and not db.groups then -- only what the player took on by choice
		local mine = false
		if db.groupLog then for i = 1, #step do if step[i].q and onQuest(step[i].q) then mine = true; break end end end
		if not mine then return false end
	end
	if not step.cond then return true end
	for c in step.cond:gmatch("%S+") do
		local neg, k, rest = c:match("^(!?)(%a)(.*)$")
		local ok = true
		if k == "o" then ok = any(list(rest), onQuest)
		elseif k == "c" then ok = any(list(rest), ready)
		elseif k == "t" then ok = any(list(rest), completed)
		elseif k == "g" then ok = ns.level >= tonumber(rest)
		elseif k == "l" then ok = ns.level < tonumber(rest)
		elseif k == "h" then
			local item, n = rest:match("(%d+):(%d+)")
			ok = itemCount(tonumber(item)) >= tonumber(n)
		elseif k == "s" then ok = ns.SoldOut(tonumber(rest))
		elseif k == "m" then
			local item, n = rest:match("(%d+):(%d+)")
			ok = itemCount(tonumber(item)) + ns.InMail(tonumber(item)) >= tonumber(n)
		elseif k == "k" then -- a spell the character has learned
			local fn = IsPlayerSpell or IsSpellKnown
			ok = fn and readable(fn(tonumber(rest))) and true or false
		elseif k == "p" then ok = profession(tonumber(rest))
		else neg = "" end -- "a": the accept itself decides
		if neg == "!" then ok = not ok end
		if not ok then return false end
	end
	return true
end

-- "open", "done" or nil (not for this character now). `taking` holds the quests an
-- earlier goal of the step still has to pick up; `giving` those it still hands in.
local function state(goal, step, taking, giving)
	local k, q = goal.k, goal.q
	if k == "A" then
		if completed(q) or onQuest(q) then return "done" end
		if goal.group and not ns.db.groups then return nil end
		if goal.min and ns.level < goal.min then return nil end
		-- Too far below the character to be worth the walk (class quests always count).
		if greySkip(goal) then return "low" end
		if below(goal) then return "low" end
		if ns.Chance[q] then return "low" end -- only if it crosses the way (UI.lua looks out for it)
		if goal.shut and any(goal.shut, function(p) return completed(p) or onQuest(p) end) then return nil end
		local function had(p) return completed(p) or giving[p] end
		if goal.pre and not any(goal.pre, had) then return nil end
		if goal.all then for i = 1, #goal.all do if not had(goal.all[i]) then return nil end end end
		taking[q] = true
		return "open"
	elseif k == "T" then
		if completed(q) then return "done" end
		if onQuest(q) then
			if ready(q) and greySkip(goal) then return "info" end -- only if you are there anyway
			if ready(q) or taking["work" .. q] then giving[q] = true; return "open" end
			return nil
		end
		if taking[q] then giving[q] = true; return "open" end
		return nil
	elseif k == "O" then
		if completed(q) then return "done" end
		if not onQuest(q) then
			if taking[q] then taking["work" .. q] = true; return "open" end
			return nil
		end
		if ready(q) then return "done" end
		if greySkip(goal) then return nil end
		local objs = objectives(q)
		local o = goal.num and objs and objs[goal.num]
		if o and (o.finished or (goal.min and (tonumber(o.numFulfilled) or 0) >= goal.min)) then return "done", o end
		taking["work" .. q] = true
		return "open", o
	end
	for _, a in ipairs(k == "N" and step or {}) do if a.k == "A" and ns.Chance[a.q] and a.who and goal.text:find(a.who, 1, true) then return nil end end
	if k == "N" and goal.num and goal.text:find("^If it drops") and (completed(goal.num) or onQuest(goal.num)) then return nil end -- it did
	local path = k == "N" and goal.text:match("^Learn the flight path: (.+)$")
	if path then
		for id, t in pairs(ns.Taxi) do
			if (t[5] == path or "The " .. t[5] == path) and ns.db.taxi[id] then return "done" end
		end
	end
	if k == "N" and goal.item and itemCount(goal.item) >= (goal.min or 1) then return "done" end
	if k == "C" then -- things to gather first, for a quest that uses them up
		if completed(q) or ready(q) then return "done" end
		-- Bought ahead, for a later quest of a line that is begun: in passing, never worth going back for.
		if goal.pre then
			if itemCount(goal.item) >= (goal.min or 1) then return "done" end
			return any(goal.pre, onQuest) and ns.Near(goal, 900) and "open" or nil
		end
		if not onQuest(q) then
			if goal.who and itemCount(goal.item) >= (goal.min or 1) then return "done" end
			return taking[q] and "open" or goal.who and "info" or nil -- a shop can be visited before the quest
		end
		if greySkip(goal) then return nil end
		local objs = objectives(q)
		local o = goal.num and objs and objs[goal.num]
		local need = goal.min or 1
		if o then
			local wants, got = tonumber(o.numRequired) or need, tonumber(o.numFulfilled) or 0
			if wants < need then -- one for each of several: a feather for each nest
				wants, got = 0, 0
				for _, p in ipairs(objs) do wants, got = wants + (tonumber(p.numRequired) or 0), got + (p.finished and tonumber(p.numRequired) or tonumber(p.numFulfilled) or 0) end
			end
			if o.finished and wants < need then return "done" end
			if o.finished and got >= wants then return "done" end
			if wants >= need then need = math.min(need, math.max(1, wants - got)) end
		end
		local have = itemCount(goal.item)
		return have >= need and "done" or "open", { text = need > 1 and ("%d/%d %s"):format(math.min(have, need), need, goal.text:gsub("^Collect ", ""):gsub("^Buy ", "")) or "" }
	end
	if k == "W" then -- a waypoint of a quest's way: the step is passed on arrival (ns.Reached)
		return completed(q) and "done" or onQuest(q) and "open" or nil
	end
	if k == "H" then -- bind the Hearthstone at an inn, while a quest is on the way to where it is wanted
		if q and completed(q) then return "done" end
		if q and not onQuest(q) then return nil end
		if ns.Home(goal.text) then return "done" end
		if q then return "open" end
		-- The route's own homes: worth doing in passing, never worth going back for.
		return ns.db.setHome and not ns.again and ns.Near(goal, 700) and "open" or "info"
	end
	if goal.num and goal.text:find("^Reach level") then
		if ns.level >= goal.num then return "done" end
		-- No reason to stand still: other work gives that level, see `later`. A step that is there to top up says so itself.
		if not ns.gates and not ns.isClass and not ns.isDungeon and not (step.cond or ""):find("l%d") then return "later" end
	end
	if k == "N" then -- "Fly to Thunder Bluff": there already
		local to = goal.text:match("^Fly to (.+)$")
		for _, n in pairs(to and ns.Taxi or {}) do
			if n[5] == to then
				local ok, x, y, _, c = pcall(UnitPosition, "player")
				x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
				if x and y and c == n[1] and (n[2] - x) ^ 2 + (n[3] - y) ^ 2 < 250000 then return "done" end
				break
			end
		end
	end
	return "info"
end

-- Whether the Hearthstone is bound at a place of the routes. The game may call it by another name
-- (a quarter of the city): that name is learned when the player binds there.
function ns.Home(place)
	local b = ns.Bind()
	return b ~= nil and (b == place or b == "The " .. place or (ns.db.homes and ns.db.homes[place] == b)) or false
end
function ns.Bound()
	if ns.homing then
		ns.db.homes = ns.db.homes or {}
		ns.db.homes[ns.homing.place] = ns.Bind()
		ns.homing = nil
	end
	for _, r in ipairs(ns.rows or {}) do
		if r.goal.k == "H" and r.state == "open" and ns.Near(r.goal, 60) then
			ns.db.homes = ns.db.homes or {}
			ns.db.homes[r.goal.text] = ns.Bind()
		end
	end
end
function ns.Bind() return GetBindLocation and readable(GetBindLocation()) or nil end

-- The section wants the Hearthstone kept for later: a bind step whose errand is not over.
function ns.KeepStone()
	for _, step in ipairs(ns.steps or {}) do
		for j = 1, #step do
			if step[j].k == "H" and step[j].q and onQuest(step[j].q) then return true end
		end
	end
	return false
end

local function look(step)
	local open, rows, taking, giving = 0, {}, {}, {}
	step.later = nil
	for i = 1, #step do
		local goal = step[i]
		local s, o = state(goal, step, taking, giving)
		if s == "open" and step.later and step.class then s = nil end -- the rest of that trip
		if s == "open" then open = open + 1 end
		if s == "later" then step.later = goal
		elseif s and s ~= "low" then rows[#rows + 1] = { goal = goal, state = s, obj = o } end
	end
	return open, rows
end

-- Hunts spread over a whole zone are not a place to go: they are done on the way to other work.
local yards
local function close(a, b, within) -- within 800 yards of each other, anywhere
	within = (within or 800) ^ 2
	local v, w = ns.Points(a), ns.Points(b)
	if not (v and w) or v.c ~= w.c then return false end
	for i = 1, #v, 2 do
		for j = 1, #w, 2 do
			if (v[i] - w[j]) ^ 2 + (v[i + 1] - w[j + 1]) ^ 2 < within then return true end
		end
	end
	return false
end
local function unfinished(q) return onQuest(q) and not ready(q) end
-- Marks a step's rows: `along` for such a hunt, `wait` for what has to come after it. The rest is
-- work with a place of its own; those rows are returned first, or nil when there are none.
local function sort(rows)
	local main, along, later = {}, {}, {} -- later: quests that can only be taken after the hunt
	local function blocked(q) return later[q] or unfinished(q) end
	for _, r in ipairs(rows) do
		local g = r.goal
		if r.state == "open" then
			if g.k == "O" and g.roam and onQuest(g.q) then r.along = true
			elseif g.k == "T" and unfinished(g.q) or g.q and later[g.q] then r.wait = true
			elseif g.k == "A" and ((g.pre and any(g.pre, blocked)) or (g.all and any(g.all, blocked))) then
				r.wait, later[g.q] = true, true
			end
		end
	end
	local place = false
	for _, r in ipairs(rows) do
		if r.along then along[#along + 1] = r else main[#main + 1] = r end
		if r.state == "open" and not r.along and not r.wait then place = true end
	end
	return place and main or nil, along
end
local function plain(rows) for _, r in ipairs(rows) do r.along, r.wait = nil, nil end end

-- The step to lead to instead of step i while its hunts go on beside it: -> step, rows.
local work -- the step such work was found in

-- Quests to take beside the place of step j's goal, for work at that same place: those first.
local function pickup(i, j, next, goal)
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	for k = i + 1, j - 1 do
		local before = ns.steps[k]
		if not ns.db.skip[k] and applies(before) and not before.flags:find("[LG]") then
			local _, first = look(before)
			for _, r in ipairs(first) do
				local a = r.goal
				if r.state == "open" and a.k == "A" and (questLevel(a.q) or 1) <= ns.level + 3
					and (close(a, goal, 500) or x and y and c and (yards(a, c, x, y) or 1e6) < 400) then -- there, or right here
					for _, g in ipairs(ns.steps[j]) do
						if g.k == "O" and g.q == a.q then return k, first end
					end
				end
			end
		end
	end
	return j, next
end

local function lead(i, rows)
	if not ns.db.roam or ns.hold == i then return i, rows end
	local main, along = sort(rows)
	if #along == 0 then plain(rows); return i, rows end
	local at = i
	if not main then
		local ok, x, y, _, c = pcall(UnitPosition, "player")
		x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
		for j = i + 1, #ns.steps do
			local step = ns.steps[j]
			if not ns.db.skip[j] and applies(step) and not step.flags:find("[LG]") then
				local _, next = look(step)
				local fits = false
				for _, r in ipairs(next) do
					local g = r.goal
					if r.state == "open" and g.k == "O" and not g.roam and onQuest(g.q)
						and (questLevel(g.q) or 1) <= ns.level + 2 and not (x and y and c and (yards(g, c, x, y) or 1e6) > 1500) then
						for _, a in ipairs(along) do if close(a.goal, g) then fits = g; break end end
						if fits then break end
					end
				end
				if fits then
					j, next = pickup(i, j, next, fits)
				end
				if fits then
					local more
					main, more = sort(next)
					if main then
						at, work = j, j
						for _, r in ipairs(more) do along[#along + 1] = r end
						break
					end
				end
			end
		end
		if not main then plain(rows); return i, rows end -- nothing else near: the hunt is the work
	end
	for _, r in ipairs(along) do main[#main + 1] = r end
	return at, main
end

-- Yards from (x, y) to the nearest place of a goal, or nil on another continent.
function yards(goal, c, x, y)
	local v = ns.Points(goal)
	if not v or v.c ~= c then return nil end
	local best
	for i = 1, #v, 2 do
		local d = (v[i] - x) ^ 2 + (v[i + 1] - y) ^ 2
		if not best or d < best then best = d end
	end
	return best and best ^ 0.5
end
function ns.Near(goal, within)
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local d = x and y and c and yards(goal, c, x, y)
	return d and d < within or false
end
local GROUND, LEAVING, GONE = 350, 650, 800 -- inside a hunt's grounds; well outside them; given up

-- Whether the rest of the section leads back into a hunt's grounds: work there for a quest in the log,
-- or for one that will be taken further on.
local function comesBack(hunt, i)
	local gives, sure = {}, {} -- quest -> the goal that takes it
	for j = i, #ns.steps do
		local step = ns.steps[j]
		if not ns.db.skip[j] and applies(step) then
			for k = 1, #step do if step[k].k == "A" then gives[step[k].q] = gives[step[k].q] or step[k] end end
		end
	end
	local function will(q)
		if completed(q) then return false end
		if onQuest(q) then return not grey(q) end
		if sure[q] ~= nil then return sure[q] end
		sure[q] = false -- and no going round in circles
		local g = gives[q]
		if not g or (g.min and ns.level + 1 < g.min) or greySkip(g) or below(g) then return false end
		local function had(p) return completed(p) or will(p) end
		if g.shut and any(g.shut, function(p) return completed(p) or onQuest(p) end) then return false end
		if g.pre and not any(g.pre, had) then return false end
		if g.all and any(g.all, function(p) return not had(p) end) then return false end
		sure[q] = true
		return true
	end
	for j = i, #ns.steps do
		local step = ns.steps[j]
		if not ns.db.skip[j] and applies(step) then
			for k = 1, #step do
				local g = step[k]
				if g.q and g.q ~= hunt.q and not g.roam and (g.k == "A" or g.k == "O" or g.k == "T") and will(g.q)
					and not (g.k == "O" and ready(g.q)) and not (g.k == "A" and onQuest(g.q)) then
					-- the same map only: Thunder Bluff is above the plains, not on them
					local v = g.mapf:match("%d+e?$") and g.mapf:match("(%d+)e?$") == hunt.mapf:match("(%d+)e?$") and ns.Points(g)
					for n = 1, v and #v or 0, 2 do
						local d = yards(hunt, v.c, v[n], v[n + 1])
						if d and d < GROUND then return true end
					end
				end
			end
		end
	end
	return false
end

-- Hunts of other quests in the log, wherever the route has them. One whose grounds lie around where the
-- step leads is done on the way. One the player stands in the middle of, when the step leads well away
-- from it, comes first, unless the route comes back here anyway. -> step, rows, hints
-- Work begun beside a hunt is finished while the player is still there, also when the hunt is done first.
local function stay(i, rows)
	if not work or not ns.db.roam or ns.hold == i then return nil end
	if work <= i then work = nil; return nil end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) then return nil end
	for _, r in ipairs(rows) do -- not when the step itself has work right here
		if r.state == "open" and not r.goal.roam and ns.Points(r.goal) and (yards(r.goal, c, x, y) or 1e6) < 500 then return nil end
	end
	for j = work, math.min(work + 2, #ns.steps) do
		local step = ns.steps[j]
		if not ns.db.skip[j] and applies(step) and not step.flags:find("[LG]") then
			local _, next = look(step)
			for _, r in ipairs(next) do
				local g = r.goal
				if r.state == "open" and not g.roam and (g.k == "O" or g.k == "T") and onQuest(g.q)
					and (questLevel(g.q) or 1) <= ns.level + 2 and (yards(g, c, x, y) or 1e6) < 500 then
					work = j
					j, next = pickup(i, j, next, g)
					local main, more = sort(next)
					if main then
						for _, m in ipairs(more) do main[#main + 1] = m end
						for _, m in ipairs(rows) do
							if m.state == "open" and m.goal.roam and onQuest(m.goal.q) then m.along = true; main[#main + 1] = m end
						end
						return j, main
					end
				end
			end
		end
	end
end

-- The way leads back to town, to hand in and take quests, and there is other work of the log about as near:
-- that first, so that it is all handed in at once.
local ahead -- the step of that work
local function begun(q) -- some of it is done: a reason to finish it before moving on
	local o = QL.GetQuestObjectives and QL.GetQuestObjectives(q)
	for _, l in ipairs(type(o) == "table" and o or {}) do
		if (tonumber(readable(l.numFulfilled)) or 0) > 0 then return true end
	end
	return false
end
local function full() -- no room for loot: to town
	local B, free, slots = C_Container, 0, 0
	for bag = 0, B and B.GetContainerNumSlots and B.GetContainerNumFreeSlots and 4 or -1 do
		local n, kind = B.GetContainerNumFreeSlots(bag)
		if readable(kind) == 0 or readable(kind) == nil then free, slots = free + (tonumber(readable(n)) or 0), slots + (tonumber(readable(B.GetContainerNumSlots(bag))) or 0) end
	end
	return slots > 0 and free <= 1, free
end
local told -- what the window says about the bags now
function ns.RoomChanged() -- there is room again, or no more
	local low, free = full()
	local now = low and free or nil
	if now == told then return false end
	told = now
	return true
end
-- A quest to take in town for work on the very ground of that hunt: town first, then all of it in one go.
local function givesMore(rows, hunt, j)
	local step = ns.steps[j] -- the route does both at one stop
	for _, r in ipairs(rows) do
		local a = r.goal
		if r.state == "open" and a.k == "A" and not r.along and (questLevel(a.q) or 1) <= ns.level + 3 then
			for k = 1, #step do if step[k].k == "O" and step[k].q == a.q and not step[k].roam and close(step[k], hunt, 500) then return a end end
		end
	end
	return nil
end
-- Said the whole way to town, so that it is clear why the hunt is left and that the route comes back to it.
local function comeBack(i, rows)
	if not ns.db.first then return nil end
	for j = i + 1, math.min(i + 6, #ns.steps) do
		local step = ns.steps[j]
		if not ns.db.skip[j] and applies(step) and not step.flags:find("[LG]") then
			for k = 1, #step do
				local g = step[k]
				if g.k == "O" and not g.roam and unfinished(g.q) and state(g, step, {}, {}) == "open" then
					local a = givesMore(rows, g, j)
					if a then
						local what = g.text:match("^%a+ (.-) x%d+") or g.text
						return ("|cff7fd4ffYou go back later:|r take %s in town first. It is for the same place as %s, so you finish both together."):format(a.text, what)
					end
				end
			end
		end
	end
end
-- After a dungeon its hand-ins lie in several zones, in no order of their own: first what can be handed in right here.
local function round(i, rows)
	if not ns.isDungeon or ns.hold == i or not ns.steps[i].title:find("^Hand in") then return nil end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) then return nil end
	local function nearest(l)
		local d
		for _, r in ipairs(l) do
			local n = r.state == "open" and (r.goal.k ~= "T" or ready(r.goal.q)) and ns.Points(r.goal) and yards(r.goal, c, x, y)
			if n and (not d or n < d) then d = n end
		end
		return d or 1e6
	end
	local best, list, d = nil, nil, nearest(rows)
	if d < 700 then return nil end
	d = 700
	for j = i + 1, #ns.steps do
		local step = ns.steps[j]
		if step.title:find("^Hand in") and not ns.db.skip[j] and applies(step) then
			local _, next = look(step)
			local n = nearest(next)
			if n < d then best, list, d = j, next, n end
		end
	end
	return best, list
end
local function before(i, rows)
	local was = ahead
	ahead = nil
	if full() then return nil end
	if not ns.db.first or ns.hold == i or ns.isClass or ns.isDungeon then return nil end
	local town
	for _, r in ipairs(rows) do
		if r.state == "open" and not r.goal.roam then
			if r.goal.k ~= "T" and r.goal.k ~= "A" then return nil end
			if r.goal.class then return nil end
			town = town or ns.Points(r.goal) and r.goal
		end
	end
	if not town then return nil end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) or (UnitOnTaxi and readable(UnitOnTaxi("player"))) then return nil end
	local home = yards(town, c, x, y)
	if not home or home < 400 or home > 3000 then return nil end
	local could, sorts, several = {}, {}, 0
	for j = i + 1, #ns.steps do
		local step = ns.steps[j]
		if not ns.db.skip[j] and applies(step) and not step.flags:find("[LG]") then
			local _, next = look(step)
			for _, r in ipairs(next) do
				local g = r.goal
				if r.state == "open" and g.k == "O" and not g.roam and onQuest(g.q) and (questLevel(g.q) or 1) <= ns.level + 2 then
					local d, v = yards(g, c, x, y), ns.Points(g)
					local back
					for n = 1, d and #v or 0, 2 do
						local w = yards(town, c, v[n], v[n + 1])
						if w and (not back or w < back) then back = w end
					end
					local wide = begun(g.q) and 2 or (was or work == j) and 1.6 or 1 -- once begun, it is kept
					local round = back and d + back - home -- what it costs in the end
					if back and d < home * 1.25 * wide and round < 1300 * wide then
						could[#could + 1] = { d = d, j = j, g = g, next = next, short = town.k ~= "T" or round < 600 or was and work == j, fair = d <= home and round <= home }
						if could[#could].fair and not sorts[g.q] then sorts[g.q], several = true, several + 1 end
					end
				end
			end
		end
	end
	-- With a hand-in waiting in town only a short way round is worth it, or a fair one for several quests at once.
	local best, at, goal, found
	for _, e in ipairs(could) do
		e.ok = not givesMore(rows, e.g, e.j) and (e.short or e.fair and several > 1)
		if e.ok and (not best or e.d < best) then best, at, goal, found = e.d, e.j, e.g, e.next end
	end
	for _, e in ipairs(could) do -- about as near, and earlier on the route: in its order, so that nothing on the road is left behind
		if e.ok and at - e.j > 0 and at - e.j <= 3 and e.d < best + 300 then at, goal, found = e.j, e.g, e.next end
	end
	if not at then return nil end
	work = at
	at, found = pickup(i, at, found, goal)
	local main, more = sort(found)
	if not main then return nil end
	for _, m in ipairs(more) do main[#main + 1] = m end
	ahead = at
	return at, main
end

-- The next stop is a long way off, and there is work of the log right here: that first, or it takes the whole way again.
local FAR = 1500
local function distant(rows)
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	for _, r in ipairs(x and y and c and rows or {}) do
		if r.state == "open" and not r.goal.roam and ns.Points(r.goal) then return (yards(r.goal, c, x, y) or 1e6) >= FAR end
	end
	return false
end
local function here(i, rows)
	if not ns.db.first or ns.hold == i or ns.isClass or ns.isDungeon then return nil end
	local packed = full() -- then only what needs no room: enemies to kill, and what is to be handed in
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) or (UnitOnTaxi and readable(UnitOnTaxi("player"))) then return nil end
	local place
	for _, r in ipairs(rows) do
		if r.state == "open" and not r.goal.roam and ns.Points(r.goal) then
			if r.goal.class then return nil end
			place = place or r.goal
		end
	end
	local far = place and (yards(place, c, x, y) or 1e6)
	if not far or far < FAR then return nil end
	local could = {}
	for j = 1, #ns.steps do
		local step = ns.steps[j]
		if j ~= i and not ns.db.skip[j] and applies(step) and not step.flags:find("[LG]") then
			local _, next = look(step)
			for _, r in ipairs(next) do
				local g = r.goal
				if r.state == "open" and not r.goal.class and onQuest(g.q or 0) and (questLevel(g.q) or 1) <= ns.level + 2 and (g.k == "O" and not (packed and not g.text:find("^Kill")) or g.k == "T" and ready(g.q)) then
					local d = yards(g, c, x, y)
					-- Animals all over a zone are for on the way, unless the way leaves that zone.
					if g.roam and d and ns.Points(g).map == ns.Points(place).map then d = nil end
					local reach = g.k == "T" and math.min(1600, far / 3) or work == j and 1200 or 800 -- once begun, it is kept
					-- What is to be handed in waits until the work round here is done.
					if d and d < reach then could[#could + 1] = { d = d + (g.k == "T" and d > 300 and 2000 or 0), j = j, g = g, next = next } end
				end
			end
		end
	end
	local best
	for _, e in ipairs(could) do if not best or e.d < best.d then best = e end end
	if not best then return nil end
	for _, e in ipairs(could) do if e.j < best.j and best.j - e.j <= 3 and e.d < best.d + 300 then best = e end end
	work = best.j
	if best.g.roam then
		local list = {}
		for _, r in ipairs(best.next) do
			if r.goal == best.g then table.insert(list, 1, r) elseif r.state == "open" and r.goal.k == "O" and onQuest(r.goal.q) then r.along = true; list[#list + 1] = r end
		end
		ahead = best.j
		return best.j, list
	end
	local at, found = best.j, best.next
	if best.j > i then at, found = pickup(i, best.j, best.next, best.g) end
	local main, more = sort(found)
	if not main then return nil end
	for _, m in ipairs(more) do main[#main + 1] = m end
	ahead = at
	return at, main
end
local function short(title) return (title:gsub(":.*$", "")) end -- the place alone
local passed = {} -- hunts the player chose to leave
local function around(i, at, rows, hints)
	local before = ns.hunt
	ns.hunt = nil
	if not ns.db.roam then return at, rows, hints end
	local place, have = nil, {}
	for _, r in ipairs(rows) do
		if r.goal.q then have[r.goal.q .. ":" .. (r.goal.num or 0)] = true end
		if not place and r.state == "open" and not r.along and not r.wait and ns.Points(r.goal) then place = r.goal end
	end
	if not place then return at, rows, hints end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) or (UnitOnTaxi and readable(UnitOnTaxi("player"))) then x = nil end
	local first, firstAt, firstD, extra, later
	for j = 1, #ns.steps do
		local step = ns.steps[j]
		if j ~= at and not ns.db.skip[j] then
			local hunts = false
			for k = 1, #step do
				local g = step[k]
				if (g.roam or x and g.area) and g.k == "O" and not have[g.q .. ":" .. (g.num or 0)] and onQuest(g.q) then hunts = true; break end
			end
			if hunts and applies(step) then
				local _, more = look(step)
				for _, r in ipairs(more) do
					local g = r.goal
					local key = (g.q or 0) .. ":" .. (g.num or 0)
					-- A camp counts only when passing right by it.
					local camp = not g.roam and (x and g.area and yards(g, c, x, y) or 1e9) or 0
					if r.state == "open" and camp < 200 and g.k == "O" and not have[key] and onQuest(g.q) then
						local d = x and ns.hold ~= i and not passed[key] and (questLevel(g.q) or 1) <= ns.level + 2 and yards(g, c, x, y)
						local lead = false
						if d and d < (key == before and GONE or GROUND) then
							local v, away = ns.Points(place), nil
							if v.c == c then
								for n = 1, #v, 2 do
									local w = yards(g, c, v[n], v[n + 1])
									if not away or w < away then away = w end
								end
							end
							lead = not away or away > LEAVING
							if lead and comesBack(g, i) then lead, later = false, true; r.back = true end
						end
						if lead and (not first or d < firstD) then first, firstAt, firstD = r, j, d end
						if lead or r.back or (d and d < 800) or close(place, g) then
							have[key], r.along, r.extra = true, true, true
							extra = extra or {}
							if #extra < 4 then extra[#extra + 1] = r end
						end
					end
				end
			end
		end
	end
	if not extra then return at, rows, hints end
	if not first then
		for _, r in ipairs(extra) do rows[#rows + 1] = r end
		if later then hints[#hints + 1] = "No need to finish the hunt now: you come back here later." end
		return at, rows, hints
	end
	first.along, first.extra = nil, nil
	local list = { first }
	for _, r in ipairs(extra) do if r ~= first then list[#list + 1] = r end end
	ns.hunt = first.goal.q .. ":" .. (first.goal.num or 0)
	local name = ns.steps[at].title
	return firstAt, list, name ~= "" and { "After that: " .. short(name) } or {}
end

-- A finished quest whose hand-in is close by, or nearly on the line to where the step leads, though the route has it
-- at a later stop: that first. What the same person offers next is taken with it. -> step, rows, hints
local NEAR, ASIDE = 220, 130 -- yards from the player; yards longer than going straight (or a sixth of a long way)
local led, late = {}, nil -- quests it led to the hand-in of; the one it leads to
-- Finished quests whose hand-in this section doesn't know: it comes in another one, much later perhaps.
-- Handed in inside a dungeon (inside.py): no way leads there without a group.
local INSIDE = ",1098,1144,2278,2284,2945,2951,2952,3373,3446,3447,3523,3525,3802,3981,4003,4083,4201,4601,4602,4605,4606,4742,4743,4867,4981,4982,5125,5463,5518,5525,5528,5722,7044,7046,7461,7463,7498,7499,7500,7501,7502,7503,7504,7505,7506,7507,7508,7703,7761,7877,8945,8948,8949,8950,84555,96335,96987,"
local function within() return IsInInstance and readable((IsInInstance())) and true or false end
local others = {} -- quest -> a step with the hand-in alone, or false
local function foreign()
	local out = {}
	for n = 1, QL.GetNumQuestLogEntries and QL.GetNumQuestLogEntries() or 0 do
		local info = QL.GetInfo and QL.GetInfo(n)
		local q = info and not info.isHeader and readable(info.questID)
		if q and ready(q) and (ns.db.dungeons or within() or not INSIDE:find("," .. q .. ",", 1, true)) then
			local mine = false
			for _, step in ipairs(ns.steps) do
				for k = 1, #step do if step[k].k == "T" and step[k].q == q then mine = true; break end end
				if mine then break end
			end
			if not mine and others[q] == nil then
				others[q] = false
				for _, g in pairs(G) do
					local line = g.q:find("," .. q .. ",", 1, true) and g.s:match("\n(T\t" .. q .. "\t[^\n]+)")
					local f = line and split(line)
					if f and allows(f[10], ns.class) and allows(f[11], ns.race) then
						local step = { flags = "", title = f[12]:match("|(.*)$") or "", note = "", class = false }
						step[1] = row(f, step)
						-- And what the same one has next.
						for l in g.s:gmatch("\n(A\t[^\n]+)") do
							local a = split(l)
							if ("," .. a[5] .. ","):find("," .. q .. ",", 1, true) and allows(a[10], ns.class) and allows(a[11], ns.race) then
								a = row(a, step)
								if a.npc and a.npc == step[1].npc and not (step[2] and step[2].q == a.q) then step[#step + 1] = a end
							end
						end
						others[q] = step
						break
					end
				end
			end
			if not mine and others[q] then out[#out + 1] = others[q] end
		end
	end
	for q in pairs(led) do -- just handed in: what comes next from the same one
		if others[q] and others[q][2] and completed(q) then out[#out + 1] = others[q] end
	end
	return out
end
-- Who walks along with the player for the quest of step `at` right now, or nil.
function ns.Escort(at)
	local step = ns.steps and ns.steps[at]
	local all = step and walkers[ns.steps]
	if not all then return nil end
	for k = 1, #step do
		local q = step[k].q
		local who = step[k].k == "O" and all[q]
		if who and onQuest(q) and not ready(q) and not (QL.IsFailed and readable(QL.IsFailed(q))) then return who end
	end
end
-- On the way with somebody, and the route knows no more than where he was met: nothing to point at but himself.
function ns.Led(target)
	if not ns.Escort(ns.cur) then return false end
	for _, g in ipairs(ns.steps[ns.cur]) do
		local w = g.k == "A" and onQuest(g.q) and walkers[ns.steps][g.q] and ns.Points(g)
		if w and w.c == target.c and (w[1] - target[1]) ^ 2 + (w[2] - target[2]) ^ 2 < 2500 then return true end
	end
	return false
end
local function byTheWay(i, at, rows, hints)
	late, ns.handin = ns.handin, nil
	if ns.Escort(at) then return at, rows, hints end -- stay with him
	if not ns.db.passing or ns.isDungeon or ns.isClass then return at, rows, hints end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local land = nil
	if UnitOnTaxi and readable(UnitOnTaxi("player")) then -- in the air: from where it lands
		land = ns.flying and ns.Taxi[ns.flying.to]
		if not land then return at, rows, hints end
		c, x, y = land[1], land[2], land[3]
	end
	if not (x and y and c) then return at, rows, hints end
	local place
	for _, r in ipairs(rows) do
		if r.state == "open" and not r.along and not r.wait and ns.Points(r.goal) then place = r.goal; break end
	end
	local there = place and yards(place, c, x, y) -- nil: on another continent, or nowhere
	local best, bestAt, bestD, air
	local guests = foreign()
	for j = 1 - #guests, #ns.steps do -- earlier ones too: a quest taken late, or once more
		local step = j < 1 and guests[1 - j] or ns.steps[j]
		if j < 1 or j ~= at and j ~= i and not ns.db.skip[j] and applies(step) then
			for k = 1, #step do
				local g = step[k]
				local d = (g.k == "T" or g.k == "A") and not passed["T" .. g.q] and ns.Points(g) and yards(g, c, x, y)
				local go = false
				local how = d and g.k == "T" and onQuest(g.q) and ready(g.q) and state(g, step, {}, {})
				if how == "info" and d < 200 and (not there or d < there or there > 1200) then go = true -- grey, but right beside: it frees the log and the bag
				elseif how == "open" and (not there or d < there or not land and there > 1200) then
					go = d < NEAR or there and d < 400 and d < there / 3 or false
					if not go and not land and place and (not there or there > 1200) and ns.Leaving(c, x, y, ns.Points(g), ns.Points(place)) then go = true end -- beside the flight master one goes to anyway
					if not go and not land and there and there > 1200 and ns.Stopover(c, x, y, ns.Points(g), ns.Points(place)) then go, air = true, g end
					if not go and there and d < 1500 and d < there then
						local v, on = ns.Points(g), nil
						for n = 1, #v, 2 do local w = yards(place, c, v[n], v[n + 1]); if w and (not on or w < on) then on = w end end
						go = on and d + on - there < (there > 1200 and there / 6 or ASIDE)
					end
				elseif d and g.k == "A" and d < 40 and (not there or d < there) and g.pre and state(g, step, {}, {}) == "open" then
					for n = 1, #step do -- he has just been handed in the one before it
						local t = step[n]
						if t.k == "T" and t.npc == g.npc and led[t.q] and completed(t.q) and any(g.pre, function(p) return p == t.q end) then go = true end
					end
				end
				if go and late == "T" .. g.q then d = d * 0.6 end -- no wavering between two in the same town
				if go and (not best or d < bestD) then best, bestAt, bestD = g, j, d end
			end
		end
	end
	if not best then return at, rows, hints end
	ns.handin, led[best.q] = "T" .. best.q, true
	if bestAt < 1 then ns.steps[0], bestAt = guests[1 - bestAt], 0 end -- shown like a step, but none of the route
	local list = {}
	for _, r in ipairs(select(2, look(ns.steps[bestAt]))) do
		if r.state == "info" and r.goal == best then r.state = "open" end
		if r.state == "open" and (r.goal == best or r.goal.k ~= "O" and r.goal.npc and r.goal.npc == best.npc) then list[#list + 1] = r end
	end
	local name = ns.steps[at].title
	local more = name ~= "" and { "After that: " .. short(name) } or {}
	if land then table.insert(more, 1, "Do this when you land.") end
	if air == best then table.insert(more, 1, "A stop on the way: it costs little more time in the air.") end
	return bestAt, list, more
end

-- The first step at or after `from` with quest work to do now, with the travel hints and
-- along-the-way goals passed since the last one.
-- Steps that wait for a level: the route goes on without them and comes back when it is reached.
local function waiting()
	local l = ns.db.later
	if type(l) ~= "table" or l.id ~= ns.db.id then l = { id = ns.db.id }; ns.db.later = l end
	return l
end
function ns.Find(from)
	local steps, hints = ns.steps, {}
	local trip = false -- the class steps right behind such a step belong to the same journey
	for i = from, #steps do
		local step = steps[i]
		if trip and not step.class then trip = false end
		if not trip and not ns.db.skip[i] and applies(step) then
			step.later = nil
			local open, rows = look(step)
			if step.later then
				waiting()[i] = step.later.num
				if open == 0 and step.class then trip, hints = true, {} end
			end
			if open > 0 then
				if not step.flags:find("L", 1, true) then
					local at, list = stay(i, rows)
					if at then ahead = distant(rows) and at or nil else at, list = before(i, rows) end
					if not at then at, list = here(i, rows) end
					if not at then at, list = round(i, rows) end
					local back = not at and comeBack(i, rows)
					if back then hints[#hints + 1] = back end
					if ahead then
						local on = work and work ~= ahead and steps[work] or step -- a quest to take first, for work close by
						if on.title ~= "" then hints = { "After that: " .. short(on.title) } end
					end
					if not at then at, list = lead(i, rows) end
					if full() then
						local kill = false
						for _, r in ipairs(list or rows) do if r.state == "open" and not r.along and not r.wait then kill = r.goal.text:find("^Kill") and true or false; break end end
						hints[#hints + 1] = (select(2, full()) == 0 and "|cffff5040Your bags are full.|r " or "|cffff9040Only 1 free bag slot.|r ") .. (kill and "Killing needs no room, but sell or throw away something soon." or "Sell or throw away something soon.")
					end
					local more
					at, list, more = around(i, at, list, hints)
					at, list, more = byTheWay(i, at, list, more)
					return at, list, more, i
				end
				for _, r in ipairs(rows) do
					if r.state == "open" then hints[#hints + 1] = "Along the way: " .. (r.obj and r.obj.text or r.goal.text) end
				end
			else
				local quest = false
				for j = 1, #step do if step[j].k ~= "N" then quest = true end end
				if not quest then
					for _, r in ipairs(rows) do
						if r.state == "info" then hints[#hints + 1] = r.goal.text end
					end
				else -- quest work done here: what led to it is behind the player
					for _, r in ipairs(rows) do
						if r.state == "done" then hints = {}; break end
					end
				end
			end
		end
	end
	return nil, nil, hints
end

-- The section for the character's level, following the route from its own start.
function ns.Suggest()
	local id
	for k, g in pairs(G) do
		if g.cat == "Leveling" and g.r == ns.race then id = k end
	end
	if not id then return nil end
	while id and G[id].b <= ns.level and G[id].n do id = G[id].n end
	return id
end

-- The quest log now: { q, title, where } with where = "grey", or the quest's sections' id, or nil.
local function has(g, q) return g.q:find("," .. q .. ",", 1, true) ~= nil end
function ns.Log()
	local out = {}
	for i = 1, QL.GetNumQuestLogEntries and QL.GetNumQuestLogEntries() or 0 do
		local info = QL.GetInfo and QL.GetInfo(i)
		if info and not info.isHeader and not info.isHidden and info.questID then
			out[#out + 1] = { q = info.questID, title = info.title or ("Quest " .. info.questID), grey = grey(info.questID), info = info }
		end
	end
	return out
end

-- Quests that have failed: the time ran out, or who was to be kept alive died. Said once.
local warned = {}
function ns.CheckFailed()
	if not QL.IsFailed then return end
	for _, e in ipairs(ns.Log()) do
		local ok, bad = pcall(QL.IsFailed, e.q)
		if not ok or not readable(bad) then warned[e.q] = nil
		elseif not warned[e.q] then
			warned[e.q] = true
			local who
			for _, g in pairs(G) do who = who or g.s:match("\nA\t" .. e.q .. "\t[^\n]*|([^\t\n]+)\t") end
			ns.Alert(("%s has failed. Abandon it in your quest log%s."):format(e.title, who and ", then you can take it again from " .. who or ""))
		end
	end
end

-- What players have seen a quest give, for when the game does not say; and the trainers' own quests.
local SEEN = { [96875] = "gives a recipe: 6-slot reagent bag" }
local TRADE = { leatherworking = "96875,97558,2822,2854,2855,2856,2857,2858,2859,2860,5145,5146,5148", blacksmithing = "96874,2761,2762,2763,2764,2765",
	enchanting = "96873", alchemy = "95314,97242,97275,96988", engineering = "2842,2843,3633,3637,3638,3639,3642,3643",
	["first aid"] = "97539,92519,6623,6622", cooking = "93317,6611", fishing = "6608" }
function ns.TradeQuest(q)
	for name, list in pairs(TRADE) do if ("," .. list .. ","):find("," .. q .. ",", 1, true) then return name end end
end

-- Whether the character has a profession, by name. When the game can't say, it is taken for granted.
local LINES = { leatherworking = 165, tailoring = 197, engineering = 202, blacksmithing = 164, cooking = 185, alchemy = 171, ["first aid"] = 129, enchanting = 333, fishing = 356 }
local BOOKS = { "leatherworking", "tailoring", "engineering", "blacksmithing", "cooking", "alchemy", "first aid", "enchanting", "fishing" } -- the kinds of recipe
function ns.HasTrade(name)
	local line, known = LINES[name], false
	if not line then return true end
	if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
		local ok, i, r, m = pcall(C_SkillInfo.GetSkillLineInfoByID, line)
		if ok then
			known = true
			if type(i) == "table" then m = i.maxRank end
			if (tonumber(readable(m)) or 0) > 0 then return true end
		end
	end
	if GetProfessions and GetProfessionInfo then
		local all = { pcall(GetProfessions) }
		known = known or all[1]
		for i = 2, 7 do
			if all[1] and all[i] then
				local ok, _, _, _, _, _, _, id = pcall(GetProfessionInfo, all[i])
				if ok and readable(id) == line then return true end
			end
		end
	end
	return not known
end

-- The bag, or the recipe for a profession of the character, that a quest in the log gives, in words, or nil: worth having from a grey quest too. The game knows its own
-- rewards, sure ones and ones to choose from; the routes' list is asked as well. The second result: the game is
-- still fetching them.
function ns.BagReward(q)
	if SEEN[q] then return ns.HasTrade(ns.TradeQuest(q)) and SEEN[q] or nil end
	local instant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
	if not instant then return nil end
	local function bag(id)
		if type(id) ~= "number" then return nil end
		local ok, _, _, _, loc, _, class, sub = pcall(instant, id)
		if not ok then return nil end
		return (readable(class) == 1 or readable(loc) == "INVTYPE_BAG") and "gives a bag" or readable(class) == 9 and ns.HasTrade(BOOKS[readable(sub)]) and "gives a recipe" or nil
	end
	local late = false
	for _, w in ipairs({ { GetNumQuestLogRewards, GetQuestLogRewardInfo, "reward" }, { GetNumQuestLogChoices, GetQuestLogChoiceInfo, "choice" } }) do
		local ok, n = false, nil
		if w[1] then ok, n = pcall(w[1], q) end
		for i = 1, ok and tonumber(readable(n)) or 0 do
			local fine, name, id
			if w[2] then
				local _
				fine, name, _, _, _, _, id = pcall(w[2], i, q)
				name, id = fine and readable(name) or nil, fine and readable(id) or nil
			end
			if type(id) ~= "number" and GetQuestLogItemLink then
				local good, link = pcall(GetQuestLogItemLink, w[3], i, q)
				link = good and readable(link)
				id = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
			end
			if bag(id) then return bag(id) .. (name and name ~= "" and ": " .. name or "") end
			late = late or not id
		end
	end
	for id in (ns.GainText:match(";" .. q .. ":([%d,]+)") or ""):gmatch("%d+") do
		if bag(tonumber(id)) then
			local info = C_Item and C_Item.GetItemInfo or GetItemInfo
			local name = info and readable((info(tonumber(id))))
			return bag(tonumber(id)) .. (name and ": " .. name or "")
		end
	end
	if HaveQuestRewardData and not readable(HaveQuestRewardData(q)) then
		if C_TaskQuest and C_TaskQuest.RequestPreloadRewardData then pcall(C_TaskQuest.RequestPreloadRewardData, q) end
		late = true
	end
	return nil, late
end

-- What the game itself says a quest is, if it is one to keep. Whatever this client does not have is passed over.
local function marked(q, info)
	local function ask(t, name, ...)
		local fn = type(t) == "table" and t[name]
		if not fn then return nil end
		local ok, v = pcall(fn, ...)
		return ok and readable(v) or nil
	end
	local class = ask(C_QuestInfoSystem, "GetQuestClassification", q)
	local K = Enum and Enum.QuestClassification or {}
	local tag = ask(QL, "GetQuestTagInfo", q)
	tag = type(tag) == "table" and readable(tag.tagID) or nil
	if (tonumber(readable(info.campaignID)) or 0) > 0 or ask(C_CampaignInfo, "IsCampaignQuest", q) or class and class == (K.Campaign or 2) then return "campaign quest" end
	if ask(QL, "IsLegendaryQuest", q) or tag == 83 or class and class == (K.Legendary or 1) then return "legendary quest" end
	if ask(QL, "IsImportantQuest", q) or class and class == (K.Important or 0) then return "important quest" end
	if tag == 81 then return "dungeon quest" end
	if tag == 62 or tag == 88 or tag == 89 then return "raid quest" end
	if tag == 21 then return "class quest" end
end
-- The grey quests in the log, each with what speaks against dropping it: { q, title, why, lock }. Locked are
-- finished ones, class, dungeon and special quests, and any that leads to one of those or to a quest that is
-- still worth doing. Worked out only when the player asks for it.
function ns.GreyQuests()
	local list, sort, opens = {}, {}, {} -- quest -> the kind of section it is in; quest -> what it opens
	local names, part, zone = {}, {}, {} -- quest -> its title; the section it belongs to; whether that is a mere zone
	for _, g in pairs(G) do
		if allows(g.c, ns.class) then -- of any race: quests are taken all over
			for q in (g.cat ~= "Leveling" and g.q or ""):gmatch("%d+") do
				q = tonumber(q)
				if not sort[q] or sort[q] == "Leveling" then sort[q], part[q], zone[q] = g.cat, g.t, nil end
			end
			local mine = true
			for line in g.s:gmatch("[^\n]+") do
				local head = line:sub(1, 2)
				if head == "S\t" then
					local f = split(line)
					mine = allows(f[4], ns.class) and (f[4] ~= "" and "Class" or "all")
				elseif mine and (head == "A\t" or head == "T\t") then
					local f = split(line)
					local q = tonumber(f[2])
					if q and allows(f[10], ns.class) then
						local kind = (mine == "Class" or f[10] ~= "") and "Class" or g.cat
						if not sort[q] or sort[q] == "Leveling" and kind ~= "Leveling" then sort[q], part[q] = kind, g.t; zone[q] = g.cat == "Leveling" end
						names[q] = names[q] or f[12]:match("^[^|]+")
						for p in (head == "A\t" and f[5] .. "," .. f[6] or ""):gmatch("%d+") do
							p = tonumber(p)
							opens[p] = opens[p] or {}
							table.insert(opens[p], q)
						end
					end
				end
			end
		end
	end
	local function leads(q, seen) -- to a quest still to do that matters
		if seen[q] then return false end
		seen[q] = true
		for _, n in ipairs(opens[q] or {}) do
			if not completed(n) then
				if not grey(n) or sort[n] ~= "Leveling" then return n end
				local far = leads(n, seen)
				if far then return far end
			end
		end
		return false
	end
	local KIND = { Class = "class quest", Dungeon = "dungeon quest" }
	local function named(what, q) -- "class quest: Cure Poison"
		local t = part[q] and not zone[q] and part[q]:gsub(" %(Horde%)", "")
		return t and what .. ": " .. t or what
	end
	for _, e in ipairs(ns.Log()) do
		if e.grey then
			local kind, to = sort[e.q], leads(e.q, {})
			e.part, e.about = kind and part[e.q] or nil, {}
			-- The quest and all that follows from it, for what they give (ns.Gain).
			e.line = { e.q }
			local seen = { [e.q] = true }
			for _, q in ipairs(e.line) do -- grows as it goes
				for _, n in ipairs(opens[q] or {}) do
					if not seen[n] and not completed(n) then seen[n] = true; e.line[#e.line + 1] = n end
				end
			end
			e.names = names
			for _, o in ipairs(objectives(e.q) or {}) do
				local line = readable(o.text)
				if line and line ~= "" then e.about[#e.about + 1] = line end
			end
			if to then
				e.to = names[to]
				if e.to and sort[to] ~= "Leveling" then e.to = e.to .. " (" .. named(KIND[sort[to]] or "special quest", to) .. ")" end
			end
			if ready(e.q) then e.why = "finished: hand it in"
			elseif kind and kind ~= "Leveling" then e.why = named(KIND[kind] or "special quest", e.q)
			elseif marked(e.q, e.info) then e.why = marked(e.q, e.info)
			elseif ns.BagReward(e.q) then e.why = ns.BagReward(e.q)
			elseif to then e.why = names[to] and "needed for: " .. names[to] or "needed for a later quest"
			elseif QL.CanAbandonQuest and readable(QL.CanAbandonQuest(e.q)) == false then e.why = "can't be abandoned" end
			e.lock = e.why ~= nil
			if not kind and not e.lock then
				e.trade = ns.TradeQuest(e.q)
				e.why = e.trade and e.trade .. (ns.HasTrade(e.trade) and " quest: your call" or " quest, not your profession") or "not in Pathlight: your call"
			end
			list[#list + 1] = e
		end
	end
	return list
end
-- The best thing for this character among the rewards of a quest and of those after it: { link, quest, text }.
-- With Lootlight it is what that addon calls an upgrade; without it, only blue and better things count.
-- The second result says that the game is still fetching some of the items.
function ns.Gain(e)
	local info = C_Item and C_Item.GetItemInfo or GetItemInfo
	local judge = type(Lootlight) == "table" and Lootlight.Judge
	local best, waiting = nil, false
	for _, q in ipairs(info and e.line or {}) do
		for id in (ns.GainText:match(";" .. q .. ":([%d,]+)") or ""):gmatch("%d+") do
			local name, link, quality, _, _, _, _, _, loc = info(tonumber(id))
			name, link, quality, loc = readable(name), readable(link), readable(quality), readable(loc)
			if not name then
				waiting = true
				if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, tonumber(id)) end
			elseif loc and loc ~= "" and loc ~= "INVTYPE_NON_EQUIP_IGNORE" and loc ~= "INVTYPE_BAG" then
				local worth, text = nil, nil
				if judge then
					local ok, v = pcall(judge, link)
					if ok and v == false then waiting = true end
					if ok and v and v.kind == "up" and not v.slight and not (e.soon and v.later) then worth, text = v.pct or 1000, v.text end
				elseif (tonumber(quality) or 0) >= 3 then worth, text = quality, "rare or better" end
				if worth and (not best or worth > best.worth) then best = { worth = worth, link = link, quest = q ~= e.q and e.names[q] or nil, text = text } end
			end
		end
	end
	return best, waiting
end
-- The same for a quest about to be taken, following the chain: "Good for you: ..." or nil. Only with Lootlight,
-- and nothing that is more than a few levels off. Remembered for two minutes: gear and level change.
local worth = {}
function ns.Worth(q)
	if not ns.db.gain or type(Lootlight) ~= "table" or not Lootlight.Judge then return nil end
	local w = worth[q]
	if w and GetTime() < w.till then return w.text end
	local e, seen = { q = q, line = { q }, names = {}, soon = true }, { [q] = true }
	for _, p in ipairs(e.line) do -- grows as it goes
		for n in (ns.NextText:match(";" .. p .. ":([%d,]+)") or ""):gmatch("%d+") do
			n = tonumber(n)
			if not seen[n] and not completed(n) and #e.line < 40 then seen[n] = true; e.line[#e.line + 1] = n end
		end
	end
	local best, waiting = ns.Gain(e)
	local tries = waiting and (w and w.tries or 0) + 1 or 0
	local again = tries > 0 and tries < 6
	w = { till = GetTime() + (again and 0.5 or 120), tries = again and tries or 0 }
	worth[q] = w
	if best then
		local later = not ns.GainText:find(";" .. q .. ":[%d,]*" .. best.link:match("item:(%d+)") .. "[,;]")
		w.text = ("Good for you%s: %s (%s)"):format(later and ", later in this chain" or "", best.link, best.text)
	end
	if again then C_Timer.After(0.8, function() if ns.steps and ns.cur then ns.DrawText() end end) end
	return w.text
end
-- At the end of a section, what it began and is still to come: things for a higher level here, and chains that go on
-- in a later section and give something better. -> lines
function ns.Ahead()
	local out, mine = {}, G[ns.db.id]
	local seen = {}
	for i, n in pairs(waiting()) do
		local step = type(i) == "number" and n > ns.level and ns.steps[i]
		if step and step.title ~= "" and not ns.db.skip[i] and not seen[step.title] and applies(step) and look(step) == 0 then
			local undone = false
			for _, g in ipairs(step) do if g.q and not completed(g.q) then undone = true end end
			if undone then seen[step.title] = true; out[#out + 1] = { n, ("%s, from level %d."):format(step.title, n) } end
		end
	end
	for i, step in ipairs(ns.steps) do
		for _, g in ipairs(step) do
			local n = g.k == "A" and g.q and tonumber(g.min)
			if n and n > ns.level and n <= ns.level + 3 and not seen[g.q] and not seen[step.title] and not ns.db.skip[i] and applies(step) and not completed(g.q) and not onQuest(g.q) then
				seen[g.q] = true
				out[#out + 1] = { n, ("%s, from level %d."):format(g.text, n) }
			end
		end
	end
	for q in mine.q:gmatch("%d+") do
		if completed(tonumber(q)) then
			for n in (ns.NextText:match(";" .. q .. ":([%d,]+)") or ""):gmatch("%d+") do
				local id = tonumber(n)
				if not seen[id] and not completed(id) and not onQuest(id) and not has(mine, id) then
					seen[id] = true
					local at
					for _, g in pairs(G) do
						if g.cat == "Leveling" and allows(g.r, ns.race) and g.b >= ns.level and has(g, id) and (not at or g.a < at.a) then at = g end
					end
					local title = at and at.s:match("\nA\t" .. n .. "\t[^\n]-\t([^\t\n|]+)|")
					local good = title and ns.Worth(id)
					if good then out[#out + 1] = { at.a, ("%s goes on in %s (%d-%d). |cff4de06a%s|r"):format(title, at.t, at.a, at.b, good) } end
				end
			end
		end
	end
	table.sort(out, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
	local list = {}
	for i = 1, math.min(3, #out) do list[i] = out[i][2] end
	return list
end
-- Drops the quests of a list the player agreed to, one after the other; each is looked at once more.
function ns.Abandon(list, done)
	local i, n = 0, 0
	local function nextOne()
		i = i + 1
		local q = list[i] and list[i].q
		if not q then return done(n) end
		if onQuest(q) and grey(q) and not ready(q) and QL.SetSelectedQuest and QL.SetAbandonQuest and QL.AbandonQuest then
			local was = QL.GetSelectedQuest and QL.GetSelectedQuest()
			QL.SetSelectedQuest(q)
			QL.SetAbandonQuest()
			-- Never anything but the quest that is meant.
			if QL.GetAbandonQuest and readable(QL.GetAbandonQuest()) == q then QL.AbandonQuest(); n = n + 1 end
			if was and was ~= q and onQuest(was) then QL.SetSelectedQuest(was) end
		end
		C_Timer.After(0.3, nextOne)
	end
	nextOne()
end

-- Reads the quest log first and builds the path from it: the section near the character's level
-- that works on most of the quests in the log, from the first step with work for one of them.
function ns.Scan()
	local log, base = ns.Log(), ns.Suggest()
	local best, most = base, 0
	if base then for _, e in ipairs(log) do if not e.grey and has(G[base], e.q) then most = most + 1 end end end
	for id, g in pairs(G) do
		if g.cat == "Leveling" and allows(g.r, ns.race) and g.a <= ns.level + 1 and g.b >= ns.level - 1 then
			local n = 0
			for _, e in ipairs(log) do if not e.grey and has(g, e.q) then n = n + 1 end end
			if n > most or (n == most and n > 0 and id ~= base and best ~= base and id < best) then best, most = id, n end
		end
	end
	if not best then return end
	local db = ns.db
	db.id, db.pos, db.skip, ns.hold = best, 1, {}, nil
	passed, ns.hunt, work = {}, nil, nil
	ns.isClass, ns.isDungeon = false, false
	ns.steps = ns.Parse(best)
	for i, step in ipairs(ns.steps) do
		if applies(step) and not step.flags:find("[LG]") then
			local _, rows = look(step)
			for _, r in ipairs(rows) do
				if r.state == "open" and r.goal.k ~= "A" and r.goal.q and onQuest(r.goal.q) then db.pos = i; break end
			end
			if db.pos > 1 then break end
		end
	end
	ns.Refresh()
	return log
end

function ns.Open(id)
	if not G[id] then return end
	local db = ns.db
	db.id, db.pos, db.skip, ns.hold = id, 1, {}, nil
	work = nil
	ns.Load()
	-- A levelling section that begins far off, but has quests to take right here: begin with those.
	if G[id].cat ~= "Leveling" or not ns.cur then return end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) then return end
	local first
	for _, r in ipairs(ns.rows) do if r.state == "open" and r.goal.mapf ~= "" then first = yards(r.goal, c, x, y) or 1e6; break end end
	if not first or first < 1000 then return end
	for i = ns.cur + 1, math.min(ns.cur + 25, #ns.steps) do
		local step = ns.steps[i]
		if applies(step) then
			local _, rows = look(step)
			for _, r in ipairs(rows) do
				if r.state == "open" and r.goal.k == "A" and (yards(r.goal, c, x, y) or 1e6) < 300 then
					db.pos = i
					return ns.Refresh()
				end
			end
		end
	end
end

-- 0.26.4 put stops between others in one section (grow.py): what is kept by number moves along, once. Who is still at
-- Zoram'gar is led to them; who has gone on is not called back.
local GREW = { id = "horde/05-stonetalon-mountains", quest = 216, title = "Fly to Orgrimmar" }
function ns.Grown()
	local db = ns.db
	if db.grown then return end
	db.grown = true
	if db.id ~= GREW.id or db.pos == 1 and not next(db.skip) then return end
	local first, last
	for i, step in ipairs(ns.steps) do
		for _, g in ipairs(step) do if g.k == "A" and g.q == GREW.quest then first = first or i end end
		if first and not last and step.title == GREW.title then last = i end
	end
	if not last then return end
	local n, skip, giver = last - first, {}, ns.steps[first][1]
	for k, v in pairs(db.skip) do skip[type(k) == "number" and k >= first and k + n or k] = v end
	db.skip = skip
	if db.pos >= first then db.pos = ns.Near(giver, 2500) and first or db.pos + n end
	db.later, db.away = nil, nil
end
function ns.Load()
	ns.isClass, ns.isDungeon = G[ns.db.id].cat == "Class" or G[ns.db.id].cat == "Special", G[ns.db.id].cat == "Dungeon"
	ns.steps = ns.Parse(ns.db.id)
	ns.Grown()
	ns.Refresh()
end

ns.ready = ready
-- What a waypoint leads to: the next thing to do for the same quest.
function ns.Beyond()
	local cur = ns.cur and ns.steps[ns.cur]
	local w = cur and cur[1]
	if not w or w.k ~= "W" then return nil end
	for i = ns.cur + 1, math.min(ns.cur + 3, #ns.steps) do
		for _, g in ipairs(ns.steps[i]) do
			if g.q == w.q and g.k ~= "W" then return ns.Points(g), w.min end
		end
	end
end
-- Not to be handed in yet: not taken, or with something left to do. A plain delivery has nothing left.
function ns.Later(q) return not onQuest(q) or (objectives(q) ~= nil and not ready(q)) end

-- What is to be done now lies right here.
local function busy(rows)
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	if not (x and y and c) then return false end
	for _, r in ipairs(rows or {}) do
		if r.state == "open" and not r.along and not r.wait and ns.Points(r.goal) then return (yards(r.goal, c, x, y) or 1e6) < 400 end
	end
	return false
end
-- The first step whose level is reached by now and that is worth going back for: one for the class, or one close by.
local function due(rows)
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	local best
	for k, n in pairs(waiting()) do
		local step = type(k) == "number" and k < ns.db.pos and ns.level >= n and not (best and best < k) and ns.steps[k]
		if step and not ns.db.skip[k] and applies(step) then
			local _, list = look(step)
			for _, r in ipairs(list) do
				if r.state == "open" and r.goal.k == "A" and (r.goal.class or step.class or x and y and c and (yards(r.goal, c, x, y) or 1e6) < 800) then best = k end
			end
		end
	end
	if best and busy(rows) then return nil, best end
	return best
end
-- Somebody was out with another player when they came: five minutes later, still near, they are led back to him.
local function again(db)
	local a = db.away
	if not a or a.id == db.id and time() < a.at then return end
	db.away = nil
	local step = a.id == db.id and ns.steps[a.step]
	if not step or not db.skip[a.step] or ns.Escort(ns.cur) then return end
	for _, g in ipairs(step) do
		if g.k == "A" and walkers[ns.steps][g.q] and ns.Near(g, 1200) and not onQuest(g.q) and not completed(g.q) then
			db.skip[a.step] = nil
			db.pos = math.min(db.pos, a.step)
			return
		end
	end
end
-- He is still out and all that is left is far off: nobody flies away for five minutes. -> the step to wait at
local function waits(db, i, rows)
	local a = db.away
	if not a or a.wait or a.id ~= db.id or not i or i == a.step or not db.skip[a.step] then return end
	local far = false
	for _, r in ipairs(rows) do
		if r.state == "open" and not r.wait and ns.Points(r.goal) then
			if ns.Near(r.goal, 1200) then return end
			far = true
		end
	end
	for _, g in ipairs(far and ns.steps[a.step] or {}) do
		if g.k == "A" and walkers[ns.steps][g.q] and ns.Near(g, 1200) and not onQuest(g.q) and not completed(g.q) then return a.step end
	end
end
-- What a quest asks for and lies in the bank. -> its name, or nil
function ns.InBank(q)
	local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
	for _, o in ipairs(fn and QL.GetQuestObjectives and QL.GetQuestObjectives(q) or {}) do
		local text = readable(o.type) == "item" and readable(o.text)
		local name = type(text) == "string" and (text:match("^%d+/%d+ (.+)$") or text:match("^(.-):? *%d+/%d+$"))
		if name then
			-- By name the game only knows what it has seen since the login: so the number is kept.
			local ids = ns.db.itemIds or {}
			ns.db.itemIds = ids
			if not ids[name] and C_Item and C_Item.GetItemInfoInstant then ids[name] = tonumber(readable((C_Item.GetItemInfoInstant(name)))) end
			local what = ids[name] or name
			if (tonumber(readable(fn(what, true))) or 0) > (tonumber(readable(fn(what))) or 0) then return name end
		end
	end
end
-- Said in the tip of the quest while one can still fetch it.
function ns.Banked(rows, hints)
	local had = {}
	for _, r in ipairs(rows) do
		local g = r.goal
		if r.state == "open" and g and (g.k == "T" or g.k == "C") and g.q and not had[g.q] then
			had[g.q] = true
			local name = ns.InBank(g.q)
			if name then hints[#hints + 1] = ("|cffff9040%s is in your bank.|r You need it for this quest."):format(name) end
		end
	end
end
-- The quests of the log that the path comes to next: what is shown now and the next fifteen stops. By number and by title.
local soon, soonAt, soonPos = nil, nil, nil
function ns.Soon(fresh)
	if soon and not fresh and soonPos == ns.db.pos and GetTime() - soonAt < 10 then return soon end
	soon, soonAt, soonPos = { list = {} }, GetTime(), ns.db.pos
	local function add(g)
		if (g.k == "T" or g.k == "C") and g.q and not soon[g.q] and onQuest(g.q) then
			soon[g.q] = true
			soon.list[#soon.list + 1] = g.q
			local e = QL.GetTitleForQuestID and readable(QL.GetTitleForQuestID(g.q))
			if type(e) == "string" then soon[e] = true end
		end
	end
	for _, r in ipairs(ns.cur and ns.rows or {}) do if r.goal then add(r.goal) end end
	local n, places = 0, {}
	for i = ns.db.pos or 1, #(ns.steps or {}) do
		local step = ns.steps[i]
		if not ns.db.skip[i] and applies(step) then
			local open = false
			for _, g in ipairs(step) do
				if g.q and not readable(QL.IsQuestFlaggedCompleted(g.q)) then
					open = true
					add(g)
					local w = ns.Points(g)
					if w and w[1] and w.c then places[#places + 1] = w end
				end
			end
			if open then n = n + 1 end
			if n >= 15 then break end
		end
	end
	-- Finished ones of other sections, or passed already, that are handed in where the path comes by.
	local function passing(step)
		for _, g in ipairs(step) do
			local w = g.k == "T" and g.q and not soon[g.q] and ready(g.q) and ns.Points(g)
			for _, p in ipairs(w and w[1] and places or {}) do
				if p.c == w.c and (p[1] - w[1]) ^ 2 + (p[2] - w[2]) ^ 2 < 1000 ^ 2 then add(g); break end
			end
		end
	end
	for _, step in ipairs(foreign()) do passing(step) end
	for i = 1, (ns.db.pos or 1) - 1 do if applies(ns.steps[i]) then passing(ns.steps[i]) end end
	return soon
end
function PathlightSoon(q) -- for Lootlight: does the path come to this quest soon? nil: not known
	if not (ns.db and ns.steps and ns.cur) then return nil end
	return ns.Soon()[q] or false
end

function ns.Refresh()
	local db = ns.db
	if not ns.steps then return end
	again(db)
	if ns.checked ~= db.id then -- skipped before 0.15.8, only because the level was missing
		ns.checked = db.id
		for k in pairs(db.skip) do
			local step = ns.steps[k]
			if step and applies(step) then
				step.later = nil
				look(step)
				if step.later then db.skip[k] = nil; waiting()[k] = step.later.num end
			end
		end
	end
	-- Something to buy ahead was passed far from its shop: now that the shop is near, back to it.
	for k = math.max(1, db.pos - 6), db.pos - 1 do
		local step = ns.steps[k]
		if not db.skip[k] and step[1] and step[1].k == "C" and step[1].pre and applies(step) and look(step) > 0 then db.pos = k; break end
	end
	local i, rows, hints, from = ns.Find(db.pos)
	if not i and db.pos > 1 then
		ns.again = true
		i, rows, hints, from = ns.Find(1)
		ns.again = nil
	end -- quests passed over on the way in
	local back, soon
	if i then back, soon = due(rows) end
	if back then
		waiting()[back], work, ns.hold = nil, nil, nil
		local a, b, h, f = ns.Find(back)
		if a then i, rows, hints, from = a, b, h, f end
	elseif not i then -- nothing left but to reach that level
		local first
		for k in pairs(waiting()) do if type(k) == "number" and ns.steps[k] and ns.steps[k].class and not db.skip[k] and not (first and first < k) then first = k end end
		if first then
			ns.gates = true
			i, rows, hints, from = ns.Find(first)
			ns.gates = nil
		end
	end
	if soon then hints[#hints + 1] = ("Level %d reached: finish here first. Then the arrow leads you to %s, or press Skip there to go on questing."):format(waiting()[soon], ns.steps[soon].title) end
	if i then
		for k, n in pairs(waiting()) do
			local step = type(k) == "number" and k < from and ns.level < n and n - ns.level < 3 and not db.skip[k] and ns.steps[k]
			if step and step.class then hints[#hints + 1] = ("At level %d: %s. The route comes back to it."):format(n, step.title); break end
		end
	end
	local stay = waits(db, i, rows)
	if stay then
		db.away.wait, db.skip[stay] = true, nil
		i, rows, hints, from = ns.Find(stay)
	end
	if i then db.pos = from end
	if not i then ns.hunt, ns.handin = nil, nil end
	-- Several things to buy: the nearest seller first.
	local f, near, d
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
	for n, r in ipairs(x and y and c and rows or {}) do
		if r.state == "open" and not r.along and not r.wait then
			if not f and not (r.goal.k == "C" and r.goal.who) then break end
			f = f or n
			local w = r.goal.k == "C" and r.goal.who and yards(r.goal, c, x, y)
			if w and r.goal == ns.shop then w = w * 0.7 end -- two as good as equally far: no wavering
			if w and (not d or w < d) then near, d = n, w end
		end
	end
	ns.shop = near and rows[near].goal
	if near and near > f then table.insert(rows, f, table.remove(rows, near)) end
	if i then ns.Banked(rows, hints) end
	ns.cur, ns.rows, ns.hints = i, rows, hints
	ns.Show()
end

function ns.Skip()
	if ns.SkipPath() then return ns.Refresh() end -- first a flight path the arrow is on its way to
	if not ns.cur then return end
	if ns.handin then passed[ns.handin] = true; return ns.Refresh() end
	if ns.hunt then passed[ns.hunt] = true; return ns.Refresh() end -- on to where the route leads
	if ahead then ns.hold = ns.db.pos; return ns.Refresh() end -- to town after all
	-- Leaving the place of a step that has a hunt beside it: the hunt itself is next.
	if ns.cur == ns.db.pos and ns.hold ~= ns.cur then
		for _, r in ipairs(ns.rows) do if r.along and not r.extra then ns.hold = ns.cur; return ns.Refresh() end end
	end
	local step, r = ns.steps[ns.cur], nil
	for _, v in ipairs(ns.rows) do if v.state == "open" and not v.extra and not v.along then r = v break end end
	local who = r and r.goal.k == "A" and not onQuest(r.goal.q) and walkers[ns.steps][r.goal.q]
	ns.db.skip[ns.cur] = true
	local a = ns.db.away
	if a and a.wait and a.id == ns.db.id and a.step == ns.cur then ns.db.away = nil -- no more waiting: on with it
	elseif who and ns.Near(r.goal, 60) then -- out with another player: he will be back, and so shall we
		ns.db.away = { id = ns.db.id, step = ns.cur, at = time() + 300 }
		C_Timer.After(301, function() ns.Refresh() end)
		ns.Refresh()
		return ns.Say((ns.db.away and ns.db.away.wait and "%s is out with another player, and the next stop is far away. Wait here a few minutes, or press Skip again to go on."
			or "%s is out with another player. The arrow comes back here in five minutes, if you are still near."):format(r.goal.who))
	end
	ns.Refresh()
end

-- Back to the nearest earlier step with something open; a skipped one is offered again.
function ns.Reached() if ns.cur then ns.db.skip[ns.cur] = true; ns.Refresh() end end

function ns.Back()
	local db = ns.db
	if ns.BookBack() then return ns.Refresh() end
	if ns.handin then passed[ns.handin] = true; return ns.Refresh() end
	if ns.hunt then passed[ns.hunt] = true; return ns.Refresh() end
	if ns.cur and ns.cur > db.pos then ns.hold = db.pos; return ns.Refresh() end -- the hunt it goes on beside
	local start = ns.cur or #ns.steps + 1
	for i = start - 1, math.max(1, start - 25), -1 do -- no further: that would be another part of the zone
		local step = ns.steps[i]
		if applies(step) and not step.flags:find("L", 1, true) and look(step) > 0 then
			db.skip[i], db.pos, ns.hold = nil, i, i -- asked for: its hunts lead too
			return ns.Refresh()
		end
	end
	ns.Say("nothing open in the last stops before this one.")
end

-- Whether the open section would have the character take this quest now, wherever its step stands.
-- Never a timed quest or an escort: those start at once, so they are the player's to take. Second result: such a one.
function ns.Wants(q)
	local starts = false
	for i, step in ipairs(ns.steps or {}) do
		for j = 1, #step do
			local goal = step[j]
			if goal.k == "A" and goal.q == q and not ns.db.skip[i] and applies(step)
				and state(goal, step, {}, {}) == "open" then
				if not goal.hands then return true end
				starts = true
			end
		end
	end
	return false, starts
end

-- A dungeon's quests left out because a grey quest has to be done first.
function ns.Closed()
	local n, seen = 0, {}
	for _, step in ipairs(ns.steps or {}) do
		for j = 1, #step do
			local goal = step[j]
			if goal.k == "A" and not seen[goal.q] and state(goal, step, {}, {}) == "low" then seen[goal.q] = true; n = n + 1 end
		end
	end
	return n
end

-- Finished quests of the open section that are handed in around a place { continent, north, west }.
function ns.HandInsNear(at)
	local n, seen = 0, {}
	for _, step in ipairs(ns.steps or {}) do
		for j = 1, #step do
			local goal = step[j]
			if goal.k == "T" and not seen[goal.q] and ready(goal.q) then
				local w = ns.Points(goal)
				if w and w[1] and w.c == at[1] and (w[1] - at[2]) ^ 2 + (w[2] - at[3]) ^ 2 < 400 ^ 2 then
					seen[goal.q] = true
					n = n + 1
				end
			end
		end
	end
	return n
end

function ns.Rescan() ns.db.pos, ns.db.skip = 1, {}; ns.Refresh() end

-- Where a goal is, in world yards: continent, north, west. Several points: the nearest.
local bounds = {}
local function mapBounds(map, era)
	if era then return ns.F[map] end
	local b = bounds[map]
	if b == nil then
		b = false
		if C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D then
			local c1, p1 = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(0, 0))
			local c2, p2 = C_Map.GetWorldPosFromMapPos(map, CreateVector2D(1, 1))
			if c1 and c1 == c2 and p1 and p2 then
				local top, left = p1:GetXY()
				local bottom, right = p2:GetXY()
				b = { c1, left, right, top, bottom }
			end
		end
		if not b then b = ns.F[map] or false end
		bounds[map] = b
	end
	return b or nil
end

ns.MapBounds = mapBounds

-- Exactly where someone stands: world x, y, height, and whether that is higher up. Looked up in the text of
-- Stand.lua near a rounded place, so that no table of everyone is kept.
function ns.StandAt(name, c, x, y)
	local text = name and ns.StandText
	local _, from = (text or ""):find("\n" .. (name or "") .. "\t", 1, true)
	if not from then return nil end
	local best, bx, by, bz, up = 400, nil, nil, nil, nil -- within 20 yards
	for c2, x2, y2, z, u in text:sub(from + 1, (text:find("\n", from, true)) - 1):gmatch("(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]*),?(u?)") do
		x2, y2 = tonumber(x2), tonumber(y2)
		local d = (x2 - x) ^ 2 + (y2 - y) ^ 2
		if tonumber(c2) == c and d < best then best, bx, by, bz, up = d, x2, y2, tonumber(z), u == "u" end
	end
	return bx, by, bz, up
end
local function exact(goal, w)
	-- Or someone to kill who lives in one place: "Get Ignition Key (Supervisor Lugwizzle)".
	local who = goal.who or goal.k == "O" and (goal.text:match("%(([^()]+)%)$") or goal.text:match("^Kill (.+)$"))
	if #w == 2 and who then
		local ok, x, y, z, up = pcall(ns.StandAt, who, w.c, w[1], w[2])
		if ok and x then w[1], w[2], w.z, w.up = x, y, z, up end
	end
	return w
end

-- Who a goal hunts and where they live: { names, c, x, y, ..., fields }. A field is the outline round those
-- who live in one stretch of land. false when the goal hunts nobody.
local function outline(p) -- the convex hull, counter-clockwise
	table.sort(p, function(a, b) return a[1] < b[1] or a[1] == b[1] and a[2] < b[2] end)
	local function half(from, to, by)
		local h = {}
		for i = from, to, by do
			while #h > 1 and (h[#h][1] - h[#h - 1][1]) * (p[i][2] - h[#h - 1][2]) - (h[#h][2] - h[#h - 1][2]) * (p[i][1] - h[#h - 1][1]) <= 0 do h[#h] = nil end
			h[#h + 1] = p[i]
		end
		h[#h] = nil
		return h
	end
	if #p < 3 then return p end
	local h = half(1, #p, 1)
	for _, q in ipairs(half(#p, 1, -1)) do h[#h + 1] = q end
	return h
end
-- How often it drops, in words, from what players counted in Forever; nil when not known.
local function often(p)
	return p >= 90 and "nearly always" or p >= 68 and "about 3 in 4" or p >= 56 and "about 3 in 5" or "about 1 in " .. math.max(2, math.floor(100 / p + 0.5))
end
function ns.Odds(goal)
	if goal.odds ~= nil then return goal.odds or nil end
	goal.odds = false
	local drop = goal.k == "C" and not goal.who and goal.item
	local map = goal.q and (drop or goal.k == "O" and goal.num and not goal.item) and goal.mapf:match("^(%d+)e?$")
	if not map then return nil end
	local key = (";%d:%s:%s="):format(goal.q, drop and "c" .. drop or goal.num, map)
	local _, to = ns.OddsText:find(key, 1, true)
	local p, best, who = nil, nil, nil
	if to then p, best, who = ns.OddsText:match("^(%d+),(%d+),([^;]*);", to + 1) end
	p, best = tonumber(p), tonumber(best)
	if not p or p < 1 then return nil end
	goal.odds = "drops " .. often(p) .. (who ~= "" and often(best) ~= often(p) and (", best from %s (%s)"):format(who, often(best):gsub("^about ", "")) or "")
	return goal.odds
end
function ns.Hunt(goal)
	if goal.hunt ~= nil then return goal.hunt end
	goal.hunt = false
	local drop = goal.k == "C" and not goal.who and goal.item -- what enemies drop, for the quest to use up
	local map = goal.q and (drop or goal.k == "O" and goal.num) and goal.mapf:match("^(%d+)e?$")
	local who, pts = nil, nil
	if map then who, pts = ns.HuntText:match(("\n%d:%s:%s\t([^\t\n]*)\t([^\n]*)"):format(goal.q, drop and "c" .. drop or goal.num, map)) end
	local w = ns.Points(goal)
	if not (pts and w) then return false end
	if drop then goal.area = goal.area or 110 end
	local h, free = { names = {}, c = w.c, fields = {} }, {}
	h.names.rare = pts:find("!", 1, true) and true or nil -- few of them in a wide land
	for n in who:gmatch("[^;]+") do h.names[#h.names + 1] = n end
	for x, y in pts:gmatch("(%-?%d+),(%-?%d+)") do
		h[#h + 1], h[#h + 2] = tonumber(x), tonumber(y)
		free[#free + 1] = { h[#h - 1], h[#h] }
	end
	local link = (goal.area or 0) > 100 and 700 or 120 -- yards between neighbours of one stretch
	while #free > 0 do
		local field = { table.remove(free) }
		local i = 1
		while field[i] do
			for j = #free, 1, -1 do
				local dx, dy = free[j][1] - field[i][1], free[j][2] - field[i][2]
				if dx * dx + dy * dy <= link * link then field[#field + 1] = table.remove(free, j) end
			end
			i = i + 1
		end
		if #field > 2 then h.fields[#h.fields + 1] = outline(field) end
	end
	goal.hunt = h
	return h
end
-- Yards from a point to a field; 0 inside it.
local function outside(f, x, y)
	local inside, best = true, nil
	for i = 1, #f do
		local a, b = f[i], f[i % #f + 1]
		local ex, ey, px, py = b[1] - a[1], b[2] - a[2], x - a[1], y - a[2]
		if ex * py - ey * px < 0 then inside = false end
		local t = math.max(0, math.min(1, (px * ex + py * ey) / math.max(1, ex * ex + ey * ey)))
		local dx, dy = px - t * ex, py - t * ey
		local d = dx * dx + dy * dy
		if not best or d < best then best = d end
	end
	return inside and 0 or math.sqrt(best)
end
-- Whether the player is among them: close to where one lives, or between them in the same field.
-- `was`: they were a moment ago, which holds a little further out. `d`: yards to the nearest place.
-- In a town, known by its flight master: what is hunted lives round it, never in it.
local towns = {}
local function inTown(c, x, y, was)
	local t = towns[c]
	if not t then
		t = {}
		for _, n in pairs(ns.Taxi) do if n[1] == c then t[#t + 1], t[#t + 2] = n[2], n[3] end end
		towns[c] = t
	end
	local r = (was and 110 or 130) ^ 2 -- no flicker at its edge
	for i = 1, #t, 2 do if (t[i] - x) ^ 2 + (t[i + 1] - y) ^ 2 < r then return true end end
	return false
end
function ns.Among(goal, x, y, d, was)
	local area = goal.area
	if not area then return false end
	local w = ns.Points(goal)
	if w and inTown(w.c, x, y, was) then return false end
	if d < (was and area * 1.35 or area) then return true end
	if d > (area > 100 and 450 or 90) * (was and 1.2 or 1) then return false end
	for _, f in ipairs(goal.hunt and goal.hunt.fields or {}) do if outside(f, x, y) <= (was and 40 or 0) then return true end end
	return false
end

-- Rooms below others, which the arrow alone can't show: { continent, from north, to north, from west, to west, lower
-- than this, the way down (north, west), the game's name for it, in words, how to get in }.
local BELOW = {
	{ 1, -1070, -950, 185, 330, 125, -1047, 212, "Pools of Vision", "in the cave under Spirit Rise", "the hut with the way down, on Spirit Rise" },
}
function ns.Below(w)
	for _, b in ipairs(BELOW) do
		if w and w.c == b[1] and w.z and w.z < b[6] and w[1] and w[1] > b[2] and w[1] < b[3] and w[2] > b[4] and w[2] < b[5] then return b end
	end
end

-- Somebody who walks about: the places along his way, or nil. Each is empty for a while once the player has been there.
local ways = {}
function ns.WayOf(name)
	if ways[name] == nil then
		local c, at = ns.WalkText:match("\n" .. name:gsub("%p", "%%%0") .. "\t(%d)\t([^\n]+)")
		ways[name] = c and { c = tonumber(c), gone = {}, walks = true } or false
		for x, y in (at or ""):gmatch("(%-?%d+),(%-?%d+)") do local w = ways[name]; w[#w + 1], w[#w + 2] = tonumber(x), tonumber(y) end
	end
	return ways[name] or nil
end
-- A wandering animal that carries the start of a quest and may be close by: its names for the button, or nil.
local chance = {}
function ns.ByChance(x, y, c)
	if not ns.db.chance then return nil end
	local best, who
	for q, name in pairs(ns.Chance) do
		local w = ns.WayOf(name)
		local level = ns.Q[q] or 99
		if w and w.c == c and ns.level >= level - 1 and not ns.grey(q) and not onQuest(q) and not completed(q) and not ns.Starter(q) then
			for i = 1, #w, 2 do
				local d = (w[i] - x) ^ 2 + (w[i + 1] - y) ^ 2
				if d < 62500 and (not best or d < best) then best, who = d, name end
			end
		end
	end
	if who and not chance[who] then chance[who] = { who, rare = true } end
	return who and chance[who] or nil
end
function ns.Points(goal)
	if goal.world ~= nil then return goal.world or nil end
	goal.world = false
	local reach = goal.k == "W" and (goal.num or 45) or nil -- yards: how close counts as there
	local c, zone = goal.mapf:match("^w(%d+):(%d+)$") -- already world yards
	if c then
		local w = { c = tonumber(c), map = tonumber(zone) }
		-- near the route ! further off ! further off with an elite about ! who that is
		local near, quiet, risky, who = goal.pts:match("^([^!]*)!?([^!]*)!?([^!]*)!?(.*)$")
		local function read(t, s) for x, y in s:gmatch("([%d%.%-]+),([%d%.%-]+)") do t[#t + 1], t[#t + 2] = tonumber(x), tonumber(y) end return t end
		read(w, near)
		if quiet ~= "" or risky ~= "" then w.more, w.risky, w.who = read({}, quiet), read({}, risky), who end
		if goal.gather then w.gone = {} end
		goal.world = exact(goal, w)
		return w
	end
	local map, era = goal.mapf:match("^(%d+)(e?)")
	map = tonumber(map)
	local b = map and mapBounds(map, era == "e")
	if not b then return nil end
	local w = { c = b[1], map = map }
	for x, y in goal.pts:gmatch("([%d%.%-]+),([%d%.%-]+)") do
		w[#w + 1] = b[4] + (b[5] - b[4]) * y / 100
		w[#w + 1] = b[2] + (b[3] - b[2]) * x / 100
	end
	w.reach = reach
	goal.world = exact(goal, w)
	return w
end

-- For Encounterlight's journal: the quests of a dungeon for this character, by its name; go: open that section and follow it.
function PathlightDungeon(name, go)
	local function plain(s) return (s:lower():gsub(":.*", ""):gsub("^the ", ""):gsub("upper ", ""):gsub("lower ", ""):gsub("[^%a]", "")) end
	local key, full
	for k, g in pairs(ns.G or {}) do
		if g.cat == "Dungeon" and (g.t == name or plain(g.t) == plain(name)) then key = k; if g.t == name then break end end
	end
	if not (key and ns.db and ns.level) then return nil end
	if go then ns.Open(key); if not ns.Shown() then ns.db.shown = true end ns.Refresh(); return true end
	local out, had = {}, {}
	local class, race = select(2, UnitClass("player")), UnitRace and readable((select(2, UnitRace("player"))))
	for kind, rest in ns.G[key].s:gmatch("([^\n\t]+)\t([^\n]*)") do
		if kind == "A" or kind == "T" then
			local f = {}
			for v in (rest .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = v end
			local q = tonumber(f[1])
			local title, who = (f[11] or ""):match("^([^|]*)|?(.*)$")
			local map = tonumber((f[7] or ""):match(":(%d+)$") or (f[7] or ""):match("^(%d+)"))
			local info = map and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(map)
			local zone = info and readable(info.name) or nil
			if q and (f[9] == "" or ("," .. f[9] .. ","):find("," .. class .. ",", 1, true)) and ((f[10] or "") == "" or not race or ("," .. f[10] .. ","):find("," .. race .. ",", 1, true)) then
				local e = had[q]
				if kind == "A" and not e then
					local from = tonumber(f[3])
					local state = completed(q) and "done" or ready(q) and "ready" or onQuest(q) and "log" or from and ns.level < from and "later" or "open"
					local ok, good = pcall(ns.Worth, q)
					e = { title = title, level = tonumber(f[2]), from = from, state = state, who = who ~= "" and who or nil, zone = zone, good = ok and type(good) == "string" and good or nil }
					had[q], out[#out + 1] = e, e
				elseif kind == "T" and e and e.state == "ready" then e.who, e.zone = who, zone end
			end
		end
	end
	return out
end
