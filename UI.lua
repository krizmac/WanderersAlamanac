-- Wanderer's Almanac UI.lua (Ornate Spellbook Journal for WoW 3.3.5a)
local addonName, ns = ...

ns.LeftPages = {}
ns.RightPages = {}
ns.TabButtons = {}
ns.ActiveTabIndex = 2

local TEX_DIR = "Interface\\AddOns\\WanderersAlmanac\\Textures\\"

-- The book is designed at 1040x774 (native spellbook proportions).
-- 0.80 keeps the two-page spread crisp while leaving the rest of the screen usable.
local DEFAULT_UI_SCALE = 0.80
local MIN_UI_SCALE = 0.50
local MAX_UI_SCALE = 1.00

function ns.GetUIScale()
    local saved = WanderersAlmanacDB and WanderersAlmanacDB.settings
        and WanderersAlmanacDB.settings.uiScale
    local scale = tonumber(saved) or DEFAULT_UI_SCALE
    return math.max(MIN_UI_SCALE, math.min(MAX_UI_SCALE, scale))
end

function ns.SetUIScale(value)
    local scale = math.max(MIN_UI_SCALE, math.min(MAX_UI_SCALE, tonumber(value) or DEFAULT_UI_SCALE))
    if WanderersAlmanacDB then
        WanderersAlmanacDB.settings = WanderersAlmanacDB.settings or {}
        WanderersAlmanacDB.settings.uiScale = scale
    end
    if ns.MainFrame then ns.MainFrame:SetScale(scale) end
    if ns.SafetyPopover then ns.SafetyPopover:SetScale(scale) end
    return scale
end

-- Fixed clickable ribbon coordinates (in 1040x774 frame) strictly confined to each painted bottom-left ribbon
local TAB_DEFS = {
    { name = "Groups",   x = 123, y = -634, w = 55, h = 107, notch = 18 },
    { name = "Dungeons", x = 214, y = -646, w = 55, h = 123, notch = 18 },
    { name = "Players",  x = 309, y = -639, w = 54, h = 114, notch = 18 },
    { name = "Journal",  x = 400, y = -652, w = 56, h = 113, notch = 26 },
}

local BUTTON_PALETTES = {
    primary   = { bg = { 0.13, 0.29, 0.15 }, border = { 0.07, 0.16, 0.08 }, text = { 0.99, 0.96, 0.90 } },
    forest    = { bg = { 0.13, 0.29, 0.15 }, border = { 0.07, 0.16, 0.08 }, text = { 0.99, 0.96, 0.90 } },
    crimson   = { bg = { 0.45, 0.11, 0.09 }, border = { 0.27, 0.05, 0.04 }, text = { 0.99, 0.96, 0.90 } },
    purple    = { bg = { 0.34, 0.21, 0.56 }, border = { 0.18, 0.10, 0.32 }, text = { 0.99, 0.96, 0.90 } },
    parchment = { bg = { 0.91, 0.84, 0.70 }, border = { 0.65, 0.52, 0.35 }, text = { 0.24, 0.15, 0.08 } },
    soft      = { bg = { 0.87, 0.79, 0.64 }, border = { 0.68, 0.56, 0.39 }, text = { 0.29, 0.19, 0.11 } },
    active    = { bg = { 0.24, 0.15, 0.09 }, border = { 0.15, 0.09, 0.05 }, text = { 0.99, 0.96, 0.90 } },
}

function ns.StyleLeatherCover(frame)
    frame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    frame:SetBackdropColor(0.22, 0.13, 0.07, 0.99)
    frame:SetBackdropBorderColor(0.12, 0.07, 0.03, 1)
end

function ns.StyleParchmentCard(frame, alpha)
    frame:SetBackdrop({
        bgFile = TEX_DIR .. "TileParchment",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 128,
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    frame:SetBackdropColor(1, 0.97, 0.91, alpha or 0.97)
    frame:SetBackdropBorderColor(0.62, 0.49, 0.33, 0.92)
    if not frame._parchOverlay then
        local tex = frame:CreateTexture(nil, "BORDER")
        tex:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -3)
        tex:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
        tex:SetTexture(TEX_DIR .. "CardParchment")
        frame._parchOverlay = tex
    end
    frame._parchOverlay:SetVertexColor(1, 0.98, 0.94, (alpha or 0.97) * 0.88)
end

function ns.StyleTapedCard(frame)
    ns.StyleParchmentCard(frame, 0.98)
    if not frame._tapeTex then
        local tape = frame:CreateTexture(nil, "OVERLAY")
        tape:SetSize(40, 8)
        tape:SetPoint("TOP", frame, "TOP", 0, 3)
        tape:SetTexture(0.90, 0.82, 0.63, 0.88)
        frame._tapeTex = tape
    end
end

function ns.CreateInkHeading(parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    fs:SetTextColor(0.17, 0.11, 0.06)
    fs:SetShadowColor(0, 0, 0, 0)
    fs:SetShadowOffset(0, 0)
    fs:SetText(string.upper(text or ""))
    return fs
end

function ns.CreateInkText(parent, sizeTemplate)
    local fs = parent:CreateFontString(nil, "OVERLAY", sizeTemplate or "GameFontHighlightSmall")
    fs:SetTextColor(0.24, 0.15, 0.08)
    fs:SetShadowColor(0, 0, 0, 0)
    fs:SetShadowOffset(0, 0)
    return fs
end

function ns.CreateInkRule(parent, width)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetSize(width or 404, 1)
    line:SetTexture(0.56, 0.43, 0.27, 0.55)
    return line
end

function ns.SetButtonPalette(btn, styleKey)
    local pal = BUTTON_PALETTES[styleKey or "parchment"] or BUTTON_PALETTES.parchment
    btn:SetBackdropColor(pal.bg[1], pal.bg[2], pal.bg[3], 1)
    btn:SetBackdropBorderColor(pal.border[1], pal.border[2], pal.border[3], 1)
    if btn.label then
        btn.label:SetTextColor(pal.text[1], pal.text[2], pal.text[3])
    end
end

function ns.CreateBookButton(parent, width, height, text, styleKey)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, height)
    btn:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(btn)
    hl:SetTexture(1, 0.96, 0.84, 0.18)

    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    btn.label:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn.label:SetShadowColor(0, 0, 0, 0)
    btn.label:SetShadowOffset(0, 0)
    btn.label:SetText(text or "")

    ns.SetButtonPalette(btn, styleKey or "parchment")
    function btn:SetText(newText)
        self.label:SetText(newText or "")
    end
    return btn
end

function ns.CreateBookInput(parent, width, height, placeholder)
    local box = CreateFrame("EditBox", nil, parent)
    box:SetSize(width, height)
    box:SetAutoFocus(false)
    box:SetFontObject(GameFontHighlight)
    box:SetFont("Fonts\\FRIZQT__.TTF", 12)
    box:SetTextColor(0.17, 0.10, 0.06)
    box:SetShadowColor(0, 0, 0, 0)
    box:SetShadowOffset(0, 0)
    box:SetTextInsets(7, 7, 2, 2)
    box:SetBackdrop({
        bgFile = TEX_DIR .. "TileParchment",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 128,
        edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    box:SetBackdropColor(1, 0.98, 0.94, 1)
    box:SetBackdropBorderColor(0.65, 0.52, 0.35, 0.95)

    local ph = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ph:SetFont("Fonts\\FRIZQT__.TTF", 11)
    ph:SetPoint("LEFT", box, "LEFT", 7, 0)
    ph:SetTextColor(0.55, 0.44, 0.31)
    ph:SetShadowColor(0, 0, 0, 0)
    ph:SetShadowOffset(0, 0)
    ph:SetText(placeholder or "")
    box._placeholder = ph

    local function SyncPlaceholder()
        if (box:GetText() or "") == "" and not box:HasFocus() then
            ph:Show()
        else
            ph:Hide()
        end
    end
    box:SetScript("OnEditFocusGained", function() ph:Hide() end)
    box:SetScript("OnEditFocusLost", SyncPlaceholder)
    box:HookScript("OnTextChanged", SyncPlaceholder)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    SyncPlaceholder()
    return box
end

-- Reusable Parchment Popup Menu (virtualized direct rows - zero ScrollFrame clipping bugs in 3.3.5a)
local popupMenu = nil
local POPUP_MAX_VISIBLE = 14
local POPUP_ROW_H = 20

local function RenderPopupRows(m)
    local items = m._items or {}
    local total = #items
    local visible = math.min(total, POPUP_MAX_VISIBLE)
    local maxOffset = math.max(0, total - visible)
    m._offset = math.max(0, math.min(maxOffset, m._offset or 0))

    local useScroll = (total > POPUP_MAX_VISIBLE)
    local rowW = (m._width or 180) - (useScroll and 28 or 12)
    local baseLvl = (m:GetFrameLevel() or 10) + 2

    for i = 1, POPUP_MAX_VISIBLE do
        local r = m.rows[i]
        local itemIdx = m._offset + i
        if i <= visible and itemIdx <= total then
            local entry = items[itemIdx]
            local isHeader = type(entry) == "table" and entry.header == true
            local label = type(entry) == "table" and entry.label or tostring(entry)
            local value = type(entry) == "table" and (entry.value or entry.label) or entry
            local display = type(entry) == "table" and (entry.display or entry.label) or label

            r:SetFrameLevel(baseLvl)
            r:SetSize(rowW, POPUP_ROW_H)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", m, "TOPLEFT", 6, -6 - ((i - 1) * POPUP_ROW_H))
            r.txt:SetText(label)

            if isHeader then
                r:Disable()
                r.hl:SetAlpha(0)
                r.txt:SetTextColor(0.50, 0.15, 0.10)
                r:SetScript("OnClick", nil)
            else
                r:Enable()
                r.hl:SetAlpha(1)
                r.txt:SetTextColor(0.20, 0.12, 0.06)
                r:SetScript("OnClick", function()
                    m:Hide()
                    if m._onSelect then m._onSelect(value, display) end
                end)
            end
            r:Show()
        else
            r:Hide()
        end
    end

    if useScroll and m.sb then
        m._syncingSlider = true
        m.sb:SetMinMaxValues(0, maxOffset)
        m.sb:SetValue(m._offset)
        m._syncingSlider = false
        m.sb:Show()
        m.upBtn:Show()
        m.dnBtn:Show()
    elseif m.sb then
        m.sb:Hide()
        m.upBtn:Hide()
        m.dnBtn:Hide()
    end
end

local function GetPopupMenu()
    if popupMenu then return popupMenu end
    -- FULLSCREEN_DIALOG sits cleanly above the FULLSCREEN book and DIALOG Safety popover
    -- without extreme FrameLevel values or ScrollFrame scissor clipping.
    local m = CreateFrame("Frame", "WanderersAlmanacPopupMenu", ns.MainFrame or UIParent)
    m:SetFrameStrata("FULLSCREEN_DIALOG")
    m:SetFrameLevel(20)
    m:SetAlpha(1)
    m:SetClampedToScreen(true)
    m:EnableMouse(true)
    m:EnableMouseWheel(true)
    m:SetBackdrop({
        bgFile = TEX_DIR .. "TileParchment",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 128,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    m:SetBackdropColor(1, 0.98, 0.93, 1)
    m:SetBackdropBorderColor(0.32, 0.21, 0.10, 1)

    m.rows = {}
    for i = 1, POPUP_MAX_VISIBLE do
        local r = CreateFrame("Button", nil, m)
        r:SetFrameLevel(22)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT")
        r.hl:SetAllPoints(r)
        r.hl:SetTexture(0.74, 0.58, 0.36, 0.28)
        r.txt = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        r.txt:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.txt:SetPoint("RIGHT", r, "RIGHT", -6, 0)
        r.txt:SetHeight(POPUP_ROW_H)
        r.txt:SetTextColor(0.20, 0.12, 0.06)
        r.txt:SetShadowColor(0, 0, 0, 0)
        r.txt:SetShadowOffset(0, 0)
        r.txt:SetJustifyH("LEFT")
        r.txt:SetJustifyV("MIDDLE")
        r:EnableMouseWheel(true)
        r:SetScript("OnMouseWheel", function(_, delta)
            if not m._items or #m._items <= POPUP_MAX_VISIBLE then return end
            m._offset = (m._offset or 0) - (delta * 3)
            RenderPopupRows(m)
        end)
        r:Hide()
        m.rows[i] = r
    end

    -- Compact parchment scrollbar (Up / Slider / Down) for long menus like Dungeons
    local upBtn = CreateFrame("Button", nil, m)
    upBtn:SetFrameLevel(22)
    upBtn:SetSize(16, 16)
    upBtn:SetPoint("TOPRIGHT", m, "TOPRIGHT", -5, -6)
    upBtn:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    upBtn:SetBackdropColor(0.86, 0.78, 0.62, 1)
    upBtn:SetBackdropBorderColor(0.45, 0.33, 0.19, 1)
    local upTxt = upBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    upTxt:SetPoint("CENTER", 0, 0)
    upTxt:SetTextColor(0.24, 0.14, 0.06)
    upTxt:SetShadowColor(0, 0, 0, 0)
    upTxt:SetText("^")
    upBtn:SetScript("OnClick", function()
        m._offset = (m._offset or 0) - 3
        RenderPopupRows(m)
    end)
    upBtn:Hide()
    m.upBtn = upBtn

    local dnBtn = CreateFrame("Button", nil, m)
    dnBtn:SetFrameLevel(22)
    dnBtn:SetSize(16, 16)
    dnBtn:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", -5, 6)
    dnBtn:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    dnBtn:SetBackdropColor(0.86, 0.78, 0.62, 1)
    dnBtn:SetBackdropBorderColor(0.45, 0.33, 0.19, 1)
    local dnTxt = dnBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    dnTxt:SetPoint("CENTER", 0, 0)
    dnTxt:SetTextColor(0.24, 0.14, 0.06)
    dnTxt:SetShadowColor(0, 0, 0, 0)
    dnTxt:SetText("v")
    dnBtn:SetScript("OnClick", function()
        m._offset = (m._offset or 0) + 3
        RenderPopupRows(m)
    end)
    dnBtn:Hide()
    m.dnBtn = dnBtn

    local sb = CreateFrame("Slider", nil, m)
    sb:SetFrameLevel(22)
    sb:SetOrientation("VERTICAL")
    sb:SetWidth(14)
    sb:SetPoint("TOP", upBtn, "BOTTOM", 0, -2)
    sb:SetPoint("BOTTOM", dnBtn, "TOP", 0, 2)
    sb:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    sb:SetBackdropColor(0.82, 0.73, 0.56, 0.85)
    sb:SetBackdropBorderColor(0.45, 0.33, 0.19, 0.9)
    local thumb = sb:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(0.45, 0.30, 0.15, 0.95)
    thumb:SetSize(10, 28)
    sb:SetThumbTexture(thumb)
    sb:SetValueStep(1)
    sb:SetMinMaxValues(0, 1)
    sb:SetValue(0)
    sb:SetScript("OnValueChanged", function(self, val)
        if m._syncingSlider then return end
        local idx = math.floor((val or 0) + 0.5)
        if idx ~= m._offset then
            m._offset = idx
            RenderPopupRows(m)
        end
    end)
    sb:Hide()
    m.sb = sb

    m:SetScript("OnMouseWheel", function(self, delta)
        if not self._items or #self._items <= POPUP_MAX_VISIBLE then return end
        self._offset = (self._offset or 0) - (delta * 3)
        RenderPopupRows(self)
    end)

    m:Hide()
    tinsert(UISpecialFrames, "WanderersAlmanacPopupMenu")
    popupMenu = m
    return m
end

function ns.OpenBookMenu(anchorFrame, items, onSelect, menuWidth)
    local m = GetPopupMenu()
    if m:IsShown() and m._owner == anchorFrame then
        m:Hide()
        return
    end
    items = items or {}
    m._owner = anchorFrame
    m._items = items
    m._onSelect = onSelect
    m._offset = 0
    m._width = menuWidth or anchorFrame:GetWidth() or 180

    local visible = math.max(1, math.min(#items, POPUP_MAX_VISIBLE))
    m:SetSize(m._width, (visible * POPUP_ROW_H) + 12)
    m:ClearAllPoints()
    m:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -2)
    RenderPopupRows(m)
    m:Show()
end

function ns.CreateBookDropdown(parent, width, height, initialLabel, getItemsFn, onSelect)
    local btn = ns.CreateBookButton(parent, width, height, initialLabel, "parchment")
    btn.label:ClearAllPoints()
    btn.label:SetPoint("LEFT", btn, "LEFT", 8, 0)
    btn.label:SetPoint("RIGHT", btn, "RIGHT", -18, 0)
    btn.label:SetJustifyH("LEFT")

    local arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    arrow:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    arrow:SetTextColor(0.38, 0.26, 0.14)
    arrow:SetShadowColor(0, 0, 0, 0)
    arrow:SetText("v")

    btn:SetScript("OnClick", function(self)
        local list = type(getItemsFn) == "function" and getItemsFn() or getItemsFn
        ns.OpenBookMenu(self, list, function(val, lbl)
            self:SetText(lbl)
            if onSelect then onSelect(val, lbl) end
        end, width)
    end)
    return btn
end

function ns.CreateRaceMedallion(parent, size)
    local med = CreateFrame("Frame", nil, parent)
    med:SetSize(size, size)

    med.unknownBg = med:CreateTexture(nil, "BACKGROUND")
    med.unknownBg:SetAllPoints(med)
    med.unknownBg:SetTexture("Interface\\AddOns\\WanderersAlmanac\\Textures\\CardParchment")
    med.unknownBg:SetVertexColor(0.84, 0.74, 0.56, 0.90)
    med.unknownBg:Hide()

    med.unknownTxt = med:CreateFontString(nil, "OVERLAY", size >= 36 and "GameFontNormalLarge" or "GameFontNormalSmall")
    med.unknownTxt:SetPoint("CENTER", med, "CENTER", 0, 0)
    med.unknownTxt:SetTextColor(0.42, 0.30, 0.17)
    med.unknownTxt:SetShadowColor(0, 0, 0, 0)
    med.unknownTxt:SetText("?")
    med.unknownTxt:Hide()

    med.icon = med:CreateTexture(nil, "ARTWORK")
    med.icon:SetAllPoints(med)
    med.icon:SetTexCoord(0, 1, 0, 1)
    med.icon:Hide()

    function med:SetUnknown()
        self.icon:Hide()
        self.unknownBg:Show()
        self.unknownTxt:Show()
    end

    function med:SetRace(engRace)
        local tex = ns.GetRaceIconTexture and ns.GetRaceIconTexture(engRace) or nil
        if tex then
            self.unknownBg:Hide()
            self.unknownTxt:Hide()
            self.icon:SetTexture(tex)
            self.icon:SetTexCoord(0, 1, 0, 1)
            self.icon:Show()
        else
            self:SetUnknown()
        end
    end

    function med:SetClass()
        self:SetUnknown()
    end

    med:SetUnknown()
    return med
end
ns.CreateClassMedallion = ns.CreateRaceMedallion

local scrollListCounter = 0

function ns.CreateScrollList(parent, width, height)
    scrollListCounter = scrollListCounter + 1
    local scroll = CreateFrame("ScrollFrame", "WanderersAlmanacScrollFrame" .. scrollListCounter, parent, "UIPanelScrollFrameTemplate")
    scroll:SetSize(width - 22, height)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(width - 24, height)
    scroll:SetScrollChild(content)
    return scroll, content
end

function ns.SelectTab(index)
    if popupMenu and popupMenu:IsShown() then popupMenu:Hide() end
    ns.ActiveTabIndex = index
    for i = 1, #TAB_DEFS do
        local tab = ns.TabButtons[i]
        if i == index then
            ns.LeftPages[i]:Show()
            ns.RightPages[i]:Show()
            if tab and tab.activeGlow then tab.activeGlow:Show() end
            if tab and tab.activeBar then tab.activeBar:Show() end
        else
            ns.LeftPages[i]:Hide()
            ns.RightPages[i]:Hide()
            if tab and tab.activeGlow then tab.activeGlow:Hide() end
            if tab and tab.activeBar then tab.activeBar:Hide() end
        end
    end
    if ns.RefreshActiveTab then ns.RefreshActiveTab() end
end

function ns.RefreshActiveTab()
    local left = ns.LeftPages[ns.ActiveTabIndex]
    if left and left.Refresh then left:Refresh() end
end

function ns.ToggleJournal()
    if not ns.MainFrame then return end
    if ns.MainFrame:IsShown() then
        PlaySound("igQuestLogClose")
        ns.MainFrame:Hide()
    else
        PlaySound("igQuestLogOpen")
        ns.MainFrame:Show()
        if ns.RequestCatchUpSync then ns.RequestCatchUpSync(false) end
        ns.RefreshActiveTab()
    end
end

-- Reusable compact Hardcore Pre-Pull Readiness Card (Hearth, Potions, Escape CD, Durability)
function ns.CreatePrePullReadinessCard(parent, width)
    local w = width or 402
    local card = CreateFrame("Frame", nil, parent)
    card:SetSize(w, 56)
    ns.StyleParchmentCard(card, 0.96)
    card:EnableMouse(true)

    local hdr = ns.CreateInkText(card, "GameFontNormalSmall")
    hdr:SetTextColor(0.45, 0.11, 0.09)
    hdr:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -6)
    hdr:SetText("PRE-PULL READINESS")

    local checkPartyBtn = ns.CreateBookButton(card, 74, 16, "Check Party", "soft")
    checkPartyBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -6, -4)
    checkPartyBtn:SetScript("OnClick", function()
        if ns.RequestPartyReadiness and ns.RequestPartyReadiness() then
            print("|cfff59e0bWanderer's Almanac:|r Synced Pre-Pull Readiness with your party.")
            if card.RefreshReadiness then card:RefreshReadiness() end
        else
            print("|cfff59e0bWanderer's Almanac:|r Join a party or raid to sync readiness with groupmates.")
        end
    end)

    local statusSummary = ns.CreateInkText(card, "GameFontDisableSmall")
    statusSummary:SetPoint("RIGHT", checkPartyBtn, "LEFT", -6, 0)

    local row1 = ns.CreateInkText(card, "GameFontHighlightSmall")
    row1:SetPoint("TOPLEFT", hdr, "BOTTOMLEFT", 0, -4)
    row1:SetWidth(w - 16)
    row1:SetJustifyH("LEFT")

    local row2 = ns.CreateInkText(card, "GameFontHighlightSmall")
    row2:SetPoint("TOPLEFT", row1, "BOTTOMLEFT", 0, -2)
    row2:SetWidth(w - 16)
    row2:SetJustifyH("LEFT")

    local partyRule = ns.CreateInkRule(card, w - 16)
    partyRule:SetPoint("TOPLEFT", row2, "BOTTOMLEFT", 0, -5)
    partyRule:Hide()

    local partyHdr = ns.CreateInkText(card, "GameFontDisableSmall")
    partyHdr:SetTextColor(0.45, 0.11, 0.09)
    partyHdr:SetPoint("TOPLEFT", partyRule, "BOTTOMLEFT", 0, -4)
    partyHdr:SetText("PARTY READINESS")
    partyHdr:Hide()

    local partyRows = {}
    for i = 1, 4 do
        local pr = ns.CreateInkText(card, "GameFontHighlightSmall")
        pr:SetWidth(w - 16)
        pr:SetJustifyH("LEFT")
        if i == 1 then
            pr:SetPoint("TOPLEFT", partyHdr, "BOTTOMLEFT", 0, -3)
        else
            pr:SetPoint("TOPLEFT", partyRows[i - 1], "BOTTOMLEFT", 0, -2)
        end
        pr:Hide()
        partyRows[i] = pr
    end

    function card:RefreshReadiness()
        if not ns.GetPrePullReadiness then return end
        local r = ns.GetPrePullReadiness()
        local hsTxt = r.hearthReady and "|cff214a27READY|r"
            or string.format("|cff9a4e00CD %dm|r", math.max(1, math.ceil(r.hearthRemain / 60)))
        local potTxt = (r.potionCount > 0)
            and string.format("|cff214a27%d in bags|r", r.potionCount)
            or "|cff991b1bNONE|r"
        local escTxt = r.escapeReady and "|cff214a27READY|r"
            or string.format("|cff9a4e00CD %ds|r", r.escapeRemain)
        local durColor = (r.durabilityPct < 40) and "ff991b1b" or ((r.durabilityPct < 70) and "ff9a4e00" or "ff214a27")
        local durTxt = string.format("|c%s%d%%|r", durColor, r.durabilityPct)

        local allGood = r.hearthReady and (r.potionCount > 0) and r.escapeReady and (r.durabilityPct >= 50)
        statusSummary:SetText(allGood and "|cff214a27ALL READY|r" or "|cff9a4e00CHECK GEAR|r")
        row1:SetText(string.format("Hearthstone: %s   ·   Healing Potions: %s", hsTxt, potTxt))
        row2:SetText(string.format("%s: %s   ·   Lowest Gear: %s", r.escapeName, escTxt, durTxt))

        local plist, inGroup = {}, false
        if ns.GetPartyReadinessList then
            plist, inGroup = ns.GetPartyReadinessList()
        end
        if inGroup then
            if ns.BroadcastPartyReadiness then ns.BroadcastPartyReadiness(false) end
            partyRule:Show()
            partyHdr:Show()
            if #plist == 0 then
                partyHdr:SetText("PARTY READINESS (0 addon peers synced)")
                partyRows[1]:SetTextColor(0.45, 0.34, 0.22)
                partyRows[1]:SetText("Click Check Party to query addon-using groupmates.")
                partyRows[1]:Show()
                for i = 2, 4 do partyRows[i]:Hide() end
                card:SetHeight(90)
            else
                partyHdr:SetText(string.format("PARTY READINESS (%d synced)", #plist))
                local shown = math.min(#plist, 4)
                for i = 1, 4 do
                    local snap = plist[i]
                    if snap then
                        local pHs = snap.hearthReady and "|cff214a27HS OK|r"
                            or string.format("|cff9a4e00HS %dm|r", math.max(1, math.ceil((snap.hearthRemain or 60) / 60)))
                        local pPot = (snap.potionCount > 0)
                            and string.format("|cff214a27%dP|r", snap.potionCount)
                            or "|cff991b1b0P|r"
                        local pEsc = snap.escapeReady and "|cff214a27Esc OK|r"
                            or string.format("|cff9a4e00Esc %ds|r", snap.escapeRemain or 0)
                        local pDurCol = (snap.durabilityPct < 40) and "ff991b1b" or ((snap.durabilityPct < 70) and "ff9a4e00" or "ff214a27")
                        local pDur = string.format("|c%s%d%%|r", pDurCol, snap.durabilityPct or 100)
                        partyRows[i]:SetTextColor(0.22, 0.14, 0.08)
                        partyRows[i]:SetText(string.format("%s: %s · %s · %s · %s",
                            ns.FormatInkClassName(snap.name, snap.class), pHs, pPot, pEsc, pDur))
                        partyRows[i]:Show()
                    else
                        partyRows[i]:Hide()
                    end
                end
                card:SetHeight(76 + shown * 15)
            end
        else
            partyRule:Hide()
            partyHdr:Hide()
            for i = 1, 4 do partyRows[i]:Hide() end
            card:SetHeight(56)
        end
    end

    card:SetScript("OnEnter", function(self)
        if not ns.GetPrePullReadiness then return end
        local r = ns.GetPrePullReadiness()
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Hardcore Pre-Pull Checklist", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Hearthstone: " .. (r.hearthReady and "Ready" or (r.hearthRemain .. "s cooldown")), 1, 1, 1)
        GameTooltip:AddLine("Healing Potions / Healthstones: " .. tostring(r.potionCount), 1, 1, 1)
        GameTooltip:AddLine(r.escapeName .. ": " .. (r.escapeReady and "Ready" or (r.escapeRemain .. "s cooldown")), 1, 1, 1)
        GameTooltip:AddLine("Lowest Equipped Durability: " .. tostring(r.durabilityPct) .. "%", 1, 1, 1)
        if ns.GetPartyReadinessList then
            local plist, inGroup = ns.GetPartyReadinessList()
            if inGroup and #plist > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Party Addon Readiness:", 0.96, 0.78, 0.35)
                for _, snap in ipairs(plist) do
                    local okAll = snap.hearthReady and snap.potionCount > 0 and snap.escapeReady and snap.durabilityPct >= 50
                    GameTooltip:AddLine(string.format("  %s: HS %s | %d Pots | %s %s | %d%%",
                        snap.name,
                        snap.hearthReady and "OK" or "CD",
                        snap.potionCount,
                        snap.escapeName,
                        snap.escapeReady and "OK" or "CD",
                        snap.durabilityPct),
                        okAll and 0.55 or 0.96, okAll and 0.92 or 0.72, okAll and 0.58 or 0.35)
                end
            end
        end
        GameTooltip:Show()
    end)
    card:SetScript("OnLeave", function() GameTooltip:Hide() end)

    return card
end

function ns.BuildMainFrame()
    if ns.MainFrame then return end

    local f = CreateFrame("Frame", "WanderersAlmanacMainFrame", UIParent)
    f:SetSize(1040, 774)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 16)
    -- Sit above normal UI the way the world map does, so the book is not
    -- sliced up by action bars and other frames while it is open.
    f:SetFrameStrata("FULLSCREEN")
    f:SetFrameLevel(100)
    f:SetScale(ns.GetUIScale())
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScript("OnHide", function()
        if popupMenu and popupMenu:IsShown() then popupMenu:Hide() end
        if ns.SafetyPopover and ns.SafetyPopover:IsShown() then ns.SafetyPopover:Hide() end
    end)
    f:Hide()
    tinsert(UISpecialFrames, "WanderersAlmanacMainFrame")

    -- Seamless 2x2 512x512 HD Transparent Spellbook Atlas (1024x1024 total texels)
    local bgTL = f:CreateTexture(nil, "BACKGROUND")
    bgTL:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    bgTL:SetPoint("BOTTOMRIGHT", f, "CENTER", 0, 0)
    bgTL:SetTexture(TEX_DIR .. "BookBgTL")

    local bgTR = f:CreateTexture(nil, "BACKGROUND")
    bgTR:SetPoint("TOPLEFT", f, "TOP", 0, 0)
    bgTR:SetPoint("BOTTOMRIGHT", f, "RIGHT", 0, 0)
    bgTR:SetTexture(TEX_DIR .. "BookBgTR")

    local bgBL = f:CreateTexture(nil, "BACKGROUND")
    bgBL:SetPoint("TOPLEFT", f, "LEFT", 0, 0)
    bgBL:SetPoint("BOTTOMRIGHT", f, "BOTTOM", 0, 0)
    bgBL:SetTexture(TEX_DIR .. "BookBgBL")

    local bgBR = f:CreateTexture(nil, "BACKGROUND")
    bgBR:SetPoint("TOPLEFT", f, "CENTER", 0, 0)
    bgBR:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    bgBR:SetTexture(TEX_DIR .. "BookBgBR")

    -- Gold-Trimmed Top-Right Close Button nestled on the brass corner
    local closeBtn = CreateFrame("Button", nil, f)
    closeBtn:SetSize(24, 24)
    closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)
    closeBtn:SetFrameLevel(f:GetFrameLevel() + 12)
    closeBtn:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    closeBtn:SetBackdropColor(0.17, 0.09, 0.04, 0.96)
    closeBtn:SetBackdropBorderColor(0.74, 0.56, 0.26, 1)
    local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    closeTxt:SetPoint("CENTER", closeBtn, "CENTER", 0, 0)
    closeTxt:SetTextColor(0.98, 0.83, 0.45)
    closeTxt:SetShadowColor(0, 0, 0, 0)
    closeTxt:SetText("X")
    closeBtn:SetScript("OnClick", function() ns.ToggleJournal() end)

    -- Hardcore Safety Settings Popover Button (nestled next to closeBtn)
    local safetyBtn = CreateFrame("Button", nil, f)
    safetyBtn:SetSize(56, 22)
    safetyBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)
    safetyBtn:SetFrameLevel(f:GetFrameLevel() + 12)
    safetyBtn:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 8,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    safetyBtn:SetBackdropColor(0.17, 0.09, 0.04, 0.96)
    safetyBtn:SetBackdropBorderColor(0.74, 0.56, 0.26, 1)
    local safetyTxt = safetyBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    safetyTxt:SetPoint("CENTER", safetyBtn, "CENTER", 0, 0)
    safetyTxt:SetText("Safety")
    safetyTxt:SetTextColor(0.97, 0.82, 0.45)

    local safetyPop = CreateFrame("Frame", "WanderersAlmanacSafetyPopover", UIParent)
    safetyPop:SetSize(252, 144)
    safetyPop:SetPoint("TOPRIGHT", safetyBtn, "BOTTOMRIGHT", 0, -4)
    safetyPop:SetFrameStrata("FULLSCREEN_DIALOG")
    safetyPop:SetFrameLevel(220)
    safetyPop:SetScale(ns.GetUIScale())
    safetyPop:SetClampedToScreen(true)
    safetyPop:SetToplevel(true)
    safetyPop:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 12, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    safetyPop:SetBackdropColor(0.95, 0.89, 0.76, 0.98)
    safetyPop:SetBackdropBorderColor(0.54, 0.40, 0.23, 1)
    safetyPop:EnableMouse(true)
    safetyPop:Hide()
    ns.SafetyPopover = safetyPop

    local spTitle = ns.CreateInkText(safetyPop, "GameFontNormalSmall")
    spTitle:SetTextColor(0.45, 0.11, 0.09)
    spTitle:SetPoint("TOPLEFT", safetyPop, "TOPLEFT", 10, -8)
    spTitle:SetText("HARDCORE SAFETY SETTINGS")

    local spCloseBtn = CreateFrame("Button", nil, safetyPop)
    spCloseBtn:SetSize(18, 18)
    spCloseBtn:SetPoint("TOPRIGHT", safetyPop, "TOPRIGHT", -6, -5)
    local spCloseTxt = ns.CreateInkText(spCloseBtn, "GameFontNormalSmall")
    spCloseTxt:SetPoint("CENTER", spCloseBtn, "CENTER", 0, 0)
    spCloseTxt:SetTextColor(0.45, 0.11, 0.09)
    spCloseTxt:SetText("X")
    spCloseBtn:SetScript("OnClick", function() safetyPop:Hide() end)

    local spDefs = {
        { key = "shareRatings", label = "Share Ratings with Guild", scope = "hc" },
        { key = "tooltipTrust", label = "Player Tooltip Trust Line", scope = "hc" },
        { key = "closeCallLog", label = "Auto-Log Close Calls (<=20% HP)", scope = "hc" },
        { key = "selfFound",    label = "Self-Found Character Mode", scope = "char" },
    }
    local spChecks = {}
    for idx, def in ipairs(spDefs) do
        local chk = CreateFrame("CheckButton", "WanderersAlmanacSafetyChk" .. idx, safetyPop, "UICheckButtonTemplate")
        chk:SetSize(20, 20)
        chk:SetPoint("TOPLEFT", safetyPop, "TOPLEFT", 8, -24 - (idx - 1) * 26)
        local lbl = ns.CreateInkText(chk, "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", chk, "RIGHT", 4, 0)
        lbl:SetText(def.label)
        chk:SetScript("OnClick", function(self)
            local checked = self:GetChecked() and true or false
            if def.scope == "hc" and ns.GetHCSettings then
                ns.GetHCSettings()[def.key] = checked
            elseif def.scope == "char" and WanderersAlmanacCharDB then
                WanderersAlmanacCharDB.hcStats = WanderersAlmanacCharDB.hcStats or {}
                WanderersAlmanacCharDB.hcStats[def.key] = checked
            end
            if ns.RefreshActiveTab then ns.RefreshActiveTab() end
        end)
        spChecks[idx] = { chk = chk, def = def }
    end

    safetyPop:SetScript("OnShow", function()
        local hc = ns.GetHCSettings and ns.GetHCSettings() or {}
        local st = (WanderersAlmanacCharDB and WanderersAlmanacCharDB.hcStats) or {}
        for _, pair in ipairs(spChecks) do
            if pair.def.scope == "hc" then
                pair.chk:SetChecked(hc[pair.def.key] and true or false)
            else
                pair.chk:SetChecked(st[pair.def.key] and true or false)
            end
        end
    end)

    safetyBtn:SetScript("OnClick", function()
        if safetyPop:IsShown() then
            safetyPop:Hide()
        else
            if popupMenu and popupMenu:IsShown() then popupMenu:Hide() end
            safetyPop:SetScale(ns.GetUIScale())
            safetyPop:ClearAllPoints()
            safetyPop:SetPoint("TOPRIGHT", safetyBtn, "BOTTOMRIGHT", 0, -4)
            safetyPop:Show()
            safetyPop:Raise()
        end
    end)
    safetyBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(0.28, 0.14, 0.06, 1)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Hardcore Safety Settings", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Toggle Guild rating sync, Player tooltip trust line, Close-Call auto-capture, and Self-Found mode.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    safetyBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.17, 0.09, 0.04, 0.96)
        GameTooltip:Hide()
    end)

    -- 4 Fixed Interactive Hotspots strictly confined to each painted bottom-left ribbon
    for i, def in ipairs(TAB_DEFS) do
        local tab = CreateFrame("Button", "WanderersAlmanacRibbon" .. i, f)
        tab:SetSize(def.w, def.h)
        tab:SetPoint("TOPLEFT", f, "TOPLEFT", def.x, def.y)

        local hi = tab:CreateTexture(nil, "HIGHLIGHT")
        hi:SetPoint("TOPLEFT", tab, "TOPLEFT", 2, -2)
        hi:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -2, def.notch)
        hi:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        hi:SetBlendMode("ADD")
        hi:SetAlpha(0.28)

        tab.activeGlow = tab:CreateTexture(nil, "ARTWORK")
        tab.activeGlow:SetPoint("TOPLEFT", tab, "TOPLEFT", 2, -2)
        tab.activeGlow:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -2, def.notch)
        tab.activeGlow:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")
        tab.activeGlow:SetBlendMode("ADD")
        tab.activeGlow:SetVertexColor(0.98, 0.82, 0.42, 0.14)
        tab.activeGlow:Hide()

        tab.activeBar = tab:CreateTexture(nil, "OVERLAY")
        tab.activeBar:SetSize(def.w - 8, 3)
        tab.activeBar:SetPoint("TOP", tab, "TOP", 0, -1)
        tab.activeBar:SetTexture(0.98, 0.82, 0.42, 0.95)
        tab.activeBar:Hide()

        tab:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(def.name, 0.98, 0.86, 0.56)
            GameTooltip:Show()
        end)
        tab:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        tab:SetScript("OnClick", function()
            PlaySound("igSpellBookOpen")
            ns.SelectTab(i)
        end)
        ns.TabButtons[i] = tab

        -- Inner parchment page regions inset cleanly inside the brown hairline page borders (408x562 each)
        local leftPage = CreateFrame("Frame", nil, f)
        leftPage:SetPoint("TOPLEFT", f, "TOPLEFT", 78, -44)
        leftPage:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 486, 168)
        leftPage:Hide()
        ns.LeftPages[i] = leftPage

        local rightPage = CreateFrame("Frame", nil, f)
        rightPage:SetPoint("TOPLEFT", f, "TOPLEFT", 554, -44)
        rightPage:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 962, 168)
        rightPage:Hide()
        ns.RightPages[i] = rightPage
    end

    -- Update listing elapsed timers once per minute (OnUpdate only runs while the book is open)
    local timerAcc = 0
    f:HookScript("OnShow", function()
        timerAcc = 0
    end)
    f:SetScript("OnUpdate", function(self, elapsed)
        timerAcc = timerAcc + elapsed
        if timerAcc >= 60 then
            timerAcc = 0
            if ns.ActiveTabIndex == 1 or ns.ActiveTabIndex == 2 then
                local lp = ns.LeftPages and ns.LeftPages[ns.ActiveTabIndex]
                if lp and lp.UpdateTimers then lp:UpdateTimers() end
            end
        end
    end)

    ns.MainFrame = f
    if ns.BuildWorldTab then ns.BuildWorldTab(ns.LeftPages[1], ns.RightPages[1]) end
    if ns.BuildDungeonTab then ns.BuildDungeonTab(ns.LeftPages[2], ns.RightPages[2]) end
    if ns.BuildJournalTab then ns.BuildJournalTab(ns.LeftPages[3], ns.RightPages[3]) end
    if ns.BuildScrapbookTab then ns.BuildScrapbookTab(ns.LeftPages[4], ns.RightPages[4]) end

    ns.SelectTab(2)
end

function ns.BuildMinimapButton()
    if ns.MinimapButton then return end

    local btn = CreateFrame("Button", "WanderersAlmanacMinimapBtn", Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local icon = btn:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", 0, 1)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")

    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetSize(52, 52)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    local function UpdatePosition()
        local angle = (WanderersAlmanacDB and WanderersAlmanacDB.settings and WanderersAlmanacDB.settings.minimapAngle) or 215
        local rad = math.rad(angle)
        btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * 80, math.sin(rad) * 80)
    end

    btn:RegisterForClicks("LeftButtonUp")
    btn:RegisterForDrag("RightButton")
    btn:SetScript("OnClick", function() ns.ToggleJournal() end)
    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = UIParent:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local angle = math.deg(math.atan2(cy - my, cx - mx))
            if WanderersAlmanacDB and WanderersAlmanacDB.settings then
                WanderersAlmanacDB.settings.minimapAngle = angle
            end
            UpdatePosition()
        end)
    end)
    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Wanderer's Almanac", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Left-click to open your almanac", 1, 1, 1)
        GameTooltip:AddLine("Right-drag to move around minimap", 0.7, 0.7, 0.7)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    UpdatePosition()
    ns.MinimapButton = btn
end
