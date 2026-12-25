local ns = _G.DF_NS or {}
ns.__SearchStore = ns.__SearchStore or nil

local E = C_EncodingUtil
local G = C_AddOns.GetAddOnMetadata
local ADDON = "DungeonsForeverSearch"

local LRU_MAX = 24 * 1024 * 1024
local LRU = { keys = {}, vals = {}, sizes = {}, total = 0, gen = 0 }

local function lruTouch(key)
    for i = 1, #LRU.keys do
        if LRU.keys[i] == key then
            table.remove(LRU.keys, i)
            break
        end
    end
    LRU.keys[#LRU.keys + 1] = key
end

local function lruGet(key)
    local v = LRU.vals[key]
    if v ~= nil then lruTouch(key) end
    return v
end

local function lruEvict(key)
    local sz = LRU.sizes[key] or 0
    LRU.total = LRU.total - sz
    LRU.vals[key] = nil
    LRU.sizes[key] = nil
end

local function lruPut(key, val, size)
    if LRU.vals[key] ~= nil then lruEvict(key) end
    LRU.vals[key] = val
    LRU.sizes[key] = size or 1024
    LRU.total = LRU.total + (size or 1024)
    lruTouch(key)
    while LRU.total > LRU_MAX and #LRU.keys > 1 do
        local old = table.remove(LRU.keys, 1)
        lruEvict(old)
    end
end

local function lruClear()
    for i = 1, #LRU.keys do
        local k = LRU.keys[i]
        LRU.vals[k] = nil
        LRU.sizes[k] = nil
    end
    LRU.keys = {}
    LRU.total = 0
    LRU.gen = LRU.gen + 1
end

local function readPageText(addon, key, head)
    local n = tonumber(head:match("^v%d+/F/(%d+)/"))
    if not n then return nil end
    local buf = {}
    for i = 1, n do
        local p = G(addon, key .. "-" .. i)
        if type(p) ~= "string" then return nil end
        buf[i] = p
    end
    return table.concat(buf)
end

local function getRaw(addon, key)
    local head = G(addon, key)
    if type(head) ~= "string" then return nil end
    if head:sub(1, 3) == "v1/" then
        return readPageText(addon, key, head), head
    end
    if head:byte(1) == 126 then
        local n = tonumber(head:match("^~(%d+)~$"))
        if not n then return nil end
        local buf = {}
        for i = 1, n do
            local p = G(addon, key .. "-" .. i)
            if type(p) ~= "string" then return nil end
            buf[i] = p
        end
        return table.concat(buf), nil
    end
    return head, nil
end

local function decodeBody(addon, key)
    local s, h = getRaw(addon, key)
    if not s then return nil end
    local rawLen
    if h then
        rawLen = tonumber(h:match("^v%d+/F/%d+/(%d+)/"))
    end
    local ok1, bytes = pcall(E.DecodeBase64, s)
    if not ok1 or type(bytes) ~= "string" then return nil end
    local ok2, raw = pcall(E.DecompressString, bytes, 1)
    if not ok2 or type(raw) ~= "string" then return nil end
    if rawLen and rawLen ~= #raw then return nil end
    return raw
end

local function fetch(addon, key)
    local ok3, raw = pcall(decodeBody, addon, key)
    if not ok3 or type(raw) ~= "string" then return nil end
    local ok, val = pcall(E.DeserializeCBOR, raw)
    if not ok then return nil end
    return val, raw
end

local bigQueue = {}
local bigQueued = {}
local bigListeners = {}
local bigDirty = false
local bigNameDirty = false
local bigPumpTime = 1.0
local BIG_KEYS = {
    ["X-DFS-SearchIdx"] = true,
    ["X-DFS-QREQ"] = true,
    ["X-DFS-ITEMQ"] = true,
    ["X-DFS-NPCSTART"] = true,
    ["X-DFS-NPCEND"] = true,
    ["X-DFS-OBJSTART"] = true,
    ["X-DFS-OBJEND"] = true,
    ["X-DFS-ITEMSTART"] = true,
}

local function bigNotify(key, val)
    for i = 1, #bigListeners do
        pcall(bigListeners[i], key, val)
    end
end

local function bigLoaded(key, val, raw)
    if key:sub(1, 8) == "X-DFS-N-" then bigNameDirty = true end
    if val == nil then
        lruPut(key, false, 64)
    else
        if type(val) == "table" and type(val.blob) == "string" and val.__lower == nil then
            val.__lower = string.lower(val.blob)
        end
        lruPut(key, val, (type(raw) == "string" and (#raw * 10)) or 1024)
    end
    bigDirty = true
    bigNotify(key, val)
end

local function bigEnqueue(key)
    if bigQueued[key] then return end
    local cached = lruGet(key)
    if cached ~= nil then return end
    bigQueued[key] = true
    bigQueue[#bigQueue + 1] = { key = key }
end

local function bigClearQueue()
    for i = 1, #bigQueue do
        bigQueued[bigQueue[i].key] = nil
    end
    bigQueue = {}
end

local doneScheduled = false
local function bigDoneRerun()
    doneScheduled = false
    local T = ns.TopSearch
    if T and T.Search and T.Render and ns.GlobalSearch and ns.GlobalSearch.edit then
        local txt = ns.GlobalSearch.edit:GetText() or ""
        if txt ~= "" then
            pcall(T.Search, txt)
            pcall(T.Render)
        end
    end
end

local function bigDone()
    if not bigDirty then return end
    bigDirty = false
    local nameChanged = bigNameDirty
    bigNameDirty = false
    ns.__SearchDataVer = (ns.__SearchDataVer or 0) + 1
    local LDB = ns.LocalQuestDB
    if LDB and LDB.OnDataDecoded then pcall(LDB.OnDataDecoded) end
    local QS = ns.QuestSearchModule
    if QS and QS.page and QS.page:IsShown() and QS.SearchState and QS.SearchState() == "ready" then
        if nameChanged then
            if QS.Refresh then pcall(QS.Refresh, true) end
        elseif QS.RefreshLight then
            pcall(QS.RefreshLight)
        end
    end
    if not doneScheduled then
        doneScheduled = true
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0.25, bigDoneRerun)
        end
    end
end

local pumping = false
local bigPumpArm
local textCache, textGet, textPut
local TEXT_KEYS = {
    ["X-DFS-QREQ"] = true,
    ["X-DFS-ITEMQ"] = true,
    ["X-DFS-NPCSTART"] = true,
    ["X-DFS-NPCEND"] = true,
    ["X-DFS-OBJSTART"] = true,
    ["X-DFS-OBJEND"] = true,
    ["X-DFS-ITEMSTART"] = true,
}

local function bigPump()
    if pumping then return end
    pumping = true
    local t0 = debugprofilestop and debugprofilestop() or 0
    while #bigQueue > 0 do
        local _el = debugprofilestop and debugprofilestop() or 0
        if _el - t0 >= bigPumpTime then
            break
        end
        local e = table.remove(bigQueue, 1)
        bigQueued[e.key] = nil
        if TEXT_KEYS[e.key] then
            local ok, raw = pcall(decodeBody, ADDON, e.key)
            if not ok or type(raw) ~= "string" then raw = nil end
            textPut(e.key, raw or false)
            bigDirty = true
            bigNotify(e.key, raw)
        else
            local ok, val, raw = pcall(fetch, ADDON, e.key)
            if not ok then val = nil end
            bigLoaded(e.key, val, raw)
        end
    end
    if #bigQueue > 0 then
        bigPumpArm()
    else
        bigDone()
    end
    pumping = false
end

local pumpFrame
bigPumpArm = function()
    if pumpFrame then return end
    pumpFrame = CreateFrame("Frame")
    pumpFrame:Hide()
    pumpFrame:SetScript("OnUpdate", function()
        if pumping then return end
        bigPump()
        if #bigQueue == 0 then
            if pumpFrame then pumpFrame:Hide() end
        end
    end)
    pumpFrame:Show()
end

local function bigKick()
    if pumping then return end
    if #bigQueue == 0 then return end
    if pumpFrame then pumpFrame:Show(); return end
    bigPumpArm()
end

function ns.__SearchOnDecoded(fn)
    if type(fn) == "function" then
        bigListeners[#bigListeners + 1] = fn
    end
end

local requeryScheduled = false
function ns.__SearchRequery()
    if requeryScheduled then return end
    requeryScheduled = true
    local function run()
        requeryScheduled = false
        local T = ns.TopSearch
        if T and T.Search and T.Render and ns.GlobalSearch and ns.GlobalSearch.edit then
            local txt = ns.GlobalSearch.edit:GetText() or ""
            if txt ~= "" then
                pcall(T.Search, txt)
                pcall(T.Render)
            end
        end
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0.05, run)
    else
        run()
    end
end

local function isDeferredKey(key)
    if BIG_KEYS[key] then return true end
    if key:sub(1, 8) == "X-DFS-N-" then return true end
    if key:sub(1, 8) == "X-DFS-SD" then return true end
    return false
end

local function readKey(key)
    local cached = lruGet(key)
    if cached ~= nil then return cached or nil end
    if isDeferredKey(key) then
        bigEnqueue(key)
        bigKick()
        return nil
    end
    local ok, val, raw = pcall(fetch, ADDON, key)
    if not ok or val == nil then
        lruPut(key, false, 64)
        return nil
    end
    lruPut(key, val, (type(raw) == "string" and (#raw * 10)) or 1024)
    return val
end

function ns.__SearchStore(key)
    return readKey(key)
end

textCache = {}
local TEXT_MAX = 8 * 1024 * 1024
local textList = {}
local textTotal = 0

textGet = function(key)
    local v = textCache[key]
    if v ~= nil then return v end
    return nil
end

textPut = function(key, val)
    if textCache[key] ~= nil then return end
    textCache[key] = val
    textList[#textList + 1] = key
    textTotal = textTotal + (type(val) == "string" and #val or 64)
    while textTotal > TEXT_MAX and #textList > 1 do
        local old = table.remove(textList, 1)
        local ov = textCache[old]
        textTotal = textTotal - (type(ov) == "string" and #ov or 64)
        textCache[old] = nil
    end
end

function ns.__SearchStoreText(key)
    local c = textGet(key)
    if c ~= nil then return c or nil end
    if BIG_KEYS[key] then
        bigEnqueue(key)
        bigKick()
        return nil
    end
    local ok, raw = pcall(decodeBody, ADDON, key)
    if not ok or type(raw) ~= "string" then
        textPut(key, false)
        return nil
    end
    textPut(key, raw)
    return raw
end

local boxCache = {}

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
    lruClear()
    bigClearQueue()
    for k in pairs(textCache) do textCache[k] = nil end
    for i = #textList, 1, -1 do textList[i] = nil end
    textTotal = 0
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
