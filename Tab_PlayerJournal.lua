-- Wanderer's Almanac Tab_PlayerJournal.lua (2-Page Book Layout: Players)
local addonName, ns = ...

local QUICK_NOTE_TAGS = {
    "Safe pulls",
    "Watched mana",
    "Saved a wipe",
    "Overpulled",
    "Left mid-run",
}

function ns.BuildJournalTab(leftPage, rightPage)
    local selectedPlayerKey = nil
    local standingFilter = "All"
    local sortMode = "Recent"

    -- Right-Edge Square Parchment Index Tabs
    local indexBtns = {}
    local idxAnchorY = -18
    for _, standName in ipairs({ "All", "Unrated", "Ally", "Reliable", "Friend", "Caution" }) do
        local idxTab = CreateFrame("Button", nil, rightPage)
        idxTab:SetSize(66, 22)
        idxTab:SetPoint("TOPLEFT", ns.MainFrame, "TOPRIGHT", -6, idxAnchorY)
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
        idxTab.txt:SetText(standName)
        idxTab:SetScript("OnClick", function()
            standingFilter = standName
            leftPage:Refresh()
        end)
        indexBtns[standName] = idxTab
        idxAnchorY = idxAnchorY - 26
    end

    local function SyncIndexTabs()
        for k, btn in pairs(indexBtns) do
            if k == standingFilter then
                btn:SetBackdropColor(0.96, 0.91, 0.79, 1)
                btn:SetBackdropBorderColor(0.55, 0.42, 0.25, 1)
                btn.txt:SetTextColor(0.24, 0.14, 0.07)
            else
                btn:SetBackdropColor(0.84, 0.75, 0.57, 1)
                btn:SetBackdropBorderColor(0.59, 0.47, 0.30, 1)
                btn.txt:SetTextColor(0.36, 0.25, 0.15)
            end
        end
    end

    -- Left Page: PLAYERS Ledger
    local headingL = ns.CreateInkHeading(leftPage, "Players")
    headingL:SetPoint("TOPLEFT", leftPage, "TOPLEFT", 0, 0)

    local countText = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    countText:SetTextColor(0.42, 0.31, 0.21)
    countText:SetPoint("TOPRIGHT", leftPage, "TOPRIGHT", 0, -4)

    local ruleL = ns.CreateInkRule(leftPage, 404)
    ruleL:SetPoint("TOPLEFT", headingL, "BOTTOMLEFT", 0, -5)

    local searchBox = ns.CreateBookInput(leftPage, 402, 22, "Search name, zone, or note...")
    searchBox:SetPoint("TOPLEFT", ruleL, "BOTTOMLEFT", 0, -7)
    searchBox:HookScript("OnTextChanged", function()
        if leftPage.Refresh then leftPage:Refresh() end
    end)

    local sortDrop = ns.CreateBookDropdown(leftPage, 132, 20, "Sort: Recent", {
        { label = "Last Seen", value = "Recent" },
        { label = "Most Grouped", value = "Grouped" },
        { label = "Reputation", value = "Score" },
        { label = "Name", value = "Name" },
    }, function(val)
        sortMode = val
        leftPage:Refresh()
    end)
    sortDrop:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -6)

    local addTargetBtn = ns.CreateBookButton(leftPage, 130, 20, "+ Add Target", "parchment")
    addTargetBtn:SetPoint("LEFT", sortDrop, "RIGHT", 4, 0)

    local scanGroupBtn = ns.CreateBookButton(leftPage, 132, 20, "Scan Party/Raid", "parchment")
    scanGroupBtn:SetPoint("LEFT", addTargetBtn, "RIGHT", 4, 0)

    -- Always-Visible Add Player Bar (Name + Add; level/race/class auto-queried)
    local manualForm = CreateFrame("Frame", nil, leftPage)
    manualForm:SetSize(402, 34)
    manualForm:SetPoint("TOPLEFT", sortDrop, "BOTTOMLEFT", 0, -6)
    ns.StyleParchmentCard(manualForm, 0.98)

    local newNameBox = ns.CreateBookInput(manualForm, 318, 22, "Type player name to add & query...")
    newNameBox:SetPoint("TOPLEFT", manualForm, "TOPLEFT", 6, -6)

    local saveNewBtn = ns.CreateBookButton(manualForm, 66, 22, "+ Add", "crimson")
    saveNewBtn:SetPoint("LEFT", newNameBox, "RIGHT", 6, 0)

    local compLabel = ns.CreateInkText(leftPage, "GameFontDisableSmall")
    compLabel:SetTextColor(0.48, 0.37, 0.24)
    compLabel:SetPoint("TOPLEFT", manualForm, "BOTTOMLEFT", 0, -7)
    compLabel:SetText("RECENT COMPANIONS")

    local playerScroll, playerContent = ns.CreateScrollList(leftPage, 404, 386)
    playerScroll:SetPoint("TOPLEFT", compLabel, "BOTTOMLEFT", 0, -5)

    local function SubmitNewPlayer()
        local n = strtrim(newNameBox:GetText() or "")
        if n == "" then
            newNameBox:SetFocus()
            return
        end
        local z = ns.GetSafeZoneText()
        -- Leave level at 0 (Lv ?) until we meet this player in-game or confirm via guild/target/Lookup.
        ns.RecordPlayerByName(n, nil, 0, z, "Added to Almanac in " .. z, nil, nil)
        local live = ns.FindLiveProfileByName and ns.FindLiveProfileByName(n) or nil
        if live and ns.RememberProfile then
            ns.RememberProfile(n, live, "Live")
        end
        selectedPlayerKey = n
        newNameBox:SetText("")
        newNameBox:ClearFocus()
        leftPage:Refresh()
    end

    saveNewBtn:SetScript("OnClick", SubmitNewPlayer)
    newNameBox:SetScript("OnEnterPressed", SubmitNewPlayer)

    -- Right Page: Companion Dossier, Race Medallion, Rep +/- Score, Whisper, +1 Run, & Quick Stamps
    local medallion = ns.CreateRaceMedallion(rightPage, 42)
    medallion:SetPoint("TOPLEFT", rightPage, "TOPLEFT", -2, 2)
    medallion:SetUnknown()

    local detailHeader = ns.CreateInkText(rightPage, "GameFontNormal")
    detailHeader:SetTextColor(0.17, 0.11, 0.06)
    detailHeader:SetPoint("TOPLEFT", medallion, "TOPRIGHT", 6, -5)
    detailHeader:SetSize(174, 14)
    detailHeader:SetJustifyH("LEFT")

    local detailMeta = ns.CreateInkText(rightPage, "GameFontHighlightSmall")
    detailMeta:SetPoint("TOPLEFT", detailHeader, "BOTTOMLEFT", 0, -5)
    detailMeta:SetSize(166, 12)
    detailMeta:SetJustifyH("LEFT")

    local pendingForgetKey = nil

    local forgetBtn = ns.CreateBookButton(rightPage, 46, 20, "Forget", "soft")
    forgetBtn:SetPoint("TOPRIGHT", rightPage, "TOPRIGHT", 0, 0)

    local cancelForgetBtn = ns.CreateBookButton(rightPage, 48, 20, "Cancel", "parchment")
    cancelForgetBtn:SetPoint("TOPRIGHT", rightPage, "TOPRIGHT", 0, 0)
    cancelForgetBtn:Hide()

    local confirmForgetBtn = ns.CreateBookButton(rightPage, 96, 20, "Confirm Forget", "crimson")
    confirmForgetBtn:SetPoint("RIGHT", cancelForgetBtn, "LEFT", -4, 0)
    confirmForgetBtn:Hide()

    local standingDrop = ns.CreateBookDropdown(rightPage, 72, 20, "Ally", { "Ally", "Reliable", "Friend", "Caution" }, function(val)
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then return end
        entry.standing = val
        entry.hasBeenRated = true
        if ns.BroadcastPlayerRating then
            local latestNote = (entry.notes and entry.notes[1] and entry.notes[1].text) or ""
            ns.BroadcastPlayerRating(entry.name, entry.standing, entry.score or 0, latestNote)
        end
        leftPage:Refresh()
    end)
    standingDrop:SetPoint("RIGHT", forgetBtn, "LEFT", -4, 0)

    local lookupBtn = ns.CreateBookButton(rightPage, 50, 20, "Lookup", "parchment")
    lookupBtn:SetPoint("RIGHT", standingDrop, "LEFT", -4, 0)
    lookupBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Query Player Info", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Runs a silent server /who & guild/Almanac lookup to fill race, class, level, and zone.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    lookupBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    lookupBtn:SetScript("OnClick", function()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then return end
        if ns.ResolvePlayerProfile then
            ns.ResolvePlayerProfile(entry.name, true)
        end
        print("|cfff59e0bWanderer's Almanac:|r Looking up " .. tostring(entry.name) .. " via server /who & guild cache...")
        leftPage:Refresh()
    end)

    local function SyncForgetConfirm()
        local confirming = (pendingForgetKey ~= nil and selectedPlayerKey ~= nil and pendingForgetKey == selectedPlayerKey)
        if confirming then
            forgetBtn:Hide()
            standingDrop:Hide()
            lookupBtn:Hide()
            confirmForgetBtn:Show()
            cancelForgetBtn:Show()
        else
            confirmForgetBtn:Hide()
            cancelForgetBtn:Hide()
            forgetBtn:Show()
            standingDrop:Show()
            lookupBtn:Show()
        end
    end

    local addRunBtn = ns.CreateBookButton(rightPage, 54, 18, "+1 Run", "purple")
    addRunBtn:SetPoint("TOPRIGHT", forgetBtn, "BOTTOMRIGHT", 0, -4)

    local whisperBtn = ns.CreateBookButton(rightPage, 54, 18, "Whisper", "parchment")
    whisperBtn:SetPoint("RIGHT", addRunBtn, "LEFT", -4, 0)

    local scorePlusBtn = ns.CreateBookButton(rightPage, 18, 18, "+", "parchment")
    scorePlusBtn:SetPoint("RIGHT", whisperBtn, "LEFT", -6, 0)

    local scoreText = ns.CreateInkText(rightPage, "GameFontNormalSmall")
    scoreText:SetPoint("RIGHT", scorePlusBtn, "LEFT", -3, 0)
    scoreText:SetText("+0")

    local scoreMinusBtn = ns.CreateBookButton(rightPage, 18, 18, "-", "parchment")
    scoreMinusBtn:SetPoint("RIGHT", scoreText, "LEFT", -3, 0)

    local repLabel = ns.CreateInkText(rightPage, "GameFontDisableSmall")
    repLabel:SetTextColor(0.45, 0.34, 0.22)
    repLabel:SetPoint("RIGHT", scoreMinusBtn, "LEFT", -3, 0)
    repLabel:SetText("Rep:")

    local function ShowRepTooltip(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_TOP")
        GameTooltip:AddLine("Reputation Score", 0.96, 0.78, 0.35)
        GameTooltip:AddLine("Click + or - to rate how reliable this player was.", 1, 1, 1, true)
        GameTooltip:AddLine("Used when sorting your notebook by Reputation.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end
    for _, btn in ipairs({ scoreMinusBtn, scorePlusBtn }) do
        btn:SetScript("OnEnter", function(self) ShowRepTooltip(self) end)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end

    -- One-Click Quick-Rate Bar for Recent Groupmates (broadcasts silently to Guild)
    local rateBar = CreateFrame("Frame", nil, rightPage)
    rateBar:SetSize(402, 26)
    rateBar:SetPoint("TOPLEFT", medallion, "BOTTOMLEFT", 2, -8)
    ns.StyleParchmentCard(rateBar, 0.95)

    local rateLbl = ns.CreateInkText(rateBar, "GameFontDisableSmall")
    rateLbl:SetTextColor(0.45, 0.34, 0.22)
    rateLbl:SetPoint("LEFT", rateBar, "LEFT", 7, 0)
    rateLbl:SetText("Rate:")

    local qRelBtn = ns.CreateBookButton(rateBar, 84, 18, "Reliable +1", "forest")
    qRelBtn:SetPoint("LEFT", rateLbl, "RIGHT", 6, 0)
    local qFriBtn = ns.CreateBookButton(rateBar, 76, 18, "Friend +1", "purple")
    qFriBtn:SetPoint("LEFT", qRelBtn, "RIGHT", 4, 0)
    local qCauBtn = ns.CreateBookButton(rateBar, 82, 18, "Caution -1", "crimson")
    qCauBtn:SetPoint("LEFT", qFriBtn, "RIGHT", 4, 0)
    local syncGuildBtn = ns.CreateBookButton(rateBar, 86, 18, "Sync Guild", "parchment")
    syncGuildBtn:SetPoint("RIGHT", rateBar, "RIGHT", -6, 0)

    qRelBtn:SetScript("OnClick", function()
        if selectedPlayerKey and ns.RatePlayerQuick then
            ns.RatePlayerQuick(selectedPlayerKey, "Reliable", 1)
        end
    end)
    qFriBtn:SetScript("OnClick", function()
        if selectedPlayerKey and ns.RatePlayerQuick then
            ns.RatePlayerQuick(selectedPlayerKey, "Friend", 1)
        end
    end)
    qCauBtn:SetScript("OnClick", function()
        if selectedPlayerKey and ns.RatePlayerQuick then
            ns.RatePlayerQuick(selectedPlayerKey, "Caution", -1)
        end
    end)
    syncGuildBtn:SetScript("OnClick", function()
        if selectedPlayerKey and ns.QueryPeerRatings then
            ns.QueryPeerRatings(selectedPlayerKey)
            print("|cfff59e0bWanderer's Almanac:|r Requested Guild peer ratings for " .. tostring(selectedPlayerKey) .. ".")
        end
    end)

    -- Separate Guild Peer Ratings Panel (never overwrites your personal rating)
    local guildCard = CreateFrame("Frame", nil, rightPage)
    guildCard:SetSize(402, 56)
    guildCard:SetPoint("TOPLEFT", rateBar, "BOTTOMLEFT", 0, -6)
    ns.StyleParchmentCard(guildCard, 0.94)

    local guildHdr = ns.CreateInkText(guildCard, "GameFontNormalSmall")
    guildHdr:SetTextColor(0.45, 0.11, 0.09)
    guildHdr:SetPoint("TOPLEFT", guildCard, "TOPLEFT", 8, -5)
    guildHdr:SetText("GUILD RATINGS")

    local guildSummaryTxt = ns.CreateInkText(guildCard, "GameFontHighlightSmall")
    guildSummaryTxt:SetPoint("LEFT", guildHdr, "RIGHT", 8, 0)
    guildSummaryTxt:SetWidth(286)
    guildSummaryTxt:SetJustifyH("LEFT")

    local guildNotesTxt = ns.CreateInkText(guildCard, "GameFontDisableSmall")
    guildNotesTxt:SetTextColor(0.32, 0.22, 0.13)
    guildNotesTxt:SetPoint("TOPLEFT", guildHdr, "BOTTOMLEFT", 0, -4)
    guildNotesTxt:SetWidth(386)
    guildNotesTxt:SetJustifyH("LEFT")
    guildNotesTxt:SetNonSpaceWrap(true)

    local noteInput = ns.CreateBookInput(rightPage, 324, 22, "Inscribe a note about this player...")
    noteInput:SetPoint("TOPLEFT", guildCard, "BOTTOMLEFT", 0, -6)

    local addNoteBtn = ns.CreateBookButton(rightPage, 72, 22, "+ Add", "crimson")
    addNoteBtn:SetPoint("LEFT", noteInput, "RIGHT", 6, 0)

    -- Quick Note Stamp Buttons
    local tagAnchor = nil
    local tagRowTop = nil
    for idx, tagText in ipairs(QUICK_NOTE_TAGS) do
        local w = idx <= 3 and 128 or 132
        local tBtn = ns.CreateBookButton(rightPage, w, 18, "+ " .. tagText, "soft")
        if idx == 1 then
            tBtn:SetPoint("TOPLEFT", noteInput, "BOTTOMLEFT", 0, -6)
            tagRowTop = tBtn
            tagAnchor = tBtn
        elseif idx == 4 then
            tBtn:SetPoint("TOPLEFT", tagRowTop, "BOTTOMLEFT", 0, -3)
            tagAnchor = tBtn
        else
            tBtn:SetPoint("LEFT", tagAnchor, "RIGHT", 4, 0)
            tagAnchor = tBtn
        end
        tBtn:SetScript("OnClick", function()
            local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
            if not entry then return end
            table.insert(entry.notes, 1, {
                id = tostring(time()) .. "_" .. math.random(100, 999),
                text = tagText .. " (" .. (entry.lastZone or "Azeroth") .. ")",
                createdAt = date("%Y-%m-%d %H:%M"),
            })
            leftPage:Refresh()
        end)
    end

    local notesTitle = ns.CreateInkText(rightPage, "GameFontNormalSmall")
    notesTitle:SetTextColor(0.45, 0.11, 0.09)
    notesTitle:SetPoint("TOPLEFT", tagRowTop, "BOTTOMLEFT", 0, -28)
    notesTitle:SetText("FIELD NOTES & ENCOUNTERS")

    local noteScroll, noteContent = ns.CreateScrollList(rightPage, 404, 272)
    noteScroll:SetPoint("TOPLEFT", notesTitle, "BOTTOMLEFT", 0, -6)

    local playerRows = {}
    local noteRows = {}

    local function RefreshDetails()
        for _, r in ipairs(noteRows) do r:Hide() end
        if pendingForgetKey and pendingForgetKey ~= selectedPlayerKey then
            pendingForgetKey = nil
        end
        SyncForgetConfirm()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then
            medallion:SetUnknown()
            detailHeader:SetText("SELECT PLAYER")
            detailHeader:SetTextColor(0.17, 0.11, 0.06)
            detailMeta:SetText("Pick or add a player.")
            guildSummaryTxt:SetText("")
            guildNotesTxt:SetText("")
            scoreText:SetText("+0")
            return
        end

        local cached = ns.LookupProfile and ns.LookupProfile(entry.name) or nil
        if cached then
            if not entry.race and cached.race then entry.race = cached.race end
            if not entry.class and cached.class then entry.class = cached.class end
            if (not entry.level or entry.level <= 0) and cached.level and cached.level > 0 then
                entry.level = cached.level
            end
        end
        medallion:SetRace(entry.race, entry.sex)
        local rgb = (entry.class and ns.ClassInkColors and ns.ClassInkColors[entry.class]) or { 0.17, 0.11, 0.06 }
        detailHeader:SetTextColor(rgb[1], rgb[2], rgb[3])
        detailHeader:SetText(string.upper(entry.name))
        local raceLabel = (ns.RaceDisplayLabel and ns.RaceDisplayLabel(entry.race)) or ""
        local racePrefix = raceLabel ~= "" and (raceLabel .. " ") or ""
        local clsLabel = (entry.class and entry.class ~= "") and entry.class or "Unknown"
        local lvlLabel = (ns.FormatPlayerLevel and ns.FormatPlayerLevel(entry.level)) or ((entry.level and entry.level > 0) and ("Lv " .. entry.level) or "Lv ?")
        detailMeta:SetText(string.format("%s %s%s · %dx",
            lvlLabel, racePrefix, clsLabel, entry.timesGrouped or 1))
        standingDrop:SetText(entry.standing or "Ally")
        local sc = entry.score or 0
        scoreText:SetText((sc >= 0 and "+" or "") .. tostring(sc))

        local peer = ns.GetPeerRatingSummary and ns.GetPeerRatingSummary(entry.name) or { total = 0, notes = {} }
        if peer.total > 0 then
            local avgStr = (peer.avgScore >= 0 and "+" or "") .. tostring(peer.avgScore)
            guildSummaryTxt:SetText(string.format("|cff214a27%d Reliable|r · |cff56358e%d Friend|r · |cff991b1b%d Caution|r (avg %s)",
                peer.reliable, peer.friend, peer.caution, avgStr))
            local lines = {}
            for idx = 1, math.min(2, #peer.notes) do
                local pr = peer.notes[idx]
                local nTxt = (pr.note and pr.note ~= "") and (': "' .. pr.note .. '"') or ""
                table.insert(lines, string.format("%s [%s]%s", pr.rater or "Guildmate", pr.standing or "Ally", nTxt))
            end
            guildNotesTxt:SetText(table.concat(lines, "\n"))
        else
            guildSummaryTxt:SetText("|cff6b5035No guild ratings yet|r")
            guildNotesTxt:SetText("Click Sync Guild or rate this player to share silently with guildmates.")
        end

        local y = -2
        for idx, noteObj in ipairs(entry.notes or {}) do
            local nr = noteRows[idx]
            if not nr then
                nr = CreateFrame("Frame", nil, noteContent)
                nr:SetSize(374, 42)
                ns.StyleParchmentCard(nr, 0.90)

                nr.txt = ns.CreateInkText(nr, "GameFontHighlightSmall")
                nr.txt:SetPoint("TOPLEFT", nr, "TOPLEFT", 8, -6)
                nr.txt:SetSize(306, 22)
                nr.txt:SetJustifyH("LEFT")

                nr.dateTxt = ns.CreateInkText(nr, "GameFontDisableSmall")
                nr.dateTxt:SetTextColor(0.45, 0.34, 0.22)
                nr.dateTxt:SetPoint("BOTTOMLEFT", nr, "BOTTOMLEFT", 8, 5)

                nr.delBtn = ns.CreateBookButton(nr, 48, 18, "Remove", "soft")
                nr.delBtn:SetPoint("RIGHT", nr, "RIGHT", -6, 0)

                noteRows[idx] = nr
            end
            nr:SetPoint("TOPLEFT", noteContent, "TOPLEFT", 0, y)
            nr.txt:SetText("|cff741b18*|r " .. (noteObj.text or ""))
            nr.dateTxt:SetText(noteObj.createdAt or "")
            nr.delBtn:SetScript("OnClick", function()
                table.remove(entry.notes, idx)
                RefreshDetails()
            end)
            nr:Show()
            y = y - 47
        end
        noteContent:SetHeight(math.max(272, math.abs(y) + 10))
    end

    scorePlusBtn:SetScript("OnClick", function()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then return end
        entry.score = (entry.score or 0) + 1
        entry.hasBeenRated = true
        if ns.BroadcastPlayerRating then
            local latestNote = (entry.notes and entry.notes[1] and entry.notes[1].text) or ""
            ns.BroadcastPlayerRating(entry.name, entry.standing or "Ally", entry.score, latestNote)
        end
        RefreshDetails()
        leftPage:Refresh()
    end)

    scoreMinusBtn:SetScript("OnClick", function()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then return end
        entry.score = (entry.score or 0) - 1
        entry.hasBeenRated = true
        if ns.BroadcastPlayerRating then
            local latestNote = (entry.notes and entry.notes[1] and entry.notes[1].text) or ""
            ns.BroadcastPlayerRating(entry.name, entry.standing or "Ally", entry.score, latestNote)
        end
        RefreshDetails()
        leftPage:Refresh()
    end)

    whisperBtn:SetScript("OnClick", function()
        if selectedPlayerKey then ChatFrame_SendTell(selectedPlayerKey) end
    end)

    addRunBtn:SetScript("OnClick", function()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        if not entry then return end
        entry.timesGrouped = (entry.timesGrouped or 1) + 1
        entry.lastGroupedAt = date("%Y-%m-%d %H:%M")
        RefreshDetails()
        leftPage:Refresh()
    end)

    forgetBtn:SetScript("OnClick", function()
        if selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey] then
            pendingForgetKey = selectedPlayerKey
            SyncForgetConfirm()
        end
    end)

    cancelForgetBtn:SetScript("OnClick", function()
        pendingForgetKey = nil
        SyncForgetConfirm()
    end)

    confirmForgetBtn:SetScript("OnClick", function()
        if pendingForgetKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[pendingForgetKey] then
            WanderersAlmanacDB.journal[pendingForgetKey] = nil
            selectedPlayerKey = nil
        end
        pendingForgetKey = nil
        SyncForgetConfirm()
        leftPage:Refresh()
    end)

    addNoteBtn:SetScript("OnClick", function()
        local entry = selectedPlayerKey and WanderersAlmanacDB and WanderersAlmanacDB.journal and WanderersAlmanacDB.journal[selectedPlayerKey]
        local txt = strtrim(noteInput:GetText() or "")
        if not entry or txt == "" then return end
        table.insert(entry.notes, 1, {
            id = tostring(time()) .. "_" .. math.random(100, 999),
            text = txt,
            createdAt = date("%Y-%m-%d %H:%M"),
        })
        noteInput:SetText("")
        RefreshDetails()
    end)

    addTargetBtn:SetScript("OnClick", function()
        if UnitExists("target") and UnitIsPlayer("target") then
            ns.RecordGroupedUnit("target")
            local name, realm = UnitName("target")
            if name then
                selectedPlayerKey = (realm and realm ~= "") and (name .. "-" .. realm) or name
            end
            leftPage:Refresh()
        else
            print("|cfff59e0bWanderer's Almanac:|r Target a player to record them.")
        end
    end)

    scanGroupBtn:SetScript("OnClick", function()
        ns.ScanCurrentGroup()
        leftPage:Refresh()
    end)

    function leftPage:Refresh()
        SyncIndexTabs()
        for _, r in ipairs(playerRows) do r:Hide() end
        local query = string.lower(strtrim(searchBox:GetText() or ""))
        local sorted = {}
        local totalCount = 0
        local unratedCount = 0
        for _, entry in pairs(WanderersAlmanacDB and WanderersAlmanacDB.journal or {}) do
            totalCount = totalCount + 1
            local isUnrated = (entry.hasBeenRated == false)
            if isUnrated then unratedCount = unratedCount + 1 end
            local matchStand = (standingFilter == "All")
                or (standingFilter == "Unrated" and isUnrated)
                or ((entry.standing or "Ally") == standingFilter)
            local matchQuery = (query == "")
                or string.find(string.lower(entry.name or ""), query, 1, true)
                or string.find(string.lower(entry.lastZone or ""), query, 1, true)
            if matchStand and matchQuery then
                table.insert(sorted, entry)
            end
        end
        if indexBtns["Unrated"] then
            indexBtns["Unrated"].txt:SetText(unratedCount > 0 and ("Unrated " .. unratedCount) or "Unrated")
        end

        table.sort(sorted, function(a, b)
            if sortMode == "Grouped" then
                return (a.timesGrouped or 1) > (b.timesGrouped or 1)
            elseif sortMode == "Score" then
                return (a.score or 0) > (b.score or 0)
            elseif sortMode == "Name" then
                return (a.name or "") < (b.name or "")
            end
            return (a.lastGroupedAt or "") > (b.lastGroupedAt or "")
        end)

        countText:SetText(string.format("%d in the almanac", totalCount))
        local journal = WanderersAlmanacDB and WanderersAlmanacDB.journal
        if (not selectedPlayerKey or not (journal and journal[selectedPlayerKey])) and sorted[1] then
            selectedPlayerKey = sorted[1].name
        end

        local y = -2
        for i, entry in ipairs(sorted) do
            local row = playerRows[i]
            if not row then
                row = CreateFrame("Button", nil, playerContent)
                row:SetSize(374, 40)
                ns.StyleParchmentCard(row, 0.90)

                row.med = ns.CreateRaceMedallion(row, 30)
                row.med:SetPoint("LEFT", row, "LEFT", 5, 0)

                row.title = ns.CreateInkText(row, "GameFontNormalSmall")
                row.title:SetPoint("TOPLEFT", row.med, "TOPRIGHT", 6, -2)

                row.sub = ns.CreateInkText(row, "GameFontDisableSmall")
                row.sub:SetTextColor(0.45, 0.34, 0.22)
                row.sub:SetPoint("BOTTOMLEFT", row.med, "BOTTOMRIGHT", 6, 2)

                row.right = ns.CreateInkText(row, "GameFontDisableSmall")
                row.right:SetTextColor(0.42, 0.31, 0.21)
                row.right:SetPoint("RIGHT", row, "RIGHT", -8, 0)
                row.right:SetJustifyH("RIGHT")

                playerRows[i] = row
            end
            row:SetPoint("TOPLEFT", playerContent, "TOPLEFT", 0, y)
            local isSel = (entry.name == selectedPlayerKey)
            row:SetBackdropColor(isSel and 0.87 or 0.96, isSel and 0.79 or 0.92, isSel and 0.62 or 0.82, 0.96)
            local rowProf = (not entry.race or not entry.class or not entry.level or entry.level <= 0) and ns.LookupProfile and ns.LookupProfile(entry.name) or nil
            if rowProf then
                if not entry.race and rowProf.race then entry.race = rowProf.race end
                if not entry.class and rowProf.class then entry.class = rowProf.class end
                if (not entry.level or entry.level <= 0) and rowProf.level and rowProf.level > 0 then
                    entry.level = rowProf.level
                end
            end
            row.med:SetRace(entry.race, entry.sex)
            local sc = entry.score or 0
            local scStr = (sc >= 0 and "+" or "") .. tostring(sc)
            row.title:SetText(ns.FormatInkClassName(entry.name, entry.class))
            row.sub:SetText(string.format("%s · %dx", entry.lastZone or "Azeroth", entry.timesGrouped or 1))
            local peerSum = ns.GetPeerRatingSummary and ns.GetPeerRatingSummary(entry.name) or { total = 0 }
            local topTag = (entry.hasBeenRated == false)
                and "|cff9a4e00Unrated|r"
                or string.format("%s (%s)", entry.standing or "Ally", scStr)
            local botTag = peerSum.total > 0
                and string.format("%d notes · Guild %d", #(entry.notes or {}), peerSum.total)
                or string.format("%d notes", #(entry.notes or {}))
            row.right:SetText(topTag .. "\n" .. botTag)
            row:SetScript("OnClick", function()
                pendingForgetKey = nil
                selectedPlayerKey = entry.name
                if (not entry.race or not entry.class or not entry.level or entry.level <= 0) and ns.ResolvePlayerProfile then
                    ns.ResolvePlayerProfile(entry.name, false)
                end
                if ns.QueryPeerRatings then
                    ns.QueryPeerRatings(entry.name)
                end
                leftPage:Refresh()
            end)
            row:Show()
            y = y - 45
        end
        playerContent:SetHeight(math.max(386, math.abs(y) + 10))
        RefreshDetails()
    end
end
