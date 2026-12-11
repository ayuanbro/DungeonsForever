-- enUS 覆盖：把 Data_T1Set.lua 里的中文文本换成英文（结构与 ID 沿用基础数据）。
-- enUS overlay: swaps the Chinese text in Data_T1Set.lua for English; structure and ids stay those of
-- the base data. Names not known officially in English are plain translations.
if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end
local ns = _G.DF_NS or {}
local D = ns.QST1Set
if type(D) ~= "table" then return end

local T = {
    ["洛伦·拉文洛克"] = "Loren Ravenlock",
    ["海加尔山"] = "Hyjal",
    ["奥妮克希亚"] = "Onyxia",
    ["鬼影缠身的卡斯里斯"] = "Kathris the Haunted",
    ["荒野之王"] = "The Wild King",
    ["追踪者静风"] = "Tracker Stillwind",
    ["尖塔之眼"] = "The Eyes of the Spire",
    ["世界的重量"] = "The Weight of the World",
    ["黑石塔上层"] = "Upper Blackrock Spire",
    ["斯坦索姆"] = "Stratholme",
}
local function tr(s)
    if type(s) ~= "string" then return s end
    return T[s] or s
end

local function patch(k, v)
    if type(v) ~= "table" then return v end
    if k == "tokens" then
        for _, t in ipairs(v) do
            if type(t) == "table" then t.drop = tr(t.drop) end
        end
    elseif k == "quests" then
        for _, q in ipairs(v) do
            if type(q) == "table" then
                q.name = tr(q.name)
                q.dungeon = tr(q.dungeon)
            end
        end
    elseif k == "npc" then
        v.name = tr(v.name)
        v.zoneName = tr(v.zoneName)
    end
    return v
end

-- 2.2.51 起 ns.QST1Set 是按需解码的惰性表（SearchStore），空闲后会被释放重读：
-- 包住 __index，每次取到字段时再换成英文（不在加载时强制解码）。
-- Since 2.2.51 ns.QST1Set is a lazy box decoded on demand (SearchStore) and dropped again when idle:
-- wrap __index and translate each field as it is read (no forced decode at load time).
local mt = getmetatable(D)
if type(mt) == "table" and type(mt.__index) == "function" then
    local raw = mt.__index
    mt.__index = function(t, k) return patch(k, raw(t, k)) end
end
for k, v in pairs(D) do patch(k, v) end
