-- Wanderer's Almanac Tab_Scrapbook.lua (2-Page Book Layout: Journal)
local addonName, ns = ...

local CATEGORIES = {
    "Farming",
    "Questing",
    "Exploration",
    "Dungeon Clear",
    "Close Call",
    "Level Milestone",
    "Achievement",
    "Companion Memory",
}

local ZONE_MAP_LIST = {
    { label = "Current Zone", value = "__CURRENT__" },
    { label = "Elwynn Forest", value = "Elwynn" },
    { label = "Eastern Plaguelands", value = "EasternPlaguelands" },
    { label = "Winterspring", value = "Winterspring" },
    { label = "Icecrown", value = "IcecrownGlacier" },
    { label = "Dalaran", value = "Dalaran" },
    { label = "Dragonblight", value = "Dragonblight" },
    { label = "Borean Tundra", value = "BoreanTundra" },
    { label = "Howling Fjord", value = "HowlingFjord" },
    { label = "Grizzly Hills", value = "GrizzlyHills" },
    { label = "Zul'Drak", value = "ZulDrak" },
    { label = "The Storm Peaks", value = "TheStormPeaks" },
    { label = "Stormwind City", value = "Stormwind" },
    { label = "Orgrimmar", value = "Orgrimmar" },
    { label = "Westfall", value = "Westfall" },
    { label = "Duskwood", value = "Duskwood" },
    { label = "Stranglethorn Vale", value = "Stranglethorn" },
    { label = "The Barrens", value = "Barrens" },
    { label = "Tanaris", value = "Tanaris" },
    { label = "Un'Goro Crater", value = "UngoroCrater" },
    { label = "Silithus", value = "Silithus" },
}

function ns.BuildScrapbookTab(leftPage, rightPage)
    local selectedCat = CATEGORIES[2]
    local filterMode = "All"
    local composerOpen = false
    local waxSeal = true
    local selectedScrapId = nil
    local overrideMapFile = nil
    local overrideZoneLabel = nil
    local draftPin = { x = 0.45, y = 0.52 }

    local leftViewMode = "All"

    -- Right-Edge Square Index Tabs (All / Best / Close Call)
    local scrapIndexBtns = {}
    local idxY = -18
    for _, tabDef in ipairs({
        { key = "All", label = "All" },
        { key = "Best", label = "Best" },
        { key = "Close Call", label = "Close Call" },
    }) do
        local idxTab = CreateFrame("Button", nil, rightPage)
        idxTab:SetSize(66, 22)
        idxTab:SetPoint("TOPLEFT", ns.MainFrame, "TOPRIGHT", -6, idxY)
        idxTab:SetBackdrop({
            bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 },
        })
        idxTab.txt = idxTab:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        idxTab.txt:SetPoint("CENTER", idxTab, "CENTER", 0, 0)
        idxTab.txt:SetShadowColor(0, 0, 0, 0)
        idxTab.txt:SetShadowOffset(0, 0)
        idxTab.txt:SetText(tabDef.label)
        idxTab:SetScript("OnClick", function()
            filterMode = tabDef.key
            leftPage:Refresh()
        end)
        scrapIndexBtns[tabDef.key] = idxTab
        idxY = idxY - 26
    end

    -- Left Page Header + Pin Highlight Toggle
    local headingL = ns.CreateInkHeading(leftPage, "Wanderer's Almanac")
    headingL:SetPoint("TOPLEFT", leftPage, "TOPLEFT", 0, 0)

    local toggleComposerBtn = ns.CreateBookButton(leftPage, 96, 20, "+ Pin Highlight", "crimson")
    toggleComposerBtn:SetPoint("TOPRIGHT", leftPage, "TOPRIGHT", 0, 0)

    local charSub = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    charSub:SetTextColor(0.42, 0.31, 0.21)
    charSub:SetPoint("TOPLEFT", headingL, "BOTTOMLEFT", 0, -2)
    charSub:SetText(string.format("Level %d %s · Scrapbook & Journey Chronicle", UnitLevel("player") or 1, UnitName("player") or "Wayfarer"))

    local ruleL = ns.CreateInkRule(leftPage, 404)
    ruleL:SetPoint("TOPLEFT", charSub, "BOTTOMLEFT", 0, -5)

    -- Chronicle View (Default Left Page): Adventure Summary + View Switcher + Timeline + Saved Best Moments
    local chronicleBox = CreateFrame("Frame", nil, leftPage)
    chronicleBox:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -6)
    chronicleBox:SetSize(404, 496)

    local summaryCard = CreateFrame("Frame", nil, chronicleBox)
    summaryCard:SetSize(402, 62)
    summaryCard:SetPoint("TOPLEFT", chronicleBox, "TOPLEFT", 0, 0)
    ns.StyleParchmentCard(summaryCard, 0.96)

    local summaryHdr = ns.CreateInkText(summaryCard, "GameFontNormalSmall")
    summaryHdr:SetTextColor(0.45, 0.11, 0.09)
    summaryHdr:SetPoint("TOPLEFT", summaryCard, "TOPLEFT", 8, -5)
    summaryHdr:SetText("* ADVENTURE SUMMARY")

    local introTxt = ns.CreateInkText(summaryCard, "GameFontHighlightSmall")
    introTxt:SetPoint("TOPLEFT", summaryHdr, "BOTTOMLEFT", 0, -2)
    introTxt:SetSize(386, 40)
    introTxt:SetJustifyH("LEFT")
    introTxt:SetJustifyV("TOP")
    introTxt:SetText("Your farming, questing, dungeon clears, and close calls are saved here automatically.")

    -- Left-Page Log View Switcher (All Logs | Best Moments | Close Calls)
    local leftViewBtns = {}
    local lvDefs = {
        { key = "All", label = "All Logs", w = 96 },
        { key = "Best", label = "Best Moments", w = 132 },
        { key = "Close Call", label = "Close Calls", w = 112 },
    }
    local lvAnchor = nil
    for _, lv in ipairs(lvDefs) do
        local lb = ns.CreateBookButton(chronicleBox, lv.w, 19, lv.label, lv.key == "All" and "crimson" or "soft")
        if not lvAnchor then
            lb:SetPoint("TOPLEFT", summaryCard, "BOTTOMLEFT", 0, -6)
        else
            lb:SetPoint("LEFT", lvAnchor, "RIGHT", 4, 0)
        end
        lb:SetScript("OnClick", function()
            leftViewMode = lv.key
            leftPage:Refresh()
        end)
        leftViewBtns[lv.key] = lb
        lvAnchor = lb
    end

    local mileScroll, mileContent = ns.CreateScrollList(chronicleBox, 404, 214)
    mileScroll:SetPoint("TOPLEFT", leftViewBtns["All"], "BOTTOMLEFT", 0, -5)

    -- Saved Best Moments Showcase (replaces dry count-only bottom-left ledger)
    local bestRule = ns.CreateInkRule(chronicleBox, 404)
    bestRule:SetPoint("TOPLEFT", mileScroll, "BOTTOMLEFT", 0, -5)

    local bestHdr = ns.CreateInkText(chronicleBox, "GameFontNormalSmall")
    bestHdr:SetTextColor(0.45, 0.11, 0.09)
    bestHdr:SetPoint("TOPLEFT", bestRule, "BOTTOMLEFT", 0, -5)
    bestHdr:SetText("* SAVED BEST MOMENTS")

    local bestCountTxt = ns.CreateInkText(chronicleBox, "GameFontDisableSmall")
    bestCountTxt:SetTextColor(0.45, 0.34, 0.22)
    bestCountTxt:SetPoint("TOPRIGHT", bestRule, "BOTTOMRIGHT", 0, -5)

    local bestEmptyTxt = ns.CreateInkText(chronicleBox, "GameFontDisableSmall")
    bestEmptyTxt:SetTextColor(0.45, 0.34, 0.22)
    bestEmptyTxt:SetPoint("TOPLEFT", bestHdr, "BOTTOMLEFT", 2, -8)
    bestEmptyTxt:SetWidth(396)
    bestEmptyTxt:SetJustifyH("LEFT")
    bestEmptyTxt:SetText("Save any log as a Best Moment (or survive combat <= 20% HP) to keep your favorite stories here.")
    bestEmptyTxt:Hide()

    local bestMomentCards = {}
    for bIdx = 1, 3 do
        local bc = CreateFrame("Button", nil, chronicleBox)
        bc:SetSize(400, 38)
        bc:SetPoint("TOPLEFT", bestHdr, "BOTTOMLEFT", 0, -4 - (bIdx - 1) * 41)
        ns.StyleParchmentCard(bc, 0.94)

        bc.title = ns.CreateInkText(bc, "GameFontNormalSmall")
        bc.title:SetPoint("TOPLEFT", bc, "TOPLEFT", 7, -4)
        bc.title:SetSize(272, 13)
        bc.title:SetJustifyH("LEFT")

        bc.meta = ns.CreateInkText(bc, "GameFontDisableSmall")
        bc.meta:SetTextColor(0.45, 0.34, 0.22)
        bc.meta:SetPoint("TOPRIGHT", bc, "TOPRIGHT", -7, -4)
        bc.meta:SetSize(112, 13)
        bc.meta:SetJustifyH("RIGHT")

        bc.excerpt = ns.CreateInkText(bc, "GameFontHighlightSmall")
        bc.excerpt:SetPoint("TOPLEFT", bc.title, "BOTTOMLEFT", 0, -2)
        bc.excerpt:SetSize(384, 14)
        bc.excerpt:SetJustifyH("LEFT")

        bc:Hide()
        bestMomentCards[bIdx] = bc
    end

    -- Quiet 1-line Living-Run Stats Footer + Self-Found Toggle
    local hcFooter = CreateFrame("Frame", nil, chronicleBox)
    hcFooter:SetSize(402, 20)
    hcFooter:SetPoint("TOPLEFT", bestMomentCards[3], "BOTTOMLEFT", 0, -6)

    local hcStatsTxt = ns.CreateInkText(hcFooter, "GameFontDisableSmall")
    hcStatsTxt:SetTextColor(0.38, 0.27, 0.16)
    hcStatsTxt:SetPoint("LEFT", hcFooter, "LEFT", 2, 0)
    hcStatsTxt:SetWidth(306)
    hcStatsTxt:SetJustifyH("LEFT")

    local sfToggleBtn = ns.CreateBookButton(hcFooter, 92, 18, "Self-Found: Off", "soft")
    sfToggleBtn:SetPoint("RIGHT", hcFooter, "RIGHT", 0, 0)
    sfToggleBtn:SetScript("OnClick", function()
        if WanderersAlmanacCharDB then
            WanderersAlmanacCharDB.hcStats = WanderersAlmanacCharDB.hcStats or {}
            WanderersAlmanacCharDB.hcStats.selfFound = not WanderersAlmanacCharDB.hcStats.selfFound
            leftPage:Refresh()
        end
    end)

    -- Composer View (Alternate Left Page when "+ Pin Highlight" is clicked)
    local composerBox = CreateFrame("Frame", nil, leftPage)
    composerBox:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -8)
    composerBox:SetSize(404, 492)
    ns.StyleParchmentCard(composerBox, 0.96)
    composerBox:Hide()

    local tLbl = ns.CreateInkText(composerBox, "GameFontNormalSmall")
    tLbl:SetTextColor(0.24, 0.15, 0.08)
    tLbl:SetPoint("TOPLEFT", composerBox, "TOPLEFT", 10, -10)
    tLbl:SetText("Highlight Title")

    local titleBox = ns.CreateBookInput(composerBox, 382, 24, "e.g. Cleared Heroic Pit of Saron")
    titleBox:SetPoint("TOPLEFT", tLbl, "BOTTOMLEFT", 0, -4)

    local catLbl = ns.CreateInkText(composerBox, "GameFontNormalSmall")
    catLbl:SetTextColor(0.24, 0.15, 0.08)
    catLbl:SetPoint("TOPLEFT", titleBox, "BOTTOMLEFT", 0, -10)
    catLbl:SetText("Category")

    local zLbl = ns.CreateInkText(composerBox, "GameFontNormalSmall")
    zLbl:SetTextColor(0.24, 0.15, 0.08)
    zLbl:SetPoint("TOPLEFT", titleBox, "BOTTOMLEFT", 196, -10)
    zLbl:SetText("Zone Map")

    local catDrop = ns.CreateBookDropdown(composerBox, 186, 22, selectedCat, CATEGORIES, function(val)
        selectedCat = val
    end)
    catDrop:SetPoint("TOPLEFT", catLbl, "BOTTOMLEFT", 0, -4)

    local compZoneMap = nil
    local compZoneName = nil
    local mapPickerDrop = ns.CreateBookDropdown(composerBox, 186, 22, "Current Zone", ZONE_MAP_LIST, function(val, lbl)
        if val == "__CURRENT__" then
            compZoneMap = nil
            compZoneName = nil
        else
            compZoneMap = val
            compZoneName = lbl
        end
        leftPage:Refresh()
    end)
    mapPickerDrop:SetPoint("TOPLEFT", zLbl, "BOTTOMLEFT", 0, -4)

    local cLbl = ns.CreateInkText(composerBox, "GameFontNormalSmall")
    cLbl:SetTextColor(0.24, 0.15, 0.08)
    cLbl:SetPoint("TOPLEFT", catDrop, "BOTTOMLEFT", 0, -10)
    cLbl:SetText("Companions Present")

    local compBox = ns.CreateBookInput(composerBox, 382, 24, "Party or raid allies...")
    compBox:SetPoint("TOPLEFT", cLbl, "BOTTOMLEFT", 0, -4)

    local bLbl = ns.CreateInkText(composerBox, "GameFontNormalSmall")
    bLbl:SetTextColor(0.24, 0.15, 0.08)
    bLbl:SetPoint("TOPLEFT", compBox, "BOTTOMLEFT", 0, -10)
    bLbl:SetText("Journal Memory")

    local bodyBox = ns.CreateBookInput(composerBox, 382, 24, "Write what happened on this leg of your journey...")
    bodyBox:SetPoint("TOPLEFT", bLbl, "BOTTOMLEFT", 0, -4)

    local pinInfoTxt = ns.CreateInkText(composerBox, "GameFontDisableSmall")
    pinInfoTxt:SetTextColor(0.38, 0.27, 0.16)
    pinInfoTxt:SetPoint("TOPLEFT", bodyBox, "BOTTOMLEFT", 0, -10)
    pinInfoTxt:SetText("Map Pin: 45, 52 (click map on right page to move)")

    local sealChk = CreateFrame("CheckButton", "WanderersAlmanacSealChk", composerBox, "UICheckButtonTemplate")
    sealChk:SetSize(22, 22)
    sealChk:SetPoint("TOPLEFT", pinInfoTxt, "BOTTOMLEFT", -2, -8)
    sealChk:SetChecked(true)
    sealChk:SetScript("OnClick", function(self) waxSeal = self:GetChecked() and true or false end)
    local sealLbl = ns.CreateInkText(composerBox, "GameFontHighlightSmall")
    sealLbl:SetPoint("LEFT", sealChk, "RIGHT", 3, 0)
    sealLbl:SetText("Save as Best Moment")

    local snapBtn = ns.CreateBookButton(composerBox, 126, 24, "Log Zone Now", "parchment")
    snapBtn:SetPoint("TOPLEFT", sealChk, "BOTTOMLEFT", 2, -12)

    local saveBtn = ns.CreateBookButton(composerBox, 150, 24, "Save to Almanac", "crimson")
    saveBtn:SetPoint("RIGHT", composerBox, "RIGHT", -12, 0)
    saveBtn:SetPoint("TOP", snapBtn, "TOP", 0, 0)

    -- Right Page: Active Zone Header + Wrapped Category Filters + Clickable Real Zone Map + Taped Cards
    local mapHeaderTitle = ns.CreateInkText(rightPage, "GameFontNormal")
    mapHeaderTitle:SetTextColor(0.17, 0.11, 0.06)
    mapHeaderTitle:SetPoint("TOPLEFT", rightPage, "TOPLEFT", 0, 0)
    mapHeaderTitle:SetWidth(324)
    mapHeaderTitle:SetJustifyH("LEFT")

    local notesCountR = ns.CreateInkText(rightPage, "GameFontDisableSmall")
    notesCountR:SetTextColor(0.42, 0.31, 0.21)
    notesCountR:SetPoint("TOPRIGHT", rightPage, "TOPRIGHT", 0, -2)

    local mapHeaderSub = ns.CreateInkText(rightPage, "GameFontDisableSmall")
    mapHeaderSub:SetTextColor(0.38, 0.27, 0.16)
    mapHeaderSub:SetPoint("TOPLEFT", mapHeaderTitle, "BOTTOMLEFT", 0, -2)
    mapHeaderSub:SetWidth(400)
    mapHeaderSub:SetJustifyH("LEFT")

    -- Wrapped Category Filter Pills (2 tidy rows across 404px, zero overflow)
    local filterButtons = {}
    local filterList = {
        { key = "All", label = "All", w = 32 },
        { key = "Best", label = "Best", w = 40 },
        { key = "Close Call", label = "Close Call", w = 64 },
        { key = "Farming", label = "Farming", w = 54 },
        { key = "Questing", label = "Questing", w = 58 },
        { key = "Exploration", label = "Explore", w = 50 },
        { key = "Dungeon Clear", label = "Dungeons", w = 62 },
        { key = "Level Milestone", label = "Levels", w = 46 },
        { key = "Achievement", label = "Achiev.", w = 50 },
        { key = "Companion Memory", label = "Memories", w = 62 },
    }
    local fx = 0
    local fy = -34
    for _, fDef in ipairs(filterList) do
        if fx + fDef.w > 404 then
            fx = 0
            fy = fy - 21
        end
        local fb = ns.CreateBookButton(rightPage, fDef.w, 18, fDef.label, fDef.key == "All" and "crimson" or "soft")
        fb:SetPoint("TOPLEFT", rightPage, "TOPLEFT", fx, fy)
        fb:SetScript("OnClick", function()
            filterMode = fDef.key
            overrideMapFile = nil
            overrideZoneLabel = nil
            leftPage:Refresh()
        end)
        filterButtons[fDef.key] = fb
        fx = fx + fDef.w + 4
    end

    -- Framed Real WoW 3.3.5a WorldMap 4x3 Tile Frame (240x160 proportional to 1002x668)
    local mapFrame = CreateFrame("Frame", nil, rightPage)
    mapFrame:SetSize(248, 168)
    mapFrame:SetPoint("TOP", rightPage, "TOP", 0, fy - 24)
    mapFrame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 10,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    mapFrame:SetBackdropColor(0.78, 0.67, 0.47, 1)
    mapFrame:SetBackdropBorderColor(0.49, 0.38, 0.24, 1)

    local MAP_W, MAP_H = 240, 160
    local mapCanvas = CreateFrame("Frame", nil, mapFrame)
    mapCanvas:SetSize(MAP_W, MAP_H)
    mapCanvas:SetPoint("CENTER", mapFrame, "CENTER", 0, 0)
    mapCanvas:EnableMouse(true)

    local COL_W = { 61, 61, 61, 57 }
    local ROW_H = { 61, 61, 38 }
    local mapTiles = {}
    local yOff = 0
    for r = 1, 3 do
        local xOff = 0
        for c = 1, 4 do
            local idx = (r - 1) * 4 + c
            local tex = mapCanvas:CreateTexture(nil, "ARTWORK")
            tex:SetSize(COL_W[c], ROW_H[r])
            tex:SetPoint("TOPLEFT", mapCanvas, "TOPLEFT", xOff, -yOff)
            local uMax = (c == 4) and (234 / 256) or 1
            local vMax = (r == 3) and (156 / 256) or 1
            tex:SetTexCoord(0, uMax, 0, vMax)
            mapTiles[idx] = tex
            xOff = xOff + COL_W[c]
        end
        yOff = yOff + ROW_H[r]
    end

    -- Coordinates Badge Top-Left
    local coordBadge = CreateFrame("Frame", nil, mapCanvas)
    coordBadge:SetSize(56, 16)
    coordBadge:SetPoint("TOPLEFT", mapCanvas, "TOPLEFT", 4, -4)
    coordBadge:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    coordBadge:SetBackdropColor(0.94, 0.89, 0.76, 0.94)
    coordBadge:SetBackdropBorderColor(0.49, 0.38, 0.24, 1)
    local coordTxt = coordBadge:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    coordTxt:SetPoint("CENTER", coordBadge, "CENTER", 0, 0)
    coordTxt:SetTextColor(0.17, 0.11, 0.06)
    coordTxt:SetShadowColor(0, 0, 0, 0)

    -- Zone Map Switcher Badge Top-Right
    local mapSwitcher = ns.CreateBookDropdown(mapCanvas, 108, 16, "Switch Map", ZONE_MAP_LIST, function(val, lbl)
        if val == "__CURRENT__" then
            overrideMapFile = nil
            overrideZoneLabel = nil
        else
            overrideMapFile = val
            overrideZoneLabel = lbl
        end
        leftPage:Refresh()
    end)
    mapSwitcher:SetPoint("TOPRIGHT", mapCanvas, "TOPRIGHT", -4, -4)
    mapSwitcher:SetFrameLevel(mapCanvas:GetFrameLevel() + 5)

    -- Companions Badge Bottom-Left
    local compBadge = CreateFrame("Frame", nil, mapCanvas)
    compBadge:SetSize(160, 16)
    compBadge:SetPoint("BOTTOMLEFT", mapCanvas, "BOTTOMLEFT", 4, 4)
    compBadge:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    compBadge:SetBackdropColor(0.94, 0.89, 0.76, 0.92)
    compBadge:SetBackdropBorderColor(0.49, 0.38, 0.24, 1)
    local compBadgeTxt = compBadge:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    compBadgeTxt:SetPoint("LEFT", compBadge, "LEFT", 5, 0)
    compBadgeTxt:SetPoint("RIGHT", compBadge, "RIGHT", -5, 0)
    compBadgeTxt:SetTextColor(0.17, 0.11, 0.06)
    compBadgeTxt:SetShadowColor(0, 0, 0, 0)
    compBadgeTxt:SetJustifyH("LEFT")

    -- Map Waypoint Pin Marker
    local pinMarker = CreateFrame("Frame", nil, mapCanvas)
    pinMarker:SetSize(16, 16)
    pinMarker:SetFrameLevel(mapCanvas:GetFrameLevel() + 4)
    pinMarker:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 8, edgeSize = 6,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    pinMarker:SetBackdropColor(0.96, 0.91, 0.78, 1)
    pinMarker:SetBackdropBorderColor(0.24, 0.15, 0.08, 1)
    local pinDot = pinMarker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pinDot:SetPoint("CENTER", pinMarker, "CENTER", 0, 0)
    pinDot:SetTextColor(0.45, 0.11, 0.09)
    pinDot:SetShadowColor(0, 0, 0, 0)
    pinDot:SetText("*")

    local activeEntryRef = nil

    local function UpdateZoneMap(item)
        activeEntryRef = item
        local curMap, curFloor, curX, curY = ns.GetCurrentMapLocation()
        local mapFile = overrideMapFile
        local floorLevel = 0
        if not mapFile then
            if composerOpen and compZoneMap then
                mapFile = compZoneMap
            elseif item and item.mapFile then
                mapFile = item.mapFile
                floorLevel = item.floorLevel or 0
            else
                mapFile = curMap
                floorLevel = curFloor
            end
        end
        local prefix = (floorLevel and floorLevel > 0) and (mapFile .. floorLevel .. "_") or mapFile
        for idx = 1, 12 do
            mapTiles[idx]:SetTexture("Interface\\WorldMap\\" .. mapFile .. "\\" .. prefix .. idx)
        end

        local px = composerOpen and draftPin.x or ((item and item.mapX) or curX or 0.50)
        local py = composerOpen and draftPin.y or ((item and item.mapY) or curY or 0.48)
        local xPct = math.floor(px * 100 + 0.5)
        local yPct = math.floor(py * 100 + 0.5)
        coordTxt:SetText(string.format("%d, %d", xPct, yPct))
        pinInfoTxt:SetText(string.format("Map Pin: %d, %d (click map on right page to move)", math.floor(draftPin.x * 100 + 0.5), math.floor(draftPin.y * 100 + 0.5)))

        local zLabel = overrideZoneLabel or (composerOpen and (compZoneName or ns.GetSafeZoneText())) or (item and item.zone and item.zone ~= "" and item.zone) or ns.GetSafeZoneText()
        mapSwitcher:SetText(zLabel)

        if composerOpen then
            mapHeaderTitle:SetText("Pinning in " .. zLabel)
            mapHeaderSub:SetText("Click anywhere on the map to place your waypoint pin.")
            compBadge:Hide()
        elseif item then
            mapHeaderTitle:SetText(zLabel .. " — " .. (string.match(item.dateLabel or "", "^(%S+)") or ""))
            mapHeaderSub:SetText((item.title or "Highlight") .. " (click map to adjust pin)")
            if item.companions and item.companions ~= "" then
                compBadgeTxt:SetText("with " .. item.companions)
                compBadge:SetWidth(math.min(220, math.max(90, string.len(item.companions) * 6 + 44)))
                compBadge:Show()
            else
                compBadge:Hide()
            end
        else
            mapHeaderTitle:SetText("Journey Highlights")
            mapHeaderSub:SetText("Your journey scrapbook.")
            compBadge:Hide()
        end

        pinMarker:ClearAllPoints()
        pinMarker:SetPoint("CENTER", mapCanvas, "TOPLEFT", px * MAP_W, -(py * MAP_H))
        pinMarker:Show()
    end

    -- Click anywhere on the map to place or move waypoint pin
    mapCanvas:SetScript("OnMouseUp", function(self, button)
        if button ~= "LeftButton" then return end
        local left, bottom, width, height = self:GetRect()
        if not left or not width or width == 0 or height == 0 then return end
        local scale = self:GetEffectiveScale()
        local cx, cy = GetCursorPosition()
        cx, cy = cx / scale, cy / scale
        local px = math.min(0.95, math.max(0.05, (cx - left) / width))
        local py = math.min(0.92, math.max(0.08, 1 - ((cy - bottom) / height)))
        if composerOpen then
            draftPin.x = px
            draftPin.y = py
            UpdateZoneMap(activeEntryRef)
        elseif activeEntryRef then
            activeEntryRef.mapX = px
            activeEntryRef.mapY = py
            UpdateZoneMap(activeEntryRef)
        end
    end)

    local scroll, content = ns.CreateScrollList(rightPage, 404, 286)
    scroll:SetPoint("TOPLEFT", rightPage, "TOPLEFT", 0, fy - 24 - 168 - 8)

    toggleComposerBtn:SetScript("OnClick", function()
        composerOpen = not composerOpen
        overrideMapFile = nil
        overrideZoneLabel = nil
        if composerOpen then
            local _, _, cx, cy = ns.GetCurrentMapLocation()
            draftPin.x = cx or 0.45
            draftPin.y = cy or 0.52
            chronicleBox:Hide()
            composerBox:Show()
            toggleComposerBtn:SetText("Close")
        else
            composerBox:Hide()
            chronicleBox:Show()
            toggleComposerBtn:SetText("+ Pin Highlight")
        end
        leftPage:Refresh()
    end)

    saveBtn:SetScript("OnClick", function()
        local t = strtrim(titleBox:GetText() or "")
        local b = strtrim(bodyBox:GetText() or "")
        if t == "" then return end
        local useZone = compZoneName or (GetRealZoneText() or "Azeroth")
        local created = ns.AddScrapbookHighlight(
            t,
            selectedCat,
            useZone,
            compBox:GetText() ~= "" and compBox:GetText() or ns.GetCurrentCompanionNames(),
            b,
            waxSeal,
            compZoneMap,
            0,
            draftPin.x,
            draftPin.y
        )
        if created then selectedScrapId = created.id end
        titleBox:SetText("")
        bodyBox:SetText("")
        composerOpen = false
        composerBox:Hide()
        chronicleBox:Show()
        toggleComposerBtn:SetText("+ Pin Highlight")
        leftPage:Refresh()
    end)

    snapBtn:SetScript("OnClick", function()
        if ns.FlushAdventureSession and ns.FlushAdventureSession(true) then
            if ns.StartAdventureSession then ns.StartAdventureSession() end
        else
            local zone = ns.GetSafeZoneText()
            local created = ns.AddScrapbookHighlight(
                "Exploring " .. zone,
                "Exploration",
                zone,
                ns.GetCurrentCompanionNames(),
                "Captured coordinates while exploring " .. zone .. ".",
                true
            )
            if created then selectedScrapId = created.id end
        end
        composerOpen = false
        composerBox:Hide()
        chronicleBox:Show()
        toggleComposerBtn:SetText("+ Pin Highlight")
        leftPage:Refresh()
    end)

    local milestoneRows = {}
    local cardRows = {}

    function leftPage:Refresh()
        if compBox:GetText() == "" then
            compBox:SetText(ns.GetCurrentCompanionNames())
        end

        for k, btn in pairs(scrapIndexBtns) do
            if k == filterMode then
                btn:SetBackdropColor(0.96, 0.91, 0.79, 1)
                btn:SetBackdropBorderColor(0.55, 0.42, 0.25, 1)
                btn.txt:SetTextColor(0.24, 0.14, 0.07)
            else
                btn:SetBackdropColor(0.84, 0.75, 0.57, 1)
                btn:SetBackdropBorderColor(0.59, 0.47, 0.30, 1)
                btn.txt:SetTextColor(0.36, 0.25, 0.15)
            end
        end

        for k, btn in pairs(filterButtons) do
            ns.SetButtonPalette(btn, k == filterMode and "crimson" or "soft")
        end

        for _, r in ipairs(milestoneRows) do r:Hide() end
        for _, r in ipairs(cardRows) do r:Hide() end

        if ns.BuildAdventureSummary then
            introTxt:SetText(ns.BuildAdventureSummary())
        end

        local list = WanderersAlmanacCharDB and WanderersAlmanacCharDB.scrapbook or {}
        local bestList = {}
        local closeCallCount = 0
        for _, e in ipairs(list) do
            if e.bestMoment or e.pinned then
                table.insert(bestList, e)
            end
            if e.category == "Close Call" then
                closeCallCount = closeCallCount + 1
            end
        end

        -- Update Left-Page View Switcher labels & active state
        leftViewBtns["All"]:SetText(string.format("All Logs (%d)", #list))
        leftViewBtns["Best"]:SetText(string.format("Best Moments (%d)", #bestList))
        leftViewBtns["Close Call"]:SetText(string.format("Close Calls (%d)", closeCallCount))
        for k, btn in pairs(leftViewBtns) do
            ns.SetButtonPalette(btn, k == leftViewMode and "crimson" or "soft")
        end

        -- Populate Saved Best Moments Showcase (clickable stories to look back on)
        bestCountTxt:SetText(string.format("%d saved", #bestList))
        if #bestList == 0 then
            bestEmptyTxt:Show()
            for idx = 1, 3 do bestMomentCards[idx]:Hide() end
        else
            bestEmptyTxt:Hide()
            for idx = 1, 3 do
                local bc = bestMomentCards[idx]
                local bm = bestList[idx]
                if bm then
                    local hpTag = (bm.lowestHpPct and bm.lowestHpPct > 0) and (" [" .. bm.lowestHpPct .. "% HP]") or ""
                    bc.title:SetText("|cff8e1c18*|r |cff2b1a0e" .. (bm.title or "Best Moment") .. "|r" .. hpTag)
                    bc.meta:SetText(string.format("%s · %s", bm.zone or "Azeroth", string.sub(bm.dateLabel or "", 6, 10)))
                    bc.excerpt:SetText(bm.highlightText or (bm.category or "Highlight"))
                    bc:SetScript("OnClick", function()
                        selectedScrapId = bm.id
                        filterMode = "All"
                        overrideMapFile = nil
                        overrideZoneLabel = nil
                        leftPage:Refresh()
                    end)
                    bc:Show()
                else
                    bc:Hide()
                end
            end
        end

        -- Quiet 1-line Living-Run Stats Footer
        local st = (WanderersAlmanacCharDB and WanderersAlmanacCharDB.hcStats) or {}
        local ccStr = st.closestCallPct and (tostring(st.closestCallPct) .. "% HP") or "None"
        hcStatsTxt:SetText(string.format("Closest Call: %s · Safe Clears: %d", ccStr, st.safeClears or 0))
        sfToggleBtn:SetText(st.selfFound and "Self-Found: ON" or "Self-Found: Off")
        ns.SetButtonPalette(sfToggleBtn, st.selfFound and "forest" or "soft")

        -- Filter Right-Page Cards & Pick Active Item
        local filteredList = {}
        local activeItem = nil
        for rawIdx, item in ipairs(list) do
            local isBest = (item.bestMoment or item.pinned) and true or false
            local match = (filterMode == "All")
                or ((filterMode == "Best" or filterMode == "Sealed") and isBest)
                or (filterMode == "Questing" and (item.category == "Questing" or item.category == "World Quest"))
                or (item.category == filterMode)
            if match then
                table.insert(filteredList, { rawIdx = rawIdx, item = item })
                if not activeItem and (not selectedScrapId or item.id == selectedScrapId) then
                    activeItem = item
                    selectedScrapId = item.id
                end
            end
        end
        if not activeItem and filteredList[1] then
            activeItem = filteredList[1].item
            selectedScrapId = activeItem.id
        end

        -- Filter Left-Page Timeline according to All Logs / Best Moments / Close Calls
        local leftList = {}
        for _, e in ipairs(list) do
            local isBest = (e.bestMoment or e.pinned) and true or false
            if leftViewMode == "All"
                or (leftViewMode == "Best" and isBest)
                or (leftViewMode == "Close Call" and e.category == "Close Call") then
                table.insert(leftList, e)
            end
        end

        -- Render Left-Page Adventure & Milestone Timeline
        local my = -2
        for mIdx, entry in ipairs(leftList) do
            local isFeat = (activeItem and activeItem.id == entry.id)
            local mr = milestoneRows[mIdx]
            if not mr then
                mr = CreateFrame("Button", nil, mileContent)
                mr:SetWidth(376)
                mr.bg = mr:CreateTexture(nil, "BACKGROUND")
                mr.bg:SetAllPoints(mr)
                mr.title = ns.CreateInkText(mr, "GameFontNormalSmall")
                mr.title:SetPoint("TOPLEFT", mr, "TOPLEFT", 6, -5)
                mr.title:SetWidth(364)
                mr.title:SetJustifyH("LEFT")
                mr.story = ns.CreateInkText(mr, "GameFontHighlightSmall")
                mr.story:SetPoint("TOPLEFT", mr.title, "BOTTOMLEFT", 12, -3)
                mr.story:SetWidth(352)
                mr.story:SetJustifyH("LEFT")
                milestoneRows[mIdx] = mr
            end
            local diamond = entry.pinned and "|cff8e1c18*|r " or "|cff3a5a8c*|r "
            local durTag = (entry.durationMins and entry.durationMins > 0 and ns.FormatDurationShort)
                and (" |cff6b5035(" .. ns.FormatDurationShort(entry.durationMins) .. ")|r") or ""
            mr.title:SetText(diamond .. "|cff2b1a0e" .. string.upper(entry.title or "Highlight") .. "|r" .. durTag)
            if isFeat then
                mr.bg:SetTexture(0.87, 0.80, 0.64, 0.78)
                mr.story:SetText(string.format("%s · %s. %s", entry.zone or "Azeroth", entry.dateLabel or "", entry.highlightText or ""))
                mr.story:Show()
                mr:SetHeight(52)
            else
                mr.bg:SetTexture(0, 0, 0, 0)
                mr.story:Hide()
                mr:SetHeight(22)
            end
            mr:SetPoint("TOPLEFT", mileContent, "TOPLEFT", 0, my)
            mr:SetScript("OnClick", function()
                selectedScrapId = entry.id
                overrideMapFile = nil
                overrideZoneLabel = nil
                leftPage:Refresh()
            end)
            mr:Show()
            my = my - (mr:GetHeight() + 3)
        end
        mileContent:SetHeight(math.max(214, math.abs(my) + 8))

        -- Render Right-Page Taped Scrapbook Cards
        notesCountR:SetText(string.format("%d notes", #filteredList))
        local cy = -4
        for idx, pair in ipairs(filteredList) do
            local item = pair.item
            local rawIdx = pair.rawIdx
            local row = cardRows[idx]
            if not row then
                row = CreateFrame("Button", nil, content)
                row:SetSize(374, 82)
                ns.StyleTapedCard(row)

                row.title = ns.CreateInkText(row, "GameFontNormalSmall")
                row.title:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -9)
                row.title:SetSize(358, 13)
                row.title:SetJustifyH("LEFT")

                row.body = ns.CreateInkText(row, "GameFontHighlightSmall")
                row.body:SetPoint("TOPLEFT", row.title, "BOTTOMLEFT", 0, -3)
                row.body:SetSize(358, 28)
                row.body:SetJustifyH("LEFT")
                row.body:SetJustifyV("TOP")

                row.meta = ns.CreateInkText(row, "GameFontDisableSmall")
                row.meta:SetTextColor(0.45, 0.34, 0.22)
                row.meta:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 8, 6)
                row.meta:SetSize(246, 12)
                row.meta:SetJustifyH("LEFT")

                row.pinBtn = ns.CreateBookButton(row, 62, 18, "Save Best", "parchment")
                row.pinBtn:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -64, 5)

                row.delBtn = ns.CreateBookButton(row, 52, 18, "Remove", "soft")
                row.delBtn:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 5)

                cardRows[idx] = row
            end
            local isSelected = (activeItem and activeItem.id == item.id)
            row:SetBackdropBorderColor(isSelected and 0.45 or 0.69, isSelected and 0.11 or 0.57, isSelected and 0.09 or 0.40, 1)
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, cy)
            local isBest = (item.bestMoment or item.pinned) and true or false
            local mark = isBest and "|cff741b18*|r " or ""
            row.title:SetText(mark .. "|cff2b1a0e" .. (item.title or "Highlight") .. "|r")
            row.body:SetText(item.highlightText or "")
            row.meta:SetText(string.format("%s · %s", item.zone or "Azeroth", item.dateLabel or ""))
            row:SetScript("OnClick", function()
                selectedScrapId = item.id
                overrideMapFile = nil
                overrideZoneLabel = nil
                leftPage:Refresh()
            end)
            row.pinBtn:SetText(isBest and "* Best" or "Save Best")
            ns.SetButtonPalette(row.pinBtn, isBest and "crimson" or "parchment")
            row.pinBtn:SetScript("OnClick", function()
                local nextVal = not isBest
                item.bestMoment = nextVal
                item.pinned = nextVal
                leftPage:Refresh()
            end)
            row.delBtn:SetScript("OnClick", function()
                table.remove(list, rawIdx)
                if selectedScrapId == item.id then selectedScrapId = nil end
                leftPage:Refresh()
            end)
            row:Show()
            cy = cy - 86
        end
        UpdateZoneMap(activeItem)
        content:SetHeight(math.max(286, math.abs(cy) + 10))
    end
end
