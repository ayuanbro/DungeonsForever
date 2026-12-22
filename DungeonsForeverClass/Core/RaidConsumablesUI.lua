local ns = _G.DF_NS or {}

local Host = ns.ProfHost
if type(Host) ~= "table" then return end
local TT = ns.TierModule
if type(TT) ~= "table" then return end
local hui = ns.hui

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local C_GOLD, C_GREY, C_DIM, C_WHITE, C_TEXT = Host.C_GOLD, Host.C_GREY, Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local C_GREEN = Host.C_GREEN or C_GOLD
local FALLBACK = Host.FALLBACK_ICON
local L = ns.L
local format = string.format

local R = {}
ns.RaidConsumablesUI = R

local HDR_Y = 16
local BODY = 48
local GAP = 8
local PAD = 8
local INSET = 8
local RIGHT_PAD = 12

local LIST_W = 300
local TAB_H = 24
local TAB_GAP = 8
local ROW_H = 34
local LIST_ROW_H = 26

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

local function GetInfo(id)
    if not id then return nil end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local a, b, c, d, e, f, g, h, i, j = C_Item.GetItemInfo(id)
        return a, b, c, d, e, f, g, h, i, j
    end
    if type(GetItemInfo) == "function" then return GetItemInfo(id) end
    return nil
end

local function ItemName(id)
    if not id then return "?" end
    local n = GetInfo(id)
    if type(n) == "string" and n ~= "" then return n end
    local d = safeCall(DG.ItemName, id)
    if type(d) == "string" and d ~= "" and d ~= tostring(id) then return d end
    return format(L["物品 #%d"], id)
end

local function ItemIcon(id)
    if not id then return FALLBACK end
    local ic = safeCall(C_Item and C_Item.GetItemIconByID, id)
    if ic then return ic end
    local _, _, _, _, _, _, _, _, _, icon = GetInfo(id)
    return icon or FALLBACK
end

local function Owned(id)
    if not id then return 0 end
    local c = safeCall(C_Item and C_Item.GetItemCount, id, true, false)
    if not c then c = safeCall(GetItemCount, id, true, false) end
    return tonumber(c) or 0
end

local _papi
local function ProfAPI()
    if _papi then return _papi end
    if type(ns.EnsureProfAPI) == "function" then
        local ok, a = pcall(ns.EnsureProfAPI)
        if ok and type(a) == "table" then _papi = a end
    end
    return _papi
end
local function AHPrice(id)
    if not id then return nil end
    local papi = ProfAPI()
    if papi and type(papi.AHPriceOf) == "function" then
        local v = safeCall(papi.AHPriceOf, id)
        if type(v) == "number" and v > 0 then return v end
    end
    local a = _G.Auctionator
    local api = a and a.API
    if api then
        local v1 = api.v1
        if type(v1) == "table" and type(v1.GetAuctionPriceByItemID) == "function" then
            local v = safeCall(v1.GetAuctionPriceByItemID, "DungeonsForeverClass", id)
            if type(v) == "number" and v > 0 then return v end
        end
    end
    local ea = _G.EasyAuctionAPI
    if ea then
        local v = safeCall(ea.GetItemPrice, id)
        if type(v) == "number" and v > 0 then return v end
    end
    local _, _, _, _, _, _, _, _, _, _, sell = GetInfo(id)
    if type(sell) == "number" and sell > 0 then return sell end
    return nil
end

local function Money(c)
    c = math.floor((c or 0) + 0.5)
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local cc = c % 100
    if g > 0 then return format("|cffffd700%dg|r|cffc7c7cf%ds|r", g, s) end
    if s > 0 then return format("|cffc7c7cf%ds|r|cffeda55f%dc|r", s, cc) end
    return format("|cffeda55f%dc|r", cc)
end

local DB, QtyOf, SyncSpec
local function ShowItemTip(owner, e)
    if not owner or not e then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if e.id then
        GameTooltip:SetItemByID(e.id)
        if e.sub then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(e.sub, 0.7, 1, 0.7, true)
        end
    else
        GameTooltip:SetText(R.NameOf(e) or "?", 1, 1, 1)
        if e.sub then GameTooltip:AddLine(e.sub, 0.7, 1, 0.7, true) end
    end
    local d = DB()
    local q = QtyOf(d, e)
    if e.slot or e.cat == "protect" or e.cat == "rune" or e.cat == "bomb" or e.cat == "ammo" or e.page == "potion" then
        GameTooltip:AddLine(format(L["需要 ×%d"], q), 0.8, 0.8, 0.8)
    end
    GameTooltip:Show()
end

function DB()
    local cdb = ns.ClassDB and ns.ClassDB() or _G.DungeonsForeverClassDB or {}
    cdb.frc = cdb.frc or {}
    local d = cdb.frc
    d.cls = d.cls
    d.spec = d.spec
    d.hours = d.hours or 3
    d.wipes = d.wipes or 10
    d.wanted = d.wanted or {}
    d.buy = d.buy or {}
    d.qty = d.qty or {}
    d.tab = d.tab or "settings"
    d.buffs = d.buffs or { ai = false, fort = false, spirit = false }
    d.special = d.special or { huneng = true, zanza = true, rum = false, festival = false, chili = true }
    d.specState = d.specState or {}
    if not d.keyById and R.MigrateKeys then R.MigrateKeys(d) end
    if SyncSpec then SyncSpec(d) end
    return d
end

local RAID_BUFF_STAT = { ai = { "int", 31 }, fort = { "sta", 70 }, spirit = { "spirit", 40 } }
local function SpecialOff(d, e)
    local s = d.special or {}
    if e.grp and e.grp:find("魂能") then return s.huneng == false end
    if e.grp and e.grp:find("朗姆酒") then return s.rum == false end
    if e.grp and e.grp:find("赞扎") then return s.zanza == false end
    if e.page == "festival" then return s.festival == false end
    if e.id == 12217 then return s.chili == false end
    return false
end

local STAT_NAME = {
    str = L["力量"], agi = L["敏捷"], crit = L["暴击"], ap = L["攻强"],
    int = L["智力"], sp = L["法术伤害"], sta = L["耐力"], mp5 = L["法力回复"],
    heal = L["治疗强度"], spirit = L["精神"], armor = L["护甲"],
}
local STAT_LIST = { "str", "agi", "crit", "ap", "sta", "armor", "int", "sp", "heal", "mp5", "spirit" }

local ABBR = {
    str = "力", agi = "敏", crit = "爆", ap = "攻", int = "智", sp = "法",
    sta = "耐", mp5 = "回", heal = "治", spirit = "精", armor = "甲",
}
local ABBR_OVERRIDE = {
    [13510] = "血", [13512] = "法", [13511] = "蓝", [13513] = "抗",
    [274274] = "爆", [274273] = "命", [274275] = "闪", [274276] = "速",
    ["凶猛药剂"] = "力敏", [250328] = "敏智", [13447] = "智精",
    [9264] = "暗", [21546] = "圣", [250343] = "自",
    [17708] = "冰", [6373] = "火",
    [250329] = "血甲", [250335] = "血", [250334] = "血",
    [9088] = "抗",
    [12404] = "刃", [12643] = "钝", [18262] = "爆", [20749] = "法",
    ["巫师之油"] = "法", ["卓越法力之油"] = "回", ["次级法力之油"] = "回", ["神圣磨刀石"] = "圣",
    ["神圣巫师之油"] = "圣", [3829] = "冰", [3824] = "暗",
    [9421] = "石", [8008] = "回", [12217] = "火",
    [13444] = "蓝", [13446] = "血", [13442] = "怒",
    [13457] = "抗", [13458] = "抗", [13456] = "抗",
    [12662] = "蓝", [3387] = "保", [5634] = "保",
}
local STAT_ORDER_ABBR = { "str", "agi", "ap", "crit", "sp", "heal", "mp5", "int", "spirit", "sta", "armor" }
local function ItemAbbr(e)
    if e.abbr then return e.abbr end
    local ab = (e.id and not e.idShared and ABBR_OVERRIDE[e.id]) or ABBR_OVERRIDE[e.name]
    if ab then return ab end
    if e.gives then
        for _, k in ipairs(STAT_ORDER_ABBR) do
            if (e.gives[k] or 0) > 0 then return ABBR[k] or "?" end
        end
    end
    return "—"
end

local CLASSES = {
    [L["战士"]] = { order = { L["武器"], L["狂暴"], L["防护"] }, specs = {
        [L["武器"]] = { wanted = { "str", "crit", "ap" },
            picks = { 274274, 250351, 250328, 250329, 250341, 20452, 12460, 12643, 13442, 12217 } },
        [L["狂暴"]] = { wanted = { "str", "agi", "crit", "ap" },
            picks = { 274274, 250351, 250328, 250329, 250341, 20452, 8410, 12460, 12643, 13442, 12217 } },
        [L["防护"]] = { wanted = { "sta", "str", "crit", "armor" },
            picks = { 13510, 13452, 250329, 9088, 20452, 17048, 12451, 12460, 8410, "沼精之根", 250943, 9421 } } } },
    [L["圣骑士"]] = { order = { L["神圣"], L["防护"], L["惩戒"] }, specs = {
        [L["神圣"]] = { wanted = { "int", "crit", "sp", "heal", "mp5" },
            picks = { 13511, 13454, 20007, 249870, 20749, 13444 } },
        [L["防护"]] = { wanted = { "sta", "int", "crit", "armor" },
            picks = { 13510, 250329, 9088, 17048, 12451, 250943, 9421 } },
        [L["惩戒"]] = { wanted = { "str", "agi", "crit", "ap" },
            picks = { 274274, 250351, 250328, 250329, 250341, 20452, 8410, 12460, 12643, 13442, 12217 } } } },
    [L["猎人"]] = { order = { L["射击"], L["兽王"], L["生存"] }, specs = {
        [L["射击"]] = { wanted = { "agi", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12643, "特效狂暴药水", 18042 } },
        [L["兽王"]] = { wanted = { "agi", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12643, "特效狂暴药水", 18042 } },
        [L["生存"]] = { wanted = { "agi", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12643, "特效狂暴药水", 18042 } } } },
    [L["潜行者"]] = { order = { L["战斗"], L["刺杀"], L["敏锐"] }, specs = {
        [L["战斗"]] = { wanted = { "agi", "str", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12404, 13442, 12217 } },
        [L["刺杀"]] = { wanted = { "agi", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12404, 13442, 12217 } },
        [L["敏锐"]] = { wanted = { "agi", "crit", "ap" },
            picks = { 274274, 13452, 250328, 13927, 12460, 12404, 13442, 12217 } } } },
    [L["牧师"]] = { order = { L["神圣"], L["戒律"], L["暗影"] }, specs = {
        [L["神圣"]] = { wanted = { "int", "spirit", "heal", "mp5", "crit" },
            picks = { 13511, 13454, 20007, 249870, 20749, 250949 } },
        [L["戒律"]] = { wanted = { "int", "spirit", "heal", "mp5" },
            picks = { 13511, 13454, 20007, 249870, 20749, 250949 } },
        [L["暗影"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } } } },
    [L["萨满祭司"]] = { order = { L["元素"], L["增强"], L["恢复"] }, specs = {
        [L["元素"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } },
        [L["增强"]] = { wanted = { "str", "agi", "crit", "ap" },
            picks = { 274274, 250351, 250328, 250329, 250341, 20452, 8410, 12460, 12643, 13442, 12217 } },
        [L["恢复"]] = { wanted = { "int", "spirit", "heal", "mp5" },
            picks = { 13511, 13454, 20007, 249870, 20749, 250949 } } } },
    [L["法师"]] = { order = { L["火焰"], L["冰霜"], L["奥术"] }, specs = {
        [L["火焰"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "精确注入卷轴", 13444 } },
        [L["冰霜"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "精确注入卷轴", 13444 } },
        [L["奥术"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "精确注入卷轴", 13444 } } } },
    [L["术士"]] = { order = { L["痛苦"], L["恶魔"], L["毁灭"] }, specs = {
        [L["痛苦"]] = { wanted = { "sta", "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } },
        [L["恶魔"]] = { wanted = { "sta", "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } },
        [L["毁灭"]] = { wanted = { "sta", "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } } } },
    [L["德鲁伊"]] = { order = { L["平衡"], L["野性"], L["守护"], L["恢复"] }, specs = {
        [L["平衡"]] = { wanted = { "int", "crit", "sp", "mp5" },
            picks = { 13512, 13454, 20007, 13935, 20749, "特效法术轰击药水" } },
        [L["野性"]] = { wanted = { "str", "agi", "crit", "ap" },
            picks = { 274274, 250351, 250328, 250329, 250341, 13927, 12460, 20080, 12643, 13442, 12217 } },
        [L["守护"]] = { wanted = { "sta", "agi", "armor", "crit" },
            picks = { 13510, 13452, 250329, 20452, 12460, 12643, 13455 } },
        [L["恢复"]] = { wanted = { "int", "spirit", "heal", "mp5" },
            picks = { 13511, 13454, 20007, 249870, 20749, 250949 } } } },
}
local CLASS_ORDER = { L["战士"], L["圣骑士"], L["猎人"], L["潜行者"], L["牧师"], L["萨满祭司"], L["法师"], L["术士"], L["德鲁伊"] }
local CLASS_ICON_TOKEN = {
    [L["战士"]] = "Warrior", [L["圣骑士"]] = "Paladin", [L["猎人"]] = "Hunter",
    [L["潜行者"]] = "Rogue", [L["牧师"]] = "Priest", [L["萨满祭司"]] = "Shaman",
    [L["法师"]] = "Mage", [L["术士"]] = "Warlock", [L["德鲁伊"]] = "Druid",
}
local CLASS_ICON_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\ClassIcon_"
local CLASS_SHORT = { [L["萨满祭司"]] = L["萨满"] }
local function ClassDisplay(cls) return CLASS_SHORT[cls] or cls end
local SPEC_SPELL = {
    [L["武器"]] = 12294, [L["狂暴"]] = 23881, [L["防护"]] = 2565,
    [L["神圣"]] = 20473, [L["戒律"]] = 17, [L["惩戒"]] = 20165,
    [L["射击"]] = 19434, [L["兽王"]] = 19574, [L["生存"]] = 19306,
    [L["刺杀"]] = 1329, [L["战斗"]] = 13877, [L["敏锐"]] = 53,
    [L["暗影"]] = 15407, [L["元素"]] = 421, [L["增强"]] = 17364, [L["恢复"]] = 974,
    [L["火焰"]] = 133, [L["冰霜"]] = 116, [L["奥术"]] = 5143,
    [L["痛苦"]] = 982, [L["恶魔"]] = 883, [L["毁灭"]] = 17877,
    [L["平衡"]] = 5176, [L["野性"]] = 768, [L["守护"]] = 5487,
}
R.SPEC_KEY = {
    [12294] = "arms", [23881] = "fury", [2565] = "prot", [20473] = "holy", [17] = "disc", [20165] = "ret",
    [19434] = "mm", [19574] = "bm", [19306] = "surv", [1329] = "assa", [13877] = "combat", [53] = "sub",
    [15407] = "shadow", [421] = "ele", [17364] = "enh", [974] = "resto", [133] = "fire", [116] = "frost",
    [5143] = "arcane", [982] = "affli", [883] = "demo", [17877] = "destro",
    [5176] = "balance", [768] = "cat", [5487] = "bear",
}
function R.SpecDisplay(cls, spec)
    return ns.SpecName(string.lower(CLASS_ICON_TOKEN[cls] or ""), R.SPEC_KEY[SPEC_SPELL[spec]]) or spec
end
local function SpellTex(spid)
    if not spid then return nil end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, spid)
        if ok and t then return t end
    end
    if GetSpellTexture then local ok, t = pcall(GetSpellTexture, spid); if ok then return t end end
    return nil
end

local function E(cat, id, name, sub, extra)
    local e = { cat = cat, id = id, name = name, sub = sub }
    if extra then for k, v in pairs(extra) do e[k] = v end end
    if not e.page then e.page = cat end
    return e
end
local ITEMS = {}
local function add(e) ITEMS[#ITEMS + 1] = e end

add(E("flask", 13512, "超级能量合剂", "法术伤害 +150", { slot = "flask", page = "flask", gives = { sp = 150 } }))
add(E("flask", 13511, "精炼智慧合剂", "法力上限 +2000", { slot = "flask", page = "flask", gives = { mp5 = 20 } }))
add(E("flask", 13510, "泰坦合剂", "生命上限 +1200", { slot = "flask", page = "flask", gives = { sta = 1200 } }))
add(E("flask", 13513, "多重抗性合剂", "全抗性 +25", { slot = "flask", page = "flask", gives = { sta = 25 } }))
add(E("flask", 274274, "自然侵略合剂", "耐力 +30 · 暴击 +2%", { slot = "flask", page = "flask", gives = { sta = 30, crit = 2 } }))
add(E("flask", 274273, "自然精准合剂", "耐力 +30 · 命中 +2%", { slot = "flask", page = "flask", gives = { sta = 30 } }))
add(E("flask", 274275, "自然精确合剂", "耐力 +30 · 被躲招 -2%", { slot = "flask", page = "flask", gives = { sta = 30 } }))
add(E("flask", 274276, "自然迅捷合剂", "耐力 +30 · 急速 +2%", { slot = "flask", page = "flask", gives = { sta = 30 } }))

add(E("elixir", 13452, "猫鼬药剂", "敏捷 +25 · 暴击 +2%", { page = "crit", gives = { agi = 25, crit = 2 } }))
add(E("elixir", 250351, "灰熊药剂", "力量 +25 · 暴击 +2%", { page = "crit", gives = { str = 25, crit = 2 } }))
add(E("elixir", 250337, "夜枭药剂", "智力 +25 · 暴击 +2%", { page = "crit", gives = { int = 25, crit = 2 } }))
add(E("elixir", 13447, "先知药剂", "精神 +25 · 暴击 +2%", { page = "crit", gives = { spirit = 25, crit = 2 } }))
add(E("elixir", 250348, "巨鲸药剂", "精神 +25 · 暴击 +2%", { page = "crit", gives = { spirit = 25, crit = 2 } }))

add(E("elixir", 9206, "强效力量药剂", "力量 +25", { page = "str", gives = { str = 25 } }))
add(E("elixir", 13453, "凶猛药剂", "力量 +18 · 敏捷 +18", { page = "str", gives = { str = 18, agi = 18 } }))
add(E("elixir", 13453, "蛮力药剂", "力量 +18 · 耐力 +18", { page = "str", gives = { str = 18, sta = 18 } }))
add(E("elixir", 250349, "力量药剂", "力量 +10", { page = "str", gives = { str = 10 } }))

add(E("elixir", 250328, "狡诈药剂", "敏捷 +25 · 智力 +25", { page = "agi", gives = { agi = 25, int = 25 } }))
add(E("elixir", 9187, "强效敏捷药剂", "敏捷 +25", { page = "agi", gives = { agi = 25 } }))
add(E("elixir", 8949, "敏捷药剂", "敏捷 +15", { page = "agi", gives = { agi = 15 } }))

add(E("elixir", 9179, "强效聪颖药剂", "智力 +25", { page = "int", gives = { int = 25 } }))
add(E("elixir", 13447, "先知药剂", "智力 +18 · 精神 +18", { page = "int", gives = { int = 18, spirit = 18 } }))
add(E("elixir", 250354, "智力药剂", "智力 +10", { page = "int", gives = { int = 10 } }))

add(E("elixir", 250347, "强效精神药剂", "精神 +18", { page = "spirit", gives = { spirit = 18 } }))
add(E("elixir", 250346, "精神药剂", "精神 +10", { page = "spirit", gives = { spirit = 10 } }))

add(E("elixir", 250341, "强效魔血药剂", "5 秒回 20 法力", { page = "mp5", gives = { mp5 = 20 } }))
add(E("elixir", 20007, "魔血药剂", "5 秒回 12 法力", { page = "mp5", gives = { mp5 = 12 } }))

add(E("elixir", 250333, "强效牧师药剂", "治疗效果 +40", { page = "heal", gives = { heal = 40 } }))
add(E("elixir", 250332, "牧师药剂", "治疗效果 +30", { page = "heal", gives = { heal = 30 } }))

add(E("elixir", 13454, "强效奥法药剂", "全系法术伤害 +35", { page = "sp", gives = { sp = 35 } }))
add(E("elixir", 9264, "暗影之力药剂", "暗影伤害 +40", { page = "sp", gives = { sp = 40 } }))
add(E("elixir", 21546, "神圣能量药剂", "神圣伤害 +40", { page = "sp", gives = { sp = 40 } }))
add(E("elixir", 250343, "自然能量药剂", "自然伤害 +40", { page = "sp", gives = { sp = 40 } }))
add(E("elixir", 17708, "冰霜之力药剂", "冰霜伤害 +15", { page = "sp", gives = { sp = 15 } }))
add(E("elixir", 6373, "火力药剂", "火焰伤害 +10", { page = "sp", gives = { sp = 10 } }))

add(E("elixir", 12820, "冬泉火酒", "攻击强度 +35", { page = "ap", gives = { ap = 35 } }))
add(E("elixir", 246948, "提炼火酒", "攻击强度 +35", { page = "ap", gives = { ap = 35 } }))
add(E("elixir", 250329, "密集阵药剂", "生命上限 +400 · 护甲 +500 · 1小时", { page = "sta", pages = { "sta", "armor" }, fss = { "hp", "fa" }, gives = { sta = 400, armor = 500 } }))
add(E("elixir", 250335, "强效坚韧药剂", "生命上限 +400 · 1小时", { page = "sta", fss = { "hp" }, gives = { sta = 400 } }))
add(E("elixir", 250334, "坚韧药剂", "生命上限 +200 · 1小时", { page = "sta", fss = { "hp" }, gives = { sta = 200 } }))
add(E("elixir", 13445, "强效防御药剂", "护甲 +450 · 1小时", { page = "armor", fss = { "fa" }, gives = { armor = 450 } }))
add(E("elixir", 9088, "阿尔萨斯的礼物", "暗影抗性 +10 · 攻击者染病", { page = "sta", gives = {} }))

add(E("scroll", 10310, "力量卷轴 IV", "力量 +17", { page = "scroll", gives = { str = 17 } }))
add(E("scroll", 10309, "敏捷卷轴 IV", "敏捷 +17", { page = "scroll", gives = { agi = 17 } }))
add(E("scroll", 10307, "耐力卷轴 IV", "耐力 +16", { page = "scroll", gives = { sta = 16 } }))
add(E("scroll", 10308, "智力卷轴 IV", "智力 +16", { page = "scroll", gives = { int = 16 } }))
add(E("scroll", 10306, "精神卷轴 IV", "精神 +15", { page = "scroll", gives = { spirit = 15 } }))
add(E("scroll", 10305, "保护卷轴 IV", "护甲 +240", { page = "scroll", gives = { armor = 240 } }))

add(E("special", 12451, "魂能之力", "力量 +30 · 不占药剂位", { grp = "魂能之力 · 魂能之击 · 沼精之根（不占药剂位，可全吃）", gives = { str = 30 } }))
add(E("special", 12460, "魂能之击", "攻击强度 +40 · 不占药剂位", { grp = "魂能之力 · 魂能之击 · 沼精之根（不占药剂位，可全吃）", gives = { ap = 40 } }))
add(E("special", 11951, "沼精之根", "攻击伤害 +1 · 不占药剂位", { grp = "魂能之力 · 魂能之击 · 沼精之根（不占药剂位，可全吃）" }))
add(E("special", 12217, "龙息红椒", "击中时喷火 · 和食物同吃", { grp = "龙息红椒（单独，和食物同吃）" }))
add(E("special", 21151, "黑标美味朗姆酒", "耐力 +15 · 和食物同吃", { grp = "朗姆酒（只能一种，和食物同吃）", slot = "rum", gives = { sta = 15 } }))
add(E("special", 21114, "黑暗美味朗姆酒", "耐力 +10 · 和食物同吃", { grp = "朗姆酒（只能一种，和食物同吃）", slot = "rum", gives = { sta = 10 } }))
add(E("special", 17048, "奇特的朗姆酒", "耐力 +10 · 和食物同吃", { grp = "朗姆酒（只能一种，和食物同吃）", slot = "rum", gives = { sta = 10 } }))
add(E("special", 18269, "戈多克绿酒", "耐力 +10 · 和食物同吃", { grp = "朗姆酒（只能一种，和食物同吃）", slot = "rum", gives = { sta = 10 } }))
add(E("special", 18284, "克雷格的烈酒", "精神 +25 · 智力 -5 · 和食物同吃", { grp = "朗姆酒（只能一种，和食物同吃）", slot = "rum", gives = { spirit = 25 } }))
add(E("special", 20079, "赞扎之魂", "精神 +50 · 耐力 +50 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { spirit = 50, sta = 50 } }))
add(E("special", 8410, "土狼兴奋剂", "力量 +25 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { str = 25 } }))
add(E("special", 20080, "厚甲蝎药粉", "敏捷 +25 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { agi = 25 } }))
add(E("special", 20081, "肺片鸡尾酒", "耐力 +25 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { sta = 25 } }))
add(E("special", 8423, "脑皮层混合饮料", "智力 +25 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { int = 25 } }))
add(E("special", 20083, "砂囊口香糖", "精神 +25 · 六选一", { grp = "赞扎和诅咒之地（六选一）", slot = "zanza", gives = { spirit = 25 } }))

add(E("festival", 20074, "黑色欲望", "命中 +2% · 和食物同吃", { slot = "festival" }))
add(E("festival", nil, "火烤甜面包", "命中 +2% · 和食物同吃", { slot = "festival" }))

add(E("food", 13934, "大鱼片", "攻击强度 +40", { slot = "food", page = "food", gives = { ap = 40 } }))
add(E("food", 13927, "迅击肉排", "敏捷 +20", { slot = "food", page = "food", gives = { agi = 20 } }))
add(E("food", 250069, "黑椒侧腹肉", "敏捷 +20", { slot = "food", page = "food", gives = { agi = 20 } }))
add(E("food", 20452, "沙漠肉丸子", "力量 +20", { slot = "food", page = "food", gives = { str = 20 } }))
add(E("food", 250071, "冒热气的雄鹿排", "力量 +20", { slot = "food", page = "food", gives = { str = 20 } }))
add(E("food", 250070, "熊肉普切塔", "力量 +20", { slot = "food", page = "food", gives = { str = 20 } }))
add(E("food", 13935, "烤鲑鱼", "法术伤害 +28", { slot = "food", page = "food", gives = { sp = 28 } }))
add(E("food", 13933, "炖龙虾", "法术伤害 +28", { slot = "food", page = "food", gives = { sp = 28 } }))
add(E("food", 18240, "烤鱿鱼", "暴击 +1%", { slot = "food", page = "food", gives = { crit = 1 } }))
add(E("food", 250066, "翱翔的潘普洛纳", "智力 +20", { slot = "food", page = "food", gives = { int = 20 } }))
add(E("food", 250067, "蝙蝠肉碎", "智力 +20", { slot = "food", page = "food", gives = { int = 20 } }))
add(E("food", 250079, "史前手撕迅猛龙肉", "智力 +20", { slot = "food", page = "food", gives = { int = 20 } }))
add(E("food", 249870, "先知茶", "治疗效果 +44", { slot = "food", page = "food", gives = { heal = 44 } }))
add(E("food", 249876, "邪恶冰沙", "精神 +20", { slot = "food", page = "food", gives = { spirit = 20 } }))
add(E("food", 21023, "迪尔格的超美味奇美拉肉片", "耐力 +25", { slot = "food", page = "food", gives = { sta = 25 } }))
add(E("food", 250081, "蛤蜊扁面条", "耐力 +20", { slot = "food", page = "food", gives = { sta = 20 } }))
add(E("food", 250068, "美味海龟肉汤", "耐力 +20", { slot = "food", page = "food", gives = { sta = 20 } }))

add(E("weapon", 12404, "致密磨刀石", "武器伤害 +8（利刃）", { slot = "weapon", page = "weapon" }))
add(E("weapon", 12643, "致密平衡石", "武器伤害 +8（钝器）", { slot = "weapon", page = "weapon" }))
add(E("weapon", 20749, "卓越巫师油", "法术伤害 +36", { slot = "weapon", page = "weapon", gives = { sp = 36 } }))
add(E("weapon", 18262, "元素磨刀石", "暴击 +2%", { slot = "weapon", page = "weapon", gives = { crit = 2 } }))
add(E("weapon", 3829, "冰霜之油", "击中几率寒冰箭", { slot = "weapon", page = "weapon" }))
add(E("weapon", 3824, "暗影之油", "击中几率暗影箭", { slot = "weapon", page = "weapon" }))

add(E("potion", 13444, "特效法力药水", "法力 1350-2250 · 共用2分", { page = "potion" }))
add(E("potion", 13446, "特效治疗药水", "生命 1050-1750 · 共用2分", { page = "potion" }))
add(E("potion", 250945, "特效活力药水", "生命法力 1440-1760 · 共用2分", { page = "potion" }))
add(E("potion", 13442, "强效怒气药水", "怒气 45-75 · 力量 +60 · 共用2分", { page = "potion" }))
add(E("potion", 13455, "强效石盾药水", "护甲 +2000 · 共用2分", { page = "potion" }))
add(E("protect", 13457, "强效火焰防护药水", "吸收 1950-3250 火焰 · 共用2分", { page = "protect" }))
add(E("potion", 282011, "修复的治疗药水", "生命 +30% · 共用2分", { page = "potion" }))
add(E("potion", 282013, "修复的法力药水", "法力 +20% · 共用2分", { page = "potion" }))
add(E("potion", 14894, "百合根", "生命 700-900 · 法力 900-1500 · 共用2分", { page = "potion" }))
add(E("potion", 250943, "特效狂乱药水", "攻击强度 +80 · 30秒 · 共用药水2分", { page = "potion" }))
add(E("potion", 250937, "特效法术爆破药水", "法术伤害 +47 · 30秒 · 共用药水2分", { page = "potion" }))
add(E("potion", 250949, "特效修补药水", "治疗效果 +88 · 30秒 · 共用药水2分", { page = "potion" }))
add(E("potion", 9224, "屠魔药水", "对恶魔攻强 +180 · 共用药水2分", { page = "potion" }))
add(E("potion", 250955, "屠兽药水", "对野兽攻强 +180 · 共用药水2分", { page = "potion" }))
add(E("potion", 250954, "元素清除药水", "对元素法伤 +105 · 共用药水2分", { page = "potion" }))

add(E("rune", 9421, "特效治疗石", "生命 +1440（仅提示，与符文共CD）", { page = "rune", ref = true }))
add(E("rune", 12662, "恶魔符文", "法力 900-1500 · 扣血 600-1000", { page = "rune" }))
add(E("rune", 20520, "黑暗符文", "法力 900-1500 · 扣血 600-1000", { page = "rune" }))
add(E("rune", 8008, "法力红宝石", "法力 1000-1200（仅提示，与符文共CD）", { page = "rune", ref = true }))
add(E("rune", 7676, "蓟叶茶", "能量 +100", { page = "rune" }))
add(E("rune", 11951, "鞭根块茎", "生命 700-900", { page = "rune" }))
add(E("rune", 11952, "夜龙之息", "生命法力 394-456", { page = "rune" }))

add(E("protect", 13458, "强效自然防护药水", "吸收 1950-3250 自然", { page = "protect" }))
add(E("protect", 13456, "强效冰霜防护药水", "吸收 1950-3250 冰霜", { page = "protect" }))
add(E("protect", 13459, "强效暗影防护药水", "吸收 1950-3250 暗影", { page = "protect" }))
add(E("protect", 13461, "强效奥术防护药水", "吸收 1950-3250 奥术", { page = "protect" }))
add(E("protect", 13460, "强效神圣防护药水", "吸收 1950-3250 神圣", { page = "protect" }))
add(E("protect", 3387, "有限无敌药水", "6 秒免疫物理", { page = "protect" }))
add(E("protect", 5634, "自由行动药水", "免疫移动限制/定身", { page = "protect" }))
add(E("protect", 20008, "活力行动药水", "解除并免疫移动限制", { page = "protect" }))
add(E("protect", 13506, "石化合剂", "变石头免疫伤害 · 保命", { page = "protect" }))
add(E("protect", 9030, "复原药水", "每 5 秒解一次诅咒/疾病/中毒", { page = "protect" }))
add(E("protect", 19440, "强效抗毒药剂", "解毒", { page = "protect" }))
add(E("protect", 2633, "丛林药剂", "解毒 + 疾病", { page = "protect" }))
add(E("protect", 2459, "迅捷药水", "短时间加速", { page = "protect" }))
add(E("protect", 14530, "厚符文布绷带", "战斗间隙回血", { page = "protect" }))
add(E("protect", 8529, "诺格弗格药剂", "随机效果（缓落）", { page = "protect" }))
add(E("protect", 13180, "斯坦索姆圣水", "对亡灵伤害", { page = "protect" }))

add(E("bomb", 18641, "致密炸药", "爆炸伤害", { page = "bomb" }))
add(E("bomb", 15993, "瑟银手榴弹", "眩晕 3 秒", { page = "bomb" }))
add(E("bomb", 10646, "地精工兵炸药", "火焰 450-750 · 自伤", { page = "bomb" }))
add(E("bomb", 16040, "奥术炸弹", "吸蓝 + 沉默", { page = "bomb" }))
add(E("bomb", 16005, "黑铁炸弹", "范围火焰", { page = "bomb" }))
add(E("ammo", 18042, "瑟银箭头", "+17.5 远程伤害/秒（箭）", { page = "ammo" }))
add(E("ammo", 15997, "瑟银弹", "+17.5 远程伤害/秒（子弹）", { page = "ammo" }))

local ITEM_BY = {}
R.ITEMS = ITEMS
R.OLD_KEY = {}
do
    local seen, oldSeen, names = {}, {}, {}
    for _, e in ipairs(ITEMS) do
        local k = e.name
        if oldSeen[k] then k = e.name .. "#" .. tostring(e.page or e.cat or "?") end
        while oldSeen[k] do k = k .. "_" end
        oldSeen[k] = true
        local nk = e.id or e.name
        if seen[nk] then nk = tostring(nk) .. "#" .. tostring(e.page or e.cat or "?") end
        while seen[nk] do nk = nk .. "_" end
        seen[nk] = true
        e.key = nk
        R.OLD_KEY[k] = nk
        if e.id then
            names[e.id] = names[e.id] or {}
            names[e.id][e.name] = true
        end
    end
    for _, e in ipairs(ITEMS) do
        local c = 0
        for _ in pairs(names[e.id or 0] or {}) do c = c + 1 end
        if c > 1 then e.idShared = true end
    end
end

function R.MigrateKeys(d)
    local function conv(t)
        if type(t) ~= "table" then return t end
        local out = {}
        for k, v in pairs(t) do out[R.OLD_KEY[k] or k] = v end
        return out
    end
    d.buy, d.qty, d.picks = conv(d.buy), conv(d.qty), conv(d.picks)
    for _, st in pairs(d.specState or {}) do
        if type(st) == "table" then st.buy, st.qty, st.picks = conv(st.buy), conv(st.qty), conv(st.picks) end
    end
    d.keyById = true
end

function R.NameOf(e)
    if e.id and not e.idShared then
        local n = GetInfo(e.id)
        if type(n) ~= "string" or n == "" then n = safeCall(C_Item and C_Item.GetItemNameByID, e.id) end
        if type(n) == "string" and n ~= "" then return n end
        safeCall(C_Item and C_Item.RequestLoadItemDataByID, e.id)
        R.namesPending = true
    end
    return e.name
end
if CreateFrame then
    R.nameEvents = CreateFrame("Frame")
    R.nameEvents:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    R.nameEvents:SetScript("OnEvent", function()
        if not R.namesPending or R.nameRedraw then return end
        R.nameRedraw = true
        C_Timer.After(0.3, function()
            R.nameRedraw, R.namesPending = nil, nil
            R.Render()
        end)
    end)
end

local EFFECT_SLOT = {
    sta = "hp", arm = "armor", armor = "armor", str = "str", agi = "agi",
    int = "int", spirit = "spirit", mp5 = "mp5",
}
local NO_FLAVOR = { flask = true, rum = true, zanza = true, festival = true, food = true, weapon = true }
local SKIPPED_SLOTS = { hp = true, armor = true }
local EFFECT_SLOT_INV = {}
for k, v in pairs(EFFECT_SLOT) do EFFECT_SLOT_INV[v] = k end
do
    for _, e in ipairs(ITEMS) do
        if not e.fss and e.gives then
            local list = {}
            local hasGives = next(e.gives) ~= nil
            local isElixir = (e.cat == "elixir" or e.cat == "scroll" or (e.cat == "special" and hasGives))
            if isElixir and not NO_FLAVOR[e.slot] then
                for _, sk in ipairs({ "str", "agi", "int", "spirit", "mp5", "sta", "armor" }) do
                    local k2 = EFFECT_SLOT_INV[sk]
                    if (e.gives[k2] or 0) > 0 then list[#list + 1] = sk end
                end
            end
            if #list > 0 then e.fss = list end
        end
    end
end
local function pickedSlot(e, wanted)
    if not e.fss or not wanted then return nil end
    for _, k in ipairs(wanted) do
        local s = EFFECT_SLOT[k]
        if s then
            for _, t in ipairs(e.fss) do
                if t == s and (e.gives and (e.gives[k] or 0) > 0) then return s end
            end
        end
    end
    return nil
end
local function shareFlavor(a, b)
    if NO_FLAVOR[a.slot] or NO_FLAVOR[b.slot] then return false end
    if not a.gives or not b.gives then return false end
    local sa = a.fss or (a.fa and { a.fa })
    local sb = b.fss or (b.fa and { b.fa })
    if not sa or not sb then return false end
    for _, x in ipairs(sa) do
        for _, y in ipairs(sb) do
            if x == y then return true end
        end
    end
    return false
end
local function familyOf(e)
    local hasGives = e.gives and next(e.gives) ~= nil
    if e.cat == "elixir" or e.cat == "scroll" or (e.cat == "special" and hasGives) then return "elixir" end
    return e.cat or "misc"
end
local function Forbids(a) return a.fss or (a.fa and { a.fa }) or nil end
local function blockedBy(x, others)
    if not others then return false end
    for _, s in ipairs(others) do
        if x.fss then
            for _, t in ipairs(x.fss) do if t == s then return true end end
        elseif x.fa and x.fa == s then
            return true
        end
    end
    return false
end
local function Conflicts(a, b)
    if a == b then return false end
    if a.slot and b.slot and a.slot == b.slot then return true end
    if a.cat == "protect" and b.cat == "protect" then return false end
    if a.cat == "rune" and b.cat == "rune" then return false end
    if a.cat == "bomb" and b.cat == "bomb" then return false end
    if a.cat == "ammo" and b.cat == "ammo" then return false end
    local isElixirA, isElixirB = familyOf(a) == "elixir", familyOf(b) == "elixir"
    if isElixirA and isElixirB then
        if blockedBy(a, Forbids(b)) then return true end
        if blockedBy(b, Forbids(a)) then return true end
        if shareFlavor(a, b) then return true end
    end
    return false
end

local function BuyList(d)
    local out = {}
    for _, e in ipairs(ITEMS) do
        if d.buy[e.key] and not e.ref then out[#out + 1] = e end
    end
    return out
end
local function ConflictWith(d, e)
    for _, b in ipairs(BuyList(d)) do
        if b ~= e and Conflicts(e, b) then return b end
    end
    return nil
end

local function DefQty(d, e)
    local wipes = d.wipes or 10
    if e.cat == "flask" or e.page == "flask" then return 1 end
    if e.cat == "food" or e.slot == "food" then return wipes + 1 end
    if e.slot == "weapon" or e.cat == "weapon" or e.page == "weapon" then return wipes + 1 end
    if e.slot == "combatpot" or e.cat == "combatpot" then return wipes + 1 end
    if e.cat == "elixir" or e.cat == "scroll" or e.cat == "special" then return wipes + 1 end
    if e.cat == "potion" or e.page == "potion" then return (wipes + 1) end
    if e.cat == "protect" or e.cat == "rune" or e.cat == "bomb" or e.cat == "ammo" then
        if e.cat == "bomb" then return math.max(3, math.ceil((wipes + 1) / 3)) end
        return 2
    end
    return wipes + 1
end
function QtyOf(d, e)
    local q = d.qty[e.key]
    if q ~= nil then return q end
    return DefQty(d, e)
end
R.QtyOf = QtyOf
local function BuyNeeds(d, list)
    local order, byId = {}, {}
    for _, e in ipairs(list or {}) do
        if e.id then
            local q = QtyOf(d, e)
            if q > 0 then
                local it = byId[e.id]
                if it then
                    it.need = it.need + q
                else
                    it = { name = ItemName(e.id), id = e.id, need = q, price = e.price or AHPrice(e.id) }
                    byId[e.id] = it
                    order[#order + 1] = it
                end
            end
        end
    end
    local out = {}
    for _, it in ipairs(order) do
        it.need = it.need - Owned(it.id)
        if it.need > 0 then out[#out + 1] = it end
    end
    return out
end
R.BuyNeeds = BuyNeeds
local function TotalCost(d)
    local t = 0
    for _, e in ipairs(BuyList(d)) do
        local p = e.price or AHPrice(e.id)
        if p then t = t + p * QtyOf(d, e) end
    end
    return t
end

local NODE_LIMIT = 200000
local EPS = 1e-6

local function BuildPlan(d)
    local wanted = {}
    for _, k in ipairs(STAT_LIST) do if d.wanted[k] then wanted[#wanted + 1] = k end end
    local W = #wanted

    local base = {}
    do
        local RB = { ai = { "int", 31 }, fort = { "sta", 70 }, spirit = { "spirit", 40 } }
        for i = 1, W do
            base[i] = 0
            for _, r in ipairs({ "ai", "fort", "spirit" }) do
                if RB[r][1] == wanted[i] and d.buffs and d.buffs[r] then base[i] = RB[r][2] end
            end
        end
    end
    local function Eff(e, i) local vv = (e.gives[wanted[i]] or 0) - base[i]; if vv < 0 then vv = 0 end; return vv end

    local plan = { chosen = {} }
    local cands = {}
    local forced = {}
    local slotBest = {}
    local slotScore = {}
    local potionBest, potionScore = nil, -1
    local function trySlot(sk, e, hasGives, W)
        local score = 0
        local statKey = EFFECT_SLOT_INV[sk]
        if statKey and e.gives then
            for i = 1, W do
                if wanted[i] == statKey then score = score + Eff(e, i) end
            end
        elseif hasGives and W > 0 then
            for i = 1, W do score = score + Eff(e, i) end
        end
        local cur = slotBest[sk]
        local better = (cur == nil) or (score > (slotScore[sk] or 0))
        if score == (slotScore[sk] or 0) and cur then
            local pe, pc = e.price or AHPrice(e.id) or 0, cur.price or AHPrice(cur.id) or 0
            better = pe < pc
        end
        if better then slotBest[sk] = e; slotScore[sk] = score end
    end
    d.picks = d.picks or {}
    for _, e in ipairs(BuyList(d)) do
        local hasGives = e.gives and next(e.gives) ~= nil
        local isAttrPotion = (e.cat == "elixir" or e.cat == "scroll" or (e.cat == "special" and hasGives))
        local effSum = 0
        if hasGives and W > 0 then for i = 1, W do effSum = effSum + Eff(e, i) end end
        local slotKey = e.slot
        if isAttrPotion and W > 0 and effSum > 0 then
            local sk = pickedSlot(e, wanted)
            if sk and SKIPPED_SLOTS[sk] == nil then slotKey = sk end
        end
        if SpecialOff(d, e) then
        elseif d.picks[e.key] then
            local keep = true
            if isAttrPotion and hasGives then keep = effSum > 0 end
            if keep then
                if slotKey then
                    trySlot(slotKey, e, hasGives, W)
                else
                    plan.chosen[e.key] = true
                    forced[#forced + 1] = e
                end
            end
        elseif isAttrPotion and not slotKey then
            if effSum > 0 then cands[#cands + 1] = e end
        elseif slotKey then
            trySlot(slotKey, e, hasGives, W)
        elseif e.cat == "potion" then
            plan.chosen[e.key] = true
        else
            plan.chosen[e.key] = true
        end
    end
    for _, e in pairs(slotBest) do plan.chosen[e.key] = true end
    if #forced > 0 then
        local kept = {}
        for _, e in ipairs(cands) do
            local clash = false
            for _, f in ipairs(forced) do if Conflicts(e, f) then clash = true break end end
            if not clash then kept[#kept + 1] = e end
        end
        cands = kept
    end
    if W == 0 or #cands == 0 then return plan end

    local v = {}
    for _, e in ipairs(cands) do
        local t = {}
        for i = 1, W do t[i] = Eff(e, i) end
        v[e.key] = t
    end
    local maxv = {}
    local function famOf(e) return e.slot or familyOf(e) end
    local maxv = {}
    for i = 1, W do
        local famBest = {}
        for _, e in ipairs(cands) do
            local fam = famOf(e)
            local val = v[e.key][i]
            if val > (famBest[fam] or 0) then famBest[fam] = val end
        end
        local m = 0
        for _, fv in pairs(famBest) do m = m + fv end
        maxv[i] = m
    end
    local n = #cands
    local conflict = {}
    for i = 1, n do
        conflict[i] = {}
        for j = 1, n do
            if i ~= j and Conflicts(cands[i], cands[j]) then conflict[i][j] = true end
        end
    end
    local function costOf(e) local p = e.price or AHPrice(e.id) or 0; return p end

    local chosen = {}
    local cn = 0
    local cur = {}
    for i = 1, W do cur[i] = 0 end
    for _, f in ipairs(forced) do
        if f.gives then for i = 1, W do cur[i] = cur[i] + Eff(f, i) end end
    end
    local nodes = 0
    local best = nil

    local function score()
        local maxed, cover = 0, 0
        for i = 1, W do
            local m = maxv[i]
            if m > 0 then
                local c = cur[i]; if c > m then c = m end
                if c >= m - EPS then maxed = maxed + 1 end
                cover = cover + c / m
            end
        end
        return maxed, cover
    end

    local function search(idx, cost)
        nodes = nodes + 1
        if nodes > NODE_LIMIT then return end
        if idx > n then
            local maxed, cover = score()
            local better = not best or maxed > best.maxed
                or (maxed == best.maxed and (cover > best.cover + EPS
                    or (math.abs(cover - best.cover) <= EPS and cost < best.cost)))
            if better then
                local set = {}
                for k = 1, cn do set[k] = chosen[k] end
                best = { maxed = maxed, cover = cover, cost = cost, set = set }
            end
            return
        end
        local ok = true
        for k = 1, cn do if conflict[idx][chosen[k]] then ok = false break end end
        if ok then
            for i = 1, W do cur[i] = cur[i] + v[cands[idx].key][i] end
            cn = cn + 1; chosen[cn] = idx
            search(idx + 1, cost + costOf(cands[idx]))
            chosen[cn] = nil; cn = cn - 1
            for i = 1, W do cur[i] = cur[i] - v[cands[idx].key][i] end
        end
        search(idx + 1, cost)
    end
    table.sort(cands, function(a, b) return costOf(a) < costOf(b) end)
    v = {}; conflict = {}
    for _, e in ipairs(cands) do
        local t = {}
        for i = 1, W do t[i] = Eff(e, i) end
        v[e.key] = t
    end
    for i = 1, n do
        if not conflict[i] then conflict[i] = {} end
        for j = 1, n do
            if i ~= j and Conflicts(cands[i], cands[j]) then conflict[i][j] = true end
        end
    end
    search(1, 0)
    if best then
        for _, idx in ipairs(best.set) do plan.chosen[cands[idx].key] = true end
    end
    for _, e in ipairs(ITEMS) do
        if plan.chosen[e.key] then
            for _, other in ipairs(ITEMS) do
                if other ~= e and plan.chosen[other.key] and Conflicts(e, other) then
                    plan.chosen[other.key] = nil
                end
            end
        end
    end
    return plan
end
R.BuildPlan = BuildPlan

local function PlanList(d)
    local plan = BuildPlan(d)
    local out = {}
    for _, e in ipairs(ITEMS) do
        if plan.chosen[e.key] then out[#out + 1] = e end
    end
    return out
end
R.PlanList = PlanList

local function ClassID(cls)
    local tok = CLASS_ICON_TOKEN[cls]
    return tok and string.upper(tok)
end
local function SpecKey(cls, spec) return tostring(ClassID(cls)) .. "|" .. tostring(SPEC_SPELL[spec]) end

local function ClassFromText(s)
    if type(s) ~= "string" then return nil end
    if ClassID(s) then return s end
    if ClassID(L[s]) then return L[s] end
    for cls, tok in pairs(CLASS_ICON_TOKEN) do if tok == s then return cls end end
end
local function SpecFromText(s)
    if type(s) ~= "string" then return nil end
    return SPEC_SPELL[s] and s or SPEC_SPELL[L[s]] and L[s] or nil
end

local synced
function SyncSpec(d)
    if synced == d then return end
    synced = d
    local moved = {}
    for key, st in pairs(d.specState) do
        local c, s = string.match(tostring(key), "^(.-)|(.+)$")
        c, s = ClassFromText(c), SpecFromText(s)
        if c and s then moved[key] = { SpecKey(c, s), st } end
    end
    for key, e in pairs(moved) do
        d.specState[key] = nil
        d.specState[e[1]] = d.specState[e[1]] or e[2]
    end
    local cls
    if d.clsID then
        for c in pairs(CLASS_ICON_TOKEN) do if ClassID(c) == d.clsID then cls = c end end
    else
        cls = ClassFromText(d.cls)
    end
    local C = cls and CLASSES[cls]
    if not C then
        d.cls, d.spec, d.clsID, d.specID = nil, nil, nil, nil
        return
    end
    local id, spec = d.specID or SPEC_SPELL[SpecFromText(d.spec) or ""], C.order[1]
    for _, s in ipairs(C.order) do if SPEC_SPELL[s] == id then spec = s end end
    d.cls, d.spec, d.clsID, d.specID = cls, spec, ClassID(cls), SPEC_SPELL[spec]
end
local ApplySpec

local function DefaultSpecConfig(sp)
    local cfg = { wanted = {}, buy = {}, picks = {} }
    for _, k in ipairs(sp.wanted) do cfg.wanted[k] = true end
    for _, nm in ipairs(sp.picks or {}) do
        for _, e in ipairs(ITEMS) do
            if e.id == nm or e.name == nm then cfg.buy[e.key] = true; cfg.picks[e.key] = true end
        end
    end
    for _, e in ipairs(ITEMS) do
        local attrPotion = (e.cat == "elixir" or e.cat == "scroll" or (e.cat == "special" and e.gives and next(e.gives)))
        if attrPotion and e.gives then
            local own = e.page
            for k in pairs(cfg.wanted) do
                if (e.gives[k] or 0) > 0 and k == own then cfg.buy[e.key] = true; break end
            end
            if (e.gives.sta or 0) > 0 and cfg.wanted.sta then cfg.buy[e.key] = true end
            if (e.gives.armor or 0) > 0 and cfg.wanted.armor then cfg.buy[e.key] = true end
        end
    end
    for _, nm in ipairs({ 13457, 13458, 13456,
        3387, 5634, 13446, 13444, 12662 }) do
        for _, e in ipairs(ITEMS) do if e.id == nm or e.name == nm then cfg.buy[e.key] = true end end
    end
    return cfg
end

local function SaveSpecState(d)
    if not d.cls or not d.spec then return end
    d.specState = d.specState or {}
    local buy = {}
    for nm in pairs(d.buy or {}) do buy[nm] = true end
    local qty = {}
    for nm, v in pairs(d.qty or {}) do qty[nm] = v end
    local wanted = {}
    for k, v in pairs(d.wanted or {}) do wanted[k] = v end
    local picks = {}
    for nm in pairs(d.picks or {}) do picks[nm] = true end
    d.specState[SpecKey(d.cls, d.spec)] = { buy = buy, qty = qty, wanted = wanted, picks = picks }
end
R.SaveSpecState = SaveSpecState

function R.ResetSpec()
    local d = DB()
    if not d.cls or not d.spec then return end
    d.specState[SpecKey(d.cls, d.spec)] = nil
    d.buffs = { ai = false, fort = false, spirit = false }
    d.special = { huneng = true, zanza = true, rum = false, festival = false, chili = true }
    ApplySpec(d, d.cls, d.spec)
    R.Render()
end

function ApplySpec(d, cls, spec)
    local C = CLASSES[cls]
    if not C then return end
    local sp = C.specs[spec]
    if not sp then return end
    d.cls, d.spec, d.clsID, d.specID = cls, spec, ClassID(cls), SPEC_SPELL[spec]
    local key = SpecKey(cls, spec)
    local st = d.specState and d.specState[key]
    if st then
        d.wanted = {}; for k, v in pairs(st.wanted or {}) do d.wanted[k] = v end
        d.buy = {}; for nm in pairs(st.buy or {}) do d.buy[nm] = true end
        d.qty = {}; for nm, v in pairs(st.qty or {}) do d.qty[nm] = v end
        d.picks = {}; for nm in pairs(st.picks or {}) do d.picks[nm] = true end
    else
        local cfg = DefaultSpecConfig(sp)
        d.wanted = cfg.wanted
        d.buy = cfg.buy
        d.qty = {}
        d.picks = cfg.picks
        d.specState[key] = { buy = cfg.buy, qty = {}, wanted = cfg.wanted, picks = cfg.picks }
    end
end

R.ApplySpec = ApplySpec
function R.DumpOne(cls, spec)
    local d = DB()
    d.specState = d.specState or {}
    d.specState[SpecKey(cls, spec)] = nil
    d.buffs = { ai = false, fort = false, spirit = false }
    d.special = { huneng = true, zanza = true, rum = false, festival = false, chili = true }
    ApplySpec(d, cls, spec)
    local pl = PlanList(d)
    local names = {}
    for _, e in ipairs(pl) do names[#names + 1] = e.name end
    return table.concat(names, "，")
end

function R.DumpAllSpecs()
    local specs = {
        ["战士"] = { "武器", "狂暴", "防护" }, ["圣骑士"] = { "神圣", "防护", "惩戒" },
        ["猎人"] = { "射击", "兽王", "生存" }, ["潜行者"] = { "战斗", "刺杀", "敏锐" },
        ["牧师"] = { "神圣", "戒律", "暗影" }, ["萨满祭司"] = { "元素", "增强", "恢复" },
        ["法师"] = { "火焰", "冰霜", "奥术" }, ["术士"] = { "痛苦", "恶魔", "毁灭" },
        ["德鲁伊"] = { "平衡", "野性", "守护", "恢复" },
    }
    local out = {}
    for _, cls in ipairs({ "战士", "圣骑士", "猎人", "潜行者", "牧师", "萨满祭司", "法师", "术士", "德鲁伊" }) do
        for _, sp in ipairs(specs[cls]) do
            out[#out + 1] = cls .. "·" .. sp .. " = " .. R.DumpOne(cls, sp)
        end
    end
    return table.concat(out, "\n")
end

local function BuildScrollbar(sf, contentFn, refWidth)
    local bar = CreateFrame("Frame", nil, sf, "BackdropTemplate")
    local huiOk = hui and hui.BuildCapsule and hui.layer
    if huiOk then
        hui.BuildCapsule(bar, 3, hui.layer.L2)
    else
        bar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        bar:SetBackdropColor(0, 0, 0, 0.25); bar:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    bar:SetWidth(7)
    bar:SetFrameLevel((sf:GetFrameLevel() or 1) + 10)
    bar:Hide()
    local thumb = CreateFrame("Button", nil, bar)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    local thTex
    if huiOk then
        thTex = hui.BuildCapsule(thumb, 2, hui.layer.L4)
    else
        thTex = thumb:CreateTexture(nil, "OVERLAY"); thTex:SetAllPoints(); thTex:SetColorTexture(1, 1, 1, 0.30)
    end
    local function tint(col)
        if type(thTex) == "table" then for _, t in ipairs(thTex) do t:SetVertexColor(col[1], col[2], col[3]) end end
    end
    thumb:SetScript("OnEnter", function()
        if huiOk then tint(hui.layer.L5) elseif thTex and type(thTex) ~= "table" then thTex:SetColorTexture(1, 1, 1, 0.45) end
    end)
    thumb:SetScript("OnLeave", function()
        if huiOk then tint(hui.layer.L4) elseif thTex and type(thTex) ~= "table" then thTex:SetColorTexture(1, 1, 1, 0.30) end
    end)
    local function maxScroll() return math.max(0, (contentFn() or 0) - (sf:GetHeight() or 0)) end
    local function update()
        local viewH = sf:GetHeight() or 0
        local contentH = contentFn() or 0
        if not sf:IsShown() or viewH <= 0 or contentH <= viewH + 2 then
            bar:Hide(); return
        end
        bar:Show()
        bar:ClearAllPoints()
        bar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", refWidth or 7, 0)
        bar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", refWidth or 7, 0)
        local trackH = bar:GetHeight() - 2
        local ms = math.max(0, contentH - viewH)
        local vpos = sf:GetVerticalScroll() or 0
        if type(vpos) ~= "number" then vpos = 0 end
        local frac = (ms > 0) and math.max(0, math.min(1, vpos / ms)) or 0
        local th = math.max(24, trackH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", bar, "TOP", 0, -1 - frac * (trackH - th))
    end
    thumb:SetScript("OnMouseDown", function(self, b)
        if b ~= "LeftButton" then return end
        local scale = sf:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = sf:GetVerticalScroll() or 0
        self:SetScript("OnUpdate", function(s)
            local okDown, down = pcall(IsMouseButtonDown, "LeftButton")
            if okDown and down == false then s:SetScript("OnUpdate", nil); return end
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = bar:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local ms = maxScroll()
            sf:SetVerticalScroll(math.min(ms, math.max(0, sc0 + (cy0 - cy) / span * ms)))
            update()
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnVerticalScroll", function() update() end)
    sf:SetScript("OnScrollRangeChanged", function() update() end)
    sf:SetScript("OnSizeChanged", update)
    sf:SetScript("OnMouseWheel", function(_, delta)
        local ms = maxScroll()
        local v = (sf:GetVerticalScroll() or 0) - delta * 40
        if v < 0 then v = 0 elseif v > ms then v = ms end
        sf:SetVerticalScroll(v); update()
    end)
    bar.Update = update
    return bar
end

local function Build()
    if R.built then return end
    local page = TT.page
    if not page then return end
    local host = CreateFrame("Frame", nil, page)
    host:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -HDR_Y)
    host:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    host:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 1) + 8)
    host:Hide()
    R.host = host

    local title = MakeFS(host, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    title:SetText(L["团本物资"])
    local sub = MakeFS(host, 14, C_GREY, "LEFT")
    sub:SetPoint("LEFT", title, "RIGHT", 12, 0)
    sub:SetText(L["职业预设 · 冲突取最高 · 一键导入拍卖行"])
    R.sub = sub

    local hostW = host:GetWidth()
    if type(hostW) ~= "number" or hostW <= 0 then hostW = TT.RIGHT_W end

    local leftW = LIST_W
    local leftCard = CreateFrame("Frame", nil, host, "BackdropTemplate")
    leftCard:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -(BODY - HDR_Y))
    leftCard:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
    leftCard:SetWidth(leftW)
    if hui and hui.SkinPopup then pcall(hui.SkinPopup, leftCard, 6, nil, hui.layer.L1) end
    R.leftCard = leftCard

    local lt = MakeFS(leftCard, 14, C_GREEN, "LEFT")
    lt:SetPoint("TOPLEFT", leftCard, "TOPLEFT", PAD, -PAD)
    lt:SetText(L["物资清单"])
    R.listTitle = lt
    R.listSub = MakeFS(leftCard, 12, C_GREY, "RIGHT")
    R.listSub:SetPoint("TOPRIGHT", leftCard, "TOPRIGHT", -PAD, -PAD - 1)

    local scroll, child = nil, nil
    if hui and hui.CreateScrollFrame then
        scroll, child = hui.CreateScrollFrame(leftCard)
    end
    if not scroll then
        scroll = CreateFrame("ScrollFrame", nil, leftCard)
        child = CreateFrame("Frame", nil, scroll)
        child:SetSize(1, 1)
        scroll:SetScrollChild(child)
    end
    scroll:SetPoint("TOPLEFT", leftCard, "TOPLEFT", PAD, -(PAD + 22))
    scroll:SetPoint("BOTTOMRIGHT", leftCard, "BOTTOMRIGHT", -PAD, 44)
    R.scroll, R.child = scroll, child
    child:SetWidth(leftW - 2 * PAD)
    R.leftBar = BuildScrollbar(scroll, function() return child:GetHeight() end, 7)
    R.UpdateBarL = function() if R.leftBar then R.leftBar.Update() end end

    R.rows = {}
    local function getRow(i)
        if R.rows[i] then return R.rows[i] end
        local r = CreateFrame("Frame", nil, child)
        r:SetHeight(LIST_ROW_H)
        r:EnableMouse(true)
        r.abBg = r:CreateTexture(nil, "ARTWORK")
        r.abBg:SetSize(13, 15)
        r.abBg:SetPoint("LEFT", 0, 0)
        r.abBg:SetColorTexture(0.18, 0.20, 0.24, 1)
        r.ab = MakeFS(r, 11, C_GOLD, "CENTER")
        r.ab:SetPoint("CENTER", r.abBg, "CENTER", 0, 0)
        r.abBg:Hide(); r.ab:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(20, 20)
        r.icon:SetPoint("LEFT", r.abBg, "RIGHT", 6, 0)
        r.nm = MakeFS(r, 14, C_WHITE, "LEFT")
        r.nm:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        r.nm:SetWidth(122)
        r.nm:SetWordWrap(false)
        r.hv = MakeFS(r, 12, C_TEXT, "CENTER")
        r.hv:SetWidth(52)
        r.hv:SetPoint("RIGHT", r, "RIGHT", -78, 0)
        r.ct = MakeFS(r, 12, C_GOLD, "RIGHT")
        r.ct:SetWidth(76)
        r.ct:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r.qbtn = CreateFrame("Button", nil, r)
        r.qbtn:SetSize(52, 20)
        r.qbtn:SetPoint("RIGHT", r, "RIGHT", -78, 0)
        r.qbtn:SetScript("OnClick", function()
            if not r.item then return end
            r.hv:Hide(); r.qeb:Show()
            r.qeb:SetText(tostring(QtyOf(DB(), r.item)))
            r.qeb:HighlightText(); r.qeb:SetFocus()
        end)
        r.qbtn:SetScript("OnEnter", function() r.hv:SetTextColor(1, 0.82, 0) end)
        r.qbtn:SetScript("OnLeave", function() r.hv:SetTextColor(C_TEXT and C_TEXT[1] or 0.8, C_TEXT and C_TEXT[2] or 0.8, C_TEXT and C_TEXT[3] or 0.8) end)
        r.qeb = ns.CreateEditBox(r, 52)
        r.qeb:SetHeight(20)
        r.qeb:SetPoint("RIGHT", r, "RIGHT", -78, 0)
        r.qeb:SetScript("OnEnterPressed", function(self)
            local dd = DB()
            local nm = r.item and r.item.key
            if not nm then return end
            local txt = self:GetText()
            local v = tonumber(txt)
            if v and v >= 0 then dd.qty[nm] = math.floor(v) else dd.qty[nm] = nil end
            self:ClearFocus()
            R.Render()
        end)
        r.qeb:SetScript("OnEscapePressed", function(self) self:ClearFocus(); R.Render() end)
        r.qeb:Hide()
        r:SetScript("OnEnter", function(self)
            if self.item then ShowItemTip(self, self.item) end
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        R.rows[i] = r
        return r
    end
    R.getRow = getRow

    local footLine = leftCard:CreateTexture(nil, "ARTWORK")
    footLine:SetPoint("BOTTOMLEFT", leftCard, "BOTTOMLEFT", PAD, 40)
    footLine:SetPoint("BOTTOMRIGHT", leftCard, "BOTTOMRIGHT", -PAD, 40)
    footLine:SetHeight(1)
    footLine:SetColorTexture(1, 1, 1, 0.08)

    R.total = MakeFS(leftCard, 14, C_GOLD, "LEFT")
    R.total:SetPoint("BOTTOMLEFT", leftCard, "BOTTOMLEFT", PAD, 12)
    R.importBtn = NewButton(leftCard, L["一键导入拍卖行"], 140, 24, 14)
    R.importBtn:SetPoint("BOTTOMRIGHT", leftCard, "BOTTOMRIGHT", -PAD, 10)
    R.importBtn:SetScript("OnClick", function() R.ImportToAH() end)
    if Host.SetTip then Host.SetTip(R.importBtn, L["只导入背包还缺的数量（需要 - 已有），同名清单会被覆盖"]) end

    local rightX = leftW + GAP
    local right = CreateFrame("Frame", nil, host)
    right:SetPoint("TOPLEFT", host, "TOPLEFT", rightX, -(BODY - HDR_Y))
    right:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    R.right = right

    R.tabBtns = {}
    R.contentScroll = nil
    local cscroll = CreateFrame("ScrollFrame", nil, right)
    local cchild = CreateFrame("Frame", nil, cscroll)
    cchild:SetSize(1, 1)
    cscroll:SetScrollChild(cchild)
    cscroll:SetPoint("TOPLEFT", right, "TOPLEFT", 0, -(TAB_H + TAB_GAP))
    cscroll:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", 0, 0)
    if cscroll.EnableMouseWheel then cscroll:EnableMouseWheel(true) end
    R.cscroll, R.cchild = cscroll, cchild
    R.rightBar = BuildScrollbar(cscroll, function() return cchild:GetHeight() end, 7)
    R.UpdateBar = function() if R.rightBar then R.rightBar.Update() end end

    R.tabHost = CreateFrame("Frame", nil, right)
    R.tabHost:SetPoint("TOPLEFT", right, "TOPLEFT", 0, 0)
    R.tabHost:SetPoint("TOPRIGHT", right, "TOPRIGHT", 0, 0)
    R.tabHost:SetHeight(TAB_H)

    R.built = true
end

local PAGE_ORDER = {
    { "flask", L["合剂"] },
    { "crit", L["暴击药剂"] },
    { "str", L["力量药剂"] },
    { "agi", L["敏捷药剂"] },
    { "int", L["智力药剂"] },
    { "spirit", L["精神药剂"] },
    { "mp5", L["法力回复"] },
    { "heal", L["治疗"] },
    { "sp", L["法术伤害"] },
    { "ap", L["攻击强度"] },
    { "sta", L["生命"] },
    { "armor", L["护甲"] },
    { "scroll", L["卷轴"] },
    { "special", L["特殊"] },
    { "festival", L["节日"] },
    { "food", L["食物"] },
    { "weapon", L["武器"] },
    { "potion", L["药水"] },
    { "rune", L["符文"] },
    { "protect", L["防护工具"] },
    { "bomb", L["炸弹"] },
    { "ammo", L["弹药"] },
}
local function BuildTabs(d)
    local tabs = {}
    tabs[#tabs + 1] = { key = "settings", label = L["设置"] }
    for _, p in ipairs(PAGE_ORDER) do
        tabs[#tabs + 1] = { key = p[1], label = p[2] }
    end
    tabs[#tabs + 1] = { key = "all", label = L["全部"] }
    return tabs
end

local function EnsureTabValid(d, tabs)
    for _, t in ipairs(tabs) do if t.key == d.tab then return end end
    d.tab = "settings"
end

local function OnPage(e, pg)
    if e.page == pg then return true end
    if e.pages then
        for _, p2 in ipairs(e.pages) do if p2 == pg then return true end end
    end
    return false
end

local function RenderList()
    local d = DB()
    if R.listSub then R.listSub:SetText((d.cls or "") .. "·" .. (d.spec and R.SpecDisplay(d.cls, d.spec) or "")) end
    local list = PlanList(d)
    local y, i = 0, 0
    local function clearRow(r)
        r.item = nil
        r.icon:SetShown(false)
        r.hv:SetText("")
        r.ct:SetText("")
        if r.qeb then r.qeb:Hide() end
        if r.qbtn then r.qbtn:Hide() end
        if r.abBg then r.abBg:Hide() end
        if r.ab then r.ab:Hide() end
        r.hv:Show()
    end
    for _, g in ipairs(PAGE_ORDER) do
        local pg = g[1]
        local any = nil
        for _, e in ipairs(list) do if OnPage(e, pg) then any = true break end end
        if any then
            i = i + 1
            local r = R.getRow(i)
            clearRow(r)
            r.nm:SetText("|cffffd700● " .. g[2] .. "|r")
            r.nm:SetPoint("LEFT", r, "LEFT", 0, 0)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", R.child, "TOPLEFT", 0, -y)
            r:SetWidth(R.child:GetWidth())
            r:Show()
            y = y + LIST_ROW_H
            for _, e in ipairs(list) do
                if OnPage(e, pg) then
                    i = i + 1
                    local r2 = R.getRow(i)
                    clearRow(r2)
                    r2.item = e
                    r2.icon:SetShown(true)
                    r2.icon:SetTexture(ItemIcon(e.id))
                    r2.nm:SetText(R.NameOf(e))
                    r2.nm:SetPoint("LEFT", r2.icon, "RIGHT", 6, 0)
                    local abTxt = ItemAbbr(e)
                    r2.ab:SetText(abTxt)
                    local abw = (#tostring(abTxt) >= 2) and 21 or 13
                    r2.abBg:SetWidth(abw)
                    r2.abBg:Show(); r2.ab:Show()
                    local q = QtyOf(d, e)
                    local owned = 0
                    if e.id and type(Owned) == "function" then owned = Owned(e.id) end
                    local lack = q - owned
                    if lack < 0 then lack = 0 end
                    local price = e.price or AHPrice(e.id)
                    local cost = (price and lack > 0) and Money(price * lack) or "—"
                    r2.qeb:Hide()
                    r2.qbtn:Show()
                    r2.hv:SetText(format("%d/%d", owned, q))
                    r2.hv:SetTextColor((owned >= q) and 0.25 or 0.6, (owned >= q) and 0.87 or 0.6, (owned >= q) and 0.25 or 0.63)
                    r2.ct:SetText(cost)
                    r2:ClearAllPoints()
                    r2:SetPoint("TOPLEFT", R.child, "TOPLEFT", 0, -y)
                    r2:SetWidth(R.child:GetWidth())
                    r2:Show()
            y = y + LIST_ROW_H
                end
            end
            y = y + 0
        end
    end
    for j = i + 1, #R.rows do clearRow(R.rows[j]); R.rows[j]:Hide() end
    if i == 0 then
        local r = R.getRow(1)
        clearRow(r)
        r.nm:SetText(L["还没有可在当前属性下选的物品，去右侧页签勾选吧"])
        r.nm:SetPoint("LEFT", r, "LEFT", 0, 0)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", R.child, "TOPLEFT", 0, 0)
        r:SetWidth(R.child:GetWidth())
        r:Show()
        i = 1
    end
    R.child:SetHeight(math.max(y, 1))
    local total = 0
    for _, it in ipairs(BuyNeeds(d, list)) do
        if it.price then total = total + it.price * it.need end
    end
    if R.total then R.total:SetText(L["总计 "] .. Money(total)) end
    if R.UpdateBarL then R.UpdateBarL() end
end

local function RebuildTabs(tabs)
    local d = DB()
    for _, b in ipairs(R.tabBtns) do b:Hide() end
    local maxW = (R.right:GetWidth() or 300)
    if type(maxW) ~= "number" or maxW <= 20 then maxW = 300 end
    local x, y = 0, 0
    for idx, t in ipairs(tabs) do
        local b = R.tabBtns[idx]
        if not b then
            b = NewButton(R.tabHost, "", 60, TAB_H, 14)
            R.tabBtns[idx] = b
            b:SetScript("OnClick", function(self)
                local dd = DB()
                dd.tab = self.__key
                R.Render()
                if ns.PlaySound then pcall(ns.PlaySound, 1) end
            end)
        end
        b.__key = t.key
        b:SetText(t.label)
        local w = (b:GetFontString():GetStringWidth() or 40) + 20
        b:SetWidth(w)
        if x > 0 and x + w > maxW then x = 0; y = y + TAB_H + TAB_GAP end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", R.tabHost, "TOPLEFT", x, -y)
        if hui and hui.SetButtonSelected then
            hui.SetButtonSelected(b, t.key == d.tab, "main")
        end
        b:Show()
        x = x + w + TAB_GAP
    end
    local tabH = y + TAB_H
    if R.tabHost then R.tabHost:SetHeight(tabH) end
    if R.cscroll then
        R.cscroll:ClearAllPoints()
        R.cscroll:SetPoint("TOPLEFT", R.right, "TOPLEFT", 0, -(tabH + TAB_GAP))
        R.cscroll:SetPoint("BOTTOMRIGHT", R.right, "BOTTOMRIGHT", 0, 0)
    end
end

local statRows, statType

local function MakeRow(parent, i)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(ROW_H)
    if hui and hui.HuiCardFX then hui.HuiCardFX(r, 6, 2) end
    r.ck = CreateFrame("Frame", nil, r)
    r.ck:SetSize(16, 16)
    r.ck:SetPoint("LEFT", 6, 0)
    r.ck.on = false
    local cb = CreateFrame("Button", nil, r.ck)
    cb:SetAllPoints()
    local MD = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\"
    cb.ring = cb:CreateTexture(nil, "ARTWORK")
    cb.ring:SetAllPoints()
    cb.ring:SetTexture(MD .. "CheckRing")
    cb.ring:SetVertexColor(0.55, 0.58, 0.65, 1)
    cb.disc = cb:CreateTexture(nil, "ARTWORK")
    cb.disc:SetAllPoints()
    cb.disc:SetTexture(MD .. "CheckDisc")
    cb.disc:SetVertexColor(0.27, 0.75, 0.45, 1)
    cb.disc:Hide()
    cb.mk = cb:CreateTexture(nil, "OVERLAY")
    cb.mk:SetAllPoints()
    cb.mk:SetTexture(MD .. "CheckMark")
    cb.mk:SetVertexColor(1, 1, 1, 1)
    cb.mk:Hide()
    r.ckbtn = cb
    cb:SetScript("OnClick", function()
        if r.__onPick then r.__onPick() end
    end)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(18, 18)
    r.icon:SetPoint("LEFT", r.ck, "RIGHT", 6, 0)
    r.nm = MakeFS(r, 14, C_WHITE, "LEFT")
    r.nm:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.nm:SetPoint("RIGHT", r, "RIGHT", -170, 0)
    r.nm:SetWordWrap(false)
    r.chip = nil
    r.qty = MakeFS(r, 12, C_TEXT, "CENTER")
    r.qty:SetWidth(50)
    r.qty:SetPoint("RIGHT", r, "RIGHT", -112, 0)
    r.price = MakeFS(r, 12, C_GOLD, "RIGHT")
    r.price:SetWidth(104)
    r.price:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    r.qeb = ns.CreateEditBox(r, 46)
    r.qeb:SetHeight(20)
    r.qeb:SetPoint("RIGHT", r, "RIGHT", -112, 0)
    r.qeb:SetScript("OnEnterPressed", function(self)
        local dd = DB()
        local nm = r.item and r.item.key
        if not nm then return end
        local v = tonumber(self:GetText())
        if v and v >= 0 then dd.qty[nm] = math.floor(v) else dd.qty[nm] = nil end
        self:ClearFocus()
        R.Render()
    end)
    r.qeb:Hide()
    r:SetScript("OnEnter", function(self)
        if self.item then ShowItemTip(self, self.item) end
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:SetScript("OnClick", function(self)
        if self.__onPick then self.__onPick() end
    end)
    return r
end

local rowPool = {}
local function GetPooled(parent, i)
    if rowPool[i] then return rowPool[i] end
    local r = MakeRow(parent, i)
    rowPool[i] = r
    return r
end

local function SetCheck(r, on)
    local cb = r.ckbtn
    if not cb then return end
    cb.ring:SetShown(not on)
    cb.disc:SetShown(on and true or false)
    cb.mk:SetShown(on and true or false)
end

local function RenderItemList(kind, filter)
    local d = DB()
    local cc = R.cchild
    for _, r in ipairs(rowPool) do r:Hide() end
    if R.grpFss then for _, f in ipairs(R.grpFss) do f:Hide() end end
    if R.ClearSetWidgets then R.ClearSetWidgets() end
    local list = {}
    for _, e in ipairs(ITEMS) do
        if filter(e) then list[#list + 1] = e end
    end
    local y = 0
    R.grpFss = R.grpFss or {}
    local gi = 0
    local lastGrp = nil
    for idx, e in ipairs(list) do
        if e.grp and e.grp ~= lastGrp then
            lastGrp = e.grp
            gi = gi + 1
            local fs = R.grpFss[gi]
            if not fs then
                fs = MakeFS(cc, 12, C_GOLD, "LEFT")
                fs:SetWidth(math.max(60, (cc:GetWidth() or 300) - 4))
                R.grpFss[gi] = fs
            end
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", cc, "TOPLEFT", 2, -y)
            fs:SetText("|cffffd700● " .. e.grp .. "|r")
            fs:Show()
            y = y + 22
        end
        local r = GetPooled(cc, idx)
        r.item = e
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", cc, "TOPLEFT", 0, -y)
        r:SetWidth(cc:GetWidth() or 300)
        r.icon:SetTexture(ItemIcon(e.id))
        r.nm:SetText(R.NameOf(e))
        if e.ref then
            SetCheck(r, false)
            if r.ckbtn then r.ckbtn:Disable(); r.ckbtn:SetAlpha(0.35) end
            if r.ckbtn then r.ckbtn.ring:SetShown(true) end
            r.nm:SetTextColor(0.55, 0.58, 0.62)
            r.qty:SetText("")
            r.qeb:Hide()
            r.price:SetText("")
            r.__onPick = nil
        else
            if r.ckbtn then r.ckbtn:Enable(); r.ckbtn:SetAlpha(1) end
            r.nm:SetTextColor(1, 1, 1)
            SetCheck(r, d.buy[e.key] and true or false)
            local q = QtyOf(d, e)
            r.qty:SetText("")
            r.qeb:SetText(tostring(q))
            r.qeb:Show()
            local p = e.price or AHPrice(e.id)
            r.price:SetText(p and Money(p * q) or "—")
            r.__onPick = function()
                local dd = DB()
                if dd.buy[e.key] then dd.buy[e.key] = nil else dd.buy[e.key] = true end
                R.Render()
            end
        end
        r:Show()
        y = y + ROW_H + 2
    end
    for j = gi + 1, #R.grpFss do R.grpFss[j]:Hide() end
    if #list == 0 then
        local r = GetPooled(cc, 1)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", cc, "TOPLEFT", 0, 0)
        r:SetWidth(cc:GetWidth() or 300)
        r.icon:SetTexture(FALLBACK)
        r.nm:SetText(L["此页签下暂无物品"])
        r.qty:SetText("")
        r.price:SetText("")
        r.qeb:Hide()
        SetCheck(r, false)
        r.__onPick = nil
        r:Show()
        y = ROW_H
    end
    cc:SetHeight(math.max(y, 1))
end

local function ClearSetWidgets()
    if R.setWidgets then
        for _, w in ipairs(R.setWidgets) do w:Hide() end
    end
    R.setWidgets = {}
end
R.ClearSetWidgets = ClearSetWidgets

local function RenderSettings()
    local d = DB()
    local cc = R.cchild
    for _, r in ipairs(rowPool) do r:Hide() end
    if R.grpFss then for _, f in ipairs(R.grpFss) do f:Hide() end end
    ClearSetWidgets()
    local W = R.setWidgets
    local y = 0
    local function line(text, col, size)
        local fs = MakeFS(cc, size or 14, col or C_TEXT, "LEFT")
        fs:SetPoint("TOPLEFT", cc, "TOPLEFT", 2, -y)
        fs:SetText(text)
        fs:SetWidth(math.max(60, (cc:GetWidth() or 300) - 6))
        W[#W + 1] = fs
        y = y + 24
        return fs
    end
    line(L["① 职业与专精"], C_GREEN, 14)
    local C = CLASSES[d.cls] or CLASSES[CLASS_ORDER[1]]
    local cur = NewButton(cc, ClassDisplay(d.cls) or "?", 72, 24, 14)
    cur:SetPoint("TOPLEFT", cc, "TOPLEFT", 2, -y)
    do
        local tok = CLASS_ICON_TOKEN[d.cls]
        if tok then
            local ic = cur:CreateTexture(nil, "ARTWORK")
            ic:SetSize(18, 18); ic:SetPoint("LEFT", cur, "LEFT", 3, 0)
            ic:SetTexture(CLASS_ICON_DIR .. tok)
            local fs = cur:GetFontString()
            fs:ClearAllPoints(); fs:SetPoint("LEFT", ic, "RIGHT", 3, 0); fs:SetJustifyH("LEFT")
        end
    end
    W[#W + 1] = cur
    cur:SetScript("OnClick", function(self)
        if not (hui and hui.ShowMenu) then return end
        local items = {}
        for _, cls in ipairs(CLASS_ORDER) do
            items[#items + 1] = {
                text = ClassDisplay(cls),
                checked = (cls == d.cls),
                func = function()
                    ApplySpec(d, cls, CLASSES[cls].order[1])
                    R.Render()
                end,
            }
        end
        hui.ShowMenu(items, { owner = self, maxWidth = 240 })
    end)
    do
        local sx = 82
        for _, spec in ipairs(C.order) do
            local b = NewButton(cc, R.SpecDisplay(d.cls, spec), 62, 24, 14)
            b:SetPoint("TOPLEFT", cc, "TOPLEFT", sx, -y)
            local tex = SpellTex(SPEC_SPELL[spec])
            if tex then
                local ic = b:CreateTexture(nil, "ARTWORK")
                ic:SetSize(16, 16); ic:SetPoint("LEFT", b, "LEFT", 2, 0)
                ic:SetTexture(tex)
                local fs = b:GetFontString()
                fs:ClearAllPoints(); fs:SetPoint("LEFT", ic, "RIGHT", 2, 0); fs:SetJustifyH("LEFT")
                fs:SetPoint("RIGHT", b, "RIGHT", -2, 0); fs:SetWordWrap(false)
            end
            if hui and hui.SetButtonSelected then hui.SetButtonSelected(b, spec == d.spec, "main") end
            b:SetScript("OnClick", function()
                ApplySpec(d, d.cls, spec)
                R.Render()
            end)
            W[#W + 1] = b
            sx = sx + 66
        end
    end
    y = y + 34
    line(L["② 想要的属性  （选中高亮，决定左侧推荐什么物资）"], C_GREEN, 14)
    local wx, wl = 2, 4
    for _, k in ipairs(STAT_LIST) do
        local b = NewButton(cc, STAT_NAME[k] or k, 86, 24, 14)
        b:SetPoint("TOPLEFT", cc, "TOPLEFT", wx, -y)
        if hui and hui.SetButtonSelected then hui.SetButtonSelected(b, d.wanted[k] and true or false, "main") end
        b:SetScript("OnClick", function()
            local dd = DB()
            if dd.wanted[k] then dd.wanted[k] = nil else dd.wanted[k] = true end
            R.Render()
        end)
        W[#W + 1] = b
        wx = wx + 90
        wl = wl - 1
        if wl == 0 then wl = 4; wx = 2; y = y + 30 end
    end
    if wl ~= 4 then y = y + 30 end
    y = y + 6
    line(L["③ 副本参数"], C_GREEN, 14)
    local lb1 = MakeFS(cc, 14, C_TEXT, "LEFT")
    lb1:SetPoint("TOPLEFT", cc, "TOPLEFT", 2, -y)
    lb1:SetText(L["副本时长"])
    W[#W + 1] = lb1
    local e1 = ns.CreateEditBox(cc, 70)
    e1:SetPoint("TOPLEFT", cc, "TOPLEFT", 78, -y)
    e1:SetText(tostring(d.hours or 3))
    e1:SetScript("OnEnterPressed", function(self)
        local dd = DB()
        local v = tonumber(self:GetText()) or 3
        dd.hours = math.max(1, math.min(24, v)); self:ClearFocus(); R.Render()
    end)
    W[#W + 1] = e1
    local u1 = MakeFS(cc, 12, C_GREY, "LEFT")
    u1:SetPoint("LEFT", e1, "RIGHT", 4, 0); u1:SetText(L["小时"])
    W[#W + 1] = u1
    local lb2 = MakeFS(cc, 14, C_TEXT, "LEFT")
    lb2:SetPoint("TOPLEFT", cc, "TOPLEFT", 180, -y)
    lb2:SetText(L["可能灭团次数"])
    W[#W + 1] = lb2
    local e2 = ns.CreateEditBox(cc, 60)
    e2:SetPoint("TOPLEFT", cc, "TOPLEFT", 288, -y)
    e2:SetText(tostring(d.wipes or 10))
    e2:SetScript("OnEnterPressed", function(self)
        local dd = DB()
        local v = tonumber(self:GetText()) or 10
        dd.wipes = math.max(0, math.min(200, v)); self:ClearFocus(); R.Render()
    end)
    W[#W + 1] = e2
    local u2 = MakeFS(cc, 12, C_GREY, "LEFT")
    u2:SetPoint("LEFT", e2, "RIGHT", 4, 0); u2:SetText(L["次"])
    W[#W + 1] = u2
    y = y + 34
    line(L["④ 团队已有增益（相同属性药剂会被去掉）"], C_GREEN, 14)
    do
        local bx = 2
        local BUFFS = { { "ai", L["奥术智慧"] }, { "fort", L["真言术·韧"] }, { "spirit", L["精神祷言"] } }
        for _, b in ipairs(BUFFS) do
            local on = d.buffs[b[1]] and true or false
            local btn = NewButton(cc, b[2], 100, 24, 14)
            btn:SetPoint("TOPLEFT", cc, "TOPLEFT", bx, -y)
            if hui and hui.SetButtonSelected then hui.SetButtonSelected(btn, on, "main") end
            btn:SetScript("OnClick", function()
                local dd = DB(); dd.buffs[b[1]] = not dd.buffs[b[1]]; R.Render()
            end)
            W[#W + 1] = btn
            bx = bx + 108
        end
    end
    y = y + 34
    line(L["⑤ 是否使用特殊增益"], C_GREEN, 14)
    do
        local sx2, sl = 2, 3
        local SPECIALS = { { "huneng", L["魂能"] }, { "zanza", L["赞扎和诅咒之地"] }, { "rum", L["朗姆酒"] }, { "festival", L["节日"] }, { "chili", L["龙息红椒"] } }
        for _, s in ipairs(SPECIALS) do
            local on = d.special[s[1]] ~= false
            local btn = NewButton(cc, s[2], 128, 24, 14)
            btn:SetPoint("TOPLEFT", cc, "TOPLEFT", sx2, -y)
            if hui and hui.SetButtonSelected then hui.SetButtonSelected(btn, on, "main") end
            btn:SetScript("OnClick", function()
                local dd = DB(); dd.special[s[1]] = (dd.special[s[1]] == false) and true or false; R.Render()
            end)
            W[#W + 1] = btn
            sx2 = sx2 + 134
            sl = sl - 1
            if sl == 0 then sl = 3; sx2 = 2; y = y + 30 end
        end
        if sl ~= 3 then y = y + 30 end
    end
    y = y + 6
    do
        local btn = NewButton(cc, L["还原当前专精默认"], 150, 24, 14)
        btn:SetPoint("TOPLEFT", cc, "TOPLEFT", 2, -y)
        btn:SetScript("OnClick", function() R.ResetSpec() end)
        W[#W + 1] = btn
    end
    y = y + 34
    cc:SetHeight(math.max(y, 1))
end

local CLASS_TOKEN = { WARRIOR = L["战士"], ROGUE = L["潜行者"], MAGE = L["法师"] }
local SPEC_BY_ID = {
    [71] = L["武器"], [72] = L["狂暴"], [73] = L["防护"],
    [259] = L["刺杀"], [260] = L["战斗"], [261] = L["敏锐"],
    [62] = L["奥术"], [63] = L["火焰"], [64] = L["冰霜"],
}
local function DetectPlayerSpec()
    local cls
    if UnitClass then
        local _, token = UnitClass("player")
        cls = token and CLASS_TOKEN[token]
    end
    local cname = cls and CLASSES[cls] and cls or nil
    if not cname then return nil, nil end
    local C = CLASSES[cname]
    local specName
    local CSI = C_SpecializationInfo
    local getSpec = (CSI and CSI.GetSpecialization) or GetSpecialization
    local getSpecInfo = (CSI and CSI.GetSpecializationInfo) or GetSpecializationInfo
    if getSpec and getSpecInfo then
        local si = getSpec()
        if si then
            local sid, sname = getSpecInfo(si)
            specName = sid and SPEC_BY_ID[sid]
            if not specName and sname then
                for _, sn in ipairs(C.order) do if sn == sname then specName = sn end end
            end
        end
    end
    local valid = false
    if specName then for _, sn in ipairs(C.order) do if sn == specName then valid = true end end end
    if not valid then specName = C.order[1] end
    return cname, specName
end

function R.Render()
    if not TT.built then return end
    Build()
    if not R.built then return end
    if not (TT.page and TT.page:IsVisible()) then
        R.shown = false
        return
    end
    local d = DB()
    if not d.cls then
        local dc, ds = DetectPlayerSpec()
        ApplySpec(d, dc or L["战士"], ds or L["狂暴"])
    end
    R.host:Show()
    local tabs = BuildTabs(d)
    EnsureTabValid(d, tabs)
    local hostW = R.host:GetWidth()
    if type(hostW) == "number" and hostW > LIST_W + 60 then
        R.right:ClearAllPoints()
        R.right:SetPoint("TOPLEFT", R.host, "TOPLEFT", LIST_W + GAP, -(BODY - HDR_Y))
        R.right:SetPoint("BOTTOMRIGHT", R.host, "BOTTOMRIGHT", 0, 0)
    end
    RebuildTabs(tabs)
    local cw = (R.right:GetWidth() or 300)
    if type(cw) ~= "number" or cw <= 0 then cw = 300 end
    R.cchild:SetWidth(cw - 8)
    if d.tab == "settings" then
        RenderSettings()
    else
        local tk = d.tab
        local function f(e)
            if tk == "all" then return true end
            if tk == "protect" then
                return e.page == "protect" or (e.page == "potion" and (e.name or ""):find("防护药水"))
            end
            if e.page == tk then return true end
            if e.pages then
                for _, pg in ipairs(e.pages) do if pg == tk then return true end end
            end
            return false
        end
        RenderItemList(tk, f)
    end
    RenderList()
    if R.UpdateBar then R.UpdateBar() end
    if R.SaveSpecState then R.SaveSpecState(d) end
    R.shown = true
end

function R.Hide()
    if R.host then R.host:Hide() end
    R.shown = false
end

local AD_POPUP = "DungeonsForever_RaidConsImport"
local AD_PENDING_TEXT = ""
local function ADSearchString(name, need)
    local quoted = "\"" .. (name or "") .. "\""
    local hasNeed = (type(need) == "number" and need > 0) and true or false
    local a = _G.Auctionator
    if type(a) == "table" and type(a.API) == "table" and type(a.API.v1) == "table"
        and type(a.API.v1.ConvertToSearchString) == "function" then
        local term = { searchString = name, isExact = true }
        if hasNeed then term.quantity = need end
        local ok, s = pcall(a.API.v1.ConvertToSearchString, "DungeonsForeverClass", term)
        if ok and type(s) == "string" and s ~= "" then return s end
    end
    if hasNeed then
        return table.concat({ quoted, "", "", "", "", "", "", "", "", "", "", "#", "", tostring(need) }, ";")
    end
    return quoted
end
local function ADShowCopy(listName, items)
    local parts = { listName }
    for _, it in ipairs(items) do parts[#parts + 1] = ADSearchString(it.name, it.need) end
    local text = table.concat(parts, "^")
    AD_PENDING_TEXT = text
    local dialogs, showFn = _G.StaticPopupDialogs, _G.StaticPopup_Show
    if type(dialogs) ~= "table" or type(showFn) ~= "function" then return end
    if not dialogs[AD_POPUP] then
        dialogs[AD_POPUP] = {
            text = L["已生成购物清单文本，按 Ctrl+C 复制"],
            button1 = L["关闭"],
            timeout = 0, whileDead = true, hideOnEscape = true,
            preferredIndex = 3, hasEditBox = true, editBoxWidth = 320,
            OnShow = function(self)
                local edit = self.EditBox or self.editBox
                if edit then edit:SetText(AD_PENDING_TEXT); edit:HighlightText(); edit:SetFocus() end
            end,
            EditBoxOnEnterPressed = function(self) local p = self:GetParent(); if p and p.Hide then p:Hide() end end,
            EditBoxOnEscapePressed = function(self) local p = self:GetParent(); if p and p.Hide then p:Hide() end end,
        }
    end
    showFn(AD_POPUP)
end

function R.ImportToAH()
    local d = DB()
    local list = PlanList(d)
    if #list == 0 then
        if ns.Print then ns.Print(L["清单为空，先勾选物品。"]) end
        return
    end
    local items = BuyNeeds(d, list)
    if #items == 0 then
        if ns.Print then ns.Print(L["背包里已经备齐，不需要导入拍卖行。"]) end
        return
    end
    local listName = format(L["[DF] %s购物清单"], L["团本物资"])
    local a = _G.Auctionator
    if type(a) == "table" and a.EasyAuctionCompat == nil
        and type(a.API) == "table" and type(a.API.v1) == "table"
        and type(a.API.v1.CreateShoppingList) == "function" then
        local strings = {}
        for _, it in ipairs(items) do
            strings[#strings + 1] = ADSearchString(it.name, it.need)
        end
        if #strings > 0 and pcall(a.API.v1.CreateShoppingList, "DungeonsForeverClass", listName, strings) then
            if ns.Print then ns.Print(format(L["已导入购物清单：%s（共 %d 种）"], listName, #items)) end
            return
        end
    end
    local root = _G.EasyAuction12
    local store = type(root) == "table" and root.Store or nil
    if type(store) == "table" and type(store.GetLists) == "function"
        and type(store.CreateList) == "function" and type(store.DeleteList) == "function"
        and type(store.SetListItem) == "function" then
        local okLists, lists = pcall(store.GetLists)
        if okLists and type(lists) == "table" then
            for i = 1, #lists do
                local row = lists[i]
                if type(row) == "table" and row.name == listName then
                    pcall(store.DeleteList, row.id)
                    break
                end
            end
        end
        local made, newList = pcall(store.CreateList, listName)
        if made and type(newList) == "table" then
            local written = 0
            for _, it in ipairs(items) do
                local key = { itemID = it.id, itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0 }
                if pcall(store.SetListItem, newList.id, key, it.name, it.need) then written = written + 1 end
            end
            if written > 0 then
                local ui = root.UI
                if type(ui) == "table" and type(ui.Refresh) == "function" then pcall(ui.Refresh) end
                if ns.Print then ns.Print(format(L["已导入购物清单：%s（共 %d 种）"], listName, written)) end
                return
            end
            pcall(store.DeleteList, newList.id)
        end
    end
    ADShowCopy(listName, items)
end

ns.RaidConsumablesUI = R
