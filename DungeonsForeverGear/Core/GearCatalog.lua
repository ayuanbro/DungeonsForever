local ns = _G.DF_NS or {}

local Store = ns.GearStore
local addon = ...

local G = {}
ns.GearCatalog = G

local P = "X-DFG-ITEM"

local count = 0
local pageSize = 500
local numPages = 0
local ids = nil
local nums = nil
local pageCache = {}
local nameCache = {}
local iconCache = {}
local pageOfId = nil

local function metaInt(key)
    local v = C_AddOns.GetAddOnMetadata(addon, key)
    return tonumber(v)
end

local function normIcon(ic)
    if type(ic) == "string" and ic ~= "" then
        local n = tonumber(ic)
        if n ~= nil then return n end
    end
    return ic
end

local function rawPos(id)
    local lo, hi = 1, #ids
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        local v = ids[mid]
        if v < id then
            lo = mid + 1
        elseif v > id then
            hi = mid - 1
        else
            return mid, false
        end
    end
    return lo, true
end

local extraMerged = false

local function mergeExtraPool()
    local pool = ns.GearExtraPool
    if type(pool) ~= "table" or type(ids) ~= "table" or type(nums) ~= "table" then return false end
    local missing = {}
    for i = 1, #pool do
        local e = pool[i]
        if type(e) == "table" and type(e.id) == "number" and type(e.pack) == "number" then
            local pos, ins = rawPos(e.id)
            if ins then
                missing[#missing + 1] = { pos = pos, e = e }
            else
                nameCache[e.id] = e.name
                if e.icon ~= nil then iconCache[e.id] = normIcon(e.icon) end
            end
        end
    end
    if extraMerged and #missing == 0 then return true end
    local nmMap, icMap = {}, {}
    for p = 1, numPages do
        local obj = pageCache[p]
        if type(obj) == "table" and type(obj.ids) == "table" then
            for k = 1, #obj.ids do
                nmMap[obj.ids[k]] = obj.names and obj.names[k]
                icMap[obj.ids[k]] = obj.icons and obj.icons[k]
            end
        end
    end
    table.sort(missing, function(a, b) return a.e.id < b.e.id end)
    for i = 1, #missing do
        local pos = missing[i].pos + (i - 1)
        local e = missing[i].e
        table.insert(ids, pos, e.id)
        table.insert(nums, pos, e.pack)
        nmMap[e.id] = e.name
        icMap[e.id] = e.icon
        nameCache[e.id] = e.name
        if e.icon ~= nil then iconCache[e.id] = normIcon(e.icon) end
    end
    count = #ids
    numPages = math.ceil(count / pageSize)
    for p = 1, numPages do
        local a, b = (p - 1) * pageSize + 1, math.min(count, p * pageSize)
        local pids, pnums, pnames, picons = {}, {}, {}, {}
        for k = a, b do
            local id = ids[k]
            local j = k - a + 1
            pids[j] = id
            pnums[j] = nums[k]
            pnames[j] = nmMap[id] or ""
            picons[j] = icMap[id] or ""
        end
        pageCache[p] = { ids = pids, nums = pnums, names = pnames, icons = picons }
    end
    for p = numPages + 1, #pageCache do pageCache[p] = nil end
    extraMerged = true
    return true
end

local function slotExtraList(slotName, cls)
    local pool = ns.GearExtraPool
    if type(pool) ~= "table" then return nil end
    local out = {}
    for i = 1, #pool do
        local e = pool[i]
        local sOK, cOK = false, (cls == nil)
        for j = 1, #(type(e.slots) == "table" and e.slots or {}) do
            if e.slots[j] == slotName then sOK = true end
        end
        if cls ~= nil and type(e.classes) == "table" then
            for j = 1, #e.classes do
                if e.classes[j] == cls then cOK = true end
            end
        end
        if sOK and cOK and type(e.id) == "number" then
            out[#out + 1] = e.id
        end
    end
    return (#out > 0) and out or nil
end

local function mergeSlotExtra(slotName, cls, v)
    local ex = slotExtraList(slotName, cls)
    if not ex then return v end
    local out, seen = {}, {}
    if type(v) == "table" then
        for i = 1, #v do
            local x = v[i]
            local key = (type(x) == "table") and x.id or x
            if key ~= nil and not seen[key] then
                seen[key] = true
                out[#out + 1] = x
            end
        end
    end
    for i = 1, #ex do
        if not seen[ex[i]] then
            seen[ex[i]] = true
            out[#out + 1] = ex[i]
        end
    end
    return out
end

local function ensureMeta()
    if ids then return true end
    local lCount = metaInt(P .. "-COUNT") or 0
    local lPageSize = metaInt(P .. "-PAGE") or 500
    local lNumPages = metaInt(P .. "-PAGES") or 0
    if lCount <= 0 or lNumPages <= 0 then return false end
    local lIds, lNums = {}, {}
    local lCache = {}
    local inCo = (coroutine and coroutine.running and coroutine.running()) and true or false
    for p = 1, lNumPages do
        local obj = Store.ReadRaw(addon, P .. "-P" .. p)
        if type(obj) ~= "table" then return false end
        local pid, pnum = obj.ids, obj.nums
        if type(pid) ~= "table" or type(pnum) ~= "table" then return false end
        local base = (p - 1) * lPageSize
        lCache[p] = obj
        for i = 1, #pid do
            local slot = base + i
            lIds[slot] = pid[i]
            lNums[slot] = pnum[i]
        end
        if inCo and type(ns.__yslice) == "function" then ns.__yslice() end
    end
    count = lCount
    pageSize = lPageSize
    numPages = lNumPages
    for p = 1, lNumPages do pageCache[p] = lCache[p] end
    ids = lIds
    nums = lNums
    mergeExtraPool()
    return true
end

function G.Ensure()
    return ensureMeta()
end

function G.Count()
    if not ensureMeta() then return 0 end
    return count
end

function G.Ids()
    ensureMeta()
    return ids
end

function G.Nums()
    ensureMeta()
    return nums
end

function G.IdAt(i)
    ensureMeta()
    return ids and ids[i]
end

function G.PackAt(i)
    ensureMeta()
    return nums and nums[i]
end

local function decodePage(p)
    local obj = pageCache[p]
    if obj then return obj end
    obj = Store.ReadRaw(addon, P .. "-P" .. p)
    if type(obj) == "table" then pageCache[p] = obj end
    return obj
end

local function findPos(id)
    if not ensureMeta() then return nil end
    local lo, hi = 1, count
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        local v = ids[mid]
        if v == nil then return nil end
        if v < id then
            lo = mid + 1
        elseif v > id then
            hi = mid - 1
        else
            return mid
        end
    end
    return nil
end

function G.Pos(id)
    return findPos(id)
end

function G.Get(id)
    local pos = findPos(id)
    if not pos then return nil end
    local p = math.floor((pos - 1) / pageSize) + 1
    local obj = decodePage(p)
    if type(obj) ~= "table" then return nil end
    local off = pos - (p - 1) * pageSize
    return {
        id = obj.ids[off],
        name = obj.names[off],
        num = obj.nums[off],
        icon = obj.icons[off],
        pos = pos,
    }
end

function G.Name(id)
    local c = nameCache[id]
    if c ~= nil then return c end
    local rec = G.Get(id)
    local n = rec and rec.name or ""
    nameCache[id] = n
    return n
end

local function badIcon(ic)
    local n = type(ic) == "string" and tonumber(ic) or nil
    if n ~= nil then ic = n end
    if ic == nil or ic == "" or ic == 0 or ic == 134400 then return true end
    if type(ic) == "string" then
        local s = ic:lower()
        return s == "inv_misc_questionmark" or s == "interface\\icons\\inv_misc_questionmark"
    end
    return false
end

local iconAsked = {}

local function liveIcon(id)
    if type(id) ~= "number" then return nil end
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, ic = pcall(C_Item.GetItemIconByID, id)
        if ok and not badIcon(ic) then return ic end
    end
    local info = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(info) == "function" then
        local ok, nm, _, _, _, _, _, _, _, _, ic = pcall(info, id)
        if ok and type(nm) == "string" and nm ~= "" and not badIcon(ic) then return ic end
    end
    if not iconAsked[id] then
        iconAsked[id] = true
        if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
            pcall(C_Item.RequestLoadItemDataByID, id)
        end
    end
    return nil
end

function G.Icon(id)
    local c = iconCache[id]
    if c ~= nil then return c end
    local rec = G.Get(id)
    local ic = normIcon(rec and rec.icon or "")
    if badIcon(ic) then
        local live = liveIcon(id)
        if live ~= nil then
            iconCache[id] = live
            return live
        end
        return ic
    end
    iconCache[id] = ic
    return ic
end

function G.Pack(id)
    local pos = findPos(id)
    if not pos then return nil end
    return nums[pos]
end

local slotCache = {}
local slotMiss = {}

function G.SlotItems(slotName)
    if type(slotName) ~= "string" or slotName == "" then return nil end
    local ck = "S|" .. slotName .. "|e" .. tostring(G.EXTRA_REV or 1)
    local hit = slotCache[ck]
    if hit ~= nil then return hit end
    local rk = "R|" .. slotName
    local v = slotCache[rk]
    if v == nil and not slotMiss[rk] then
        v = Store and Store.ReadRaw(addon, "X-DFG-BISSLOT-" .. slotName) or nil
        if v == nil then slotMiss[rk] = true else slotCache[rk] = v end
    end
    local out = mergeSlotExtra(slotName, nil, v)
    slotCache[ck] = out
    return out
end

function G.SlotClassItems(slotName, cls)
    if type(slotName) ~= "string" or slotName == "" or type(cls) ~= "string" then return nil end
    local ck = "C|" .. slotName .. "|" .. cls .. "|e" .. tostring(G.EXTRA_REV or 1)
    local hit = slotCache[ck]
    if hit ~= nil then return hit end
    local rk = "RC|" .. slotName .. "|" .. cls
    local v = slotCache[rk]
    if v == nil and not slotMiss[rk] then
        v = Store and Store.ReadRaw(addon, "X-DFG-BISIDX-" .. slotName:gsub(" ", "_") .. "-" .. cls) or nil
        if v == nil then slotMiss[rk] = true else slotCache[rk] = v end
    end
    local out = mergeSlotExtra(slotName, cls, v)
    slotCache[ck] = out
    return out
end

function G.ReapplyExtra()
    if not ensureMeta() then return false end
    local ok = mergeExtraPool()
    slotCache = {}
    return ok
end

local questMap, eraMap

function G.QuestClass(id)
    if questMap == nil then
        questMap = (Store and Store.ReadRaw(addon, "X-DFG-BISQUEST-ALL")) or {}
    end
    return questMap[id]
end

function G.EraLock(id)
    if eraMap == nil then
        eraMap = (Store and Store.ReadRaw(addon, "X-DFG-BISERA-ALL")) or {}
    end
    return eraMap[id]
end

function G.ClearCache()
    pageCache = {}
    nameCache = {}
    iconCache = {}
    slotCache = {}
    slotMiss = {}
end

return G
