-- Pathlight window, arrow and events. Copyright (C) 2026, GPL-3.0-only.
local ADDON, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
local G = ns.G
local readable = ns.readable
local W = 300

function ns.Say(msg) print("|cff7fd4ffPathlight|r: " .. msg) end
-- What changes the plan and is easily missed in the chat: a sound, and the line on the screen too.
function ns.Alert(msg)
	ns.Say(msg)
	if not ns.db.alert then return end
	if UIErrorsFrame and UIErrorsFrame.AddMessage then pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, ns.T(msg), 1, 0.82, 0) end
	if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
end

local win = CreateFrame("Frame", "PathlightFrame", UIParent)
win:SetSize(W, 120)
win:SetPoint("RIGHT", UIParent, "RIGHT", -40, 60)
win:SetMovable(true)
win:SetClampedToScreen(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:Hide()

local bg = win:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0.04, 0.05, 0.07, 0.94)

local function label(font, y)
	local f = win:CreateFontString(nil, "OVERLAY", font)
	f:SetWidth(W - 20)
	f:SetJustifyH("LEFT")
	if y then f:SetPoint("TOPLEFT", 10, y) end
	return f
end
local head = label("GameFontNormalSmall", -8)
head:SetWidth(W - 84) -- room for the Options button
local title = label("GameFontHighlight")
title:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -6)
local body = label("GameFontHighlightSmall")
body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
body:SetSpacing(3)

local function button(text, width, fn)
	local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	b:SetSize(width, 20)
	b:SetText(text)
	b:SetScript("OnClick", fn)
	return b
end
local back = button("Back", 48, function() ns.Back() end)
back:SetPoint("BOTTOMLEFT", 8, 8)
local onward -- the section that comes after a finished one: the button leads there
local skip = button("Skip", 48, function() if onward then ns.Open(onward) else ns.Skip() end end)
skip:SetPoint("LEFT", back, "RIGHT", 4, 0)
local scan = button("Scan", 48, function() ns.DoScan() end)
scan:SetPoint("LEFT", skip, "RIGHT", 4, 0)
local mapb = button("Map", 48, function() ns.OpenMap() end)
mapb:SetPoint("LEFT", scan, "RIGHT", 4, 0)
local pick = button("Sections", 76, function() ns.ToggleMenu() end)
pick:SetPoint("BOTTOMRIGHT", -8, 8)

local opt = button("Options", 60, function() ns.ToggleOptions() end)
opt:SetPoint("TOPRIGHT", -6, -5)

---------------------------------------------------------------- the tip read aloud (the addon Pathlight_Voice holds the sounds)
local voice = CreateFrame("Button", "PathlightVoiceButton", win)
voice:SetSize(22, 22)
voice:SetPoint("TOPRIGHT", -8, -25)
voice.tex = voice:CreateTexture(nil, "ARTWORK")
voice.tex:SetAllPoints()
voice.tex:SetTexture("Interface\\AddOns\\Pathlight\\speaker")
voice:Hide()
local function voiceKey(s) -- the same as in dev/voice/make.py
	local h = 5381
	for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967291 end
	return ("%.0f-%d"):format(h, #s)
end
local keys = setmetatable({}, { __mode = "k" }) -- step -> its sound
local talking, handle, turn = nil, nil, 0
local function quiet()
	if handle and StopSound then pcall(StopSound, handle, 300) end
	talking, handle, turn = nil, nil, turn + 1
	voice.tex:SetVertexColor(1, 1, 1)
end
local function sound() -- of the step that is shown: its name and length
	local step = ns.db and ns.db.speak and type(PathlightVoice) == "table" and ns.cur and ns.steps and ns.steps[ns.cur]
	local text = step and (step.said or step.note)
	if not text or text == "" then return nil end
	if not keys[step] then keys[step] = voiceKey(text) end
	local long = PathlightVoice[keys[step]]
	if long then return keys[step], long end
end
function ns.Voice() -- after every change of the text
	local name = sound()
	local on = (name or talking) and true or false
	voice:SetShown(on)
	title:SetWidth(W - (on and 44 or 20))
end
voice:SetScript("OnClick", function(self)
	local name, long = sound()
	local was = talking
	quiet()
	if name and name ~= was then
		local ok, will, h = pcall(PlaySoundFile, "Interface\\AddOns\\Pathlight_Voice\\s\\" .. name .. ".ogg", "Dialog")
		if ok and will then
			talking, handle = name, h
			voice.tex:SetVertexColor(0.3, 0.9, 0.4)
			local mine = turn
			C_Timer.After(long + 0.5, function() if turn == mine then quiet(); ns.Voice() end end)
		else ns.Say("the sound can't be played. New sounds need a restart of the game.") end
	end
	ns.Voice()
	if GameTooltip and GameTooltip:IsShown() then self:GetScript("OnEnter")(self) end
end)
voice:SetScript("OnEnter", function(self)
	if not GameTooltip then return end
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	ns.TipText(GameTooltip, talking and talking == sound() and "Stop reading" or "Read the tip aloud")
	GameTooltip:Show()
end)
voice:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

-- The arrow: a straight line to the nearest place, 10 looks a second while it is shown.
local arrow = CreateFrame("Frame", "PathlightArrow", UIParent)
arrow:SetSize(52, 52)
arrow:SetPoint("TOP", UIParent, "TOP", 0, -130)
arrow:SetMovable(true)
arrow:SetClampedToScreen(true)
arrow:EnableMouse(true)
arrow:RegisterForDrag("LeftButton")
arrow:Hide()
local tex = arrow:CreateTexture(nil, "ARTWORK")
tex:SetAllPoints()
tex:SetTexture("Interface\\AddOns\\Pathlight\\arrow")
local dist = arrow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
dist:SetPoint("TOP", arrow, "BOTTOM", 0, -2)
local dest = arrow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
dest:SetPoint("TOP", dist, "BOTTOM", 0, -2)

-- The window's height follows its text. Held by its top left corner, only its lower edge moves.
local held = false
local function hold()
	local x, y = win:GetLeft(), win:GetTop()
	if not (x and y) then return end
	win:ClearAllPoints()
	win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	ns.db.winAt = { "TOPLEFT", "BOTTOMLEFT", x, y }
	held = true
end

-- While a timed quest runs, the game puts its timers above its own quest list and moves that list down. The window
-- steps below both for so long, and back to its place after. The place itself is not changed.
local moving, stepped = false, false
local function timed()
	if QuestTimerFrame and QuestTimerFrame.IsShown then return readable(QuestTimerFrame:IsShown()) and true or false end
	return GetQuestTimers and readable((GetQuestTimers())) ~= nil or false
end
local function rect(f) -- left, right, top, bottom on the screen
	if not (f and f.IsVisible and readable(f:IsVisible())) then return nil end
	local l, r, t, b, s = readable(f:GetLeft()), readable(f:GetRight()), readable(f:GetTop()), readable(f:GetBottom()), readable(f:GetEffectiveScale())
	if l and r and t and b and s then return l * s, r * s, t * s, b * s end
end
local function dodge()
	local at = ns.db and ns.db.winAt
	if not (held and at) or moving then return end
	local y = at[4]
	if timed() then
		local s, w, h = win:GetEffectiveScale(), win:GetWidth(), win:GetHeight()
		local left, right, top = at[3] * s, (at[3] + w) * s, at[4] * s
		for _ = 1, 2 do
			for _, f in ipairs({ QuestTimerFrame or false, ObjectiveTrackerFrame and ObjectiveTrackerFrame.Header or false }) do
				local l, r, t, b = rect(f)
				if l and l < right and r > left and b < top and t > top - h * s then top = b - 4 * s end
			end
		end
		if top > h * s then y = top / s end -- never off the screen
	end
	if y == at[4] and not stepped then return end
	stepped = y ~= at[4]
	win:ClearAllPoints()
	win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[3], y)
end
local again = false
function ns.Dodge() -- now, and once the game has laid out its own list
	dodge()
	if again or not timed() and not stepped then return end
	again = true
	C_Timer.After(0.5, function() again = false; dodge() end)
end

local function draggable(f, key)
	f:SetScript("OnDragStart", function(self)
		if ns.db.lock then return end
		if f == win then moving = true end
		self:StartMoving()
	end)
	f:SetScript("OnDragStop", function(self)
		if f == win then moving, stepped = false, false end
		self:StopMovingOrSizing()
		if f == win then return hold() end
		local p, _, rp, x, y = self:GetPoint(1)
		ns.db[key] = { p, rp, x, y }
	end)
end
draggable(win, "winAt")
draggable(arrow, "arrowAt")

-- Turned every frame while shown, so it follows the camera smoothly. Only the cheap part runs
-- that often: the nearest place and the distance text are worked out 5 times a second.
local target, shownTarget
local goalText, goalNpc, leg, planAt = "", nil, nil, 0 -- leg: a flight master or dock to go to before the target
local lastX, lastY, lastF, bearing, px, py, slow
local sailAt = 0
local PI = math.pi
local atan2, sqrt = math.atan2, math.sqrt
if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end

local function blank(text)
	if lastX ~= false then lastX = false; tex:Hide(); dist:SetText(text); ns.MiniPin(nil) end
	bearing = nil
end

-- Among the animals of a hunt the arrow becomes a ring: they are all round, not at one spot. It comes back
-- a little further out than it went, so that it does not flicker at the edge.
local prey, ring, among -- the goal that is hunted for; whether the ring shows now; whether the player is among them
local function setRing(on)
	if on == ring then return end
	ring = on
	-- A client that has not been restarted since the update does not know the new picture yet.
	if not on then tex:SetTexture("Interface\\AddOns\\Pathlight\\arrow")
	elseif tex:SetTexture("Interface\\AddOns\\Pathlight\\ring") == false then tex:SetTexture("Interface\\AddOns\\Pathlight\\dot") end
	if on then tex:SetRotation(0) end
end

-- The ramp in the tower runs right below the docks, and the game does not tell how high up the player is.
-- So only somebody who stands still at the wrong one, waiting for the ship, is told.
local docked
function ns.WrongDock(to)
	if docked then return end
	docked = 0
	local wx, wy
	local function look()
		local ok, x, y = pcall(UnitPosition, "player")
		x, y = ok and readable(x), ok and readable(y)
		if not (x and y) or ns.leg ~= to or to.told or (to.wrong[1] - x) ^ 2 + (to.wrong[2] - y) ^ 2 > 144 then docked = nil; return end
		docked = x == wx and y == wy and docked + 1 or 0
		wx, wy = x, y
		if docked >= 4 then
			to.told, docked = true, nil
			return ns.Alert(to.wrong.text)
		end
		C_Timer.After(1, look)
	end
	look()
end

function ns.Amid(x, y) -- among what is hunted, or close to it: no more ways to follow
	local hunt = prey and ns.Hunt(prey)
	for i = 1, hunt and #hunt or 0, 2 do if (hunt[i] - x) ^ 2 + (hunt[i + 1] - y) ^ 2 < 14400 then return true end end
	return false
end
local beacon -- where the marker stands now
local HIGHER = " |cff7fd4ff(higher up)|r" -- upstairs, on a tower or a platform
local function tick(_, dt)
	if not target or not UnitPosition then return end
	local ok, x, y, _, c = pcall(UnitPosition, "player")
	if not ok then return blank("") end
	x, y, c = readable(x), readable(y), readable(c)
	local facing = GetPlayerFacing and readable(GetPlayerFacing())
	if not (x and y and facing) then return blank("") end
	slow, planAt = slow + dt, planAt + dt
	if planAt >= (leg and leg.cave and 0.4 or 2) then -- whether to fly there, looked at every other second; in a cave the bends come quickly
		planAt, slow = 0, 1 -- the text below follows in the same go
		local now, travel
		if target.wish and c == target.c and sqrt((target[1] - x) ^ 2 + (target[2] - y) ^ 2) < (ns.db.wish and ns.db.wish.npc and 12 or 50) then
			ns.Say(("you are there: %s."):format(ns.db.wish and ns.db.wish.name or ""))
			ns.db.wish = nil
			return ns.Refresh()
		end
		if target.healer then
			ns.homeward, ns.picking = nil, nil
			now, travel = ns.GhostLeg(x, y, c, target, leg), target.healer .. ns.Flagged()
		elseif target.corpse then
			ns.homeward, ns.picking = nil, nil
			travel = "You died. Follow the arrow back to your corpse." .. ns.Flagged()
		else now, travel = ns.Leg(x, y, c, target, leg) end
		if now ~= leg then leg, px, lastX, bearing = now, nil, nil, now and leg and now.cave and leg.cave and bearing or nil end -- in a cave it turns, it doesn't jump
		if leg and leg.npc and leg.up == nil then -- a flight master: exactly where, and how high
			local ok, ex, ey, ez, up = pcall(ns.StandAt, leg.npc, leg.c, leg[1], leg[2])
			if not ok then ex, up = nil, nil end
			leg.up = up or false
			if ex then leg[1], leg[2], leg.z = ex, ey, ez end
			if up then leg.text = leg.text:gsub("\n", HIGHER .. "\n", 1) end
		end
		dest:SetText(leg and leg.hill and not (leg.under and leg.under.mouth) and goalText:gsub("\n.*", "") .. (leg.cave and "\n|cff999999through the cave|r" or leg.door and "\n|cff999999to the way in|r" or leg.big and "\n|cff999999round the mountain|r" or goalText:match("\n.*") or "") or leg and ns.LegText(leg) or ns.flying and select(2, ns.InAir()) or goalText)
		if ns.leg ~= leg then ns.MapStale() end
		local other = (ns.leg and ns.leg.road) ~= (leg and leg.road)
		ns.leg = leg
		local danger, maybe = ns.Danger(), ns.ByChance(x, y, c)
		local came = maybe ~= ns.chance
		ns.chance = maybe
		if came or travel ~= ns.travel or other or danger ~= ns.dangerNow then ns.travel = travel; ns.DrawText(); ns.ItemButton(ns.rows) end
	end
	if leg and leg.ship then -- its time runs on while the player stands still
		sailAt = sailAt + dt
		if sailAt > 0.5 then sailAt = 0; dest:SetText(ns.LegText(leg)) end
	end
	local to = leg or target
	if c ~= to.c then
		if slow < 0.2 and lastX == false then return end
		slow, beacon, among = 0, nil, nil
		ns.Beacon(nil)
		ns.FindButton(nil)
		if ns.near then ns.near = nil; ns.ItemButton(ns.rows); ns.MarkPlates() end
		local up = UnitOnTaxi and readable(UnitOnTaxi("player"))
		if up and not ns.flying then ns.Boarded(x, y, c) end
		local left, place = nil, nil
		if up then left, place = ns.InAir() end
		lastX = nil
		blank(left or "Other continent")
		if place then dest:SetText(place) end
		return
	end
	if x == lastX and y == lastY and facing == lastF then return end -- still, and settled
	if slow >= 0.2 or not px then
		slow = 0
		local best, at
		local gone, now = to.gone, to.gone and GetTime()
		if not gone then
			for i = 1, #to, 2 do
				local dx, dy = to[i] - x, to[i + 1] - y
				local d = dx * dx + dy * dy
				if not best or d < best then best, at, px, py = d, i, to[i], to[i + 1] end
			end
		else
			-- Things to pick up: once there and gone from it again, that place is empty for a few minutes. The ones near
			-- the route first, then those further off, those with an elite about last. All empty: the one that has been longest.
			local from
			local function try(n, seen) -- seen: only those that were emptied before and may be full again
				local list = n == 0 and to or n == 1 and to.more or to.risky
				for i = 1, list and #list or 0, 2 do
					local when = gone[i + n * 1000]
					if (when or 0) <= now and (n > 0 or (when ~= nil) == seen) then
						local dx, dy = list[i] - x, list[i + 1] - y
						local d = dx * dx + dy * dy
						if not best or d < best then best, at, from, px, py = d, i + n * 1000, n, list[i], list[i + 1] end
					end
				end
			end
			try(0, false)
			if not best then try(0, true); try(1) end -- the nearest of both: no running back
			if not best then try(2) end
			if not best then
				local old
				for i = 1, #to, 2 do if not old or gone[i] < old then old, at, px, py = gone[i], i, to[i], to[i + 1] end end
				best = (px - x) ^ 2 + (py - y) ^ 2
			end
			if to.walks and best < 900 then gone[at] = now + 240; slow = 1 -- on along his way
			elseif best < 64 then to.at, to.ax, to.ay = at, px, py
			elseif to.at and (to.ax - x) ^ 2 + (to.ay - y) ^ 2 > 196 then gone[to.at], to.at = now + 240, nil; slow = 1 end
			local say = from == 1 and "The ones close by are empty: on to the next place." or from == 2 and "Careful: " .. to.who .. " walks about there." or nil
			if say ~= ns.elsewhere then ns.elsewhere = say; ns.DrawText() end
		end
		local hunt = prey and to == target and ns.Hunt(prey)
		for i = 1, hunt and #hunt or 0, 2 do
			local dx, dy = hunt[i] - x, hunt[i + 1] - y
			local d = dx * dx + dy * dy
			if d < best then best, px, py = d, hunt[i], hunt[i + 1] end
		end
		best = sqrt(best)
		if to.wrong then -- at the other dock of the tower
			local dx, dy = to.wrong[1] - x, to.wrong[2] - y
			local d = sqrt(dx * dx + dy * dy)
			if d > 45 then to.told = nil elseif d < 9 and d < best and not to.told then ns.WrongDock(to) end
		end
		if to.reach and not (UnitOnTaxi and readable(UnitOnTaxi("player"))) then -- flying over it is not being there
			-- Raised by the Spirit Healer in Loch Modan: past the tunnel, whatever the arrow led to.
			if c == 0 and x < -4760 and goalText and goalText:find("The end of the tunnel", 1, true) then return ns.Reached() end
			if best < to.reach then return ns.Reached() end
			-- Already past it: no way back.
			local after, past = ns.Beyond()
			if after and past and after.c == c and (after[1] - x) ^ 2 + (after[2] - y) ^ 2 < past * past then return ns.Reached() end
		end
		local up = UnitOnTaxi and readable(UnitOnTaxi("player")) -- flying over a hunt is not being there
		if up and not ns.flying then ns.Boarded(x, y, c) end
		among = prey and not up and to == target and not ns.Above(target, x, y) and ns.Among(prey, x, y, best, among) or false
		setRing(among and ns.db.ring or false)
		-- The button that targets them: among them, or close to the one that is wanted.
		local bearer = to == target and not up and best < 250 and target.bearer or nil
		ns.FindButton(hunt and not up and (among or best < 130) and hunt.names or bearer or not up and ns.chance or nil)
		if ring or best < (to.corpse and 38 or 12) then tex:SetVertexColor(0.4, 1, 0.4) else tex:SetVertexColor(1, 0.82, 0.2) end
		-- The person to talk to, once they are close enough to be targeted.
		local road = false -- one who walks about may be anywhere on his way: the button stays all along it
		for i = 1, to.walks and #to or 0, 2 do if (to[i] - x) ^ 2 + (to[i + 1] - y) ^ 2 < 16900 then road = true break end end
		local npc = not (UnitOnTaxi and readable(UnitOnTaxi("player"))) and (best < (ns.near and 130 or 100) or road) and (leg and leg.npc or not leg and goalNpc) or nil
		if npc ~= ns.near then ns.near = npc; ns.ItemButton(ns.rows); ns.MarkPlates() end
		-- The game's marker from 50 m on; once shown it stays to 60 m, so that it does not flicker at the edge.
		beacon = (leg and leg.npc or not leg and goalNpc) and not to.corpse and best < (beacon == to and 66 or 55) and to or nil
		local tome = ns.book -- a library book: the same; in a cave only from within, as it lies below the spot on the map
		if tome and ns.leg and not to.corpse and (not tome.mouth or IsIndoors and readable(IsIndoors())) and (tome[1] - x) ^ 2 + (tome[2] - y) ^ 2 < 3600 then
			beacon = nil
			ns.Beacon(tome, tome[1], tome[2])
		else ns.Beacon(beacon, px, py) end
		if ring then dist:SetText("|cff66ff66You are in the quest area|r")
		elseif to == target and target.walks and best < 50 then dist:SetText(target.bearer and "|cff66ff66Look around here|r" or "|cff66ff66Walks along here|r")
		elseif bearer and best < 50 then dist:SetText("|cff66ff66Look around here|r")
		elseif up and ns.InAir() then
			local left, place = ns.InAir()
			dist:SetText(left)
			dest:SetText(place)
		else dist:SetFormattedText("%d m", (best + (to.rest or 0)) * 0.9144) end -- the game measures in yards
		tex:Show()
	end
	ns.MiniPin(not ring and px - x or nil, py - y, facing)
	if ring then
		bearing, lastX = nil, nil
		if slow == 0 then lastX, lastY, lastF = x, y, facing end
		return
	end
	-- Turning the camera shows at once; a new direction to the place itself is eased in.
	local want = atan2(py - y, px - x)
	local off = bearing and (want - bearing + PI) % (2 * PI) - PI or 0
	if bearing and (off > 0.005 or off < -0.005) then
		local step = dt * (leg and leg.cave and 5 or 10)
		bearing = bearing + off * (step < 1 and step or 1)
		lastX = nil -- not settled yet
	else
		bearing = want
		-- Stop only once the distance text is up to date too.
		if slow == 0 then lastX, lastY, lastF = x, y, facing else lastX = nil end
	end
	tex:SetRotation(bearing - facing)
end
arrow:SetScript("OnHide", function() ns.MiniPin(nil); lastX = nil end)
function ns.MiniStale() if lastX then lastX = nil end end -- the minimap was zoomed
arrow:SetScript("OnUpdate", tick) -- runs only while the arrow is shown

-- The player's corpse while they are a ghost: where they died, or, after a reload or a death
-- in a dungeon, where the game's own map has it. nil until the game knows.
local died, corpse
local function ghost() return UnitIsGhost and readable(UnitIsGhost("player")) and true or false end
local function findCorpse()
	if corpse then return corpse end
	local c, x, y
	if died then c, x, y = died[1], died[2], died[3]
	else
		local map = C_Map and C_Map.GetBestMapForUnit and readable(C_Map.GetBestMapForUnit("player"))
		local pos = map and C_DeathInfo and C_DeathInfo.GetCorpseMapPosition and C_DeathInfo.GetCorpseMapPosition(map)
		local b = pos and ns.MapBounds(map)
		if not b then return nil end
		local mx, my = pos:GetXY()
		mx, my = readable(mx), readable(my)
		if not (mx and my) or (mx == 0 and my == 0) then return nil end
		c, x, y = b[1], b[4] + (b[5] - b[4]) * my, b[2] + (b[3] - b[2]) * mx
	end
	corpse = { c = c, x, y, corpse = true }
	return corpse
end
local looking = false
local function look() -- the game can be a moment late with it
	looking = false
	if ns.steps and ghost() then ns.Refresh() end
end
function ns.Died(event)
	if event == "PLAYER_DEAD" then
		died, corpse = nil, nil
		local ok, x, y, _, c = pcall(UnitPosition, "player")
		x, y, c = ok and readable(x), ok and readable(y), ok and readable(c)
		if x and y and c and not (IsInInstance and IsInInstance()) then died = { c, x, y } end
	elseif not ghost() then died, corpse = nil, nil end
end

-- In a dungeon, raid or battleground everything hides, unless its own quest list is open or /path called it up.
local peek = false
local function inside()
	return IsInInstance and readable((IsInInstance())) and ns.db.hideIn and not ns.isDungeon and true or false
end
function ns.Shown() return ns.db.shown and (peek or not inside()) and true or false end
local function flip()
	if ns.Shown() then
		if inside() then peek = false else ns.db.shown = false end
	else ns.db.shown, peek = true, inside() end
	ns.Refresh()
end

-- One more picked up: the place the player stands at is empty now.
local function picked(r)
	local w = r.goal.gather and ns.Points(r.goal)
	if not w or not w.gone then return end
	local n = r.obj and tonumber(readable(r.obj.numFulfilled)) or 0
	if w.had and n > w.had and w.at then w.gone[w.at], w.at, lastX = GetTime() + 240, nil, nil end
	w.had = n
end
local function aim(rows)
	for _, r in ipairs(rows or {}) do if r.state == "open" then picked(r) end end
	target, prey = nil, nil
	local dead = ns.db.arrow and ns.db.corpse and ghost()
	if dead then
		target = findCorpse()
		goalText, goalNpc = "Your corpse", nil
		-- Killed by the guards of Dun Algaz: they still stand there. The Spirit Healer in Loch Modan is behind them.
		if target and target.c == 0 and target[1] < -4000 and target[1] > -4800 and target[2] < -2340 and target[2] > -2850 and ns.onQuest(79974) and not ns.Sneaks() then
			target = { c = 0, map = 1432, -5351, -2887, corpse = true, healer = "The guards still stand by your corpse. Go to the Spirit Healer in Loch Modan instead: they do not see a ghost, and there you are past them." }
			goalText = "Spirit Healer\n|cff999999Loch Modan graveyard|r"
		end
		if not target and not looking then looking = true; C_Timer.After(1, look) end
	end
	local wish = ns.db.wish
	if wish and not dead and ns.db.arrow then -- a place asked for with a button: before the quests, until one is there or presses Skip
		local b = ns.MapBounds(wish.map)
		if b then
			target = { c = b[1], map = wish.map, b[4] + (b[5] - b[4]) * wish.y / 100, b[2] + (b[3] - b[2]) * wish.x / 100, wish = true }
			local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(wish.map)
			goalNpc, ns.nearKind, ns.TargetName = wish.npc and wish.name or nil, nil, wish.name
			goalText = wish.name .. "\n|cff999999" .. (info and readable(info.name) or "") .. "|r"
		else ns.db.wish, wish = nil, nil end
	end
	if rows and ns.db.arrow and not dead and not wish then
		for _, r in ipairs(rows) do
			if r.state == "open" and not r.along and not r.wait then
				if r.goal.k == "A" and ns.Starter(r.goal.q) then break end -- it is in the bag: nowhere to go
				local w = ns.Points(r.goal)
				if w and w[1] then
					local walk = ns.WayOf(r.goal.k == "A" and ns.Bearer[r.goal.q] and ns.Bearer[r.goal.q][1] or (r.goal.k ~= "C" and (r.goal.npc or r.goal.who)) or "")
					if walk and walk.c == w.c then walk.map, w = w.map, walk end
					target, prey = w, (r.goal.k == "O" or r.goal.k == "C" and not r.goal.who) and r.goal or nil
					local info = C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(w.map)
					w.doors = r.goal.mouths and #r.goal.mouths > 0 and (#w == 2 or r.goal.deep or r.goal.mapf:sub(1, 1) == "w") and r.goal.mouths or nil
					w.deep = r.goal.deep
					w.outside = not (r.goal.mouths and #r.goal.mouths > 0)
					w.bearer = r.goal.k == "A" and ns.Bearer[r.goal.q] or nil -- an enemy that carries the start of the quest
					if w.bearer then w.bearer.rare = true end
					goalNpc = r.goal.npc
					ns.nearKind = r.goal.k
					local does = r.goal.k == "A" and "Take quest" or r.goal.k == "T" and "Hand in quest"
						or r.goal.k == "H" and "Make this inn your home" or nil
					local zone = info and info.name
					local b = ns.Below(w)
					if b then zone = b[10] .. (zone and ", " .. zone or "") elseif zone and r.goal.mouths and #r.goal.mouths > 0 then zone = zone .. ", underground" end
					ns.TargetName = r.goal.who
					if r.goal.k == "C" then does = r.goal.who end
					goalText = ns.SignText(r.goal) .. (r.goal.k ~= "C" and r.goal.who or r.goal.text)
						.. (w.up and HIGHER or "") .. ((does or zone) and "\n|cff999999" .. (does or "") .. (does and zone and ", " or "") .. (zone or "") .. "|r" or "")
				end
				break
			end
		end
	end
	if target and not dead and not wish and ns.Led(target) then target, prey = nil, nil end
	ns.Goal = not dead and target or nil
	if target ~= shownTarget then
		shownTarget, px, leg, ns.leg, ns.near, among = target, nil, nil, nil, nil, nil
		if ns.travel then ns.travel, ns.homeward = nil, nil; ns.DrawText() end
	end
	planAt = 2
	lastX, slow = nil, 1
	arrow:SetShown(target ~= nil and ns.Shown())
	if not target or not ns.Shown() then beacon = nil; ns.Beacon(nil) end
	if not ((prey or target and target.bearer or ns.chance) and ns.Shown()) then ns.FindButton(nil) end
	ns.MapGoals(rows)
end

-- Scans the log and says what it found.
function ns.DoScan()
	local log = ns.Scan()
	if not log then return end
	local here, away, low = 0, 0, {}
	for _, e in ipairs(log) do
		if e.grey then low[#low + 1] = e
		elseif G[ns.db.id].q:find("," .. e.q .. ",", 1, true) then here = here + 1
		else away = away + 1 end
	end
	ns.Say(("%d quests in your log: %d on this path, %d elsewhere, %d grey."):format(#log, here, away, #low))
	local function tell(last)
		local greys, bags, late = {}, {}, false
		for _, e in ipairs(low) do
			local bag, waiting = ns.BagReward(e.q)
			if bag then bags[#bags + 1] = ("%s (%s)"):format(e.title, bag) else greys[#greys + 1] = e.title end
			late = late or waiting
		end
		if late and not last then return C_Timer.After(1.5, function() tell(true) end) end -- the rewards are on their way
		if #greys > 0 then ns.Say("grey, so skipped: " .. table.concat(greys, ", ")) end
		if #bags > 0 then ns.Say("grey, but maybe worth it: " .. table.concat(bags, ", ")) end
	end
	tell()
end

-- /path quests: every quest in the log and where the routes work on it.
local function listLog()
	for _, e in ipairs(ns.Log()) do
		local where
		if e.grey and not ns.isDungeon then where = "|cff888888grey, skipped|r"
		elseif G[ns.db.id].q:find("," .. e.q .. ",", 1, true) then where = "|cff66bb66on this path|r"
		else
			local id
			for k, g in pairs(G) do
				if g.q:find("," .. e.q .. ",", 1, true) and (not g.r or g.r:find(ns.race, 1, true)) and (not g.c or g.c == ns.class)
					and (not id or g.a < G[id].a or (g.a == G[id].a and k < id)) then id = k end
			end
			where = id and ("in %s %s (%d-%d)"):format(G[id].cat == "Dungeon" and "dungeon" or "section", G[id].t, G[id].a, G[id].b) or "not in Pathlight's routes"
		end
		ns.Say(("[%s] %s: %s"):format(ns.questLevel(e.q) or "?", e.title, where))
	end
end

-- People who are hard to find: where they stand.
ns.Where = { ["Falla Sagewind"] = "She stands on top of the mountain above the Wailing Caverns, not in the cave. The path up starts south-west of the Crossroads, at 50.2, 34.3." }
local VERB = { A = "|cffffd100Take:|r ", T = "|cff5fe05fHand in:|r ", H = "Set your Hearthstone: ", W = "Go to: " }
local function row(r, rows)
	local goal = r.goal
	local text = r.obj and r.obj.text
	if goal.item and goal.k == "O" then
		-- Using an item and what comes of it count for one objective: say the action here, and the
		-- game's own line only when no other row of the step shows it.
		local shown = false
		for _, o in ipairs(rows) do
			if o ~= r and o.goal.k == "O" and o.goal.q == goal.q and o.goal.num == goal.num and not o.goal.item then shown = true end
		end
		text = goal.text .. ((shown or not text or text == "") and "" or " |cff999999(" .. text .. ")|r")
	elseif not text or text == "" or (goal.k ~= "O" and goal.k ~= "C") then text = (VERB[goal.k] or "") .. goal.text end
	if goal.who then text = text .. " |cff999999(" .. goal.who .. ")|r" end
	if goal.k == "O" and goal.npc and not text:find(goal.npc, 1, true) then text = text .. " |cff999999(" .. goal.npc .. ")|r" end -- "Speak with someone in ...": with whom
	local away = ns.db.away
	if goal.k == "A" and goal.hands and r.state == "open" then
		text = text .. (away and away.wait and away.id == ns.db.id and away.step == ns.cur and " |cffff8040(out with another player: wait a little, or Skip to go on)|r" or " |cffff8040(starts at once: accept it yourself)|r")
	end
	if goal.group and goal.q and r.state ~= "done" then text = text .. " |cffff8040(group)|r" end
	if goal.k == "T" and r.state == "info" then text = text .. " |cff888888(grey, only if you are here)|r" end
	if goal.k == "A" and goal.num then text = text .. " |cff999999[" .. goal.num .. "]|r" end
	if r.state == "done" then return "|cff66bb66Done:|r |cff888888" .. text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^Hand in: ", ""):gsub("^Take: ", "") .. "|r" end
	if r.state == "info" then return "|cff7fd4ff>|r " .. text end
	local sign = ns.SignText(goal)
	if sign ~= "" then
		if goal.k == "T" and ns.Later(goal.q) then text = "|cff999999Hand in later:|r " .. text:gsub("^|cff5fe05fHand in:|r ", "") end
		return sign .. text
	end
	local odds = ns.db.odds and r.state == "open" and ns.Odds(goal)
	if odds then text = text .. " |cff999999(" .. odds .. ")|r" end
	if r.along then return "|cff7fd4ff>|r |cff7fd4ffOn the way:|r " .. text end
	return "|cffffd100-|r " .. text
end

-- Strong named enemies close to where the step leads: one line each, two at most. Looked up when the step's rows change.
local CLOSE = 120 -- yards
local watched, watch
local function strong(rows)
	local key = { ns.level }
	for _, r in ipairs(rows) do if r.state == "open" then key[#key + 1] = r.goal.mapf .. r.goal.pts .. r.goal.text end end
	key = table.concat(key, "|")
	if key == watched then return watch end
	local found, places, names = {}, {}, ""
	for _, r in ipairs(rows) do
		local w = r.state == "open" and ns.Points(r.goal)
		if w and w[1] then places[#places + 1] = w; names = names .. r.goal.text .. (r.goal.who or "") .. "\n" end
	end
	for c, level, name, elite, kind, wide, at in (places[1] and ns.RoamText or ""):gmatch("(%d+)\t(%d+)\t([^\t]+)\t(%d)\t(%a)\t(%d+)\t([^\n]+)\n") do
		c, level = tonumber(c), tonumber(level)
		if level >= (ns.level or 60) + (elite == "1" and -2 or 2) and not names:find(name, 1, true) then
			local best
			for _, w in ipairs(places) do
				if w.c == c then
					for x, y in at:gmatch("(%-?%d+),(%-?%d+)") do
						x, y = tonumber(x), tonumber(y)
						for i = 1, #w, 2 do
							local d = (w[i] - x) ^ 2 + (w[i + 1] - y) ^ 2
							if not best or d < best then best = d end
						end
					end
				end
			end
			if best and best < (CLOSE + tonumber(wide)) ^ 2 then
				found[#found + 1] = { best, (kind == "r" and "Watch out: %s can turn up here." or kind == "w" and "Watch out: %s walks around here." or "Watch out: %s is close by.")
					:format(name .. " (" .. level .. (elite == "1" and ", elite)" or ")")) }
			end
		end
	end
	table.sort(found, function(a, b) return a[1] < b[1] end)
	watched, watch = key, found
	return found
end

-- The window's text alone; ns.Show also turns the arrow, the pins and the item button to the step.
function ns.DrawText()
	local db, g = ns.db, G[ns.db.id]
	onward = nil
	head:SetText(("%s |cff999999(%d-%d)|r"):format(g.t, g.a, g.b))
	local out = {}
	if ns.cur then
		local step = ns.steps[ns.cur]
		local hunt = ns.hunt and ns.rows[1].goal.text -- "Get Flatland Prowler Claw x4 (Flatland Prowler)"
		title:SetText(hunt and "While you are here: " .. (hunt:match("%(([^()]+)%)$") or hunt:gsub("^%a+ ", ""):gsub(" x%d+$", ""))
			or step.title ~= "" and step.title or g.t)
		if db.wish then out[1] = "|cffffd100" .. ("Now to %s, as you asked. Skip: back to your quests."):format(db.wish.name) .. "|r" end
		if ns.travel then out[#out + 1] = (ns.homeward and "|T" .. ns.STONE .. ":14:14|t " or "|cff7fd4ff>|r ") .. "|cff7fd4ff" .. ns.travel .. "|r" end
		local danger = ns.Danger()
		ns.dangerNow = danger
		if ns.elsewhere and ns.rows and ns.rows[1] then
			local g
			for _, r in ipairs(ns.rows) do if r.state == "open" and not r.along and not r.wait then g = r.goal; break end end
			if g and g.gather then out[#out + 1] = "|cffff9040" .. ns.elsewhere .. "|r" else ns.elsewhere = nil end
		end
		for _, r in ipairs(ns.rows) do
			local _, name = nil, nil
			if r.state == "open" and r.goal.k == "A" then _, name = ns.Starter(r.goal.q) end
			if name then out[#out + 1] = "|cffff9040" .. (ns.db.item and "%s is in your bag. Click the button to start the quest." or "%s is in your bag. Right-click it there to start the quest."):format(name) .. "|r" end
		end
		if danger then out[#out + 1] = "|cffff5040" .. danger .. "|r" end
		if ns.chance then out[#out + 1] = "|cffb0b0b0" .. ("Maybe around here: %s. It carries the start of a quest. Don't search for it."):format(ns.chance[1]) .. "|r" end
		-- First what to do now, the arrow's own line on top; then what is done; what comes later last.
		local later = {}
		for i = math.max(1, #ns.hints - 3), #ns.hints do
			local h = ns.hints[i]
			if h:find("^After that") or h:find("^At level") or h:find("^No need") then later[#later + 1] = "|cff999999" .. h .. "|r"
			else out[#out + 1] = "|cff7fd4ff>|r " .. h end
		end
		local said, order = {}, {}
		for pass = 1, 2 do for _, r in ipairs(ns.rows) do if (r.state == "done") == (pass == 2) then order[#order + 1] = r end end end
		for _, r in ipairs(order) do
			local line = row(r, ns.rows)
			if not said[line] then said[line] = true; out[#out + 1] = line end
			local where = r.state == "open" and db.tips and (r.goal.k == "T" or r.goal.k == "A") and r.goal.who and ns.Where[r.goal.who]
			if where then out[#out + 1] = "   |cffbbbbbb" .. where .. "|r" end
			if r.state == "open" and (r.goal.k == "T" or r.goal.k == "A") and r.goal.who and not where and ns.WayOf(r.goal.who) then
				out[#out + 1] = "   |cffbbbbbb" .. ("%s walks up and down here. The arrow leads to the nearest part of the way: follow it from there."):format(r.goal.who) .. "|r"
			end
			local good = r.state == "open" and r.goal.k == "A" and ns.Worth(r.goal.q)
			if good then out[#out + 1] = "   |cff4de06a" .. good .. "|r" end
		end
		for _, h in ipairs(later) do out[#out + 1] = h end
		if db.strong and not ns.isDungeon then
			local list = strong(ns.rows)
			for i = 1, math.min(2, #list) do out[#out + 1] = "|cffff9040" .. list[i][2] .. "|r" end
		end
		if db.tips and step.note ~= "" and not hunt then out[#out + 1] = "\n|cffbbbbbb" .. step.note .. "|r" end
	else
		title:SetText("Nothing left here for you")
		if g.cat ~= "Leveling" then
			out[1] = g.cat == "Dungeon" and "No quests for this dungeon to do now." or "This one is done for now."
			out[2] = "Press Scan to go back to your levelling path."
		end
		local to = g.n
		local n = to and G[to]
		while n and n.b <= ns.level and n.n do to = n.n; n = G[to] end
		if g.cat ~= "Leveling" then
			-- said above
		elseif n then
			title:SetText("You are done here")
			onward = to
			out[1] = ("|cff4de06aPress Next:|r %s (%d-%d)."):format(n.t, n.a, n.b)
			if ns.level < n.a then out[2] = ("It starts at level %d; you are %d."):format(n.a, ns.level) end
		else
			out[1] = "Pick another section."
		end
		if g.cat == "Leveling" then
			for i, l in ipairs(ns.Ahead()) do out[#out + 1] = (i == 1 and "\n" or "") .. "|cffffd100Later:|r " .. l end
		end
	end
	skip:SetText(onward and "Next" or "Skip")
	body:SetText(table.concat(out, "\n"))
	ns.Voice()
	win:SetHeight(head:GetStringHeight() + title:GetStringHeight() + body:GetStringHeight() + 60)
	if not held then hold() end
	ns.Dodge()
	win:SetShown(ns.Shown())
end

function ns.Show()
	ns.DrawText()
	aim(ns.rows)
	ns.ItemButton(ns.rows)
	ns.MarkPlates()
end

-- Sections menu, built the first time it is opened: the levelling path, class and special quests, the dungeons.
local menu
local lines = {} -- { section id, text, open mark }
-- The game's own frame round the window and the sections, if the player wants it. It lies outside them: nothing in them moves.
local function trim(f, name, close)
	if not f.trim then
		local t = CreateFrame("Frame", nil, f)
		t:SetPoint("TOPLEFT", -8, 22)
		t:SetPoint("BOTTOMRIGHT", 8, -6)
		t:SetFrameLevel(f:GetFrameLevel())
		ns.GameFrame(t, name, close, function() return true end)
		f.trim = t
	end
	return f.trim
end
local function dressMenu()
	if not menu then return end
	local on = ns.db.winFrame
	if on then trim(menu, "Sections", function() menu:Hide() end) end
	if menu.trim then menu.trim:SetShown(on) end
	menu.ground:SetAlpha(on and 0 or 1)
	menu:ClearAllPoints()
	menu:SetPoint("TOPRIGHT", win, "TOPLEFT", on and -20 or -4, 0)
	menu:SetClampRectInsets(on and -8 or 0, on and 8 or 0, on and 22 or 0, on and -6 or 0)
end
function ns.Dress(moved) -- moved: by its tick just now, so the upper edge stays where it was
	local on = ns.db.winFrame
	if on then
		local t = trim(win, "Pathlight", function() if ns.Shown() then flip() end end)
		if not t.drags then
			t.drags = true
			t:RegisterForDrag("LeftButton")
			t:SetScript("OnDragStart", function() win:GetScript("OnDragStart")(win) end)
			t:SetScript("OnDragStop", function() win:GetScript("OnDragStop")(win) end)
		end
		t:EnableMouse(not ns.db.lock)
	end
	if win.trim then win.trim:SetShown(on) end
	bg:SetAlpha(on and 0 or 1)
	win:SetClampRectInsets(on and -8 or 0, on and 8 or 0, on and 22 or 0, on and -6 or 0)
	if moved then
		local d = on and -22 or 22
		local p, _, to, x, y = win:GetPoint(1)
		if p and y then win:ClearAllPoints(); win:SetPoint(p, UIParent, to, x, y + d) end
		if ns.db.winAt and ns.db.winAt[4] then ns.db.winAt[4] = ns.db.winAt[4] + d end
	end
	dressMenu()
end
function ns.HideMenu() if menu then menu:Hide() end end
local function mine(list, me) return list == "" or ("," .. list .. ","):find("," .. me .. ",", 1, true) end
local function allDone(g) -- every hand-in of a class or special section that is for this character
	if not g.ends then
		local ends, step = {}, true
		for line in g.s:gmatch("[^\n]+") do
			local f = {}
			for v in (line .. "\t"):gmatch("([^\t]*)\t") do f[#f + 1] = v end
			if f[1] == "S" then step = mine(f[4], ns.class) and mine(f[5], ns.race)
			elseif f[1] == "T" and step and mine(f[10], ns.class) and mine(f[11], ns.race) then ends[#ends + 1] = tonumber(f[2]) end
		end
		g.ends = ends
	end
	for _, q in ipairs(g.ends) do if not ns.completed(q) then return false end end
	return #g.ends > 0
end
local function paint()
	for _, l in ipairs(lines) do
		local g, level = G[l.id], ns.level
		local own = g.cat == "Class" or g.cat == "Special"
		local done = own and allDone(g)
		local now = level >= g.a and level <= g.b
		local range = (now and "|cff4de06a" or "|cffb09a50") .. (g.a == g.b and g.a or g.a .. "-" .. g.b) .. "|r"
		local name = (done or level < g.a or level > g.b) and "|cff9d9d9d" .. l.name .. "|r" or l.name
		if l.id == ns.db.id then name = "|cffffd100" .. l.name .. "|r" end
		l.level:SetText(done and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t" or range)
		l.text:SetText(name)
		l.here:SetShown(l.id == ns.db.id)
	end
end
function ns.ToggleMenu()
	ns.HideOptions()
	if menu then
		menu:SetShown(not menu:IsShown())
		if menu:IsShown() then paint() end
		return
	end
	menu = CreateFrame("Frame", "PathlightMenu", win)
	menu:SetPoint("TOPRIGHT", win, "TOPLEFT", -4, 0)
	menu:SetFrameStrata("DIALOG")
	menu:SetClampedToScreen(true)
	menu:EnableMouse(true)
	local mbg = menu:CreateTexture(nil, "BACKGROUND")
	mbg:SetAllPoints()
	mbg:SetColorTexture(0.04, 0.05, 0.07, 0.95)
	menu.ground = mbg
	-- One kind of section under its own heading. Gives back where the next one can start.
	local function block(x, y, width, title, color, icon, want)
		local ids = {}
		for id, g in pairs(G) do
			if want(g) and (not g.r or ("," .. g.r .. ","):find("," .. ns.race .. ",", 1, true)) and (not g.c or g.c == ns.class) then
				ids[#ids + 1] = id
			end
		end
		if #ids == 0 then return y end
		table.sort(ids, function(a, b)
			local p, q = G[a], G[b]
			if p.a ~= q.a then return p.a < q.a end
			if p.b ~= q.b then return p.b < q.b end
			return a < b
		end)
		local band = menu:CreateTexture(nil, "BORDER")
		band:SetPoint("TOPLEFT", x, y)
		band:SetSize(width, 20)
		band:SetColorTexture(color[1], color[2], color[3], 0.22)
		local edge = menu:CreateTexture(nil, "ARTWORK")
		edge:SetPoint("TOPLEFT", x, y)
		edge:SetSize(3, 20)
		edge:SetColorTexture(color[1], color[2], color[3], 1)
		local h = menu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		h:SetPoint("TOPLEFT", x + 8, y - 3)
		h:SetText("|TInterface\\Icons\\" .. icon .. ":14:14|t " .. title)
		h:SetTextColor(color[1], color[2], color[3])
		y = y - 23
		for _, id in ipairs(ids) do
			local b = CreateFrame("Button", nil, menu)
			b:SetSize(width, 15)
			b:SetPoint("TOPLEFT", x, y)
			local level = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			level:SetPoint("LEFT", 8, 0)
			local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			t:SetPoint("LEFT", 44, 0)
			local here = b:CreateTexture(nil, "BACKGROUND")
			here:SetAllPoints()
			here:SetColorTexture(1, 0.82, 0, 0.16)
			local hl = b:CreateTexture(nil, "HIGHLIGHT")
			hl:SetAllPoints()
			hl:SetColorTexture(1, 1, 1, 0.12)
			b:SetScript("OnClick", function() menu:Hide(); ns.Choose(id) end)
			lines[#lines + 1] = { id = id, name = (G[id].t:gsub(" %(Horde%)$", "")), level = level, text = t, here = here }
			y = y - 15
		end
		return y - 12
	end
	local cat = function(c) return function(g) return g.cat == c end end
	local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[ns.class]
	local name = UnitClass("player")
	local TOP, L, M, R = -10, 350, 222, 200
	local a = block(8, TOP, L, "Levelling path", { 1, 0.82, 0 }, "INV_Misc_Map_01", cat("Leveling"))
	local m = block(16 + L, TOP, M, (type(name) == "string" and name or "Class") .. " quests", c and { c.r, c.g, c.b } or { 0.5, 0.83, 1 }, "INV_Misc_Book_09", cat("Class"))
	m = block(16 + L, m, M, "Special quests", { 0.4, 0.87, 0.4 }, "INV_Misc_Note_01", cat("Special"))
	local d = block(24 + L + M, TOP, R, "Dungeon quests", { 0.78, 0.6, 1 }, "INV_Misc_Key_03", cat("Dungeon"))
	local hint = menu:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	hint:SetPoint("BOTTOMLEFT", 16, 8)
	hint:SetText("Green levels: right for you now. Grey names: earlier or later. For dungeons, the levels are the quests' own.")
	menu:SetSize(32 + L + M + R, 24 - math.min(a, m, d))
	dressMenu()
	paint()
end

function ns.Choose(id)
	ns.Open(id)
	if ns.isDungeon and not ns.db.prequests then
		local n = ns.Closed()
		if n > 0 then ns.Say(("%d quest%s left out here for being grey. Some open other quests: You can add them under Options."):format(n, n == 1 and " is" or "s are")) end
	end
end

function ns.Rescale()
	local old, new = win:GetScale() or 1, ns.db.winScale
	win:SetScale(new)
	local at = ns.db.winAt
	if held and at and old ~= new then -- the same corner in the new size's units
		at[3], at[4] = at[3] * old / new, at[4] * old / new
		win:ClearAllPoints(); win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", at[3], at[4])
	end
	arrow:SetScale(ns.db.arrowScale)
end
-- Locked: neither moves, and clicks between the window's buttons or on the arrow reach the game.
function ns.Lock()
	win:EnableMouse(not ns.db.lock)
	arrow:EnableMouse(not ns.db.lock)
	if win.trim then win.trim:EnableMouse(not ns.db.lock) end
end
function ns.ResetPlaces()
	ns.ResetItem()
	ns.db.winAt, ns.db.arrowAt = nil, nil
	win:ClearAllPoints(); win:SetPoint("RIGHT", UIParent, "RIGHT", -40, 60)
	hold()
	arrow:ClearAllPoints(); arrow:SetPoint("TOP", UIParent, "TOP", 0, -130)
end

-- Many quest events in a row make one refresh.
local pending = false
local function run() pending = false; ns.Refresh(); pcall(ns.CheckFailed) end
local function queue()
	if not pending and ns.steps then pending = true; C_Timer.After(0.3, run) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
pcall(ev.RegisterEvent, ev, "HEARTHSTONE_BOUND")
local failed -- why it did not start, for the chat and /path
local function starting(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then failed = tostring(err); ns.Say("could not start: " .. failed) end
end
local function handle(_, event, a)
	if event == "PLAYER_LOGIN" then
		ns.class = select(2, UnitClass("player"))
		ns.race = select(2, UnitRace("player"))
		ns.level = UnitLevel("player")
		if UnitFactionGroup("player") ~= "Horde" then
			ns.Say("has Horde routes only, so it stays off on this character.")
			return
		end
		PathlightDB = PathlightDB or {}
		local db = PathlightDB
		ns.db = db
		for k, v in pairs({ rare = true, rareSound = true, rarePins = false, announce = true, shared = true, chance = true, notes = true, bookPins = true, low = 2, bank = true, tunnels = true, first = true, passing = true, tips = true, strong = true, speak = false, arrow = true, ring = true, corpse = true, roam = true, odds = true, caves = true, miniPin = true, mini = true, setHome = true, books = true, rested = true, streets = true, take = true, hand = true, winScale = 1, arrowScale = 1, lock = false, item = true, findButton = true, findSound = true, gain = true, flyTime = true, sailTime = true, danger = true, sell = true, passes = true, hills = true, fly = true, paths = true, flyPin = true, autoFly = false, npcButton = true, face = true, star = true, frame = true, winFrame = false, npcPlate = true, hearth = true, hideIn = true, alert = true, beacon = false, itemScale = 1, prequests = false, map = true, shown = true, dungeons = false, groups = false, groupLog = true }) do
			if db[k] == nil then db[k] = v end
		end
		if db.auto == false then db.take, db.hand = false, false end -- the one switch of 0.4.0
		db.auto = nil
		db.taxi, db.taxiSeen = db.taxi or {}, db.taxiSeen or {}
		db.skip, db.pos = db.skip or {}, db.pos or 1
		ns.Rescale()
		ns.Lock()
		ns.Dress()
		ns.PlaceItem()
		ns.BeaconStart()
		ns.PlaceButton()
		for f, key in pairs({ [win] = "winAt", [arrow] = "arrowAt" }) do
			local p = db[key]
			if p then f:ClearAllPoints(); f:SetPoint(p[1], UIParent, p[2], p[3], p[4]) end
		end
		if not (db.id and G[db.id]) then db.id, db.pos, db.skip = ns.Suggest(), 1, {} end
		if not db.id then ns.Say("has no start for this race; pick one with /path."); return end
		-- The quest log comes in after login; reading it too early would pass over open steps.
		ns.SailStart()
		C_Timer.After(3, function() starting(function()
			for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP",
				"PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "BAG_UPDATE_DELAYED", "ZONE_CHANGED_NEW_AREA" }) do
				ev:RegisterEvent(e)
			end
			pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD") -- also comes when going in and out of a dungeon
			ns.level = UnitLevel("player")
			if db.scanned then ns.Load() else db.scanned = true; ns.DoScan() end
		end) end)
	else
		if event == "BAG_UPDATE_DELAYED" then -- only what the step gathers matters here
			local gathers = false
			for _, r in ipairs(ns.rows or {}) do if r.goal.k == "C" then gathers = true end end
			if not gathers and not ns.RoomChanged() then return end
		elseif event == "HEARTHSTONE_BOUND" then
			if ns.steps then C_Timer.After(0.5, function() ns.Bound(); ns.Refresh() end) end
			return
		elseif event == "QUEST_TURNED_IN" and a then ns.turnedIn[a] = true
		elseif event == "QUEST_ACCEPTED" and a then ns.turnedIn[a] = nil
		elseif event == "PLAYER_ENTERING_WORLD" then peek = false
		elseif event == "PLAYER_LEVEL_UP" then ns.level = tonumber(a) or UnitLevel("player")
		elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then ns.Died(event) end
		queue()
	end
end
ev:SetScript("OnEvent", function(self, event, a)
	if event == "PLAYER_LOGIN" then starting(handle, self, event, a) else handle(self, event, a) end
end)

local function command(msg)
	if not ns.steps then ns.Say(failed and "could not start: " .. failed or "is not running on this character."); return end
	local cmd = msg:lower():match("^%s*(%S*)")
	if cmd == "" then flip()
	elseif cmd == "quests" then listLog()
	else ns.ToggleOptions() end
end
ns.ListLog = listLog
if not ns.Pad then
	SLASH_PATHLIGHT1 = "/path"
	SLASH_PATHLIGHT2 = "/pathlight"
	SlashCmdList.PATHLIGHT = command
end

-- The game's own addon list by the minimap: shows or hides the window.
-- For the other Light addons: lead to a place. { name, map, x, y (percent), npc: a person who stands there }.
function PathlightTo(place)
	if not (ns.db and ns.cur and type(place) == "table" and place.name and place.map and ns.MapBounds(place.map)) then return false end
	ns.db.wish = { name = place.name, map = place.map, x = place.x, y = place.y, npc = place.npc and true or false }
	ns.db.arrow = true
	if not ns.db.shown then ns.db.shown = true end
	ns.Refresh()
	return true
end
function Pathlight_OnCompartment() command("") end
ns.Menu({ name = "Pathlight", order = 1, db = function() return ns.db end,
	{ function() return ns.Shown() and "Hide" or "Show" end, function() command("") end },
	{ "Sections", function() if not ns.steps then return command("") end if not ns.Shown() then flip() end ns.ToggleMenu() end },
	{ "Options", function() command("options") end } })
