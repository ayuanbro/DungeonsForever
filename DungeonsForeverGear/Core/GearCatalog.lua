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
    count = metaInt(P .. "-COUNT") or 0
    pageSize = metaInt(P .. "-PAGE") or 500
    numPages = metaInt(P .. "-PAGES") or 0
    if count <= 0 or numPages <= 0 then return false end
    ids = {}
    nums = {}
    for p = 1, numPages do
        local obj = Store.ReadRaw(addon, P .. "-P" .. p)
        if type(obj) ~= "table" then return false end
        local pid, pnum = obj.ids, obj.nums
        local base = (p - 1) * pageSize
        if type(pid) == "table" and type(pnum) == "table" then
            pageCache[p] = obj
            for i = 1, #pid do
                local slot = base + i
                ids[slot] = pid[i]
                nums[slot] = pnum[i]
            end
        end
    end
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

local nameIsLocal
local function NameIsLocal()
    if nameIsLocal == nil then
        local lc = (type(DF_Locale) == "function" and DF_Locale()) or (GetLocale and GetLocale()) or "zhCN"
        nameIsLocal = (lc ~= "zhCN" and lc ~= "zhTW")
    end
    return nameIsLocal
end

function G.Name(id)
    local c = nameCache[id]
    if c ~= nil then return c end
    local rec = G.Get(id)
    local n = rec and rec.name or ""
    -- 非中文客户端：按 ID 取客户端本地化物品名；尚未缓存时先显示物品 ID（中文名在英文字体下是方块），且不写入缓存。
    -- Non-Chinese clients: use the client's localized item name by ID; while it is not cached yet show the
    -- item ID instead of the Chinese name (boxes in Latin fonts) and do not memoize, so it resolves later.
    if n ~= "" and NameIsLocal() then
        local ln = ns.LocalItemName and ns.LocalItemName(id)
        if ln then
            n = ln
        elseif n:find("[\228-\233]") then
            local L = ns.L
            return string.format((L and L["物品 #%d"]) or "#%d", id)
        end
    end
    nameCache[id] = n
    return n
end

function G.Icon(id)
    local c = iconCache[id]
    if c ~= nil then return c end
    local rec = G.Get(id)
    local ic = rec and rec.icon or ""
    iconCache[id] = ic
    return ic
end

function G.Pack(id)
    local pos = findPos(id)
    if not pos then return nil end
    return nums[pos]
end

local slotCache = {}

function G.SlotItems(slotName)
    if type(slotName) ~= "string" or slotName == "" then return nil end
    local hit = slotCache[slotName]
    if hit ~= nil then return hit end
    local v = Store and Store.ReadRaw(addon, "X-DFG-BISSLOT-" .. slotName) or nil
    slotCache[slotName] = v
    return v
end

function G.SlotClassItems(slotName, cls)
    if type(slotName) ~= "string" or slotName == "" or type(cls) ~= "string" then return nil end
    local key = "C|" .. slotName .. "|" .. cls
    local hit = slotCache[key]
    if hit ~= nil then return hit end
    local v = Store and Store.ReadRaw(addon, "X-DFG-BISIDX-" .. slotName:gsub(" ", "_") .. "-" .. cls) or nil
    slotCache[key] = v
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
end

return G
