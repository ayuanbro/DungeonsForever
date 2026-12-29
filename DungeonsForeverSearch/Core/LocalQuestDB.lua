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
    local ids = d.ids
    if type(ids) ~= "table" then return nil end
    local lo, hi = 1, d.n or 0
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

local DF_PRE, DF_NEXT = {}, {}
local DF_NEXT_READY = false

local DETAIL_FIELDS = {
    questStartEnd = true, npcSpawns = true, itemDrops = true, objSpawns = true,
}

local SHARD_CACHE = {}
local SHARD_MAX = 12
local SHARD_MT = {}

local function shardManifest()
    local m = ns.__SearchStore and ns.__SearchStore("X-DFS-SDM") or nil
    if type(m) == "table" then return m end
    return nil
end

local function loadShard(field, si)
    local key = field .. "#" .. si
    local c = SHARD_CACHE[key]
    if c ~= nil then return c or nil end
    local v = ns.__SearchStore and ns.__SearchStore("X-DFS-SD-" .. field .. "-" .. si) or nil
    if type(v) ~= "table" then
        return nil
    end
    local cnt = 0
    for _ in pairs(SHARD_CACHE) do cnt = cnt + 1 end
    if cnt >= SHARD_MAX then
        for k in pairs(SHARD_CACHE) do SHARD_CACHE[k] = nil break end
    end
    SHARD_CACHE[key] = v
    return v
end

local function findShard(field, id)
    local man = shardManifest()
    local e = man and man[field]
    if type(e) ~= "table" or type(id) ~= "number" then return nil end
    local total = e.shards or 0
    if total < 1 then return nil end
    local lo, hi = 0, total - 1
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        local sh = loadShard(field, mid)
        if not sh then return nil end
        if id < sh.first then hi = mid - 1
        elseif id > sh.last then lo = mid + 1
        else return sh end
    end
    return nil
end

local function shardLine(field, id)
    local sh = findShard(field, id)
    if not sh then return nil end
    local lines = sh.__lines
    if not lines then
        lines = {}
        local nmap = {}
        local i = 0
        for tok in sh.ids:gmatch("%d+") do
            i = i + 1
            nmap[i] = tonumber(tok)
        end
        local j = 0
        for ln in (sh.blob .. "\n"):gmatch("([^\n]*)\n") do
            j = j + 1
            local num = nmap[j]
            if num then lines[num] = ln end
            if j >= i then break end
        end
        sh.__lines = lines
    end
    return lines[id]
end


local function linesById(d, id)
    if type(d) == "table" and d.shardField then
        return shardLine(d.shardField, id)
    end
    local i = indexOf(d, id)
    if not i then return nil end
    return lineOf(d, i)
end

local LAZY = {}

local function lazy(pack)
    local d
    local t = {}
    if type(pack) == "table" and pack.shardField then
        t.shardField = pack.shardField
        return t
    end
    LAZY[#LAZY + 1] = { box = t, reset = function() d = nil end }
    return setmetatable(t, {
        __index = function(self, k)
            if not d then d = decode(pack) or { ids = {}, offs = {}, blob = "", n = 0 } end
            local v = d[k]
            rawset(self, k, v)
            return v
        end,
    })
end

local SPEC = {
    quest = { name = "questName", startEnd = "questStartEnd" },
    npc = { name = "npcName", spawn = "npcSpawns" },
    item = { name = "itemName", drop = "itemDrops", vendor = "@QSItemVendors" },
    object = { name = "objName", spawn = "objSpawns" },
}

local NAME_FIELD = {
    item = "itemName", npc = "npcName", object = "objName", quest = "questName",
}

local NAME_PAGES = {}
local NAME_BOUNDS = {}

local function nameManifest()
    local m = ns.__SearchStore and ns.__SearchStore("X-DFS-NM") or nil
    if type(m) == "table" then return m end
    return nil
end

local function isTW()
    local f = _G.DF_Locale
    if type(f) == "function" then
        local ok, v = pcall(f)
        if ok and v == "zhTW" then return true end
    end
    return false
end

local function nameField(kind)
    local base = NAME_FIELD[kind]
    if not base then return nil end
    if isTW() then
        local man = nameManifest()
        if type(man) == "table" and type(man[base .. "TW"]) == "table" then
            return base .. "TW"
        end
    end
    return base
end

local function nameTotal(field)
    local man = nameManifest()
    local e = man and man[field]
    return (type(e) == "table" and e.n) or 0
end

local function namePageCount(field)    local c = NAME_PAGES[field]
    if c ~= nil then return c end
    local man = nameManifest()
    local e = man and man[field]
    c = (type(e) == "table" and e.pages) or 0
    if c > 0 then NAME_PAGES[field] = c end
    return c
end

local function pageBounds(field, pi)
    local b = NAME_BOUNDS[field .. "#" .. pi]
    if b then
        if b[1] == -1 then return nil end
        return b[1], b[2]
    end
    local page = ns.__SearchStore and ns.__SearchStore("X-DFS-N-" .. field .. "-" .. pi) or nil
    if type(page) ~= "table" then
        return nil
    end
    local first, last
    for tok in (page.ids or ""):gmatch("%d+") do
        local n = tonumber(tok)
        if not first then first = n end
        last = n
    end
    if not first then
        NAME_BOUNDS[field .. "#" .. pi] = { -1, -1 }
        return nil
    end
    NAME_BOUNDS[field .. "#" .. pi] = { first, last }
    return first, last
end

local function scanNamePages(field, query, limit, onHit)
    local np = namePageCount(field)
    if np < 1 or query == "" then return 0 end
    local found = 0
    local q = string.lower(query)
    for pi = 0, np - 1 do
        local page = ns.__SearchStore and ns.__SearchStore("X-DFS-N-" .. field .. "-" .. pi) or nil
        if type(page) == "table" then
            local ids = page.ids or ""
            local blob = page.blob or ""
            local blen = #blob
            if blen > 0 then
                local blobLower = page.__lower
                if not blobLower then
                    blobLower = string.lower(blob)
                    page.__lower = blobLower
                end
                local hitAt = string.find(blobLower, q, 1, true)
                if hitAt then
                    local lineStart = {}
                    local lineEnd = {}
                    local idList = {}
                    local pos = 1
                    local lineNo = 0
                    for tok in ids:gmatch("%d+") do
                        lineNo = lineNo + 1
                        idList[lineNo] = tonumber(tok)
                        local nl = blob:find("\n", pos, true)
                        lineEnd[lineNo] = (nl and (nl - 1) or blen)
                        lineStart[lineNo] = pos
                        pos = nl and (nl + 1) or (blen + 1)
                    end
                    local lo, hi = 1, lineNo
                    while hitAt do
                        local hitIdx
                        while lo <= hi do
                            local mid = math.floor((lo + hi) / 2)
                            if lineEnd[mid] < hitAt then
                                lo = mid + 1
                            elseif lineStart[mid] > hitAt then
                                hi = mid - 1
                            else
                                hitIdx = mid
                                break
                            end
                        end
                        local idx = hitIdx
                        if idx then
                            local nm = blob:sub(lineStart[idx], lineEnd[idx])
                            if nm ~= "" then
                                found = found + 1
                                onHit(idList[idx], nm)
                                if found >= limit then return found end
                            end
                            hitAt = string.find(blobLower, q, (lineEnd[idx] + 2), true)
                        else
                            hitAt = string.find(blobLower, q, (hitAt + 1), true)
                        end
                        lo, hi = 1, lineNo
                    end
                end
            end
        end
    end
    return found
end

local function nameByIdPaged(field, id)
    local np = namePageCount(field)
    if np < 1 or type(id) ~= "number" then return nil end
    local target = tostring(id)
    for pi = 0, np - 1 do
        local f, l = pageBounds(field, pi)
        if f and id >= f and id <= l then
            local page = ns.__SearchStore and ns.__SearchStore("X-DFS-N-" .. field .. "-" .. pi) or nil
            if type(page) == "table" then
                local blob = page.blob or ""
                local blen = #blob
                local pos = 1
                for tok in (page.ids or ""):gmatch("%d+") do
                    local nl = blob:find("\n", pos, true)
                    local en = nl and (nl - 1) or blen
                    local nm = blob:sub(pos, en)
                    pos = nl and (nl + 1) or (blen + 1)
                    if tok == target then return nm end
                end
            end
            return nil
        end
    end
    return nil
end

local function makeSlot(kind, fields)
    local slot = {}
    setmetatable(slot, {
        __index = function(self, field)
            local key = fields[field]
            if not key then return nil end
            local v
            if field == "name" and NAME_FIELD[kind] then
                local nf = nameField(kind) or NAME_FIELD[kind]
                v = { n = nameTotal(nf), paged = true }
            elseif DETAIL_FIELDS[key] then
                v = lazy({ shardField = key })
            else
                local src = key:sub(1, 1) == "@" and ns[key:sub(2)] or D[key]
                v = lazy(src)
            end
            rawset(self, field, v)
            return v
        end,
    })
    return slot
end

local P = {}
for kind, fields in pairs(SPEC) do
    P[kind] = makeSlot(kind, fields)
end

local QCv
local QREQ
local QREQ_READY = false
local REQUPDATE

function S.ReleaseCaches()
    for i = 1, #LAZY do
        local e = LAZY[i]
        for k in pairs(e.box) do rawset(e.box, k, nil) end
        if e.reset then e.reset() end
    end
    for i = #LAZY, 1, -1 do LAZY[i] = nil end
    for k in pairs(SHARD_CACHE) do SHARD_CACHE[k] = nil end
    for k in pairs(NAME_BOUNDS) do NAME_BOUNDS[k] = nil end
    for k in pairs(DF_NEXT) do DF_NEXT[k] = nil end
    DF_NEXT_READY = false
    for kind in pairs(SPEC) do P[kind] = nil end
    for kind, fields in pairs(SPEC) do
        P[kind] = makeSlot(kind, fields)
    end
    QCv = nil
    if REQUPDATE then REQUPDATE() end
end
local function chainParts(id)
    if QCv == nil then
        local raw = ns.QSQuestChain
        if type(raw) == "table" and raw.ids ~= nil then
            QCv = lazy(raw)
        else
            return nil
        end
    end
    if not QCv then return nil end
    local line = linesById(QCv, id)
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

local NPC_START_OF, NPC_END_OF, OBJ_START_OF, OBJ_END_OF
local REQ_OF

local function fieldOf(kind, id, field)
    local p = P[kind]
    if not p then return nil end
    if field == "name" then
        local nf = nameField(kind)
        if nf then return nameByIdPaged(nf, id) end
        return p.name and nameOf(p.name, id)
    end
    if kind == "npc" or kind == "object" then
        if field == "spawns" then return spawnsOf(p.spawn, id) end
        if field == "questStarts" then
            if kind == "npc" then return NPC_START_OF and NPC_START_OF(id) end
            return OBJ_START_OF and OBJ_START_OF(id)
        end
        if field == "questEnds" then
            if kind == "npc" then return NPC_END_OF and NPC_END_OF(id) end
            return OBJ_END_OF and OBJ_END_OF(id)
        end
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
        if field == "questStarts" then
            if type(S.GetItemQuestStarts) == "function" then return S.GetItemQuestStarts(id) end
            return nil
        end
    elseif kind == "quest" then
        if field == "startedBy" then local s = startEndOf(p.startEnd, id); return s and { [1] = s } or nil end
        if field == "finishedBy" then local _, e = startEndOf(p.startEnd, id); return e and { [1] = e } or nil end
        local rq = REQ_OF and REQ_OF(id)
        if rq then
            if field == "requiredLevel" then return rq.requiredLevel end
            if field == "questLevel" then return rq.questLevel end
            if field == "requiredRaces" then return rq.requiredRaces end
            if field == "requiredClasses" then return rq.requiredClasses end
            if field == "zoneOrSort" then return rq.zoneOrSort end
            if field == "requiredSkill" then return rq.requiredSkill end
            if field == "requiredMinRep" then return rq.requiredMinRep end
            if field == "requiredMaxRep" then return rq.requiredMaxRep end
            if field == "reputationReward" then return rq.reputationReward end
            if field == "reputationRewardHorde" then return rq.reputationRewardHorde end
            if field == "reputationRewardAlliance" then return rq.reputationRewardAlliance end
            if field == "questFlags" then return rq.questFlags end
            if field == "specialFlags" then return rq.specialFlags end
            if field == "parentQuest" then return rq.parentQuest end
            if field == "exclusiveTo" then return rq.exclusiveTo end
            if field == "breadcrumbForQuestId" then return rq.breadcrumbForQuestId end
        end
        return nil
    end
    return nil
end

S.QueryQuestSingle = function(id, field) return fieldOf("quest", id, field) end
S.QueryNPCSingle = function(id, field) return fieldOf("npc", id, field) end
S.QueryItemSingle = function(id, field) return fieldOf("item", id, field) end
S.QueryObjectSingle = function(id, field) return fieldOf("object", id, field) end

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

local function buildNextIndex()
    if DF_NEXT_READY then return end
    DF_NEXT_READY = true
    local raw = ns.QSQuestChain
    if type(raw) ~= "table" then return end
    local ids = raw.ids
    local blob = raw.blob
    if type(ids) ~= "string" or type(blob) ~= "string" then return end
    local function addNext(pre, id)
        local t = DF_NEXT[pre]
        if not t then t = {}; DF_NEXT[pre] = t end
        for k = 1, #t do if t[k] == id then return end end
        t[#t + 1] = id
    end
    local cursor = 1
    for tok in ids:gmatch("%d+") do
        local id = tonumber(tok)
        local nl = blob:find("\n", cursor, true)
        local en = nl and (nl - 1) or #blob
        local line = blob:sub(cursor, en)
        cursor = nl and (nl + 1) or (#blob + 1)
        if id then
            for key, rest in line:gmatch("(%a):([^;]*)") do
                if key == "s" or key == "g" then
                    for v in rest:gmatch("%d+") do
                        local pv = tonumber(v)
                        if pv then addNext(pv, id) end
                    end
                elseif key == "n" then
                    for v in rest:gmatch("%d+") do
                        local nv = tonumber(v)
                        if nv then addNext(id, nv) end
                    end
                end
            end
        end
    end
end

local function loadReqData()
    if QREQ_READY then return end
    local T2 = ns.__SearchStoreText
    if not T2 then return end
    local raw = T2("X-DFS-QREQ")
    if type(raw) ~= "string" then return end
    QREQ_READY = true
    local t = {}
    for line in raw:gmatch("[^\n]+") do
        local qid, rest = line:match("^(%d+)|(.*)$")
        if qid then t[tonumber(qid)] = rest end
    end
    QREQ = t
end

local function parseKV(s)
    local out = {}
    if type(s) ~= "string" then return out end
    for seg in s:gmatch("[^;]+") do
        local k, v = seg:match("^(%d+)=(.*)$")
        if k then out[tonumber(k)] = v end
    end
    return out
end

local function numList(s)
    local out = {}
    if type(s) ~= "string" or s == "" then return out end
    for tok in s:gmatch("%-?%d+") do out[#out + 1] = tonumber(tok) end
    return out
end

local function repList(s)
    local out = {}
    if type(s) ~= "string" or s == "" then return out end
    for seg in s:gmatch("[^,]+") do
        local fid, val = seg:match("^(%-?%d+):(%-?[%d%.]+)$")
        if fid and val then out[#out + 1] = { tonumber(fid), tonumber(val) } end
    end
    return out
end

local function splitSlash(s)
    local out = {}
    if type(s) ~= "string" then return out end
    if s == "" then return out end
    for part in (s .. "/"):gmatch("([^/]*)/") do out[#out + 1] = part end
    return out
end

local RACE_BITS = {
    { 1, "人类" }, { 2, "兽人" }, { 4, "矮人" }, { 8, "暗夜精灵" },
    { 16, "亡灵" }, { 32, "牛头人" }, { 64, "侏儒" }, { 128, "巨魔" },
    { 512, "血精灵" }, { 1024, "德莱尼" },
}

local CLASS_BITS = {
    { 1, "战士" }, { 2, "圣骑士" }, { 4, "猎人" }, { 8, "潜行者" },
    { 16, "牧师" }, { 32, "死亡骑士" }, { 64, "萨满" }, { 128, "法师" },
    { 256, "术士" }, { 1024, "德鲁伊" },
}

local function namesFromMask(mask, bits)
    local n = tonumber(mask) or 0
    if n <= 0 then return nil end
    local out = {}
    for i = 1, #bits do
        if n % (bits[i][1] * 2) >= bits[i][1] then out[#out + 1] = bits[i][2] end
    end
    if #out == 0 then return nil end
    if #out == #bits then return "全部" end
    return table.concat(out, "、")
end

function S.RacesOf(mask)
    return namesFromMask(mask, RACE_BITS)
end

function S.ClassesOf(mask)
    return namesFromMask(mask, CLASS_BITS)
end

function S.RepeatableKind(flags, special)
    local f = tonumber(flags) or 0
    local sp = tonumber(special) or 0
    if f % 1048576 >= 524288 then return "daily" end
    if sp % 512 >= 256 then return "weekly" end
    if sp % 256 >= 128 then return "monthly" end
    if sp % 2 >= 1 then return "repeatable" end
    if f % 2 >= 1 then return "repeatable" end
    return nil
end

function S.RepeatableOf(flags, special)
    local kind = S.RepeatableKind(flags, special)
    if kind == "daily" then return "每日" end
    if kind == "weekly" then return "每周" end
    if kind == "monthly" then return "每月" end
    if kind == "repeatable" then return "可重复" end
    return nil
end

function S.GetQuestReq(id)
    if type(id) ~= "number" then return nil end
    loadReqData()
    local line = QREQ and QREQ[id]
    if not line then return nil end
    local kv = parseKV(line)
    local rec = {}
    if kv[4] then rec.requiredLevel = tonumber(kv[4]) end
    if kv[5] then rec.questLevel = tonumber(kv[5]) end
    if kv[6] then rec.requiredRaces = tonumber(kv[6]) end
    if kv[7] then rec.requiredClasses = tonumber(kv[7]) end
    if kv[17] then rec.zoneOrSort = tonumber(kv[17]) end
    if kv[18] then rec.requiredSkill = numList(kv[18]) end
    if kv[19] then rec.requiredMinRep = numList(kv[19]) end
    if kv[20] then rec.requiredMaxRep = numList(kv[20]) end
    if kv[26] then rec.reputationReward = repList(kv[26]) end
    if kv[28] ~= nil then rec.reputationRewardHorde = repList(kv[28]) end
    if kv[29] ~= nil then rec.reputationRewardAlliance = repList(kv[29]) end
    if kv[23] then rec.questFlags = tonumber(kv[23]) end
    if kv[24] then rec.specialFlags = tonumber(kv[24]) end
    if kv[25] then rec.parentQuest = tonumber(kv[25]) end
    if kv[27] then rec.breadcrumbForQuestId = tonumber(kv[27]) end
    if kv[16] then rec.exclusiveTo = numList(kv[16]) end
    if kv[2] then
        local segs = splitSlash(kv[2])
        rec.startedByNpc = numList(segs[1])
        rec.startedByObject = numList(segs[2])
        rec.startedByItem = numList(segs[3])
    end

    if kv[3] then
        local segs = splitSlash(kv[3])
        rec.finishedByNpc = numList(segs[1])
        rec.finishedByObject = numList(segs[2])
    end
    if kv[10] then rec.objectiveIds = numList(kv[10]) end
    return rec
end

REQ_OF = S.GetQuestReq

local FQ
local FQ_READY = false

function S.IsReqReady()
    loadReqData()
    return QREQ_READY
end

local function fqAdd(map, fid, side, qid)
    if type(fid) ~= "number" or type(qid) ~= "number" then return end
    local m = map[fid]
    if not m then m = { H = {}, A = {} }; map[fid] = m end
    local arr = m[side]
    arr[#arr + 1] = qid
end

local function buildFactionQuests()
    if FQ_READY then return end
    loadReqData()
    if not QREQ_READY then return end
    local map = {}
    for qid, line in pairs(QREQ) do
        local kv = parseKV(line)
        local static = kv[26] and repList(kv[26]) or nil
        local rh = kv[28] ~= nil and repList(kv[28]) or static
        local ra = kv[29] ~= nil and repList(kv[29]) or static
        if rh then
            for i = 1, #rh do
                if rh[i][2] ~= 0 then fqAdd(map, rh[i][1], "H", qid) end
            end
        end
        if ra then
            for i = 1, #ra do
                if ra[i][2] ~= 0 then fqAdd(map, ra[i][1], "A", qid) end
            end
        end
        local mn = kv[19] and numList(kv[19]) or nil
        if mn and mn[1] and mn[2] and mn[2] ~= 0 then
            fqAdd(map, mn[1], "H", qid)
            fqAdd(map, mn[1], "A", qid)
        end
        local mx = kv[20] and numList(kv[20]) or nil
        if mx and mx[1] and mx[2] and mx[2] ~= 0 then
            fqAdd(map, mx[1], "H", qid)
            fqAdd(map, mx[1], "A", qid)
        end
    end
    for _, sides in pairs(map) do
        for _, arr in pairs(sides) do
            table.sort(arr)
            local n = 0
            for i = 1, #arr do
                if arr[i] ~= arr[n] then n = n + 1; arr[n] = arr[i] end
            end
            for i = n + 1, #arr do arr[i] = nil end
        end
    end
    FQ = map
    FQ_READY = true
end

function S.GetFactionQuests(fid, side)
    if type(fid) ~= "number" then return nil end
    buildFactionQuests()
    if not FQ_READY then return nil end
    local key = (side == "H" or side == "horde") and "H" or "A"
    local m = FQ[fid]
    return m and m[key] or nil
end

local function loadIdx(key)
    local T2 = ns.__SearchStoreText
    if not T2 then return nil end
    local raw = T2(key)
    if type(raw) ~= "string" then return nil end
    local t = {}
    for line in raw:gmatch("[^\n]+") do
        local nid, rest = line:match("^(%d+):(.*)$")
        if nid then t[tonumber(nid)] = numList(rest) end
    end
    return t
end

local NPC_S, NPC_E, OBJ_S, OBJ_E, ITEM_S
local IDX_READY = false
local IDX_QUEUE = nil
local IDX_PENDING = false
local IDX_TRIES = 0

REQUPDATE = function()
    QREQ = nil
    QREQ_READY = false
    FQ = nil
    FQ_READY = false
    NPC_S, NPC_E, OBJ_S, OBJ_E, ITEM_S = nil, nil, nil, nil, nil
    IDX_READY = false
    IDX_QUEUE = nil
    IDX_PENDING = false
    IDX_TRIES = 0
end

local function idxSet(key, v)
    if key == "X-DFS-NPCSTART" then NPC_S = v
    elseif key == "X-DFS-NPCEND" then NPC_E = v
    elseif key == "X-DFS-OBJSTART" then OBJ_S = v
    elseif key == "X-DFS-OBJEND" then OBJ_E = v
    elseif key == "X-DFS-ITEMSTART" then ITEM_S = v end
end

local function idxStep()
    if IDX_READY then IDX_PENDING = false return end
    local q = IDX_QUEUE
    if not q then IDX_PENDING = false return end
    local t0 = debugprofilestop and debugprofilestop() or 0
    local retry
    while #q > 0 do
        local item = table.remove(q, 1)
        local v = loadIdx(item[1])
        if v ~= nil then
            idxSet(item[1], v)
        else
            if not retry then retry = {} end
            retry[#retry + 1] = item
        end
        if debugprofilestop and (debugprofilestop() - t0) >= 1.5 then break end
    end
    if retry then
        for i = 1, #retry do q[#q + 1] = retry[i] end
    end
    if #q > 0 then
        IDX_TRIES = IDX_TRIES + 1
        if IDX_TRIES > 120 then
            IDX_QUEUE = nil
            IDX_PENDING = false
            return
        end
        IDX_PENDING = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0.25, idxStep)
        else
            idxStep()
        end
        return
    end
    IDX_READY = (NPC_S ~= nil and NPC_E ~= nil and OBJ_S ~= nil and OBJ_E ~= nil and ITEM_S ~= nil)
    IDX_PENDING = false
    if IDX_READY then
        if ns.__SearchRequery then pcall(ns.__SearchRequery) end
        local QS = ns.QuestSearchModule
        if QS and QS.page and QS.page:IsShown() and QS.RefreshLight then pcall(QS.RefreshLight) end
    end
end

local function loadIdxAll()
    if IDX_READY then return end
    if not IDX_QUEUE then
        local q = {}
        local function add(key, val)
            if val == nil then q[#q + 1] = { key } end
        end
        add("X-DFS-NPCSTART", NPC_S)
        add("X-DFS-NPCEND", NPC_E)
        add("X-DFS-OBJSTART", OBJ_S)
        add("X-DFS-OBJEND", OBJ_E)
        add("X-DFS-ITEMSTART", ITEM_S)
        IDX_QUEUE = q
        IDX_PENDING = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0, idxStep)
        else
            idxStep()
        end
    end
end

function S.GetNpcQuestStarts(npcId)
    loadIdxAll()
    return NPC_S and NPC_S[npcId] or nil
end

function S.GetNpcQuestEnds(npcId)
    loadIdxAll()
    return NPC_E and NPC_E[npcId] or nil
end

function S.GetObjectQuestStarts(objId)
    loadIdxAll()
    return OBJ_S and OBJ_S[objId] or nil
end

function S.GetObjectQuestEnds(objId)
    loadIdxAll()
    return OBJ_E and OBJ_E[objId] or nil
end

function S.GetItemQuestStarts(itemId)
    loadIdxAll()
    return ITEM_S and ITEM_S[itemId] or nil
end

local ITEMQ
local ITEMQ_READY = false

local ITEMQ_POS = nil
local ITEMQ_RAW = nil
local ITEMQ_T = nil
local ITEMQ_PARSING = false

local function itemQStep()
    if ITEMQ_READY then ITEMQ_PARSING = false return end
    local raw = ITEMQ_RAW
    if type(raw) ~= "string" then ITEMQ_PARSING = false return end
    local t = ITEMQ_T
    local pos = ITEMQ_POS or 1
    local n = #raw
    local t0 = debugprofilestop and debugprofilestop() or 0
    while pos <= n do
        local e = string.find(raw, "\n", pos, true)
        if not e then e = n + 1 end
        local line = string.sub(raw, pos, e - 1)
        pos = e + 1
        if line ~= "" then
            local iid, rest = line:match("^(%d+)|(.*)$")
            if iid then
                local out = {}
                for seg in rest:gmatch("[^;]+") do
                    local qid, kinds = seg:match("^(%d+):(%a*)$")
                    if qid then
                        out[#out + 1] = { id = tonumber(qid), kinds = kinds or "" }
                    end
                end
                if #out > 0 then t[tonumber(iid)] = out end
            end
        end
        if debugprofilestop and (debugprofilestop() - t0) >= 1.2 then
            ITEMQ_POS = pos
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0, itemQStep)
            else
                itemQStep()
            end
            return
        end
    end
    ITEMQ = t
    ITEMQ_READY = true
    ITEMQ_POS = nil
    ITEMQ_RAW = nil
    ITEMQ_T = nil
    ITEMQ_PARSING = false
    if ns.__SearchRequery then pcall(ns.__SearchRequery) end
end

local function loadItemQ()
    if ITEMQ_READY then return end
    if ITEMQ_PARSING then return end
    local T2 = ns.__SearchStoreText
    if not T2 then return end
    local raw = T2("X-DFS-ITEMQ")
    if type(raw) ~= "string" then return end
    ITEMQ_RAW = raw
    ITEMQ_T = {}
    ITEMQ_POS = 1
    ITEMQ_PARSING = true
    itemQStep()
end

function S.GetItemQuests(itemId)
    if type(itemId) ~= "number" then return nil end
    loadItemQ()
    return ITEMQ and ITEMQ[itemId] or nil
end


NPC_START_OF = S.GetNpcQuestStarts
NPC_END_OF = S.GetNpcQuestEnds
OBJ_START_OF = S.GetObjectQuestStarts
OBJ_END_OF = S.GetObjectQuestEnds

function S.GetQuest(id)
    local has = nameByIdPaged("questName", id) ~= nil
    if not has then
        if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function" then
            local okc, nc = pcall(C_QuestLog.GetTitleForQuestID, id)
            if okc and type(nc) == "string" and nc ~= "" then return {} end
        end
        return nil
    end
    local r = {}
    buildNextIndex()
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
    if not r.preQuestSingle and not r.preQuestGroup then
        local extbl = type(ns.DungeonQuestExtInfo) == "table" and ns.DungeonQuestExtInfo or nil
        if not extbl and type(ns.EnsureDungeonQuestExtInfo) == "function" then
            local ok, v = pcall(ns.EnsureDungeonQuestExtInfo)
            if ok and type(v) == "table" then extbl = v end
        end
        local ext = type(extbl) == "table" and extbl[id] or nil
        if type(ext) == "table" and type(ext.pre) == "table" and #ext.pre > 0 then
            local pre = {}
            for i = 1, #ext.pre do pre[i] = ext.pre[i] end
            r.preQuestSingle = pre
        end
    end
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
    local req = S.GetQuestReq(id)
    if req then
        if req.requiredLevel and req.requiredLevel > 0 then r.requiredLevel = req.requiredLevel end
        if req.questLevel and req.questLevel > 0 then r.questLevel = req.questLevel end
        if req.requiredRaces and req.requiredRaces > 0 then r.requiredRaces = req.requiredRaces end
        if req.requiredClasses and req.requiredClasses > 0 then r.requiredClasses = req.requiredClasses end
        if req.zoneOrSort then r.zoneOrSort = req.zoneOrSort end
        if req.requiredSkill and #req.requiredSkill > 0 then r.requiredSkill = req.requiredSkill end
        if req.requiredMinRep and #req.requiredMinRep > 0 then r.requiredMinRep = req.requiredMinRep end
        if req.requiredMaxRep and #req.requiredMaxRep > 0 then r.requiredMaxRep = req.requiredMaxRep end
        if req.reputationReward and #req.reputationReward > 0 then r.reputationReward = req.reputationReward end
        if req.reputationRewardHorde then r.reputationRewardHorde = req.reputationRewardHorde end
        if req.reputationRewardAlliance then r.reputationRewardAlliance = req.reputationRewardAlliance end
        if req.questFlags then r.questFlags = req.questFlags end
        if req.specialFlags then r.specialFlags = req.specialFlags end
        if req.parentQuest then r.parentQuest = req.parentQuest end
        if req.breadcrumbForQuestId then r.breadcrumbForQuestId = req.breadcrumbForQuestId end
        if req.exclusiveTo and #req.exclusiveTo > 0 then r.exclusiveTo = req.exclusiveTo end
        if req.startedByNpc and #req.startedByNpc > 0 then r.startedByNpc = req.startedByNpc end
        if req.startedByObject and #req.startedByObject > 0 then r.startedByObject = req.startedByObject end
        if req.startedByItem and #req.startedByItem > 0 then r.startedByItem = req.startedByItem end
        if req.finishedByNpc and #req.finishedByNpc > 0 then r.finishedByNpc = req.finishedByNpc end
        if req.finishedByObject and #req.finishedByObject > 0 then r.finishedByObject = req.finishedByObject end
        local sN, sO, sI = req.startedByNpc, req.startedByObject, req.startedByItem
        if (sN and #sN > 0) or (sO and #sO > 0) or (sI and #sI > 0) then
            r.Starts = { NPC = sN, GameObject = sO, Item = sI }
        end
        local fN, fO = req.finishedByNpc, req.finishedByObject
        if (fN and #fN > 0) or (fO and #fO > 0) then
            r.Finisher = { NPC = fN, GameObject = fO }
        end
    end
    return r
end

function S.GetQuestPrereqs(id)
    if type(id) ~= "number" then return nil end
    local r = {}
    buildNextIndex()
    local g, s = chainParts(id)
    if g and #g > 0 then r.preQuestGroup = g end
    if s and #s > 0 then r.preQuestSingle = s end
    if not r.preQuestSingle and not r.preQuestGroup and DF_PRE[id] then r.preQuestSingle = DF_PRE[id] end
    if not r.preQuestSingle and not r.preQuestGroup then
        local extbl = type(ns.DungeonQuestExtInfo) == "table" and ns.DungeonQuestExtInfo or nil
        if not extbl and type(ns.EnsureDungeonQuestExtInfo) == "function" then
            local ok, v = pcall(ns.EnsureDungeonQuestExtInfo)
            if ok and type(v) == "table" then extbl = v end
        end
        local ext = type(extbl) == "table" and extbl[id] or nil
        if type(ext) == "table" and type(ext.pre) == "table" and #ext.pre > 0 then
            local pre = {}
            for i = 1, #ext.pre do pre[i] = ext.pre[i] end
            r.preQuestSingle = pre
        end
    end
    if next(r) == nil then return nil end
    return r
end

S.GetQuestTagInfo = function() return nil end
S.IsFriendlyToPlayer = function() return true end

local function lazyPtr(getPack)
    local arr
    local t = {}
    local function fill()
        if arr then return arr end
        local pack = getPack()
        local ids = type(pack) == "table" and pack.ids or nil
        arr = (type(ids) == "table") and ids or {}
        for i = 1, #arr do rawset(t, i, arr[i]) end
        return arr
    end
    return setmetatable(t, {
        __index = function(_, k)
            local a = fill()
            return a[k]
        end,
        __len = function() return #fill() end,
    })
end
S.QuestPointers = lazyPtr(function() return P.quest and P.quest.name end)
S.NPCPointers = lazyPtr(function() return P.npc and P.npc.name end)
S.ItemPointers = lazyPtr(function() return P.item and P.item.name end)
S.ObjectPointers = lazyPtr(function() return P.object and P.object.name end)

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
    if not p then return {} end
    local q = string.lower(tostring(query or ""))
    local out = {}
    if q == "" then return out end
    limit = limit or 40
    local nf = nameField(kind)
    if nf then
        scanNamePages(nf, q, limit, function(id, nm)
            local pos = string.find(string.lower(nm), q, 1, true) or 1
            local sc
            if pos == 1 then
                if string.lower(nm) == q then sc = 100 else sc = 90 end
            else
                sc = 60
            end
            out[#out + 1] = { id = id, name = nm, score = sc, len = #nm }
        end)
        if #out < limit and tonumber(q) then
            local qq = tostring(tonumber(q))
            scanNamePages(nf, qq, limit - #out, function(id, nm)
                out[#out + 1] = { id = id, name = nm, score = 95, len = #tostring(id) }
            end)
        end
        return out
    end
    local d = p.name
    if not d then return {} end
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
end


function S.OnDataDecoded()
    if ITEMQ_READY or ITEMQ_PARSING then return end
    loadItemQ()
end

if not ITEMQ_READY and not ITEMQ_PARSING then loadItemQ() end

return S
