local _, ns = ...
if type(ns) ~= "table" or type(ns.DungeonLoot) ~= "table" then return end

local NO_LOOT = {
    uldaman = {
        { npc = 6907, en = "Eric \"The Swift\"", zh = "埃瑞克" },
        { npc = 6908, en = "Olaf", zh = "奥拉夫" },
    },
    shapers_terrace = { { npc = 261811, en = "Tor'Rel" } },
    city_of_dalaran = { { key = "arcanic_enigma", en = "Arcanic Enigma", zh = "奥术之谜" } },
}

local byEnc = {}
for slug, list in pairs(ns.DungeonLoot) do
    for i = 1, #list do
        local row = list[i]
        local enc = type(row.enc) == "table" and row.enc or { row.enc }
        for j = 1, #enc do byEnc[enc[j]] = { slug, row.npc or row.key or row.kind } end
    end
end

function ns.LootKey(row)
    return row.npc or row.key or row.kind
end

local rowOf
function ns.BossRow(slug, key)
    if not rowOf then
        rowOf = {}
        for _, src in ipairs({ ns.DungeonLoot, NO_LOOT }) do
            for s, list in pairs(src) do
                rowOf[s] = rowOf[s] or {}
                for i = 1, #list do
                    local k = ns.LootKey(list[i])
                    rowOf[s][k] = rowOf[s][k] or list[i]
                end
            end
        end
    end
    return rowOf[slug] and rowOf[slug][key]
end

local npcNames = {}
function ns.NpcName(id)
    if type(id) ~= "number" then return nil end
    if npcNames[id] then return npcNames[id] end
    if not (C_TooltipInfo and C_TooltipInfo.GetHyperlink) then return nil end
    local ok, d = pcall(C_TooltipInfo.GetHyperlink, "unit:Creature-0-0-0-0-" .. id .. "-0000000000")
    local line = ok and type(d) == "table" and type(d.lines) == "table" and d.lines[1]
    local v = line and line.leftText
    if type(v) == "string" and v ~= "" and not (issecretvalue and issecretvalue(v)) then
        npcNames[id] = v
        return v
    end
end

function ns.InstName(id)
    if type(id) ~= "number" or type(GetRealZoneText) ~= "function" then return nil end
    local ok, v = pcall(GetRealZoneText, id)
    if ok and type(v) == "string" and v ~= "" then return v end
end

function ns.MapName(id)
    if type(id) ~= "number" or not (C_Map and C_Map.GetMapInfo) then return nil end
    local ok, mi = pcall(C_Map.GetMapInfo, id)
    if ok and type(mi) == "table" and type(mi.name) == "string" and mi.name ~= "" then return mi.name end
end

function ns.NameWithEn(name, en)
    if type(en) ~= "string" or en == "" or not name:find("[\228-\233][\128-\191][\128-\191]") then return name end
    return name .. "  " .. en
end

local function CallName(f, id)
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, id)
    if ok and type(v) == "string" and v ~= "" then return v end
end

local NAME_OF = {
    npc = function(id) return ns.NpcName(id) end,
    map = function(id) return ns.MapName(id) end,
    inst = function(id) return ns.InstName(id) end,
    spell = function(id) return CallName(C_Spell and C_Spell.GetSpellName, id) end,
    quest = function(id) return CallName(C_QuestLog and C_QuestLog.GetTitleForQuestID, id) end,
    item = function(id)
        local v = CallName(C_Item and C_Item.GetItemNameByID, id)
        if not v and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        return v
    end,
}

local SPEC_LINE = {
    warrior = { arms = 26, fury = 256, prot = 257 },
    paladin = { holy = 594, prot = 267, ret = 184 },
    hunter = { bm = 50, mm = 163, surv = 51 },
    rogue = { assa = 253, combat = 38, sub = 39 },
    priest = { disc = 613, holy = 56, shadow = 78 },
    shaman = { ele = 375, enh = 373, resto = 374 },
    mage = { arcane = 237, fire = 8, frost = 6 },
    warlock = { affli = 355, demo = 354, destro = 593 },
    druid = { balance = 574, cat = -768, bear = -5487, resto = 573 },
}

function ns.SpecName(cls, key)
    if type(DF_Locale) == "function" and DF_Locale():sub(1, 2) == "zh" then return nil end
    local id = SPEC_LINE[cls] and SPEC_LINE[cls][key]
    if not id then return nil end
    if id < 0 then return NAME_OF.spell(-id) end
    return CallName(C_TradeSkillUI and C_TradeSkillUI.GetTradeSkillDisplayName, id)
end

function ns.ExpandNames(s)
    if type(s) ~= "string" or not s:find("{", 1, true) then return s end
    return (s:gsub("{(%a+):(%d+):?([^}]*)}", function(kind, id, fb)
        local f = NAME_OF[kind]
        return f and f(tonumber(id)) or (fb ~= "" and fb) or id
    end))
end

function ns.LootBossName(row)
    if type(row) ~= "table" then return nil end
    if row.name then return row.name end
    if row.kind == "trash" then return ns.L["小怪"] end
    if row.kind == "plans" then return ns.L["图纸"] end
    local v = ns.NpcName(row.npc)
    for i = 1, row.with and #row.with or 0 do
        local w = ns.NpcName(row.with[i])
        v = v and w and v .. " / " .. w
    end
    if v then return v end
    if row.zh and DF_Locale():sub(1, 2) == "zh" then return ns.L[row.zh] end
    return row.en
end

function ns.BossName(slug, key)
    return ns.LootBossName(ns.BossRow(slug, key)) or ns.NpcName(key) or tostring(key)
end

local function KeysFromOldNames(slug, t)
    local list = ns.DungeonLoot[slug]
    if type(list) ~= "table" or type(t) ~= "table" then return end
    for i = 1, #list do
        local en, key = list[i].en, ns.LootKey(list[i])
        if key ~= en and t[en] ~= nil then
            if t[key] == nil then t[key] = t[en] end
            t[en] = nil
        end
    end
end

function ns.UpgradeBossMarks(db)
    if type(db) ~= "table" then return end
    local kills = type(db.dungeon) == "table" and db.dungeon.bossKill
    for slug, row in pairs(type(kills) == "table" and kills or {}) do
        if type(row) == "table" then KeysFromOldNames(slug, row.k) end
    end
    for _, char in pairs(type(db.real) == "table" and db.real or {}) do
        for slug, marks in pairs(type(char) == "table" and char or {}) do KeysFromOldNames(slug, marks) end
    end
end

function ns.LootNote(row)
    local L, t = ns.L, {}
    if row.rare then t[#t + 1] = L["稀有"] end
    if row.summon then t[#t + 1] = L["任务召唤"] end
    if row.kind == "trash" then t[#t + 1] = L["副本内任意敌人"] end
    if row.kind == "plans" or row.kind == "object" then t[#t + 1] = L["宝箱或物件"] end
    if row.kind == "shared" then t[#t + 1] = L["两个团本共享掉落"] end
    if row.lv then t[#t + 1] = L["%d 级"]:format(row.lv) end
    return table.concat(t, " · ")
end

function ns.LootByEncounter(id)
    local e = type(id) == "number" and not (issecretvalue and issecretvalue(id)) and byEnc[id]
    if e then return e[1], e[2] end
end

if CreateFrame and C_Timer and C_Timer.NewTicker then
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:SetScript("OnEvent", function()
        ns.UpgradeBossMarks(DungeonsForeverDB)
        local ids = {}
        for _, src in ipairs({ ns.DungeonLoot, NO_LOOT }) do
            for _, list in pairs(src) do
                for _, row in ipairs(list) do
                    ids[#ids + 1] = row.npc
                    for _, id in ipairs(row.with or {}) do ids[#ids + 1] = id end
                end
            end
        end
        local i, n = 0, #ids
        C_Timer.NewTicker(0.1, function(ticker)
            for _ = 1, 10 do
                i = i + 1
                if i > n * 2 then ticker:Cancel() return end
                ns.NpcName(ids[(i - 1) % n + 1])
            end
        end)
    end)
end
