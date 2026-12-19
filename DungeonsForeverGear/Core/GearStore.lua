local ns = _G.DF_NS or {}

local E = C_EncodingUtil
local GetAddOnMetadata = C_AddOns.GetAddOnMetadata
local concat = table.concat

local Store = {}
ns.GearStore = Store

local function getStored(addon, key)
    local value = GetAddOnMetadata(addon, key)
    if not value then return nil end
    if value:byte(1) ~= 126 then return value end
    local n = tonumber(value:match("^~(%d+)~$"))
    if not n then return value end
    local buf = {}
    for i = 1, n do
        local part = GetAddOnMetadata(addon, key .. "-" .. i)
        if not part then return nil end
        buf[i] = part
    end
    return concat(buf)
end

function Store.ReadRaw(addon, key)
    local stored = getStored(addon, key)
    if not stored then return nil end
    local okDec, bytes = pcall(E.DecodeBase64, stored)
    if not okDec or type(bytes) ~= "string" then return nil end
    local okDec2, raw = pcall(E.DecompressString, bytes, 1)
    if not okDec2 or type(raw) ~= "string" then return nil end
    local okCbor, val = pcall(E.DeserializeCBOR, raw)
    if not okCbor then return nil end
    return val
end

function Store.ReadText(addon, key)
    local stored = getStored(addon, key)
    if not stored then return nil end
    local okDec, bytes = pcall(E.DecodeBase64, stored)
    if not okDec or type(bytes) ~= "string" then return nil end
    local okDec2, raw = pcall(E.DecompressString, bytes, 1)
    if not okDec2 or type(raw) ~= "string" then return nil end
    return raw
end

return Store
