-- The game's own marker in the world, over the person to talk to next. It is the game's one waypoint: Pathlight sets it,
-- never over a pin the player or another addon has set, and takes away only its own.
-- How the marker is made visible on Forever comes from Polestar (Nav/Bridges.lua), GPL-3.0.
local _, ns = ...
local readable = ns.readable or function(v) if issecretvalue and issecretvalue(v) then return nil end return v end
local at, before, lit = nil, nil, false -- our pin { map, x, y }; the quest the game followed before; the marker turned up

local function pin() -- the pin the game has now
	local ok, p = pcall(C_Map.GetUserWaypoint)
	if not ok or type(p) ~= "table" or not p.position then return nil end
	local v = p.position -- a plain table or one with methods, as the game likes
	return readable(p.uiMapID), tonumber(readable(v.x)), tonumber(readable(v.y))
end
local function ours()
	local map, x, y = pin()
	return at and map == at[1] and x and y and math.abs(x - at[2]) < 0.001 and math.abs(y - at[3]) < 0.001 or false
end

-- On Forever the game draws its marker fully see-through; this turns it up, and back down again.
local function light(on)
	local f, state = SuperTrackedFrame, Enum and Enum.NavigationState and Enum.NavigationState.Invalid
	if on == lit or type(f) ~= "table" or not f.SetTargetAlphaForState or not state then return end
	if pcall(f.SetTargetAlphaForState, f, state, on and 1 or 0) then lit = on end
end

-- The game writes the distance in yards. Under our own marker it stands in metres, as by the arrow.
local hooked, told = false, nil
local again = false -- after a reload our pin is still there, but dark and not followed
local function metres()
	if hooked or not hooksecurefunc or type(SuperTrackedFrame) ~= "table" or not SuperTrackedFrame.UpdateDistanceText then return end
	hooked = pcall(hooksecurefunc, SuperTrackedFrame, "UpdateDistanceText", function(f)
		if not (at and lit) then told = nil; return end
		local d = tonumber(readable(f.distance))
		if d == told then return end
		told = d
		if d and f.DistanceText then f.DistanceText:SetText(("%d m"):format(d * 0.9144)) end
	end)
end

local function clear()
	if at and ours() then
		pcall(C_Map.ClearUserWaypoint)
		local S = C_SuperTrack
		if before and S and S.SetSuperTrackedQuestID and C_QuestLog.IsOnQuest(before) then pcall(S.SetSuperTrackedQuestID, before) end
	end
	at, before = nil, nil
	if ns.db then ns.db.beaconAt = nil end
	light(false)
end

local function show()
	again = false
	local S = C_SuperTrack
	if S and S.SetSuperTrackedUserWaypoint then pcall(S.SetSuperTrackedUserWaypoint, true) end
	light(true)
	metres()
end

-- to: where the arrow leads (world yards x, y), or nil for no marker.
local function beacon(to, x, y)
	if not (C_Map and C_Map.SetUserWaypoint and C_Map.GetUserWaypoint and UiMapPoint) then return end
	local b = to and ns.db.beacon and to.map and ns.MapBounds(to.map)
	if not b or b[1] ~= to.c then if at or lit then clear() end return end
	local mx, my = (y - b[2]) / (b[3] - b[2]), (x - b[4]) / (b[5] - b[4])
	if at and at[1] == to.map and math.abs(at[2] - mx) < 0.0001 and math.abs(at[3] - my) < 0.0001 then -- set, or taken away by the player
		if again and ours() then show() end
		return
	end
	if mx < 0 or mx > 1 or my < 0 or my > 1 or C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(to.map) then return clear() end
	if pin() and not ours() then at = nil; light(false); return end -- someone else's
	local S = C_SuperTrack
	if not at and S and S.GetSuperTrackedQuestID then
		local ok, q = pcall(S.GetSuperTrackedQuestID)
		q = ok and readable(q)
		before = q and q ~= 0 and q or nil
	end
	if not pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(to.map, mx, my, to.z and to.z + 2 or nil)) then return end
	at = { to.map, mx, my }
	ns.db.beaconAt = at -- to know it again after a reload
	show()
end

-- After a login or reload: a pin left from before is ours to move.
local function start() at = ns.db.beaconAt; if at and not ours() then at, ns.db.beaconAt = nil, nil end again = at ~= nil end

-- An extra: should the game ever answer in a way not foreseen, the marker stops and the guide goes on.
local broken = false
local function safely(fn, ...)
	if broken then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		broken, at = true, nil
		if ns.db.beacon then ns.Say("has turned the game's marker off for now: " .. tostring(err)) end
	end
end
function ns.Beacon(...) safely(beacon, ...) end
function ns.BeaconStart() safely(start) end
