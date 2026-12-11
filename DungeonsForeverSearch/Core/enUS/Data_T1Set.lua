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

for _, t in ipairs(D.tokens or {}) do
    if type(t) == "table" then t.drop = tr(t.drop) end
end
for _, q in ipairs(D.quests or {}) do
    if type(q) == "table" then
        q.name = tr(q.name)
        q.dungeon = tr(q.dungeon)
    end
end
if type(D.npc) == "table" then
    D.npc.name = tr(D.npc.name)
    D.npc.zoneName = tr(D.npc.zoneName)
end
