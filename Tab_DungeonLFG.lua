-- Wanderer's Almanac Tab_DungeonLFG.lua (2-Page Book Layout: Dungeons)
local addonName, ns = ...
ns.DungeonListings = ns.DungeonListings or {}

local DUNGEON_GROUPS = {
    {
        header = "-- Classic Dungeons (Lv 15-60) --",
        items = {
            "Ragefire Chasm",
            "Wailing Caverns",
            "The Deadmines",
            "Shadowfang Keep",
            "Blackfathom Deeps",
            "The Stockade",
            "Gnomeregan",
            "Razorfen Kraul",
            "Scarlet Monastery: Graveyard",
            "Scarlet Monastery: Library",
            "Scarlet Monastery: Armory",
            "Scarlet Monastery: Cathedral",
            "Razorfen Downs",
            "Uldaman",
            "Zul'Farrak",
            "Maraudon",
            "Sunken Temple",
            "Blackrock Depths",
            "Dire Maul: East",
            "Lower Blackrock Spire",
            "Dire Maul: West",
            "Dire Maul: North",
            "Upper Blackrock Spire",
            "Scholomance",
            "Stratholme",
        },
    },
    {
        header = "-- Burning Crusade Dungeons (Lv 60-70) --",
        items = {
            "Hellfire Ramparts",
            "The Blood Furnace",
            "The Slave Pens",
            "The Underbog",
            "Mana-Tombs",
            "Auchenai Crypts",
            "Old Hillsbrad Foothills",
            "Sethekk Halls",
            "The Steamvault",
            "The Shattered Halls",
            "Shadow Labyrinth",
            "The Black Morass",
            "The Mechanar",
            "The Botanica",
            "The Arcatraz",
            "Magisters' Terrace",
        },
    },
    {
        header = "-- Wrath Dungeons (Lv 70-80) --",
        items = {
            "Utgarde Keep",
            "The Nexus",
            "Azjol-Nerub",
            "Ahn'kahet: The Old Kingdom",
            "Drak'Tharon Keep",
            "The Violet Hold",
            "Gundrak",
            "Halls of Stone",
            "Halls of Lightning",
            "The Oculus",
            "Utgarde Pinnacle",
            "The Culling of Stratholme",
            "Trial of the Champion",
            "The Forge of Souls",
            "Pit of Saron",
            "Halls of Reflection",
        },
    },
    {
        header = "-- Wrath of the Lich King Raids (Lv 80) --",
        items = {
            "Vault of Archavon",
            "Naxxramas",
            "The Obsidian Sanctum",
            "The Eye of Eternity",
            "Ulduar",
            "Trial of the Crusader",
            "Onyxia's Lair",
            "Icecrown Citadel",
            "The Ruby Sanctum",
        },
    },
    {
        header = "-- Classic Raids (Lv 60) --",
        items = {
            "Zul'Gurub",
            "Ruins of Ahn'Qiraj",
            "Molten Core",
            "Blackwing Lair",
            "Temple of Ahn'Qiraj",
        },
    },
    {
        header = "-- Burning Crusade Raids (Lv 70) --",
        items = {
            "Karazhan",
            "Zul'Aman",
            "Gruul's Lair",
            "Magtheridon's Lair",
            "Serpentshrine Cavern",
            "The Eye (Tempest Keep)",
            "Hyjal Summit",
            "Black Temple",
            "Sunwell Plateau",
        },
    },
}

local function BuildDungeonMenuItems()
    local out = {}
    for _, grp in ipairs(DUNGEON_GROUPS) do
        table.insert(out, { header = true, label = grp.header })
        for _, name in ipairs(grp.items) do
            local info = ns.DUNGEON_HC_LEVELS and ns.DUNGEON_HC_LEVELS[name]
            local lbl = name
            if info then
                if info.minSafe == info.maxSafe then
                    lbl = string.format("%s  (Lv %d)", name, info.minSafe)
                else
                    lbl = string.format("%s  (Lv %d-%d)", name, info.minSafe, info.maxSafe)
                end
            end
            table.insert(out, { label = lbl, value = name, display = name })
        end
    end
    return out
end

local function SendTipToPartyOrLocal(dungeonName, text)
    local clean = strtrim(tostring(text or ""))
    if clean == "" then return end
    local msg = "[Almanac - " .. tostring(dungeonName or "Dungeon") .. "] " .. clean
    if string.len(msg) > 250 then
        msg = string.sub(msg, 1, 247) .. "..."
    end
    if GetNumRaidMembers() > 0 then
        SendChatMessage(msg, "RAID")
    elseif GetNumPartyMembers() > 0 then
        SendChatMessage(msg, "PARTY")
    else
        print("|cfff59e0b" .. msg .. "|r  |cff9ca3af(Join a party to share in /p)|r")
    end
end

local function IsInSelectedDungeon(dungeonName)
    local curZone = strtrim(GetRealZoneText() or "")
    if curZone == "" or not dungeonName or dungeonName == "" then return false end
    local a = string.lower(curZone)
    local b = string.lower(dungeonName)
    if a == b then return true end
    if string.find(b, a, 1, true) or string.find(a, b, 1, true) then return true end
    return false
end

local mapZoomFrame = nil
local function EnsureMapZoomFrame()
    if mapZoomFrame then return mapZoomFrame end
    local z = CreateFrame("Frame", "WanderersAlmanacMapZoomFrame", UIParent)
    z:SetSize(640, 446)
    z:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    z:SetFrameStrata("FULLSCREEN_DIALOG")
    z:SetFrameLevel(240)
    z:SetToplevel(true)
    z:SetClampedToScreen(true)
    z:EnableMouse(true)
    z:SetMovable(true)
    z:RegisterForDrag("LeftButton")
    z:SetScript("OnDragStart", z.StartMoving)
    z:SetScript("OnDragStop", z.StopMovingOrSizing)
    z:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    z:SetBackdropColor(0.11, 0.07, 0.04, 0.98)
    z:SetBackdropBorderColor(0.74, 0.56, 0.26, 1)
    z:Hide()

    if UISpecialFrames then
        table.insert(UISpecialFrames, "WanderersAlmanacMapZoomFrame")
    end

    z.title = z:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    z.title:SetPoint("TOPLEFT", z, "TOPLEFT", 14, -10)
    z.title:SetTextColor(0.96, 0.83, 0.56)

    z.sub = z:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    z.sub:SetPoint("TOPLEFT", z.title, "BOTTOMLEFT", 0, -2)
    z.sub:SetTextColor(0.84, 0.76, 0.62)

    local closeBtn = ns.CreateBookButton(z, 24, 22, "X", "crimson")
    closeBtn:SetPoint("TOPRIGHT", z, "TOPRIGHT", -10, -10)
    closeBtn:SetScript("OnClick", function() z:Hide() end)

    local mapHolder = CreateFrame("Frame", nil, z)
    mapHolder:SetSize(616, 350)
    mapHolder:SetPoint("TOP", z, "TOP", 0, -44)
    mapHolder:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 12, edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    mapHolder:SetBackdropColor(0.08, 0.05, 0.03, 1)
    mapHolder:SetBackdropBorderColor(0.42, 0.29, 0.14, 1)

    z.tex = mapHolder:CreateTexture(nil, "ARTWORK")
    z.tex:SetPoint("TOPLEFT", mapHolder, "TOPLEFT", 4, -4)
    z.tex:SetPoint("BOTTOMRIGHT", mapHolder, "BOTTOMRIGHT", -4, 4)

    z.prevBtn = ns.CreateBookButton(z, 68, 22, "< Prev", "parchment")
    z.prevBtn:SetPoint("BOTTOMLEFT", z, "BOTTOMLEFT", 14, 12)

    z.nextBtn = ns.CreateBookButton(z, 68, 22, "Next >", "parchment")
    z.nextBtn:SetPoint("BOTTOMRIGHT", z, "BOTTOMRIGHT", -14, 12)

    z.floorTxt = z:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    z.floorTxt:SetPoint("BOTTOM", z, "BOTTOM", 0, 17)
    z.floorTxt:SetTextColor(0.96, 0.83, 0.56)

    mapZoomFrame = z
    return z
end

local function BuildFinderPages(finderLeft, finderRight, state, onRefreshAll)
    local subL = ns.CreateInkText(finderLeft, "GameFontHighlightSmall")
    subL:SetPoint("TOPLEFT", finderLeft, "TOPLEFT", 0, 0)
    subL:SetWidth(400)
    subL:SetJustifyH("LEFT")
    subL:SetText("Inscribed calls travel silently as addon messages to your guild and group. Nothing is posted to chat and it works at any level.")

    local selectedDiff = "Normal"
    local selectedType = "LFM"
    local typeFilter = "All"
    local roleFilter = "All"
    local roles = { Tank = true, Healer = true, DPS = false }

    local dLbl = ns.CreateInkText(finderLeft, "GameFontNormalSmall")
    dLbl:SetTextColor(0.36, 0.27, 0.17)
    dLbl:SetPoint("TOPLEFT", subL, "BOTTOMLEFT", 0, -12)
    dLbl:SetText("INSTANCE OR RAID")

    local hcBracketTxt = ns.CreateInkText(finderLeft, "GameFontDisableSmall")
    hcBracketTxt:SetWidth(402)
    hcBracketTxt:SetJustifyH("LEFT")

    local function UpdateHCBracket()
        if not ns.EvaluateDungeonSafety then return end
        local myLvl = UnitLevel("player") or 0
        local _, statusLbl, colHex, minS, maxS = ns.EvaluateDungeonSafety(state.dungeon, myLvl, selectedDiff)
        if minS then
            local rangeStr = (minS == maxS) and ("Lv " .. minS) or string.format("Lv %d-%d", minS, maxS)
            hcBracketTxt:SetText(string.format("HC Safe Bracket: %s  ·  Your Lv %d: |c%s%s|r", rangeStr, myLvl, colHex, statusLbl))
        else
            hcBracketTxt:SetText("HC Safe Bracket: --")
        end
    end

    local dungeonDrop = ns.CreateBookDropdown(finderLeft, 402, 24, state.dungeon, BuildDungeonMenuItems, function(val)
        state.SetDungeon(val)
    end)
    dungeonDrop:SetPoint("TOPLEFT", dLbl, "BOTTOMLEFT", 0, -4)
    hcBracketTxt:SetPoint("TOPLEFT", dungeonDrop, "BOTTOMLEFT", 2, -4)

    local diffLbl = ns.CreateInkText(finderLeft, "GameFontNormalSmall")
    diffLbl:SetTextColor(0.36, 0.27, 0.17)
    diffLbl:SetPoint("TOPLEFT", hcBracketTxt, "BOTTOMLEFT", -2, -6)
    diffLbl:SetText("DIFFICULTY")

    local typeLbl = ns.CreateInkText(finderLeft, "GameFontNormalSmall")
    typeLbl:SetTextColor(0.36, 0.27, 0.17)
    typeLbl:SetPoint("TOPLEFT", hcBracketTxt, "BOTTOMLEFT", 204, -6)
    typeLbl:SetText("NOTICE TYPE")

    local diffDrop = ns.CreateBookDropdown(finderLeft, 194, 24, selectedDiff, { "Normal", "Heroic", "10-Man", "25-Man" }, function(val)
        selectedDiff = val
        UpdateHCBracket()
    end)
    diffDrop:SetPoint("TOPLEFT", diffLbl, "BOTTOMLEFT", 0, -4)

    local lfgBtn = ns.CreateBookButton(finderLeft, 96, 24, "LFG", "parchment")
    lfgBtn:SetPoint("TOPLEFT", typeLbl, "BOTTOMLEFT", 0, -4)
    local lfmBtn = ns.CreateBookButton(finderLeft, 96, 24, "LFM", "primary")
    lfmBtn:SetPoint("LEFT", lfgBtn, "RIGHT", 4, 0)

    local function SyncTypeButtons()
        ns.SetButtonPalette(lfgBtn, selectedType == "LFG" and "primary" or "parchment")
        ns.SetButtonPalette(lfmBtn, selectedType == "LFM" and "primary" or "parchment")
    end
    lfgBtn:SetScript("OnClick", function() selectedType = "LFG"; SyncTypeButtons() end)
    lfmBtn:SetScript("OnClick", function() selectedType = "LFM"; SyncTypeButtons() end)

    local roleLabel = ns.CreateInkText(finderLeft, "GameFontNormalSmall")
    roleLabel:SetTextColor(0.36, 0.27, 0.17)
    roleLabel:SetPoint("TOPLEFT", diffDrop, "BOTTOMLEFT", 0, -12)
    roleLabel:SetText("ROLES NEEDED OR OFFERED")

    local prevAnchor = nil
    for _, roleName in ipairs({ "Tank", "Healer", "DPS" }) do
        local chk = CreateFrame("CheckButton", "WanderersAlmanacRoleChk_" .. roleName, finderLeft, "UICheckButtonTemplate")
        chk:SetSize(22, 22)
        if not prevAnchor then
            chk:SetPoint("TOPLEFT", roleLabel, "BOTTOMLEFT", -2, -4)
        else
            chk:SetPoint("LEFT", prevAnchor, "RIGHT", 22, 0)
        end
        chk:SetChecked(roles[roleName])
        local lbl = ns.CreateInkText(finderLeft, "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", chk, "RIGHT", 3, 0)
        lbl:SetText(roleName)
        chk:SetScript("OnClick", function(self)
            roles[roleName] = self:GetChecked() and true or false
        end)
        prevAnchor = lbl
    end

    local noteLbl = ns.CreateInkText(finderLeft, "GameFontNormalSmall")
    noteLbl:SetTextColor(0.36, 0.27, 0.17)
    noteLbl:SetPoint("TOPLEFT", roleLabel, "BOTTOMLEFT", 0, -34)
    noteLbl:SetText("MARGIN NOTE")

    local noteBox = ns.CreateBookInput(finderLeft, 402, 24, "Role, GearScore, or run notes...")
    noteBox:SetPoint("TOPLEFT", noteLbl, "BOTTOMLEFT", 0, -4)
    noteBox:SetText("Fresh run, chill group, ready to summon")

    local postBtn = ns.CreateBookButton(finderLeft, 196, 26, "+ Inscribe & Sync", "primary")
    postBtn:SetPoint("TOPLEFT", noteBox, "BOTTOMLEFT", 0, -12)

    local syncBtn = ns.CreateBookButton(finderLeft, 96, 26, "Sync Now", "parchment")
    syncBtn:SetPoint("LEFT", postBtn, "RIGHT", 6, 0)

    local guildBtn = ns.CreateBookButton(finderLeft, 98, 26, "Post /Guild", "soft")
    guildBtn:SetPoint("LEFT", syncBtn, "RIGHT", 6, 0)

    local readinessCard = ns.CreatePrePullReadinessCard and ns.CreatePrePullReadinessCard(finderLeft, 402) or nil
    if readinessCard then
        readinessCard:SetPoint("TOPLEFT", postBtn, "BOTTOMLEFT", 0, -12)
    end

    -- Right Page: Active Calls + Search + Type/Role Filters
    local headingR = ns.CreateInkHeading(finderRight, "Active Calls")
    headingR:SetPoint("TOPLEFT", finderRight, "TOPLEFT", 0, 0)
    local countR = ns.CreateInkText(finderRight, "GameFontDisableSmall")
    countR:SetTextColor(0.42, 0.31, 0.21)
    countR:SetPoint("TOPRIGHT", finderRight, "TOPRIGHT", 0, -4)

    local ruleR = ns.CreateInkRule(finderRight, 404)
    ruleR:SetPoint("TOPLEFT", headingR, "BOTTOMLEFT", 0, -5)

    local searchBox = ns.CreateBookInput(finderRight, 402, 22, "Filter dungeon, player, or role...")
    searchBox:SetPoint("TOPLEFT", ruleR, "BOTTOMLEFT", 0, -7)
    searchBox:HookScript("OnTextChanged", function() onRefreshAll() end)

    local typePills = {}
    local typeAnchor = nil
    for _, tName in ipairs({ "All", "LFM", "LFG" }) do
        local p = ns.CreateBookButton(finderRight, 38, 18, tName, tName == "All" and "primary" or "soft")
        if not typeAnchor then
            p:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -6)
        else
            p:SetPoint("LEFT", typeAnchor, "RIGHT", 4, 0)
        end
        p:SetScript("OnClick", function()
            typeFilter = tName
            for k, btn in pairs(typePills) do
                ns.SetButtonPalette(btn, k == typeFilter and "primary" or "soft")
            end
            onRefreshAll()
        end)
        typePills[tName] = p
        typeAnchor = p
    end

    local rolePills = {}
    local roleAnchor = nil
    for _, rName in ipairs({ "All", "Tank", "Healer", "DPS" }) do
        local w = rName == "All" and 56 or 46
        local p = ns.CreateBookButton(finderRight, w, 18, rName == "All" and "Any Role" or rName, rName == "All" and "active" or "soft")
        if not roleAnchor then
            p:SetPoint("LEFT", typeAnchor, "RIGHT", 12, 0)
        else
            p:SetPoint("LEFT", roleAnchor, "RIGHT", 4, 0)
        end
        p:SetScript("OnClick", function()
            roleFilter = rName
            for k, btn in pairs(rolePills) do
                ns.SetButtonPalette(btn, k == roleFilter and "active" or "soft")
            end
            onRefreshAll()
        end)
        rolePills[rName] = p
        roleAnchor = p
    end

    local needsMyRole = false
    local freshnessFilter = "All"

    local myRoleBtn = ns.CreateBookButton(finderRight, 118, 18, "My Role", "soft")
    myRoleBtn:SetPoint("TOPLEFT", typePills["All"], "BOTTOMLEFT", 0, -5)
    myRoleBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local function UpdateMyRoleLabel()
        local activeRole = ns.GetPlayerPrimaryRole and ns.GetPlayerPrimaryRole() or "DPS"
        myRoleBtn:SetText("My Role: " .. activeRole)
        ns.SetButtonPalette(myRoleBtn, needsMyRole and "primary" or "soft")
    end
    myRoleBtn:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if ns.CyclePlayerRole then ns.CyclePlayerRole() end
            UpdateMyRoleLabel()
            onRefreshAll()
        else
            needsMyRole = not needsMyRole
            UpdateMyRoleLabel()
            onRefreshAll()
        end
    end)
    myRoleBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Filter by Your Role", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Left-click: toggle Needs My Role filter", 1, 1, 1)
        GameTooltip:AddLine("Right-click: switch role (Auto / Tank / Healer / DPS)", 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    myRoleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local freshPills = {}
    local freshAnchor = nil
    for _, fName in ipairs({ "All", "15m", "30m" }) do
        local label = fName == "All" and "Any Age" or ("<" .. fName)
        local p = ns.CreateBookButton(finderRight, fName == "All" and 54 or 42, 18, label, fName == "All" and "active" or "soft")
        if not freshAnchor then
            p:SetPoint("LEFT", myRoleBtn, "RIGHT", 10, 0)
        else
            p:SetPoint("LEFT", freshAnchor, "RIGHT", 4, 0)
        end
        p:SetScript("OnClick", function()
            freshnessFilter = fName
            for k, btn in pairs(freshPills) do
                ns.SetButtonPalette(btn, k == freshnessFilter and "active" or "soft")
            end
            onRefreshAll()
        end)
        freshPills[fName] = p
        freshAnchor = p
    end

    local scroll, content = ns.CreateScrollList(finderRight, 404, 408)
    scroll:SetPoint("TOPLEFT", myRoleBtn, "BOTTOMLEFT", 0, -6)

    local emptyTxt = ns.CreateInkText(finderRight, "GameFontHighlightSmall")
    emptyTxt:SetPoint("TOP", scroll, "TOP", 0, -40)
    emptyTxt:SetTextColor(0.45, 0.34, 0.22)
    emptyTxt:SetText("No active dungeon notices match your filter.")

    local function BuildCurrentListing()
        local activeRoles = {}
        for _, r in ipairs({ "Tank", "Healer", "DPS" }) do
            if roles[r] then table.insert(activeRoles, r) end
        end
        local _, engClass = UnitClass("player")
        local _, engRace = UnitRace("player")
        local now = time()
        return {
            author = UnitName("player") or "Player",
            authorClass = engClass or "WARRIOR",
            authorLevel = UnitLevel("player") or 0,
            authorRace = engRace,
            dungeon = state.dungeon,
            difficulty = selectedDiff,
            listingType = selectedType,
            rolesText = #activeRoles > 0 and table.concat(activeRoles, ", ") or "Any",
            note = noteBox:GetText() ~= "" and noteBox:GetText() or "Looking for dungeon group",
            source = "You",
            timestamp = date("%H:%M", now),
            listedAt = now,
            updatedAt = now,
            isOwn = true,
        }
    end

    postBtn:SetScript("OnClick", function()
        local listing = BuildCurrentListing()
        ns.BroadcastDungeonListing(listing)
        onRefreshAll()
    end)

    syncBtn:SetScript("OnClick", function()
        if ns.RequestCatchUpSync then ns.RequestCatchUpSync(true) end
        onRefreshAll()
    end)

    guildBtn:SetScript("OnClick", function()
        if not IsInGuild() then
            print("|cfff59e0bWanderer's Almanac:|r Join a guild to post your call in /g.")
            return
        end
        local listing = BuildCurrentListing()
        local text = string.format("%s %s (%s) [%s] - %s",
            listing.listingType, listing.dungeon, listing.difficulty, listing.rolesText, listing.note)
        SendChatMessage(text, "GUILD")
        print("|cfff59e0bWanderer's Almanac:|r Posted dungeon call to Guild chat.")
    end)

    local rows = {}
    local elapsedTimer = 0
    finderRight:SetScript("OnUpdate", function(_, elapsed)
        elapsedTimer = elapsedTimer + elapsed
        if elapsedTimer < 30 then return end
        elapsedTimer = 0
        for _, r in ipairs(rows) do
            if r:IsShown() and r.listedAt then
                r.timeElapsed:SetText(ns.FormatTimeElapsed(r.listedAt))
            end
        end
    end)

    return function()
        dungeonDrop:SetText(state.dungeon)
        UpdateHCBracket()
        if readinessCard and readinessCard.Refresh then readinessCard:Refresh() end
        UpdateMyRoleLabel()
        for _, r in ipairs(rows) do r:Hide() end
        local q = string.lower(strtrim(searchBox:GetText() or ""))
        local myRoleLower = string.lower(ns.GetPlayerPrimaryRole and ns.GetPlayerPrimaryRole() or "DPS")
        local now = time()
        local y = -2
        local shown = 0
        for i, item in ipairs(ns.DungeonListings or {}) do
            local matchType = (typeFilter == "All") or ((item.listingType or "LFM") == typeFilter)
            local rolesLow = string.lower(item.rolesText or "")
            local matchRole = (roleFilter == "All") or string.find(rolesLow, string.lower(roleFilter), 1, true)
            local matchMyRole = (not needsMyRole) or string.find(rolesLow, myRoleLower, 1, true) or string.find(rolesLow, "any", 1, true)
            local ageSec = now - (item.listedAt or item.updatedAt or now)
            local matchFresh = (freshnessFilter == "All")
                or (freshnessFilter == "15m" and ageSec <= 900)
                or (freshnessFilter == "30m" and ageSec <= 1800)
            local matchQuery = (q == "")
                or string.find(string.lower(item.dungeon or ""), q, 1, true)
                or string.find(string.lower(item.author or ""), q, 1, true)
                or string.find(string.lower(item.note or ""), q, 1, true)
                or string.find(rolesLow, q, 1, true)
            if matchType and matchRole and matchMyRole and matchFresh and matchQuery then
                shown = shown + 1
                local row = rows[shown]
                if not row then
                    row = CreateFrame("Frame", nil, content)
                    row:SetSize(374, 92)
                    ns.StyleParchmentCard(row, 0.90)

                    row.med = ns.CreateRaceMedallion(row, 28)
                    row.med:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -6)

                    row.header = ns.CreateInkText(row, "GameFontNormalSmall")
                    row.header:SetPoint("TOPLEFT", row.med, "TOPRIGHT", 6, 0)
                    row.header:SetWidth(280)
                    row.header:SetJustifyH("LEFT")

                    row.timeElapsed = ns.CreateInkText(row, "GameFontDisableSmall")
                    row.timeElapsed:SetTextColor(0.45, 0.34, 0.22)
                    row.timeElapsed:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -6)

                    row.meta = ns.CreateInkText(row, "GameFontDisableSmall")
                    row.meta:SetTextColor(0.42, 0.31, 0.21)
                    row.meta:SetPoint("TOPLEFT", row.header, "BOTTOMLEFT", 0, -2)
                    row.meta:SetWidth(322)
                    row.meta:SetJustifyH("LEFT")

                    row.roles = ns.CreateInkText(row, "GameFontHighlightSmall")
                    row.roles:SetPoint("TOPLEFT", row.meta, "BOTTOMLEFT", 0, -2)
                    row.roles:SetWidth(322)
                    row.roles:SetJustifyH("LEFT")

                    row.sub = ns.CreateInkText(row, "GameFontHighlightSmall")
                    row.sub:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -48)
                    row.sub:SetWidth(356)
                    row.sub:SetJustifyH("LEFT")

                    row.whisper = ns.CreateBookButton(row, 58, 18, "Whisper", "parchment")
                    row.whisper:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -122, 6)

                    row.reply = ns.CreateBookButton(row, 48, 18, "Ask", "soft")
                    row.reply:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -70, 6)

                    row.invite = ns.CreateBookButton(row, 58, 18, "Invite", "primary")
                    row.invite:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 6)

                    row.remove = ns.CreateBookButton(row, 84, 18, "Scratch Out", "soft")
                    row.remove:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 6)

                    row.asked = ns.CreateBookButton(row, 92, 18, "Asked (0)", "parchment")
                    row.asked:SetPoint("BOTTOMRIGHT", row.remove, "BOTTOMLEFT", -6, 0)

                    rows[shown] = row
                end
                row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
                local authorRace = item.authorRace
                if not authorRace and item.isOwn then
                    authorRace = select(2, UnitRace("player"))
                elseif not authorRace and ns.LookupProfile then
                    local prof = ns.LookupProfile(item.author)
                    if prof and prof.race then authorRace = prof.race end
                end
                row.med:SetRace(authorRace)
                row.listedAt = item.listedAt or item.updatedAt or now
                row.header:SetText(string.format("|cff214a27[%s]|r |cff2b1a0e%s (%s)|r",
                    item.listingType or "LFM", item.dungeon or "?", item.difficulty or "Normal"))
                row.timeElapsed:SetText(ns.FormatTimeElapsed(row.listedAt))
                local authorLvl = tonumber(item.authorLevel) or 0
                if authorLvl <= 0 and ns.LookupProfile then
                    local prof = ns.LookupProfile(item.author)
                    if prof and tonumber(prof.level) and tonumber(prof.level) > 0 then
                        authorLvl = tonumber(prof.level)
                    end
                end
                local lvlStr = (ns.FormatPlayerLevel and ns.FormatPlayerLevel(authorLvl)) or (authorLvl > 0 and ("Lv " .. authorLvl) or "Lv ?")
                local trustTag = (not item.isOwn and ns.GetPlayerTrustBadge) and ns.GetPlayerTrustBadge(item.author) or ""
                local trustBit = (trustTag ~= "") and (" " .. trustTag) or ""
                row.meta:SetText(string.format("%s%s · %s · %s",
                    ns.FormatInkClassName(item.author, item.authorClass),
                    trustBit,
                    lvlStr,
                    item.source or "Addon"))
                local roleText = "Needs " .. ns.FormatRoleIcons(item.rolesText)
                if ns.EvaluateDungeonSafety then
                    local st, stLbl, stCol = ns.EvaluateDungeonSafety(item.dungeon, UnitLevel("player"), item.difficulty)
                    if st ~= "UNKNOWN" then
                        roleText = roleText .. string.format(" · |c%s%s|r", stCol, stLbl)
                    end
                end
                local askedCount = (ns.GetInterestCount and ns.GetInterestCount(item)) or 0
                if item.isOwn and askedCount > 0 then
                    roleText = roleText .. " · " .. askedCount .. " asked"
                end
                row.roles:SetText(roleText)
                row.sub:SetText("'" .. (item.note or "") .. "'")
                if item.isOwn then
                    row.whisper:Hide()
                    row.reply:Hide()
                    row.invite:Hide()
                    row.asked:Show()
                    row.asked:SetText("Asked (" .. askedCount .. ")")
                    row.remove:Show()
                    row.asked:SetScript("OnClick", function()
                        local list = (ns.GetInterests and ns.GetInterests(item)) or {}
                        if #list == 0 then
                            print("|cfff59e0bWanderer's Almanac:|r No one has asked to join this call yet.")
                            return
                        end
                        local menu = {}
                        local byName = {}
                        for _, p in ipairs(list) do
                            byName[p.name] = p
                            local lbl = p.name
                            if p.role and p.role ~= "" then lbl = lbl .. " · " .. p.role end
                            if p.level and p.level > 0 then
                                lbl = lbl .. " · Lv " .. p.level
                                if ns.EvaluateDungeonSafety then
                                    local st, stLbl, stCol = ns.EvaluateDungeonSafety(item.dungeon, p.level, item.difficulty)
                                    if st ~= "UNKNOWN" then
                                        lbl = lbl .. string.format(" |c%s%s|r", stCol, stLbl)
                                    end
                                end
                            end
                            local tb = ns.GetPlayerTrustBadge and ns.GetPlayerTrustBadge(p.name) or ""
                            if tb ~= "" then lbl = lbl .. " " .. tb end
                            table.insert(menu, { label = lbl, value = p.name })
                        end
                        ns.OpenBookMenu(row.asked, menu, function(name)
                            local p = byName[name]
                            InviteUnit(name)
                            if ns.SendInviteAck then ns.SendInviteAck(item, name) end
                            if ns.RecordPlayerByName then
                                ns.RecordPlayerByName(name, p and p.class or nil, p and p.level or nil,
                                    item.dungeon, "Grouped for " .. (item.dungeon or "dungeon"), p and p.race or nil)
                            end
                            if ns.RemoveInterest then ns.RemoveInterest(item, name) end
                            onRefreshAll()
                        end, 220)
                    end)
                    row.remove:SetScript("OnClick", function()
                        ns.ClearInterests(item)
                        table.remove(ns.DungeonListings, i)
                        if ns.BroadcastRemoveDungeon then ns.BroadcastRemoveDungeon(item) end
                        onRefreshAll()
                    end)
                else
                    row.remove:Hide()
                    row.asked:Hide()
                    row.whisper:Show()
                    row.reply:Show()
                    row.reply:SetText((ns.HasRecentlyAsked and ns.HasRecentlyAsked(item)) and "Asked" or "Ask")
                    row.invite:Show()
                    row.whisper:SetScript("OnClick", function() ChatFrame_SendTell(item.author) end)
                    row.reply:SetScript("OnClick", function()
                        if ns.RequestJoin and ns.RequestJoin(item) then
                            row.reply:SetText("Asked")
                        end
                    end)
                    row.invite:SetScript("OnClick", function()
                        InviteUnit(item.author)
                        if ns.SendInviteAck then ns.SendInviteAck(item, item.author) end
                        if ns.RecordPlayerByName then
                            ns.RecordPlayerByName(item.author, item.authorClass, item.authorLevel, item.dungeon, "Grouped for " .. (item.dungeon or "dungeon"), item.authorRace)
                        end
                    end)
                end
                row:Show()
                y = y - 98
            end
        end
        countR:SetText(string.format("%d entries", shown))
        if shown == 0 then emptyTxt:Show() else emptyTxt:Hide() end
        content:SetHeight(math.max(408, math.abs(y) + 10))
    end
end

local function BuildGuidePages(guideLeft, guideRight, state, onRefreshAll)
    local guideDrop = ns.CreateBookDropdown(guideLeft, 402, 24, state.dungeon, BuildDungeonMenuItems, function(val)
        state.SetDungeon(val)
    end)
    guideDrop:SetPoint("TOPLEFT", guideLeft, "TOPLEFT", 0, 0)

    local metaTxt = ns.CreateInkText(guideLeft, "GameFontDisableSmall")
    metaTxt:SetTextColor(0.38, 0.28, 0.18)
    metaTxt:SetPoint("TOPLEFT", guideDrop, "BOTTOMLEFT", 2, -5)
    metaTxt:SetWidth(400)
    metaTxt:SetJustifyH("LEFT")

    -- Framed Vintage Dungeon Map Panel (No Dots, Click to Enlarge)
    local mapFrame = CreateFrame("Frame", nil, guideLeft)
    mapFrame:SetSize(402, 244)
    mapFrame:SetPoint("TOPLEFT", metaTxt, "BOTTOMLEFT", -2, -6)
    mapFrame:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 12, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    mapFrame:SetBackdropColor(0.12, 0.08, 0.05, 1)
    mapFrame:SetBackdropBorderColor(0.42, 0.29, 0.14, 1)

    local mapBtn = CreateFrame("Button", nil, mapFrame)
    mapBtn:SetPoint("TOPLEFT", mapFrame, "TOPLEFT", 4, -4)
    mapBtn:SetSize(394, 210)

    local mapTex = mapBtn:CreateTexture(nil, "ARTWORK")
    mapTex:SetAllPoints(mapBtn)

    mapBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Dungeon Map", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Click to enlarge map.", 1, 1, 1)
        GameTooltip:Show()
    end)
    mapBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local mapFooter = CreateFrame("Frame", nil, mapFrame)
    mapFooter:SetPoint("BOTTOMLEFT", mapFrame, "BOTTOMLEFT", 4, 4)
    mapFooter:SetSize(394, 26)
    mapFooter:SetBackdrop({
        bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
        tile = true, tileSize = 8,
    })
    mapFooter:SetBackdropColor(0.16, 0.11, 0.06, 0.96)

    local prevFloorBtn = ns.CreateBookButton(mapFooter, 26, 20, "<", "parchment")
    prevFloorBtn:SetPoint("LEFT", mapFooter, "LEFT", 4, 0)

    local nextFloorBtn = ns.CreateBookButton(mapFooter, 26, 20, ">", "parchment")
    nextFloorBtn:SetPoint("RIGHT", mapFooter, "RIGHT", -4, 0)

    local mapLabelTxt = mapFooter:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mapLabelTxt:SetPoint("LEFT", mapFooter, "LEFT", 8, 0)
    mapLabelTxt:SetPoint("RIGHT", mapFooter, "RIGHT", -8, 0)
    mapLabelTxt:SetTextColor(0.96, 0.83, 0.56)

    local mapHintTxt = mapFooter:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    mapHintTxt:SetPoint("RIGHT", mapFooter, "RIGHT", -8, 0)
    mapHintTxt:SetTextColor(0.84, 0.76, 0.62)

    -- Hardcore Hazards Card
    local hazCard = CreateFrame("Frame", nil, guideLeft)
    hazCard:SetSize(402, 184)
    hazCard:SetPoint("TOPLEFT", mapFrame, "BOTTOMLEFT", 0, -8)
    ns.StyleParchmentCard(hazCard, 0.94)

    local hazHdr = ns.CreateInkText(hazCard, "GameFontNormalSmall")
    hazHdr:SetTextColor(0.45, 0.11, 0.09)
    hazHdr:SetPoint("TOPLEFT", hazCard, "TOPLEFT", 10, -8)
    hazHdr:SetText("* HARDCORE HAZARDS")

    local hazScroll, hazContent = ns.CreateScrollList(hazCard, 390, 152)
    hazScroll:SetPoint("TOPLEFT", hazHdr, "BOTTOMLEFT", -2, -4)

    local hazText = ns.CreateInkText(hazContent, "GameFontHighlightSmall")
    hazText:SetPoint("TOPLEFT", hazContent, "TOPLEFT", 4, -2)
    hazText:SetWidth(356)
    hazText:SetJustifyH("LEFT")
    hazText:SetNonSpaceWrap(true)

    -- Right Page: Bosses & Notes
    local headingR = ns.CreateInkHeading(guideRight, "Bosses & Notes")
    headingR:SetPoint("TOPLEFT", guideRight, "TOPLEFT", 0, 0)

    local zoneStatusTxt = ns.CreateInkText(guideRight, "GameFontDisableSmall")
    zoneStatusTxt:SetPoint("TOPRIGHT", guideRight, "TOPRIGHT", 0, -4)

    local ruleR = ns.CreateInkRule(guideRight, 404)
    ruleR:SetPoint("TOPLEFT", headingR, "BOTTOMLEFT", 0, -5)

    local bossScroll, bossContent = ns.CreateScrollList(guideRight, 404, 286)
    bossScroll:SetPoint("TOPLEFT", ruleR, "BOTTOMLEFT", 0, -6)

    -- Your Dungeon Notes Card
    local notesCard = CreateFrame("Frame", nil, guideRight)
    notesCard:SetSize(402, 194)
    notesCard:SetPoint("TOPLEFT", bossScroll, "BOTTOMLEFT", 0, -8)
    ns.StyleParchmentCard(notesCard, 0.94)

    local notesHdr = ns.CreateInkText(notesCard, "GameFontNormalSmall")
    notesHdr:SetTextColor(0.17, 0.11, 0.06)
    notesHdr:SetPoint("TOPLEFT", notesCard, "TOPLEFT", 10, -8)
    notesHdr:SetText("YOUR DUNGEON NOTES")

    local postTopNoteBtn = ns.CreateBookButton(notesCard, 76, 18, "Post Tip /p", "parchment")
    postTopNoteBtn:SetPoint("TOPRIGHT", notesCard, "TOPRIGHT", -8, -5)

    local noteInput = ns.CreateBookInput(notesCard, 324, 22, "Add pull note or safe spot...")
    noteInput:SetPoint("TOPLEFT", notesHdr, "BOTTOMLEFT", -2, -6)

    local saveNoteBtn = ns.CreateBookButton(notesCard, 56, 22, "+ Save", "forest")
    saveNoteBtn:SetPoint("LEFT", noteInput, "RIGHT", 4, 0)

    local noteScroll, noteContent = ns.CreateScrollList(notesCard, 390, 126)
    noteScroll:SetPoint("TOPLEFT", noteInput, "BOTTOMLEFT", 0, -6)

    local emptyNoteTxt = ns.CreateInkText(noteContent, "GameFontDisableSmall")
    emptyNoteTxt:SetTextColor(0.45, 0.34, 0.22)
    emptyNoteTxt:SetPoint("TOPLEFT", noteContent, "TOPLEFT", 4, -4)
    emptyNoteTxt:SetText("No personal notes saved for this dungeon yet.")

    local bossRows = {}
    local noteRows = {}

    local function RefreshZoomFrame()
        if not mapZoomFrame or not mapZoomFrame:IsShown() then return end
        local maps = ns.GetDungeonMaps(state.dungeon)
        local guide = ns.GetDungeonGuide(state.dungeon)
        local total = #maps
        if state.mapFloorIndex > total then state.mapFloorIndex = 1 end
        if state.mapFloorIndex < 1 then state.mapFloorIndex = total end
        local layer = maps[state.mapFloorIndex] or maps[1]
        mapZoomFrame.title:SetText(state.dungeon .. ": " .. (layer.label or ""))
        mapZoomFrame.sub:SetText((guide.entranceZone or "") .. " · " .. (guide.entranceCoords or ""))
        mapZoomFrame.tex:SetTexture(layer.texture)
        if total > 1 then
            mapZoomFrame.prevBtn:Show()
            mapZoomFrame.nextBtn:Show()
            mapZoomFrame.floorTxt:SetText(string.format("%s (%d / %d)", layer.label or "", state.mapFloorIndex, total))
        else
            mapZoomFrame.prevBtn:Hide()
            mapZoomFrame.nextBtn:Hide()
            mapZoomFrame.floorTxt:SetText(layer.label or "")
        end
    end

    local function StepFloor(delta)
        local maps = ns.GetDungeonMaps(state.dungeon)
        local total = #maps
        if total <= 1 then return end
        state.mapFloorIndex = ((state.mapFloorIndex - 1 + delta) % total) + 1
        onRefreshAll()
        RefreshZoomFrame()
    end

    prevFloorBtn:SetScript("OnClick", function() StepFloor(-1) end)
    nextFloorBtn:SetScript("OnClick", function() StepFloor(1) end)

    mapBtn:SetScript("OnClick", function()
        local z = EnsureMapZoomFrame()
        z.prevBtn:SetScript("OnClick", function() StepFloor(-1) end)
        z.nextBtn:SetScript("OnClick", function() StepFloor(1) end)
        z:Show()
        z:Raise()
        RefreshZoomFrame()
    end)

    local function SaveCurrentNote()
        local txt = strtrim(noteInput:GetText() or "")
        if txt == "" then return end
        if ns.AddDungeonNote and ns.AddDungeonNote(state.dungeon, txt) then
            noteInput:SetText("")
            onRefreshAll()
        end
    end
    saveNoteBtn:SetScript("OnClick", SaveCurrentNote)
    noteInput:SetScript("OnEnterPressed", function(self)
        SaveCurrentNote()
        self:ClearFocus()
    end)

    postTopNoteBtn:SetScript("OnClick", function()
        local notes = ns.GetDungeonNotes and ns.GetDungeonNotes(state.dungeon) or {}
        if notes[1] and notes[1] ~= "" then
            SendTipToPartyOrLocal(state.dungeon, notes[1])
        end
    end)

    return function()
        guideDrop:SetText(state.dungeon)
        local guide = ns.GetDungeonGuide and ns.GetDungeonGuide(state.dungeon) or { entranceZone = "", entranceCoords = "", hazards = {}, bosses = {} }
        local maps, isUnderConstruction = ns.GetDungeonMaps(state.dungeon)
        local total = #maps
        if state.mapFloorIndex > total or state.mapFloorIndex < 1 then
            state.mapFloorIndex = 1
        end
        local activeLayer = maps[state.mapFloorIndex] or maps[1]

        -- Metadata line
        local hcStr = "--"
        if ns.DUNGEON_HC_LEVELS and ns.DUNGEON_HC_LEVELS[state.dungeon] then
            local info = ns.DUNGEON_HC_LEVELS[state.dungeon]
            hcStr = (info.minSafe == info.maxSafe) and ("Lv " .. info.minSafe) or string.format("Lv %d-%d", info.minSafe, info.maxSafe)
        end
        metaTxt:SetText(string.format("%s · %s · HC Safe: %s",
            guide.entranceZone or "", guide.entranceCoords or "", hcStr))

        -- Map texture + footer
        mapTex:SetTexture(activeLayer.texture)
        if total > 1 then
            prevFloorBtn:Show()
            nextFloorBtn:Show()
            mapHintTxt:Hide()
            mapLabelTxt:SetJustifyH("CENTER")
            mapLabelTxt:SetText(string.format("%s (%d/%d)", activeLayer.label or "", state.mapFloorIndex, total))
        else
            prevFloorBtn:Hide()
            nextFloorBtn:Hide()
            mapHintTxt:Show()
            mapHintTxt:SetText(isUnderConstruction and "More maps coming soon" or "Click map to enlarge")
            mapLabelTxt:SetJustifyH("LEFT")
            mapLabelTxt:SetText(activeLayer.label or "")
        end

        -- Hazards list
        local hazLines = {}
        for _, h in ipairs(guide.hazards or {}) do
            table.insert(hazLines, "|cff741b18*|r " .. h)
        end
        local hazBlob = table.concat(hazLines, "\n\n")
        hazText:SetText(hazBlob)
        local hazEst = math.max(150, math.ceil(string.len(hazBlob) / 50) * 14 + #hazLines * 14)
        hazContent:SetHeight(math.max(hazEst, (hazText:GetStringHeight() or 0) + 16))

        -- Right status badge
        if IsInSelectedDungeon(state.dungeon) then
            zoneStatusTxt:SetTextColor(0.13, 0.29, 0.15)
            zoneStatusTxt:SetText("In Instance")
        else
            zoneStatusTxt:SetTextColor(0.42, 0.31, 0.21)
            zoneStatusTxt:SetText("Browse Anytime")
        end

        -- Boss cards
        for _, br in ipairs(bossRows) do br:Hide() end
        local by = -2
        for idx, boss in ipairs(guide.bosses or {}) do
            local br = bossRows[idx]
            if not br then
                br = CreateFrame("Frame", nil, bossContent)
                br:SetWidth(374)
                ns.StyleParchmentCard(br, 0.90)

                br.nameTxt = ns.CreateInkText(br, "GameFontNormalSmall")
                br.nameTxt:SetPoint("TOPLEFT", br, "TOPLEFT", 8, -7)
                br.nameTxt:SetWidth(298)
                br.nameTxt:SetJustifyH("LEFT")

                br.shareBtn = ns.CreateBookButton(br, 54, 18, "Share /p", "soft")
                br.shareBtn:SetPoint("TOPRIGHT", br, "TOPRIGHT", -6, -5)

                br.tipTxt = ns.CreateInkText(br, "GameFontHighlightSmall")
                br.tipTxt:SetPoint("TOPLEFT", br.nameTxt, "BOTTOMLEFT", 0, -4)
                br.tipTxt:SetWidth(356)
                br.tipTxt:SetJustifyH("LEFT")
                br.tipTxt:SetNonSpaceWrap(true)

                bossRows[idx] = br
            end
            local tipStr = boss.tip or ""
            br.nameTxt:SetText(string.format("%d. %s", idx, boss.name or "Boss"))
            br.tipTxt:SetText(tipStr)
            br:Show()
            local tipEst = math.max(24, math.ceil(string.len(tipStr) / 52) * 14)
            local tipH = math.max(tipEst, br.tipTxt:GetStringHeight() or 0)
            local cardH = math.max(54, math.floor(tipH + 30))
            br:SetHeight(cardH)
            br:ClearAllPoints()
            br:SetPoint("TOPLEFT", bossContent, "TOPLEFT", 0, by)
            br.shareBtn:SetScript("OnClick", function()
                SendTipToPartyOrLocal(state.dungeon, (boss.name or "Boss") .. ": " .. tipStr)
            end)
            by = by - (cardH + 6)
        end
        bossContent:SetHeight(math.max(286, math.abs(by) + 10))

        -- Personal Dungeon Notes
        for _, nr in ipairs(noteRows) do nr:Hide() end
        local notes = ns.GetDungeonNotes and ns.GetDungeonNotes(state.dungeon) or {}
        if #notes > 0 then
            emptyNoteTxt:Hide()
            postTopNoteBtn:Show()
        else
            emptyNoteTxt:Show()
            postTopNoteBtn:Hide()
        end
        local ny = -2
        for idx, txt in ipairs(notes) do
            local nr = noteRows[idx]
            if not nr then
                nr = CreateFrame("Frame", nil, noteContent)
                nr:SetWidth(362)
                ns.StyleParchmentCard(nr, 0.88)

                nr.txt = ns.CreateInkText(nr, "GameFontHighlightSmall")
                nr.txt:SetPoint("TOPLEFT", nr, "TOPLEFT", 6, -5)
                nr.txt:SetWidth(298)
                nr.txt:SetJustifyH("LEFT")
                nr.txt:SetNonSpaceWrap(true)

                nr.delBtn = ns.CreateBookButton(nr, 46, 18, "Remove", "soft")
                nr.delBtn:SetPoint("TOPRIGHT", nr, "TOPRIGHT", -5, -4)

                noteRows[idx] = nr
            end
            nr.txt:SetText("|cff214a27*|r " .. txt)
            nr:Show()
            local noteEst = math.max(14, math.ceil(string.len(txt) / 44) * 14)
            local nH = math.max(28, math.floor(math.max(noteEst, nr.txt:GetStringHeight() or 0) + 12))
            nr:SetHeight(nH)
            nr:ClearAllPoints()
            nr:SetPoint("TOPLEFT", noteContent, "TOPLEFT", 0, ny)
            nr.delBtn:SetScript("OnClick", function()
                if ns.RemoveDungeonNote then
                    ns.RemoveDungeonNote(state.dungeon, idx)
                end
                onRefreshAll()
            end)
            ny = ny - (nH + 4)
        end
        noteContent:SetHeight(math.max(124, math.abs(ny) + 8))

        RefreshZoomFrame()
    end
end

function ns.BuildDungeonTab(leftPage, rightPage)
    local headingL = ns.CreateInkHeading(leftPage, "Dungeons")
    headingL:SetPoint("TOPLEFT", leftPage, "TOPLEFT", 0, 0)

    local guideModeBtn = ns.CreateBookButton(leftPage, 54, 20, "Guide", "parchment")
    guideModeBtn:SetPoint("TOPRIGHT", leftPage, "TOPRIGHT", 0, -2)

    local finderModeBtn = ns.CreateBookButton(leftPage, 54, 20, "Finder", "forest")
    finderModeBtn:SetPoint("RIGHT", guideModeBtn, "LEFT", -3, 0)

    local ruleL = ns.CreateInkRule(leftPage, 404)
    ruleL:SetPoint("TOPLEFT", headingL, "BOTTOMLEFT", 0, -5)

    local finderLeft = CreateFrame("Frame", nil, leftPage)
    finderLeft:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -7)
    finderLeft:SetPoint("BOTTOMRIGHT", leftPage, "BOTTOMRIGHT", 0, 0)

    local guideLeft = CreateFrame("Frame", nil, leftPage)
    guideLeft:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -7)
    guideLeft:SetPoint("BOTTOMRIGHT", leftPage, "BOTTOMRIGHT", 0, 0)
    guideLeft:Hide()

    local finderRight = CreateFrame("Frame", nil, rightPage)
    finderRight:SetAllPoints(rightPage)

    local guideRight = CreateFrame("Frame", nil, rightPage)
    guideRight:SetAllPoints(rightPage)
    guideRight:Hide()

    local state = {
        mode = "finder",
        dungeon = "The Deadmines",
        mapFloorIndex = 1,
    }

    local refreshFinder = nil
    local refreshGuide = nil

    local function RefreshActive()
        if state.mode == "guide" then
            headingL:SetText("Dungeon Guide")
            ns.SetButtonPalette(finderModeBtn, "parchment")
            ns.SetButtonPalette(guideModeBtn, "forest")
            finderLeft:Hide()
            finderRight:Hide()
            guideLeft:Show()
            guideRight:Show()
            if refreshGuide then refreshGuide() end
        else
            headingL:SetText("Dungeons")
            ns.SetButtonPalette(finderModeBtn, "forest")
            ns.SetButtonPalette(guideModeBtn, "parchment")
            guideLeft:Hide()
            guideRight:Hide()
            finderLeft:Show()
            finderRight:Show()
            if refreshFinder then refreshFinder() end
        end
    end

    state.SetDungeon = function(val)
        if not val or val == "" then return end
        state.dungeon = val
        state.mapFloorIndex = 1
        RefreshActive()
    end

    finderModeBtn:SetScript("OnClick", function()
        state.mode = "finder"
        RefreshActive()
    end)
    guideModeBtn:SetScript("OnClick", function()
        state.mode = "guide"
        RefreshActive()
    end)

    refreshFinder = BuildFinderPages(finderLeft, finderRight, state, RefreshActive)
    refreshGuide = BuildGuidePages(guideLeft, guideRight, state, RefreshActive)

    function leftPage:Refresh()
        RefreshActive()
    end
end
