-- The reminder, the marks in the talent window, and the window with both plans and the options.
local _, ns = ...
local CreateFrame = ns.CreateFrame or CreateFrame -- speaks the chosen language (Menu.lua)
local print = ns.print or print
-- Kept here too: the game may read the .toc only when it starts, not on /reload.
ns.VERSION = "0.10.2"
local DEFAULTS = { talents = true, legacy = true, train = true, marks = true, banner = true, why = true, chat = true, mini = true, sound = false, frame = true, lock = false }
local DONE, NEXT = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t ", "|TInterface\\ChatFrame\\ChatFrameExpandArrow:12:12|t "
local function frame(name, w, h, strata, title, close)
	local f = CreateFrame("Frame", name, UIParent)
	f:SetSize(w, h)
	f:SetFrameStrata(strata)
	f:SetClampedToScreen(true)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:Hide()
	ns.GameFrame(f, title, close)
	return f
end
local function text(f, font, x, y, w)
	local t = f:CreateFontString(nil, "OVERLAY", font)
	t:SetPoint("TOPLEFT", x, y)
	if w then t:SetWidth(w); t:SetJustifyH("LEFT") end
	return t
end
local function button(f, str, w, x, y, fn)
	local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	b:SetSize(w, 20)
	b:SetPoint("TOPLEFT", x, y)
	b:SetText(str)
	b:SetScript("OnClick", fn)
	return b
end

---------------------------------------------------------------- the reminder
local W = 380
local shut -- its red cross
local note = frame("TalentlightFrame", W, 80, "HIGH", "Talentlight", function() shut() end)
local body = text(note, "GameFontHighlight", 14, -30, W - 110)
body:SetSpacing(3)
local closed, shown = nil, nil -- the points it was closed at; what it last told
button(note, "Plan", 74, W - 86, -28, function() ns.Toggle() end)
-- Opens the game's talent window. The game must see its own button pressed: opened by an addon, the window may refuse to spend
-- points. Such a button also ties the reminder's hands in a fight, so nothing here touches the reminder then.
local open = CreateFrame("Button", "TalentlightOpen", note, "UIPanelButtonTemplate,SecureActionButtonTemplate")
open:SetSize(74, 20)
open:SetPoint("TOPLEFT", W - 86, -52)
open:SetText("Talents")
open:RegisterForClicks("AnyUp")
open:SetAttribute("useOnKeyDown", false) -- once a press, or it would open and close
open:SetAttribute("type", "click")
open:Hide()
local legacy = CreateFrame("Button", "TalentlightLegacy", note, "UIPanelButtonTemplate,SecureActionButtonTemplate") -- the same for the Legacy window
legacy:SetSize(74, 20)
legacy:SetText("Legacy")
legacy:RegisterForClicks("AnyUp")
legacy:SetAttribute("useOnKeyDown", false)
legacy:SetAttribute("type", "click")
legacy:Hide()

function ns.Place(reset)
	if reset then ns.db.at = nil end
	if InCombatLockdown() then return end
	note:ClearAllPoints()
	if ns.db.at then note:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ns.db.at[1], ns.db.at[2])
	else note:SetPoint("TOP", UIParent, "TOP", 0, -120) end
end
note:SetScript("OnDragStart", function(self) if not ns.db.lock and not InCombatLockdown() then self:StartMoving() end end)
note:SetScript("OnDragStop", function(self)
	if InCombatLockdown() then return end
	self:StopMovingOrSizing()
	local l, t = self:GetLeft(), self:GetTop()
	if l and t then ns.db.at = { l, t }; ns.Place() end
end)

local function num(v) if issecretvalue and issecretvalue(v) then return nil end return tonumber(v) end
local function points(s) return s and s.free or 0 end
local function tell(out, s, what, plan)
	if points(s) == 0 then return end
	local head = ("|cffffd100%s|r |cff9d9d9d(%s)|r"):format((s.free == 1 and "1 %s point" or s.free .. " %s points"):format(what), plan)
	if #s.take > 0 then
		out[#out + 1] = head .. "\nTake |cff7fd4ff" .. ns.TakeText(s) .. "|r"
		local why = ns.db.why and s.take[1].row.why
		if why then out[#out + 1] = "|cff9d9d9d" .. why .. "|r" end
	elseif s.blocked then out[#out + 1] = head .. "\n" .. s.blocked .. " is not open yet. Take any talent you like in this tree first."
	elseif s.live and #s.rows > 0 then out[#out + 1] = head .. "\nThis plan is complete: spend it as you like." end
end
local hooked, look, banner, second = false, nil, nil, nil
local eyes = {}
local beside
local function watch() -- hears when the game's talent window opens and closes
	local f = PlayerSpellsFrame
	if f and not hooked then
		hooked = true
		-- A frame of its own in there, not a hook on the game's: that keeps the controller interface working.
		local eye = CreateFrame("Frame")
		eye:SetParent(f)
		eye:SetScript("OnShow", function() look(0.05) end)
		eye:SetScript("OnHide", function() if banner then banner:Hide() end look(0.05) end)
	end
	return f
end
local function legacyWindow() -- the game's Legacy window, once it is there; hears when it opens and closes
	local f = LegacySystemFrame
	if type(f) ~= "table" or not f.IsShown then return nil end
	if not eyes[f] then
		eyes[f] = CreateFrame("Frame")
		eyes[f]:SetParent(f)
		eyes[f]:SetScript("OnShow", function() look(0.05) end)
		eyes[f]:SetScript("OnHide", function() if second then second:Hide() end look(0.05) end)
	end
	return f
end
local function inTheWay() -- a window of the game is open where the same is shown on it and above it
	local l = legacyWindow()
	if l and l:IsShown() and (ns.db.marks or ns.db.banner) then return true end
	local f = watch()
	if not f then return false end
	return ns.db.marks and f:IsShown()
end
local function gold() return GetMoney and num(GetMoney()) end
local near, wide = false, false -- a trainer is close by; and the reminder is up because of that
local function lesson(out)
	local t = ns.train
	if not t or #t.now == 0 then wide = false; return end
	-- Closed: quiet until a level brings something new, or a trainer is close by.
	if (ns.db.trainOff or 0) >= t.top and not wide then return end
	local names = {}
	for pass = 1, 2 do -- new spells first, then higher ranks
		for _, e in ipairs(t.now) do if (e.rank > 1) == (pass == 2) then names[#names + 1] = ns.SpellLabel(e) end end
	end
	local more = #names - 5
	out[#out + 1] = ("|cffffd100%d to learn at your trainer|r |cff9d9d9d(%s)|r\n|cff7fd4ff%s|r%s"):format(#names, ns.MoneyText(t.cost), table.concat(names, ", ", 1, math.min(5, #names)), more > 0 and " and " .. more .. " more" or "")
	local have = gold()
	if have and have < t.cost then out[#out + 1] = "|cffff8040You have " .. ns.MoneyText(have) .. ": not enough for all of it|r" end
	local where = ns.WhereText()
	if where then out[#out + 1] = "|cff9d9d9d" .. where .. "|r" end
end
-- Whether a trainer came close: looked at only when the game says that the place changed.
local function approach()
	local t = ns.train
	local _, d = ns.Nearest()
	local is = d ~= nil and d < 160
	if is and not near and t and #t.now > 0 then wide = (ns.db.nearOff or "") ~= t.top .. ":" .. #t.now end
	if not is then wide = false end
	near = is
end
-- The same in the chat, for the player alone: once for each new point, and for what the trainer has once a level
-- and once more by a trainer. The box may come and go in between.
local told, points0 = {}, 0
local function speak(sum, T, L, lessons)
	local function say(t) print("|cffffd100Talentlight:|r " .. t) end
	local more = sum > points0
	points0 = sum
	if not ns.db.chat then return end
	if more then
		for _, s in ipairs({ { T, "talent" }, { L, "Legacy" } }) do
			local p = s[1]
			if p and points(p) > 0 and #p.take > 0 then say(("%s %s point%s: take %s"):format(p.free, s[2], p.free == 1 and "" or "s", ns.TakeText(p))) end
		end
	end
	local t = ns.train
	if not lessons or not t then return end
	local key = t.top .. (wide and " near" or "")
	if told[key] then return end
	told[key] = true
	local names = {}
	for pass = 1, 2 do
		for _, e in ipairs(t.now) do
			if (e.rank > 1) == (pass == 2) then
				local ok, link = pcall(C_Spell.GetSpellLink or tostring, e.id)
				link = ok and not (issecretvalue and issecretvalue(link)) and type(link) == "string" and link:find("|H", 1, true) and link
				names[#names + 1] = link and link .. (e.rank > 1 and not link:find("%d%)%]") and " " .. e.rank or "") or ns.SpellLabel(e)
			end
		end
	end
	say(("%d to learn at your trainer (%s): %s%s"):format(#names, ns.MoneyText(t.cost), table.concat(names, ", ", 1, math.min(8, #names)), #names > 8 and " and " .. #names - 8 .. " more" or ""))
	local where = ns.WhereText()
	if where then print("   " .. where:gsub("\n", ". ")) end
end
local hush = 0 -- until then nothing is said
local function remind()
	if GetTime and GetTime() < hush then return end
	local T, L = ns.db.talents and ns.talents, ns.db.legacy and ns.legacy
	local sum = points(T) + points(L)
	if closed and sum > closed then closed = nil end -- a new point: tell again
	if closed then closed = sum end
	local out = {}
	if T and not closed then tell(out, T, "talent", T.build.name) end
	if L and not closed then tell(out, L, "Legacy", L.plan.name) end
	local before = #out
	if ns.db.train then lesson(out) end
	local lessons = #out > before
	points0 = math.min(points0, sum) -- spent: the next one is new
	if #out == 0 then shown = nil end
	if InCombatLockdown() then return end -- hidden since the fight began, and not to be touched
	if #out == 0 or inTheWay() then note:Hide() return end
	body:SetText(table.concat(out, "\n"))
	local game = TalentMicroButton or PlayerSpellsMicroButton
	local spend = game and T and not closed and points(T) > 0 or false
	if spend then open:SetAttribute("clickbutton", game) end
	open:SetShown(spend)
	local old = LegacyMicroButton and L and not closed and points(L) > 0 or false
	if old then legacy:SetAttribute("clickbutton", LegacyMicroButton) end
	legacy:ClearAllPoints()
	legacy:SetPoint("TOPLEFT", W - 86, spend and -76 or -52)
	legacy:SetShown(old)
	note:SetHeight(math.max(spend and old and 106 or (spend or old) and 82 or 58, body:GetStringHeight() + 42))
	note:Show()
	speak(sum, T, L, lessons)
	if ns.db.sound and (not shown or sum > shown) then ns.Ring("sound", 7) end
	shown = sum
end
function shut()
	closed = points(ns.db.talents and ns.talents or nil) + points(ns.db.legacy and ns.legacy or nil)
	local t = ns.train
	if t and #t.now > 0 then
		ns.db.trainOff = t.top
		if wide then ns.db.nearOff = t.top .. ":" .. #t.now end
	end
	wide = false
	if not InCombatLockdown() then note:Hide() end
end

---------------------------------------------------------------- the marks in the game's own windows
local marks, frames = {}, {} -- button -> its ring; the talent windows seen
local function ring(b)
	local m = marks[b]
	if m then return m end
	m = CreateFrame("Frame") -- made on its own and then put there: that leaves the game's window alone
	m:SetParent(b)
	m:SetPoint("TOPLEFT", -6, 6)
	m:SetPoint("BOTTOMRIGHT", 6, -6)
	m:SetFrameLevel(b:GetFrameLevel() + 5)
	for i, p in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
		local t = m:CreateTexture(nil, "OVERLAY")
		t:SetColorTexture(1, 0.82, 0, 1)
		t:SetPoint(p[1]); t:SetPoint(p[2])
		if i < 3 then t:SetHeight(3) else t:SetWidth(3) end
	end
	marks[b] = m
	return m
end
local function mark()
	for _, m in pairs(marks) do m:Hide() end
	if not ns.db.marks or InCombatLockdown() then return end
	local want = {}
	local function add(s) for _, e in ipairs(s and s.take or {}) do if e.row.node then want[e.row.node] = true end end end
	if ns.db.talents and ns.talents and ns.talents.live then add(ns.talents) end
	if ns.db.legacy then add(ns.legacy) end
	if not next(want) then return end
	if PlayerSpellsFrame and PlayerSpellsFrame.TalentsFrame then frames[PlayerSpellsFrame.TalentsFrame] = true end
	local page = legacyWindow()
	page = page and page:IsShown() and page.TreePage
	if page and page.LegacyTreeTraitPanel then
		frames[page.LegacyTreeTraitPanel] = true
		pcall(function() -- and on the left the tree that it is in, when another one is open
			for _, e in ipairs(ns.db.legacy and ns.legacy and ns.legacy.take or {}) do
				for _, b in ipairs(page.LegacyTreeSelectionPanel.treeButtons) do
					if b.treeData and b.treeData.treeID == e.row.tree and not b:GetChecked() then ring(b):Show() end
				end
			end
		end)
	end
	for f in pairs(frames) do
		pcall(function()
			if not f:IsShown() or f.IsInspecting and f:IsInspecting() then return end
			local cfg = f.GetConfigID and f:GetConfigID()
			if cfg and not (ns.talents and cfg == ns.talents.config or ns.legacy and ns.legacy.configs[cfg]) then return end
			for b in f:EnumerateAllTalentButtons() do
				local id = b.GetNodeID and b:GetNodeID()
				if id and want[id] then ring(b):Show() end
			end
		end)
	end
end

---------------------------------------------------------------- the plan, on top of the game's talent window
local turn
local function plan()
	local f = watch()
	local tf, T = f and f.TalentsFrame, ns.talents
	local ok, here = pcall(function()
		if not (ns.db.banner and T and T.live and f:IsShown() and tf:IsShown()) or tf.IsInspecting and tf:IsInspecting() then return false end
		local cfg = tf.GetConfigID and tf:GetConfigID()
		return not cfg or cfg == T.config -- the second talent set is not the one the plan is read from
	end)
	if not ok or not here then if banner then banner:Hide() end return end
	if not banner then
		local b = CreateFrame("Frame", "TalentlightBanner", UIParent)
		b:SetSize(560, 62)
		b:SetFrameStrata("HIGH")
		b:EnableMouse(true)
		b:Hide()
		ns.GameFrame(b, "Talentlight", function() ns.db.banner = false; b:Hide(); print("|cffffd100Talentlight:|r the plan above the talent window is off. A tick in Talentlight's window brings it back.") end)
		b.name = text(b, "GameFontNormal", 14, -25, 420)
		b.name:SetWordWrap(false)
		b.next = text(b, "GameFontHighlightSmall", 14, -42, 420)
		b.next:SetWordWrap(false)
		b.change = button(b, "Other plan", 100, 448, -30, function() ns.db.build = turn(ns.list or {}, ns.db.build); ns.Refresh() end)
		banner = b
		ns.WearFrames()
	end
	local mine, theirs = UIParent:GetEffectiveScale() or 1, f:GetEffectiveScale() or 1
	banner:SetScale(mine > 0 and theirs / mine or 1)
	banner:ClearAllPoints()
	local top, all = f:GetTop(), UIParent:GetHeight()
	if top and all and top * theirs + 66 * theirs > all * mine then banner:SetPoint("TOP", f, "BOTTOM", 0, -8) -- no room above
	else banner:SetPoint("BOTTOM", f, "TOP", 0, 8) end
	banner.name:SetText("Plan: " .. T.build.name .. (T.auto and " |cff9d9d9d(chosen by your points)|r" or ""))
	local r = T.take[1] and T.take[1].row or T.next
	if not r then banner.next:SetText("|cff4de06aThis plan is complete.|r")
	elseif #T.take > 0 then banner.next:SetText("Take now: |cff7fd4ff" .. ns.TakeText(T) .. "|r")
	else banner.next:SetText(("Next point: |cff7fd4ff%s |cffffffff%d/%d|r"):format(r.name, math.min(r.rank + 1, r.max), r.max)) end
	banner:Show()
end

-- The same above the game's Legacy window, and a button of ours below its tabs.
local function legacyPlan()
	local f, L = legacyWindow(), ns.legacy
	if not (f and f:IsShown() and L) or InCombatLockdown() then if second then second:Hide() end return end
	if not beside and f.Tabs and f.Tabs[#f.Tabs] then
		local b = CreateFrame("Button", "TalentlightLegacyTab") -- made on its own and then put there, as the marks
		b:SetParent(f)
		b:SetSize(44, 44)
		b:SetPoint("TOP", f.Tabs[#f.Tabs], "BOTTOM", 0, -14)
		b:SetFrameLevel((f:GetFrameLevel() or 1) + 5)
		local edge = b:CreateTexture(nil, "BACKGROUND")
		edge:SetAllPoints()
		edge:SetColorTexture(0.42, 0.33, 0.18)
		local icon = b:CreateTexture(nil, "ARTWORK")
		icon:SetPoint("TOPLEFT", 2, -2)
		icon:SetPoint("BOTTOMRIGHT", -2, 2)
		icon:SetTexture("Interface\\AddOns\\Talentlight\\icon.tga")
		local glow = b:CreateTexture(nil, "HIGHLIGHT")
		glow:SetAllPoints()
		glow:SetColorTexture(1, 1, 1, 0.15)
		b:SetScript("OnClick", function() ns.Toggle() end)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			ns.TipText(GameTooltip, "Talentlight")
			ns.AddLine(GameTooltip, "Your plans for talents and Legacy points", 1, 1, 1)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		beside = b
	end
	if not ns.db.banner then if second then second:Hide() end return end
	if not second then
		local b = CreateFrame("Frame", "TalentlightLegacyBanner", UIParent)
		b:SetSize(560, 62)
		b:SetFrameStrata("HIGH")
		b:EnableMouse(true)
		b:Hide()
		ns.GameFrame(b, "Talentlight", function() ns.db.banner = false; b:Hide(); print("|cffffd100Talentlight:|r the plan above the talent window is off. A tick in Talentlight's window brings it back.") end)
		b.name = text(b, "GameFontNormal", 14, -25, 420)
		b.name:SetWordWrap(false)
		b.next = text(b, "GameFontHighlightSmall", 14, -42, 420)
		b.next:SetWordWrap(false)
		b.change = button(b, "Other plan", 100, 448, -30, function() ns.db.legacyPlan = turn(ns.Legacy, ns.db.legacyPlan); ns.Refresh() end)
		second = b
		ns.WearFrames()
	end
	local mine, theirs = UIParent:GetEffectiveScale() or 1, f:GetEffectiveScale() or 1
	second:SetScale(mine > 0 and theirs / mine or 1)
	second:ClearAllPoints()
	local top, all = f:GetTop(), UIParent:GetHeight()
	if top and all and top * theirs + 74 * theirs > all * mine then second:SetPoint("TOP", f, "BOTTOM", 0, -8)
	else second:SetPoint("BOTTOM", f, "TOP", 0, 16) end -- the crown of the picture stands out at the top
	second.name:SetText("Legacy plan: " .. L.plan.name .. (L.auto and " |cff9d9d9d(chosen for your level)|r" or ""))
	local r = L.take[1] and L.take[1].row or L.next
	local where = ""
	pcall(function()
		for _, b in ipairs(f.TreePage.LegacyTreeSelectionPanel.treeButtons) do
			if r and b.treeData.treeID == r.tree and type(b.treeData.name) == "string" then where = " |cff9d9d9d(" .. b.treeData.name .. ")|r" end
		end
	end)
	if not L.live then second.next:SetText("Legacy points open at level 25.")
	elseif not r then second.next:SetText("|cff4de06aThis plan is complete.|r")
	elseif #L.take > 0 then second.next:SetText("Take now: |cff7fd4ff" .. ns.TakeText(L) .. "|r" .. where)
	else second.next:SetText(("Next point: |cff7fd4ff%s |cffffffff%d/%d|r"):format(r.name, math.min(r.rank + 1, r.max), r.max) .. where) end
	second:Show()
end

---------------------------------------------------------------- the window
local win, left, right, third, build, goal, ticks
local lessons, MOST = {}, 20 -- the lines under the trainer, and how many spells of one level at most
local LW, RW, TW = 310, 330, 300
local function lines(s)
	local out = {}
	for _, r in ipairs(s.rows) do
		local have = math.min(r.rank, r.to)
		local str = ("%s %d/%d"):format(r.name, have, r.to)
		if have >= r.to then out[#out + 1] = DONE .. "|cff9d9d9d" .. str .. "|r"
		elseif r == s.next then
			out[#out + 1] = NEXT .. "|cffffd100" .. str .. "|r"
			if ns.db.why and r.why then out[#out + 1] = "|cff7fd4ff" .. r.why .. "|r" end
		else out[#out + 1] = "      " .. str end
	end
	return out
end
local function extras(T) -- "2 extra points in Furor."
	local t = {}
	for i, e in ipairs(T.extra or {}) do if i <= 3 then t[i] = ("%d%s in %s"):format(e.n, e.more and " extra" or "", e.name) end end
	if #t == 0 then return T.outside .. " of your points are not in this build." end
	return "More than this build needs: " .. table.concat(t, ", ") .. (#T.extra > 3 and " and others." or ".")
end
-- One line of the trainer's list: a level with its sum and a rule under it, or a spell with its picture and price.
local function lessonLine(i, y, tall, name, price, pic)
	local r = lessons[i]
	if not r then
		r = { pic = win:CreateTexture(nil, "ARTWORK"), rule = win:CreateTexture(nil, "ARTWORK"), name = text(win, "GameFontHighlight", 0, 0), price = text(win, "GameFontHighlightSmall", 0, 0) }
		r.pic:SetSize(16, 16)
		r.pic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		r.rule:SetSize(TW, 1)
		r.rule:SetColorTexture(0.6, 0.48, 0.28, 0.6)
		r.name:SetJustifyH("LEFT"); r.name:SetWordWrap(false)
		r.price:SetJustifyH("RIGHT")
		lessons[i] = r
	end
	local x = pic and 30 or 0
	r.name:ClearAllPoints(); r.name:SetPoint("TOPLEFT", third, "BOTTOMLEFT", x, -y)
	r.name:SetWidth(TW - x - 74)
	r.price:ClearAllPoints(); r.price:SetPoint("TOPRIGHT", third, "BOTTOMLEFT", TW, -y - 1)
	r.pic:ClearAllPoints(); r.pic:SetPoint("TOPLEFT", third, "BOTTOMLEFT", 8, -y + 2)
	r.rule:ClearAllPoints(); r.rule:SetPoint("TOPLEFT", third, "BOTTOMLEFT", 0, -y - 16)
	r.name:SetText(name); r.price:SetText(price)
	if pic then r.pic:SetTexture(pic) end
	r.pic:SetShown(pic and true or false); r.rule:SetShown(not pic)
	r.name:Show(); r.price:Show()
	return y + tall
end
local function picture(id) return C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id) or 134400 end
local function fill()
	if not win or not win:IsShown() then return end
	local T, L = ns.talents, ns.legacy
	if T then
		build:SetText((T.auto and "Auto: " or "") .. T.build.name)
		local out = lines(T)
		if not T.live then table.insert(out, 1, "|cffff8040The game has not shown your talents yet.|r") end
		if T.lost > 0 then out[#out + 1] = "|cffff8040The game has changed: " .. T.lost .. " talents of this build are gone.|r" end
		if T.live and T.outside > 0 then out[#out + 1] = "|cff9d9d9d" .. extras(T) .. " That is fine: go on from here.|r" end
		left:SetText(table.concat(out, "\n"))
	else build:SetText("-"); left:SetText(ns.why or "") end
	goal:SetText((L.auto and "Auto: " or "") .. L.plan.name)
	local out = lines(L)
	if not L.live then out[#out + 1] = "|cffff8040The game does not show your Legacy points yet. They open at level 25 on any of your characters.|r"
	elseif L.outside > 0 then out[#out + 1] = "|cff9d9d9d" .. L.outside .. " of your points are not in this plan.|r" end
	right:SetText(table.concat(out, "\n"))
	local t = ns.train
	out = {}
	local n, y = 0, 12
	local function part(title, l, colour)
		n = n + 1
		y = lessonLine(n, y, 23, colour .. title .. "|r", "|cffffd100" .. ns.MoneyText(l.cost) .. "|r")
		for i, e in ipairs(l) do
			if i > MOST then n = n + 1; y = lessonLine(n, y, 19, ("and %d more"):format(#l - MOST), "", ""); break end
			n = n + 1
			y = lessonLine(n, y, 19, ns.SpellLabel(e) or "?", "|cff9d9d9d" .. ns.MoneyText(e.cost) .. "|r", picture(e.id))
		end
		y = y + 14 -- air between the levels
	end
	if #t.now > 0 then
		t.now.cost = t.cost
		part("You can learn now", t.now, "|cff4de06a")
	else out[#out + 1] = DONE .. "You have learned everything up to your level." end
	local where = #t.now > 0 and ns.WhereText()
	if where then out[#out + 1] = "|cff7fd4ff" .. where .. "|r" end
	for _, s in ipairs(t.soon) do if #s > 0 then part("From level " .. s.level, s, "|cffffd100") end end
	third:SetText(table.concat(out, "\n"))
	for i = n + 1, #lessons do local r = lessons[i]; r.name:Hide(); r.price:Hide(); r.pic:Hide(); r.rule:Hide() end
	local h = math.max(left:GetStringHeight() + 90, third:GetStringHeight() + y + 76, right:GetStringHeight() + 90 + ticks)
	win:SetHeight(h + 20)
end
-- The next of a list, with automatic (nil) between the last and the first.
function turn(list, key)
	local at = 0
	for i, e in ipairs(list) do if e.key == key then at = i end end
	return list[at + 1] and list[at + 1].key or nil
end
local function make()
	win = frame("TalentlightWindow", LW + RW + TW + 64, 400, "DIALOG", "Talentlight", function() win:Hide() end)
	win:SetPoint("CENTER")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	text(win, "GameFontNormalLarge", 16, -36):SetText("Talents")
	build = button(win, "", 196, 110, -34, function() ns.db.build = turn(ns.list or {}, ns.db.build); ns.Refresh() end)
	left = text(win, "GameFontHighlight", 16, -74, LW)
	left:SetSpacing(4)
	local x0 = LW + 32
	text(win, "GameFontNormalLarge", x0, -36):SetText("Legacy")
	goal = button(win, "", 220, x0 + 86, -34, function() ns.db.legacyPlan = turn(ns.Legacy, ns.db.legacyPlan); ns.Refresh() end)
	right = text(win, "GameFontHighlight", x0, -74, RW)
	right:SetSpacing(4)
	local x1 = x0 + RW + 16
	text(win, "GameFontNormalLarge", x1, -36):SetText("At your class trainer")
	third = text(win, "GameFontHighlight", x1, -74, TW)
	third:SetSpacing(4)
	for _, at in ipairs({ x0 - 9, x1 - 9 }) do -- between the columns
		local l = win:CreateTexture(nil, "ARTWORK")
		l:SetPoint("TOPLEFT", at, -34)
		l:SetPoint("BOTTOMLEFT", at, 14)
		l:SetWidth(1)
		l:SetColorTexture(0.6, 0.48, 0.28, 0.5)
	end
	-- Options, from the bottom up.
	local list = { { "talents", "Tell me when I have talent points" }, { "legacy", "Tell me when I have Legacy points" }, { "train", "Tell me when my trainer has something new" }, { "marks", "Mark the next one in the game's talent window" }, { "banner", "Show my plan above the game's talent window" },
		{ "why", "Say why" }, { "chat", "Say it in the chat too" }, { "sound", "Sound with a new point" }, { "mini", "Menu button by the minimap" }, { "frame", "Frame like the game's own windows" }, { "lock", "Lock the reminder in place" } }
	ticks = #list * 24 + 34
	for i, o in ipairs(list) do
		local b = CreateFrame("Button", nil, win)
		b:SetSize(RW, 24)
		b:SetPoint("BOTTOMLEFT", x0, 38 + (#list - i) * 24)
		local box = b:CreateTexture(nil, "BORDER")
		box:SetSize(24, 24); box:SetPoint("LEFT", -3, 0)
		box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
		local tick = b:CreateTexture(nil, "ARTWORK")
		tick:SetAllPoints(box)
		tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
		tick:SetShown(ns.db[o[1]])
		local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		t:SetPoint("LEFT", 26, 0)
		t:SetText(o[2])
		if o[1] == "sound" then ns.Bell(b, "sound", 7, -2, -12) end
		b:SetScript("OnClick", function()
			ns.db[o[1]] = not ns.db[o[1]]
			tick:SetShown(ns.db[o[1]])
			closed = nil
			if o[1] == "mini" then ns.ShareButton() elseif o[1] == "frame" then ns.WearFrames() end
			ns.Refresh()
		end)
	end
	local r = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
	r:SetSize(110, 20)
	r:SetPoint("BOTTOMLEFT", x0, 10)
	r:SetText("Reset position")
	r:SetScript("OnClick", function() ns.Place(true) end)
	local v = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	v:SetPoint("BOTTOMRIGHT", -12, 12)
	v:SetText("v" .. ns.VERSION)
	if UISpecialFrames and not ns.Pad then table.insert(UISpecialFrames, "TalentlightWindow") end
end
function ns.Toggle()
	if not ns.db then return end
	if win and win:IsShown() then return win:Hide() end
	if not win then make() end
	win:Show()
	ns.Refresh()
end

---------------------------------------------------------------- when to look
function ns.Refresh()
	if not ns.db then return end
	ns.Read(); ns.ReadTrain()
	approach(); remind(); mark(); plan(); legacyPlan(); fill()
end
local waiting = false
local function soon(delay) -- however many events come at once, one look
	if waiting then return end
	waiting = true
	C_Timer.After(delay or 0.2, function() waiting = false; ns.Refresh() end)
end
look = soon
local reading = false
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, e, name)
	if e == "PLAYER_LOGIN" then
		TalentlightDB = TalentlightDB or {}
		ns.db = TalentlightDB
		for k, v in pairs(DEFAULTS) do if ns.db[k] == nil then ns.db[k] = v end end
		local _, class = UnitClass("player")
		ns.Start(class); ns.StartTrain(class)
		ns.WearFrames(); ns.Place(); ns.PlaceButton()
		for _, n in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "TRAIT_CONFIG_UPDATED", "TRAIT_NODE_CHANGED",
			"TRAIT_TREE_CURRENCY_INFO_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_TALENT_UPDATE",
			"LEARNED_SPELL_IN_SKILL_LINE", "LEARNED_SPELL_IN_TAB", "TRAINER_SHOW", "TRAINER_UPDATE", "TRAINER_CLOSED", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED_INDOORS" }) do pcall(events.RegisterEvent, events, n) end
		if EventRegistry and EventRegistry.RegisterCallback then
			local function seen(_, f)
				if type(f) == "table" and f.EnumerateAllTalentButtons then frames[f] = true end
				soon(0.05)
			end
			pcall(EventRegistry.RegisterCallback, EventRegistry, "TalentFrameBase.ButtonsUpdated", seen, ns)
			pcall(EventRegistry.RegisterCallback, EventRegistry, "TalentFrameBase.ConfigUpdated", function() soon(0.05) end, events)
		end
		if EventRegistry and EventRegistry.RegisterCallback then pcall(EventRegistry.RegisterCallback, EventRegistry, "Legacy.SelectPage", function() soon(0.05) end, body) end
		pcall(events.RegisterEvent, events, "ADDON_LOADED") -- the game loads its Legacy window when it is first wanted
		soon(2)
	elseif e == "ADDON_LOADED" then
		if name == "Blizzard_LegacySystem" then soon(0.05) end
	elseif e == "PLAYER_REGEN_DISABLED" then
		note:Hide()
		if second then second:Hide() end
		for _, m in pairs(marks) do m:Hide() end
	elseif e:find("^ZONE") then -- a new place: only whether a trainer is near
		local was = wide
		approach()
		if wide ~= was then remind() end
	elseif e == "TRAINER_SHOW" or e == "TRAINER_UPDATE" then
		if reading then return end
		reading = true
		C_Timer.After(0.3, function() reading = false; ns.AtTrainer(); ns.Refresh() end)
	elseif e == "PLAYER_LEVEL_UP" then
		hush = GetTime() + 6 -- the game's own "You've reached level ..." stands there first
		C_Timer.After(6, function() hush = 0; ns.Refresh() end)
	else soon() end
end)
if not ns.Pad then
	SLASH_TALENTLIGHT1 = "/talentlight"
	SlashCmdList.TALENTLIGHT = function() ns.Toggle() end
end
function Talentlight_OnCompartment() ns.Toggle() end -- the game's own addon list by the minimap
ns.HELP = { title = "Talentlight help",
	{ head = "Plan: what to take next" },
	{ mark = "|cff7fd4ffTalents|r", "The next talents for the plan you chose. A click on the plan's name takes another one" },
	{ mark = "|cff7fd4ffLegacy|r", "The next Legacy points. They open at level 25" },
	{ mark = "|cff7fd4ffTrainer|r", "What you can learn now, what it costs, and what comes soon" },
	{ head = "Journal: how to fight" },
	{ mark = "|cffffd100Your plan|r", "Which ability to use when: one enemy, several enemies, in trouble" },
	{ mark = "|cffffd100All abilities|r", "Everything your trainer teaches. Grey: you don't have it yet" },
	{ head = "Good to know" },
	{ mark = "", "Talentlight never spends a point and never buys anything. It only shows." },
}
ns.Menu({ name = "Talentlight", order = 4, db = function() return ns.db end, { "Plan", function() ns.Toggle() end }, { "Journal", function() ns.ToggleJournal() end }, { "Help", function() ns.ShowHelp() end } })
