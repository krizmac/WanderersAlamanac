# Wanderer's Almanac

**Latest Version:** `v1.6.2` *(Updated 2026-12-14)*  
# Wanderer's Almanac

A pocket spellbook addon for World of Warcraft 3.3.5a (WotLK) built for Hardcore and social play. It gives you a quiet, addon-synced group board, a personal player notebook, and an automatic journey journal in one frame.

## What It Does

- **Groups & Dungeons:** Post and browse open-world group quests and dungeon/raid calls synced silently with other addon users and guildmates (never spams public WorldChat). Includes Hardcore safe level brackets and a Pre-Pull Readiness check for your Hearthstone, healing potions, class escape cooldown, and gear durability.
- **Players Ledger:** Automatically logs people you group with, lets you search or look up player info, add notes, and assign a personal standing (Reliable, Friend, Ally, or Caution) capped at one rating per player (-1 to +1). All ratings and notes stay private on your own client and can optionally show on player mouseover tooltips.
- **Journal:** Tracks your character's journey with automatic zone summaries, level and achievement milestones, manual pinned highlights, and automatic Close Call logs whenever you survive combat at 20% HP or lower.
- **Safety Settings:** Quick toggle menu in the top-right corner of the book for tooltip trust lines, Close Call auto-logging, and Self-Found mode.

## Installation

1. Download the release ZIP and extract it.
2. Copy the `WanderersAlmanac` folder into your WoW AddOns directory:
   `World of Warcraft/Interface/AddOns/WanderersAlmanac`
3. Make sure `WanderersAlmanac.toc` sits directly inside `Interface/AddOns/WanderersAlmanac/` (not inside a nested subfolder).
4. Launch the game or type `/reload`.

## Commands

- `/almanac` or `/wanderer` - Open or close the book (also available from the minimap button)
- `/almanac scale 0.75` - Resize the book (0.5 to 1.0)
- `/almanac pin <title>` - Pin a highlight at your current location
- `/almanac log` - Save your current zone session to the Journal
- `/almanac hc` - Print readiness stats and current settings in chat

## Changelog

### v1.6.2 (2026-12-14)
- Maintenance release.
