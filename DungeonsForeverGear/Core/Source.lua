-- Core/Source.lua  (prototype; load after Data/SourceDefs.lua and Data/SourceNames.lua)
--
-- Item drop sources by ID. Logic reads the record, never the displayed text, so every
-- language sorts and filters the same way.
--
--   ns.SrcOf[itemId]   = index into ns.SrcDefs
--   ns.SrcDefs[index]  = { k = kind, who = ref, at = ref, sub = ref, also = ref, zone = ref,
--                          prof = key, lvl = number, rare = true, inst = key or { keys } }
--     who  = NPC / object / quest the item comes from      at   = the place
--     sub  = a boss, NPC or spot inside that place         also = a second place ("A / B")
--     zone = zone of a quest whose "at" is the quest       inst = dungeon key, when "at" does not give it
--   ns.SrcNames[ref]   = { zhCN = , enUS = , zhTW = , <flags>, inst = dungeon key, zone = AreaTable id }
--
--   ref = "zone:3428" | "npc:15727" | "quest:93196" | "faction:469" | "object:179564"   real WoW IDs
--         "inst:dire_maul_east"  a wing (shares its zone), keyed like ns.DungeonData
--         "prof:tailoring" | "zones:3" | "x:trash"   profession, "3 zones", no WoW ID
--
--     zones, quests and factions are named by the game (Src.Name). Their zhCN text is the author's own
--     wording; any other language listed here is wording to use instead of the game's.
--   ns.SrcKindEn[itemId] = mob name only the current enUS table has (enUS only)
--   ns.SrcKinds[k] / ns.SrcProfs[prof] = { zhCN = , enUS = , zhTW = }
--
-- Every function returns nil when the item has no record, so callers can fall back to the old code.
local ns = _G.DF_NS
if type(ns) ~= "table" then return end

local Src = {}
ns.Src = Src

local NONE = {}

local CATEGORY = {
    boss = "boss", dungeon = "boss", bosses = "boss",
    quest = "quest", questline = "quest",
    vendor = "vendor",
    craft = "craft", craftnamed = "craft", crafted = "craft",
    world = "rare", mob = "rare", anyenemy = "rare", rare = "rare", trashdrop = "rare", object = "rare",
}

local FILTER = {
    vendor = "vendor", quest = "quest", world = "world", object = "world",
    alliance = "unknown", horde = "unknown", craft = "craft", craftnamed = "craft",
}

local MOB = { mob = true, anyenemy = true, rare = true, trashdrop = true }
local OPEN_WORLD = { world = true, mob = true, anyenemy = true }

function Src.Rec(id)
    local n = ns.SrcOf and ns.SrcOf[id]
    return n and ns.SrcDefs[n] or nil
end

local function placeOf(r)
    return r.at and ns.SrcNames[r.at] or NONE
end

-- a flag on the place, or on the boss / NPC named inside it
local function flag(r, name)
    if placeOf(r)[name] then return true end
    local s = r.sub and ns.SrcNames[r.sub]
    return s and s[name] or false
end

-- Dungeon key(s) as used by ns.DungeonData and BG.INST_EXTRA: a string, a list, or nil
function Src.Inst(id)
    local r = Src.Rec(id)
    if not r then return nil end
    return placeOf(r).inst or r.inst
end

-- Replaces the text part of CatKind (BisUI.lua).
-- raidsKnown: BG.InstBuild has finished. CatKind only recognises raid places after that
-- (InstBuild adds their names to BG.__instNames), and InstBuild itself relies on it.
function Src.Category(id, raidsKnown)
    local r = Src.Rec(id)
    if not r then return nil end
    if flag(r, "pvp") then return "pvp" end
    local c = CATEGORY[r.k]
    if c == "boss" or c == "quest" or c == "vendor" then return c end
    if flag(r, "crafted") then return "craft" end
    if c then return c end
    if r.at then
        if r.rare or flag(r, "rare") then return "rare" end
        if flag(r, "dungeon") or (raidsKnown and flag(r, "raidplace")) then return "boss" end
        return "rare"
    end
    return "other"
end

-- Replaces the text part of SrcKindOf (GearUI.lua).
-- Second result: true when the kind alone decides; false when G.srcOf should be asked first.
function Src.Filter(id)
    local r = Src.Rec(id)
    if not r then return nil end
    local f = FILTER[r.k]
    if f then return f, true end
    if flag(r, "crafted") then return "craft", true end
    if MOB[r.k] then return "mob", false end
    if flag(r, "raid") then return "raid", false end
    if r.rare or flag(r, "wboss") or flag(r, "rare") then return "mob", false end
    return "dungeon", false
end

-- Replaces the text part of WishBucketOf (GearUI.lua).
-- Returns a bucket name, or "place" plus a key and a label for that place.
function Src.WishBucket(id)
    local r = Src.Rec(id)
    if not r then return nil end
    if OPEN_WORLD[r.k] then return "world" end
    if r.k == "quest" or r.k == "vendor" then return r.k end
    if r.k == "craft" or r.k == "craftnamed" or placeOf(r).crafted then return "craft" end
    if r.at then return "place", r.at .. "|" .. (r.sub or r.also or ""), Src.Place(r) end
    return "misc"
end

local function pick(t, loc)
    return t[loc] or t.enUS or t.zhCN
end

-- Quest titles arrive from the server a moment after they are asked for. Ask a few at a time.
-- GearUI redraws on QUEST_DATA_LOAD_RESULT.
local asked, queue, running = {}, {}, false
local pending = false   -- set when a title was not there yet: that text must not be kept
local function askNext()
    for _ = 1, 10 do
        local id = table.remove(queue)
        if not id then running = false return end
        pcall(C_QuestLog.RequestLoadQuestByID, id)
    end
    C_Timer.After(0.1, askNext)
end

local function questTitle(id)
    local QL = C_QuestLog
    if not (QL and QL.GetTitleForQuestID) then return nil end
    local ok, t = pcall(QL.GetTitleForQuestID, id)
    if ok and type(t) == "string" and t ~= "" then return t end
    pending = true
    if not asked[id] and QL.RequestLoadQuestByID and C_Timer and C_Timer.After then
        asked[id] = true
        queue[#queue + 1] = id
        if not running then
            running = true
            C_Timer.After(0, askNext)
        end
    end
end

-- The game's own name for a WoW ID, in the language the game runs in
local function gameName(ref, loc)
    if GetLocale and GetLocale() ~= loc then return nil end
    local kind, id = string.match(ref, "^(%a+):(%d+)$")
    id = tonumber(id)
    local ok, v
    if kind == "quest" then
        return questTitle(id)
    elseif kind == "zone" then
        if C_Map and C_Map.GetAreaInfo then ok, v = pcall(C_Map.GetAreaInfo, id) end
    elseif kind == "faction" then
        if C_Reputation and C_Reputation.GetFactionDataByID then
            ok, v = pcall(C_Reputation.GetFactionDataByID, id)
            v = ok and type(v) == "table" and v.name or nil
        elseif GetFactionInfoByID then
            ok, v = pcall(GetFactionInfoByID, id)
        end
    end
    if ok and type(v) == "string" and v ~= "" then return v end
end

function Src.Name(ref, loc)
    if not ref then return nil end
    loc = loc or DF_Locale()
    local n = string.match(ref, "^zones:(%d+)$")
    if n then
        if loc == "zhCN" then return n .. "个区域" elseif loc == "zhTW" then return n .. "個區域" end
        return n .. " zones"
    end
    local p = string.match(ref, "^prof:(.+)$")
    local e = p and ns.SrcProfs[p] or ns.SrcNames[ref]
    if not e then return nil end
    if loc == "zhCN" then return e.zhCN end
    -- a quest name listed here is only used until the game has loaded the title
    if e[loc] and string.sub(ref, 1, 6) ~= "quest:" then return e[loc] end
    return gameName(ref, loc) or pick(e, loc)
end

-- The place of a record: "Molten Core · Garr", "Ironforge / Orgrimmar", "Rare, Wetlands"
function Src.Place(r, loc)
    if not r.at then return nil end
    loc = loc or DF_Locale()
    local zh = loc == "zhCN" or loc == "zhTW"
    -- a quest reward: Chinese clients show the quest, others its zone (the quest is named before it)
    if r.zone and not zh then return Src.Name(r.zone, loc) end
    local t = Src.Name(r.at, loc)
    if r.rare then return (zh and "稀有，" or "Rare, ") .. (t or "") end
    local s = r.sub and Src.Name(r.sub, loc)
    if s then return (t or "") .. (zh and "·" or " · ") .. s end
    local a = r.also and Src.Name(r.also, loc)
    if a then return (t or "") .. (zh and "/" or " / ") .. a end
    return t
end

-- Display text: kind (or NPC name) and place, in the player's language
function Src.Text(id, loc)
    local r = Src.Rec(id)
    if not r then return nil end
    loc = loc or DF_Locale()
    local place = Src.Place(r, loc)
    local detail = loc == "enUS" and ns.SrcKindEn and ns.SrcKindEn[id]
    if loc == "enUS" and r.k == "quest" and not r.who then
        local q = ns.GearSrcQ and ns.GearSrcQ[id]
        local title = q and gameName("quest:" .. q, loc)
        if title then detail = "Quest: " .. title end
    end
    if detail then
        -- a few quest rewards have the quest's own name as their place: show it once
        if place and detail == "Quest: " .. place then place = nil end
        return detail, place
    end
    local kind
    if r.k == "craft" then
        local name = pick(ns.SrcProfs[r.prof], loc)
        if loc == "enUS" then
            kind = name .. " (" .. r.lvl .. ")"
        else
            kind = name .. "（" .. r.lvl .. "）"
        end
    elseif r.k == "questline" then
        kind = pick(ns.SrcKinds.questline, loc) .. Src.Name(r.who, loc)
    elseif r.who then
        kind = Src.Name(r.who, loc)
    else
        kind = pick(ns.SrcKinds[r.k], loc)
    end
    return kind, place
end

-- Class Guides page: kind letter, place, boss (the three fields of its rows)
local GUIDE = {
    boss = "b", dungeon = "b", bosses = "b", mob = "b", anyenemy = "b", rare = "b", trashdrop = "b", object = "b",
    quest = "q", questline = "q", vendor = "v", world = "w",
    craft = "c", craftnamed = "c", crafted = "c",
}
local NAMED = { bosses = true, mob = true, trashdrop = true, object = true }

function Src.Guide(id, loc)
    local r = Src.Rec(id)
    if not r then return nil end
    loc = loc or DF_Locale()
    local k = GUIDE[r.k]
    if k ~= "q" and k ~= "v" and flag(r, "crafted") then k = "c" end
    if k == "c" then return k, (Src.Text(id, loc)), "" end
    if k and k ~= "b" then return k, Src.Place(r, loc) or "", "" end
    if not r.at then return "n", Src.Text(id, loc) or "", "" end
    if r.sub then return "b", Src.Name(r.at, loc) or "", Src.Name(r.sub, loc) or "" end
    local boss = r.who and Src.Name(r.who, loc) or NAMED[r.k] and pick(ns.SrcKinds[r.k], loc)
    return "b", Src.Place(r, loc) or "", boss or ""
end

-- For an item that has no record yet (new in an update): the author's Chinese place or boss name in the
-- player's language. Only for showing, never for deciding anything. Unknown text comes back unchanged.
local byZh
function Src.Localize(text, loc)
    loc = loc or DF_Locale()
    if loc == "zhCN" or type(text) ~= "string" or text == "" then return text end
    if not byZh then
        byZh = {}
        local from = {}
        for ref, e in pairs(ns.SrcNames) do
            -- two entries can share a Chinese name: always take the same one
            if e.zhCN and (not from[e.zhCN] or ref < from[e.zhCN]) then byZh[e.zhCN], from[e.zhCN] = ref, ref end
        end
        for _, e in pairs(ns.SrcKinds) do
            if e.zhCN and not byZh[e.zhCN] then byZh[e.zhCN] = e end
        end
    end
    local e = byZh[text]
    if type(e) == "string" then return Src.Name(e, loc) or text end
    return e and pick(e, loc) or text
end

function Src.IsRaid(id)
    local r = Src.Rec(id)
    return r and (flag(r, "raid") or flag(r, "raidplace")) and true or false
end

local function idOf(ref, kind)
    return ref and tonumber(string.match(ref, "^" .. kind .. ":(%d+)$")) or nil
end

-- NPC ID of the boss or mob that drops the item
function Src.Npc(id)
    local r = Src.Rec(id)
    if not r or r.k == "quest" or r.k == "questline" or r.k == "vendor" then return nil end
    return idOf(r.sub, "npc") or idOf(r.who, "npc")
end

-- Faction ID, when the item is sold by a faction's quartermaster
function Src.Faction(id)
    local r = Src.Rec(id)
    return r and idOf(r.at, "faction")
end

-- ns.GearSrc, the old "kind|place" text, now comes from the IDs, in the player's language. Each
-- language used to ship its own copy, and the Chinese one, loaded first, won on every client.
local old = ns.GearSrc
ns.GearSrc = setmetatable({}, { __index = function(t, id)
    if id == nil then return nil end
    pending = false
    local k, p = Src.Text(id)
    local v
    if k then
        v = p and (k .. "|" .. p) or k
    elseif old and DF_Locale() == "zhCN" then
        v = old[id]
    end
    if v and not pending then rawset(t, id, v) end
    return v
end })
ns.EnsureGearSrc = function() return ns.GearSrc end
