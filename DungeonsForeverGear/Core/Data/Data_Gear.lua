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
    local miss = {}
    setmetatable(t, { __index = function(self, id)
        if id == nil or miss[id] then return nil end
        local v = readKey(PRE .. tname .. "." .. tostring(id))
        if v == nil then
            miss[id] = true
        else
            rawset(self, id, v)
        end
        return v
    end })
    return t
end
ns.GearSrc = lazyMap("GearSrc")
ns.GearSrcQ = lazyMap("GearSrcQ")
ns.GearSrcQLv = lazyMap("GearSrcQLv")
ns.GearWDLv = lazyMap("GearWDLv")
ns.GearEraLock = lazyMap("GearEraLock")
ns.GearSkillReq = lazyMap("SkillReq")
ns.GearExtraPool = {
    { id = 266151, name = "扭曲的世界之树的嫩枝", icon = 7957679, pack = 1414652428, slots = { "Two-Hand" }, classes = { "druid", "priest", "shaman" } },
    { id = 266153, name = "塔德拉米尔，低语森林", icon = 7957679, pack = 1414652485, slots = { "Two-Hand" }, classes = { "druid", "priest", "shaman" } },
}
ns.GearQuestMap = lazyMap("GearQuestMap")
ns.GearQuestRace = lazyMap("GearQuestRace")
ns.GearSlots = readKey(PRE .. "GearSlots")
ns.GearData = readKey(PRE .. "GearData")
ns.EnsureGearData = function() return ns.GearData end
ns.EnsureGearSrc = function() return ns.GearSrc end
return ns.GearData
