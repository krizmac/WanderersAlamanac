-- Wanderer's Almanac Tab_WorldLFM.lua (2-Page Book Layout: Groups)
local addonName, ns = ...
ns.WorldListings = ns.WorldListings or {}

local QUEST_PRESETS = {
    { label = "Crucible of Carnage", zone = "Icecrown", size = "5-Man" },
    { label = "Wanted: Hogger", zone = "Elwynn Forest", size = "3-Man" },
    { label = "Amphitheater of Anguish", zone = "Zul'Drak", size = "5-Man" },
    { label = "Sons of Hodir Elites", zone = "The Storm Peaks", size = "3-Man" },
}

local ADVENTURE_ZONES = {
    "Borean Tundra", "Howling Fjord", "Dragonblight", "Grizzly Hills",
    "Zul'Drak", "Sholazar Basin", "The Storm Peaks", "Icecrown", "Dalaran",
    "Elwynn Forest", "Westfall", "Duskwood", "Stranglethorn Vale", "Eastern Plaguelands",
    "Durotar", "The Barrens", "Ashenvale", "Tanaris", "Winterspring", "Silithus",
}

function ns.BuildWorldTab(leftPage, rightPage)
    local headingL = ns.CreateInkHeading(leftPage, "Groups")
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
    subL:SetText("Gather Hardcore allies for elite quests or bosses. Calls travel silently as addon messages to your guild and group, at any level.")

    local selectedZone = ns.GetSafeZoneText()
    local groupSize = "5-Man"
    local sizeFilter = "All"

    local qLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    qLbl:SetTextColor(0.36, 0.27, 0.17)
    qLbl:SetPoint("TOPLEFT", subL, "BOTTOMLEFT", 0, -10)
    qLbl:SetText("QUEST OR EXPEDITION")

    local useQuestBtn = ns.CreateBookButton(leftPage, 122, 18, "Use Active Quest", "soft")
    useQuestBtn:SetPoint("RIGHT", leftPage, "RIGHT", 0, 0)
    useQuestBtn:SetPoint("CENTER", qLbl, "CENTER", 0, 0)

    local questBox = ns.CreateBookInput(leftPage, 402, 24, "Quest name or open-world objective...")
    questBox:SetPoint("TOPLEFT", qLbl, "BOTTOMLEFT", 0, -4)
    questBox:SetText("Crucible of Carnage / Group Elite")

    local zDrop, sizeDrop

    -- Quick Fill Preset Buttons (2x2 clean grid)
    local presetTitle = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    presetTitle:SetTextColor(0.42, 0.31, 0.21)
    presetTitle:SetPoint("TOPLEFT", questBox, "BOTTOMLEFT", 0, -7)
    presetTitle:SetText("Quick fill:")

    for idx, preset in ipairs(QUEST_PRESETS) do
        local col = (idx - 1) % 2
        local rowIdx = math.floor((idx - 1) / 2)
        local pBtn = ns.CreateBookButton(leftPage, 198, 19, preset.label, "soft")
        pBtn:SetPoint("TOPLEFT", presetTitle, "BOTTOMLEFT", col * 204, -3 - rowIdx * 22)
        pBtn:SetScript("OnClick", function()
            questBox:SetText(preset.label)
            selectedZone = preset.zone
            groupSize = preset.size
            zDrop:SetText(selectedZone)
            sizeDrop:SetText(groupSize)
        end)
    end

    local zLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    zLbl:SetTextColor(0.36, 0.27, 0.17)
    zLbl:SetPoint("TOPLEFT", presetTitle, "BOTTOMLEFT", 0, -54)
    zLbl:SetText("REGION / ZONE")

    local sLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    sLbl:SetTextColor(0.36, 0.27, 0.17)
    sLbl:SetPoint("TOPLEFT", presetTitle, "BOTTOMLEFT", 252, -54)
    sLbl:SetText("PARTY SIZE")

    zDrop = ns.CreateBookDropdown(leftPage, 244, 24, selectedZone, function()
        local cur = GetRealZoneText()
        local list = {}
        local seen = {}
        if cur and cur ~= "" then
            table.insert(list, cur)
            seen[cur] = true
        end
        for _, z in ipairs(ADVENTURE_ZONES) do
            if not seen[z] then table.insert(list, z) end
        end
        return list
    end, function(val)
        selectedZone = val
    end)
    zDrop:SetPoint("TOPLEFT", zLbl, "BOTTOMLEFT", 0, -4)

    sizeDrop = ns.CreateBookDropdown(leftPage, 150, 24, groupSize, { "2-Man", "3-Man", "5-Man", "World Raid" }, function(val)
        groupSize = val
    end)
    sizeDrop:SetPoint("TOPLEFT", sLbl, "BOTTOMLEFT", 0, -4)

    local nLbl = ns.CreateInkText(leftPage, "GameFontNormalSmall")
    nLbl:SetTextColor(0.36, 0.27, 0.17)
    nLbl:SetPoint("TOPLEFT", zDrop, "BOTTOMLEFT", 0, -10)
    nLbl:SetText("RENDEZVOUS NOTE")

    local noteBox = ns.CreateBookInput(leftPage, 402, 24, "Coordinates, elite mob, or quest status...")
    noteBox:SetPoint("TOPLEFT", nLbl, "BOTTOMLEFT", 0, -4)
    noteBox:SetText("At quest giver now, sharing quest")

    local postBtn = ns.CreateBookButton(leftPage, 196, 26, "+ Post World Call", "crimson")
    postBtn:SetPoint("TOPLEFT", noteBox, "BOTTOMLEFT", 0, -12)

    local syncBtn = ns.CreateBookButton(leftPage, 96, 26, "Sync Now", "parchment")
    syncBtn:SetPoint("LEFT", postBtn, "RIGHT", 6, 0)

    local guildBtn = ns.CreateBookButton(leftPage, 98, 26, "Post /Guild", "soft")
    guildBtn:SetPoint("LEFT", syncBtn, "RIGHT", 6, 0)

    local readinessCard = ns.CreatePrePullReadinessCard and ns.CreatePrePullReadinessCard(leftPage, 402) or nil
    if readinessCard then
        readinessCard:SetPoint("TOPLEFT", postBtn, "BOTTOMLEFT", 0, -14)
    end

    useQuestBtn:SetScript("OnClick", function()
        local sel = GetQuestLogSelection()
        local title = sel and sel > 0 and GetQuestLogTitle(sel)
        if title then
            questBox:SetText(title)
        else
            print("|cfff59e0bWanderer's Almanac:|r Select a quest in your Quest Log first.")
        end
    end)

    -- Right Page: Field Dispatches + Search + Size Filter Bar
    local headingR = ns.CreateInkHeading(rightPage, "Field Dispatches")
    headingR:SetPoint("TOPLEFT", rightPage, "TOPLEFT", 0, 0)
    local countR = ns.CreateInkText(rightPage, "GameFontDisableSmall")
    countR:SetTextColor(0.42, 0.31, 0.21)
    countR:SetPoint("TOPRIGHT", rightPage, "TOPRIGHT", 0, -4)

    local ruleR = ns.CreateInkRule(rightPage, 404)
    ruleR:SetPoint("TOPLEFT", headingR, "BOTTOMLEFT", 0, -5)

    local searchBox = ns.CreateBookInput(rightPage, 402, 22, "Filter zone or quest...")
    searchBox:SetPoint("TOPLEFT", ruleR, "BOTTOMLEFT", 0, -7)
    searchBox:HookScript("OnTextChanged", function()
        if leftPage.Refresh then leftPage:Refresh() end
    end)

    local sizePills = {}
    local pAnchor = nil
    for _, sz in ipairs({ "All", "2-Man", "3-Man", "5-Man", "World Raid" }) do
        local w = (sz == "World Raid") and 76 or (sz == "All" and 36 or 52)
        local p = ns.CreateBookButton(rightPage, w, 18, sz, sz == "All" and "crimson" or "soft")
        if not pAnchor then
            p:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -6)
        else
            p:SetPoint("LEFT", pAnchor, "RIGHT", 4, 0)
        end
        p:SetScript("OnClick", function()
            sizeFilter = sz
            for k, btn in pairs(sizePills) do
                ns.SetButtonPalette(btn, k == sizeFilter and "crimson" or "soft")
            end
            leftPage:Refresh()
        end)
        sizePills[sz] = p
        pAnchor = p
    end

    -- Freshness filter for open-world groups
    local freshnessFilter = "All"
    local freshPills = {}
    local freshAnchor = nil
    for _, fName in ipairs({ "All", "15m", "30m" }) do
        local label = fName == "All" and "Any Age" or ("<" .. fName)
        local p = ns.CreateBookButton(rightPage, fName == "All" and 54 or 42, 18, label, fName == "All" and "active" or "soft")
        if not freshAnchor then
            p:SetPoint("TOPLEFT", sizePills["All"], "BOTTOMLEFT", 0, -5)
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
    scroll:SetPoint("TOPLEFT", freshPills["All"], "BOTTOMLEFT", 0, -6)

    local emptyTxt = ns.CreateInkText(rightPage, "GameFontHighlightSmall")
    emptyTxt:SetPoint("TOP", scroll, "TOP", 0, -40)
    emptyTxt:SetTextColor(0.45, 0.34, 0.22)
    emptyTxt:SetText("No field dispatches match this filter.")

    local function BuildWorldItem()
        local _, engClass = UnitClass("player")
        local _, engRace = UnitRace("player")
        local now = time()
        return {
            author = UnitName("player") or "Player",
            authorClass = engClass or "WARRIOR",
            authorLevel = UnitLevel("player") or 0,
            authorRace = engRace,
            questOrActivity = questBox:GetText() ~= "" and questBox:GetText() or "Group Quest",
            zone = selectedZone or (GetRealZoneText() or "Northrend"),
            groupSize = groupSize,
            rolesText = "Any",
            note = noteBox:GetText() ~= "" and noteBox:GetText() or "Open world group quest",
            source = "You",
            timestamp = date("%H:%M", now),
            listedAt = now,
            updatedAt = now,
            isOwn = true,
        }
    end

    postBtn:SetScript("OnClick", function()
        local item = BuildWorldItem()
        ns.BroadcastWorldListing(item)
        leftPage:Refresh()
    end)

    syncBtn:SetScript("OnClick", function()
        if ns.RequestCatchUpSync then ns.RequestCatchUpSync(true) end
        leftPage:Refresh()
    end)

    guildBtn:SetScript("OnClick", function()
        local item = BuildWorldItem()
        local msg = string.format("LFM [%s] (%s in %s) - %s", item.questOrActivity, item.groupSize, item.zone, item.note)
        if not ns.PostToChatChannel(msg, "GUILD") then
            print("|cfff59e0bWanderer's Almanac:|r You are not in a guild. Use + Post World Call to share silently with your group.")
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
        if readinessCard and readinessCard.RefreshReadiness then readinessCard:RefreshReadiness() end
        if ns.GetSyncStatusText then subTag:SetText(ns.GetSyncStatusText()) end
        local liveZone = ns.GetSafeZoneText()
        if (not selectedZone or selectedZone == "" or selectedZone == "Azeroth") and liveZone ~= "Azeroth" then
            selectedZone = liveZone
            if zDrop and zDrop.SetText then zDrop:SetText(selectedZone) end
        end
        for _, r in ipairs(rows) do r:Hide() end
        local query = string.lower(strtrim(searchBox:GetText() or ""))
        local now = time()
        local y = -2
        local shown = 0

        for i, item in ipairs(ns.WorldListings) do
            local matchSize = (sizeFilter == "All") or (item.groupSize == sizeFilter)
            local age = now - (item.listedAt or item.updatedAt or now)
            local matchFresh = (freshnessFilter == "All")
                or (freshnessFilter == "15m" and age <= 900)
                or (freshnessFilter == "30m" and age <= 1800)
            local matchQuery = (query == "")
                or string.find(string.lower(item.questOrActivity or ""), query, 1, true)
                or string.find(string.lower(item.zone or ""), query, 1, true)
                or string.find(string.lower(item.author or ""), query, 1, true)
                or string.find(string.lower(item.note or ""), query, 1, true)

            if matchSize and matchFresh and matchQuery then
                shown = shown + 1
                local row = rows[shown]
                if not row then
                    row = CreateFrame("Frame", nil, content)
                    row:SetSize(374, 86)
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

                    -- Sits cleanly above the dedicated bottom button row (y=-36..-58 vs buttons at y=-62..-80)
                    row.sub = ns.CreateInkText(row, "GameFontHighlightSmall")
                    row.sub:SetPoint("TOPLEFT", row.meta, "BOTTOMLEFT", 0, -3)
                    row.sub:SetSize(328, 22)
                    row.sub:SetJustifyH("LEFT")
                    row.sub:SetJustifyV("TOP")

                    row.whisper = ns.CreateBookButton(row, 56, 18, "Whisper", "parchment")
                    row.whisper:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -122, 6)

                    row.reply = ns.CreateBookButton(row, 48, 18, "Ask", "soft")
                    row.reply:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -70, 6)

                    row.invite = ns.CreateBookButton(row, 58, 18, "Invite", "crimson")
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
                row.header:SetText(string.format("|cff741b18[%s]|r |cff2b1a0e%s|r",
                    item.groupSize or "5-Man", item.questOrActivity or "Group Quest"))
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
                row.meta:SetText(string.format("%s · %s%s · %s · %s",
                    item.zone or "Azeroth",
                    ns.FormatInkClassName(item.author, item.authorClass),
                    trustBit,
                    lvlStr,
                    item.source or "Addon"))
                local askedCount = (ns.GetInterestCount and ns.GetInterestCount(item)) or 0
                if item.isOwn and askedCount > 0 then
                    row.sub:SetText("'" .. (item.note or "") .. "'  ·  " .. askedCount .. " asked")
                else
                    row.sub:SetText("'" .. (item.note or "") .. "'")
                end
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
                            if p.level and p.level > 0 then lbl = lbl .. " · Lv " .. p.level end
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
                                    item.zone, "Grouped for " .. (item.questOrActivity or "world group"), p and p.race or nil)
                            end
                            if ns.RemoveInterest then ns.RemoveInterest(item, name) end
                            leftPage:Refresh()
                        end, 220)
                    end)
                    row.remove:SetScript("OnClick", function()
                        ns.ClearInterests(item)
                        table.remove(ns.WorldListings, i)
                        if ns.BroadcastRemoveWorld then ns.BroadcastRemoveWorld(item) end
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
                            ns.RecordPlayerByName(item.author, item.authorClass, item.authorLevel, item.zone, "Grouped for " .. (item.questOrActivity or "world group"), item.authorRace)
                        end
                    end)
                end
                row:Show()
                y = y - 92
            end
        end
        countR:SetText(string.format("%d dispatches", shown))
        if shown == 0 then emptyTxt:Show() else emptyTxt:Hide() end
        content:SetHeight(math.max(408, math.abs(y) + 10))
    end
end
