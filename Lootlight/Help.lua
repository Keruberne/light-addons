-- What the arrows, the lists and the buttons mean, and what Lootlight does by itself. Opened by a button, never on its own.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local W = 480
local help, rows = nil, {}
local PAGE = {
	{ head = "Arrows on gear in your bags" },
	{ arrow = "up", "Better for you, and you can use it now" },
	{ arrow = "soon", "Better for you, but your level is too low: keep it" },
	{ arrow = "second", "Better for your second talent set" },
	{ arrow = "alt", "Better for another of your characters: send it" },
	{ arrow = "down", "Worse than yours, or not for your class" },
	{ arrow = "never", "Bound to you, and not for your class: nobody can use it" },
	{ mark = "|cff999999-|r", "No arrow: about as good, or read it yourself. Tools never get one" },
	{ mark = "|cff1eff0022|r", "Item level. Higher is not always better: trust the arrow" },
	{ mark = "|cff80d4ffBoE|r", "Not bound to you yet: you can still sell it or send it" },
	{ head = "The lists in My bags" },
	{ mark = "|cffffb84dCan go|r", "You don't need it: sell it" },
	{ mark = "|cffd98cffSend|r", "One of your other characters can use it" },
	{ mark = "|cff4de06aUse now|r", "Put it on, learn it, open it or eat it" },
	{ mark = "|cffffd100Not sure|r", "Lootlight can't tell: you decide" },
	{ mark = "|cff7fd4ffKeep|r", "You need it, and the line says why" },
	{ mark = "|cffffd100Junk|r", "This button: always sell it at a vendor" },
	{ mark = "|cffffd100Undo|r", "This button: let Lootlight judge it again" },
	{ head = "What it does by itself" },
	{ on = "sell", "Sells worse gear at a vendor, if you wore it or it is bound to you" },
	{ on = "never", "Sells gear with a red X at a vendor" },
	{ on = "junk", "Sells grey junk when you open a vendor" },
	{ on = "repair", "Repairs your gear when a vendor can" },
	{ on = "wear", "Puts on clear upgrades that are bound to you" },
	{ on = "bare", "Puts on BoE gear where you wear nothing. Never rare things, or worth a gold" },
	{ mark = "", "It never rolls, buys, sends or deletes anything without your click." },
}
local function lay() -- the words of some languages need two lines
	local y = -34
	for _, r in ipairs(rows) do
		if r.e.head then
			y = y - 8
			r.text:SetPoint("TOPLEFT", 16, y)
			y = y - 20
		else
			if r.e.on then r.mark:SetText(ns.db[r.e.on] and "|cff66ff66On|r" or "|cff999999Off|r") end
			r.text:SetPoint("TOPLEFT", 92, y)
			if r.mark then r.mark:SetPoint("TOPLEFT", 20, y) end
			if r.arrow then r.arrow:SetPoint("TOPLEFT", 26, y + 3) end
			y = y - math.max(19, (tonumber(ns.readable(r.text:GetStringHeight())) or 12) + 6)
		end
	end
	help:SetHeight(-y + 42)
end
local function build()
	help = CreateFrame("Frame", "LootlightHelp", UIParent)
	help:SetPoint("CENTER")
	help:SetWidth(W)
	help:SetFrameStrata("DIALOG")
	help:SetClampedToScreen(true)
	help:EnableMouse(true)
	help:SetMovable(true)
	help:RegisterForDrag("LeftButton")
	help:SetScript("OnDragStart", help.StartMoving)
	help:SetScript("OnDragStop", help.StopMovingOrSizing)
	ns.GameFrame(help, "Lootlight help", function() help:Hide() end)
	for i, e in ipairs(PAGE) do
		local r = { e = e, text = help:CreateFontString(nil, "OVERLAY", e.head and "GameFontNormal" or "GameFontHighlightSmall") }
		r.text:SetJustifyH("LEFT")
		r.text:SetWidth(e.head and W - 32 or W - 108)
		r.text:SetText(e.head or e[1])
		if e.arrow then
			r.arrow = help:CreateTexture(nil, "ARTWORK")
			r.arrow:SetSize(17, 20)
			r.arrow:SetTexture("Interface\\AddOns\\Lootlight\\arrow.tga")
			local t = ns.TINT[e.arrow]
			r.arrow:SetVertexColor(t[1], t[2], t[3])
			if e.arrow == "down" then r.arrow:SetRotation(math.pi) end
			if e.arrow == "never" then r.arrow:SetTexture(ns.CROSS); r.arrow:SetSize(17, 17) end
		elseif e.mark or e.on then
			r.mark = help:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			r.mark:SetText(e.mark or "")
		end
		rows[i] = r
	end
	local b = CreateFrame("Button", nil, help, "UIPanelButtonTemplate")
	b:SetSize(90, 20)
	b:SetPoint("BOTTOMLEFT", 14, 10)
	b:SetText("Options")
	b:SetScript("OnClick", function() help:Hide(); ns.ToggleOptions() end)
	local t = help:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	t:SetPoint("LEFT", b, "RIGHT", 10, 0)
	t:SetText("Everything can be turned off there.")
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "LootlightHelp") end
end
function ns.ToggleHelp()
	if not ns.db then return end
	if help and help:IsShown() then return help:Hide() end
	if not help then build() end
	lay()
	help:Show()
	help:Raise()
end
