local gl = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
if gl ~= 'zhTW' then return end

local _, ns = ...

-- Data_QuestStartLoc / Data_QuestEndNpc 没有繁中版，载入时把 NPC 名和地名换成繁体
-- 译名在 Locales/zhTW.lua；「物品触发」一类的标记要原样保留，起始 NPC 名在显示时再换
for _, r in pairs(ns.DungeonQuestStartLoc or {}) do
    r[6] = ns.TR(r[6])
end
for _, r in pairs(ns.DungeonQuestEndNpc or {}) do
    r[2] = ns.TR(r[2])
    r[6] = ns.TR(r[6])
    r[7] = ns.TR(r[7])
end
