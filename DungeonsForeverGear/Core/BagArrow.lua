local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local L = ns.L

local A = {}
ns.BagArrow = A

local SCROLL_TAG = {
    [274947] = { "火伤", "黑色" },
    [275067] = { "减速", "黑色" },
    [275069] = { "魔宠", "黑色" },
    [277490] = { "合成", "橙色" },
    [277489] = { "火冲", "绿色" },
    [277488] = { "冻结", "绿色" },
    [277485] = { "冰伤", "绿色" },
    [277486] = { "飞弹", "绿色" },
    [277487] = { "火炕", "绿色" },
    [277483] = { "魔宠", "绿色" },
    [277484] = { "减伤", "绿色" },
    [277498] = { "法力", "蓝色" },
    [277494] = { "命中", "蓝色" },
    [277495] = { "魔杖", "蓝色" },
    [277496] = { "冰抗", "蓝色" },
    [277497] = { "火伤", "蓝色" },
    [277491] = { "法伤", "蓝色" },
    [277492] = { "开锁", "蓝色" },
    [277493] = { "魔宠", "蓝色" },
    [277504] = { "合成", "橙色" },
    [277499] = { "AOE", "紫色" },
    [277500] = { "火伤", "紫色" },
    [277501] = { "冰伤", "紫色" },
    [277502] = { "法爆", "紫色" },
    [277503] = { "火伤", "紫色" },
    [213548] = { "传送", "紫色" },
    [213550] = { "变形", "绿色" },
    [213564] = { "唤醒", "绿色" },
    [215257] = { "理解", "绿色" },
    [217495] = { "AOE", "绿色" },
    [217496] = { "合成", "橙色" },
}

local NORMAL_SCROLL_TAG = {
    [954] = { "力量", "黑色" },
    [955] = { "智力", "黑色" },
    [1180] = { "耐力", "黑色" },
    [1181] = { "精神", "黑色" },
    [1477] = { "敏捷", "黑色" },
    [1478] = { "护甲", "黑色" },
    [1711] = { "耐力", "黑色" },
    [1712] = { "精神", "黑色" },
    [2289] = { "力量", "黑色" },
    [2290] = { "智力", "黑色" },
    [3012] = { "敏捷", "黑色" },
    [3013] = { "护甲", "黑色" },
    [4419] = { "智力", "黑色" },
    [4421] = { "护甲", "黑色" },
    [4422] = { "耐力", "黑色" },
    [4424] = { "精神", "黑色" },
    [4425] = { "敏捷", "黑色" },
    [4426] = { "力量", "黑色" },
    [10305] = { "护甲", "黑色" },
    [10306] = { "精神", "黑色" },
    [10307] = { "耐力", "黑色" },
    [10308] = { "智力", "黑色" },
    [10309] = { "敏捷", "黑色" },
    [10310] = { "力量", "黑色" },
}
local SCROLL_TAG_KIND = {}
for id, tag in pairs(NORMAL_SCROLL_TAG) do
    SCROLL_TAG[id] = tag
    SCROLL_TAG_KIND[id] = "normal"
end
local SCROLL_CATEGORIES = {
    { "mage", "法师" },
    { "normal", "普通" },
}

local POTION_CATEGORIES = {
    { "all", "全部" },
    { "sp", "法伤" },
    { "heal", "治疗" },
    { "sta", "耐力" },
    { "str", "力量" },
    { "agi", "敏捷" },
    { "int", "智力" },
    { "spi", "精神" },
    { "crit", "暴击" },
    { "hit", "命中" },
    { "exp", "精准" },
    { "haste", "急速" },
    { "mp5", "回蓝" },
    { "ap", "攻强" },
    { "armor", "护甲" },
    { "resist", "抗性" },
    { "flask", "合剂" },
    { "combat", "战斗" },
    { "utility", "功能" },
}

local POTION_TAG = {
    [2454] = { "力量", "橙色", { "str" } },
    [2455] = { "回蓝", "蓝色", { "mp5" } },
    [2456] = { "活力", "绿色", { "heal", "mp5" } },
    [2457] = { "敏捷", "橙色", { "agi" } },
    [2458] = { "生命", "绿色", { "sta" } },
    [2459] = { "迅捷", "黑色", { "utility" } },
    [2633] = { "解毒", "黑色", { "utility" } },
    [3382] = { "生命", "绿色", { "heal" } },
    [3383] = { "智力", "蓝色", { "int" } },
    [3384] = { "抗魔", "蓝色", { "resist" } },
    [3385] = { "回蓝", "蓝色", { "mp5" } },
    [3386] = { "清毒", "黑色", { "utility" } },
    [3387] = { "无敌", "黑色", { "utility" } },
    [3388] = { "生命", "绿色", { "heal" } },
    [3389] = { "护甲", "蓝色", { "armor" } },
    [3390] = { "敏捷", "橙色", { "agi" } },
    [3391] = { "力量", "橙色", { "str" } },
    [3823] = { "隐形", "黑色", { "utility" } },
    [3825] = { "生命", "绿色", { "sta" } },
    [3826] = { "生命", "绿色", { "heal" } },
    [3827] = { "回蓝", "蓝色", { "mp5" } },
    [3828] = { "侦测", "黑色", { "utility" } },
    [4596] = { "生命", "绿色", { "heal" } },
    [4623] = { "石盾", "蓝色", { "armor", "combat" } },
    [5631] = { "怒气", "橙色", { "str", "combat" } },
    [5633] = { "怒气", "橙色", { "str", "combat" } },
    [5634] = { "自由", "黑色", { "utility" } },
    [5996] = { "呼吸", "黑色", { "utility" } },
    [5997] = { "护甲", "蓝色", { "armor" } },
    [6048] = { "暗抗", "蓝色", { "resist", "combat" } },
    [6049] = { "火抗", "蓝色", { "resist", "combat" } },
    [6050] = { "冰抗", "蓝色", { "resist", "combat" } },
    [6051] = { "圣抗", "蓝色", { "resist", "combat" } },
    [6052] = { "自抗", "蓝色", { "resist", "combat" } },
    [6149] = { "回蓝", "蓝色", { "mp5" } },
    [6372] = { "速游", "黑色", { "utility" } },
    [6373] = { "法伤", "紫色", { "sp" } },
    [6662] = { "力量", "橙色", { "str" } },
    [8529] = { "缓落", "黑色", { "utility" } },
    [8827] = { "行走", "黑色", { "utility" } },
    [8949] = { "敏捷", "橙色", { "agi" } },
    [8951] = { "护甲", "蓝色", { "armor" } },
    [8956] = { "献祭", "黑色", { "combat" } },
    [9030] = { "滋补", "黑色", { "utility" } },
    [9036] = { "抗魔", "蓝色", { "resist" } },
    [9088] = { "暗抗", "蓝色", { "resist" } },
    [9144] = { "回蓝", "蓝色", { "mp5" } },
    [9154] = { "侦测", "黑色", { "utility" } },
    [9155] = { "法伤", "紫色", { "sp" } },
    [9172] = { "隐形", "黑色", { "utility" } },
    [9179] = { "智力", "蓝色", { "int" } },
    [9187] = { "敏捷", "橙色", { "agi" } },
    [9197] = { "梦境", "黑色", { "utility" } },
    [9206] = { "力量", "橙色", { "str" } },
    [9224] = { "屠魔", "橙色", { "ap", "combat" } },
    [9233] = { "侦测", "黑色", { "utility" } },
    [9264] = { "法伤", "紫色", { "sp" } },
    [10592] = { "猫眼", "黑色", { "utility" } },
    [12190] = { "昏睡", "黑色", { "utility" } },
    [12820] = { "攻强", "橙色", { "ap" } },
    [13442] = { "怒气", "橙色", { "str", "combat" } },
    [13443] = { "回蓝", "蓝色", { "mp5" } },
    [13444] = { "回蓝", "蓝色", { "mp5" } },
    [13445] = { "护甲", "蓝色", { "armor" } },
    [13446] = { "生命", "绿色", { "heal" } },
    [13447] = { "智精", "蓝色", { "int", "spi" } },
    [13452] = { "敏爆", "橙色", { "agi", "crit" } },
    [13453] = { "力命", "橙色", { "str", "sta" } },
    [13454] = { "法伤", "紫色", { "sp" } },
    [13455] = { "石盾", "蓝色", { "armor", "combat" } },
    [13456] = { "冰抗", "蓝色", { "resist", "combat" } },
    [13457] = { "火抗", "蓝色", { "resist", "combat" } },
    [13458] = { "自抗", "蓝色", { "resist", "combat" } },
    [13459] = { "暗抗", "蓝色", { "resist", "combat" } },
    [13460] = { "圣抗", "蓝色", { "resist", "combat" } },
    [13461] = { "奥抗", "蓝色", { "resist", "combat" } },
    [13462] = { "净化", "黑色", { "utility" } },
    [13506] = { "石化", "黑色", { "utility", "flask" } },
    [13510] = { "生命", "绿色", { "sta", "flask" } },
    [13511] = { "回蓝", "蓝色", { "mp5", "int", "flask" } },
    [13512] = { "法伤", "紫色", { "sp", "flask" } },
    [13513] = { "全抗", "蓝色", { "resist", "flask" } },
    [14894] = { "双回", "绿色", { "heal", "mp5" } },
    [17708] = { "法伤", "紫色", { "sp" } },
    [18253] = { "活力", "绿色", { "heal", "mp5" } },
    [18294] = { "呼吸", "黑色", { "utility" } },
    [19440] = { "解毒", "黑色", { "utility" } },
    [20002] = { "昏睡", "黑色", { "utility" } },
    [20004] = { "生命", "绿色", { "heal" } },
    [20007] = { "5回", "蓝色", { "mp5" } },
    [20008] = { "解定", "黑色", { "utility" } },
    [21546] = { "法伤", "紫色", { "sp" } },
    [241650] = { "生命", "绿色", { "heal" } },
    [246948] = { "攻强", "橙色", { "ap" } },
    [247239] = { "生命", "绿色", { "heal" } },
    [247240] = { "生命", "绿色", { "heal" } },
    [247241] = { "生命", "绿色", { "heal" } },
    [247242] = { "生命", "绿色", { "heal" } },
    [247754] = { "法伤", "紫色", { "sp" } },
    [247755] = { "力量", "橙色", { "str" } },
    [250327] = { "感知", "黑色", { "utility" } },
    [250328] = { "敏智", "橙色", { "agi", "int" } },
    [250329] = { "命甲", "绿色", { "sta", "armor" } },
    [250330] = { "奶强", "绿色", { "heal" } },
    [250331] = { "奶强", "绿色", { "heal" } },
    [250332] = { "奶强", "绿色", { "heal" } },
    [250333] = { "奶强", "绿色", { "heal" } },
    [250334] = { "生命", "绿色", { "sta" } },
    [250335] = { "生命", "绿色", { "sta" } },
    [250336] = { "双回", "绿色", { "heal", "mp5" } },
    [250337] = { "智爆", "蓝色", { "int", "crit" } },
    [250338] = { "精爆", "蓝色", { "spi", "crit" } },
    [250339] = { "5回", "蓝色", { "mp5" } },
    [250340] = { "5回", "蓝色", { "mp5" } },
    [250341] = { "5回", "蓝色", { "mp5" } },
    [250342] = { "法伤", "紫色", { "sp" } },
    [250343] = { "法伤", "紫色", { "sp" } },
    [250344] = { "精神", "蓝色", { "spi" } },
    [250345] = { "精神", "蓝色", { "spi" } },
    [250346] = { "精神", "蓝色", { "spi" } },
    [250347] = { "精神", "蓝色", { "spi" } },
    [250348] = { "精爆", "蓝色", { "spi", "crit" } },
    [250349] = { "力量", "橙色", { "str" } },
    [250350] = { "力敏", "橙色", { "str", "agi" } },
    [250351] = { "力爆", "橙色", { "str", "crit" } },
    [250353] = { "智力", "蓝色", { "int" } },
    [250354] = { "智力", "蓝色", { "int" } },
    [250932] = { "法伤", "紫色", { "sp", "combat" } },
    [250933] = { "法伤", "紫色", { "sp", "combat" } },
    [250934] = { "法伤", "紫色", { "sp", "combat" } },
    [250935] = { "法伤", "紫色", { "sp", "combat" } },
    [250936] = { "法伤", "紫色", { "sp", "combat" } },
    [250937] = { "法伤", "紫色", { "sp", "combat" } },
    [250938] = { "狂乱", "橙色", { "ap", "combat" } },
    [250939] = { "狂乱", "橙色", { "ap", "combat" } },
    [250940] = { "狂乱", "橙色", { "ap", "combat" } },
    [250941] = { "狂乱", "橙色", { "ap", "combat" } },
    [250942] = { "狂乱", "橙色", { "ap", "combat" } },
    [250943] = { "狂乱", "橙色", { "ap", "combat" } },
    [250944] = { "奶强", "绿色", { "heal", "combat" } },
    [250945] = { "奶强", "绿色", { "heal", "combat" } },
    [250946] = { "奶强", "绿色", { "heal", "combat" } },
    [250947] = { "奶强", "绿色", { "heal", "combat" } },
    [250948] = { "奶强", "绿色", { "heal", "combat" } },
    [250949] = { "奶强", "绿色", { "heal", "combat" } },
    [250950] = { "毒血", "黑色", { "combat" } },
    [250951] = { "腐烟", "黑色", { "combat" } },
    [250953] = { "龙火", "黑色", { "combat" } },
    [250954] = { "元素", "紫色", { "sp", "combat" } },
    [250955] = { "屠兽", "橙色", { "ap", "combat" } },
    [274273] = { "命中", "橙色", { "hit", "sta", "flask" } },
    [274274] = { "暴击", "橙色", { "crit", "sta", "flask" } },
    [274275] = { "精准", "橙色", { "exp", "sta", "flask" } },
    [274276] = { "急速", "橙色", { "haste", "sta", "flask" } },
    [282011] = { "生命", "绿色", { "heal" } },
    [282013] = { "回蓝", "蓝色", { "mp5" } },
}

local SCROLL_TAG_COLOR = {
    ["黑色"] = { 0, 0, 0 },
    ["橙色"] = { 0.55, 0.25, 0 },
    ["绿色"] = { 0, 0.4, 0 },
    ["蓝色"] = { 0, 0.22, 0.5 },
    ["紫色"] = { 0.36, 0.12, 0.54 },
}

local SCROLL_OUTLINE_OFFSETS = {
    { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
    { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 },
}

A.SCROLL_TAG = SCROLL_TAG
A.POTION_TAG = POTION_TAG
A.POTION_CATEGORIES = POTION_CATEGORIES
A.SCROLL_CATEGORIES = SCROLL_CATEGORIES
A.SCROLL_TAG_COLOR = SCROLL_TAG_COLOR
A.SCROLL_OUTLINE_OFFSETS = SCROLL_OUTLINE_OFFSETS

local POTION_CATEGORY_ORDER = {}
for i = 1, #POTION_CATEGORIES do
    POTION_CATEGORY_ORDER[POTION_CATEGORIES[i][1]] = i
end
A.POTION_CATEGORY_ORDER = POTION_CATEGORY_ORDER

local cache, queued = {}, {}
local coinCache = {}
local coinCfgStamp = nil
local coinHooked = false
local pumping = false
local cooling = false
local pendingCoinReset = false
local pendingIds = nil
local cacheGen = nil
local Pump
local YuiRefresh
local yuiRefreshing = false
local yuiRefreshPending = false
local yuiView
local nativeRefreshing = false

local function ResetCoinCache()
    coinCache = {}
end

local function DB()
    local db = ns.GearDB()
    local s = db.gear
    if type(s) ~= "table" then
        s = {}
        db.gear = s
    end
    local a = s.arrow
    if type(a) ~= "table" then
        a = {}
        s.arrow = a
    end
    return a
end

local SCROLL_TAG_BASE = {}
for id, tag in pairs(SCROLL_TAG) do
    SCROLL_TAG_BASE[id] = { tag[1], tag[2] }
end

local POTION_TAG_BASE = {}
for id, tag in pairs(POTION_TAG) do
    POTION_TAG_BASE[id] = { tag[1], tag[2], tag[3] }
end

local function PotionHasCategory(tag, category)
    if not category or category == "all" then return true end
    local cats = type(tag) == "table" and tag[3] or nil
    if type(cats) ~= "table" then return false end
    for i = 1, #cats do
        if cats[i] == category then return true end
    end
    return false
end

local function ScrollHasCategory(id, category)
    if not category or category == "all" then return true end
    return (SCROLL_TAG_KIND[id] or "mage") == category
end

local SCROLL_BASE_IDS = {}
for id in pairs(SCROLL_TAG_BASE) do SCROLL_BASE_IDS[#SCROLL_BASE_IDS + 1] = id end
table.sort(SCROLL_BASE_IDS)
local SCROLL_IDS_BY_CAT = {}
for i = 1, #SCROLL_CATEGORIES do
    local key = SCROLL_CATEGORIES[i][1]
    local ids = {}
    for j = 1, #SCROLL_BASE_IDS do
        local id = SCROLL_BASE_IDS[j]
        if ScrollHasCategory(id, key) then ids[#ids + 1] = id end
    end
    SCROLL_IDS_BY_CAT[key] = ids
end
local POTION_BASE_IDS = {}
for id in pairs(POTION_TAG_BASE) do POTION_BASE_IDS[#POTION_BASE_IDS + 1] = id end
table.sort(POTION_BASE_IDS)
local POTION_IDS_ORDERED = {}
for i = 1, #POTION_BASE_IDS do POTION_IDS_ORDERED[i] = POTION_BASE_IDS[i] end
table.sort(POTION_IDS_ORDERED, function(a, b)
    local ta, tb = POTION_TAG[a], POTION_TAG[b]
    local ca = ta and ta[3] and ta[3][1] or ""
    local cb = tb and tb[3] and tb[3][1] or ""
    local oa = POTION_CATEGORY_ORDER[ca] or 999
    local ob = POTION_CATEGORY_ORDER[cb] or 999
    if oa ~= ob then return oa < ob end
    return a < b
end)
local POTION_IDS_BY_CAT = {}
local function PotionIdsFor(category, ordered)
    local base = ordered and POTION_IDS_ORDERED or POTION_BASE_IDS
    if not category or category == "all" then return base end
    local key = (ordered and "o|" or "a|") .. tostring(category)
    local ids = POTION_IDS_BY_CAT[key]
    if not ids then
        ids = {}
        for i = 1, #base do
            local id = base[i]
            local tag = POTION_TAG[id]
            if tag and PotionHasCategory(tag, category) then ids[#ids + 1] = id end
        end
        POTION_IDS_BY_CAT[key] = ids
    end
    return ids
end

local function ScrollTagState()
    local a = DB()
    if type(a.scrollTagText) ~= "table" then a.scrollTagText = {} end
    if type(a.scrollTagCustom) ~= "table" then a.scrollTagCustom = {} end
    if type(a.scrollTagColor) ~= "table" then a.scrollTagColor = {} end
    if type(a.scrollTagRemoved) ~= "table" then a.scrollTagRemoved = {} end
    if type(a.scrollTagDisabled) ~= "table" then a.scrollTagDisabled = {} end
    return a.scrollTagText, a.scrollTagCustom, a.scrollTagColor, a.scrollTagRemoved, a.scrollTagDisabled
end

function A.SyncScrollTags()
    local texts, custom, colors, removed = ScrollTagState()
    for id in pairs(SCROLL_TAG) do
        if not SCROLL_TAG_BASE[id] then SCROLL_TAG[id] = nil end
    end
    for id in pairs(POTION_TAG) do
        if not POTION_TAG_BASE[id] then POTION_TAG[id] = nil end
    end
    for id, base in pairs(SCROLL_TAG_BASE) do
        local t = SCROLL_TAG[id]
        if type(t) ~= "table" then t = {}; SCROLL_TAG[id] = t end
        t[1] = base[1]
        t[2] = base[2]
    end
    for id, base in pairs(POTION_TAG_BASE) do
        local t = POTION_TAG[id]
        if type(t) ~= "table" then t = {}; POTION_TAG[id] = t end
        t[1] = base[1]
        t[2] = base[2]
        t[3] = base[3]
    end
    for i = 1, #custom do
        local id = tonumber(custom[i])
        if id and not SCROLL_TAG_BASE[id] and not POTION_TAG_BASE[id] then
            local t = SCROLL_TAG[id]
            if type(t) ~= "table" then t = {}; SCROLL_TAG[id] = t end
            local text = texts[id]
            t[1] = type(text) == "string" and text or ""
            t[2] = "黑色"
        end
    end
    for id, text in pairs(texts) do
        local nid = tonumber(id)
        local t = nid and (SCROLL_TAG[nid] or POTION_TAG[nid]) or nil
        if t and type(text) == "string" then t[1] = text end
    end
    for id, name in pairs(colors) do
        local nid = tonumber(id)
        local t = nid and (SCROLL_TAG[nid] or POTION_TAG[nid]) or nil
        if type(name) == "string" and name == "白色" then name = "黑色"; colors[nid] = name end
        if t and type(name) == "string" and SCROLL_TAG_COLOR[name] then t[2] = name end
    end
    for id, flag in pairs(removed) do
        if flag then
            local nid = tonumber(id)
            if nid then
                SCROLL_TAG[nid] = nil
                POTION_TAG[nid] = nil
            end
        end
    end
    return SCROLL_TAG
end

function A.ScrollTagLength(s)
    if type(s) ~= "string" then return 0 end
    if type(string.utf8len) == "function" then
        local ok, n = pcall(string.utf8len, s)
        if ok and type(n) == "number" then return n end
    end
    local n = 0
    for _ in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
    return n
end

function A.ScrollTagText(id)
    local texts = ScrollTagState()
    if type(texts[id]) == "string" then return texts[id] end
    local base = SCROLL_TAG_BASE[id] or POTION_TAG_BASE[id]
    if base then return base[1] end
    return nil
end

function A.ScrollTagList(kind, category)
    A.SyncScrollTags()
    local texts, custom = ScrollTagState()
    local _, _, _, _, disabled = ScrollTagState()
    local out, seen = {}, {}
    local wantCustom = kind == nil or kind == "custom"
    local wantScroll = kind == nil or kind == "scroll"
    local wantPotion = kind == nil or kind == "potion"
    if not wantCustom and not wantScroll and not wantPotion then
        wantCustom, wantScroll, wantPotion = true, true, true
    end
    if wantCustom then
        for i = 1, #custom do
            local id = tonumber(custom[i])
            local tag = id and SCROLL_TAG[id] or nil
            if tag and not seen[id] then
                seen[id] = true
                local isBase = SCROLL_TAG_BASE[id] or POTION_TAG_BASE[id]
                out[#out + 1] = { id = id, text = tag[1] or "", color = tag[2] or "黑色", custom = not isBase, kind = isBase and nil or "custom", enabled = disabled[id] ~= true }
            end
        end
    end
    if wantScroll then
        local ids = (category and category ~= "all" and SCROLL_IDS_BY_CAT[category]) or SCROLL_BASE_IDS
        for i = 1, #ids do
            local id = ids[i]
            if not seen[id] and SCROLL_TAG[id] and ScrollHasCategory(id, category) then
                local tag = SCROLL_TAG[id]
                out[#out + 1] = { id = id, text = tag and tag[1] or texts[id] or "", color = tag and tag[2] or "黑色", custom = false, kind = "scroll", enabled = disabled[id] ~= true }
            end
        end
    end
    if wantPotion then
        local ids = PotionIdsFor(category, kind == "potion")
        for i = 1, #ids do
            local id = ids[i]
            local tag = POTION_TAG[id]
            if not seen[id] and tag and PotionHasCategory(tag, category) then
                out[#out + 1] = { id = id, text = tag[1] or "", color = tag[2] or "黑色", custom = false, kind = "potion", cats = tag[3], enabled = disabled[id] ~= true }
            end
        end
    end
    return out
end

function A.ScrollTagEnabled(id)
    id = tonumber(id)
    if not id or not (SCROLL_TAG[id] or POTION_TAG[id]) then return false end
    local _, _, _, _, disabled = ScrollTagState()
    return disabled[id] ~= true
end

function A.SetScrollTagEnabled(id, on)
    id = tonumber(id)
    if not id then return false end
    A.SyncScrollTags()
    if not SCROLL_TAG[id] and not POTION_TAG[id] then return false end
    local _, _, _, _, disabled = ScrollTagState()
    local want = on and true or false
    local cur = disabled[id] ~= true
    if cur == want then return true end
    if want then disabled[id] = nil else disabled[id] = true end
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.SetScrollTagsEnabled(ids, on)
    if type(ids) ~= "table" then return false end
    A.SyncScrollTags()
    local _, _, _, _, disabled = ScrollTagState()
    local want = on and true or false
    local count, changed = 0, false
    for i = 1, #ids do
        local id = tonumber(ids[i])
        if id and (SCROLL_TAG[id] or POTION_TAG[id]) then
            count = count + 1
            if want then
                if disabled[id] then disabled[id] = nil; changed = true end
            elseif not disabled[id] then
                disabled[id] = true; changed = true
            end
        end
    end
    if count == 0 then return false end
    if changed then
        A.SyncScrollTags()
        A.Refresh()
        if YuiRefresh then YuiRefresh(true) end
    end
    return true
end

function A.SetScrollTagText(id, text)
    id = tonumber(id)
    if not id then return false end
    text = text == nil and "" or tostring(text)
    if A.ScrollTagLength(text) > 2 and text ~= "AOE" then return false end
    local texts = ScrollTagState()
    texts[id] = text
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.SetScrollTagColor(id, name)
    id = tonumber(id)
    if name == "白色" then name = "黑色" end
    if not id or type(name) ~= "string" or not SCROLL_TAG_COLOR[name] then return false end
    if not SCROLL_TAG[id] and not POTION_TAG[id] then return false end
    local _, _, colors = ScrollTagState()
    colors[id] = name
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.AddScrollTagID(id)
    id = tonumber(id)
    if not id or id <= 0 or id ~= math.floor(id) then return false, "bad_id" end
    A.SyncScrollTags()
    if SCROLL_TAG[id] or POTION_TAG[id] then return false, "exists" end
    local texts, custom, colors, removed = ScrollTagState()
    if (SCROLL_TAG_BASE[id] or POTION_TAG_BASE[id]) and removed[id] then
        removed[id] = nil
        A.SyncScrollTags()
        A.Refresh()
        if YuiRefresh then YuiRefresh(true) end
        return true
    end
    table.insert(custom, 1, id)
    if type(texts[id]) ~= "string" then texts[id] = "" end
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.RemoveScrollTagID(id)
    id = tonumber(id)
    if not id then return false end
    A.SyncScrollTags()
    local texts, custom, colors, removed = ScrollTagState()
    local found = false
    for i = 1, #custom do
        if tonumber(custom[i]) == id then table.remove(custom, i); found = true; break end
    end
    if not found and not SCROLL_TAG[id] and not POTION_TAG[id] then return false end
    if SCROLL_TAG_BASE[id] or POTION_TAG_BASE[id] then removed[id] = true end
    texts[id] = nil
    colors[id] = nil
    local _, _, _, _, disabled = ScrollTagState()
    disabled[id] = nil
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.ResetScrollTags()
    local a = DB()
    a.scrollTagText = nil
    a.scrollTagCustom = nil
    a.scrollTagColor = nil
    a.scrollTagRemoved = nil
    a.scrollTagDisabled = nil
    A.SyncScrollTags()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

local function MinPct()
    local v = tonumber(DB().min)
    if not v or v < 0 or v > 999 then v = 1 end
    return v
end

function A.On()
    return DB().on ~= false
end

function A.CoinOn()
    return DB().coin ~= false
end

function A.ScrollTagOn()
    return DB().scrollTag == true
end

function A.YuiOn()
    return DB().yui == true
end

function A.Scope()
    local s = DB().scope
    if s == "all" or s == "manual" then return s end
    return "spec"
end

local function YuiView()
    local Y = _G.YUI
    if type(Y) ~= "table" then return nil end
    local YB = Y.YBags
    if type(YB) ~= "table" then return nil end
    local V = YB.View
    if type(V) ~= "table" then return nil end
    return V, YB
end

function A.YuiBagOn()
    local V, YB = YuiView()
    if not V or not YB then return false end
    if YB.active == true or YB.pendingEnable then return true end
    if YB.conflict then return false end
    if YB.active ~= nil then return YB.active == true end
    if type(YB.IsEnabled) == "function" then
        local ok, v = pcall(YB.IsEnabled, YB)
        if ok then return v == true end
    end
    return false
end

local function NativeFrames()
    local out = {}
    local combined = _G.ContainerFrameCombinedBags
    if type(combined) == "table" then
        out[#out + 1] = combined
    end
    local count = tonumber(_G.NUM_CONTAINER_FRAMES) or 7
    for i = 1, count do
        local f = _G["ContainerFrame" .. i]
        if type(f) == "table" then
            out[#out + 1] = f
        end
    end
    return out
end

local function NativeFrameShown(f)
    if type(f) ~= "table" or type(f.IsShown) ~= "function" then return false end
    local ok, shown = pcall(f.IsShown, f)
    if not ok or shown ~= true then return false end
    if type(f.GetParent) == "function" then
        local p = f
        for _ = 1, 6 do
            local okp, parent = pcall(p.GetParent, p)
            if not okp or type(parent) ~= "table" then break end
            if parent == f or (type(UIParent) == "table" and parent == UIParent) then break end
            if type(parent.IsShown) == "function" then
                local oks, ps = pcall(parent.IsShown, parent)
                if oks and ps == false then return false end
            end
            p = parent
            if type(p.GetParent) ~= "function" then break end
        end
    end
    return true
end

local function NativeOpen()
    for _, f in ipairs(NativeFrames()) do
        if NativeFrameShown(f) then return true end
    end
    return false
end

local nativeShown = setmetatable({}, { __mode = "k" })
local nativeOverlays = setmetatable({}, { __mode = "k" })
local nativeHookedFrames = setmetatable({}, { __mode = "k" })
local bagnonHookedBtns = setmetatable({}, { __mode = "k" })
local bagnonBindHooked = setmetatable({}, { __mode = "k" })
local bagnonTracked = setmetatable({}, { __mode = "k" })

local nativeWarmDeferred = false
local function NativeInCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function IsSecretOrBlocked(v)
    if v == nil then return false end
    if type(issecretvalue) == "function" and issecretvalue(v) then return true end
    if type(canaccessvalue) == "function" and not canaccessvalue(v) then return true end
    if type(v) == "table" and type(issecrettable) == "function" and issecrettable(v) then return true end
    return false
end

local function IsReadableNumber(v)
    if IsSecretOrBlocked(v) then return false end
    return type(v) == "number"
end

local function ReadableLink(v)
    if IsSecretOrBlocked(v) then return nil, false end
    if v == nil then return nil, true end
    if type(v) ~= "string" then return nil, false end
    if v == "" then return nil, true end
    return v, true
end

local function NativeLink(bag, slot)
    if not IsReadableNumber(bag) or not IsReadableNumber(slot) then return nil, false end
    local C = _G.C_Container
    if type(C) ~= "table" then return nil, true end
    if type(C.GetContainerItemLink) == "function" then
        local ok, l = pcall(C.GetContainerItemLink, bag, slot)
        if ok then
            local link, done = ReadableLink(l)
            if link then return link, true end
            if not done then return nil, false end
        end
    end
    if type(C.GetContainerItemInfo) == "function" then
        local ok, info = pcall(C.GetContainerItemInfo, bag, slot)
        if ok and type(info) == "table" then
            local okH, hl = pcall(function() return info.hyperlink end)
            if not okH then return nil, false end
            local link, done = ReadableLink(hl)
            if link then return link, true end
            if not done then return nil, false end
        end
    end
    return nil, true
end

local function NativeOverlay(button)
    if type(button) ~= "table" or type(CreateFrame) ~= "function" then return nil end
    local o = nativeOverlays[button]
    if o then return o end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    local ok, frame = pcall(CreateFrame, "Frame", nil, button)
    if not ok or type(frame) ~= "table" then return nil end
    if type(frame.SetAllPoints) == "function" then pcall(frame.SetAllPoints, frame, button) end
    if type(frame.SetFrameLevel) == "function" and type(button.GetFrameLevel) == "function" then
        local okl, lv = pcall(button.GetFrameLevel, button)
        if okl then
            local okn, n = pcall(function() return lv + 3 end)
            if okn and type(n) == "number" then pcall(frame.SetFrameLevel, frame, n) end
        end
    end
    if type(frame.EnableMouse) == "function" then pcall(frame.EnableMouse, frame, false) end
    o = { frame = frame }
    o.frameShown = false
    o.coinOn = false
    o.scrollOn = false
    pcall(frame.Hide, frame)
    nativeOverlays[button] = o
    return o
end

local function SyncNativeOverlay(button)
    local o = nativeOverlays[button]
    if not o then return end
    local on = o.arrowOn or o.coinOn or o.scrollOn
    if on then
        if not o.frameShown and type(o.frame.Show) == "function" then
            if pcall(o.frame.Show, o.frame) then o.frameShown = true end
        end
    elseif o.frameShown ~= false and type(o.frame.Hide) == "function" then
        if pcall(o.frame.Hide, o.frame) then o.frameShown = false end
    end
end

function A.NativeFrame(button)
    local o = nativeOverlays[button]
    return o and o.frame or nil
end

local function NativeArrow(button)
    local o = NativeOverlay(button)
    if not o then return nil end
    if o.arrow then return o.arrow end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    if type(o.frame.CreateTexture) ~= "function" then return nil end
    local ok, tex = pcall(o.frame.CreateTexture, o.frame, nil, "OVERLAY")
    if not ok or type(tex) ~= "table" then return nil end
    if type(tex.SetTexture) == "function" then pcall(tex.SetTexture, tex, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp") end
    if type(tex.SetPoint) == "function" then
        pcall(tex.SetPoint, tex, "BOTTOMLEFT", o.frame, "CENTER", 2, 2)
        pcall(tex.SetPoint, tex, "TOPRIGHT", o.frame, "TOPRIGHT", -2, -2)
    end
    if type(tex.Hide) == "function" then pcall(tex.Hide, tex) end
    o.arrow = tex
    o.arrowShown = false
    return tex
end

local function NativeCoin(button)
    local o = NativeOverlay(button)
    if not o then return nil end
    if o.coin then return o.coin end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil
    end
    if type(o.frame.CreateTexture) ~= "function" then return nil end
    local ok, tex = pcall(o.frame.CreateTexture, o.frame, nil, "OVERLAY", nil, 6)
    if not ok or type(tex) ~= "table" then return nil end
    if type(tex.SetTexture) == "function" then pcall(tex.SetTexture, tex, "Interface\\MoneyFrame\\UI-GoldIcon") end
    if type(tex.SetSize) == "function" then pcall(tex.SetSize, tex, 16, 16) end
    if type(tex.SetPoint) == "function" then pcall(tex.SetPoint, tex, "TOPLEFT", o.frame, "TOPLEFT", 2, -2) end
    if type(tex.Hide) == "function" then pcall(tex.Hide, tex) end
    o.coin = tex
    o.coinShown = false
    return tex
end

local function NativeCoinUpdate(button, show)
    local o = nativeOverlays[button]
    local tex = o and o.coin
    if not show and not tex then return end
    if show and not tex then
        tex = NativeCoin(button)
        if not tex then return end
        o = nativeOverlays[button]
    end
    if o then o.coinOn = show and true or false end
    if show then
        if not o.coinShown and type(tex.Show) == "function" then
            if pcall(tex.Show, tex) then o.coinShown = true end
        end
    elseif o.coinShown ~= false and type(tex.Hide) == "function" then
        if pcall(tex.Hide, tex) then o.coinShown = false end
    end
end

local function NativeScrollText(button)
    local o = NativeOverlay(button)
    if not o then return nil, nil end
    if o.scroll then return o.scroll, o.outlines end
    if NativeInCombat() then
        nativeWarmDeferred = true
        return nil, nil
    end
    if type(o.frame.CreateFontString) ~= "function" then return nil, nil end
    local outs = {}
    for i = 1, #SCROLL_OUTLINE_OFFSETS do
        local off = SCROLL_OUTLINE_OFFSETS[i]
        local ok2, g = pcall(o.frame.CreateFontString, o.frame, nil, "OVERLAY")
        if ok2 and type(g) == "table" then
            if type(g.SetFont) == "function" then pcall(g.SetFont, g, ns.FONT or "Fonts\\FRIZQT__.TTF", 12, "") end
            if type(g.SetPoint) == "function" then pcall(g.SetPoint, g, "TOP", o.frame, "TOP", off[1], -3 + off[2]) end
            if type(g.SetJustifyH) == "function" then pcall(g.SetJustifyH, g, "CENTER") end
            if type(g.SetWordWrap) == "function" then pcall(g.SetWordWrap, g, false) end
            if type(g.SetDrawLayer) == "function" then pcall(g.SetDrawLayer, g, "ARTWORK") end
            if type(g.Hide) == "function" then pcall(g.Hide, g) end
            outs[#outs + 1] = g
        end
    end
    local ok, f = pcall(o.frame.CreateFontString, o.frame, nil, "OVERLAY")
    if not ok or type(f) ~= "table" then
        for i = 1, #outs do if type(outs[i].Hide) == "function" then pcall(outs[i].Hide, outs[i]) end end
        return nil, nil
    end
    if type(f.SetFont) == "function" then pcall(f.SetFont, f, ns.FONT or "Fonts\\FRIZQT__.TTF", 12, "") end
    if type(f.SetPoint) == "function" then pcall(f.SetPoint, f, "TOP", o.frame, "TOP", 0, -3) end
    if type(f.SetJustifyH) == "function" then pcall(f.SetJustifyH, f, "CENTER") end
    if type(f.SetWordWrap) == "function" then pcall(f.SetWordWrap, f, false) end
    if type(f.Hide) == "function" then pcall(f.Hide, f) end
    o.scroll = f
    o.outlines = outs
    o.scrollShown = false
    return f, outs
end

local function NativeScrollTextUpdate(button, tag)
    local o = nativeOverlays[button]
    if not tag or not A.ScrollTagOn() then
        if not o then return end
        o.scrollOn = false
        local fs = o.scroll
        local outs = o.outlines
        if o.scrollShown then
            if fs and type(fs.Hide) == "function" then pcall(fs.Hide, fs) end
            if outs then for i = 1, #outs do if type(outs[i].Hide) == "function" then pcall(outs[i].Hide, outs[i]) end end end
            o.scrollShown = false
        end
        return
    end
    local fs, outs = NativeScrollText(button)
    if not fs then return end
    o = nativeOverlays[button]
    if o.scrollTxt ~= tag[1] then
        pcall(fs.SetText, fs, tag[1])
        if outs then for i = 1, #outs do local g = outs[i]; pcall(g.SetText, g, tag[1]) end end
        o.scrollTxt = tag[1]
    end
    if o.scrollColorKey ~= tag[2] then
        if type(fs.SetTextColor) == "function" then pcall(fs.SetTextColor, fs, _G.DF_NS.VisualComp.RGB(1, 1, 1)) end
        local c = SCROLL_TAG_COLOR[tag[2]] or SCROLL_TAG_COLOR["黑色"]
        if c and outs then
            for i = 1, #outs do
                local g = outs[i]
                if type(g.SetTextColor) == "function" then pcall(g.SetTextColor, g, _G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
            end
        end
        o.scrollColorKey = tag[2]
    end
    if not o.scrollShown then
        if type(fs.Show) == "function" then pcall(fs.Show, fs) end
        if outs then for i = 1, #outs do local g = outs[i]; if type(g.Show) == "function" then pcall(g.Show, g) end end end
        o.scrollShown = true
    end
    if o then o.scrollOn = true end
end

local function NativeUpdate(button)
    local s = nativeShown[button]
    if not s then return end
    local link = s.link
    local id = type(link) == "string" and tonumber(string.match(link, "item:(%d+)")) or nil
    local up = false
    local canArrow = A.On() and (not s.yui or A.YuiOn())
    if id and canArrow then
        local ok, v = pcall(A.Want, id, link)
        up = ok and v == true
    end
    local rec = false
    if id and A.CoinOn() then
        local okc, vc = pcall(A.CoinWant, id, link)
        rec = okc and vc == true
    end
    local o = nativeOverlays[button]
    local touched = false
    if (o and o.coinOn ~= rec) or (not o and rec) then
        NativeCoinUpdate(button, rec)
        touched = true
    end
    local tag = id and A.ScrollTagEnabled(id) and (SCROLL_TAG[id] or POTION_TAG[id]) or nil
    local tagOn = tag ~= nil and A.ScrollTagOn()
    local scrollDirty = false
    if tagOn then
        scrollDirty = (not o) or o.scrollOn ~= true or o.scrollTxt ~= tag[1] or o.scrollColorKey ~= tag[2]
    else
        scrollDirty = (o and (o.scrollOn == true or o.scrollShown == true)) and true or false
    end
    if scrollDirty then NativeScrollTextUpdate(button, tag); touched = true end
    o = nativeOverlays[button]
    if up then
        if not (o and o.arrowShown == true) then
            local tex = NativeArrow(button)
            if tex then
                if type(tex.Show) == "function" then pcall(tex.Show, tex) end
                o = nativeOverlays[button]
                if o then o.arrowOn = true; o.arrowShown = true end
            end
            touched = true
        elseif o then
            o.arrowOn = true
        end
    elseif o and (o.arrowShown == true or o.arrowOn == true) then
        o.arrowOn = false
        if o.arrow and type(o.arrow.Hide) == "function" then pcall(o.arrow.Hide, o.arrow) end
        o.arrowShown = false
        touched = true
    end
    if touched then SyncNativeOverlay(button) end
end

local function NativePaint(button, link, isYui)
    if type(button) ~= "table" then return end
    local cleanLink, linkDone = ReadableLink(link)
    if not linkDone then return end
    link = cleanLink
    local s = nativeShown[button]
    if not s then
        s = {}
        nativeShown[button] = s
    end
    s.link = link
    s.yui = isYui and true or false
    NativeUpdate(button)
end

local function NativePaintFrame(frame)
    if type(frame) ~= "table" or not NativeFrameShown(frame) then return end
    local function One(btn)
        if type(btn) ~= "table" then return end
        local bag, slot
        if type(btn.GetBagID) == "function" then
            local ok, v = pcall(btn.GetBagID, btn)
            if ok then bag = v end
        end
        if not bag and type(btn.GetParent) == "function" then
            local ok, p = pcall(btn.GetParent, btn)
            if ok and type(p) == "table" and type(p.GetID) == "function" then
                local ok2, v = pcall(p.GetID, p)
                if ok2 then bag = v end
            end
        end
        if type(btn.GetID) == "function" then
            local ok, v = pcall(btn.GetID, btn)
            if ok then slot = v end
        end
        local link, linkDone = NativeLink(bag, slot)
        if linkDone ~= false then NativePaint(btn, link) end
    end
    local items = rawget(frame, "Items")
    local sz = rawget(frame, "size")
    local sizeClean = true
    if type(issecurevariable) == "function" and sz ~= nil then
        local okSec, sec = pcall(issecurevariable, frame, "size")
        sizeClean = okSec and sec == true
    end
    if type(sz) == "number" and sizeClean and type(frame.EnumerateValidItems) == "function" then
        pcall(function()
            for _, btn in frame:EnumerateValidItems() do One(btn) end
        end)
        return
    end
    if type(items) == "table" then
        for _, btn in ipairs(items) do
            if type(btn) == "table" then One(btn) end
        end
        return
    end
    if type(frame.EnumerateValidItems) == "function" and type(frame.GetBagSize) ~= "function" then
        pcall(function()
            for _, btn in frame:EnumerateValidItems() do One(btn) end
        end)
    end
end

local function NativeScan()
    for _, f in ipairs(NativeFrames()) do
        if NativeFrameShown(f) then NativePaintFrame(f) end
    end
end

local function NativeRepaint()
    for btn, s in pairs(nativeShown) do
        if s and NativeFrameShown(btn) then NativeUpdate(btn) end
    end
end

local function NativeRefresh()
    if nativeRefreshing then return end
    nativeRefreshing = true
    pcall(NativeScan)
    pcall(NativeRepaint)
    nativeRefreshing = false
end

local function HookNativeFrame(frame)
    if type(frame) ~= "table" then return false end
    if nativeHookedFrames[frame] then return true end
    if type(frame.UpdateItems) ~= "function" or type(hooksecurefunc) ~= "function" then return false end
    local ok = pcall(hooksecurefunc, frame, "UpdateItems", function(self)
        if self ~= nil then NativePaintFrame(self) end
    end)
    if ok then nativeHookedFrames[frame] = true end
    return ok
end

function A.HookNative()
    local any = false
    if HookNativeFrame(_G.ContainerFrameCombinedBags) then any = true end
    local count = tonumber(_G.NUM_CONTAINER_FRAMES) or 7
    for i = 1, count do
        if HookNativeFrame(_G["ContainerFrame" .. i]) then any = true end
    end
    return any
end

local function IsBagnonInventoryButton(btn)
    if type(btn) ~= "table" or type(rawget(btn, "Update")) ~= "function" then return false end
    local f = rawget(btn, "frame")
    if type(f) == "table" then
        local id = rawget(f, "id")
        if type(id) == "string" and id ~= "inventory" then return false end
    end
    return true
end

local function PaintBagnonButton(button)
    if not IsBagnonInventoryButton(button) then return end
    local link
    if rawget(button, "hasItem") ~= false then
        local info = rawget(button, "info")
        if type(info) == "table" and not IsSecretOrBlocked(info) then
            local l, lDone = ReadableLink(rawget(info, "hyperlink"))
            if not lDone then return end
            link = l
        end
    end
    bagnonTracked[button] = true
    NativePaint(button, link, false)
end

local function AttachBagnonButton(btn)
    if bagnonHookedBtns[btn] or not IsBagnonInventoryButton(btn) then return false end
    if type(hooksecurefunc) ~= "function" then return false end
    local ok = pcall(hooksecurefunc, btn, "Update", function(self)
        pcall(PaintBagnonButton, self)
    end)
    if not ok then return false end
    bagnonHookedBtns[btn] = true
    pcall(PaintBagnonButton, btn)
    return true
end

local function OnBagnonBind(_, btn)
    pcall(AttachBagnonButton, btn)
end

function A.HookBagnon()
    local B = _G.Bagnon
    if type(B) ~= "table" or type(hooksecurefunc) ~= "function" then return false end
    local any = false
    for _, v in pairs(B) do
        if type(v) == "table" then
            if type(rawget(v, "Bind")) == "function" and not bagnonBindHooked[v] then
                local ok = pcall(hooksecurefunc, v, "Bind", OnBagnonBind)
                if ok then bagnonBindHooked[v] = true end
            end
            local pool = rawget(v, "__frames")
            if type(pool) == "table" then
                for k, val in pairs(pool) do
                    local btn = type(k) == "table" and k or val
                    if type(btn) == "table" then
                        if bagnonHookedBtns[btn] then
                            any = true
                        elseif AttachBagnonButton(btn) then
                            any = true
                        end
                    end
                end
            end
        end
    end
    return any
end

local function BagnonInventoryOpen()
    for btn in pairs(bagnonTracked) do
        if type(btn.IsShown) == "function" then
            local ok, shown = pcall(btn.IsShown, btn)
            if ok and shown == true then return true end
        end
    end
    return false
end

local function CacheGen()
    local BG = ns.BisModule
    local specKey = ""
    if BG and BG.DetectSpec then
        local ok, s = pcall(BG.DetectSpec)
        if ok and s ~= nil then specKey = tostring(s) end
    end
    local lv = 0
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" then lv = v end
    end
    return table.concat({
        A.Scope(),
        tostring(BG and BG.cls or ""),
        tostring(BG and BG.tspec or ""),
        tostring(BG and BG.spec or ""),
        tostring(BG and BG.wGen or 0),
        specKey,
        tostring(lv),
        tostring(A.On()),
    }, "|")
end

local function ResetCache()
    cache = {}
    queued = {}
    cacheGen = nil
end

local function IsBagOpen()
    local V, YB = YuiView()
    if V then
        if YB.bankOpen or YB.guildOpen then return true end
        if type(V.windows) == "table" then
            for _, w in pairs(V.windows) do
                if type(w) == "table" and type(w.root) == "table" and type(w.root.IsShown) == "function" then
                    local ok, shown = pcall(w.root.IsShown, w.root)
                    if ok and shown then return true end
                end
            end
        end
    end
    if NativeOpen() then return true end
    if BagnonInventoryOpen() then return true end
    local B = _G.Baganator
    local api = type(B) == "table" and B.API or nil
    if type(api) == "table" and type(api.GetAllFrames) == "function" then
        local ok, frames = pcall(api.GetAllFrames)
        if ok and type(frames) == "table" then
            for _, f in pairs(frames) do
                if type(f) == "table" and f.IsShown and f:IsShown() then return true end
            end
        end
    end
    for _, nm in ipairs({ "BaganatorPanel", "Baganator_BagsPanel", "ContainerFrameCombinedBags" }) do
        local f = _G[nm]
        if type(f) == "table" and f.IsShown and f:IsShown() then return true end
    end
    return false
end

local function BtnRefresh()
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return end
    local fn = B.API.RequestItemButtonsRefresh
    if type(fn) ~= "function" then return end
    local R = B.Constants and B.Constants.RefreshReason
    local reason = R and R.ItemWidgets
    pcall(fn, reason and { reason } or nil)
end

function A.Refresh()
    A.SyncScrollTags()
    ResetCache()
    ResetCoinCache()
    A.HookYui()
    A.HookNative()
    A.HookBagnon()
    local ok, open = pcall(IsBagOpen)
    if ok and open then
        NativeRefresh()
        BtnRefresh()
        YuiRefresh()
        if Pump then Pump() end
    end
end

function A.Revalidate(resetCoin, idMap)
    if resetCoin then pendingCoinReset = true end
    if type(idMap) == "table" then
        if type(pendingIds) ~= "table" then pendingIds = {} end
        for id in pairs(idMap) do
            local n = tonumber(id)
            if n then pendingIds[n] = true end
        end
    end
    if cooling then return end
    cooling = true
    local function runPass()
        cooling = false
        local doCoin = pendingCoinReset
        local ids = pendingIds
        pendingCoinReset = false
        pendingIds = nil
        local gen = CacheGen()
        if gen ~= cacheGen then ResetCache(); cacheGen = gen end
        if doCoin then ResetCoinCache() end
        if type(ids) == "table" then
            for key in pairs(cache) do
                local cid = tonumber(string.match(key, "item:(%d+)"))
                if cid and ids[cid] then queued[key] = true end
            end
        end
        A.HookYui()
        A.HookNative()
        A.HookBagnon()
        local ok, open = pcall(IsBagOpen)
        if ok and open then
            NativeRefresh()
            BtnRefresh()
            YuiRefresh()
            if next(queued) and Pump then Pump() end
        end
    end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(0.2, runPass)
    else
        runPass()
    end
end

function A.SetOn(v)
    DB().on = v and true or false
    A.Refresh()
end

function A.SetCoin(v)
    DB().coin = v and true or false
    ResetCoinCache()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

function A.SetScrollTag(v)
    DB().scrollTag = v and true or false
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
end

function A.SetYui(v)
    DB().yui = v and true or false
    A.HookYui()
    A.Refresh()
    if not A.YuiOn() then YuiRefresh(true) end
end

function A.SetScope(v)
    if v ~= "all" and v ~= "manual" then v = "spec" end
    DB().scope = v
    A.Refresh()
    return DB().scope
end

function A.CycleScope()
    local s = A.Scope()
    return A.SetScope((s == "spec" and "manual") or (s == "manual" and "all") or "spec")
end

function A.Decide(id, link)
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return nil end
    local scope = A.Scope()
    local clsArg = (scope == "manual") and BG.cls or nil
    if BG.CanEquip and not BG.CanEquip(id, clsArg) then return false end
    local rows = BG.ScoreVsBisAll(id, link, clsArg)
    if type(rows) ~= "table" or #rows == 0 then return false end
    local pick
    if scope == "all" then
        for i = 1, #rows do
            local r = rows[i]
            if type(r.pct) == "number" and not r.low and (not pick or r.pct > pick.pct) then pick = r end
        end
    else
        local want
        if scope == "manual" then
            want = BG.tspec
        else
            want = BG.DetectSpec and BG.DetectSpec() or nil
        end
        if want then
            for i = 1, #rows do
                if rows[i].key == want then pick = rows[i] break end
            end
        end
        if not pick then return false end
    end
    if not pick or pick.low or type(pick.pct) ~= "number" then return false end
    return pick.pct >= MinPct()
end

local function KeyOf(id, link)
    local rlink, ldone = ReadableLink(link)
    if not ldone then return nil end
    if rlink then return rlink end
    if IsSecretOrBlocked(id) then return nil end
    if type(id) == "number" then return "item:" .. tostring(id) end
    if type(id) == "string" then
        local n = tonumber(id)
        if n then return "item:" .. tostring(n) end
        if id ~= "" then return id end
    end
    return nil
end

local function Eval(key)
    local id = tonumber(string.match(key or "", "item:(%d+)"))
    if not id then return false end
    local link = key
    if type(key) == "string" and key:match("^item:%d+$") then link = nil end
    local inst = C_Item and C_Item.GetItemInfoInstant
    if type(inst) == "function" then
        local ok, _, _, _, _, _, clsID = pcall(inst, id)
        if ok and type(clsID) == "number" and clsID ~= 2 and clsID ~= 4 then return false end
    end
    local BG = ns.BisModule
    if not (BG and BG.ScoreVsBisAll) then return false end
    local prev = BG.scanBudget
    BG.scanBudget = 2
    local ok, res = pcall(A.Decide, id, link)
    BG.scanBudget = prev
    if not ok then return false end
    return res and true or false
end

Pump = function()
    if pumping then return end
    pumping = true
    local function step()
        local n = 0
        local changed = false
        for key in pairs(queued) do
            queued[key] = nil
            local oldV = cache[key]
            local ok, v = pcall(Eval, key)
            local newV = (ok and v) and true or false
            cache[key] = newV
            if oldV ~= newV then changed = true end
            n = n + 1
            if n >= 20 then break end
        end
        if next(queued) then
            if C_Timer and C_Timer.After then
                C_Timer.After(0, step)
            else
                step()
            end
        else
            pumping = false
            if changed then
                NativeRefresh()
                BtnRefresh()
                YuiRefresh()
            end
        end
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, step)
    else
        step()
    end
end

local COIN_TYPES = {
    { "gear", "装备" },
    { "consumable", "消耗品" },
    { "material", "材料" },
    { "other", "其他" },
}
local COIN_TYPE_VALID = {}
for i = 1, #COIN_TYPES do
    COIN_TYPE_VALID[COIN_TYPES[i][1]] = true
end
local COIN_TYPE_BY_CLASS = {
    [0] = "consumable",
    [2] = "gear",
    [3] = "material",
    [4] = "gear",
    [5] = "material",
    [6] = "consumable",
    [7] = "material",
    [8] = "material",
    [9] = "material",
    [16] = "consumable",
    [19] = "material",
}
A.COIN_TYPES = COIN_TYPES

local function CoinItemClass(id)
    local inst = _G.GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(inst) == "function" then
        local ok, _, _, _, _, _, cls = pcall(inst, id)
        if ok and type(cls) == "number" then return cls end
    end
    local gi = _G.GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(gi) == "function" then
        local ok, _, _, _, _, _, _, _, _, _, _, _, cls = pcall(gi, id)
        if ok and type(cls) == "number" then return cls end
    end
    return nil
end

function A.CoinTypeOf(id)
    id = tonumber(id)
    if not id then return "other" end
    local cls = CoinItemClass(id)
    if cls == nil then return "other" end
    return COIN_TYPE_BY_CLASS[cls] or "other"
end

function A.CoinTypeOn(key)
    if not COIN_TYPE_VALID[key] then return false end
    local t = DB().coinTypes
    return type(t) == "table" and t[key] == true
end

function A.CoinTypeCount()
    local t = DB().coinTypes
    if type(t) ~= "table" then return 0 end
    local n = 0
    for i = 1, #COIN_TYPES do
        if t[COIN_TYPES[i][1]] == true then n = n + 1 end
    end
    return n
end

function A.SetCoinType(key, on)
    if not COIN_TYPE_VALID[key] then return false end
    local a = DB()
    if type(a.coinTypes) ~= "table" then a.coinTypes = {} end
    local want = on and true or false
    local cur = a.coinTypes[key] == true
    if cur == want then return true end
    if want then a.coinTypes[key] = true else a.coinTypes[key] = nil end
    ResetCoinCache()
    A.Refresh()
    if YuiRefresh then YuiRefresh(true) end
    return true
end

function A.Want(id, link)
    if not A.On() then return false end
    local key = KeyOf(id, link)
    if not key then return false end
    local v = cache[key]
    if v ~= nil then return v end
    if not queued[key] then
        queued[key] = true
        if Pump then Pump() end
        v = cache[key]
        if v ~= nil then return v end
    end
    return false
end

local function Should(_, details)
    if not A.On() then return false end
    if type(details) ~= "table" or IsSecretOrBlocked(details) then return false end
    local link = ReadableLink(details.itemLink)
    if not link then return false end
    return A.Want(nil, link)
end

local COIN_STAMP_LUT = {
    [false] = { [false] = "00", [true] = "01" },
    [true] = { [false] = "10", [true] = "11" },
}
local function CoinCfgStamp()
    local TL = ns.TipLines
    local cfg = TL and type(TL.TipCfg) == "function" and TL.TipCfg() or nil
    local g = (cfg and cfg.global) and true or false
    local v = (cfg and cfg.vendorRec) and true or false
    return COIN_STAMP_LUT[g][v]
end

local function HookCoinPrices()
    if coinHooked then return end
    local api = type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
    if not api or type(api.OnPricesChanged) ~= "function" then return end
    coinHooked = true
    local ok = pcall(api.OnPricesChanged, function()
        ResetCoinCache()
        if A.CoinOn() then A.Revalidate() end
    end)
    if not ok then coinHooked = false end
end

function A.CoinWant(id, link)
    if not A.CoinOn() then return false end
    if not IsReadableNumber(id) then
        local rlink = ReadableLink(link)
        id = rlink and tonumber(string.match(rlink, "item:(%d+)")) or nil
    end
    if not IsReadableNumber(id) then return false end
    if A.ScrollTagEnabled(id) then return false end
    if not A.CoinTypeOn(A.CoinTypeOf(id)) then return false end
    local stamp = CoinCfgStamp()
    if stamp ~= coinCfgStamp then
        coinCfgStamp = stamp
        ResetCoinCache()
    end
    local v = coinCache[id]
    if v ~= nil then return v end
    local TL = ns.TipLines
    if not (TL and type(TL.VendorRec) == "function") then return false end
    local ok, res = pcall(TL.VendorRec, id, true)
    v = (ok and res == true) and true or false
    coinCache[id] = v
    HookCoinPrices()
    return v
end

local function YuiCombat()
    local Y = _G.YUI
    local api = type(Y) == "table" and Y.API and Y.API.Bags
    if type(api) == "table" and type(api.InCombat) == "function" then
        local ok, v = pcall(api.InCombat)
        if ok then return v == true end
    end
    return type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local yuiBadgeStripped = setmetatable({}, { __mode = "k" })
local yuiUpgHidden = setmetatable({}, { __mode = "k" })
local yuiBindView, yuiEquipView

local function YuiStrip(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|A:bags%-greenarrow:[^|]*|a", ""))
end

local function YuiSyncButton(V, button)
    if type(button) ~= "table" then return end
    local bd = type(V) == "table" and rawget(V, "buttonData") or nil
    local data = type(bd) == "table" and bd[button] or nil
    local badge = rawget(button, "badge")
    local upg = rawget(button, "upgradeBadge")
    local item = type(data) == "table" and data.item or nil
    local link
    local linkDone = true
    if type(item) == "table" and not IsSecretOrBlocked(item) then
        if IsSecretOrBlocked(item.empty) then
            linkDone = false
        elseif not item.empty then
            link, linkDone = ReadableLink(item.link)
        end
    end
    if not (A.On() and A.YuiOn()) then
        if type(data) == "table" then
            if yuiBadgeStripped[button] then
                yuiBadgeStripped[button] = nil
                if type(badge) == "table" and type(badge.SetText) == "function" then
                    local orig = data.badge
                    pcall(badge.SetText, badge, type(orig) == "string" and orig or "")
                end
            end
            if yuiUpgHidden[button] then
                yuiUpgHidden[button] = nil
                if type(upg) == "table" and type(upg.SetShown) == "function" then
                    local showUpg = data.alpha == 1 and not (type(item) == "table" and item.held) and data.showUpgrade == true
                    pcall(upg.SetShown, upg, showUpg)
                end
            end
        else
            yuiBadgeStripped[button] = nil
            yuiUpgHidden[button] = nil
        end
        if not linkDone then return end
        NativePaint(button, link, true)
        return
    end
    if type(badge) == "table" and type(badge.GetText) == "function" and type(badge.SetText) == "function" then
        local ok, txt = pcall(badge.GetText, badge)
        if ok and type(txt) == "string" and not IsSecretOrBlocked(txt) and txt:find("|A:bags%-greenarrow:") then
            pcall(badge.SetText, badge, YuiStrip(txt))
            yuiBadgeStripped[button] = true
        end
    end
    if type(upg) == "table" and type(upg.IsShown) == "function" and type(upg.Hide) == "function" then
        local oks, shown = pcall(upg.IsShown, upg)
        if oks and shown == true then
            pcall(upg.Hide, upg)
            yuiUpgHidden[button] = true
        end
    end
    if not linkDone then return end
    NativePaint(button, link, true)
end

function A.HookYui()
    local V = YuiView()
    if not V then return false end
    if yuiView == V then return true end
    if type(V.Bind) ~= "function" or type(V.RefreshEquipmentText) ~= "function" or type(hooksecurefunc) ~= "function" then return false end
    if yuiBindView ~= V then
        local ok = pcall(hooksecurefunc, V, "Bind", function(self, button)
            pcall(YuiSyncButton, self, button)
        end)
        if not ok then return false end
        yuiBindView = V
    end
    if yuiEquipView ~= V then
        local ok = pcall(hooksecurefunc, V, "RefreshEquipmentText", function(self, button)
            pcall(YuiSyncButton, self, button)
        end)
        if not ok then return false end
        yuiEquipView = V
    end
    yuiView = V
    return true
end

YuiRefresh = function(force)
    if not force and not A.YuiOn() and not A.CoinOn() and not A.ScrollTagOn() then return end
    if yuiRefreshing then return end
    if YuiCombat() then
        yuiRefreshPending = true
        return
    end
    yuiRefreshing = true
    pcall(NativeRefresh)
    local V = yuiView
    if type(V) == "table" and type(V.RefreshItemText) == "function" then
        pcall(V.RefreshItemText, V)
    end
    yuiRefreshing = false
end

local function CoinShould(_, details)
    if not A.CoinOn() then return false end
    if type(details) ~= "table" or IsSecretOrBlocked(details) then return false end
    local link = ReadableLink(details.itemLink)
    if not link then return false end
    return A.CoinWant(nil, link)
end

local function CoinInit(itemButton)
    local tex = itemButton:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\MoneyFrame\\UI-GoldIcon")
    tex:SetSize(16, 16)
    return tex
end

function A.Register()
    local B = _G.Baganator
    if type(B) ~= "table" or type(B.API) ~= "table" then return false end
    local fn = B.API.RegisterCornerWidget
    if type(fn) ~= "function" then return false end
    local any = false
    if not A.registered then
        local ok = pcall(fn, L["背包提升箭头"], "dfbis", Should, function(itemButton)
            local tex = itemButton:CreateTexture(nil, "OVERLAY")
            tex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp")
            tex:SetSize(16, 16)
            return tex
        end, { corner = "top_right", priority = 1 })
        if ok then A.registered = true; any = true end
    else
        any = true
    end
    if not A.coinRegistered then
        local ok = pcall(fn, L["推荐直接卖商人"], "dfcoin", CoinShould, CoinInit, { corner = "top_left", priority = 1 })
        if ok then A.coinRegistered = true; any = true end
    else
        any = true
    end
    return any
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("TRAIT_CONFIG_UPDATED")
ev:RegisterEvent("TRAIT_CONFIG_CREATED")
ev:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
ev:RegisterEvent("PLAYER_TALENT_UPDATE")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("CHARACTER_POINTS_CHANGED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event, arg1, success)
    if event == "ADDON_LOADED" then
        A.HookYui()
        A.HookNative()
        A.HookBagnon()
        A.Register()
        return
    end
    if event == "PLAYER_REGEN_ENABLED" then
        if yuiRefreshPending then
            yuiRefreshPending = false
            YuiRefresh(true)
        end
        if nativeWarmDeferred then
            nativeWarmDeferred = false
            NativeRefresh()
        end
        return
    end
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        if success ~= false and arg1 ~= nil then A.Revalidate(true, { [arg1] = true }) end
        return
    end
    if event ~= "BAG_UPDATE_DELAYED" and event ~= "PLAYER_EQUIPMENT_CHANGED" then
        local BG = ns.BisModule
        if BG and BG.InvalidateSpec then BG.InvalidateSpec() end
    end
    A.Revalidate()
end)
A.__evtFrame = ev

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    local hooked = A.HookYui()
    local native = A.HookNative()
    A.HookBagnon()
    if A.Register() or hooked or native then
        A.Refresh()
    elseif C_Timer and C_Timer.After then
        C_Timer.After(5, function()
            local again = A.HookYui()
            local againNative = A.HookNative()
            A.HookBagnon()
            if A.Register() or again or againNative then A.Refresh() end
        end)
    end
end)

local hooked = A.HookYui()
local native = A.HookNative()
A.HookBagnon()
if A.Register() or hooked or native then A.Revalidate() end

A.SyncScrollTags()

if ns.BagBus and type(ns.BagBus.OnChanged) == "function" then
    ns.BagBus.OnChanged("BagArrow.bag", function() A.Revalidate() end)
else
    pcall(ev.RegisterEvent, ev, "BAG_UPDATE_DELAYED")
end
if ns.BagBus and type(ns.BagBus.OnItemData) == "function" then
    ns.BagBus.OnItemData("BagArrow.itemdata", function(_, idMap)
        if type(idMap) == "table" then A.Revalidate(true, idMap) end
    end)
else
    pcall(ev.RegisterEvent, ev, "GET_ITEM_INFO_RECEIVED")
    pcall(ev.RegisterEvent, ev, "ITEM_DATA_LOAD_RESULT")
end

local diagEv = CreateFrame("Frame")
diagEv:RegisterEvent("ADDON_ACTION_FORBIDDEN")
diagEv:SetScript("OnEvent", function(_, _, addonName, funcName)
    if IsSecretOrBlocked(addonName) or addonName ~= "DungeonsForeverGear" then return end
    if IsSecretOrBlocked(funcName) then funcName = "<secret>" end
    local okDb, gdb = pcall(DB)
    if not okDb or type(gdb) ~= "table" then return end
    local log = type(rawget(gdb, "arrowForbiddenLog")) == "table" and rawget(gdb, "arrowForbiddenLog") or nil
    if not log then log = {}; gdb.arrowForbiddenLog = log end
    local key = tostring(funcName)
    local rec = log[key]
    if type(rec) ~= "table" then
        rec = { n = 0, first = (type(time) == "function" and time() or 0) }
        log[key] = rec
    end
    rec.n = (tonumber(rec.n) or 0) + 1
    rec.last = (type(time) == "function" and time() or 0)
    rec.combat = NativeInCombat() and true or false
    local cnt = 0
    for _ in pairs(log) do cnt = cnt + 1 end
    if cnt > 20 and rec.n == 1 then log[key] = nil end
    A.LastForbidden = { fn = key, combat = NativeInCombat() and true or false, n = rec.n }
end)
