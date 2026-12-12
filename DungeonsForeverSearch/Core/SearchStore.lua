local ns = _G.DF_NS or {}
ns.__SearchStore = ns.__SearchStore or nil

local E = C_EncodingUtil
local G = C_AddOns.GetAddOnMetadata
local cache = {}
local boxCache = {}

local function getStored(addon, key)
    local v = G(addon, key)
    if not v then return nil end
    if v:byte(1) ~= 126 then return v end
    local n = tonumber(v:match("^~(%d+)~$"))
    if not n then return v end
    local buf = {}
    for i = 1, n do
        local p = G(addon, key .. "-" .. i)
        if not p then return nil end
        buf[i] = p
    end
    return table.concat(buf)
end

local function fetch(addon, key)
    local s = getStored(addon, key)
    if not s then return nil end
    local ok1, bytes = pcall(E.DecodeBase64, s)
    if not ok1 or type(bytes) ~= "string" then return nil end
    local ok2, raw = pcall(E.DecompressString, bytes, 1)
    if not ok2 or type(raw) ~= "string" then return nil end
    local ok3, val = pcall(E.DeserializeCBOR, raw)
    if not ok3 then return nil end
    return val
end

local ADDON = "DungeonsForeverSearch"

local textCache = {}

local function fetchText(addon, key)
    local c = textCache[key]
    if c ~= nil then return c or nil end
    local s = getStored(addon, key)
    if not s then textCache[key] = false return nil end
    local ok1, bytes = pcall(E.DecodeBase64, s)
    if not ok1 or type(bytes) ~= "string" then textCache[key] = false return nil end
    local ok2, raw = pcall(E.DecompressString, bytes, 1)
    if not ok2 or type(raw) ~= "string" then textCache[key] = false return nil end
    textCache[key] = raw
    return raw
end

function ns.__SearchStoreText(key)
    return fetchText(ADDON, key)
end

local function readKey(key)
    local c = cache[key]
    if c ~= nil then return c or nil end
    local v = fetch(ADDON, key)
    cache[key] = v or false
    return v
end

function ns.__SearchStore(key)
    return readKey(key)
end

function ns.__SearchMakeBox(tag, target)
    local box = boxCache[tag]
    if box then return box end
    box = {}
    setmetatable(box, {
        __index = function(t, k)
            local src = readKey("X-DFS-" .. tag)
            if type(src) == "table" then
                local v = src[k]
                rawset(t, k, v)
                return v
            end
            return nil
        end,
        __newindex = function(t, k, v) rawset(t, k, v) end,
    })
    boxCache[tag] = box
    return box
end

function ns.__SearchReleaseData()
    for k in pairs(cache) do cache[k] = nil end
    for k in pairs(textCache) do textCache[k] = nil end
    for tag, box in pairs(boxCache) do
        for k in pairs(box) do rawset(box, k, nil) end
    end
    local tables = {
        "QSData", "SearchIndex", "QuestRewards", "QuestExtra",
        "QSZoneMap", "QST1Set", "QSItemVendors", "QSQuestChain",
    }
    for i = 1, #tables do
        local t = ns[tables[i]]
        if type(t) == "table" then
            for k in pairs(t) do rawset(t, k, nil) end
        end
    end
    if ns.LocalQuestDB and ns.LocalQuestDB.ReleaseCaches then
        pcall(ns.LocalQuestDB.ReleaseCaches)
    end
    collectgarbage("collect")
end

function ns.__SearchReleaseAll()
    pcall(ns.__SearchReleaseData)
    local QS = ns.QuestSearchModule
    if QS and QS.ReleaseAll then pcall(QS.ReleaseAll) end
    collectgarbage("collect")
end

local releaseToken = 0

function ns.__SearchScheduleRelease(seconds)
    releaseToken = releaseToken + 1
    local tok = releaseToken
    local wait = tonumber(seconds) or 30
    if type(C_Timer) ~= 'table' or type(C_Timer.After) ~= 'function' then return end
    C_Timer.After(wait, function()
        if releaseToken ~= tok then return end
        local QS = ns.QuestSearchModule
        if QS and QS.page and QS.page:IsShown() then
            pcall(ns.__SearchScheduleRelease, wait)
            return
        end
        pcall(ns.__SearchReleaseAll)
    end)
end

function ns.__SearchCancelRelease()
    releaseToken = releaseToken + 1
end

return nil
