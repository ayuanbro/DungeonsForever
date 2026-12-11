local ns = _G.DF_NS
if type(ns) ~= "table" then return end

local locale = (type(DF_Locale) == "function" and DF_Locale()) or (type(GetLocale) == "function" and GetLocale())
if locale ~= "enUS" then return end

-- 英文客户端：补充任务的英文名与地区名（只覆盖文字，等级/阵营等数据仍在 Data_QuestExtra.lua）
-- enUS: English names and zones for the extra quests (text only; levels/faction stay in Data_QuestExtra.lua).
-- 标准任务用官方英文名，服务器自定义任务为翻译 / Stock quests use official names; server-custom ones are translations.
local NAME = {
    [1] = "Simple Parchment",
    [620] = "The Monogrammed Sash",
    [785] = "A Strategic Alliance",
    [908] = "Amongst the Ruins",
    [909] = "Baron Aquanis",
    [999] = "A Nightmare Come True",
    [1005] = "Escape from Shadowfang Keep",
    [1006] = "Escape from Shadowfang Keep",
    [1099] = "Goblins Win!",
    [1174] = "Gnomes Win!",
    [1263] = "The Burning Inn",
    [1281] = "Jim's Song",
    [1283] = "Fire at the Shady Rest",
    [1288] = "Vimes's Report",
    [1500] = "Waking Naralex",
    [3366] = "The Glowing Shard",
    [3381] = "Meeting the Master",
    [3482] = "The Pocked Black Box",
    [3911] = "The Last Element",
    [4299] = "Building the PX83-Enigma",
    [5383] = "Krastinov's Bag of Horrors",
    [6131] = "Timbermaw Ally",
    [6221] = "Deadwood of the North",
    [7487] = "Attunement to the Core",
    [7908] = "Arena Grandmaster",
    [7961] = "Waskily Wabbits!",
    [7962] = "Wabbit Pelts",
    [8259] = "A More Fitting Reward",
    [8530] = "The Alliance Needs Singed Corestones!",
    [8617] = "The Horde Needs Singed Corestones!",
    [9556] = "To the Victor Go the Spoils",
    [81768] = "Ashenvale Mission I: Defeat Satyrs",
    [81769] = "Ashenvale Mission II: Defeat Treants",
    [81770] = "Ashenvale Mission III: Defeat Dragonkin",
    [81771] = "Ashenvale Mission IV: Dragon Intelligence",
    [81772] = "Ashenvale Mission V: Satyr Intelligence",
    [81773] = "Ashenvale Mission VI: Treant Intelligence",
    [81774] = "Ashenvale Mission VII: Recover Dream Engine",
    [81775] = "Ashenvale Mission VIII: Recover Azsharan Prophecy",
    [81776] = "Ashenvale Mission IX: Recover Dream-Touched Dragon Egg",
    [81777] = "Ashenvale Mission X: Dreamroot",
    [81778] = "Ashenvale Mission XI: Fool's Gold Dust",
    [81779] = "Ashenvale Mission XII: Dream-Infused Dragonscale",
    [81780] = "Ashenvale Mission XIII: Defeat Larsera",
    [81781] = "Ashenvale Mission XIV: Defeat Zalius",
    [81782] = "Ashenvale Mission XV: Defeat Shredder 9000",
    [81783] = "Ashenvale Mission XVI: Rescue Alyssian Windcaller",
    [81784] = "Ashenvale Mission XVII: Rescue Doran Dreambough",
    [81785] = "Ashenvale Mission XVIII: Rescue Maseara Autumnmoon",
    [82060] = "Secret Chemistry",
    [82083] = "The Broken Ritual",
    [84185] = "Anthion's Parting Words",
    [84197] = "Saving the Best for Last",
    [84198] = "Saving the Best for Last",
    [84199] = "Saving the Best for Last",
    [84204] = "Saving the Best for Last",
    [84205] = "Saving the Best for Last",
    [84206] = "Saving the Best for Last",
    [84207] = "Saving the Best for Last",
    [91903] = "Sealed Crate",
    [92454] = "Welcome!",
    [92521] = "The Demon Tower",
    [93163] = "Heart of the Annihilator",
    [93173] = "Rusty Gizmo",
    [93451] = "The Illusion Conundrum",
    [93689] = "Friend of the Kirin Tor",
    [94898] = "Raging Winds (not yet available)",
    [94901] = "Hopping Helpers",
    [94902] = "Valanaar Vintage",
    [95331] = "Vial of Whispers",
    [95555] = "Corrupted Nature",
    [95818] = "Rush Job",
    [95820] = "Kalorek",
    [95821] = "Rush Job",
    [96020] = "Playing with Fire",
    [96265] = "Corrupted Gem",
    [96384] = "Legacy Reward: Spectral Bear Guild Tabard",
    [96735] = "Cheers!?",
    [97413] = "Anthion's Parting Words",
    [97414] = "Saving the Best for Last",
    [97449] = "Anthion's Parting Words",
    [98447] = "House Varo",
    [98830] = "The Shattered Warblade",
    [98918] = "Conquer the Isles",
    [98919] = "Conquer the Island",
    [99145] = "A Winter Veil Gift",
    [99367] = "Epic Mount",
}

local ZONE = {
    ["北郡山谷"] = "Northshire Valley",
    ["千针石林"] = "Thousand Needles",
    ["厄运之槌"] = "Dire Maul",
    ["哀嚎洞穴"] = "Wailing Caverns",
    ["奥格瑞玛"] = "Orgrimmar",
    ["尘泥沼泽"] = "Dustwallow Marsh",
    ["影牙城堡"] = "Shadowfang Keep",
    ["暗矛群岛"] = "Darkspear Isles",
    ["暮色森林"] = "Duskwood",
    ["木喉要塞"] = "Timbermaw Hold",
    ["杜隆塔尔"] = "Durotar",
    ["泽风岛"] = "Zephras Isle",
    ["海加尔山"] = "Hyjal",
    ["灰谷"] = "Ashenvale",
    ["灼热峡谷"] = "Searing Gorge",
    ["熔火之心"] = "Molten Core",
    ["燃烧平原"] = "Burning Steppes",
    ["艾尔文森林"] = "Elwynn Forest",
    ["艾萨拉"] = "Azshara",
    ["荆棘谷"] = "Stranglethorn Vale",
    ["菲拉斯"] = "Feralas",
    ["贫瘠之地"] = "The Barrens",
    ["费伍德森林"] = "Felwood",
    ["辛德拉"] = "Shen'dralar",
    ["达拉然"] = "Dalaran",
    ["通灵学院"] = "Scholomance",
    ["铁炉堡"] = "Ironforge",
    ["阿塔哈卡神庙"] = "Temple of Atal'Hakkar",
    ["黑石深渊"] = "Blackrock Depths",
}

local function patch(id, x)
    if type(x) == "table" then
        if NAME[id] then x[1] = NAME[id] end
        if x[3] and ZONE[x[3]] then x[3] = ZONE[x[3]] end
    end
    return x
end

-- 2.2.51 起 ns.QuestExtra 是按需解码的惰性表（SearchStore），且空闲后会被释放重读，
-- 所以不能只在加载时改一遍：包住 __index，每次取到条目时再换成英文。
-- Since 2.2.51 ns.QuestExtra is a lazy box decoded on demand (SearchStore) and dropped again when idle,
-- so a one-off pass at load time no longer sticks: wrap __index and translate each entry as it is read.
local box = ns.QuestExtra
if type(box) == "table" then
    local mt = getmetatable(box)
    if type(mt) == "table" and type(mt.__index) == "function" then
        local raw = mt.__index
        mt.__index = function(t, k) return patch(k, raw(t, k)) end
    end
    for id, x in pairs(box) do patch(id, x) end
end
