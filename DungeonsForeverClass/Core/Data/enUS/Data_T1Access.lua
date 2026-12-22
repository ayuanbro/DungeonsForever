-- enUS 覆盖：把 Data_T1Access.lua 里的中文文本换成英文（结构、ID、坐标沿用基础数据）。
-- enUS overlay: swaps the Chinese text in Data_T1Access.lua for English; structure, ids and coordinates
-- stay those of the base data. Names not known officially in English are plain translations.
if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end
local ns = _G.DF_NS or {}
local A = ns.T1Access
if type(A) ~= "table" then return end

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
    ["雷德·黑手"] = "Warchief Rend Blackhand",
    ["达基萨斯将军"] = "General Drakkisath",
    ["拉弗斯与达莉莎"] = "Ravus and Darlissa",
    ["索尼娅·暗影之谷"] = "Sonya Darkhallow",
    ["瑞文戴尔"] = "Baron Rivendare",
    ["大十字军斗篷"] = "Grand Crusader's Cloak",
    ["达基萨斯之眼（达基萨斯将军）; 黑手之眼（雷德·黑手）"] = "Eye of Drakkisath (General Drakkisath); Eye of Blackhand (Warchief Rend Blackhand)",
    ["瑞文戴尔破碎肩甲; 大十字军斗篷"] = "Rivendare's Shattered Pauldrons; Grand Crusader's Cloak",
}
local function tr(s)
    if type(s) ~= "string" then return s end
    return T[s] or s
end

if type(A.npc) == "table" then
    A.npc.name = tr(A.npc.name)
    A.npc.zoneName = tr(A.npc.zoneName)
end
for _, rec in pairs(A.tokens or {}) do
    if type(rec) == "table" then rec.drop = tr(rec.drop) end
end
for _, q in pairs(A.quests or {}) do
    if type(q) == "table" then
        q.name = tr(q.name)
        q.dungeon = tr(q.dungeon)
        q.goal = tr(q.goal)
        for _, g in ipairs(q.goalList or {}) do
            if type(g) == "table" then g.sub = tr(g.sub) end
        end
    end
end
