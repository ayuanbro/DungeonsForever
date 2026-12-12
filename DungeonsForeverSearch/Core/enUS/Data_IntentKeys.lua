-- enUS：IntentSearch.lua「解答」的英文搜索关键词（按中文问题索引；问题文本本身在 enUS.lua）。
-- enUS: English search keywords for the "Answers" provider in IntentSearch.lua, keyed by the
-- Chinese question (the question text itself is translated in Locales/enUS.lua).
if (type(DF_Locale) ~= "function") or DF_Locale() ~= "enUS" then return end
local ns = _G.DF_NS or {}
_G.DF_NS = ns

ns.IntentKeysEN = {
    ["小圆点没了 / 看不到小圆点"] = { "minimap button", "round button" },
    ["地图待办没了 / 待办窗口不见了"] = { "to-do", "todo" },
    ["快捷图标没了"] = { "shortcut", "quick icon", "quick button" },
    ["悬浮窗 / 待办圆球怎么打开"] = { "floating", "orb" },
    ["搜索框没了 / 全局搜索怎么开"] = { "search box", "global search" },
    ["打开全局搜索 / 显示搜索条"] = { "enable search", "show search", "turn on search", "search bar" },
    ["关闭全局搜索 / 隐藏搜索条"] = { "disable search", "hide search", "turn off search" },
    ["设置在哪里打开"] = { "setting", "option", "config" },
    ["模块怎么关闭 / 打开"] = { "module" },
    ["主题色 / 外观怎么改"] = { "theme", "appearance", "color", "colour" },
    ["T1 套装在哪里看"] = { "tier set", "set look", "t1" },
    ["附魔配方在哪里看"] = { "enchant" },
    ["装备库在哪里"] = { "gear library" },
    ["BIS 配装在哪里"] = { "best in slot" },
    ["声望奖励在哪里"] = { "reputation", "faction" },
    ["坐骑在哪看"] = { "mount" },
    ["宠物在哪看"] = { "pet" },
    ["睡袋探索在哪"] = { "sleeping bag" },
    ["探索书籍 / 四十本书在哪"] = { "book" },
    ["团本在哪里看"] = { "raid" },
    ["副本掉落怎么查"] = { "loot", "drop" },
    ["任务前置 / 后续怎么查"] = { "prerequisite", "follow-up", "quest chain" },
    ["主界面怎么打开 / 快捷键"] = { "main window", "hotkey", "keybind", "shortcut key" },
    ["副本地图怎么打开"] = { "dungeon map" },
}
