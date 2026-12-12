local ns = _G.DF_NS or {}

if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end

-- English text for ns.ClassEnchantGuide. Patches the base table in place (by npc key,
-- group/item index, quest id, item id, boss npc id) so upstream structural changes carry over.
local G = ns.ClassEnchantGuide
if type(G) ~= "table" then return end

local function patch(dst, src)
    if type(dst) ~= "table" then return end
    for k, v in pairs(src) do dst[k] = v end
end

local npcs = G.npcs or {}
patch(npcs.lydros, { name = "Lorekeeper Lydros", loc = "Dire Maul" })
patch(npcs.mathredis, { name = "Mathredis Firestar", loc = "Burning Steppes" })

local groupText = {
    lydros = {
        note = "Alliance / Horde · 1,650 XP per turn-in · +200 Shen'dralar reputation",
        effects = { [7483] = "+1% Haste", [7484] = "+8 Healing and Spell Damage", [7485] = "+1% Dodge" },
    },
    mathredis = {
        note = "Besides the materials, each arcanum costs an extra 30 gold",
        effects = {
            [4463] = "+150 Mana", [4481] = "+100 Health", [4482] = "+125 Armor", [4483] = "+20 Fire Resistance",
            [4484] = "+8 Agi / Int / Spi / Str / Sta (pick one)",
        },
    },
}
for _, g in ipairs(G.groups or {}) do
    local t = groupText[g.npc]
    if t then
        g.note = t.note
        for _, it in ipairs(g.items or {}) do
            if t.effects[it.quest] then it.effect = t.effects[it.quest] end
        end
    end
end

local BOTH = "Both factions"
local PYLON_MOBS = "Devilsaur / Ironhide Devilsaur / Tyrant Devilsaur / Stegodon, etc."
local questText = {
    [2603] = {
        name = "Vulture's Vigor", npc = "Bloodmage Lynnore", zone = "Blasted Lands", skill = "Spiritual Domination",
        obj = {
            [8396] = { "Vulture Gizzard", "Black Slayer / Bonepicker / Spiteflayer" },
            [8391] = { "Snickerfang Jowl", "Starving Snickerfang / Snickerfang Hyena / Ravage" },
        },
    },
    [2583] = {
        name = "A Boar's Vitality", npc = "Bloodmage Drazial", zone = "Blasted Lands", skill = "Spirit of Boar",
        obj = {
            [8392] = { "Blasted Boar Lung", "Ashmane Boar / Helboar / Grunter" },
            [8393] = { "Scorpok Pincer", "Scorpok Stinger / Clack the Reaver" },
            [8394] = { "Basilisk Brain", "Redstone Basilisk / Redstone Crystalhide / Deatheye" },
        },
    },
    [4382] = {
        name = "Crystal Force", npc = "Eastern Crystal Pylon", zone = "Un'Goro Crater",
        obj = { [11185] = { "Green Power Crystal", PYLON_MOBS }, [11184] = { "Blue Power Crystal", PYLON_MOBS } },
    },
    [4383] = {
        name = "Crystal Ward", npc = "Western Crystal Pylon", zone = "Un'Goro Crater",
        obj = { [11186] = { "Red Power Crystal", PYLON_MOBS }, [11185] = { "Green Power Crystal", PYLON_MOBS } },
    },
    [4386] = {
        name = "Crystal Spire", npc = "Eastern Crystal Pylon", zone = "Un'Goro Crater",
        obj = { [11188] = { "Yellow Power Crystal", PYLON_MOBS }, [11184] = { "Blue Power Crystal", PYLON_MOBS } },
    },
}
for qid, t in pairs(questText) do
    local q = G.questInfo and G.questInfo[qid]
    if type(q) == "table" then
        q.name = t.name
        q.faction = BOTH
        patch(q.start, { npc = t.npc, zone = t.zone })
        patch(q["end"], { npc = t.npc, zone = t.zone })
        for _, o in ipairs(q.objectives or {}) do
            local ot = t.obj[o.item]
            if ot then o.name, o.mobs = ot[1], ot[2] end
        end
        if type(q.rewards) == "table" and q.rewards.skill then q.rewards.skill = t.skill or q.rewards.skill end
    end
end

local matSrc = {
    [18335] = "World drop",
    [14344] = "Disenchanting (high-level gear)",
    [12938] = "Gathered from \"Blood of Heroes\" ground objects in the Eastern / Western Plaguelands",
    [12753] = "Drops in Scholomance",
    [12735] = "Drops in Stratholme (Ramstein the Gorger)",
    [11754] = "World drop",
    [11752] = "Drops from Restless Shades in Deadwind Pass",
    [8424] = "Reward from the Blasted Lands quest \"Vulture's Vigor\"",
    [8411] = "Reward from the Blasted Lands quest \"A Boar's Vitality\"",
    [11952] = "Gathered from Night Dragon plants in Felwood",
    [11564] = "Reward from the Un'Goro Crater quest \"Crystal Ward\"",
    [11753] = "Drops from Restless Shades in Deadwind Pass",
    [11567] = "Reward from the Un'Goro Crater quest \"Crystal Spire\"",
    [11751] = "Drops from Restless Shades in Deadwind Pass",
    [11951] = "Gathered from Whipper Root plants in Felwood",
    [11563] = "Reward from the Un'Goro Crater quest \"Crystal Force\"",
}
local bossName = {
    [10505] = "Instructor Malicia", [10901] = "Lorekeeper Polkelt", [10507] = "The Ravenian",
    [10502] = "Lady Illucia Barov", [10439] = "Ramstein the Gorger",
}
for id, m in pairs(G.mats or {}) do
    if matSrc[id] then m.src = matSrc[id] end
    for _, b in ipairs(m.dungeonBosses or {}) do
        if bossName[b.npc] then b.name = bossName[b.npc] end
    end
end
