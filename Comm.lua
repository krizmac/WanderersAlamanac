-- Wanderer's Almanac Comm.lua (WoW 3.3.5a / Interface 30300)
--
-- Transport is 100% addon messages (GUILD / PARTY / RAID / WHISPER).
-- Addon messages are invisible machine traffic: they never appear in any chat
-- frame, are not chat, and are not level-gated on 3.3.5 servers.  That makes
-- every feature below work for characters below level 15 without writing to
-- any chat channel.  The only visible chat output is the explicit "Post /Guild"
-- button, which the player chooses to press.
--
local addonName, ns = ...
ns.DungeonListings = ns.DungeonListings or {}
ns.WorldListings = ns.WorldListings or {}
ns.Interests = ns.Interests or {}   -- [listingKey] = { [playerName] = interest }

local PREFIX = "WALMANAC"
local WIRE_DELIM = "~"
local MAX_PAYLOAD = 250        -- 255-byte addon-message cap, small margin

local LISTING_TTL = 2700       -- 45 min active window before stale pruning
local AUTO_SYNC_COOLDOWN = 30  -- seconds between automatic catch-up requests
local MANUAL_SYNC_COOLDOWN = 8 -- seconds between manual Sync Now clicks
local HEARTBEAT_INTERVAL = 900 -- 15 min keep-alive refresh for own listings
local HEARTBEAT_JITTER = 300   -- spread heartbeats so a big guild never bursts
local OUTBOUND_GAP = 0.4       -- minimum seconds between addon-message sends
local OUTBOUND_MAX = 120       -- cap the outbound queue
local CATCHUP_MAX = 6          -- most own listings to whisper back per request
local JOIN_NOTICE_GAP = 30     -- seconds between join notices from one player
local JOIN_REQUEST_COOLDOWN = 20 -- seconds before the same player may ask again
local INTEREST_TTL = 2700      -- asks older than the listing window are dropped
local INTEREST_MAX_PER_LISTING = 40 -- keep a bucket bounded in a huge guild
local PROFILE_QUERY_COOLDOWN = 300 -- one race/class/level probe per name / 5 min

local DUNGEON_KEYWORDS = {
    "utgarde", "nexus", "azjol", "ahn'kahet", "drak'tharon", "violet hold",
    "gundrak", "halls of stone", "halls of lightning", "oculus", "stratholme",
    "toc", "fos", "pos", "hor", "forge of souls", "pit of saron",
    "halls of reflection", "naxx", "ulduar", "icc", "icecrown", "voa", "onyxia",
    "deadmines", "wailing caverns", "shadowfang", "stockade", "gnomeregan",
    "scarlet", "uldaman", "zulfarrak", "maraudon", "sunken temple", "brd",
    "heroic", "rdf", "lfg", "lfm",
}

local enteredWorldAt = 0
local lastSyncRequestAt = 0
local nextHeartbeatAt = 0
local lastCatchUpTo = {}
local outboundQueue = {}
local outboundReadyAt = 0
local lastJoinNoticeAt = {}
local lastProfileQueryAt = {}
local sendErrorShown = false
local refreshPending = false
local refreshNotBefore = 0
local interestsLoaded = false

-- Coalesce board redraws: a guild-wide catch-up can deliver many packets in a
-- row, and redrawing the scroll list for each one is wasteful.
local function ScheduleRefresh()
    refreshPending = true
    refreshNotBefore = GetTime() + 0.2
end

if RegisterAddonMessagePrefix then RegisterAddonMessagePrefix(PREFIX) end

local function SanitizeField(str, maxLen)
    local clean = strtrim(tostring(str or ""):gsub("[|~\r\n]", " "))
    if maxLen and string.len(clean) > maxLen then
        clean = strtrim(string.sub(clean, 1, maxLen))
    end
    return clean
end

-- Stable per-listing key used both for wire messages and for join requests.
-- Prefers the broadcast id, falls back to author + title for old listings.
local function ListingKey(listing)
    if not listing then return "" end
    if listing.id and listing.id ~= "" then return listing.id end
    local title = listing.dungeon or listing.questOrActivity or "?"
    return tostring(listing.author or "?") .. "-" .. tostring(title)
end

local function BuildListingId(author)
    -- Compact enough to survive the 36-char id field without losing the suffix.
    return string.format("%s_%d_%03d", tostring(author or "Player"),
        tonumber(time()) % 1000000, math.random(0, 999))
end

-- ---------------------------------------------------------------------------
-- Outbound queue: every packet is paced so a large guild never gets a burst.
-- ---------------------------------------------------------------------------

local function EnqueueOutbound(payload, channel, target, delay)
    if not payload or payload == "" or not channel then return end
    if string.len(payload) > MAX_PAYLOAD then
        payload = string.sub(payload, 1, MAX_PAYLOAD)
    end
    if #outboundQueue >= OUTBOUND_MAX then
        table.remove(outboundQueue, 1)
    end
    table.insert(outboundQueue, {
        payload = payload,
        channel = channel,
        target = target,
        at = GetTime() + (delay or 0),
    })
end

local function Broadcast(payload, delay)
    if IsInGuild() then
        EnqueueOutbound(payload, "GUILD", nil, delay)
    end
    if GetNumRaidMembers() > 0 then
        EnqueueOutbound(payload, "RAID", nil, delay)
    elseif GetNumPartyMembers() > 0 then
        EnqueueOutbound(payload, "PARTY", nil, delay)
    end
end

local function BroadcastGroupOnly(payload, delay)
    if GetNumRaidMembers() > 0 then
        EnqueueOutbound(payload, "RAID", nil, delay)
        return true
    elseif GetNumPartyMembers() > 0 then
        EnqueueOutbound(payload, "PARTY", nil, delay)
        return true
    end
    return false
end

-- Directed packets (join requests, invites) must reach exactly one player.
-- Addon whispers are invisible, binary-safe and not level restricted, so they
-- work for under-15 members where visible whisper rules may not.
local function Whisper(target, payload, delay)
    if not target or target == "" then return end
    if target == (UnitName("player") or "") then return end
    EnqueueOutbound(payload, "WHISPER", target, delay)
end

-- ---------------------------------------------------------------------------
-- Wire payloads.  Field lengths are budgeted so a full packet stays under 255.
-- ---------------------------------------------------------------------------

local function BuildDungeonPayload(listing)
    local _, myRace = UnitRace("player")
    return table.concat({
        "D",
        SanitizeField(listing.id, 36),
        SanitizeField(listing.author, 24),
        SanitizeField(listing.authorClass, 14),
        tostring(listing.authorLevel or UnitLevel("player") or 0),
        SanitizeField(listing.dungeon, 40),
        SanitizeField(listing.difficulty, 16),
        SanitizeField(listing.listingType, 8),
        SanitizeField(listing.rolesText, 24),
        SanitizeField(listing.note, 40),
        tostring(listing.updatedAt or time()),
        tostring(listing.listedAt or listing.updatedAt or time()),
        SanitizeField(listing.authorRace or myRace or "", 14),
    }, WIRE_DELIM)
end

local function BuildWorldPayload(listing)
    local _, myRace = UnitRace("player")
    return table.concat({
        "W",
        SanitizeField(listing.id, 36),
        SanitizeField(listing.author, 24),
        SanitizeField(listing.authorClass, 14),
        tostring(listing.authorLevel or UnitLevel("player") or 0),
        SanitizeField(listing.questOrActivity, 38),
        SanitizeField(listing.zone, 26),
        SanitizeField(listing.groupSize, 16),
        SanitizeField(listing.rolesText, 18),
        SanitizeField(listing.note, 34),
        tostring(listing.updatedAt or time()),
        tostring(listing.listedAt or listing.updatedAt or time()),
        SanitizeField(listing.authorRace or myRace or "", 14),
    }, WIRE_DELIM)
end

function ns.SaveOwnListings()
    if not WanderersAlmanacCharDB then return end
    local now = time()
    local ownD = {}
    local ownW = {}
    for _, item in ipairs(ns.DungeonListings) do
        if item.isOwn and (now - (item.updatedAt or now)) < LISTING_TTL then
            table.insert(ownD, item)
        end
    end
    for _, item in ipairs(ns.WorldListings) do
        if item.isOwn and (now - (item.updatedAt or now)) < LISTING_TTL then
            table.insert(ownW, item)
        end
    end
    WanderersAlmanacCharDB.ownListings = { dungeons = ownD, world = ownW }
end

function ns.PruneExpiredListings()
    local now = time()
    local changed = false
    for i = #ns.DungeonListings, 1, -1 do
        local item = ns.DungeonListings[i]
        if item.updatedAt and (now - item.updatedAt) > LISTING_TTL then
            ns.Interests[ListingKey(item)] = nil
            table.remove(ns.DungeonListings, i)
            changed = true
        end
    end
    for i = #ns.WorldListings, 1, -1 do
        local item = ns.WorldListings[i]
        if item.updatedAt and (now - item.updatedAt) > LISTING_TTL then
            ns.Interests[ListingKey(item)] = nil
            table.remove(ns.WorldListings, i)
            changed = true
        end
    end
    if changed then ns.SaveInterests() end
end

local function SortListingsNewestFirst(list)
    table.sort(list, function(a, b)
        return (a.updatedAt or 0) > (b.updatedAt or 0)
    end)
end

local function UpsertDungeon(entry)
    ns.DungeonListings = ns.DungeonListings or {}
    local me = UnitName("player")
    entry.updatedAt = tonumber(entry.updatedAt) or time()
    entry.listedAt = tonumber(entry.listedAt) or entry.updatedAt
    entry.isOwn = (entry.author == me)
    if entry.isOwn then entry.source = "You" end

    for i, item in ipairs(ns.DungeonListings) do
        local sameId = entry.id and entry.id ~= "" and item.id == entry.id
        local sameKey = (item.author == entry.author and item.dungeon == entry.dungeon)
        if sameId or sameKey then
            if (entry.updatedAt or 0) >= (item.updatedAt or 0) then
                local originalListed = tonumber(item.listedAt) or tonumber(item.updatedAt) or entry.listedAt
                entry.listedAt = math.min(originalListed, entry.listedAt)
                ns.DungeonListings[i] = entry
                SortListingsNewestFirst(ns.DungeonListings)
            end
            return
        end
    end
    table.insert(ns.DungeonListings, 1, entry)
    SortListingsNewestFirst(ns.DungeonListings)
    if #ns.DungeonListings > 50 then table.remove(ns.DungeonListings) end
end

local function UpsertWorld(entry)
    ns.WorldListings = ns.WorldListings or {}
    local me = UnitName("player")
    entry.updatedAt = tonumber(entry.updatedAt) or time()
    entry.listedAt = tonumber(entry.listedAt) or entry.updatedAt
    entry.isOwn = (entry.author == me)
    if entry.isOwn then entry.source = "You" end

    for i, item in ipairs(ns.WorldListings) do
        local sameId = entry.id and entry.id ~= "" and item.id == entry.id
        local sameKey = (item.author == entry.author and item.questOrActivity == entry.questOrActivity)
        if sameId or sameKey then
            if (entry.updatedAt or 0) >= (item.updatedAt or 0) then
                local originalListed = tonumber(item.listedAt) or tonumber(item.updatedAt) or entry.listedAt
                entry.listedAt = math.min(originalListed, entry.listedAt)
                ns.WorldListings[i] = entry
                SortListingsNewestFirst(ns.WorldListings)
            end
            return
        end
    end
    table.insert(ns.WorldListings, 1, entry)
    SortListingsNewestFirst(ns.WorldListings)
    if #ns.WorldListings > 50 then table.remove(ns.WorldListings) end
end

local function RemoveDungeonByAuthorAndId(author, id)
    for i = #ns.DungeonListings, 1, -1 do
        local item = ns.DungeonListings[i]
        if item.author == author and (not id or id == "" or item.id == id) then
            ns.Interests[ListingKey(item)] = nil
            table.remove(ns.DungeonListings, i)
        end
    end
end

local function RemoveWorldByAuthorAndId(author, id)
    for i = #ns.WorldListings, 1, -1 do
        local item = ns.WorldListings[i]
        if item.author == author and (not id or id == "" or item.id == id) then
            ns.Interests[ListingKey(item)] = nil
            table.remove(ns.WorldListings, i)
        end
    end
end

local function FindListingByKey(key)
    if not key or key == "" then return nil end
    for _, item in ipairs(ns.DungeonListings) do
        if ListingKey(item) == key then return item, "dungeon" end
    end
    for _, item in ipairs(ns.WorldListings) do
        if ListingKey(item) == key then return item, "world" end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- Structured join requests ("ask to join").  Sent as invisible addon
-- whispers, so it works identically for any level and never touches chat.
-- ---------------------------------------------------------------------------

-- Keep a bucket from growing without bound: drop stale asks first, then the
-- oldest overflow if a listing somehow collected a crowd.
local function PruneInterestBucket(bucket, now)
    if not bucket then return end
    local names = {}
    for name, entry in pairs(bucket) do
        if type(entry) ~= "table" or not entry.at or (now - entry.at) > INTEREST_TTL then
            bucket[name] = nil
        else
            table.insert(names, name)
        end
    end
    if #names > INTEREST_MAX_PER_LISTING then
        table.sort(names, function(a, b)
            return (bucket[a].at or 0) < (bucket[b].at or 0)
        end)
        for i = 1, #names - INTEREST_MAX_PER_LISTING do
            bucket[names[i]] = nil
        end
    end
end

function ns.SaveInterests()
    if not WanderersAlmanacCharDB then return end
    local now = time()
    local save = {}
    for key, bucket in pairs(ns.Interests) do
        PruneInterestBucket(bucket, now)
        if next(bucket) then
            local copy = {}
            for name, entry in pairs(bucket) do copy[name] = entry end
            save[key] = copy
        end
    end
    WanderersAlmanacCharDB.interests = save
end

-- Called on first use and on login; a fresh Lua state resets the flag, so a
-- /reload restores whatever the last save wrote.
function ns.RestoreInterests(force)
    if interestsLoaded and not force then return end
    interestsLoaded = true
    ns.Interests = ns.Interests or {}
    if not WanderersAlmanacCharDB or type(WanderersAlmanacCharDB.interests) ~= "table" then return end
    local now = time()
    for key, saved in pairs(WanderersAlmanacCharDB.interests) do
        if type(saved) == "table" then
            local bucket = {}
            for name, entry in pairs(saved) do
                if type(entry) == "table" and entry.at and (now - entry.at) <= INTEREST_TTL then
                    entry.name = entry.name or name
                    bucket[name] = entry
                end
            end
            PruneInterestBucket(bucket, now)
            if next(bucket) then ns.Interests[key] = bucket end
        end
    end
end

function ns.GetInterests(listing)
    ns.RestoreInterests()
    local bucket = ns.Interests[ListingKey(listing)]
    local out = {}
    if not bucket then return out end
    for _, entry in pairs(bucket) do
        table.insert(out, entry)
    end
    table.sort(out, function(a, b)
        return (a.at or 0) < (b.at or 0)
    end)
    return out
end

function ns.GetInterestCount(listing)
    ns.RestoreInterests()
    local bucket = ns.Interests[ListingKey(listing)]
    if not bucket then return 0 end
    local n = 0
    for _ in pairs(bucket) do n = n + 1 end
    return n
end

function ns.HasRecentlyAsked(listing)
    if not listing then return false end
    local at = lastJoinNoticeAt[ListingKey(listing)]
    return at ~= nil and (GetTime() - at) < JOIN_REQUEST_COOLDOWN
end

function ns.RemoveInterest(listing, playerName)
    local bucket = ns.Interests[ListingKey(listing)]
    if bucket and playerName then bucket[playerName] = nil end
    ns.SaveInterests()
    ScheduleRefresh()
end

function ns.ClearInterests(listing)
    ns.Interests[ListingKey(listing)] = nil
    ns.SaveInterests()
end

function ns.RequestJoin(listing)
    if not listing or not listing.author then return false end
    local me = UnitName("player")
    if not me or listing.author == me then return false end

    local key = ListingKey(listing)
    local now = GetTime()
    if lastJoinNoticeAt[key] and (now - lastJoinNoticeAt[key]) < JOIN_REQUEST_COOLDOWN then
        print("|cfff59e0bWanderer's Almanac:|r You already asked about that call. Give it a moment.")
        return false
    end
    lastJoinNoticeAt[key] = now

    local _, engClass = UnitClass("player")
    local _, engRace = UnitRace("player")
    local role = (ns.GetPlayerPrimaryRole and ns.GetPlayerPrimaryRole()) or "Any"
    local payload = table.concat({
        "J",
        SanitizeField(key, 40),
        SanitizeField(role, 12),
        tostring(UnitLevel("player") or 1),
        SanitizeField(engClass, 14),
        SanitizeField(listing.dungeon or listing.questOrActivity, 40),
        SanitizeField(engRace or "", 14),
    }, WIRE_DELIM)

    Whisper(listing.author, payload)
    print("|cfff59e0bWanderer's Almanac:|r Asked " .. tostring(listing.author) ..
        " to group. They will see it on their board (no chat needed).")
    return true
end

function ns.SendInviteAck(listing, playerName)
    if not listing or not playerName then return end
    local payload = table.concat({
        "A",
        SanitizeField(ListingKey(listing), 40),
        SanitizeField(UnitName("player") or "Player", 24),
        SanitizeField(playerName, 24),
    }, WIRE_DELIM)
    Whisper(playerName, payload)
end

-- ---------------------------------------------------------------------------
-- Silent profile probe ("who is this player?").
--
-- Level/race/class of a name that is not your target/group member cannot be
-- queried from the 3.3.5 client.  The one client that always knows is that
-- player's own, so we ask over an invisible addon message.  Their Almanac
-- replies with a tiny P packet; nothing appears in any chat frame.  Offline
-- players simply do not answer, and the guild roster still supplies class +
-- level, so the ledger fills in as much as the server allows.
-- ---------------------------------------------------------------------------

function ns.QueryPlayerProfile(name, direct)
    local short = (ns.ShortPlayerName and ns.ShortPlayerName(name)) or SanitizeField(name, 24)
    if not short or short == "" then return nil end

    local known = ns.LookupProfile and ns.LookupProfile(short) or nil
    if known and known.race then return known end

    local now = GetTime()
    local key = string.lower(short)
    if lastProfileQueryAt[key] and (now - lastProfileQueryAt[key]) < PROFILE_QUERY_COOLDOWN then
        return nil
    end
    lastProfileQueryAt[key] = now

    local payload = table.concat({
        "Q",
        SanitizeField(short, 24),
        SanitizeField(UnitName("player") or "Player", 24),
    }, WIRE_DELIM)

    -- A direct whisper reaches exactly one client.  Otherwise broadcast: we do
    -- not know which guildmate behind that name owns the character.
    if direct then
        Whisper(short, payload)
    else
        Broadcast(payload)
    end

    if ns.RequestGuildRoster then ns.RequestGuildRoster() end
    return nil
end

-- ---------------------------------------------------------------------------
-- Shared Guild Peer Ratings (R / RQ over silent GUILD / PARTY / RAID / WHISPER)
-- ---------------------------------------------------------------------------
local lastRatingBroadcastAt = {}
local lastRatingQueryAt = {}

function ns.BroadcastPlayerRating(targetName, standing, score, note)
    local hc = ns.GetHCSettings and ns.GetHCSettings()
    if hc and not hc.shareRatings then return false end
    local shortTarget = (ns.ShortPlayerName and ns.ShortPlayerName(targetName)) or SanitizeField(targetName, 24)
    if shortTarget == "" then return false end
    local key = string.lower(shortTarget)
    local now = GetTime()
    if lastRatingBroadcastAt[key] and (now - lastRatingBroadcastAt[key]) < 5 then return false end
    lastRatingBroadcastAt[key] = now

    local payload = table.concat({
        "R",
        SanitizeField(shortTarget, 24),
        SanitizeField(standing or "Ally", 12),
        tostring(tonumber(score) or 0),
        SanitizeField(note or "", 64),
        tostring(time()),
    }, WIRE_DELIM)
    Broadcast(payload)
    return true
end

function ns.QueryPeerRatings(targetName)
    local shortTarget = (ns.ShortPlayerName and ns.ShortPlayerName(targetName)) or SanitizeField(targetName, 24)
    if shortTarget == "" then return false end
    local key = string.lower(shortTarget)
    local now = GetTime()
    if lastRatingQueryAt[key] and (now - lastRatingQueryAt[key]) < 60 then return false end
    lastRatingQueryAt[key] = now

    local payload = table.concat({
        "RQ",
        SanitizeField(shortTarget, 24),
    }, WIRE_DELIM)
    Broadcast(payload)
    return true
end

local lastReadinessSendAt = 0
local lastReadinessReqAt = 0

local function BuildReadinessPayload()
    if not ns.GetPrePullReadiness then return nil end
    local r = ns.GetPrePullReadiness()
    local _, engClass = UnitClass("player")
    return table.concat({
        "RDY",
        r.hearthReady and "1" or "0",
        tostring(tonumber(r.hearthRemain) or 0),
        tostring(tonumber(r.potionCount) or 0),
        SanitizeField(r.escapeName or "Escape", 20),
        r.escapeReady and "1" or "0",
        tostring(tonumber(r.escapeRemain) or 0),
        tostring(tonumber(r.durabilityPct) or 100),
        SanitizeField(engClass or "WARRIOR", 14),
    }, WIRE_DELIM)
end

function ns.BroadcastPartyReadiness(force)
    if (GetNumRaidMembers() or 0) == 0 and (GetNumPartyMembers() or 0) == 0 then
        return false
    end
    local now = GetTime()
    if not force and (now - lastReadinessSendAt) < 8 then return false end
    local payload = BuildReadinessPayload()
    if not payload then return false end
    lastReadinessSendAt = now
    return BroadcastGroupOnly(payload, force and 0 or 0.3)
end

function ns.RequestPartyReadiness()
    if (GetNumRaidMembers() or 0) == 0 and (GetNumPartyMembers() or 0) == 0 then
        return false
    end
    local now = GetTime()
    if (now - lastReadinessReqAt) >= 6 then
        lastReadinessReqAt = now
        BroadcastGroupOnly("RDYQ", 0)
    end
    ns.BroadcastPartyReadiness(true)
    return true
end

-- ---------------------------------------------------------------------------
-- Public broadcasts
-- ---------------------------------------------------------------------------

function ns.BroadcastDungeonListing(listing)
    local now = time()
    local _, engRace = UnitRace("player")
    listing.author = listing.author or UnitName("player") or "Player"
    listing.authorRace = listing.authorRace or engRace
    listing.id = listing.id or BuildListingId(listing.author)
    listing.listedAt = listing.listedAt or now
    listing.updatedAt = now
    listing.isOwn = true
    UpsertDungeon(listing)
    ns.SaveOwnListings()
    Broadcast(BuildDungeonPayload(listing))
end

function ns.BroadcastWorldListing(listing)
    local now = time()
    local _, engRace = UnitRace("player")
    listing.author = listing.author or UnitName("player") or "Player"
    listing.authorRace = listing.authorRace or engRace
    listing.id = listing.id or BuildListingId(listing.author)
    listing.listedAt = listing.listedAt or now
    listing.updatedAt = now
    listing.isOwn = true
    UpsertWorld(listing)
    ns.SaveOwnListings()
    Broadcast(BuildWorldPayload(listing))
end

function ns.BroadcastRemoveDungeon(listing)
    if not listing then return end
    ns.Interests[ListingKey(listing)] = nil
    ns.SaveInterests()
    local payload = table.concat({
        "RD",
        SanitizeField(listing.id, 36),
        SanitizeField(listing.author or UnitName("player"), 24),
    }, WIRE_DELIM)
    Broadcast(payload)
    ns.SaveOwnListings()
end

function ns.BroadcastRemoveWorld(listing)
    if not listing then return end
    ns.Interests[ListingKey(listing)] = nil
    ns.SaveInterests()
    local payload = table.concat({
        "RW",
        SanitizeField(listing.id, 36),
        SanitizeField(listing.author or UnitName("player"), 24),
    }, WIRE_DELIM)
    Broadcast(payload)
    ns.SaveOwnListings()
end

function ns.GetSyncStatusText()
    local live = #ns.DungeonListings + #ns.WorldListings
    local mode = "Solo"
    if IsInGuild() then
        mode = "Guild"
    elseif GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0 then
        mode = "Group"
    end
    return string.format("%s Sync · %d live", mode, live)
end

function ns.RequestCatchUpSync(isManual)
    local now = GetTime()
    local cooldown = isManual and MANUAL_SYNC_COOLDOWN or AUTO_SYNC_COOLDOWN
    if (now - lastSyncRequestAt) < cooldown then
        if isManual then
            local waitSec = math.ceil(cooldown - (now - lastSyncRequestAt))
            print("|cfff59e0bWanderer's Almanac:|r Sync just ran; next manual sync in " .. tostring(waitSec) .. "s.")
        end
        return false
    end
    lastSyncRequestAt = now

    local me = UnitName("player") or "Player"
    Broadcast("REQ" .. WIRE_DELIM .. SanitizeField(me, 24))

    if isManual then
        if IsInGuild() then
            print("|cfff59e0bWanderer's Almanac:|r Requested a silent guild sync.")
        elseif GetNumPartyMembers() > 0 or GetNumRaidMembers() > 0 then
            print("|cfff59e0bWanderer's Almanac:|r Requested a silent group sync.")
        else
            print("|cfff59e0bWanderer's Almanac:|r Join a guild or group to sync listings.")
        end
    end
    return true
end

-- Hardcore-safe chat posting.  This is the ONLY visible chat path and it is
-- always a deliberate button press.  Never posts to WorldChat.
function ns.PostToChatChannel(text, targetChannel)
    local safeText = tostring(text or ""):gsub("|", "/")
    if targetChannel == "GUILD" then
        if IsInGuild() then
            SendChatMessage(safeText, "GUILD")
            return true
        end
        return false
    elseif targetChannel == "GROUP" then
        if GetNumRaidMembers() > 0 then
            SendChatMessage(safeText, "RAID")
            return true
        elseif GetNumPartyMembers() > 0 then
            SendChatMessage(safeText, "PARTY")
            return true
        end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- Receive path
-- ---------------------------------------------------------------------------

local function QueueCatchUpReplies(requester)
    local me = UnitName("player")
    if not requester or requester == "" or requester == me then return end

    local nowTick = GetTime()
    if lastCatchUpTo[requester] and (nowTick - lastCatchUpTo[requester]) < 60 then
        return
    end
    lastCatchUpTo[requester] = nowTick

    -- Only our own listings are relayed, and only a handful, so one login in a
    -- large guild never triggers a full re-broadcast from every online member.
    local jobs = {}
    for _, item in ipairs(ns.DungeonListings) do
        if item.isOwn then table.insert(jobs, { item = item, build = BuildDungeonPayload }) end
    end
    for _, item in ipairs(ns.WorldListings) do
        if item.isOwn then table.insert(jobs, { item = item, build = BuildWorldPayload }) end
    end

    local startDelay = 1.0 + math.random() * 3.0
    for i = 1, math.min(#jobs, CATCHUP_MAX) do
        Whisper(requester, jobs[i].build(jobs[i].item), startDelay + (i - 1) * 0.5)
    end
end

local function HandleProtocolPayload(body, sender, sourceLabel)
    if not body or body == "" then return end
    local me = UnitName("player")
    local delim = string.find(body, WIRE_DELIM, 1, true) and WIRE_DELIM or "|"
    local kind, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12 = strsplit(delim, body)
    ns.RestoreInterests()

    if kind == "REQ" then
        -- Trust the envelope, never the self-reported name inside the packet.
        local requester = sender
        if not requester or requester == "" or requester == "Unknown" then
            requester = f1
        end
        QueueCatchUpReplies(requester)
        return
    elseif kind == "RD" then
        local id, author = f1, f2
        if sender ~= author and sender ~= me then return end
        RemoveDungeonByAuthorAndId(author or sender, id)
        ScheduleRefresh()
        return
    elseif kind == "RW" then
        local id, author = f1, f2
        if sender ~= author and sender ~= me then return end
        RemoveWorldByAuthorAndId(author or sender, id)
        ScheduleRefresh()
        return
    elseif kind == "R" then
        -- Envelope-authenticated guild/party peer rating: 1 vote per sender
        local rater = ns.ShortPlayerName and ns.ShortPlayerName(sender) or sender
        local myShort = ns.ShortPlayerName and ns.ShortPlayerName(me) or me
        if not rater or rater == "" or string.lower(rater) == string.lower(myShort or "") then return end
        local targetName, standing, score, note, ts = f1, f2, f3, f4, f5
        if targetName and targetName ~= "" and ns.RecordPeerRating then
            if ns.RecordPeerRating(targetName, rater, standing, tonumber(score) or 0, note or "", tonumber(ts) or time()) then
                ScheduleRefresh()
            end
        end
        return
    elseif kind == "RQ" then
        local hc = ns.GetHCSettings and ns.GetHCSettings()
        if hc and not hc.shareRatings then return end
        local targetName = f1
        if not targetName or targetName == "" or not sender or sender == "" or sender == me then return end
        local entry = ns.FindJournalEntry and ns.FindJournalEntry(targetName)
        if entry and (entry.hasBeenRated or (entry.standing and entry.standing ~= "Ally") or (entry.score and entry.score ~= 0)) then
            local latestNote = (entry.notes and entry.notes[1] and entry.notes[1].text) or ""
            local reply = table.concat({
                "R",
                SanitizeField(entry.name or targetName, 24),
                SanitizeField(entry.standing or "Ally", 12),
                tostring(tonumber(entry.score) or 0),
                SanitizeField(latestNote, 64),
                tostring(time()),
            }, WIRE_DELIM)
            Whisper(sender, reply, 0.3 + math.random() * 0.8)
        end
        return
    elseif kind == "RDY" then
        -- Silent party/raid Pre-Pull Readiness snapshot authenticated by sender envelope
        if sourceLabel ~= "PARTY" and sourceLabel ~= "RAID" and sourceLabel ~= "WHISPER" then return end
        local who = ns.ShortPlayerName and ns.ShortPlayerName(sender) or sender
        local myShort = ns.ShortPlayerName and ns.ShortPlayerName(me) or me
        if not who or who == "" or string.lower(who) == string.lower(myShort or "") then return end
        if ns.RecordPartyReadiness then
            ns.RecordPartyReadiness(who, {
                hearthReady = (f1 == "1"),
                hearthRemain = tonumber(f2) or 0,
                potionCount = tonumber(f3) or 0,
                escapeName = (f4 and f4 ~= "") and f4 or "Escape",
                escapeReady = (f5 == "1"),
                escapeRemain = tonumber(f6) or 0,
                durabilityPct = tonumber(f7) or 100,
                class = (f8 and f8 ~= "") and f8 or "WARRIOR",
            })
            ScheduleRefresh()
        end
        return
    elseif kind == "RDYQ" then
        if not sender or sender == "" or sender == me then return end
        if (GetNumRaidMembers() or 0) == 0 and (GetNumPartyMembers() or 0) == 0 then return end
        local reply = BuildReadinessPayload()
        if reply then
            BroadcastGroupOnly(reply, 0.2 + math.random() * 0.6)
        end
        return
    elseif kind == "J" then
        -- Structured "I want in" ping.  Only the listing author acts on it, so a
        -- stray broadcast can never make the whole guild record an interest.
        local key, role, lvl, cls, label, engRace = f1, f2, f3, f4, f5, f6
        if not key or key == "" or sender == me then return end
        local listing = FindListingByKey(key)
        if not listing then return end
        if listing.author ~= me and not listing.isOwn then return end
        local normRace = (ns.NormalizeRaceToken and ns.NormalizeRaceToken(engRace)) or nil
        local bucket = ns.Interests[key]
        if not bucket then
            bucket = {}
            ns.Interests[key] = bucket
        end
        bucket[sender] = {
            name = sender,
            role = (role and role ~= "") and role or "Any",
            level = tonumber(lvl) or 0,
            class = (cls and cls ~= "") and cls or "WARRIOR",
            race = normRace,
            label = label or "",
            at = time(),
        }
        if ns.RememberProfile then
            ns.RememberProfile(sender, {
                race = normRace,
                class = (cls and cls ~= "") and cls or nil,
                level = tonumber(lvl) or 0,
            }, "Almanac")
        end
        local nowEpoch = time()
        local lastNotice = lastJoinNoticeAt["notice_" .. sender] or 0
        if (nowEpoch - lastNotice) >= JOIN_NOTICE_GAP then
            lastJoinNoticeAt["notice_" .. sender] = nowEpoch
            print("|cfff59e0bWanderer's Almanac:|r " .. sender .. " wants to join your " ..
                (listing.dungeon or listing.questOrActivity or "group") .. " group (" .. bucket[sender].role .. ").")
        end
        ns.SaveInterests()
        ScheduleRefresh()
        if not normRace and ns.QueryPlayerProfile then
            ns.QueryPlayerProfile(sender, true)
        end
        return
    elseif kind == "A" then
        -- Invite confirmation; only the named target should be told.
        local inviter, target = f2, f3
        if target and target ~= "" and target ~= me then return end
        if inviter and inviter ~= "" and inviter ~= me then
            print("|cfff59e0bWanderer's Almanac:|r " .. inviter .. " invited you to a group.")
        end
        return
    elseif kind == "X" then
        local key = f1
        if key and ns.Interests[key] then
            ns.Interests[key][sender] = nil
            ns.SaveInterests()
            ScheduleRefresh()
        end
        return
    elseif kind == "Q" then
        -- "What race/class/level is <name>?"  Only that player's own client
        -- answers, so no one else's identity is ever guessed or spoofed.
        local wanted, requester = f1, f2
        if not wanted or wanted == "" or sender == me then return end
        local short = (ns.ShortPlayerName and ns.ShortPlayerName(wanted)) or wanted
        local myShort = (ns.ShortPlayerName and ns.ShortPlayerName(me)) or me
        if string.lower(short) ~= string.lower(myShort) then return end

        local _, engRace = UnitRace("player")
        local _, engClass = UnitClass("player")
        local replyTo = (requester and requester ~= "") and requester or sender
        if not replyTo or replyTo == "" then return end
        Whisper(replyTo, table.concat({
            "P",
            SanitizeField(UnitName("player") or short, 24),
            SanitizeField(engRace or "", 14),
            SanitizeField(engClass or "", 14),
            tostring(UnitLevel("player") or 0),
            tostring(UnitSex("player") or 0),
        }, WIRE_DELIM))
        return
    elseif kind == "P" then
        -- Self-reported profile reply.  Trust the envelope: only accept it
        -- when the sender *is* the player whose profile is being described.
        local pname, race, cls, lvl, sex = f1, f2, f3, f4, f5
        if not pname or pname == "" then return end
        local shortSender = (ns.ShortPlayerName and ns.ShortPlayerName(sender)) or sender
        if string.lower(shortSender) ~= string.lower(pname) then return end
        if ns.RememberProfile then
            ns.RememberProfile(pname, {
                race = race,
                class = cls,
                level = tonumber(lvl) or 0,
                sex = tonumber(sex) or 0,
            }, "Almanac")
        end
        return
    end

    if sender == me then return end

    local displaySource = "Almanac"
    if sourceLabel == "GUILD" then
        displaySource = "Guild"
    elseif sourceLabel == "PARTY" or sourceLabel == "RAID" then
        displaySource = "Group"
    elseif sourceLabel == "WHISPER" then
        displaySource = "Almanac Sync"
    end

    if kind == "D" then
        local id, author, cls, lvl, dungeon, diff, ltype, roles, note, ts, listedTs, raceTok = f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12
        if not dungeon or dungeon == "" then return end
        local realAuthor = (author and author ~= "") and author or sender
        local normRace = (ns.NormalizeRaceToken and ns.NormalizeRaceToken(raceTok)) or nil
        if not normRace and ns.LookupProfile then
            local prof = ns.LookupProfile(realAuthor)
            if prof and prof.race then normRace = prof.race end
        end
        if ns.RememberProfile then
            ns.RememberProfile(realAuthor, {
                race = normRace,
                class = (cls and cls ~= "") and cls or nil,
                level = tonumber(lvl) or 0,
            }, "Almanac")
        end
        local updatedAt = tonumber(ts) or time()
        local listedAt = tonumber(listedTs) or updatedAt
        UpsertDungeon({
            id = id,
            author = realAuthor,
            authorClass = (cls and cls ~= "") and cls or "WARRIOR",
            authorLevel = tonumber(lvl) or 0,
            authorRace = normRace,
            dungeon = dungeon,
            difficulty = (diff and diff ~= "") and diff or "Normal",
            listingType = (ltype and ltype ~= "") and ltype or "LFM",
            rolesText = (roles and roles ~= "") and roles or "Any",
            note = note or "",
            source = displaySource,
            timestamp = date("%H:%M", listedAt),
            listedAt = listedAt,
            updatedAt = updatedAt,
            isOwn = false,
        })
        ScheduleRefresh()
    elseif kind == "W" then
        local id, author, cls, lvl, quest, zone, size, roles, note, ts, listedTs, raceTok = f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12
        if not quest or quest == "" then return end
        local realAuthor = (author and author ~= "") and author or sender
        local normRace = (ns.NormalizeRaceToken and ns.NormalizeRaceToken(raceTok)) or nil
        if not normRace and ns.LookupProfile then
            local prof = ns.LookupProfile(realAuthor)
            if prof and prof.race then normRace = prof.race end
        end
        if ns.RememberProfile then
            ns.RememberProfile(realAuthor, {
                race = normRace,
                class = (cls and cls ~= "") and cls or nil,
                level = tonumber(lvl) or 0,
                zone = (zone and zone ~= "" and zone ~= "Azeroth") and zone or nil,
            }, "Almanac")
        end
        local updatedAt = tonumber(ts) or time()
        local listedAt = tonumber(listedTs) or updatedAt
        UpsertWorld({
            id = id,
            author = realAuthor,
            authorClass = (cls and cls ~= "") and cls or "WARRIOR",
            authorLevel = tonumber(lvl) or 0,
            authorRace = normRace,
            questOrActivity = quest,
            zone = (zone and zone ~= "") and zone or "Azeroth",
            groupSize = (size and size ~= "") and size or "5-Man",
            rolesText = (roles and roles ~= "") and roles or "Any",
            note = note or "",
            source = displaySource,
            timestamp = date("%H:%M", listedAt),
            listedAt = listedAt,
            updatedAt = updatedAt,
            isOwn = false,
        })
        ScheduleRefresh()
    end
end

function ns.OnPlayerEnteringWorldComm()
    local firstEntry = (enteredWorldAt == 0)
    if firstEntry then
        enteredWorldAt = GetTime()
        nextHeartbeatAt = enteredWorldAt + HEARTBEAT_INTERVAL + math.random(0, HEARTBEAT_JITTER)
    end

    -- PLAYER_ENTERING_WORLD also fires on every zone change. Only restore and
    -- ask for a catch-up on the first entry of the session, or zoning would
    -- re-broadcast everything and ping the whole guild each time.
    if not firstEntry then return end

    -- Restore own active non-expired listings across /reload, then re-announce.
    if WanderersAlmanacCharDB and WanderersAlmanacCharDB.ownListings then
        local now = time()
        for _, item in ipairs(WanderersAlmanacCharDB.ownListings.dungeons or {}) do
            if (now - (item.updatedAt or 0)) < LISTING_TTL then
                item.isOwn = true
                item.source = "You"
                UpsertDungeon(item)
                Broadcast(BuildDungeonPayload(item))
            end
        end
        for _, item in ipairs(WanderersAlmanacCharDB.ownListings.world or {}) do
            if (now - (item.updatedAt or 0)) < LISTING_TTL then
                item.isOwn = true
                item.source = "You"
                UpsertWorld(item)
                Broadcast(BuildWorldPayload(item))
            end
        end
        ns.SaveOwnListings()
    end

    -- Restore today's asks too, so a /reload does not lose who is waiting.
    ns.RestoreInterests()
    local orphaned = false
    for key in pairs(ns.Interests) do
        if not FindListingByKey(key) then
            ns.Interests[key] = nil
            orphaned = true
        end
    end
    if orphaned then ns.SaveInterests() end

    if IsInGuild() then
        Broadcast("REQ" .. WIRE_DELIM .. SanitizeField(UnitName("player") or "Player", 24))
    end
end

local commFrame = CreateFrame("Frame")
commFrame:RegisterEvent("CHAT_MSG_ADDON")
commFrame:RegisterEvent("CHAT_MSG_GUILD")

local commAcc = 0
local lastPruneAt = 0

commFrame:SetScript("OnUpdate", function(self, elapsed)
    commAcc = commAcc + elapsed
    if commAcc < 0.2 then return end
    commAcc = 0

    local now = GetTime()

    -- Paced drain of the outbound queue (honours per-job delays).
    if #outboundQueue > 0 and now >= outboundReadyAt then
        local pick = nil
        for i = 1, #outboundQueue do
            if now >= (outboundQueue[i].at or 0) then
                pick = i
                break
            end
        end
        if pick then
            local job = table.remove(outboundQueue, pick)
            local ok, err = pcall(SendAddonMessage, PREFIX, job.payload, job.channel, job.target)
            if not ok and not sendErrorShown then
                sendErrorShown = true
                print("|cfff59e0bWanderer's Almanac:|r Sync send failed: " .. tostring(err))
            end
            outboundReadyAt = now + OUTBOUND_GAP
        end
    end

    -- Heartbeat keep-alive for active own listings, jittered per client.
    if enteredWorldAt > 0 and now >= nextHeartbeatAt then
        nextHeartbeatAt = now + HEARTBEAT_INTERVAL + math.random(0, HEARTBEAT_JITTER)
        local changed = false
        for _, item in ipairs(ns.DungeonListings) do
            if item.isOwn then
                item.updatedAt = time()
                Broadcast(BuildDungeonPayload(item))
                changed = true
            end
        end
        for _, item in ipairs(ns.WorldListings) do
            if item.isOwn then
                item.updatedAt = time()
                Broadcast(BuildWorldPayload(item))
                changed = true
            end
        end
        if changed then ns.SaveOwnListings() end
    end

    -- Prune expired listings every 60 seconds.
    if (now - lastPruneAt) >= 60 then
        lastPruneAt = now
        local beforeD, beforeW = #ns.DungeonListings, #ns.WorldListings
        ns.PruneExpiredListings()
        if #ns.DungeonListings ~= beforeD or #ns.WorldListings ~= beforeW then
            ScheduleRefresh()
        end
    end

    -- Flush one coalesced board redraw after a burst of incoming packets.
    if refreshPending and now >= refreshNotBefore then
        refreshPending = false
        if ns.RefreshActiveTab then ns.RefreshActiveTab() end
    end
end)

commFrame:SetScript("OnEvent", function(self, event, ...)
    local arg1, arg2, arg3, arg4 = ...

    if event == "CHAT_MSG_ADDON" then
        if arg1 ~= PREFIX then return end
        local body = arg2 or ""
        -- Tolerate packets from older builds that still carry the old wire prefix.
        if string.sub(body, 1, 4) == "WA1~" then
            body = string.sub(body, 5)
        end
        HandleProtocolPayload(body, arg4 or "Unknown", arg3 or "Addon")
        return
    end

    if event ~= "CHAT_MSG_GUILD" then return end

    -- Human-typed guild chat LFG/LFM notices are read (never written), so a
    -- guildmate who types in /g still shows up on the board.
    local msg = arg1 or ""
    local sender = arg2 or "Unknown"
    if sender == (UnitName("player") or "") then return end
    local lower = string.lower(msg)
    local isLfg = string.find(lower, "lfg", 1, true) or string.find(lower, "lfm", 1, true) or string.find(lower, "lf%d+m")
    if not isLfg then return end

    local engClass = "WARRIOR"
    local guid
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "string" and string.sub(v, 1, 7) == "Player-" then
            guid = v
            break
        end
    end
    if guid and GetPlayerInfoByGUID then
        local _, detectedClass = GetPlayerInfoByGUID(guid)
        if detectedClass and detectedClass ~= "" then
            engClass = detectedClass
        end
    end

    local matchedDungeon = nil
    for _, kw in ipairs(DUNGEON_KEYWORDS) do
        if kw ~= "lfg" and kw ~= "lfm" and string.find(lower, kw, 1, true) then
            matchedDungeon = kw
            break
        end
    end

    local prof = ns.LookupProfile and ns.LookupProfile(sender) or nil
    local authorLevel = (prof and tonumber(prof.level) and tonumber(prof.level) > 0) and tonumber(prof.level) or 0
    local authorRace = prof and prof.race or nil
    if (not authorRace or authorLevel <= 0) and ns.ResolvePlayerProfile then
        ns.ResolvePlayerProfile(sender, false)
    end
    local nowEpoch = time()
    if matchedDungeon then
        UpsertDungeon({
            author = sender,
            authorClass = engClass,
            authorLevel = authorLevel,
            authorRace = authorRace,
            dungeon = matchedDungeon:gsub("^%l", string.upper),
            difficulty = string.find(lower, "heroic", 1, true) and "Heroic" or "Normal",
            listingType = string.find(lower, "lfg", 1, true) and "LFG" or "LFM",
            rolesText = "See note",
            note = msg,
            source = "Guild Chat",
            timestamp = date("%H:%M", nowEpoch),
            listedAt = nowEpoch,
            updatedAt = nowEpoch,
        })
    elseif string.find(lower, "quest", 1, true) or string.find(lower, "elite", 1, true) or string.find(lower, "group", 1, true) then
        UpsertWorld({
            author = sender,
            authorClass = engClass,
            authorLevel = authorLevel,
            authorRace = authorRace,
            questOrActivity = "Open World / Quest",
            zone = GetRealZoneText() or "Northrend",
            groupSize = "5-Man",
            rolesText = "Any",
            note = msg,
            source = "Guild Chat",
            timestamp = date("%H:%M", nowEpoch),
            listedAt = nowEpoch,
            updatedAt = nowEpoch,
        })
    end
    ScheduleRefresh()
end)
