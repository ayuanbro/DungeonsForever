if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end

-- 英文版地形加成数据：写到 _G.DF_NS（界面读取的命名空间），并另存一份 ClassBiomeEN，
-- TierUI.lua 内嵌的中文数据加载后会据此恢复英文数据。结构与 Data/Data_ClassBiome.lua 一致。
-- 每个地形的 cn 是界面显示用的英文短名，zh 是原中文名（界面按它取颜色），en 是完整英文名。
-- English biome-bonus data: written to _G.DF_NS (the namespace the UI reads) and kept as ClassBiomeEN so that
-- TierUI.lua can restore it after its embedded Chinese copy loads. Same structure as Data/Data_ClassBiome.lua.
-- For each biome, cn is the short English label the UI shows, zh is the original Chinese name (the UI uses it
-- to pick the chip colour) and en is the full English name.
-- Custom-server zone names and effect summaries are plain translations, not official English text.
local _, addonNS = ...
local ns = _G.DF_NS or addonNS or {}

ns.ClassBiome = {
    meta = { source = "wowhead", updated = "2026-12-21" },

    biomes = {
        {
            key = "forest", cn = "Forest", zh = "森林与草原", en = "Forest and Grassland",
            tips = { "Forest", "forest", "Grass", "grass" },
            areas = "50", items = "22",
            areasBy = { ek = { "Arathi Highlands", "Booty Bay (Stranglethorn Vale)", "Dun Morogh", "Duskwood", "Eastern Plaguelands", "Elwynn Forest", "Hillsbrad Foothills", "The Hinterlands", "Loch Modan", "Redridge Mountains", "Riverglades", "Silverpine Forest", "Stormwind City", "Stranglethorn Vale", "Swamp of Sorrows", "Tirisfal Glades", "Western Plaguelands", "Westfall", "Wetlands" }, kali = { "Ashenvale", "Azshara", "Darkshore", "Darnassus", "Dustwallow Marsh", "Felwood", "Feralas", "Moonglade", "Mount Hyjal", "Mulgore", "Shen'dralas", "Stonetalon Mountains", "Teldrassil", "Thalanaar (Feralas)", "Un'Goro Crater", "Winterspring" }, dun = { "Alterac Valley", "Arathi Basin", "Blackthroat Keep", "Darkspear Isles", "Dire Maul", "Excavation site: Wetlands", "Krodedor Keep", "Shadowfang Keep", "The Shaper's Terrace", "Valanar (Zephras Isle)", "Warsong Gulch", "Zephras Isle", "Zul'Gurub" } },
            list = {
                { 287043, "Ring", 60, 55, "", "Increased movement speed" },
                { 279891, "Cloak", 57, 1, "", "Increased movement speed" },
                { 279892, "Cloak", 57, 1, "", "Restores mana every 5 sec" },
                { 18470, "Trinket", 62, nil, "", "Increased Spirit" },
                { 19120, "Trinket", 51, nil, "Increased attack power", "Attack power bonus tripled" },
                { 270275, "Trinket", 51, nil, "Increased attack power", "Attack power bonus tripled" },
                { 270225, "Trinket", 51, nil, "Increased spell damage and healing", "Spell damage and healing bonus tripled" },
                { 270276, "Trinket", 51, nil, "Increased spell damage and healing", "Spell damage and healing bonus tripled" },
                { 270226, "Trinket", 50, nil, "All stats increased for a short time", "Effect and duration doubled" },
                { 277910, "Trinket", 40, 35, "Stuns you and heals you over time", "Also grants Stamina for a short time" },
                { 21566, "Trinket", 25, 20, "Spell penetration", "Extra spell penetration" },
                { 21565, "Trinket", 45, 40, "Spell penetration", "Extra spell penetration" },
                { 21568, "Trinket", 25, 20, "All resistances increased", "Extra resistances" },
                { 21567, "Trinket", 45, 40, "All resistances increased", "Extra resistances" },
                { 271905, "Trinket", 38, 33, "Restores mana every 5 sec", "Extra mana restored every 5 sec" },
                { 271903, "Trinket", 53, 48, "Restores mana every 5 sec", "Extra mana restored every 5 sec" },
                { 272059, "Trinket", 38, 33, "Restores mana every 5 sec", "Extra mana restored every 5 sec" },
                { 272061, "Trinket", 53, 48, "Restores mana every 5 sec", "Extra mana restored every 5 sec" },
                { 271904, "Trinket", 38, 33, "All resistances increased", "Extra resistances" },
                { 271906, "Trinket", 53, 48, "All resistances increased", "Extra resistances" },
                { 272062, "Trinket", 38, 33, "All resistances increased", "Extra resistances" },
                { 272060, "Trinket", 53, 48, "All resistances increased", "Extra resistances" },
            },
        },
        {
            key = "marsh", cn = "Marsh", zh = "泥沼与沼泽", en = "Marsh and Swamp",
            tips = { "Marsh", "marsh", "Swamp", "swamp" },
            areas = "13", items = "1",
            areasBy = { ek = { "Riverglades", "Swamp of Sorrows", "Wetlands" }, kali = { "Darkshore", "Dustwallow Marsh", "Feralas", "Un'Goro Crater" }, dun = { "The Sunken City", "Excavation site: Wetlands", "Maraudon", "The Shaper's Terrace", "The Temple of Atal'Hakkar", "Wailing Caverns" } },
            list = {
                { 12930, "Trinket", 60, 55, "Increased spell damage and healing", "Spell damage and healing bonus doubled" },
            },
        },
        {
            key = "wasteland", cn = "Wasteland", zh = "废土", en = "Wasteland",
            tips = { "Wasteland", "wasteland" },
            areas = "24", items = "3",
            areasBy = { ek = { "Badlands", "Blasted Lands", "Burning Steppes", "Deadwind Pass", "Eastern Plaguelands", "Searing Gorge", "Silverpine Forest", "Tirisfal Glades", "Undercity", "Western Plaguelands", "Westfall" }, kali = { "The Barrens", "Desolace", "Durotar", "Felwood", "Orgrimmar", "Shen'dralas", "Silithus", "Tanaris" }, dun = { "Razorfen Downs", "Razorfen Kraul", "Ruins of Lordaeron", "Stratholme", "Zul'Farrak" } },
            list = {
                { 277950, "Trinket", 40, 35, "Well Fed buff lasts longer", "Well Fed buff lasts even longer" },
                { 11302, "Trinket", 52, 47, "Chance when struck in melee to gain a holy shield that absorbs damage", "Proc chance doubled" },
                { 20512, "Trinket", 52, nil, "Restores mana", "Mana restored doubled" },
            },
        },
        {
            key = "desert", cn = "Desert", zh = "沙漠", en = "Desert",
            tips = { "Desert", "desert" },
            areas = "15", items = "3",
            areasBy = { ek = { "Badlands", "Blasted Lands" }, kali = { "The Barrens", "Desolace", "Durotar", "Gates of Ahn'Qiraj", "Orgrimmar", "Silithus", "Tanaris", "Thousand Needles" }, dun = { "Ahn'Qiraj", "Ruins of Ahn'Qiraj", "Temple of Ahn'Qiraj", "Uldaman", "Zul'Farrak" } },
            list = {
                { 274648, "Trinket", 47, 42, "", "Increased mount speed" },
                { 277844, "Trinket", 40, 35, "Movement speed increased for a short time", "Out of combat, also grants extra movement speed and stealth" },
                { 286556, "Trinket", 53, nil, "Slows nearby enemies", "Stronger slow" },
            },
        },
        {
            key = "snowy", cn = "Snowy", zh = "雪地", en = "Snowy",
            tips = { "Snow", "snow" },
            areas = "4", items = "2",
            areasBy = { ek = { "Alterac Mountains", "Dun Morogh" }, kali = { "Winterspring" }, dun = { "Alterac Valley" } },
            list = {
                { 249469, "Trinket", 55, nil, "Frost and Shadow spell damage increased for a short time", "Spell damage bonus doubled" },
                { 274760, "Trinket", 55, nil, "Marks a target; deals Fire damage after you land a number of spells or attacks", "Required number of spells or attacks halved" },
            },
        },
        {
            key = "mountainous", cn = "Mountain", zh = "山地", en = "Mountainous",
            tips = { "Mountain", "mountain" },
            areas = "26", items = "1",
            areasBy = { ek = { "Alterac Mountains", "Arathi Highlands", "Badlands", "Blackrock Mountain", "Burning Steppes", "Deadwind Pass", "Dun Morogh", "Hillsbrad Foothills", "The Hinterlands", "Loch Modan", "Redridge Mountains", "Searing Gorge", "Stranglethorn Vale" }, kali = { "Azshara", "The Barrens", "Mount Hyjal", "Mulgore", "Stonetalon Mountains", "Thousand Needles", "Thunder Bluff", "Winterspring" }, dun = { "Alterac Valley", "Arathi Basin", "Blackthroat Keep", "Krodedor Keep", "Zephras Isle" } },
            list = {
                { 11819, "Trinket", 59, nil, "Restores mana over time", "Mana restored doubled" },
            },
        },
        {
            key = "haunted", cn = "Haunted", zh = "魂萦", en = "Haunted",
            tips = { "Haunted", "haunted" },
            areas = "27", items = "3",
            areasBy = { ek = { "Deadwind Pass", "Duskwood", "Eastern Plaguelands", "Silverpine Forest", "Swamp of Sorrows", "Tirisfal Glades", "Undercity", "Western Plaguelands" }, kali = { "Felwood", "Shen'dralas" }, dun = { "Dire Maul", "The Sunken City", "Hall of Lords", "Maraudon", "Naxxramas", "Razorfen Downs", "Ruins of Lordaeron", "Scarlet Monastery", "Scholomance", "Shadowfang Keep", "Stratholme", "The Temple of Atal'Hakkar", "Zul'Farrak", "Zul'Gurub" } },
            list = {
                { 11302, "Trinket", 52, nil, "Chance when struck in melee to gain a holy shield that absorbs damage", "Proc chance doubled" },
                { 20512, "Trinket", 52, nil, "Restores mana", "Mana restored doubled" },
                { 18472, "Trinket", 62, nil, "", "Restores mana every 5 sec" },
            },
        },
        {
            key = "underground", cn = "Underground", zh = "地下", en = "Cavernous or Underground",
            tips = { "Underground", "underground", "Cavern", "cavern", "Cave", "cave" },
            areas = "17", items = "1",
            areasBy = { ek = { "Ironforge", "Undercity" }, kali = { "-" }, dun = { "Prison of Alcaz", "Blackthroat Keep", "Blackrock Depths", "Blackrock Spire", "Blackwing Lair", "The Deadmines", "Gnomeregan", "Hall of Lords", "Maraudon", "Molten Core", "Onyxia's Lair", "Ragefire Chasm", "The Stockade", "Uldaman", "Wailing Caverns" } },
            list = {
                { 18469, "Trinket", 62, nil, "", "Increased Spirit" },
            },
        },
        {
            key = "stronghold", cn = "City", zh = "要塞与城市", en = "Stronghold or City",
            tips = { "Stronghold", "stronghold", "City", "city", "Cities", "cities" },
            areas = "46", items = "1",
            areasBy = { ek = { "Blackrock Mountain", "Booty Bay (Stranglethorn Vale)", "Ironforge", "Stormwind City", "Undercity" }, kali = { "Darnassus", "Everlook (Winterspring)", "Gadgetzan (Tanaris)", "Gates of Ahn'Qiraj", "Orgrimmar", "Thunder Bluff" }, dun = { "Ahn'Qiraj", "Prison of Alcaz", "Blackfathom Deeps", "Blackthroat Keep", "Blackrock Depths", "Blackrock Spire", "Blackwing Lair", "City of Dalaran", "Dalaran (City of Dalaran)", "The Deadmines", "Dire Maul", "The Sunken City", "Gnomeregan", "Hall of Lords", "Krodedor Keep", "Naxxramas", "Razorfen Downs", "Razorfen Kraul", "Ruins of Ahn'Qiraj", "Ruins of Lordaeron", "Scarlet Monastery", "Scholomance", "Shadowfang Keep", "The Stockade", "Stratholme", "Temple of Ahn'Qiraj", "The Temple of Atal'Hakkar", "Uldaman", "Valanar (Zephras Isle)", "Warsong Gulch", "Zul'Farrak", "Zul'Gurub" } },
            list = {
                { 279863, "Neck", 43, 38, "Up to +11 healing and +4 damage from spells and effects", "Doubled" },
                { 19287, "Trinket", 65, 60, "Chance on melee damage to heal the wielder for 158 to 238", "Proc rate doubled" },
            },
        },
        {
            key = "volcanic", cn = "Volcanic", zh = "火山", en = "Volcanic",
            tips = { "Volcan", "volcan" },
            areas = "-", items = "1",
            areasBy = { ek = {  }, kali = {  }, dun = {  } },
            list = {
                { 249470, "Trinket", 55, 50, "Attack power increased for a short time", "Attack power bonus doubled" },
            },
        },
    },

    byzone = {
        { key = "ek", cn = "Eastern Kingdoms", en = "Eastern Kingdoms", rows = {
            { "Alterac Mountains", "Snowy, Mountain" },
            { "Arathi Highlands", "Forest, Mountain" },
            { "Badlands", "Wasteland, Desert, Mountain" },
            { "Blackrock Mountain", "Mountain, City" },
            { "Blasted Lands", "Wasteland, Desert" },
            { "Booty Bay (Stranglethorn Vale)", "Forest, City" },
            { "Burning Steppes", "Wasteland, Mountain" },
            { "Deadwind Pass", "Wasteland, Mountain, Haunted" },
            { "Dun Morogh", "Forest, Snowy, Mountain" },
            { "Duskwood", "Forest, Haunted" },
            { "Eastern Plaguelands", "Forest, Wasteland, Haunted" },
            { "Elwynn Forest", "Forest" },
            { "Hillsbrad Foothills", "Forest, Mountain" },
            { "The Hinterlands", "Forest, Mountain" },
            { "Ironforge", "Underground, City" },
            { "Loch Modan", "Forest, Mountain" },
            { "Redridge Mountains", "Forest, Mountain" },
            { "Riverglades", "Forest, Marsh" },
            { "Searing Gorge", "Wasteland, Mountain" },
            { "Silverpine Forest", "Forest, Wasteland, Haunted" },
            { "Stormwind City", "Forest, City" },
            { "Stranglethorn Vale", "Forest, Mountain" },
            { "Swamp of Sorrows", "Forest, Marsh, Haunted" },
            { "Tirisfal Glades", "Forest, Wasteland, Haunted" },
            { "Undercity", "Wasteland, Haunted, Underground, City" },
            { "Western Plaguelands", "Forest, Wasteland, Haunted" },
            { "Westfall", "Forest, Wasteland" },
            { "Wetlands", "Forest, Marsh" },
        } },
        { key = "kali", cn = "Kalimdor", en = "Kalimdor", rows = {
            { "Ashenvale", "Forest" },
            { "Azshara", "Forest, Mountain" },
            { "The Barrens", "Wasteland, Desert, Mountain" },
            { "Darkshore", "Forest, Marsh" },
            { "Darnassus", "Forest, City" },
            { "Desolace", "Wasteland, Desert" },
            { "Durotar", "Wasteland, Desert" },
            { "Dustwallow Marsh", "Forest, Marsh" },
            { "Everlook (Winterspring)", "City" },
            { "Felwood", "Forest, Wasteland, Haunted" },
            { "Feralas", "Forest, Marsh" },
            { "Gadgetzan (Tanaris)", "City" },
            { "Gates of Ahn'Qiraj", "Desert, City" },
            { "Moonglade", "Forest" },
            { "Mount Hyjal", "Forest, Mountain" },
            { "Mulgore", "Forest, Mountain" },
            { "Orgrimmar", "Wasteland, Desert, City" },
            { "Shen'dralas", "Forest, Wasteland, Haunted" },
            { "Silithus", "Wasteland, Desert" },
            { "Stonetalon Mountains", "Forest, Mountain" },
            { "Tanaris", "Wasteland, Desert" },
            { "Teldrassil", "Forest" },
            { "Thalanaar (Feralas)", "Forest" },
            { "Thousand Needles", "Desert, Mountain" },
            { "Thunder Bluff", "Mountain, City" },
            { "Un'Goro Crater", "Forest, Marsh" },
            { "Winterspring", "Forest, Snowy, Mountain" },
        } },
        { key = "dun", cn = "Dungeons", en = "Dungeon, Raid and Other Area", rows = {
            { "Prison of Alcaz", "Underground, City" },
            { "Blackfathom Deeps", "City" },
            { "Blackthroat Keep", "Forest, Mountain, Underground, City" },
            { "Blackrock Depths", "Underground, City" },
            { "Blackrock Spire", "Underground, City" },
            { "Blackwing Lair", "Underground, City" },
            { "City of Dalaran", "City" },
            { "Dalaran (City of Dalaran)", "City" },
            { "The Deadmines", "Underground, City" },
            { "Dire Maul", "Forest, Haunted, City" },
            { "The Sunken City", "Marsh, Haunted, City" },
            { "Excavation site: Wetlands", "Forest, Marsh" },
            { "Gnomeregan", "Underground, City" },
            { "Hall of Lords", "Haunted, Underground, City" },
            { "Krodedor Keep", "Forest, Mountain, City" },
            { "Maraudon", "Marsh, Haunted, Underground" },
            { "Molten Core", "Underground" },
            { "Onyxia's Lair", "Underground" },
            { "Ragefire Chasm", "Underground" },
            { "Razorfen Downs", "Wasteland, Haunted, City" },
            { "Razorfen Kraul", "Wasteland, City" },
            { "Ruins of Lordaeron", "Wasteland, Haunted, City" },
            { "Scarlet Monastery", "Haunted, City" },
            { "Scholomance", "Haunted, City" },
            { "Shadowfang Keep", "Forest, Haunted, City" },
            { "The Shaper's Terrace", "Forest, Marsh" },
            { "The Stockade", "Underground, City" },
            { "Stratholme", "Wasteland, Haunted, City" },
            { "Uldaman", "Desert, Underground, City" },
            { "Wailing Caverns", "Marsh, Underground" },
            { "Zephras Isle", "Forest, Mountain" },
            { "Zul'Farrak", "Wasteland, Desert, Haunted, City" },
        } },
        { key = "pvp", cn = "Battlegrounds", en = "PvP Battleground", rows = {
            { "Alterac Valley", "Forest, Snowy, Mountain" },
            { "Arathi Basin", "Forest, Mountain" },
            { "Warsong Gulch", "Forest, City" },
            { "Darkspear Isles", "Forest" },
        } },
    },

    zoneitems = {
        { 2042, "Staff", 24, nil, "Increased movement speed", "Elwynn Forest, Westfall, Redridge Mountains, The Deadmines" },
        { 251533, "2H Axe", 24, nil, "Increased movement speed", "Silverpine Forest, Hillsbrad Foothills" },
        { 251534, "Staff", 24, nil, "Increased movement speed", "Silverpine Forest, Hillsbrad Foothills" },
        { 6321, "Ring", 26, 21, "Increased movement speed", "Tirisfal Glades, Silverpine Forest, Shadowfang Keep" },
        { 6693, "Ring", 35, 30, "Increased movement speed", "The Barrens, Thousand Needles, Razorfen Kraul, Razorfen Downs" },
        { 285089, "Ring", 39, 34, "Increased movement speed", "Dustwallow Marsh, Swamp of Sorrows" },
        { 281598, "Neck", 57, 52, "Increased movement speed", "Mount Hyjal" },
        { 18706, "Trinket", 40, 35, "Reduced damage taken", "Ring of War, Great Beast Den" },
        { 19024, "Trinket", 55, 50, "Reduced damage taken", "Ring of War, Great Beast Den" },
    },

    setbonuses = {
        { "Rotroot Regalia", "Haunted + Wasteland", "-" },
    },

    -- 生物类型：cn 为界面显示名，tip 为在英文物品提示里匹配的关键字；物品列表与中文数据一致。
    -- Creature types: cn is the label shown, tip is the keyword matched in the English item tooltip; item lists match the Chinese data.
    creatures = {
        { key = "beast", cn = "Beast", tip = "Beast", ink = { 0.8, 0.55, 0.25 }, items = {
            1465, 3566, 4771, 6314, 7756, 8180, 10727, 11906, 11907, 15782, 15783, 16658,
            19991, 217314, 219345, 272998, 274292, 274609, 275296, 276338, 278278, 284573, 285100, 286534,
            286568,
        } },
        { key = "dragonkin", cn = "Dragonkin", tip = "Dragonkin", ink = { 0.9, 0.38, 0.22 }, items = {
            12463, 18348, 22268, 278461, 282778, 289302,
        } },
        { key = "demon", cn = "Demon", tip = "Demon", ink = { 0.68, 0.45, 0.9 }, items = {
            10659, 10696, 10697, 10698, 13044, 18467, 18471, 18715, 23206, 23207, 219345, 275742,
            276337, 276786, 278990, 280206, 280573,
        } },
        { key = "undead", cn = "Undead", tip = "Undead", ink = { 0.55, 0.78, 0.95 }, items = {
            867, 6695, 7731, 10573, 10758, 10805, 11920, 13017, 13209, 13246, 13382, 13544,
            19812, 23078, 23081, 23082, 23084, 23206, 23207, 249397, 273817, 275347, 276419, 278229,
            278440, 279864, 279888, 280206,
        } },
        { key = "elemental", cn = "Elemental", tip = "Elemental", ink = { 0.25, 0.62, 0.6 }, items = {
            2169, 5444, 6953, 8708, 9391, 9418, 17733, 17943, 18388, 279835, 279836,
        } },
        { key = "humanoid", cn = "Humanoid", tip = "Humanoid", ink = { 0.6, 0.6, 0.66 }, items = {
            7683, 10726, 11702, 13019, 273456, 273809, 279899, 284231, 284702, 285095, 285328, 286568,
        } },
        { key = "mechanical", cn = "Mechanical", tip = "Mechanical", ink = { 0.35, 0.42, 0.85 }, items = {
            7506, 9418, 9446, 17733, 18388, 18537, 275700,
        } },
    },
}
ns.ClassBiomeEN = ns.ClassBiome
