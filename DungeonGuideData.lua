local _, ns = ...

-- Dungeon Guide: Entrance coords, Hardcore hazards, boss tips, and local TGA maps.
local MAP_DIR = "Interface\\AddOns\\WanderersAlmanac\\Textures\\Maps\\"
ns.MAP_UNDER_CONSTRUCTION_TEX = MAP_DIR .. "UnderConstruction"

ns.DUNGEON_MAPS = {
    ["Ragefire Chasm"] = {
        { label = "Ragefire Chasm", texture = MAP_DIR .. "RagefireChasm" },
    },
    ["Wailing Caverns"] = {
        { label = "Wailing Caverns", texture = MAP_DIR .. "WailingCaverns" },
    },
    ["The Deadmines"] = {
        { label = "Mast Room & Foundry", texture = MAP_DIR .. "Deadmines1" },
        { label = "Ironclad Cove", texture = MAP_DIR .. "Deadmines2" },
    },
    ["Shadowfang Keep"] = {
        { label = "The Courtyard", texture = MAP_DIR .. "ShadowfangKeep1" },
        { label = "Dining Hall", texture = MAP_DIR .. "ShadowfangKeep2" },
        { label = "The Vacant Den", texture = MAP_DIR .. "ShadowfangKeep3" },
        { label = "Lower Observatory", texture = MAP_DIR .. "ShadowfangKeep4" },
        { label = "Upper Observatory", texture = MAP_DIR .. "ShadowfangKeep5" },
        { label = "Wall Walk & Ramparts", texture = MAP_DIR .. "ShadowfangKeep6" },
    },
    ["Blackfathom Deeps"] = {
        { label = "The Pool of Ask'ar", texture = MAP_DIR .. "BlackfathomDeeps1" },
        { label = "Moonshrine Sanctum", texture = MAP_DIR .. "BlackfathomDeeps2" },
        { label = "The Forgotten Pool", texture = MAP_DIR .. "BlackfathomDeeps3" },
    },
    ["The Stockade"] = {
        { label = "The Stockade", texture = MAP_DIR .. "TheStockade" },
    },
    ["Gnomeregan"] = {
        { label = "The Hall of Gears", texture = MAP_DIR .. "Gnomeregan1" },
        { label = "The Dormitory", texture = MAP_DIR .. "Gnomeregan2" },
        { label = "Launch Bay", texture = MAP_DIR .. "Gnomeregan3" },
        { label = "Tinkers' Court", texture = MAP_DIR .. "Gnomeregan4" },
    },
    ["Razorfen Kraul"] = {
        { label = "Razorfen Kraul", texture = MAP_DIR .. "RazorfenKraul" },
    },
    ["Scarlet Monastery: Graveyard"] = {
        { label = "Graveyard", texture = MAP_DIR .. "SMGraveyard" },
    },
    ["Scarlet Monastery: Library"] = {
        { label = "Library", texture = MAP_DIR .. "SMLibrary" },
    },
    ["Scarlet Monastery: Armory"] = {
        { label = "Armory", texture = MAP_DIR .. "SMArmory" },
    },
    ["Scarlet Monastery: Cathedral"] = {
        { label = "Cathedral", texture = MAP_DIR .. "SMCathedral" },
    },
    ["Razorfen Downs"] = {
        { label = "Razorfen Downs", texture = MAP_DIR .. "RazorfenDowns" },
    },
    ["Uldaman"] = {
        { label = "Hall of the Keepers", texture = MAP_DIR .. "Uldaman1" },
        { label = "Khaz'goroth's Seat", texture = MAP_DIR .. "Uldaman2" },
        { label = "Outer Excavation", texture = MAP_DIR .. "Uldaman3" },
    },
    ["Zul'Farrak"] = {
        { label = "Zul'Farrak", texture = MAP_DIR .. "ZulFarrak" },
    },
    ["Maraudon"] = {
        { label = "All Wings & Subregions", texture = MAP_DIR .. "Maraudon" },
    },
    ["Sunken Temple"] = {
        { label = "Temple of Atal'Hakkar", texture = MAP_DIR .. "SunkenTemple" },
    },
    ["Blackrock Depths"] = {
        { label = "Detention Block", texture = MAP_DIR .. "BlackrockDepths1" },
        { label = "Shadowforge City", texture = MAP_DIR .. "BlackrockDepths2" },
    },
    ["Scholomance"] = {
        { label = "The Reliquary", texture = MAP_DIR .. "Scholomance1" },
        { label = "Chamber of Summoning", texture = MAP_DIR .. "Scholomance2" },
        { label = "The Headmaster's Study", texture = MAP_DIR .. "Scholomance3" },
        { label = "Barov Family Vault", texture = MAP_DIR .. "Scholomance4" },
    },
    ["Stratholme"] = {
        { label = "Crusader's Square (Live)", texture = MAP_DIR .. "Stratholme1" },
        { label = "The Gauntlet (Undead)", texture = MAP_DIR .. "Stratholme2" },
    },
    ["Hellfire Ramparts"] = {
        { label = "Hellfire Ramparts", texture = MAP_DIR .. "HellfireRamparts" },
    },
}

ns.DUNGEON_GUIDE_DATA = {
    ["Ragefire Chasm"] = {
        entranceZone = "Orgrimmar",
        entranceCoords = "Cleft of Shadow (52, 49)",
        hazards = {
            "Searing Blade Cultists cast Shadow Bolt and summon Voidwalkers; interrupt or pull back.",
            "Lava ledges around Taragaman and Jergosh can knock melee into lava if poorly positioned.",
            "Trogg packs near Oggleflint flee at low HP; pull around corners to avoid chaining.",
        },
        bosses = {
            { name = "Oggleflint", tip = "Clear surrounding troggs first so fleeing mobs do not pull extra packs." },
            { name = "Taragaman the Hungerer", tip = "Tank with backs away from the lava pit to avoid Uppercut knockbacks into fire." },
            { name = "Jergosh the Invoker", tip = "Interrupt Immolate and watch for Curse of Weakness on the tank." },
            { name = "Bazzalan", tip = "Simple tank-and-spank; cleanse or heal through Sinister Strike bleed spikes." },
        },
        defaultNotes = {
            "Pull Troggs back into the upper tunnel before engaging Oggleflint.",
        },
    },
    ["Wailing Caverns"] = {
        entranceZone = "The Barrens",
        entranceCoords = "Lushwater Oasis (46, 36)",
        hazards = {
            "Druids of the Fang cast Sleeping Fog and Healing Touch; interrupt heals and dispel sleep on the tank.",
            "Raptors and Deviate Ravagers flee at low HP into nearby caverns.",
            "Do not miss the jump over the chasm before Verdan the Everliving or you must walk back up.",
        },
        bosses = {
            { name = "Lady Anacondra / Lord Cobrahn / Pythas", tip = "Interrupt Healing Touch and Lightning Bolt; dispel Druid Sleep off the healer." },
            { name = "Lord Serpentis", tip = "Kill nearby adds first and interrupt Sleep so tank aggro never drops." },
            { name = "Verdan the Everliving", tip = "Hits very hard for this level bracket; top the tank to 100% before every swing." },
            { name = "Mutanus the Devourer", tip = "Stay near Naralex during escort waves; dispel Naralex's Nightmare immediately." },
        },
    },
    ["The Deadmines"] = {
        entranceZone = "Westfall",
        entranceCoords = "Moonbrook (42, 72)",
        hazards = {
            "Defias Pillagers and Taskmasters hit very hard with Fireball; pull back around doorways.",
            "Patrolling Goblin Engineers and Defias patrols spawn behind you after Rhahk'Zor and Gilnid.",
            "Watch the ramp on the ship; falling off into water can aggro extra pirates below.",
        },
        bosses = {
            { name = "Rhahk'Zor & Sneed", tip = "Clear surrounding miners; burn Sneed's Shredder then keep tank topped for Sneed's Disarm." },
            { name = "Mr. Smite", tip = "Stomps the whole party at 66% and 33% HP; heal everyone up before transitions." },
            { name = "Edwin VanCleef", tip = "CC or off-tank his stealth adds at 50% HP; keep healer away from VanCleef." },
        },
        defaultNotes = {
            "Check behind the group for patrol spawns after opening each heavy door.",
        },
    },
    ["Shadowfang Keep"] = {
        entranceZone = "Silverpine Forest",
        entranceCoords = "Pyrewood Village (44, 67)",
        hazards = {
            "Worgen and Lupine Horrors apply heavy bleeds; clear the courtyard carefully before pulling stairs.",
            "Son of Arugal elites patrol outside in Silverpine Forest on the walk in.",
            "Arugal's Mind Control makes a party member attack allies; CC or kite them until it fades.",
        },
        bosses = {
            { name = "Baron Silverlaine & Commander Springvale", tip = "Interrupt Springvale's Holy Light and kill his two guards first." },
            { name = "Wolf Master Nandos", tip = "Pull the side wolves first so you do not fight all packs at once." },
            { name = "Archmage Arugal", tip = "Line-of-sight Void Bolts behind pillars and poly or root anyone Mind Controlled." },
        },
    },
    ["Blackfathom Deeps"] = {
        entranceZone = "Ashenvale",
        entranceCoords = "Zoram Strand (14, 14)",
        hazards = {
            "Twilight casters chain Shadow Bolt and Frostbolt; pull around corners.",
            "Lighting all four braziers at once before Aku'mai spawns four wave packs at once; light ONE at a time!",
        },
        bosses = {
            { name = "Ghamoo-ra & Lady Sarevess", tip = "Spread for Forked Lightning on Sarevess and interrupt Slow or Frost Nova." },
            { name = "Twilight Lord Kelris", tip = "Interrupt Mind Blast and watch for Sleep on the tank; off-tank or kite if tank sleeps." },
            { name = "Aku'mai", tip = "Cleanse Poison Cloud stacks and keep melee behind the boss to avoid Frenzied Rage." },
        },
    },
    ["The Stockade"] = {
        entranceZone = "Stormwind City",
        entranceCoords = "The Canals (50, 67)",
        hazards = {
            "Prisoners flee into adjacent cells at low HP; slow or stun runners and pull back into the hallway.",
            "Bazil Thredd's wing has tight room layouts where knockbacks can pull extra packs.",
        },
        bosses = {
            { name = "Targorr the Dread & Kam Deepfury", tip = "Pull into the main corridor away from neighboring cells." },
            { name = "Hamhock & Dextren Ward", tip = "Dextren fears nearby players; clear the hallway completely before pulling him." },
            { name = "Bazil Thredd", tip = "Clear the room guards first and watch for Smoke Bomb stuns." },
        },
    },
    ["Gnomeregan"] = {
        entranceZone = "Dun Morogh",
        entranceCoords = "New Tinkertown (24, 39)",
        hazards = {
            "Alarm-o-Bots summon massive reinforcements if not killed immediately.",
            "Dismiss Hunter and Warlock pets BEFORE jumping off the parachute ledge or they will pull the entire lower floor!",
            "Dark Iron Land Mines explode quickly; sidestep them while kiting.",
        },
        bosses = {
            { name = "Crowd Pummeler 9-60", tip = "Stand with your back against a pillar to avoid knockback off the walkway." },
            { name = "Electrocutioner 6000", tip = "Spread out to limit Chain Lightning jumps." },
            { name = "Mekgineer Thermaplugg", tip = "Assign one ranged DPS to click bomb buttons and kill Walking Bombs before they detonate." },
        },
    },
    ["Razorfen Kraul"] = {
        entranceZone = "The Barrens",
        entranceCoords = "Southern Barrens (42, 89)",
        hazards = {
            "Quilboar Geomancers cast Fireball and summon totems; pull packs around corners.",
            "Bat packs near Agathelos and Charlga chain easily; clear the ledges before boss pulls.",
        },
        bosses = {
            { name = "Death Speaker Jargba & Overlord Ramtusk", tip = "Interrupt Dominate Mind on Jargba and cleave down Ramtusk guards first." },
            { name = "Agathelos the Raging", tip = "Hits hard during Frenzy and charges random targets; keep everyone topped." },
            { name = "Charlga Razorflank", tip = "Spread for Chain Lightning and dispel Mana Spike or Renew quickly." },
        },
    },
    ["Scarlet Monastery: Graveyard"] = {
        entranceZone = "Tirisfal Glades",
        entranceCoords = "Scarlet Monastery (85, 32)",
        hazards = {
            "Haunting Phantasms summon extra spirits; interrupt or burst them quickly.",
            "Clear the outer graveyard stones slowly so patrolling ghouls do not chain.",
        },
        bosses = {
            { name = "Interrogator Vishas", tip = "Simple tank-and-spank; dispel Shadow Word: Pain on the tank." },
            { name = "Bloodmage Thalnos", tip = "Move out of Flame Spike and interrupt Fire Nova." },
        },
    },
    ["Scarlet Monastery: Library"] = {
        entranceZone = "Tirisfal Glades",
        entranceCoords = "Scarlet Monastery (85, 32)",
        hazards = {
            "Scarlet Diviners and Gallants cast Arcane Explosion and heal; pull around hallway doorways.",
            "Hound packs flee at low HP; slow runners in the cloister courtyard.",
        },
        bosses = {
            { name = "Houndmaster Loksey", tip = "Kill his Bloodhounds first and keep the tank topped through Bloodlust." },
            { name = "Arcanist Doan", tip = "Run out of line of sight or back into the hall during Detonation (big AoE)!" },
        },
    },
    ["Scarlet Monastery: Armory"] = {
        entranceZone = "Tirisfal Glades",
        entranceCoords = "Scarlet Monastery (85, 32)",
        hazards = {
            "Scarlet Myrmidons enrage at low HP and hit very hard; focus them down one at a time.",
            "After Herod dies, a large wave of Scarlet Trainees rushes into the room; stay grouped and AoE.",
        },
        bosses = {
            { name = "Herod", tip = "Melee MUST run away during Whirlwind (he is magic-immune while spinning); watch for Frenzy at 40%." },
        },
    },
    ["Scarlet Monastery: Cathedral"] = {
        entranceZone = "Tirisfal Glades",
        entranceCoords = "Scarlet Monastery (85, 32)",
        hazards = {
            "Pulling Mograine before clearing the entire chapel pulls EVERY remaining Scarlet mob inside the room.",
            "Scarlet Chaplains heal for huge amounts; focus and interrupt them first.",
        },
        bosses = {
            { name = "High Inquisitor Fairbanks", tip = "Optional hidden boss; hits hard with Curse of Blood and Power Word: Shield." },
            { name = "Scarlet Commander Mograine & High Inquisitor Whitemane", tip = "Clear the entire chapel first. When Whitemane casts Deep Sleep, she resurrects Mograine; interrupt her heals and burn Whitemane first." },
        },
    },
    ["Razorfen Downs"] = {
        entranceZone = "The Barrens",
        entranceCoords = "Southern Barrens (48, 88)",
        hazards = {
            "Tuten'kash gong event spawns spider waves before the boss arrives; conserve mana between waves.",
            "The Spiral of Thorns has roaming skeletal patrols; watch behind you while climbing.",
        },
        bosses = {
            { name = "Tuten'kash & Mordresh Fire Eye", tip = "Cleanse Curse of Tuten'kash; AoE the skeletons in front of Mordresh before engaging him." },
            { name = "Glutton", tip = "Hits very hard during Frenzy and applies Disease Cloud; cleanse disease quickly." },
            { name = "Amnennar the Coldbringer", tip = "Burn Frost Spectres as soon as they spawn and spread for Frost Nova." },
        },
    },
    ["Uldaman"] = {
        entranceZone = "Badlands",
        entranceCoords = "Uldaman Excavation (42, 13)",
        hazards = {
            "Huge level jump from entrance (Lv 38) to Archaedas (Lv 47); do not attempt Archaedas underleveled!",
            "Stone Vault Troggs and Dark Iron Dwarves patrol side passages; check corners before drinking.",
        },
        bosses = {
            { name = "Revelosh & Ironaya", tip = "Interrupt Revelosh Lightning Bolt; tank Ironaya facing away from the party for Arcing Smash." },
            { name = "Galgann Firehammer & Grimlok", tip = "Interrupt Grimlok Chain Bolt and Shrink; kill his basilisk pet quickly." },
            { name = "Archaedas", tip = "Stay off the altar ledges so awakened Earthen Guardians stay grouped for tank pickup; burn boss below 33%." },
        },
    },
    ["Zul'Farrak"] = {
        entranceZone = "Tanaris",
        entranceCoords = "Sandsorrow Watch (38, 20)",
        hazards = {
            "Shadowpriests cast Hex and Shadow Bolt; dispel Hex off the tank or healer quickly.",
            "The Pyramid stair event spawns continuous waves; let NPCs tank some trolls and conserve healer mana.",
        },
        bosses = {
            { name = "Antu'sul & Witch Doctor Zum'rah", tip = "Destroy Healing Ward totems immediately and AoE down skeleton adds." },
            { name = "Gahz'rilla", tip = "Stand near the water edge or wall to prevent deadly fall damage from Gahz'rilla Slam." },
            { name = "Chief Ukorz Sandscalp", tip = "Kill Ruuzlu first and keep tank topped during Cleave and Frenzy." },
        },
    },
    ["Maraudon"] = {
        entranceZone = "Desolace",
        entranceCoords = "Valley of Spears (29, 62)",
        hazards = {
            "Spew Larva and Noxious Slimes inflict heavy poison stacks; bring poison cleanses.",
            "Primordial Behemoths throw boulders with knockback; pull them away from water and patrols.",
        },
        bosses = {
            { name = "Noxxion & Lord Vyletongue", tip = "AoE Noxxion spawns quickly; keep Vyletongue turned away from melee for Multishot." },
            { name = "Celebras the Cursed & Landslide", tip = "Interrupt Celebras Wraths; stay backed against a wall for Landslide knockbacks." },
            { name = "Princess Theradras", tip = "Run out during Dust Field knockback and watch for threat drops on Repulsive Gaze!" },
        },
    },
    ["Sunken Temple"] = {
        entranceZone = "Swamp of Sorrows",
        entranceCoords = "Pool of Tears (70, 54)",
        hazards = {
            "Green Dragonkin cast Deep Slumber and Acid Breath; keep tank facing them away from the group.",
            "Pulling Jammal'an before clearing the six Troll mini-bosses upstairs leaves his barrier locked.",
        },
        bosses = {
            { name = "Jammal'an the Prophet", tip = "Kill Ogom first, destroy Earthgrab Totems, and CC anyone hit by Hex of Jammal'an!" },
            { name = "Dreamscythe & Weaver", tip = "Dragonkin duo; watch Wing Flap knockbacks near the inner pit." },
            { name = "Shade of Eranikus", tip = "Deep Slumber drops tank threat! Have an off-tank ready or kite until the tank wakes up." },
        },
    },
    ["Blackrock Depths"] = {
        entranceZone = "Searing Gorge",
        entranceCoords = "Blackrock Mountain (35, 85)",
        hazards = {
            "Fireguard Destroyers and Shadowforge patrols roam long corridors; watch behind you.",
            "The Lyceum room has fast respawns; move together as a tight 5-man ball and carry both torches quickly.",
        },
        bosses = {
            { name = "Bael'Gar & General Angerforge", tip = "Expect Angerforge's backup wave at 40% HP; hold AoE cooldowns for the adds." },
            { name = "Ambassador Flamelash", tip = "Kill Burning Spirits before they reach the boss and empower him." },
            { name = "Emperor Dagran Thaurissan", tip = "Interrupt Princess Moira's Heal and Mind Blast; watch for Avatar of Flame immunity windows." },
        },
    },
    ["Scholomance"] = {
        entranceZone = "Western Plaguelands",
        entranceCoords = "Caer Darrow (69, 73)",
        hazards = {
            "Scholomance Dark Summoners and Necromancers raise skeletons fast; focus them first.",
            "Risen Constructs and Spectral Teachers hit extremely hard and apply nasty curses.",
        },
        bosses = {
            { name = "Rattlegore", tip = "Hits very hard and knocks back with threat drop; tank backed against a corner wall." },
            { name = "Ras Frostwhisper", tip = "Casts AoE Fear and Frostbolt Volley; clear the entire room before pulling." },
            { name = "Darkmaster Gandling", tip = "Teleports random players (including the tank or healer!) into side rooms; kill room skeletons fast to return." },
        },
    },
    ["Stratholme"] = {
        entranceZone = "Eastern Plaguelands",
        entranceCoords = "Stratholme Main / Service Gate (30, 12)",
        hazards = {
            "Eye of Naxxramas spawns gargoyle patrols if not killed immediately!",
            "Crimson Battle Mages and Abominations deal massive AoE burst; pull packs back into clear streets.",
        },
        bosses = {
            { name = "Balnazzar (Live Side)", tip = "Dispel Sleep and Domination Mind Control immediately; clear surrounding Crusaders first." },
            { name = "Ramstein the Gorger (Undead Side)", tip = "Hits hard and stuns; immediately after he dies, Mindless Skeletons rush out of the Slaughterhouse." },
            { name = "Baron Rivendare", tip = "Burn summoned skeletons quickly so he cannot sacrifice them to heal himself." },
        },
    },
    ["Hellfire Ramparts"] = {
        entranceZone = "Hellfire Peninsula",
        entranceCoords = "Hellfire Citadel (47, 53)",
        hazards = {
            "Bonechewer Destroyers and Bleeding Hollow Darkcasters hit much harder than Classic mobs; mark and CC if undergeared.",
            "Watch the narrow bridge ledges so knockbacks or fears do not pull extra packs.",
        },
        bosses = {
            { name = "Watchkeeper Gargolmar", tip = "Pull away from the two healers or interrupt their heals first; watch for Mortal Wound on tank." },
            { name = "Omor the Unscarred", tip = "Run away from teammates when afflicted with Treacherous Aura / Bane of Treachery." },
            { name = "Vazruden & Nazan", tip = "Move out of Liquid Fire patches on the ground and face Nazan away for Cone of Fire." },
        },
    },
    ["Utgarde Keep"] = {
        entranceZone = "Howling Fjord",
        entranceCoords = "Utgarde Keep (57, 46)",
        hazards = {
            "Proto-Drakes breathe fire in a frontal cone; face them away from the group.",
            "Dragonflayer Runecasters buff allies with Burning Brand; interrupt or purge.",
        },
        bosses = {
            { name = "Prince Keleseth", tip = "Break players out of Frost Tomb immediately; kill skeletons once they resurrect." },
            { name = "Skarvald & Dalronn", tip = "Interrupt Dalronn's Shadow Bolt and Debilitate; kill Dalronn first for cleaner healing." },
            { name = "Ingvar the Plunderer", tip = "Move away during Dark Smash and Dreadful Roar (interrupts casts). Dodge Shadow Axe." },
        },
    },
    ["The Nexus"] = {
        entranceZone = "Borean Tundra",
        entranceCoords = "Coldarra (27, 26)",
        hazards = {
            "Crystalline Frayers heal if not interrupted; mage packs cast Polymorph and Arcane Explosion.",
            "Keep moving on Keristrasza or Intense Cold stacks will rapidly kill you.",
        },
        bosses = {
            { name = "Grand Magus Telestra", tip = "Focus the Fire clone first during splits (Fire Bomb AoE) and interrupt Frost." },
            { name = "Anomalus", tip = "Swap immediately to Chaotic Rifts so boss immunity ends quickly." },
            { name = "Ormorok the Tree-Shaper", tip = "Move out of Crystal Spikes along the floor; tank CD during Frenzy at 20%." },
            { name = "Keristrasza", tip = "Jump or strafe every few seconds to clear Intense Cold stacks; dispel Crystal Chains." },
        },
    },
    ["Azjol-Nerub"] = {
        entranceZone = "Dragonblight",
        entranceCoords = "Azjol-Nerub Pit (26, 50)",
        hazards = {
            "Skirmishers fixate random players; save defensives if targeted.",
            "Never pull Hadronox early; let him climb up and web the tunnels first, then burn him.",
        },
        bosses = {
            { name = "Krik'thir the Gatewatcher", tip = "Clear all three watcher packs before pulling boss; tank CD at 10% Frenzy." },
            { name = "Hadronox", tip = "Sidestep Acid Cloud and Leech Poison so the boss does not heal back up." },
            { name = "Anub'arak", tip = "Watch ground dust and move out of Impale during Submerge; kill Darter adds fast." },
        },
    },
    ["Ahn'kahet: The Old Kingdom"] = {
        entranceZone = "Dragonblight",
        entranceCoords = "Azjol-Nerub Pit (28, 51)",
        hazards = {
            "Ahn'kahar Spell Flingers cast Shadow Blast for ~80% of a player's HP; MUST BE INTERRUPTED!",
            "Twilight Volunteers on Jedoga must die before reaching her or she enrages.",
        },
        bosses = {
            { name = "Elder Nadox", tip = "Burn Ahn'kahar Guardians immediately; they make Nadox immune to damage." },
            { name = "Prince Taldaram", tip = "Run out of Conjure Flame Sphere; deal heavy damage during Embrace of the Vampyr to free the victim." },
            { name = "Herald Volazj", tip = "During Insanity, kill healer and caster clones first and use defensive cooldowns if overwhelmed." },
        },
    },
    ["Utgarde Pinnacle"] = {
        entranceZone = "Howling Fjord",
        entranceCoords = "Utgarde Pinnacle (57, 46)",
        hazards = {
            "Skadi's gauntlet spawns continuous harpoon packs; stay out of Grauf's icy breath lane!",
            "Ymiron's Bane reflects damage; stop attacking the instant Bane goes up.",
        },
        bosses = {
            { name = "Svala Sorrowgrave", tip = "Kill the three Ritual Channelers immediately to free the sacrificed player before the sword drops." },
            { name = "Gortok Palehoof", tip = "Watch for Impale bleeds and heal through Withering Roar." },
            { name = "Skadi the Ruthless", tip = "Run away during Whirlwind on ground phase; dodge frost breath during gauntlet." },
            { name = "King Ymiron", tip = "STOP DPS when Bane (shadow bubble) is active or you will wipe the party." },
        },
    },
    ["The Forge of Souls"] = {
        entranceZone = "Icecrown",
        entranceCoords = "Icecrown Citadel (52, 89)",
        hazards = {
            "Soulguard Adepts cast Raise Dead and Drain Life; interrupt both.",
            "Never DPS Devourer of Souls during Mirrored Soul or the linked teammate will die instantly!",
        },
        bosses = {
            { name = "Bronjahm", tip = "Kill Corrupted Soul Fragments before they reach him; move into the center ring during Soulstorm." },
            { name = "Devourer of Souls", tip = "STOP DPS during Mirrored Soul; interrupt Phantom Blast; run behind boss during Wailing Souls beam." },
        },
    },
    ["Pit of Saron"] = {
        entranceZone = "Icecrown",
        entranceCoords = "Icecrown Citadel (52, 89)",
        hazards = {
            "Falling Icicles in the tunnel deal lethal bursts and knockback; keep moving and never stack.",
            "Ymirjar Flamebearers cast heavy Fireballs; interrupt or line-of-sight pull packs back.",
            "Pull the gauntlet tunnel in small controlled waves back toward clear ground.",
        },
        bosses = {
            { name = "Forgemaster Garfrost", tip = "Hide behind Saronite boulders to reset Permafrost stacks before reaching 6; dodge thrown boulders." },
            { name = "Krick & Ick", tip = "Run away immediately during Poison Nova; kite Pursuit in a wide circle without clipping teammates." },
            { name = "Scourgelord Tyrannus", tip = "STOP DPS/heals on Overlord's Brand target; kite Tyrannus over Hoarfrost ice patches during Unholy Power." },
        },
        defaultNotes = {
            "Wait for healer mana before starting the icicle gauntlet tunnel.",
            "Mark the left patrol pack near Garfrost ramp before pulling.",
        },
    },
    ["Halls of Reflection"] = {
        entranceZone = "Icecrown",
        entranceCoords = "Icecrown Citadel (52, 89)",
        hazards = {
            "Waves 1-10 hit extremely hard; hide in the alcoves (line of sight) so casters and hunters run into melee.",
            "Focus Ghostly Priests and Spectral Mages first; dispel Flamestrike and Cursed Arrow.",
        },
        bosses = {
            { name = "Falric", tip = "Heavy tank damage + Quivering Strike; cleanse Hopelessness/Despair and hold cooldowns below 50%." },
            { name = "Marwyn", tip = "Move out of Well of Corruption immediately; top party before Shared Suffering." },
            { name = "The Lich King (Escape)", tip = "Stay ahead of Remorseless Winter; burn Witch Doctors and Abominations fast at each ice wall." },
        },
    },
}

function ns.GetDungeonMaps(dungeonName)
    local layers = dungeonName and ns.DUNGEON_MAPS[dungeonName]
    if layers and #layers > 0 then
        return layers, false
    end
    return {
        { label = "Map Under Construction", texture = ns.MAP_UNDER_CONSTRUCTION_TEX },
    }, true
end

function ns.GetDungeonGuide(dungeonName)
    local exact = dungeonName and ns.DUNGEON_GUIDE_DATA[dungeonName]
    if exact then return exact end
    return {
        entranceZone = "Azeroth / Outland / Northrend",
        entranceCoords = "Instance Portal",
        hazards = {
            "Scout patrols and pull casters around corners to keep pulls controlled.",
            "Confirm healer mana and escape cooldowns before engaging bosses or gauntlet rooms.",
            "Hold healing potions and defensive cooldowns for unexpected add pulls or enrages.",
        },
        bosses = {
            {
                name = tostring(dungeonName or "Dungeon") .. " Encounter Notes",
                tip = "Interrupt lethal casts, clear nearby trash packs first, and avoid standing in frontal cones or ground effects.",
            },
        },
    }
end

function ns.GetDungeonNotes(dungeonName)
    WanderersAlmanacDB = WanderersAlmanacDB or {}
    WanderersAlmanacDB.dungeonNotes = WanderersAlmanacDB.dungeonNotes or {}
    local key = tostring(dungeonName or "Unknown")
    if WanderersAlmanacDB.dungeonNotes[key] == nil then
        local guide = ns.DUNGEON_GUIDE_DATA[key]
        local seed = {}
        if guide and guide.defaultNotes then
            for _, txt in ipairs(guide.defaultNotes) do
                table.insert(seed, txt)
            end
        end
        WanderersAlmanacDB.dungeonNotes[key] = seed
    end
    return WanderersAlmanacDB.dungeonNotes[key]
end

function ns.AddDungeonNote(dungeonName, text)
    local clean = strtrim(tostring(text or ""))
    if clean == "" then return false end
    local list = ns.GetDungeonNotes(dungeonName)
    table.insert(list, 1, clean)
    return true
end

function ns.RemoveDungeonNote(dungeonName, idx)
    local list = ns.GetDungeonNotes(dungeonName)
    if list and list[idx] then
        table.remove(list, idx)
        return true
    end
    return false
end
