-- What a boss drops, beside the big window, with Lootlight's judgement of each thing. On the first page: the best of the whole dungeon.
-- Lootlight has the numbers (Lootlight.Boss); nothing is worked out while this window is closed.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local W, ROW, MOST = 330, 32, 12
local box, rows, tries = nil, {}, 0
function ns.HasLoot() return type(Lootlight) == "table" and Lootlight.Boss ~= nil end
local function row(i)
	if rows[i] then return rows[i] end
	local r = CreateFrame("Button", nil, box)
	r:SetSize(W - 24, ROW - 2)
	r:SetPoint("TOPLEFT", 12, -30 - (i - 1) * ROW)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(26, 26)
	r.icon:SetPoint("LEFT")
	r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	r.name:SetPoint("TOPLEFT", 32, -3)
	r.odds = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	r.odds:SetPoint("TOPRIGHT", -2, -3)
	r.say = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	r.say:SetPoint("TOPLEFT", 32, -16)
	r.say:SetWidth(W - 60)
	r.say:SetJustifyH("LEFT")
	r.say:SetWordWrap(false)
	r:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink(self.link)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	r:SetScript("OnClick", function(self) if self.boss then ns.GoTo(self.boss) end end)
	rows[i] = r
	return r
end
function ns.DrawLoot(win, d, page) -- with every change of the page
	if not (ns.db.loot and d and ns.HasLoot()) or ns.fight and not ns.look then if box then box:Hide() end return end
	if not box then
		box = CreateFrame("Frame", "EncounterlightLoot", win)
		box:SetSize(W, 80)
		box:SetClampedToScreen(true)
		box:EnableMouse(true)
		box:SetMovable(true)
		box:RegisterForDrag("LeftButton")
		box:SetScript("OnDragStart", function(self) if not ns.db.lock then self:StartMoving() end end)
		box:SetScript("OnDragStop", function(self)
			self:StopMovingOrSizing()
			local x, y = self:GetLeft(), self:GetTop()
			if x and y then ns.db.lootAt = { x, y } end
		end)
		ns.GameFrame(box, "Loot", function() ns.db.loot = false; ns.Refresh() end)
		box.none = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		box.none:SetPoint("TOPLEFT", 14, -34)
		box.none:SetWidth(W - 28)
		box.none:SetJustifyH("LEFT")
		box.rolls = CreateFrame("Button", nil, box, "UIPanelButtonTemplate")
		box.rolls:SetSize(120, 18)
		box.rolls:SetPoint("BOTTOMLEFT", 12, 10)
		box.rolls:SetText("Who rolled what")
		box.rolls:SetScript("OnClick", function() if Lootlight.Rolls then Lootlight.Rolls() end end)
	end
	ns.Beside(box, W, ns.db.lootAt)
	local list, late = {}, false
	for i, b in ipairs(d) do
		if i == page or page < 1 or page > #d then
			local got, more = Lootlight.Boss(b.npc, b.enc)
			late = late or more
			for _, e in ipairs(got) do
				if i == page or e.kind == "up" then e.boss, e.from = i ~= page and i or nil, i ~= page and b.name or nil; list[#list + 1] = e end
			end
		end
	end
	table.sort(list, function(a, b)
		if (a.kind == "up") ~= (b.kind == "up") then return a.kind == "up" end
		if a.kind == "up" and a.pct ~= b.pct then return a.pct > b.pct end
		return a.id < b.id
	end)
	local n = math.min(#list, MOST)
	for i = 1, n do
		local e, r = list[i], row(i)
		r.link, r.boss = e.link, e.boss
		r.icon:SetTexture(e.icon)
		r.name:SetText(e.link)
		r.odds:SetText(e.odds)
		r.say:SetText((e.from and "|cff999999" .. e.from .. ":|r " or "") .. "|c" .. e.color .. e.text .. "|r")
		r:Show()
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	local whole = page < 1 or page > #d
	box.none:SetText(n > 0 and "" or late and "One moment ..." or whole and "Nothing here is better than what you wear, as far as I know." or "I don't know what this boss drops yet.")
	box:SetHeight(64 + math.max(n * ROW, 30))
	box:Show()
	if late and tries < 8 then -- the game fetches the names of things it hasn't seen
		tries = tries + 1
		C_Timer.After(0.5, function() if box:IsShown() then ns.Refresh() end end)
	elseif not late then tries = 0 end
end
