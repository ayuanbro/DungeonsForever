local ns = _G.DF_NS or {}
local addon = ...
local Store = ns.GearStore
local T = "X-DFG-GVEN-"
local function R(k)
    if not Store then return nil end
    return Store.ReadRaw(addon, T .. k)
end
ns.GearVendors = R("GearVendors")
ns.GearVendorSpawns = R("GearVendorSpawns")
ns.EnsureGearVendors = function() return ns.GearVendors end
return ns.GearVendors
