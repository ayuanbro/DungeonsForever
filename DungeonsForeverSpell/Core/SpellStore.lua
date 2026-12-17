local ns = _G.DF_NS or {}

local G = C_AddOns.GetAddOnMetadata
local E = C_EncodingUtil
local ADDON = "DungeonsForeverSpell"
local PREFIX = "X-DFP-"
local cache = {}
local errors = {}
local byte, char, concat = string.byte, string.char, table.concat

local function getStored(key)
    local ok, v = pcall(G, ADDON, key)
    if not ok or type(v) ~= "string" then return nil end
    local marker = v:match("^~(%d+)~$")
    if not marker then return v end
    local n = tonumber(marker)
    if not n or n < 1 then return nil end
    local buf = {}
    for i = 1, n do
        local okp, part = pcall(G, ADDON, key .. "-" .. i)
        if not okp or type(part) ~= "string" then return nil end
        buf[i] = part
    end
    return concat(buf)
end

local parser = {}
parser.__index = parser

local function newParser(src)
    return setmetatable({ src = src, pos = 1, len = #src }, parser)
end

function parser:peek()
    return byte(self.src, self.pos) or 0
end

function parser:skip()
    local s, p, len = self.src, self.pos, self.len
    while p <= len do
        local c = byte(s, p)
        if c == 32 or c == 9 or c == 10 or c == 13 then
            p = p + 1
        else
            break
        end
    end
    self.pos = p
end

function parser:parseString()
    local s, p, len = self.src, self.pos, self.len
    local quote = byte(s, p)
    p = p + 1
    local bytes = {}
    local n = 0
    local start = p
    while p <= len do
        local c = byte(s, p)
        if c == quote then
            if p > start then
                n = n + 1
                bytes[n] = s:sub(start, p - 1)
            end
            self.pos = p + 1
            return concat(bytes)
        elseif c == 92 then
            if p > start then
                n = n + 1
                bytes[n] = s:sub(start, p - 1)
            end
            local e = byte(s, p + 1)
            if e == 110 then
                n = n + 1; bytes[n] = "\n"
            elseif e == 116 then
                n = n + 1; bytes[n] = "\t"
            elseif e == 114 then
                n = n + 1; bytes[n] = "\r"
            elseif e == 92 then
                n = n + 1; bytes[n] = "\\"
            elseif e == 34 then
                n = n + 1; bytes[n] = '"'
            elseif e == 39 then
                n = n + 1; bytes[n] = "'"
            elseif e then
                n = n + 1; bytes[n] = char(e)
            else
                return nil
            end
            p = p + 2
            start = p
        else
            p = p + 1
        end
    end
    return nil
end

function parser:parseNumber()
    local s = self.src
    local start = self.pos
    local p, len = start, self.len
    while p <= len do
        local c = byte(s, p)
        if c == 45 or c == 43 or c == 46 or (c >= 48 and c <= 57) then
            p = p + 1
        else
            break
        end
    end
    if p == start then return nil end
    local value = tonumber(s:sub(start, p - 1))
    if value == nil then return nil end
    self.pos = p
    return value
end

function parser:parseValue()
    self:skip()
    local c = self:peek()
    if c == 123 then return self:parseTable() end
    if c == 34 or c == 39 then return self:parseString() end
    if c == 116 then
        if self.src:sub(self.pos, self.pos + 3) == "true" then
            self.pos = self.pos + 4
            return true
        end
        return nil
    end
    if c == 102 then
        if self.src:sub(self.pos, self.pos + 4) == "false" then
            self.pos = self.pos + 5
            return false
        end
        return nil
    end
    if c == 110 then
        if self.src:sub(self.pos, self.pos + 2) == "nil" then
            self.pos = self.pos + 3
            return nil
        end
        return nil
    end
    return self:parseNumber()
end

function parser:parseTable()
    self.pos = self.pos + 1
    local out = {}
    local index = 0
    while true do
        self:skip()
        local c = self:peek()
        if c == 0 then return nil end
        if c == 125 then
            self.pos = self.pos + 1
            return out
        end
        if c == 44 then
            self.pos = self.pos + 1
        elseif c == 91 then
            self.pos = self.pos + 1
            local key = self:parseValue()
            self:skip()
            if self:peek() ~= 93 then return nil end
            self.pos = self.pos + 1
            self:skip()
            if self:peek() ~= 61 then return nil end
            self.pos = self.pos + 1
            local value = self:parseValue()
            if key ~= nil then out[key] = value end
        else
            local key = self:parseValue()
            if key == nil then return nil end
            self:skip()
            if self:peek() == 61 then
                self.pos = self.pos + 1
                local value = self:parseValue()
                if key ~= nil then out[key] = value end
            else
                index = index + 1
                out[index] = key
            end
        end
    end
end

local function decodeText(text)
    if type(text) ~= "string" or text == "" then return nil, "EMPTY_TEXT" end
    local ok, value = pcall(function()
        return newParser(text):parseValue()
    end)
    if not ok then return nil, "PARSE_FAIL" end
    if type(value) ~= "table" then return nil, "PARSE_FAIL" end
    return value, nil
end

local function decode(key)
    local s = getStored(key)
    if not s then return nil, "MISSING_KEY" end
    local ok, text = pcall(E.DecodeBase64, s)
    if not ok or type(text) ~= "string" then return nil, "DECODE_B64_FAIL" end
    return decodeText(text)
end

local function read(key)
    if type(key) ~= "string" then return nil end
    local cached = cache[key]
    if cached ~= nil then return cached or nil end
    local value, err = decode(PREFIX .. key)
    if value == nil then
        errors[key] = err or "DECODE_FAIL"
        return nil
    end
    errors[key] = nil
    cache[key] = value
    return value
end

local function localeCode()
    local f = rawget(_G, "DF_Locale")
    if type(f) == "function" then
        local ok, v = pcall(f)
        if ok then
            if v == "zhTW" then return "TW" end
            if v == "enUS" then return "EN" end
        end
    end
    return "CN"
end

local Store = {}
ns.SpellStore = Store

local function clearCaches()
    for k in pairs(cache) do cache[k] = nil end
    for k in pairs(errors) do errors[k] = nil end
    if Store.OnCleared then
        pcall(Store.OnCleared)
    end
end

function Store.Clear()
    clearCaches()
end

local identity = nil

local function currentIdentity()
    local cls = UnitClass and select(2, UnitClass("player")) or nil
    local loc = localeCode()
    return tostring(cls or "") .. "|" .. tostring(loc)
end

local function checkIdentity()
    local id = currentIdentity()
    if identity == nil then
        identity = id
    elseif identity ~= id then
        identity = id
        clearCaches()
    end
end

local ev = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD" }) do
    pcall(ev.RegisterEvent, ev, name)
end

ev:SetScript("OnEvent", function()
    checkIdentity()
end)

Store.CheckIdentity = checkIdentity

function Store.LastError(key)
    if type(key) == "string" and key:sub(1, #PREFIX) == PREFIX then
        key = key:sub(#PREFIX + 1)
    end
    return key and errors[key] or nil
end

function Store.Read(key)
    if type(key) ~= "string" then return nil end
    if key:sub(1, #PREFIX) == PREFIX then
        return read(key:sub(#PREFIX + 1))
    end
    return read(key)
end

function Store.SpellBookMeta()
    return read("SPELLBOOK-" .. localeCode() .. "-META")
end

function Store.SpellBookClass(cls)
    if type(cls) ~= "string" then return nil end
    return read("SPELLBOOK-" .. localeCode() .. "-" .. cls)
end

function Store.SpellBook()
    local meta = Store.SpellBookMeta()
    if type(meta) ~= "table" then return nil end
    local out = { classes = {}, version = meta.version }
    local order = meta.classOrder or {}
    for _, cls in ipairs(order) do
        out.classes[cls] = true
    end
    return out
end

function Store.SpellExtra()
    return read("SPELLEXTRA-" .. localeCode())
end

function Store.WeaponTraining()
    return read("WEAPON-" .. localeCode())
end

function Store.ClassTrainers()
    return read("TRAINER-" .. localeCode())
end

local function ensureValue(nsName, getter)
    local current = rawget(ns, nsName)
    if type(current) == "table" then return current end
    local value = getter()
    if type(value) == "table" then
        ns[nsName] = value
        return value
    end
    return current
end

Store.Ensure = function(nsName)
    if nsName == "SpellBookData" then
        return ensureValue("SpellBookData", Store.SpellBook)
    end
    if nsName == "SpellExtra" then
        return ensureValue("SpellExtra", Store.SpellExtra)
    end
    if nsName == "WeaponTraining" then
        return ensureValue("WeaponTraining", Store.WeaponTraining)
    end
    if nsName == "ClassTrainerData" then
        return ensureValue("ClassTrainerData", Store.ClassTrainers)
    end
    return rawget(ns, nsName)
end

return Store
