local _, ns = ...

local L = ns.L

local TL = {}
ns.TipLines = TL

local function IsSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, s = pcall(issecretvalue, v)
    return (ok and s) and true or false
end

local C_SRC = { 1, 0.82, 0 }
local C_WISH = { 1, 0.82, 0.4 }
local C_QUEST = { 0.75, 0.78, 0.82 }
local C_QDONE = { 0.47, 0.85, 0.45 }
local C_QPEND = { 1, 0.82, 0.4 }
local C_QNONE = { 0.62, 0.64, 0.70 }
local C_QACT = { 0.36, 0.62, 0.92 }
local C_AH = { 0.95, 0.78, 0.35 }
local C_VENDOR = { 0.60, 0.82, 0.60 }
local C_WHITE = { 1, 1, 1 }
local C_SC_UP = { 0.47, 0.85, 0.45 }
local C_SC_DOWN = { 0.92, 0.42, 0.38 }

local LOGO = "|TInterface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp:16:16:0:0:128:128:0:128:0:128|t "
local LOGO_GAP = "|TInterface\\AddOns\\DungeonsForever\\Media\\Brand\\DF_Blank.tga:16:16:0:0:32:32:0:32:0:32|t "

local TIP_VER = 6
local TIP_KEYS = { "src", "bis", "bisAllClass", "bisScore", "bisScoreCurSpec", "bisScoreUsable", "wish", "quest", "ilvl", "need", "price", "matPrice", "prodPrice", "prodOwnOnly", "vendorRec", "disenchant", "disenchantEnchOnly", "questStatus", "ahPrice", "vendorPrice", "ahFiltered", "craftTier", "ahQty", "ahScanTime", "questClassFilter", "questMat", "questPotion", "questFactionFilter" }
local TIP_DEF = {
    src = true, bis = false, bisAllClass = false, bisScore = true, bisScoreCurSpec = false, bisScoreUsable = true, wish = false,
    quest = true, ilvl = true, need = true, price = true, matPrice = true,
    prodPrice = false, prodOwnOnly = true, vendorRec = true, disenchant = false,
    disenchantEnchOnly = false,
    questStatus = true, ahPrice = false, vendorPrice = false, ahFiltered = false, craftTier = true,
    ahQty = false, ahScanTime = false, questClassFilter = true, questMat = false, questPotion = false,
    questFactionFilter = true,
}

local function Cfg()
    local db = ns.DB and ns.DB()
    local ui = db and db.ui
    if not ui then
        local d = { ver = TIP_VER, global = true }
        for k, v in pairs(TIP_DEF) do d[k] = v end
        return d
    end
    local t = ui.tip
    if type(t) ~= "table" or t.ver ~= TIP_VER then
        t = { ver = TIP_VER }
        ui.tip = t
    end
    if t.need == nil and (t.crateNeed ~= nil or t.writNeed ~= nil) then
        t.need = not (t.crateNeed == false or t.writNeed == false)
    end
    t.crateNeed = nil
    t.writNeed = nil
    for _, k in ipairs(TIP_KEYS) do
        if t[k] == nil then t[k] = TIP_DEF[k] end
    end
    if t.prodPriceDefault ~= 2 then
        t.prodPriceDefault = 2
        t.prodPrice = false
    end
    if t.priceOffVer ~= 1 then
        t.priceOffVer = 1
        t.ahPrice = false
        t.ahFiltered = false
        t.ahQty = false
        t.ahScanTime = false
        t.vendorPrice = false
    end
    if t.bisOtherVer ~= 1 then
        t.bisOtherVer = 1
        t.bisAllClass = false
    end
    if t.global == nil then t.global = true end
    return t
end
ns.TipCfg = Cfg

local CLASS_FILE = {
    WARRIOR = "warrior", PALADIN = "paladin", HUNTER = "hunter",
    ROGUE = "rogue", PRIEST = "priest", MAGE = "mage",
    WARLOCK = "warlock", DRUID = "druid", SHAMAN = "shaman",
}

local srcIdx
local function BuildSrc()
    if srcIdx then return srcIdx end
    srcIdx = {}
    local nameOf = {}
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    for _, d in ipairs(dd or {}) do
        if type(d) == "table" and type(d.id) == "string" and type(d.name) == "string" then
            nameOf[d.id] = d.name
        end
    end
    local rd = ns.RaidModule and ns.RaidModule.DETAILS
    if type(rd) == "table" then
        for cn, rec in pairs(rd) do
            if type(cn) == "string" and type(rec) == "table" and type(rec.id) == "string" then
                nameOf[rec.id] = cn
            end
        end
    end
    local loot = ns.DungeonLoot or {}
    for key, srcs in pairs(loot) do
        if type(srcs) == "table" then
            local dn = nameOf[key] or key
            for _, s in ipairs(srcs) do
                if type(s) == "table" and s[1] ~= "Plans" then
                    local boss = s[2]
                    if type(boss) ~= "string" or boss == "" then boss = s[1] end
                    if type(boss) ~= "string" then boss = "" end
                    local its = s[5]
                    for _, it in ipairs(its or {}) do
                        local id = type(it) == "table" and it[1] or it
                        if type(id) == "number" then
                            local e = srcIdx[id]
                            if not e then e = {} srcIdx[id] = e end
                            if #e < 24 then e[#e + 1] = { dn, boss } end
                        end
                    end
                end
            end
        end
    end
    return srcIdx
end

local function getProfAPI(noLoad)
    if type(ns.EnsureProfAPI) == "function" then return ns.EnsureProfAPI(noLoad) end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

local craftIdx
local craftApiRef
local function BuildCraft()
    if not ns.IsForever then return nil end
    local api = getProfAPI()
    if not api or type(api.CraftProfessionOf) ~= "function" then return nil end
    if craftIdx and craftApiRef == api then return craftIdx end
    craftApiRef = api
    craftIdx = setmetatable({}, {
        __index = function(t, id)
            local slug = api.CraftProfessionOf(id)
            if not slug then return nil end
            local info = type(api.ProfessionInfo) == "function" and api.ProfessionInfo(slug) or nil
            local nm = type(info) == "table" and info.name or nil
            if not nm then return nil end
            rawset(t, id, nm)
            return nm
        end,
    })
    return craftIdx
end

local function GearSrcQ()
    if type(ns.GearSrcQ) ~= "table" then
        local fn = ns.EnsureGearData
        if type(fn) == "function" then fn() end
    end
    local gq = ns.GearSrcQ
    return type(gq) == "table" and gq or nil
end

local qrewIdx
local function QRewIdx()
    if qrewIdx then return qrewIdx end
    qrewIdx = {}
    local RW = ns.QuestRewards
    if type(RW) == "table" then
        for qid, t in pairs(RW) do
            if type(t) == "table" then
                for i = 2, #t do
                    local it = tonumber(t[i])
                    if it and it > 0 then
                        local e = qrewIdx[it]
                        if not e then e = {} qrewIdx[it] = e end
                        if e[#e] ~= qid then e[#e + 1] = qid end
                    end
                end
            end
        end
    end
    return qrewIdx
end

local CLASS_TOKEN = {
    WARRIOR = "WARRIOR", PALADIN = "PALADIN", HUNTER = "HUNTER", ROGUE = "ROGUE",
    PRIEST = "PRIEST", DEATHKNIGHT = "DEATHKNIGHT", SHAMAN = "SHAMAN", MAGE = "MAGE",
    WARLOCK = "WARLOCK", MONK = "MONK", DRUID = "DRUID", DEMONHUNTER = "DEMONHUNTER",
    EVOKER = "EVOKER",
}

local CLASS_BITS = { 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096 }

local CLASS_ORDER = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
    "SHAMAN", "MAGE", "WARLOCK", "DRUID", "DEATHKNIGHT",
    "MONK", "DEMONHUNTER", "EVOKER",
}

local playerClassMask
local function PlayerClassMask()
    if playerClassMask ~= nil then return playerClassMask or nil end
    local _, token = UnitClass("player")
    if type(token) ~= "string" then return nil end
    for i = 1, #CLASS_ORDER do
        if CLASS_ORDER[i] == token then
            playerClassMask = CLASS_BITS[i]
            return playerClassMask
        end
    end
    playerClassMask = false
    return nil
end

local itemKindCache

local function ItemKindOf(itemID)
    if type(itemID) ~= "number" then return nil, nil end
    if not itemKindCache then itemKindCache = {} end
    local hit = itemKindCache[itemID]
    if hit ~= nil then return hit[1], hit[2] end
    local cls, sub
    if C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        local ok, _, className, subName = pcall(C_Item.GetItemInfoInstant, itemID)
        if ok then
            if type(className) == "string" then cls = className end
            if type(subName) == "string" then sub = subName end
        end
    end
    if not cls then
        local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
        if type(gi) == "function" then
            local p = { pcall(gi, itemID) }
            if type(p[7]) == "string" then cls = p[7] end
            if type(p[8]) == "string" then sub = p[8] end
        end
    end
    itemKindCache[itemID] = { cls, sub }
    return cls, sub
end

local function IsMaterialItem(itemID)
    local cls = ItemKindOf(itemID)
    return type(cls) == "string" and cls == L["商品"]
end

local function IsPotionItem(itemID)
    local cls, sub = ItemKindOf(itemID)
    if type(cls) ~= "string" or cls ~= L["消耗品"] then return false end
    if type(sub) ~= "string" then return false end
    return sub == L["药水"] or sub == L["药剂"]
end

local questReqCache = {}
local questReqN = 0

local function QuestReqOf(qid, sdb)
    local hit = questReqCache[qid]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    if not sdb or type(sdb.GetQuestReq) ~= "function" then
        return nil
    end
    local ok, rec = pcall(sdb.GetQuestReq, qid)
    if not ok or type(rec) ~= "table" then
        questReqN = questReqN + 1
        if questReqN > 4096 then questReqCache = {} questReqN = 1 end
        questReqCache[qid] = false
        return nil
    end
    questReqN = questReqN + 1
    if questReqN > 4096 then questReqCache = {} questReqN = 1 end
    questReqCache[qid] = rec
    return rec
end

local function QuestClassAllowed(qid, sdb)
    if not sdb or type(sdb.GetQuestReq) ~= "function" then return true end
    local myMask = PlayerClassMask()
    if not myMask then return true end
    local rec = QuestReqOf(qid, sdb)
    if type(rec) ~= "table" then return true end
    local cm = tonumber(rec.requiredClasses) or 0
    if cm <= 0 then return true end
    if cm % (myMask * 2) >= myMask then return true end
    return false
end

local A_RACE = { 1, 4, 8, 64, 1024 }
local H_RACE = { 2, 16, 32, 128, 256, 512 }
local A_MARK = 4294967296
local H_MARK = 8589934592

local function PlayerFaction()
    local f = type(UnitFactionGroup) == "function" and UnitFactionGroup("player") or nil
    if f and not IsSecret(f) and type(f) == "string" then
        if f:sub(1, 1) == "A" then return "A" end
        if f:sub(1, 1) == "H" then return "H" end
    end
    return nil
end

local function HasAnyRaceBit(rm, bits)
    for i = 1, #bits do
        local b = bits[i]
        if rm % (b * 2) >= b then return true end
    end
    return false
end

local function QuestFactionAllowed(qid, sdb)
    if not sdb or type(sdb.GetQuestReq) ~= "function" then return true end
    local mySide = PlayerFaction()
    if not mySide then return true end
    local rec = QuestReqOf(qid, sdb)
    if type(rec) ~= "table" then return true end
    local rm = tonumber(rec.requiredRaces) or 0
    if rm <= 0 then return true end
    local myMark, otherMark, myBits, otherBits
    if mySide == "A" then
        myMark, otherMark = A_MARK, H_MARK
        myBits, otherBits = A_RACE, H_RACE
    else
        myMark, otherMark = H_MARK, A_MARK
        myBits, otherBits = H_RACE, A_RACE
    end
    if rm % (myMark * 2) >= myMark or HasAnyRaceBit(rm, myBits) then return true end
    if rm % (otherMark * 2) >= otherMark or HasAnyRaceBit(rm, otherBits) then return false end
    return true
end

TL.QuestFactionAllowed = QuestFactionAllowed

local questQidsCache = {}
local questQidsN = 0

local QSTATE = {
    rank = { ready = 1, active = 2, todo = 3, done = 4 },
    label = { done = "已完成", ready = "待交付", active = "进行中", todo = "未接取" },
    ink = { done = C_QDONE, ready = C_QPEND, active = C_QACT, todo = C_QNONE },
    kind = { o = "任务 · 收集", d = "任务 · 道具", r = "任务 · 所需", w = "任务 · 奖励", l = "任务 · 相关" },
    done = {},
    active = {},
    max = 2,
}

local function DropQuestQidsCache()
    questQidsCache = {}
    questQidsN = 0
end

function TL.DropQuestStateCache()
    QSTATE.done = {}
    QSTATE.active = {}
end

function TL.DropQuestQidsCache()
    DropQuestQidsCache()
    TL.DropQuestStateCache()
end

local function QuestQids(id)
    local sig = tostring(Cfg().questClassFilter and true or false) .. "|"
        .. tostring(Cfg().questFactionFilter and true or false)
    if TL.__questQidsSig ~= sig then
        DropQuestQidsCache()
        TL.DropQuestStateCache()
        TL.__questQidsSig = sig
    end
    local hit = questQidsCache[id]
    if hit then return hit end
    local ids = {}
    local gq = GearSrcQ()
    if type(gq) == "table" and type(gq[id]) == "number" then
        ids[#ids + 1] = gq[id]
    end
    local v = type(ns.GearRewardQ) == "table" and ns.GearRewardQ[id] or nil
    if type(v) == "number" then
        ids[#ids + 1] = v
    elseif type(v) == "table" then
        for _, qid in ipairs(v) do
            if type(qid) == "number" then ids[#ids + 1] = qid end
        end
    end
    local r = QRewIdx()[id]
    if type(r) == "table" then
        for _, qid in ipairs(r) do ids[#ids + 1] = qid end
    end
    local cacheable = false
    local sdb = ns.LocalQuestDB
    if sdb and type(sdb.GetItemQuests) == "function" then
        local ok, list = pcall(sdb.GetItemQuests, id)
        if ok and type(list) == "table" then
            cacheable = true
            for i = 1, #list do
                local q = list[i]
                if type(q) == "table" and type(q.id) == "number" then
                    ids[#ids + 1] = q.id
                end
            end
        end
    end
    if Cfg().questClassFilter then
        local sdb2 = ns.LocalQuestDB
        local kept = {}
        for i = 1, #ids do
            if QuestClassAllowed(ids[i], sdb2) then kept[#kept + 1] = ids[i] end
        end
        ids = kept
    end
    if Cfg().questFactionFilter then
        local sdb3 = ns.LocalQuestDB
        local kept = {}
        for i = 1, #ids do
            if QuestFactionAllowed(ids[i], sdb3) then kept[#kept + 1] = ids[i] end
        end
        ids = kept
    end
    if cacheable then
        questQidsN = questQidsN + 1
        if questQidsN > 2048 then DropQuestQidsCache() questQidsN = 1 end
        questQidsCache[id] = ids
    end
    return ids
end

local function QuestActive(qid)
    local hit = QSTATE.active[qid]
    if hit ~= nil then return hit end
    local on = false
    local api = _G.C_QuestLog
    if type(api) == "table" and type(api.IsOnQuest) == "function" then
        local ok, r = pcall(api.IsOnQuest, qid)
        if ok and r then on = true end
    end
    if not on then
        local q = _G.Questie
        local c = q and q.db and q.db.char and q.db.char.active
        if type(c) == "table" and c[qid] then on = true end
    end
    QSTATE.active[qid] = on
    return on
end

local function QuestDone(qid)
    local hit = QSTATE.done[qid]
    if hit ~= nil then return hit end
    local done = false
    local api = _G.C_QuestLog
    if type(api) == "table" and type(api.IsQuestFlaggedCompleted) == "function" then
        local ok, r = pcall(api.IsQuestFlaggedCompleted, qid)
        if ok and r then done = true end
    end
    if not done then
        local q = _G.Questie
        local c = q and q.db and q.db.char and q.db.char.complete
        if type(c) == "table" and c[qid] then done = true end
    end
    QSTATE.done[qid] = done
    return done
end

TL.__qstateEvt = CreateFrame("Frame")
for _, ev in ipairs({
    "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED",
    "QUEST_DATA_LOAD_RESULT", "PLAYER_ENTERING_WORLD",
}) do
    TL.__qstateEvt:RegisterEvent(ev)
end
TL.__qstateEvt:SetScript("OnEvent", function() TL.DropQuestStateCache() end)

function QSTATE.stateOf(qid)
    if QuestDone(qid) then return "done" end
    if not QuestActive(qid) then return "todo" end
    local api = _G.C_QuestLog
    if type(api) == "table" then
        local fn = api.ReadyForTurnIn
        if type(fn) == "function" then
            local ok, r = pcall(fn, qid)
            if ok and r then return "ready" end
        end
        fn = api.IsComplete
        if type(fn) == "function" then
            local ok, r = pcall(fn, qid)
            if ok and r then return "ready" end
        end
    end
    return "active"
end

local function QuestStatusOf(id)
    local ids = QuestQids(id)
    if #ids == 0 then return nil end
    local seen = {}
    local list = {}
    for _, qid in ipairs(ids) do
        if type(qid) == "number" and not seen[qid] then
            seen[qid] = true
            list[#list + 1] = qid
        end
    end
    if #list == 0 then return nil end
    local done, total, active = 0, #list, 0
    for i = 1, total do
        if QuestDone(list[i]) then
            done = done + 1
        elseif QuestActive(list[i]) then
            active = active + 1
        end
    end
    if done == total then return "all", done, total, active end
    if done > 0 then return "part", done, total, active end
    if active > 0 then return "active", done, total, active end
    return "none", done, total, active
end

function QSTATE.kindText(kinds)
    if type(kinds) ~= "string" then return nil end
    if kinds:find("o", 1, true) then return L[QSTATE.kind.o] end
    if kinds:find("d", 1, true) then return L[QSTATE.kind.d] end
    if kinds:find("r", 1, true) then return L[QSTATE.kind.r] end
    if kinds:find("w", 1, true) then return L[QSTATE.kind.w] end
    if kinds:find("l", 1, true) then return L[QSTATE.kind.l] end
    return nil
end

function QSTATE.nameOf(qid)
    local DG = ns.DungeonModule
    if DG and DG.QuestName then
        local ok, nm, got = pcall(DG.QuestName, qid)
        if ok and got and type(nm) == "string" and nm ~= "" then return nm end
    end
    local sdb = ns.LocalQuestDB
    if sdb and type(sdb.QueryQuestSingle) == "function" then
        local ok, nm = pcall(sdb.QueryQuestSingle, qid, "name")
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    local qdb = _G.QuestDB
    if type(qdb) == "table" and type(qdb.Get) == "function" then
        local ok, nm = pcall(qdb.Get, qid, "name")
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return format(L["任务 #%d"], qid)
end

function QSTATE.rows(id)
    local ids = QuestQids(id)
    if #ids == 0 then return nil end
    local kinds = {}
    local sdb = ns.LocalQuestDB
    if sdb and type(sdb.GetItemQuests) == "function" then
        local ok, list = pcall(sdb.GetItemQuests, id)
        if ok and type(list) == "table" then
            for i = 1, #list do
                local q = list[i]
                if type(q) == "table" and type(q.id) == "number" then
                    kinds[q.id] = q.kinds
                end
            end
        end
    end
    local DG = ns.DungeonModule
    if DG and DG.AskQuestData then
        for i = 1, #ids do pcall(DG.AskQuestData, ids[i]) end
    end
    local rows = {}
    local seen = {}
    for i = 1, #ids do
        local qid = ids[i]
        if type(qid) == "number" and not seen[qid] then
            seen[qid] = true
            local nm = QSTATE.nameOf(qid)
            if type(nm) == "string" and nm ~= "" then
                rows[#rows + 1] = { id = qid, name = nm, state = QSTATE.stateOf(qid), kind = kinds[qid] }
            end
        end
    end
    if #rows == 0 then return nil end
    table.sort(rows, function(a, b)
        local ra = QSTATE.rank[a.state] or 9
        local rb = QSTATE.rank[b.state] or 9
        if ra ~= rb then return ra < rb end
        return a.id < b.id
    end)
    return rows
end

local bisVols
local function Vols()
    if bisVols then return bisVols end
    bisVols = {}
    local B
    if ns.EnsureBISData then B = ns.EnsureBISData() end
    if not B then B = ns.BIS end
    if B and type(B.levels) == "table" then
        for lv, v in pairs(B.levels) do
            if type(v) == "table" and type(v.classes) == "table" then
                bisVols[#bisVols + 1] = { lv = tonumber(lv) or 0, classes = v.classes }
            end
        end
        table.sort(bisVols, function(a, b) return a.lv < b.lv end)
    end
    return bisVols
end

local function ClassSlug()
    if type(UnitClass) ~= "function" then return nil end
    local ok, _, file = pcall(UnitClass, "player")
    if ok and type(file) == "string" then return CLASS_FILE[file] end
    return nil
end

local function KnownSlug(s)
    if type(s) ~= "string" or s == "" then return nil end
    for _, v in pairs(CLASS_FILE) do
        if v == s then return v end
    end
    return nil
end

local SPEC_ALIAS = { druid = { feral = "cat" } }
local SRC_NAME_ZH = { Kormok = "库尔莫克", ["Lord Valthalak"] = "瓦塔拉克公爵" }

local BIS_TIER_ZH = { L["最佳"], L["优异"], L["良好"], L["备选"], L["其他"] }
local BIS_TIER_HEX = { (_G.DF_NS.VisualComp.Code("f2c72b")), (_G.DF_NS.VisualComp.Code("b87aff")), (_G.DF_NS.VisualComp.Code("59adff")), (_G.DF_NS.VisualComp.Code("73d98c")), (_G.DF_NS.VisualComp.Code("9e9ea6")) }
local bisIdx, bisIdxVer

local function BisIndex()
    local BG = ns.BisModule
    local myCls = ClassSlug()
    local curKey = nil
    if BG and type(BG.DetectSpec) == "function" then
        local okD, k = pcall(BG.DetectSpec)
        if okD and type(k) == "string" and k ~= "" then curKey = k end
    end
    local ver = tostring(ns.BisRank and "1" or "0") .. "|" .. tostring(myCls) .. "|" .. tostring(curKey)
    if bisIdx and bisIdxVer == ver then return bisIdx end
    local idx = {}
    local rank = ns.BisRank
    if type(rank) == "table" then
        for slug, cls in pairs(rank) do
            if type(cls) == "table" then
                local alias = SPEC_ALIAS[slug]
                for specKey, slots in pairs(cls) do
                    if type(specKey) == "string" and type(slots) == "table" then
                        local primary = false
                        if myCls and slug == myCls and curKey then
                            primary = (specKey == curKey) or ((alias and alias[curKey] == specKey) and true or false)
                        end
                        local seen = {}
                        for _, rows in pairs(slots) do
                            if type(rows) == "table" then
                                for i = 1, #rows do
                                    local row = rows[i]
                                    local iid = type(row) == "table" and tonumber(row[1]) or nil
                                    local tier = type(row) == "table" and tonumber(row[2]) or nil
                                    if iid and tier and not seen[iid] then
                                        seen[iid] = true
                                        local e = idx[iid]
                                        if not e then
                                            e = { cls = slug }
                                            idx[iid] = e
                                        end
                                        local bySpec = e[slug]
                                        if not bySpec then bySpec = {} e[slug] = bySpec end
                                        local tag = (type(row) == "table" and type(row[3]) == "string" and row[3] ~= "") and row[3] or nil
                                        local cur = bySpec[specKey]
                                        local curTier = type(cur) == "table" and cur.tier or cur
                                        if cur == nil or tier < curTier then
                                            bySpec[specKey] = { tier = tier, tag = tag }
                                        elseif tier == curTier and type(cur) == "table" and cur.tag and not tag then
                                            bySpec[specKey] = { tier = tier, tag = nil }
                                        end
                                        if primary then
                                            local p = e.__p
                                            if p == nil or tier < p then e.__p = tier end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    bisIdx, bisIdxVer = idx, ver
    return idx
end

local bisPlanIdx, bisPlanVer

local function BisPlanIndex()
    local BP = ns.BisPreset
    local ver = tostring(BP and "1" or "0")
    if bisPlanIdx and bisPlanVer == ver then return bisPlanIdx end
    local idx = {}
    if type(BP) == "table" then
        for _, cls in ipairs(BP) do
            local slug = type(cls) == "table" and cls.slug or nil
            local specs = type(cls) == "table" and cls.specs or nil
            if slug and type(specs) == "table" then
                for _, sp in ipairs(specs) do
                    local key = type(sp) == "table" and sp.key or nil
                    local presets = type(sp) == "table" and sp.presets or nil
                    if key and type(presets) == "table" then
                        for pi = 1, #presets do
                            local pr = presets[pi]
                            local tab = type(pr) == "table" and (pr.tab or pr.label) or nil
                            local items = type(pr) == "table" and pr.items or nil
                            if type(items) == "table" and type(tab) == "string" and tab ~= "" then
                                for _, v in pairs(items) do
                                    local iid = type(v) == "table" and tonumber(v[1]) or nil
                                    if iid then
                                        local k = iid .. "|" .. slug
                                        local cur = idx[k]
                                        if cur == nil or pi < cur.pi then
                                            idx[k] = { pi = pi, tab = tab, spec = key }
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    bisPlanIdx, bisPlanVer = idx, ver
    return idx
end

local BIS_SHOW_OTHER_MAX = 999

function TL.BisHits(id)
    if type(id) ~= "number" then return nil end
    local e = BisIndex()[id]
    if type(e) ~= "table" then return nil end
    local p = e.__p
    if p ~= nil then
        return { { spec = nil, tier = p, inst = true } }
    end
    local cfg = Cfg()
    local mySlug = KnownSlug(ClassSlug())
    local showOther = cfg.bisAllClass and BIS_SHOW_OTHER_MAX > 0
    local mine, others
    for slug, bySpec in pairs(e) do
        if type(bySpec) == "table" and slug ~= "__p" and slug ~= "cls" then
            local bucket
            if slug == mySlug then
                bucket = mine
                if not bucket then bucket = {} mine = bucket end
            elseif showOther then
                bucket = others
                if not bucket then bucket = {} others = bucket end
            end
            if bucket then
                for specKey, val in pairs(bySpec) do
                    local tier, tag = val, nil
                    if type(val) == "table" then tier, tag = val.tier, val.tag end
                    if type(tier) == "number" then
                        bucket[#bucket + 1] = { spec = specKey, tier = tier, tag = tag, cls = slug }
                    end
                end
            end
        end
    end
    if not mine and not others then return nil end
    local planIdx = BisPlanIndex()
    local out = {}
    local function append(list, cap)
        if not list then return end
        local used = 0
        for i = 1, #list do
            if cap and used >= cap then break end
            local h = list[i]
            local pl = planIdx[id .. "|" .. tostring(h.cls)]
            h.cat = pl and pl.tab or nil
            out[#out + 1] = h
            used = used + 1
        end
    end
    append(mine, nil)
    append(others, BIS_SHOW_OTHER_MAX)
    if #out == 0 then return nil end
    table.sort(out, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        local ac, bc = tostring(a.cls or ""), tostring(b.cls or "")
        if ac ~= bc then return ac < bc end
        return tostring(a.spec) < tostring(b.spec)
    end)
    return out
end

local SPEC_ZH_FALLBACK = {
    warrior = { arms = "武器", fury = "狂暴", prot = "防护" },
    paladin = { holy = "神圣", prot = "防护", ret = "惩戒" },
    hunter = { bm = "兽王", mm = "射击", surv = "生存" },
    rogue = { assa = "奇袭", combat = "战斗", sub = "敏锐" },
    priest = { disc = "戒律", holy = "神圣", shadow = "暗影" },
    shaman = { ele = "元素", enh = "增强", resto = "恢复" },
    mage = { arcane = "奥术", fire = "火焰", frost = "冰霜" },
    warlock = { affli = "痛苦", demo = "恶魔", destro = "毁灭" },
    druid = { balance = "平衡", cat = "野性", bear = "守护", resto = "恢复" },
}

local function SpecZh(specKey, slug)
    if type(specKey) ~= "string" or specKey == "" then return nil end
    if not KnownSlug(slug) then slug = KnownSlug(ClassSlug()) end
    local L0 = (ns.BisPre and ns.BisPre.classes) or nil
    if type(L0) == "table" then
        for _, c in ipairs(L0) do
            if type(c) == "table" and c.slug == slug and type(c.specs) == "table" then
                for _, sp in ipairs(c.specs) do
                    if type(sp) == "table" and sp.key == specKey then
                        if type(sp.label) == "string" and sp.label ~= "" then return sp.label end
                        break
                    end
                end
            end
        end
    end
    local fb = slug and SPEC_ZH_FALLBACK[slug] or nil
    return fb and fb[specKey] or nil
end

local CLASS_HEX = {
    warrior = (_G.DF_NS.VisualComp.Code("c79c6e")), paladin = (_G.DF_NS.VisualComp.Code("f58cba")), hunter = (_G.DF_NS.VisualComp.Code("abd473")), rogue = (_G.DF_NS.VisualComp.Code("fff569")),
    priest = (_G.DF_NS.VisualComp.Code("ffffff")), mage = (_G.DF_NS.VisualComp.Code("69ccf0")), warlock = (_G.DF_NS.VisualComp.Code("9482c9")), druid = (_G.DF_NS.VisualComp.Code("ff7d0a")),
    shaman = (_G.DF_NS.VisualComp.Code("0070de")),
}

local function SrcZhText(txt)
    if type(txt) ~= "string" then return txt end
    local z = SRC_NAME_ZH[txt]
    if z then return z end
    return txt
end

local function TierText(tier, planTab, tag)
    if tier < 1 then tier = 1 elseif tier > #BIS_TIER_ZH then tier = #BIS_TIER_ZH end
    local name = planTab
    if type(name) ~= "string" or name == "" then
        name = L["团本"]
    end
    name = SrcZhText(name)
    if tag == "pre" then
        local tagInk = (ns.VisualComp and ns.VisualComp.Code("a8adbd")) or ""
        return tagInk .. L["团前"] .. "|r" .. BIS_TIER_HEX[tier] .. name .. " " .. BIS_TIER_ZH[tier] .. "|r"
    end
    return BIS_TIER_HEX[tier] .. name .. " " .. BIS_TIER_ZH[tier] .. "|r"
end

local C_SC_HEAD = { 0.66, 0.68, 0.74 }
local SC_UP = (_G.DF_NS.VisualComp.Code("78d973"))
local SC_DN = (_G.DF_NS.VisualComp.Code("eb6b61"))
local SC_TAG = (_G.DF_NS.VisualComp.Code("a8adbd"))

local function PctSeg(nm, p)
    if p > 999 then p = 999 elseif p < -999 then p = -999 end
    local txt = format("%s%+d%%|r", p > 0 and SC_UP or SC_DN, p)
    if type(nm) == "string" and nm ~= "" then return SC_TAG .. nm .. "|r " .. txt end
    return txt
end

local function AbsSeg(nm, d)
    local txt = format("%s%+.1f|r", d >= 0 and SC_UP or SC_DN, d)
    if type(nm) == "string" and nm ~= "" then return SC_TAG .. nm .. "|r " .. txt end
    return txt
end

function TL.TokenHits(id)
    if type(id) ~= "number" then return nil end
    local LT = ns.LootToken
    local toks = type(LT) == "table" and LT.tokens or nil
    if type(toks) ~= "table" then return nil end
    local outs = toks[id]
    if type(outs) ~= "table" or #outs == 0 then return nil end
    local planIdx = BisPlanIndex()
    local out, seen = {}, {}
    for i = 1, #outs do
        local oid = tonumber(outs[i])
        if oid then
            local hits = TL.BisHits(oid)
            if type(hits) == "table" then
                for j = 1, #hits do
                    local h = hits[j]
                    local slug = tostring(h.cls or "")
                    local k = slug .. "." .. tostring(h.spec)
                    local cur = seen[k]
                    if cur == nil or (h.tier or 99) < cur.tier then
                        local pl = planIdx[oid .. "|" .. slug]
                        seen[k] = { tier = h.tier or 5, item = oid,
                                    cat = h.cat or (pl and pl.tab or nil) }
                    end
                end
            end
        end
    end
    for k, v in pairs(seen) do
        local dot = k:find("%.")
        local slug = dot and k:sub(1, dot - 1) or k
        local specKey = dot and k:sub(dot + 1) or ""
        out[#out + 1] = { spec = specKey, tier = v.tier, cls = slug,
                          cat = v.cat, item = v.item }
    end
    if #out == 0 then return nil end
    table.sort(out, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        local ac, bc = tostring(a.cls or ""), tostring(b.cls or "")
        if ac ~= bc then return ac < bc end
        return tostring(a.spec) < tostring(b.spec)
    end)
    return out
end

local function ScoreRows(id, link)
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return nil end
    local cfg = Cfg()
    if cfg.bisScoreUsable and BG.CanEquip and not BG.CanEquip(id) then return nil end
    local all = BG.ScoreVsBisAll(id, link, ClassSlug())
    if type(all) ~= "table" or #all == 0 then return nil end
    local onlyCur = false
    if cfg.bisScoreCurSpec then
        local cur
        if type(BG.DetectSpec) == "function" then
            local ok, k = pcall(BG.DetectSpec)
            if ok and type(k) == "string" and k ~= "" then cur = k end
        end
        if cur then
            local only = {}
            for i = 1, #all do
                if all[i].key == cur then only[#only + 1] = all[i] end
            end
            if #only == 0 then return nil end
            all = only
            onlyCur = true
        end
    end
    local rows = {}
    for _, r in ipairs(all) do
        local p = r.pct
        if r.low == true and type(r.delta) == "number" then
            rows[#rows + 1] = { r = r, p = (type(p) == "number") and p or 0, low = true }
        elseif type(p) == "number" then
            if p > 999 then p = 999 elseif p < -999 then p = -999 end
            rows[#rows + 1] = { r = r, p = p }
        end
    end
    if #rows == 0 then return nil end
    local function PairTxt(r)
        local s1 = (r.low1 and type(r.d1) == "number") and AbsSeg(r.b1, r.d1) or PctSeg(r.b1, r.p1)
        local s2 = (r.low2 and type(r.d2) == "number") and AbsSeg(r.b2, r.d2) or PctSeg(r.b2, r.p2)
        return s1, s2
    end
    if #rows == 1 then
        local one = rows[1]
        local r = one.r
        local isPair = type(r.p2) == "number"
        local lp1 = onlyCur and (tostring(r.label or "") .. " ") or ""
        local lp2 = onlyCur and (tostring(r.label or "") .. "  ") or ""
        if one.low then
            if isPair then return { { format("%s%s · %s", lp2, PairTxt(r)), C_SC_HEAD, true } } end
            local d = r.delta
            if math.abs(d) < 0.05 then return nil end
            return { { format("%s%+.1f", lp1, d), d >= 0 and C_SC_UP or C_SC_DOWN, true } }
        end
        if one.p == 0 then return nil end
        if isPair then
            return { { format("%s%s · %s", lp2, PairTxt(r)), C_SC_HEAD, true } }
        end
        return { { format("%s%+d%%", lp1, one.p), one.p > 0 and C_SC_UP or C_SC_DOWN, true } }
    end
    local out = {}
    for _, e in ipairs(rows) do
        local r = e.r
        local txt, col
        if type(r.p2) == "number" then
            local s1, s2 = PairTxt(r)
            txt = format("%s  %s · %s", tostring(r.label or ""), s1, s2)
            col = e.p > 0 and C_SC_UP or C_SC_DOWN
        elseif e.low then
            local d = r.delta
            txt = format("%s %+.1f", tostring(r.label or ""), d)
            col = d >= 0 and C_SC_UP or C_SC_DOWN
        else
            txt = format("%s %+d%%", tostring(r.label or ""), e.p)
            col = e.p > 0 and C_SC_UP or C_SC_DOWN
        end
        out[#out + 1] = { txt, col, false }
    end
    return out
end

local function IlvlOf(id)
    local gi = C_Item and C_Item.GetItemInfo
    if type(gi) ~= "function" or type(id) ~= "number" then return nil end
    local ok, _, _, _, il = pcall(gi, id)
    if ok and type(il) == "number" and il > 0 then return il end
    return nil
end

local AHBRIDGE_KEYS = { "AuctionBridge", "ProfAuctionScanner", "ProfAuction" }

local TIER_HEX = { (_G.DF_NS.VisualComp.Code("ff8040")), (_G.DF_NS.VisualComp.Code("ffd100")), (_G.DF_NS.VisualComp.Code("40bf40")), (_G.DF_NS.VisualComp.Code("8c94a3")) }
_G.DF_NS.VisualComp.OnRefresh(function()
    local VC = _G.DF_NS.VisualComp
    for i = 1, #BIS_TIER_HEX do BIS_TIER_HEX[i] = VC.Text(BIS_TIER_HEX[i]) end
    for k, v in pairs(CLASS_HEX) do
        if type(v) == "string" then CLASS_HEX[k] = VC.Text(v) end
    end
    SC_UP = VC.Text(SC_UP)
    SC_DN = VC.Text(SC_DN)
    SC_TAG = VC.Text(SC_TAG)
    for i = 1, #TIER_HEX do TIER_HEX[i] = VC.Text(TIER_HEX[i]) end
end)

local function CraftTiers(id)
    local ex = ns.ProfMainExports
    if type(ex) ~= "table" or type(ex.LookupCraftedItem) ~= "function" then return nil end
    local ok, e = pcall(ex.LookupCraftedItem, id)
    if not ok or type(e) ~= "table" then return nil end
    local r = e.r
    if type(r) ~= "table" then return nil end
    local api = getProfAPI()
    local pobj = api and type(api.ProfessionInfo) == "function" and api.ProfessionInfo(e.slug) or nil
    local nm = tostring((pobj and pobj.name) or e.slug or "?")
    local learned = tonumber(r[7]) or 0
    local orange = tonumber(e.rec and e.rec.orange) or tonumber(r.orange) or 0
    if orange <= 0 then orange = learned end
    local yellow = tonumber(r[8]) or 0
    local green = tonumber(r[9]) or 0
    local grey = tonumber(r[10]) or 0
    local parts = { nm }
    if orange > 0 then parts[#parts + 1] = TIER_HEX[1] .. tostring(orange) .. "|r" end
    if yellow > 0 then parts[#parts + 1] = TIER_HEX[2] .. tostring(yellow) .. "|r" end
    if green > 0 then parts[#parts + 1] = TIER_HEX[3] .. tostring(green) .. "|r" end
    if grey > 0 then parts[#parts + 1] = TIER_HEX[4] .. tostring(grey) .. "|r" end
    if #parts <= 1 then return nil end
    return L["[专业]"] .. table.concat(parts, " ")
end

local function getAuctionBridge2()
    for i = 1, #AHBRIDGE_KEYS do
        local t = ns[AHBRIDGE_KEYS[i]]
        if type(t) == "table" then return t end
    end
    return nil
end

local function AHSupply(id)
    local bridge = getAuctionBridge2()
    if type(bridge) == "table" and type(bridge.GetAuctionSupply) == "function" then
        local ok, sup = pcall(bridge.GetAuctionSupply, id)
        if ok and type(sup) == "table" then return sup end
    end
    return nil
end

local function AHQtyText(id)
    local sup = AHSupply(id)
    if not sup then return nil end
    local q = tonumber(sup.quantity)
    if not q or q <= 0 then return nil end
    return tostring(math.floor(q))
end

local function AHScanText(id)
    local sup = AHSupply(id)
    if not sup then return nil end
    local t = tonumber(sup.observedAt)
    if not t or t <= 0 then return nil end
    local age = time() - t
    if age < 0 then age = 0 end
    if age < 60 then return format(L["%d 秒前"], math.floor(age)) end
    if age < 3600 then return format(L["%d 分钟前"], math.floor(age / 60)) end
    if age < 86400 then return format(L["%d 小时前"], math.floor(age / 3600)) end
    return format(L["%d 天前"], math.floor(age / 86400))
end

local function AHMarketPrice(id, filtered)
    if type(id) ~= "number" then return nil end
    local bridge = getAuctionBridge2()
    if type(bridge) == "table" then
        if filtered and type(bridge.GetReferencePrice) == "function" then
            local ok, v = pcall(bridge.GetReferencePrice, id)
            if ok and type(v) == "number" and v > 0 then return v end
        end
        if not filtered and type(bridge.GetAuctionSupply) == "function" then
            local ok, sup = pcall(bridge.GetAuctionSupply, id)
            if ok and type(sup) == "table" then
                local low = tonumber(sup.lowest)
                if low and low > 0 then return low end
            end
        end
    end
    local api = getProfAPI()
    if api and type(api.AHPriceOf) == "function" then
        local ok, v = pcall(api.AHPriceOf, id)
        if ok and type(v) == "number" and v > 0 then return v end
    end
    return nil
end

local function PriceRows(id)
    local api = getProfAPI()
    if not api then return nil end
    local rows = api.CrateTipLines and api.CrateTipLines(id) or nil
    if not rows and api.WritTipLines then rows = api.WritTipLines(id) end
    return rows
end

local C_VENDOR_REC = { 1, 0.82, 0 }

local function VendorRecWanted(id, noLoad)
    local api = getProfAPI(noLoad)
    if not api or not api.AHPriceOf or not api.NPCSellPriceOf then return false end
    local oka, ah = pcall(api.AHPriceOf, id)
    if not oka then return false end
    local oks, sell = pcall(api.NPCSellPriceOf, id)
    if not oks then return false end
    if type(ah) ~= "number" or type(sell) ~= "number" then return false end
    if IsSecret(ah) or IsSecret(sell) then return false end
    if ah <= 0 or sell <= 0 then return false end
    local net = math.floor(ah * 0.95) - math.floor(sell * 0.05)
    return net <= sell
end

local function VendorRecRows(id)
    if not VendorRecWanted(id) then return nil end
    return { { ">>" .. L["推荐直接卖商人"] .. "<<", C_VENDOR_REC[1], C_VENDOR_REC[2], C_VENDOR_REC[3] } }
end

function TL.VendorRec(id, noLoad)
    local cfg = Cfg()
    if not cfg.global or not cfg.vendorRec then return false end
    return VendorRecWanted(id, noLoad)
end

local function PatternRows(id, title)
    local api = getProfAPI()
    if not api or not api.PatternTipLines then return nil end
    return api.PatternTipLines(id, title)
end

local function ProductRows(id, title)
    local api = getProfAPI()
    if not api or not api.ProductTipLines then return nil end
    if Cfg().prodOwnOnly and api.ProfKnows and not api.ProfKnows(id) then return nil end
    return api.ProductTipLines(id, title)
end

local function WritNeedRows(id, title)
    local api = getProfAPI()
    if not api or not api.WritNeedLines then return nil end
    return api.WritNeedLines(id, title)
end

local function CrateNeedRows(id, title)
    local api = getProfAPI()
    if not api or not api.CrateNeedLines then return nil end
    return api.CrateNeedLines(id, title)
end

local dmTierIdx

local function DarkmoonTiers()
    if dmTierIdx then return dmTierIdx end
    local DM = ns.Darkmoon
    if type(DM) ~= "table" or type(DM.LINES) ~= "table" then return nil end
    local idx = {}
    for _, ln in ipairs(DM.LINES) do
        if type(ln) == "table" then
            local mats = ln.mats
            if type(mats) == "table" then
                for t = 1, #mats do
                    local mid = mats[t]
                    if type(mid) == "number" and idx[mid] == nil then idx[mid] = t end
                end
            end
            local alt = ln.alt
            if type(alt) == "table" and type(alt.id) == "number" and type(alt.t) == "number" and idx[alt.id] == nil then
                idx[alt.id] = alt.t
            end
        end
    end
    dmTierIdx = idx
    return idx
end

local function DarkmoonNeedRows(id)
    local idx = DarkmoonTiers()
    local tier = idx and idx[id]
    if not tier then return nil end
    return { { L["需求"] .. ": " .. L["暗月马戏团"] .. " | " .. format(L["档次 %d"], tier), 1, 0.82, 0.4 } }
end
TL.DarkmoonNeedRows = DarkmoonNeedRows

local JOURNAL_USE = L["辛德拉内几乎所有怪物掉落，地上「日记书页」物件也可拾取，共 7 页；带到莫丹特·永影旁的「暮影的日记」（35.1, 46.3）阅读，纯背景读物"]

local USE_TEXT = {
    [276561] = L["阿鲁高书桌上拾取；在银松森林 63.4, 64.3 安波米尔室内最内侧蓝色水晶旁使用，获得召唤达拉然隐藏 BOSS 道具书"],
    [275989] = L["达拉然隐藏 BOSS 激活物品"],
    [260348] = JOURNAL_USE,
    [260349] = JOURNAL_USE,
    [260350] = JOURNAL_USE,
    [260351] = JOURNAL_USE,
    [260352] = JOURNAL_USE,
    [260353] = JOURNAL_USE,
    [260354] = JOURNAL_USE,
    [17191] = L["玛拉顿传送瀑布用：使用后打开传送门，直达「玛拉顿」深处"],
    [9240] = L["祖尔法拉克召唤加兹瑞拉用：敲响水池边的锣即可召唤 BOSS"],
    [12384] = L["带在背包里，在冬泉谷打熊怪、雪怪、豹子、奇美拉、巨人、枭兽时，会掉落对应的“魂精”。"],
}

local function UseRows(id)
    local txt = USE_TEXT[id]
    if not txt then return nil end
    return { { txt, 1, 0.82, 0.4 } }
end
TL.UseRows = UseRows

local bookIdx
local function BookIdx()
    if bookIdx then return bookIdx end
    local books = ns.ExploreBooks
    if type(books) ~= "table" then return nil end
    bookIdx = {}
    for _, rec in pairs(books) do
        local iid = type(rec) == "table" and rec[1] or nil
        if type(iid) == "number" then bookIdx[iid] = rec end
    end
    return bookIdx
end

local function BookSpot()
    local TI = ns.ExploreTurnIn
    if type(TI) ~= "table" then return nil end
    local side = type(UnitFactionGroup) == "function" and UnitFactionGroup("player") or nil
    if type(side) == "string" and not IsSecret(side) then side = side:sub(1, 1) else side = nil end
    local pick
    for i = 1, #TI do
        local o = TI[i]
        if type(o) == "table" and type(o.x) == "number" and type(o.y) == "number" then
            if side and o.side == side then return o end
            if not pick then pick = o end
        end
    end
    return pick
end

local function BookNeedRows(id)
    local idx = BookIdx()
    if not (idx and idx[id]) then return nil end
    local spot = BookSpot()
    if not spot then return nil end
    local where = tostring(spot.place or "")
    if where ~= "" then where = where .. " " end
    return { { format(L["探索书籍 · 交给「%s」（%s%.1f, %.1f）"],
        tostring(spot.npc or "?"), where, spot.x, spot.y), 1, 0.82, 0.4 } }
end
TL.BookNeedRows = BookNeedRows

local C_DISEN_DIM = { 0.55, 0.55, 0.55 }

local DM_STRANGE, DM_SOUL, DM_VISION, DM_DREAM, DM_ILLUSION = 10940, 11083, 11137, 11176, 16204
local DM_LMAGIC, DM_GMAGIC = 10938, 10939
local DM_LAST, DM_GAST = 10998, 11082
local DM_LMYST, DM_GMYST = 11134, 11135
local DM_LNETH, DM_GNETH = 11174, 11175
local DM_LELTR, DM_GELTR = 16202, 16203
local DM_SGLIM, DM_LGLIM = 10978, 11084
local DM_SGLOW, DM_LGLOW = 11138, 11139
local DM_SRAD, DM_LRAD = 11177, 11178
local DM_SBRIL, DM_LBRIL = 14343, 14344
local DM_NEXUS = 20725

local DM_PAIRS = {
    [DM_LMAGIC] = { DM_GMAGIC, 1 / 3 }, [DM_GMAGIC] = { DM_LMAGIC, 3 },
    [DM_LAST] = { DM_GAST, 1 / 3 }, [DM_GAST] = { DM_LAST, 3 },
    [DM_LMYST] = { DM_GMYST, 1 / 3 }, [DM_GMYST] = { DM_LMYST, 3 },
    [DM_LNETH] = { DM_GNETH, 1 / 3 }, [DM_GNETH] = { DM_LNETH, 3 },
    [DM_LELTR] = { DM_GELTR, 1 / 3 }, [DM_GELTR] = { DM_LELTR, 3 },
}

local DM_ARMOR = {
    { 5, 15, { 80, 1, 2, DM_STRANGE }, { 20, 1, 2, DM_LMAGIC } },
    { 16, 20, { 75, 2, 3, DM_STRANGE }, { 20, 1, 2, DM_GMAGIC }, { 5, 1, 1, DM_SGLIM } },
    { 21, 25, { 75, 4, 6, DM_STRANGE }, { 15, 1, 2, DM_LAST }, { 10, 1, 1, DM_SGLIM } },
    { 26, 30, { 75, 1, 2, DM_SOUL }, { 20, 1, 2, DM_GAST }, { 5, 1, 1, DM_LGLIM } },
    { 31, 35, { 75, 2, 5, DM_SOUL }, { 20, 1, 2, DM_LMYST }, { 5, 1, 1, DM_SGLOW } },
    { 36, 40, { 75, 1, 2, DM_VISION }, { 20, 1, 2, DM_GMYST }, { 5, 1, 1, DM_LGLOW } },
    { 41, 45, { 75, 2, 5, DM_VISION }, { 20, 1, 2, DM_LNETH }, { 5, 1, 1, DM_SRAD } },
    { 46, 50, { 75, 1, 2, DM_DREAM }, { 20, 1, 2, DM_GNETH }, { 5, 1, 1, DM_LRAD } },
    { 51, 55, { 75, 2, 5, DM_DREAM }, { 20, 1, 2, DM_LELTR }, { 5, 1, 1, DM_SBRIL } },
    { 56, 60, { 75, 1, 2, DM_ILLUSION }, { 20, 1, 2, DM_GELTR }, { 5, 1, 1, DM_LBRIL } },
    { 61, 99, { 75, 2, 5, DM_ILLUSION }, { 20, 2, 3, DM_GELTR }, { 5, 1, 1, DM_LBRIL } },
}

local DM_WEAPON = {
    { 5, 15, { 80, 1, 2, DM_LMAGIC }, { 20, 1, 2, DM_STRANGE } },
    { 16, 20, { 75, 1, 2, DM_GMAGIC }, { 20, 2, 3, DM_STRANGE }, { 5, 1, 1, DM_SGLIM } },
    { 21, 25, { 75, 1, 2, DM_LAST }, { 15, 4, 6, DM_STRANGE }, { 10, 1, 1, DM_SGLIM } },
    { 26, 30, { 75, 1, 2, DM_GAST }, { 20, 1, 2, DM_SOUL }, { 5, 1, 1, DM_LGLIM } },
    { 31, 35, { 75, 1, 2, DM_LMYST }, { 20, 2, 5, DM_SOUL }, { 5, 1, 1, DM_SGLOW } },
    { 36, 40, { 75, 1, 2, DM_GMYST }, { 20, 1, 2, DM_VISION }, { 5, 1, 1, DM_LGLOW } },
    { 41, 45, { 75, 1, 2, DM_LNETH }, { 20, 2, 5, DM_VISION }, { 5, 1, 1, DM_SRAD } },
    { 46, 50, { 75, 1, 2, DM_GNETH }, { 20, 1, 2, DM_DREAM }, { 5, 1, 1, DM_LRAD } },
    { 51, 55, { 75, 1, 2, DM_LELTR }, { 22, 2, 5, DM_DREAM }, { 3, 1, 1, DM_SBRIL } },
    { 56, 60, { 75, 1, 2, DM_GELTR }, { 22, 1, 2, DM_ILLUSION }, { 3, 1, 1, DM_LBRIL } },
    { 61, 99, { 75, 2, 3, DM_GELTR }, { 22, 2, 5, DM_ILLUSION }, { 3, 1, 1, DM_LBRIL } },
}

local DM_RARE = {
    { 5, 15, { 100, 1, 1, DM_SGLIM }, unconfirmed = true },
    { 16, 20, { 100, 1, 1, DM_SGLIM } },
    { 21, 25, { 100, 1, 1, DM_SGLIM } },
    { 26, 30, { 100, 1, 1, DM_LGLIM } },
    { 31, 35, { 100, 1, 1, DM_SGLOW } },
    { 36, 40, { 100, 1, 1, DM_LGLOW } },
    { 41, 45, { 100, 1, 1, DM_SRAD } },
    { 46, 50, { 100, 1, 1, DM_LRAD } },
    { 51, 55, { 100, 1, 1, DM_SBRIL } },
    { 56, 60, { 100, 1, 1, DM_LBRIL } },
    { 61, 99, { 99, 1, 1, DM_LBRIL }, { 1, 1, 1, DM_NEXUS } },
}

local DM_EPIC = {
    { 40, 45, { 100, 2, 4, DM_SRAD } },
    { 46, 50, { 100, 2, 4, DM_LRAD } },
    { 51, 55, { 100, 2, 4, DM_SBRIL } },
    { 56, 60, { 95, 1, 1, DM_NEXUS }, { 5, 2, 2, DM_NEXUS } },
    { 61, 99, { 95, 1, 1, DM_NEXUS }, { 5, 2, 2, DM_NEXUS } },
}

local DM_TABLES = {
    [2] = { [2] = DM_WEAPON, [3] = DM_RARE, [4] = DM_EPIC },
    [4] = { [2] = DM_ARMOR, [3] = DM_RARE, [4] = DM_EPIC },
}

local function DisenFind(classID, quality, level)
    local byQ = DM_TABLES[classID]
    local rows = byQ and quality and byQ[quality]
    if not rows or not level then return nil end
    for i = 1, #rows do
        local r = rows[i]
        if level >= r[1] and level <= r[2] then return r end
    end
    return nil
end

local function DisenMoney(copper)
    copper = math.floor((tonumber(copper) or 0) + 0.5)
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0|t" end
    if s > 0 then parts[#parts + 1] = s .. "|TInterface\\MoneyFrame\\UI-SilverIcon:0:0|t" end
    if c > 0 or #parts == 0 then parts[#parts + 1] = c .. "|TInterface\\MoneyFrame\\UI-CopperIcon:0:0|t" end
    return table.concat(parts, " ")
end

local function DisenPct(p)
    p = tonumber(p) or 0
    if p == math.floor(p) then return format("%d%%", p) end
    return format("%.1f%%", p)
end

local function DisenItemInfo(id)
    local gi = C_Item and C_Item.GetItemInfo
    if type(gi) ~= "function" then return nil end
    local ok, name, _, q, il, _, _, _, _, eq, _, sp, classID = pcall(gi, id)
    if not ok then return nil end
    if type(name) ~= "string" or name == "" or IsSecret(name) then return nil end
    if IsSecret(q) or IsSecret(il) then return nil end
    return { name = name, quality = q, ilvl = il, classID = classID, equipLoc = eq, sellPrice = sp }
end

local function DisenPrice(api, itemID)
    if not api then return nil end
    local p
    if type(api.MatPriceOf) == "function" then p = api.MatPriceOf(itemID) end
    if type(p) ~= "number" or p <= 0 then
        if type(api.AHPriceOf) == "function" then p = api.AHPriceOf(itemID) end
    end
    if type(p) == "number" and p > 0 then return p end
    local pair = DM_PAIRS[itemID]
    if pair then
        local other
        if type(api.MatPriceOf) == "function" then other = api.MatPriceOf(pair[1]) end
        if type(other) ~= "number" or other <= 0 then
            if type(api.AHPriceOf) == "function" then other = api.AHPriceOf(pair[1]) end
        end
        if type(other) == "number" and other > 0 then return other * pair[2] end
    end
    return nil
end

local function DisenValue(row, api)
    local total, complete = 0, not row.unconfirmed
    for i = 3, #row do
        local e = row[i]
        local chance, low, high, itemID = e[1], e[2], e[3], e[4]
        local each = DisenPrice(api, itemID)
        if each and not row.unconfirmed then
            total = total + chance / 100 * (low + high) / 2 * each
        else
            complete = false
        end
    end
    return total, complete
end

local function DisenMatName(mid)
    local gi = C_Item and C_Item.GetItemInfo
    if type(gi) == "function" then
        local ok, nm = pcall(gi, mid)
        if ok and type(nm) == "string" and nm ~= "" and not IsSecret(nm) then return nm end
    end
    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then pcall(C_Item.RequestLoadItemDataByID, mid) end
    return format(L["物品 #%d"], mid)
end

local function DisenQty(low, high)
    low = math.floor((tonumber(low) or 1) + 0.5)
    high = math.floor((tonumber(high) or tonumber(low) or 1) + 0.5)
    if low >= high then return tostring(low) end
    return format("%d-%d", low, high)
end

local function DisenchantRows(id)
    if type(id) ~= "number" then return nil end
    local info = DisenItemInfo(id)
    if not info then return nil end
    local q = tonumber(info.quality)
    if not q or q < 2 or q > 4 then return nil end
    local cls = tonumber(info.classID)
    if cls ~= 2 and cls ~= 4 then return nil end
    if type(info.equipLoc) ~= "string" or info.equipLoc == "" then return nil end
    local vendorVal = tonumber(info.sellPrice) or 0
    if vendorVal <= 0 then return nil end
    local level = tonumber(info.ilvl) or 0
    local row = DisenFind(cls, q, level)
    if not row then return nil end
    local api = getProfAPI()
    local total, complete = DisenValue(row, api)
    local itemVal = api and api.AHPriceOf and api.AHPriceOf(id) or nil
    local verdicts = {}
    if total > 0 then
        if type(itemVal) == "number" and itemVal > 0 then
            if total > itemVal then verdicts[#verdicts + 1] = (_G.DF_NS.VisualComp.Code("78d973")) .. L["分解>拍卖行"] .. "|r"
            else verdicts[#verdicts + 1] = (_G.DF_NS.VisualComp.Code("eb6b61")) .. L["拍卖行>分解"] .. "|r" end
        end
        if vendorVal > 0 then
            if total > vendorVal then verdicts[#verdicts + 1] = (_G.DF_NS.VisualComp.Code("78d973")) .. L["分解>商人"] .. "|r"
            else verdicts[#verdicts + 1] = (_G.DF_NS.VisualComp.Code("eb6b61")) .. L["商人>分解"] .. "|r" end
        end
    end
    local head = L["分解收益"]
    if #verdicts > 0 then head = head .. "  " .. table.concat(verdicts, "  ") end
    local rows = {}
    rows[#rows + 1] = { head, C_SRC[1], C_SRC[2], C_SRC[3] }
    local count = #row - 2
    local shown = math.min(count, 4)
    for i = 1, shown do
        local e = row[i + 2]
        local chance, low, high, itemID = e[1], e[2], e[3], e[4]
        local right = row.unconfirmed and L["未确认"] or DisenPct(chance)
        rows[#rows + 1] = { DisenMatName(itemID) .. " " .. DisenQty(low, high), 0.85, 0.85, 0.85, true, false,
            right, 0.62, 0.62, 0.62 }
    end
    if count > shown then
        rows[#rows + 1] = { format(L["等 %d 种"], count), C_DISEN_DIM[1], C_DISEN_DIM[2], C_DISEN_DIM[3], true }
    end
    if total > 0 then
        rows[#rows + 1] = { L["分解价值"], 0.65, 0.9, 1, true, false, DisenMoney(total) .. (complete and "" or " +?"), 1, 1, 1 }
        if type(itemVal) == "number" and itemVal > 0 then
            rows[#rows + 1] = { L["市场价"], 0.65, 0.9, 1, true, false, DisenMoney(itemVal), 0.9, 0.9, 0.9 }
        end
    else
        rows[#rows + 1] = { L["（无价格数据）"], C_DISEN_DIM[1], C_DISEN_DIM[2], C_DISEN_DIM[3], true }
    end
    return rows
end
TL.DisenchantRows = DisenchantRows

local function ExtraRows(id, title, opts)
    local cfg = Cfg()
    local skipCraft = type(opts) == "table" and opts.skipCraftPrice == true
    local out
    if cfg.need then
        local brows = BookNeedRows(id)
        if brows then
            out = out or {}
            for i = 1, #brows do out[#out + 1] = brows[i] end
        end
        local rows = CrateNeedRows(id, title)
        if rows then
            out = out or {}
            for i = 1, #rows do out[#out + 1] = rows[i] end
        end
        local wrows = WritNeedRows(id, title)
        if wrows then
            out = out or {}
            for i = 1, #wrows do out[#out + 1] = wrows[i] end
        end
        local drows = DarkmoonNeedRows(id)
        if drows then
            out = out or {}
            for i = 1, #drows do out[#out + 1] = drows[i] end
        end
        local urows = UseRows(id)
        if urows then
            out = out or {}
            for i = 1, #urows do out[#out + 1] = urows[i] end
        end
    end
    if cfg.price then
        local rows = PriceRows(id)
        if rows then
            out = out or {}
            for i = 1, #rows do out[#out + 1] = rows[i] end
        end
    end
    if cfg.matPrice and not skipCraft then
        local rows = PatternRows(id, title)
        if rows then
            out = out or {}
            for i = 1, #rows do out[#out + 1] = rows[i] end
        end
    end
    if cfg.prodPrice and not skipCraft then
        local prows = ProductRows(id, title)
        if prows then
            out = out or {}
            for i = 1, #prows do out[#out + 1] = prows[i] end
        end
    end
    if cfg.vendorRec then
        local rows = VendorRecRows(id)
        if rows then
            out = out or {}
            for i = 1, #rows do out[#out + 1] = rows[i] end
        end
    end
    if cfg.disenchant then
        local enchOk = true
        if cfg.disenchantEnchOnly then
            if type(ns.HasProf) == "function" then
                local ok, v = pcall(ns.HasProf, "enchanting")
                enchOk = (not ok) or (v and true or false)
            end
        end
        if enchOk then
            local drows = DisenchantRows(id)
            if drows then
                out = out or {}
                for i = 1, #drows do out[#out + 1] = drows[i] end
            end
        end
    end
    return out
end

local function PackRows(rows, base)
    if not rows then return nil end
    local out = {}
    for i = 1, #rows do
        local r = rows[i]
        out[i] = { r[1], r[2], r[3], r[4], (base or 0) + i > 1, r[6], r[7], r[8], r[9], r[10] }
    end
    return out
end

local lineCache, lineCacheTick = {}, 0

local function CfgStamp(cfg)
    local t = {}
    for i = 1, #TIP_KEYS do
        local k = TIP_KEYS[i]
        t[i] = (cfg[k] and "1" or "0")
    end
    t[#t + 1] = tostring(cfg.global and 1 or 0)
    return table.concat(t)
end

local function CacheKey(id, title, opts)
    local skipCraft = type(opts) == "table" and opts.skipCraftPrice == true
    return id .. "\0" .. tostring(title or "") .. "\0" .. (skipCraft and "1" or "0") .. "\0" .. CfgStamp(Cfg())
end

function TL.InvalidateLines(id)
    if id == nil then
        lineCache = {}
        lineCacheTick = 0
        return
    end
    lineCache[id] = nil
    for k in pairs(lineCache) do
        if type(k) == "string" and k:sub(1, #tostring(id) + 1) == tostring(id) .. "\0" then
            lineCache[k] = nil
        end
    end
end

function TL.Lines(id, link, title, opts)
    if type(id) ~= "number" then return nil end
    local out, scoreN = TL.LinesCompute(id, link, title, opts)
    if type(out) == "table" then
        local cp = {}
        for i = 1, #out do
            local r = out[i]
            cp[i] = { r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9], r[10] }
        end
        out = cp
    end
    return out, scoreN
end

function TL.LinesCompute(id, link, title, opts)
    if type(id) ~= "number" then return nil end
    local cfg = Cfg()
    local out
    local scoreN = 0
    local stackMul = 1
    if type(opts) == "table" then
        local sn = tonumber(opts.stack)
        if sn and sn > 1 and not IsSecret(sn) then stackMul = math.floor(sn) end
    end
    local function StackMoney(v)
        return DisenMoney(v * stackMul)
    end
    local function StackLabel(text)
        if stackMul > 1 then return text .. "×" .. tostring(stackMul) end
        return text
    end
    local function add(text, col, cont, mark)
        if not out then out = {} end
        out[#out + 1] = { text, col[1], col[2], col[3], cont, mark }
    end
    if cfg.ilvl then
        local il = IlvlOf(id)
        if il then
            add(format(L["物品等级 %d"], il), C_SRC)
        end
    end
    if cfg.src then
        local e = BuildSrc()[id]
        local pvp = ns.PvPModule and type(ns.PvPModule.SourceOf) == "function" and ns.PvPModule.SourceOf(id) or nil
        if type(pvp) == "table" and #pvp > 0 then
            if not e then e = {} end
            local list = {}
            for i = 1, #pvp do list[#list + 1] = pvp[i] end
            if type(e) == "table" then for i = 1, #e do list[#list + 1] = e[i] end end
            e = list
        end
        if e then
            for i, s in ipairs(e) do
                add(s[1] .. " · " .. s[2], C_SRC, i > 1)
            end
        else
            local cn = BuildCraft()
            local nm = cn and cn[id]
            local api = getProfAPI()
            if nm then
                local tiers = CraftTiers(id)
                if tiers then
                    add(tiers, C_SRC)
                else
                    add(L["专业制造"] .. "（" .. tostring(nm) .. "）", C_SRC)
                end
            else
                local ttl = api and api.ProductCraftTitle and api.ProductCraftTitle(id) or nil
                if ttl then add(ttl, C_SRC) end
            end
        end
    end
    if cfg.wish then
        local gm = ns.GearModule
        if gm and gm.WishIs and gm.WishIs(id) then
            add(L["★ 心愿清单"], C_WISH)
        end
    end
    if cfg.bis then
        local tokHits = TL.TokenHits(id)
        if tokHits then
            for i = 1, #tokHits do
                local h = tokHits[i]
                local txt = TierText(h.tier, h.cat, h.tag)
                if type(h.spec) == "string" and h.spec ~= "" then
                    local ink = CLASS_HEX[h.cls] or ""
                    local zh = SpecZh(h.spec, h.cls) or h.spec
                    local specTxt = ink ~= "" and (ink .. zh .. "|r") or zh
                    txt = format("%s · %s", specTxt, txt)
                end
                add(txt, C_WHITE, true)
            end
        end
        local hits = TL.BisHits(id)
        if hits then
            for i = 1, #hits do
                local h = hits[i]
                local txt = TierText(h.tier, h.cat, h.tag)
                if h.inst then
                    txt = format(L["本专精 · %s"], txt)
                elseif type(h.spec) == "string" and h.spec ~= "" then
                    local ink = CLASS_HEX[h.cls] or ""
                    local zh = SpecZh(h.spec, h.cls) or h.spec
                    local specTxt = ink ~= "" and (ink .. zh .. "|r") or zh
                    txt = format("%s · %s", specTxt, txt)
                end
                add(txt, C_WHITE, true)
            end
        end
    end
    if cfg.bisScore then
        local rows = ScoreRows(id, link)
        if rows then
            scoreN = #rows
            for i = 1, #rows do
                local r = rows[i]
                add(r[1], r[2], i > 1, true)
            end
        end
    end
    local extra = ExtraRows(id, title, opts)
    if extra then
        if not out then out = {} end
        local base = #out
        for i = 1, #extra do
            local r = extra[i]
            out[#out + 1] = { r[1], r[2], r[3], r[4], base + i > 1, r[6], r[7], r[8], r[9], r[10] }
        end
    end

    local matHidden = false
    if not cfg.questMat and IsMaterialItem(id) then matHidden = true end
    if not cfg.questPotion and IsPotionItem(id) then matHidden = true end
    if cfg.quest and not matHidden then
        local rows = QSTATE.rows(id)
        if rows then
            local shown = 0
            for i = 1, #rows do
                if shown >= QSTATE.max then break end
                local q = rows[i]
                local key = QSTATE.label[q.state]
                if key then
                    local kind = QSTATE.kindText(q.kind)
                    local txt
                    if kind then
                        txt = format(L["%s：%s"], kind, q.name)
                    else
                        txt = format(L["任务：%s"], q.name)
                    end
                    local ink = QSTATE.ink[q.state] or C_WHITE
                    if not out then out = {} end
                    out[#out + 1] = { txt, C_WHITE[1], C_WHITE[2], C_WHITE[3], false, nil,
                                      L[key], ink[1], ink[2], ink[3] }
                    shown = shown + 1
                end
            end
            if #rows > shown then
                add(format(L["另有 %d 个任务"], #rows - shown), C_QNONE)
            end
        end
    end
    if cfg.questStatus and not matHidden then
        local st, done, total = QuestStatusOf(id)
        local multi = (tonumber(total) or 0) > 1
        if st == "all" then
            if multi then
                add(format(L["相关任务均已完成（%d/%d）"], done, total), C_QDONE)
            else
                add(L["相关任务已完成"], C_QDONE)
            end
        elseif st == "part" then
            add(format(L["部分相关任务未完成（%d/%d）"], done, total), C_QPEND)
        elseif st == "active" then
            if multi then
                add(format(L["相关任务进行中（%d/%d）"], done, total), C_QACT)
            else
                add(L["相关任务进行中"], C_QACT)
            end
        elseif st == "none" then
            if multi then
                add(format(L["相关任务均未完成（0/%d）"], total), C_QNONE)
            else
                add(L["相关任务未完成"], C_QNONE)
            end
        end
    end
    local dupPrice = false
    if type(out) == "table" then
        for i = 1, #out do
            local t = out[i][1]
            if type(t) == "string" and (t == L["拍卖行价格"] or t == L["卖商人价格"] or t == L["制造总成本"]) then
                dupPrice = true
                break
            end
        end
    end
    if cfg.vendorPrice and not dupPrice then
        local sell
        local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
        if type(gi) == "function" then
            local pv = { pcall(gi, id) }
            local sv = pv[12]
            if type(sv) == "number" and sv > 0 then sell = sv end
        end
        if type(sell) ~= "number" or sell <= 0 then
            local api = getProfAPI()
            if api and type(api.NPCSellPriceOf) == "function" then
                local ok, v = pcall(api.NPCSellPriceOf, id)
                if ok and type(v) == "number" then sell = v end
            end
        end
        if type(sell) == "number" and sell > 0 then
            if not out then out = {} end
            out[#out + 1] = { StackLabel(L["卖商人价格"]), C_WHITE[1], C_WHITE[2], C_WHITE[3], false, nil, StackMoney(sell), C_WHITE[1], C_WHITE[2], C_WHITE[3] }
        end
    end
    if cfg.ahPrice and not dupPrice then
        local v = AHMarketPrice(id, cfg.ahFiltered ~= false)
        if v then
            local label = (cfg.ahFiltered ~= false) and L["拍卖行价格（滤）"] or L["拍卖行价格"]
            if not out then out = {} end
            out[#out + 1] = { StackLabel(label), C_WHITE[1], C_WHITE[2], C_WHITE[3], false, nil, StackMoney(v), C_WHITE[1], C_WHITE[2], C_WHITE[3] }
        end
    end
    if cfg.ahQty and not dupPrice then
        local q = AHQtyText(id)
        if q then
            if not out then out = {} end
            out[#out + 1] = { L["挂单数量"], C_WHITE[1], C_WHITE[2], C_WHITE[3], false, nil, q, C_WHITE[1], C_WHITE[2], C_WHITE[3] }
        end
    end
    if cfg.ahScanTime then
        local st = (cfg.ahPrice and AHMarketPrice(id, cfg.ahFiltered ~= false)) and AHScanText(id) or nil
        if st then
            if not out then out = {} end
            out[#out + 1] = { L["扫描时间"], C_WHITE[1], C_WHITE[2], C_WHITE[3], false, nil, st, C_WHITE[1], C_WHITE[2], C_WHITE[3] }
        end
    end
    return out, scoreN
end

local function Append(tip, lines, skipN, scoreN)
    if type(lines) ~= "table" then return 0, 0 end
    local total = #lines
    local from = skipN or 0
    if from >= total then return 0, 0 end
    if from == 0 then tip:AddLine(" ") end
    local first = from == 0
    local written = 0
    for i = from + 1, total do
        local ln = lines[i]
        if type(ln) == "table" and type(ln[1]) == "string" then
            local pre = first and LOGO or LOGO_GAP
            local right = ln[7]
            if type(right) == "string" then
                _G.DF_NS.VisualComp.AddDoubleLine(tip, pre .. ln[1], right, ln[2] or 1, ln[3] or 1, ln[4] or 1, ln[8] or ln[2] or 1, ln[9] or ln[3] or 1, ln[10] or ln[4] or 1)
            else
                _G.DF_NS.VisualComp.AddLine(tip, pre .. ln[1], ln[2] or 1, ln[3] or 1, ln[4] or 1, true)
            end
            written = written + 1
            first = false
        end
    end
    local sn = tonumber(scoreN) or 0
    if sn > written then sn = written end
    return written, sn
end
TL.Append = Append

function TL.PriceLines(id, title)
    local rows = ExtraRows(id, title)
    if not rows then return nil end
    return PackRows(rows, 0)
end

function TL.TipLines(id, link, title, opts)
    local cfg = Cfg()
    if not cfg.global then return nil end
    return TL.Lines(id, link, title, opts)
end

local EXCLUDE = {
    TFItemScanTip = true,
    DFScanTip = true,
    DFBisDpsTip = true,
}
local tipState = setmetatable({}, { __mode = "k" })
local previewTip
TL.__tipState = tipState

local function HasDfTipLines(tt)
    local ok, found = pcall(function()
        local nm = tt.GetName and tt:GetName()
        if type(nm) ~= "string" or nm == "" then return false end
        if type(tt.NumLines) ~= "function" then return false end
        local n = tt:NumLines()
        if type(n) ~= "number" or IsSecret(n) then return false end
        local logoLen = #LOGO
        for i = 1, n do
            local fs = _G[nm .. "TextLeft" .. i]
            if fs and type(fs.GetText) == "function" then
                local txt = fs:GetText()
                if type(txt) == "string" and not IsSecret(txt) and txt:sub(1, logoLen) == LOGO then
                    return true
                end
            end
        end
        return false
    end)
    return ok and found == true
end

local function TipUsable(tt)
    if type(tt) ~= "table" and type(tt) ~= "userdata" then return false end
    local ok, okAll = pcall(function()
        if type(tt.IsForbidden) == "function" then
            local fb = tt:IsForbidden()
            if not IsSecret(fb) and fb == true then return false end
        end
        if type(tt.GetWidth) ~= "function" then return false end
        local w = tt:GetWidth()
        if w == nil or IsSecret(w) then return false end
        return true
    end)
    return ok and okAll == true
end

local function TipIsItem(tt)
    if type(tt.IsTooltipType) ~= "function" then return true end
    local T = Enum and Enum.TooltipDataType
    if not (T and T.Item ~= nil) then return true end
    local ok, v = pcall(tt.IsTooltipType, tt, T.Item)
    if not ok or IsSecret(v) then return false end
    return v == true
end

local function TipItemID(tt)
    if type(tt.GetItem) == "function" then
        local ok, _, link = pcall(tt.GetItem, tt)
        if ok and type(link) == "string" and not IsSecret(link) then
            local id = tonumber(link:match("item:(%d+)"))
            if id then return id, link end
        end
    end
    local TU = _G.TooltipUtil
    if TU and type(TU.GetDisplayedItem) == "function" then
        local ok, _, link = pcall(TU.GetDisplayedItem, tt)
        if ok and type(link) == "string" and not IsSecret(link) then
            local id = tonumber(link:match("item:(%d+)"))
            if id then return id, link end
        end
    end
    return nil
end

local function PlainWidth(fs)
    if not fs or not fs.GetWidth then return nil end
    local ok, w = pcall(fs.GetWidth, fs)
    if not ok or w == nil then return nil end
    if IsSecret(w) then return nil end
    if type(w) ~= "number" or w <= 0 then return nil end
    return w
end

local function TipTitle(tt)
    local nm = tt and tt.GetName and tt:GetName()
    if type(nm) ~= "string" then return nil end
    local fs = _G[nm .. "TextLeft1"]
    if not (fs and fs.GetText) then return nil end
    local ok, s = pcall(fs.GetText, fs)
    if ok and type(s) == "string" and not IsSecret(s) and s ~= "" then return s end
    return nil
end

TL.StackCountOf = function(tt)
    if not tt then return nil end
    local function SlotCount(bag, slot)
        if type(bag) ~= "number" or type(slot) ~= "number" then return nil end
        local C = _G.C_Container
        local get = type(C) == "table" and C.GetContainerItemInfo or nil
        if type(get) ~= "function" then get = _G.GetContainerItemInfo end
        if type(get) ~= "function" then return nil end
        local ok, info = pcall(get, bag, slot)
        if not ok or type(info) ~= "table" then return nil end
        local n = tonumber(info.stackCount)
        if not n or n < 1 or IsSecret(n) then return nil end
        return math.floor(n)
    end
    local info
    if type(tt.GetPrimaryTooltipInfo) == "function" then
        local ok, v = pcall(tt.GetPrimaryTooltipInfo, tt)
        if ok and type(v) == "table" then info = v end
    end
    if info and info.getterName == "GetBagItem" and type(info.getterArgs) == "table" then
        local n = SlotCount(info.getterArgs[1], info.getterArgs[2])
        if n and n > 1 then return n end
    end
    local owner
    if type(tt.GetOwner) == "function" then
        local ok, v = pcall(tt.GetOwner, tt)
        if ok then owner = v end
    end
    if type(owner) == "table" then
        local bag, slot
        if type(owner.GetSlotAndBagID) == "function" then
            local ok, b, s = pcall(owner.GetSlotAndBagID, owner)
            if ok and type(b) == "number" and type(s) == "number" then bag, slot = b, s end
        end
        if not bag and type(owner.GetBagID) == "function" and type(owner.GetID) == "function" then
            local okb, b = pcall(owner.GetBagID, owner)
            local oks, s = pcall(owner.GetID, owner)
            if okb and oks and type(b) == "number" and type(s) == "number" then bag, slot = b, s end
        end
        if not bag and type(owner.bag) == "number" and type(owner.slot) == "number" then
            bag, slot = owner.bag, owner.slot
        end
        if bag then
            local n = SlotCount(bag, slot)
            if n and n > 1 then return n end
        end
    end
    return nil
end

local function ScheduleRetry(tt, st, id, link)
    local myGen = st.gen
    st.tries = 1
    local function Tick()
        local cur = tipState[tt]
        if not cur or cur.gen ~= myGen or cur.processing or cur.retrying then return end
        local DG = ns.DungeonModule
        if DG and DG.__tipBusy then return end
        if not TipUsable(tt) then return end
        if type(tt.IsShown) ~= "function" then return end
        local okS, sh = pcall(tt.IsShown, tt)
        if not okS or IsSecret(sh) or sh ~= true then return end
        if not TipIsItem(tt) then return end
        local curId = TipItemID(tt)
        if curId and curId ~= id then return end
        local rows = ScoreRows(id, link)
        if type(rows) == "table" and #rows > 0 then
            if type(tt.RefreshData) == "function" then
                cur.retrying = true
                pcall(tt.RefreshData, tt)
                cur.retrying = nil
            else
                local added = 0
                for i = 1, #rows do
                    local r = rows[i]
                    _G.DF_NS.VisualComp.AddLine(tt, LOGO_GAP .. r[1], r[2][1], r[2][2], r[2][3], true)
                    added = added + 1
                end
                cur.scoreShown = added > 0
            end
        elseif (tonumber(cur.tries) or 1) < 3 then
            cur.tries = (tonumber(cur.tries) or 1) + 1
            C_Timer.After(0.6, Tick)
        end
    end
    C_Timer.After(0.6, Tick)
end

local function RunAugment(tt, data, st)
    local id, link = TipItemID(tt)
    if type(data) == "table" and type(data.id) == "number" and not IsSecret(data.id) then
        id = data.id
        if type(data.hyperlink) == "string" and not IsSecret(data.hyperlink) then link = data.hyperlink end
    end
    if not id then st.scoreShown = false return false end
    st.id = id
    st.link = link
    local cfg = Cfg()
    local shiftOn = type(IsShiftKeyDown) == "function" and IsShiftKeyDown() and true or false
    local stackN = 1
    if cfg.vendorPrice or cfg.ahPrice then
        local sn = TL.StackCountOf(tt)
        if sn and sn > 1 then stackN = sn end
    end
    local tipOpts = (shiftOn and stackN > 1) and { stack = stackN } or nil
    local lines, scoreN = TL.TipLines(id, link, TipTitle(tt), tipOpts)
    local _, appended = Append(tt, lines, 0, scoreN)
    local n = type(lines) == "table" and #lines or 0
    st.n = n
    st.scoreN = tonumber(appended) or 0
    st.scoreShown = st.scoreN > 0
    local priceHit = false
    if type(lines) == "table" then
        local sellLbl = L["卖商人价格"]
        local ahLbl = L["拍卖行价格"]
        local ahfLbl = L["拍卖行价格（滤）"]
        for i = 1, #lines do
            local ln = lines[i]
            if type(ln) == "table" and type(ln[1]) == "string" and type(ln[7]) == "string" then
                local label = ln[1]
                if label:sub(1, #sellLbl) == sellLbl or label:sub(1, #ahLbl) == ahLbl or label:sub(1, #ahfLbl) == ahfLbl then
                    priceHit = true
                    break
                end
            end
        end
    end
    st.stack = priceHit and stackN or nil
    st.shift = shiftOn
    return st.scoreShown
end

local function Augment(tt, data)
    if not TipUsable(tt) then return end
    local st = tipState[tt]
    if st and st.processing then return end
    if previewTip and tt == previewTip then return end
    local DG = ns.DungeonModule
    if DG and DG.__tipBusy then return end
    local nm = tt.GetName and tt:GetName()
    if nm and EXCLUDE[nm] then return end
    local cfg = Cfg()
    if not cfg.global then return end
    if not TipIsItem(tt) then return end
    if HasDfTipLines(tt) then return end
    local wasRetrying = (st and st.retrying) and true or false
    st = st or {}
    tipState[tt] = st
    if not wasRetrying then
        TL.__retrySeq = (TL.__retrySeq or 0) + 1
        st.gen = TL.__retrySeq
        st.tries = 0
    end
    st.processing = true
    st.scoreShown = false
    local ok, err = pcall(RunAugment, tt, data, st)
    st.processing = nil
    if not ok then
        if not TL.__augErrReported then
            TL.__augErrReported = true
            local h = _G.geterrorhandler and _G.geterrorhandler()
            if type(h) == "function" then pcall(h, err) end
        end
        return
    end
    if not wasRetrying and cfg.global and cfg.bisScore and C_Timer and C_Timer.After and not st.scoreShown and st.id then
        ScheduleRetry(tt, st, st.id, st.link)
    end
end

TL.Augment = Augment
function TL.ExcludeTip(tipOrName)
    local nm = tipOrName
    if type(tipOrName) == "table" or type(tipOrName) == "userdata" then
        nm = type(tipOrName.GetName) == "function" and tipOrName:GetName() or nil
    end
    if type(nm) ~= "string" or nm == "" then return false end
    EXCLUDE[nm] = true
    return true
end

local SAMPLE_CAP_WISH = 64
local SAMPLE_CAP_CUR = 64
local SAMPLE_CAP_QUEST = 128
local SAMPLE_CAP_SRC = 128

local function SampleFallback()
    local idx = BuildSrc()
    local BG = ns.BisModule
    if BG and type(BG.cur) == "table" then
        local best
        for _, id in pairs(BG.cur) do
            if type(id) == "number" and id > 0 then
                if idx[id] then return id end
                if not best then best = id end
            end
        end
        if best then return best end
    end
    local loot = ns.DungeonLoot or {}
    local dd = ns.DungeonData and ns.DungeonData.dungeons or {}
    for _, d in ipairs(dd) do
        if type(d) == "table" and type(d.id) == "string" then
            local srcs = loot[d.id]
            local s = srcs and srcs[1]
            local its = s and s[5]
            local it = its and its[1]
            local id = type(it) == "table" and it[1] or it
            if type(id) == "number" then return id end
        end
    end
    return nil
end

local qksCache
local sksCache

local function QuestKeys()
    if qksCache then return qksCache end
    local qks = {}
    local seenQ = {}
    local gq = GearSrcQ()
    if type(gq) == "table" then
        for k in pairs(gq) do
            if type(k) == "number" and not seenQ[k] then
                seenQ[k] = true
                qks[#qks + 1] = k
            end
        end
    end
    local rq = ns.GearRewardQ
    if type(rq) == "table" then
        for k in pairs(rq) do
            if type(k) == "number" and not seenQ[k] then
                seenQ[k] = true
                qks[#qks + 1] = k
            end
        end
    end
    table.sort(qks)
    qksCache = qks
    return qks
end

local function SrcKeys(srcIdx)
    if sksCache then return sksCache end
    local sks = {}
    for k in pairs(srcIdx) do sks[#sks + 1] = k end
    table.sort(sks)
    sksCache = sks
    return sks
end

local function QuestHit(id)
    local gq = GearSrcQ()
    if type(gq) == "table" and type(gq[id]) == "number" then return true end
    local v = type(ns.GearRewardQ) == "table" and ns.GearRewardQ[id] or nil
    if type(v) == "number" then return true end
    if type(v) == "table" then
        for _, qid in ipairs(v) do
            if type(qid) == "number" then return true end
        end
    end
    return false
end

local sampCacheId
local sampCacheKey
local svbHit = {}
local svbN = 0
local svbVer = nil
local svbFrame = CreateFrame("Frame")
svbFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
svbFrame:SetScript("OnEvent", function()
    svbHit = {}
    svbN = 0
    lineCache = {}
    lineCacheTick = 0
    local tt = _G.GameTooltip
    if not TipUsable(tt) then return end
    if type(tt.IsShown) ~= "function" or type(tt.RefreshData) ~= "function" then return end
    local okS, sh = pcall(tt.IsShown, tt)
    if not okS or IsSecret(sh) or sh ~= true then return end
    if not TipIsItem(tt) then return end
    pcall(tt.RefreshData, tt)
end)

local function SvbVersion(BG)
    return table.concat({ BG and BG.wGen or 0, BG and BG.cls or "", BG and BG.spec or "", BG and BG.tspec or "" }, "|")
end

local function SampleStamp(cfg)
    local GM = ns.GearModule
    return format("%d%d%d%d%d%d%d|%s|%d",
        cfg.src and 1 or 0, cfg.bis and 1 or 0, cfg.bisScore and 1 or 0,
        cfg.bisScoreUsable and 1 or 0, cfg.wish and 1 or 0, cfg.quest and 1 or 0, cfg.price and 1 or 0,
        tostring(GM and GM.__viewVer or 0),
        math.floor(GetTime()))
end

function TL.SampleItem()
    local cfg = Cfg()
    local key = SampleStamp(cfg)
    if sampCacheId and sampCacheKey == key then return sampCacheId end
    local GM = ns.GearModule
    local BG = ns.BisModule
    local api = getProfAPI()
    local srcIdx = BuildSrc()
    local curSet
    if BG and type(BG.cur) == "table" then
        curSet = {}
        for _, v in pairs(BG.cur) do curSet[v] = true end
    end
    local bisIdxHit
    if cfg.bis then
        if ClassSlug() then
            bisIdxHit = BisIndex()
        end
    end
    local doSvb = cfg.bisScore and BG and BG.ScoreVsBis and true or false
    local pools = {}
    if GM and GM.WishIDs then
        local w = GM.WishIDs()
        for i = 1, math.min(#w, SAMPLE_CAP_WISH) do
            pools[#pools + 1] = w[i]
        end
    end
    if BG and type(BG.cur) == "table" then
        local cs = {}
        for _, v in pairs(BG.cur) do
            if type(v) == "number" and v > 0 then cs[#cs + 1] = v end
        end
        table.sort(cs)
        for i = 1, math.min(#cs, SAMPLE_CAP_CUR) do
            pools[#pools + 1] = cs[i]
        end
    end
    local qks = QuestKeys()
    for i = 1, math.min(#qks, SAMPLE_CAP_QUEST) do
        pools[#pools + 1] = qks[i]
    end
    local sks = SrcKeys(srcIdx)
    for i = 1, math.min(#sks, SAMPLE_CAP_SRC) do
        pools[#pools + 1] = sks[i]
    end
    if cfg.price and api then
        local cr = api.CratesList and api.CratesList() or nil
        if type(cr) == "table" then
            for i = 1, math.min(#cr, 6) do
                local c = cr[i]
                local cid = type(c) == "table" and (c.itemID or c.id) or nil
                if type(cid) == "number" then pools[#pools + 1] = cid end
            end
        end
        local wr = api.WritsList and api.WritsList() or nil
        if type(wr) == "table" then
            for i = 1, math.min(#wr, 4) do
                local w = wr[i]
                local wid = type(w) == "table" and (w.writItemID or w.targetItemID or w.item or w.target) or nil
                if type(wid) == "number" then pools[#pools + 1] = wid end
            end
        end
    end
    local bestId, bestScore
    for _, id in ipairs(pools) do
        local sc = 0
        if cfg.wish and GM and GM.WishIs and GM.WishIs(id) then sc = sc + 2 end
        if cfg.quest and QuestHit(id) then sc = sc + 2 end
        if cfg.src then
            if srcIdx[id] then sc = sc + 1 end
            if ns.PvPModule and type(ns.PvPModule.SourceOf) == "function" and ns.PvPModule.SourceOf(id) then sc = sc + 1 end
        end
        if cfg.price and api and ((api.CrateOf and api.CrateOf(id)) or (api.WritOf and api.WritOf(id))) then
            sc = sc + 1
        end
        if cfg.src and not srcIdx[id] then
            local cn = BuildCraft()
            if cn and cn[id] then sc = sc + 2 end
        end
        if cfg.bis and (curSet and curSet[id] or bisIdxHit and bisIdxHit[id]) then sc = sc + 2 end
        if doSvb then
            local ver = SvbVersion(BG)
            if svbVer ~= ver then
                svbHit = {}
                svbN = 0
                svbVer = ver
            end
            local now = GetTime()
            local e = svbHit[id]
            if e ~= nil then
                if e.b then
                    if now - e.t > 300 then e = nil end
                elseif now - e.t > 30 then
                    e = nil
                end
            end
            if e == nil then
                local hit = BG.ScoreVsBis(id) ~= nil
                if hit and cfg.bisScoreUsable and BG.CanEquip and not BG.CanEquip(id) then hit = false end
                e = { b = hit, t = now }
                svbHit[id] = e
                svbN = svbN + 1
                if svbN > 4096 then
                    svbHit = {}
                    svbN = 0
                end
            end
            if e.b then sc = sc + 2 end
        end
        if sc > 0 and sc > (bestScore or 0) then
            bestId = id
            bestScore = sc
        end
    end
    if not bestId then bestId = SampleFallback() end
    sampCacheId, sampCacheKey = bestId, key
    return bestId
end

local midDrop
local function EnsureMidDrop()
    if midDrop then return midDrop end
    local f = CreateFrame("Frame")
    f:Hide()
    local fs = f:CreateFontString(nil, "ARTWORK")
    if GameFontNormalSmall and fs.SetFontObject then
        pcall(fs.SetFontObject, fs, GameFontNormalSmall)
    elseif GameFontNormal and fs.SetFontObject then
        pcall(fs.SetFontObject, fs, GameFontNormal)
    end
    TL.__tierFs = fs
    midDrop = fs
    return fs
end
TL.EnsureTierFs = EnsureMidDrop

local PREVIEW_W = 340
local previewCard
local previewOn = false

function TL.EnsurePreview(card)
    if previewTip then return previewTip end
    if not card then return nil end
    local ok, tip = pcall(CreateFrame, "GameTooltip", "DFTipPreview", card, "GameTooltipTemplate")
    if not ok or not tip then return nil end
    previewTip = tip
    previewCard = card
    tip:EnableMouse(true)
    if card.GetFrameStrata and tip.SetFrameStrata then
        pcall(tip.SetFrameStrata, tip, card:GetFrameStrata())
    end
    tip:SetFrameLevel(card:GetFrameLevel() + 20)
    tip:Hide()
    return tip
end

function TL.ShowPreview(card)
    local tip = TL.EnsurePreview(card)
    if not tip then return false end
    previewOn = true
    TL.RefreshPreview()
    return true
end

function TL.RefreshPreview()
    local tip = previewTip
    if not tip or not previewOn then return end
    local card = previewCard
    if not card then return end
    tip:SetScale(1)
    pcall(tip.SetOwner, tip, card, "ANCHOR_NONE")
    tip:ClearAllPoints()
    tip:SetPoint("TOPRIGHT", card, "TOPLEFT", -8, 40)
    local id = TL.SampleItem()
    if not id then
        tip:ClearLines()
        _G.DF_NS.VisualComp.AddLine(tip, L["没有可预览的物品"], 0.6, 0.6, 0.6, true)
        tip:Show()
        return
    end
    local okh = false
    if tip.SetHyperlink then
        okh = pcall(tip.SetHyperlink, tip, "item:" .. tostring(id))
    end
    local n = 0
    if tip.NumLines then
        local ok, v = pcall(tip.NumLines, tip)
        if ok and type(v) == "number" then n = v end
    end
    if not okh or n <= 1 then
        tip:ClearLines()
        local DG = ns.DungeonModule
        local nm, has
        if DG and DG.ItemName then nm, has = DG.ItemName(id) end
        if has then
            local r, g, b = DG.QColor(DG.QualOf(id))
            _G.DF_NS.VisualComp.AddLine(tip, nm, r, g, b, true)
        else
            _G.DF_NS.VisualComp.AddLine(tip, format(L["物品 #%d"], id), 0.6, 0.6, 0.6, true)
        end
    end
    local ls, sN = TL.TipLines(id)
    Append(tip, ls, 0, sN)
    tip:Show()
    local w = PlainWidth(tip) or 0
    if w > PREVIEW_W then tip:SetScale(PREVIEW_W / w) end
end

function TL.HidePreview()
    previewOn = false
    if previewTip then previewTip:Hide() end
end

function TL.PreviewShown()
    return previewTip and previewTip:IsShown() and true or false
end

do
    if not TL.__postCallReg and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
        local td = Enum and Enum.TooltipDataType
        if td and td.Item ~= nil then
            local okReg = pcall(TooltipDataProcessor.AddTooltipPostCall, td.Item, function(tt, data) Augment(tt, data) end)
            if okReg then TL.__postCallReg = true end
        end
    end
    pcall(EnsureMidDrop)
end

do
    local ev = CreateFrame("Frame")
    if ev.RegisterEvent then
        ev:RegisterEvent("MODIFIER_STATE_CHANGED")
        ev:SetScript("OnEvent", function(_, event, key)
            if key ~= "LSHIFT" and key ~= "RSHIFT" then return end
            local tt = _G.GameTooltip
            if not TipUsable(tt) then return end
            if type(tt.IsShown) ~= "function" then return end
            local okS, sh = pcall(tt.IsShown, tt)
            if not okS or IsSecret(sh) or sh ~= true then return end
            local st = tipState[tt]
            if not st or st.processing then return end
            local down = type(IsShiftKeyDown) == "function" and IsShiftKeyDown() and true or false
            if (st.shift and true or false) == down then return end
            local n = tonumber(st.stack) or 1
            if n <= 1 then return end
            if type(tt.RefreshData) ~= "function" then return end
            pcall(tt.RefreshData, tt)
        end)
        TL.__stackEvt = ev
    end
end

(function()
    local ns = _G.DF_NS
    if type(ns) ~= "table" or type(ns.Tip) == "table" then return end
    local T = {}
    ns.Tip = T

    local function AddLine(tt, text, r, g, b, wrap)
        if _G.DF_NS and _G.DF_NS.VisualComp and _G.DF_NS.VisualComp.AddLine then
            return _G.DF_NS.VisualComp.AddLine(tt, text, r, g, b, wrap)
        end
    end

    local function AddDoubleLine(tt, left, right, r1, g1, b1, r2, g2, b2)
        if _G.DF_NS and _G.DF_NS.VisualComp and _G.DF_NS.VisualComp.AddDoubleLine then
            return _G.DF_NS.VisualComp.AddDoubleLine(tt, left, right, r1, g1, b1, r2, g2, b2)
        end
    end

    local function TitleOk(v)
        if type(v) ~= "string" then return false end
        if type(issecretvalue) == "function" and issecretvalue(v) then return false end
        if type(canaccessvalue) == "function" and not canaccessvalue(v) then return false end
        return v ~= ""
    end

    local function SetOwner(tt, owner, anchor)
        if type(tt.SetOwner) == "function" then
            pcall(tt.SetOwner, tt, owner, anchor or "ANCHOR_RIGHT")
        end
    end

    local function ClearLines(tt)
        if type(tt.ClearLines) == "function" then pcall(tt.ClearLines, tt) end
    end

    local function ShowTip(tt)
        if type(tt.Show) == "function" then pcall(tt.Show, tt) end
    end

    local function NumLinesOk(tt)
        if type(tt.NumLines) ~= "function" then return true end
        local ok, n = pcall(tt.NumLines, tt)
        return ok and type(n) == "number" and n > 0
    end

    local function FlipLeft(tt, owner)
        if type(tt.GetRight) ~= "function" then return end
        local ok, r = pcall(tt.GetRight, tt)
        if not ok or type(r) ~= "number" then return end
        local sw = type(GetScreenWidth) == "function" and GetScreenWidth() or nil
        if type(sw) ~= "number" or sw <= 0 or r <= sw - 4 then return end
        if type(tt.ClearAllPoints) ~= "function" or type(tt.SetPoint) ~= "function" then return end
        pcall(tt.ClearAllPoints, tt)
        pcall(tt.SetPoint, tt, "TOPRIGHT", owner, "TOPLEFT", 0, 0)
    end

    local function RGBOf(c, dr, dg, db)
        if type(c) == "table" then
            local r = type(c[1]) == "number" and c[1] or dr
            local g = type(c[2]) == "number" and c[2] or dg
            local b = type(c[3]) == "number" and c[3] or db
            return r, g, b
        end
        return dr, dg, db
    end

    local function FillExtra(tt, opts)
        if type(opts.extraLines) ~= "table" then return end
        if opts.extraSpacer and #opts.extraLines > 0 then
            if type(tt.AddLine) == "function" then tt:AddLine(" ") end
        end
        local er, eg, eb = RGBOf(opts.extraColor, 0.55, 0.75, 0.55)
        for _, ln in ipairs(opts.extraLines) do
            if type(ln) == "string" then
                AddLine(tt, ln, er, eg, eb, true)
            elseif type(ln) == "table" then
                local text = ln.text or ln[1]
                if text ~= nil then
                    local lr = ln.r
                    if lr == nil then lr = ln[2] end
                    if type(lr) ~= "number" then lr = er end
                    local lg = ln.g
                    if lg == nil then lg = ln[3] end
                    if type(lg) ~= "number" then lg = eg end
                    local lb = ln.b
                    if lb == nil then lb = ln[4] end
                    if type(lb) ~= "number" then lb = eb end
                    local wrap = ln.wrap
                    if wrap == nil then wrap = ln[5] end
                    if wrap == nil then wrap = true end
                    if type(ln.right) == "string" then
                        AddDoubleLine(tt, text, ln.right, lr, lg, lb, ln.rr or 1, ln.rg or 1, ln.rb or 1)
                    else
                        AddLine(tt, text, lr, lg, lb, wrap)
                    end
                end
            end
        end
    end

    function T.ShowItem(owner, id, opts)
        local gt = _G.GameTooltip
        if not gt or not owner then return false end
        opts = opts or {}
        SetOwner(gt, owner, opts.anchor or "ANCHOR_RIGHT")
        local ok = false
        if type(opts.fill) == "function" then
            local fok, res = pcall(opts.fill, gt, id)
            ok = fok and res == true
        elseif opts.useHyperlink then
            local link = opts.link
            if link == nil and type(opts.linkFn) == "function" then
                local lok, l = pcall(opts.linkFn, id)
                if lok then link = l end
            end
            if link and type(gt.SetHyperlink) == "function" then
                ok = pcall(gt.SetHyperlink, gt, link) and NumLinesOk(gt)
            end
        elseif id ~= nil and type(gt.SetItemByID) == "function" then
            if opts.fillMode == "pcallOnly" then
                ok = pcall(gt.SetItemByID, gt, id)
            else
                ok = pcall(gt.SetItemByID, gt, id) and NumLinesOk(gt)
            end
        end
        if not ok then
            if type(opts.fallback) == "function" then
                opts.fallback(gt, id)
            elseif type(opts.fill) ~= "function" then
                ClearLines(gt)
                local cr, cg, cb = RGBOf(opts.fallbackColor, 1, 1, 1)
                local fw = true
                if opts.fallbackWrap ~= nil then fw = opts.fallbackWrap end
                local name = opts.name
                if name == nil then name = id ~= nil and ("#" .. tostring(id)) or "" end
                AddLine(gt, name, cr, cg, cb, fw)
            end
        end
        FillExtra(gt, opts)
        if type(opts.afterFill) == "function" then
            opts.afterFill(gt, ok)
        end
        ShowTip(gt)
        if opts.flip then FlipLeft(gt, owner) end
        return true
    end

    function T.ShowSpell(owner, id, opts)
        local gt = _G.GameTooltip
        if not gt or not owner then return false end
        opts = opts or {}
        SetOwner(gt, owner, opts.anchor or "ANCHOR_RIGHT")
        local ok = false
        if type(opts.fill) == "function" then
            local fok, res = pcall(opts.fill, gt, id)
            ok = fok and res == true
        elseif id ~= nil and type(gt.SetSpellByID) == "function" then
            if opts.fillMode == "pcallOnly" then
                ok = pcall(gt.SetSpellByID, gt, id)
            else
                ok = pcall(gt.SetSpellByID, gt, id) and NumLinesOk(gt)
            end
        end
        if not ok then
            if type(opts.fallback) == "function" then
                opts.fallback(gt, id)
            elseif type(opts.fill) ~= "function" then
                ClearLines(gt)
                local cr, cg, cb = RGBOf(opts.fallbackColor, 1, 1, 1)
                local fw = true
                if opts.fallbackWrap ~= nil then fw = opts.fallbackWrap end
                local name = opts.name
                if name == nil then
                    local fmt = ns.L and ns.L["法术 #%d"]
                    if tonumber(id) and type(fmt) == "string" then
                        name = string.format(fmt, id)
                    else
                        name = id ~= nil and ("#" .. tostring(id)) or "?"
                    end
                end
                AddLine(gt, name, cr, cg, cb, fw)
            end
        end
        FillExtra(gt, opts)
        if type(opts.afterFill) == "function" then
            opts.afterFill(gt, ok)
        end
        ShowTip(gt)
        if opts.flip then FlipLeft(gt, owner) end
        return true
    end

    function T.ShowText(owner, title, lines, opts)
        local gt = _G.GameTooltip
        if not gt or not owner then return false end
        opts = opts or {}
        SetOwner(gt, owner, opts.anchor or "ANCHOR_RIGHT")
        ClearLines(gt)
        if type(opts.render) == "function" then
            opts.render(gt)
        else
            local wrapDefault = opts.wrap ~= false
            if TitleOk(title) then
                local tr, tg, tb = RGBOf(opts.titleColor, 1, 0.82, 0)
                AddLine(gt, title, tr, tg, tb, wrapDefault)
            end
            if type(lines) == "table" then
                for _, l in ipairs(lines) do
                    if type(l) == "string" then
                        local cr, cg, cb = RGBOf(opts.color, 1, 1, 1)
                        AddLine(gt, l, cr, cg, cb, wrapDefault)
                    elseif type(l) == "table" then
                        local text = l.text or l[1]
                        if text ~= nil then
                            local lr = l.r
                            if lr == nil then lr = l[2] end
                            if type(lr) ~= "number" then lr = 1 end
                            local lg = l.g
                            if lg == nil then lg = l[3] end
                            if type(lg) ~= "number" then lg = 1 end
                            local lb = l.b
                            if lb == nil then lb = l[4] end
                            if type(lb) ~= "number" then lb = 1 end
                            local w = l.wrap
                            if w == nil then w = l[5] end
                            if w == nil then w = wrapDefault end
                            if type(l.right) == "string" then
                                AddDoubleLine(gt, text, l.right, lr, lg, lb, l.rr or lr, l.rg or lg, l.rb or lb)
                            else
                                AddLine(gt, text, lr, lg, lb, w)
                            end
                        end
                    end
                end
            end
        end
        ShowTip(gt)
        if opts.flip then FlipLeft(gt, owner) end
        return true
    end

    function T.Hide(owner)
        local gt = _G.GameTooltip
        if not gt then return end
        if owner == nil then
            if type(gt.Hide) == "function" then pcall(gt.Hide, gt) end
            return
        end
        if type(gt.GetOwner) ~= "function" or type(gt.Hide) ~= "function" then return end
        local ok, cur = pcall(gt.GetOwner, gt)
        if ok and cur == owner then pcall(gt.Hide, gt) end
    end

    function T.BindText(frame, tip, opts)
        if frame == nil or type(frame.SetScript) ~= "function" then return false end
        opts = opts or {}
        frame:SetScript("OnEnter", function(self)
            T.ShowText(self, nil, { tip }, {
                anchor = opts.anchor or "ANCHOR_TOP",
                color = opts.color or { 1, 1, 1 },
                wrap = true,
            })
        end)
        frame:SetScript("OnLeave", function(self)
            T.Hide(self)
        end)
        return true
    end
end)()
