-- Wanderer's Almanac Core.lua (World of Warcraft 3.3.5a / Interface 30300)
local addonName, ns = ...
ns.Version = "1.6.1"
ns.DungeonListings = ns.DungeonListings or {}
ns.WorldListings = ns.WorldListings or {}

ns.ZoneToMapFile = {
    ["Elwynn Forest"] = "Elwynn",
    ["Westfall"] = "Westfall",
    ["Duskwood"] = "Duskwood",
    ["Redridge Mountains"] = "Redridge",
    ["Stranglethorn Vale"] = "Stranglethorn",
    ["Loch Modan"] = "LochModan",
    ["Dun Morogh"] = "DunMorogh",
    ["Wetlands"] = "Wetlands",
    ["Arathi Highlands"] = "Arathi",
    ["Hillsbrad Foothills"] = "Hillsbrad",
    ["Alterac Mountains"] = "Alterac",
    ["The Hinterlands"] = "Hinterlands",
    ["Tirisfal Glades"] = "Tirisfal",
    ["Silverpine Forest"] = "Silverpine",
    ["Western Plaguelands"] = "WesternPlaguelands",
    ["Eastern Plaguelands"] = "EasternPlaguelands",
    ["Searing Gorge"] = "SearingGorge",
    ["Burning Steppes"] = "BurningSteppes",
    ["Badlands"] = "Badlands",
    ["Swamp of Sorrows"] = "SwampOfSorrows",
    ["Blasted Lands"] = "BlastedLands",
    ["Deadwind Pass"] = "DeadwindPass",
    ["Stormwind City"] = "Stormwind",
    ["Ironforge"] = "Ironforge",
    ["Undercity"] = "Undercity",
    ["Durotar"] = "Durotar",
    ["Mulgore"] = "Mulgore",
    ["The Barrens"] = "Barrens",
    ["Darkshore"] = "Darkshore",
    ["Teldrassil"] = "Teldrassil",
    ["Ashenvale"] = "Ashenvale",
    ["Stonetalon Mountains"] = "Stonetalon",
    ["Desolace"] = "Desolace",
    ["Dustwallow Marsh"] = "Dustwallow",
    ["Thousand Needles"] = "ThousandNeedles",
    ["Feralas"] = "Feralas",
    ["Felwood"] = "Felwood",
    ["Azshara"] = "Azshara",
    ["Tanaris"] = "Tanaris",
    ["Un'Goro Crater"] = "UngoroCrater",
    ["Silithus"] = "Silithus",
    ["Winterspring"] = "Winterspring",
    ["Moonglade"] = "Moonglade",
    ["Orgrimmar"] = "Orgrimmar",
    ["Thunder Bluff"] = "ThunderBluff",
    ["Darnassus"] = "Darnassus",
    ["Borean Tundra"] = "BoreanTundra",
    ["Howling Fjord"] = "HowlingFjord",
    ["Dragonblight"] = "Dragonblight",
    ["Grizzly Hills"] = "GrizzlyHills",
    ["Zul'Drak"] = "ZulDrak",
    ["Sholazar Basin"] = "SholazarBasin",
    ["The Storm Peaks"] = "TheStormPeaks",
    ["Icecrown"] = "IcecrownGlacier",
    ["Crystalsong Forest"] = "CrystalsongForest",
    ["Dalaran"] = "Dalaran",
    ["Wintergrasp"] = "LakeWintergrasp",
    ["Eastern Kingdoms"] = "Azeroth",
    ["Kalimdor"] = "Kalimdor",
    ["Northrend"] = "Northrend",
}

local PARCHMENT_CLASS_HEX = {
    WARRIOR     = "ff5e3a1e",
    PALADIN     = "ff9d174d",
    HUNTER      = "ff275d1f",
    ROGUE       = "ff8a5d00",
    PRIEST      = "ff334155",
    DEATHKNIGHT = "ff8b1428",
    SHAMAN      = "ff0b4f8c",
    MAGE        = "ff1e40af",
    WARLOCK     = "ff5b21b6",
    DRUID       = "ff9a3412",
}

ns.ClassInkColors = {
    WARRIOR     = { 0.37, 0.23, 0.12 },
    PALADIN     = { 0.62, 0.09, 0.30 },
    HUNTER      = { 0.15, 0.36, 0.12 },
    ROGUE       = { 0.54, 0.36, 0.00 },
    PRIEST      = { 0.20, 0.25, 0.33 },
    DEATHKNIGHT = { 0.55, 0.08, 0.16 },
    SHAMAN      = { 0.04, 0.31, 0.55 },
    MAGE        = { 0.12, 0.25, 0.69 },
    WARLOCK     = { 0.36, 0.13, 0.71 },
    DRUID       = { 0.60, 0.20, 0.07 },
}

function ns.FormatInkClassName(name, englishClass)
    local hex = PARCHMENT_CLASS_HEX[englishClass or "WARRIOR"] or "ff2b1a0e"
    return "|c" .. hex .. (name or "Unknown") .. "|r"
end

ns.RaceDisplayNames = {
    Human    = "Human",
    Dwarf    = "Dwarf",
    NightElf = "Night Elf",
    Gnome    = "Gnome",
    Draenei  = "Draenei",
    Orc      = "Orc",
    Scourge  = "Undead",
    Undead   = "Undead",
    Tauren   = "Tauren",
    Troll    = "Troll",
    BloodElf = "Blood Elf",
}

local RACE_ICON_TOKEN = {
    human    = "Human",
    dwarf    = "Dwarf",
    nightelf = "NightElf",
    gnome    = "Gnome",
    draenei  = "Draenei",
    orc      = "Orc",
    scourge  = "Undead",
    undead   = "Undead",
    tauren   = "Tauren",
    troll    = "Troll",
    bloodelf = "BloodElf",
}

-- Accepts "Night Elf", "NightElf", "nightelf", "Scourge" or "Undead" and
-- returns the token that matches Textures\\Race<token>.tga.  Returns nil when
-- the race is genuinely unknown, so callers can show a "not yet known" state
-- instead of pretending every stranger is a Human.
function ns.NormalizeRaceToken(engRace)
    local key = string.lower(string.gsub(tostring(engRace or ""), "[%s_%-]", ""))
    return RACE_ICON_TOKEN[key]
end

function ns.RaceDisplayLabel(engRace)
    local token = ns.NormalizeRaceToken(engRace)
    if not token then return tostring(engRace or "") end
    return ns.RaceDisplayNames[token] or token
end

-- Returns Wanderer's Almanac custom circular race medallion TGA texture,
-- or nil when the player's race is genuinely unknown (so UI can show ? instead of Human).
function ns.GetRaceIconTexture(engRace)
    local token = ns.NormalizeRaceToken(engRace)
    if not token then return nil end
    return "Interface\\AddOns\\WanderersAlmanac\\Textures\\Race" .. token
end

function ns.GetCurrentMapLocation()
    if not (WorldMapFrame and WorldMapFrame:IsShown()) then
        SetMapToCurrentZone()
    end
    local mapFile = GetMapInfo()
    local floorLevel = GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
    local px, py = GetPlayerMapPosition("player")
    if not px or (px == 0 and py == 0) then
        px, py = 0.50, 0.48
    end
    return mapFile or "World", floorLevel or 0, px, py
end

function ns.GetCurrentCompanionNames()
    local names = {}
    local numRaid = GetNumRaidMembers()
    if numRaid and numRaid > 0 then
        for i = 1, numRaid do
            local unit = "raid" .. i
            if not UnitIsUnit(unit, "player") then
                local n = UnitName(unit)
                if n then table.insert(names, n) end
            end
        end
    else
        local numParty = GetNumPartyMembers()
        if numParty and numParty > 0 then
            for i = 1, numParty do
                local n = UnitName("party" .. i)
                if n then table.insert(names, n) end
            end
        end
    end
    return table.concat(names, ", ")
end

function ns.GetSafeZoneText()
    local z = GetRealZoneText and GetRealZoneText() or ""
    if z == "" and GetZoneText then z = GetZoneText() or "" end
    if z == "" then z = "Azeroth" end
    return z
end

-- ========== Player Profile Lookup (level / race / class) ==========
-- The 3.3.5a client has no API to inspect an arbitrary name.  It can read a
-- live unit (target / focus / party / raid), the guild roster (class + level,
-- online or offline), or a cached prior sighting.  Race only ever comes from
-- a live unit or from that player's own client (see the silent Q/P handshake
-- in Comm.lua), because the stock API/private-server protocol never exposes
-- race for an arbitrary name.  These helpers combine every source available
-- and never overwrite a known value with a guess.
ns.ProfileCache = ns.ProfileCache or {}
ns.GuildRosterCache = ns.GuildRosterCache or {}
ns.GuildRosterLoaded = false

function ns.ShortPlayerName(name)
    local s = strtrim(tostring(name or ""))
    if s == "" then return "" end
    return (string.match(s, "^[^%-]+")) or s
end

function ns.FormatPlayerLevel(level)
    level = tonumber(level) or 0
    if level <= 0 then return "Lv ?" end
    return "Lv " .. tostring(level)
end

function ns.FindJournalEntry(name)
    local db = WanderersAlmanacDB and WanderersAlmanacDB.journal
    if not db then return nil, nil end
    if name and db[name] then return db[name], name end
    local short = ns.ShortPlayerName(name)
    if short == "" then return nil, nil end
    local want = string.lower(short)
    for key, entry in pairs(db) do
        if string.lower(ns.ShortPlayerName(key)) == want then
            return entry, key
        end
    end
    return nil, nil
end

local function UnitProfile(unit)
    if not unit or not UnitExists(unit) or not UnitIsPlayer(unit) then return nil end
    local name = UnitName(unit)
    if not name or name == UNKNOWNOBJECT then return nil end
    local _, englishClass = UnitClass(unit)
    local _, englishRace = UnitRace(unit)
    local profile = {
        name = ns.ShortPlayerName(name),
        class = englishClass,
        race = englishRace,
        level = UnitLevel(unit) or 0,
        sex = UnitSex(unit) or 0,
    }
    if GetPlayerInfoByGUID then
        local guid = UnitGUID(unit)
        if guid then
            local _, guidClass, _, guidRace, guidSex = GetPlayerInfoByGUID(guid)
            profile.class = profile.class or guidClass
            profile.race = profile.race or guidRace
            if (not profile.sex or profile.sex <= 0) and guidSex then profile.sex = guidSex end
        end
    end
    if not profile.race and not profile.class and (not profile.level or profile.level <= 0) then
        return nil
    end
    return profile
end
ns.UnitProfile = UnitProfile

-- Look in the live unit frames first; this is the only fully reliable source.
function ns.FindLiveProfileByName(name)
    local want = string.lower(ns.ShortPlayerName(name))
    if want == "" then return nil end
    local units = { "target", "focus", "mouseover" }
    for i = 1, 4 do units[#units + 1] = "party" .. i end
    for i = 1, 40 do units[#units + 1] = "raid" .. i end
    for _, unit in ipairs(units) do
        if UnitExists(unit) and UnitIsPlayer(unit) then
            local n = UnitName(unit)
            if n and string.lower(ns.ShortPlayerName(n)) == want then
                return UnitProfile(unit)
            end
        end
    end
    return nil
end

function ns.RefreshGuildRosterCache()
    ns.GuildRosterCache = {}
    ns.GuildRosterLoaded = false
    if not IsInGuild() or not GetNumGuildMembers or not GetGuildRosterInfo then return end
    local total = GetNumGuildMembers() or 0
    for i = 1, total do
        local name, _, _, level, _, zone, _, _, online, _, classFile = GetGuildRosterInfo(i)
        if name and name ~= "" then
            local short = ns.ShortPlayerName(name)
            ns.GuildRosterCache[string.lower(short)] = {
                name = short,
                class = classFile,
                level = level,
                zone = zone,
                online = online,
            }
        end
    end
    ns.GuildRosterLoaded = (total > 0)
    if ns.RefreshActiveTab then ns.RefreshActiveTab() end
end

function ns.RequestGuildRoster()
    if ns.GuildRosterRequested then return false end
    if not IsInGuild() or not GuildRoster then return false end
    ns.GuildRosterRequested = true
    GuildRoster()
    return true
end

local function AbsorbProfile(merged, src)
    if type(src) ~= "table" then return end
    if src.race and src.race ~= "" then merged.race = src.race end
    if src.class and src.class ~= "" then merged.class = src.class end
    local lvl = tonumber(src.level)
    if lvl and lvl > 0 then merged.level = lvl end
    local sex = tonumber(src.sex)
    if sex and sex > 0 then merged.sex = sex end
    if src.zone and src.zone ~= "" then merged.zone = src.zone end
    if src.online ~= nil then merged.online = src.online end
end

function ns.LookupProfile(name)
    local short = ns.ShortPlayerName(name)
    local key = string.lower(short)
    if key == "" then return nil end

    -- Lazily fetch the roster the first time a lookup actually needs it; this
    -- keeps login quiet while still filling offline guildmates in on demand.
    if not ns.GuildRosterLoaded and IsInGuild() then ns.RequestGuildRoster() end

    local merged = { name = short }
    AbsorbProfile(merged, ns.GuildRosterCache[key])
    AbsorbProfile(merged, ns.FindJournalEntry(short))
    AbsorbProfile(merged, ns.ProfileCache[key])
    AbsorbProfile(merged, ns.FindLiveProfileByName(short))

    if not (merged.race or merged.class or merged.level) then return nil end
    return merged
end

-- Store whatever was learned and push it onto an existing journal entry.  A
-- pending UI (e.g. the Players tab) is refreshed once per batch.
function ns.RememberProfile(name, profile, source)
    if not name or name == "" or type(profile) ~= "table" then return false end
    local short = ns.ShortPlayerName(name)
    local key = string.lower(short)
    if key == "" then return false end

    local stored = ns.ProfileCache[key] or {}
    stored.name = stored.name or short
    if profile.name then stored.name = profile.name end
    local normRace = ns.NormalizeRaceToken and ns.NormalizeRaceToken(profile.race)
    if normRace then stored.race = normRace end
    if profile.class and profile.class ~= "" then stored.class = string.upper(profile.class) end
    if tonumber(profile.level) and tonumber(profile.level) > 0 then
        stored.level = tonumber(profile.level)
    end
    if tonumber(profile.sex) and tonumber(profile.sex) > 0 then
        stored.sex = tonumber(profile.sex)
    end
    if profile.zone and profile.zone ~= "" then stored.zone = profile.zone end
    stored.updatedAt = time()
    stored.source = source or profile.source or "Lookup"
    ns.ProfileCache[key] = stored

    local entry = ns.FindJournalEntry(short)
    local changed = false
    if entry then
        if stored.race and entry.race ~= stored.race then entry.race = stored.race; changed = true end
        if stored.class and entry.class ~= stored.class then entry.class = stored.class; changed = true end
        if stored.level and (entry.level or 0) ~= stored.level then entry.level = stored.level; changed = true end
        if stored.sex and entry.sex ~= stored.sex then entry.sex = stored.sex; changed = true end
        if stored.zone and stored.zone ~= "" and (not entry.lastZone or entry.lastZone == "" or entry.lastZone == "Azeroth") then
            entry.lastZone = stored.zone
            changed = true
        end
    end
    if (changed or (ns.MainFrame and ns.MainFrame:IsShown())) and ns.RefreshActiveTab then ns.RefreshActiveTab() end
    return true
end

-- ========== Silent Private-Server /who Lookup (Level / Race / Class / Zone) ==========
-- In WoW 3.3.5a (Interface 30300), SendWho() + GetWhoInfo() returns all 7 fields
-- directly from the server for ANY online player on the realm:
--   name, guild, level, race, class, zone, classFileName
-- We suppress the Who window popup cleanly while our silent query is in flight
-- and throttle to 5.5s to stay friendly with private-server /who rate limits.
local LOCALIZED_CLASS_FALLBACK = {
    warrior = "WARRIOR", paladin = "PALADIN", hunter = "HUNTER", rogue = "ROGUE",
    priest = "PRIEST", deathknight = "DEATHKNIGHT", shaman = "SHAMAN",
    mage = "MAGE", warlock = "WARLOCK", druid = "DRUID",
}

local function NormalizeClassToken(cls)
    if not cls or cls == "" then return nil end
    local key = string.lower(string.gsub(tostring(cls), "[%s_%-]", ""))
    return LOCALIZED_CLASS_FALLBACK[key] or string.upper(tostring(cls))
end

local WHO_COOLDOWN = 5.5
local WHO_TIMEOUT = 4.0
local whoQueue = {}
local whoQueuedSet = {}
local whoLastSentAt = 0
local whoActiveTarget = nil
local whoActiveStartedAt = 0
local whoSuppressedFriends = false
local whoLastQueriedNameAt = {}
local whoFrame = CreateFrame("Frame")
whoFrame:Hide()

local function RestoreFriendsWhoFrame()
    if whoSuppressedFriends then
        whoSuppressedFriends = false
        if FriendsFrame and FriendsFrame.RegisterEvent then
            FriendsFrame:RegisterEvent("WHO_LIST_UPDATE")
        end
        if SetWhoToUI then SetWhoToUI(0) end
    end
end

local function PumpWhoQueue()
    if whoActiveTarget then
        if (GetTime() - whoActiveStartedAt) >= WHO_TIMEOUT then
            whoActiveTarget = nil
            RestoreFriendsWhoFrame()
        else
            return
        end
    end
    if #whoQueue == 0 then
        whoFrame:Hide()
        return
    end
    local now = GetTime()
    if (now - whoLastSentAt) < WHO_COOLDOWN then return end
    if not SendWho then
        wipe(whoQueue)
        wipe(whoQueuedSet)
        whoFrame:Hide()
        return
    end

    local nextName = table.remove(whoQueue, 1)
    whoQueuedSet[string.lower(nextName)] = nil
    whoActiveTarget = nextName
    whoActiveStartedAt = now
    whoLastSentAt = now
    whoLastQueriedNameAt[string.lower(nextName)] = now

    if FriendsFrame and not FriendsFrame:IsShown() then
        FriendsFrame:UnregisterEvent("WHO_LIST_UPDATE")
        whoSuppressedFriends = true
    end
    if SetWhoToUI then SetWhoToUI(1) end
    SendWho('n-"' .. nextName .. '"')
end

whoFrame:RegisterEvent("WHO_LIST_UPDATE")
whoFrame:SetScript("OnEvent", function()
    if not whoActiveTarget then return end
    local targetLower = string.lower(whoActiveTarget)
    local numWho = (GetNumWhoResults and GetNumWhoResults()) or 0
    for i = 1, numWho do
        local wName, _, wLevel, wRace, wClass, wZone, wClassFile = GetWhoInfo(i)
        if wName and wName ~= "" then
            local shortW = ns.ShortPlayerName(wName)
            local isMatch = (string.lower(shortW) == targetLower)
            if isMatch or ns.FindJournalEntry(shortW) then
                ns.RememberProfile(shortW, {
                    name = shortW,
                    race = wRace,
                    class = NormalizeClassToken(wClassFile or wClass),
                    level = tonumber(wLevel) or 0,
                    zone = wZone,
                }, "Who")
            end
            if isMatch then break end
        end
    end
    whoActiveTarget = nil
    RestoreFriendsWhoFrame()
    if #whoQueue == 0 then whoFrame:Hide() end
end)

local whoAcc = 0
whoFrame:SetScript("OnUpdate", function(self, elapsed)
    whoAcc = whoAcc + elapsed
    if whoAcc < 0.25 then return end
    whoAcc = 0
    PumpWhoQueue()
end)

function ns.QueueWhoLookup(name, forceNow)
    local short = ns.ShortPlayerName(name)
    if short == "" then return false end
    local key = string.lower(short)
    local now = GetTime()
    if not forceNow and whoLastQueriedNameAt[key] and (now - whoLastQueriedNameAt[key]) < 45 then
        return false
    end
    if whoQueuedSet[key] or (whoActiveTarget and string.lower(whoActiveTarget) == key) then
        return false
    end
    if #whoQueue >= 12 then return false end
    whoQueuedSet[key] = true
    table.insert(whoQueue, short)
    whoFrame:Show()
    PumpWhoQueue()
    return true
end

-- Unified resolver: Live Units -> Cache/Guild Roster -> Silent Addon Q/P -> Silent Server /who
function ns.ResolvePlayerProfile(name, forceQuery)
    local short = ns.ShortPlayerName(name)
    if short == "" then return nil end

    local live = ns.FindLiveProfileByName and ns.FindLiveProfileByName(short) or nil
    if live then
        ns.RememberProfile(short, live, "Live")
        return live
    end

    local known = ns.LookupProfile and ns.LookupProfile(short) or nil
    if known and (known.race or known.class or known.level) then
        ns.RememberProfile(short, known, "Lookup")
    end

    local missingData = (not known)
        or (not ns.NormalizeRaceToken(known.race))
        or (not known.class or known.class == "")
        or ((tonumber(known.level) or 0) <= 0)

    if forceQuery or missingData then
        if ns.QueryPlayerProfile then ns.QueryPlayerProfile(short, true) end
        ns.QueueWhoLookup(short, forceQuery)
    end
    return known
end

-- ========== LFG Listing Helpers ==========

function ns.FormatTimeElapsed(listedAt)
    if not listedAt then return "<1m" end
    local elapsed = math.max(0, time() - listedAt)
    if elapsed < 60 then return "<1m" end
    if elapsed < 3600 then
        return string.format("%dm", math.floor(elapsed / 60))
    end
    return string.format("%dh %dm", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60))
end

function ns.FormatRoleIcons(rolesText)
    if not rolesText or rolesText == "" or rolesText == "Any" then
        return "|cff6b5a42Any|r"
    end
    local parts = {}
    local lower = string.lower(rolesText)
    if string.find(lower, "tank", 1, true) then
        table.insert(parts, "|cff214a27[T]|r")
    end
    if string.find(lower, "heal", 1, true) then
        table.insert(parts, "|cff0b4f8c[H]|r")
    end
    if string.find(lower, "dps", 1, true) then
        table.insert(parts, "|cff741b18[D]|r")
    end
    if #parts == 0 then return "|cff6b5a42" .. rolesText .. "|r" end
    return table.concat(parts, " ")
end

function ns.ListingNeedsRole(rolesText, roleName)
    if not roleName or roleName == "All" then return true end
    if not rolesText or rolesText == "" or string.lower(rolesText) == "any" then return true end
    return string.find(string.lower(rolesText), string.lower(roleName), 1, true) ~= nil
end

-- Accurate 3.3.5a talent-aware role detection (with per-character manual override)
function ns.DetectPlayerRole()
    local _, engClass = UnitClass("player")
    if engClass == "ROGUE" or engClass == "HUNTER" or engClass == "MAGE" or engClass == "WARLOCK" then
        return "DPS"
    end

    local bestTab, bestPts = 0, 0
    if GetTalentTabInfo then
        for tab = 1, 3 do
            local _, _, pts = GetTalentTabInfo(tab)
            if pts and pts > bestPts then
                bestPts = pts
                bestTab = tab
            end
        end
    end

    if bestPts > 0 then
        if engClass == "WARRIOR" then
            return (bestTab == 3) and "Tank" or "DPS"
        elseif engClass == "PALADIN" then
            if bestTab == 1 then return "Healer"
            elseif bestTab == 2 then return "Tank"
            else return "DPS" end
        elseif engClass == "PRIEST" then
            return (bestTab == 3) and "DPS" or "Healer"
        elseif engClass == "SHAMAN" then
            return (bestTab == 3) and "Healer" or "DPS"
        elseif engClass == "DRUID" then
            if bestTab == 3 then return "Healer"
            elseif bestTab == 2 then
                local form = GetShapeshiftForm and GetShapeshiftForm() or 0
                return (form == 1) and "Tank" or "DPS"
            else return "DPS" end
        elseif engClass == "DEATHKNIGHT" then
            local form = GetShapeshiftForm and GetShapeshiftForm() or 0
            return (form == 2) and "Tank" or "DPS"
        end
    end

    -- Low-level fallback before talents are spent
    if engClass == "WARRIOR" or engClass == "PALADIN" or engClass == "DEATHKNIGHT" then
        return "Tank"
    elseif engClass == "PRIEST" then
        return "Healer"
    end
    return "DPS"
end

function ns.GetPlayerPrimaryRole()
    if WanderersAlmanacCharDB and WanderersAlmanacCharDB.myRole and WanderersAlmanacCharDB.myRole ~= "Auto" then
        return WanderersAlmanacCharDB.myRole
    end
    return ns.DetectPlayerRole()
end

function ns.CyclePlayerRole()
    if not WanderersAlmanacCharDB then return ns.GetPlayerPrimaryRole() end
    local cur = WanderersAlmanacCharDB.myRole or "Auto"
    local order = { "Auto", "Tank", "Healer", "DPS" }
    local nextRole = "Auto"
    for idx, r in ipairs(order) do
        if r == cur then
            nextRole = order[(idx % #order) + 1]
            break
        end
    end
    WanderersAlmanacCharDB.myRole = nextRole
    return ns.GetPlayerPrimaryRole(), nextRole
end

ns.QuickReplyTemplates = {
    { label = "I can tank",        text = "Hey! I can tank if you still need one." },
    { label = "I can heal",        text = "Hey! I can heal if you still need one." },
    { label = "I can DPS",         text = "Hey! I can DPS if you still need one." },
    { label = "What's the plan?",  text = "Hey! What's the route / plan for this?" },
    { label = "Have you started?", text = "Hey! Have you started already or still forming?" },
    { label = "Invite please",     text = "Hey! Invite when ready - I'm nearby and ready." },
}

function ns.OpenQuickReplyMenu(anchorFrame, targetName)
    if not targetName or targetName == "" then return end
    local items = {}
    for _, t in ipairs(ns.QuickReplyTemplates) do
        table.insert(items, { label = t.label, value = t.text })
    end
    ns.OpenBookMenu(anchorFrame, items, function(msg)
        if msg and msg ~= "" then
            SendChatMessage(msg, "WHISPER", nil, targetName)
            print("|cfff59e0bWanderer's Almanac:|r Quick reply sent to " .. targetName)
        end
    end, 172)
end

local function EnsureInitialScrapbookEntry()
    if not WanderersAlmanacCharDB or not WanderersAlmanacCharDB.scrapbook then return end
    local curZone = ns.GetSafeZoneText()
    local curMap, curFloor, curX, curY = ns.GetCurrentMapLocation()
    if #WanderersAlmanacCharDB.scrapbook == 0 then
        table.insert(WanderersAlmanacCharDB.scrapbook, {
            id = "init_" .. tostring(time()),
            title = "Opened Wanderer's Almanac",
            category = "Level Milestone",
            zone = curZone,
            mapFile = ns.ZoneToMapFile[curZone] or curMap,
            floorLevel = curFloor,
            mapX = curX,
            mapY = curY,
            companions = "",
            highlightText = "Began chronicling adventures at level " .. tostring(UnitLevel("player") or 1) .. " in " .. curZone .. ".",
            dateLabel = date("%Y-%m-%d %H:%M"),
            pinned = true,
        })
    else
        for _, entry in ipairs(WanderersAlmanacCharDB.scrapbook) do
            if not entry.zone or entry.zone == "" then
                entry.zone = curZone
                entry.mapFile = ns.ZoneToMapFile[curZone] or curMap
                if entry.highlightText and string.find(entry.highlightText, " in %.", 1, false) then
                    entry.highlightText = string.gsub(entry.highlightText, " in %.", " in " .. curZone .. ".")
                end
            end
        end
    end
end

local function EnsureDB()
    WanderersAlmanacDB = WanderersAlmanacDB or {}
    WanderersAlmanacDB.journal = WanderersAlmanacDB.journal or {}
    WanderersAlmanacDB.peerRatings = WanderersAlmanacDB.peerRatings or {}
    WanderersAlmanacDB.settings = WanderersAlmanacDB.settings or {
        autoLogParty = true,
        autoLogMilestones = true,
        minimapAngle = 215,
        uiScale = 0.75,
    }
    WanderersAlmanacDB.settings.uiScale = WanderersAlmanacDB.settings.uiScale or 0.75
    WanderersAlmanacDB.settings.hardcore = WanderersAlmanacDB.settings.hardcore or {}
    local hc = WanderersAlmanacDB.settings.hardcore
    if hc.shareRatings == nil then hc.shareRatings = true end
    if hc.eliteScanner == nil then hc.eliteScanner = true end
    if hc.closeCallLog == nil then hc.closeCallLog = true end
    if hc.alertSound == nil then hc.alertSound = true end
    if hc.tooltipTrust == nil then hc.tooltipTrust = true end

    WanderersAlmanacCharDB = WanderersAlmanacCharDB or {}
    WanderersAlmanacCharDB.scrapbook = WanderersAlmanacCharDB.scrapbook or {}
    WanderersAlmanacCharDB.lastPost = WanderersAlmanacCharDB.lastPost or {}
    WanderersAlmanacCharDB.ownListings = WanderersAlmanacCharDB.ownListings or { dungeons = {}, world = {} }
    WanderersAlmanacCharDB.interests = WanderersAlmanacCharDB.interests or {}
    WanderersAlmanacCharDB.hcStats = WanderersAlmanacCharDB.hcStats or {
        closestCallPct = nil,
        safeClears = 0,
        selfFound = false,
    }
end

-- ========== Hardcore Safety Engine: Dungeon Brackets, Readiness & Guild Peer Ratings ==========
ns.DUNGEON_HC_LEVELS = {
    -- Classic Dungeons (Lv 15-60)
    ["Ragefire Chasm"]               = { minSafe = 15, maxSafe = 18, boss = 16 },
    ["Wailing Caverns"]              = { minSafe = 19, maxSafe = 23, boss = 22 },
    ["The Deadmines"]                = { minSafe = 19, maxSafe = 23, boss = 21 },
    ["Shadowfang Keep"]              = { minSafe = 23, maxSafe = 27, boss = 26 },
    ["Blackfathom Deeps"]            = { minSafe = 24, maxSafe = 28, boss = 27 },
    ["The Stockade"]                 = { minSafe = 25, maxSafe = 29, boss = 28 },
    ["Gnomeregan"]                   = { minSafe = 30, maxSafe = 34, boss = 34 },
    ["Razorfen Kraul"]               = { minSafe = 30, maxSafe = 34, boss = 33 },
    ["Scarlet Monastery: Graveyard"] = { minSafe = 31, maxSafe = 35, boss = 34 },
    ["Scarlet Monastery: Library"]   = { minSafe = 34, maxSafe = 38, boss = 37 },
    ["Scarlet Monastery: Armory"]    = { minSafe = 37, maxSafe = 41, boss = 40 },
    ["Scarlet Monastery: Cathedral"] = { minSafe = 39, maxSafe = 43, boss = 42 },
    ["Scarlet Monastery"]            = { minSafe = 33, maxSafe = 42, boss = 42 },
    ["Razorfen Downs"]               = { minSafe = 38, maxSafe = 42, boss = 41 },
    ["Uldaman"]                      = { minSafe = 42, maxSafe = 46, boss = 47 },
    ["Zul'Farrak"]                   = { minSafe = 45, maxSafe = 49, boss = 48 },
    ["Maraudon"]                     = { minSafe = 47, maxSafe = 52, boss = 51 },
    ["Sunken Temple"]                = { minSafe = 51, maxSafe = 55, boss = 54 },
    ["Blackrock Depths"]             = { minSafe = 54, maxSafe = 60, boss = 59 },
    ["Dire Maul: East"]              = { minSafe = 56, maxSafe = 60, boss = 58 },
    ["Lower Blackrock Spire"]        = { minSafe = 57, maxSafe = 60, boss = 60 },
    ["Dire Maul: West"]              = { minSafe = 58, maxSafe = 60, boss = 61 },
    ["Dire Maul: North"]             = { minSafe = 58, maxSafe = 60, boss = 62 },
    ["Upper Blackrock Spire"]        = { minSafe = 58, maxSafe = 60, boss = 62 },
    ["Scholomance"]                  = { minSafe = 58, maxSafe = 60, boss = 62 },
    ["Stratholme"]                   = { minSafe = 58, maxSafe = 60, boss = 62 },

    -- Burning Crusade Dungeons (Lv 60-70, Heroic Lv 70)
    ["Hellfire Ramparts"]            = { minSafe = 60, maxSafe = 63, boss = 62, heroicMin = 70 },
    ["The Blood Furnace"]            = { minSafe = 61, maxSafe = 64, boss = 63, heroicMin = 70 },
    ["The Slave Pens"]               = { minSafe = 62, maxSafe = 65, boss = 64, heroicMin = 70 },
    ["The Underbog"]                 = { minSafe = 63, maxSafe = 66, boss = 65, heroicMin = 70 },
    ["Mana-Tombs"]                   = { minSafe = 64, maxSafe = 67, boss = 66, heroicMin = 70 },
    ["Auchenai Crypts"]              = { minSafe = 65, maxSafe = 68, boss = 67, heroicMin = 70 },
    ["Old Hillsbrad Foothills"]      = { minSafe = 66, maxSafe = 69, boss = 68, heroicMin = 70 },
    ["Sethekk Halls"]                = { minSafe = 67, maxSafe = 70, boss = 69, heroicMin = 70 },
    ["The Steamvault"]               = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["The Shattered Halls"]          = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["Shadow Labyrinth"]             = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["The Black Morass"]             = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["The Mechanar"]                 = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["The Botanica"]                 = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["The Arcatraz"]                 = { minSafe = 69, maxSafe = 72, boss = 72, heroicMin = 70 },
    ["Magisters' Terrace"]           = { minSafe = 70, maxSafe = 72, boss = 72, heroicMin = 70 },

    -- Wrath of the Lich King Dungeons (Lv 70-80, Heroic Lv 80)
    ["Utgarde Keep"]                 = { minSafe = 70, maxSafe = 73, boss = 72, heroicMin = 80 },
    ["The Nexus"]                    = { minSafe = 71, maxSafe = 74, boss = 73, heroicMin = 80 },
    ["Azjol-Nerub"]                  = { minSafe = 72, maxSafe = 75, boss = 74, heroicMin = 80 },
    ["Ahn'kahet: The Old Kingdom"]   = { minSafe = 73, maxSafe = 76, boss = 75, heroicMin = 80 },
    ["Ahn'kahet"]                    = { minSafe = 73, maxSafe = 76, boss = 75, heroicMin = 80 },
    ["Drak'Tharon Keep"]             = { minSafe = 74, maxSafe = 77, boss = 76, heroicMin = 80 },
    ["The Violet Hold"]              = { minSafe = 75, maxSafe = 78, boss = 77, heroicMin = 80 },
    ["Gundrak"]                      = { minSafe = 76, maxSafe = 79, boss = 78, heroicMin = 80 },
    ["Halls of Stone"]               = { minSafe = 77, maxSafe = 80, boss = 79, heroicMin = 80 },
    ["Halls of Lightning"]           = { minSafe = 79, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["The Oculus"]                   = { minSafe = 79, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["Utgarde Pinnacle"]             = { minSafe = 79, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["The Culling of Stratholme"]    = { minSafe = 79, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["Trial of the Champion"]        = { minSafe = 80, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["The Forge of Souls"]           = { minSafe = 80, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["Forge of Souls"]               = { minSafe = 80, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["Pit of Saron"]                 = { minSafe = 80, maxSafe = 80, boss = 80, heroicMin = 80 },
    ["Halls of Reflection"]          = { minSafe = 80, maxSafe = 80, boss = 80, heroicMin = 80 },

    -- Wrath of the Lich King Raids (Lv 80)
    ["Vault of Archavon"]            = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["Naxxramas"]                    = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["The Obsidian Sanctum"]         = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["The Eye of Eternity"]          = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["Ulduar"]                       = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["Trial of the Crusader"]        = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["Onyxia's Lair"]                = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["Icecrown Citadel"]             = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },
    ["The Ruby Sanctum"]             = { minSafe = 80, maxSafe = 80, boss = 80, isRaid = true },

    -- Classic Raids (Lv 60)
    ["Zul'Gurub"]                    = { minSafe = 60, maxSafe = 60, boss = 63, isRaid = true },
    ["Ruins of Ahn'Qiraj"]           = { minSafe = 60, maxSafe = 60, boss = 63, isRaid = true },
    ["Molten Core"]                  = { minSafe = 60, maxSafe = 60, boss = 63, isRaid = true },
    ["Blackwing Lair"]               = { minSafe = 60, maxSafe = 60, boss = 63, isRaid = true },
    ["Temple of Ahn'Qiraj"]          = { minSafe = 60, maxSafe = 60, boss = 63, isRaid = true },

    -- Burning Crusade Raids (Lv 70)
    ["Karazhan"]                     = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Zul'Aman"]                     = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Gruul's Lair"]                 = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Magtheridon's Lair"]           = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Serpentshrine Cavern"]         = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["The Eye (Tempest Keep)"]       = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Hyjal Summit"]                 = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Black Temple"]                 = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
    ["Sunwell Plateau"]              = { minSafe = 70, maxSafe = 70, boss = 73, isRaid = true },
}

function ns.GetHCSettings()
    EnsureDB()
    return WanderersAlmanacDB.settings.hardcore
end

function ns.EvaluateDungeonSafety(dungeonName, playerLevel, difficulty)
    local lvl = tonumber(playerLevel) or UnitLevel("player") or 0
    local info = ns.DUNGEON_HC_LEVELS[dungeonName]
    local minSafe = info and info.minSafe or nil
    local maxSafe = info and info.maxSafe or nil
    if difficulty == "Heroic" then
        if info and info.heroicMin then
            minSafe = info.heroicMin
            maxSafe = info.heroicMin
        elseif info and info.isRaid then
            minSafe = info.minSafe
            maxSafe = info.maxSafe
        elseif not info then
            minSafe = 80
            maxSafe = 80
        end
    elseif difficulty == "10-Man" or difficulty == "25-Man" then
        if info and info.isRaid then
            minSafe = info.minSafe
            maxSafe = info.maxSafe
        elseif not info then
            minSafe = 80
            maxSafe = 80
        end
    end
    if not minSafe then
        return "UNKNOWN", "HC Bracket: --", "ff5c442b", nil, nil, 0
    end
    if lvl <= 0 then
        return "UNKNOWN", string.format("HC Lv %d-%d", minSafe, maxSafe), "ff5c442b", minSafe, maxSafe, 0
    end
    local underBy = minSafe - lvl
    if underBy >= 3 then
        return "DANGER", string.format("DANGER (%d under)", underBy), "ff991b1b", minSafe, maxSafe, underBy
    elseif underBy >= 1 then
        return "RISKY", string.format("RISKY (%d under)", underBy), "ff9a4e00", minSafe, maxSafe, underBy
    else
        return "SAFE", "SAFE", "ff214a27", minSafe, maxSafe, 0
    end
end

local CLASS_ESCAPE_SPELLS = {
    PALADIN     = { "Divine Shield", "Divine Protection", "Lay on Hands" },
    ROGUE       = { "Vanish", "Evasion", "Sprint" },
    HUNTER      = { "Feign Death", "Deterrence", "Disengage" },
    MAGE        = { "Ice Block", "Frost Nova", "Blink" },
    WARRIOR     = { "Shield Wall", "Last Stand", "Intimidating Shout" },
    DRUID       = { "Barkskin", "Survival Instincts", "Nature's Grasp" },
    PRIEST      = { "Psychic Scream", "Fade", "Dispersion" },
    SHAMAN      = { "Stoneclaw Totem", "Earthbind Totem", "Reincarnation" },
    WARLOCK     = { "Death Coil", "Howl of Terror", "Fear" },
    DEATHKNIGHT = { "Icebound Fortitude", "Anti-Magic Shell" },
}

function ns.GetPrePullReadiness()
    local res = {
        hearthReady = false,
        hearthRemain = 0,
        potionCount = 0,
        escapeName = "Escape",
        escapeReady = true,
        escapeRemain = 0,
        durabilityPct = 100,
    }

    -- 1. Hearthstone (ItemID 6948)
    if GetItemCooldown then
        local start, dur, enable = GetItemCooldown(6948)
        if start and dur and dur > 0 and enable == 1 then
            local rem = math.max(0, math.floor((start + dur) - GetTime()))
            res.hearthReady = (rem <= 0)
            res.hearthRemain = rem
        else
            res.hearthReady = true
        end
    else
        res.hearthReady = true
    end

    -- 2. Healing Potions & Healthstones in bags
    if GetContainerNumSlots and GetContainerItemLink then
        for bag = 0, 4 do
            local slots = GetContainerNumSlots(bag) or 0
            for slot = 1, slots do
                local link = GetContainerItemLink(bag, slot)
                if link then
                    local lower = string.lower(link)
                    if string.find(lower, "healing potion", 1, true)
                        or string.find(lower, "healthstone", 1, true)
                        or string.find(lower, "rejuvenation potion", 1, true) then
                        local _, count = GetContainerItemInfo(bag, slot)
                        res.potionCount = res.potionCount + (tonumber(count) or 1)
                    end
                end
            end
        end
    end

    -- 3. Class Escape Spell Cooldown
    local _, engClass = UnitClass("player")
    local candidates = CLASS_ESCAPE_SPELLS[engClass or ""] or {}
    if GetSpellCooldown then
        for _, spName in ipairs(candidates) do
            local start, dur, enabled = GetSpellCooldown(spName)
            if start ~= nil then
                res.escapeName = spName
                if dur and dur > 1.5 and enabled == 1 then
                    local rem = math.max(0, math.floor((start + dur) - GetTime()))
                    res.escapeReady = (rem <= 0)
                    res.escapeRemain = rem
                else
                    res.escapeReady = true
                    res.escapeRemain = 0
                end
                break
            end
        end
    end

    -- 4. Lowest Equipped Armor/Weapon Durability
    if GetInventoryItemDurability then
        local lowest = 100
        for slot = 1, 18 do
            local cur, mx = GetInventoryItemDurability(slot)
            if cur and mx and mx > 0 then
                local pct = math.floor((cur / mx) * 100 + 0.5)
                if pct < lowest then lowest = pct end
            end
        end
        res.durabilityPct = lowest
    end

    return res
end

local VALID_STANDINGS = { Ally = true, Reliable = true, Friend = true, Caution = true }

function ns.RecordPeerRating(targetName, raterName, standing, score, note, updatedAt)
    EnsureDB()
    local shortTarget = ns.ShortPlayerName(targetName)
    local shortRater = ns.ShortPlayerName(raterName)
    if shortTarget == "" or shortRater == "" then return false end
    if not VALID_STANDINGS[standing] then return false end

    local tKey = string.lower(shortTarget)
    local rKey = string.lower(shortRater)
    WanderersAlmanacDB.peerRatings[tKey] = WanderersAlmanacDB.peerRatings[tKey] or {}
    WanderersAlmanacDB.peerRatings[tKey][rKey] = {
        rater = shortRater,
        standing = standing,
        score = math.max(-25, math.min(25, tonumber(score) or 0)),
        note = strtrim(string.sub(tostring(note or ""), 1, 64)),
        updatedAt = tonumber(updatedAt) or time(),
    }
    return true
end

function ns.GetPeerRatingSummary(targetName)
    local summary = { total = 0, reliable = 0, friend = 0, caution = 0, ally = 0, avgScore = 0, notes = {} }
    if not WanderersAlmanacDB or not WanderersAlmanacDB.peerRatings then return summary end
    local tKey = string.lower(ns.ShortPlayerName(targetName))
    local bucket = WanderersAlmanacDB.peerRatings[tKey]
    if not bucket then return summary end

    local sumScore = 0
    for _, rec in pairs(bucket) do
        summary.total = summary.total + 1
        sumScore = sumScore + (tonumber(rec.score) or 0)
        if rec.standing == "Reliable" then summary.reliable = summary.reliable + 1
        elseif rec.standing == "Friend" then summary.friend = summary.friend + 1
        elseif rec.standing == "Caution" then summary.caution = summary.caution + 1
        else summary.ally = summary.ally + 1 end
        table.insert(summary.notes, rec)
    end
    if summary.total > 0 then
        summary.avgScore = math.floor((sumScore / summary.total) * 10 + 0.5) / 10
    end
    table.sort(summary.notes, function(a, b)
        return (a.updatedAt or 0) > (b.updatedAt or 0)
    end)
    return summary
end

-- Calm inline trust label (NEVER triggers popups or alert sounds)
function ns.GetPlayerTrustBadge(playerName)
    local short = ns.ShortPlayerName(playerName)
    if short == "" then return "" end
    local entry = ns.FindJournalEntry(short)
    local peer = ns.GetPeerRatingSummary(short)
    local parts = {}
    if entry and entry.standing == "Caution" then
        table.insert(parts, "|cff991b1b[CAUTION]|r")
    elseif entry and (entry.standing == "Reliable" or entry.standing == "Friend") then
        table.insert(parts, "|cff214a27[" .. string.upper(entry.standing) .. "]|r")
    end
    if peer.total > 0 then
        if peer.caution > 0 then
            table.insert(parts, string.format("|cff991b1b[Guild: %d Caution]|r", peer.caution))
        elseif (peer.reliable + peer.friend) > 0 then
            table.insert(parts, string.format("|cff214a27[Guild: %d+]|r", peer.reliable + peer.friend))
        end
    end
    return table.concat(parts, " ")
end

function ns.RatePlayerQuick(playerName, standing, scoreDelta, quickNote)
    local entry = ns.FindJournalEntry(playerName)
    if not entry or not VALID_STANDINGS[standing] then return false end
    entry.standing = standing
    if scoreDelta and scoreDelta ~= 0 then
        entry.score = (entry.score or 0) + scoreDelta
    end
    entry.hasBeenRated = true
    if quickNote and quickNote ~= "" then
        entry.notes = entry.notes or {}
        table.insert(entry.notes, 1, {
            id = tostring(time()) .. "_" .. math.random(100, 999),
            text = quickNote,
            createdAt = date("%Y-%m-%d %H:%M"),
        })
    end
    local latestNote = (entry.notes and entry.notes[1] and entry.notes[1].text) or ""
    if ns.BroadcastPlayerRating then
        ns.BroadcastPlayerRating(entry.name, entry.standing, entry.score or 0, latestNote)
    end
    if ns.RefreshActiveTab then ns.RefreshActiveTab() end
    return true
end

-- ========== Party Readiness Sync Store ==========
ns.PartyReadiness = ns.PartyReadiness or {}
local PARTY_READINESS_TTL = 600 -- 10 min

function ns.RecordPartyReadiness(senderName, data)
    local short = ns.ShortPlayerName(senderName)
    local meShort = ns.ShortPlayerName(UnitName("player") or "")
    if short == "" or string.lower(short) == string.lower(meShort) then return false end
    if type(data) ~= "table" then return false end
    local key = string.lower(short)
    ns.PartyReadiness[key] = {
        name = short,
        class = (data.class and data.class ~= "") and data.class or "WARRIOR",
        hearthReady = data.hearthReady and true or false,
        hearthRemain = tonumber(data.hearthRemain) or 0,
        potionCount = tonumber(data.potionCount) or 0,
        escapeName = (data.escapeName and data.escapeName ~= "") and data.escapeName or "Escape",
        escapeReady = data.escapeReady and true or false,
        escapeRemain = tonumber(data.escapeRemain) or 0,
        durabilityPct = tonumber(data.durabilityPct) or 100,
        updatedAt = time(),
    }
    return true
end

function ns.GetPartyReadinessList()
    local numRaid = GetNumRaidMembers() or 0
    local numParty = GetNumPartyMembers() or 0
    local inGroup = (numRaid > 0 or numParty > 0)
    if not inGroup then
        return {}, false
    end

    local members = {}
    local meLower = string.lower(ns.ShortPlayerName(UnitName("player") or ""))
    if numRaid > 0 then
        for i = 1, numRaid do
            local n = UnitName("raid" .. i)
            if n and n ~= "" then
                local k = string.lower(ns.ShortPlayerName(n))
                if k ~= meLower then members[k] = true end
            end
        end
    else
        for i = 1, numParty do
            local n = UnitName("party" .. i)
            if n and n ~= "" then
                local k = string.lower(ns.ShortPlayerName(n))
                if k ~= meLower then members[k] = true end
            end
        end
    end

    local now = time()
    local list = {}
    for key, snap in pairs(ns.PartyReadiness) do
        if not members[key] or (now - (snap.updatedAt or 0)) > PARTY_READINESS_TTL then
            ns.PartyReadiness[key] = nil
        else
            table.insert(list, snap)
        end
    end
    table.sort(list, function(a, b) return (a.name or "") < (b.name or "") end)
    return list, true
end

-- ========== Player Tooltip Trust Line (GameTooltip Hook) ==========
local tooltipTrustHooked = false

local function AppendAlmanacTooltipTrust(tooltip)
    if not tooltip or not tooltip.GetUnit then return end
    local hc = ns.GetHCSettings and ns.GetHCSettings()
    if hc and hc.tooltipTrust == false then return end

    local _, unit = tooltip:GetUnit()
    if not unit or not UnitExists(unit) or not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then
        return
    end
    local rawName = UnitName(unit)
    local short = ns.ShortPlayerName(rawName)
    if short == "" then return end

    local entry = ns.FindJournalEntry(short)
    local peer = ns.GetPeerRatingSummary(short)

    local hasPersonal = entry and (
        entry.hasBeenRated
        or (entry.standing and entry.standing ~= "Ally")
        or (entry.score and entry.score ~= 0)
        or (entry.notes and #entry.notes > 0)
    )
    local hasGuild = peer and peer.total > 0
    if not hasPersonal and not hasGuild then return end

    local parts = {}
    if hasPersonal then
        local st = entry.standing or "Ally"
        local sc = tonumber(entry.score) or 0
        local scStr = (sc ~= 0) and string.format(" (%s%d)", sc > 0 and "+" or "", sc) or ""
        local stCol = "fffbbf24"
        if st == "Caution" then
            stCol = "fff87171"
        elseif st == "Reliable" or st == "Friend" then
            stCol = "ff4ade80"
        end
        table.insert(parts, string.format("|c%s%s%s|r", stCol, st, scStr))
    end
    if hasGuild then
        if peer.caution > 0 then
            table.insert(parts, string.format("|cfff87171Guild: %d Caution|r", peer.caution))
        elseif (peer.reliable + peer.friend) > 0 then
            table.insert(parts, string.format("|cff4ade80Guild: %d+|r", peer.reliable + peer.friend))
        else
            table.insert(parts, string.format("|cfffbbf24Guild: %d rated|r", peer.total))
        end
    end

    tooltip:AddLine("|cfff59e0bAlmanac:|r " .. table.concat(parts, "  ·  "))
    if hasPersonal and entry.notes and entry.notes[1] and entry.notes[1].text and entry.notes[1].text ~= "" then
        local txt = entry.notes[1].text
        if string.len(txt) > 58 then
            txt = string.sub(txt, 1, 55) .. "..."
        end
        tooltip:AddLine("  Note: " .. txt, 0.88, 0.82, 0.68, true)
    end
    tooltip:Show()
end

function ns.InstallTooltipTrustHook()
    if tooltipTrustHooked or not GameTooltip then return end
    tooltipTrustHooked = true
    GameTooltip:HookScript("OnTooltipSetUnit", AppendAlmanacTooltipTrust)
end

function ns.RecordGroupedUnit(unit, customNote)
    if not UnitExists(unit) or UnitIsUnit(unit, "player") or not UnitIsPlayer(unit) then
        return
    end
    local name, realm = UnitName(unit)
    if not name or name == UNKNOWNOBJECT then return end
    local fullName = (realm and realm ~= "") and (name .. "-" .. realm) or name
    local _, englishClass = UnitClass(unit)
    local _, englishRace = UnitRace(unit)
    local sex = UnitSex(unit) or 2
    local level = UnitLevel(unit) or 0
    local zone = ns.GetSafeZoneText()

    if ns.RememberProfile then
        ns.RememberProfile(fullName, {
            name = ns.ShortPlayerName(fullName),
            class = englishClass,
            race = (ns.NormalizeRaceToken and ns.NormalizeRaceToken(englishRace)) or nil,
            level = level,
            sex = sex,
        }, "Group")
    end
    ns.RecordPlayerByName(fullName, englishClass, level, zone, customNote, englishRace, sex)
end

function ns.RecordPlayerByName(fullName, englishClass, level, zone, customNote, englishRace, sex)
    if not fullName or fullName == "" or not WanderersAlmanacDB then return end
    if englishClass == "" then englishClass = nil end
    if englishRace == "" then englishRace = nil end
    -- Fill any gap from a live unit, guild roster, or cached /who & Almanac profile.
    local known = ns.LookupProfile and ns.LookupProfile(fullName) or nil
    if known then
        englishClass = englishClass or known.class
        if not (tonumber(level) and tonumber(level) > 0) then level = known.level end
        englishRace = englishRace or known.race
        if not (tonumber(sex) and tonumber(sex) > 0) then sex = known.sex end
        if (not zone or zone == "" or zone == "Azeroth") and known.zone and known.zone ~= "" then
            zone = known.zone
        end
    end
    local normRace = (ns.NormalizeRaceToken and ns.NormalizeRaceToken(englishRace)) or nil
    local normClass = (englishClass and englishClass ~= "") and string.upper(englishClass) or nil
    local nowStr = date("%Y-%m-%d %H:%M")
    local db = WanderersAlmanacDB.journal
    local entry = db[fullName]
    local useZone = (zone and zone ~= "") and zone or ns.GetSafeZoneText()

    if not entry then
        entry = {
            name = fullName,
            class = normClass,
            race = normRace,
            sex = sex or 2,
            level = (tonumber(level) and tonumber(level) > 0) and tonumber(level) or 0,
            lastZone = useZone,
            lastGroupedAt = nowStr,
            timesGrouped = 1,
            standing = "Ally",
            score = 0,
            hasBeenRated = false,
            notes = {},
            _lastSessionStamp = time(),
        }
        db[fullName] = entry
        table.insert(entry.notes, 1, {
            id = tostring(time()) .. "_" .. math.random(100, 999),
            text = customNote or ("First grouped in " .. useZone),
            createdAt = nowStr,
        })
    else
        if normClass then entry.class = normClass end
        if normRace then entry.race = normRace end
        if sex and sex > 0 then entry.sex = sex end
        if tonumber(level) and tonumber(level) > 0 then entry.level = tonumber(level) end
        entry.lastZone = useZone
        entry.lastGroupedAt = nowStr
        if not entry._lastSessionStamp or (time() - entry._lastSessionStamp) > 1200 then
            entry.timesGrouped = (entry.timesGrouped or 0) + 1
            entry._lastSessionStamp = time()
        end
        if customNote and customNote ~= "" then
            table.insert(entry.notes, 1, {
                id = tostring(time()) .. "_" .. math.random(100, 999),
                text = customNote,
                createdAt = nowStr,
            })
        end
    end
    if (not entry.race or not entry.class or not entry.level or entry.level <= 0) and ns.ResolvePlayerProfile then
        ns.ResolvePlayerProfile(fullName, false)
    end
end

function ns.ScanCurrentGroup()
    if not (WanderersAlmanacDB and WanderersAlmanacDB.settings and WanderersAlmanacDB.settings.autoLogParty) then
        return
    end
    local numRaid = GetNumRaidMembers()
    if numRaid and numRaid > 0 then
        for i = 1, numRaid do
            ns.RecordGroupedUnit("raid" .. i)
        end
        return
    end
    local numParty = GetNumPartyMembers()
    if numParty and numParty > 0 then
        for i = 1, numParty do
            ns.RecordGroupedUnit("party" .. i)
        end
    end
end

function ns.AddScrapbookHighlight(title, category, zone, companions, highlightText, pinned, mapFile, floorLevel, mapX, mapY, meta)
    if not WanderersAlmanacCharDB then return end
    local curMapFile, curFloor, curX, curY = ns.GetCurrentMapLocation()
    local resolvedZone = (zone and zone ~= "") and zone or ns.GetSafeZoneText()
    local entry = {
        id = tostring(time()) .. "_" .. math.random(1000, 9999),
        title = title or "Journey Highlight",
        category = category or "Questing",
        zone = resolvedZone,
        mapFile = mapFile or ns.ZoneToMapFile[resolvedZone] or curMapFile,
        floorLevel = floorLevel ~= nil and floorLevel or curFloor,
        mapX = mapX or curX,
        mapY = mapY or curY,
        companions = companions or ns.GetCurrentCompanionNames(),
        highlightText = highlightText or "",
        dateLabel = date("%Y-%m-%d %H:%M"),
        pinned = pinned and true or false,
        bestMoment = (meta and meta.bestMoment ~= nil) and (meta.bestMoment and true or false) or (pinned and true or false),
        lowestHpPct = meta and meta.lowestHpPct or nil,
        durationMins = meta and meta.durationMins or nil,
        kills = meta and meta.kills or nil,
        questsCompleted = meta and meta.questsCompleted or nil,
    }
    table.insert(WanderersAlmanacCharDB.scrapbook, 1, entry)
    if ns.RefreshActiveTab then ns.RefreshActiveTab() end
    return entry
end

-- Lightweight World Adventure Tracker (records farming, questing, & exploration as you travel)
local QUEST_DONE_PATTERN = "^(.+) completed%.$"
local activeAdventure = nil

local function FormatDurationShort(mins)
    mins = math.max(1, math.floor(mins or 0))
    if mins >= 60 then
        local h = math.floor(mins / 60)
        local m = mins % 60
        return m > 0 and string.format("%dh %dm", h, m) or string.format("%dh", h)
    end
    return tostring(mins) .. "m"
end
ns.FormatDurationShort = FormatDurationShort

local function RecordActiveSubzone()
    if not activeAdventure then return end
    local sub = GetSubZoneText and GetSubZoneText() or ""
    if sub and sub ~= "" and sub ~= activeAdventure.zone and not activeAdventure.subzoneSeen[sub] then
        activeAdventure.subzoneSeen[sub] = true
        if #activeAdventure.subzones < 3 then
            table.insert(activeAdventure.subzones, sub)
        end
    end
    local comp = ns.GetCurrentCompanionNames()
    if comp and comp ~= "" then
        activeAdventure.companions = comp
    end
end

function ns.StartAdventureSession(forceZone)
    local z = (forceZone and forceZone ~= "") and forceZone or ns.GetSafeZoneText()
    if not z or z == "" or z == "Azeroth" then return end
    local curMap, curFloor, curX, curY = ns.GetCurrentMapLocation()
    activeAdventure = {
        zone = z,
        startedAt = time(),
        mapFile = ns.ZoneToMapFile[z] or curMap,
        floorLevel = curFloor,
        mapX = curX,
        mapY = curY,
        kills = 0,
        questsCompleted = 0,
        questNames = {},
        lootCount = 0,
        lootItems = {},
        lootOrder = {},
        subzones = {},
        subzoneSeen = {},
        companions = ns.GetCurrentCompanionNames(),
    }
    RecordActiveSubzone()
end

function ns.FlushAdventureSession(forceSave)
    if not activeAdventure or not WanderersAlmanacCharDB then return false end
    local elapsedSec = time() - (activeAdventure.startedAt or time())
    local mins = math.max(1, math.floor(elapsedSec / 60 + 0.5))
    local kills = activeAdventure.kills or 0
    local qDone = activeAdventure.questsCompleted or 0
    local loots = activeAdventure.lootCount or 0

    local meaningful = forceSave or (elapsedSec >= 180) or (qDone >= 1) or (kills >= 5) or (loots >= 5)
    if not meaningful then return false end

    local category = "Exploration"
    local verb = "exploring"
    local titlePrefix = "Exploring "
    if qDone >= 1 then
        category = "Questing"
        verb = "questing across"
        titlePrefix = "Questing in "
    elseif kills >= 8 or loots >= 6 then
        category = "Farming"
        verb = "farming in"
        titlePrefix = "Farming in "
    end

    local subStr = ""
    if #activeAdventure.subzones > 0 then
        subStr = " around " .. table.concat(activeAdventure.subzones, " and ")
    end

    local bits = {}
    if qDone > 0 then
        local qWord = qDone == 1 and "quest" or "quests"
        local qSample = (#activeAdventure.questNames > 0) and (" (" .. activeAdventure.questNames[1] .. ")") or ""
        table.insert(bits, "completing " .. tostring(qDone) .. " " .. qWord .. qSample)
    end
    if kills > 0 then
        table.insert(bits, "defeating " .. tostring(kills) .. (kills == 1 and " foe" or " foes"))
    end
    if #activeAdventure.lootOrder > 0 then
        local topLoot = {}
        for idx = 1, math.min(3, #activeAdventure.lootOrder) do
            table.insert(topLoot, activeAdventure.lootOrder[idx])
        end
        table.insert(bits, "gathering " .. table.concat(topLoot, ", "))
    end

    local summary = string.format("Spent %s %s %s%s", FormatDurationShort(mins), verb, activeAdventure.zone, subStr)
    if #bits > 0 then
        summary = summary .. ", " .. table.concat(bits, " and ")
    end
    if activeAdventure.companions and activeAdventure.companions ~= "" then
        summary = summary .. " alongside " .. activeAdventure.companions
    end
    summary = summary .. "."

    ns.AddScrapbookHighlight(
        titlePrefix .. activeAdventure.zone,
        category,
        activeAdventure.zone,
        activeAdventure.companions or "",
        summary,
        false,
        activeAdventure.mapFile,
        activeAdventure.floorLevel,
        activeAdventure.mapX,
        activeAdventure.mapY,
        { durationMins = mins, kills = kills, questsCompleted = qDone }
    )
    return true
end

function ns.BuildAdventureSummary()
    local list = WanderersAlmanacCharDB and WanderersAlmanacCharDB.scrapbook or {}
    if #list == 0 then
        return "Your journey across Azeroth and Northrend is just beginning. Quest, farm, explore, or clear dungeons and your adventure will be summarized here automatically."
    end

    local zonesSeen, zoneCount = {}, 0
    local farmZones, farmSeen = {}, {}
    local questZones, questSeen = {}, {}
    local totalMins, totalKills, totalQuests = 0, 0, 0
    local dungeonCount, milestoneCount = 0, 0

    for _, e in ipairs(list) do
        local z = e.zone or ""
        if z ~= "" and not zonesSeen[z] then
            zonesSeen[z] = true
            zoneCount = zoneCount + 1
        end
        totalMins = totalMins + (e.durationMins or 0)
        totalKills = totalKills + (e.kills or 0)
        totalQuests = totalQuests + (e.questsCompleted or 0)
        if e.category == "Farming" then
            if z ~= "" and not farmSeen[z] then
                farmSeen[z] = true
                if #farmZones < 2 then table.insert(farmZones, z) end
            end
        elseif e.category == "Questing" or e.category == "World Quest" then
            if z ~= "" and not questSeen[z] then
                questSeen[z] = true
                if #questZones < 2 then table.insert(questZones, z) end
            end
        elseif e.category == "Dungeon Clear" then
            dungeonCount = dungeonCount + 1
        elseif e.category == "Level Milestone" or e.category == "Achievement" then
            milestoneCount = milestoneCount + 1
        end
    end

    local timeBit = totalMins > 0 and (" (" .. FormatDurationShort(totalMins) .. " logged)") or ""
    local out = string.format("Traveled across %d %s%s", zoneCount, zoneCount == 1 and "zone" or "zones", timeBit)

    local acts = {}
    if #farmZones > 0 then
        table.insert(acts, "farming in " .. table.concat(farmZones, " & "))
    end
    if #questZones > 0 or totalQuests > 0 then
        local qPrefix = totalQuests > 0 and (tostring(totalQuests) .. " quests across ") or "questing in "
        table.insert(acts, qPrefix .. (#questZones > 0 and table.concat(questZones, " & ") or "the world"))
    end
    if dungeonCount > 0 then
        table.insert(acts, "clearing " .. tostring(dungeonCount) .. (dungeonCount == 1 and " dungeon" or " dungeons"))
    end
    if milestoneCount > 0 then
        table.insert(acts, "hitting " .. tostring(milestoneCount) .. (milestoneCount == 1 and " milestone" or " milestones"))
    end

    if #acts > 0 then
        out = out .. " — " .. table.concat(acts, ", ") .. "."
    else
        out = out .. "."
    end
    if totalKills > 0 then
        out = out .. " " .. tostring(totalKills) .. " foes defeated along the road."
    end
    if activeAdventure and activeAdventure.zone then
        local curMins = math.floor((time() - (activeAdventure.startedAt or time())) / 60)
        if curMins >= 1 then
            out = out .. " Currently in " .. activeAdventure.zone .. " (" .. FormatDurationShort(curMins) .. ")."
        end
    end
    return out
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
eventFrame:RegisterEvent("ZONE_CHANGED")
eventFrame:RegisterEvent("ZONE_CHANGED_INDOORS")
eventFrame:RegisterEvent("CHAT_MSG_SYSTEM")
eventFrame:RegisterEvent("CHAT_MSG_COMBAT_XP_GAIN")
eventFrame:RegisterEvent("CHAT_MSG_LOOT")
eventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
eventFrame:RegisterEvent("RAID_ROSTER_UPDATE")
eventFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
eventFrame:RegisterEvent("PLAYER_LEVEL_UP")
eventFrame:RegisterEvent("ACHIEVEMENT_EARNED")
eventFrame:RegisterEvent("LFG_COMPLETION_REWARD")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("UNIT_HEALTH")

-- Hostile Rare Elite / Skull Patrol Scanner (chat notice + optional RaidWarning sound)
local eliteWarnCooldown = {}
local function CheckDangerousUnit(unit)
    local hc = ns.GetHCSettings and ns.GetHCSettings()
    if not hc or not hc.eliteScanner then return end
    if not unit or not UnitExists(unit) or UnitIsPlayer(unit) or UnitIsDead(unit) then return end
    if not UnitCanAttack("player", unit) then return end
    local cls = UnitClassification(unit)
    local lvl = UnitLevel(unit) or 0
    local myLvl = UnitLevel("player") or 1
    local reason = nil
    if cls == "worldboss" then
        reason = "World Boss"
    elseif cls == "rareelite" then
        reason = "Rare Elite"
    elseif lvl == -1 then
        reason = "Skull Enemy"
    elseif cls == "elite" and lvl >= (myLvl + 3) then
        reason = "High-Level Elite"
    end
    if not reason then return end
    local mobName = UnitName(unit) or "Unknown Threat"
    local key = string.lower(mobName)
    local now = GetTime()
    if eliteWarnCooldown[key] and (now - eliteWarnCooldown[key]) < 60 then return end
    eliteWarnCooldown[key] = now
    local lvlText = (lvl == -1) and "??" or tostring(lvl)
    print(string.format("|cffef4444Wanderer's Almanac [DANGER]:|r %s (%s, Lv %s) nearby in %s!",
        mobName, reason, lvlText, ns.GetSafeZoneText()))
    if hc.alertSound and PlaySound then
        PlaySound("RaidWarning")
    end
end

-- Auto Close-Call Best Moment Capture (surviving combat <= 20% HP)
local inCombat = false
local combatMinHpPct = 100
local combatFoeName = nil
local lastCloseCallAt = 0

local function SamplePlayerCombatHP()
    if not inCombat then return end
    local cur = UnitHealth("player") or 0
    local mx = UnitHealthMax("player") or 1
    if mx <= 0 then return end
    local pct = math.floor((cur / mx) * 100 + 0.5)
    if pct > 0 and pct < combatMinHpPct then
        combatMinHpPct = pct
    end
    if UnitExists("target") and UnitCanAttack("player", "target") then
        local tn = UnitName("target")
        if tn and tn ~= "" then combatFoeName = tn end
    end
end

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        EnsureDB()
        ns.BuildMainFrame()
        if ns.BuildMinimapButton then ns.BuildMinimapButton() end
        if ns.InstallTooltipTrustHook then ns.InstallTooltipTrustHook() end
        print("|cfff59e0bWanderer's Almanac|r ready. Click your minimap book or type |cff38bdf8/almanac|r.")
    elseif event == "PLAYER_ENTERING_WORLD" then
        EnsureInitialScrapbookEntry()
        if not activeAdventure then ns.StartAdventureSession() end
        ns.ScanCurrentGroup()
        if ns.OnPlayerEnteringWorldComm then ns.OnPlayerEnteringWorldComm() end
        if ns.RefreshActiveTab then ns.RefreshActiveTab() end
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        local newZone = ns.GetSafeZoneText()
        if activeAdventure and activeAdventure.zone ~= newZone then
            ns.FlushAdventureSession(false)
            ns.StartAdventureSession(newZone)
        elseif not activeAdventure then
            ns.StartAdventureSession(newZone)
        end
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
        if not activeAdventure then
            ns.StartAdventureSession()
        else
            RecordActiveSubzone()
        end
    elseif event == "CHAT_MSG_SYSTEM" and arg1 then
        local qTitle = string.match(arg1, QUEST_DONE_PATTERN)
        if qTitle and qTitle ~= "" then
            if not activeAdventure then ns.StartAdventureSession() end
            if activeAdventure then
                activeAdventure.questsCompleted = (activeAdventure.questsCompleted or 0) + 1
                if #activeAdventure.questNames < 3 then
                    table.insert(activeAdventure.questNames, qTitle)
                end
            end
        end
    elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
        if not activeAdventure then ns.StartAdventureSession() end
        if activeAdventure then
            activeAdventure.kills = (activeAdventure.kills or 0) + 1
        end
    elseif event == "CHAT_MSG_LOOT" and arg1 then
        if string.find(arg1, "You receive loot:", 1, true) or string.find(arg1, "You create:", 1, true) then
            if not activeAdventure then ns.StartAdventureSession() end
            if activeAdventure then
                activeAdventure.lootCount = (activeAdventure.lootCount or 0) + 1
                local itemName = string.match(arg1, "%[(.-)%]")
                if itemName and itemName ~= "" then
                    if not activeAdventure.lootItems[itemName] then
                        activeAdventure.lootItems[itemName] = 1
                        if #activeAdventure.lootOrder < 6 then
                            table.insert(activeAdventure.lootOrder, itemName)
                        end
                    else
                        activeAdventure.lootItems[itemName] = activeAdventure.lootItems[itemName] + 1
                    end
                end
            end
        end
    elseif event == "PLAYER_LOGOUT" then
        ns.FlushAdventureSession(false)
    elseif event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" then
        ns.ScanCurrentGroup()
        RecordActiveSubzone()
        if (GetNumPartyMembers() or 0) > 0 or (GetNumRaidMembers() or 0) > 0 then
            if ns.BroadcastPartyReadiness then ns.BroadcastPartyReadiness(false) end
        else
            wipe(ns.PartyReadiness)
        end
        if ns.RefreshActiveTab then ns.RefreshActiveTab() end
    elseif event == "GUILD_ROSTER_UPDATE" then
        ns.RefreshGuildRosterCache()
    elseif event == "PLAYER_TARGET_CHANGED" then
        if UnitExists("target") and UnitIsPlayer("target") and ns.UnitProfile and ns.RememberProfile then
            local profile = ns.UnitProfile("target")
            if profile then ns.RememberProfile(profile.name, profile, "Target") end
        else
            CheckDangerousUnit("target")
        end
        if inCombat then SamplePlayerCombatHP() end
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        if UnitExists("mouseover") and UnitIsPlayer("mouseover") and ns.UnitProfile and ns.RememberProfile then
            local profile = ns.UnitProfile("mouseover")
            if profile then ns.RememberProfile(profile.name, profile, "Mouseover") end
        else
            CheckDangerousUnit("mouseover")
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        inCombat = true
        combatMinHpPct = 100
        combatFoeName = (UnitExists("target") and UnitCanAttack("player", "target")) and UnitName("target") or nil
        SamplePlayerCombatHP()
    elseif event == "UNIT_HEALTH" and arg1 == "player" then
        if inCombat then SamplePlayerCombatHP() end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if inCombat then
            inCombat = false
            if not UnitIsDeadOrGhost("player") and combatMinHpPct <= 20 then
                EnsureDB()
                local stats = WanderersAlmanacCharDB.hcStats
                if not stats.closestCallPct or combatMinHpPct < stats.closestCallPct then
                    stats.closestCallPct = combatMinHpPct
                end
                local hc = ns.GetHCSettings()
                local now = GetTime()
                if hc.closeCallLog and (now - lastCloseCallAt) > 90 then
                    lastCloseCallAt = now
                    local zone = ns.GetSafeZoneText()
                    local foeBit = combatFoeName and (" against " .. combatFoeName) or ""
                    ns.AddScrapbookHighlight(
                        string.format("Close Call (%d%% HP) in %s", combatMinHpPct, zone),
                        "Close Call",
                        zone,
                        ns.GetCurrentCompanionNames(),
                        string.format("Survived combat at %d%% HP%s in %s and lived to tell the tale.", combatMinHpPct, foeBit, zone),
                        true,
                        nil, nil, nil, nil,
                        { bestMoment = true, lowestHpPct = combatMinHpPct }
                    )
                    print(string.format("|cfff59e0bWanderer's Almanac:|r Saved Close Call (%d%% HP) to your Journal Best Moments!", combatMinHpPct))
                end
            end
        end
    elseif event == "PLAYER_LEVEL_UP" then
        if WanderersAlmanacDB and WanderersAlmanacDB.settings and WanderersAlmanacDB.settings.autoLogMilestones then
            local newLevel = arg1 or UnitLevel("player")
            local zone = ns.GetSafeZoneText()
            ns.AddScrapbookHighlight(
                "Reached Level " .. tostring(newLevel),
                "Level Milestone",
                zone,
                ns.GetCurrentCompanionNames(),
                "Dinged level " .. tostring(newLevel) .. " while adventuring in " .. zone .. ".",
                false
            )
        end
    elseif event == "ACHIEVEMENT_EARNED" then
        if WanderersAlmanacDB and WanderersAlmanacDB.settings and WanderersAlmanacDB.settings.autoLogMilestones and arg1 then
            local _, achName, _, _, _, _, _, description = GetAchievementInfo(arg1)
            if achName then
                ns.AddScrapbookHighlight(
                    "Achievement: " .. achName,
                    "Achievement",
                    ns.GetSafeZoneText(),
                    ns.GetCurrentCompanionNames(),
                    description or "Earned a notable WotLK achievement.",
                    true
                )
            end
        end
    elseif event == "LFG_COMPLETION_REWARD" then
        EnsureDB()
        WanderersAlmanacCharDB.hcStats.safeClears = (WanderersAlmanacCharDB.hcStats.safeClears or 0) + 1
        if WanderersAlmanacDB and WanderersAlmanacDB.settings and WanderersAlmanacDB.settings.autoLogMilestones then
            local zone = ns.GetSafeZoneText()
            ns.AddScrapbookHighlight(
                "Cleared " .. zone,
                "Dungeon Clear",
                zone,
                ns.GetCurrentCompanionNames(),
                "Completed Hardcore dungeon run in " .. zone .. " with zero deaths.",
                true,
                nil, nil, nil, nil,
                { bestMoment = true }
            )
        end
    end
end)

SLASH_WANDERERSALMANAC1 = "/almanac"
SLASH_WANDERERSALMANAC2 = "/wanderer"
SlashCmdList["WANDERERSALMANAC"] = function(msg)
    local trimmed = strtrim(msg or "")
    local lowerMsg = string.lower(trimmed)

    -- /almanac scale [0.5-1.0] - resize the book without touching UI scale.
    if lowerMsg == "scale" then
        print(string.format("|cfff59e0bWanderer's Almanac:|r Book scale is %d%%. Use /almanac scale 0.75 to change it (50%%-100%%).",
            math.floor(ns.GetUIScale() * 100 + 0.5)))
        return
    end
    local scaleArg = string.match(trimmed, "^[sS][cC][aA][lL][eE]%s+([%d%.]+)%s*$")
    if scaleArg then
        local applied = ns.SetUIScale(tonumber(scaleArg))
        print(string.format("|cfff59e0bWanderer's Almanac:|r Book scale set to %d%%.",
            math.floor(applied * 100 + 0.5)))
        return
    end

    local pinTitle = string.match(trimmed, "^[pP][iI][nN]%s+(.+)$")
    if pinTitle and pinTitle ~= "" then
        local zone = ns.GetSafeZoneText()
        ns.AddScrapbookHighlight(
            pinTitle,
            "Companion Memory",
            zone,
            ns.GetCurrentCompanionNames(),
            "Captured in " .. zone .. " via /almanac pin.",
            true
        )
        print("|cfff59e0bWanderer's Almanac:|r Pinned '" .. pinTitle .. "' in " .. zone .. ".")
        return
    elseif string.lower(trimmed) == "log" then
        if ns.FlushAdventureSession(true) then
            ns.StartAdventureSession()
            print("|cfff59e0bWanderer's Almanac:|r Logged your current zone adventure to the Journal.")
        end
        return
    elseif lowerMsg == "hc" then
        EnsureDB()
        local hc = ns.GetHCSettings()
        local stats = WanderersAlmanacCharDB.hcStats
        local r = ns.GetPrePullReadiness()
        print("|cfff59e0bWanderer's Almanac Hardcore Status:|r")
        print(string.format("  Readiness: Hearth %s | Potions: %d | %s %s | Gear: %d%%",
            r.hearthReady and "READY" or (r.hearthRemain .. "s"),
            r.potionCount,
            r.escapeName,
            r.escapeReady and "READY" or (r.escapeRemain .. "s"),
            r.durabilityPct))
        print(string.format("  Run Stats: Closest Call %s | Safe Clears: %d | Self-Found: %s",
            stats.closestCallPct and (stats.closestCallPct .. "%") or "None",
            stats.safeClears or 0,
            stats.selfFound and "Yes" or "No"))
        print(string.format("  Toggles: Share Ratings=%s, Tooltip Trust=%s, Elite Scanner=%s, Close-Call Log=%s, Alert Sound=%s",
            tostring(hc.shareRatings), tostring(hc.tooltipTrust ~= false), tostring(hc.eliteScanner), tostring(hc.closeCallLog), tostring(hc.alertSound)))
        return
    elseif string.lower(trimmed) == "help" then
        print("|cfff59e0bWanderer's Almanac commands:|r")
        print("  /almanac  or  /wanderer  - Open or close your pocket book")
        print("  /almanac hc              - Print Hardcore readiness, run stats & toggles")
        print("  /almanac pin <title>     - Pin current zone, map coords & party to Journal")
        print("  /almanac log             - Summarize & record your current zone session now")
        print("  /almanac scale <0.5-1>   - Resize the book (default 0.75)")
        return
    end
    if ns.ToggleJournal then ns.ToggleJournal() end
end
