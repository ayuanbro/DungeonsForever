local ns = _G.DF_NS or {}

if ns.GearSetData then return ns.GearSetData end

local addon = ...
local Store = ns.GearStore
local P = "X-DFG-SET"

local data = { ver = 0, total = {}, sets = {} }

if Store then
    local ver = C_AddOns.GetAddOnMetadata(addon, P .. "-VER")
    if ver then data.ver = tonumber(ver) or 0 end

    local ids = Store.ReadRaw(addon, P .. "-IDS")
    if type(ids) == "table" then
        local total = Store.ReadRaw(addon, P .. "-TOTAL")
        if type(total) == "table" then data.total = total end
        for i = 1, #ids do
            local sid = ids[i]
            local arr = Store.ReadRaw(addon, P .. "-" .. sid)
            if arr then data.sets[sid] = arr end
        end
    end
end

ns.GearSetData = data
return data
