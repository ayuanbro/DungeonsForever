local ns = _G.DF_NS or {}
local Store = ns.SpellStore
if not Store then return end

if not ns.IsTitan then return end

ns.SpellExtra = Store.SpellExtra()
ns.WeaponTraining = Store.WeaponTraining()
ns.ClassTrainerData = Store.ClassTrainers()

local bookMeta = Store.SpellBookMeta()
if type(bookMeta) ~= "table" then return end

local classCache = {}

local function readClass(cls)
    local cached = classCache[cls]
    if cached ~= nil then return cached or nil end
    local value = Store.SpellBookClass(cls)
    if type(value) ~= "table" then
        classCache[cls] = false
        return nil
    end
    classCache[cls] = value
    return value
end

local classesProxy = {}
setmetatable(classesProxy, {
    __index = function(self, cls)
        if type(cls) ~= "string" then return nil end
        local value = readClass(cls)
        if value ~= nil then rawset(self, cls, value) end
        return value
    end,
})

local function reset()
    for k in pairs(classCache) do classCache[k] = nil end
    for k in pairs(classesProxy) do classesProxy[k] = nil end
end

ns.SpellData = { Reset = reset }

Store.OnCleared = reset

ns.SpellBookData = {
    version = bookMeta.version,
    classes = classesProxy,
}
