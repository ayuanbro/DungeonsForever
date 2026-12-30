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

local function normIcon(ic)
    if type(ic) == "string" and ic ~= "" then
        local n = tonumber(ic)
        if n ~= nil then return n end
    end
    return ic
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
    local hit = slotCache[slotName]
    if hit ~= nil then return hit end
    if slotMiss[slotName] then return nil end
    local v = Store and Store.ReadRaw(addon, "X-DFG-BISSLOT-" .. slotName) or nil
    if v == nil then slotMiss[slotName] = true else slotCache[slotName] = v end
    return v
end

function G.SlotClassItems(slotName, cls)
    if type(slotName) ~= "string" or slotName == "" or type(cls) ~= "string" then return nil end
    local key = "C|" .. slotName .. "|" .. cls
    local hit = slotCache[key]
    if hit ~= nil then return hit end
    if slotMiss[key] then return nil end
    local v = Store and Store.ReadRaw(addon, "X-DFG-BISIDX-" .. slotName:gsub(" ", "_") .. "-" .. cls) or nil
    if v == nil then slotMiss[key] = true else slotCache[key] = v end
    return v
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
