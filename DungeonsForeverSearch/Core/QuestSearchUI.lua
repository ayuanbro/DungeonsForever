local ns = _G.DF_NS or {}
local Host = ns.ProfHost
if not Host then return end

local L = ns.L
local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local SetTip = Host.SetTip
local Unpack = Host.Unpack
local C_GOLD, C_GREEN, C_GREY = Host.C_GOLD, Host.C_GREEN, Host.C_GREY
local C_WHITE, C_TEXT = Host.C_WHITE, Host.C_TEXT
local CONTENT_W = Host.CONTENT_W or 936
local CONTENT_H = Host.CONTENT_H or 640
local PAGE_INSET = Host.PAGE_INSET or 12
local hui = ns.hui
local GUT = (DG and DG.GUTTER) or 8

local X = PAGE_INSET
local W = CONTENT_W - 2 * X
local SEARCH_H = 84
local LIST_W = 298
local DETAIL_W = W - LIST_W - GUT
local TOP = GUT
local BODY_TOP = TOP + SEARCH_H + GUT
local BODY_H = CONTENT_H - BODY_TOP - PAGE_INSET
local PAD = 12
local ROW_H = 44
local ROW_GAP = 2
local EB_H = 36
local SEG_H = 24
local SEG_W = 66
local SEG_GAP = 8
local MAX_ROWS = 200
local MODEL_W = 150
local MODEL_H = 176
local MODEL_GAP = 8
local MODEL_TOP = -8
local MODEL_R = 2 * PAD - 8
local MODEL_LATE = { 0.6, 2, 4, 7 }

local C_SUB = C_GREY or { 0.62, 0.65, 0.70 }
local C_MAIN = C_TEXT or { 0.88, 0.90, 0.94 }
local C_TITLE = C_WHITE or { 1, 1, 1 }

local INK_DONE = { 0.27, 0.72, 0.44 }
local INK_ACT = { 0.36, 0.62, 0.92 }
local INK_NEUTRAL = { 0.42, 0.45, 0.52 }
local INK_KIND = { 0.45, 0.62, 0.86 }

local KIND_ORDER = { "quest", "npc", "object", "item" }
local TAB_KINDS = { "quest", "npc", "item", "zone" }
local PTR_KEY = {
    quest = "QuestPointers", npc = "NPCPointers",
    object = "ObjectPointers", item = "ItemPointers",
}
local strlower, strfind, strsub, tostr = string.lower, string.find, string.sub, tostring

local QS = {}
ns.QuestSearchModule = QS
QS.__cli = {}
QS.__cliItem = {}
QS.__try = {}

local MRX

function QS.ExtraName(id)
    local x = ns.QuestExtra and ns.QuestExtra[id]
    if type(x) == "table" then
        local nm = x[1]
        if type(nm) == "string" and nm ~= "" then return nm end
    end
    local n = QS.__cli[id]
    if type(n) == "string" and n ~= "" then return n end
    return nil
end

function QS.ExtraZone(id)
    local x = ns.QuestExtra and ns.QuestExtra[id]
    local z = type(x) == "table" and x[3] or nil
    if type(z) == "string" and z ~= "" then return z end
    return nil
end

function QS.ClientQuestName(id)
    id = tonumber(id)
    if not id then return nil end
    if DG and type(DG.QuestName) == "function" then
        local ok, n = pcall(DG.QuestName, id)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
        local ok2, n2 = pcall(C_QuestLog.GetTitleForQuestID, id)
        if ok2 and type(n2) == "string" and n2 ~= "" then return n2 end
    end
    return nil
end

local function QDB()
    return ns.LocalQuestDB
end

local function ZDB()
    return ns.LocalZoneDB
end

local function KindText(kind)
    if kind == "npc" then return L["NPC"] end
    if kind == "object" then return L["物体"] end
    if kind == "item" then return L["物品"] end
    if kind == "zone" then return L["区域"] end
    return L["任务"]
end

local NCACHE = {}

local function QueryFn(kind)
    local DB = QDB()
    if not DB then return nil end
    if kind == "npc" then return DB.QueryNPCSingle end
    if kind == "object" then return DB.QueryObjectSingle end
    if kind == "item" then return DB.QueryItemSingle end
    return DB.QueryQuestSingle
end

local BOSS_NPC

local function BossNpcTable()
    if BOSS_NPC ~= nil then return BOSS_NPC end
    BOSS_NPC = {}
    local loot = ns.DungeonLoot
    local dgs = (ns.DungeonData or {}).dungeons
    if type(loot) == "table" and type(dgs) == "table" then
        local dgName = {}
        for i = 1, #dgs do
            local d = dgs[i]
            if type(d) == "table" and d.id then dgName[d.id] = d.name or d.nameEn end
        end
        for slug, list in pairs(loot) do
            if type(list) == "table" then
                for i = 1, #list do
                    local s = list[i]
                    local npc = type(s) == "table" and tonumber(s[4]) or nil
                    if npc and npc > 0 and not BOSS_NPC[npc] then
                        BOSS_NPC[npc] = {
                            name = (type(s[2]) == "string" and s[2] ~= "") and s[2] or nil,
                            nameEn = (type(s[1]) == "string" and s[1] ~= "") and s[1] or nil,
                            dungeon = dgName[slug],
                            dungeonId = slug,
                        }
                    end
                end
            end
        end
    end
    return BOSS_NPC
end

local function NameOf(id, kind)
    local key = kind .. ":" .. id
    local hit = NCACHE[key]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    if kind == "zone" then
        local zn = MRX.ZoneName(id)
        NCACHE[key] = zn or false
        return zn
    end
    local name
    local fn = QueryFn(kind)
    if type(fn) == "function" then
        local ok, v = pcall(fn, id, "name")
        if ok and type(v) == "string" and v ~= "" then name = v end
    end
    if not name and kind == "quest" then
        name = QS.ExtraName(id)
        if not name then
            local cq = QS.ClientQuestName(id)
            if cq then
                QS.__cli[id] = cq
                name = cq
            end
        end
    end
    if not name and kind == "item" then
        local ci = QS.__cliItem[id]
        if type(ci) == "string" and ci ~= "" then
            name = ci
        elseif C_Item and type(C_Item.GetItemNameByID) == "function" then
            local oki, ni = pcall(C_Item.GetItemNameByID, id)
            if oki and type(ni) == "string" and ni ~= "" then name = ni; QS.__cliItem[id] = ni end
        end
    end
    if not name and kind == "npc" then
        local b = BossNpcTable()[id]
        if b then name = b.name or b.nameEn end
    end
    NCACHE[key] = name or false
    return name
end

local function FieldOf(id, kind, field)
    local fn = QueryFn(kind)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, id, field)
    if ok then return v end
    return nil
end

local function QuestRec(id)
    local DB = QDB()
    if not DB or type(DB.GetQuest) ~= "function" then return nil end
    local ok, v = pcall(DB.GetQuest, id)
    if ok and type(v) == "table" then return v end
    return nil
end

local function QuestLevelOf(id)
    local lv = tonumber(FieldOf(id, "quest", "level")) or 0
    if lv > 0 then return lv end
    local x = ns.QuestExtra and ns.QuestExtra[id]
    if type(x) == "table" and type(x[2]) == "number" and x[2] > 0 then return x[2] end
    if DG and type(DG.QuestLevel) == "function" then
        local ok, v = pcall(DG.QuestLevel, id)
        if ok then lv = tonumber(v) or 0 end
    end
    return lv
end

local ZONE_NAME = {}

local function ZoneName(zone)
    local z = tonumber(zone) or 0
    if z <= 0 then return nil end
    local hit = ZONE_NAME[z]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local name
    if C_Map and C_Map.GetAreaInfo then
        local ok, v = pcall(C_Map.GetAreaInfo, z)
        if ok and type(v) == "string" and v ~= "" then name = v end
    end
    ZONE_NAME[z] = name or false
    return name
end

local function SpawnsOf(id, kind)
    local out = {}
    if kind == "quest" or kind == "item" then return out end
    local sp = FieldOf(id, kind, "spawns")
    if type(sp) ~= "table" then return out end
    for z, list in pairs(sp) do
        local zid = tonumber(z)
        if zid and type(list) == "table" then
            for i = 1, #list do
                local p = list[i]
                if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number"
                    and p[1] >= 0 and p[2] >= 0 then
                    out[#out + 1] = { zone = zid, x = p[1], y = p[2] }
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.zone ~= b.zone then return a.zone < b.zone end
        return a.x < b.x
    end)
    return out
end

local function MapJump(id, kind, zone, x, y)
    if not (DG and type(DG.MarkNPC) == "function") then return end
    if type(x) ~= "number" or type(y) ~= "number" or type(zone) ~= "number" then return end
    local mapID = zone
    local Z = ZDB()
    if Z and type(Z.GetUiMapIdByAreaId) == "function" then
        local ok, v = pcall(Z.GetUiMapIdByAreaId, Z, zone)
        if ok and type(v) == "number" then mapID = v end
    end
    local npcId = (kind == "npc" or kind == "object") and id or 0
    pcall(DG.MarkNPC, npcId, { mapID, x, y, "" })
end

local function InsertChatLink(link)
    if type(link) ~= "string" or link == "" then return false end
    if type(ChatEdit_GetActiveWindow) == "function"
        and type(ChatEdit_InsertLink) == "function"
        and ChatEdit_GetActiveWindow() then
        ChatEdit_InsertLink(link)
        return true
    end
    if type(ChatFrame_OpenChat) == "function" then
        ChatFrame_OpenChat(link)
        return true
    end
    return false
end

local function ItemShift(id)
    if type(id) ~= "number" then return false end
    if DG and type(DG.AHSearchItem) == "function" and DG.AHSearchItem(id) then return true end
    local link
    if DG and type(DG.ItemLink) == "function" then
        local ok, v = pcall(DG.ItemLink, id)
        if ok and type(v) == "string" and v ~= "" then link = v end
    end
    if type(link) ~= "string" or not strfind(link, "|H", 1, true) then
        local nm = NameOf(id, "item")
        if type(nm) ~= "string" or nm == "" then nm = string.format(L["条目 #%d"], id) end
        link = string.format((_G.DF_NS.VisualComp.Code("9d9d9d") .. "|Hitem:%d:0:0:0:0:0:0:0|h[%s]|h|r"), id, nm)
    end
    return InsertChatLink(link)
end

local QuestToChat

local QSTATE = {}

local function RefreshStatus()
    QSTATE = {}
end

function QS.MaterialInfo()
    local _, cls = UnitClass("player")
    cls = tostring(cls or "")
    if QS.__mat and QS.__matCls == cls then return QS.__mat end
    local info = { cls = cls, name = "", rows = {}, byId = {}, ids = {} }
    local okU, cname = pcall(UnitClass, "player")
    if okU and type(cname) == "string" then info.name = cname end
    local src = type(ns.ClassReagents) == "table" and ns.ClassReagents[cls] or nil
    if type(src) == "table" then
        for i = 1, #src do
            local e = src[i]
            local id = type(e) == "table" and tonumber(e[1]) or nil
            if id then
                local spells = {}
                for j = 3, #e do
                    local sp = tonumber(e[j])
                    if sp then spells[#spells + 1] = sp end
                end
                local row = { id = id, count = tonumber(e[2]) or 0, spells = spells }
                info.rows[#info.rows + 1] = row
                info.byId[id] = row
                info.ids[#info.ids + 1] = id
            end
        end
    end
    QS.__mat = info
    QS.__matCls = cls
    return info
end

function QS.MatVendorIds()
    local cache = QS.__mvIds
    if type(cache) == "table" then return cache end
    local seen, out = {}, {}
    local function add(vid)
        vid = tonumber(vid)
        if vid and vid > 0 and not seen[vid] then
            seen[vid] = true
            out[#out + 1] = vid
        end
    end
    if type(ns.MaterialVendors) == "table" then
        for i = 1, #ns.MaterialVendors do add(ns.MaterialVendors[i]) end
    end
    if type(ns.ClassReagents) == "table" then
        for _, list in pairs(ns.ClassReagents) do
            if type(list) == "table" then
                for i = 1, #list do
                    local e = list[i]
                    local iid = type(e) == "table" and tonumber(e[1]) or nil
                    local vs = iid and FieldOf(iid, "item", "vendors") or nil
                    if type(vs) == "table" then
                        for j = 1, #vs do add(vs[j]) end
                    end
                end
            end
        end
    end
    QS.__mvIds = out
    return out
end

function QS.MatVendorRows()
    local ver = ns.__SearchDataVer or 0
    local rows = QS.__mvRows
    local now = (type(GetTime) == "function") and GetTime() or 0
    local stale = (type(rows) ~= "table") or QS.__mvRowsVer ~= ver
    if (not stale) and QS.__mvRowsAt and #rows < #QS.MatVendorIds()
        and (now - QS.__mvRowsAt) > 1.0 then
        stale = true
    end
    if stale then
        rows = {}
        local ids = QS.MatVendorIds()
        for i = 1, #ids do
            local id = ids[i]
            local nm = NameOf(id, "npc")
            if type(nm) == "string" and nm ~= "" then
                local p1 = SpawnsOf(id, "npc")[1]
                rows[#rows + 1] = {
                    id = id, name = nm,
                    zone = p1 and p1.zone or nil,
                    x = p1 and p1.x or nil,
                    y = p1 and p1.y or nil,
                }
            end
        end
        QS.__mvRows = rows
        QS.__mvRowsVer = ver
        QS.__mvRowsAt = now
    end
    local ctx = type(MRX.GeoPlayer) == "function" and MRX.GeoPlayer() or nil
    if type(MRX.VendorOrder) == "function" then pcall(MRX.VendorOrder, rows, ctx) end
    return rows
end

QS.CLASS_IDS = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }

function QS.ClientClassInfo(cid)
    if type(C_CreatureInfo) == "table" and type(C_CreatureInfo.GetClassInfo) == "function" then
        local ok, info = pcall(C_CreatureInfo.GetClassInfo, cid)
        if ok and type(info) == "table" then
            local nm, file = info.className, info.classFile
            if type(nm) == "string" and nm ~= "" then
                return nm, type(file) == "string" and string.upper(file) or nil
            end
        end
    end
    if type(GetClassInfo) == "function" then
        local ok, nm, file = pcall(GetClassInfo, cid)
        if ok and type(nm) == "string" and nm ~= "" then
            return nm, type(file) == "string" and string.upper(file) or nil
        end
    end
    return nil, nil
end

function QS.ClassDisplayName(file)
    file = string.upper(tostring(file or ""))
    if file == "" then return nil end
    for i = 1, #QS.CLASS_IDS do
        local nm, f = QS.ClientClassInfo(QS.CLASS_IDS[i])
        if nm and f == file then return nm end
    end
    return nil
end

function QS.TrainerQuery(q)
    local s = strlower(tostring(q or ""))
    if s == "" then return nil end
    local word = strlower(L["训练师"])
    if word == "" or not strfind(s, word, 1, true) then return nil end
    local best, bestLen = nil, 0
    for i = 1, #QS.CLASS_IDS do
        local nm, file = QS.ClientClassInfo(QS.CLASS_IDS[i])
        if nm and file and file ~= "" then
            local key = strlower(nm)
            if #key > bestLen and strfind(s, key, 1, true) then
                best = file
                bestLen = #key
            end
        end
    end
    if best then return best end
    local trimmed = s:gsub("^%s+", ""):gsub("%s+$", "")
    local generic = strlower(L["职业训练师"])
    if trimmed == word or (generic ~= "" and strfind(s, generic, 1, true)) then
        local _, pcls = UnitClass("player")
        if type(pcls) == "string" and pcls ~= "" then return string.upper(pcls) end
    end
    return nil
end

function QS.ClassTrainerRows(cls)
    local data = ns.ClassTrainerData
    if type(data) ~= "table" or type(data.classes) ~= "table" then return {} end
    cls = string.upper(tostring(cls or ""))
    if cls == "" then return {} end
    local faction = (type(UnitFactionGroup) == "function") and UnitFactionGroup("player") or nil
    local seen, rows = {}, {}
    local function add(arr, portal)
        if type(arr) ~= "table" then return end
        for i = 1, #arr do
            local r = arr[i]
            if type(r) == "table" then
                local npc = tonumber(r.npc)
                local fac = tostring(r.faction or "Both")
                if npc and not seen[npc] and (not faction or fac == "Both" or fac == faction) then
                    seen[npc] = true
                    local nm = NameOf(npc, "npc")
                    if type(nm) ~= "string" or nm == "" then nm = tostring(r.name or "") end
                    if nm ~= "" then
                        rows[#rows + 1] = {
                            id = npc, name = nm, cls = cls, faction = fac, portal = portal or nil,
                            zone = tonumber(r.zoneId), x = tonumber(r.x), y = tonumber(r.y),
                        }
                    end
                end
            end
        end
    end
    add(data.classes[cls], false)
    if cls == "MAGE" then add(data.classes.PORTAL, true) end
    local ctx = type(MRX.GeoPlayer) == "function" and MRX.GeoPlayer() or nil
    if type(MRX.VendorOrder) == "function" then pcall(MRX.VendorOrder, rows, ctx) end
    return rows
end

QS.PROF_SLUGS = { "alchemy", "blacksmithing", "cooking", "enchanting", "engineering",
    "first-aid", "fishing", "herbalism", "leatherworking", "mining", "poisons", "skinning", "tailoring" }

function QS.ProfTrainerQuery(q)
    local s = strlower(tostring(q or ""))
    if s == "" then return nil end
    local word = strlower(L["训练师"])
    if word == "" or not strfind(s, word, 1, true) then return nil end
    local DS = ns.ProfDataStore
    if type(DS) ~= "table" or type(DS.Ranks) ~= "function" then return nil end
    local hit, bestLen = nil, 0
    if type(DS.ProfessionName) == "function" then
        for i = 1, #QS.PROF_SLUGS do
            local slug = QS.PROF_SLUGS[i]
            local ok, nm = pcall(DS.ProfessionName, slug)
            if ok and type(nm) == "string" and nm ~= "" then
                local key = strlower(nm)
                if #key > bestLen and strfind(s, key, 1, true) then
                    bestLen = #key
                    hit = { slug }
                end
            end
        end
    end
    if hit then return hit end
    local generic = strlower(L["专业训练师"])
    local pro = strlower(L["专业"])
    if (generic ~= "" and strfind(s, generic, 1, true))
        or (pro ~= "" and strfind(s, pro, 1, true) and strfind(s, word, 1, true)) then
        local all = {}
        for i = 1, #QS.PROF_SLUGS do all[i] = QS.PROF_SLUGS[i] end
        return all
    end
    return nil
end

function QS.ProfTrainerRows(slugs)
    local DS = ns.ProfDataStore
    if type(DS) ~= "table" or type(DS.Ranks) ~= "function" then return {} end
    if type(slugs) == "string" then slugs = { slugs } end
    if type(slugs) ~= "table" then return {} end
    if type(DS.Ensure) == "function" then pcall(DS.Ensure, "entities") end
    local faction = (type(UnitFactionGroup) == "function") and UnitFactionGroup("player") or nil
    local seen, rows = {}, {}
    for si = 1, #slugs do
        local slug = tostring(slugs[si] or "")
        if slug ~= "" then
            local ranks = DS.Ranks(slug)
            if type(ranks) == "table" then
                for _, r in pairs(ranks) do
                    local list = type(r) == "table" and r.trainers or nil
                    if type(list) == "table" then
                        for _, t in ipairs(list) do
                            local npc = type(t) == "table" and tonumber(t.npcID) or nil
                            if npc and not seen[npc] then
                                seen[npc] = true
                                local ent = (type(DS.Npc) == "function") and DS.Npc(npc) or nil
                                local efac = type(ent) == "table" and tostring(ent.faction or "") or ""
                                local roles = type(ent) == "table" and ent.roles or nil
                                local isTrainer = type(roles) ~= "table" or roles.trainer == true
                                local keep = isTrainer and ((not faction) or efac == "" or efac == "N"
                                    or (efac == "A" and faction == "Alliance")
                                    or (efac == "H" and faction == "Horde"))
                                if keep then
                                    local nm = (type(DS.NpcName) == "function") and DS.NpcName(npc) or nil
                                    if type(nm) ~= "string" or nm == "" then nm = NameOf(npc, "npc") end
                                    local sp = type(ent) == "table" and ent.spawns or nil
                                    local p1 = type(sp) == "table" and sp[1] or nil
                                    local tag = (type(DS.NpcTag) == "function") and DS.NpcTag(npc) or nil
                                    if type(nm) == "string" and nm ~= "" then
                                        rows[#rows + 1] = {
                                            id = npc, name = nm, slug = slug,
                                            tag = (type(tag) == "string" and tag ~= "") and tag or nil,
                                            zone = p1 and tonumber(p1.areaID) or nil,
                                            x = p1 and tonumber(p1.x) or nil,
                                            y = p1 and tonumber(p1.y) or nil,
                                        }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local ctx = type(MRX.GeoPlayer) == "function" and MRX.GeoPlayer() or nil
    if type(MRX.VendorOrder) == "function" then pcall(MRX.VendorOrder, rows, ctx) end
    return rows
end

local function StatusOf(id)
    local hit = QSTATE[id]
    if hit ~= nil then return hit end
    local done
    local q = _G.Questie
    local c = q and q.db and q.db.char and q.db.char.complete
    if type(c) == "table" and c[id] then done = true end
    local api = _G.C_QuestLog
    if type(api) == "table" and type(api.IsQuestFlaggedCompleted) == "function" then
        local ok, r = pcall(api.IsQuestFlaggedCompleted, id)
        if ok and r then done = true end
    end
    if not done and DG and type(DG.QuestTurnedInSaved) == "function" and DG.QuestTurnedInSaved(id) then done = true end
    if done then
        QSTATE[id] = "done"
        return "done"
    end
    if type(api) == "table" and type(api.IsOnQuest) == "function" then
        local ok, r = pcall(api.IsOnQuest, id)
        if ok and r then
            QSTATE[id] = "act"
            return "act"
        end
    end
    QSTATE[id] = "todo"
    return "todo"
end

local RES = { quest = {}, npc = {}, object = {}, item = {}, zone = {} }
local COUNT = { quest = 0, npc = 0, object = 0, item = 0, zone = 0 }

local function ResetRes()
    RES = { quest = {}, npc = {}, object = {}, item = {}, zone = {} }
    COUNT = { quest = 0, npc = 0, object = 0, item = 0, zone = 0 }
end

local function SortIds(ids, kind, exactId)
    local n = #ids
    if n < 2 then return end
    local names = {}
    local levels, extras
    if kind == "quest" then
        levels, extras = {}, {}
        for i = 1, n do
            local id = ids[i]
            names[id] = NameOf(id, kind) or ""
            levels[id] = QuestLevelOf(id)
            extras[id] = QS.ExtraName(id) and 1 or 0
        end
    else
        for i = 1, n do
            local id = ids[i]
            names[id] = NameOf(id, kind) or ""
        end
    end
    table.sort(ids, function(a, b)
        if exactId then
            local ea, eb = a == exactId, b == exactId
            if ea ~= eb then return ea end
        end
        if kind == "quest" then
            local ea, eb = extras[a], extras[b]
            if ea ~= eb then return ea > eb end
            local la, lb = levels[a], levels[b]
            if la ~= lb then return la < lb end
        end
        local na, nb = names[a], names[b]
        if na ~= nb then return na < nb end
        return a < b
    end)
end

function QS.ClientName(id)
    local nm = QS.ClientQuestName(id)
    if not nm then return nil end
    QS.__cli[id] = nm
    NCACHE["quest:" .. id] = nm
    return nm
end

function QS.ClientItemName(id)
    if type(id) ~= "number" then return nil end
    local cached = QS.__cliItem[id]
    if type(cached) == "string" and cached ~= "" then return cached end
    if C_Item and type(C_Item.GetItemNameByID) == "function" then
        local ok, n = pcall(C_Item.GetItemNameByID, id)
        if ok and type(n) == "string" and n ~= "" then
            QS.__cliItem[id] = n
            NCACHE["item:" .. id] = n
            return n
        end
    end
    return nil
end

function QS.ClientPush(id)
    for i = 1, #RES.quest do
        if RES.quest[i] == id then return true end
    end
    RES.quest[#RES.quest + 1] = id
    SortIds(RES.quest, "quest", nil)
    COUNT.quest = #RES.quest
    return true
end

function QS.ClientProbe(id)
    if QS.__try[id] then
        if QS.ClientName(id) then QS.ClientPush(id) end
        return
    end
    QS.__try[id] = true
    if QS.ClientName(id) then
        QS.ClientPush(id)
        return
    end
    if not (C_Timer and type(C_Timer.After) == "function") then return end
    local delays = { 0.8, 2, 4 }
    for i = 1, #delays do
        C_Timer.After(delays[i], function()
            if QS.__cli[id] then return end
            if not QS.ClientName(id) then return end
            if QS.kind ~= "quest" then return end
            if not (QS.page and QS.page:IsShown()) then return end
            if tonumber(QS.text or "") ~= id then return end
            QS.ClientPush(id)
            QS.PaintList()
        end)
    end
end

function QS.DoSearch(text)
    local DB = QDB()
    if not DB then return false end
    ResetRes()
    local q = tostr(text or "")
    q = q:gsub("^%s+", ""):gsub("%s+$", "")
    if q:find("[\128-\255]") then q = q:gsub("%s+", "") end
    local head, tail = strsub(q, 1, 1), strsub(q, -1)
    local strict = false
    if #q >= 2 and (head == "\"" or head == "'") and tail == head then
        strict = true
        q = strsub(q, 2, -2)
    end
    q = strlower(q)
    if q == "" then return true end
    local byId = tonumber(q) ~= nil
    local exactId = byId and tonumber(q) or nil
    for _, kind in ipairs(KIND_ORDER) do
        local fn = QueryFn(kind)
        local ptr = DB[PTR_KEY[kind]]
        local ids = {}
        local paged = (type(DB.ScanKind) == "function")
        if paged then
            local okS, hits = pcall(DB.ScanKind, kind, q, 4000)
            if okS and type(hits) == "table" then
                local seenP = {}
                for i = 1, #hits do
                    local h = hits[i]
                    if type(h) == "table" and type(h.id) == "number" then
                        local nm = h.name
                        local keep = true
                        if strict and type(nm) == "string" then
                            keep = (strlower(nm) == q)
                        end
                        if keep and not seenP[h.id] then
                            seenP[h.id] = true
                            ids[#ids + 1] = h.id
                            if type(nm) == "string" and nm ~= "" then
                                NCACHE[kind .. ":" .. h.id] = nm
                            end
                        end
                    end
                end
            end
        elseif type(fn) == "function" and type(ptr) == "table" then
            local function Check(id)
                local hit = false
                if byId then
                    hit = strfind(tostr(id), q, 1, true) and true or false
                else
                    local nm = fn(id, "name")
                    if type(nm) == "string" then
                        local ln = strlower(nm)
                        if strict then
                            hit = (ln == q)
                        else
                            hit = strfind(ln, q, 1, true) and true or false
                        end
                    end
                end
                if hit then ids[#ids + 1] = id end
            end
            if ptr[1] ~= nil then
                for i = 1, #ptr do
                    local id = ptr[i]
                    if type(id) == "number" then Check(id) end
                end
            else
                for id in pairs(ptr) do
                    if type(id) == "number" then Check(id) end
                end
            end
        end
        if kind == "quest" then
            local seen = {}
            for i = 1, #ids do seen[ids[i]] = true end
            local function TryExtra(id, nm)
                if seen[id] then return end
                if byId then
                    if strfind(tostr(id), q, 1, true) then
                        seen[id] = true
                        ids[#ids + 1] = id
                    end
                    return
                end
                if type(nm) ~= "string" or nm == "" then return end
                local ln = strlower(nm)
                local hit
                if strict then
                    hit = (ln == q)
                else
                    hit = strfind(ln, q, 1, true) and true or false
                end
                if hit then
                    seen[id] = true
                    ids[#ids + 1] = id
                end
            end
            local qx = ns.QuestExtra
            if type(qx) == "table" then
                for id, x in pairs(qx) do
                    if type(id) == "number" then
                        TryExtra(id, type(x) == "table" and x[1] or nil)
                    end
                end
            end
            for id, nm in pairs(QS.__cli) do
                if type(id) == "number" then TryExtra(id, nm) end
            end
            local qn
            local qx2 = ns.QuestExtra
            if type(qx2) == "table" then
                for id, x in pairs(qx2) do
                    if type(x) == "table" and type(x[1]) == "string" then
                        qn = qn or {}
                        qn[x[1]] = true
                    end
                end
            end
            if qn and #ids > 0 and type(C_QuestLog) == "table"
                and type(C_QuestLog.GetTitleForQuestID) == "function" then
                local keep = {}
                for i = 1, #ids do
                    local id = ids[i]
                    local drop = false
                    if not qx2[id] and not QS.__cli[id] then
                        local nm = NameOf(id, "quest")
                        if nm and qn[nm] then
                            local ok2, cn = pcall(C_QuestLog.GetTitleForQuestID, id)
                            if not (ok2 and type(cn) == "string" and cn ~= "") then drop = true end
                        end
                    end
                    if not drop then keep[#keep + 1] = id end
                end
                ids = keep
            end
        end
        if #ids > 0 then SortIds(ids, kind, exactId) end
        RES[kind] = ids
        COUNT[kind] = #ids
    end
    do
        local zkeys = MRX.ZoneAllKeys()
        local hits, seenz = {}, {}
        for zi = 1, #zkeys do
            local key = zkeys[zi]
            if not seenz[key] then
                seenz[key] = true
                local nm = MRX.ZoneName(key)
                local hit = false
                if nm then
                    local ln = strlower(nm)
                    if strict then hit = (ln == q)
                    else hit = strfind(ln, q, 1, true) and true or false end
                end
                if not hit and not byId then
                    local zk, zid = MRX.ZoneDecode(key)
                    if zk == "inst" then
                        local d = MRX.ZoneInstTable()[zid]
                        local en = d and d.nameEn
                        if type(en) == "string" and en ~= "" then
                            local le = strlower(en)
                            if strict then hit = (le == q)
                            else hit = strfind(le, q, 1, true) and true or false end
                        end
                    end
                end
                if hit then hits[#hits + 1] = key end
            end
        end
        table.sort(hits, function(a, b)
            local za, zb = MRX.ZoneDecode(a), MRX.ZoneDecode(b)
            if (za == "inst") ~= (zb == "inst") then return za == "inst" end
            local na, nb = MRX.ZoneName(a) or "", MRX.ZoneName(b) or ""
            if #na ~= #nb then return #na < #nb end
            return na < nb
        end)
        RES.zone = hits
        COUNT.zone = #hits
    end
    if byId and exactId and exactId > 0 and #RES.item == 0 then
        local inm = QS.ClientItemName(exactId)
        if inm then
            RES.item[#RES.item + 1] = exactId
            COUNT.item = #RES.item
            QS.__cliItem[exactId] = inm
            NCACHE["item:" .. exactId] = inm
        end
    end

    local bt = BossNpcTable()
    if next(bt) ~= nil then
        local seen = {}
        for _, v in ipairs(RES.npc) do seen[v] = true end
        local add = {}
        for npc, b in pairs(bt) do
            if not seen[npc] then
                local hit = false
                if byId then
                    hit = strfind(tostr(npc), q, 1, true) and true or false
                else
                    local ln = strlower(b.name or "")
                    local le = strlower(b.nameEn or "")
                    if strict then
                        hit = (ln == q) or (le == q)
                    else
                        hit = strfind(ln, q, 1, true) and true or false
                        if not hit and le ~= "" then
                            hit = strfind(le, q, 1, true) and true or false
                        end
                    end
                end
                if hit then add[#add + 1] = npc end
            end
        end
        if #add > 0 then
            for i = 1, #add do RES.npc[#RES.npc + 1] = add[i] end
            SortIds(RES.npc, "npc", exactId)
            COUNT.npc = #RES.npc
        end
    end
    if byId and COUNT.quest == 0 and exactId and exactId >= 1000
        and exactId == math.floor(exactId) and exactId <= 9999999 then
        QS.ClientProbe(exactId)
    end
    return true
end

function QS.SearchState()
    local DB = QDB()
    if DB and type(DB.QuestPointers) == "table" and type(DB.NPCPointers) == "table" then
        return "ready"
    end
    return "idle"
end

local function Card(parent, x, y, w, h)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    f:SetSize(w, h)
    if hui and hui.SkinPopup and hui.layer then
        pcall(hui.SkinPopup, f, 6, nil, hui.layer.L1)
    else
        f:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
        f:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    return f
end

local function TextWidth(fs, fallback)
    local w
    if fs and fs.GetStringWidth then w = fs:GetStringWidth() end
    if type(w) == "number" and w > 4 then return w end
    return fallback
end

local function TabRow(parent, x, y, defs, onPick)
    local host = CreateFrame("Frame", nil, parent)
    host:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    host:SetSize(SEG_W * #defs + SEG_GAP * (#defs - 1), SEG_H)
    local btns = {}
    for _, d in ipairs(defs) do
        local bt = NewButton(host, d.text, SEG_W, SEG_H, 14)
        bt:SetPushedTextOffset(0, 0)
        bt:SetScript("OnClick", function()
            ns.PlaySound(1)
            onPick(d.key)
        end)
        btns[#btns + 1] = bt
        d.button = bt
    end
    local api = { host = host, defs = defs, btns = btns }
    api.layout = function()
        local prev, total = nil, 0
        for i, d in ipairs(defs) do
            local bt = d.button
            local tw = TextWidth(bt:GetFontString(), #d.text * 14)
            local w = math.max(SEG_W, math.ceil(tw + 18))
            bt:SetSize(w, SEG_H)
            bt:ClearAllPoints()
            if prev then
                bt:SetPoint("LEFT", prev, "RIGHT", SEG_GAP, 0)
            else
                bt:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            end
            total = total + w + (i > 1 and SEG_GAP or 0)
            prev = bt
        end
        host:SetWidth(total > 0 and total or SEG_W)
    end
    api.paint = function(key)
        for _, d in ipairs(defs) do
            local n = COUNT[d.key] or 0
            local text = d.text
            if n > 0 then text = text .. " (" .. n .. ")" end
            local bt = d.button
            local cur = bt.GetText and bt:GetText()
            if cur ~= text then bt:SetText(text) end
            if ns.hui and ns.hui.SetButtonSelected then
                ns.hui.SetButtonSelected(bt, d.key == key, "main")
            end
        end
        api.layout()
    end
    api.layout()
    return api
end

local ROWS = {}
local DET = {}
DET.entPic, DET.entH, DET.entX = 46, 56, 68
DET.entUnk, DET.entObj = "Interface\\Icons\\INV_Misc_QuestionMark", "Interface\\Icons\\INV_Box_01"
DET.npcDisp, DET.npcDispWait = {}, {}
local ALSO_OPEN = {}

local function DetW()
    local w = DETAIL_W - 2 * PAD
    local r = DET.reserve
    if type(r) == "number" and r > 0 then w = w - r end
    return w
end

local IK_CLASS = {
    [1] = "container", [3] = "gem", [5] = "material", [6] = "projectile",
    [7] = "material", [12] = "questitem",
}
local IK_TEXT = {
    gear = L["装备"], recipe = L["配方"], mount = L["坐骑"], pet = L["宠物"],
    food = L["食物"], potion = L["药水"], elixir = L["药剂"], scroll = L["卷轴"],
    consumable = L["消耗品"], material = L["材料"], gem = L["宝石"],
    questitem = L["任务物品"], container = L["容器"], projectile = L["弹药"],
}
local IK_INK = {
    gear = { 0.40, 0.58, 0.88 }, recipe = { 0.78, 0.58, 0.30 },
    mount = { 0.75, 0.32, 0.30 }, pet = { 0.30, 0.66, 0.55 },
    food = { 0.45, 0.68, 0.35 }, potion = { 0.58, 0.38, 0.78 },
    elixir = { 0.48, 0.45, 0.80 }, scroll = { 0.55, 0.58, 0.68 },
    consumable = { 0.55, 0.58, 0.68 }, material = { 0.62, 0.55, 0.35 },
    gem = { 0.70, 0.40, 0.80 }, questitem = { 0.55, 0.50, 0.62 },
    container = { 0.58, 0.60, 0.64 }, projectile = { 0.58, 0.60, 0.64 },
}
local IKCACHE = {}

local function ItemKindOf(id)
    local hit = IKCACHE[id]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local cls = tonumber(FieldOf(id, "item", "class"))
    local sub = tonumber(FieldOf(id, "item", "subClass"))
    local rawType
    if cls == nil or (cls == 15 and sub == nil) then
        local ci = C_Item and C_Item.GetItemInfoInstant
        if type(ci) == "function" then
            local ok, _, t, _, _, c2, s2 = pcall(ci, id)
            if ok then
                if cls == nil and type(c2) == "number" then
                    cls = c2
                    if sub == nil then sub = tonumber(s2) end
                end
                if cls == nil and type(t) == "string" and t ~= "" then rawType = t end
            end
        end
    end
    local kind
    if cls == 0 then
        if sub == 4 or (tonumber(FieldOf(id, "item", "foodType")) or 0) > 0 then
            kind = "food"
        elseif sub == 1 or sub == 5 then kind = "potion"
        elseif sub == 2 then kind = "elixir"
        elseif sub == 3 then kind = "scroll"
        else kind = "consumable" end
    elseif cls == 2 or cls == 4 then kind = "gear"
    elseif cls == 9 then kind = "recipe"
    elseif cls == 15 then
        if sub == 5 then kind = "mount"
        elseif sub == 2 then kind = "pet" end
    else
        kind = IK_CLASS[cls]
    end
    if not kind and rawType == nil and cls ~= nil then
        local ci = C_Item and C_Item.GetItemInfoInstant
        if type(ci) == "function" then
            local ok, _, t = pcall(ci, id)
            if ok and type(t) == "string" and t ~= "" then rawType = t end
        end
    end
    local res = kind or rawType or false
    IKCACHE[id] = res
    if res == false then return nil end
    return res
end

local function ItemKindText(id)
    local k = ItemKindOf(id)
    if k == nil then return nil, nil end
    if IK_TEXT[k] then return IK_TEXT[k], IK_INK[k] or INK_NEUTRAL end
    return k, INK_NEUTRAL
end

local SRC_TEXT = {
    quest = L["任务"], prof = L["专业"], dungeon = L["地下城"],
    vendor = L["商人"], world = L["世界掉落"], object = L["物体"],
    container = L["容器"],
}
local SRC_INK = {
    quest = { 0.36, 0.62, 0.92 }, prof = { 0.72, 0.52, 0.30 },
    dungeon = { 0.30, 0.45, 0.62 }, vendor = { 0.80, 0.65, 0.35 },
    world = { 0.50, 0.55, 0.50 }, object = { 0.55, 0.50, 0.60 },
    container = { 0.55, 0.58, 0.62 },
}
local ISRCACHE = {}

local function SrcIdArray(id, field)
    local out = {}
    local v = FieldOf(id, "item", field)
    if type(v) ~= "table" then return out end
    for _, x in pairs(v) do
        local n = tonumber(x)
        if n and n > 0 then out[#out + 1] = n end
    end
    return out
end

local function ItemSourceOf(id)
    local hit = ISRCACHE[id]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local src
    local sq = tonumber(FieldOf(id, "item", "startQuest")) or 0
    if sq > 0 or #SrcIdArray(id, "questRewards") > 0 then
        src = "quest"
    elseif ItemKindOf(id) == "recipe" then
        src = "prof"
    else
        local zd = ZDB()
        local drops = SrcIdArray(id, "npcDrops")
        local inDungeon, inWorld = false, false
        local n = math.min(#drops, 8)
        for i = 1, n do
            local pts = SpawnsOf(drops[i], "npc")
            local seen = {}
            for j = 1, math.min(#pts, 6) do
                local z = pts[j] and pts[j].zone
                if z and not seen[z] then
                    seen[z] = true
                    if zd and type(zd.IsDungeonZone) == "function" then
                        local ok, r = pcall(zd.IsDungeonZone, z)
                        if ok and r then inDungeon = true end
                    end
                    if not inDungeon then inWorld = true end
                end
                if inDungeon then break end
            end
            if inDungeon then break end
        end
        if inDungeon then
            src = "dungeon"
        elseif inWorld then
            src = "world"
        elseif #SrcIdArray(id, "vendors") > 0 then
            src = "vendor"
        elseif #SrcIdArray(id, "objectDrops") > 0 then
            src = "object"
        elseif #SrcIdArray(id, "itemDrops") > 0 then
            src = "container"
        end
    end
    ISRCACHE[id] = src or false
    return src
end

local function ItemSourceText(id)
    local s = ItemSourceOf(id)
    if s == nil then return nil, nil end
    return SRC_TEXT[s], SRC_INK[s]
end

local function DBItemQuests(itemId)
    local DB = QDB()
    if not DB or type(DB.GetItemQuests) ~= "function" then return nil end
    local ok, v = pcall(DB.GetItemQuests, itemId)
    if ok and type(v) == "table" and #v > 0 then return v end
    return nil
end

local function RowSub(rec)
    if rec.kind == "zone" then
        return MRX.ZoneSubText(rec.id)
    end
    if rec.kind == "quest" then
        local lv = QuestLevelOf(rec.id)
        local lvTxt = L["等级 ?"]
        if lv > 0 then lvTxt = string.format(L["等级 %d"], lv) end
        local zone = ZoneName(FieldOf(rec.id, "quest", "zoneOrSort")) or QS.ExtraZone(rec.id)
        local s = lvTxt
        if zone then s = s .. " · " .. zone end
        return s
    end
    if rec.kind == "item" then
        local il = tonumber(FieldOf(rec.id, "item", "itemLevel")) or 0
        local kt = ItemKindText(rec.id)
        local s = kt or L["物品"]
        if il > 0 then s = s .. " · " .. string.format(L["物品等级 %d"], il) end
        local qs = DBItemQuests(rec.id)
        if qs and #qs > 0 then
            local sts = {}
            for i = 1, #qs do
                local st = StatusOf(qs[i].id)
                if st == "done" then sts[#sts + 1] = L["已完成"]
                elseif st == "act" then sts[#sts + 1] = L["进行中"] end
            end
            local body = string.format(L["任务 %d 个"], #qs)
            if #sts > 0 then body = body .. " · " .. table.concat(sts, "/") end
            s = s .. " · " .. body
        end
        local mat = rec.mat
        local n = type(mat) == "table" and type(mat.spells) == "table" and #mat.spells or 0
        if n > 0 then s = s .. string.format(L[" · 用于 %d 个技能"], n) end
        local cnt = type(mat) == "table" and tonumber(mat.count) or 0
        if cnt > 1 then s = s .. string.format(L[" · 每次 %d 个"], cnt) end
        return s
    end
    if rec.kind == "npc" then
        local b = BossNpcTable()[rec.id]
        if b and b.dungeon then return L["地下城"] .. " · " .. b.dungeon end
    end
    local pts = SpawnsOf(rec.id, rec.kind)
    local base
    if #pts > 0 then
        local zn = ZoneName(pts[1].zone) or L["未知区域"]
        if #pts > 1 then
            base = zn .. string.format(L[" · %d 处刷新"], #pts)
        else
            base = zn
        end
    else
        base = L["没有收录刷新位置"]
    end
    if type(rec.tag) == "string" and rec.tag ~= "" then
        return rec.tag .. " · " .. base
    end
    return base
end

local function RowChip(rec)
    if rec.mat then return L["材料"], INK_KIND end
    if rec.kind == "zone" then
        local zk = MRX.ZoneDecode(rec.id)
        if zk == "inst" then return L["副本"], INK_KIND end
        return L["地图"], INK_KIND
    end
    if rec.kind == "item" then
        local qs = DBItemQuests(rec.id)
        if qs and #qs > 0 then
            local st = StatusOf(qs[1].id)
            local nm = NameOf(qs[1].id, "quest") or string.format(L["任务 #%d"], qs[1].id)
            if st == "done" then return L["已完成"], INK_DONE end
            if st == "act" then return L["进行中"], INK_ACT end
            return nm, INK_NEUTRAL
        end
        local text, ink = ItemKindText(rec.id)
        if text then return text, ink or INK_KIND end
        return KindText(rec.kind), INK_KIND
    end
    if rec.kind ~= "quest" then return KindText(rec.kind), INK_KIND end
    local st = StatusOf(rec.id)
    if st == "done" then return L["已完成"], INK_DONE end
    if st == "act" then return L["进行中"], INK_ACT end
    return nil
end

local QUEST_TAG = {
    [1] = { L["组队"], { 0.16, 0.52, 0.26 } },
    [21] = { L["职业"], { 0.64, 0.61, 0.55 } },
    [41] = { "PvP", { 0.78, 0.14, 0.12 } },
    [62] = { L["团队"], { 0.42, 0.26, 0.60 } },
    [81] = { L["地下城"], { 0.20, 0.45, 0.55 } },
    [82] = { L["世界事件"], { 0.20, 0.50, 0.62 } },
    [83] = { L["传奇"], { 0.85, 0.42, 0.10 } },
    [84] = { L["护送"], { 0.45, 0.35, 0.62 } },
    [85] = { L["英雄"], { 0.78, 0.60, 0.10 } },
    [88] = { L["团队"], { 0.42, 0.26, 0.60 } },
    [89] = { L["团队"], { 0.42, 0.26, 0.60 } },
    [98] = { L["场景"], { 0.30, 0.42, 0.55 } },
}

local TAG_CACHE = {}

local function QuestTagOf(qid)
    local hit = TAG_CACHE[qid]
    if hit ~= nil then
        if hit == false then return nil end
        return hit[1], hit[2], hit[3]
    end
    local tag
    local DB = QDB()
    if DB and type(DB.GetQuestTagInfo) == "function" then
        local ok, v = pcall(DB.GetQuestTagInfo, qid)
        if ok then
            if type(v) == "table" then
                tag = tonumber(v.tagID) or tonumber(v[1])
            else
                tag = tonumber(v)
            end
        end
    end
    if not tag then
        local cq = _G.C_QuestLog
        if type(cq) == "table" and type(cq.GetQuestTagInfo) == "function" then
            local ok, v = pcall(cq.GetQuestTagInfo, qid)
            if ok and type(v) == "table" then tag = tonumber(v.tagID) end
        end
    end
    if not tag or tag == 0 then
        local x = ns.QuestExtra and ns.QuestExtra[qid]
        if type(x) == "table" and type(x[5]) == "number" and x[5] > 0 then tag = x[5] end
    end
    local style = tag and QUEST_TAG[tag] or nil
    if not style then
        TAG_CACHE[qid] = false
        return nil
    end
    TAG_CACHE[qid] = { style[1], style[2], tag }
    return style[1], style[2], tag
end

local ROW_TAG_SHOW = { [81] = true, [84] = true, [82] = true }

local function RowTagChip(rec)
    if rec.kind ~= "quest" then return nil end
    local text, ink, tag = QuestTagOf(rec.id)
    if not text or not ROW_TAG_SHOW[tag] then return nil end
    return text, ink
end

-- 标题占第一行，说明和标签共用第二行。物品关联的任务名可能比整个结果行还长。
function QS.FitResultLabels(r, native)
    r.__dfFit = native
    local room = math.max(1,r:GetWidth()-20)
    local right = 10
    for i = 1, 3 do
        local c = i == 1 and r.chip or i == 2 and r.tchip or r.schip
        if c:IsShown() then
            local w = c.__dfChipWidth or c:GetWidth()
            if native then
                c.__dfChipWidth = w
                w = math.min(w, math.max(24, math.floor(room*0.48)))
                c.t:SetWidth(w-8)
            else
                c.__dfChipWidth = nil
                c.t:SetWidth(0)
            end
            c:SetWidth(w)
            c:ClearAllPoints()
            c:SetPoint("RIGHT",r,"RIGHT",-right,(c.__dy or 1) - (native and 10 or 0))
            right = right + w + 5
        end
    end
    if native then
        ns.ForeverSkin.FitLabel(r.name,room,14,12)
        r.sub:SetWidth(math.max(1,room-right+8))
    else
        local path, size, flags = r.name:GetFont()
        if size ~= 14 then r.name:SetFont(path,14,flags or "") end
        r.name:SetWidth(r.__dfTitleWidth)
        r.sub:SetWidth(r.__dfTitleWidth)
    end
end

function QS.HideRowTip(r)
    if not r.__dfTip then return end
    r.__dfTip = nil
    local tip = _G.GameTooltip
    if tip and tip:GetOwner() == r then tip:Hide() end
end

local function RowPaint(r, rec, selected)
    if r.__dfTip and (not r.rec or r.rec.id ~= rec.id or r.rec.kind ~= rec.kind) then QS.HideRowTip(r) end
    if r.__dfFit and not ns.ForeverSkin.IsActive() then QS.FitResultLabels(r,false) end
    if r.chip.__dfChipWidth then r.chip.t:SetWidth(0); r.chip.__dfChipWidth = nil end
    if r.tchip.__dfChipWidth then r.tchip.t:SetWidth(0); r.tchip.__dfChipWidth = nil end
    if r.schip.__dfChipWidth then r.schip.t:SetWidth(0); r.schip.__dfChipWidth = nil end
    r.rec = rec
    r.name:SetText(NameOf(rec.id, rec.kind) or string.format(L["条目 #%d"], rec.id))
    r.sub:SetText(RowSub(rec))
    local chipText, ink = RowChip(rec)
    local tagText, tagInk = RowTagChip(rec)
    local srcText, srcInk
    if rec.kind == "item" then
        srcText, srcInk = ItemSourceText(rec.id)
    elseif rec.kind == "npc" and BossNpcTable()[rec.id] then
        srcText, srcInk = L["地下城"], SRC_INK.dungeon
    end
    local rw = r:GetWidth() or (LIST_W - 2 * PAD - 10)
    local tw = rw - 20
    local right = 10
    if chipText then
        if hui and hui.PaintSolidChip then
            pcall(hui.PaintSolidChip, r.chip, chipText, ink)
        end
        r.chip:ClearAllPoints()
        r.chip:SetPoint("RIGHT", r, "RIGHT", -right, r.chip.__dy or 1)
        r.chip:Show()
        local cw = r.chip:GetWidth() or 40
        tw = tw - cw - 6
        right = right + cw + 5
    else
        r.chip:Hide()
    end
    if tagText then
        if hui and hui.PaintSolidChip then
            pcall(hui.PaintSolidChip, r.tchip, tagText, tagInk)
        end
        r.tchip:ClearAllPoints()
        r.tchip:SetPoint("RIGHT", r, "RIGHT", -right, r.tchip.__dy or 1)
        r.tchip:Show()
        local cw2 = r.tchip:GetWidth() or 40
        tw = tw - cw2 - 6
    else
        r.tchip:Hide()
    end
    if srcText then
        if hui and hui.PaintSolidChip then
            pcall(hui.PaintSolidChip, r.schip, srcText, srcInk)
        end
        r.schip:ClearAllPoints()
        r.schip:SetPoint("RIGHT", r, "RIGHT", -right, r.schip.__dy or 1)
        r.schip:Show()
        local sw = r.schip:GetWidth() or 40
        tw = tw - sw - 6
    else
        r.schip:Hide()
    end
    if tw < 60 then tw = 60 end
    r.__dfTitleWidth = tw
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        QS.FitResultLabels(r,true)
    else
        r.name:SetWidth(tw)
        r.sub:SetWidth(tw)
    end
    if hui and hui.PaintRowSelect then
        pcall(hui.PaintRowSelect, r, selected and true or false)
    end
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(selected and C_TITLE or C_MAIN)))
end

local function MakeSolidChipOn(parent, lvl, dy)
    if hui and hui.MakeSolidChip and hui.ChipH then
        local c = hui.MakeSolidChip(parent, lvl, hui.ChipH(14))
        c.__dy = dy or 1
        return c
    end
    local c = CreateFrame("Frame", nil, parent)
    c:SetSize(48, 16)
    c.t = c:CreateFontString()
    c.t:SetAllPoints()
    c.__dy = 0
    return c
end

local function MakeRow(parent)
    local r = CreateFrame("Button", nil, parent, "BackdropTemplate")
    r:SetSize(LIST_W - 2 * PAD - 10, ROW_H)
    r:SetFrameLevel((parent:GetFrameLevel() or 1) + 1)
    if hui and hui.BuildRoundedBG and hui.layer then
        local fill, border = hui.BuildRoundedBG(r, 6, hui.layer.L2, "both", true, 1)
        r.__huiCard = { fill = fill, border = border }
        if ns.ForeverSkin then ns.ForeverSkin.Card(r,fill,border) end
    else
        r:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        r:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
    end
    r.name = MakeFS(r, 14, C_MAIN, "LEFT")
    r.name:SetWordWrap(false)
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -6)
    r.name:SetWidth(LIST_W - 2 * PAD - 30 - 76)
    r.sub = MakeFS(r, 12, C_SUB, "LEFT")
    r.sub:SetWordWrap(false)
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -26)
    r.sub:SetWidth(LIST_W - 2 * PAD - 30 - 76)
    local cdy = (hui and hui.ChipDY and hui.ChipDY(14)) or 1
    r.chip = MakeSolidChipOn(r, (r:GetFrameLevel() or 1) + 2, cdy)
    r.chip:SetPoint("RIGHT", r, "RIGHT", -10, cdy)
    r.tchip = MakeSolidChipOn(r, (r:GetFrameLevel() or 1) + 2, cdy)
    r.tchip:SetPoint("RIGHT", r, "RIGHT", -10, cdy)
    r.tchip:Hide()
    r.schip = MakeSolidChipOn(r, (r:GetFrameLevel() or 1) + 2, cdy)
    r.schip:SetPoint("RIGHT", r, "RIGHT", -10, cdy)
    r.schip:Hide()
    r:SetScript("OnClick", function()
        if IsShiftKeyDown() and r.rec then
            if r.rec.kind == "item" and ItemShift(r.rec.id) then return end
            if r.rec.kind == "quest" and QuestToChat(r.rec.id) then return end
        end
        QS.sel = r.rec
        QS.PaintList()
        QS.PaintDetail()
    end)
    r:SetScript("OnEnter", function()
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() and r.name.IsTruncated then
            local detail = r.chip:IsShown() and r.chip.t:IsTruncated()
            if detail or r.name:IsTruncated() or r.sub:IsTruncated() then
                local tip = _G.GameTooltip
                tip:SetOwner(r,"ANCHOR_RIGHT")
                r.__dfTip = true
                tip:SetText(r.name:GetText(),1,0.82,0,1,true)
                if r.sub:IsTruncated() then tip:AddLine(r.sub:GetText(),1,1,1,true) end
                if detail then tip:AddLine(r.chip.t:GetText(),1,1,1,true) end
                tip:Show()
            end
        end
        if not (QS.sel and r.rec and QS.sel.id == r.rec.id) then r.name:SetTextColor(1, 1, 1) end
    end)
    r:SetScript("OnLeave", function()
        QS.HideRowTip(r)
        if not (QS.sel and r.rec and QS.sel.id == r.rec.id) then r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_MAIN))) end
    end)
    if ns.ForeverSkin then
        ns.ForeverSkin.CardMouse(r)
        r:HookScript("OnHide",QS.HideRowTip)
    end
    return r
end

local function HiddenFrom(list, from)
    for i = from, #list do
        list[i]:Hide()
    end
end

function QS.SyncScrollBar()
    local bar = QS.bar
    if not bar then return end
    local viewH = QS.listScroll:GetHeight()
    local contentH = QS.listChild:GetHeight()
    if type(viewH) ~= "number" or type(contentH) ~= "number" or viewH <= 0 then
        bar.track:Hide()
        return
    end
    if contentH <= viewH + 2 then
        bar.track:Hide()
        return
    end
    local trackH = bar.track:GetHeight()
    if type(trackH) ~= "number" or trackH <= 0 then return end
    bar.track:Show()
    local th = math.max(24, trackH * viewH / contentH)
    local v = QS.listScroll:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    local maxV = contentH - viewH
    local frac = 0
    if maxV > 0 then frac = v / maxV end
    if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
    bar.thumb:SetHeight(th)
    bar.thumb:ClearAllPoints()
    bar.thumb:SetPoint("TOP", bar.track, "TOP", 0, -1 - frac * (trackH - th))
end

local function BuildSearchCard(page)
    local card = Card(page, X, -TOP, W, SEARCH_H)
    QS.searchCard = card

    local eb = ns.CreateEditBox(card, W - 16)
    eb:SetSize(W - 16, EB_H)
    eb:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -8)
    if ns.FONT then pcall(eb.SetFont, eb, ns.FONT, 14, "") end
    pcall(eb.SetTextColor, eb,_G.DF_NS.VisualComp.RGB( 0.95, 0.96, 0.98))
    pcall(eb.SetTextInsets, eb, 14, 14, 0, 0)
    if eb.SetJustifyV then pcall(eb.SetJustifyV, eb, "MIDDLE") end
    QS.eb = eb

    local ph = MakeFS(eb, 14, C_SUB, "LEFT")
    ph:SetPoint("LEFT", eb, "LEFT", 16, 0)
    ph:SetText(L["搜索任务、NPC 或物品的名称与编号"])
    QS.ph = ph

    eb:SetScript("OnTextChanged", function(self)
        local t = self:GetText() or ""
        if #t > 0 then ph:Hide() else ph:Show() end
    end)
    eb:SetScript("OnEnterPressed", function(self)
        QS.Commit(self:GetText() or "")
        self:ClearFocus()
    end)
    eb:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
        QS.Commit("")
    end)

    QS.tab = TabRow(card, 8, -52, {
        { key = "quest", text = L["任务"] },
        { key = "npc", text = L["NPC"] },
        { key = "item", text = L["物品"] },
        { key = "zone", text = L["区域"] },
    }, function(key)
        QS.kind = key
        QS.tab.paint(key)
        QS.sel = nil
        if key == "zone" and #(QS.text or "") == 0 then QS.ZoneHomeRefresh() end
        QS.PaintList()
        QS.PaintDetail()
        if QS.listScroll then
            QS.listScroll:SetVerticalScroll(0)
            QS.SyncScrollBar()
        end
    end)

    QS.tabNote = MakeFS(card, 12, C_SUB, "LEFT")
    QS.tabNote:SetPoint("LEFT", QS.tab.host, "RIGHT", 12, 0)
    QS.tabNote:SetText(L["任务数据含本地补录与客户端"])
end

local function BuildListCard(page)
    local card = Card(page, X, -BODY_TOP, LIST_W, BODY_H)
    QS.listCard = card
    QS.listHead = MakeFS(card, 14, C_SUB, "LEFT")
    QS.listHead:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -6)
    QS.listHead:SetText(L["搜索"])

    local scroll = CreateFrame("ScrollFrame", nil, card)
    scroll:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -(PAD + 14))
    scroll:SetSize(LIST_W - 2 * PAD - 10, BODY_H - (PAD + 14) - PAD)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        MRX.ScrollBy(self, delta)
    end)
    QS.listScroll = scroll
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(scroll:GetWidth(), 1)
    scroll:SetScrollChild(child)
    QS.listChild = child

    local bar = CreateFrame("Frame", nil, card)
    bar:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -(PAD + 14))
    bar:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, PAD)
    bar:SetWidth(7)
    bar:SetFrameLevel((scroll:GetFrameLevel() or 1) + 10)
    local track = CreateFrame("Frame", nil, bar)
    track:SetAllPoints()
    if hui and hui.BuildRoundedBG and hui.layer then
        pcall(hui.BuildRoundedBG, track, 3, hui.layer.L2, "both", true, 1)
    else
        track:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        track:SetBackdropColor(0, 0, 0, 0.25)
    end
    local thumb = CreateFrame("Frame", nil, bar)
    thumb:SetWidth(5)
    thumb:SetHeight(24)
    if hui and hui.BuildRoundedBG and hui.layer then
        pcall(hui.BuildRoundedBG, thumb, 2, hui.layer.L4, "both", true, 1)
    else
        thumb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        thumb:SetBackdropColor(1, 1, 1, 0.3)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    bar.track, bar.thumb = track, thumb
    QS.bar = bar
    track:Hide()

    scroll:SetScript("OnVerticalScroll", function() QS.SyncScrollBar() end)
    thumb:EnableMouse(true)
    thumb:SetScript("OnMouseDown", function(self)
        local _, cy = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale() or 1
        self.__y0 = cy / scale
        local s0 = QS.listScroll:GetVerticalScroll() or 0
        if type(s0) ~= "number" then s0 = 0 end
        self.__s0 = s0
        self:SetScript("OnUpdate", function(f)
            local _, y = GetCursorPosition()
            y = y / scale
            local trackH = bar.track:GetHeight() or 1
            local th = f:GetHeight() or 24
            local span = trackH - th
            if span <= 0 then return end
            local contentH = QS.listChild:GetHeight() or 1
            local viewH = QS.listScroll:GetHeight() or 1
            local maxV = contentH - viewH
            if maxV <= 0 then return end
            local d = (f.__y0 - y) / span * maxV
            local v = f.__s0 + d
            if v < 0 then v = 0 elseif v > maxV then v = maxV end
            QS.listScroll:SetVerticalScroll(v)
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
end

local function LayoutChips()
    local x = 0
    for i = 1, #DET.chips do
        local c = DET.chips[i]
        if c:IsShown() then
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD + x, -58)
            local w = c:GetWidth() or 0
            if type(w) ~= "number" or w <= 0 then w = 40 end
            x = x + w + 6
        end
    end
end

local R = { y = -86, hi = 0, bi = 0, ri = 0, ci = 0, dv = 0 }
local HEX_DIM = (_G.DF_NS.VisualComp.Code("9a9a9a"))
local HEX_GOLD = (_G.DF_NS.VisualComp.Code("ffd100"))
local HEX_GREY = (_G.DF_NS.VisualComp.Code("8c8c8c"))
_G.DF_NS.VisualComp.OnRefresh(function()
    HEX_DIM = _G.DF_NS.VisualComp.Text(HEX_DIM)
    HEX_GOLD = _G.DF_NS.VisualComp.Text(HEX_GOLD)
    HEX_GREY = _G.DF_NS.VisualComp.Text(HEX_GREY)
end)

local function IdList(v)
    local out = {}
    if type(v) == "table" then
        for _, x in pairs(v) do
            local n = tonumber(x)
            if n and n > 0 then out[#out + 1] = n end
        end
        table.sort(out)
    end
    return out
end

local function QuestNameOf(qid)
    local nm = NameOf(qid, "quest")
    if type(nm) ~= "string" or nm == "" then return string.format(L["条目 #%d"], qid) end
    return nm
end

QuestToChat = function(qid)
    if type(qid) ~= "number" then return false end
    local lv = tonumber(FieldOf(qid, "quest", "level")) or 0
    local link = string.format((_G.DF_NS.VisualComp.Code("ffff00") .. "|Hquest:%d:%d|h[%s]|h|r"), qid, lv, QuestNameOf(qid))
    return InsertChatLink(link)
end

local function QuestIdList(id, kind, key)
    local out = {}
    local v = FieldOf(id, kind, key)
    if type(v) ~= "table" then return out end
    for _, x in pairs(v) do
        local qid = tonumber(x)
        if qid and qid > 0 then out[#out + 1] = qid end
    end
    table.sort(out)
    return out
end

local function QLIB()
    local ql = _G.QuestieLoader
    local m = type(ql) == "table" and ql._modules
    local lib = type(m) == "table" and m.QuestieLib
    if type(lib) == "table" then return lib end
    return nil
end

local function RaceStr(mask)
    local n = tonumber(mask) or 0
    if n == 0 then return nil end
    local DBr = QDB()
    if DBr and type(DBr.RacesOf) == "function" then
        local okr, vr = pcall(DBr.RacesOf, n)
        if okr and type(vr) == "string" and vr ~= "" then return vr end
    end
    local lib = QLIB()
    if lib and type(lib.GetRaceString) == "function" then
        local ok, v = pcall(lib.GetRaceString, lib, n)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return nil
end

local function ClassStr(mask)
    local n = tonumber(mask) or 0
    if n == 0 then return nil end
    local DBc = QDB()
    if DBc and type(DBc.ClassesOf) == "function" then
        local okc, vc = pcall(DBc.ClassesOf, n)
        if okc and type(vc) == "string" and vc ~= "" then return vc end
    end
    local lib = QLIB()
    if lib and type(lib.GetClassString) == "function" then
        local ok, v = pcall(lib.GetClassString, lib, n)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return nil
end

local function DiffText(qLevel, need)
    local ql = tonumber(qLevel) or 0
    local minLv = tonumber(need) or 0
    if ql <= 0 then ql = minLv end
    if ql <= 0 then return "" end
    if minLv <= 0 then minLv = 1 end
    local gray
    if ql <= 4 then
        gray = ql + 5
    elseif ql <= 13 then
        gray = ql + 6
    elseif ql <= 22 then
        gray = ql + 7
    elseif ql <= 31 then
        gray = ql + 8
    elseif ql <= 40 then
        gray = ql + 9
    elseif ql <= 49 then
        gray = ql + 10
    elseif ql <= 58 then
        gray = ql + 11
    else
        gray = ql + 12
    end
    local red = minLv
    local orange = ql - 4
    local yellow = ql - 2
    local green = ql + 3
    if yellow < minLv then yellow = minLv end
    if orange < minLv then orange = minLv end
    if orange == yellow then orange = nil end
    if orange == nil or red == orange then red = nil end
    if green < minLv then green = minLv end
    if gray < minLv then gray = minLv end
    local parts = {}
    if red then parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("FF1A1A")) .. red .. "|r" end
    if orange then parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("FF8040")) .. orange .. "|r" end
    parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("FFFF00")) .. yellow .. "|r"
    if green then parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("40C040")) .. green .. "|r" end
    if gray then parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("C0C0C0")) .. gray .. "|r" end
    return table.concat(parts, "  ")
end

local function InkHex(c)
    if DG and type(DG.Hex) == "function" and type(c) == "table" then
        local ok, v = pcall(DG.Hex, c)
        if ok and type(v) == "string" then return v end
    end
    return HEX_GOLD
end

local ItemTip

local TB = { FS = 13, ROW_H = 22, COL = 10, HDR_H = 18, BTN_W = 56, BTN_GAP = 8, ID_W = 44 }

local function NpcRow(i)
    local r = DET.npcRows[i]
    if r then return r end
    r = CreateFrame("Button", nil, DET.child)
    r:SetSize(DETAIL_W - 2 * PAD, 26)
    r:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(18, 18)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if hui and hui.RoundIcon then hui.RoundIcon(r.icon) end
    r.icon:Hide()
    r.name = MakeFS(r, 14, C_MAIN, "LEFT")
    r.name:SetWordWrap(false)
    r.name:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.name:SetWidth(210)
    r.pos = MakeFS(r, 12, C_SUB, "LEFT")
    r.pos:SetWordWrap(false)
    r.pos:SetPoint("LEFT", r.name, "RIGHT", 10, 0)
    r.price = MakeFS(r, 12, C_MAIN, "RIGHT")
    r.price:SetWordWrap(false)
    r.price:Hide()
    r.c3 = MakeFS(r, TB.FS, C_SUB, "LEFT")
    r.c3:SetWordWrap(false)
    r.c3:Hide()
    r.c4 = MakeFS(r, TB.FS, C_SUB, "LEFT")
    r.c4:SetWordWrap(false)
    r.c4:Hide()
    r.c5 = MakeFS(r, TB.FS, C_SUB, "LEFT")
    r.c5:SetWordWrap(false)
    r.c5:Hide()
    r.btn = NewButton(r, L["地图"], 56, 24, 14)
    r.btn:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    if r.btn.SetPushedTextOffset then r.btn:SetPushedTextOffset(0, 0) end
    r.btn:SetScript("OnClick", function()
        if r.zoneId and r.x then MapJump(r.linkId, r.linkKind, r.zoneId, r.x, r.y) end
    end)
    if SetTip then SetTip(r.btn, L["在世界地图标记该位置"]) end
    r:SetScript("OnClick", function()
        if IsShiftKeyDown() and r.linkId then
            if r.linkKind == "item" and ItemShift(r.linkId) then return end
            if r.linkKind == "quest" and QuestToChat(r.linkId) then return end
        end
        if r.onClick then
            r.onClick()
            return
        end
        if r.linkId and r.linkKind then QS.GoTo(r.linkId, r.linkKind) end
    end)
    r:SetScript("OnEnter", function(self)
        if (r.linkId or r.onClick) and r.ink and r.hoverOK ~= false then r.name:SetTextColor(1, 1, 1) end
        if r.tipItem and ItemTip then ItemTip(self, r.tipItem) end
        if r.tipTxt then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            _G.DF_NS.VisualComp.AddLine(GameTooltip, r.tipTxt, 0.9, 0.9, 0.9, true)
            GameTooltip:Show()
            r.__dfTip = ns.ForeverSkin and ns.ForeverSkin.IsActive()
        elseif ns.ForeverSkin and ns.ForeverSkin.IsActive() and not r.tipItem then
            TB.ShowClippedRow(r)
        end
    end)
    r:SetScript("OnLeave", function()
        if r.ink then r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.ink))) end
        if r.tipItem then GameTooltip:Hide() end
        QS.HideRowTip(r)
    end)
    if ns.ForeverSkin then r:HookScript("OnHide",QS.HideRowTip) end
    DET.npcRows[i] = r
    return r
end

local CARD_H = 38
local CARD_GAP = 6

local function CardOf(i)
    local r = DET.cards[i]
    if r then return r end
    r = CreateFrame("Button", nil, DET.child, "BackdropTemplate")
    r:SetSize(DETAIL_W - 2 * PAD, CARD_H)
    r:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
    r:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    if hui and type(hui.HuiCardFX) == "function" and hui.HuiCardFX(r, 10, 2) then
        r.__fx = true
    else
        r:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG) or 0.03)
        r:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE) or 0.05)
    end
    r:EnableMouse(true)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, delta)
        MRX.ScrollBy(DET.scroll, delta)
    end)
    r:SetScript("OnEnter", function(self)
        if self.__fx and hui and type(hui.HuiCardState) == "function" then
            hui.HuiCardState(self, "hover")
        else
            self:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG_HOVER) or 0.09)
            self:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE_HOVER) or 0.18)
        end
        if self.ink then self.name:SetTextColor(1, 1, 1) end
    end)
    r:SetScript("OnLeave", function(self)
        if self.__fx and hui and type(hui.HuiCardState) == "function" then
            hui.HuiCardState(self, "norm")
        else
            self:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG) or 0.03)
            self:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE) or 0.05)
        end
        if self.ink then self.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(self.ink))) end
    end)
    r:SetScript("OnClick", function(self)
        if IsShiftKeyDown() and self.qid and QuestToChat(self.qid) then return end
        if self.qid then QS.GoTo(self.qid, "quest", self.__fromItem) end
    end)
    r.name = MakeFS(r, 14, C_MAIN, "LEFT")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -4)
    r.name:SetWordWrap(false)
    r.st = MakeFS(r, 13, C_SUB, "RIGHT")
    r.st:SetPoint("TOPRIGHT", r, "TOPRIGHT", -10, -5)
    r.st:SetJustifyH("RIGHT")
    r.st:SetWordWrap(false)
    r.sub = MakeFS(r, 12, C_SUB, "LEFT")
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -22)
    r.sub:SetWordWrap(false)
    DET.cards[i] = r
    return r
end

local CHIP_GLOW_INK = { 1, 0.72, 0.25 }

local function SetChipGlow(r, on)
    if not (r and hui and type(hui.SkinShadow) == "function") then return end
    local pieces = r.__huiShadow
    if on and not pieces then
        local ok, v = pcall(hui.SkinShadow, r, 8, 0.85)
        if ok and type(v) == "table" then pieces = v end
    end
    if type(pieces) ~= "table" then return end
    for i = 1, #pieces do
        local t = pieces[i]
        if on then
            pcall(t.SetVertexColor, t,_G.DF_NS.VisualComp.RGB( CHIP_GLOW_INK[1], CHIP_GLOW_INK[2], CHIP_GLOW_INK[3]))
            if t.SetAlpha then t:SetAlpha(0.85) end
            t:Show()
        else
            t:Hide()
        end
    end
end

local function QuestCardRow(qid, ind, facPre, isCur)
    R.ci = R.ci + 1
    local r = CardOf(R.ci)
    ind = ind or 0
    local w = DetW() - ind
    r:SetSize(w, CARD_H)
    r.qid = qid
    r.__fromItem = nil
    local st = StatusOf(qid)
    local tag, ink = L["未完成"], C_SUB
    if st == "done" then
        tag, ink = L["已完成"], INK_DONE
    elseif st == "act" then
        tag, ink = L["进行中"], INK_ACT
    end
    r.ink = ink
    if r.__dfQuest then
        local path, size, flags = r.name:GetFont()
        if size ~= 14 then r.name:SetFont(path,14,flags or "") end
        r.name:SetWidth(0)
    end
    r.name:SetText(QuestNameOf(qid) .. HEX_DIM .. " #" .. qid .. "|r")
    local nw = r.name:GetStringWidth()
    if type(nw) ~= "number" or nw <= 0 then nw = 80 end
    if nw > w - 120 then nw = w - 120 end
    r.name:SetWidth(nw + 6)
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(ink)))
    r.st:SetText(tag)
    r.st:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(ink)))

    local sub = ""
    local qr = QuestRec(qid)
    local stN = qr and qr.Starts
    local firstNpc = type(stN) == "table" and IdList(stN.NPC)[1] or nil
    if firstNpc then
        local p = SpawnsOf(firstNpc, "npc")[1]
        if p then
            sub = (ZoneName(p.zone) or "") .. string.format(" %.1f,%.1f", p.x, p.y)
        end
    end
    if sub == "" then sub = ZoneName(FieldOf(qid, "quest", "zoneOrSort")) or QS.ExtraZone(qid) or L["未知区域"] end
    local needLv = tonumber(FieldOf(qid, "quest", "requiredLevel")) or 0
    if needLv <= 0 then
        local x = ns.QuestExtra and ns.QuestExtra[qid]
        if type(x) == "table" and type(x[6]) == "number" then needLv = x[6] end
    end
    if needLv > 0 then sub = sub .. " · " .. string.format(L["%d 级可接"], needLv) end
    r.sub:SetText((facPre or "") .. sub)

    if isCur then
        if type(r.curTag) ~= "table" then
            r.curTag = MakeFS(r, 13, C_GOLD, "RIGHT")
            r.curTag:SetWordWrap(false)
            r.curTag:SetPoint("RIGHT", r.st, "LEFT", -8, 0)
            r.curTag:SetText(L["当前任务"])
        end
        r.curTag:Show()
    elseif type(r.curTag) == "table" then
        r.curTag:Hide()
    end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        local right = r.st:GetStringWidth() + (isCur and r.curTag:GetStringWidth()+8 or 0)
        ns.ForeverSkin.FitLabel(r.name,w-right-28,14,12)
        r.sub:SetWidth(w-20)
        r.__dfQuest = true
    elseif r.__dfQuest then
        r.sub:SetWidth(0)
        r.__dfQuest = nil
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD + ind, R.y)
    SetChipGlow(r, isCur == true)
    r:Show()
    R.y = R.y - CARD_H - CARD_GAP
    return r
end

local REWCHIP = {}

local function RewChipAt(i)
    local r = REWCHIP[i]
    if r then return r end
    r = CreateFrame("Button", nil, DET.child, "BackdropTemplate")
    r:SetSize(160, 44)
    r:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    if hui and type(hui.HuiCardFX) == "function" and hui.HuiCardFX(r, 6, 2) then
        r.__fx = true
    else
        r:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG) or 0.03)
        r:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE) or 0.05)
    end
    r:EnableMouse(true)
    r:EnableMouseWheel(true)
    r:SetScript("OnMouseWheel", function(_, delta)
        MRX.ScrollBy(DET.scroll, delta)
    end)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if hui and hui.RoundIcon then hui.RoundIcon(r.icon) end
    r.icon:SetSize(32, 32)
    r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.name = MakeFS(r, 14, C_MAIN, "LEFT")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -6)
    r.name:SetWordWrap(false)
    r.sub = MakeFS(r, 12, C_SUB, "LEFT")
    r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -26)
    r.sub:SetWordWrap(false)
    r.badge = MakeFS(r, 12, C_SUB, "RIGHT")
    r.badge:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -26)
    r.badge:SetWidth(46)
    r.badge:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if self.__fx and hui and type(hui.HuiCardState) == "function" then
            hui.HuiCardState(self, "hover")
        else
            self:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG_HOVER) or 0.09)
            self:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE_HOVER) or 0.18)
        end
        if self.__iid then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            local link
            if DG and type(DG.ItemLink) == "function" then
                local ok, v = pcall(DG.ItemLink, self.__iid)
                if ok and type(v) == "string" and v ~= "" then link = v end
            end
            local hl = link or ("item:" .. tostring(self.__iid) .. ":0:0:0:0:0:0:0")
            GameTooltip:ClearLines()
            local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, hl)
            if not ok and GameTooltip.SetItemByID then
                pcall(GameTooltip.SetItemByID, GameTooltip, self.__iid)
            end
            GameTooltip:Show()
            if DG and type(DG.RequestItem) == "function" then pcall(DG.RequestItem, self.__iid) end
        end
    end)
    r:SetScript("OnLeave", function(self)
        if self.__fx and hui and type(hui.HuiCardState) == "function" then
            hui.HuiCardState(self, "norm")
        else
            self:SetBackdropColor(1, 1, 1, (DG and DG.LOOT_CARD_BG) or 0.03)
            self:SetBackdropBorderColor(1, 1, 1, (DG and DG.LOOT_CARD_EDGE) or 0.05)
        end
        GameTooltip:Hide()
    end)
    r:SetScript("OnClick", function(self, button)
        if DG and type(DG.ItemShiftClick) == "function" and DG.ItemShiftClick(self, button) then return end
        if button ~= "LeftButton" then return end
        if self.__iid then QS.GoTo(self.__iid, "item") end
    end)
    REWCHIP[i] = r
    return r
end

local function PaintRewChips(rew, top)
    local total = #rew - 1
    local ncol = 2
    local colW = math.floor((DetW() - 8) / ncol)
    local nch = tonumber(rew[1]) or 0
    for i = 1, total do
        local iid = rew[i + 1]
        local r = RewChipAt(i)
        r:SetSize(colW, 44)
        local nw = colW - 46 - 8 - 46 - 4
        r.name:SetWidth(nw)
        r.sub:SetWidth(nw)
        r.__iid = iid
        r.__it = { iid }
        local icon
        if DG and type(DG.ItemIcon) == "function" then
            local ok, v = pcall(DG.ItemIcon, iid)
            if ok and v ~= nil and v ~= "" then icon = v end
        end
        r.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local q = 0
        if DG and type(DG.QualOf) == "function" then
            local ok, v = pcall(DG.QualOf, iid)
            if ok then q = tonumber(v) or 0 end
        end
        if hui and hui.SetIconRing and hui.QColor then
            local ok, qr, qg, qb = pcall(hui.QColor, q)
            if ok and type(qr) == "number" then
                pcall(hui.SetIconRing, r.icon, { qr, qg, qb })
            end
        end
        local inm, iok = string.format(L["条目 #%d"], iid), false
        if DG and type(DG.ItemName) == "function" then
            local ok, v, okv = pcall(DG.ItemName, iid)
            if ok and type(v) == "string" then inm, iok = v, okv and true or false end
        end
        r.__hl = (iid == QS.fromItem)
        r.name:SetText(inm)
        -- 可选/固定只占第二行，第一行的物品名可用完整宽度。
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
            ns.ForeverSkin.FitLabel(r.name,colW-54,14,12)
            r.__dfReward = true
        elseif r.__dfReward then
            local path, size, flags = r.name:GetFont()
            if size ~= 14 then r.name:SetFont(path,14,flags or "") end
            r.__dfReward = nil
        end
        local meta = ""
        if DG and type(DG.ItemMeta) == "function" then
            local ok, v = pcall(DG.ItemMeta, iid)
            if ok and type(v) == "string" then meta = v end
        end
        r.sub:SetText(meta)
        if iok then
            local qr, qg, qb = 1, 1, 1
            if DG and type(DG.QColor) == "function" then
                local ok, a, b, c = pcall(DG.QColor, q)
                if ok and type(a) == "number" then qr, qg, qb = a, b, c end
            end
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
        else
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        end
        if i <= nch then
            r.badge:SetText(L["可选"])
            r.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        else
            r.badge:SetText(L["固定"])
            r.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_SUB)))
        end
        r.badge:Show()
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", DET.child, "TOPLEFT",
            PAD + (i - 1) % ncol * (colW + 8),
            top - math.floor((i - 1) / ncol) * 52)
        if r.__fx and hui and type(hui.HuiCardState) == "function" then
            hui.HuiCardState(r, "norm")
        end
        SetChipGlow(r, r.__hl)
        r:Show()
    end
    if DG and type(DG.RequestItem) == "function" then
        for i = 1, total do
            local iid = rew[i + 1]
            local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
            local has = false
            if type(gi) == "function" then
                local ok, nm = pcall(gi, iid)
                has = ok and type(nm) == "string" and nm ~= ""
            end
            pcall(DG.RequestItem, iid, not has)
        end
    end
    return math.ceil(total / ncol) * 52 + 2
end

local QREC_MEMO = {}

local function QuestRecM(id)
    local hit = QREC_MEMO[id]
    if hit ~= nil then return hit or nil end
    local r = QuestRec(id)
    QREC_MEMO[id] = r or false
    return r
end

local function DirectPre(qid)
    local qr = QuestRecM(qid)
    if not qr then return nil end
    local one = IdList(qr.preQuestSingle)
    local all = IdList(qr.preQuestGroup)
    if #one + #all == 0 then return nil end
    local out, seen = {}, {}
    for i = 1, #one do
        out[#out + 1] = one[i]
        seen[one[i]] = true
    end
    for i = 1, #all do
        if not seen[all[i]] then
            seen[all[i]] = true
            out[#out + 1] = all[i]
        end
    end
    return out
end

local CHAIN_CAP = 30

local function CollectPre(qid)
    local nodes, seen = {}, { [qid] = true }
    local function walk(id, depth)
        if depth > 30 or #nodes >= CHAIN_CAP then return end
        local pre = DirectPre(id)
        if pre then
            for i = 1, #pre do
                local p = pre[i]
                if type(p) == "number" and not seen[p] then
                    seen[p] = true
                    walk(p, depth + 1)
                    if #nodes >= CHAIN_CAP then return end
                    nodes[#nodes + 1] = p
                end
            end
        end
    end
    walk(qid, 0)
    return nodes
end

local function CollectNext(qid)
    local out, seen = {}, { [qid] = true }
    local qr = QuestRecM(qid)
    if not qr then return out end
    local queue = {}
    local function enq(id)
        id = tonumber(id)
        if id and id > 0 and not seen[id] and #out < CHAIN_CAP then
            seen[id] = true
            queue[#queue + 1] = id
        end
    end
    local n0 = tonumber(qr.nextQuestInChain)
    if n0 and n0 > 0 then enq(n0) end
    local k0 = IdList(qr.childQuests)
    for i = 1, #k0 do enq(k0[i]) end
    local idx = 1
    while idx <= #queue and #out < CHAIN_CAP do
        local id = queue[idx]
        idx = idx + 1
        out[#out + 1] = id
        local r = QuestRecM(id)
        if r then
            local n = tonumber(r.nextQuestInChain)
            if n and n > 0 then enq(n) end
            local ks = IdList(r.childQuests)
            for i = 1, #ks do enq(ks[i]) end
        end
    end
    return out
end

local REV_MEMO = nil

local function RewardQuestsOf(iid)
    if REV_MEMO == nil then
        REV_MEMO = {}
        local RW = ns.QuestRewards
        if type(RW) == "table" then
            for qid, t in pairs(RW) do
                if type(t) == "table" then
                    for i = 2, #t do
                        local it = tonumber(t[i])
                        if it and it > 0 then
                            local list = REV_MEMO[it]
                            if not list then
                                list = {}
                                REV_MEMO[it] = list
                            end
                            if list[#list] ~= qid then list[#list + 1] = qid end
                        end
                    end
                end
            end
        end
    end
    return REV_MEMO[iid]
end

local function ScheduleRewardsRepaint(id, rew)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    local function missing()
        for i = 2, #rew do
            local ok, nm = false, nil
            if type(gi) == "function" then ok, nm = pcall(gi, rew[i]) end
            if not (ok and type(nm) == "string" and nm ~= "") then return true end
        end
        return false
    end
    if not missing() then return end
    DET.rewWait = (DET.rewWait or 0) + 1
    local n = DET.rewWait
    local function check(tries)
        if n ~= DET.rewWait then return end
        local s = QS.sel
        if not (s and s.kind == "quest" and s.id == id) then return end
        if not missing() then QS.PaintDetail() return end
        if tries > 0 then C_Timer.After(0.4, function() check(tries - 1) end) end
    end
    C_Timer.After(0.4, function() check(12) end)
end

-- 表头和章节共用文字池，表头固定一行，章节恢复左对齐和换行。
function TB.FitHead(h,native)
    if native then
        if h.__dfWrap == nil then h.__dfWrap = h:CanWordWrap() end
        h:SetWordWrap(not h.__dfColumn)
        if not h.__dfColumn then
            h.__dfAlign = h.__dfAlign or h:GetJustifyH()
            h:SetJustifyH("LEFT")
        end
    else
        if h.__dfWrap ~= nil then h:SetWordWrap(h.__dfWrap); h.__dfWrap = nil end
        if h.__dfAlign then h:SetJustifyH(h.__dfAlign); h.__dfAlign = nil end
    end
end

local function Head(title, onClick)
    R.hi = R.hi + 1
    if R.hi + R.bi + R.ri > 1 then R.y = R.y - 6 end
    local h = DET.heads[R.hi]
    if not h then
        h = MakeFS(DET.child, 14, C_GOLD, "LEFT")
        h:SetWidth(DETAIL_W - 2 * PAD - 8)
        DET.heads[R.hi] = h
    end
    h:ClearAllPoints()
    h:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    h.__dfColumn = nil
    if ns.ForeverSkin then TB.FitHead(h,ns.ForeverSkin.IsActive()) end
    h:SetWidth(DetW() - 8)
    h:SetText(title)
    h:SetScript("OnEnter", nil)
    h:SetScript("OnLeave", nil)
    if onClick then
        h:EnableMouse(true)
        h:SetScript("OnMouseUp", onClick)
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
    else
        h:EnableMouse(false)
        h:SetScript("OnMouseUp", nil)
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
    end
    h:Show()
    local hStep = 20
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then hStep = math.max(hStep,h:GetStringHeight()+6) end
    R.y = R.y - hStep
    return h
end

local function Divider()
    R.dv = R.dv + 1
    local d = DET.dividers[R.dv]
    if not d then
        d = DET.child:CreateTexture(nil, "ARTWORK")
        d:SetColorTexture(1, 1, 1, 0.12)
        d:SetHeight(1)
        DET.dividers[R.dv] = d
    end
    d:ClearAllPoints()
    d:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    d:SetWidth(DetW() - 8)
    d:Show()
    R.y = R.y - 12
    return d
end

local function Body(txt, ink, gap)
    R.bi = R.bi + 1
    local b = DET.bodies[R.bi]
    if not b then
        b = MakeFS(DET.child, 14, C_MAIN, "LEFT")
        b:SetWidth(DETAIL_W - 2 * PAD - 8)
        b:SetWordWrap(true)
        b:SetJustifyH("LEFT")
        DET.bodies[R.bi] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    b:SetWidth(DetW() - 8)
    b:SetText(txt)
    b:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(ink or C_MAIN)))
    b:Show()
    local h = b:GetStringHeight()
    if type(h) ~= "number" or h < 14 then h = 20 end
    R.y = R.y - h - (gap or 8)
end

local function Line(o)
    R.ri = R.ri + 1
    local r = NpcRow(R.ri)
    TB.ResetZoneRow(r)
    local ind = o.indent or 0
    local right = o.map and 66 or 0
    r.linkId, r.linkKind = o.id, o.kind
    r.onClick = o.onClick
    r.tipItem = o.tipItem
    r.hoverOK = o.plain ~= false
    r.zoneId, r.x, r.y = o.zone, o.x, o.y
    local rw = DetW()
    r:SetSize(rw, 26)
    r.c3:Hide()
    r.c4:Hide()
    r.c5:Hide()
    if r.bclss then
        for ci = 1, #r.bclss do r.bclss[ci]:Hide() end
    end
    if r.bprof then r.bprof:Hide() end
    if r.bside then r.bside:Hide() end
    if r.ib then
        for bi = 1, #r.ib do r.ib[bi]:Hide() end
    end
    r.tipTxt = nil
    local left = ind
    if o.icon then
        r.icon:SetTexture(o.icon)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", r, "LEFT", ind, 0)
        r.icon:Show()
        left = ind + 18 + 6
    else
        r.icon:Hide()
    end
    local priceW = 0
    if o.price then
        r.price:SetText(o.price)
        r.price:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(o.priceInk or C_MAIN)))
        r.price:ClearAllPoints()
        r.price:SetPoint("RIGHT", r, "RIGHT", -2, 0)
        r.price:Show()
        local pw = r.price:GetStringWidth()
        if type(pw) ~= "number" or pw <= 0 then pw = 60 end
        priceW = pw + 12
    else
        r.price:Hide()
    end
    local avail = rw - left - right - 6 - priceW
    r.name:ClearAllPoints()
    r.name:SetPoint("LEFT", r, "LEFT", left, 0)
    r.name:SetText(o.text or "")
    local nw = r.name:GetStringWidth()
    if type(nw) ~= "number" or nw <= 0 then nw = 60 end
    local reserve = (o.sub and o.sub ~= "") and 90 or 0
    if nw > avail - reserve then nw = math.max(60, avail - reserve) end
    r.name:SetWidth(nw + 4)
    r.ink = o.ink or C_MAIN
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.ink)))
    r.pos:ClearAllPoints()
    r.pos:SetPoint("LEFT", r, "LEFT", left + math.floor(nw) + 8, 0)
    r.pos:SetText(o.sub or "")
    r.pos:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(o.subInk or C_SUB)))
    r.pos:SetWidth(math.max(10, avail - nw - 8))
    if o.map then r.btn:Show() else r.btn:Hide() end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    r:Show()
    R.y = R.y - 26
end

DET.DispProbe = function()
    local p = DET.dispProbe
    if p then return p end
    p = CreateFrame("PlayerModel", nil, UIParent)
    p:SetSize(1, 1)
    p:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 3, -3)
    p:SetAlpha(0.01)
    p:EnableMouse(false)
    p:EnableMouseWheel(false)
    p:Show()
    DET.dispProbe = p
    return p
end

DET.NpcDispReady = function(pid)
    if not (C_Timer and type(C_Timer.After) == "function") then return end
    C_Timer.After(0, function()
        if not (QS.page and QS.page:IsShown()) then return end
        if QS.sel and QS.sel.kind == "quest" and QS.PaintDetail then QS.PaintDetail() end
    end)
end

DET.NpcDispResolve = function(pid)
    local cache = DET.npcDisp
    if cache[pid] ~= nil then return end
    if DET.npcDispWait[pid] then return end
    local p = DET.DispProbe()
    if not p then return end
    DET.npcDispWait[pid] = true
    local tries = 0
    local function reapply()
        if p.ClearModel then pcall(p.ClearModel, p) end
        pcall(p.SetCreature, p, pid)
        pcall(p.SetPortraitZoom, p, 1)
    end
    local function finish(missing)
        DET.npcDispWait[pid] = nil
        if missing then
            cache[pid] = false
        else
            DET.NpcDispReady(pid)
        end
    end
    local function step()
        if not p:IsShown() then
            DET.npcDispWait[pid] = nil
            return
        end
        local loaded = false
        if type(p.GetModelFileID) == "function" then
            local okf, fid = pcall(p.GetModelFileID, p)
            loaded = okf and type(fid) == "number" and fid ~= 0
        else
            loaded = tries >= 3
        end
        if loaded then
            local okd, disp = pcall(p.GetDisplayInfo, p)
            if okd and type(disp) == "number" and disp > 0 then
                cache[pid] = disp
                finish(false)
                return
            end
        end
        tries = tries + 1
        if tries > 40 then
            finish(true)
            return
        end
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0.12, function()
                if not p:IsShown() then
                    DET.npcDispWait[pid] = nil
                    return
                end
                reapply()
                step()
            end)
        else
            DET.npcDispWait[pid] = nil
        end
    end
    reapply()
    step()
end

DET.EntRow = function(i)
    local r = DET.entRows[i]
    if r then return r end
    r = CreateFrame("Button", nil, DET.child)
    r:SetSize(DETAIL_W - 2 * PAD, DET.entH)
    r:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
    r.pic = CreateFrame("Frame", nil, r)
    r.pic:SetSize(DET.entPic, DET.entPic)
    r.pic:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -(DET.entH - DET.entPic) / 2)
    r.icon = r.pic:CreateTexture(nil, "ARTWORK")
    r.icon:SetAllPoints()
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.icon:SetTexture(DET.entUnk)
    if hui and hui.RoundIcon then hui.RoundIcon(r.icon) end
    r.name = MakeFS(r, 14, C_MAIN, "LEFT")
    r.name:SetWordWrap(false)
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", DET.entX, -10)
    r.hint = CreateFrame("Button", nil, r)
    r.hint:SetSize(360, 16)
    r.hint.t = MakeFS(r.hint, 12, C_SUB, "LEFT")
    r.hint.t:SetWordWrap(false)
    r.hint.t:SetPoint("LEFT", r.hint, "LEFT", 0, 0)
    r.hint.t:SetWidth(340)
    r.hint:SetScript("OnClick", function()
        local sps = r.hint.specs
        if not sps or #sps == 0 then return end
        local open = false
        for k = 1, #sps do
            if ALSO_OPEN[sps[k].tag] == true then open = true end
        end
        for k = 1, #sps do ALSO_OPEN[sps[k].tag] = not open end
        QS.PaintDetail()
    end)
    r.hint:SetScript("OnEnter", function()
        r.hint.t:SetTextColor(1, 1, 1)
    end)
    r.hint:SetScript("OnLeave", function()
        r.hint.t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_SUB)))
    end)
    r.btn = NewButton(r, L["地图"], 56, 24, 14)
    r.btn:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    if r.btn.SetPushedTextOffset then r.btn:SetPushedTextOffset(0, 0) end
    r.btn:SetScript("OnClick", function()
        if r.zoneId and r.x then MapJump(r.linkId, r.linkKind, r.zoneId, r.x, r.y) end
    end)
    if SetTip then SetTip(r.btn, L["在世界地图标记该位置"]) end
    r:SetScript("OnClick", function()
        if IsShiftKeyDown() and r.linkKind == "item" and r.linkId and ItemShift(r.linkId) then return end
        if r.linkId and r.linkKind then QS.GoTo(r.linkId, r.linkKind) end
    end)
    r:SetScript("OnEnter", function(self)
        if r.linkId then r.name:SetTextColor(1, 1, 1) end
        if r.linkKind == "item" and r.linkId and ItemTip then ItemTip(self, r.linkId) end
    end)
    r:SetScript("OnLeave", function()
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.ink or C_MAIN)))
        if r.linkKind == "item" then GameTooltip:Hide() end
    end)
    DET.entRows[i] = r
    return r
end

DET.EntityRow = function(pid, pk, role, specs)
    R.ei = (R.ei or 0) + 1
    local r = DET.EntRow(R.ei)
    local hasHint = specs and #specs > 0
    local rowH = DET.entH
    r:SetSize(DetW(), rowH)
    local nm = NameOf(pid, pk) or string.format(L["条目 #%d"], pid)
    local pts = SpawnsOf(pid, pk)
    local p = pts[1]
    local tail
    if p then
        tail = HEX_DIM .. " #" .. pid .. " · " .. (ZoneName(p.zone) or "")
            .. string.format(" %.1f,%.1f", p.x, p.y) .. "|r"
    else
        tail = HEX_DIM .. " #" .. pid .. "|r"
    end
    r.linkId, r.linkKind = pid, pk
    r.ink = C_MAIN
    r.name:SetText(HEX_DIM .. role .. "|r" .. HEX_GOLD .. nm .. "|r" .. tail)
    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.ink)))
    r.name:ClearAllPoints()
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", DET.entX, hasHint and -10 or -18)
    r.zoneId, r.x, r.y = p and p.zone, p and p.x, p and p.y
    local btnW = p and 62 or 0
    r.name:SetWidth(math.max(80, DetW() - 2 * PAD - DET.entX - btnW - 4))
    if p then r.btn:Show() else r.btn:Hide() end
    if pk == "npc" then
        if DET.npcDisp[pid] == false then DET.npcDisp[pid] = nil end
        if DET.npcDisp[pid] == nil then DET.NpcDispResolve(pid) end
        local disp = DET.npcDisp[pid]
        local okp = false
        if disp and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
            r.icon:SetTexCoord(0.11, 0.89, 0.11, 0.89)
            okp = pcall(SetPortraitTextureFromCreatureDisplayID, r.icon, disp)
        end
        if not okp then
            r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            r.icon:SetTexture(DET.entUnk)
        end
    elseif pk == "item" then
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetTexture((MRX.ItemIcon and MRX.ItemIcon(pid)) or DET.entUnk)
    elseif pk == "object" then
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetTexture(DET.entObj)
    else
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.icon:SetTexture(DET.entUnk)
    end
    r.icon:Show()
    if hasHint then
        r.hint.specs = specs
        r.hint.t:SetText(DET.AlsoHint(specs))
        r.hint:ClearAllPoints()
        r.hint:SetPoint("TOPLEFT", r, "TOPLEFT", DET.entX, -31)
        local hw = math.max(80, DetW() - DET.entX - 4)
        r.hint:SetSize(hw, 16)
        r.hint.t:SetWidth(hw - 4)
        r.hint:Show()
    else
        r.hint.specs = nil
        r.hint:Hide()
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    r:Show()
    R.y = R.y - rowH
end

function TB.Layout(spec, rowW, hasBtn)
    local reserve = 0
    if hasBtn then reserve = TB.BTN_W + TB.BTN_GAP end
    local fixed = 0
    for i = 2, #spec do
        fixed = fixed + (tonumber(spec[i].w) or 0)
    end
    local usable = rowW - reserve - 4 - fixed - TB.COL * (#spec - 1)
    local firstW = usable
    local minFirst = tonumber(spec[1].w) or 60
    if firstW < minFirst then firstW = minFirst end
    -- 长物品名不能把商人的编号列或地图按钮顶出详情区。
    local scale = 1
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() and usable < minFirst then
        firstW = math.max(64,usable)
        if fixed > 0 and usable < firstW then scale = math.max(0,(fixed + usable - firstW) / fixed) end
    end
    local out, x = {}, 0
    out[1] = { t = spec[1].t or "", c = spec[1].c, x = 0, w = firstW }
    x = firstW + TB.COL
    for i = 2, #spec do
        local w = tonumber(spec[i].w) or 0
        if scale < 1 then w = math.floor(w * scale) end
        out[i] = { t = spec[i].t or "", c = spec[i].c, x = x, w = w }
        x = x + w + TB.COL
    end
    return out
end

function TB.Head(cells, hasBtn)
    local right = 0
    if hasBtn then right = TB.BTN_W + TB.BTN_GAP end
    for i = 1, #cells do
        R.hi = R.hi + 1
        local h = DET.heads[R.hi]
        if not h then
            h = MakeFS(DET.child, 12, C_SUB, "LEFT")
            h:SetWordWrap(false)
            DET.heads[R.hi] = h
        end
        h:ClearAllPoints()
        if i == #cells and right > 0 then
            h:SetPoint("TOPRIGHT", DET.child, "TOPLEFT", PAD + DetW() - right - 4, R.y - 3)
            h:SetJustifyH("RIGHT")
        else
            h:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD + cells[i].x, R.y - 3)
            h:SetJustifyH("LEFT")
        end
        h.__dfColumn = true
        h.__dfAlign = nil
        if ns.ForeverSkin then TB.FitHead(h,ns.ForeverSkin.IsActive()) end
        h:SetWidth(math.max(12, cells[i].w - 6))
        h:SetText(cells[i].t or "")
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_SUB)))
        h:EnableMouse(false)
        h:SetScript("OnMouseUp", nil)
        h:Show()
    end
    R.y = R.y - TB.HDR_H
end

function TB.Row(cells, o)
    o = o or {}
    R.ri = R.ri + 1
    local r = NpcRow(R.ri)
    TB.ResetZoneRow(r)
    r:SetSize(DetW(), TB.ROW_H)
    local iw = 0
    if o.icon then
        r.icon:SetTexture(o.icon)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", r, "LEFT", (cells[1] and cells[1].x) or 0, 0)
        r.icon:Show()
        iw = 22
    else
        r.icon:Hide()
    end
    r.price:Hide()
    r.linkId, r.linkKind = o.id, o.kind
    r.onClick = o.onClick
    r.tipItem = o.tipItem
    r.tipTxt = o.tip
    r.hoverOK = o.plain ~= false
    r.zoneId, r.x, r.y = o.zone, o.x, o.y
    local fs = { r.name, r.pos, r.c3, r.c4, r.c5 }
    for i = 1, 5 do
        local f = fs[i]
        local c = cells[i]
        f:ClearAllPoints()
        f:SetJustifyH("LEFT")
        if c then
            f:SetPoint("LEFT", r, "LEFT", c.x + ((i == 1) and iw or 0), 0)
            f:SetWidth(math.max(12, c.w - 6 - ((i == 1) and iw or 0)))
            f:SetText(c.t or "")
            f:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(c.c or C_MAIN)))
            f:Show()
        else
            f:SetText("")
            f:Hide()
        end
    end
    r.ink = (cells[1] and cells[1].c) or C_MAIN
    if o.map then r.btn:Show() else r.btn:Hide() end
    if r.bclss then
        for ci = 1, #r.bclss do r.bclss[ci]:Hide() end
    end
    if r.bprof then r.bprof:Hide() end
    if r.bside then r.bside:Hide() end
    if r.ib then
        for bi = 1, #r.ib do r.ib[bi]:Hide() end
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
    r:Show()
    R.y = R.y - TB.ROW_H
    return r
end

function TB.Vendor(rows)
    local hasBtn = false
    for i = 1, #rows do
        if rows[i].zone then hasBtn = true break end
    end
    local nameW, zoneW = 0, 0
    R.ri = R.ri + 1
    local probe = NpcRow(R.ri)
    R.ri = R.ri - 1
    probe.name:SetText(L["名称"])
    local hw = probe.name:GetStringWidth()
    if type(hw) == "number" and hw > nameW then nameW = hw end
    probe.name:SetText(L["区域"])
    hw = probe.name:GetStringWidth()
    if type(hw) == "number" and hw > zoneW then zoneW = hw end
    for i = 1, #rows do
        local v = rows[i]
        probe.name:SetText(v.name or "")
        probe.pos:SetText(ZoneName(v.zone) or "")
        local a, b = probe.name:GetStringWidth(), probe.pos:GetStringWidth()
        if type(a) ~= "number" or a <= 0 then a = 72 end
        if type(b) ~= "number" or b <= 0 then b = 36 end
        if a > nameW then nameW = a end
        if b > zoneW then zoneW = b end
    end
    local zoneCell = math.ceil(zoneW) + 14
    local maxZone = math.floor((DetW() - 120) * 0.40)
    if zoneCell > maxZone then zoneCell = maxZone end
    local head = TB.Layout({
        { t = L["名称"], w = math.ceil(nameW) + 4 },
        { t = L["区域"], w = zoneCell },
        { t = L["编号"], w = TB.ID_W },
    }, DetW(), hasBtn)
    TB.Head(head, hasBtn)
    local geoCtx = (type(MRX.GeoPlayer) == "function") and MRX.GeoPlayer() or nil
    for i = 1, #rows do
        local v = rows[i]
        local zn = ZoneName(v.zone) or ""
        local tip = string.format("%s\n%s %.1f, %.1f\n%s %d", v.name or "",
            zn, v.x or 0, v.y or 0, L["编号"], v.id or 0)
        if v.zone and geoCtx then
            local tier, dist = MRX.GeoRank(v.zone, v.x, v.y, geoCtx)
            local dtxt = MRX.GeoDistText(dist)
            if dtxt and (tier == 0 or (dist and dist <= 5000)) then
                if tier == 0 then dtxt = L["当前区域"] .. " · " .. dtxt end
                tip = tip .. "\n" .. dtxt
            end
        end
        TB.Row({
            { t = v.name or "", c = C_MAIN, x = head[1].x, w = head[1].w },
            { t = zn, c = C_SUB, x = head[2].x, w = head[2].w },
            { t = tostring(v.id or ""), c = C_SUB, x = head[3].x, w = head[3].w },
        }, {
            id = v.id, kind = v.kind, zone = v.zone, x = v.x, y = v.y, map = v.zone ~= nil,
            tip = tip,
        })
    end
end

function TB.MatRecipe(rows)
    R.ri = R.ri + 1
    local probe = NpcRow(R.ri)
    R.ri = R.ri - 1
    local function mw(text)
        probe.name:SetText(text or "")
        local w = probe.name:GetStringWidth()
        if type(w) ~= "number" or w <= 0 then w = 60 end
        return w
    end
    local nameW = mw(L["配方名称"])
    local qtyW = mw(L["需求数量"])
    local profW = mw(L["专业"])
    local diffW = mw(L["配方难度"])
    for i = 1, #rows do
        local v = rows[i]
        local a = mw(v.name)
        if a > nameW then nameW = a end
        local b = mw(v.qtyText)
        if b > qtyW then qtyW = b end
        local c = mw(v.prof)
        if c > profW then profW = c end
        local d = mw(v.diff)
        if d > diffW then diffW = d end
    end
    qtyW = math.ceil(qtyW) + 16
    profW = math.ceil(profW) + 16
    diffW = math.ceil(diffW) + 16
    local head = TB.Layout({
        { t = L["配方名称"], w = math.ceil(nameW) + 4 + 22 + 8 },
        { t = L["需求数量"], w = qtyW },
        { t = L["专业"], w = profW },
        { t = L["配方难度"], w = diffW },
    }, DetW(), false)
    TB.Head(head, false)
    for i = 1, #rows do
        local v = rows[i]
        TB.Row({
            { t = v.name or "", c = C_MAIN, x = head[1].x, w = head[1].w },
            { t = v.qtyText or "", c = C_MAIN, x = head[2].x, w = head[2].w },
            { t = v.prof or "", c = C_MAIN, x = head[3].x, w = head[3].w },
            { t = v.diff or "", c = C_MAIN, x = head[4].x, w = head[4].w },
        }, {
            icon = v.icon,
            tipItem = v.tipItem,
            onClick = v.onClick,
        })
    end
end

function TB.GatherLoc(rows)
    R.ri = R.ri + 1
    local probe = NpcRow(R.ri)
    R.ri = R.ri - 1
    local function mw(text)
        probe.name:SetText(text or "")
        local w = probe.name:GetStringWidth()
        if type(w) ~= "number" or w <= 0 then w = 60 end
        return w
    end
    local nameW = mw(L["区域"])
    local cntW = mw(L["采集点"])
    local skillW = mw(L["技能"])
    local profW = mw(L["专业"])
    for i = 1, #rows do
        local v = rows[i]
        local a = mw(v.name)
        if a > nameW then nameW = a end
        local b = mw(v.count)
        if b > cntW then cntW = b end
        local c = mw(v.skill)
        if c > skillW then skillW = c end
        local d = mw(v.prof)
        if d > profW then profW = d end
    end
    cntW = math.ceil(cntW) + 16
    skillW = math.ceil(skillW) + 16
    profW = math.ceil(profW) + 16
    local head = TB.Layout({
        { t = L["区域"], w = math.ceil(nameW) + 8 },
        { t = L["采集点"], w = cntW },
        { t = L["技能"], w = skillW },
        { t = L["专业"], w = profW },
    }, DetW(), false)
    TB.Head(head, false)
    for i = 1, #rows do
        local v = rows[i]
        TB.Row({
            { t = v.name or "", c = C_MAIN, x = head[1].x, w = head[1].w },
            { t = v.count or "", c = C_SUB, x = head[2].x, w = head[2].w },
            { t = v.skill or "", c = C_SUB, x = head[3].x, w = head[3].w },
            { t = v.prof or "", c = C_SUB, x = head[4].x, w = head[4].w },
        }, {})
    end
end

function TB.SoldItems(rows)
    R.ri = R.ri + 1
    local probe = NpcRow(R.ri)
    R.ri = R.ri - 1
    local function mw(text)
        probe.name:SetText(text or "")
        local w = probe.name:GetStringWidth()
        if type(w) ~= "number" or w <= 0 then w = 60 end
        return w
    end
    local nameW = mw(L["名称"])
    local kindW = mw(L["类型"])
    local idW = mw(L["编号"])
    for i = 1, #rows do
        local v = rows[i]
        local a = mw(v.name)
        if a > nameW then nameW = a end
        local b = mw(v.kindText)
        if b > kindW then kindW = b end
        local c = mw(tostring(v.id or ""))
        if c > idW then idW = c end
    end
    kindW = math.ceil(kindW) + 16
    idW = math.ceil(idW) + 16
    local head = TB.Layout({
        { t = L["名称"], w = math.ceil(nameW) + 4 + 22 + 8 },
        { t = L["类型"], w = kindW },
        { t = L["编号"], w = idW },
    }, DetW(), false)
    TB.Head(head, false)
    for i = 1, #rows do
        local v = rows[i]
        TB.Row({
            { t = v.name or "", c = C_MAIN, x = head[1].x, w = head[1].w },
            { t = v.kindText or "", c = C_SUB, x = head[2].x, w = head[2].w },
            { t = tostring(v.id or ""), c = C_SUB, x = head[3].x, w = head[3].w },
        }, {
            icon = v.icon, tipItem = v.id, id = v.id, kind = "item", onClick = v.onClick,
        })
    end
end

local function QuestLinkLine(qid, indent)
    local tag, ink = "", C_MAIN
    local st = StatusOf(qid)
    if st == "done" then
        tag, ink = L["已完成"], INK_DONE
    elseif st == "act" then
        tag, ink = L["进行中"], INK_ACT
    end
    Line({
        id = qid, kind = "quest", ink = INK_KIND, indent = indent or 0, plain = false,
        text = QuestNameOf(qid) .. HEX_DIM .. " #" .. qid .. "|r",
        sub = tag, subInk = ink,
    })
end

local function QuestFactionOf(qid)
    local qrec = QuestRecM(qid) or {}
    local rmask = tonumber(qrec.requiredRaces) or 0
    if rmask <= 0 then return L["双阵营共有"], nil end
    local DBX = QDB()
    local rk = DBX and type(DBX.raceKeys) == "table" and DBX.raceKeys or nil
    if rk and rk.ALL_ALLIANCE and rmask == rk.ALL_ALLIANCE then
        return L["联盟专属"], DG and DG.C_FAC_A or nil
    end
    if rk and rk.ALL_HORDE and rmask == rk.ALL_HORDE then
        return L["部落专属"], DG and DG.C_FAC_H or nil
    end
    local rs = RaceStr(rmask)
    if type(rs) == "string" and rs ~= "" then return rs, nil end
    return L["双阵营共有"], nil
end

local function AlsoSpec(id, kind, curId, key, field)
    local all = IdList(FieldOf(id, kind, field))
    local keep = {}
    for i = 1, #all do
        if all[i] ~= curId then keep[#keep + 1] = all[i] end
    end
    if #keep == 0 then return nil end
    return { keep = keep, tag = kind .. ":" .. id .. ":" .. field, key = key, kind = kind, field = field }
end

DET.AlsoHint = function(specs)
    local open = false
    for i = 1, #specs do
        if ALSO_OPEN[specs[i].tag] == true then open = true end
    end
    local tail = " · " .. (open and L["点击收起"] or L["点击展开"])
    if #specs == 1 then
        local sp = specs[1]
        return L[sp.key] .. string.format(L[" · %d 个"], #sp.keep) .. tail
    end
    local a, b = specs[1], specs[2]
    if a.kind == "object" then
        return string.format(L["此物体还可以开启 %d 个任务、交付 %d 个任务"], #a.keep, #b.keep) .. tail
    end
    return string.format(L["此 NPC 还可以开启 %d 个任务、交付 %d 个任务"], #a.keep, #b.keep) .. tail
end

DET.AlsoRows = function(spec)
    if ALSO_OPEN[spec.tag] ~= true then return end
    local keep = spec.keep
    local n = math.min(#keep, 8)
    for i = 1, n do
        QuestLinkLine(keep[i], DET.entX)
    end
    if #keep > n then
        Line({ text = string.format(L["另有 %d 个任务"], #keep - n), ink = C_SUB, indent = DET.entX })
    end
end

local function Begin(top)
    R.y = top or -86
    R.hi, R.bi, R.ri, R.ci, R.rw, R.dv, R.ei = 0, 0, 0, 0, 0, 0, 0
end

local function End()
    for i = R.hi + 1, #DET.heads do DET.heads[i]:Hide() end
    for i = R.bi + 1, #DET.bodies do DET.bodies[i]:Hide() end
    for i = (R.dv or 0) + 1, #(DET.dividers or {}) do DET.dividers[i]:Hide() end
    HiddenFrom(DET.npcRows, R.ri + 1)
    HiddenFrom(DET.entRows or {}, (R.ei or 0) + 1)
    for i = R.ci + 1, #(DET.cards or {}) do DET.cards[i]:Hide() end
    for i = (R.rw or 0) + 1, #REWCHIP do REWCHIP[i]:Hide() end
    for i = (DET.mapUsed or 0) + 1, #(DET.mapCards or {}) do DET.mapCards[i]:Hide() end
    for i = (DET.zoneUsed or 0) + 1, #(DET.zoneCards or {}) do DET.zoneCards[i]:Hide() end
    DET.child:SetHeight(math.max(200, -R.y + PAD))
    DET.scroll:SetVerticalScroll(0)
end

local function DetChip(i, text, ink)
    local c = DET.chips[i]
    if not c then return end
    if not text or text == "" then
        c:Hide()
        return
    end
    if hui and hui.PaintSolidChip then
        pcall(hui.PaintSolidChip, c, text, ink)
    elseif c.t then
        c.t:SetText(text)
    end
    c:Show()
end

local function TextOf(v)
    if type(v) == "string" then return v end
    if type(v) == "table" then
        local lines = {}
        for i = 1, #v do
            local s = v[i]
            if type(s) == "string" and s ~= "" then lines[#lines + 1] = s end
        end
        return table.concat(lines, "\n")
    end
    return ""
end

local function NpcFriendly(npcId)
    local g = _G.QuestieDB
    if type(g) ~= "table" or type(g.IsFriendlyToPlayer) ~= "function" then return true end
    local f = FieldOf(npcId, "npc", "friendlyToFaction")
    if f == nil then return true end
    local ok, r = pcall(g.IsFriendlyToPlayer, f)
    if ok then return r and true or false end
    return true
end

local function NpcLevelOf(id)
    local lv = tonumber(FieldOf(id, "npc", "level")) or 0
    if lv > 0 then return lv end
    return tonumber(FieldOf(id, "npc", "minLevel")) or 0
end

local function SourceRow(id, kind, level)
    local pts = SpawnsOf(id, kind)
    if #pts == 0 then return nil end
    local nm = NameOf(id, kind)
    if type(nm) ~= "string" or nm == "" then nm = string.format(L["条目 #%d"], id) end
    if type(level) == "number" and level > 0 then nm = string.format("[%d] %s", level, nm) end
    local p = pts[1]
    return { id = id, kind = kind, name = nm, zone = p.zone, x = p.x, y = p.y }
end

local function ItemSources(id)
    local groups = {}
    local function push(title, kind, ids, vendorSort)
        local rows = {}
        local list = {}
        if type(ids) == "table" then
            for _, v in pairs(ids) do
                local n = tonumber(v)
                if n and n > 0 then list[#list + 1] = n end
            end
            table.sort(list)
            for i = 1, #list do
                local sid = list[i]
                local lv = 0
                if kind == "npc" then lv = NpcLevelOf(sid) end
                local r = SourceRow(sid, kind, lv)
                if r then rows[#rows + 1] = r end
            end
        end
        if vendorSort and type(MRX.VendorOrder) == "function" then
            MRX.VendorOrder(rows)
        else
            table.sort(rows, function(a, b) return a.name < b.name end)
        end
        groups[#groups + 1] = { title = title, rows = rows }
    end
    push(L["掉落 NPC"], "npc", FieldOf(id, "item", "npcDrops"))
    push(L["掉落物体"], "object", FieldOf(id, "item", "objectDrops"))
    local vendors = FieldOf(id, "item", "vendors")
    local kept = {}
    if type(vendors) == "table" then
        for _, v in pairs(vendors) do
            local n = tonumber(v)
            if n and n > 0 and NpcFriendly(n) then kept[#kept + 1] = n end
        end
        if #kept == 0 then kept = vendors end
    end
    push(L["供应商"], "npc", kept, true)
    return groups
end

local PROF_LABELS = {
    blacksmithing = L["锻造"], leatherworking = L["制皮"], tailoring = L["裁缝"],
    alchemy = L["炼金"], engineering = L["工程学"], enchanting = L["附魔"],
    cooking = L["烹饪"], firstaid = L["急救"], fishing = L["钓鱼"],
    poisons = L["药膏"], comprehension = L["理解"],
}

local function SpellName(id)
    if not id then return nil end
    local nm
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, id)
        if ok and type(info) == "table" then nm = info.name end
    end
    if (type(nm) ~= "string" or nm == "") and type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, id)
        if ok and type(v) == "string" then nm = v end
    end
    if type(nm) == "string" and nm ~= "" then return nm end
    return string.format(L["法术 #%d"], id)
end

local CRAFT_MEMO = {}

local function GetProfAPI()
    if type(ns.EnsureProfAPI) == "function" then
        local api = ns.EnsureProfAPI()
        if type(api) == "table" then return api end
    end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

local function CraftOfItem(id)
    local iid = tonumber(id)
    if not iid or iid <= 0 then return nil end
    local hit = CRAFT_MEMO[iid]
    if hit ~= nil then
        return hit ~= false and hit or nil
    end
    local api = GetProfAPI()
    if not (api and type(api.CraftRecipesForItem) == "function") then return nil end
    local raw = api.CraftRecipesForItem(iid)
    if type(raw) ~= "table" or #raw == 0 then
        CRAFT_MEMO[iid] = false
        return nil
    end
    local out = {}
    for i = 1, #raw do
        local r = raw[i]
        out[#out + 1] = {
            slug = r.slug,
            spell = tonumber(r.spellID),
            count = tonumber(r.count) or 1,
            learn = tonumber(r.learnedAt) or 0,
            mats = r.mats,
        }
    end
    CRAFT_MEMO[iid] = out
    return out
end

MRX = { memo = {}, gmemo = {} }

function MRX.ScrollBy(scroll, delta)
    if not scroll then return end
    local cur = scroll:GetVerticalScroll() or 0
    if type(cur) ~= "number" then cur = 0 end
    local child = scroll.GetScrollChild and scroll:GetScrollChild() or nil
    local ch = child and child:GetHeight() or 0
    if type(ch) ~= "number" then ch = 0 end
    local view = scroll:GetHeight() or 0
    if type(view) ~= "number" then view = 0 end
    local maxV = ch - view
    if maxV < 0 then maxV = 0 end
    local nv = cur - (delta or 0) * 60
    if nv < 0 then nv = 0 elseif nv > maxV then nv = maxV end
    scroll:SetVerticalScroll(nv)
end

function MRX.MatRecipesOf(id)
    local iid = tonumber(id)
    if not iid or iid <= 0 then return nil end
    local hit = MRX.memo[iid]
    if hit ~= nil then
        return hit ~= false and hit or nil
    end
    local api = GetProfAPI()
    if not (api and type(api.RecipesUsingItem) == "function") then return nil end
    local raw = api.RecipesUsingItem(iid)
    if type(raw) ~= "table" or #raw == 0 then
        MRX.memo[iid] = false
        return nil
    end
    MRX.memo[iid] = raw
    return raw
end

function MRX.MatRecipeJump(slug, spellID)
    if type(ns.OpenPage) == "function" then pcall(ns.OpenPage, "Professions") end
    local tries = 0
    local function tick()
        tries = tries + 1
        local PD = ns.ProfModule
        if PD and type(PD.SearchRecipe) == "function" then
            local nm = SpellName(spellID)
            pcall(PD.SearchRecipe, slug, nm)
            return
        end
        if tries < 80 and C_Timer and C_Timer.After then C_Timer.After(0.25, tick) end
    end
    tick()
end

function MRX.GatherLocsOf(id)
    local iid = tonumber(id)
    if not iid or iid <= 0 then return nil end
    local hit = MRX.gmemo[iid]
    if hit ~= nil then
        return hit ~= false and hit or nil
    end
    local api = GetProfAPI()
    if not (api and type(api.GatherLocations) == "function") then return nil end
    local raw = api.GatherLocations(iid)
    if type(raw) ~= "table" or #raw == 0 then
        MRX.gmemo[iid] = false
        return nil
    end
    MRX.gmemo[iid] = raw
    return raw
end

function MRX.AHPriceOf(id)
    local iid = tonumber(id)
    if not iid or iid <= 0 then return nil end
    local api = GetProfAPI()
    if api and type(api.AHPriceOf) == "function" then
        local ok, v = pcall(api.AHPriceOf, iid)
        local n = ok and tonumber(v) or nil
        if n and n > 0 then return n end
    end
    local a = _G.Auctionator
    local aapi = a and a.API
    if type(aapi) == "table" then
        for _, ver in ipairs({ "v1", "v2" }) do
            local sub = aapi[ver]
            local fn = type(sub) == "table" and sub.GetAuctionPriceByItemID or nil
            if type(fn) == "function" then
                local ok, v = pcall(fn, "DungeonsForever", iid)
                local n = ok and tonumber(v) or nil
                if n and n > 0 then return n end
            end
        end
    end
    local ea = _G.EasyAuctionAPI
    if type(ea) == "table" and type(ea.GetItemPrice) == "function" then
        local ok, v = pcall(ea.GetItemPrice, iid)
        local n = ok and tonumber(v) or nil
        if n and n > 0 then return n end
    end
    return nil
end

function MRX.PatternOf(id)
    local iid = tonumber(id)
    if not iid or iid <= 0 then return nil end
    local api = GetProfAPI()
    if not (api and type(api.PatternIndex) == "function") then return nil end
    local ok, idx = pcall(api.PatternIndex)
    if not ok or type(idx) ~= "table" then return nil end
    local e = idx[iid]
    if type(e) ~= "table" then return nil end
    local teach = (e.teachingItemID == iid) and true or false
    if not teach and type(e.teachingItemIDs) == "table" then
        for i = 1, #e.teachingItemIDs do
            if e.teachingItemIDs[i] == iid then teach = true break end
        end
    end
    if not teach then return nil end
    local rec = type(e.recipe) == "table" and e.recipe or nil
    local mats = {}
    if rec and type(rec.reagents) == "table" then
        for i = 1, #rec.reagents do
            local m = rec.reagents[i]
            if type(m) == "table" and type(m.itemID) == "number" then
                mats[#mats + 1] = { m.itemID, tonumber(m.count) or 1 }
            end
        end
    end
    return {
        slug = e.profession,
        spell = e.spellID,
        count = rec and (tonumber(rec.outputCountMin) or 1) or 1,
        learn = rec and (tonumber(rec.learnedAt) or 0) or 0,
        mats = mats,
        outItemID = tonumber(e.outputItemID) or (rec and tonumber(rec.outputItemID)) or nil,
    }
end

MRX.geo = { world = {}, player = nil }

function MRX.GeoVec(v)
    if type(v) ~= "table" then return nil end
    if type(v.GetXY) == "function" then
        local ok, x, y = pcall(v.GetXY, v)
        if ok and type(x) == "number" and type(y) == "number" then return x, y end
    end
    local x, y = tonumber(v.x), tonumber(v.y)
    if x and y then return x, y end
    x, y = tonumber(v[1]), tonumber(v[2])
    if x and y then return x, y end
    return nil
end

function MRX.GeoUiMap(area)
    area = tonumber(area)
    if not area or area <= 0 then return nil end
    local zm = ns.QSZoneMap
    local v = zm and zm[area]
    if type(v) == "number" and v > 0 then return v end
    if C_Map and type(C_Map.GetMapInfo) == "function" then
        local ok, info = pcall(C_Map.GetMapInfo, area)
        if ok and info then return area end
    end
    return nil
end

function MRX.GeoWorld(mapID, x, y)
    mapID, x, y = tonumber(mapID), tonumber(x), tonumber(y)
    if not (mapID and x and y) then return nil end
    local key = tostring(mapID) .. "/" .. tostring(math.floor(x * 10 + 0.5)) .. "/" .. tostring(math.floor(y * 10 + 0.5))
    local cache = MRX.geo.world
    local hit = cache[key]
    if hit ~= nil then return hit or nil end
    local res = false
    if type(C_Map) == "table" and type(C_Map.GetWorldPosFromMapPos) == "function"
        and type(CreateVector2D) == "function" then
        local ok, a, b = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x / 100, y / 100))
        if ok then
            local wx, wy = MRX.GeoVec(a)
            if not wx then wx, wy = MRX.GeoVec(b) end
            if wx then res = { wx, wy } end
        end
    end
    cache[key] = res
    if (MRX.geo.wn or 0) > 4000 then
        MRX.geo.world = {}
        MRX.geo.wn = 0
    else
        MRX.geo.wn = (MRX.geo.wn or 0) + 1
    end
    return res or nil
end

MRX.geo.cont = {}

function MRX.GeoContinent(mapID)
    mapID = tonumber(mapID)
    if not mapID or mapID <= 0 then return nil end
    local cache = MRX.geo.cont
    local hit = cache[mapID]
    if hit ~= nil then return hit or nil end
    local cur, guard, res = mapID, 0, nil
    while cur and guard < 10 do
        guard = guard + 1
        local ok, info = pcall(C_Map.GetMapInfo, cur)
        if not ok or type(info) ~= "table" then break end
        if tonumber(info.mapType) == 2 then
            res = cur
            break
        end
        local p = tonumber(info.parentMapID)
        if not p or p <= 0 then break end
        cur = p
    end
    cache[mapID] = res or false
    return res
end

function MRX.GeoPlayer()
    local now = (type(GetTime) == "function") and GetTime() or 0
    local p = MRX.geo.player
    if p and (now - (p.at or 0)) < 1.5 then return p end
    local mapID
    if type(C_Map) == "table" and type(C_Map.GetBestMapForUnit) == "function" then
        local ok, v = pcall(C_Map.GetBestMapForUnit, "player")
        if ok then mapID = tonumber(v) end
    end
    local world
    if mapID and type(C_Map.GetPlayerMapPosition) == "function" then
        local ok, pos = pcall(C_Map.GetPlayerMapPosition, mapID, "player")
        if ok and pos then
            local px, py = MRX.GeoVec(pos)
            if px then world = MRX.GeoWorld(mapID, px * 100, py * 100) end
        end
    end
    p = {
        at = now, mapID = mapID, world = world, cont = MRX.GeoContinent(mapID),
        zone = (type(GetZoneText) == "function") and GetZoneText() or nil,
        real = (type(GetRealZoneText) == "function") and GetRealZoneText() or nil,
    }
    MRX.geo.player = p
    return p
end

function MRX.GeoRank(zone, x, y, ctx)
    local ui = MRX.GeoUiMap(zone)
    if not ui then return 3, nil end
    if type(ctx) ~= "table" then ctx = MRX.GeoPlayer() end
    local tier, dist = 1, nil
    local zn = ZoneName(zone)
    if ui == ctx.mapID or (zn and ((ctx.zone and zn == ctx.zone) or (ctx.real and zn == ctx.real))) then
        tier = 0
    end
    if ctx.world and x and y then
        local pc = ctx.cont
        local vc = MRX.GeoContinent(ui)
        if pc and vc and pc ~= vc then
            if tier < 2 then tier = 2 end
        else
            local w = MRX.GeoWorld(ui, x, y)
            if w then
                local dx, dy = w[1] - ctx.world[1], w[2] - ctx.world[2]
                dist = math.sqrt(dx * dx + dy * dy)
                if dist > 60000 then dist = nil end
            end
        end
    end
    return tier, dist
end

function MRX.GeoDistText(dist)
    local d = tonumber(dist)
    if not d then return nil end
    if d < 0 then d = -d end
    if d >= 1000 then d = math.floor(d / 10 + 0.5) * 10 else d = math.floor(d + 0.5) end
    return string.format(L["距你约 %d 码"], d)
end

function MRX.VendorOrder(rows, ctx)
    if type(rows) ~= "table" then return rows end
    if type(ctx) ~= "table" then ctx = MRX.GeoPlayer() end
    for i = 1, #rows do
        local r = rows[i]
        if type(r) == "table" then
            local tier, dist = MRX.GeoRank(r.zone, r.x, r.y, ctx)
            r.geoTier, r.geoDist = tier, dist
        end
    end
    table.sort(rows, function(a, b)
        local ta, tb = tonumber(a.geoTier) or 3, tonumber(b.geoTier) or 3
        if ta ~= tb then return ta < tb end
        local da, db = a.geoDist, b.geoDist
        if da and db then
            if da ~= db then return da < db end
        elseif da then
            return true
        elseif db then
            return false
        end
        local na, nb = tostring(a.name or ""), tostring(b.name or "")
        if na ~= nb then return na < nb end
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)
    return rows
end

function MRX.VendorItems(npcID)
    local vid = tonumber(npcID)
    if not vid or vid <= 0 then return nil end
    local cache = MRX.sold
    if cache == nil then
        local box = ns.QSItemVendors
        local idsStr = type(box) == "table" and box.ids or nil
        if type(idsStr) == "string" and #idsStr > 0 then
            cache = {}
            MRX.sold = cache
            local ids = {}
            for tok in string.gmatch(idsStr, "%d+") do ids[#ids + 1] = tonumber(tok) end
            local blob = box.blob or ""
            local pos, n = 1, #ids
            for i = 1, n do
                local nl = blob:find("\n", pos, true)
                local line = blob:sub(pos, (nl and (nl - 1)) or #blob)
                pos = nl and (nl + 1) or (#blob + 1)
                local iid = ids[i]
                if iid and line ~= "" then
                    for tok in string.gmatch(line, "%d+") do
                        local v = tonumber(tok)
                        if v then
                            local list = cache[v]
                            if not list then list = {}; cache[v] = list end
                            list[#list + 1] = iid
                        end
                    end
                end
            end
        end
    end
    local list = cache and cache[vid]
    if type(list) == "table" and #list > 0 then return list end
    return nil
end

MRX.zmemo = {}
MRX.zimemo = nil

function MRX.ZoneInstTable()
    if MRX.zimemo ~= nil then return MRX.zimemo end
    local t = {}
    local dd = ns.DungeonData
    if dd and type(dd.dungeons) == "table" then
        for i = 1, #dd.dungeons do
            local d = dd.dungeons[i]
            if type(d) == "table" and d.id then t[d.id] = d end
        end
    end
    MRX.zimemo = t
    return t
end

MRX.zcmemo = nil

function MRX.ZoneClientName(mapID)
    if type(C_Map) ~= "table" or type(C_Map.GetMapInfo) ~= "function" then return nil end
    local ok, info = pcall(C_Map.GetMapInfo, tonumber(mapID) or 0)
    if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
        return info.name
    end
    return nil
end

function MRX.ZoneClientMaps()
    if MRX.zcmemo ~= nil then return MRX.zcmemo end
    local list = {}
    MRX.zcmemo = list
    if type(C_Map) ~= "table" or type(C_Map.GetMapChildrenInfo) ~= "function" then return list end
    local seen = {}
    local function walk(id, depth)
        if depth > 4 then return end
        local ok, kids = pcall(C_Map.GetMapChildrenInfo, id, nil, false)
        if not ok or type(kids) ~= "table" then return end
        for i = 1, #kids do
            local k = kids[i]
            local mid = type(k) == "table" and tonumber(k.mapID) or nil
            local nm = type(k) == "table" and k.name or nil
            local mt = type(k) == "table" and tonumber(k.mapType) or nil
            if mid and type(nm) == "string" and nm ~= "" then
                if (mt == 2 or mt == 3) and not seen[nm] then
                    seen[nm] = true
                    list[#list + 1] = { mapID = mid, name = nm, mapType = mt }
                end
                walk(mid, depth + 1)
            end
        end
    end
    walk(947, 1)
    return list
end

function MRX.ZoneDecode(key)
    if type(key) ~= "string" then return nil, nil end
    local k, id = string.match(key, "^(%a):(.+)$")
    if k == "i" then return "inst", id end
    if k == "m" then return "map", tonumber(id) end
    if k == "u" then return "umap", tonumber(id) end
    return nil, nil
end

function MRX.ZoneName(key)
    local k, id = MRX.ZoneDecode(key)
    if k == "inst" then
        local d = MRX.ZoneInstTable()[id]
        return d and (d.name or d.nameEn) or nil
    end
    if k == "umap" then return MRX.ZoneClientName(id) end
    if k == "map" then return ZoneName(id) end
    return nil
end

function MRX.ZoneInstQuests(instId)
    local DQ = ns.DungeonQuests
    if type(DQ) ~= "table" then return nil end
    local rows = DQ[instId]
    if type(rows) ~= "table" then return nil end
    return rows
end

function MRX.ZoneAllQuestIds()
    if MRX.zall ~= nil then return MRX.zall end
    local out = {}
    local seen = {}
    local total = 0
    local SS = ns.__SearchStore
    if type(SS) == "function" then
        local nm = SS("X-DFS-NM")
        local qn = type(nm) == "table" and nm.questName or nil
        local pages = qn and tonumber(qn.pages) or 0
        total = qn and tonumber(qn.n) or 0
        if pages > 0 then
            for p = 0, pages - 1 do
                local pg = SS("X-DFS-N-questName-" .. p)
                local ids = type(pg) == "table" and pg.ids or nil
                if type(ids) == "string" then
                    for tok in ids:gmatch("%d+") do
                        local n = tonumber(tok)
                        if n and not seen[n] then seen[n] = true; out[#out + 1] = n end
                    end
                end
            end
        end
    end
    if #out == 0 then
        local db = QDB()
        if db and type(db.ScanKind) == "function" then
            local h = db.ScanKind("quest", "的任务", 1000)
            if type(h) == "table" then
                for i = 1, #h do
                    local n = tonumber(h[i].id)
                    if n and not seen[n] then seen[n] = true; out[#out + 1] = n end
                end
            end
        end
    end
    if #out == 0 then
        return out
    end
    if total > 0 and #out < total then
        return out
    end
    MRX.zall = out
    return out
end

function MRX.ZoneMapIndex()
    if MRX.zmemo.ready then return MRX.zmemo end
    local ids = MRX.ZoneAllQuestIds()
    if #ids == 0 then return MRX.zmemo end
    if MRX.zall == nil then return MRX.zmemo end
    local idx, lists = {}, {}
    local db = QDB()
    local getreq = db and db.GetQuestReq
    for i = 1, #ids do
        local id = ids[i]
        local rq = nil
        if type(getreq) == "function" then rq = getreq(id) end
        local z = rq and tonumber(rq.zoneOrSort) or 0
        if z > 0 then
            local e = idx[z]
            if not e then e = { n = 0, mn = 0, mx = 0 }; idx[z] = e end
            e.n = e.n + 1
            local lv = tonumber(rq.requiredLevel) or 0
            if lv > 0 then
                if e.mn == 0 or lv < e.mn then e.mn = lv end
                if lv > e.mx then e.mx = lv end
            end
            local lst = lists[z]
            if not lst then lst = {}; lists[z] = lst end
            lst[#lst + 1] = id
        end
    end
    if next(idx) == nil then return MRX.zmemo end
    for _, lst in pairs(lists) do table.sort(lst) end
    MRX.zmemo.ready = true
    MRX.zmemo.idx = idx
    MRX.zmemo.lists = lists
    return MRX.zmemo
end

function MRX.ZoneMapQuests(areaID)
    local zmi = MRX.ZoneMapIndex()
    local lst = zmi.lists and zmi.lists[areaID]
    if lst then return lst end
    return {}
end

function MRX.ZoneAllKeys()
    local out = {}
    local names = {}
    local dd = ns.DungeonData
    if dd and type(dd.dungeons) == "table" then
        for i = 1, #dd.dungeons do
            local d = dd.dungeons[i]
            if type(d) == "table" and d.id then
                out[#out + 1] = "i:" .. d.id
                local nm = d.name or d.nameEn
                if type(nm) == "string" and nm ~= "" then names[nm] = true end
            end
        end
    end
    local zmi = MRX.ZoneMapIndex()
    local idx = zmi.idx or {}
    for areaID in pairs(idx) do
        out[#out + 1] = "m:" .. tostring(areaID)
        local nm = ZoneName(areaID)
        if type(nm) == "string" and nm ~= "" then names[nm] = true end
    end
    local cm = MRX.ZoneClientMaps()
    for i = 1, #cm do
        local nm = cm[i].name
        if not names[nm] then
            names[nm] = true
            out[#out + 1] = "u:" .. tostring(cm[i].mapID)
        end
    end
    return out
end

function MRX.MatchZoneKey(cand)
    if type(cand) ~= "table" then return nil end
    local keys = MRX.ZoneAllKeys()
    if type(keys) ~= "table" or #keys == 0 then return nil end
    local function trim(s)
        if type(s) ~= "string" then return "" end
        local t = string.gsub(s, "^%s+", "")
        t = string.gsub(t, "%s+$", "")
        return t
    end
    local names = {}
    local function addName(s)
        local t = trim(s)
        if t == "" then return end
        local l = strlower(t)
        for i = 1, #names do
            if names[i].l == l then return end
        end
        names[#names + 1] = { l = l, rank = #names + 1 }
    end
    addName(cand.instName)
    addName(cand.zone)
    addName(cand.real)
    addName(cand.sub)
    local inInst = cand.inInst and true or false
    local mapRank = nil
    local mapID = tonumber(cand.mapID)
    if mapID and mapID > 0 and type(C_Map) == "table" and type(C_Map.GetMapInfo) == "function" then
        mapRank = {}
        local cur, rank, guard = mapID, 1, 0
        while cur and cur > 0 and guard < 12 do
            guard = guard + 1
            if mapRank[cur] == nil then mapRank[cur] = rank end
            local ok, info = pcall(C_Map.GetMapInfo, cur)
            if not ok or type(info) ~= "table" then break end
            local p = tonumber(info.parentMapID)
            if not p or p <= 0 then break end
            cur, rank = p, rank + 1
        end
        if next(mapRank) == nil then mapRank = nil end
    end
    local insts = MRX.ZoneInstTable()
    local best, bestScore = nil, nil
    for i = 1, #keys do
        local key = keys[i]
        local zk, zid = MRX.ZoneDecode(key)
        if zk then
            local namePos = nil
            if #names > 0 then
                local nm = MRX.ZoneName(key)
                local lname = type(nm) == "string" and strlower(trim(nm)) or ""
                if lname ~= "" then
                    for j = 1, #names do
                        if names[j].l == lname then namePos = names[j].rank break end
                    end
                end
                if not namePos and zk == "inst" then
                    local d = insts[zid]
                    local en = type(d) == "table" and d.nameEn or nil
                    local le = type(en) == "string" and strlower(trim(en)) or ""
                    if le ~= "" then
                        for j = 1, #names do
                            if names[j].l == le then namePos = names[j].rank break end
                        end
                    end
                end
            end
            local ui
            if zk == "map" then ui = MRX.GeoUiMap(zid)
            elseif zk == "umap" then ui = tonumber(zid) end
            local uiPos = (mapRank and ui and mapRank[ui]) or nil
            if namePos or uiPos then
                local isInst = (zk == "inst")
                local score = 0
                if namePos then score = score + 1000 - namePos * 10 end
                if uiPos then score = score + 500 - uiPos * 10 end
                if inInst == isInst then score = score + 120 else score = score - 40 end
                local cnt = tonumber(MRX.ZoneCount(key)) or 0
                if cnt > 99 then cnt = 99 end
                score = score + cnt * 0.01
                if bestScore == nil or score > bestScore then
                    best, bestScore = key, score
                end
            end
        end
    end
    return best
end

function MRX.CurrentZoneKey()
    local insts = MRX.ZoneInstTable()
    if DG and type(DG.HereSlug) == "function" then
        local ok, slug = pcall(DG.HereSlug)
        if ok and type(slug) == "string" and slug ~= "" and insts[slug] then
            return "i:" .. slug
        end
    end
    local inInst = false
    local instName = nil
    if type(GetInstanceInfo) == "function" then
        local ok, nm, itype = pcall(GetInstanceInfo)
        if ok then
            if type(nm) == "string" and nm ~= "" then instName = nm end
            if type(itype) == "string" and itype ~= "none" then inInst = true end
        end
    end
    if not inInst and type(IsInInstance) == "function" then
        local ok, inside = pcall(IsInInstance)
        if ok and inside then inInst = true end
    end
    local zone, real, sub
    if type(GetZoneText) == "function" then
        local ok, v = pcall(GetZoneText)
        if ok and type(v) == "string" then zone = v end
    end
    if type(GetRealZoneText) == "function" then
        local ok, v = pcall(GetRealZoneText)
        if ok and type(v) == "string" then real = v end
    end
    if type(GetSubZoneText) == "function" then
        local ok, v = pcall(GetSubZoneText)
        if ok and type(v) == "string" then sub = v end
    end
    local mapID
    if type(C_Map) == "table" and type(C_Map.GetBestMapForUnit) == "function" then
        local ok, v = pcall(C_Map.GetBestMapForUnit, "player")
        if ok then mapID = tonumber(v) end
    end
    if not mapID and type(GetCurrentMapAreaID) == "function" then
        local ok, v = pcall(GetCurrentMapAreaID)
        if ok then mapID = tonumber(v) end
    end
    return MRX.MatchZoneKey({
        inInst = inInst, instName = inInst and instName or nil,
        zone = zone, real = real, sub = sub, mapID = mapID,
    })
end

function MRX.ZoneQuestIds(key)
    local zk, zid = MRX.ZoneDecode(key)
    if zk == "inst" then
        local rows = MRX.ZoneInstQuests(zid)
        local out = {}
        if rows then
            for i = 1, #rows do
                local r = rows[i]
                local qid = type(r) == "table" and tonumber(r[1]) or tonumber(r)
                if qid then out[#out + 1] = qid end
            end
        end
        return out
    end
    if zk == "map" then return MRX.ZoneMapQuests(zid) end
    if zk == "umap" then
        local want = tonumber(zid)
        local zmi = MRX.ZoneMapIndex()
        local idx = zmi.idx or {}
        local out, seen = {}, {}
        if want then
            for areaID in pairs(idx) do
                if MRX.GeoUiMap(areaID) == want then
                    local lst = zmi.lists and zmi.lists[areaID]
                    if type(lst) == "table" then
                        for i = 1, #lst do
                            local q = lst[i]
                            if not seen[q] then
                                seen[q] = true
                                out[#out + 1] = q
                            end
                        end
                    end
                end
            end
        end
        table.sort(out)
        return out
    end
    return {}
end

function MRX.ZoneQuestRow(key, qid)
    local zk, zid = MRX.ZoneDecode(key)
    if zk ~= "inst" then return nil end
    local rows = MRX.ZoneInstQuests(zid)
    if type(rows) == "table" then
        for i = 1, #rows do
            local r = rows[i]
            if type(r) == "table" and tonumber(r[1]) == qid then return r end
        end
    end
    return nil
end

function MRX.ZoneCount(key)
    local zk, zid = MRX.ZoneDecode(key)
    if zk == "inst" then
        local rows = MRX.ZoneInstQuests(zid)
        return rows and #rows or 0
    end
    if zk == "map" then
        local idx = MRX.ZoneMapIndex().idx or {}
        local e = idx[zid]
        return e and e.n or 0
    end
    return 0
end

function MRX.ZoneLevelRange(key)
    local zk, zid = MRX.ZoneDecode(key)
    if zk == "inst" then
        local d = MRX.ZoneInstTable()[zid]
        if d then return tonumber(d.levelMin) or 0, tonumber(d.levelMax) or 0 end
        return 0, 0
    end
    if zk == "map" then
        local e = MRX.ZoneMapIndex().idx and MRX.ZoneMapIndex().idx[zid]
        if e then return e.mn or 0, e.mx or 0 end
        return 0, 0
    end
    return 0, 0
end

function MRX.ZoneSubText(key)
    local lo, hi = MRX.ZoneLevelRange(key)
    local parts = {}
    if hi > 0 then
        if lo > 0 and lo ~= hi then parts[#parts + 1] = string.format(L["等级 %d - %d"], lo, hi)
        else parts[#parts + 1] = string.format(L["等级 %d"], hi) end
    end
    local zk, zid = MRX.ZoneDecode(key)
    if zk == "inst" then
        local d = MRX.ZoneInstTable()[zid]
        if d and type(d.zone) == "string" and d.zone ~= "" then parts[#parts + 1] = d.zone end
    end
    parts[#parts + 1] = string.format(L["%d 个任务"], MRX.ZoneCount(key))
    return table.concat(parts, " · ")
end

function MRX.ZoneQuestSide(qid, row)
    if type(row) == "table" and (row[2] == "A" or row[2] == "H") then return row[2] end
    local dqs = ns.DungeonQuestSide
    if type(dqs) == "table" then
        local s = dqs[qid]
        if s == "A" or s == "H" then return s end
    end
    if DG and type(DG.QuestSideOf) == "function" then
        local ok, s = pcall(DG.QuestSideOf, qid)
        if ok and (s == "A" or s == "H") then return s end
    end
    local qrec = QuestRecM(qid) or {}
    local rmask = tonumber(qrec.requiredRaces) or 0
    if rmask > 0 then
        local rs = RaceStr(rmask)
        if type(rs) == "string" and rs ~= "" then
            local ALL = { ["人类"] = true, ["矮人"] = true, ["暗夜精灵"] = true, ["侏儒"] = true, ["德莱尼"] = true }
            local HOR = { ["兽人"] = true, ["亡灵"] = true, ["牛头人"] = true, ["巨魔"] = true, ["血精灵"] = true }
            local na, nh = 0, 0
            for seg in string.gmatch(rs, "[^、]+") do
                if ALL[seg] then na = na + 1 elseif HOR[seg] then nh = nh + 1 end
            end
            if na > 0 and nh == 0 then return "A" end
            if nh > 0 and na == 0 then return "H" end
        end
    end
    return nil
end

function MRX.PlayerFaction()
    if MRX.pfac ~= nil then return MRX.pfac end
    local ok, f = pcall(_G.UnitFactionGroup, "player")
    if ok and f == "Alliance" then MRX.pfac = "A"
    elseif ok and f == "Horde" then MRX.pfac = "H"
    else MRX.pfac = "" end
    return MRX.pfac
end

function MRX.ZoneQuestCanDo(qid, row)
    local side = MRX.ZoneQuestSide(qid, row)
    local pf = MRX.PlayerFaction()
    if side and pf ~= "" and side ~= pf then return false end
    if DG then
        if type(DG.QuestClassOK) == "function" then
            local ok, v = pcall(DG.QuestClassOK, qid)
            if ok and v == false then return false end
        end
        if type(DG.QuestProfOK) == "function" then
            local ok, v = pcall(DG.QuestProfOK, qid)
            if ok and v == false then return false end
        end
        if type(DG.QuestRaceOK) == "function" then
            local ok, v = pcall(DG.QuestRaceOK, qid)
            if ok and v == false then return false end
        end
    end
    if not MRX.ZoneQuestReqOK(qid) then return false end
    return true
end

function MRX.ZoneQuestClass(qid, row)
    local cs
    if type(row) == "table" and type(row[15]) == "string" and row[15] ~= "" then cs = row[15] end
    if not cs then
        local qrec = QuestRecM(qid) or {}
        local mask = tonumber(qrec.requiredClasses) or 0
        if mask > 0 then
            local s = ClassStr(mask)
            if type(s) == "string" and s ~= "" then cs = s end
        end
    end
    if type(cs) ~= "string" or cs == "" then return nil end
    local out = {}
    local rest = cs
    while true do
        local sa, ea = string.find(rest, "、", 1, true)
        local sb, eb = string.find(rest, ",", 1, true)
        local stop, after
        if sa and sb then
            if sa <= sb then stop, after = sa, ea + 1 else stop, after = sb, eb + 1 end
        elseif sa then stop, after = sa, ea + 1
        elseif sb then stop, after = sb, eb + 1 end
        local seg = stop and string.sub(rest, 1, stop - 1) or rest
        seg = string.gsub(seg, "^%s+", "")
        seg = string.gsub(seg, "%s+$", "")
        if seg ~= "" then out[#out + 1] = seg end
        if not stop then break end
        rest = string.sub(rest, after)
    end
    if #out == 0 then return nil end
    return out
end

function MRX.ZoneQuestProf(qid)
    local p = ns.DungeonQuestProf
    if type(p) ~= "table" then return nil end
    local v = p[qid]
    if type(v) ~= "table" then return nil end
    local slug = v[1]
    if type(slug) ~= "string" or slug == "" then return nil end
    return PROF_LABELS[slug] or slug
end

function MRX.ZoneRewardText(qid)
    local extbl = ns.DungeonQuestExtInfo
    if type(extbl) ~= "table" and type(ns.EnsureDungeonQuestExtInfo) == "function" then
        local ok, v = pcall(ns.EnsureDungeonQuestExtInfo)
        if ok and type(v) == "table" then extbl = v end
    end
    local ex = type(extbl) == "table" and extbl[qid] or nil
    local g = ex and ex.gains
    if type(g) ~= "table" then return nil end
    local xp = tonumber(g.xp) or 0
    if xp <= 0 then return nil end
    return tostring(xp)
end

function MRX.ZoneRewardItems(qid)
    local RW = ns.QuestRewards
    local t = RW and RW[qid]
    local out = {}
    if type(t) == "table" then
        for i = 2, #t do
            local it = tonumber(t[i])
            if it and it > 0 then out[#out + 1] = it end
        end
    end
    return out
end

local LOOT_MEMO = nil

local function DungeonLootOf(id)
    if LOOT_MEMO == nil then
        LOOT_MEMO = {}
        local DL = ns.DungeonLoot
        if type(DL) == "table" then
            local dmap = {}
            if ns.DungeonData and type(ns.DungeonData.dungeons) == "table" then
                for _, d in ipairs(ns.DungeonData.dungeons) do dmap[d.id] = d end
            end
            for instKey, bosses in pairs(DL) do
                if type(bosses) == "table" then
                    local dd = dmap[instKey]
                    local iname = dd and dd.name or instKey
                    for bi = 1, #bosses do
                        local b = bosses[bi]
                        local nid = tonumber(b[4]) or 0
                        local items = b[5]
                        if type(items) == "table" then
                            for k = 1, #items do
                                local it = items[k]
                                local iid = tonumber(it and it[1])
                                if iid then
                                    local list = LOOT_MEMO[iid]
                                    if not list then list = {}; LOOT_MEMO[iid] = list end
                                    list[#list + 1] = {
                                        id = nid, kind = "npc", inst = iname, instId = instKey,
                                        rate = tonumber(it[2]),
                                        bossEn = b[1], bossZh = b[2],
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return LOOT_MEMO[id]
end

local function DungeonLootRow(e)
    local nm = nil
    if e.id and e.id > 0 then nm = NameOf(e.id, "npc") end
    if type(nm) ~= "string" or nm == "" then nm = (e.bossZh ~= "" and e.bossZh) or e.bossEn end
    local p = (e.id and e.id > 0) and SpawnsOf(e.id, "npc")[1] or nil
    local row = { id = (e.id > 0) and e.id or nil, kind = "npc", name = nm, inst = e.inst, rate = e.rate }
    if p then row.zone, row.x, row.y = p.zone, p.x, p.y end
    return row
end

local EM = {}
local MAP_EMBED_H, MAP_EMBED_PAD, MAP_EMBED_CAP, ZONE_CAP, ZONE_MAX_PINS = 300, 6, 3, 2, 24

function EM.MapR()
    local Wm = ns.MapWorldModule
    return Wm and Wm.Render
end

function EM.MapM()
    return ns.MapModule
end

function EM.EnsureEmbedMap(i)
    local cards = DET.mapCards
    if not cards then
        cards = {}
        DET.mapCards = cards
    end
    local c = cards[i]
    if c then return c end
    local Rl = EM.MapR()
    local M = EM.MapM()
    if not (Rl and M) then return nil end
    c = CreateFrame("Frame", nil, DET.child, "BackdropTemplate")
    c:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
    if hui and hui.SkinPopup and hui.layer then
        pcall(hui.SkinPopup, c, 6, nil, hui.layer.L1)
    else
        c:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
        c:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    c:EnableMouse(false)
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel", function(_, delta)
        MRX.ScrollBy(DET.scroll, delta)
    end)
    local stage = CreateFrame("Frame", nil, c)
    stage:SetClipsChildren(true)
    stage:SetFrameLevel(c:GetFrameLevel() + 1)
    stage:Show()
    c.stage = stage
    local canvas = CreateFrame("Frame", nil, stage)
    canvas:SetFrameLevel(stage:GetFrameLevel() + 1)
    c.canvas = canvas
    local tiles = {}
    for n = 1, M.N do
        local t = canvas:CreateTexture(nil, "ARTWORK")
        t:SetTexCoord(0, 1, 0, 1)
        t:Hide()
        tiles[n] = t
    end
    c.tiles = tiles
    local custom = canvas:CreateTexture(nil, "ARTWORK")
    custom:SetTexCoord(0, 1, 0, 1)
    custom:Hide()
    c.custom = custom
    local pins = CreateFrame("Frame", nil, stage)
    pins:SetFrameLevel(stage:GetFrameLevel() + 3)
    c.pins = pins
    Rl.buildPinPool(c)
    for n = 1, #(c.pinBtns or {}) do
        local bt = c.pinBtns[n]
        bt:SetScript("OnClick", function(self)
            local p = self.__p
            local cid = c.__instId
            local Mm = EM.MapM()
            if not (Mm and cid and p and self.__kind == "boss" and p.en) then return end
            if ns.PlaySound then pcall(ns.PlaySound, 1) end
            pcall(Mm.GotoDungeon, cid)
            if Mm.curId == cid then pcall(Mm.Select, p.en) end
        end)
        bt:SetScript("OnEnter", function(self)
            local p = self.__p
            local Mm = EM.MapM()
            if not (Mm and p and self.__kind == "boss") then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            local cr, cg, cb = Mm.BossColor(c.__instId, p.en)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, p.zh or p.en or "", cr, cg, cb, true)
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击查看首领详情"], 0.7, 0.7, 0.7, true)
            GameTooltip:Show()
        end)
        bt:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    c:Hide()
    cards[i] = c
    return c
end

function EM.PaintEmbedMap(c, id, layer, bossSet, pulse, wide)
    local M = EM.MapM()
    local Rl = EM.MapR()
    if not (M and Rl) then return false end
    c.__instId = id
    local aw = wide and (DETAIL_W - 2 * PAD) or DetW()
    local iw = aw - 2 * MAP_EMBED_PAD
    local cw, ch, cx = M.FitBox(iw, MAP_EMBED_H)
    if type(cw) ~= "number" or cw < 40 or type(ch) ~= "number" or ch < 40 then return false end
    c:SetSize(aw, ch + 2 * MAP_EMBED_PAD)
    c.stage:ClearAllPoints()
    c.stage:SetPoint("TOPLEFT", c, "TOPLEFT", MAP_EMBED_PAD + cx, -MAP_EMBED_PAD)
    c.stage:SetSize(cw, ch)
    c.canvas:ClearAllPoints()
    c.canvas:SetAllPoints(c.stage)
    c.pins:ClearAllPoints()
    c.pins:SetAllPoints(c.stage)
    c.cw, c.ch = cw, ch
    c.__uiK = cw / 642
    local fn = Rl.floorNumAt(id, layer)
    Rl.paintArt(c, id, layer, cw, ch)
    Rl.paintArea(c, id, fn, cw, ch)
    Rl.syncPins(c, id, fn, cw, ch)
    local ps = M.PinScale() * (c.__uiK or 1)
    for n = 1, #(c.pinBtns or {}) do
        local bt = c.pinBtns[n]
        if bt:IsShown() and bt.__kind == "boss" and bt.__p and bt.__p.en
            and bossSet[bt.__p.en] then
            local cr, cg, cb = M.BossColor(id, bt.__p.en)
            local asz = M.PIN_SIZE * ps
            if bt.__av then
                M.PaintBossPin(bt.__av, M.BossPinDisplay(id, bt.__p.en), cr, cg, cb, asz)
                if M.PaintBossDim then pcall(M.PaintBossDim, bt.__av, 1) end
            end
            bt.nm:SetText(bt.__p.zh or bt.__p.en or "")
            local fpath = bt.nm:GetFont()
            if type(fpath) ~= "string" then fpath = ns.FONT or "Fonts\\FRIZQT__.TTF" end
            bt.nm:SetFont(fpath, math.floor(14 * ps + 0.5), "OUTLINE")
            bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
            if bt.__glow then
                local g = M.PIN_GLOW_GAIN or 0.85
                bt.__glow:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr * g, cg * g, cb * g))
                bt.__glow:Show()
            end
            if pulse and bt.__ring then
                pcall(M.HighlightPin, bt, 8)
                pulse = false
            end
            local bsz = (M.PIN_SIZE + 8) * ps
            bt:SetSize(bsz, bsz)
        end
    end
    c:Show()
    return true
end

function EM.EmbedPlans(list)
    local M = EM.MapM()
    local Rl = EM.MapR()
    if not (M and Rl) then return nil end
    local byKey, order, seen = {}, {}, {}
    for i = 1, #list do
        local it = list[i]
        local id, en = it.id, it.en
        if id and en and not seen[id .. "#" .. en] and Rl.hasArt(id) then
            seen[id .. "#" .. en] = true
            local pts = M.PosFor(id, en)
            if pts then
                for j = 1, #pts do
                    local idx = M.LayerOf(id, pts[j][3] or 1) or 1
                    local key = id .. "|" .. idx
                    local plan = byKey[key]
                    if not plan then
                        plan = { id = id, layer = idx, bosses = {} }
                        byKey[key] = plan
                        order[#order + 1] = plan
                    end
                    plan.bosses[en] = true
                end
            end
        end
    end
    if #order == 0 then return nil end
    return order
end

function EM.PaintEmbedMaps(plans, wide)
    if type(plans) ~= "table" then return end
    local M = EM.MapM()
    local Rl = EM.MapR()
    if not (M and Rl) then return end
    local n = math.min(#plans, MAP_EMBED_CAP)
    for i = 1, n do
        local plan = plans[i]
        local id, layer = plan.id, plan.layer or 1
        local d = Rl.detailOf(id)
        local title = (d and d.name) or id
        local layers = M.LayersFor(id)
        if layers and #layers > 1 then
            local ftxt = Rl.floorText(id, layer)
            if type(ftxt) == "string" and ftxt ~= "" then title = title .. " · " .. ftxt end
        end
        Head(L["副本地图"] .. " · " .. title)
        local c = EM.EnsureEmbedMap(i)
        if c then
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
            if EM.PaintEmbedMap(c, id, layer, plan.bosses, i == 1, wide) then
                R.y = R.y - (c:GetHeight() or MAP_EMBED_H) - 6
                DET.mapUsed = i
            else
                c:Hide()
            end
        end
    end
end


function EM.EnsureZoneCard(i)
    local cards = DET.zoneCards
    if not cards then
        cards = {}
        DET.zoneCards = cards
    end
    local c = cards[i]
    if c then return c end
    c = CreateFrame("Frame", nil, DET.child, "BackdropTemplate")
    c:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
    if hui and hui.SkinPopup and hui.layer then
        pcall(hui.SkinPopup, c, 6, nil, hui.layer.L1)
    else
        c:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
        c:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    c:EnableMouse(false)
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel", function(_, delta)
        MRX.ScrollBy(DET.scroll, delta)
    end)
    local canvas = CreateFrame("Frame", nil, c)
    canvas:SetFrameLevel(c:GetFrameLevel() + 1)
    c.canvas = canvas
    c.tiles = {}
    c.detTiles = {}
    c.spotBtns = {}
    c:Hide()
    cards[i] = c
    return c
end

function EM.PaintZoneCard(c, zid, mapID, art, list, rec)
    local __pk = tostring(zid) .. "|" .. tostring(mapID) .. "|" .. tostring(#list)
    for k = 1, #list do __pk = __pk .. "|" .. tostring(list[k].x) .. "," .. tostring(list[k].y) end
    if c.__pk == __pk and c.__painted then
        c:Show()
        return true
    end
    c.__pk = __pk
    c.__painted = true
    local texs, lw, lh, tw, th = art[1], art[2], art[3], art[4], art[5]
    local aw = DETAIL_W - 2 * PAD
    local iw = aw - 2 * MAP_EMBED_PAD
    local S = math.min(iw / lw, MAP_EMBED_H / lh)
    local dw, dh = math.floor(lw * S + 0.5), math.floor(lh * S + 0.5)
    if dw < 40 or dh < 40 then return false end
    c:SetSize(aw, dh + 2 * MAP_EMBED_PAD)
    local canvas = c.canvas
    canvas:ClearAllPoints()
    canvas:SetPoint("TOPLEFT", c, "TOPLEFT", MAP_EMBED_PAD + math.floor((iw - dw) / 2), -MAP_EMBED_PAD)
    canvas:SetSize(dw, dh)
    local cols = math.ceil(lw / tw)
    local rows = math.ceil(lh / th)
    local n = 0
    for r = 0, rows - 1 do
        for cc = 0, cols - 1 do
            local f = texs[r * cols + cc + 1]
            if f then
                n = n + 1
                local t = c.tiles[n]
                if not t then
                    t = canvas:CreateTexture(nil, "ARTWORK")
                    c.tiles[n] = t
                end
                local w = math.min(tw, lw - cc * tw)
                local h = math.min(th, lh - r * th)
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", canvas, "TOPLEFT", cc * tw * S, -r * th * S)
                t:SetSize(w * S, h * S)
                t:SetTexture(f)
                t:SetTexCoord(0, w / tw, 0, h / th)
                t:Show()
            end
        end
    end
    for k = n + 1, #c.tiles do c.tiles[k]:Hide() end
    local det = ns.MapDetail and ns.MapDetail[mapID] or nil
    local dn = 0
    if type(det) == "table" then
        for i = 1, #det, 9 do
            local tex = det[i]
            if tex then
                dn = dn + 1
                local t = c.detTiles[dn]
                if not t then
                    t = canvas:CreateTexture(nil, "OVERLAY")
                    t:SetDrawLayer("OVERLAY", 0)
                    c.detTiles[dn] = t
                end
                local dx, dy = det[i + 1], det[i + 2]
                local sw, sh = det[i + 3], det[i + 4]
                local u0, v0, u1, v1 = det[i + 5], det[i + 6], det[i + 7], det[i + 8]
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", canvas, "TOPLEFT", dx * S, dy * S)
                t:SetSize(sw * S, sh * S)
                t:SetTexture(tex)
                if u0 then
                    t:SetTexCoord(u0, u1, v0, v1)
                else
                    t:SetTexCoord(0, 1, 0, 1)
                end
                t:Show()
            end
        end
    end
    for k = dn + 1, #c.detTiles do c.detTiles[k]:Hide() end
    for k = 1, #list do
        local p = list[k]
        local bt = c.spotBtns[k]
        if not bt then
            bt = CreateFrame("Button", nil, canvas)
            bt:SetFrameLevel(canvas:GetFrameLevel() + 2)
            bt:SetSize(22, 22)
            local tex = bt:CreateTexture(nil, "OVERLAY")
            tex:SetAllPoints(bt)
            pcall(tex.SetAtlas, tex, "Waypoint-MapPin-Tracked")
            if not tex:GetTexture() then
                tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
            end
            bt:SetScript("OnClick", function(self)
                local sp = self.__spot
                if sp then MapJump(sp.id, sp.kind, sp.zone, sp.x, sp.y) end
            end)
            bt:SetScript("OnEnter", function(self)
                local sp = self.__spot
                if not sp then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                _G.DF_NS.VisualComp.AddLine(GameTooltip, ZoneName(sp.zone) or "", 1, 0.82, 0, true)
                _G.DF_NS.VisualComp.AddLine(GameTooltip, string.format("%.1f, %.1f", sp.x, sp.y), 0.72, 0.76, 0.85, true)
                GameTooltip:Show()
            end)
            bt:SetScript("OnLeave", function() GameTooltip:Hide() end)
            c.spotBtns[k] = bt
        end
        bt.__spot = { id = rec.id, kind = rec.kind, zone = zid, x = p.x, y = p.y }
        bt:ClearAllPoints()
        bt:SetPoint("CENTER", canvas, "TOPLEFT", dw * (p.x / 100), -dh * (p.y / 100))
        bt:Show()
    end
    for k = #list + 1, #c.spotBtns do c.spotBtns[k]:Hide() end
    c:Show()
    return true
end

function EM.PaintZoneMaps(rec, pts)
    if type(pts) ~= "table" or #pts == 0 then return end

    local function UiMapOfZone(zid)
        local Z = ZDB()
        if Z and type(Z.GetUiMapIdByAreaId) == "function" then
            local ok, v = pcall(Z.GetUiMapIdByAreaId, Z, zid)
            if ok and type(v) == "number" and v > 0 then return v end
        end
        return nil
    end

    local function ZoneArt(mapID)
        if not mapID then return nil end
        local cache = EM.__zoneArt
        if not cache then cache = {}; EM.__zoneArt = cache end
        local hit = cache[mapID]
        if hit ~= nil then
            if hit == false then return nil end
            return hit[1], hit[2], hit[3], hit[4], hit[5]
        end
        if not (C_Map and C_Map.GetMapArtLayerTextures and C_Map.GetMapArtLayers) then return nil end
        local layer, texs
        local ok, l = pcall(C_Map.GetMapArtLayers, mapID)
        if ok and type(l) == "table" and type(l[1]) == "table" then layer = l[1] end
        local ok2, r = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
        if ok2 and type(r) == "table" then texs = r end
        local lw = layer and tonumber(layer.layerWidth) or 0
        local lh = layer and tonumber(layer.layerHeight) or 0
        local tw = layer and tonumber(layer.tileWidth) or 256
        local th = layer and tonumber(layer.tileHeight) or 256
        if not (texs and #texs > 0 and lw > 0 and lh > 0 and tw > 0 and th > 0) then
            cache[mapID] = false
            return nil
        end
        cache[mapID] = { texs, lw, lh, tw, th }
        return texs, lw, lh, tw, th
    end

    local byZone, zorder = {}, {}
    for i = 1, #pts do
        local p = pts[i]
        local arr = byZone[p.zone]
        if not arr then
            arr = {}
            byZone[p.zone] = arr
            zorder[#zorder + 1] = p.zone
        end
        arr[#arr + 1] = p
    end
    if #zorder == 0 then return end
    table.sort(zorder, function(a, b)
        local ca, cb = #byZone[a], #byZone[b]
        if ca ~= cb then return ca > cb end
        return a < b
    end)
    local wide = (DET.reserve or 0) > 0
    local shown = 0
    for i = 1, #zorder do
        if shown >= ZONE_CAP then break end
        local zid = zorder[i]
        local mapID = UiMapOfZone(zid)
        local art = mapID and { ZoneArt(mapID) } or nil
        if art and art[1] then
            local arr = byZone[zid]
            local list = {}
            for k = 1, math.min(#arr, ZONE_MAX_PINS) do list[k] = arr[k] end
            if wide and R.y > -192 then R.y = -192 end
            Head(L["区域地图"] .. " · " .. (ZoneName(zid) or tostring(zid))
                .. string.format(L[" · %d 处刷新"], #arr))
            local c = EM.EnsureZoneCard(shown + 1)
            if c then
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, R.y)
                if EM.PaintZoneCard(c, zid, mapID, art, list, rec) then
                    R.y = R.y - (c:GetHeight() or MAP_EMBED_H) - 6
                    DET.zoneUsed = shown + 1
                    shown = shown + 1
                else
                    c:Hide()
                end
            end
        end
    end
end

local TITLE_CHIP_TOP = -12

local function PaintTitleTag(rec)
    for i = 1, #(DET.titleTags or {}) do DET.titleTags[i]:Hide() end
    if not (rec and rec.kind == "quest") then return end
    local text, ink = QuestTagOf(rec.id)
    if not text then return end
    local c = DET.titleTags[1]
    if not c then return end
    if hui and hui.PaintSolidChip then
        pcall(hui.PaintSolidChip, c, text, ink)
    elseif c.t then
        c.t:SetText(text)
    end
    local tw = DET.title:GetStringWidth()
    if type(tw) ~= "number" or tw <= 0 then tw = 80 end
    local maxX = DETAIL_W - 2 * PAD - 8
    local x = PAD + math.min(tw, maxX) + 8
    local cw = c:GetWidth() or 40
    if type(cw) ~= "number" or cw <= 0 then cw = 40 end
    if x + cw > DETAIL_W - PAD then x = DETAIL_W - PAD - cw end
    if x < PAD then x = PAD end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        DET.title:SetWidth(DetW()-cw-16)
        x = PAD + DetW() - 8 - cw
    end
    local th = DET.title:GetHeight()
    if type(th) ~= "number" or th <= 0 then th = 22 end
    local ch = c:GetHeight() or hui.ChipH and hui.ChipH(14) or 14
    if type(ch) ~= "number" or ch <= 0 then ch = 14 end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then th = 18 end
    local y = TITLE_CHIP_TOP - (th - ch) / 2
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", DET.child, "TOPLEFT", x, y)
    c:Show()
end

local function EnsureNpcModelCard()
    local child = DET.child
    if not child then return nil end
    local c = DET.modelCard
    if c and c:GetParent() == child then
        return c
    end
    c = CreateFrame("Frame", nil, child, "BackdropTemplate")
    c:SetSize(MODEL_W, MODEL_H)
    c:SetPoint("TOPRIGHT", child, "TOPRIGHT", MODEL_R, MODEL_TOP)
    c:SetFrameLevel((child:GetFrameLevel() or 1) + 1)
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    c:SetBackdropColor(0, 0, 0, 0)
    c:SetBackdropBorderColor(0, 0, 0, 0)
    if hui and hui.BuildRoundedBG then
        hui.BuildRoundedBG(c, 6, hui.layer and hui.layer.L1, "both", true, 1)
    else
        c:SetBackdropColor(1, 1, 1, 0.03)
        c:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    local m = CreateFrame("PlayerModel", nil, c)
    m:EnableMouse(false)
    m:EnableMouseWheel(false)
    if m.SetKeepModelOnHide then m:SetKeepModelOnHide(true) end
    m:SetPoint("TOPLEFT", c, "TOPLEFT", 6, -6)
    m:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -6, 6)
    m:Hide()
    c.model = m
    c:Hide()
    DET.modelCard = c
    return c
end

local function NpcModelProbe(m)
    local ok, v = pcall(m.GetDisplayInfo, m)
    return (ok and type(v) == "number" and v ~= 0) or false
end

local function NpcModelApply(m, id, disp)
    if m.ClearModel then pcall(m.ClearModel, m) end
    if disp and type(m.SetDisplayInfo) == "function" then
        pcall(m.SetDisplayInfo, m, disp)
    else
        pcall(m.SetCreature, m, id)
    end
    pcall(m.SetRotation, m, math.rad(-15))
end

local function NpcModelFail(c, id)
    DET.modelFail = id
    DET.reserve = 0
    if c then c:Hide() end
    if QS.PaintDetail then QS.PaintDetail() end
end

local function NpcModelLateCheck(c, id, disp)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    local m = c and c.model
    if not m then return end
    for i = 1, #MODEL_LATE do
        C_Timer.After(MODEL_LATE[i], function()
            if not (c:IsShown() and c.__npc == id and c.__disp == disp) then return end
            if ns.ForeverSkin and ns.ForeverSkin.IsActive() and not QS.page:IsVisible() then
                c.__npc, c.__disp = nil, nil
                return
            end
            if NpcModelProbe(m) then return end
            if i < #MODEL_LATE then
                NpcModelApply(m, id, disp)
            else
                c.__npc, c.__disp = nil, nil
                NpcModelFail(c, id)
            end
        end)
    end
end

local function BossModelDisp(id)
    local b = BossNpcTable()[id]
    if not (b and b.dungeonId and b.nameEn) then return nil end
    local row = ns.BossModelDisplay and ns.BossModelDisplay[b.dungeonId]
    local disp = row and tonumber(row[b.nameEn]) or nil
    return disp
end

local function PaintNpcModel(id, kind)
    local c = EnsureNpcModelCard()
    if not c or not c.model then return end
    if kind ~= "npc" or DET.modelFail == id then
        c.__npc, c.__disp = nil, nil
        c:Hide()
        return
    end
    local disp = BossModelDisp(id)
    c:Show()
    local m = c.model
    m:Show()
    if c.__npc ~= id or c.__disp ~= disp then
        c.__npc, c.__disp = id, disp
        NpcModelApply(m, id, disp)
        NpcModelLateCheck(c, id, disp)
    end
end

local function HideNpcModel()
    DET.reserve = 0
    local c = DET.modelCard
    if c then
        c.__npc, c.__disp = nil, nil
        c:Hide()
    end
end

local function NpcReserveFor(rec)
    if rec and rec.kind == "npc" and DET.modelFail ~= rec.id then
        DET.reserve = MODEL_W + MODEL_GAP
    else
        DET.reserve = 0
    end
end

local function ResetDetail()
    HideNpcModel()
    DET.title:SetWidth(DETAIL_W - 2 * PAD - 8)
    DET.meta:SetWidth(DETAIL_W - 2 * PAD - 8)
    if DET.__dfWrap then DET.title:SetWordWrap(false); DET.__dfWrap = nil end
    DET.title:SetText(L["选择一个条目"])
    DET.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TITLE)))
    for i = 1, #(DET.titleTags or {}) do DET.titleTags[i]:Hide() end
    DET.meta:SetText("")
    for i = 1, #DET.heads do DET.heads[i]:Hide() end
    for i = 1, #DET.bodies do DET.bodies[i]:Hide() end
    for i = 1, #(DET.dividers or {}) do DET.dividers[i]:Hide() end
    if DET.itemIcon then DET.itemIcon:Hide() end
    if DET.itemBtn then DET.itemBtn:Hide() end
    if DET.itemName then DET.itemName:Hide() end
    if DET.itemPrice then DET.itemPrice:Hide() end
    if DET.questBtn then DET.questBtn:Hide() end
    HiddenFrom(DET.npcRows, 1)
    HiddenFrom(DET.entRows or {}, 1)
    for i = 1, #(DET.cards or {}) do DET.cards[i]:Hide() end
    for i = 1, #(DET.mapCards or {}) do DET.mapCards[i]:Hide() end
    for i = 1, #(DET.zoneCards or {}) do DET.zoneCards[i]:Hide() end
    if MRX.zfHost then MRX.zfHost:Hide() end
    DET.mapUsed = 0
    DET.zoneUsed = 0
    for i = 1, #REWCHIP do REWCHIP[i]:Hide() end
    DET.note:SetText(L["左侧输入关键词，点任意一条结果查看详情与位置"])
    DET.note:Show()
    DET.child:SetHeight(160)
    DET.scroll:SetVerticalScroll(0)
end

local function PaintQuestDetail(rec)
    local id = rec.id

    DET.meta:SetText("")
    LayoutChips()

    local qrec = QuestRec(id) or {}
    local apiDesc, apiObjs = "", ""
    if DG then
        if type(DG.QuestObjectives) == "function" then
            local ok, v = pcall(DG.QuestObjectives, id)
            if ok then apiObjs = TextOf(v) end
        end
        if type(DG.QuestDescription) == "function" then
            local ok, v = pcall(DG.QuestDescription, id)
            if ok then apiDesc = TextOf(v) end
        end
        if type(DG.AskQuestData) == "function" then pcall(DG.AskQuestData, id) end
    end

    local lv = QuestLevelOf(id)
    local needLv = tonumber(FieldOf(id, "quest", "requiredLevel")) or 0
    if needLv <= 0 then
        local x = ns.QuestExtra and ns.QuestExtra[id]
        if type(x) == "table" and type(x[6]) == "number" then needLv = x[6] end
    end

    local descText = TextOf(qrec.Description)
    if descText == "" then descText = apiDesc end

    local dbObj = TextOf(qrec.objectivesText)
    local objText = apiObjs
    if objText == "" then objText = dbObj end
    if objText == descText then objText = "" end
    if objText == "" and descText == "" then objText = L["客户端未收录这个任务的目标文本"] end

    Begin(DET.questTop or -48)

    Divider()

    if descText ~= "" then
        Head(L["任务说明"])
        Body(descText)
        Divider()
    end

    local lvHex = HEX_GOLD
    if DG and type(DG.DifficultyColor) == "function" and type(DG.Hex) == "function" and lv > 0 then
        local c = DG.DifficultyColor(lv)
        if c then lvHex = DG.Hex(c) end
    end
    local lvSeg
    if needLv > 0 then
        lvSeg = HEX_GOLD .. string.format(L["%d 级可接"], needLv) .. "|r"
    else
        lvSeg = HEX_GREY .. L["不限"] .. "|r"
    end
    if lv > 0 then
        lvSeg = lvSeg .. " · " .. lvHex .. string.format(L["任务等级 Lv%s"], tostring(lv)) .. "|r"
    end
    local infoTxt = HEX_GREY .. L["可接等级"] .. "：|r" .. lvSeg
    local diff = DiffText(lv, needLv)
    if diff ~= "" then
        infoTxt = infoTxt .. "  " .. HEX_GREY .. L["任务难度"] .. "：|r" .. diff
    end
    Body(infoTxt, C_MAIN, 4)

    local fac, facInk = L["双阵营共有"], nil
    local rmask = tonumber(qrec.requiredRaces) or 0
    local DBX = QDB()
    local rk = DBX and type(DBX.raceKeys) == "table" and DBX.raceKeys or nil
    if rmask > 0 then
        if rk and rk.ALL_ALLIANCE and rmask == rk.ALL_ALLIANCE then
            fac, facInk = L["联盟专属"], DG and DG.C_FAC_A or nil
        elseif rk and rk.ALL_HORDE and rmask == rk.ALL_HORDE then
            fac, facInk = L["部落专属"], DG and DG.C_FAC_H or nil
        else
            local rs = RaceStr(rmask)
            if rs then fac = rs end
        end
    else
        local x = ns.QuestExtra and ns.QuestExtra[id]
        local side = type(x) == "table" and x[4] or nil
        if side == "A" then
            fac, facInk = L["联盟专属"], DG and DG.C_FAC_A or nil
        elseif side == "H" then
            fac, facInk = L["部落专属"], DG and DG.C_FAC_H or nil
        end
    end
    local facTxt = fac
    if facInk then facTxt = InkHex(facInk) .. fac .. "|r" end
    Body(HEX_GREY .. L["阵营"] .. "：|r" .. facTxt, C_MAIN, 4)

    local cls = ClassStr(qrec.requiredClasses)
    if cls then
        Body(HEX_GREY .. L["职业"] .. "：|r" .. cls, C_MAIN, 4)
    end
    local function FactionLabel(fid)
        local fidn = tonumber(fid)
        if not fidn then return nil end
        if type(C_Reputation) == "table" and type(C_Reputation.GetFactionDataByID) == "function" then
            local okf, d = pcall(C_Reputation.GetFactionDataByID, fidn)
            if okf and type(d) == "table" and type(d.name) == "string" and d.name ~= "" then return d.name end
        end
        return nil
    end

    local repTxt
    if qrec.IsRepeatable then
        repTxt = L["可重复"]
    else
        local DBY = QDB()
        if DBY and type(DBY.RepeatableOf) == "function" then
            local okr, rv = pcall(DBY.RepeatableOf, qrec.questFlags, qrec.specialFlags)
            if okr and type(rv) == "string" then repTxt = rv end
        end
    end
    if repTxt then
        Body(HEX_GREY .. L["重复"] .. "：|r" .. repTxt, C_MAIN, 4)
    end

    if type(qrec.requiredSkill) == "table" and #qrec.requiredSkill >= 2 then
        Body(HEX_GREY .. L["需要专业"] .. "：|r" .. string.format("%s %d", tostring(qrec.requiredSkill[1]), tonumber(qrec.requiredSkill[2]) or 0), C_MAIN, 4)
    end
    if type(qrec.requiredMinRep) == "table" and #qrec.requiredMinRep >= 2 then
        local fn = FactionLabel(qrec.requiredMinRep[1]) or tostring(qrec.requiredMinRep[1])
        Body(HEX_GREY .. L["需要声望"] .. "：|r" .. string.format("%s %d", fn, tonumber(qrec.requiredMinRep[2]) or 0), C_MAIN, 4)
    end
    if type(qrec.requiredMaxRep) == "table" and #qrec.requiredMaxRep >= 2 then
        local fx = FactionLabel(qrec.requiredMaxRep[1]) or tostring(qrec.requiredMaxRep[1])
        Body(HEX_GREY .. L["声望上限"] .. "：|r" .. string.format("%s %d", fx, tonumber(qrec.requiredMaxRep[2]) or 0), C_MAIN, 4)
    end

    local stRec = qrec.Starts
    local sNpc = IdList(stRec and stRec.NPC)
    local sObj = IdList(stRec and stRec.GameObject)
    local sItem = IdList(stRec and stRec.Item)
    local fNpc, fObj = {}, {}
    local fiRec = qrec.Finisher
    if type(fiRec) == "table" then
        fNpc = IdList(fiRec.NPC)
        fObj = IdList(fiRec.GameObject)
    end
    if #sNpc == 0 and #sObj == 0 and #sItem == 0 then
        local s1 = FieldOf(id, "quest", "startedBy")
        if type(s1) == "table" then sNpc = IdList(s1[1]) end
    end
    if #fNpc == 0 and #fObj == 0 then
        local f1 = FieldOf(id, "quest", "finishedBy")
        if type(f1) == "table" then fNpc = IdList(f1[1]) end
    end

    local hasStart = (#sNpc + #sObj + #sItem) > 0
    local hasFinish = (#fNpc + #fObj) > 0
    if hasStart or hasFinish then
        Divider()
        local ents, seen = {}, {}
        local function AddEnt(pid, pk, st, fn)
            local key = pk .. ":" .. pid
            local e = seen[key]
            if not e then
                e = { pid = pid, pk = pk }
                seen[key] = e
                ents[#ents + 1] = e
            end
            if st then e.s = true end
            if fn then e.f = true end
        end
        for i = 1, math.min(#sNpc, 4) do AddEnt(sNpc[i], "npc", true, false) end
        for i = 1, math.min(#sObj, 4) do AddEnt(sObj[i], "object", true, false) end
        for i = 1, math.min(#sItem, 4) do AddEnt(sItem[i], "item", true, false) end
        for i = 1, math.min(#fNpc, 4) do AddEnt(fNpc[i], "npc", false, true) end
        for i = 1, math.min(#fObj, 4) do AddEnt(fObj[i], "object", false, true) end
        for i = 1, #ents do
            local e = ents[i]
            local role
            if e.s and e.f then
                role = L["起始"] .. " · " .. L["结束："]
            elseif e.s then
                role = L["起始："]
            else
                role = L["结束："]
            end
            local specs = {}
            if e.pk == "npc" or e.pk == "object" then
                local sKey, fKey = "此 NPC 还可以开启以下任务", "此 NPC 还可以交付以下任务"
                if e.pk == "object" then
                    sKey, fKey = "此物体还可以开启以下任务", "此物体还可以交付以下任务"
                end
                if e.s then
                    local sp = AlsoSpec(e.pid, e.pk, id, sKey, "questStarts")
                    if sp then specs[#specs + 1] = sp end
                end
                if e.f then
                    local sp = AlsoSpec(e.pid, e.pk, id, fKey, "questEnds")
                    if sp then specs[#specs + 1] = sp end
                end
            end
            if #specs == 0 then specs = nil end
            DET.EntityRow(e.pid, e.pk, role, specs)
            if specs then
                for j = 1, #specs do DET.AlsoRows(specs[j]) end
            end
        end
    end

    local preOne = IdList(qrec.preQuestSingle)
    local preAll = IdList(qrec.preQuestGroup)
    local preChain = nil
    if #preOne + #preAll > 0 then
        preChain = CollectPre(id)
    end
    local fol = CollectNext(id)
    local hasPre = preChain and #preChain > 0
    local hasFol = #fol > 0
    if hasPre or hasFol then
        Divider()
        Head(L["任务链"])
        if #preAll > 0 then
            Line({ text = L["需全部完成"], ink = C_SUB })
        end
        if hasPre then
            for i = 1, #preChain do QuestCardRow(preChain[i], 0) end
        end
        QuestCardRow(id, 0, nil, true)
        for i = 1, #fol do QuestCardRow(fol[i], 0) end
    end

    local rew = ns.QuestRewards and ns.QuestRewards[id] or nil
    local hasRew = (type(rew) == "table" and #rew >= 2)
    if objText ~= "" or hasRew then
        Divider()
        if objText ~= "" then
            Head(L["任务需求"])
            Body(objText)
        end
        if hasRew then
            Head(L["任务奖励"])
            R.rw = #rew - 1
            R.y = R.y - PaintRewChips(rew, R.y)
            ScheduleRewardsRepaint(id, rew)
        end
    end

    End()
end

local function PlaceInfoText(id, kind)
    local parts = {}
    if kind == "npc" then
        local mn = tonumber(FieldOf(id, "npc", "minLevel")) or 0
        local mx = tonumber(FieldOf(id, "npc", "maxLevel")) or 0
        if mn > 0 then
            if mx > mn then
                parts[#parts + 1] = string.format(L["等级 %d - %d"], mn, mx)
            else
                parts[#parts + 1] = string.format(L["等级 %d"], mn)
            end
        end
        local mh = tonumber(FieldOf(id, "npc", "minLevelHealth")) or 0
        local xh = tonumber(FieldOf(id, "npc", "maxLevelHealth")) or 0
        if mh > 0 then
            if xh > mh then
                parts[#parts + 1] = L["生命"] .. string.format(" %d - %d", mh, xh)
            else
                parts[#parts + 1] = L["生命"] .. string.format(" %d", mh)
            end
        end
        local fa = FieldOf(id, "npc", "friendlyToFaction")
        local txt = L["未收录"]
        if fa == "AH" then
            txt = L["双方阵营"]
        elseif fa == "A" then
            txt = L["联盟"]
        elseif fa == "H" then
            txt = L["部落"]
        end
        parts[#parts + 1] = L["阵营"] .. "：" .. txt
    end
    return table.concat(parts, " · ")
end

local PaintPlaceDetailStep
local function PaintPlaceDetail(rec)
    local id, kind = rec.id, rec.kind
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local pts = SpawnsOf(id, kind)
    local boss = kind == "npc" and BossNpcTable()[id] or nil

    local zoneTxt = L["未知区域"]
    if boss and boss.dungeon then zoneTxt = boss.dungeon end
    if #pts > 0 then zoneTxt = ZoneName(pts[1].zone) or zoneTxt end
    local meta = KindText(kind) .. " · " .. zoneTxt
    if boss then meta = meta .. " · " .. L["地下城"] end
    if #pts > 0 then meta = meta .. string.format(L[" · %d 处刷新"], #pts) end
    meta = meta .. " · " .. string.format(L["编号 %d"], id)
    DET.meta:SetText(meta)

    if boss then
        DetChip(1, L["地下城"], SRC_INK.dungeon)
    else
        DetChip(1, nil, nil)
    end
    LayoutChips()

    local __pmGen = (DET.__pmGen or 0) + 1
    DET.__pmGen = __pmGen
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, function()
            if native and (QS.sel ~= rec or not QS.page:IsVisible()) then return end
            if DET.__pmGen == __pmGen then pcall(PaintNpcModel, id, kind) end
        end)
    else
        pcall(PaintNpcModel, id, kind)
    end

    Begin()

    local infoTxt = PlaceInfoText(id, kind)
    if infoTxt ~= "" then Body(infoTxt, C_SUB) end

    if #pts == 0 then
        Head(L["刷新位置"] .. "：" ..
            ((boss and boss.dungeon) or L["没有收录刷新位置"]))
    else
        Head(L["刷新位置"])
    end
    DET.__ppGen = (DET.__ppGen or 0) + 1
    DET.__pp = { gen = DET.__ppGen, rec = rec, id = id, kind = kind, pts = pts, boss = boss, i = 0, stage = 0,
        native = native }
    PaintPlaceDetailStep()
end

function PaintPlaceDetailStep()
    local st = DET.__pp
    if not st then return end
    if st.gen ~= DET.__ppGen then DET.__pp = nil return end
    if st.native and (QS.sel ~= st.rec or not QS.page:IsVisible()) then DET.__pp = nil; return end
    local rec, id, kind, pts, boss = st.rec, st.id, st.kind, st.pts, st.boss
    local __t0 = debugprofilestop and debugprofilestop() or 0
    local function __yield()
        if debugprofilestop and (debugprofilestop() - __t0) >= 1.2 then
            if C_Timer and type(C_Timer.After) == "function" then
                -- 换肤会重建当前详情，上一批定时器不能接着画新选中的条目。
                local resume = PaintPlaceDetailStep
                if st.native then
                    resume = function() if DET.__pp == st then PaintPlaceDetailStep() end end
                end
                C_Timer.After(0,resume)
            else
                PaintPlaceDetailStep()
            end
            return true
        end
        return false
    end
    if st.stage == 0 then
        local maxI = math.min(#pts, 10)
        while st.i < maxI do
            st.i = st.i + 1
            local p = pts[st.i]
        Line({
            id = id, kind = kind, ink = C_MAIN,
            text = ZoneName(p.zone) or L["未知区域"],
            sub = string.format("%.1f, %.1f", p.x, p.y),
            zone = p.zone, x = p.x, y = p.y, map = true,
        })
            if __yield() then return end
        end
        st.i = 0
        st.stage = 1
    end
    if st.stage == 1 then
    if boss and boss.dungeonId then
        local plans = EM.EmbedPlans({ { id = boss.dungeonId, en = boss.nameEn } })
        if not plans then
            local Mm = EM.MapM()
            local Rl = EM.MapR()
            if Mm and Rl and Rl.hasArt(boss.dungeonId) then
                plans = { { id = boss.dungeonId, layer = Mm.EntryLayer(boss.dungeonId) or 1, bosses = {} } }
            end
        end
        if plans then
            local wide = (DET.reserve or 0) > 0
            if wide and R.y > -192 then R.y = -192 end
            EM.PaintEmbedMaps(plans, wide)
        end
    end

        st.stage = 2
    end
    if st.stage == 2 then
    if not boss then
        EM.PaintZoneMaps(rec, pts)
    end

        st.stage = 3
    end
    if st.stage == 3 then
        if kind == "npc" and type(MRX.VendorItems) == "function" then
            local items = MRX.VendorItems(id)
            local total = type(items) == "table" and #items or 0
            if total > 0 then
                local tag = "sell:" .. id
                local open = ALSO_OPEN[tag] == true
                local foldable = total > 2
                local cap = math.min(total, 160)
                local list = {}
                for i = 1, cap do
                    local iid = items[i]
                    local inm = NameOf(iid, "item")
                    if type(inm) ~= "string" or inm == "" then inm = string.format(L["条目 #%d"], iid) end
                    local kt = ItemKindText(iid)
                    list[#list + 1] = { id = iid, name = inm, kindText = kt or L["物品"] }
                end
                table.sort(list, function(a, b)
                    local ka, kb = tostring(a.kindText), tostring(b.kindText)
                    if ka ~= kb then return ka < kb end
                    return tostring(a.name) < tostring(b.name)
                end)
                local shown = cap
                if foldable and not open then shown = math.min(2, cap) end
                if foldable then
                    local hint = open and L["点击收起"] or L["点击展开"]
                    Head(L["出售物品"] .. string.format(L[" · %d 个"], total) .. " · " .. hint, function()
                        ALSO_OPEN[tag] = not open
                        QS.PaintDetail()
                    end)
                else
                    Head(L["出售物品"] .. string.format(L[" · %d 个"], total))
                end
                local rows = {}
                for i = 1, shown do
                    local it = list[i]
                    local iid, inm = it.id, it.name
                    rows[#rows + 1] = {
                        id = iid, name = inm, icon = MRX.ItemIcon and MRX.ItemIcon(iid) or nil,
                        onClick = (function()
                            if type(QS.OpenAt) == "function" then pcall(QS.OpenAt, iid, "item", inm) end
                        end),
                    }
                end
                TB.SoldItems(rows)
                if total > cap then
                    Line({ text = string.format(L["另有 %d 个"], total - cap), ink = C_SUB, indent = 16 })
                end
            end
        end
        st.stage = 4
    end
    if st.stage == 4 then
        local starts = QuestIdList(id, kind, "questStarts")
        local ends = QuestIdList(id, kind, "questEnds")
        if #starts > 0 then
            Head(L["起始的任务"] .. string.format(L[" · %d 个"], #starts))
            for i = 1, math.min(#starts, 8) do
                QuestLinkLine(starts[i], 0)
                if __yield() then return end
            end
        end
        if #ends > 0 then
            Head(L["可交付的任务"] .. string.format(L[" · %d 个"], #ends))
            for i = 1, math.min(#ends, 8) do
                QuestLinkLine(ends[i], 0)
                if __yield() then return end
            end
        end
        st.stage = 5
    end
    End()
    DET.__pp = nil
end

local ICON_SZ = 34

local function ScheduleItemRepaint(id)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    DET.itemWait = (DET.itemWait or 0) + 1
    local n = DET.itemWait
    local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    local function check(tries)
        if DET.itemId ~= id or n ~= DET.itemWait then return end
        local ok, nm = false, nil
        if type(gi) == "function" then ok, nm = pcall(gi, id) end
        if ok and type(nm) == "string" and nm ~= "" then
            if QS.sel and QS.sel.kind == "item" and QS.sel.id == id then QS.PaintDetail() end
            return
        end
        if DG and type(DG.RequestItem) == "function" then pcall(DG.RequestItem, id) end
        if tries > 0 then C_Timer.After(0.4, function() check(tries - 1) end) end
    end
    C_Timer.After(0.4, function() check(10) end)
end

local function ItemIcon(id)
    local f = C_Item and C_Item.GetItemIconByID
    if type(f) == "function" then
        local ok, v = pcall(f, id)
        if ok and v ~= nil and v ~= "" then return v end
    end
    local info = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(info) == "function" then
        local ok, v = pcall(info, id)
        if ok and v ~= nil and v ~= "" then return v end
    end
    return nil
end

MRX.ItemIcon = ItemIcon

ItemTip = function(self, id)
    if not id then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local link = DG and type(DG.ItemLink) == "function" and select(2, pcall(DG.ItemLink, id)) or nil
    local hl = (type(link) == "string" and link ~= "") and link or ("item:" .. tostring(id) .. ":0:0:0:0:0:0:0")
    GameTooltip:ClearLines()
    local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, hl)
    if not ok and GameTooltip.SetItemByID then
        pcall(GameTooltip.SetItemByID, GameTooltip, id)
    end
    GameTooltip:Show()
    if DG and type(DG.RequestItem) == "function" then pcall(DG.RequestItem, id) end
end

function MRX.ZoneQuestSourceText(qid, row)
    if type(row) == "table" and type(row[5]) == "string" and row[5] ~= "" then return row[5] end
    local qrec = QuestRecM(qid)
    local sn = qrec and qrec.startedByNpc
    if type(sn) == "table" and #sn > 0 then
        local nm = NameOf(tonumber(sn[1]) or 0, "npc")
        if nm then return nm end
    end
    local si = qrec and qrec.startedByItem
    if type(si) == "table" and #si > 0 then
        local nm = NameOf(tonumber(si[1]) or 0, "item")
        if nm then return nm end
    end
    return nil
end

function MRX.ZoneQuestStatus(qid)
    local st = StatusOf(qid)
    if st == "done" then return L["已完成"], INK_DONE end
    if st == "act" then return L["进行中"], INK_ACT end
    return L["未接取"], INK_NEUTRAL
end

function MRX.ZoneItemBtn(r, i)
    r.ib = r.ib or {}
    local b = r.ib[i]
    if b then return b end
    b = CreateFrame("Button", nil, r)
    b:SetSize(16, 16)
    b:SetFrameLevel((r:GetFrameLevel() or 1) + 3)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b:SetScript("OnEnter", function(self)
        if self.__iid then ItemTip(self, self.__iid) end
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r.ib[i] = b
    return b
end

function TB.ZoneQuestHead()
    R.ri = R.ri + 1
    local probe = NpcRow(R.ri)
    R.ri = R.ri - 1
    local function mw(text)
        probe.name:SetText(text or "")
        local w = probe.name:GetStringWidth()
        if type(w) ~= "number" or w <= 0 then w = 60 end
        return w
    end
    local stW = math.max(mw(L["已完成"]), mw(L["进行中"]), mw(L["未接取"]), mw(L["完成情况"]))
    stW = math.ceil(stW) + 12
    local rwW = math.max(mw(L["经验"]) + 4, 48)
    local itW = math.max(mw(L["物品奖励"]) + 4, 16 * 4 + 4)
    local srcW = math.max(mw(L["来源"]) + 4, 90)
    local head = TB.Layout({
        { t = L["任务名"], w = 120 },
        { t = L["完成情况"], w = stW },
        { t = L["经验"], w = rwW },
        { t = L["物品奖励"], w = itW },
        { t = L["来源"], w = srcW },
    }, DetW(), false)
    TB.Head(head, false)
    return head
end

function TB.ResetZoneRow(r)
    if r.__dfTip then QS.HideRowTip(r) end
    r.__dfZoneW, r.__dfClassCount, r.__dfOverflow = nil, nil, nil
end

function TB.ShowClippedRow(r)
    if not (r.__dfOverflow or r.name:IsTruncated() or r.pos:IsTruncated()
        or (r.c3:IsShown() and r.c3:IsTruncated()) or (r.c4:IsShown() and r.c4:IsTruncated())
        or (r.c5:IsShown() and r.c5:IsTruncated())) then return end
    local tip = _G.GameTooltip
    tip:SetOwner(r,"ANCHOR_RIGHT")
    tip:SetText(r.name:GetText() or "",1,0.82,0,1,true)
    local function add(text)
        if text and text ~= "" then tip:AddLine(text,1,1,1,true) end
    end
    for i = 1, r.__dfClassCount or 0 do add(r.bclss[i].t:GetText()) end
    if r.bprof and r.bprof:IsShown() then add(r.bprof.t:GetText()) end
    if r.bside and r.bside:IsShown() then add(r.bside.t:GetText()) end
    for _, fs in ipairs({r.pos,r.c3,r.c4,r.c5}) do
        if fs:IsShown() and fs:IsTruncated() then add(fs:GetText()) end
    end
    r.__dfTip = true
    tip:Show()
end

-- 区域任务按固定行高分批绘制。标记只用任务列的空间，放不下的职业由提示补全。
function TB.FitZoneRow(r,native)
    local width = r.__dfZoneW
    if not width then return end
    local count = r.__dfClassCount
    local prof = r.bprof and r.bprof:IsShown() and r.bprof
    local side = r.bside and r.bside:IsShown() and r.bside
    r.__dfOverflow = nil
    local n = count
    if native then
        local room = width
        if prof then room = room - prof:GetWidth() - 5 end
        if side then room = room - side:GetWidth() - 5 end
        for i = 1, count do
            local remaining = room - r.bclss[i]:GetWidth() - 5
            if remaining < 70 then n = i - 1; r.__dfOverflow = true; break end
            room = remaining
        end
        r.name:SetWidth(math.max(1,room))
    else
        r.name:SetWidth(width)
    end
    local x = r.name:GetStringWidth()
    if not x or x <= 0 then x = 60 end
    if native then x = math.min(x, r.name:GetWidth()) end
    x = x + 6
    for i = 1, count do
        local c = r.bclss[i]
        c:SetShown(i <= n)
        if i <= n then
            c:SetPoint("LEFT",r,"LEFT",x,0)
            x = x + c:GetWidth() + 4
        end
    end
    if prof then
        prof:SetPoint("LEFT",r,"LEFT",x,0)
        x = x + prof:GetWidth() + 4
    end
    if side then side:SetPoint("LEFT",r,"LEFT",x,0) end
end

function TB.ZoneQuestRow(v, head)
    local stTxt, stInk = v.st, v.stInk
    if not stTxt then stTxt, stInk = MRX.ZoneQuestStatus(v.id) end
    local r = TB.Row({
            { t = v.nameText or "", c = C_MAIN, x = head[1].x, w = head[1].w },
            { t = stTxt, c = stInk, x = head[2].x, w = head[2].w },
            { t = v.rw or "—", c = C_SUB, x = head[3].x, w = head[3].w },
            { t = "", c = C_SUB, x = head[4].x, w = head[4].w },
            { t = v.src or "—", c = C_SUB, x = head[5].x, w = head[5].w },
        }, { id = v.id, kind = "quest" })
        local n = math.min(#(v.items or {}), 4)
        for k = 1, 4 do
            local b = MRX.ZoneItemBtn(r, k)
            if k <= n then
                local iid = v.items[k]
                b.__iid = iid
                b.icon:SetTexture(ItemIcon(iid) or "Interface\\Icons\\INV_Misc_QuestionMark")
                b:ClearAllPoints()
                b:SetPoint("LEFT", r, "LEFT", head[4].x + (k - 1) * 17, 0)
                b:Show()
            else
                b.__iid = nil
                b:Hide()
            end
        end
        local clss = v.cls
        if type(clss) == "string" then clss = { clss } end
        r.bclss = r.bclss or {}
        local bci = 0
        if type(clss) == "table" and hui and hui.MakeSolidChip then
            for ci = 1, #clss do
                local cn = clss[ci]
                if cn ~= "" then
                    bci = bci + 1
                    local c = r.bclss[bci]
                    if not c then
                        c = hui.MakeSolidChip(r, (r:GetFrameLevel() or 1) + 2, hui.ChipH(14))
                        r.bclss[bci] = c
                    end
                    local cink = C_GOLD
                    if DG and type(DG.QClassColor) == "function" then cink = DG.QClassColor(cn) end
                    hui.PaintSolidChip(c, cn, cink)
                    c:ClearAllPoints()
                    c:Show()
                end
            end
        end
        for ci = bci + 1, #(r.bclss or {}) do r.bclss[ci]:Hide() end
        if v.prof and v.prof ~= "" and hui and hui.MakeSolidChip then
            if not r.bprof then
                r.bprof = hui.MakeSolidChip(r, (r:GetFrameLevel() or 1) + 2, hui.ChipH(14))
            end
            hui.PaintSolidChip(r.bprof, v.prof, (DG and DG.Q_BADGE_PROF_BG) or { 0.62, 0.36, 0.18 })
            r.bprof:ClearAllPoints()
            r.bprof:Show()
        elseif r.bprof then
            r.bprof:Hide()
        end
        if v.side and hui and hui.MakeSolidChip then
            if not r.bside then
                r.bside = hui.MakeSolidChip(r, (r:GetFrameLevel() or 1) + 2, hui.ChipH(14))
            end
            local stxt = (v.side == "A") and L["联盟"] or L["部落"]
            local sink = (v.side == "A") and { 0.22, 0.42, 0.82 } or { 0.55, 0.20, 0.18 }
            hui.PaintSolidChip(r.bside, stxt, sink)
            r.bside:ClearAllPoints()
            r.bside:Show()
        elseif r.bside then
            r.bside:Hide()
        end
    r.__dfZoneW, r.__dfClassCount = head[1].w - 6, bci
    TB.FitZoneRow(r,ns.ForeverSkin and ns.ForeverSkin.IsActive())
    return r
end

MRX.zoneFilter = "can"
MRX.zoneCatOpen = {}
MRX.zoneLoadSeq = 0
MRX.zoneCatOrder = { "act", "can", "rep", "later", "done", "inelig" }
MRX.zoneBatch = 8

function MRX.ZoneFilterRow(y)
    local host = MRX.zfHost
    if not host then
        host = CreateFrame("Frame", nil, DET.child)
        host:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
        MRX.zfHost = host
    end
    if not MRX.zfDefs then
        MRX.zfDefs = {
            { key = "all", text = L["全部"] },
            { key = "ally", text = L["联盟"] },
            { key = "horde", text = L["部落"] },
            { key = "can", text = L["可接取"] },
        }
    end
    local defs = MRX.zfDefs
    local prev, total = nil, 0
    for i = 1, #defs do
        local d = defs[i]
        local bt = d.button
        if not bt then
            bt = NewButton(host, d.text, 56, 22, 13)
            bt:SetScript("OnClick", function()
                MRX.zoneFilter = d.key
                QS.PaintDetail()
            end)
            d.button = bt
        end
        local tw = TextWidth(bt:GetFontString(), #d.text * 14)
        local w = math.max(40, math.ceil(tw + 20))
        bt:SetSize(w, 22)
        bt:ClearAllPoints()
        if prev then bt:SetPoint("LEFT", prev, "RIGHT", 6, 0)
        else bt:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0) end
        if hui and hui.SetButtonSelected then
            hui.SetButtonSelected(bt, MRX.zoneFilter == d.key, "main")
        end
        bt:Show()
        total = total + w + (i > 1 and 6 or 0)
        prev = bt
    end
    host:ClearAllPoints()
    host:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, y)
    host:SetSize(total, 22)
    host:Show()
    return 26
end

function MRX.ZoneFilterPass(v)
    local f = MRX.zoneFilter or "can"
    if f == "all" then return true end
    if f == "ally" then return v.side == "A" end
    if f == "horde" then return v.side == "H" end
    return v.canDo == true
end

function MRX.ZoneCatLabel(cat)
    if cat == "act" then return L["进行中"] end
    if cat == "can" then return L["可接取"] end
    if cat == "rep" then return L["可重复任务"] end
    if cat == "later" then return L["条件不满足"] end
    if cat == "done" then return L["已完成"] end
    return L["不可接取"]
end

function MRX.ZoneCatHead(cat, count, open, onClick)
    local h = Head((open and "- " or "+ ") .. MRX.ZoneCatLabel(cat) .. HEX_DIM .. "  (" .. tostring(count) .. ")|r", onClick)
    h:SetScript("OnEnter", function()
        h:SetTextColor(1, 1, 1)
        GameTooltip:SetOwner(DET.child, "ANCHOR_CURSOR")
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击折叠 / 展开该组"], 0.9, 0.9, 0.9, true)
        GameTooltip:Show()
    end)
    h:SetScript("OnLeave", function()
        h:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        GameTooltip:Hide()
    end)
    return h
end

function MRX.RepStanding(fid)
    local id = tonumber(fid)
    if not id or id <= 0 then return nil end
    local api = _G.C_Reputation
    if type(api) == "table" and type(api.GetFactionDataByID) == "function" then
        local ok, fd = pcall(api.GetFactionDataByID, id)
        if ok and type(fd) == "table" then return tonumber(fd.currentStanding) or 0 end
    end
    return nil
end

function MRX.ZoneQuestReqOK(qid, noRace)
    local qrec = QuestRecM(qid)
    if type(qrec) ~= "table" then return true end
    local cmask = tonumber(qrec.requiredClasses) or 0
    if cmask > 0 then
        local _, _, cid = UnitClass("player")
        cid = tonumber(cid)
        if cid and cid > 0 then
            local flag = 2 ^ (cid - 1)
            if cmask % (flag * 2) < flag then return false end
        end
    end
    if not noRace then
        local rmask = tonumber(qrec.requiredRaces) or 0
        if rmask > 0 then
            local _, _, rid = UnitRace("player")
            rid = tonumber(rid)
            if rid and rid > 0 then
                local flag = 2 ^ (rid - 1)
                if rmask % (flag * 2) < flag then return false end
            end
        end
    end
    local minRep = qrec.requiredMinRep
    if type(minRep) == "table" and #minRep >= 2 then
        local st = MRX.RepStanding(minRep[1])
        if st and st < (tonumber(minRep[2]) or 0) then return false end
    end
    local maxRep = qrec.requiredMaxRep
    if type(maxRep) == "table" and #maxRep >= 2 then
        local st = MRX.RepStanding(maxRep[1])
        if st and st >= (tonumber(maxRep[2]) or 0) then return false end
    end
    return true
end

function MRX.ZoneQuestEligSide(qid)
    if DG then
        if type(DG.QuestClassOK) == "function" then
            local ok, v = pcall(DG.QuestClassOK, qid)
            if ok and v == false then return false end
        end
        if type(DG.QuestProfOK) == "function" then
            local ok, v = pcall(DG.QuestProfOK, qid)
            if ok and v == false then return false end
        end
    end
    if not MRX.ZoneQuestReqOK(qid, true) then return false end
    return true
end

function MRX.ZoneReqMet(qrec, playerLv)
    if type(qrec) ~= "table" then return true end
    local need = tonumber(qrec.requiredLevel) or 0
    if need > 0 and playerLv and playerLv > 0 and need > playerLv then return false end
    local one = IdList(qrec.preQuestSingle)
    if #one > 0 then
        local any = false
        for i = 1, #one do
            if StatusOf(one[i]) == "done" then
                any = true
                break
            end
        end
        if not any then return false end
    end
    local all = IdList(qrec.preQuestGroup)
    for i = 1, #all do
        if StatusOf(all[i]) ~= "done" then return false end
    end
    return true
end

function MRX.ZoneCatOf(qid, st, canDo, f, playerLv)
    if st == "act" then return "act" end
    local elig = canDo
    if f == "ally" or f == "horde" then elig = MRX.ZoneQuestEligSide(qid) end
    if not elig then return "inelig" end
    local qrec = QuestRecM(qid)
    local rkind
    if type(qrec) == "table" then
        if qrec.IsRepeatable then rkind = "repeatable" end
        local DB = QDB()
        if DB and type(DB.RepeatableKind) == "function" then
            local okr, rv = pcall(DB.RepeatableKind, qrec.questFlags, qrec.specialFlags)
            if okr and rv then rkind = rv end
        elseif DB and type(DB.RepeatableOf) == "function" then
            local okr, rv = pcall(DB.RepeatableOf, qrec.questFlags, qrec.specialFlags)
            if okr and rv then rkind = "repeatable" end
        end
    end
    if rkind == "daily" or rkind == "weekly" or rkind == "monthly" then
        if st == "done" then return "done" end
    end
    if st == "done" and not rkind then return "done" end
    if not MRX.ZoneReqMet(qrec, playerLv) then return "later" end
    if rkind then return "rep" end
    if st == "done" then return "done" end
    return "can"
end

function MRX.ZoneQuestData(it)
    local qid = it.id
    local qrow = it.qrow
    local nm = QuestNameOf(qid)
    local lv = tonumber(FieldOf(qid, "quest", "requiredLevel")) or 0
    if lv <= 0 then lv = QuestLevelOf(qid) end
    return {
        id = qid,
        nameText = (lv > 0 and ("[" .. tostring(lv) .. "]") or "[?]") .. nm,
        nm = nm, lv = lv,
        rw = MRX.ZoneRewardText(qid),
        items = MRX.ZoneRewardItems(qid),
        src = MRX.ZoneQuestSourceText(qid, qrow),
        cls = MRX.ZoneQuestClass(qid, qrow),
        prof = MRX.ZoneQuestProf(qid),
        side = it.side,
    }
end

function MRX.ZoneLoadStep(seq)
    if seq ~= MRX.zoneLoadSeq then return end
    local jobs = MRX.zoneJobs
    if not jobs then return end
    local sel = QS.sel
    if not (QS.page and QS.page:IsVisible() and sel and sel.kind == "zone") then
        MRX.zoneJobs = nil
        return
    end
    local lim = MRX.zoneBatch or 8
    local step = 0
    while step < lim do
        local job
        for j = 1, #jobs do
            local jo = jobs[j]
            if jo.zoneKey == sel.id and jo.i < #jo.items then
                job = jo
                break
            end
        end
        if not job then break end
        job.i = job.i + 1
        R.y = job.y - (job.i - 1) * TB.ROW_H
        TB.ZoneQuestRow(MRX.ZoneQuestData(job.items[job.i]), job.head)
        step = step + 1
    end
    if step < lim then
        MRX.zoneJobs = nil
        return
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, function() MRX.ZoneLoadStep(seq) end)
    else
        MRX.ZoneLoadStep(seq)
    end
end

function MRX.PaintZoneDetail(rec)
    local key = rec.id
    local zk, zid = MRX.ZoneDecode(key)
    local lo, hi = MRX.ZoneLevelRange(key)
    local parts = {}
    parts[#parts + 1] = (zk == "inst") and L["副本"] or L["地图"]
    if hi > 0 then
        if lo > 0 and lo ~= hi then parts[#parts + 1] = string.format(L["等级 %d - %d"], lo, hi)
        else parts[#parts + 1] = string.format(L["等级 %d"], hi) end
    end
    if zk == "inst" then
        local d = MRX.ZoneInstTable()[zid]
        if d and type(d.zone) == "string" and d.zone ~= "" then parts[#parts + 1] = d.zone end
    end
    parts[#parts + 1] = string.format(L["编号 %s"], tostring(zid))
    DET.meta:SetText(table.concat(parts, " · "))
    if zk == "inst" then DetChip(1, L["副本"], SRC_INK.dungeon)
    else DetChip(1, L["地图"], INK_KIND) end
    LayoutChips()

    MRX.zoneLoadSeq = (MRX.zoneLoadSeq or 0) + 1
    local seq = MRX.zoneLoadSeq
    local f = MRX.zoneFilter or "can"
    local playerLv = tonumber(UnitLevel("player")) or 0
    local qids = MRX.ZoneQuestIds(key)
    local doneCount, canCount = 0, 0
    local cats = {}
    for i = 1, #qids do
        local qid = qids[i]
        local qrow = MRX.ZoneQuestRow(key, qid)
        local side = MRX.ZoneQuestSide(qid, qrow)
        local canDo = MRX.ZoneQuestCanDo(qid, qrow)
        local st
        if canDo then
            st = StatusOf(qid)
            canCount = canCount + 1
            if st == "done" then doneCount = doneCount + 1 end
        end
        local pass
        if f == "all" then pass = true
        elseif f == "ally" then pass = side == "A"
        elseif f == "horde" then pass = side == "H"
        else pass = canDo == true end
        if pass then
            if not st then st = StatusOf(qid) end
            local cat = MRX.ZoneCatOf(qid, st, canDo, f, playerLv)
            local lst = cats[cat]
            if not lst then
                lst = {}
                cats[cat] = lst
            end
            lst[#lst + 1] = { id = qid, qrow = qrow, side = side }
        end
    end

    Begin()
    Head(string.format(L["总共任务 · %d 个"], #qids)
        .. "    " .. string.format(L["可完成任务 · %d/%d 个"], doneCount, canCount))
    R.y = R.y - MRX.ZoneFilterRow(R.y)

    local jobs = {}
    local order = MRX.zoneCatOrder
    local head
    for i = 1, #order do
        local cat = order[i]
        local items = cats[cat]
        if items and #items > 0 then
            local okKey = key .. "|" .. cat
            local open = MRX.zoneCatOpen[okKey] == true
            MRX.ZoneCatHead(cat, #items, open, function()
                MRX.zoneCatOpen[okKey] = (not MRX.zoneCatOpen[okKey]) or nil
                QS.PaintDetail()
            end)
            if open then
                if not head then
                    head = TB.ZoneQuestHead()
                else
                    TB.Head(head, false)
                end
                local y0 = R.y
                R.y = R.y - #items * TB.ROW_H
                jobs[#jobs + 1] = { zoneKey = key, items = items, head = head, y = y0, i = 0 }
            end
        end
    end
    End()

    if #jobs > 0 then
        MRX.zoneJobs = jobs
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0, function() MRX.ZoneLoadStep(seq) end)
        else
            MRX.ZoneLoadStep(seq)
        end
    else
        MRX.zoneJobs = nil
    end
end

local function PaintItemDetail(rec)
    local id = rec.id
    local il = tonumber(FieldOf(id, "item", "itemLevel")) or 0
    local rl = tonumber(FieldOf(id, "item", "requiredLevel")) or 0
    local q = 0
    local gi = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    local okC, iname, _, cq, cil, crl = pcall(gi, id)
    if okC then
        q = tonumber(cq) or 0
        local v = tonumber(cil)
        if v and v > 0 then il = v end
        v = tonumber(crl)
        if v and v > 0 then rl = v end
    end
    local icon = ItemIcon(id)
    if not icon then icon = "Interface\\Icons\\INV_Misc_QuestionMark" end

    local kt, ktInk = ItemKindText(id)
    local meta = kt or L["物品"]
    local st = ItemSourceText(id)
    if st then meta = meta .. " · " .. st end
    if il > 0 then meta = meta .. " · " .. string.format(L["物品等级 %d"], il) end
    if q > 0 then meta = meta .. " · " .. string.format(L["品质 %d"], q) end
    if rl > 0 then meta = meta .. string.format(L[" · 需 %d 级"], rl) end
    meta = meta .. " · " .. string.format(L["编号 %d"], id)
    DET.meta:SetText(meta)

    DetChip(1, kt, kt and ktInk or nil)
    LayoutChips()

    local link
    if DG and type(DG.ItemLink) == "function" then
        local ok, v = pcall(DG.ItemLink, id)
        if ok and type(v) == "string" and v ~= "" then link = v end
    end
    local name = NameOf(id, "item") or string.format(L["条目 #%d"], id)

    if not DET.itemIcon then
        DET.itemIcon = DET.child:CreateTexture(nil, "ARTWORK")
        DET.itemIcon:SetSize(ICON_SZ, ICON_SZ)
        DET.itemBtn = CreateFrame("Button", nil, DET.child)
        DET.itemBtn:SetSize(ICON_SZ, ICON_SZ)
        DET.itemBtn:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 3)
        DET.itemBtn:EnableMouseWheel(true)
        DET.itemBtn:SetScript("OnEnter", function(self) ItemTip(self, DET.itemId) end)
        DET.itemBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        DET.itemBtn:SetScript("OnClick", function()
            if IsShiftKeyDown() and DET.itemId and ItemShift(DET.itemId) then return end
        end)
        DET.itemBtn:SetScript("OnMouseWheel", function(self, delta)
            MRX.ScrollBy(DET.scroll, delta)
        end)
        DET.itemName = MakeFS(DET.child, 14, C_MAIN, "LEFT")
        DET.itemName:SetWordWrap(true)
        DET.itemName:SetJustifyH("LEFT")
    end
    DET.itemId = id
    DET.itemIcon:SetTexture(icon)
    DET.itemIcon:ClearAllPoints()
    DET.itemIcon:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, -86)
    DET.itemIcon:Show()

    DET.itemName:ClearAllPoints()
    DET.itemName:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD + ICON_SZ + 10, -96)
    DET.itemName:SetWidth(DETAIL_W - 2 * PAD - ICON_SZ - 18)
    local cacheOK = okC and type(iname) == "string" and iname ~= ""
    local text
    if cacheOK then
        text = link or iname
    elseif name then
        text = name
    else
        text = string.format(L["条目 #%d"], id)
    end
    DET.itemName:SetText(text)
    if q > 0 and type(GetItemQualityColor) == "function" then
        local okQ, qr, qg, qb = pcall(GetItemQualityColor, q)
        if okQ and qr then
            DET.itemName:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
        else
            DET.itemName:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_MAIN)))
        end
    else
        DET.itemName:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_MAIN)))
    end
    DET.itemName:Show()

    if not DET.itemPrice then
        DET.itemPrice = MakeFS(DET.child, 13, C_SUB, "RIGHT")
        DET.itemPrice:SetWordWrap(false)
        DET.itemPrice:SetJustifyH("RIGHT")
    end
    DET.itemPrice:ClearAllPoints()
    DET.itemPrice:SetPoint("TOPRIGHT", DET.child, "TOPRIGHT", -PAD, -96)
    DET.itemPrice:SetWidth(math.floor((DETAIL_W - 2 * PAD - ICON_SZ - 18) * 0.62))
    local ahPrice = MRX.AHPriceOf(id)
    if ahPrice and ahPrice > 0 then
        local papi = GetProfAPI()
        local pms = (papi and type(papi.MoneyStrTip) == "function") and papi.MoneyStrTip(ahPrice) or tostring(ahPrice)
        DET.itemPrice:SetText(L["拍卖行物价"] .. " " .. pms)
        DET.itemPrice:Show()
    else
        DET.itemPrice:Hide()
    end

    -- 价格另起一行，按实际链接高度推开正文。提示区仍只覆盖物品。
    local itemH = ICON_SZ
    local linkH = ICON_SZ
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        DET.itemName:SetPoint("TOPLEFT",DET.child,"TOPLEFT",PAD + ICON_SZ + 10,-86)
        linkH = math.max(14,DET.itemName:GetStringHeight())
        itemH = math.max(itemH,linkH)
        if DET.itemPrice:IsShown() then
            DET.itemPrice:SetPoint("TOPRIGHT",DET.child,"TOPRIGHT",-PAD,-90-linkH)
            itemH = math.max(itemH,linkH + 4 + DET.itemPrice:GetStringHeight())
        end
    end
    local tw = DET.itemName:GetStringWidth()
    if type(tw) ~= "number" or tw < 40 then tw = 40 end
    DET.itemBtn:ClearAllPoints()
    DET.itemBtn:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, -86)
    DET.itemBtn:SetSize(ICON_SZ + 10 + math.min(tw, DETAIL_W - 2 * PAD - ICON_SZ - 18), math.max(ICON_SZ,linkH))
    DET.itemBtn:Show()

    if not cacheOK then
        if DG and type(DG.RequestItem) == "function" then pcall(DG.RequestItem, id) end
        ScheduleItemRepaint(id)
    end

    Begin()
    R.y = -86 - itemH - 14
    local api = GetProfAPI()
    local money = (api and type(api.MoneyStrTip) == "function") and api.MoneyStrTip or nil
    local crafts = CraftOfItem(id)
    if not crafts then
        local pat = MRX.PatternOf(id)
        if pat then crafts = { pat } end
    end
    if crafts then
        for ci = 1, #crafts do
            local c = crafts[ci]
            Head(L["来源：专业制作"] .. " · " .. (PROF_LABELS[c.slug] or c.slug))
            local rTxt = SpellName(c.spell)
            local rSub = ""
            if c.learn > 0 then rSub = string.format(L["等级 %d"], c.learn) end
            if c.count > 1 then
                rSub = (rSub ~= "" and (rSub .. " · ") or "") .. "×" .. c.count
            end
            Line({ text = rTxt, sub = rSub, ink = C_MAIN, plain = true })
            if type(c.mats) == "table" then
                for mi = 1, #c.mats do
                    local m = c.mats[mi]
                    local mid = tonumber(m and m[1])
                    local cnt = tonumber(m and m[2]) or 1
                    if mid then
                        local inm = NameOf(mid, "item")
                        if type(inm) ~= "string" or inm == "" then
                            if DG and type(DG.ItemName) == "function" then
                                local ok, v = pcall(DG.ItemName, mid)
                                if ok and type(v) == "string" and v ~= "" then inm = v end
                            end
                        end
                        if type(inm) ~= "string" or inm == "" then
                            inm = string.format(L["条目 #%d"], mid)
                        end
                        local row = {
                            id = mid, kind = "item", ink = C_MAIN, indent = 16,
                            text = inm, sub = "×" .. cnt,
                            icon = ItemIcon(mid) or "Interface\\Icons\\INV_Misc_QuestionMark",
                            tipItem = mid,
                        }
                        if money then
                            local p = api.MatPriceOf and api.MatPriceOf(mid) or nil
                            if p then
                                row.price = money(p * cnt)
                            else
                                row.price = "—"
                                row.priceInk = C_SUB
                            end
                        end
                        Line(row)
                    end
                end
            end
            if money then
                local cost, unpriced = nil, 0
                if type(c.mats) == "table" and #c.mats > 0 and type(api.MatListCost) == "function" then
                    local okc, total, miss = pcall(api.MatListCost, c.mats)
                    if okc then
                        cost, unpriced = tonumber(total), tonumber(miss) or 0
                    end
                end
                local costTxt = "—"
                if cost and cost > 0 and unpriced < #(c.mats or {}) then
                    costTxt = (unpriced > 0 and "≈" or "") .. money(cost)
                end
                R.y = R.y - 4
                Line({ text = L["制造总成本"], indent = 16, price = costTxt })
                local outId = tonumber(c.outItemID) or id
                local sell = api.NPCSellPriceOf and api.NPCSellPriceOf(outId) or nil
                Line({ text = L["卖商人价格"], indent = 16, price = sell and money(sell) or "—" })
                local ah = api.AHPriceOf and api.AHPriceOf(outId) or nil
                Line({ text = L["拍卖行价格"], indent = 16, price = ah and money(ah) or "—" })
                local netTxt, netInk = "—", nil
                if ah and cost and cost > 0 then
                    local net = math.floor(ah * 0.95) - cost
                    netTxt = money(net)
                    if net < 0 then netInk = { 1, 0.42, 0.38 } end
                end
                Line({ text = L["收益（扣除5%）"], indent = 16, price = netTxt, priceInk = netInk })
            end
        end
    end
    local matrecs = MRX.MatRecipesOf(id)
    if matrecs then
        local tag = "matrec:" .. id
        local open = ALSO_OPEN[tag] == true
        local foldable = #matrecs > 2
        local shown = #matrecs
        if foldable and not open then shown = 2 end
        if foldable then
            local hint = open and L["点击收起"] or L["点击展开"]
            Head(L["用于制造"] .. string.format(L[" · %d 个"], #matrecs) .. " · " .. hint, function()
                ALSO_OPEN[tag] = not open
                QS.PaintDetail()
            end)
        else
            Head(L["用于制造"] .. string.format(L[" · %d 个"], #matrecs))
        end
        local trows = {}
        for mi = 1, shown do
            local mr = matrecs[mi]
            local outName = nil
            local oid = tonumber(mr.outputItemID)
            if oid then
                outName = NameOf(oid, "item")
                if type(outName) ~= "string" or outName == "" then
                    if DG and type(DG.ItemName) == "function" then
                        local okN, vN = pcall(DG.ItemName, oid)
                        if okN and type(vN) == "string" and vN ~= "" then outName = vN end
                    end
                end
            end
            if type(outName) ~= "string" or outName == "" then
                outName = SpellName(mr.spellID)
            end
            local profNm = (PROF_LABELS[mr.slug] or mr.slug)
            local api2 = GetProfAPI()
            if api2 and type(api2.ProfessionInfo) == "function" then
                local okP, pinfo = pcall(api2.ProfessionInfo, mr.slug)
                if okP and type(pinfo) == "table" and type(pinfo.name) == "string" and pinfo.name ~= "" then
                    profNm = pinfo.name
                end
            end
            local nums = ""
            if (mr.orange or 0) > 0 then
                nums = (_G.DF_NS.VisualComp.Code("ffa300")) .. tostring(mr.orange) .. "|r"
            end
            if (mr.yellow or 0) > 0 then
                nums = (nums ~= "" and (nums .. " ") or "") .. (_G.DF_NS.VisualComp.Code("ffff00")) .. tostring(mr.yellow) .. "|r"
            end
            if (mr.green or 0) > 0 then
                nums = (nums ~= "" and (nums .. " ") or "") .. (_G.DF_NS.VisualComp.Code("40d940")) .. tostring(mr.green) .. "|r"
            end
            if (mr.grey or 0) > 0 then
                nums = (nums ~= "" and (nums .. " ") or "") .. (_G.DF_NS.VisualComp.Code("9d9d9d")) .. tostring(mr.grey) .. "|r"
            end
            trows[mi] = {
                name = outName,
                icon = oid and ItemIcon(oid) or nil,
                qtyText = tostring(tonumber(mr.qty) or 1),
                prof = profNm,
                diff = nums,
                tipItem = oid,
                onClick = (function() MRX.MatRecipeJump(mr.slug, mr.spellID) end),
            }
        end
        TB.MatRecipe(trows)
    end
    local glocs = MRX.GatherLocsOf(id)
    if glocs then
        local locRows = {}
        for gidx = 1, #glocs do
            local g = glocs[gidx]
            local profNm = (PROF_LABELS[g.slug] or g.slug)
            local api3 = GetProfAPI()
            if api3 and type(api3.ProfessionInfo) == "function" then
                local okP, pinfo = pcall(api3.ProfessionInfo, g.slug)
                if okP and type(pinfo) == "table" and type(pinfo.name) == "string" and pinfo.name ~= "" then
                    profNm = pinfo.name
                end
            end
            local skillTxt
            if g.mobLevelMin or g.mobLevelMax then
                skillTxt = string.format(L["%s - %s"], tostring(g.mobLevelMin or "?"), tostring(g.mobLevelMax or "?"))
            else
                skillTxt = string.format(L["%d - %d"], tonumber(g.minSkill) or 0, tonumber(g.maxSkill) or 0)
            end
            for zi = 1, #(g.zones or {}) do
                local z = g.zones[zi]
                locRows[#locRows + 1] = {
                    name = ZoneName(z.areaID) or ("#" .. tostring(z.areaID)),
                    count = tostring(tonumber(z.count) or 0),
                    skill = skillTxt,
                    prof = profNm,
                }
            end
        end
        if #locRows > 0 then
            local tag = "gather:" .. id
            local open = ALSO_OPEN[tag] == true
            local foldable = #locRows > 2
            local shown = #locRows
            if foldable and not open then shown = 2 end
            if foldable then
                local hint = open and L["点击收起"] or L["点击展开"]
                Head(L["采集地点"] .. string.format(L[" · %d 个"], #locRows) .. " · " .. hint, function()
                    ALSO_OPEN[tag] = not open
                    QS.PaintDetail()
                end)
            else
                Head(L["采集地点"] .. string.format(L[" · %d 个"], #locRows))
            end
            local trows2 = {}
            for li = 1, shown do trows2[li] = locRows[li] end
            TB.GatherLoc(trows2)
        end
    end
    local rqs = RewardQuestsOf(id)
    local hasRqs = type(rqs) == "table" and #rqs > 0
    if hasRqs then
        Head(L["来源：任务奖励"] .. string.format(L[" · %d 个"], #rqs))
        for i = 1, math.min(#rqs, 8) do
            local qid = rqs[i]
            local fac, facInk = QuestFactionOf(qid)
            local r = QuestCardRow(qid, 0, InkHex(facInk or C_SUB) .. fac .. "|r · ")
            if r then r.__fromItem = id end
        end
        if #rqs > 8 then
            Line({ text = string.format(L["另有 %d 个任务"], #rqs - 8), ink = C_SUB, indent = 16 })
        end
    end
    local groups = ItemSources(id)
    local extra = DungeonLootOf(id)
    if type(extra) == "table" and #extra > 0 and groups[1] then
        local seen = {}
        for i = 1, #groups[1].rows do
            local rr = groups[1].rows[i]
            if rr.id then seen[rr.id] = true end
        end
        for i = 1, #extra do
            local e = extra[i]
            local key = (e.id > 0) and e.id or ((e.bossZh ~= "" and e.bossZh) or e.bossEn)
            if not seen[key] then
                seen[key] = true
                groups[1].rows[#groups[1].rows + 1] = DungeonLootRow(e)
            end
        end
        table.sort(groups[1].rows, function(a, b) return (a.name or "") < (b.name or "") end)
    end
    local hasRows = false
    for i = 1, #groups do
        if #groups[i].rows > 0 then hasRows = true break end
    end
    if hasRows then
        for i = 1, #groups do
            local g = groups[i]
            if #g.rows > 0 then
                local tag = "src:" .. id .. ":" .. g.title
                local open = ALSO_OPEN[tag] == true
                local foldable = #g.rows > 2
                local shown = #g.rows
                if foldable and not open then shown = 2 end
                if foldable then
                    local hint = open and L["点击收起"] or L["点击展开"]
                    Head(g.title .. string.format(L[" · %d 个"], #g.rows) .. " · " .. hint, function()
                        ALSO_OPEN[tag] = not open
                        QS.PaintDetail()
                    end)
                else
                    Head(g.title .. string.format(L[" · %d 个"], #g.rows))
                end
                local tabled = (DetW() - 2 * PAD) >= 300
                if tabled then
                    local trows = {}
                    for j = 1, shown do trows[j] = g.rows[j] end
                    TB.Vendor(trows)
                end
                for j = 1, (tabled and 0 or shown) do
                    local src = g.rows[j]
                    local sub
                    if src.inst then
                        sub = src.inst
                        if src.rate then sub = sub .. " · " .. src.rate .. "%" end
                        if src.zone then
                            sub = sub .. string.format(" · %.1f, %.1f", src.x, src.y)
                        end
                        if src.id then sub = sub .. " · " .. string.format(L["编号 %d"], src.id) end
                    elseif src.zone then
                        sub = string.format("%s %.1f, %.1f · ", ZoneName(src.zone) or "", src.x, src.y)
                            .. string.format(L["编号 %d"], src.id)
                    else
                        sub = ""
                    end
                    Line({
                        id = src.id, kind = src.kind, text = src.name, sub = sub, ink = C_MAIN,
                        zone = src.zone, x = src.x, y = src.y, map = src.zone ~= nil,
                    })
                end
                if i == 1 and type(extra) == "table" and #extra > 0 then
                    local plist = {}
                    for k = 1, #extra do
                        local e = extra[k]
                        if e.instId and e.bossEn and e.bossEn ~= "" then
                            plist[#plist + 1] = { id = e.instId, en = e.bossEn }
                        end
                    end
                    EM.PaintEmbedMaps(EM.EmbedPlans(plist))
                end
            end
        end
    end
    local relQs = DBItemQuests(id)
    if relQs and #relQs > 0 then
        Head(L["相关任务"] .. string.format(L[" · %d 个"], #relQs))
        for i2 = 1, math.min(#relQs, 20) do
            local q = relQs[i2]
            local pre = ""
            local ks = q.kinds or ""
            if ks:find("o", 1, true) then pre = L["需要收集"] .. " · "
            elseif ks:find("d", 1, true) then pre = L["任务道具"] .. " · "
            elseif ks:find("r", 1, true) then pre = L["任务所需"] .. " · "
            elseif ks:find("w", 1, true) then pre = L["任务奖励"] .. " · "
            elseif ks:find("l", 1, true) then pre = L["相关任务"] .. " · "
            end
            QuestCardRow(q.id, 0, pre)
        end
        if #relQs > 20 then
            Line({ text = string.format(L["另有 %d 个任务"], #relQs - 20), ink = C_SUB, indent = 16 })
        end
    end

    End()
end

local function StartWatch()
    if DET.watch then return end
    local f = CreateFrame("Frame")
    f.t = 0
    f:SetScript("OnUpdate", function(self, el)
        self.t = self.t + (el or 0)
        if self.t < 0.5 then return end
        self.t = 0
        local rec = QS.sel
        if not rec or rec.kind ~= "quest" or not rec.id then return end
        if not (DG and type(DG.QuestDataSig) == "function") then return end
        local ok, sig = pcall(DG.QuestDataSig, rec.id)
        if not ok or sig == nil then return end
        if DET.sig ~= nil and sig ~= DET.sig then
            DET.sig = sig
            QS.PaintDetail()
        end
    end)
    DET.watch = f
end

function QS.PaintDetail()
    if not DET.card then return end
    local rec = QS.sel
    local key = rec and (rec.kind .. ":" .. tostring(rec.id)) or ""
    local keepV = 0
    if rec and key == DET.paintKey and DET.scroll then
        local v = DET.scroll:GetVerticalScroll() or 0
        if type(v) == "number" and v > 0 then keepV = v end
    end
    DET.paintKey = key
    for i = 1, #DET.chips do DET.chips[i]:Hide() end
    if not rec then
        DET.sig = nil
        ResetDetail()
        return
    end
    DET.note:Hide()
    if rec.kind ~= "npc" then HideNpcModel() end
    NpcReserveFor(rec)
    DET.title:SetWidth(DetW() - 8)
    DET.meta:SetWidth(DetW() - 8)
    local nmTxt = NameOf(rec.id, rec.kind) or string.format(L["条目 #%d"], rec.id)
    if rec.kind == "quest" then
        local st = StatusOf(rec.id)
        local stTxt, stInk = L["未接取"], INK_NEUTRAL
        if st == "done" then
            stTxt, stInk = L["已完成"], INK_DONE
        elseif st == "act" then
            stTxt, stInk = L["进行中"], C_GOLD
        end
        nmTxt = nmTxt .. HEX_DIM .. "#" .. rec.id .. "|r " .. InkHex(stInk) .. stTxt .. "|r"
    end
    DET.title:SetText(nmTxt)
    DET.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(rec.kind == "quest" and C_GOLD or C_TITLE)))
    if rec.kind == "quest" then
        if not DET.questBtn then
            local qb = CreateFrame("Button", nil, DET.child)
            qb:SetFrameLevel((DET.child:GetFrameLevel() or 1) + 2)
            qb:SetScript("OnClick", function()
                local s = QS.sel
                if IsShiftKeyDown() and s and s.kind == "quest" then QuestToChat(s.id) end
            end)
            DET.questBtn = qb
        end
        DET.questBtn:ClearAllPoints()
        DET.questBtn:SetPoint("TOPLEFT", DET.child, "TOPLEFT", PAD, -6)
        DET.questBtn:SetSize(DetW() - 8, 30)
        DET.questBtn:Show()
    elseif DET.questBtn then
        DET.questBtn:Hide()
    end
    DET.questTop = nil
    local wrap = ns.ForeverSkin and ns.ForeverSkin.IsActive() and rec.kind == "quest"
    if wrap or DET.__dfWrap then DET.title:SetWordWrap(wrap) end
    DET.__dfWrap = wrap
    PaintTitleTag(rec)
    if wrap then
        local h = math.max(18,DET.title:GetStringHeight())
        DET.questBtn:SetSize(DET.title:GetWidth(), h+12)
        DET.questTop = -30-h
    end
    for i = 1, #DET.heads do DET.heads[i]:Hide() end
    for i = 1, #DET.bodies do DET.bodies[i]:Hide() end
    for i = 1, #(DET.dividers or {}) do DET.dividers[i]:Hide() end
    if DET.itemIcon then DET.itemIcon:Hide() end
    if DET.itemBtn then DET.itemBtn:Hide() end
    if DET.itemName then DET.itemName:Hide() end
    if DET.itemPrice then DET.itemPrice:Hide() end
    for i = 1, #(DET.cards or {}) do DET.cards[i]:Hide() end
    for i = 1, #(DET.mapCards or {}) do DET.mapCards[i]:Hide() end
    for i = 1, #(DET.zoneCards or {}) do DET.zoneCards[i]:Hide() end
    if MRX.zfHost then MRX.zfHost:Hide() end
    DET.mapUsed = 0
    DET.zoneUsed = 0
    if rec.kind == "quest" then
        if DG and type(DG.QuestDataSig) == "function" then
            local ok, sig = pcall(DG.QuestDataSig, rec.id)
            DET.sig = ok and sig or nil
            StartWatch()
        end
        PaintQuestDetail(rec)
    elseif rec.kind == "item" then
        DET.sig = nil
        PaintItemDetail(rec)
    elseif rec.kind == "zone" then
        DET.sig = nil
        MRX.PaintZoneDetail(rec)
    else
        DET.sig = nil
        PaintPlaceDetail(rec)
    end
    if keepV > 0 then
        local maxV = math.max(0, (DET.child:GetHeight() or 0) - (DET.scroll:GetHeight() or 0))
        DET.scroll:SetVerticalScroll(math.min(keepV, maxV))
    end
end

function QS.GoTo(id, kind, fromItem)
    if not id or not kind then return end
    DET.paintKey = nil
    if DET.modelFail and DET.modelFail ~= id then DET.modelFail = nil end
    QS.sel = { id = id, kind = kind }
    QS.fromItem = tonumber(fromItem) or nil
    if ns.PlaySound then pcall(ns.PlaySound, 1) end
    QS.PaintList()
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, function()
            if QS.page then pcall(QS.PaintDetail) end
        end)
    else
        QS.PaintDetail()
    end
end

function QS.ScrollToRow(id, kind)
    if not id or not kind then return end
    if kind ~= QS.kind then return end
    if not (QS.listScroll and QS.listChild) then return end
    local ids = RES[kind]
    if type(ids) ~= "table" then return end
    local at = nil
    for i = 1, #ids do
        if ids[i] == id then at = i break end
    end
    if not at then return end
    local rowH = ROW_H + ROW_GAP
    local r = ROWS[1]
    if r and r.GetHeight then
        local h = r:GetHeight()
        if type(h) == "number" and h > 0 then rowH = h + ROW_GAP end
    end
    local top = (at - 1) * rowH
    local viewH = QS.listScroll:GetHeight() or 0
    if type(viewH) ~= "number" then viewH = 0 end
    local contentH = QS.listChild:GetHeight() or 0
    if type(contentH) ~= "number" then contentH = 0 end
    local maxV = contentH - viewH
    if maxV < 0 then maxV = 0 end
    local y = top
    local cur = QS.listScroll:GetVerticalScroll() or 0
    if type(cur) ~= "number" then cur = 0 end
    if viewH > 0 then
        if y > cur and y + rowH <= cur + viewH then y = cur end
    end
    if y < 0 then y = 0 elseif y > maxV then y = maxV end
    QS.listScroll:SetVerticalScroll(y)
    QS.SyncScrollBar()
end

function QS.OpenAt(id, kind, text)
    if not id or not QS.page then return end
    kind = kind or "quest"
    QS.text = tostr(text or "")
    if QS.eb then
        QS.eb:SetText(QS.text)
        if QS.ph then
            if #QS.text > 0 then QS.ph:Hide() else QS.ph:Show() end
        end
    end
    QS.lastQuery = nil
    QS.kind = kind
    local ok = pcall(QS.Apply)
    if not ok then return end
    QS.kind = kind
    local function finish()
        if not QS.page then return end
        if QS.tab then QS.tab.paint(kind) end
        QS.PaintList()
        QS.ScrollToRow(id, kind)
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0, function()
                if QS.page then pcall(QS.GoTo, id, kind) end
            end)
        else
            pcall(QS.GoTo, id, kind)
        end
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, finish)
    else
        finish()
    end
end

local function BuildDetailCard(page)
    local card = Card(page, X + LIST_W + GUT, -BODY_TOP, DETAIL_W, BODY_H)
    DET.card = card
    local scroll = CreateFrame("ScrollFrame", nil, card)
    scroll:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -8, 0)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        MRX.ScrollBy(self, delta)
    end)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(DETAIL_W - 2 * PAD, 240)
    scroll:SetScrollChild(child)
    DET.scroll, DET.child = scroll, child

    DET.title = MakeFS(child, 18, C_TITLE, "LEFT")
    DET.title:SetPoint("TOPLEFT", child, "TOPLEFT", PAD, -12)
    DET.title:SetWidth(DETAIL_W - 2 * PAD - 8)
    DET.title:SetWordWrap(false)

    DET.titleTags = {}
    for i = 1, 2 do
        local c = MakeSolidChipOn(child, (child:GetFrameLevel() or 1) + 2, 0)
        c:Hide()
        DET.titleTags[i] = c
    end

    DET.meta = MakeFS(child, 12, C_SUB, "LEFT")
    DET.meta:SetPoint("TOPLEFT", child, "TOPLEFT", PAD, -38)
    DET.meta:SetWidth(DETAIL_W - 2 * PAD - 8)
    DET.meta:SetWordWrap(false)

    DET.chips = {}
    for i = 1, 2 do
        local c
        if hui and hui.MakeSolidChip and hui.ChipH then
            c = hui.MakeSolidChip(child, (child:GetFrameLevel() or 1) + 2, hui.ChipH(14))
        else
            c = CreateFrame("Frame", nil, child)
            c:SetSize(56, 16)
            c.t = c:CreateFontString()
            c.t:SetAllPoints()
        end
        c:Hide()
        DET.chips[i] = c
    end

    DET.heads = {}
    for i = 1, 8 do
        local h = MakeFS(child, 14, C_GOLD, "LEFT")
        h:SetPoint("TOPLEFT", child, "TOPLEFT", PAD, -86)
        h:SetWidth(DETAIL_W - 2 * PAD - 8)
        h:Hide()
        DET.heads[i] = h
    end

    DET.bodies = {}
    for i = 1, 8 do
        local b = MakeFS(child, 14, C_MAIN, "LEFT")
        b:SetPoint("TOPLEFT", child, "TOPLEFT", PAD, -108)
        b:SetWidth(DETAIL_W - 2 * PAD - 8)
        b:SetWordWrap(true)
        b:SetJustifyH("LEFT")
        b:Hide()
        DET.bodies[i] = b
    end

    DET.npcRows = {}
    DET.entRows = {}
    DET.cards = {}
    DET.dividers = {}

    DET.note = MakeFS(child, 14, C_SUB, "LEFT")
    DET.note:SetPoint("TOPLEFT", child, "TOPLEFT", PAD, -120)
    DET.note:SetWidth(DETAIL_W - 2 * PAD - 8)
    DET.note:SetWordWrap(true)
    DET.note:SetText(L["左侧输入关键词，点任意一条结果查看详情与位置"])
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        -- 复用已画好的结果行；隐藏页在下次 OnShow 时自然重排。
        DET.__pmGen = (DET.__pmGen or 0) + 1
        DET.__pp = nil
        if not (QS.page and QS.page:IsVisible()) then return end
        for _, row in ipairs(ROWS) do
            if row.__dfTip then QS.HideRowTip(row) end
            if row.rec and row:IsShown() then QS.FitResultLabels(row,native) end
        end
        if QS.sel and QS.sel.kind == "zone" then
            -- 列表未画完也可立即切换，不重算可接取条件、不打断在途的区域分批绘制。
            for _, h in ipairs(DET.heads or {}) do
                if h:IsShown() then TB.FitHead(h,native) end
            end
            for _, r in ipairs(DET.npcRows or {}) do
                if r.__dfTip then QS.HideRowTip(r) end
                if r.__dfZoneW and r:IsShown() then TB.FitZoneRow(r,native) end
            end
        elseif QS.sel then
            QS.PaintDetail()
        end
    end)
end

function QS.ReleaseAll()
    pcall(ns.__SearchReleaseData)
    local visible = QS.page and QS.page:IsShown()
    if not visible then
        for k in pairs(RES) do RES[k] = {} end
        for k in pairs(NCACHE) do NCACHE[k] = nil end
        for k in pairs(TAG_CACHE) do TAG_CACHE[k] = nil end
        for k in pairs(ALSO_OPEN) do ALSO_OPEN[k] = nil end
        for k in pairs(QS.__cli) do QS.__cli[k] = nil end
        for k in pairs(QS.__cliItem) do QS.__cliItem[k] = nil end
    end
    collectgarbage("collect")
end

function QS.Commit(text)
    QS.text = text or ""
    QS.lastQuery = nil
    QS.Apply()
    QS.PaintList()
    if QS.PaintDetail then QS.PaintDetail() end
    if QS.listScroll then
        QS.listScroll:SetVerticalScroll(0)
        QS.SyncScrollBar()
    end
    if ns.__SearchScheduleRelease then pcall(ns.__SearchScheduleRelease, 45) end
end

function QS.ZoneHomeRefresh()
    if QS.kind ~= "zone" or #(QS.text or "") > 0 then return nil end
    local key = MRX.CurrentZoneKey()
    RES.zone = {}
    COUNT.zone = 0
    if key then RES.zone[1] = key end
    local s = QS.sel
    if not s or s.kind == "zone" then
        QS.sel = key and { id = key, kind = "zone" } or nil
    end
    return key
end

function QS.Apply(force)
    local text = QS.text or ""
    local ver = ns.__SearchDataVer or 0
    if (not force) and text == QS.lastQuery and ver == (QS.lastVer or 0) then return end
    QS.lastQuery = text
    QS.lastVer = ver
    NCACHE = {}
    TAG_CACHE = {}
    QREC_MEMO = {}
    for k in pairs(ISRCACHE) do ISRCACHE[k] = nil end
    RefreshStatus()
    if #text == 0 then
        ResetRes()
    else
        local ok = pcall(QS.DoSearch, text)
        if not ok then ResetRes() end
    end
    do
        QS.__rowTag = nil
        local info = QS.MaterialInfo()
        local mq = strlower(QS.text or "")
        local matKey = #mq > 0 and (strfind(mq, "施法材料", 1, true) or mq == "材料"
            or strfind(mq, "法术材料", 1, true) or mq == "本职业材料")
        if matKey and #info.rows > 0 then
            local ids = {}
            for i = 1, #info.ids do ids[i] = info.ids[i] end
            RES.item = ids
            COUNT.item = #ids
        end
        local mvKey = #mq > 0 and (strfind(mq, "材料商人", 1, true) or strfind(mq, "材料商", 1, true))
        if mvKey and not matKey and #RES.npc == 0 then
            local tall = QS.MatVendorRows()
            local nids = {}
            for i = 1, math.min(#tall, 80) do nids[i] = tall[i].id end
            if #nids > 0 then
                RES.npc = nids
                COUNT.npc = #nids
            end
        end
        local tcls = QS.TrainerQuery(QS.text)
        if tcls then
            local trows = QS.ClassTrainerRows(tcls)
            local tids = {}
            for i = 1, math.min(#trows, 80) do tids[i] = trows[i].id end
            if #tids > 0 then
                RES.npc = tids
                COUNT.npc = #tids
            end
        end
        local pslugs = QS.ProfTrainerQuery(QS.text)
        if pslugs then
            local prows = QS.ProfTrainerRows(pslugs)
            local tids, tags = {}, {}
            for i = 1, math.min(#prows, 80) do
                local r = prows[i]
                tids[i] = r.id
                if type(r.tag) == "string" and r.tag ~= "" then tags[r.id] = r.tag end
            end
            if #tids > 0 then
                RES.npc = tids
                COUNT.npc = #tids
                QS.__rowTag = tags
            end
        end
    end
    QS.sel = nil
    local zoneHome = (QS.kind == "zone" and #text == 0)
    if zoneHome then QS.ZoneHomeRefresh() end
    local matAvail = #QS.MaterialInfo().rows > 0
    if (not zoneHome) and (QS.kind == "object" or (COUNT[QS.kind] == 0
        and not (QS.kind == "item" and matAvail and #text == 0))) then
        QS.kind = "quest"
        for _, k in ipairs(TAB_KINDS) do
            if COUNT[k] > 0 then
                QS.kind = k
                break
            end
        end
    end
    if QS.tab then QS.tab.paint(QS.kind or "quest") end
end

function QS.ListNote()
    if QS.emptyNote then return QS.emptyNote end
    local note = MakeFS(QS.listScroll, 14, C_SUB, "CENTER")
    note:SetWordWrap(true)
    note:SetWidth(LIST_W - 2 * PAD - 30)
    note:SetPoint("TOP", QS.listScroll, "TOP", 0, -50)
    note:SetJustifyH("CENTER")
    QS.emptyNote = note
    return note
end

function QS.PaintList(resume)
    if not QS.listCard then return end
    local gen
    if resume then
        gen = QS.__plGen or 0
    else
        gen = (QS.__plGen or 0) + 1
        QS.__plGen = gen
        QS.__plNext = nil
    end
    local __pl0 = debugprofilestop and debugprofilestop() or 0
    local kind = QS.kind or "quest"
    local total = COUNT[kind] or 0
    local text = QS.text or ""
    local matInfo = QS.MaterialInfo()
    local matMode = (kind == "item") and #text == 0 and #matInfo.rows > 0
    local ready = QS.SearchState() == "ready"
    local ids = RES[kind] or {}
    if matMode then ids = matInfo.ids end
    local shown = math.min(#ids, MAX_ROWS)
    local zoneHome = (kind == "zone" and #text == 0)

    if matMode then
        QS.listHead:SetText(L["本职业施法材料"] .. string.format(L[" · %d 个"], #matInfo.ids))
    elseif zoneHome then
        local zn = ids[1] and MRX.ZoneName(ids[1]) or nil
        if zn then QS.listHead:SetText(L["当前区域"] .. " · " .. zn)
        else QS.listHead:SetText(L["区域"]) end
    elseif #text == 0 or not ready then
        QS.listHead:SetText(L["搜索"])
    else
        QS.listHead:SetText(KindText(kind) .. " · " .. string.format(L["共 %d 条结果"], total))
    end

    if QS.tabNote then
        local want = L["任务数据含本地补录与客户端"]
        if QS.__tabNote ~= want then
            QS.__tabNote = want
            QS.tabNote:SetText(want)
        end
    end

    if ((#text == 0 and not matMode) and not zoneHome) or shown == 0 then
        QS.__plNext = nil
        HiddenFrom(ROWS, 1)
        local note = QS.ListNote()
        if #text == 0 then
            if zoneHome and not ready then
                note:SetText(L["正在准备任务数据…"])
            else
                note:SetText(L["输入任务、NPC 或物品的名称或编号开始搜索"])
            end
        elseif not ready then
            note:SetText(L["正在准备任务数据…"])
        else
            note:SetText(L["没有符合条件的条目"])
        end
        note:Show()
        QS.listChild:SetHeight(1)
        QS.listScroll:SetVerticalScroll(0)
        QS.SyncScrollBar()
        return
    end

    if QS.emptyNote then QS.emptyNote:Hide() end
    local rowW = QS.listScroll:GetWidth() or (LIST_W - 2 * PAD - 10)
    HiddenFrom(ROWS, shown + 1)
    QS.listChild:SetHeight(math.max(1, shown * (ROW_H + ROW_GAP) - ROW_GAP))
    QS.SyncScrollBar()
    local fromI = 1
    if resume then
        fromI = QS.__plNext or 1
        if fromI < 1 then fromI = 1 end
        if fromI > shown then fromI = shown end
    end
    for i = fromI, shown do
        local r = ROWS[i]
        if not r then
            r = MakeRow(QS.listChild)
            ROWS[i] = r
        end
        local rec = { id = ids[i], kind = kind }
        if kind == "item" then rec.mat = matInfo.byId[ids[i]] end
        if QS.__rowTag then rec.tag = QS.__rowTag[ids[i]] end
        r:SetSize(rowW, ROW_H)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", QS.listChild, "TOPLEFT", 0, -((i - 1) * (ROW_H + ROW_GAP)))
        RowPaint(r, rec, QS.sel and QS.sel.id == rec.id and QS.sel.kind == rec.kind)
        r:Show()
        if debugprofilestop and (debugprofilestop() - __pl0) >= 1.5 and i < shown then
            QS.__plNext = i + 1
            C_Timer.After(0, function()
                if QS.page and QS.__plGen == gen then pcall(QS.PaintList, true) end
            end)
            return
        end
    end
    QS.__plNext = nil
end

function QS.Build(parent)
    if QS.page then return QS.page end
    local page = CreateFrame("Frame", nil, parent)
    page:SetAllPoints(parent)
    QS.page = page
    QS.text = ""
    QS.lastQuery = nil
    QS.kind = "zone"
    QS.sel = nil
    ResetRes()
    BuildSearchCard(page)
    BuildListCard(page)
    BuildDetailCard(page)
    if QS.tab then QS.tab.paint(QS.kind or "quest") end
    page:SetScript("OnShow", function()
        RefreshStatus()
        QS.Apply()
        if QS.kind == "zone" and #(QS.text or "") == 0 then QS.ZoneHomeRefresh() end
        QS.PaintList()
        QS.PaintDetail()
    end)
    return page
end

function QS.Open()
    if not QS.page then return end
    local typed = QS.eb and (QS.eb:GetText() or "") or ""
    local home = (#(QS.text or "") == 0 and #typed == 0)
    if home then
        QS.kind = "zone"
        QS.sel = nil
        QS.lastQuery = nil
        if QS.tab then QS.tab.paint("zone") end
    end
    if not QS.page:IsShown() then QS.page:Show() end
    RefreshStatus()
    QS.Apply()
    if QS.kind == "zone" and #(QS.text or "") == 0 then QS.ZoneHomeRefresh() end
    QS.PaintList()
    QS.PaintDetail()
    if home and QS.listScroll then
        QS.listScroll:SetVerticalScroll(0)
        QS.SyncScrollBar()
    end
end

function QS.Refresh(force)
    if not QS.page then return end
    RefreshStatus()
    local keep = force and QS.sel or nil
    QS.Apply(force)
    local zoneHome = (QS.kind == "zone" and #(QS.text or "") == 0)
    if zoneHome then QS.ZoneHomeRefresh() end
    if zoneHome and keep and keep.kind ~= "zone" then QS.sel = keep end
    if keep and not QS.sel then
        local ids = RES[keep.kind] or {}
        for i = 1, #ids do
            if ids[i] == keep.id then QS.sel = keep break end
        end
        if not QS.sel and QS.kind == "item" and #(QS.text or "") == 0 then
            local info = QS.MaterialInfo()
            if info.byId[keep.id] then QS.sel = keep end
        end
    end
    QS.PaintList()
    if QS.sel then QS.PaintDetail() end
end

function QS.RefreshLight()
    if not QS.page or not QS.page:IsShown() then return end
    QS.__lightToken = (QS.__lightToken or 0) + 1
    if QS.__lightPending then return end
    QS.__lightPending = true
    QS.__lightSeen = QS.__lightToken
    local function run()
        if not QS.page or not QS.page:IsShown() then
            QS.__lightPending = false
            return
        end
        if QS.__plNext ~= nil then
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0.2, run)
                return
            end
        end
        if QS.__lightSeen ~= QS.__lightToken then
            QS.__lightSeen = QS.__lightToken
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0.25, run)
                return
            end
        end
        QS.__lightPending = false
        for k in pairs(ISRCACHE) do ISRCACHE[k] = nil end
        if QS.kind == "zone" and #(QS.text or "") == 0 then QS.ZoneHomeRefresh() end
        QS.PaintList()
        if QS.sel then QS.PaintDetail() end
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0.3, run)
    else
        run()
    end
end

QS.__zoneEvt = CreateFrame("Frame")
QS.__zoneEvt:RegisterEvent("ZONE_CHANGED_NEW_AREA")
QS.__zoneEvt:RegisterEvent("ZONE_CHANGED")
QS.__zoneEvt:RegisterEvent("PLAYER_ENTERING_WORLD")
QS.__zoneEvt:SetScript("OnEvent", function()
    if not (QS.page and QS.page:IsShown()) then return end
    if QS.kind ~= "zone" or #(QS.text or "") > 0 then return end
    if QS.__zoneJob and QS.__zoneJob.Cancel then pcall(QS.__zoneJob.Cancel, QS.__zoneJob) end
    QS.__zoneJob = nil
    if not (C_Timer and type(C_Timer.After) == "function") then
        QS.ZoneHomeRefresh()
        QS.PaintList()
        QS.PaintDetail()
        return
    end
    QS.__zoneJob = C_Timer.After(0.3, function()
        QS.__zoneJob = nil
        if not (QS.page and QS.page:IsShown()) then return end
        if QS.kind ~= "zone" or #(QS.text or "") > 0 then return end
        QS.ZoneHomeRefresh()
        QS.PaintList()
        QS.PaintDetail()
    end)
end)

QS.__questEvt = CreateFrame("Frame")
QS.__questEvt:RegisterEvent("QUEST_TURNED_IN")
pcall(QS.__questEvt.RegisterEvent, QS.__questEvt, "QUEST_ACCEPTED")
pcall(QS.__questEvt.RegisterEvent, QS.__questEvt, "QUEST_REMOVED")
QS.__questEvt:SetScript("OnEvent", function()
    if not (QS.page and QS.page:IsVisible()) then return end
    if QS.__questJob then return end
    if not (C_Timer and type(C_Timer.After) == "function") then
        RefreshStatus()
        if QS.sel then QS.PaintDetail() end
        return
    end
    QS.__questJob = C_Timer.After(0.25, function()
        QS.__questJob = nil
        if not (QS.page and QS.page:IsVisible()) then return end
        RefreshStatus()
        if QS.sel then QS.PaintDetail() end
    end)
end)

function MRX.AreaName(area)
    return ZoneName(area)
end

QS.ZoneAllKeys = MRX.ZoneAllKeys
QS.ZoneName = MRX.ZoneName
QS.ZoneLevelRange = MRX.ZoneLevelRange
QS.ZoneSubText = MRX.ZoneSubText
QS.ZoneInstTable = MRX.ZoneInstTable
QS.AreaName = MRX.AreaName
QS.CurrentZoneKey = MRX.CurrentZoneKey
QS.MatchZoneKey = MRX.MatchZoneKey
ns.DFGeo = MRX
