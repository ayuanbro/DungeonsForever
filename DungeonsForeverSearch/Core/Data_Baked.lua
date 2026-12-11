local ns = _G.DF_NS or {}
local box = {}
local cache
local NAMES = { itemName = true, npcName = true, objName = true, questName = true }

local function manifest()
    if cache ~= nil then return cache end
    local v = ns.__SearchStore and ns.__SearchStore("X-DFS-NM") or nil
    cache = (type(v) == "table") and v or false
    return cache
end

setmetatable(box, {
    __index = function(t, k)
        if not NAMES[k] then return nil end
        local m = manifest()
        local e = m and m[k]
        local info = {
            n = (type(e) == "table" and e.n) or 0,
            paged = true,
        }
        rawset(t, k, info)
        return info
    end,
    __newindex = function(t, k, v) rawset(t, k, v) end,
})

ns.QSData = box
return box
