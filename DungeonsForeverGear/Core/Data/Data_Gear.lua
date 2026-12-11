local ns = _G.DF_NS or {}
local addon = ...
local Store = ns.GearStore
local PRE = "X-DFG-GEAR-"
local function readKey(k)
    if not Store then return nil end
    return Store.ReadRaw(addon, k)
end
local function lazyMap(tname)
    local t = {}
    setmetatable(t, { __index = function(self, id)
        if id == nil then return nil end
        local v = readKey(PRE .. tname .. "." .. tostring(id))
        rawset(self, id, v)
        return v
    end })
    return t
end
ns.GearSrc = lazyMap("GearSrc")
ns.GearSrcQ = lazyMap("GearSrcQ")
ns.GearSrcQLv = lazyMap("GearSrcQLv")
ns.GearWDLv = lazyMap("GearWDLv")
ns.GearEraLock = lazyMap("GearEraLock")
ns.GearQuestMap = lazyMap("GearQuestMap")
ns.GearQuestRace = lazyMap("GearQuestRace")
ns.GearSlots = readKey(PRE .. "GearSlots")
ns.GearData = readKey(PRE .. "GearData")
ns.EnsureGearData = function() return ns.GearData end
ns.EnsureGearSrc = function() return ns.GearSrc end
return ns.GearData
