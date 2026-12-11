local ns = _G.DF_NS or {}
local D = ns.QSData
if type(D) ~= "table" then return end

local S = {}
ns.LocalQuestDB = S

local function decode(pack)
    if type(pack) ~= "table" then return nil end
    local ids = {}
    local s = pack.ids or ""
    for tok in s:gmatch("%d+") do ids[#ids + 1] = tonumber(tok) end
    local n = #ids
    local blob = pack.blob or ""
    local offs = {}
    local start = 1
    for k = 1, n do
        offs[k] = start
        local nl = blob:find("\n", start, true)
        if nl then start = nl + 1 else start = #blob + 1 end
    end
    return { ids = ids, offs = offs, blob = blob, n = n }
end

local function indexOf(d, id)
    if not d then return nil end
    local ids, lo, hi = d.ids, 1, d.n
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        local v = ids[mid]
        if v == id then return mid elseif v < id then lo = mid + 1 else hi = mid - 1 end
    end
    return nil
end

local function lineOf(d, i)
    local st = d.offs[i]
    local en = (i < d.n) and (d.offs[i + 1] - 2) or #d.blob
    return d.blob:sub(st, en)
end

local function nameOf(d, id)
    local i = indexOf(d, id)
    if not i then return nil end
    return lineOf(d, i)
end

local function linesById(d, id)
    local i = indexOf(d, id)
    if not i then return nil end
    return lineOf(d, i)
end

local P = {
    quest = { name = decode(D.questName), startEnd = decode(D.questStartEnd) },
    npc = { name = decode(D.npcName), spawn = decode(D.npcSpawns) },
    item = { name = decode(D.itemName), drop = decode(D.itemDrops), vendor = decode(ns.QSItemVendors) },
    object = { name = decode(D.objName), spawn = decode(D.objSpawns) },
}

local QC = (type(ns.QSQuestChain) == "table") and decode(ns.QSQuestChain) or nil
local function chainParts(id)
    if not QC then return nil end
    local line = linesById(QC, id)
    if not line then return nil end
    local g, s, c, n = {}, {}, {}, {}
    for key, rest in line:gmatch("(%a):([^;]*)") do
        local t = (key == "g" and g) or (key == "s" and s) or (key == "c" and c) or (key == "n" and n)
        if t then
            for tok in rest:gmatch("%d+") do t[#t + 1] = tonumber(tok) end
        end
    end
    return g, s, c, n
end

local function numArray(s)
    local out = {}
    if type(s) == "string" then
        for tok in s:gmatch("%d+") do out[#out + 1] = tonumber(tok) end
    end
    return out
end

local function spawnsOf(d, id)
    local str = linesById(d, id)
    if not str then return nil end
    local out = {}
    for seg in str:gmatch("[^|]+") do
        local z, rest = seg:match("^(%-?%d+):(.*)$")
        if z then
            local zid = tonumber(z)
            local list = {}
            for pair in rest:gmatch("[^;]+") do
                local x, y = pair:match("^(%-?[%d%.]+),(%-?[%d%.]+)$")
                if x and y then list[#list + 1] = { tonumber(x), tonumber(y) } end
            end
            if #list > 0 then out[zid] = list end
        end
    end
    return out
end

local function dropsOf(d, id)
    local str = linesById(d, id)
    if not str then return nil, nil end
    local nstr = str:match("n:([^;]*)") or ""
    local ostr = str:match("o:([^;]*)$") or ""
    return numArray(nstr), numArray(ostr)
end

local function startEndOf(d, id)
    local str = linesById(d, id)
    if not str then return nil, nil end
    local sstr = str:match("s:([^;]*)") or ""
    local estr = str:match("e:([^;]*)$") or ""
    return numArray(sstr), numArray(estr)
end

local function fieldOf(kind, id, field)
    local p = P[kind]
    if not p then return nil end
    if field == "name" then return p.name and nameOf(p.name, id) end
    if kind == "npc" or kind == "object" then
        if field == "spawns" then return spawnsOf(p.spawn, id) end
        if field == "questStarts" or field == "questEnds" then return nil end
        return nil
    elseif kind == "item" then
        if field == "npcDrops" then local a = dropsOf(p.drop, id); return a or nil end
        if field == "objectDrops" then local _, b = dropsOf(p.drop, id); return b or nil end
        if field == "vendors" then
            local str = p.vendor and linesById(p.vendor, id)
            if not str then return nil end
            local out = {}
            for tok in str:gmatch("%d+") do out[#out + 1] = tonumber(tok) end
            if #out == 0 then return nil end
            return out
        end
        return nil
    elseif kind == "quest" then
        if field == "startedBy" then local s = startEndOf(p.startEnd, id); return s and { [1] = s } or nil end
        if field == "finishedBy" then local _, e = startEndOf(p.startEnd, id); return e and { [1] = e } or nil end
        return nil
    end
    return nil
end

S.QueryQuestSingle = function(id, field) return fieldOf("quest", id, field) end
S.QueryNPCSingle = function(id, field) return fieldOf("npc", id, field) end
S.QueryItemSingle = function(id, field) return fieldOf("item", id, field) end
S.QueryObjectSingle = function(id, field) return fieldOf("object", id, field) end

local DF_PRE, DF_NEXT = {}, {}
if type(ns.DungeonQuests) == "table" then
    for _, rows in pairs(ns.DungeonQuests) do
        if type(rows) == "table" then
            for i = 1, #rows do
                local row = rows[i]
                if type(row) == "table" then
                    local qid = tonumber(row[1])
                    local pre = row[9]
                    if qid and type(pre) == "table" and #pre > 0 then
                        DF_PRE[qid] = pre
                        for j = 1, #pre do
                            local p = tonumber(pre[j])
                            if p then
                                local t = DF_NEXT[p]
                                if not t then t = {}; DF_NEXT[p] = t end
                                local exists = false
                                for k = 1, #t do if t[k] == qid then exists = true break end end
                                if not exists then t[#t + 1] = qid end
                            end
                        end
                    end
                end
            end
        end
    end
end

if QC then
    local function addNext(pre, id)
        local t = DF_NEXT[pre]
        if not t then t = {}; DF_NEXT[pre] = t end
        for k = 1, #t do if t[k] == id then return end end
        t[#t + 1] = id
    end
    for i = 1, QC.n do
        local id = QC.ids[i]
        local g, s, c, n = chainParts(id)
        if s then for j = 1, #s do if s[j] then addNext(s[j], id) end end end
        if g then for j = 1, #g do if g[j] then addNext(g[j], id) end end end
        if n then for j = 1, #n do if n[j] then addNext(id, n[j]) end end end
    end
end

function S.GetQuest(id)
    local p = P.quest and P.quest.name
    if not (p and indexOf(p, id)) then
        if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
            local okc, nc = pcall(C_QuestLog.GetTitleForQuestID, id)
            if okc and type(nc) == "string" and nc ~= "" then return {} end
        end
        return nil
    end
    local r = {}
    local g, s, c, n = chainParts(id)
    if g and #g > 0 then r.preQuestGroup = g end
    if s and #s > 0 then r.preQuestSingle = s end
    if c and #c > 0 then r.childQuests = c end
    if n and #n > 0 then
        r.nextQuestInChain = n[1]
        if #n > 1 then
            local cc = r.childQuests
            if not cc then cc = {}; r.childQuests = cc end
            for k = 2, #n do cc[#cc + 1] = n[k] end
        end
    end
    if not r.preQuestSingle and not r.preQuestGroup and DF_PRE[id] then r.preQuestSingle = DF_PRE[id] end
    local extra = DF_NEXT[id]
    if extra then
        local cc = r.childQuests
        if not cc then cc = {}; r.childQuests = cc end
        for i = 1, #extra do
            local x = extra[i]
            local dup = false
            for j = 1, #cc do if cc[j] == x then dup = true break end end
            if not dup then cc[#cc + 1] = x end
        end
    end
    return r
end

S.GetQuestTagInfo = function() return nil end
S.IsFriendlyToPlayer = function() return true end

S.QuestPointers = (P.quest and P.quest.name and P.quest.name.ids) or {}
S.NPCPointers = (P.npc and P.npc.name and P.npc.name.ids) or {}
S.ItemPointers = (P.item and P.item.name and P.item.name.ids) or {}
S.ObjectPointers = (P.object and P.object.name and P.object.name.ids) or {}

local ZM = ns.QSZoneMap or {}
local ZoneDB = {}
ZoneDB.__dfLocal = true
function ZoneDB:GetUiMapIdByAreaId(area)
    area = tonumber(area)
    if not area or area <= 0 then return nil end
    local v = ZM[area]
    if type(v) == "number" and v > 0 then return v end
    if C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, area)
        if ok and info then return area end
    end
    return nil
end
ns.LocalZoneDB = ZoneDB

function S.DebugSearch(kind, query, limit)
    local p = P[kind] and P[kind].name
    if not p then return {} end
    local q = string.lower(tostring(query or ""))
    local out = {}
    for i = 1, p.n do
        local nm = lineOf(p, i)
        if string.find(string.lower(nm), q, 1, true) then
            out[#out + 1] = tostring(p.ids[i]) .. "=" .. nm
            if #out >= (limit or 5) then break end
        end
    end
    return out
end

function S.Stats()
    local out = {}
    for kind, p in pairs(P) do
        if p.name then out[#out + 1] = string.format("%s:%d", kind, p.name.n) end
    end
    return table.concat(out, " ")
end

function S.ScanKind(kind, query, limit)
    local p = P[kind]
    if not p or not p.name then return {} end
    local d = p.name
    local q = string.lower(tostring(query or ""))
    local out = {}
    if q == "" then return out end
    limit = limit or 40
    for i = 1, d.n do
        local nm = lineOf(d, i)
        local pos = string.find(string.lower(nm), q, 1, true)
        if pos then
            local sc
            if pos == 1 then
                if string.lower(nm) == q then sc = 100 else sc = 90 end
            else
                sc = 60
            end
            out[#out + 1] = { id = d.ids[i], name = nm, score = sc, len = #nm }
            if #out >= limit then break end
        end
    end
    if #out < limit and tonumber(q) then
        local qq = tostring(tonumber(q))
        for i = 1, d.n do
            local sid = tostring(d.ids[i])
            if string.find(sid, qq, 1, true) then
                out[#out + 1] = { id = d.ids[i], name = lineOf(d, i), score = 95, len = #sid }
                if #out >= limit then break end
            end
        end
    end
    return out
end

return S
