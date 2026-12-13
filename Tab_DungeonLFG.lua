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

function ns.BuildDungeonTab(leftPage, rightPage)
    local headingL = ns.CreateInkHeading(leftPage, "Dungeons")
    headingL:SetPoint("TOPLEFT", leftPage, "TOPLEFT", 0, 0)
    local subTag = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    subTag:SetTextColor(0.42, 0.31, 0.21)
    subTag:SetPoint("TOPRIGHT", leftPage, "TOPRIGHT", 0, -4)
    subTag:SetText("Guild Network")

    local ruleL = ns.CreateInkRule(leftPage, 404)
    ruleL:SetPoint("TOPLEFT", headingL, "BOTTOMLEFT", 0, -5)

    local subL = ns.CreateInkText(leftPage, "GameFontHighlightSmall")
    subL:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -7)
    subL:SetWidth(400)
    subL:SetJustifyH("LEFT")
    subL:SetText("Inscribed calls travel silently as addon messages to your guild and group. Nothing is posted to chat and it works at any level.")

    local selectedDungeon = "Pit of Saron"
    local selectedDiff = "Heroic"
    local selectedType = "LFM"
    local typeFilter = "All"
    local roleFilter = "All"
    local roles = { Tank = true, Healer = true, DPS = false }

    local dLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    dLbl:SetTextColor(0.36, 0.27, 0.17)
    dLbl:SetPoint("TOPLEFT", subL, "BOTTOMLEFT", 0, -12)
    dLbl:SetText("INSTANCE OR RAID")

    local hcBracketTxt = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    hcBracketTxt:SetWidth(402)
    hcBracketTxt:SetJustifyH("LEFT")

    local function UpdateHCBracket()
        if not ns.EvaluateDungeonSafety then return end
        local myLvl = UnitLevel("player") or 0
        local _, statusLbl, colHex, minS, maxS = ns.EvaluateDungeonSafety(selectedDungeon, myLvl, selectedDiff)
        if minS then
            local rangeStr = (minS == maxS) and ("Lv " .. minS) or string.format("Lv %d-%d", minS, maxS)
            hcBracketTxt:SetText(string.format("HC Safe Bracket: %s  ·  Your Lv %d: |c%s%s|r", rangeStr, myLvl, colHex, statusLbl))
        else
            hcBracketTxt:SetText("HC Safe Bracket: --")
        end
    end

    local dungeonDrop = ns.CreateBookDropdown(leftPage, 402, 24, selectedDungeon, BuildDungeonMenuItems, function(val)
        selectedDungeon = val
        UpdateHCBracket()
    end)
    dungeonDrop:SetPoint("TOPLEFT", dLbl, "BOTTOMLEFT", 0, -4)
    hcBracketTxt:SetPoint("TOPLEFT", dungeonDrop, "BOTTOMLEFT", 2, -4)
    UpdateHCBracket()

    local diffLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    diffLbl:SetTextColor(0.36, 0.27, 0.17)
    diffLbl:SetPoint("TOPLEFT", hcBracketTxt, "BOTTOMLEFT", -2, -6)
    diffLbl:SetText("DIFFICULTY")

    local typeLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    typeLbl:SetTextColor(0.36, 0.27, 0.17)
    typeLbl:SetPoint("TOPLEFT", hcBracketTxt, "BOTTOMLEFT", 204, -6)
    typeLbl:SetText("NOTICE TYPE")

    local diffDrop = ns.CreateBookDropdown(leftPage, 194, 24, selectedDiff, { "Normal", "Heroic", "10-Man", "25-Man" }, function(val)
        selectedDiff = val
        UpdateHCBracket()
    end)
    diffDrop:SetPoint("TOPLEFT", diffLbl, "BOTTOMLEFT", 0, -4)

    local lfgBtn = ns.CreateBookButton(leftPage, 96, 24, "LFG", "parchment")
    lfgBtn:SetPoint("TOPLEFT", typeLbl, "BOTTOMLEFT", 0, -4)
    local lfmBtn = ns.CreateBookButton(leftPage, 96, 24, "LFM", "primary")
    lfmBtn:SetPoint("LEFT", lfgBtn, "RIGHT", 4, 0)

    local function SyncTypeButtons()
        ns.SetButtonPalette(lfgBtn, selectedType == "LFG" and "primary" or "parchment")
        ns.SetButtonPalette(lfmBtn, selectedType == "LFM" and "primary" or "parchment")
    end
    lfgBtn:SetScript("OnClick", function() selectedType = "LFG"; SyncTypeButtons() end)
    lfmBtn:SetScript("OnClick", function() selectedType = "LFM"; SyncTypeButtons() end)

    local roleLabel = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    roleLabel:SetTextColor(0.36, 0.27, 0.17)
    roleLabel:SetPoint("TOPLEFT", diffDrop, "BOTTOMLEFT", 0, -12)
    roleLabel:SetText("ROLES NEEDED OR OFFERED")

    local prevAnchor = nil
    for _, roleName in ipairs({ "Tank", "Healer", "DPS" }) do
        local chk = CreateFrame("CheckButton", "WanderersAlmanacRoleChk_" .. roleName, leftPage, "UICheckButtonTemplate")
        chk:SetSize(22, 22)
        if not prevAnchor then
            chk:SetPoint("TOPLEFT", roleLabel, "BOTTOMLEFT", -2, -4)
        else
            chk:SetPoint("LEFT", prevAnchor, "RIGHT", 22, 0)
        end
        chk:SetChecked(roles[roleName])
        local lbl = ns.CreateInkText(leftPage, "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", chk, "RIGHT", 3, 0)
        lbl:SetText(roleName)
        chk:SetScript("OnClick", function(self)
            roles[roleName] = self:GetChecked() and true or false
        end)
        prevAnchor = lbl
    end

    local noteLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    noteLbl:SetTextColor(0.36, 0.27, 0.17)
    noteLbl:SetPoint("TOPLEFT", roleLabel, "BOTTOMLEFT", 0, -34)
    noteLbl:SetText("MARGIN NOTE")

    local noteBox = ns.CreateBookInput(leftPage, 402, 24, "Role, GearScore, or run notes...")
    noteBox:SetPoint("TOPLEFT", noteLbl, "BOTTOMLEFT", 0, -4)
    noteBox:SetText("Fresh run, chill group, ready to summon")

    local postBtn = ns.CreateBookButton(leftPage, 196, 26, "+ Inscribe & Sync", "primary")
    postBtn:SetPoint("TOPLEFT", noteBox, "BOTTOMLEFT", 0, -12)

    local syncBtn = ns.CreateBookButton(leftPage, 96, 26, "Sync Now", "parchment")
    syncBtn:SetPoint("LEFT", postBtn, "RIGHT", 6, 0)

    local guildBtn = ns.CreateBookButton(leftPage, 98, 26, "Post /Guild", "soft")
    guildBtn:SetPoint("LEFT", syncBtn, "RIGHT", 6, 0)

    local readinessCard = ns.CreatePrePullReadinessCard and ns.CreatePrePullReadinessCard(leftPage, 402) or nil
    if readinessCard then
        readinessCard:SetPoint("TOPLEFT", postBtn, "BOTTOMLEFT", 0, -12)
    end

    -- Right Page: Active Calls + Search + Type/Role Filters
    local headingR = ns.CreateInkHeading(rightPage, "Active Calls")
    headingR:SetPoint("TOPLEFT", rightPage, "TOPLEFT", 0, 0)
    local countR = ns.CreateInkText(rightPage, "GameFontDisableSmall")
    countR:SetTextColor(0.42, 0.31, 0.21)
    countR:SetPoint("TOPRIGHT", rightPage, "TOPRIGHT", 0, -4)

    local ruleR = ns.CreateInkRule(rightPage, 404)
    ruleR:SetPoint("TOPLEFT", headingR, "BOTTOMLEFT", 0, -5)

    local searchBox = ns.CreateBookInput(rightPage, 402, 22, "Filter dungeon, player, or role...")
    searchBox:SetPoint("TOPLEFT", ruleR, "BOTTOMLEFT", 0, -7)
    searchBox:HookScript("OnTextChanged", function()
        if leftPage.Refresh then leftPage:Refresh() end
    end)

    local typePills = {}
    local typeAnchor = nil
    for _, tName in ipairs({ "All", "LFM", "LFG" }) do
        local p = ns.CreateBookButton(rightPage, 38, 18, tName, tName == "All" and "primary" or "soft")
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
            leftPage:Refresh()
        end)
        typePills[tName] = p
        typeAnchor = p
    end

    local rolePills = {}
    local roleAnchor = nil
    for _, rName in ipairs({ "All", "Tank", "Healer", "DPS" }) do
        local w = rName == "All" and 56 or 46
        local p = ns.CreateBookButton(rightPage, w, 18, rName == "All" and "Any Role" or rName, rName == "All" and "active" or "soft")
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
            leftPage:Refresh()
        end)
        rolePills[rName] = p
        roleAnchor = p
    end

    -- Extra filters: My Role (talent-aware, right-click to switch) + Freshness
    local needsMyRole = false
    local freshnessFilter = "All"

    local myRoleBtn = ns.CreateBookButton(rightPage, 118, 18, "My Role", "soft")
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
            leftPage:Refresh()
        else
            needsMyRole = not needsMyRole
            UpdateMyRoleLabel()
            leftPage:Refresh()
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
        local p = ns.CreateBookButton(rightPage, fName == "All" and 54 or 42, 18, label, fName == "All" and "active" or "soft")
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
            leftPage:Refresh()
        end)
        freshPills[fName] = p
        freshAnchor = p
    end

    local scroll, content = ns.CreateScrollList(rightPage, 404, 408)
    scroll:SetPoint("TOPLEFT", myRoleBtn, "BOTTOMLEFT", 0, -6)

    local emptyTxt = ns.CreateInkText(rightPage, "GameFontHighlightSmall")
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
            dungeon = selectedDungeon,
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
        leftPage:Refresh()
    end)

    syncBtn:SetScript("OnClick", function()
        if ns.RequestCatchUpSync then ns.RequestCatchUpSync(true) end
        leftPage:Refresh()
    end)

    guildBtn:SetScript("OnClick", function()
        local l = BuildCurrentListing()
        local text = string.format("%s %s (%s) [%s] - %s", l.listingType, l.dungeon, l.difficulty, l.rolesText, l.note)
        if not ns.PostToChatChannel(text, "GUILD") then
            print("|cfff59e0bWanderer's Almanac:|r You are not in a guild. Use + Inscribe & Sync to share silently with your group.")
        end
    end)

    local rows = {}
    function leftPage:UpdateTimers()
        for _, r in ipairs(rows) do
            if r:IsShown() and r.timeElapsed then
                r.timeElapsed:SetText(ns.FormatTimeElapsed(r.listedAt))
            end
        end
    end

    function leftPage:Refresh()
        UpdateHCBracket()
        if readinessCard and readinessCard.RefreshReadiness then readinessCard:RefreshReadiness() end
        if ns.GetSyncStatusText then subTag:SetText(ns.GetSyncStatusText()) end
        UpdateMyRoleLabel()
        for _, r in ipairs(rows) do r:Hide() end
        local query = string.lower(strtrim(searchBox:GetText() or ""))
        local myRole = ns.GetPlayerPrimaryRole and ns.GetPlayerPrimaryRole() or "DPS"
        local now = time()
        local y = -2
        local shown = 0

        for i, item in ipairs(ns.DungeonListings) do
            local matchType = (typeFilter == "All") or (item.listingType == typeFilter)
            local matchRole = (roleFilter == "All") or ns.ListingNeedsRole(item.rolesText, roleFilter)
            local matchMyRole = (not needsMyRole) or ns.ListingNeedsRole(item.rolesText, myRole)
            local age = now - (item.listedAt or item.updatedAt or now)
            local matchFresh = (freshnessFilter == "All")
                or (freshnessFilter == "15m" and age <= 900)
                or (freshnessFilter == "30m" and age <= 1800)
            local matchQuery = (query == "")
                or string.find(string.lower(item.dungeon or ""), query, 1, true)
                or string.find(string.lower(item.author or ""), query, 1, true)
                or string.find(string.lower(item.note or ""), query, 1, true)
                or string.find(string.lower(item.rolesText or ""), query, 1, true)

            if matchType and matchRole and matchMyRole and matchFresh and matchQuery then
                shown = shown + 1
                local row = rows[shown]
                if not row then
                    row = CreateFrame("Frame", nil, content)
                    row:SetSize(374, 92)
                    ns.StyleParchmentCard(row, 0.96)

                    row.med = ns.CreateRaceMedallion(row, 26)
                    row.med:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -6)

                    row.header = ns.CreateInkText(row, "GameFontNormalSmall")
                    row.header:SetPoint("TOPLEFT", row, "TOPLEFT", 38, -6)
                    row.header:SetSize(256, 13)
                    row.header:SetJustifyH("LEFT")

                    row.timeElapsed = ns.CreateInkText(row, "GameFontDisableSmall")
                    row.timeElapsed:SetTextColor(0.45, 0.34, 0.22)
                    row.timeElapsed:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -6)
                    row.timeElapsed:SetSize(68, 13)
                    row.timeElapsed:SetJustifyH("RIGHT")

                    row.meta = ns.CreateInkText(row, "GameFontDisableSmall")
                    row.meta:SetTextColor(0.36, 0.27, 0.17)
                    row.meta:SetPoint("TOPLEFT", row.header, "BOTTOMLEFT", 0, -2)
                    row.meta:SetSize(328, 12)
                    row.meta:SetJustifyH("LEFT")

                    row.roles = ns.CreateInkText(row, "GameFontHighlightSmall")
                    row.roles:SetPoint("TOPLEFT", row.meta, "BOTTOMLEFT", 0, -2)
                    row.roles:SetSize(328, 12)
                    row.roles:SetJustifyH("LEFT")

                    -- Sits cleanly above the dedicated bottom button row (y=-49..-64 vs buttons at y=-68..-86)
                    row.sub = ns.CreateInkText(row, "GameFontHighlightSmall")
                    row.sub:SetPoint("TOPLEFT", row.roles, "BOTTOMLEFT", 0, -2)
                    row.sub:SetSize(328, 15)
                    row.sub:SetJustifyH("LEFT")
                    row.sub:SetJustifyV("TOP")

                    row.whisper = ns.CreateBookButton(row, 56, 18, "Whisper", "parchment")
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
                            leftPage:Refresh()
                        end, 220)
                    end)
                    row.remove:SetScript("OnClick", function()
                        ns.ClearInterests(item)
                        table.remove(ns.DungeonListings, i)
                        if ns.BroadcastRemoveDungeon then ns.BroadcastRemoveDungeon(item) end
                        leftPage:Refresh()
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
