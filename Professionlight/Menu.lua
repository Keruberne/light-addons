-- One button by the minimap for Pathlight, Professionlight, Lootlight, Talentlight and Encounterlight together.
-- Each of them carries this file; the first one loaded makes the button, the others add their line to its menu.
local _, ns = ...
local VERSION = 1
local M = LightMenu
if type(M) ~= "table" or (M.version or 0) < VERSION then
	M = type(M) == "table" and M or { list = {} }
	M.version = VERSION
	LightMenu = M
	local W, ROW = 330, 26
	local button, menu
	local rows = {}

	-- The place and whether it shows are kept by every one of them, so that any may be removed.
	local function each(fn) for _, e in ipairs(M.list) do local db = e.db(); if db then fn(db) end end end
	local function kept(key) local v; each(function(db) if v == nil then v = db[key] end end) return v end
	function M.Set(key, value) each(function(db) db[key] = value end); M.Place() end

	local function fill()
		local n = 0
		for _, e in ipairs(M.list) do
			if e.db() then
				n = n + 1
				local r = rows[n]
				if not r then
					r = { name = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlight") }
					r.name:SetPoint("TOPLEFT", 12, -34 - (n - 1) * ROW)
					for i = 1, 3 do
						local b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
						b:SetSize(66, 20)
						b:SetPoint("TOPLEFT", 116 + (i - 1) * 69, -31 - (n - 1) * ROW)
						b:SetScript("OnClick", function(self) menu:Hide(); self.act() end)
						r[i] = b
					end
					rows[n] = r
				end
				r.name:SetText(e.name)
				local at = 0
				for _, a in ipairs(e) do
					local label = a[1]
					if type(label) == "function" then label = label() end
					if label then
						at = at + 1
						r[at].act = a[2]
						r[at]:SetText(label)
						r[at]:Show()
					end
				end
				for i = at + 1, 3 do r[i]:Hide() end
			end
		end
		menu:SetHeight(42 + n * ROW)
	end
	function M.Toggle()
		if not menu then
			menu = CreateFrame("Frame", "LightMenuFrame", UIParent)
			menu:SetWidth(W)
			menu:SetFrameStrata("DIALOG")
			menu:SetClampedToScreen(true)
			menu:EnableMouse(true)
			menu:Hide()
			local bg = menu:CreateTexture(nil, "BACKGROUND")
			bg:SetAllPoints()
			bg:SetColorTexture(0.04, 0.05, 0.07, 0.96)
			local t = menu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			t:SetPoint("TOPLEFT", 12, -10)
			t:SetText("Light addons")
			local x = CreateFrame("Button", nil, menu, "UIPanelCloseButton")
			x:SetSize(22, 22)
			x:SetPoint("TOPRIGHT", -3, -4)
			x:SetScript("OnClick", function() menu:Hide() end)
			-- A click anywhere else closes it. It listens only while it is open.
			menu:SetScript("OnShow", function() pcall(menu.RegisterEvent, menu, "GLOBAL_MOUSE_DOWN") end)
			menu:SetScript("OnHide", function() menu:UnregisterAllEvents() end)
			menu:SetScript("OnEvent", function() if not menu:IsMouseOver() and not (button and button:IsMouseOver()) then menu:Hide() end end)
		end
		if menu:IsShown() then return menu:Hide() end
		fill()
		menu:ClearAllPoints()
		menu:SetPoint("TOPRIGHT", button, "BOTTOMLEFT", 6, 6)
		menu:Show()
	end

	local function put()
		local a, r = math.rad(kept("miniAt") or kept("angle") or 262), Minimap:GetWidth() / 2 + 5
		local px, py = math.cos(a) * r, math.sin(a) * r
		if GetMinimapShape and GetMinimapShape() == "SQUARE" then
			local k = r / math.max(math.abs(math.cos(a)), math.abs(math.sin(a))) / r
			px, py = px * k, py * k
		end
		button:ClearAllPoints()
		button:SetPoint("CENTER", Minimap, "CENTER", px, py)
	end
	function M.Place()
		if not Minimap then return end
		local off = false
		each(function(db) if db.mini == false then off = true end end)
		if off then if button then button:Hide() end if menu then menu:Hide() end return end
		if not button then
			button = CreateFrame("Button", "LightMinimapButton", Minimap)
			button:SetSize(31, 31)
			button:SetFrameStrata("MEDIUM")
			button:SetFrameLevel(8)
			local icon = button:CreateTexture(nil, "BACKGROUND")
			icon:SetTexture("Interface\\Icons\\INV_Misc_Lantern_01")
			icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			icon:SetSize(18, 18)
			icon:SetPoint("CENTER", 0, 1)
			local ring = button:CreateTexture(nil, "OVERLAY")
			ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
			ring:SetSize(53, 53)
			ring:SetPoint("TOPLEFT")
			button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
			button:RegisterForDrag("LeftButton")
			button:SetScript("OnClick", function() GameTooltip:Hide(); M.Toggle() end)
			button:SetScript("OnDragStart", function(self)
				if menu then menu:Hide() end
				self:SetScript("OnUpdate", function()
					local s, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
					local x, y = GetCursorPosition()
					local at = math.floor(math.deg(math.atan2(y / s - cy, x / s - cx)) % 360 + 0.5)
					each(function(db) db.miniAt = at end)
					put()
				end)
			end)
			button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
			button:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_LEFT")
				GameTooltip:SetText("Light addons")
				GameTooltip:AddLine("Click: the menu\nDrag: move the button\nTo hide it: the options of any of them", 1, 1, 1)
				GameTooltip:Show()
			end)
			button:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end
		put()
		button:Show()
	end
end
function ns.Menu(e)
	M.list[#M.list + 1] = e
	table.sort(M.list, function(a, b) return a.order < b.order end)
end
function ns.PlaceButton() M.Place() end
function ns.ShareButton() M.Set("mini", ns.db.mini) end -- after its tick in the options
