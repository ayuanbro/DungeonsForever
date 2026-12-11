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
        SHARD_CACHE[key] = false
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
    NAME_PAGES[field] = c
    return c
end

local function pageBounds(field, pi)
    local b = NAME_BOUNDS[field .. "#" .. pi]
    if b then return b[1], b[2] end
    local page = ns.__SearchStore and ns.__SearchStore("X-DFS-N-" .. field .. "-" .. pi) or nil
    if type(page) ~= "table" then
        NAME_BOUNDS[field .. "#" .. pi] = { -1, -1 }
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
    for pi = 0, np - 1 do
        local page = ns.__SearchStore and ns.__SearchStore("X-DFS-N-" .. field .. "-" .. pi) or nil
        if type(page) == "table" then
            local ids = page.ids or ""
            local blob = page.blob or ""
            local blen = #blob
            local pos = 1
            for tok in ids:gmatch("%d+") do
                local nl = blob:find("\n", pos, true)
                local en = nl and (nl - 1) or blen
                local nm = blob:sub(pos, en)
                pos = nl and (nl + 1) or (blen + 1)
                if nm ~= "" and string.find(string.lower(nm), query, 1, true) then
                    found = found + 1
                    onHit(tonumber(tok), nm)
                    if found >= limit then return found end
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
                v = { n = nameTotal(NAME_FIELD[kind]), paged = true }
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

local function fieldOf(kind, id, field)
    local p = P[kind]
    if not p then return nil end
    if field == "name" then
        local nf = NAME_FIELD[kind]
        if nf then return nameByIdPaged(nf, id) end
        return p.name and nameOf(p.name, id)
    end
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
    local nf = NAME_FIELD[kind]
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

return S
