local ns = _G.DF_NS
if type(ns) ~= "table" or type(ns.GearSrcList) ~= "table" then return end

local Src = {}
ns.GearSrc = Src

local rowOf = {}
for _, r in ipairs(ns.GearSrcList) do
    for _, id in ipairs(r.items) do rowOf[id] = r end
end

local RAID = {
    mc = true, bwl = true, aq40 = true, aq20 = true, zg = true, naxx = true, ony = true,
    barrow_deeps = true, hyjal_summit = true,
}
local WORLD_BOSS = { emerald = true, azuregos = true, kazzak = true, silithus = true }
local PVP_ZONE = { [2597] = true, [3358] = true }
local OPEN_WORLD = { world = true, mob = true, anyenemy = true }
local CATEGORY = {
    boss = "boss", bosses = "boss", quest = "quest", vendor = "vendor", craft = "craft",
    world = "rare", mob = "rare", anyenemy = "rare", rare = "rare", trashdrop = "rare", object = "rare",
}
local FILTER = { vendor = "vendor", quest = "quest", world = "world", object = "world", craft = "craft" }
local MOB = { mob = true, anyenemy = true, rare = true, trashdrop = true }

local function hasPlace(r)
    return r.zone or r.zones or r.inst or r.faction or r.item or r.name
end

function Src.Rec(id)
    return rowOf[id]
end

function Src.All()
    return rowOf
end

function Src.Inst(id)
    local r = rowOf[id]
    if not r then return nil end
    return r.inst or r.zone and ns.GearSrcInst[r.zone] or nil
end

function Src.IsRaid(id)
    return RAID[Src.Inst(id)] == true
end

function Src.Category(id)
    local r = rowOf[id]
    if not r then return nil end
    if r.name == "pvp" or PVP_ZONE[r.zone] then return "pvp" end
    if CATEGORY[r.kind] then return CATEGORY[r.kind] end
    if not hasPlace(r) then return "other" end
    return not r.rare and Src.Inst(id) and "boss" or "rare"
end

function Src.Filter(id)
    local r = rowOf[id]
    if not r then return nil end
    if FILTER[r.kind] then return FILTER[r.kind], true end
    if MOB[r.kind] then return "mob", false end
    local inst = Src.Inst(id)
    if RAID[inst] then return "raid", false end
    if r.rare or WORLD_BOSS[inst] then return "mob", false end
    return "dungeon", false
end

function Src.WishGroup(id)
    local r = rowOf[id]
    if not r then return nil end
    if OPEN_WORLD[r.kind] then return "world" end
    if r.kind == "quest" or r.kind == "vendor" or r.kind == "craft" then return r.kind end
    local npc = r.kind ~= "npc" and (r.npc or r.encounter)
    if not (hasPlace(r) or npc) then return "misc" end
    local key = {}
    for _, f in ipairs({ "zone", "zones", "inst", "faction", "item", "name" }) do
        if r[f] then key[#key + 1] = f .. ":" .. r[f] break end
    end
    if npc then key[#key + 1] = "npc:" .. npc end
    return "place", table.concat(key, "|"), Src.Place(id) or (Src.Text(id))
end

function Src.Npc(id)
    local r = rowOf[id]
    if not r or CATEGORY[r.kind] == "quest" or CATEGORY[r.kind] == "vendor" then return nil end
    return r.npc, r.encounter
end

function Src.Faction(id)
    local r = rowOf[id]
    return r and r.faction
end

local NPC, QUEST, ITEM = {}, {}, {}
local queue, running = {}, false
local listeners = {}
local MAX_TRIES = 4

function Src.OnNames(f)
    listeners[#listeners + 1] = f
end

local function npcName(id)
    return ns.NpcName and ns.NpcName(id)
end

local function questName(id)
    local ok, v = pcall(C_QuestLog.GetTitleForQuestID, id)
    if ok and type(v) == "string" and v ~= "" then return v end
    if C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, id) end
end

local function itemName(id)
    local ok, v = pcall(C_Item.GetItemNameByID, id)
    if ok and type(v) == "string" and v ~= "" then return v end
    if C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
end

local step
local function later(t)
    if running then return end
    running = true
    C_Timer.After(t, step)
end

step = function()
    running = false
    local got, again = false, {}
    for _ = 1, 10 do
        local e = table.remove(queue, 1)
        if not e then break end
        local v = e.read(e.id)
        e.tries = e.tries + 1
        if type(v) == "string" and not (issecretvalue and issecretvalue(v)) and v ~= "" then
            e.name, got = v, true
        elseif e.tries < MAX_TRIES then
            again[#again + 1] = e
        end
    end
    if #again > 0 then
        C_Timer.After(again[1].tries, function()
            for i = 1, #again do queue[#queue + 1] = again[i] end
            later(0)
        end)
    end
    if #queue > 0 then later(0.1) end
    if got then
        for i = 1, #listeners do pcall(listeners[i]) end
    end
end

local function ask(cache, id, read)
    local e = cache[id]
    if not e then
        if not (C_Timer and C_Timer.After) then return nil end
        e = { id = id, read = read, tries = 0 }
        cache[id] = e
        queue[#queue + 1] = e
        later(0)
    end
    return e.name
end

local lootNpc
local function lootName(npc, enc)
    if not lootNpc then
        lootNpc = {}
        for _, list in pairs(ns.DungeonLoot or {}) do
            for _, row in ipairs(list) do
                if row.npc then lootNpc[row.npc] = row end
            end
        end
    end
    if npc then return ns.LootBossName(lootNpc[npc]) end
    local slug, key = ns.LootByEncounter(enc)
    return key and ns.BossName(slug, key)
end

local function lootGroup(id)
    for _, row in ipairs(ns.DungeonLoot and ns.DungeonLoot[Src.Inst(id)] or {}) do
        for _, it in ipairs(row.items) do
            if (type(it) == "table" and it[1] or it) == id then return ns.LootBossName(row) end
        end
    end
end

local function dungeonName(key)
    for _, d in ipairs(ns.DungeonData and ns.DungeonData.dungeons or {}) do
        if d.id == key then return DF_Locale() == "enUS" and d.nameEn or d.name end
    end
end

local function call(f, ...)
    local ok, v = pcall(f, ...)
    if ok and type(v) == "table" then v = v.name end
    if ok and type(v) == "string" and v ~= "" then return v end
end

local NAME = {
    npc = function(id) return C_TooltipInfo and ask(NPC, id, npcName) or lootName(id) end,
    encounter = function(id) return lootName(nil, id) end,
    quest = function(id) return C_QuestLog and C_QuestLog.GetTitleForQuestID and ask(QUEST, id, questName) or nil end,
    item = function(id) return C_Item and C_Item.GetItemNameByID and ask(ITEM, id, itemName) or nil end,
    zone = function(id)
        local inst = ns.GearSrcInst[id]
        return inst and dungeonName(inst) or C_Map and C_Map.GetAreaInfo and call(C_Map.GetAreaInfo, id)
    end,
    zones = function(n) return ns.GearSrcNames.zones:format(n) end,
    faction = function(id) return C_Reputation and C_Reputation.GetFactionDataByID and call(C_Reputation.GetFactionDataByID, id) end,
    inst = function(key) return dungeonName(key) or ns.GearSrcNames[key] end,
    name = function(key) return ns.GearSrcNames[key] end,
}

function Src.Name(field, v)
    return v and NAME[field] and NAME[field](v) or nil
end

local function where(r)
    for _, f in ipairs({ "zone", "zones", "faction", "item", "name", "inst" }) do
        if r[f] then return Src.Name(f, r[f]) end
    end
end

local function who(r)
    return Src.Name("npc", r.npc) or Src.Name("encounter", r.encounter)
end

function Src.Place(id)
    local r, T = rowOf[id], ns.GearSrcNames
    if not r then return nil end
    local a, b, c = where(r), r.kind ~= "npc" and who(r) or nil, Src.Name("zone", r.zone2)
    if not a then return b end
    if r.rare then return T.rarely:format(a) end
    if b then return T.inside:format(a, b) end
    if c then return T.both:format(a, c) end
    return a
end

function Src.Text(id)
    local r, T = rowOf[id], ns.GearSrcNames
    if not r then return nil end
    local place = Src.Place(id)
    if r.kind == "quest" then
        local title = Src.Name("quest", r.quest or ns.GearSrcQ and ns.GearSrcQ[id])
        return title and T.title:format(title) or T.quest, place
    elseif r.kind == "craft" and r.profession then
        return r.skill and T.skill:format(T[r.profession], r.skill) or T[r.profession], place or T.craft
    end
    return r.kind == "loot" and lootGroup(id) or r.kind == "npc" and who(r) or T[r.kind] or Src.Inst(id) and T.boss or T.mob, place
end

local LETTER = { quest = "q", vendor = "v", world = "w", craft = "c" }
local NAMED = { boss = true, rare = true, anyenemy = true }
function Src.Guide(id)
    local r = rowOf[id]
    if not r then return nil end
    local k = LETTER[r.kind]
    if k == "c" then return k, (Src.Text(id)), "" end
    if k then return k, r.kind == "quest" and Src.Name("quest", r.quest) or Src.Place(id) or "", "" end
    local kind, place = Src.Text(id)
    if r.kind ~= "npc" and (r.npc or r.encounter) then
        local a = where(r)
        if a then return "b", a, who(r) or "" end
    elseif not hasPlace(r) then
        return "n", kind, ""
    end
    return "b", place or "", not NAMED[r.kind] and kind or ""
end
