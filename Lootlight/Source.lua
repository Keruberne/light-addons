-- In an item's tooltip: who drops it, where and how often. The numbers are in Drops.lua.
local _, ns = ...
local readable = ns.readable
local SHOWN = 2
local last, lines -- the item looked at last

local function field(text, id) -- the rest of the line that begins with this number
	local _, to = text:find("\n" .. id .. "\t", 1, true)
	return to and text:sub(to + 1, (text:find("\n", to + 1, true) or #text + 1) - 1)
end
local function place(n) return n and n ~= "" and field(ns.DropPlaces, n) or nil end
-- -> { { who and where, how often } }, the best first, at most three. nil: not known, or nobody drops it.
function ns.Source(id)
	local s = ns.DropText and field(ns.DropText, id)
	if not s then return nil end
	local from, to = s:match("^w(%d+)%-(%d+)")
	if from then return { { ("Drops: many enemies, level %d to %d"):format(from, to), "rare" } } end
	local z = s:match("^z(%d+)")
	if z then return { { ("Drops: any enemy in %s"):format(place(z) or "?"), "rare" } } end
	local out = {}
	for npc, p, old in s:gmatch("(%d+):([%d%.]*)(c?)") do
		local name, at = (field(ns.DropWho, npc) or ""):match("^([^\t]*)\t(.*)$")
		at = place(at)
		if name then
			out[#out + 1] = { "Drops: " .. name .. (at and ", " .. at or ""), p ~= "" and p .. "%" .. (old ~= "" and " (Classic)" or "") or " ", at = at }
		end
	end
	return out[1] and out or nil
end
local own, of, who -- how often this player found it himself
function ns.SourceStale() last = nil end
function ns.SourceTip(tip, id)
	if not id then return end
	if id ~= last then
		last, lines, own = id, ns.Source(id), nil
		if ns.Counted and ns.db.notes then own, of, who = ns.Counted(id) end
	end
	if own then ns.AddTwo(tip, "You found it: " .. who, ("%d of %d"):format(own, of), 0.6, 0.85, 0.6, 1, 1, 1) end
	if not lines then return end
	-- Of more than are shown, one in the zone the player is in comes first.
	local zone, here = GetRealZoneText and readable(GetRealZoneText()), nil
	for i = SHOWN + 1, #lines do if lines[i].at and lines[i].at == zone then here = lines[i] end end
	if here then ns.AddTwo(tip, here[1], here[2], 0.75, 0.75, 0.75, 1, 1, 1) end
	for i = 1, math.min(#lines, here and SHOWN - 1 or SHOWN) do ns.AddTwo(tip, lines[i][1], lines[i][2], 0.75, 0.75, 0.75, 1, 1, 1) end
end
