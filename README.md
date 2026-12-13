# Wanderer's Almanac

A leather-bound pocket book for **World of Warcraft 3.3.5a (Interface 30300)**.
Find a group, remember the people you ran with, and keep a scrapbook of the road.

Built for guild-internal grouping — including large hardcore guilds where low-level
members still need to post and answer calls without touching chat channels.

## What's inside

Four tabs, one book:

- **Groups** — open-world calls: elite quests, rares, bosses, farming runs.
- **Dungeons** — dungeon and heroic groups with role, difficulty, and notes.
- **Players** — the people you've grouped with, remembered by name, class, and level.
- **Journal** — an adventurer's log: zone sessions, party members, levels,
  achievements, notable loot, and LFG completions, with settings to auto-log
  party runs and milestones.

Plus an adventure **Scrapbook** of highlights and memories, a minimap book
button, and a `/almanac` command.

## The Guild Network

Calls are shared silently. There are **no custom chat channels**, and the addon
never writes to guild, party, or raid chat on its own.

- Listings travel as invisible addon messages over `GUILD`, `PARTY`, and `RAID`.
  They never appear in a chat frame.
- Addon messages are not level-gated on 3.3.5, so members **below level 15** can
  post, browse, ask, and invite exactly like everyone else.
- **Ask** sends a structured join request to the listing author as an invisible
  addon whisper; the author sees an `Asked (N)` roster and can invite with one
  click, which sends a confirmation back.
- Pending asks are saved per character, so a `/reload` or relog doesn't lose who
  is waiting.
- The only visible chat output is the **Post /Guild** button — and only when you
  press it yourself.

If a guildmate types "LFG"/"LFM" in guild chat, the addon reads that message
(read-only) so their call still shows up on the board.

## Under the hood

Designed to stay quiet in a guild of hundreds:

- One paced outbound queue (0.4 s between sends) with a bounded backlog.
- Jittered 15-minute keep-alive heartbeats instead of message storms.
- One catch-up request per login, never per zone change.
- Catch-up replies are limited to the responder's own active listings.
- Board redraws are coalesced during bursts (0.2 s debounce).
- Payloads are field-budgeted under the 255-byte addon-message cap
  (worst case ≈ 240 bytes), with `~`/`|`/newline sanitising.
- Listings expire after 45 minutes; asks older than that are pruned.

## Install

1. Copy the `WanderersAlmanac` folder into
   `World of Warcraft/Interface/AddOns/`.
2. Restart the client (or `/reload`).
3. Click the minimap book or type `/almanac`.

Both players need the addon for the Guild Network; addon messages reach
guildmates, party/raid members, or an online whisper target.

## Commands

- `/almanac` or `/wanderer` — open or close the book
- `/almanac pin <title>` — pin the current zone, map position, and party to the Journal
- `/almanac log` — summarise and record the current zone session now
- `/almanac help` — command list

## Notes and limits

- Asks are delivered live as addon whispers. If the author is offline, the ask
  can't be delivered — there is no server-side mailbox for addon messages.
- Guild chat is read for typed LFG/LFM notices but never written by the addon.
- No custom chat channels are created, joined, or used.
