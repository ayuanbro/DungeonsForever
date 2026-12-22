if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end

-- 英文版橙装数据：写到 _G.DF_NS（界面读取的命名空间），并另存一份 ClassLegendaryEN，
-- TierUI.lua 内嵌的中文数据加载后会据此恢复英文数据。
-- English legendary data: written to _G.DF_NS (the namespace the UI reads) and kept as ClassLegendaryEN so that
-- TierUI.lua can restore it after its embedded Chinese copy loads.
-- Names of custom-server quests, NPCs and items are plain translations, not official English names.
local _, addonNS = ...
local ns = _G.DF_NS or addonNS or {}

ns.ClassLegendary = {
    meta = { author = "Serenal", source = "wowhead", updated = "2026-12-18" },

    qual = {
        [266151] = 5,
        [266152] = 5,
        [266153] = 5,
    },

    names = {
        [266132] = "Recipe: Blessed Moonwell Water",
        [266133] = "Recipe: Dark Iron Brazier",
        [266134] = "Recipe: Wisp Lantern",
        [266135] = "Recipe: Moonchaser's Mirror",
        [266136] = "Recipe: Drum of Glory",
        [266137] = "Recipe: Veil of Stars",
        [266138] = "Strange Fungus",
        [266139] = "Incinerator's Fury",
        [266140] = "Scholomance Ritual Candle",
        [266141] = "Radiant Power Crystal",
        [266142] = "Smoldering Hide of the Beast",
        [266143] = "Hex Cloth",
        [266144] = "Blessed Moonwell Water",
        [266145] = "Dark Iron Brazier",
        [266146] = "Wisp Lantern",
        [266147] = "Moonchaser's Mirror",
        [266149] = "Drum of Glory",
        [266150] = "Veil of Stars",
        [266151] = "Teldrassil, the Whispering Forest",
        [266152] = "Teldrassil, the Whispering Forest",
        [266153] = "Teldrassil, the Whispering Forest",
        [266217] = "Seed of the World Tree",
        [267246] = "Ritual Vial",
        [267247] = "Heart of Flame",
        [267360] = "Pure Moonwell Water",
        [268189] = "Moonwell Water",
        [268269] = "Dark Iron Bar Sample",
        [268299] = "Forge Fire",
        [268313] = "Incinerator's Embers",
        [268515] = "Wisp Candle",
        [268517] = "Spirit Dust",
        [268525] = "Moonchaser Lens",
        [268538] = "Lunar Power Core",
        [268546] = "Moon Crystal",
        [268605] = "Alchemy Letter of Recommendation",
        [268606] = "Blacksmithing Letter of Recommendation",
        [268607] = "Enchanting Letter of Recommendation",
        [268608] = "Engineering Letter of Recommendation",
        [268609] = "Leatherworking Letter of Recommendation",
        [268610] = "Tailoring Letter of Recommendation",
        [268828] = "War Drum Frame",
        [268870] = "Sinew Cord",
        [268872] = "Drum Stud",
        [268874] = "Drumhead of Glory",
        [268927] = "Stardust",
        [268928] = "Star Fragment",
        [268980] = "Starspun Yarn",
        [268984] = "Veil of Stars Cloth",
        [268985] = "Moonspider Silk",
        [268986] = "Star Gauze",
        [268987] = "Mooncloth Thread",
        [268988] = "Star Embroidery Thread",
        [268989] = "Stardust Weave",
        [271789] = "Hope of Nordrassil",
    },
    pages = {
        {
            key = "overview", title = "Teldrassil, the Whispering Forest", badge = "mined", sub = "Legendary · Healer · Staff",
            kvs = { {"Item", "Teldrassil, the Whispering Forest", "266153 · Legendary"}, {"Type", "Staff (Two-Hand)", "Priest / Shaman / Druid"}, {"Level", "Requires level 60 · Item level 65", "Raid: Hyjal Summit"} },
            note = "The first legendary weapon in WoW: Forever, made for healers. The quest line has both a solo battle and full-raid teamwork.",
            steps = {
            { title = "Three stages", state = "mined", rows = { {"Start", "Stage 1", "Drops from boss 250078"}, {"End", "Stage 3", "Quest TBD"}, {"Stage 1", "Staff, stage 1 [266151]", "Drops from boss 250078"}, {"Stage 2", "Staff, stage 2 [266152]", "Stage TBD"}, {"Stage 3", "Staff, stage 3 [266153]", "Quest TBD"} }, go = "For now it only exists as a staff, which Paladins cannot equip; only Priests, Shamans and Druids can obtain it." },
            { title = "8 steps", state = "todo", rows = { {"Start", "Hyjal Summit", "First step"}, {"End", "Hyjal Summit", "Final step"}, {"1-2", "Stage 1 staff → Nolu at the Hyjal Summit inn → seed from the Well of Eternity", "Part 1"}, {"3", "Stormrage Barrow Dens: commune / steal the book / ritual notes", "Part 2"}, {"4", "Solo battle: Fall of Archimonde", "Part 3"} }, go = "5 · Six professions at 300 craft the six vessels (Part 4) → 6 · Ritual in the Barrow Dens (Part 5) → 7 · Defeat The Wild King in the 20-player Hyjal Summit raid (Part 6)." },
            },
        },
        {
            key = "p1", title = "Seed of the World Tree", badge = "ok", sub = "Hyjal Summit · Well of Eternity",
            kvs = { {"Start", "Nolu", "Outside the Hyjal Summit inn", 258908}, {"End", "Nolu", "Outside the Hyjal Summit inn", 258908}, {"Level", "Level 60+", "Main line, part 1"} },
            note = "To start the quest line you must first loot and equip the stage 1 staff, which drops from boss 250078.",
            steps = {
            { title = "Saturated Energy", qid = 94859, lvl = 60, state = "glow", rows = { {"Start", "Nolu", "Outside the Hyjal Summit inn", 258908}, {"End", "Nolu", "Outside the Hyjal Summit inn", 258908} }, go = "Equip the new staff and go to the inn at Hyjal Summit; Nolu is waiting outside. The seed is at the bottom of the Well of Eternity, the lake beneath Nordrassil at Hyjal Summit.", note = "Item: Seed of the World Tree · /way #2482 74.4, 36.4 · Tip: bring a way to breathe underwater." },
            },
        },
        {
            key = "p2", title = "Stormrage Barrow Dens", badge = "ok", sub = "Moonglade · Stormrage Barrow Dens",
            kvs = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens · Moonglade", 258912}, {"End", "Zavirak", "South side of the dens", 259021}, {"Level", "Level 60+", "3 steps · Main line, part 2"} },
            note = "Some steps here may be out of order or missing information; the order may change.",
            steps = {
            { title = "Commune with the Dream", qid = 94874, lvl = 60, state = "glow", rows = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens", 258912}, {"End", "Elaren Starwood", "Stormrage Barrow Dens", 258912} }, go = "The quest starts from Elaren Starwood; the staff has a \"Commune with the Sleeping Druid\" use effect. Target: Sleeping Druid, at /way 66.8 59.6." },
            { title = "The Book Thief", qid = 95013, lvl = 60, state = "todo", rows = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens", 258912}, {"End", "Elaren Starwood", "Stormrage Barrow Dens", 258912} }, go = "Loot it from the demon running around among the spores. The demon cannot be clicked until some spores are dispelled: green = poison, orange = disease, purple = curse. You don't need to dispel every spore; loot it once it is stunned." },
            { title = "Ritual Notes", qid = 95249, lvl = 60, state = "todo", rows = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens", 258912}, {"End", "Elaren Starwood", "Stormrage Barrow Dens", 258912} }, go = "A very detailed \"shopping list\". Once done you can move on to Part 5; you will also be gated by the quest \"Immortal Leaves\" 94915: collect 25 Immortal Leaves at Hyjal Summit and hand them to Zavirak." },
            },
        },
        {
            key = "p3", title = "Fall of Archimonde", badge = "unk", sub = "Battle for Mount Hyjal · Solo",
            kvs = { {"Start", "Fall of Archimonde", "Battle for Mount Hyjal (1-player instance)"}, {"End", "Archimonde", "Defeating him moves you to the next phase", 259590}, {"Level", "Level 60+", "Solo battle · Main line, part 3"} },
            note = "This phase is the fight against Archimonde, believed to need the help of the wisps and the Tree of Life.",
            steps = {
            { title = "Enter the Fall of Archimonde", state = "glow", rows = { {"Start", "Fall of Archimonde", "Battle for Mount Hyjal (1-player instance)"}, {"End", "Fall of Archimonde", "Battle for Mount Hyjal (1-player instance)"} }, go = "Entrance spell 1282595; location: Battle for Mount Hyjal (1-player instance); completion: quest TBD." },
            { title = "Defeat Archimonde", state = "todo", rows = { {"Start", "Archimonde", "Battle for Mount Hyjal (1-player instance)", 259590}, {"End", "Archimonde", "Defeating him moves you to the next phase", 259590}, {"Boss", "Archimonde", "259590"}, {"Allies", "Tree of Life 259614 / Wisp 259593", ""} }, go = "The Tree of Life starts out crippled and must be healed up before it joins the fight; the more you heal it, the stronger it gets. Only the abilities are known so far, there is no strategy yet.", skills = { mine = { {1283387, "Summon Wisps", 1100178, "Summons wisps to aid you. An extra wisp is summoned for each health threshold you are above, up to several wisps."}, {1283418, "Mana-Infused Wisp", 132849, "Infuses a wisp with excess mana, restoring a hero to full mana once on contact."}, {1280359, "Wisp Glide", 135864, "Touching a wisp grants a blessing that increases movement speed and makes you immune to fall damage."}, {1280290, "Detonate", 136115, "Sacrifice yourself to deal damage to Archimonde equal to your current health."} }, tree = { {1280442, "Tree of Life", 136243, ""}, {1280443, "Charred Bark", 5351060, "Revives once its health reaches a certain threshold and begins summoning wisps. The higher its health, the more wisps each cast summons."} }, boss = { {1280555, "Hand of Doom", 136151, "Deals Fire damage to all enemies and increases the damage they take from this effect. Lasts permanently."}, {1283582, "Doomfire", 135822, "Hurls flaming meteors at Mount Hyjal, leaving the target area burning permanently."}, {1280639, "Grip of the Legion", 0, "Clutches an enemy in the fist of the Legion, dealing Shadow damage over time."}, {1280601, "Air Burst", 136116, "Deals Nature damage and launches enemies high into the air."}, {1283557, "Crushing Stomp", 1508512, "Crushes pitiful mortals, killing them instantly."}, {1283567, "Finger of Death", 136157, "Strikes enemy wisps with Finger of Death, destroying them without mercy."} } } },
            },
        },
        {
            key = "p4", title = "Elaren's Six Vessels", badge = "ok", sub = "Profession sites · Six professions",
            kvs = { {"Start", "Faction camp", "Azeroth Commerce Authority / Durotar Supply and Logistics"}, {"End", "Six vessels", "Crafted by six professions at 300"}, {"Level", "Level 60+", "Main line, part 4"} },
            note = "This is where it gets expensive: each vessel = a profession at 300 + its own location + a quest/puzzle + a rare material from a dungeon.",
            steps = {
            { title = "Letters of Recommendation", state = "glow", rows = { {"Start", "Faction camp", "Azeroth Commerce Authority / Durotar Supply and Logistics"}, {"End", "Six profession vendors", "Letters of Recommendation"}, {"Alliance", "Redridge Mountains · Azeroth Commerce Authority", ""}, {"Horde", "Outside the Crossroads · Durotar Supply and Logistics", ""}, {"Letter", "Alchemy [268605]", ""}, {"Letter", "Blacksmithing [268606]", ""}, {"Letter", "Enchanting [268607]", ""}, {"Letter", "Engineering [268608]", ""}, {"Letter", "Leatherworking [268609]", ""}, {"Letter", "Tailoring [268610]", ""} }, go = "Collect the six letters of recommendation (Alchemy / Blacksmithing / Enchanting / Engineering / Leatherworking / Tailoring). You can make two vessels with your own professions; for the rest you need crafters with 300 skill." },
            { title = "The Six Vessels", state = "todo", rows = { {"Start", "Six professions at 300", "Dedicated crafting sites"}, {"End", "Six vessels", "Elaren Starwood"}, {"Alchemy", "Blessed Moonwell Water", "Strange Fungus · Corrupted moonwell in Jaedenar · Blackthroat Hold"}, {"Blacksmithing", "Dark Iron Brazier", "Incinerator's Fury · Anvil · Blackrock Depths"}, {"Enchanting", "Wisp Lantern", "Scholomance Ritual Candle · Sacred Moonstone · Scholomance"}, {"Engineering", "Moonchaser's Mirror", "Radiant Power Crystal · Anywhere · The Shaper's Terrace"}, {"Leatherworking", "Drum of Glory", "Smoldering Hide of the Beast · Anywhere · Upper Blackrock Spire"}, {"Tailoring", "Veil of Stars", "Hex Cloth · Anywhere · Temple of Atal'Hakkar"} }, go = "Each profession gets its rare material from its own quest/puzzle (see the \"Six Ritual Vessels\" page): Alchemy Strange Fungus · Blacksmithing Incinerator's Fury · Enchanting Scholomance Ritual Candle · Engineering Radiant Power Crystal · Leatherworking Smoldering Hide of the Beast · Tailoring Hex Cloth." },
            },
        },
        {
            key = "vessels", title = "Six Ritual Vessels", badge = "ok", sub = "Six professions at 300 · Rare materials",
            kvs = { {"Scope", "6 professions · Skill 300", "Part 4"}, {"Yields", "Six vessels", "1 each"}, {"Level", "Level 60+", ""} },
            note = "Each of the six vessels is crafted by one profession: first complete the quest/puzzle at its own location for the rare material, then craft it at the required site.",
            cards = {
                { title = "Alchemy · Blessed Moonwell Water", prof = "Alchemy", mats = { {13468, 12}, {13463, 32} }, rare = "Rare: Strange Fungus", place = "Corrupted moonwell in Jaedenar · Blackthroat Hold", rid = 266138, cin = 266144 , rareid = 266138, npc = { "Master Mycologist Shurom", 259585, "Felwood · Jaedenar" }, quest = { {268189, 0}, {267360, 0}, {267246, 0} }, extra = { "Puzzle: light the mushrooms in a specific order to get the Strange Fungus." } },
                { title = "Blacksmithing · Dark Iron Brazier", prof = "Blacksmithing", mats = { {12360, 12}, {11371, 8} }, rare = "Rare: Incinerator's Fury", place = "Anvil · Blackrock Depths", rid = 266139, cin = 266145 , rareid = 266139, npc = { "Igsar Forgefury", 259901, "Blackrock Mountain · Searing Gorge · Burning Steppes" }, quest = { {268269, 0}, {11371, 20}, {268313, 0}, {268299, 0}, {267247, 0} } },
                { title = "Enchanting · Wisp Lantern", prof = "Enchanting", mats = { {20725, 12}, {16203, 8} }, rare = "Rare: Scholomance Ritual Candle", place = "Sacred Moonstone · Scholomance", rid = 266140, cin = 266146 , rareid = 266140, npc = { "Naya Moonsong", 259908, "Winterspring · The Hidden Grove" }, quest = { {268515, 0}, {268517, 4}, {16204, 4} } },
                { title = "Engineering · Moonchaser's Mirror", prof = "Engineering", mats = { {16006, 12}, {16000, 4}, {7191, 5} }, rare = "Rare: Radiant Power Crystal", place = "Anywhere · The Shaper's Terrace", rid = 266141, cin = 266147 , rareid = 266141, npc = { "Kelena Springwhisper", 249235, "Hyjal Summit · Un'Goro Crater" }, quest = { {268525, 0}, {268546, 0}, {268927, 0}, {268928, 0}, {268538, 0} }, extra = { "Bomb materials: 3 fuses, 1 Thorium Tube, 6 Dense Blasting Powder.", "Tower puzzle: Blue Power Crystal, Emerald, Ruby, Citrine." } },
                { title = "Leatherworking · Drum of Glory", prof = "Leatherworking", mats = { {15407, 12}, {8170, 48} }, rare = "Rare: Smoldering Hide of the Beast", place = "Anywhere · Upper Blackrock Spire", rid = 266142, cin = 266149 , rareid = 266142, npc = { "Orkug", 259909, "Orgrimmar · Upper Blackrock Spire" }, quest = { {268874, 0}, {268828, 0}, {268872, 5}, {268870, 0} } },
                { title = "Tailoring · Veil of Stars", prof = "Tailoring", mats = { {14342, 12}, {14048, 32} }, rare = "Rare: Hex Cloth", place = "Anywhere · Temple of Atal'Hakkar", rid = 266143, cin = 266150 , rareid = 266143, npc = { "", 0, "Any moonwell" }, quest = { {268980, 0}, {268985, 5}, {268986, 5}, {268987, 5}, {268988, 5}, {268989, 5} }, extra = { "Yields: Veil of Stars Cloth (268984)." } },
            },
            foot = "Recipes (item / recipe): 266144/266132 · 266145/266133 · 266146/266134 · 266147/266135 · 266149/266136 · 266150/266137. Material counts may not be final.",
        },
        {
            key = "p5", title = "Ritual in the Barrow Dens", badge = "unk", sub = "Moonglade · Stormrage Barrow Dens",
            kvs = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens · Moonglade", 258912}, {"End", "Hope of Nordrassil", "271789"}, {"Level", "Level 60+", "3 steps · Main line, part 5"} },
            note = "With all six vessels in hand, complete the ritual and the final stage of the legendary.",
            steps = {
            { title = "Place the Six Vessels", state = "glow", rows = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens · Moonglade", 258912}, {"End", "Elaren Starwood", "Stormrage Barrow Dens · Moonglade", 258912}, {"NPC", "Elaren Starwood", "Stormrage Barrow Dens · Moonglade"} }, go = "Quest TBD. Once you have the vessels, return to the Stormrage Barrow Dens to complete the ritual." },
            { title = "Awaken the Wisps", state = "todo", rows = { {"Start", "Stormrage Barrow Dens", "Moonglade"}, {"End", "Stormrage Barrow Dens", "Moonglade"} }, go = "Step spell 1296149; required item: Branch of the World Tree." },
            { title = "Hope of Nordrassil", state = "todo", rows = { {"Start", "Elaren Starwood", "Stormrage Barrow Dens", 258912}, {"End", "Elaren Starwood", "Hope of Nordrassil", 258912}, {"Reward", "Hope of Nordrassil", "271789"} }, go = "Ability 1296356; reward item: Hope of Nordrassil." },
            },
        },
        {
            key = "p6", title = "The Wild King", badge = "unk", sub = "Hyjal Summit · 20-player raid",
            kvs = { {"Start", "The Wild King", "Hyjal Summit · 20-player raid", 256409}, {"End", "Teldrassil, the Whispering Forest", "Legendary staff 266153"}, {"Level", "Level 60+", "Main line, part 6"} },
            note = "The 20-player Hyjal Summit raid: defeat the final boss to reclaim the legendary weapon.",
            steps = {
            { title = "Defeat The Wild King", state = "glow", rows = { {"Start", "The Wild King", "Hyjal Summit · 20-player raid", 256409}, {"End", "The Wild King", "Hyjal Summit", 256409}, {"Boss", "The Wild King", "256409"}, {"Raid", "Hyjal Summit (final boss)", "20 players"} }, go = "Required item: Hope of Nordrassil." },
            { title = "Awaken Teldrassil", state = "todo", rows = { {"Start", "The Wild King", "Hyjal Summit", 256409}, {"End", "Teldrassil, the Whispering Forest", "Reward"}, {"Reward", "Teldrassil, the Whispering Forest", "266153"} }, go = "Quest TBD. Congratulations on your legendary weapon!" },
            },
        },
        {
            key = "effect", title = "Equip effects", badge = "mined", sub = "Linked spells · Item",
            kvs = { {"Item", "Teldrassil, the Whispering Forest", "266153 · Legendary"}, {"Type", "Staff (Two-Hand)", "Priest / Shaman / Druid"}, {"Level", "Requires level 60 · Item level 65", ""} },
            note = "Nobody has actually used this legendary weapon yet; the spells below are the ones linked to it.",
            steps = {
            { title = "Equip effects", state = "glow", rows = { {"Start", "Teldrassil, the Whispering Forest", "Item level 65"}, {"End", "Teldrassil, the Whispering Forest", "Legendary"}, {"Equip", "1277872", "Whispering Forest"}, {"Heal over time", "1278877", ""}, {"Emergency heal", "1278906", "Below 20% health"} }, go = "10 sec internal cooldown. +38 Intellect · +15 Spirit · +10 Stamina; increases healing done by all spells and magical effects by up to 176 and damage done by up to 58." },
            },
        },
    },
}

ns.ClassLegendaryEN = ns.ClassLegendary
