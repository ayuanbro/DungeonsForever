local ns = _G.DF_NS or {}

local addon = ...
local Store = ns.GearStore
local P = "X-DFG-BISD-"

local E = C_EncodingUtil
local slotCache = {}

local function readBlob(k)
    if not Store then return nil end
    return Store.ReadRaw(addon, P .. k)
end

local function decodeB64Cbor(v)
    if type(v) == "table" then return v end
    return nil
end

local function readSlot(lv, cls, specKey, slot)
    local k = lv .. "|" .. cls .. "|" .. specKey .. "|" .. slot
    local c = slotCache[k]
    if c ~= nil then return c end
    local key = "X-DFG-BISS-" .. lv .. "-" .. cls .. "-" .. specKey .. "-" .. slot
    local v = decodeB64Cbor(readBlob(key))
    slotCache[k] = v
    return v
end

local function buildSpecsClasses(classes)
    local out = {}
    for i = 1, #classes do
        local c = classes[i]
        local specs = {}
        for j = 1, #c.specs do
            local sp = c.specs[j]
            local lv = sp.__lv
            local cls = sp.__cls
            local specKey = sp.__specKey
            local slotTbl = {}
            setmetatable(slotTbl, {
                __index = function(t, slot)
                    local v = readSlot(lv, cls, specKey, slot)
                    if v ~= nil then rawset(t, slot, v) end
                    return v
                end,
            })
            specs[j] = { key = sp.key, tspec = sp.tspec, id = sp.id, label = sp.label, slots = slotTbl }
        end
        out[i] = { slug = c.slug, specs = specs }
    end
    return out
end

local BISData
function ns.EnsureBISData()
    if BISData then return BISData end
    if not Store then return nil end
    local skel = decodeB64Cbor(readBlob("SKELETON"))
    if type(skel) ~= "table" then return nil end
    local BIS = { updated = skel.updated, default = skel.default, levels = {} }
    local byVol = {}
    for lvStr, classes in pairs(skel.levels) do
        local built = buildSpecsClasses(classes)
        byVol[tonumber(lvStr)] = built
        BIS.levels[tonumber(lvStr)] = { classes = built }
    end
    local dflt = tonumber(BIS.default)
    BIS.classes = byVol[dflt]
    if not BIS.classes then for _, v in pairs(byVol) do BIS.classes = v break end end
    BISData = BIS
    ns.BIS = { updated = BIS.updated, levels = BIS.levels, default = BIS.default, classes = BIS.classes }
    return BISData
end

local PreData
local function loadBisPre()
    if PreData then return PreData end
    local raw = Store and Store.ReadText and Store.ReadText(addon, "X-DFG-BISLO") or nil
    if type(raw) ~= "string" or raw == "" then return nil end
    local fn = loadstring and loadstring(raw) or nil
    if not fn then return nil end
    local env = setmetatable({ ns = ns }, { __index = _G })
    if setfenv then setfenv(fn, env) end
    local ok = pcall(fn)
    if not ok then return nil end
    PreData = ns.BisPre
    return PreData
end
ns.EnsureBisPre = loadBisPre

pcall(ns.EnsureBISData)
pcall(loadBisPre)
