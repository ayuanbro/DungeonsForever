local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local format = string.format
local L = ns.L

local Host = ns.ProfHost
if not Host then return end

ns.__ysT = {}
function ns.__yslice()
    local co = coroutine.running and coroutine.running()
    if not co then
        if _G.DF_PROBE then _G.DF_PROBE.ysNoCo = (_G.DF_PROBE.ysNoCo or 0) + 1 end
        return
    end
    local t = ns.__ysT[co]
    if t == nil then
        ns.__ysT[co] = debugprofilestop()
        return
    end
    local __gap = debugprofilestop() - t
    if _G.DF_PROBE and __gap > 30 then
        if __gap > (_G.DF_PROBE.ysGapMax or 0) then
            _G.DF_PROBE.ysGapMax = __gap
            _G.DF_PROBE.ysGapSec = _G.DF_SECDISP
        end
    end
    local lim = (ns.__ysLimit and ns.__ysLimit[co]) or 0.2
    if __gap > lim then
        ns.__ysT[co] = debugprofilestop()
        coroutine.yield()
    end
end

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton, MakeOutline = Host.NewButton, Host.MakeOutline
local SetOutline, SetButtonSelected, Unpack = Host.SetOutline, Host.SetButtonSelected, Host.Unpack
local C_GOLD, C_GREY = Host.C_GOLD, Host.C_GREY
local C_DIM, C_WHITE, C_TEXT = Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local C_GREEN = Host.C_GREEN
local PAGE_INSET = Host.PAGE_INSET
local CONTENT_W = Host.CONTENT_W
local FALLBACK_ICON = Host.FALLBACK_ICON

local BIS, VOLS, N_PRESET
local UsableCap
local SPEC_DEFS = { { id = "pve", label = L["副本"] }, { id = "pvp", label = L["战场"] },
                    { id = "tank", label = L["坦克"] } }
local function EnsureBIS()
    if VOLS then return BIS end
    VOLS = {}
    local d = ns.EnsureBISData and ns.EnsureBISData() or nil
    BIS = (d and type(d.classes) == "table") and d or nil
    if BIS then
        if type(BIS.levels) == "table" then
            for lv, v in pairs(BIS.levels) do
                if type(v) == "table" and type(v.classes) == "table" then
                    VOLS[#VOLS + 1] = { lv = tonumber(lv) or 0, classes = v.classes }
                end
            end
            table.sort(VOLS, function(a, b) return a.lv < b.lv end)
        end
        if #VOLS == 0 then
            VOLS = { { lv = tonumber(BIS.default) or 0, classes = BIS.classes } }
        end
    end
    N_PRESET = 5
    return BIS
end
local N_USER = 7

local BG = {}
BG.SD = ns.GearScoreData
ns.BisModule = BG
BG.RAW_ALIAS = {
    ITEM_MOD_POWER_REGEN0_SHORT = "MANA_REGENERATION",
    ITEM_MOD_POWER_REGEN1_SHORT = "HEALTH_REGEN",
    ITEM_MOD_MANA_REGENERATION_SHORT = "MANA_REGENERATION",
    ITEM_MOD_EXTRA_ARMOR_SHORT = "ARMOR_BONUS",
    ITEM_MOD_FERAL_ATTACK_POWER_SHORT = "FERAL_ATTACK_POWER",
    ITEM_MOD_EXPERTISE_RATING_SHORT = "EXPERTISE_RATING",
    ITEM_MOD_RANGED_ATTACK_POWER_SHORT = "RANGED_ATTACK_POWER",
    ITEM_MOD_SPELL_PENETRATION_SHORT = "SPELL_PENETRATION",
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT = "ARMOR_PENETRATION",
    ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = "SPELL_DAMAGE_DONE",
    ITEM_MOD_SPELL_HEALING_DONE_SHORT = "SPELL_HEALING_DONE",
}

function BG.EnsureProg()
    if BG.__prog then return BG.__prog end
    local host = ns.MainFrame or UIParent
    local f = CreateFrame("Frame", "DFBisProgress", host, "BackdropTemplate")
    f:SetSize(380, 72)
    f:SetPoint("CENTER", host, "CENTER", 0, 40)
    f:SetFrameStrata("DIALOG")
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.05, 0.06, 0.09, 0.96))
        f:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.25, 0.6, 0.95, 1))
    end
    local bar = CreateFrame("Frame", nil, f)
    bar:SetSize(340, 14)
    bar:SetPoint("TOP", f, "TOP", 0, -26)
    local bgtex = bar:CreateTexture(nil, "BACKGROUND")
    bgtex:SetAllPoints()
    bgtex:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.13, 0.14, 0.17, 1))
    local fill = bar:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("LEFT")
    fill:SetHeight(14)
    fill:SetWidth(1)
    fill:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.25, 0.65, 1, 1))
    local txt = f:CreateFontString(nil, "OVERLAY")
    txt:SetPoint("TOP", f, "TOP", 0, -8)
    if ns.FONT then txt:SetFont(ns.FONT, 13, "") elseif txt.SetFontObject then txt:SetFontObject(GameFontNormal) end
    txt:SetTextColor(_G.DF_NS.VisualComp.RGB(0.9, 0.9, 0.92))
    BG.__prog = { f = f, fill = fill, txt = txt, w = 340 }
    f:Hide()
    return BG.__prog
end
function BG.ProgShow(pct, label)
    local p = BG.EnsureProg()
    p.f:Show()
    pct = pct or 0
    if pct < 0 then pct = 0 end
    if pct > 1 then pct = 1 end
    p.fill:SetWidth(math.max(1, p.w * pct))
    p.txt:SetText((label or "正在准备装备数据") .. "  " .. math.floor(pct * 100 + 0.5) .. "%")
end
function BG.ProgHide()
    if BG.__prog then BG.__prog.f:Hide() end
end

local function DefaultVol()
    EnsureBIS()
    local d = BIS and tonumber(BIS.default) or nil
    if d then
        for i, v in ipairs(VOLS) do
            if v.lv == d then return i end
        end
    end
    return #VOLS
end

local function CurVol() EnsureBIS() return VOLS[BG.vol] or VOLS[#VOLS] end

local CLASS_FILE = {
    warrior = "WARRIOR", paladin = "PALADIN", hunter = "HUNTER",
    rogue = "ROGUE", priest = "PRIEST", mage = "MAGE",
    warlock = "WARLOCK", druid = "DRUID", shaman = "SHAMAN",
}

local function ClassIconPath(slug)
    return "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\ClassIcon_"
        .. slug:sub(1, 1) .. slug:sub(2):lower()
end

local SLOTS_LEFT  = { "head", "neck", "shoulder", "back", "chest",
                      "shirt", "tabard", "wrist" }
local SLOTS_RIGHT = { "hands", "waist", "legs", "feet", "finger", "finger2",
                      "trinket", "trinket2" }
local SLOT_NAMES = {
    head = L["头部"], neck = L["颈部"], shoulder = L["肩部"], back = L["背部"], chest = L["胸部"],
    wrist = L["手腕"], hands = L["手部"], waist = L["腰部"], legs = L["腿部"], feet = L["脚"],
    finger = L["戒指"], finger2 = L["戒指"], trinket = L["饰品"], trinket2 = L["饰品"],
    shirt = L["衬衣"], tabard = L["公会徽章"],
    ["two-hand"] = L["双手武器"], ["main-hand"] = L["主手"], ["off-hand"] = L["副手"],
    main = L["主手"], off = L["副手"],
    ranged = L["远程"],
}

local SLOT_EMPTY = {
    head = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Head",
    neck = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Neck",
    shoulder = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Shoulder",
    back = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Back",
    chest = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Chest",
    shirt = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Shirt",
    tabard = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Tabard",
    wrist = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Wrist",
    hands = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Hands",
    waist = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Waist",
    legs = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Legs",
    feet = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Feet",
    finger = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Finger",
    finger2 = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Finger",
    trinket = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket",
    trinket2 = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket",
    main = "Interface\\PaperDoll\\UI-PaperDoll-Slot-MainHand",
    off = "Interface\\PaperDoll\\UI-PaperDoll-Slot-SecondaryHand",
    ranged = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Ranged",
}

local SLOT_EMPTY_CROP = 0.14

local function RowsKey(slotKey)
    if slotKey == "finger2" then return "finger" end
    if slotKey == "trinket2" then return "trinket" end
    if slotKey == "main" then return "main-hand" end
    if slotKey == "off" then return "off-hand" end
    return slotKey
end

local FILTERS = {
    { id = "craft", label = L["制造"] },
    { id = "quest", label = L["任务"] }, { id = "boss", label = L["副本"] },
    { id = "rare", label = L["稀有"] }, { id = "vendor", label = L["商人"] },
    { id = "pvp", label = L["PvP"] },
    { id = "other", label = L["其他"] },
}

local STAT_ROWS = {
    { "ITEM_MOD_STRENGTH_SHORT",     L["力量"] },
    { "ITEM_MOD_AGILITY_SHORT",      L["敏捷"] },
    { "ITEM_MOD_STAMINA_SHORT",      L["耐力"] },
    { "ITEM_MOD_INTELLECT_SHORT",    L["智力"] },
    { "ITEM_MOD_SPIRIT_SHORT",       L["精神"] },
    { "ITEM_MOD_ATTACK_POWER_SHORT", L["攻击强度"] },
    { "ITEM_MOD_SPELL_POWER_SHORT",  L["法术强度"] },
    { "ITEM_MOD_CRIT_RATING_SHORT",  L["暴击等级"] },
    { "ITEM_MOD_HASTE_RATING_SHORT", L["急速等级"] },
    { "ITEM_MOD_HIT_RATING_SHORT",   L["命中等级"] },
}

local ENCH_CARD_H = 8 + 24 + 8 + (4 * 36 + 3 * 2) + 8

local QUALITY_COLORS = {
    [0] = { 0.62, 0.62, 0.62 }, [1] = { 1, 1, 1 }, [2] = { 0.12, 1, 0 },
    [3] = { 0, 0.44, 0.87 }, [4] = { 0.64, 0.21, 0.93 }, [5] = { 1, 0.5, 0.2 },
}

local SPEC_DIR = {
    warrior = {
        { key = "arms",   label = "武器", role = "phys", icon = "Interface\\Icons\\ability_warrior_savageblow" },
        { key = "fury",   label = "狂暴", role = "phys", icon = "Interface\\Icons\\ability_warrior_innerrage" },
        { key = "prot",   label = "防战", role = "tank", icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    },
    paladin = {
        { key = "holy",   label = "奶骑", role = "heal", icon = "Interface\\Icons\\Spell_Holy_HolyBolt" },
        { key = "prot",   label = "防骑", role = "tank", icon = "Interface\\Icons\\Spell_Holy_DevotionAura" },
        { key = "ret",    label = "惩戒", role = "phys", icon = "Interface\\Icons\\Spell_Holy_AuraOfLight" },
    },
    hunter = {
        { key = "bm",     label = "兽王", role = "phys", icon = "Interface\\Icons\\Ability_Hunter_BeastTaming" },
        { key = "mm",     label = "射击", role = "phys", icon = "Interface\\Icons\\Ability_Marksmanship" },
        { key = "surv",   label = "生存", role = "phys", icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike" },
    },
    rogue = {
        { key = "assa",   label = "奇袭", role = "phys", icon = "Interface\\Icons\\ability_rogue_eviscerate" },
        { key = "combat", label = "战斗", role = "phys", icon = "Interface\\Icons\\ability_backstab" },
        { key = "sub",    label = "敏锐", role = "phys", icon = "Interface\\Icons\\ability_stealth" },
    },
    priest = {
        { key = "disc",   label = "戒律", role = "heal", icon = "Interface\\Icons\\spell_holy_wordfortitude" },
        { key = "holy",   label = "神牧", role = "heal", icon = "Interface\\Icons\\spell_holy_guardianspirit" },
        { key = "shadow", label = "暗牧", role = "spell", icon = "Interface\\Icons\\spell_shadow_shadowwordpain" },
    },
    shaman = {
        { key = "ele",    label = "元素", role = "spell", icon = "Interface\\Icons\\spell_nature_lightning" },
        { key = "enh",    label = "增强", role = "phys", icon = "Interface\\Icons\\spell_nature_lightningshield" },
        { key = "resto",  label = "奶萨", role = "heal", icon = "Interface\\Icons\\Spell_Nature_HealingWaveGreater" },
    },
    mage = {
        { key = "arcane", label = "奥法", role = "spell", icon = "Interface\\Icons\\inv_misc_rune_03" },
        { key = "fire",   label = "火法", role = "spell", icon = "Interface\\Icons\\spell_fire_firebolt02" },
        { key = "frost",  label = "冰法", role = "spell", icon = "Interface\\Icons\\spell_frost_frostbolt02" },
    },
    warlock = {
        { key = "affli",  label = "痛苦", role = "spell", icon = "Interface\\Icons\\spell_shadow_deathcoil" },
        { key = "demo",   label = "恶魔", role = "spell", icon = "Interface\\Icons\\spell_shadow_metamorphosis" },
        { key = "destro", label = "毁灭", role = "spell", icon = "Interface\\Icons\\spell_shadow_rainoffire" },
    },
    druid = {
        { key = "balance", label = "鸟德", role = "spell", icon = "Interface\\Icons\\spell_nature_starfall" },
        { key = "cat",     label = "猫德", role = "phys", icon = "Interface\\Icons\\Ability_Druid_CatForm" },
        { key = "bear",    label = "熊德", role = "tank", icon = "Interface\\Icons\\ability_racial_bearform" },
        { key = "resto",   label = "奶德", role = "heal", icon = "Interface\\Icons\\Spell_Nature_HealingTouch" },
    },
}

local function RoleOfKey(cls, key)
    for _, sr in ipairs(SPEC_DIR[cls] or {}) do
        if sr.key == key then return sr.role end
    end
    return nil
end
BG.SCHOOL_OK = {
    paladin = { HOLY = true },
    priest = { HOLY = true, SHADOW = true },
    shaman = { NATURE = true, FROST = true, FIRE = true },
    mage = { FIRE = true, FROST = true, ARCANE = true },
    warlock = { FIRE = true, SHADOW = true },
    druid = { NATURE = true, ARCANE = true },
}
BG.SCHOOL_KEYS = { "ARCANE", "FIRE", "FROST", "NATURE", "SHADOW", "HOLY" }
BG.WEIGHTS = {
    ["druid:balance"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARCANE_DAMAGE_DONE = 0.64, ARCANE_SPELL_POWER = 0.64, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 7.2, HASTE_PCT = 7.962, HEALTH_REGEN = 0.03, HIT_PCT = 10.195, INTELLECT = 0.2, MANA_REGENERATION = 0.085, NATURE_DAMAGE_DONE = 0.395, NATURE_SPELL_POWER = 0.395, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.13, SPELL_POWER = 1, SPIRIT = 0.3635, STAMINA = 0.15 } } },
    },
    ["druid:bear"] = {
        tank = { { upTo = 60, w = { AGILITY = 0.44, ARMOR = 0.093, ARMOR_BONUS = 0.093, ATTACK_POWER = 0.17, CRIT_PCT = 3.9, DEFENSE_SKILL_RATING = 0.9, DODGE_PCT = 3.194, EXPERTISE_PCT = 13.012, FERAL_ATTACK_POWER = 0.2002, HASTE_PCT = 2.282, HEALTH_REGEN = 0.15, HIT_PCT = 3.001, INTELLECT = 0.1, MANA_REGENERATION = 0.3, NATURE_DAMAGE_DONE = 0.025, NATURE_SPELL_POWER = 0.025, SPIRIT = 0.05, STAMINA = 1, STRENGTH = 0.32, WEAPON_DPS = 4.602 } } },
    },
    ["druid:cat"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.02, ARMOR_BONUS = 0.02, ATTACK_POWER = 0.4, CRIT_PCT = 10.801, EXPERTISE_PCT = 6.861, FERAL_ATTACK_POWER = 0.3792, HASTE_PCT = 3.89, HIT_PCT = 5.721, INTELLECT = 0.0953, MANA_REGENERATION = 0.1716, SPIRIT = 0.05, STAMINA = 0.2553, STRENGTH = 1.053, WEAPON_DPS = 4.211 } } },
    },
    ["druid:resto"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.0413, ARMOR = 0.0041, ARMOR_BONUS = 0.0041, CRIT_PCT = 3.533, HASTE_PCT = 5.684, HEALTH_REGEN = 0.04, INTELLECT = 0.6756, MANA_REGENERATION = 1.329, SPELL_HEALING_DONE = 1, SPELL_POWER = 1, SPIRIT = 1.735, STAMINA = 0.1663 } } },
    },
    ["hunter:bm"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.3811, CRIT_PCT = 13.199, EXPERTISE_PCT = 2.763, HASTE_PCT = 5.107, HIT_PCT = 13.06, INTELLECT = 0.715, MANA_REGENERATION = 0.48, RANGED_ATTACK_POWER = 0.38, RANGED_DPS = 3.035, SPIRIT = 0.16, STAMINA = 0.15, STRENGTH = 0.05, WEAPON_DPS = 0.402 } } },
    },
    ["hunter:mm"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.4422, CRIT_PCT = 12.441, EXPERTISE_PCT = 1.219, HASTE_PCT = 5.123, HIT_PCT = 12, INTELLECT = 0.64, MANA_REGENERATION = 0.19, RANGED_ATTACK_POWER = 0.3622, RANGED_DPS = 3.249, SPIRIT = 0.0736, STAMINA = 0.15, STRENGTH = 0.05, WEAPON_DPS = 1.115 } } },
    },
    ["hunter:surv"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.4347, CRIT_PCT = 9.806, EXPERTISE_PCT = 3.752, HASTE_PCT = 5.017, HIT_PCT = 10.241, INTELLECT = 0.61, MANA_REGENERATION = 0.81, RANGED_ATTACK_POWER = 0.3347, RANGED_DPS = 3.113, SPIRIT = 0.0671, STAMINA = 0.25, STRENGTH = 0.3, WEAPON_DPS = 3.155 } } },
    },
    ["mage:arcane"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARCANE_DAMAGE_DONE = 0.95, ARCANE_SPELL_POWER = 0.95, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 8.19, FIRE_DAMAGE_DONE = 0.105, FIRE_SPELL_POWER = 0.105, FROST_DAMAGE_DONE = 0.1, FROST_SPELL_POWER = 0.1, HASTE_PCT = 10.209, HEALTH_REGEN = 0.03, HIT_PCT = 11.21, INTELLECT = 0.98, MANA_REGENERATION = 0.29, RANGED_DPS = 0.035, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.55, SPELL_POWER = 1, SPIRIT = 0.23, STAMINA = 0.1 } } },
    },
    ["mage:fire"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARCANE_DAMAGE_DONE = 0.144, ARCANE_SPELL_POWER = 0.144, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 7.2, FIRE_DAMAGE_DONE = 0.9091, FIRE_SPELL_POWER = 0.9091, FROST_DAMAGE_DONE = 0.32, FROST_SPELL_POWER = 0.32, HASTE_PCT = 8.052, HEALTH_REGEN = 0.03, HIT_PCT = 7.44, INTELLECT = 0.44, MANA_REGENERATION = 0.22, RANGED_DPS = 0.0618, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.165, SPELL_POWER = 1, SPIRIT = 0.13, STAMINA = 0.1 } } },
    },
    ["mage:frost"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARCANE_DAMAGE_DONE = 0.13, ARCANE_SPELL_POWER = 0.13, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 5.633, FIRE_DAMAGE_DONE = 0.05, FIRE_SPELL_POWER = 0.05, FROST_DAMAGE_DONE = 0.975, FROST_SPELL_POWER = 0.975, HASTE_PCT = 8.069, HEALTH_REGEN = 0.03, HIT_PCT = 11.755, INTELLECT = 0.465, MANA_REGENERATION = 0.41, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.11, SPELL_POWER = 1, SPIRIT = 0.275, STAMINA = 0.1167 } } },
    },
    ["paladin:holy"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.0926, ARMOR = 0.0093, ARMOR_BONUS = 0.0093, CRIT_PCT = 15, HASTE_PCT = 7.035, HEALTH_REGEN = 0.04, INTELLECT = 1.9, MANA_REGENERATION = 1.826, SPELL_HEALING_DONE = 1, SPELL_POWER = 1, SPIRIT = 0.41, STAMINA = 0.2176 } } },
    },
    ["paladin:prot"] = {
        tank = { { upTo = 60, w = { AGILITY = 0.6107, ARMOR = 0.027, ARMOR_BONUS = 0.027, ATTACK_POWER = 0.14, BLOCK_PCT = 2.4, BLOCK_VALUE = 0.2536, CRIT_PCT = 4.039, DEFENSE_SKILL_RATING = 1.039, DODGE_PCT = 6.481, EXPERTISE_PCT = 6.918, HASTE_PCT = 4.446, HEALTH_REGEN = 0.15, HIT_PCT = 7.526, HOLY_DAMAGE_DONE = 0.36, HOLY_SPELL_POWER = 0.36, INTELLECT = 0.2607, MANA_REGENERATION = 0.5107, PARRY_PCT = 6.146, SPELL_DAMAGE_DONE = 0.3986, SPELL_PENETRATION = 0.0221, SPELL_POWER = 0.3639, SPIRIT = 0.05, STAMINA = 1, STRENGTH = 0.365, WEAPON_DPS = 2 } } },
    },
    ["paladin:ret"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.8467, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.45, CRIT_PCT = 15.783, EXPERTISE_PCT = 14.033, FIRE_DAMAGE_DONE = 0.0667, FIRE_SPELL_POWER = 0.0667, HASTE_PCT = 6.287, HIT_PCT = 15, HOLY_DAMAGE_DONE = 0.5792, HOLY_SPELL_POWER = 0.5792, INTELLECT = 0.6083, MANA_REGENERATION = 0.5465, SHADOW_DAMAGE_DONE = 0.0833, SHADOW_SPELL_POWER = 0.0833, SPELL_DAMAGE_DONE = 0.6542, SPELL_PENETRATION = 0.1429, SPELL_POWER = 1.208, SPIRIT = 0.05, STAMINA = 0.25, STRENGTH = 1, WEAPON_DPS = 6 } } },
    },
    ["priest:disc"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.0714, ARMOR = 0.0071, ARMOR_BONUS = 0.0071, CRIT_PCT = 8.125, HASTE_PCT = 3.446, HEALTH_REGEN = 0.04, INTELLECT = 1.388, MANA_REGENERATION = 2.945, SPELL_HEALING_DONE = 1, SPELL_POWER = 1, SPIRIT = 1.2, STAMINA = 0.1964 } } },
    },
    ["priest:holy"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.0714, ARMOR = 0.0071, ARMOR_BONUS = 0.0071, CRIT_PCT = 4.71, HASTE_PCT = 4.686, HEALTH_REGEN = 0.04, INTELLECT = 1.286, MANA_REGENERATION = 1.971, SPELL_HEALING_DONE = 1, SPELL_POWER = 1, SPIRIT = 0.95, STAMINA = 0.1964 } } },
    },
    ["priest:shadow"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 6.69, HASTE_PCT = 5.22, HEALTH_REGEN = 0.03, HIT_PCT = 8.86, INTELLECT = 0.26, MANA_REGENERATION = 1.5, SHADOW_DAMAGE_DONE = 1, SHADOW_SPELL_POWER = 1, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.66, SPELL_POWER = 1, SPIRIT = 0.7, STAMINA = 0.15 } } },
    },
    ["rogue:assa"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.64, CRIT_PCT = 8.825, EXPERTISE_PCT = 11.384, HASTE_PCT = 6.123, HIT_PCT = 9.39, OFFHAND_DPS = 1.798, SPIRIT = 0.05, STAMINA = 0.2, STRENGTH = 0.585, WEAPON_DPS = 4.098 } } },
    },
    ["rogue:combat"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.68, CRIT_PCT = 10, DAGGER = -70.128, EXPERTISE_PCT = 11.105, HASTE_PCT = 6.24, HIT_PCT = 9.379, OFFHAND_DPS = 2.319, OH_AXE_SWORD = 26.173, SPIRIT = 0.05, STAMINA = 0.2, STRENGTH = 0.68, WEAPON_DPS = 5.9 } } },
    },
    ["rogue:sub"] = {
        pve = { { upTo = 60, w = { AGILITY = 1, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.77, CRIT_PCT = 9.3, EXPERTISE_PCT = 9.525, HASTE_PCT = 5.326, HIT_PCT = 8.54, OFFHAND_DPS = 1.124, SPIRIT = 0.05, STAMINA = 0.2, STRENGTH = 0.74, WEAPON_DPS = 6 } } },
    },
    ["shaman:ele"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.008, CRIT_PCT = 7.12, FIRE_DAMAGE_DONE = 0.1188, FIRE_SPELL_POWER = 0.1188, HASTE_PCT = 7.395, HEALTH_REGEN = 0.03, HIT_PCT = 10.681, INTELLECT = 0.2277, MANA_REGENERATION = 0.6896, NATURE_DAMAGE_DONE = 0.8713, NATURE_SPELL_POWER = 0.8713, SPELL_DAMAGE_DONE = 0.995, SPELL_PENETRATION = 1.318, SPELL_POWER = 1, SPIRIT = 0.4149, STAMINA = 0.15, STRENGTH = 0.015, WEAPON_DPS = 0.084 } } },
    },
    ["shaman:enh"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.6909, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.4545, CRIT_PCT = 18.677, EXPERTISE_PCT = 17.85, FIRE_DAMAGE_DONE = 0.3364, FIRE_SPELL_POWER = 0.3364, FROST_DAMAGE_DONE = 0.0227, FROST_SPELL_POWER = 0.0227, HASTE_PCT = 10.939, HIT_PCT = 14, INTELLECT = 0.9909, MANA_REGENERATION = 0.6205, NATURE_DAMAGE_DONE = 0.4545, NATURE_SPELL_POWER = 0.4545, SHADOW_DAMAGE_DONE = 0.0682, SHADOW_SPELL_POWER = 0.0682, SPELL_DAMAGE_DONE = 0.5909, SPELL_PENETRATION = 1.057, SPELL_POWER = 0.9932, SPIRIT = 0.2523, STAMINA = 0.25, STRENGTH = 1, WEAPON_DPS = 6.364 } } },
    },
    ["shaman:resto"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.0556, ARMOR = 0.0056, ARMOR_BONUS = 0.0056, CRIT_PCT = 7.89, HASTE_PCT = 6.066, HEALTH_REGEN = 0.04, INTELLECT = 1.111, MANA_REGENERATION = 1.438, SPELL_HEALING_DONE = 1, SPELL_POWER = 1, SPIRIT = 1.05, STAMINA = 0.1806 } } },
    },
    ["warlock:affli"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 5.6, FIRE_DAMAGE_DONE = 0.35, FIRE_SPELL_POWER = 0.35, HASTE_PCT = 5.127, HEALTH_REGEN = 0.03, HIT_PCT = 6.64, INTELLECT = 0.37, MANA_REGENERATION = 0.32, RANGED_DPS = 0.1, SHADOW_DAMAGE_DONE = 1, SHADOW_SPELL_POWER = 1, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 0.275, SPELL_POWER = 1, SPIRIT = 0.076, STAMINA = 0.15 } } },
    },
    ["warlock:demo"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 5.6, FIRE_DAMAGE_DONE = 0.41, FIRE_SPELL_POWER = 0.41, HASTE_PCT = 6.835, HEALTH_REGEN = 0.03, HIT_PCT = 6.4, INTELLECT = 0.33, MANA_REGENERATION = 0.67, RANGED_DPS = 1, SHADOW_DAMAGE_DONE = 0.8, SHADOW_SPELL_POWER = 0.8, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 0.805, SPELL_POWER = 1, SPIRIT = 0.105, STAMINA = 0.15 } } },
    },
    ["warlock:destro"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.05, ARMOR = 0.005, ARMOR_BONUS = 0.005, CRIT_PCT = 7.3, FIRE_DAMAGE_DONE = 0.64, FIRE_SPELL_POWER = 0.64, HASTE_PCT = 7.218, HEALTH_REGEN = 0.03, HIT_PCT = 6.4, INTELLECT = 0.33, MANA_REGENERATION = 0.64, RANGED_DPS = 0.01, SHADOW_DAMAGE_DONE = 0.355, SHADOW_SPELL_POWER = 0.355, SPELL_DAMAGE_DONE = 1, SPELL_PENETRATION = 1.455, SPELL_POWER = 1, SPIRIT = 0.275, STAMINA = 0.15 } } },
    },
    ["warrior:arms"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.69, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.4545, CRIT_PCT = 14.025, EXPERTISE_PCT = 9.592, HASTE_PCT = 5.634, HIT_PCT = 12, SPIRIT = 0.05, STAMINA = 0.25, STRENGTH = 1, TH_AXE = 36.868, TH_SWORD = 77.268, WEAPON_DPS = 6.6 } } },
    },
    ["warrior:fury"] = {
        pve = { { upTo = 60, w = { AGILITY = 0.6, ARMOR = 0.005, ARMOR_BONUS = 0.005, ATTACK_POWER = 0.4545, CRIT_PCT = 11.564, DAGGER = -35.632, EXPERTISE_PCT = 9.303, HASTE_PCT = 6.917, HIT_PCT = 8.252, OFFHAND_DPS = 1.614, OH_DAGGER = -9.391, SPIRIT = 0.05, STAMINA = 0.25, STRENGTH = 1, WEAPON_DPS = 5.452 } } },
    },
    ["warrior:prot"] = {
        tank = { { upTo = 60, w = { AGILITY = 0.475, ARMOR = 0.028, ARMOR_BONUS = 0.028, ATTACK_POWER = 0.16, BLOCK_PCT = 1.4, BLOCK_VALUE = 0.4812, CRIT_PCT = 3.45, DEFENSE_SKILL_RATING = 0.7147, DODGE_PCT = 6.675, EXPERTISE_PCT = 13.477, HASTE_PCT = 1.808, HEALTH_REGEN = 0.15, HIT_PCT = 6.284, PARRY_PCT = 5.475, SPIRIT = 0.05, STAMINA = 1, STRENGTH = 0.51, WEAPON_DPS = 1.136 } } },
    },
}
BG.WEIGHT_KEYS = {}
do
    local seen = {}
    for _, ent in pairs(BG.WEIGHTS) do
        for _, bands in pairs(ent) do
            for i = 1, #bands do
                for k in pairs(bands[i].w) do seen[k] = true end
            end
        end
    end
    for k in pairs(seen) do BG.WEIGHT_KEYS[#BG.WEIGHT_KEYS + 1] = k end
    table.sort(BG.WEIGHT_KEYS)
end

BG.RATING_TO_PCT = {
    CRIT_RATING = "CRIT_PCT", HIT_RATING = "HIT_PCT", HASTE_RATING = "HASTE_PCT",
    EXPERTISE_RATING = "EXPERTISE_PCT", DODGE_RATING = "DODGE_PCT",
    PARRY_RATING = "PARRY_PCT", BLOCK_RATING = "BLOCK_PCT",
}
BG.RATING_PER_PCT = {
    CRIT_PCT = 14, HIT_PCT = 10, HASTE_PCT = 10, EXPERTISE_PCT = 10,
    DODGE_PCT = 12, PARRY_PCT = 15, BLOCK_PCT = 5,
}
BG.ARMOR_SCALE = 6.25
BG.INT_PER_CRIT = { mage = 59.5, priest = 59.2, warlock = 60.6, druid = 60, shaman = 59.5, paladin = 54, hunter = 60 }
BG.BAND_LEVELS = { 19, 29, 39, 49, 59 }
BG.BAND_RATIOS = {
    AGILITY = { 0.635, 0.772, 0.837, 0.962, 0.977 },
    INTELLECT = { 0.511, 0.611, 0.690, 0.748, 0.843 },
    CRIT_PCT = { 0.154, 0.265, 0.397, 0.605, 0.786 },
    HIT_PCT = { 0.211, 0.375, 0.506, 0.717, 0.929 },
    HASTE_PCT = { 0.171, 0.237, 0.341, 0.397, 0.533 },
    EXPERTISE_PCT = { 0.247, 0.429, 0.641, 0.922, 1.0 },
    DEFENSE_SKILL_RATING = { 0.172, 0.328, 0.500, 0.625, 0.734 },
    DODGE_PCT = { 0.188, 0.339, 0.485, 0.636, 0.767 },
    PARRY_PCT = { 0.225, 0.369, 0.494, 0.676, 0.816 },
    BLOCK_PCT = { 0.282, 0.278, 0.327, 0.604, 0.845 },
    BLOCK_VALUE = { 0.105, 0.480, 0.595, 0.765, 0.830 },
    SPELL_PENETRATION = { 0, 0, 0, 0, 0 },
    DAGGER = { 0, 0, 0, 0, 0 },
    OH_DAGGER = { 0, 0, 0, 0, 0 },
    OH_AXE_SWORD = { 0, 0, 0, 0, 0 },
    TH_SWORD = { 0, 0, 0, 0, 0 },
    TH_AXE = { 0, 0, 0, 0, 0 },
}

function BG.LevelNow()
    local lv = 60
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" and v > 0 then lv = math.floor(v) end
    end
    if lv < 1 then lv = 1 elseif lv > 60 then lv = 60 end
    return lv
end

function BG.BandOf(bands, level)
    if type(bands) ~= "table" or #bands == 0 then return nil end
    local pick = bands[#bands]
    for i = 1, #bands do
        if level <= (bands[i].upTo or 60) then pick = bands[i] break end
    end
    return pick
end

function BG.WeightAt(cls, specKey, mode, level)
    local ent = (cls and specKey) and BG.WEIGHTS[cls .. ":" .. specKey] or nil
    if not ent then return nil end
    local bands = (mode and ent[mode]) or ent.pve
    if not bands then
        for _, b in pairs(ent) do bands = b break end
    end
    local pick = BG.BandOf(bands, level or BG.LevelNow())
    if not pick then return nil end
    local lv = level or BG.LevelNow()
    local w = {}
    for k, v in pairs(pick.w) do w[k] = v end
    if lv < 60 and (pick.upTo or 60) >= 60 then
        local bi = nil
        for i = 1, #BG.BAND_LEVELS do
            if lv <= BG.BAND_LEVELS[i] then bi = i break end
        end
        if bi then
            for k, r in pairs(BG.BAND_RATIOS) do
                if w[k] ~= nil then w[k] = w[k] * r[bi] end
            end
        end
    end
    for i = 1, #BG.WEIGHT_KEYS do
        local k = BG.WEIGHT_KEYS[i]
        if w[k] == nil then w[k] = 0 end
    end
    if mode == "pvp" then
        w.STAMINA = 0.5
        w.RESILIENCE_RATING = 0.6
    end
    return w, pick
end

function BG.FormulaWeights(w, cls, role, level)
    local lv = level or 60
    local scale = 0.2 + 0.8 * (lv - 1) / 59
    local sta = w.STAMINA or 0
    w.HEALTH = sta / 15
    local int = w.INTELLECT or 0
    local crit = w.CRIT_PCT or 0
    local per = (BG.INT_PER_CRIT[cls] or 60) * scale
    local share = (role == "spell" or role == "heal") and 1 or 0
    w.MANA = (int - (crit * share / per)) / 15
    return w
end

local function SpecWeights(cls, specId, roleOverride, specKey)
    local mode = specId or BG.spec or "pve"
    local key = specKey or BG.wRole or BG.tspec
    local ent = key and BG.WEIGHTS[cls .. ":" .. key] or nil
    if not ent then
        local rk = roleOverride or RoleOfKey(cls, key)
        if rk then
            for _, sr in ipairs(SPEC_DIR[cls] or {}) do
                if sr.role == rk and BG.WEIGHTS[cls .. ":" .. sr.key] then
                    key = sr.key
                    ent = BG.WEIGHTS[cls .. ":" .. key]
                    break
                end
            end
        end
    end
    if not ent then
        for _, sr in ipairs(SPEC_DIR[cls] or {}) do
            if BG.WEIGHTS[cls .. ":" .. sr.key] then
                key = sr.key
                ent = BG.WEIGHTS[cls .. ":" .. key]
                break
            end
        end
    end
    if not ent then return {} end
    local w = BG.WeightAt(cls, key, mode, BG.LevelNow()) or {}
    return BG.FormulaWeights(w, cls, RoleOfKey(cls, key), BG.LevelNow())
end

BG.SpecWeights = SpecWeights

function BG.WeightsFor(cls, tspec)
    local oc, ot, ow = BG.cls, BG.tspec, BG.wRole
    BG.cls, BG.tspec, BG.wRole = cls, tspec, nil
    local w = SpecWeights(cls, BG.spec, RoleOfKey(cls, tspec), tspec)
    BG.cls, BG.tspec, BG.wRole = oc, ot, ow
    return w
end

local statCache, scoreCache, scoreKey = {}, {}, nil
local statSeen = {}
local askedItem = {}
local dpsCache, dpsMiss, dpsGen = {}, {}, 0
BG.speedCache = BG.speedCache or {}
BG.SPEED_TABLE = {
    ["warrior:arms"] = { 7.56, 3.3 },
    ["warrior:fury"] = { 1.29, 2.4 },
    ["warrior:prot"] = { -0.29, 2.4 },
    ["paladin:prot"] = { -2.36, 2.4 },
    ["paladin:ret"] = { 9.39, 3.3 },
    ["hunter:bm"] = { 3.15, 2.8 },
    ["hunter:mm"] = { 13.97, 2.8 },
    ["hunter:surv"] = { 4.98, 2.8 },
    ["rogue:assa"] = { -1.87, 2.4 },
    ["rogue:combat"] = { 7.58, 2.4 },
    ["rogue:sub"] = { 10.82, 2.4 },
    ["shaman:enh"] = { 13.60, 2.4 },
}
function BG.SpeedWeaponInfo(id)
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) ~= "function" then return nil end
    local ok, _, _, _, eq = pcall(fn, id)
    if not ok or type(eq) ~= "string" then return nil end
    local isTwo = (eq == "INVTYPE_2HWEAPON")
    local isRanged = (eq == "INVTYPE_RANGED" or eq == "INVTYPE_RANGEDRIGHT"
        or eq == "INVTYPE_THROWN" or eq == "INVTYPE_WAND")
    local isOne = (eq == "INVTYPE_WEAPON" or eq == "INVTYPE_WEAPONMAINHAND"
        or eq == "INVTYPE_WEAPONOFFHAND")
    if not (isTwo or isRanged or isOne) then return nil end
    local ref = isTwo and 3.3 or (isRanged and 2.8 or 2.4)
    return ref, isTwo, isRanged
end

local function StatBucket(key)
    if type(key) ~= "string" then return nil end
    local m = BG.__statBktMemo
    if not m then m = {}; BG.__statBktMemo = m end
    local v = m[key]
    if v ~= nil then
        if v == false then return nil end
        return v
    end
    local k = key
    if string.sub(k, -6) == "_SHORT" then k = string.sub(k, 1, -7) end
    local r = string.match(k, "ITEM_MOD_(.+)$")
    m[key] = r or false
    return r
end

local W_KEYS = {
    { "STRENGTH", L["力量"] }, { "AGILITY", L["敏捷"] }, { "INTELLECT", L["智力"] },
    { "SPIRIT", L["精神"] }, { "STAMINA", L["耐力"] },
    { "MANA_REGENERATION", L["5秒回蓝"] }, { "HEALTH_REGEN", L["5秒回血"] },
    { "ATTACK_POWER", L["攻击强度"] }, { "RANGED_ATTACK_POWER", L["远程攻强"] },
    { "FERAL_ATTACK_POWER", L["变形形态下的攻击强度"] },
    { "WEAPON_DPS", L["武器伤害"] }, { "RANGED_DPS", L["远程武器伤害"] },
    { "PHYSICAL_DAMAGE_DONE", L["武器伤害加成"], L["武器伤害"] },
    { "SPELL_POWER", L["法术强度"] }, { "SPELL_DAMAGE_DONE", L["法术伤害"] },
    { "SPELL_HEALING_DONE", L["治疗效果"] }, { "SPELL_PENETRATION", L["法术穿透"] },
    { "ARMOR_PENETRATION", L["护甲穿透"] },
    { "ARCANE_DAMAGE_DONE", L["奥术伤害"] }, { "FIRE_DAMAGE_DONE", L["火焰伤害"] },
    { "FROST_DAMAGE_DONE", L["冰霜伤害"] }, { "NATURE_DAMAGE_DONE", L["自然伤害"] },
    { "SHADOW_DAMAGE_DONE", L["暗影伤害"] }, { "HOLY_DAMAGE_DONE", L["神圣伤害"] },
    { "ARCANE_SPELL_POWER", L["奥术法术强度"] }, { "FIRE_SPELL_POWER", L["火焰法术强度"] },
    { "FROST_SPELL_POWER", L["冰霜法术强度"] }, { "NATURE_SPELL_POWER", L["自然法术强度"] },
    { "SHADOW_SPELL_POWER", L["暗影法术强度"] }, { "HOLY_SPELL_POWER", L["神圣法术强度"] },
    { "ARCANE_RESISTANCE", L["奥术抗性"] }, { "FIRE_RESISTANCE", L["火焰抗性"] },
    { "FROST_RESISTANCE", L["冰霜抗性"] }, { "NATURE_RESISTANCE", L["自然抗性"] },
    { "SHADOW_RESISTANCE", L["暗影抗性"] },
    { "CRIT_PCT", L["暴击%"] }, { "HIT_PCT", L["命中%"] },
    { "EXPERTISE_PCT", L["精准%"] },
    { "HASTE_PCT", L["急速%"] }, { "DEFENSE_SKILL_RATING", L["防御技能"] },
    { "DODGE_PCT", L["躲闪%"] }, { "PARRY_PCT", L["招架%"] },
    { "BLOCK_PCT", L["格挡%"] }, { "BLOCK_VALUE", L["格挡值"] },
    { "ARMOR", L["护甲"] }, { "ARMOR_BONUS", L["护甲加成"] }, { "RESILIENCE_RATING", L["韧性"] },
}
local W_SCHEME_MAX = 6

local function EnsureDpsTip()
    if BG.dpsTip then return BG.dpsTip end
    if BG.__dpsTried then return nil end
    BG.__dpsTried = true
    local ok, tip = pcall(CreateFrame, "GameTooltip", "DFBisDpsTip", UIParent, "GameTooltipTemplate")
    if ok and tip then
        BG.dpsTip = tip
        if ns.TipLines and type(ns.TipLines.ExcludeTip) == "function" then pcall(ns.TipLines.ExcludeTip, tip) end
        pcall(tip.SetAlpha, tip, 0)
        if tip.SetOwner then pcall(tip.SetOwner, tip, UIParent, "ANCHOR_NONE") end
    else
        BG.dpsTip = nil
    end
    if not BG.dpsTip then BG.__dpsDead = true end
    return BG.dpsTip
end

local function ScanDps(itemID)
    if type(itemID) ~= "number" or BG.__dpsDead then return nil end
    local c = dpsCache[itemID]
    if c ~= nil then return c end
    if dpsMiss[itemID] then return nil end
    local __yco = coroutine.running and coroutine.running()
    if __yco and BG.__noTipCo and BG.__noTipCo[__yco] then return nil end
    if not DG.ItemInfo(itemID) then return nil end
    if (BG.__dpsDepth or 0) > 0 then return nil end
    if BG.scanBudget ~= nil then
        if BG.scanBudget <= 0 then return nil end
        BG.scanBudget = BG.scanBudget - 1
    end
    local tip = EnsureDpsTip()
    if not tip then return nil end
    BG.__dpsDepth = (BG.__dpsDepth or 0) + 1
    local dps = nil
    local dmgMin, dmgMax = nil, nil
    local okScan = pcall(function()
        if tip.ClearLines then pcall(tip.ClearLines, tip) end
        if tip.SetOwner then pcall(tip.SetOwner, tip, UIParent, "ANCHOR_NONE") end
        local set = false
        if tip.SetHyperlink then set = pcall(tip.SetHyperlink, tip, "item:" .. tostring(itemID)) end
        if not set then return end
        local n = (tip.NumLines and tip:NumLines()) or 0
        for i = 1, n do
            local fs = _G["DFBisDpsTipTextLeft" .. i]
            local t = (fs and fs.GetText) and fs:GetText() or nil
            if type(t) == "string" then
                local sp = tonumber(string.match(t, "速度%s*([%d%.]+)"))
                    or tonumber(string.match(t, "Speed%s*([%d%.]+)"))
                if sp and sp > 0 then BG.speedCache[itemID] = sp end
                local a, b = string.match(t, "(%d+)%s*%-%s*(%d+)%s*伤害")
                if not a then a, b = string.match(t, "(%d+)%s*%-%s*(%d+)%s*Damage") end
                if a and b then dmgMin, dmgMax = tonumber(a), tonumber(b) end
            end
            if type(t) == "string" and t ~= ""
                and (string.find(t, "每秒伤害", 1, true)
                    or string.find(t, "每秒傷害", 1, true)
                    or string.find(t, "per second", 1, true)) then
                local v = tonumber(string.match(t, "伤害%s*([%d%.]+)"))
                    or tonumber(string.match(t, "傷害%s*([%d%.]+)"))
                    or tonumber(string.match(t, "([%d%.]+)%s*per second"))
                    or tonumber(string.match(t, "([%d%.]+)%s*[%)）]%s*$"))
                if v and v > 0 then dps = v end
            end
        end
    end)
    BG.__dpsDepth = BG.__dpsDepth - 1
    if dps and dmgMin and dmgMax and dmgMax > 0 and BG.speedCache[itemID] == nil then
        local sp2 = (dmgMin + dmgMax) / 2 / dps
        if sp2 > 0 and sp2 < 10 then BG.speedCache[itemID] = sp2 end
    end
    if not okScan or dps == nil then
        local pending = false
        pcall(function()
            local fs = _G["DFBisDpsTipTextLeft1"]
            local t = (fs and fs.GetText) and fs:GetText() or nil
            if type(t) == "string"
                and (string.find(t, "正在获取", 1, true)
                    or string.find(t, "正在載入", 1, true)
                    or string.find(t, "RETRIEVING", 1, true)) then pending = true end
        end)
        if not pending then dpsMiss[itemID] = true end
        return nil
    end
    dpsCache[itemID] = dps
    dpsGen = dpsGen + 1
    BG.needScores = true
    return dps
end

local function MatchStatNum(t, name)
    if type(t) ~= "string" or type(name) ~= "string" then return nil end
    if name ~= "" and not string.find(t, name, 1, true) then return nil end
    local cache = BG.__mstPat
    if not cache then cache = {}; BG.__mstPat = cache end
    local p = cache[name]
    if not p then
        local esc = string.gsub(name, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        p = { "([%-%+]?[%d%.]+)%s*" .. esc, esc .. "%s*([%-%+]?[%d%.]+)" }
        cache[name] = p
    end
    return tonumber(string.match(t, p[1]))
        or tonumber(string.match(t, p[2]))
end

local tipStatCache = {}

local function ScanStatsTip(id)
    if type(id) ~= "number" or BG.__dpsDead then return nil end
    if BG.__noScan then return nil end
    local c = tipStatCache[id]
    if c == false then return nil end
    if c ~= nil then return c end
    local __yco = coroutine.running and coroutine.running()
    if __yco and BG.__noTipCo and BG.__noTipCo[__yco] then return nil end
    if not DG.ItemInfo(id) then return nil end
    if (BG.__dpsDepth or 0) > 0 then return nil end
    if BG.scanBudget ~= nil then
        if BG.scanBudget <= 0 then return nil end
        BG.scanBudget = BG.scanBudget - 1
    end
    local tip = EnsureDpsTip()
    if not tip then return nil end
    BG.__dpsDepth = (BG.__dpsDepth or 0) + 1
    local out = {}
    local okScan = pcall(function()
        if tip.ClearLines then pcall(tip.ClearLines, tip) end
        if tip.SetOwner then pcall(tip.SetOwner, tip, UIParent, "ANCHOR_NONE") end
        local set = false
        if tip.SetHyperlink then set = pcall(tip.SetHyperlink, tip, "item:" .. tostring(id)) end
        if not set then return end
        local n = (tip.NumLines and tip:NumLines()) or 0
        local allKey = L["所有属性"]
        for i = 1, n do
            local fs = _G["DFBisDpsTipTextLeft" .. i]
            local t = (fs and fs.GetText) and fs:GetText() or nil
            if type(t) == "string" and t ~= "" then
                if type(allKey) == "string" and allKey ~= "" and string.find(t, allKey, 1, true) then
                    local nv = MatchStatNum(t, allKey)
                    if nv then
                        for _, k in ipairs({ "STRENGTH", "AGILITY", "INTELLECT", "SPIRIT", "STAMINA" }) do
                            out[k] = (out[k] or 0) + nv
                        end
                    end
                end
                for _, wk in ipairs(W_KEYS) do
                    local k, nm = wk[1], (wk[3] or wk[2])
                    if k ~= "WEAPON_DPS" and type(nm) == "string" and nm ~= "" then
                        local nv = MatchStatNum(t, nm)
                        if nv and nv > 0 then out[k] = (out[k] or 0) + nv end
                    end
                end
            end
        end
    end)
    BG.__dpsDepth = BG.__dpsDepth - 1
    if not okScan then return nil end
    tipStatCache[id] = next(out) and out or false
    if not next(out) then return nil end
    BG.__statCacheN = (BG.__statCacheN or 0) + 1
    if BG.__statCacheN > 2500 then
        for k in pairs(tipStatCache) do tipStatCache[k] = nil end
        BG.__statCacheN = 0
    end
    return out
end

function BG.RawStats(st)
    if type(st) ~= "table" then return nil end
    local out = {}
    local av = st.RESISTANCE0_NAME
    if type(av) == "number" and av > 0 then out.ARMOR = av end
    local alias = BG.RAW_ALIAS
    for sk, sv in pairs(st) do
        if type(sv) ~= "number" then
            local okn, nv = pcall(tonumber, sv)
            if okn then sv = nv end
        end
        local b = alias[sk]
        if b then
            if type(sv) == "number" then out[b] = (out[b] or 0) + sv end
        elseif sk == "RESISTANCE2_NAME" then
            if type(sv) == "number" and sv > 0 then out.FIRE_RESISTANCE = sv end
        elseif sk == "RESISTANCE3_NAME" then
            if type(sv) == "number" and sv > 0 then out.NATURE_RESISTANCE = sv end
        elseif sk == "RESISTANCE4_NAME" then
            if type(sv) == "number" and sv > 0 then out.FROST_RESISTANCE = sv end
        elseif sk == "RESISTANCE5_NAME" then
            if type(sv) == "number" and sv > 0 then out.SHADOW_RESISTANCE = sv end
        elseif sk == "RESISTANCE6_NAME" then
            if type(sv) == "number" and sv > 0 then out.ARCANE_RESISTANCE = sv end
        else
            b = StatBucket(sk)
            if b then
                if b == "SPELL_DAMAGE" then
                    if type(sv) == "number" then out.SPELL_DAMAGE_DONE = (out.SPELL_DAMAGE_DONE or 0) + sv end
                elseif type(sv) == "number" then
                    out[b] = sv
                end
            end
        end
    end
    for rk, pk in pairs(BG.RATING_TO_PCT) do
        local v = out[rk]
        if type(v) == "number" then
            out[rk] = nil
            out[pk] = (out[pk] or 0) + v / BG.RATING_PER_PCT[pk]
        end
    end
    if not next(out) then return nil end
    return out
end

BG.SCHOOL_STATS = {
    ARCANE_DAMAGE_DONE = true, FIRE_DAMAGE_DONE = true, FROST_DAMAGE_DONE = true,
    NATURE_DAMAGE_DONE = true, SHADOW_DAMAGE_DONE = true, HOLY_DAMAGE_DONE = true,
    ARCANE_SPELL_POWER = true, FIRE_SPELL_POWER = true, FROST_SPELL_POWER = true,
    NATURE_SPELL_POWER = true, SHADOW_SPELL_POWER = true, HOLY_SPELL_POWER = true,
}
BG.RACE_STAT = { [1] = { SPIRIT = 1.1 }, [6] = { STAMINA = 1.05 }, [7] = { INTELLECT = 1.05 } }
BG.RACE_GNOME_CLASSES = { mage = true, priest = true, warlock = true }
BG.RACE_HIT = { [3] = { m = 1, s = 1 } }

function BG.RaceId()
    if type(UnitRace) == "function" then
        local ok, _, _, rid = pcall(UnitRace, "player")
        if ok and type(rid) == "number" then return rid end
    end
    return nil
end

function BG.RaceHit()
    local id = BG.RaceId()
    return id and BG.RACE_HIT[id] or nil
end

function BG.RaceStatMult()
    local id = BG.RaceId()
    local m = id and BG.RACE_STAT[id]
    if not m then return nil end
    if id == 7 and not BG.RACE_GNOME_CLASSES[(BG.PlayerClassSlug and BG.PlayerClassSlug()) or BG.cls or ""] then return nil end
    return m
end

function BG.EffectScore(id, w, ctx)
    if not BG.SD or not BG.SD.effects or type(id) ~= "number" then return 0 end
    local ent = BG.SD.effects[id]
    if type(ent) ~= "table" then return 0 end
    local cls = string.upper((ctx and ctx.cls) or BG.cls or "")
    local spec = (ctx and ctx.spec) or BG.tspec
    local cm = ent[cls]
    local rec = cm and spec and cm[spec]
    if type(rec) ~= "table" then return 0 end
    local st = rec.s
    if ctx and ctx.offhand and type(rec.o) == "table" then st = rec.o end
    if type(st) ~= "table" then return 0 end
    local sum = 0
    for k, v in pairs(st) do
        local wv = w[k]
        if type(wv) == "number" and type(v) == "number" then sum = sum + v * wv end
    end
    if type(ent.scale) == "string" then
        local sc = BG.SD.scales and BG.SD.scales[ent.scale]
        local lv = BG.LevelNow()
        if type(sc) == "table" and lv < 60 then sum = sum * (sc[lv] or 0) end
    end
    return sum
end

function BG.ScoreOfStats(st, id, w, ctx)
    local sum = 0
    local school, schoolTop = 0, 0
    local rm = BG.RaceStatMult()
    if type(st) == "table" then
        for bkt, sv in pairs(st) do
            local wv = w[bkt]
            if type(wv) == "number" and type(sv) == "number" and sv > 0 then
                local v = sv
                if rm and rm[bkt] then v = v * rm[bkt] end
                if BG.SCHOOL_STATS[bkt] then
                    school = school + v * wv
                    if v > schoolTop then schoolTop = v end
                elseif ctx and bkt == "HIT_PCT" and ctx.hit1 then
                    local over = 0
                    if ctx.hit2 then
                        over = w.HIT_PCT_OVER
                        if type(over) ~= "number" then over = wv * BG.CAP_OVER_SHARE.hit end
                    end
                    sum = sum + BG.CapWorth(v, ctx.hitBase1 or 0, ctx.hit1, ctx.hitBase2 or 0, ctx.hit2, wv, over)
                elseif ctx and bkt == "EXPERTISE_PCT" and ctx.exp1 then
                    local over = 0
                    if ctx.exp2 then
                        over = w.EXPERTISE_PCT_OVER
                        if type(over) ~= "number" then over = wv * BG.CAP_OVER_SHARE.exp end
                    end
                    sum = sum + BG.CapWorth(v, ctx.expBase1 or 0, ctx.exp1, ctx.expBase2 or 0, ctx.exp2, wv, over)
                else
                    sum = sum + v * wv
                end
            end
        end
    end
    if school > 0 then
        local wTop = w.SPELL_POWER or 0
        if (w.SPELL_DAMAGE_DONE or 0) > wTop then wTop = w.SPELL_DAMAGE_DONE or 0 end
        for k in pairs(BG.SCHOOL_STATS) do
            local x = w[k] or 0
            if x > wTop then wTop = x end
        end
        local cap = wTop * schoolTop
        if school > cap then school = cap end
        sum = sum + school
    end
    if id then
        local sm = BG.__instStaticMemo
        if not sm then sm = {}; BG.__instStaticMemo = sm end
        local ent = sm[id]
        if ent == nil then
            local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
            local cid, sub, eq = false, false, false
            if type(fn) == "function" then
                local ok, _, _, _, e0, _, c0, s0 = pcall(fn, id)
                if ok and c0 ~= nil then
                    if s0 ~= nil then sub = s0 end
                    if e0 ~= nil then eq = e0 end
                    ent = { cid = cid, sub = sub, eq = eq }
                    sm[id] = ent
                end
            end
            if not ent then ent = { cid = cid, sub = sub, eq = eq } end
        end
        if ent.cid == 2 then
            local sub = ent.sub
            local k
            if ctx and ctx.offhand then
                if sub == 15 then k = "OH_DAGGER"
                elseif sub == 0 or sub == 7 then k = "OH_AXE_SWORD" end
            else
                if sub == 15 then k = "DAGGER"
                elseif sub == 8 then k = "TH_SWORD"
                elseif sub == 1 or sub == 6 then k = "TH_AXE" end
            end
            if k then
                local tv = w[k]
                if type(tv) == "number" then sum = sum + tv end
            end
        end
        sum = sum + BG.EffectScore(id, w, ctx)
    end
    ScanDps(id)
    local dps = dpsCache[id]
    if type(dps) ~= "number" and type(st) == "table" and type(st.DAMAGE_PER_SECOND) == "number" then
        dps = st.DAMAGE_PER_SECOND
    end
    if type(dps) == "number" then
        local dw = w.WEAPON_DPS or 0
        local sm2 = BG.__instStaticMemo
        local ent2 = sm2 and sm2[id]
        local eq = ent2 and ent2.eq or false
        if eq == "INVTYPE_RANGED" or eq == "INVTYPE_RANGEDRIGHT" or eq == "INVTYPE_THROWN" then
            dw = w.RANGED_DPS or 0
        end
        if ctx and ctx.offhand then
            local ow = w.OFFHAND_DPS
            if type(ow) ~= "number" or ow <= 0 then ow = dw * 0.5 end
            dw = ow
        end
        if dw > 0 then sum = sum + dps * dw end
    end
    local spd = BG.speedCache[id]
    if type(spd) == "number" then
        local ref, isTwo, isRanged = BG.SpeedWeaponInfo(id)
        if ref then
            local specKey = (BG.cls or "") .. ":" .. tostring((ctx and ctx.spec) or BG.tspec or "")
            local cfg = BG.SPEED_TABLE[specKey]
            local sw = cfg and cfg[1] or 0
            if BG.cls == "hunter" and not isRanged then sw = 0 end
            if sw ~= 0 then
                local r = ref
                if cfg and cfg[2] then r = cfg[2] end
                if specKey == "shaman:enh" and isTwo then r = 3.3 end
                sum = sum + (spd - r) * 10 * sw
            end
        end
    end
    return sum
end

function BG.StatlessArmor(st)
    if type(st) ~= "table" then return false end
    if st.ARMOR == nil then return false end
    for k in pairs(st) do
        if k ~= "ARMOR" then return false end
    end
    return true
end

BG.liveStat = {}

function BG.StatsFromLink(link)
    if type(link) ~= "string" or link == "" then return nil end
    local c = BG.liveStat[link]
    if c ~= nil then return c end
    local fn = _G.C_Item and _G.C_Item.GetItemStats
    if type(fn) ~= "function" then return nil end
    local ok, st = pcall(fn, link)
    if not ok then return nil end
    local out = BG.RawStats(st)
    if not out then return nil end
    BG.liveStatN = (BG.liveStatN or 0) + 1
    if BG.liveStatN > 400 then
        for k in pairs(BG.liveStat) do BG.liveStat[k] = nil end
        BG.liveStatN = 0
    end
    BG.liveStat[link] = out
    return out
end

local function ItemStatsOf(id)
    local link
    if DG.ItemLink then
        local ok, l = pcall(DG.ItemLink, id)
        if ok then link = l end
    end
    local fn = GetItemStats or (C_Item and C_Item.GetItemStats)
    if type(fn) == "function" and type(link) == "string" and link ~= "" then
        local ok, st = pcall(fn, link)
        if ok and type(st) == "table" then
            statSeen[id] = true
            local out = BG.RawStats(st)
            if out then
                if statCache[id] == nil then BG.__statsGen = (BG.__statsGen or 0) + 1 end
                statCache[id] = out
                if BG.__statMiss then BG.__statMiss[id] = nil end
                return out
            end
        end
    end
    local out = ScanStatsTip(id)
    if out then
        if statCache[id] == nil then BG.__statsGen = (BG.__statsGen or 0) + 1 end
        statCache[id] = out
        if BG.__statMiss then BG.__statMiss[id] = nil end
    elseif tipStatCache[id] == false then
        local sm = BG.__statMiss
        if not sm then sm = {}; BG.__statMiss = sm end
        sm[id] = true
    end
    return out
end

local function StatsKnown(id)
    if statSeen[id] or tipStatCache[id] ~= nil or dpsCache[id] ~= nil or dpsMiss[id] then
        return true
    end
    local fn = DG and DG.ItemInfo
    if type(fn) == "function" then
        local ok, v = pcall(fn, id)
        if ok and v ~= nil then return true end
    end
    return false
end

BG.HIT_CAPS = { melee = 8, ranged = 8, spell = 17, white = 27 }
BG.EXP_CAPS = { dodge = 6.5, parry = 14 }
BG.CAP_OVER_SHARE = { hit = 0.5, exp = 0.6 }
BG.SPEC_CAPS = {
    ["warrior:arms"] = { hit = { "melee" }, exp = { "dodge" } },
    ["warrior:fury"] = { hit = { "melee", "white" }, exp = { "dodge" } },
    ["warrior:prot"] = { hit = { "melee" }, exp = { "dodge", "parry" } },
    ["paladin:prot"] = { hit = { "melee", "spell" }, exp = { "dodge", "parry" } },
    ["paladin:ret"] = { hit = { "melee", "spell" }, exp = { "dodge" } },
    ["hunter:bm"] = { hit = { "ranged" }, exp = { "dodge" } },
    ["hunter:mm"] = { hit = { "ranged" }, exp = { "dodge" } },
    ["hunter:surv"] = { hit = { "ranged" } },
    ["rogue:assa"] = { hit = { "melee", "white" }, exp = { "dodge" } },
    ["rogue:combat"] = { hit = { "melee", "white" }, exp = { "dodge" } },
    ["rogue:sub"] = { hit = { "melee", "white" }, exp = { "dodge" } },
    ["priest:shadow"] = { hit = { "spell" } },
    ["shaman:ele"] = { hit = { "spell" } },
    ["shaman:enh"] = { hit = { "melee", "spell" }, exp = { "dodge" } },
    ["mage:arcane"] = { hit = { "spell" } },
    ["mage:fire"] = { hit = { "spell" } },
    ["mage:frost"] = { hit = { "spell" } },
    ["warlock:affli"] = { hit = { "spell" } },
    ["warlock:demo"] = { hit = { "spell" } },
    ["warlock:destro"] = { hit = { "spell" } },
    ["druid:balance"] = { hit = { "spell" } },
    ["druid:cat"] = { hit = { "melee" }, exp = { "dodge" } },
    ["druid:bear"] = { hit = { "melee" }, exp = { "dodge", "parry" } },
}

function BG.CapWorth(h, b1, c1, b2, c2, below, over)
    if h <= 0 or type(c1) ~= "number" then return 0 end
    local r1 = math.max(0, math.min(h, c1 - (b1 or 0)))
    if type(c2) ~= "number" or c2 <= c1 then
        return r1 * below + (h - r1) * (over or 0)
    end
    local r2 = math.max(0, math.min(h, c2 - (b2 or 0)))
    if r2 >= r1 then
        return r1 * below + (r2 - r1) * (over or 0)
    end
    return r2 * below + (r1 - r2) * math.max(0, below - (over or 0))
end

function BG.CapKinds(kinds, caps, base, tal, race)
    local list = {}
    for i = 1, #(kinds or {}) do
        local k = kinds[i]
        local c = caps[k]
        if type(c) == "number" then
            local t = type(tal) == "table" and (tal[k] or 0) or 0
            local r = 0
            if type(race) == "table" then r = (k == "spell") and (race.s or 0) or (race.m or 0) end
            list[#list + 1] = { cap = c, base = (base or 0) + t + r }
        end
    end
    table.sort(list, function(a, b) return a.cap < b.cap end)
    return list[1], list[2]
end

function BG.GearCapTotals()
    local fn = GetInventoryItemID or (C_Item and C_Item.GetInventoryItemID)
    if type(fn) ~= "function" then return { hit = 0, exp = 0 } end
    local ids = {}
    for s = 1, 19 do
        local ok, id = pcall(fn, "player", s)
        if ok and type(id) == "number" and id > 0 then ids[#ids + 1] = id end
    end
    local key = table.concat(ids, ",")
    local c = BG.__capTotals
    if c and c.key == key then return c end
    local hit, exp = 0, 0
    for i = 1, #ids do
        local st = statCache[ids[i]] or ItemStatsOf(ids[i])
        if type(st) == "table" then
            hit = hit + (st.HIT_PCT or 0)
            exp = exp + (st.EXPERTISE_PCT or 0)
        end
    end
    c = { key = key, hit = hit, exp = exp }
    BG.__capTotals = c
    return c
end

function BG.CapCtx(cls, specKey, slot, baseId, baseSt, base2Id, base2St)
    local ctx = { cls = cls, offhand = (slot == "off-hand"), spec = specKey }
    local key = (cls or "") .. ":" .. tostring(specKey or "")
    local spec = BG.SPEC_CAPS[key]
    if spec and BG.LevelNow() >= 60 then
        local bst = baseSt
        if bst == nil and type(baseId) == "number" then bst = statCache[baseId] or ItemStatsOf(baseId) end
        local bst2 = base2St
        if bst2 == nil and type(base2Id) == "number" then bst2 = statCache[base2Id] or ItemStatsOf(base2Id) end
        local bh = (type(bst) == "table" and (bst.HIT_PCT or 0) or 0) + (type(bst2) == "table" and (bst2.HIT_PCT or 0) or 0)
        local be = (type(bst) == "table" and (bst.EXPERTISE_PCT or 0) or 0) + (type(bst2) == "table" and (bst2.EXPERTISE_PCT or 0) or 0)
        local tot = BG.GearCapTotals()
        local rh = BG.RaceHit()
        local th = BG.SD and BG.SD.talentHit and BG.SD.talentHit[key] or nil
        local te = BG.SD and BG.SD.talentExp and BG.SD.talentExp[key] or 0
        local h1, h2 = BG.CapKinds(spec.hit, BG.HIT_CAPS, (tot.hit or 0) - bh, th, rh)
        local e1, e2 = BG.CapKinds(spec.exp, BG.EXP_CAPS, (tot.exp or 0) - be + (te or 0), nil, rh)
        if h1 then ctx.hit1, ctx.hitBase1 = h1.cap, h1.base end
        if h2 then ctx.hit2, ctx.hitBase2 = h2.cap, h2.base end
        if e1 then ctx.exp1, ctx.expBase1 = e1.cap, e1.base end
        if e2 then ctx.exp2, ctx.expBase2 = e2.cap, e2.base end
    end
    ctx.sig = (ctx.offhand and "o" or "m") .. "1:" .. tostring(ctx.hitBase1) .. ":" .. tostring(ctx.hitBase2) .. ":" .. tostring(ctx.expBase1) .. ":" .. tostring(ctx.expBase2) .. ":" .. tostring(ctx.hit1) .. ":" .. tostring(ctx.hit2) .. ":" .. tostring(ctx.exp1) .. ":" .. tostring(ctx.exp2)
    return ctx
end

function BG.SetCounts()
    local fn = GetInventoryItemID or (C_Item and C_Item.GetInventoryItemID)
    if type(fn) ~= "function" then return nil end
    if not (BG.SD and BG.SD.setOf) then return nil end
    local counts = {}
    for s = 1, 19 do
        local ok, id = pcall(fn, "player", s)
        if ok and type(id) == "number" and id > 0 then
            local sid = BG.SD.setOf[id]
            if sid then counts[sid] = (counts[sid] or 0) + 1 end
        end
    end
    return counts
end

function BG.SetScore(cls, spec, w, counts)
    if not (BG.SD and BG.SD.sets) then return 0 end
    local ucls = string.upper(cls or "")
    local sum = 0
    for sid, n in pairs(counts) do
        local set = BG.SD.sets[sid]
        local cm = set and set[ucls]
        local tm = cm and spec and cm[spec]
        if tm then
            local best, bestK = nil, 0
            for pieces, st in pairs(tm) do
                if pieces <= n and pieces > bestK then bestK = pieces; best = st end
            end
            if best then
                for k, v in pairs(best) do
                    local wv = w[k]
                    if type(wv) == "number" then sum = sum + v * wv end
                end
            end
        end
    end
    return sum
end

function BG.SetDelta(cls, spec, w, baseId, candId, base2Id)
    if BG.LevelNow() < 60 then return 0 end
    local counts = BG.SetCounts()
    if not counts then return 0 end
    local bs = type(baseId) == "number" and BG.SD.setOf[baseId] or nil
    if bs and counts[bs] then counts[bs] = counts[bs] - 1 end
    local bs2 = type(base2Id) == "number" and BG.SD.setOf[base2Id] or nil
    if bs2 and counts[bs2] then counts[bs2] = counts[bs2] - 1 end
    local before = BG.SetScore(cls, spec, w, counts)
    local cs = type(candId) == "number" and BG.SD.setOf[candId] or nil
    if cs then counts[cs] = (counts[cs] or 0) + 1 end
    return BG.SetScore(cls, spec, w, counts) - before
end

function BG.WeightSig(w)
    if type(w) ~= "table" then return "0" end
    local t = {}
    for k, v in pairs(w) do
        if type(v) == "number" and v ~= 0 then t[#t + 1] = k .. "=" .. tostring(v) end
    end
    table.sort(t)
    return table.concat(t, ",")
end

local function ItemScore(id, w, link, ctx)
    if not id then return nil end
    local ctxSig = (ctx and ctx.sig) or "-"
    local ctxSpec = (ctx and ctx.spec) or BG.tspec or ""
    local memo = BG.__scKeyM
    local k
    if memo and memo.w == w and memo.dg == dpsGen
        and memo.cls == BG.cls and memo.ctxSpec == ctxSpec and memo.ctxSig == ctxSig then
        k = memo.k
    else
        k = tostring(BG.cls or "") .. ":" .. ctxSpec .. ":" .. dpsGen .. ":"
            .. ctxSig .. ":" .. BG.WeightSig(w)
        BG.__scKeyM = { w = w, dg = dpsGen, cls = BG.cls, ctxSpec = ctxSpec, ctxSig = ctxSig, k = k }
    end
    if scoreKey ~= k then
        local map = BG.__scCaches
        if not map then map = {}; BG.__scCaches = map end
        local bucket = map[k]
        if type(bucket) ~= "table" then
            local cnt = 0
            for _ in pairs(map) do cnt = cnt + 1 end
            if cnt >= 16 then for mk in pairs(map) do map[mk] = nil end end
            bucket = {}
            map[k] = bucket
        end
        scoreCache, scoreKey = bucket, k
    end
    if type(link) == "string" then
        local lst = BG.StatsFromLink(link)
        if lst and not BG.StatlessArmor(lst) then
            local lsum = BG.ScoreOfStats(lst, id, w, ctx)
            if lsum > 0 then return lsum end
        end
    end
    local v = scoreCache[id]
    if v ~= nil then
        if v == false then return nil end
        return v
    end
    local st = ItemStatsOf(id)
    if st == nil then
        local sm = BG.__statMiss
        if sm and sm[id] then scoreCache[id] = false end
        return nil
    end
    if BG.StatlessArmor(st) then scoreCache[id] = false; return nil end
    local sum = BG.ScoreOfStats(st, id, w, ctx)
    if sum <= 0 then scoreCache[id] = false; return nil end
    scoreCache[id] = sum
    return sum
end
BG.ClearScoreCache = function() scoreCache, scoreKey = {}, nil; BG.__scCaches = nil; BG.__scKeyM = nil; BG.__statsGen = (BG.__statsGen or 0) + 1 end

local W_ICONS = {
    "Interface\\Icons\\Trade_Engineering", "Interface\\Icons\\INV_Misc_Gear_01",
    "Interface\\Icons\\INV_Misc_PocketWatch_01", "Interface\\Icons\\INV_Jewelry_Talisman_01",
    "Interface\\Icons\\INV_Misc_Gem_01", "Interface\\Icons\\INV_Misc_Book_01",
    "Interface\\Icons\\Ability_Warrior_DefensiveStance", "Interface\\Icons\\INV_Misc_QuestionMark",
}
local C_RED_W = { 0.85, 0.3, 0.3 }

local function DB()
    local s = ns.GearDB().bis
    if not s then
        s = { plans = {} }
        ns.GearDB().bis = s
    end
    if not s.plans then s.plans = {} end
    return s
end

local function MigrateSchemeWeights(w)
    local out = {}
    if type(w) ~= "table" then return out end
    for k, v in pairs(w) do
        local nk = BG.RATING_TO_PCT[k]
        if nk and type(v) == "number" then
            out[nk] = v * BG.RATING_PER_PCT[nk]
        elseif (k == "ARMOR" or k == "ARMOR_BONUS") and type(v) == "number" then
            out[k] = v * BG.ARMOR_SCALE
        else
            out[k] = v
        end
    end
    return out
end
BG.MigrateSchemeWeights = MigrateSchemeWeights

local function LoadWeightPrefs()
    local s = DB()
    local list = s.wSchemes
    BG.wSchemes = {}
    if type(list) == "table" then
        for _, sch in ipairs(list) do
            if type(sch) == "table" and type(sch.name) == "string" and type(sch.w) == "table" then
                BG.wSchemes[#BG.wSchemes + 1] = { name = sch.name, icon = sch.icon, w = MigrateSchemeWeights(sch.w) }
            end
        end
    end
    local a = tonumber(s.wActive)
    BG.wActive = (a and BG.wSchemes[a]) and a or nil
    local r = s.wRole
    BG.wRole = (type(r) == "string" and r ~= "") and r or nil
    local ts = s.tSpec
    BG.__tspecSV = (type(ts) == "string" and ts ~= "") and ts or nil
    BG.wBind = {}
    if type(s.wBind) == "table" then
        for k, v in pairs(s.wBind) do
            local n = tonumber(v)
            if type(k) == "string" and k ~= "" and n and BG.wSchemes[n] then
                BG.wBind[k] = n
            end
        end
    end
end

local function SaveWeightPrefs()
    local s = DB()
    local list = {}
    for _, sch in ipairs(BG.wSchemes or {}) do
        list[#list + 1] = { name = sch.name, icon = sch.icon, w = sch.w }
    end
    s.wSchemes = list
    s.wActive = BG.wActive
    s.wRole = BG.wRole
    s.tSpec = BG.tspec
    local wb = {}
    for k, v in pairs(BG.wBind or {}) do
        if type(k) == "string" and k ~= "" and v then wb[k] = v end
    end
    s.wBind = wb
end

local function BumpWeights()
    BG.wGen = (BG.wGen or 0) + 1
    if ns.BagArrow then ns.BagArrow.Revalidate() end
    if BG.built and BG.usingPlan == nil and BG.autoPlan then
        BG.UseAutoPlan(BG.autoPlan)
    end
end

local function EffWeights()
    local idx = nil
    if BG.tspec and BG.wBind and BG.wBind[BG.tspec] then
        idx = BG.wBind[BG.tspec]
    end
    if idx == nil and BG.wActive then idx = BG.wActive end
    local sch = idx and BG.wSchemes and BG.wSchemes[idx] or nil
    if sch and type(sch.w) == "table" then
        local w = SpecWeights(BG.cls, BG.spec)
        for _, wk in ipairs(W_KEYS) do
            local k = wk[1]
            local v = sch.w[k]
            if type(v) == "number" then w[k] = v end
        end
        return w
    end
    return SpecWeights(BG.cls, BG.spec)
end

BG.EffWeights = EffWeights

function BG.ParseWeightString(str)
    local w = {}
    if type(str) ~= "string" then return w end
    local oldFmt = false
    for _, k in ipairs({ "CRIT_RATING", "HIT_RATING", "HASTE_RATING", "EXPERTISE_RATING", "DODGE_RATING", "PARRY_RATING", "BLOCK_RATING" }) do
        if string.find(str, k, 1, true) then oldFmt = true break end
    end
    for key, val in string.gmatch(str, "([%a_]+)%s*=%s*([%-%d%.]+)") do
        local v = tonumber(val)
        if v then
            local mk
            for _, wk in ipairs(W_KEYS) do
                if key == wk[1] or key == wk[2] then
                    mk = wk[1]
                    break
                end
            end
            if not mk then
                local up = string.upper(key)
                local nk = BG.RATING_TO_PCT[up]
                if nk then
                    mk = nk
                    v = v * BG.RATING_PER_PCT[nk]
                else
                    for _, wk in ipairs(W_KEYS) do
                        if up == wk[1] then
                            mk = wk[1]
                            break
                        end
                    end
                end
            end
            if mk then
                if oldFmt and (mk == "ARMOR" or mk == "ARMOR_BONUS") then v = v * BG.ARMOR_SCALE end
                if v < 0 then
                    v = 0
                elseif v > 500 then
                    v = 500
                end
                w[mk] = v
            end
        end
    end
    return w
end

function BG.WeightExportString(sch)
    local name = (sch and sch.name) or L["方案"]
    local parts = {}
    for _, wk in ipairs(W_KEYS) do
        local v = (sch and sch.w and sch.w[wk[1]]) or 0
        parts[#parts + 1] = format("%s=%.2f", wk[1], v)
    end
    return format("Pawn: v1: \"%s\": %s", name, table.concat(parts, ", "))
end

local function MakeWeightIcon(parent, size)
    local bt = CreateFrame("Button", nil, parent)
    bt:SetSize(size, size)
    bt.tex = bt:CreateTexture(nil, "ARTWORK")
    bt.tex:SetAllPoints()
    bt.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bt.tex) end
    bt.hi = bt:CreateTexture(nil, "HIGHLIGHT")
    bt.hi:SetAllPoints()
    bt.hi:SetColorTexture(1, 1, 1, 0.15)
    MakeOutline(bt, Unpack(C_GOLD))
    return bt
end

local wdlg = nil
local function EnsureWeightDialog()
    if wdlg then return wdlg end
    local host = ns.MainFrame or UIParent
    local popup = CreateFrame("Frame", "DungeonsForever_BisWeightDlg", host, "BackdropTemplate")
    popup:SetSize(300, 174)
    popup:SetFrameStrata("FULLSCREEN_DIALOG")
    popup:SetMovable(true)
    popup:EnableMouse(true)
    popup:SetClampedToScreen(true)
    popup:SetPoint("CENTER", host, "CENTER", 0, 0)
    popup:Hide()
    if ns.hui and ns.hui.SkinPopup then ns.hui.SkinPopup(popup, 8) end
    if ns.hui and ns.hui.SkinShadow then ns.hui.SkinShadow(popup) end
    local titleBar = CreateFrame("Frame", nil, popup)
    titleBar:SetPoint("TOPLEFT", popup, "TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", popup, "TOPRIGHT", 0, 0)
    titleBar:SetHeight(30)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() popup:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() popup:StopMovingOrSizing() end)
    local title = MakeFS(titleBar, 16, C_WHITE, "LEFT")
    title:SetPoint("LEFT", titleBar, "LEFT", 8, 0)
    local nl = MakeFS(popup, 14, C_TEXT, "LEFT")
    nl:SetPoint("TOPLEFT", popup, "TOPLEFT", 8, -40)
    nl:SetText(L["名称："])
    local edit = ns.CreateEditBox and ns.CreateEditBox(popup, 190) or nil
    if edit then edit:SetPoint("LEFT", nl, "RIGHT", 6, 0) end
    local il = MakeFS(popup, 14, C_TEXT, "LEFT")
    il:SetPoint("TOPLEFT", popup, "TOPLEFT", 8, -72)
    il:SetText(L["图标："])
    local icons = {}
    for i, tex in ipairs(W_ICONS) do
        local bt = MakeWeightIcon(popup, 28)
        bt:SetPoint("TOPLEFT", popup, "TOPLEFT", 8 + (i - 1) * 32, -92)
        bt.tex:SetTexture(tex)
        bt.icon = tex
        bt:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            wdlg.picked = self.icon
            for _, ob in ipairs(icons) do SetOutline(ob, ob.icon == wdlg.picked) end
        end)
        icons[i] = bt
    end
    local hint = MakeFS(popup, 14, C_RED_W, "LEFT")
    hint:SetPoint("TOPLEFT", popup, "TOPLEFT", 8, -130)
    hint:Hide()
    local ok = NewButton(popup, L["确定"], 84, 24, 14)
    ok:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -8, -8)
    ok:SetScript("OnClick", function()
        ns.PlaySound(1)
        local name = string.match(wdlg.edit and wdlg.edit:GetText() or "", "^%s*(.-)%s*$")
        if name == "" then
            wdlg.hint:SetText(L["请先填写方案名称"])
            wdlg.hint:Show()
            return
        end
        if wdlg.mode == "new" then
            if #(BG.wSchemes or {}) >= W_SCHEME_MAX - 1 then
                wdlg.hint:SetText(L["方案数量已达上限（最多 5 个）"])
                wdlg.hint:Show()
                return
            end
            local base = EffWeights()
            local w = {}
            for _, wk in ipairs(W_KEYS) do w[wk[1]] = base[wk[1]] or 0 end
            BG.wSchemes[#BG.wSchemes + 1] = { name = name, icon = wdlg.picked, w = w }
            BG.wActive = #BG.wSchemes
        else
            local sch = BG.wSchemes[wdlg.idx]
            if sch then
                sch.name = name
                sch.icon = wdlg.picked
            end
        end
        BumpWeights()
        SaveWeightPrefs()
        wdlg.popup:Hide()
        if BG.SyncWeightModal then BG.SyncWeightModal() end
        BG.RequestRender()
    end)
    local back = NewButton(popup, L["返回"], 84, 24, 14)
    back:SetPoint("RIGHT", ok, "LEFT", -8, 0)
    back:SetScript("OnClick", function() ns.PlaySound(1); wdlg.popup:Hide() end)
    wdlg = { popup = popup, title = title, edit = edit, icons = icons, hint = hint, picked = W_ICONS[1] }
    return wdlg
end

local function OpenWeightDialog(mode, idx)
    EnsureWeightDialog()
    if not wdlg then return end
    wdlg.mode = mode
    wdlg.idx = idx
    wdlg.hint:Hide()
    if mode == "edit" then
        local sch = BG.wSchemes and BG.wSchemes[idx] or nil
        if not sch then return end
        wdlg.title:SetText(L["重命名方案"])
        wdlg.edit:SetText(sch.name or "")
        wdlg.picked = sch.icon or W_ICONS[1]
    else
        wdlg.title:SetText(L["添加评分方案"])
        wdlg.edit:SetText("")
        wdlg.picked = W_ICONS[1]
    end
    if wdlg.edit then ns.FocusEdit(wdlg.edit) end
    for _, ob in ipairs(wdlg.icons) do SetOutline(ob, ob.icon == wdlg.picked) end
    wdlg.popup:Show()
end

local function WeightSchemeMenu(owner, idx)
    local items = {
        { text = L["应用此方案"], func = function()
            BG.wActive = idx
            BumpWeights()
            SaveWeightPrefs()
            if BG.SyncWeightModal then BG.SyncWeightModal() end
            BG.RequestRender()
        end },
        { text = L["重命名 / 更换图标"], func = function() OpenWeightDialog("edit", idx) end },
        { text = L["删除方案"], func = function()
            table.remove(BG.wSchemes, idx)
            if BG.wActive == idx then
                BG.wActive = nil
            elseif BG.wActive and BG.wActive > idx then
                BG.wActive = BG.wActive - 1
            end
            if BG.wBind then
                for k, v in pairs(BG.wBind) do
                    if v == idx then
                        BG.wBind[k] = nil
                    elseif v > idx then
                        BG.wBind[k] = v - 1
                    end
                end
            end
            BumpWeights()
            SaveWeightPrefs()
            if BG.SyncWeightModal then BG.SyncWeightModal() end
            BG.RequestRender()
        end },
    }
    ns.hui.ShowMenu(items, { owner = owner })
end

BG.LOOT_REV = 3

BG.LOC_SLOT = {
    INVTYPE_HEAD = "head", INVTYPE_NECK = "neck", INVTYPE_SHOULDER = "shoulder",
    INVTYPE_CLOAK = "back", INVTYPE_CHEST = "chest", INVTYPE_ROBE = "chest",
    INVTYPE_WRIST = "wrist", INVTYPE_HAND = "hands", INVTYPE_WAIST = "waist",
    INVTYPE_LEGS = "legs", INVTYPE_FEET = "feet", INVTYPE_FINGER = "finger",
    INVTYPE_TRINKET = "trinket", INVTYPE_WEAPON = "main-hand", INVTYPE_2HWEAPON = "two-hand",
    INVTYPE_WEAPONMAINHAND = "main-hand", INVTYPE_WEAPONOFFHAND = "off-hand",
    INVTYPE_HOLDABLE = "off-hand", INVTYPE_SHIELD = "shield",
    INVTYPE_RANGED = "ranged", INVTYPE_RELIC = "relic",
}

local SLOT_GEAR = {
    head = { "Head" }, neck = { "Neck" }, shoulder = { "Shoulder" },
    back = { "Back" }, chest = { "Chest" }, wrist = { "Wrist" },
    hands = { "Hands" }, waist = { "Waist" }, legs = { "Legs" }, feet = { "Feet" },
    finger = { "Finger" }, trinket = { "Trinket" },
    shirt = { "Shirt" }, tabard = { "Tabard" },
    ["two-hand"] = { "Two-Hand" }, ["main-hand"] = { "One-Hand", "Main Hand" },
    ["off-hand"] = { "Off Hand", "Held In Off-hand", "Shield" },
    ["shield"] = { "Shield" },
    ["off-wep"] = { "One-Hand", "Off Hand" },
    ranged = { "Ranged", "Thrown", "Relic" },
}

BG.SLOT_GEAR_NAMES = {}

do
    local slots = ns.GearSlots
    if type(slots) ~= "table" then slots = {} end
    for i = 1, #slots do
        if type(slots[i]) == "string" and slots[i] ~= "" then
            BG.SLOT_GEAR_NAMES[i - 1] = { slots[i] }
        end
    end
    for key, list in pairs(SLOT_GEAR) do
        if type(list) == "table" then
            for i = 1, #list do
                local nm = list[i]
                local found = false
                for k = 0, 63 do
                    local g = BG.SLOT_GEAR_NAMES[k]
                    if g and g[1] == nm then found = true break end
                end
                if not found then
                    BG.SLOT_GEAR_NAMES[64] = BG.SLOT_GEAR_NAMES[64] or {}
                    BG.SLOT_GEAR_NAMES[64][#BG.SLOT_GEAR_NAMES[64] + 1] = nm
                end
            end
        end
    end
end

local USABLE = {
    warrior = { armor = { 1, 2, 3, 4 },
                weapon = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 13, 15, 16, 18 },
                shield = true },
    paladin = { armor = { 1, 2, 3, 4 }, weapon = { 0, 1, 4, 5, 6, 7, 8 },
                shield = true, relic = { 7 } },
    hunter = { armor = { 1, 2, 3 },
               weapon = { 0, 1, 2, 3, 6, 7, 8, 10, 13, 15, 16, 18 } },
    rogue = { armor = { 1, 2 }, weapon = { 0, 2, 3, 4, 7, 13, 15, 16, 18 } },
    priest = { armor = { 1 }, weapon = { 4, 10, 15, 19 } },
    mage = { armor = { 1 }, weapon = { 7, 10, 15, 19 } },
    warlock = { armor = { 1 }, weapon = { 7, 10, 15, 19 } },
    druid = { armor = { 1, 2 }, weapon = { 4, 5, 6, 10, 13, 15 }, relic = { 8 } },
    shaman = { armor = { 1, 2, 3 }, weapon = { 0, 1, 4, 5, 10, 13, 15 },
               shield = true, relic = { 9 } },
}

function BG.ArmorKey()
    return (BG.cls or "") .. ":" .. (BG.tspec or "")
end

function BG.ArmorDefaultSet(cls)
    cls = cls or BG.cls
    local t = USABLE[cls]
    local out = {}
    if t and t.armor then
        for _, u in ipairs(t.armor) do out[u] = true end
    end
    if not next(out) then out[1] = true end
    return out
end

function BG.ArmorMask(sel)
    sel = sel or (BG.EnsureArmorSel and BG.EnsureArmorSel()) or BG.bwArmorSel
    local m = 0
    for u = 1, 4 do if sel and sel[u] then m = m + (2 ^ (u - 1)) end end
    return m
end

function BG.EnsureArmorSel()
    local key = BG.ArmorKey()
    if BG.bwArmorSel and BG.bwArmorSelKey == key then return BG.bwArmorSel end
    local s = DB()
    local map = s.fArmorSel
    local sel
    if type(map) == "table" and map[key] ~= nil then
        local m = tonumber(map[key]) or 0
        sel = {}
        for u = 1, 4 do
            if math.floor(m / (2 ^ (u - 1))) % 2 == 1 then sel[u] = true end
        end
    else
        sel = BG.ArmorDefaultSet(BG.cls)
    end
    BG.bwArmorSel = sel
    BG.bwArmorSelKey = key
    return sel
end

function BG.OneHandOnly()
    if not BG.tspec or BG.tspec ~= "prot" then return false end
    return BG.cls == "warrior" or BG.cls == "paladin"
end

function BG.OneOnlyShown()
    return BG.cls == "hunter"
        or (BG.cls == "warrior" and (BG.tspec == "arms" or BG.tspec == "fury"))
end

function BG.OneOnlyLock()
    return BG.fOneHand == true and BG.fOneOnly == true and BG.OneOnlyShown()
end

function BG.OneOnly()
    return BG.OneHandOnly() or BG.OneOnlyLock()
end

local function InList(list, v)
    for i = 1, #list do if list[i] == v then return true end end
    return false
end

BG.ARMOR_TOP = { warrior = 4, paladin = 4, druid = 2 }
BG.ARMOR_TOP_MIN_LV = { [4] = 40 }
BG.ARMOR_SLOTS = { Head = true, Shoulder = true, Chest = true, Wrist = true,
                   Hands = true, Waist = true, Legs = true, Feet = true }

local function ClassWear(cls, c, u, specKey, slotName, lv)
    local t = USABLE[cls]
    if not t then return true end
    if c == 2 then return InList(t.weapon, u) end
    if c == 4 then
        if u == nil or u == 0 or u == 5 then return true end
        if u == 6 then return t.shield and true or false end
        if u >= 1 and u <= 4 then
            if BG.EnsureArmorSel then BG.EnsureArmorSel() end
            local sel = BG.bwArmorSel
            if sel then return sel[u] == true end
            return InList(t.armor, u)
        end
        if t.relic then return InList(t.relic, u) end
        return false
    end
    return true
end

local CLS_BIT = { warrior = 1, paladin = 2, hunter = 4, rogue = 8, priest = 16,
                  dk = 32, deathknight = 32, shaman = 64, mage = 128,
                  warlock = 256, monk = 512, druid = 1024 }
local function ClsOK(id)
    local m = ns.GearCls and ns.GearCls[id]
    local b = CLS_BIT[BG.cls]
    if m and b and bit.band(m, b) == 0 then return false end
    local gc = ns.GearCatalog
    local qcl = gc and gc.QuestClass and gc.QuestClass(id)
    if qcl ~= nil then return qcl == b end
    return true
end

local catItems, catKey = nil, nil

local function EnsureCatalog()
    local gm = ns.GearModule
    if gm and gm.catalog then return gm.catalog end
    local gc = ns.GearCatalog
    if not gc or not gc.Ensure() then return nil end
    local desc = BG.__catDesc
    if desc and desc.n == gc.Count() and desc.gc == gc then return desc end
    desc = { __desc = true, n = gc.Count(), gc = gc }
    BG.__catDesc = desc
    return desc
end
local function CatRowsFor(rkey)
    if BG.EnsureArmorSel then BG.EnsureArmorSel() end
    ns.__yslice()
    local cap = UsableCap and UsableCap() or 60
    local __am0 = _G.DF_PROBE and debugprofilestop()
    local key = rkey .. ":" .. tostring(cap) .. ":" .. BG.cls .. ":" .. tostring(BG.instGen or 0)
        .. ":" .. tostring(BG.tspec or "") .. ":" .. tostring(BG.ArmorMask())
        .. ":" .. tostring(BG.LOOT_REV)
    if _G.DF_PROBE and __am0 then local __d = debugprofilestop() - __am0; if __d > (_G.DF_PROBE.armorMaskMax or 0) then _G.DF_PROBE.armorMaskMax = __d end end
    local cMap = BG.__catCache
    if cMap and type(cMap[key]) == "table" then
        catItems, catKey = cMap[key], key
        return catItems
    end
    if catKey == key and type(catItems) == "table" then return catItems end
    local slots = SLOT_GEAR[rkey]
    local out = {}
    _G.DF_SECDISP = "catEnsure"
    local __ec0 = _G.DF_PROBE and debugprofilestop()
    local cat = EnsureCatalog()
    if _G.DF_PROBE and __ec0 then local __d = debugprofilestop() - __ec0; if __d > (_G.DF_PROBE.ensureCatMax or 0) then _G.DF_PROBE.ensureCatMax = __d end end
    ns.__yslice()
    _G.DF_SECDISP = "catBucket"
    if cat and slots then
        local gc = ns.GearCatalog
        _G.DF_SECDISP = "catLoop"
        local __ci2 = 0
        local __cl0 = _G.DF_PROBE and debugprofilestop()
        for si = 1, #slots do
            local slotName = slots[si]
            local b = gc and gc.SlotClassItems and gc.SlotClassItems(slotName, BG.cls)
            if b then
                for i = 1, #b do
                    __ci2 = __ci2 + 1
                    if __ci2 % 32 == 1 then ns.__yslice() end
                    if _G.DF_PROBE and __cl0 then
                        local __el = debugprofilestop() - __cl0
                        if __el > (_G.DF_PROBE.catElapsedMax or 0) then _G.DF_PROBE.catElapsedMax = __el; _G.DF_PROBE.catElapsedAt = __ci2 end
                    end
                    local r = b[i]
                    if type(r) == "number" then r = ns.GearModule and ns.GearModule.MakeRow(r) or nil end
                    if r and ClassWear(BG.cls, r.c, r.u, BG.tspec, r.s, cap) and ClsOK(r.id)
                        and (r.req or 0) <= cap then
                        out[#out + 1] = r
                    end
                end
            end
        end
        _G.DF_SECDISP = "catAfter"
    end
    if cat and slots and BG.LootSlotIds then
        local lb = BG.LootSlotIds()
        local gm = ns.GearModule
        for si = 1, #slots do
            local ids = lb.slot[slots[si]]
            if type(ids) == "table" then
                for i = 1, #ids do
                    if i % 32 == 1 then ns.__yslice() end
                    local pid = ids[i]
                    if BG.LootPack then BG.LootPack(pid) end
                    local pack = BG.__packCache and BG.__packCache[pid]
                    local r = gm and gm.MakeRow and gm.MakeRow(pid, pack) or nil
                    if r and ClassWear(BG.cls, r.c, r.u, BG.tspec, r.s, cap) and ClsOK(r.id)
                        and (r.req or 0) <= cap then
                        out[#out + 1] = r
                    end
                end
            end
        end
    end
    if #out > 1 then
        local uniq, seen = {}, {}
        for i = 1, #out do
            local r = out[i]
            if r and not seen[r.id] then
                seen[r.id] = true
                uniq[#uniq + 1] = r
            end
        end
        out = uniq
    end
    catItems, catKey = out, key
    if not cMap then cMap = {}; BG.__catCache = cMap end
    local cn = 0
    for _ in pairs(cMap) do cn = cn + 1 end
    if cn > 32 then for ck2 in pairs(cMap) do cMap[ck2] = nil end end
    cMap[key] = out
    return out
end

function BG.CatRowsForMain()
    if BG.EnsureArmorSel then BG.EnsureArmorSel() end
    local cap = UsableCap and UsableCap() or 60
    local key = "main+2h:" .. tostring(cap) .. ":" .. tostring(BG.cls) .. ":" .. tostring(BG.instGen or 0)
        .. ":" .. tostring(BG.OneOnly() and 1 or 0) .. ":" .. tostring(BG.tspec or "")
        .. ":" .. tostring(BG.ArmorMask())
    local c = BG.__mainRows
    if c and c.key == key then return c.rows end
    local out, seen = {}, {}
    local a, b = CatRowsFor("main-hand"), CatRowsFor("two-hand")
    for li = 1, (BG.OneOnly() and 1 or 2) do
        local src = (li == 1) and a or b
        for i = 1, #src do
            local r = src[i]
            if not seen[r.id] then
                seen[r.id] = true
                out[#out + 1] = r
            end
        end
    end
    BG.__mainRows = { key = key, rows = out }
    return out
end

BG.LOC_SLOT_IDX = {
    ["Back"] = 1, ["Chest"] = 2, ["Feet"] = 3, ["Finger"] = 4, ["Hands"] = 5, ["Head"] = 6,
    ["Held In Off-hand"] = 7, ["Legs"] = 8, ["Main Hand"] = 9, ["Neck"] = 10, ["Off Hand"] = 11,
    ["One-Hand"] = 12, ["Ranged"] = 13, ["Relic"] = 14, ["Shield"] = 15, ["Shirt"] = 16,
    ["Shoulder"] = 17, ["Tabard"] = 18, ["Thrown"] = 19, ["Trinket"] = 20, ["Two-Hand"] = 21,
    ["Waist"] = 22, ["Wrist"] = 23,
}

BG.SLOT_IDX_OF = {}

do
    local src = BG.LOC_SLOT_IDX
    for name, idx in pairs(src) do
        BG.SLOT_IDX_OF[string.lower(name)] = idx
    end
end

function BG.LootNeed()
    return BG.LOOT_DONE ~= BG.LOOT_REV
end

function BG.ItemInstant(id)
    if C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        local ok, a, b, c, d, e, f = pcall(C_Item.GetItemInfoInstant, id)
        if ok then return a, b, c, d, e, f end
    end
    if type(_G.GetItemInfoInstant) == "function" then return _G.GetItemInfoInstant(id) end
    return nil
end

function BG.ItemInfo(id)
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local ok, a, b, c, d, e = pcall(C_Item.GetItemInfo, id)
        if ok then return a, b, c, d, e end
    end
    if type(_G.GetItemInfo) == "function" then return _G.GetItemInfo(id) end
    return nil
end

function BG.LootPack(id)
    local cached = BG.__packCache and BG.__packCache[id]
    if type(cached) == "number" and cached ~= 0 then return cached end
    local gc = ns.GearCatalog
    local pack = gc and gc.Pack and gc.Pack(id)
    if type(pack) == "number" and pack ~= 0 then return pack end
    local _, _, _, eq, _, cl, sub = BG.ItemInstant(id)
    local slotName = eq and BG.LOC_SLOT[eq]
    local sl = slotName and (BG.SLOT_IDX_OF[slotName] or BG.LOC_SLOT_IDX[slotName])
    if not sl then return nil end
    local _, _, q, ilvl, req = BG.ItemInfo(id)
    if type(q) ~= "number" or q <= 0 then return nil end
    local armor = (cl == 4) and 16777216 or 0
    local u = tonumber(sub) or 0
    local pack2 = (q % 8)
        + (math.floor(ilvl or 0) % 256) * 8
        + (math.floor(req or 0) % 256) * 2048
        + (u % 32) * 524288
        + (sl % 64) * 67108864
        + armor
    if gc and gc.SetPack then pcall(gc.SetPack, id, pack2) end
    local gd = ns.EnsureGearData and ns.EnsureGearData()
    if type(gd) == "table" then
        local by = gd.byId
        if type(by) ~= "table" then by = {}; gd.byId = by end
        local rec = by[id]
        if type(rec) == "table" then rec[3] = pack2 else by[id] = { id, BG.ItemInfo(id), pack2 } end
    end
    BG.__packCache = BG.__packCache or {}
    BG.__packCache[id] = pack2
    return pack2
end

function BG.LootScan()
    if not BG.LootNeed() then return true end
    local todo, ok = 0, false
    for id, _ in pairs(BG.LOOT_SRC or {}) do
        local pack = BG.LootPack(id)
        if pack then
            ok = true
        elseif not BG.LOOT_PEND or not BG.LOOT_PEND[id] then
            BG.LOOT_PEND = BG.LOOT_PEND or {}
            BG.LOOT_PEND[id] = true
            if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
            todo = todo + 1
        end
    end
    if todo == 0 and ok then
        BG.LOOT_DONE = BG.LOOT_REV
        return true
    end
    return false
end

function BG.LOOT_BY_SLOT_RESET()
    BG.LOOT_BY_SLOT = nil
end

BG.LOOT_SCAN = { at = 0, req = 0 }

function BG.LootKick()
    local t = BG.LOOT_SCAN
    local now = (type(GetTime) == "function" and GetTime()) or 0
    if now - t.at < 1.0 then return end
    t.at = now
    local ids = t.ids
    if not ids or t.srcRef ~= BG.LOOT_SRC or #ids == 0 then
        ids = {}
        for id in pairs(BG.LOOT_SRC or {}) do
            if type(id) == "number" then ids[#ids + 1] = id end
        end
        t.ids = ids
        t.srcRef = BG.LOOT_SRC
        t.off = 0
    end
    local total = #ids
    if total == 0 then return end
    local pos = (t.off or 0) % total
    local budget = 150
    local i = 1
    local checked = 0
    while i <= total and budget > 0 and checked < total * 2 do
        pos = pos + 1
        if pos > total then pos = 1 end
        local id = ids[pos]
        checked = checked + 1
        if not (BG.__packCache and BG.__packCache[id]) then
            budget = budget - 1
            t.req = t.req + 1
            if C_Item and C_Item.RequestLoadItemDataByID then
                pcall(C_Item.RequestLoadItemDataByID, id)
            end
        end
        i = i + 1
    end
    t.off = pos
end

function BG.LootSlotIds()
    local total = 0
    for _ in pairs(BG.LOOT_SRC or {}) do total = total + 1 end
    local c = BG.LOOT_BY_SLOT
    if c and c.rev == BG.LOOT_REV and type(c.n) == "number" and c.n > 0
        and (total == 0 or c.n * 2 >= total) then
        return c
    end
    local by = { rev = BG.LOOT_REV, slot = {}, n = 0 }
    local __lsN = 0
    for id, _ in pairs(BG.LOOT_SRC or {}) do
        __lsN = __lsN + 1
        if __lsN % 4 == 0 then ns.__yslice() end
        local okp, pack = pcall(BG.LootPack, id)
        if not okp then pack = nil end
        if pack then
            local idx = math.floor(pack / 67108864) % 64
            local names = BG.SLOT_GEAR_NAMES[idx]
            if names then
                for i = 1, #names do
                    local nm = names[i]
                    by.slot[nm] = by.slot[nm] or {}
                    local t = by.slot[nm]
                    t[#t + 1] = id
                    by.n = by.n + 1
                end
            end
        end
    end
    c = c or {}
    BG.LOOT_BY_SLOT_RESET()
    if total == 0 or by.n * 2 >= total then
        BG.LOOT_BY_SLOT = by
        BG.LOOT_LIVE = by
    else
        BG.LOOT_LIVE = by
        BG.LootKick()
    end
    return by
end

function BG.LootStore()
    local gdb = ns.GearDB
    if type(gdb) ~= "function" then return nil end
    local db = gdb()
    if type(db) ~= "table" then return nil end
    if db.lootRev ~= BG.LOOT_REV then
        db.lootRev = BG.LOOT_REV
        db.lootDone = {}
    end
    local d = db.lootDone
    if type(d) ~= "table" then d = {}; db.lootDone = d end
    return db, d
end

function BG.LootNameOf(id)
    local src = BG.LOOT_SRC
    if type(src) ~= "table" then return nil end
    return string.match(src[id] or "", "^(.-)|(.*)$")
end

function BG.LootPlace(id)
    local _, place = BG.LootNameOf(id)
    return place
end

function BG.LootWrite(def, map)
    local lo = ns.DungeonLoot
    local src = BG.LOOT_SRC
    if type(lo) ~= "table" or type(src) ~= "table" then return end
    local db, done = BG.LootStore()
    if not db then return end
    for key, rows in pairs(lo) do
        local e = type(key) == "string" and def[key]
        if e and e.group == "raid" and type(rows) == "table" then
            for bi = 1, #rows do
                local row = rows[bi]
                local items = type(row) == "table" and row[5]
                if type(items) == "table" then
                for ri = 1, #items do
                    local it = items[ri]
                    local iid = type(it) == "table" and tonumber(it[1])
                    if iid and not map[iid] and src[iid] then
                        done[iid] = true
                        map[iid] = key
                        if ns.GearStore and ns.GearStore.WriteKey then
                            pcall(ns.GearStore.WriteKey, "DungeonsForeverGear", "X-DFG-GEAR-GearSrc." .. tostring(iid), src[iid])
                        end
                        local gc = ns.GearCatalog
                        if gc and gc.Insert then pcall(gc.Insert, iid) end
                        BG.LOOT_BY_SLOT = nil
                        BG.LOOT_LIVE = nil
                    end
                end
                end
            end
        end
    end
end

function BG.LootDropInfo(id)
    if type(id) ~= "number" then return nil end
    local lc = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
    if BG.__lootDropLc ~= lc or not BG.__lootDropMap then
        local inames, map = {}, {}
        local dd = ns.DungeonData and ns.DungeonData.dungeons
        if type(dd) == "table" then
            for i = 1, #dd do
                local d = dd[i]
                if type(d) == "table" and type(d.id) == "string" then
                    local nm = d.name
                    if lc == "enUS" and type(d.nameEn) == "string" and d.nameEn ~= "" then nm = d.nameEn end
                    if type(nm) == "string" and nm ~= "" then inames[d.id] = nm end
                end
            end
        end
        local extra = BG.INST_EXTRA
        if type(extra) == "table" then
            for i = 1, #extra do
                local s = extra[i]
                if type(s) == "table" and type(s.key) == "string" then
                    local nm = s.name
                    if lc == "enUS" then
                        if type(s.nameEn) == "string" and s.nameEn ~= "" then nm = s.nameEn end
                    elseif lc == "zhTW" and type(s.nameTw) == "string" and s.nameTw ~= "" then
                        nm = s.nameTw
                    end
                    if type(nm) == "string" and nm ~= "" then inames[s.key] = nm end
                end
            end
        end
        local fix = type(BG.INST_FIX) == "table" and BG.INST_FIX or {}
        local lo = ns.DungeonLoot
        if type(lo) == "table" then
            for ik, rows in pairs(lo) do
                if type(ik) == "string" and type(rows) == "table" then
                    for ri = 1, #rows do
                        local row = rows[ri]
                        local its = type(row) == "table" and row[5] or nil
                        if type(its) == "table" then
                            for ii = 1, #its do
                                local it = its[ii]
                                local iid = type(it) == "table" and tonumber(it[1]) or nil
                                if iid and not map[iid] then
                                    local bn = row[2]
                                    if type(bn) ~= "string" or bn == "" then bn = row[1] end
                                    if type(bn) == "string" and bn ~= "" then
                                        local k = fix[ik] or ik
                                        map[iid] = { bn, inames[k] or inames[ik] or "" }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        BG.__lootDropMap, BG.__lootDropLc = map, lc
    end
    local r = BG.__lootDropMap[id]
    if r and r[1] and r[1] ~= "" then return r[1], r[2] or "" end
    return nil
end

function BG.TokenBossInfo(id)
    if type(id) ~= "number" then return nil end
    local lc = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
    if BG.__tokSrcLc ~= lc or not BG.__tokSrcRev or not BG.__tokSrcDrop then
        local rev, drop = {}, {}
        local toks = ns.LootToken and ns.LootToken.tokens
        if type(toks) == "table" then
            for tid, outs in pairs(toks) do
                if type(tid) == "number" and type(outs) == "table" then
                    for i = 1, #outs do
                        local oid = tonumber(outs[i])
                        if oid and not rev[oid] then rev[oid] = tid end
                    end
                end
            end
            local gs = ns.GearSrc
            if type(ns.EnsureGearSrc) == "function" then
                local ok, t = pcall(ns.EnsureGearSrc)
                if ok and type(t) == "table" then gs = t end
            end
            for tid in pairs(toks) do
                if type(tid) == "number" then
                    local bn, pn = BG.LootDropInfo(tid)
                    if (not bn or bn == "") and type(gs) == "table" then
                        local g = gs[tid]
                        if type(g) == "string" and g ~= "" then
                            local k0, p0 = string.match(g, "^([^|]+)|(.+)$")
                            if not k0 then k0, p0 = g, "" end
                            if k0 ~= "首领掉落" and k0 ~= "副本掉落" and k0 ~= "首領掉落"
                                and k0 ~= "Boss drop" and k0 ~= "Dungeon drop" and k0 ~= "" then
                                bn = k0
                            end
                            if (not pn or pn == "") and p0 ~= "" then pn = p0 end
                        end
                    end
                    if bn and bn ~= "" then drop[tid] = { bn, pn or "" } end
                end
            end
            local alias = { [18422] = 18423 }
            for tid, atid in pairs(alias) do
                if not drop[tid] and drop[atid] then drop[tid] = drop[atid] end
            end
        end
        BG.__tokSrcRev, BG.__tokSrcDrop, BG.__tokSrcLc = rev, drop, lc
    end
    local tid = BG.__tokSrcRev[id]
    local r = tid and BG.__tokSrcDrop[tid]
    if r and r[1] and r[1] ~= "" then return r[1], r[2] or "" end
    return nil
end

local function CatSrcOf(id)
    local own = BG.LootPlace(id)
    if own then return (BG.LootNameOf(id) or "") .. "|" .. own end
    local gm = ns.GearModule
    local so = gm and gm.srcOf and gm.srcOf[id]
    if so and so.inst then return nil, so end
    local gs = ns.EnsureGearSrc and ns.EnsureGearSrc()
    local src = gs and gs[id]
    if type(src) == "string" and src ~= "" then return src end
    local tb, tp = BG.TokenBossInfo(id)
    if not tb then tb, tp = BG.LootDropInfo(id) end
    if tb then
        if tp and tp ~= "" then return tb .. "|" .. tp end
        return tb
    end
    return ""
end

BG.NAME_SEPS = { "：", ":", "（", "(", " - ", "·", "—" }

function BG.NameCore(s)
    local cut = #s + 1
    local list = BG.NAME_SEPS
    for i = 1, #list do
        local p = string.find(s, list[i], 1, true)
        if p and p < cut then cut = p end
    end
    local out = (cut > #s) and s or string.sub(s, 1, cut - 1)
    out = string.gsub(out, "^%s+", "")
    return (string.gsub(out, "%s+$", ""))
end

BG.INST_GROUP_SEP = ", "
BG.INST_GROUP_MIN = 2

BG.INST_ROWS = {
    ["未明确归属"] = true, ["未明確歸屬"] = true, ["Unattributed"] = true,
    ["小怪"] = true, ["Trash mobs"] = true,
    ["图纸"] = true, ["圖紙"] = true, ["Plans"] = true,
}

function BG.InstRowOK(name)
    if type(name) ~= "string" or name == "" then return false end
    if BG.INST_ROWS[name] then return false end
    if string.find(name, "\194\183", 1, true) then return false end
    if string.find(name, "\227\128\144", 1, true) then return false end
    return true
end

function BG.InstPlace(place)
    local t = BG.__instNames
    if not t then
        t = {}
        BG.__instSeen = {}
        local seen = BG.__instSeen
        local function add(s)
            if type(s) == "string" and s ~= "" and not seen[s] then
                seen[s] = true
                t[#t + 1] = s
            end
        end
        local d = ns.DungeonData and ns.DungeonData.dungeons
        if type(d) == "table" then
            for i = 1, #d do
                local nm, en = d[i].name, d[i].nameEn
                if type(nm) == "string" and nm ~= "" then
                    add(nm)
                    add(BG.NameCore(nm))
                end
                if type(en) == "string" and en ~= "" then
                    add(en)
                    add(BG.NameCore(en))
                end
            end
        end
        local lo = ns.DungeonLoot
        if type(lo) == "table" then
            local groups, gk = {}, {}
            for key, v in pairs(lo) do
                if type(key) == "string" and type(v) == "table" and #v > 0 then
                    local gn, gseen = {}, {}
                    for bi = 1, #v do
                        local row = v[bi]
                        local group = type(row) == "table" and row[4]
                        local label = type(row) == "table" and row[2]
                        if type(group) == "string" and group ~= "" and type(label) == "string" and label ~= "" then
                            local g = gn[group]
                            if not g then g = {}; gn[group] = g end
                            if not gseen[group] then gseen[group] = true; g[#g + 1] = label end
                        end
                    end
                    for group, names in pairs(gn) do
                        if #names >= BG.INST_GROUP_MIN then
                            local k2 = key .. "\1" .. group
                            local g = gk[k2]
                            if not g then g = { names = names }; gk[k2] = g; groups[#groups + 1] = g end
                        end
                    end
                end
            end
            for i = 1, #groups do
                local g = groups[i]
                local n = #g.names
                local sj = BG.INST_GROUP_SEP
                local j = 1
                while j <= n do
                    local pre, k = nil, j
                    while k <= n do
                        local nm = g.names[k]
                        local p = nil
                        local a, b = string.find(nm, sj, 1, true)
                        if a and b < #nm then p = string.sub(nm, 1, a - 1) end
                        if not p then break end
                        if pre == nil then pre = p elseif pre ~= p then break end
                        k = k + 1
                    end
                    if pre ~= nil and (k - j) >= BG.INST_GROUP_MIN and BG.InstRowOK(pre) then
                        add(pre)
                        add(BG.NameCore(pre))
                        j = k
                    else
                        local nm = g.names[j]
                        if type(nm) == "string" then
                            if BG.InstRowOK(nm) then add(nm) end
                            local a = string.find(nm, sj, 1, true)
                            if a then
                                local p = string.sub(nm, 1, a - 1)
                                if BG.InstRowOK(p) then add(p) end
                            end
                        end
                        j = j + 1
                    end
                end
            end
        end
        BG.__instNames = t
    end
    local core = BG.NameCore(place)
    for i = 1, #t do
        local nm = t[i]
        if place == nm or core == nm then return true end
        if #place > #nm and string.find(place, nm, 1, true) then return true end
    end
    return false
end

function BG.EnsurePvpIds()
    if BG.__pvpIds then return BG.__pvpIds end
    local set, seen = {}, {}
    local function collect(t)
        if type(t) == "number" then set[t] = true return end
        if type(t) ~= "table" then return end
        if seen[t] then return end
        seen[t] = true
        for _, v in pairs(t) do collect(v) end
    end
    local ps = ns.PvPSetData
    if type(ps) == "table" then collect(ps) end
    local pr = ns.PvPRankData
    if type(pr) == "table" then
        if type(pr.marks) == "table" then
            for i = 1, #pr.marks do
                local m = pr.marks[i]
                if type(m) == "table" and type(m.id) == "number" then set[m.id] = true end
            end
        end
        if type(pr.ranks) == "table" then
            for _, r in pairs(pr.ranks) do
                if type(r) == "table" then
                    local arrs = { r.a, r.h, r.s }
                    for ai = 1, 3 do
                        local f = arrs[ai]
                        if type(f) == "table" then
                            for _, id in ipairs(f) do
                                if type(id) == "number" then set[id] = true end
                            end
                        end
                    end
                end
            end
        end
    end
    BG.__pvpIds = set
    return set
end

local function CatKind(id)
    if BG.LootPlace(id) then return "boss" end
    if BG.EnsurePvpIds()[id] then return "pvp" end
    local src, so = CatSrcOf(id)
    if so then return "boss" end
    local kind, place = string.match(src, "^(.-)|(.*)$")
    if not kind then kind = src end
    if place and (place == "PvP 军需官" or place == "PvP 軍需官" or place == "PvP vendors"
        or place == "阿拉希盆地" or place == "Arathi Basin"
        or string.find(place, "奥特兰克山谷", 1, true)
        or string.find(place, "奧特蘭克山谷", 1, true)
        or string.find(place, "Alterac Valley", 1, true)) then
        return "pvp"
    end
    if kind == "首领掉落" or kind == "首領掉落" or kind == "副本掉落"
        or kind == "多个首领" or kind == "多個首領"
        or kind == "Boss drop" or kind == "Dungeon drop" or kind == "Several bosses" then
        return "boss"
    end
    if kind == "任务奖励" or kind == "任務獎勵" or string.find(kind, "任务：", 1, true)
        or string.find(kind, "任務：", 1, true) then
        return "quest"
    end
    if kind == "Quest reward" or string.find(kind, "Quest:", 1, true) then return "quest" end
    if kind == "商人" then return "vendor" end
    if kind == "Vendor" then return "vendor" end
    if place == "专业制作" or place == "專業製作" or place == "Crafted" then return "craft" end
    if kind == "制造" or kind == "製造" or kind == "Crafted" then return "craft" end
    if string.find(kind, "制作", 1, true) or string.find(kind, "製造", 1, true)
        or string.find(kind, "（", 1, true) or string.find(kind, "(", 1, true) then
        return "craft"
    end
    if kind == "世界掉落" or kind == "怪物掉落" or kind == "任何敌人" or kind == "任何敵人"
        or kind == "稀有掉落" or kind == "小怪掉落" or kind == "物件"
        or kind == "World drop" or kind == "Mob drop" or kind == "Any enemy"
        or kind == "Rare drop" or kind == "Rare spawn" or kind == "Trash drop"
        or kind == "Object" then
        return "rare"
    end
    if BG.TokenBossInfo(id) or BG.LootDropInfo(id) then return "boss" end
    if place and place ~= "" then
        if string.find(place, "稀有", 1, true) or string.find(place, "Rare", 1, true) then
            return "rare"
        end
        if BG.InstPlace(place) then return "boss" end
        return "rare"
    end
    return "other"
end

BG.INST_ALIAS = {
    ["领主大厅"] = "hall_of_thanes",
    ["怒焰裂谷"] = "ragefire_chasm",
    ["洛丹伦废墟"] = "ruins_of_lordaeron",
    ["哀嚎洞穴"] = "wailing_caverns",
    ["死亡矿井"] = "the_deadmines",
    ["影牙城堡"] = "shadowfang_keep",
    ["影牙城堡·席瓦莱恩男爵"] = "shadowfang_keep",
    ["黑暗深渊"] = "blackfathom_deeps",
    ["监狱"] = "the_stockade",
    ["暴风城监狱"] = "the_stockade",
    ["挖掘场：湿地"] = "excavation_wetlands",
    ["达拉然城"] = "city_of_dalaran",
    ["诺莫瑞根"] = "gnomeregan",
    ["剃刀沼泽"] = "razorfen_kraul",
    ["血色修道院 - 墓地"] = "sm_graveyard",
    ["血色修道院 - 图书馆"] = "sm_library",
    ["血色修道院 - 军械库"] = "sm_armory",
    ["血色修道院 - 大教堂"] = "sm_cathedral",
    ["剃刀高地"] = "razorfen_downs",
    ["奥达曼"] = "uldaman",
    ["奥达曼·地占师弗林塔格"] = "uldaman",
    ["祖尔法拉克"] = "zul_farrak",
    ["玛拉顿"] = "maraudon",
    ["沉没的神庙"] = "sunken_temple",
    ["黑石深渊"] = "blackrock_depths",
    ["厄运之槌 - 东"] = "dire_maul_east",
    ["厄运之槌 - 西"] = "dire_maul_west",
    ["厄运之槌 - 北"] = "dire_maul_north",
    ["黑石塔下层"] = "lower_blackrock_spire",
    ["黑石塔上层"] = "upper_blackrock_spire",
    ["通灵学院"] = "scholomance",
    ["斯坦索姆（主门）"] = "stratholme_main",
    ["斯坦索姆（后门）"] = "stratholme_service",
    ["熔火之心"] = "mc",
    ["黑翼之巢"] = "bwl",
    ["安其拉神殿"] = "aq40",
    ["安其拉"] = "aq40",
    ["安其拉废墟"] = "aq20",
    ["祖尔格拉布"] = "zg",
    ["纳克萨玛斯"] = "naxx",
    ["奥妮克希亚"] = "ony",
    ["奥妮克希亚的巢穴"] = "ony",
    ["艾莫莉丝"] = "emerald",
    ["伊森德雷"] = "emerald",
    ["泰拉尔"] = "emerald",
    ["莱索恩"] = "emerald",
    ["艾萨拉·艾索雷葛斯"] = "azuregos",
    ["腐烂之痕·卡扎克"] = "kazzak",
    ["深穴"] = "barrow_deeps",
    ["Barrow Deeps"] = "barrow_deeps",
    ["寒嚎"] = "barrow_deeps",
    ["长者纠爪"] = "barrow_deeps",
    ["恐网者卡利斯"] = "barrow_deeps",
    ["悲伤之井"] = "barrow_deeps",
    ["阿梅斯拉克斯"] = "barrow_deeps",
    ["德利纳尔·歌木"] = "barrow_deeps",
    ["拉弗斯与达莉莎"] = "barrow_deeps",
    ["索尼娅·暗影之谷"] = "barrow_deeps",
    ["翁布里诺斯"] = "barrow_deeps",
    ["海加尔峰"] = "hyjal_summit",
    ["海加尔山"] = "hyjal_summit",
    ["Hyjal Summit"] = "hyjal_summit",
    ["希利苏斯·奥罗"] = "aq40",
    ["东瘟疫之地·萨菲隆"] = "naxx",
    ["荆棘谷·高阶祭司娅尔罗"] = "zg",
    ["荆棘谷·加兹兰卡"] = "zg",
    ["荆棘谷·乌苏雷"] = "zg",
    ["甲虫之墙·拉贾克斯将军"] = "aq40",
    ["希利苏斯·斯卡德诺克斯王子"] = "silithus",
    ["希利苏斯·斯古恩男爵"] = "silithus",
    ["希利苏斯·卡苏姆男爵"] = "silithus",
    ["希利苏斯·大元帅维拉希斯"] = "silithus",
    ["血色修道院"] = "sm_cathedral",
    ["Scarlet Monastery"] = "sm_cathedral",
    ["厄运之槌"] = "dire_maul_east",
    ["Dire Maul"] = "dire_maul_east",
    ["黑石塔"] = "lower_blackrock_spire",
    ["Blackrock Spire"] = "lower_blackrock_spire",
    ["斯坦索姆"] = "stratholme_main",
    ["Stratholme"] = "stratholme_main",
}

BG.INST_BOSS = {
    ["奈法利安"] = "bwl",
    ["拉格纳罗斯"] = "mc",
    ["Lord Valthalak"] = "upper_blackrock_spire",
    ["瓦塔拉克公爵"] = "upper_blackrock_spire",
    ["Kormok"] = "scholomance",
    ["艾莫莉丝"] = "emerald",
    ["伊森德雷"] = "emerald",
    ["泰拉尔"] = "emerald",
    ["莱索恩"] = "emerald",
    ["奥妮克希亚"] = "ony",
}

BG.INST_BOSS_NAME = {
    barrow_deeps = { "寒嚎", "长者纠爪", "恐网者卡利斯", "悲伤之井", "阿梅斯拉克斯",
                     "德利纳尔·歌木", "拉弗斯与达莉莎", "索尼娅·暗影之谷", "翁布里诺斯" },
    hyjal_summit = { "班达拉尔", "腐朽古树", "迷时军团", "希尔维斯翠丝·暮歌", "老暮暗潜伏者",
                     "深渊者加拉里斯", "鬼影缠身的卡斯里斯", "阿娜拉·寒风", "长者敏德雷尔", "追踪者静风",
                     "荆棘议会", "缚梦者尼苏斯", "荒野之王" },
}

BG.RAID_KEYS = { "mc", "bwl", "aq40", "aq20", "zg", "naxx", "ony", "barrow_deeps", "hyjal_summit", "unavail" }

BG.DEFAULT_RAIDS = { "ony", "barrow_deeps", "hyjal_summit" }

BG.INST_EXTRA = {
    { key = "mc", name = "熔火之心", nameEn = "Molten Core", nameTw = "熔火之心", group = "raid" },
    { key = "bwl", name = "黑翼之巢", nameEn = "Blackwing Lair", nameTw = "黑翼之巢", group = "raid" },
    { key = "aq40", name = "安其拉神殿", nameEn = "Temple of Ahn'Qiraj", nameTw = "安其拉神殿", group = "raid" },
    { key = "aq20", name = "安其拉废墟", nameEn = "Ruins of Ahn'Qiraj", nameTw = "安其拉廢墟", group = "raid" },
    { key = "zg", name = "祖尔格拉布", nameEn = "Zul'Gurub", nameTw = "祖爾格拉布", group = "raid" },
    { key = "naxx", name = "纳克萨玛斯", nameEn = "Naxxramas", nameTw = "納克薩瑪斯", group = "raid" },
    { key = "ony", name = "奥妮克希亚的巢穴", nameEn = "Onyxia's Lair", nameTw = "奧妮克希亞的巢穴", group = "raid" },
    { key = "emerald", name = "四绿龙", nameEn = "Emerald Dragons", nameTw = "四綠龍", group = "world" },
    { key = "azuregos", name = "蓝龙", nameEn = "Azuregos", nameTw = "藍龍", group = "world" },
    { key = "kazzak", name = "卡扎克", nameEn = "Lord Kazzak", nameTw = "卡扎克", group = "world" },
    { key = "silithus", name = "安其拉开门首领", nameEn = "Ahn'Qiraj War Leaders", nameTw = "安其拉開門首領", group = "world" },
    { key = "barrow_deeps", name = "深穴", nameEn = "Barrow Deeps", nameTw = "深穴", group = "raid" },
    { key = "hyjal_summit", name = "海加尔峰", nameEn = "Hyjal Summit", nameTw = "海加爾峰", group = "raid" },
    { key = "unavail", name = "未实装装备", nameEn = "Not Implemented", nameTw = "未實裝裝備", group = "raid" },
}

BG.INST_FIX = { onyxias_lair = "ony" }

BG.INST_DOT = "\194\183"

function BG.InstKeyOf(place, kind)
    if type(place) == "string" and place ~= "" then
        local k = BG.INST_ALIAS[place]
        if k then return k end
        local pos = string.find(place, BG.INST_DOT, 1, true)
        if pos and pos > 1 then
            local head = string.sub(place, 1, pos - 1)
            if BG.INST_ALIAS[head] then return BG.INST_ALIAS[head] end
        end
        if BG.INST_BOSS[place] then return BG.INST_BOSS[place] end
    end
    if type(kind) == "string" and kind ~= "" then
        if BG.INST_BOSS[kind] then return BG.INST_BOSS[kind] end
        if BG.INST_ALIAS[kind] then return BG.INST_ALIAS[kind] end
    end
    return nil
end

function BG.InstNameHit(place, core, ...)
    local n = #place
    local tail = string.find(place, "%a") ~= nil
    for i = 1, select("#", ...) do
        local s = select(i, ...)
        if type(s) == "string" and s ~= "" then
            if place == s or core == s then return true end
            if string.find(place, s, 1, true) then return true end
            if string.sub(s, 1, n) == place then return true end
            if tail and string.sub(s, -n) == place then return true end
        end
    end
    return false
end

function BG.InstAliasOf(place)
    if type(place) ~= "string" or place == "" then return nil end
    local k = BG.INST_ALIAS[place]
    if k then return k end
    local i = #place
    while i > 1 do
        local c = string.sub(place, i, i)
        if c == "," or c == ";" or c == "，" or c == "；" or c == "、" then
            local head = string.sub(place, 1, i - 1)
            head = string.gsub(head, "%s+$", "")
            local h = BG.INST_ALIAS[head]
            if h then return h end
        end
        i = i - 1
    end
    return nil
end

BG.LOOT_SRC_DATE = 20261212
BG.LOOT_SRC = {
    [16665] = "追踪者静风", [18202] = "班达拉尔", [18203] = "希尔维斯翠丝·暮歌", [18204] = "寒嚎",
    [18291] = "小怪", [272403] = "腐朽古树", [275985] = "小怪", [277172] = "寒嚎",
    [277174] = "恐网者卡利斯", [277175] = "长者纠爪", [277178] = "悲伤之井", [277179] = "阿梅斯拉克斯",
    [278202] = "班达拉尔", [278203] = "班达拉尔", [278204] = "班达拉尔", [278205] = "班达拉尔",
    [278206] = "班达拉尔", [278207] = "班达拉尔", [278208] = "班达拉尔", [278209] = "班达拉尔",
    [278210] = "班达拉尔", [278211] = "班达拉尔", [278212] = "班达拉尔", [278213] = "班达拉尔",
    [278214] = "班达拉尔", [278215] = "班达拉尔", [278216] = "腐朽古树", [278217] = "腐朽古树",
    [278218] = "小怪", [278219] = "希尔维斯翠丝·暮歌", [278220] = "希尔维斯翠丝·暮歌", [278221] = "阿娜拉·寒风",
    [278224] = "追踪者静风", [278226] = "老暮暗潜伏者", [278227] = "老暮暗潜伏者", [278228] = "深渊者加拉里斯",
    [278229] = "鬼影缠身的卡斯里斯", [278236] = "腐朽古树", [278237] = "腐朽古树", [278238] = "腐朽古树",
    [278239] = "腐朽古树", [278240] = "腐朽古树", [278247] = "腐朽古树", [278248] = "腐朽古树",
    [278250] = "腐朽古树", [278251] = "腐朽古树", [278253] = "腐朽古树", [278254] = "迷时军团",
    [278255] = "小怪", [278256] = "迷时军团", [278257] = "小怪", [278258] = "迷时军团",
    [278259] = "荆棘议会", [278260] = "迷时军团", [278263] = "小怪", [278264] = "迷时军团",
    [278266] = "迷时军团", [278267] = "迷时军团", [278268] = "迷时军团", [278269] = "荆棘议会",
    [278270] = "腐朽古树", [278271] = "腐朽古树", [278272] = "希尔维斯翠丝·暮歌", [278273] = "希尔维斯翠丝·暮歌",
    [278274] = "希尔维斯翠丝·暮歌", [278275] = "希尔维斯翠丝·暮歌", [278277] = "希尔维斯翠丝·暮歌", [278278] = "希尔维斯翠丝·暮歌",
    [278280] = "希尔维斯翠丝·暮歌", [278294] = "希尔维斯翠丝·暮歌", [278295] = "希尔维斯翠丝·暮歌", [278296] = "希尔维斯翠丝·暮歌",
    [278297] = "希尔维斯翠丝·暮歌", [278299] = "阿娜拉·寒风", [278300] = "阿娜拉·寒风", [278301] = "阿娜拉·寒风",
    [278302] = "阿娜拉·寒风", [278303] = "阿娜拉·寒风", [278304] = "阿娜拉·寒风", [278305] = "阿娜拉·寒风",
    [278306] = "阿娜拉·寒风", [278307] = "阿娜拉·寒风", [278308] = "阿娜拉·寒风", [278309] = "阿娜拉·寒风",
    [278310] = "阿娜拉·寒风", [278311] = "小怪", [278312] = "小怪", [278313] = "长者敏德雷尔",
    [278314] = "长者敏德雷尔", [278315] = "长者敏德雷尔", [278316] = "长者敏德雷尔", [278317] = "长者敏德雷尔",
    [278318] = "长者敏德雷尔", [278319] = "长者敏德雷尔", [278320] = "长者敏德雷尔", [278389] = "小怪",
    [278390] = "追踪者静风", [278394] = "缚梦者尼苏斯", [278395] = "缚梦者尼苏斯", [278405] = "缚梦者尼苏斯",
    [278410] = "追踪者静风", [278412] = "追踪者静风", [278413] = "老暮暗潜伏者", [278414] = "老暮暗潜伏者",
    [278416] = "老暮暗潜伏者", [278417] = "老暮暗潜伏者", [278418] = "老暮暗潜伏者", [278419] = "老暮暗潜伏者",
    [278420] = "老暮暗潜伏者", [278421] = "老暮暗潜伏者", [278422] = "老暮暗潜伏者", [278424] = "老暮暗潜伏者",
    [278425] = "老暮暗潜伏者", [278426] = "老暮暗潜伏者", [278428] = "深渊者加拉里斯", [278429] = "缚梦者尼苏斯",
    [278430] = "深渊者加拉里斯", [278431] = "深渊者加拉里斯", [278432] = "深渊者加拉里斯", [278433] = "深渊者加拉里斯",
    [278434] = "深渊者加拉里斯", [278435] = "深渊者加拉里斯", [278436] = "深渊者加拉里斯", [278438] = "深渊者加拉里斯",
    [278439] = "深渊者加拉里斯", [278440] = "深渊者加拉里斯", [278441] = "深渊者加拉里斯", [278442] = "深渊者加拉里斯",
    [278443] = "荆棘议会", [278445] = "小怪", [278449] = "小怪", [278450] = "鬼影缠身的卡斯里斯",
    [278451] = "追踪者静风", [278453] = "鬼影缠身的卡斯里斯", [278455] = "荆棘议会", [278456] = "荆棘议会",
    [278461] = "缚梦者尼苏斯", [278463] = "鬼影缠身的卡斯里斯", [278464] = "缚梦者尼苏斯", [278473] = "缚梦者尼苏斯",
    [278474] = "缚梦者尼苏斯", [278475] = "缚梦者尼苏斯", [278477] = "荒野之王", [278480] = "长者敏德雷尔",
    [278488] = "荒野之王", [278496] = "班达拉尔", [278498] = "迷时军团", [278500] = "阿娜拉·寒风",
    [278502] = "追踪者静风", [278503] = "老暮暗潜伏者", [278504] = "深渊者加拉里斯", [278506] = "荆棘议会",
    [278508] = "老暮暗潜伏者", [278509] = "班达拉尔", [278510] = "老暮暗潜伏者", [278511] = "腐朽古树",
    [278513] = "班达拉尔", [278514] = "老暮暗潜伏者", [278519] = "班达拉尔", [278520] = "迷时军团",
    [278524] = "阿娜拉·寒风", [278526] = "迷时军团", [278538] = "阿娜拉·寒风", [278539] = "迷时军团",
    [278540] = "小怪", [278541] = "长者敏德雷尔", [278542] = "长者敏德雷尔", [278545] = "深渊者加拉里斯",
    [278546] = "希尔维斯翠丝·暮歌", [278547] = "希尔维斯翠丝·暮歌", [278549] = "小怪", [278552] = "小怪",
    [278555] = "寒嚎", [278607] = "小怪", [278611] = "寒嚎", [278614] = "阿梅斯拉克斯",
    [278615] = "寒嚎", [278616] = "寒嚎", [278656] = "寒嚎", [278657] = "寒嚎",
    [278658] = "阿梅斯拉克斯", [278659] = "小怪", [278660] = "恐网者卡利斯", [278661] = "小怪",
    [278662] = "小怪", [278663] = "小怪", [278664] = "恐网者卡利斯", [278666] = "寒嚎",
    [278667] = "悲伤之井", [278668] = "长者纠爪", [278669] = "长者纠爪", [278914] = "阿梅斯拉克斯",
    [278918] = "阿梅斯拉克斯", [278919] = "小怪", [278920] = "阿梅斯拉克斯", [278921] = "阿梅斯拉克斯",
    [278927] = "悲伤之井", [278928] = "悲伤之井", [278929] = "小怪", [278930] = "小怪",
    [278931] = "悲伤之井", [278932] = "悲伤之井", [278933] = "小怪", [278934] = "恐网者卡利斯",
    [278935] = "恐网者卡利斯", [278936] = "恐网者卡利斯", [278938] = "恐网者卡利斯", [278939] = "恐网者卡利斯",
    [278942] = "恐网者卡利斯", [278947] = "长者纠爪", [278958] = "长者纠爪", [278959] = "长者纠爪",
    [278960] = "长者纠爪", [278961] = "长者纠爪", [278962] = "长者纠爪", [278963] = "长者纠爪",
    [278992] = "小怪", [279024] = "荒野之王", [279025] = "荒野之王", [279026] = "荒野之王",
    [279028] = "鬼影缠身的卡斯里斯", [279029] = "鬼影缠身的卡斯里斯", [279030] = "鬼影缠身的卡斯里斯", [279040] = "追踪者静风",
    [279041] = "追踪者静风", [279042] = "追踪者静风", [279047] = "小怪", [279302] = "小怪",
    [279304] = "小怪", [279321] = "小怪", [279484] = "腐朽古树", [279485] = "腐朽古树",
    [279486] = "腐朽古树", [279488] = "荆棘议会", [279489] = "小怪", [279490] = "荆棘议会",
    [279491] = "深渊者加拉里斯", [279492] = "深渊者加拉里斯", [279493] = "寒嚎", [279494] = "阿梅斯拉克斯",
    [279495] = "悲伤之井", [279496] = "恐网者卡利斯", [279497] = "长者纠爪", [279511] = "小怪",
    [279512] = "小怪", [279516] = "小怪", [280206] = "深渊者加拉里斯", [280213] = "荒野之王",
    [280544] = "小怪",
}
BG.INST_GROUP = {
    ["安其拉"] = "aq40",
    ["Ahn'Qiraj"] = "aq40",
    ["黑石塔"] = "lower_blackrock_spire",
    ["Blackrock Spire"] = "lower_blackrock_spire",
    ["厄运之槌"] = "dire_maul_east",
    ["Dire Maul"] = "dire_maul_east",
    ["血色修道院"] = "sm_cathedral",
    ["Scarlet Monastery"] = "sm_cathedral",
    ["斯坦索姆"] = "stratholme_main",
    ["Stratholme"] = "stratholme_main",
    ["黑喉要塞"] = "blackmaw_hold",
    ["塑造者平台"] = "shapers_terrace",
    ["塑造者之台"] = "shapers_terrace",
    ["Shaper's Terrace"] = "shapers_terrace",
    ["达拉然城"] = "city_of_dalaran",
    ["沉没之城"] = "the_drowned_city",
    ["克罗多克要塞"] = "kroldok_stronghold",
    ["奥卡兹监狱"] = "alcaz_prison",
    ["领主大厅"] = "hall_of_thanes",
    ["洛丹伦废墟"] = "ruins_of_lordaeron",
    ["挖掘场：湿地"] = "excavation_wetlands",
}

function BG.InstKeysOf(place, kind, def)
    local out, seen = {}, {}
    local k0 = BG.InstKeyOf(place, kind)
    if k0 and def[k0] then
        out[1] = k0
        return k0
    end
    local ka = BG.InstAliasOf(place)
    if ka and def[ka] then
        out[1] = ka
        return ka
    end
    if type(place) == "string" and place ~= "" then
        local core = BG.NameCore(place)
        for k, e in pairs(def) do
            if not seen[k] and e.group ~= "world"
                and BG.InstNameHit(place, core, e.name, e.nameEn, e.nameTw) then
                seen[k] = true
                out[#out + 1] = k
            end
        end
        local bm = BG.INST_BOSS_NAME
        if type(bm) == "table" then
            for bk, list in pairs(bm) do
                if not seen[bk] and def[bk] and type(list) == "table" then
                    for bi = 1, #list do
                        if BG.InstNameHit(place, core, list[bi]) then
                            seen[bk] = true
                            out[#out + 1] = bk
                            break
                        end
                    end
                end
            end
        end
    end
    if #out == 0 then
        local kg = BG.INST_GROUP[kind] or BG.InstAliasOf(place)
        if kg and def[kg] then
            out[1] = kg
            return kg
        end
    end
    if #out == 0 then return nil end
    if #out == 1 then return out[1] end
    return out
end

function BG.InstBuild()
    if BG.__instDefs then return BG.__instDefs, BG.__instDef end
    local defs, def = { dungeon = {}, raid = {}, world = {} }, {}
    local d = ns.DungeonData and ns.DungeonData.dungeons
    if type(d) == "table" then
        for i = 1, #d do
            local e = d[i]
            if type(e.id) == "string" then
                local rec = { key = e.id, name = e.name, nameEn = e.nameEn,
                              group = "dungeon", open = true, n = 0,
                              levelMin = e.levelMin, levelMax = e.levelMax }
                defs.dungeon[#defs.dungeon + 1] = rec
                def[rec.key] = rec
            end
        end
    end
    for i = 1, #BG.INST_EXTRA do
        local s = BG.INST_EXTRA[i]
        local rec = { key = s.key, name = s.name, nameEn = s.nameEn,
                      group = s.group, open = (s.open == true), n = 0 }
        if s.group ~= "raid" then
            defs[s.group][#defs[s.group] + 1] = rec
        end
        def[s.key] = rec
    end
    do
        local named = {}
        for i = 1, #BG.INST_EXTRA do named[BG.INST_EXTRA[i].key] = true end
        local rk = BG.RAID_KEYS
        if type(rk) == "table" then
            for i = 1, #rk do
                local k = rk[i]
                local e = def[k]
                if e and named[k] and e.group == "raid" then
                    defs.raid[#defs.raid + 1] = e
                end
            end
        end
    end
    local map = {}
    local lo = ns.DungeonLoot
    if type(lo) == "table" then
        for key, rows in pairs(lo) do
            local e = type(key) == "string" and def[key]
            if e and e.group == "raid" and type(rows) == "table" then
                for bi = 1, #rows do
                    local row = rows[bi]
                    local items = type(row) == "table" and row[5]
                    if type(items) == "table" then
                        for ri = 1, #items do
                            local it = items[ri]
                            local iid = type(it) == "table" and tonumber(it[1])
                            if iid and not map[iid] then
                                map[iid] = key
                                e.n = e.n + 1
                            end
                        end
                    end
                end
            end
        end
    end
    local gs = ns.EnsureGearSrc and ns.EnsureGearSrc()
    if type(gs) == "table" then
        local ikey = {}
        local __ibN = 0
        for id, src in pairs(gs) do
            __ibN = __ibN + 1
            if __ibN % 8 == 0 then ns.__yslice() end
            if type(src) == "string" and src ~= "" then
                local ck = CatKind(id)
                if ck == "boss" or ck == "quest" then
                    local kind, place = string.match(src, "^(.-)|(.*)$")
                    if not kind then kind, place = src, "" end
                    local ck2 = kind .. "\1" .. place
                    local k = ikey[ck2]
                    if k == nil then k = BG.InstKeysOf(place, kind, def) or false; ikey[ck2] = k end
                    if k == false then k = nil end
                    if k then
                        if type(k) == "table" then
                            local ok = {}
                            for i = 1, #k do
                                if def[k[i]] then ok[#ok + 1] = k[i] end
                            end
                            if #ok == 0 then k = nil elseif #ok == 1 then k = ok[1] elseif #ok ~= #k then k = ok end
                        elseif not def[k] then
                            k = nil
                        end
                    end
                    if k then
                        map[id] = k
                        if ck == "boss" then
                            if type(k) == "table" then
                                for i = 1, #k do
                                    local e = def[k[i]]
                                    if e and e.group ~= "world" then e.n = e.n + 1 end
                                end
                            else
                                local e = def[k]
                                if e and e.group ~= "world" then e.n = e.n + 1 end
                            end
                        end
                    end
                end
            end
        end
    end
    local gd = ns.EnsureGearData and ns.EnsureGearData()
    if type(gd) == "table" and type(gd.items) == "table" then
        local by = gd.byId
        if type(by) ~= "table" then by = {}; gd.byId = by end
        for i = 1, #gd.items do
            if i % 32 == 0 then ns.__yslice() end
            local r = gd.items[i]
            if type(r) == "table" and (r[2] == nil or r[2] == "") then
                local nm = BG.LootNameOf(r[1])
                if nm then
                    r[2] = nm
                    if by[r[1]] then by[r[1]][2] = nm end
                end
            end
        end
    end
    BG.LootWrite(def, map)
    do
        if type(BG.__instNames) ~= "table" then BG.__instNames = {} end
        local names = BG.__instNames
        local function addName(v)
            if type(v) ~= "string" or v == "" then return end
            for ci = 1, #names do
                if names[ci] == v then return end
            end
            names[#names + 1] = v
        end
        local ent = def.ony
        if ent then
            addName(ent.name)
            addName(ent.nameEn)
        end
        local rk = BG.RAID_KEYS
        if type(rk) == "table" then
            for i = 1, #rk do
                local e = def[rk[i]]
                if e and e.group == "raid" then
                    addName(e.name)
                    addName(e.nameEn)
                    local bm = BG.INST_BOSS_NAME[rk[i]]
                    if type(bm) == "table" then
                        for bi = 1, #bm do addName(bm[bi]) end
                    end
                end
            end
        end
    end
    BG.__instDefs, BG.__instDef, BG.__instItem = defs, def, map
    if def.unavail then
        local n = 0
        local gm = ns.GearModule
        local srcOf = gm and gm.srcOf
        local t = ns.GearEraLock
        if type(t) == "table" then
            for id, v in pairs(t) do
                if v == "unavail" and not map[id] then
                    local so = srcOf and srcOf[id]
                    local iid = so and so.inst and so.inst.id
                    if not (type(iid) == "string" and iid ~= "") then n = n + 1 end
                end
            end
        end
        def.unavail.n = n
    end
    return defs, def
end

function BG.InstDefs()
    return BG.InstBuild()
end

function BG.InstLabel(e)
    local lc = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
    if lc == "enUS" and type(e.nameEn) == "string" and e.nameEn ~= "" then
        return e.nameEn
    end
    return e.name or e.nameEn or ""
end

function BG.InstOpen(e)
    return e.open == true
end

function BG.DefaultInstOn(defs)
    defs = defs or BG.InstDefs()
    local on = {}
    local any = false
    local dl = defs.dungeon or {}
    for i = 1, #dl do
        local e = dl[i]
        if e.key ~= "unavail" then
            on[e.key] = true
            any = true
        end
    end
    if not any then
        for _, list in pairs(defs) do
            for i = 1, #list do
                local e = list[i]
                if e.key ~= "unavail" then on[e.key] = true end
            end
        end
    end
    local rd = BG.DEFAULT_RAIDS
    if type(rd) == "table" then
        for i = 1, #rd do on[rd[i]] = true end
    end
    return on
end

function BG.EraLockOf(id)
    if type(id) ~= "number" then return nil end
    local gc = ns.GearCatalog
    if gc and gc.EraLock then return gc.EraLock(id) end
    local t = ns.GearEraLock
    if type(t) ~= "table" then return nil end
    return t[id]
end

function BG.EraBlocked(id)
    local k = BG.EraLockOf(id)
    if not k then return false end
    if BG.instReady ~= true then return false end
    return not (BG.instSet and BG.instSet[k] == true)
end

function BG.InstOf(id)
    if not BG.__instItem then BG.InstBuild() end
    local k = BG.__instItem and BG.__instItem[id]
    if k then return k end
    local e = BG.InstOfName and BG.InstOfName[id]
    if e then return e end
    local gm = ns.GearModule
    local so = gm and gm.srcOf and gm.srcOf[id]
    local iid = so and so.inst and so.inst.id
    if type(iid) == "string" and iid ~= "" then
        return BG.INST_FIX[iid] or iid
    end
    return BG.EraLockOf(id)
end

function BG.InstAllowed(set, id)
    local key = BG.InstOf(id)
    if key == nil then return true end
    if type(key) == "table" then
        for i = 1, #key do
            if set and set[key[i]] == true then return true end
        end
        return false
    end
    return (set and set[key] == true) or false
end

function BG.InstPass(id)
    if BG.instReady ~= true then return true end
    return BG.InstAllowed(BG.instSet, id)
end

function BG.InstCount()
    local sel, tot = 0, 0
    local defs = BG.InstDefs()
    for _, list in pairs(defs) do
        for i = 1, #list do
            tot = tot + 1
            if BG.instSet and BG.instSet[list[i].key] then sel = sel + 1 end
        end
    end
    return sel, tot
end

local function CatSrcText(id)
    local src, so = CatSrcOf(id)
    if so then
        local nm = so.inst and so.inst.name or ""
        if so.boss and so.boss ~= "" then return nm .. " · " .. so.boss end
        return nm
    end
    local kind, place = string.match(src, "^(.-)|(.*)$")
    if kind == "首领掉落" or kind == "首領掉落" or kind == "副本掉落"
        or kind == "Boss drop" or kind == "Dungeon drop" then
        local a, b = string.match(place or "", "^(.-)·(.*)$")
        if a and a ~= "" and b and b ~= "" then return a .. " · " .. b end
        return place or ""
    end
    if kind and place and place ~= "" and kind ~= "首领掉落" and kind ~= "副本掉落"
        and CatKind(id) == "boss" then
        return place .. " · " .. kind
    end
    local txt = string.gsub(src, "|", " · ")
    if txt == "首领掉落" or txt == "首領掉落" then return "" end
    return txt
end

local ROW_H = 46
local PLAN_H = 28
BG.PLAN_TALL = 43
BG.CHIP_INK_PRESET = { 0.52, 0.68, 0.94 }
local LIST_PAD = 8

local BT = BackdropTemplateMixin and "BackdropTemplate" or nil
local function Cardify(f, bgA, edA)
    if not f.SetBackdrop then return end
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f:SetBackdropColor(1, 1, 1, bgA or 0.035)
    f:SetBackdropBorderColor(1, 1, 1, edA or 0.09)
end

local function BuildPanels(page)
    BG.panels = {}
    for i = 1, 5 do
        local p = CreateFrame("Frame", nil, page, BT)
        if ns.hui and ns.hui.BuildRoundedBG then
            local base, border = ns.hui.BuildRoundedBG(p, 8, ns.hui.layer.L1, "both", true, 1)
            if ns.ForeverSkin then
                ns.ForeverSkin.Card(p,base,border,nil,true)
                ns.ForeverSkin.Chamfer(p,6)
            end
        else
            Cardify(p, 0.05, 0.12)
        end
        BG.panels[i] = p
        ns.__yslice()
    end
end

local function PlansFor(slug)
    local s = DB()
    if not s.plans[slug] then s.plans[slug] = {} end
    return s.plans[slug]
end

local function MigratePlans()
    local s = DB()
    if s.migVol then return end
    s.migVol = true
    local lv = VOLS[1] and VOLS[1].lv or 20
    local pre = format(L["%d级 · "], lv)
    for _, list in pairs(s.plans) do
        for _, p in ipairs(list) do
            if type(p) == "table" and p.vol == nil then
                p.vol = lv
                local nm = tostring(p.name or "")
                if string.sub(nm, 1, #pre) ~= pre then
                    p.name = pre .. nm
                end
            end
        end
    end
end

local function MigrateTSpec()
    local s = DB()
    if s.migTS then return end
    s.migTS = true
    for slug, list in pairs(s.plans) do
        if type(list) == "table" then
            local tk, nt
            for _, sr in ipairs(SPEC_DIR[slug] or {}) do
                if sr.role == "tank" then tk = tk or sr.key else nt = nt or sr.key end
            end
            for _, p in ipairs(list) do
                if type(p) == "table" then
                    if p.tspec == "feral" then p.tspec = "cat" end
                    local bad = p.tspec == nil
                    if not bad then
                        bad = true
                        for _, sr in ipairs(SPEC_DIR[slug] or {}) do
                            if sr.key == p.tspec then bad = false break end
                        end
                    end
                    if bad then
                        p.tspec = (p.spec == "tank" and tk) or nt
                    end
                end
            end
        end
    end
end

local __playerCls
local function PlayerClassSlug()
    if __playerCls then return __playerCls end
    local ok, _, file = pcall(UnitClass, "player")
    if not ok or type(file) ~= "string" or file == "" then return nil end
    for slug, f in pairs(CLASS_FILE) do
        if f == file then __playerCls = slug break end
    end
    return __playerCls
end

BG.PlayerClassSlug = PlayerClassSlug

BG.cls = PlayerClassSlug() or "warrior"
BG.spec = "pve"
BG.pkey = nil
BG.vol = nil
BG.cur = {}
BG.ench = {}
BG.usingPlan = nil
BG.search = ""
BG.filterLv = nil
BG.onlyUsable = true
BG.srcSet = {}
BG.sel = nil
BG.wSchemes = {}
BG.wActive = nil
BG.wGen = 0
BG.autoPlan = nil

local function LoadFilterPrefs()
    local s = DB()
    if s.fOnlyUsable == nil then s.fOnlyUsable = true end
    BG.onlyUsable = true
    BG.fOneHand = (s.fOneHand == true)
    BG.fOneOnly = (s.fOneOnly == true)
    local lv = s.fFilterLv
    BG.filterLv = (type(lv) == "number" and lv >= 1 and lv <= 60) and math.floor(lv)
        or ((UnitLevel and UnitLevel("player")) or 60)
    BG.bwHidePvpInAll = (s.fHidePvpAll ~= false)
    if s.fSrcVer ~= 4 then
        if s.fSrcVer ~= 3 then
            local ss = s.fSrcSet
            if ss == nil then
                ss = {}
                for _, f in ipairs(FILTERS) do ss[f.id] = true end
            end
            ss.other = nil
            s.fSrcSet = ss
        end
        if type(s.fSrcSet) == "table" and s.fSrcSet.pvp == nil then
            s.fSrcSet.pvp = true
        end
        s.fSrcVer = 4
    end
    BG.srcSet = {}
    for _, f in ipairs(FILTERS) do
        BG.srcSet[f.id] = (s.fSrcSet[f.id] == true)
    end
    if coroutine.running() then coroutine.yield() end
    local defs = BG.InstDefs()
    local defOn = BG.DefaultInstOn(defs)
    if coroutine.running() then coroutine.yield() end
    local known = (type(s.fInstKnown) == "table") and s.fInstKnown or {}
    local stored = (type(s.fInstSet) == "table") and s.fInstSet or {}
    if s.fInstVer ~= 6 then
        s.fInstVer = 6
        known, stored = {}, {}
    end
    BG.instSet = {}
    local anySecured = false
    local __il = 0
    for _, list in pairs(defs) do
        for i = 1, #list do
            __il = __il + 1
            ns.__yslice()
            local e = list[i]
            if known[e.key] == nil then
                known[e.key] = true
                stored[e.key] = defOn[e.key] and true or nil
            end
            local on = (stored[e.key] == true)
            BG.instSet[e.key] = on
            if on then anySecured = true end
        end
    end
    if not anySecured then
        for _, list in pairs(defs) do
            for i = 1, #list do
                local e = list[i]
                BG.instSet[e.key] = (defOn[e.key] == true)
            end
        end
    end
    s.fInstKnown = known
    s.fInstSet = stored
    BG.instGen = (BG.instGen or 0) + 1
    BG.instReady = true
end

local function SaveFilterPrefs()
    if BG.EnsureArmorSel then BG.EnsureArmorSel() end
    local s = DB()
    s.fOnlyUsable = BG.onlyUsable and true or nil
    s.fOneHand = BG.fOneHand and true or nil
    s.fOneOnly = BG.fOneOnly and true or nil
    s.fFilterLv = BG.filterLv
    local ss = {}
    for _, f in ipairs(FILTERS) do
        if BG.srcSet[f.id] then ss[f.id] = true end
    end
    s.fSrcSet = ss
    local it = {}
    for k, v in pairs(BG.instSet or {}) do
        if v then it[k] = true end
    end
    s.fInstSet = it
    s.fHidePvpAll = BG.bwHidePvpInAll and true or false
    if BG.bwArmorSel then
        local m = 0
        for u = 1, 4 do if BG.bwArmorSel[u] then m = m + (2 ^ (u - 1)) end end
        s.fArmorSel = s.fArmorSel or {}
        s.fArmorSel[BG.ArmorKey()] = m
    end
end

function BG.OneHandMode()
    if BG.fOneHand ~= true then return false end
    if BG.cls == "warrior" then return BG.tspec == "fury" end
    return BG.cls == "hunter"
end

local function PlayerLevel()
    local ok, lv = pcall(UnitLevel, "player")
    return (ok and type(lv) == "number" and lv > 0) and lv or nil
end

UsableCap = function()
    if not BG.onlyUsable then return 60 end
    return tonumber(BG.filterLv) or PlayerLevel() or 60
end

local __pfac = nil
local function PlayerFac()
    if __pfac == nil then
        local ok, fg = pcall(UnitFactionGroup, "player")
        __pfac = (ok and fg == "Horde") and "h" or "a"
    end
    return __pfac
end

function BG.VendorFacOK(id)
    local fn = ns.EnsureGearVendors
    local GV = type(fn) == "function" and fn() or ns.GearVendors
    local row = GV and GV[id]
    if type(row) ~= "table" or #row == 0 then return true end
    local me = PlayerFac()
    for i = 1, #row do
        local v = row[i]
        local f = type(v) == "table" and v[3] or nil
        if f == nil or f == me then return true end
    end
    return false
end

local function GearSrcReady()
    if type(ns.GearSrcQ) ~= "table" then
        local fn = ns.EnsureGearData
        if type(fn) == "function" then fn() end
    end
end

function BG.IsT05(id)
    local t = BG.__t05
    if not t then
        t = {}
        local sets = ns.GearSetData and ns.GearSetData.sets
        local cat = EnsureCatalog()
        local nameOf, pref = {}, {}
        if type(cat) == "table" then
            for i = 1, #cat do
                ns.__yslice()
                local r = cat[i]
                local nm = r and r.name
                if type(nm) == "string" and nm ~= "" then nameOf[r.id] = nm end
            end
        end
        if type(sets) == "table" then
            for _, sid in ipairs({ 511, 512, 513, 514, 515, 516, 517, 518, 519,
                                   1778, 1673, 1669, 1676, 1675, 1679, 1671, 1681, 1667 }) do
                local st = sets[sid]
                if type(st) == "table" then
                    local p
                    for i = 1, #st do
                        t[st[i]] = true
                        local nm = nameOf[st[i]]
                        if nm then
                            if p == nil then
                                p = nm
                            else
                                local k = 0
                                local n = #p < #nm and #p or #nm
                                while k < n and p:byte(k + 1) == nm:byte(k + 1) do k = k + 1 end
                                p = p:sub(1, k)
                            end
                        end
                    end
                    if p and #p >= 2 then pref[#pref + 1] = p end
                end
            end
        end
        if type(cat) == "table" and #pref > 0 then
            local src = ns.GearSrc
            for i = 1, #cat do
                ns.__yslice()
                local r = cat[i]
                local nm = r and r.name
                local rid = r and r.id
                if rid and not t[rid] and type(nm) == "string" then
                    local hit = false
                    for j = 1, #pref do
                        if nm:sub(1, #pref[j]) == pref[j] then hit = true break end
                    end
                    if hit then
                        local kind = type(src) == "table" and src[rid] or nil
                        kind = type(kind) == "string" and (kind:match("^(.-)|") or kind) or ""
                        if (r.q or 0) >= 3 and (r.ilvl or 0) >= 55
                            and (kind == "任务奖励" or kind == "任務獎勵" or kind == "Quest reward") then
                            t[rid] = true
                        end
                    end
                end
            end
        end
        BG.__t05 = t
    end
    return t[id] == true
end

local function UsableAt(id, lv, catReq)
    GearSrcReady()
    if type(lv) == "number" and lv < 60 and BG.IsT05(id) then return false end
    local _, _, _, _, req = DG.ItemInfo(id)
    if type(req) == "number" and req > 0 and req > lv then return false end
    if type(catReq) == "number" and catReq > lv then return false end
    local qlv = ns.GearSrcQLv and ns.GearSrcQLv[id]
    if type(qlv) == "number" and qlv > 0 and qlv > lv then return false end
    local gm = ns.GearModule
    local so = gm and gm.srcOf and gm.srcOf[id]
    local inst = so and so.inst
    if inst and type(inst.levelMin) == "number" and inst.levelMin > lv then return false end
    local qid = ns.GearSrcQ and ns.GearSrcQ[id]
    local fac = qid and ns.GearQuestRace and ns.GearQuestRace[qid]
    if fac and fac ~= PlayerFac() then return false end
    if not BG.ProfWearOK(id, lv) then return false end
    if not BG.VendorFacOK(id) then return false end
    return true
end

BG.PROF_PAIR_MAP = { [164] = 2938, [165] = 2945, [171] = 2937, [182] = 2944, [185] = 2939,
                     [186] = 2946, [197] = 2948, [202] = 2941, [333] = 2940, [356] = 2943 }

function BG.SkillReqMinCharLv(needRank)
    local r = tonumber(needRank) or 0
    if r > 225 then return 35 end
    if r > 150 then return 20 end
    if r > 75 then return 10 end
    return 0
end

function BG.ProfPairSkill(sid)
    local map = BG.PROF_PAIR_MAP or {}
    if map[sid] then return map[sid] end
    for k, v in pairs(map) do
        if v == sid then return k end
    end
    return nil
end

function BG.PlayerSkillRank(skillID)
    local sid = tonumber(skillID)
    if not sid then return 0 end
    local cs = _G.C_SkillInfo
    local getFn = cs and cs.GetSkillLineInfoByID
    if type(getFn) ~= "function" then return 0 end
    local now = (type(GetTime) == "function") and GetTime() or 0
    local cache = BG.__profRankCache
    if not cache then cache = {}; BG.__profRankCache = cache end
    local hit = cache[sid]
    if type(hit) == "table" and (now - (hit.t or 0)) < 3 then return hit.rank or 0 end
    local rank = nil
    local ok, info = pcall(getFn, sid)
    if ok and type(info) == "table" and type(info.rank) == "number" then
        rank = info.rank
    end
    if rank == nil then
        local alt = BG.ProfPairSkill(sid)
        if alt and alt ~= sid then
            local ok2, info2 = pcall(getFn, alt)
            if ok2 and type(info2) == "table" and type(info2.rank) == "number" then
                rank = info2.rank
            end
        end
    end
    rank = rank or 0
    cache[sid] = { t = now, rank = rank }
    return rank
end

function BG.ProfWearSig()
    local ids = { 164, 165, 171, 182, 185, 186, 197, 202, 333, 356 }
    local parts = {}
    for i = 1, #ids do
        parts[#parts + 1] = tostring(BG.PlayerSkillRank(ids[i]) or 0)
    end
    return table.concat(parts, ".")
end

function BG.ProfWearOK(id, lv)
    local sr = ns.GearSkillReq
    local req = sr and sr[id] or nil
    if type(req) ~= "table" then return true end
    local sid = tonumber(req[1])
    local need = tonumber(req[2])
    if not sid or not need or need <= 0 then return true end
    local capLv = tonumber(lv) or PlayerLevel() or 60
    if BG.SkillReqMinCharLv(need) > capLv then return false end
    return (BG.PlayerSkillRank(sid) or 0) >= need
end

BG.CatKind = CatKind
BG.ClassWear = ClassWear
BG.ClsOK = ClsOK
function BG.CanEquip(id, cls)
    cls = cls or PlayerClassSlug() or BG.cls
    local t = cls and USABLE[cls]
    if not t then return true end
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) ~= "function" then return true end
    local ok, _, _, _, _, _, c, u = pcall(fn, id)
    if not ok or (c ~= 2 and c ~= 4) then return true end
    if c == 2 then
        if not InList(t.weapon, u) then return false end
    elseif not (u == nil or u == 0 or u == 5) then
        if u == 6 then
            if not t.shield then return false end
        elseif u >= 1 and u <= 4 then
            if not InList(t.armor, u) then return false end
        elseif not (t.relic and InList(t.relic, u)) then
            return false
        end
    end
    local m = ns.GearCls and ns.GearCls[id]
    local b = CLS_BIT[cls]
    if m and b and bit.band(m, b) == 0 then return false end
    local gc = ns.GearCatalog
    local qcl = gc and gc.QuestClass and gc.QuestClass(id)
    if qcl ~= nil then return qcl == b end
    return true
end
BG.CatRowsFor = CatRowsFor
BG.UsableAt = UsableAt
BG.BumpWeights = BumpWeights
BG.GetUsableCap = function() return UsableCap and UsableCap() or 60 end
function BG.PoolOK(id)
    local t = ns.BisBlock
    if type(t) ~= "table" then return true end
    if t[id] ~= true then return true end
    local c = BG.__priceOK
    if type(c) ~= "table" then c = {}; BG.__priceOK = c end
    local v = c[id]
    if v == nil then
        v = false
        local api = ns.ProfAPI
        if api and type(api.AHPriceOf) == "function" then
            local ok, p = pcall(api.AHPriceOf, id)
            if ok and type(p) == "number" and p > 0 and p < math.huge then v = true end
        end
        c[id] = v
    end
    return v
end

local function ClassRec()
    for _, c in ipairs(CurVol().classes) do
        if c.slug == BG.cls then return c end
    end
end

local function SpecRec()
    local c = ClassRec()
    if not c then return nil end
    local byId, byT, exact = nil, nil, nil
    for _, sp in ipairs(c.specs) do
        local idHit = (sp.id == BG.spec)
        local tHit = (BG.tspec ~= nil and sp.tspec == BG.tspec)
        if idHit then byId = byId or sp end
        if tHit then byT = byT or sp end
        if idHit and tHit then
            if BG.pkey and BG.pkey == sp.key then return sp end
            exact = exact or sp
        end
    end
    return exact or byT or byId or c.specs[1]
end

local function SyncSpecFromTspec()
    local c = ClassRec()
    if not (c and BG.tspec) then return end
    for _, sp in ipairs(c.specs) do
        if sp.tspec == BG.tspec and sp.id then
            BG.spec = sp.id
            BG.pkey = sp.key
            return
        end
    end
end

local function SpecLabel()
    for _, def in ipairs(SPEC_DEFS) do
        if def.id == BG.spec then return def.label end
    end
    return string.upper(BG.spec)
end

local function TSpecLabel()
    for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
        if sr.key == BG.tspec then return L[sr.label] or sr.label end
    end
    return SpecLabel()
end

local function RecItem(sp, slotKey)
    if not sp then return nil end
    local sides = sp.slots[slotKey]
    if type(sides) ~= "table" then return nil end
    local i = (BG.side or PlayerFac()) == "h" and 2 or 1
    while i <= #sides do
        local s = sides[i]
        if type(s) == "table" and type(s[1]) == "number"
            and not BG.EraBlocked(s[1]) and BG.PoolOK(s[1]) then
            return s[1], s[2], s[3]
        end
        i = i + 1
    end
    return nil
end

local function CurSide()
    return BG.side or PlayerFac()
end

local function SideHas(sp, slotKey, side)
    local sides = sp and sp.slots and sp.slots[slotKey]
    if type(sides) ~= "table" then return false end
    local s = sides[(side or CurSide()) == "h" and 2 or 1]
    return type(s) == "table" and s[1] ~= nil
end

local function MainKey(sp, side)
    if BG.OneOnly() then return "main-hand" end
    if not sp then return "main-hand" end
    side = side or CurSide()
    if SideHas(sp, "two-hand", side) then return "two-hand" end
    if SideHas(sp, "main-hand", side) then return "main-hand" end
    if sp.slots["two-hand"] then return "two-hand" end
    return "main-hand"
end

function BG.IsTwoHandItem(id)
    if type(id) ~= "number" then return false end
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) ~= "function" then return false end
    local ok, _, _, _, eq = pcall(fn, id)
    return ok and eq == "INVTYPE_2HWEAPON"
end

function BG.MainDisp(sp)
    local cur = BG.cur
    local lock = BG.OneOnly()
    if cur and not BG.switchedToDual then
        if cur["two-hand"] and not lock then return "two-hand" end
        if cur["main-hand"] then return "main-hand" end
        if cur["main"] then return "main" end
    end
    local pl = BG.usingPlan
    if pl and pl.items then
        if pl.items["two-hand"] and not lock then return "two-hand" end
        if pl.items["main-hand"] then return "main-hand" end
    end
    return MainKey(sp)
end

BG.DUP_PAIRS = { { "finger", "finger2" }, { "trinket", "trinket2" } }

function BG.FixDupTrinket(t)
    if type(t) ~= "table" then return false end
    local fixed = false
    local dp = BG.DUP_PAIRS
    for i = 1, #dp do
        local a, b = dp[i][1], dp[i][2]
        if t[a] and t[b] and t[a] == t[b] then
            t[b] = nil
            fixed = true
        end
    end
    return fixed
end

function BG.FixWeaponPair(t)
    if type(t) ~= "table" then return false end
    if BG.OneOnly() and t["two-hand"] then
        t["two-hand"] = nil
        return true
    end
    if not t["two-hand"] then return false end
    local had = t["main-hand"] ~= nil or t["off-hand"] ~= nil
        or t["held"] ~= nil or t["shield"] ~= nil
    t["main-hand"] = nil
    t["off-hand"] = nil
    t["held"] = nil
    t["shield"] = nil
    return had
end

local function OffKey(sp, side)
    if BG.OneHandOnly() then return "shield" end
    if BG.OneOnlyLock() then return "off-hand" end
    if not sp then return "off-hand" end
    side = side or CurSide()
    for _, k in ipairs({ "off-hand", "held", "shield" }) do
        if SideHas(sp, k, side) then return k end
    end
    for _, k in ipairs({ "off-hand", "held", "shield" }) do
        if sp.slots[k] then return k end
    end
    return "off-hand"
end

local function DataKey(sp, slotKey)
    if slotKey == "main" or slotKey == "two-hand" or slotKey == "main-hand" then
        if slotKey == "two-hand" and not SideHas(sp, "two-hand") then
            return MainKey(sp)
        end
        if slotKey == "main-hand" and not SideHas(sp, "main-hand") then
            return MainKey(sp)
        end
        return slotKey == "main" and BG.MainDisp(sp) or slotKey
    end
    if slotKey == "shield" and BG.OneHandOnly() then return "shield" end
    if slotKey == "off" or slotKey == "off-hand" or slotKey == "held" or slotKey == "shield" then
        if MainKey(sp) == "two-hand" then return "off-hand" end
        return OffKey(sp)
    end
    if slotKey == "ranged" then return "ranged" end
    return slotKey
end

local function CurItem(sp, slotKey)
    local offSlot = (slotKey == "off" or slotKey == "off-hand" or slotKey == "held" or slotKey == "shield")
    if offSlot and BG.MainDisp(sp) == "two-hand" then return nil end
    local dk = (slotKey == "main") and BG.MainDisp(sp) or DataKey(sp, slotKey)
    local pl = BG.usingPlan
    local v = BG.cur[dk]
    if not v and pl and pl.items then v = pl.items[dk] end
    if type(v) == "table" then v = v[1] end
    if not v and BG.usingPlan == nil and BG.autoPlan == nil then v = RecItem(sp, dk) end
    if v and dk == "trinket2" then
        local o = BG.cur["trinket"]
        if not o and pl and pl.items then o = pl.items["trinket"] end
        if not o and BG.usingPlan == nil and BG.autoPlan == nil then o = RecItem(sp, "trinket") end
        if o and o == v then return nil end
    end
    if v and dk == "finger2" then
        local o = BG.cur["finger"]
        if not o and pl and pl.items then o = pl.items["finger"] end
        if not o and BG.usingPlan == nil and BG.autoPlan == nil then o = RecItem(sp, "finger") end
        if o and o == v then return nil end
    end
    return v
end

local ENCH_SLOTS = {
    [ns.DL("头部")] = { "head" },
    [ns.DL("颈部")] = { "neck" }, [ns.DL("背部")] = { "back" }, [ns.DL("胸部")] = { "chest" },
    [ns.DL("手腕")] = { "wrist" }, [ns.DL("手部")] = { "hands" }, [ns.DL("腿部")] = { "legs" },
    [ns.DL("脚")] = { "feet" }, [ns.DL("肩部")] = { "shoulder" }, [ns.DL("双手武器")] = { "two-hand" },
    [ns.DL("主手")] = { "main-hand" }, [ns.DL("副手")] = { "off-hand" },
    [ns.DL("副手：盾牌")] = { "off-hand" }, [ns.DL("远程")] = { "ranged" },
    [ns.DL("手部、腿部")] = { "hands", "legs" }, [ns.DL("主手、副手")] = { "main-hand", "off-hand" },
}

local V2_ENCH_SLOT = {
    bracer = "bracer", gloves = "gloves", weapon_1h = "weapon_1h", weapon_2h = "weapon_2h",
    cloak = "cloak", chest = "chest", boots = "boots", shield = "shield", offhand = "offhand", neck = "neck",
}

local ENCH_DB = nil

function BG.MaxEnchOn()
    local lv = (UnitLevel and UnitLevel("player")) or 0
    if lv < 55 then return false end
    if DF_Locale and DF_Locale() ~= "zhCN" then return false end
    return type(ns.BISMaxEnch) == "table"
end

function BG.MaxEnchList(sp)
    if not BG.MaxEnchOn() or not sp or not sp.tspec then return nil end
    local t = ns.BISMaxEnch[BG.cls]
    if not t then return nil end
    local list = t[sp.tspec]
    if type(list) ~= "table" then return nil end
    local out = {}
    for i = 1, #list do
        local r = list[i]
        if r.key == "head" or r.key == "legs" then
            local e = {}
            for k, v in pairs(r) do e[k] = v end
            out[#out + 1] = e
        end
    end
    local rows = ns.ClassEnchantGuide
    if type(rows) == "table" then
        local present = {}
        for i = 1, #out do present[out[i].key] = true end
        local function add(slot, name, effect, lvl)
            if present[slot] or type(name) ~= "string" or name == "" then return end
            out[#out + 1] = { key = slot, name = name, eff = effect, lvl = lvl }
            present[slot] = true
        end
        for _, group in ipairs(rows.groups or {}) do
            for _, item in ipairs(group.items or {}) do
                local headName, legName
                for _, id in ipairs(item.mids or {}) do
                    local name = DG.ItemName(id)
                    if name == "急速秘药" then headName, legName = name, name
                    elseif name == "专注秘药" then legName = legName or name
                    else headName = headName or name end
                end
                if headName then add("head", headName, item.effect, item.qlvl) end
                if legName then add("legs", legName, item.effect, item.qlvl) end
            end
        end
    end
    return out
end

function BG.MaxEnchFor(sp, dk)
    local l = BG.MaxEnchList(sp)
    if not l or not dk then return nil end
    for i = 1, #l do
        if l[i].key == dk then return l[i] end
    end
    return nil
end

local function GetProfAPI()
    if type(ns.EnsureProfAPI) == "function" then
        local api = ns.EnsureProfAPI()
        if type(api) == "table" then return api end
    end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

local function EnsureEnchDB()
    if ENCH_DB then return ENCH_DB end
    local api = GetProfAPI()
    local db = {}
    local CLASSES = { "warrior", "paladin", "hunter", "rogue",
                      "priest", "mage", "warlock", "druid", "shaman" }
    local function AddEntry(entry)
        for _, cls in ipairs(CLASSES) do
            for _, spec in ipairs({ "pve", "pvp", "tank" }) do
                local k = cls .. ":" .. spec
                local list = db[k]
                if not list then list = {} db[k] = list end
                list[#list + 1] = entry
            end
        end
    end
    if api and type(api.EnchantEntries) == "function" then
        local SLOT_LOC_MAP = {
            cloak = "背部", bracer = "手腕", gloves = "手部", boots = "脚",
            chest = "胸部", neck = "颈部",
        }
        for _, e in ipairs(api.EnchantEntries() or {}) do
            ns.__yslice()
            local es = e.enchantSlot
            local nm = (type(e.shortName) == "string" and e.shortName ~= "") and e.shortName or e.name
            local lv = tonumber(e.learnedAt) or nil
            local function mkEnt(slotLocKey, eqKey)
                return {
                    slot = slotLocKey and ns.DL(slotLocKey) or nil,
                    __equipment = eqKey,
                    spell = e.spellID,
                    name = nm,
                    eff = e.effect or "",
                    lvl = lv,
                    mats = e.mats,
                }
            end
            local locKey = SLOT_LOC_MAP[es]
            if locKey then
                AddEntry(mkEnt(locKey, nil))
            elseif es == "weapon_1h" then
                AddEntry(mkEnt("主手", nil))
                AddEntry(mkEnt("副手", "off-hand"))
            elseif es == "weapon_2h" then
                AddEntry(mkEnt("双手武器", nil))
            elseif es == "shield" then
                AddEntry(mkEnt("副手：盾牌", "shield"))
            elseif es == "offhand" then
                AddEntry(mkEnt("副手", "off-hand"))
            end
        end
    end
    if api and type(api.ArmorKitEntries) == "function" then
        for _, k in ipairs(api.ArmorKitEntries() or {}) do
            if type(k.itemID) == "number" then
                for _, slot in ipairs({ ns.DL("胸部"), ns.DL("腿部"), ns.DL("手部"), ns.DL("脚") }) do
                    AddEntry({
                        slot = slot,
                        item = k.itemID,
                        spell = k.spellID,
                        eff = k.effect or "",
                        lvl = tonumber(k.learnedAt) or nil,
                        mats = k.mats,
                        req = tonumber(k.reqItemLevel) or nil,
                    })
                end
            end
        end
    end
    if api and next(db) ~= nil then
        ENCH_DB = db
    end
    return db
end

local function EnchCap(lvOverride)
    if lvOverride then return tonumber(lvOverride) or nil end
    if BG.onlyUsable then return tonumber(BG.filterLv) or PlayerLevel() or 60 end
    return nil
end

local function EnchRowsFor(sp, dk)
    local out = {}
    if not dk then return out end
    local cache = BG.__enchRowsCache or {}
    BG.__enchRowsCache = cache
    local equipment
    if dk == "off" then equipment = OffKey(sp) end
    local ck = BG.cls .. ":" .. (equipment == "off-hand" and "off-hand" or dk)
    if dk == "shield" or dk == "off-hand" then equipment = dk end
    if cache[ck] and type(cache[ck]) == "table" and #cache[ck] > 0 then return cache[ck] end
    local slotKey = equipment or dk
    local db = EnsureEnchDB()
    local list = db[BG.cls .. ":" .. (sp and sp.id or BG.spec)] or {}
    local seen = {}
    local function Add(row, key)
        key = key or (row.item and ("i:" .. row.item)) or (row.spell and ("s:" .. row.spell)) or
                      ((tostring(row.name) .. "|" .. tostring(row.eff or "")))
        if not seen[key] then
            seen[key] = true
            local copy = {}
            for k, v in pairs(row) do copy[k] = v end
            copy.slot = dk
            out[#out + 1] = copy
        end
    end
    if equipment then
        for _, e in ipairs(list) do
            if e.__equipment == equipment then Add(e) end
        end
    end
    if not equipment and slotKey ~= "off" then
        for _, e in ipairs(list) do
            if not e.__equipment then
                for _, k in ipairs(ENCH_SLOTS[e.slot] or {}) do
                    if k == slotKey then Add(e) break end
                end
            end
        end
    end
    table.sort(out, function(a, b)
        local la, lb = tonumber(a.lvl) or 0, tonumber(b.lvl) or 0
        if la ~= lb then return la > lb end
        return tostring(a.name or a.eff or "") < tostring(b.name or b.eff or "")
    end)
    if BG.cls == "paladin" and dk == "head" or BG.cls == "paladin" and dk == "legs" then
        local effects = {
            { key = 18332, name = "急速秘药", eff = "+1% 急速", lvl = 60 },
            { key = 18333, name = "专注秘药", eff = "+8 治疗和法术伤害", lvl = 60 },
            { key = 11735, name = "防护秘药", eff = "+1% 躲闪", lvl = 59 },
            { key = 16083, name = "次级冥思秘药", eff = "+150 点法力值", lvl = 50 },
            { key = 18330, name = "次级体质秘药", eff = "+150 点生命值", lvl = 50 },
            { key = 10486, name = "次级坚韧秘药", eff = "+125 护甲", lvl = 50 },
            { key = 10481, name = "次级适应秘药", eff = "+20 火焰抗性", lvl = 50 },
            { key = 18331, name = "次级贪婪秘药", eff = "+8 所有属性", lvl = 50 },
        }
        local present, added, result = {}, {}, {}
        for i = 1, #out do
            local e = out[i]
            local hit
            for _, h in ipairs(effects) do
                if (e.eff == h.eff or e.eff == h.name or e.name == h.name) and not present[h.key] then
                    hit = h
                    break
                end
            end
            if hit then
                present[hit.key] = true
                local adopted = {}
                for k, v in pairs(e) do adopted[k] = v end
                adopted.name, adopted.eff, adopted.lvl, adopted.req = hit.name, hit.name, hit.lvl, hit.lvl
                adopted.item, adopted.__guide, adopted.enchantID, adopted.effect = nil, true, hit.key, hit.eff
                result[#result + 1] = adopted
            else
                added[#added + 1] = e
            end
        end
        for _, h in ipairs(effects) do
            if not present[h.key] then
                result[#result + 1] = { slot = dk, eff = h.eff, effect = h.eff, lvl = h.lvl, name = h.name,
                                        __classGuide = true, __guide = true, enchantID = h.key }
            end
        end
        for _, e in ipairs(added) do result[#result + 1] = e end
        out = result
    end
    if equipment == "shield" then
        for _, spike in ipairs({ {6042, "铁质盾刺", 5, 30}, {7967, "秘银盾刺", 8, 43}, {12645, "瑟银盾刺", 12, 55} }) do
            local nm = DG.ItemName(spike[1])
            if not nm or nm == L["暂时没有客户端数据"] then nm = spike[2] end
            Add({ __equipment = "shield", __spike = true, item = spike[1], name = nm,
                  eff = "格挡时对敌人造成 " .. tostring(spike[3]) .. " 点伤害", crafted = "blacksmithing", req = spike[4] }, "i:" .. spike[1])
        end
    end
    local slotForGuide = slotKey
    if (slotForGuide == "head" or slotForGuide == "legs") and not equipment then
        local g = ns.ClassEnchantGuide
        for _, gr in ipairs((type(g) == "table" and g.groups) or {}) do
            for _, it in ipairs(gr.items or {}) do
                local mid = type(it.mids) == "table" and tonumber(it.mids[1]) or nil
                if mid then
                    Add({
                        item = mid,
                        name = DG.ItemName(mid),
                        eff = it.effect or "",
                        lvl = tonumber(it.qlvl) or nil,
                        mats = it.mats,
                    }, "i:" .. mid)
                end
            end
        end
    end
    if #out > 0 then cache[ck] = out end
    return out
end

local function EnchCat(e)
    local s = string.lower(tostring(e.eff or "") .. " " .. tostring(e.name or ""))
    local has = function(w) return type(w) == "string" and w ~= "" and string.find(s, string.lower(w), 1, true) ~= nil end
    if has(L["力量"]) or has(L["敏捷"]) or has(L["智力"]) or has(L["精神"]) then return "main" end
    if has(L["耐力"]) then return "sta" end
    if has(L["抗性"]) then return "res" end
    if has(L["攻击强度"]) or has(L["法术强度"]) or has(L["伤害"]) or has(L["治疗"]) then return "pow" end
    if has(L["几率"]) or has(L["触发"]) or has(L["命中时"]) then return "proc" end
    return "misc"
end

local function EnchMatchFilter(e)
    local f = BG.enchFilter
    if not f then return true end
    return EnchCat(e) == f
end

local function EnchToken(e)
    if e.__equipment == "shield" then return e.item or e.spell end
    if e.__guide then return e.name end
    return e.item or e.eff
end
local EnchantToken = EnchToken

local function EnchName(e)
    if e.item then
        local nm = DG.ItemName(e.item) or ""
        for _, p in ipairs({ L["公式："], L["公式: "], L["公式:"] }) do
            if string.sub(nm, 1, #p) == p then
                return string.sub(nm, #p + 1)
            end
        end
        return nm
    end
    return e.name or e.eff or ""
end

local function EnchLabel(e)
    if e.item then
        local name = DG.ItemName(e.item)
        if type(name) == "string" and name ~= "" and name ~= L["暂时没有客户端数据"] then return name end
        return e.name or e.eff or ""
    end
    return e.name or e.eff or ""
end

local function EnchFind(sp, tok)
    for _, row in ipairs(EnchRowsFor(sp, "shield")) do
        if row.spell == tok then return row end
    end
    local db = EnsureEnchDB()
    local key = BG.cls .. ":" .. (sp and sp.tspec or BG.tspec or sp and sp.id or BG.spec)
    BG.__enchIdx = BG.__enchIdx or {}
    local idx = BG.__enchIdx[key]
    if not idx then
        idx = {}
        for _, e in ipairs(db[key] or {}) do
            if e.eff ~= nil and idx[e.eff] == nil then idx[e.eff] = e end
            if e.spell ~= nil and idx[e.spell] == nil then idx[e.spell] = e end
            if e.item ~= nil and idx[e.item] == nil then idx[e.item] = e end
        end
        BG.__enchIdx[key] = idx
    end
    if not idx[tok] and type(tok) == "number" then
        for _, e in ipairs(db[key] or {}) do
            if e.item == tok then return e end
        end
    end
    return idx[tok]
end

local function EnchText(sp, tok)
    if tok == nil then return "" end
    local ck = tostring(sp and sp.id or BG.spec) .. "|" .. tostring(tok)
    local c = BG.__enchTextCache
    if c and c[ck] ~= nil then return c[ck] end
    local e = EnchFind(sp, tok)
    local res = e and EnchLabel(e) or (type(tok) == "string" and tok) or ""
    if type(tok) == "number" then
        local mapItem = ns.BisEnchSpellItem and ns.BisEnchSpellItem[tok]
        if type(mapItem) == "number" then
            local inm = nil
            if C_Item and C_Item.GetItemInfo then
                local ok, v = pcall(C_Item.GetItemInfo, mapItem)
                if ok and type(v) == "string" then inm = v end
            end
            if (not inm or inm == "") and DG and DG.ItemName then
                local dn = DG.ItemName(mapItem)
                if type(dn) == "string" then inm = dn end
            end
            if type(inm) == "string" and inm ~= "" and inm ~= L["暂时没有客户端数据"] then
                res = inm
            elseif DG and DG.RequestItem then
                pcall(DG.RequestItem, mapItem)
            end
        end
        local mapName = ns.BisEnchSpellName and ns.BisEnchSpellName[tok]
        if type(mapName) == "string" and mapName ~= "" then
            res = mapName
        elseif not mapItem then
            local cs = C_Spell and C_Spell.GetSpellInfo
            if type(cs) == "function" then
                local ok, info = pcall(cs, tok)
                if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
                    res = info.name
                end
            end
        end
        if (res == nil or res == "") and DG and DG.ItemName then
            local inm = DG.ItemName(tok)
            if type(inm) == "string" and inm ~= "" and inm ~= L["暂时没有客户端数据"] then res = inm end
        end
    end
    if not (type(tok) == "number" and ns.BisEnchSpellItem and ns.BisEnchSpellItem[tok] and (res == nil or res == "")) then
        BG.__enchTextCache = BG.__enchTextCache or {}
        BG.__enchTextCache[ck] = res
    end
    return res
end

local function PlanEnch(sp, dk)
    if not sp or type(sp.enchs) ~= "table" or not dk then return nil end
    for _, e in ipairs(sp.enchs) do
        for _, k in ipairs(ENCH_SLOTS[e.slot] or {}) do
            if k == dk then return e end
        end
    end
    return nil
end

local function CurEnch(sp, dk, lvOverride)
    local id = BG.ench and BG.ench[dk]
    if id then return id end
    local ap = BG.usingPlan
    if ap and ap.noEnch then return nil end
    local pl = BG.usingPlan
    if pl and type(pl.enchs) == "table" then
        local pe = pl.enchs[dk]
        if pe == nil then
            if dk == "main-hand" or dk == "two-hand" then pe = pl.enchs.main
            elseif dk == "off-hand" or dk == "held" or dk == "shield" then pe = pl.enchs.off end
        end
        if pe then return pe end
    end
    if pl and pl.guide then return nil end
    local ge = BG.MaxEnchFor and BG.MaxEnchFor(sp, dk)
    if ge then return ge.name end
    local pe = PlanEnch(sp, dk)
    if pe then return pe.eff or EnchToken(pe) end
    local capSel = lvOverride and lvOverride * 5 or nil
    local cap = EnchCap(lvOverride)
    local ck = tostring(BG.cls) .. ":" .. tostring(sp and sp.tspec or BG.tspec or (sp and sp.id) or BG.spec) .. ":" .. tostring(dk) .. ":" .. tostring(lvOverride)
    local cc = BG.__curEnchCache
    if cc and cc[ck] ~= nil then return cc[ck] ~= false and cc[ck] or nil end
    local rec
    for _, e in ipairs(EnchRowsFor(sp, dk)) do
        if not (cap and e.req and e.req > cap)
           and not (capSel and e.lvl and e.lvl > capSel) then rec = e break end
    end
    local rv = rec and EnchToken(rec) or nil
    BG.__curEnchCache = BG.__curEnchCache or {}
    BG.__curEnchCache[ck] = rv or false
    return rv
end

local CLASS_CN = {
    warrior = L["战士"], paladin = L["圣骑士"], hunter = L["猎人"], rogue = L["潜行者"],
    priest = L["牧师"], mage = L["法师"], warlock = L["术士"], druid = L["德鲁伊"],
    shaman = L["萨满祭司"],
}
local function ClassName(slug)
    local file = CLASS_FILE[slug]
    local T = type(LOCALIZED_CLASS_NAMES) == "table" and LOCALIZED_CLASS_NAMES
    local loc = T and file and T[file]
    return loc or CLASS_CN[slug] or file or slug
end

local function QColor(q)
    if type(q) == "number" then return QUALITY_COLORS[q] or C_TEXT end
    return C_TEXT
end

local function ItemQuality(sp, itemID, siteQ)
    local _, _, cq = DG.ItemInfo(itemID)
    if type(cq) == "number" then return cq end
    if sp and type(siteQ) == "number" then return siteQ end
    return nil
end

local function ItemIcon(itemID)
    if itemID == nil then return FALLBACK_ICON end
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, ic = pcall(C_Item.GetItemIconByID, itemID)
        if ok and type(ic) == "number" and ic ~= 0 then return ic end
    end
    if type(GetItemIcon) == "function" then
        local ok, ic = pcall(GetItemIcon, itemID)
        if ok and type(ic) == "number" and ic ~= 0 then return ic end
    end
    local info = { DG.ItemInfo(itemID) }
    if type(info[10]) == "number" and info[10] ~= 0 then return info[10] end
    local ins = { DG.ItemInfoInstant(itemID) }
    if type(ins[10]) == "number" and ins[10] ~= 0 then return ins[10] end
    return FALLBACK_ICON
end

local function ItemTip(owner, itemID, extra)
    if not GameTooltip then return end
    local T = ns.Tip
    if not T or not T.ShowItem then return end
    T.ShowItem(owner, itemID, {
        useHyperlink = true,
        link = DG.ItemLink(itemID),
        fallback = function(gt)
            _G.DF_NS.VisualComp.AddLine(gt, DG.ItemName(itemID), 0.8, 0.8, 0.8, true)
        end,
        extraLines = type(extra) == "table" and extra or nil,
        extraColor = { 0.55, 0.75, 0.55 },
    })
end

local function TipOff()
    if ns.Tip then ns.Tip.Hide(nil) elseif GameTooltip then pcall(GameTooltip.Hide, GameTooltip) end
end

local function EnchTip(owner, e)
    if not GameTooltip or not e then return end
    local T = ns.Tip
    if not T or not T.ShowText then return end
    T.ShowText(owner, nil, nil, {
        render = function(gt)
            local VC = _G.DF_NS.VisualComp
            VC.AddLine(gt, EnchName(e), 1, 0.82, 0.4, true)
            if (e.effect or e.eff) and (e.effect or e.eff) ~= "" then
                VC.AddLine(gt, e.effect or e.eff, 0.9, 0.9, 0.9, true)
            end
            if e.lvl and not e.enchantID then
                VC.AddLine(gt, format(L["附魔 %d"], e.lvl), 0.6, 0.65, 0.7, true)
            end
            if type(e.mats) == "table" and #e.mats > 0 then
                local parts = {}
                for _, m in ipairs(e.mats) do
                    parts[#parts + 1] = (DG.ItemName(m[1]) or tostring(m[1])) .. " x" .. tostring(m[2] or 1)
                end
                VC.AddLine(gt, format(L["材料：%s"], table.concat(parts, "、")), 0.7, 0.7, 0.7, true)
            end
        end,
    })
end

local function LinkToChat(itemID)
    if DG and DG.AHSearchItem and DG.AHSearchItem(itemID) then return end
    if DG and DG.InsertItemLink then
        DG.InsertItemLink(itemID)
        return
    end
    local _, link = DG.ItemInfo(itemID)
    if link and ChatFrame_InsertLink then
        ChatFrame_InsertLink(link)
    end
end

local PROF_NAMES = {
    blacksmithing = L["锻造"], leatherworking = L["制皮"], tailoring = L["裁缝"],
    alchemy = L["炼金"], engineering = L["工程学"], enchanting = L["附魔"],
    cooking = L["烹饪"], firstaid = L["急救"], fishing = L["钓鱼"],
}

local function QuestTitle(qid)
    if not (C_QuestLog and C_QuestLog.GetTitleForQuestID) then return nil end
    local ok, t = pcall(C_QuestLog.GetTitleForQuestID, qid)
    if ok and type(t) == "string" and t ~= "" then return t end
    return nil
end

local function SrcText(src)
    if type(src) ~= "table" then return "" end
    local t = src.t
    if t == "quest" then
        local qid = src.q and tonumber(src.q) or nil
        local qn = qid and QuestTitle(qid) or nil
        local head = L["任务："] .. (qn or (qid and ("#" .. qid) or "?"))
        if not src.note or src.note == "" then return head end
        local note = src.note:gsub("(%d+)%s*级起", "%1级可接")
        note = note:gsub("(%d+)%s*級起", "%1級可接")
        note = note:gsub("[、，]", " · ")
        return head .. " · " .. note
    elseif t == "boss" then
        local who = src.boss and (src.boss .. " · ") or ""
        return who .. (src.dung or L["副本"]) .. (src.rate and (" · " .. src.rate) or "")
    elseif t == "craft" then
        local pn = PROF_NAMES[src.prof] or src.prof or L["制造"]
        return pn .. (src.lvl and format("（%d）", src.lvl) or "")
            .. (src.note and (" · " .. src.note) or "")
    elseif t == "rare" then
        return L["稀有 · "] .. (src.note or "")
    elseif t == "books" then
        return src.note or L["图书馆之友"]
    end
    return src.note or ""
end

local ALL_SLOT_KEYS = {}
for _, k in ipairs(SLOTS_LEFT) do ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = k end
for _, k in ipairs(SLOTS_RIGHT) do ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = k end
ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = "two-hand"
ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = "main-hand"
ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = "off-hand"
ALL_SLOT_KEYS[#ALL_SLOT_KEYS + 1] = "ranged"

local function SumStats()
    local sp = SpecRec()
    local acc = {}
    if not sp then BG.__gearItemStats = {}; return acc end
    local seen = {}
    local idList = {}
    local dkMain, dkOff = BG.MainDisp(sp), OffKey(sp)
    for _, key in ipairs(ALL_SLOT_KEYS) do
        local dk = key
        if key == "two-hand" or key == "main-hand" then
            dk = dkMain
        elseif key == "off-hand" then
            dk = (dkMain == "two-hand") and nil or dkOff
        end
        local id = dk and CurItem(sp, dk) or nil
        if id and not seen[id] then
            seen[id] = true
            idList[#idList + 1] = id
        end
    end
    local sig = table.concat(idList, ",")
    if BG.__sumStatSig == sig and BG.__sumStatCache and BG.__gearItemStatsAllOk then
        return BG.__sumStatCache
    end
    local list = {}
    local allOk = true
    local fn = GetItemStats or (C_Item and C_Item.GetItemStats)
    for _, id in ipairs(idList) do
        local gotTable = false
        if type(fn) == "function" then
            local ok, stats = pcall(fn, DG.ItemLink(id))
            if ok and type(stats) == "table" then
                gotTable = true
                local clean = {}
                for k, v in pairs(stats) do
                    local sv = BG.SafePublicNum(v)
                    if sv then
                        clean[k] = sv
                        acc[k] = (acc[k] or 0) + sv
                    end
                end
                list[#list + 1] = clean
            end
        end
        if not gotTable then allOk = false end
    end
    BG.__gearItemStats = list
    if allOk then
        BG.__sumStatSig = sig
        BG.__sumStatCache = acc
        BG.__gearItemStatsAllOk = true
    else
        BG.__sumStatSig = nil
        BG.__gearItemStatsAllOk = nil
    end
    return acc
end

local function PaintTopbar()
    local dir = SPEC_DIR[BG.cls] or {}
    for i = 1, 4 do
        local bt = BG.tspecBtns and BG.tspecBtns[i]
        if bt then
            local sr = dir[i]
            if sr then
                if not bt.__tbShown then bt:Show(); bt.__tbShown = true end
                local tl = L[sr.label] or sr.label
                if bt.__tbTxt ~= tl then bt:SetText(tl); bt.__tbTxt = tl end
                if bt.__icon and bt.__tbIc ~= sr.icon then bt.__icon:SetTexture(sr.icon); bt.__tbIc = sr.icon end
                local on = (BG.tspec ~= nil and BG.tspec == sr.key)
                    or (BG.tspec == nil and ((sr.role == "tank" and BG.spec == "tank")
                        or (sr.role ~= "tank" and BG.spec ~= "tank")))
                if bt.__tbSel ~= on then SetButtonSelected(bt, on); bt.__tbSel = on end
            else
                if bt.__tbShown ~= false then bt:SetShown(false); bt.__tbShown = false end
            end
        end
    end
    if BG.ddBtn and BG.ddBtn.__ddCls ~= BG.cls then
        BG.ddBtn.__ddCls = BG.cls
        BG.ddBtn:SetText(ClassName(BG.cls))
        local rc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[CLASS_FILE[BG.cls] or ""]
        if rc and rc.r then BG.ddBtn.lbl:SetTextColor(_G.DF_NS.VisualComp.RGB(rc.r, rc.g, rc.b)) end
        if BG.ddBtn.__icon then BG.ddBtn.__icon:SetTexture(ClassIconPath(BG.cls)) end
    end
    if BG.LayoutSpecBtns then BG.LayoutSpecBtns(false) end
    BG.__paintedTSpec = BG.tspec
    BG.__specDirty = nil
end

function BG.FitSlot(cell, native)
    if native then
        local width = cell:GetWidth() - 52
        local name, ench = cell.name:GetText(), cell.ench:GetText()
        if cell.__dfName ~= name then
            ns.ForeverSkin.FitLabel(cell.name, width, 14, 12)
            cell.__dfName = name
        end
        if cell.__dfEnch ~= ench or cell.ench:GetWidth() ~= width then
            ns.ForeverSkin.FitLabel(cell.ench, width, 12, 11)
            cell.__dfEnch = ench
        end
    else
        cell.__dfName, cell.__dfEnch = nil, nil
        cell.ench:SetWidth(0)
        local path, size, flags = cell.name:GetFont()
        if size ~= 14 then cell.name:SetFont(path, 14, flags or "") end
        path, size, flags = cell.ench:GetFont()
        if size ~= 12 then cell.ench:SetFont(path, 12, flags or "") end
    end
end

function BG.ItemSetIdOf(id)
    if type(id) ~= "number" then return nil end
    local mc = BG.__itemSetCache
    if not mc then mc = {}; BG.__itemSetCache = mc end
    local v = mc[id]
    if v then return v end
    local gs = rawget(ns, "GearScoreData")
    local so = gs and rawget(gs, "setOf") or nil
    local sid = (type(so) == "table" and tonumber(so[id])) or nil
    if not sid and type(C_Item) == "table" and type(C_Item.GetItemInfo) == "function" then
        local r = { pcall(C_Item.GetItemInfo, id) }
        if r and r[1] then sid = tonumber(r[17]) end
    end
    if not sid or sid <= 0 then return nil end
    mc[id] = sid
    return sid
end

function BG.SetNameCached(sid)
    local nc = BG.__setNameCache
    if not nc then nc = {}; BG.__setNameCache = nc end
    local v = nc[sid]
    if type(v) == "string" and v ~= "" then return v end
    if type(C_Item) == "table" and type(C_Item.GetItemSetInfo) == "function" then
        local ok, nm = pcall(C_Item.GetItemSetInfo, sid)
        if ok and type(nm) == "string" and nm ~= "" then
            nc[sid] = nm
            return nm
        end
    end
    return nil
end

function BG.SetTotalOf(sid)
    local dc = BG.__setDenCache
    local v = dc and dc[sid] or nil
    if type(v) == "number" and v > 0 then return v end
    return nil
end

function BG.SetCandCached(sid, sampleIid)
    local cacheAll = BG.__setCandOk and BG.__setCandOk[sid]
    if cacheAll then return true end
    if type(C_Item) ~= "table" or type(C_Item.IsItemDataCachedByID) ~= "function" then return true end
    local cands = BG.__setCands and BG.__setCands[sid] or nil
    if not cands then
        cands = {}
        local gs = rawget(ns, "GearScoreData")
        local so = gs and rawget(gs, "setOf") or nil
        if type(so) == "table" then
            for iid, s in pairs(so) do
                if s == sid and type(iid) == "number" then cands[#cands + 1] = iid end
            end
        end
        if #cands == 0 and type(sampleIid) == "number" then cands[1] = sampleIid end
        BG.__setCands = BG.__setCands or {}
        BG.__setCands[sid] = cands
    end
    local allOk = true
    for i = 1, #cands do
        local okc, cv = pcall(C_Item.IsItemDataCachedByID, cands[i])
        if not (okc and cv) then allOk = false break end
    end
    if allOk then
        BG.__setCandOk = BG.__setCandOk or {}
        BG.__setCandOk[sid] = true
    end
    return allOk
end

function BG.ProbeSetTotalOnce(sid, sampleIid)
    local tip = BG.__setTip
    if not tip and not BG.__setTipDead and type(CreateFrame) == "function" then
        local ok, t = pcall(CreateFrame, "GameTooltip", "DFBisSetSumTip", UIParent, "GameTooltipTemplate")
        if ok and t then
            tip = t
            BG.__setTip = tip
            pcall(tip.SetAlpha, tip, 0)
            pcall(tip.SetOwner, tip, UIParent, "ANCHOR_NONE")
        else
            BG.__setTipDead = true
        end
    end
    if not tip then return nil end
    local total = nil
    pcall(function()
        if tip.ClearLines then tip:ClearLines() end
        if tip.SetOwner then tip:SetOwner(UIParent, "ANCHOR_NONE") end
        local okSet = false
        if tip.SetItemByID then
            okSet = pcall(tip.SetItemByID, tip, sampleIid)
        elseif tip.SetHyperlink then
            okSet = pcall(tip.SetHyperlink, tip, "item:" .. tostring(sampleIid))
        end
        if not okSet then return end
        pcall(tip.Show, tip)
        local n = (tip.NumLines and tip:NumLines()) or 0
        local tname = (tip.GetName and tip:GetName()) or "DFBisSetSumTip"
        for i = 1, n do
            local fs = _G[tname .. "TextLeft" .. i]
            local tx = (fs and fs.GetText and fs:GetText()) or ""
            if type(tx) == "string" and (string.find(tx, "（%d+/%d+）") or string.find(tx, "%(%d+/%d+%)")) then
                local b = tx:match("（%d+/(%d+)）") or tx:match("%(%d+/(%d+)%)")
                total = tonumber(b)
                if not BG.SetNameCached(sid) then
                    local nm = tx:match("^(.-)（") or tx:match("^(.-)%(")
                    if type(nm) == "string" and nm ~= "" then
                        BG.__setNameCache = BG.__setNameCache or {}
                        BG.__setNameCache[sid] = nm
                    end
                end
                break
            end
        end
    end)
    pcall(tip.Hide, tip)
    return total
end

function BG.SetSumWorkerTick(nowSec)
    local todo = BG.__setDenTodo
    if not todo or not next(todo) then return end
    local nowMs = (type(debugprofilestop) == "function") and debugprofilestop() or (nowSec * 1000)
    if nowMs - (BG.__setDenLastMs or 0) < 400 then return end
    BG.__setDenLastMs = nowMs
    local keys = {}
    for sid in pairs(todo) do keys[#keys + 1] = sid end
    table.sort(keys)
    if #keys == 0 then return end
    local lastK = BG.__setDenLastKey
    local oneSid, oneSample = keys[1], nil
    if lastK then
        for i = 1, #keys do
            if keys[i] > lastK then oneSid = keys[i] break end
        end
    end
    BG.__setDenLastKey = oneSid
    oneSample = todo[oneSid]
    if not oneSid then return end
    local dc = BG.__setDenCache or {}
    BG.__setDenCache = dc
    local parsed = BG.ProbeSetTotalOnce(oneSid, oneSample)
    if type(parsed) == "number" and parsed > 0 then
        if not dc[oneSid] or parsed > dc[oneSid] then dc[oneSid] = parsed end
    end
    local cnt = (BG.__setDenTries and BG.__setDenTries[oneSid] or 0) + 1
    BG.__setDenTries = BG.__setDenTries or {}
    BG.__setDenTries[oneSid] = cnt
    local prev = BG.__setDenPrev and BG.__setDenPrev[oneSid] or nil
    BG.__setDenPrev = BG.__setDenPrev or {}
    local curVal = dc[oneSid]
    local keepT = (prev and prev.val == curVal) and prev.t or nowSec
    BG.__setDenPrev[oneSid] = { val = curVal, t = keepT }
    local stable = (prev and prev.val and curVal and prev.val == curVal and (nowSec - keepT) >= 1.2) and true or false
    local allCached = BG.SetCandCached(oneSid, oneSample)
    if (stable and allCached) or cnt >= 12 then
        BG.__setDenFinal = BG.__setDenFinal or {}
        BG.__setDenFinal[oneSid] = true
        todo[oneSid] = nil
    end
    if BG.PaintSetSummary then BG.PaintSetSummary(true) end
end

function BG.EnsureSetSumWorker()
    if BG.__setSumWorker then return BG.__setSumWorker end
    if type(CreateFrame) ~= "function" then return nil end
    local f = CreateFrame("Frame", nil, UIParent)
    BG.__setSumWorker = f
    f:SetScript("OnUpdate", function(_, dt)
        if type(GetTime) ~= "function" then return end
        if BG.page and ns.PageVisible(BG.page) then
            BG.SetSumWorkerTick(GetTime())
        end
    end)
    return f
end

function BG.ProbeSetBonusesOnce(sid, sampleIid)
    local tip = BG.__setTip
    if not tip and not BG.__setTipDead and type(CreateFrame) == "function" then
        local ok, t = pcall(CreateFrame, "GameTooltip", "DFBisSetSumTip", UIParent, "GameTooltipTemplate")
        if ok and t then
            tip = t
            BG.__setTip = tip
            pcall(tip.SetAlpha, tip, 0)
            pcall(tip.SetOwner, tip, UIParent, "ANCHOR_NONE")
        else
            BG.__setTipDead = true
        end
    end
    if not tip or type(sampleIid) ~= "number" then return nil end
    local out = {}
    pcall(function()
        if tip.ClearLines then tip:ClearLines() end
        if tip.SetOwner then tip:SetOwner(UIParent, "ANCHOR_NONE") end
        local okSet = false
        if tip.SetItemByID then
            okSet = pcall(tip.SetItemByID, tip, sampleIid)
        elseif tip.SetHyperlink then
            okSet = pcall(tip.SetHyperlink, tip, "item:" .. tostring(sampleIid))
        end
        if not okSet then return end
        pcall(tip.Show, tip)
        local n = (tip.NumLines and tip:NumLines()) or 0
        local tname = (tip.GetName and tip:GetName()) or "DFBisSetSumTip"
        local inSet = false
        for i = 1, n do
            local fs = _G[tname .. "TextLeft" .. i]
            local tx = (fs and fs.GetText and fs:GetText()) or ""
            if type(tx) ~= "string" then tx = "" end
            if not inSet then
                if string.find(tx, "（%d+/%d+）") or string.find(tx, "%(%d+/%d+%)") then
                    inSet = true
                    local tt = tonumber(tx:match("（%d+/(%d+)）") or tx:match("%(%d+/(%d+)%)"))
                    if tt and tt > 0 then
                        local dc = BG.__setDenCache
                        if not dc then dc = {}; BG.__setDenCache = dc end
                        if not dc[sid] or tt > dc[sid] then dc[sid] = tt end
                    end
                end
            else
                local num, body = tx:match("^%s*%((%d+)%)%s*(.-)%s*$")
                local bn = tonumber(num)
                if bn and bn >= 2 and bn <= 9 and body ~= "" then
                    local txt = body
                    local p1 = txt:find("：", 1, true)
                    if p1 and p1 <= 12 then
                        txt = txt:sub(p1 + #"："):gsub("^%s+", "")
                    else
                        local p2 = txt:find(":", 1, true)
                        if p2 and p2 <= 12 then txt = txt:sub(p2 + 1):gsub("^%s+", "") end
                    end
                    out[#out + 1] = { n = bn, text = txt }
                elseif #out > 0 and tx:match("%S") and not tx:match("^%s%s") then
                    break
                end
            end
        end
    end)
    pcall(tip.Hide, tip)
    if #out == 0 then return nil end
    table.sort(out, function(a, b) return a.n < b.n end)
    return out
end

function BG.SetBonusesOf(sid, sampleIid)
    local bc = BG.__setBonusCache
    if not bc then bc = {}; BG.__setBonusCache = bc end
    local v = bc[sid]
    if type(v) == "table" and #v > 0 then return v end
    local got = BG.ProbeSetBonusesOnce(sid, sampleIid)
    if type(got) == "table" and #got > 0 then
        bc[sid] = got
        return got
    end
    return nil
end

function BG.ShowSetSummaryTip(owner)
    if not owner or not ns.Tip or type(ns.Tip.ShowText) ~= "function" then return end
    local sid = owner.__setId
    if not sid then return end
    local cnt = tonumber(owner.__setCnt) or 0
    local tot = tonumber(owner.__setTot) or 0
    local nm = BG.SetNameCached(sid) or format(L["套装 #%d"], sid)
    local title = (tot > 0) and format("%s（%d/%d）", nm, cnt, tot) or nm
    local bons = BG.SetBonusesOf(sid, owner.__setIid)
    local lines = {}
    if bons then
        for i = 1, #bons do
            local b = bons[i]
            local on = (tot > 0 and cnt >= b.n) or (tot == 0)
            if on then
                lines[#lines + 1] = { text = format("(%d) %s", b.n, b.text), r = 0.35, g = 0.92, b = 0.35, wrap = true }
            else
                lines[#lines + 1] = { text = format("(%d) %s", b.n, b.text), r = 0.58, g = 0.58, b = 0.58, wrap = true }
            end
        end
    else
        lines[1] = { text = L["正在读取套装效果…"], r = 0.72, g = 0.72, b = 0.72, wrap = true }
        if not BG.__setTipRetryT and type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            BG.__setTipRetryT = true
            C_Timer.After(0.6, function()
                BG.__setTipRetryT = nil
                pcall(function()
                    if owner and owner.IsShown and owner:IsShown() and owner.IsMouseOver and owner:IsMouseOver() then
                        BG.ShowSetSummaryTip(owner)
                    end
                end)
            end)
        end
    end
    BG.__setTipShownSid = sid
    pcall(ns.Tip.ShowText, owner, title, lines, { titleColor = { 0.9961, 0.8235, 0.0039 } })
end

function BG.PaintSetSummary()
    if not BG.built then return end
    local dc = BG.dollCells
    if not dc or not dc.off then return end
    local sp = SpecRec()
    local list = {}
    if sp then
        local seenId, cntBySet, sampleBySet = {}, {}, {}
        for key in pairs(dc) do
            local id = CurItem(sp, key)
            if type(id) == "number" and not seenId[id] then
                seenId[id] = true
                local sid = BG.ItemSetIdOf(id)
                if sid then
                    cntBySet[sid] = (cntBySet[sid] or 0) + 1
                    if not sampleBySet[sid] then sampleBySet[sid] = id end
                end
            end
        end
        local todo = BG.__setDenTodo
        if not todo then todo = {}; BG.__setDenTodo = todo end
        local fin = BG.__setDenFinal
        for sid, cnt in pairs(cntBySet) do
            local tot = BG.SetTotalOf(sid)
            if tot then
                local c2 = cnt > tot and tot or cnt
                local nm = BG.SetNameCached(sid) or format(L["套装 #%d"], sid)
                list[#list + 1] = { name = nm, cnt = c2, tot = tot, sid = sid, iid = sampleBySet[sid] }
            end
            if not (fin and fin[sid]) then
                todo[sid] = sampleBySet[sid]
            elseif todo[sid] then
                todo[sid] = nil
            end
        end
        for sid in pairs(todo) do
            if not cntBySet[sid] or (fin and fin[sid]) then todo[sid] = nil end
        end
        if next(todo) ~= nil then BG.EnsureSetSumWorker() end
    end
    table.sort(list, function(a, b)
        if a.cnt ~= b.cnt then return a.cnt > b.cnt end
        if a.tot ~= b.tot then return a.tot > b.tot end
        return tostring(a.name) < tostring(b.name)
    end)
    local box = BG.setSumBox
    if #list == 0 then
        BG.__setSumSig = ""
        if box then
            if box.lines then for i = 1, #box.lines do box.lines[i]:Hide() end end
            if box.rows then for i = 1, #box.rows do box.rows[i]:Hide() end end
            box:Hide()
        end
        if BG.__setTipShownSid then BG.__setTipShownSid = nil; TipOff() end
        return
    end
    local sigT = {}
    for i = 1, #list do
        sigT[i] = list[i].name .. ":" .. tostring(list[i].cnt) .. "/" .. tostring(list[i].tot)
    end
    local sig = table.concat(sigT, "|")
    local bw = dc.off:GetWidth() or 177
    if not box and type(CreateFrame) == "function" then
        box = CreateFrame("Frame", nil, dc.off:GetParent())
        BG.setSumBox = box
        box.lines = {}
        box:EnableMouse(false)
        if box.SetFrameLevel and dc.off.GetFrameLevel then
            box:SetFrameLevel((dc.off:GetFrameLevel() or 1) + 2)
        end
    end
    if not box then return end
    if BG.__setSumPosVer ~= 3 or BG.__setSumBoxW ~= bw then
        BG.__setSumPosVer = 3
        BG.__setSumBoxW = bw
        box:ClearAllPoints()
        box:SetWidth(bw)
        box:SetHeight(92)
        box:SetPoint("TOPRIGHT", dc.off, "TOPRIGHT", bw + 4, -8)
    end
    if BG.__setSumSig == sig and box:IsShown() then return end
    BG.__setSumSig = sig
    local lines = box.lines
    if not box.rows then box.rows = {} end
    local rows = box.rows
    local n = #list
    local pitch = (n <= 5) and 20 or math.max(14, math.floor(88 / n))
    for i = 1, n do
        local fs = lines[i]
        if not fs then
            fs = MakeFS(box, 14, C_GOLD, "RIGHT")
            fs:SetWordWrap(false)
            lines[i] = fs
        end
        local rb = rows[i]
        if not rb and type(CreateFrame) == "function" then
            rb = CreateFrame("Button", nil, box)
            rb:EnableMouse(true)
            if rb.SetFrameLevel and box.GetFrameLevel then rb:SetFrameLevel((box:GetFrameLevel() or 1) + 3) end
            rb.hl = rb:CreateTexture(nil, "BACKGROUND")
            if rb.hl then
                rb.hl:SetAllPoints()
                rb.hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039, 0.12))
                rb.hl:Hide()
            end
            rb:SetScript("OnEnter", function(self)
                if self.hl then self.hl:Show() end
                if BG.ShowSetSummaryTip then BG.ShowSetSummaryTip(self) end
            end)
            rb:SetScript("OnLeave", function(self)
                if self.hl then self.hl:Hide() end
                if BG.__setTipShownSid == self.__setId then BG.__setTipShownSid = nil end
                TipOff()
            end)
            rows[i] = rb
        end
        local e = list[i]
        if fs.SetJustifyH then fs:SetJustifyH("RIGHT") end
        fs:ClearAllPoints()
        fs:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, -(i - 1) * pitch)
        fs:SetWidth(bw - 4)
        fs:SetText(format("%s（%d/%d）", e.name, e.cnt, e.tot))
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039))
        if ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive() and ns.ForeverSkin.FitLabel then
            pcall(ns.ForeverSkin.FitLabel, fs, bw - 4, 14, 11)
        end
        fs:Show()
        if rb then
            rb.__setId = e.sid
            rb.__setIid = e.iid
            rb.__setCnt = e.cnt
            rb.__setTot = e.tot
            rb:ClearAllPoints()
            rb:SetPoint("TOPRIGHT", box, "TOPRIGHT", 0, -(i - 1) * pitch)
            rb:SetSize(bw - 4, pitch)
            rb:Show()
        end
    end
    for i = n + 1, #lines do lines[i]:Hide() end
    for i = n + 1, #rows do rows[i]:Hide() end
    box:Show()
end

function BG.ScheduleDollEnch()
    if BG.__dollEnchJob then return end
    if not BG.built or not BG.dollCells then return end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    local keys = {}
    for k in pairs(BG.dollCells) do keys[#keys + 1] = k end
    table.sort(keys)
    local job = { keys = keys, idx = 1, ids = {}, gen = (BG.__dollEnchGen or 0) + 1, ticks = 0 }
    BG.__dollEnchGen = job.gen
    BG.__dollEnchJob = job
    C_Timer.After(0.01, function() BG.DollEnchStep(job.gen) end)
end

function BG.DollEnchStep(gen)
    local job = BG.__dollEnchJob
    if not job or job.gen ~= gen then return end
    if not BG.built or (BG.page and not ns.PageVisible(BG.page)) then
        BG.__dollEnchJob = nil
        return
    end
    local sp = SpecRec()
    if not sp then BG.__dollEnchJob = nil; return end
    job.ticks = (job.ticks or 0) + 1
    local mk = BG.MainDisp(sp)
    local ok2 = (mk == "two-hand") and "off-hand" or OffKey(sp)
    local capLv = BG.usingPlan and BG.usingPlan.vol or nil
    local tStart = (type(debugprofilestop) == "function") and debugprofilestop() or 0
    local doneCount = 0
    while job.idx <= #job.keys do
        local key = job.keys[job.idx]
        job.idx = job.idx + 1
        local cell = BG.dollCells and BG.dollCells[key]
        if cell then
            local dkey = key
            if key == "main" then dkey = mk end
            if key == "off" then dkey = ok2 end
            local id = CurItem(sp, key)
            local empty = (not id) or (key == "off" and mk == "two-hand")
            job.ids[key] = (not empty and id) or false
            if empty then
                if cell.__dcEnch ~= "" then cell.ench:SetText(""); cell.__dcEnch = "" end
                if BG.__dollEnchQ then BG.__dollEnchQ[key] = "" end
            else
                local tx = EnchText(sp, CurEnch(sp, dkey, capLv))
                local noEnchLabel = (tx == "" and BG.usingPlan and BG.usingPlan.guide and key ~= "shirt" and key ~= "tabard")
                if noEnchLabel then tx = L["无附魔"] end
                BG.__dollEnchQ = BG.__dollEnchQ or {}
                BG.__dollEnchQ[key] = tx
                if cell.__dcEnch ~= tx then cell.ench:SetText(tx); cell.__dcEnch = tx end
                if noEnchLabel then
                    if cell.__dcEcol ~= "dim" then
                        cell.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
                        cell.__dcEcol = "dim"
                    end
                elseif tx ~= "" then
                    if cell.__dcEcol ~= "green" then
                        cell.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
                        cell.__dcEcol = "green"
                    end
                end
            end
            if ns.ForeverSkin and ns.ForeverSkin.IsActive() then BG.FitSlot(cell, true) end
        end
        doneCount = doneCount + 1
        if doneCount >= 3 and type(debugprofilestop) == "function" and (debugprofilestop() - tStart) > 2.5 then
            break
        end
    end
    if job.idx <= #job.keys and (job.ticks or 0) < 40 then
        if type(C_Timer) == "table" and C_Timer.After then
            C_Timer.After(0.02, function() BG.DollEnchStep(gen) end)
        end
        return
    end
    BG.__dollEnchJob = nil
    local spNow = SpecRec()
    local stillSame = (spNow ~= nil)
    if stillSame and spNow then
        local mk2 = BG.MainDisp(spNow)
        for key, wantId in pairs(job.ids) do
            local cid = CurItem(spNow, key)
            local emp = (not cid) or (key == "off" and mk2 == "two-hand")
            local nowId = (not emp and cid) or false
            if nowId ~= wantId then stillSame = false break end
        end
    end
    if stillSame then
        BG.__dollEnchReady = true
    else
        BG.__dollEnchReady = nil
        if type(C_Timer) == "table" and C_Timer.After then
            C_Timer.After(0.05, function() if BG.__firstLoadProg or BG.__noScan then BG.ScheduleDollEnch() end end)
        end
    end
    if BG.__firstLoadProg and BG.UpdateProgress then BG.UpdateProgress(true) end
end

local function PaintDoll()
    local __hadDollMiss = false
    ns.__yslice()
    local sp = SpecRec()
    if not sp then return end
    local mk = BG.MainDisp(sp)
    local ok2 = (mk == "two-hand") and "off-hand" or OffKey(sp)
    local __dc = 0
    for key, cell in pairs(BG.dollCells) do
        __dc = __dc + 1
        if __dc % 4 == 1 then ns.__yslice() end
        local dkey = key
        if key == "main" then dkey = mk end
        if key == "off" then dkey = ok2 end
        cell.__dkey = dkey
        local id, q, ench = CurItem(sp, key)
        local empty = not id
        if key == "off" and mk == "two-hand" then empty = true end
        local qv = (not empty) and ItemQuality(sp, id, q) or nil
        local qkey = qv or -1
        if empty then
            local it = SLOT_EMPTY[key] or "Interface\\PaperDoll\\UI-PaperDoll-Slot-Chest"
            if cell.__dcIc ~= it then cell.icon:SetTexture(it); cell.__dcIc = it end
            if cell.__dcCrop ~= "empty" then
                cell.icon:SetTexCoord(SLOT_EMPTY_CROP, 1 - SLOT_EMPTY_CROP, SLOT_EMPTY_CROP, 1 - SLOT_EMPTY_CROP)
                cell.__dcCrop = "empty"
            end
            if cell.__dcRing ~= -1 then
                if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(cell.icon, nil) end
                cell.__dcRing = -1
            end
            local nt = (key == "off" and mk == "two-hand") and L["被双手武器占用"] or cell.slotLabel
            if cell.__dcNm ~= nt then cell.name:SetText(nt); cell.__dcNm = nt end
            if cell.__dcCol ~= -1 then
                cell.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
                cell.__dcCol = -1
            end
        else
            local it = ItemIcon(id)
            if cell.__dcIc ~= it then cell.icon:SetTexture(it); cell.__dcIc = it end
            if cell.__dcCrop ~= "item" then
                cell.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                cell.__dcCrop = "item"
            end
            if cell.__dcRing ~= qkey then
                if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(cell.icon, { ns.hui.QColor(qv) }) end
                cell.__dcRing = qkey
            end
            local nm, named = DG.ItemName(id)
            local nt = nm
            if not named then
                __hadDollMiss = true
                if cell.__dcRealNmId == id and cell.__dcRealNm then
                    nt = cell.__dcRealNm
                else
                    nt = cell.slotLabel or ""
                end
                BG.needNames = true
                if DG.RequestItem then DG.RequestItem(id) end
            elseif nm == L["暂时没有客户端数据"] then
                __hadDollMiss = true
                nt = (cell.__dcRealNmId == id and cell.__dcRealNm) or cell.slotLabel or ""
            else
                cell.__dcRealNm = nm
                cell.__dcRealNmId = id
            end
            if cell.__dcNm ~= nt then cell.name:SetText(nt); cell.__dcNm = nt end
            if cell.__dcCol ~= qkey then
                cell.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(QColor(qv))))
                cell.__dcCol = qkey
            end
        end
        local capLv = nil
        if BG.usingPlan then capLv = BG.usingPlan.vol end
        if empty then
            if cell.__dcEnch ~= "" then cell.ench:SetText(""); cell.__dcEnch = "" end
        elseif BG.__noScan then
            local cc = BG.__dollEnchQ and BG.__dollEnchQ[key]
            local et = cc or ""
            if cell.__dcEnch ~= et then cell.ench:SetText(et); cell.__dcEnch = et end
        else
            local tx = EnchText(sp, CurEnch(sp, dkey, capLv))
            local noEnchLabel = (tx == "" and BG.usingPlan and BG.usingPlan.guide and key ~= "shirt" and key ~= "tabard")
            if noEnchLabel then tx = L["无附魔"] end
            BG.__dollEnchQ = BG.__dollEnchQ or {}
            BG.__dollEnchQ[key] = tx
            if cell.__dcEnch ~= tx then cell.ench:SetText(tx); cell.__dcEnch = tx end
            if noEnchLabel then
                if cell.__dcEcol ~= "dim" then
                    cell.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
                    cell.__dcEcol = "dim"
                end
            elseif tx ~= "" then
                if cell.__dcEcol ~= "green" then
                    cell.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
                    cell.__dcEcol = "green"
                end
            end
        end
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() then BG.FitSlot(cell, true) end
        local sel = BG.sel ~= nil and BG.sel == key
        cell.__sel = sel
        if cell.__huiCard then
            ns.hui.HuiCardState(cell, (sel or cell:IsMouseOver()) and "hover" or "norm")
        end
        local dotOn = (not empty and BG.cur[dkey] ~= nil) and true or false
        if cell.__dcDot ~= dotOn then cell.dot:SetShown(dotOn); cell.__dcDot = dotOn end
        if cell.detBt then
            local dv = (not empty) and (cell.IsMouseOver and cell:IsMouseOver()) and true or false
            if cell.__dcDet ~= dv then cell.detBt:SetShown(dv); cell.__dcDet = dv end
        end
    end
    if BG.oneHandTg then
        local show = BG.OneOnlyShown()
        if BG.__oh1 ~= show then
            BG.oneHandTg:SetShown(show)
            if BG.oneHandLbl then BG.oneHandLbl:SetShown(show) end
            BG.__oh1 = show
        end
        BG.oneHandTg:SetChecked(BG.fOneHand and true or false)
    end
    if BG.oneOnlyTg then
        local show = BG.OneOnlyShown() and BG.fOneHand == true
        if BG.__oh2 ~= show then
            BG.oneOnlyTg:SetShown(show)
            if BG.oneOnlyLbl then BG.oneOnlyLbl:SetShown(show) end
            BG.__oh2 = show
        end
        BG.oneOnlyTg:SetChecked(BG.fOneOnly and true or false)
    end
    BG.__dollNameMiss = __hadDollMiss and true or nil
    if BG.__noScan then
        if not BG.__dollEnchReady then BG.ScheduleDollEnch() end
    else
        BG.__dollEnchGen = (BG.__dollEnchGen or 0) + 1
        BG.__dollEnchJob = nil
        BG.__dollEnchReady = true
    end
    if BG.PaintSetSummary then BG.PaintSetSummary() end
end

function BG.RatingBonus(crIdx, val, fallbackPer)
    local v = tonumber(val) or 0
    if v == 0 then return 0 end
    if type(crIdx) == "number" and type(GetCombatRatingBonusForCombatRatingValue) == "function" then
        local ok, r = pcall(GetCombatRatingBonusForCombatRatingValue, crIdx, v)
        if ok and type(r) == "number" then return r end
    end
    return fallbackPer and v / fallbackPer or 0
end

function BG.StatsCatalog()
    if BG.__statCatalog then return BG.__statCatalog end
    local CR = function(n) return rawget(_G, n) end
    local C_RED = { 1, 0.38, 0.38 }
    local C_GRN = { 0.36, 0.95, 0.4 }
    local C_WHT = { 0.96, 0.96, 0.96 }
    local C_BLU = { 0.24, 0.65, 1 }
    local C_SPI = { 0.4, 1, 0.8 }
    local C_HEL = { 0.53, 0.93, 0.6 }
    local C_SPL = { 0.77, 0.6, 1 }
    local C_HIT = { 0.45, 0.88, 0.92 }
    local C_CRT = { 1, 0.62, 0.05 }
    local C_HAS = { 1, 0.92, 0.25 }
    local C_EXP = { 1, 0.8, 0.5 }
    local C_ARM = { 0.82, 0.68, 0.48 }
    local C_DEF = { 0.92, 0.84, 0.68 }
    local C_DOD = { 0.42, 0.8, 1 }
    local C_PAR = { 1, 0.5, 0.5 }
    local C_BLK = { 0.74, 0.6, 0.9 }
    local C_REG = { 0.42, 0.74, 1 }
    local C_NEU = { 0.9, 0.89, 0.87 }
    local groups = {
        { id = 1, title = L["基础属性"] },
        { id = 2, title = L["物理攻击"] },
        { id = 3, title = L["法术与治疗"] },
        { id = 4, title = L["防御属性"] },
        { id = 5, title = L["元素伤害与抗性"] },
    }
    local defs = {
        { id = "sta",      label = L["耐力"],     grp = 1, keys = { "ITEM_MOD_STAMINA_SHORT" }, col = C_WHT, mMax = 400 },
        { id = "str",      label = L["力量"],     grp = 1, keys = { "ITEM_MOD_STRENGTH_SHORT" }, col = C_RED, mMax = 400 },
        { id = "agi",      label = L["敏捷"],     grp = 1, keys = { "ITEM_MOD_AGILITY_SHORT" }, col = C_GRN, mMax = 400 },
        { id = "int",      label = L["智力"],     grp = 1, keys = { "ITEM_MOD_INTELLECT_SHORT" }, col = C_BLU, mMax = 400 },
        { id = "spi",      label = L["精神"],     grp = 1, keys = { "ITEM_MOD_SPIRIT_SHORT" }, col = C_SPI, mMax = 400 },
        { id = "health",   label = L["生命值"],   grp = 1, keys = { "ITEM_MOD_HEALTH_SHORT", "ITEM_MOD_HEALTH" }, col = C_WHT, mMax = 5000 },
        { id = "mana",     label = L["法力值"],   grp = 1, keys = { "ITEM_MOD_MANA_SHORT", "ITEM_MOD_MANA" }, col = C_BLU, mMax = 4000 },

        { id = "dps",      label = L["每秒伤害"], grp = 2, keys = { "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" }, fmt = "dec1", col = C_NEU, mMax = 60 },
        { id = "ap",       label = L["攻击强度"], grp = 2, keys = { "ITEM_MOD_ATTACK_POWER_SHORT" }, col = C_RED, mMax = 1000 },
        { id = "rap",      label = L["远程攻强"], grp = 2, keys = { "ITEM_MOD_RANGED_ATTACK_POWER_SHORT" }, col = C_RED, mMax = 1200 },
        { id = "feral",    label = L["野性攻强"], grp = 2, keys = { "ITEM_MOD_FERAL_ATTACK_POWER_SHORT" }, col = C_RED, mMax = 1000 },
        { id = "crit",     label = L["暴击"],     grp = 2, keys = { "ITEM_MOD_CRIT_RATING_SHORT" }, crM = CR("CR_CRIT_MELEE"), crS = CR("CR_CRIT_SPELL"), fmt = "pct", col = C_CRT, mMax = 30 },
        { id = "hit",      label = L["命中"],     grp = 2, keys = { "ITEM_MOD_HIT_RATING_SHORT" }, crM = CR("CR_HIT_MELEE"), crS = CR("CR_HIT_SPELL"), fmt = "pct", col = C_HIT },
        { id = "haste",    label = L["急速"],     grp = 2, keys = { "ITEM_MOD_HASTE_RATING_SHORT" }, crM = CR("CR_HASTE_MELEE"), crS = CR("CR_HASTE_SPELL"), fmt = "pct", col = C_HAS, mMax = 20 },
        { id = "exp",      label = L["精准等级"], grp = 2, keys = { "ITEM_MOD_EXPERTISE_RATING_SHORT" }, crM = CR("CR_EXPERTISE"), fmt = "num", col = C_EXP, mMax = 120 },
        { id = "arp",      label = L["护甲穿透"], grp = 2, keys = { "ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT", "ITEM_MOD_ARMOR_PENETRATION_SHORT" }, col = C_NEU, mMax = 200 },

        { id = "sp",       label = L["法术强度"], grp = 3, keys = { "ITEM_MOD_SPELL_POWER_SHORT" }, col = C_SPL, mMax = 600 },
        { id = "sd",       label = L["法术伤害"], grp = 3, keys = { "ITEM_MOD_SPELL_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 600 },
        { id = "heal",     label = L["治疗效果"], grp = 3, keys = { "ITEM_MOD_SPELL_HEALING_DONE_SHORT" }, col = C_HEL, mMax = 700 },
        { id = "mp5",      label = L["法力回复"], grp = 3, keys = { "ITEM_MOD_MANA_REGENERATION_SHORT" }, col = C_REG, mMax = 150 },
        { id = "spen",     label = L["法术穿透"], grp = 3, keys = { "ITEM_MOD_SPELL_PENETRATION_SHORT" }, col = C_NEU, mMax = 150 },

        { id = "armor",    label = L["护甲"],     grp = 4, keys = { "RESISTANCE0_NAME", "ITEM_MOD_ARMOR_SHORT" }, addKeys = { "ITEM_MOD_EXTRA_ARMOR_SHORT" }, col = C_ARM, mMax = 6000 },
        { id = "def",      label = L["防御"],     grp = 4, keys = { "ITEM_MOD_DEFENSE_SKILL_RATING_SHORT" }, col = C_DEF, mMax = 440 },
        { id = "dodge",    label = L["躲闪"],     grp = 4, keys = { "ITEM_MOD_DODGE_RATING_SHORT" }, crM = CR("CR_DODGE"), fmt = "pct", col = C_DOD, mMax = 30 },
        { id = "parry",    label = L["招架"],     grp = 4, keys = { "ITEM_MOD_PARRY_RATING_SHORT" }, crM = CR("CR_PARRY"), fmt = "pct", col = C_PAR, mMax = 30 },
        { id = "block",    label = L["格挡"],     grp = 4, keys = { "ITEM_MOD_BLOCK_RATING_SHORT" }, crM = CR("CR_BLOCK"), fmt = "pct", col = C_BLK, mMax = 30 },
        { id = "blockVal", label = L["格挡值"],   grp = 4, keys = { "ITEM_MOD_BLOCK_VALUE_SHORT" }, col = C_BLK, mMax = 200 },
        { id = "hregen",   label = L["生命回复"], grp = 4, keys = { "ITEM_MOD_HEALTH_REGEN_SHORT", "ITEM_MOD_HEALTH_REGENERATION_SHORT" }, col = C_HEL, mMax = 100 },

        { id = "arcDmg",   label = L["奥术伤害"], grp = 5, keys = { "ITEM_MOD_ARCANE_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "firDmg",   label = L["火焰伤害"], grp = 5, keys = { "ITEM_MOD_FIRE_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "froDmg",   label = L["冰霜伤害"], grp = 5, keys = { "ITEM_MOD_FROST_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "natDmg",   label = L["自然伤害"], grp = 5, keys = { "ITEM_MOD_NATURE_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "shaDmg",   label = L["暗影伤害"], grp = 5, keys = { "ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "holDmg",   label = L["神圣伤害"], grp = 5, keys = { "ITEM_MOD_HOLY_DAMAGE_DONE_SHORT" }, col = C_SPL, mMax = 400 },
        { id = "arcRes",   label = L["奥术抗性"], grp = 5, keys = { "ITEM_MOD_ARCANE_RESISTANCE_SHORT", "RESISTANCE6_NAME" }, col = C_SPL, mMax = 100 },
        { id = "firRes",   label = L["火焰抗性"], grp = 5, keys = { "ITEM_MOD_FIRE_RESISTANCE_SHORT", "RESISTANCE2_NAME" }, col = { 1, 0.62, 0.3 }, mMax = 100 },
        { id = "froRes",   label = L["冰霜抗性"], grp = 5, keys = { "ITEM_MOD_FROST_RESISTANCE_SHORT", "RESISTANCE4_NAME" }, col = C_DOD, mMax = 100 },
        { id = "natRes",   label = L["自然抗性"], grp = 5, keys = { "ITEM_MOD_NATURE_RESISTANCE_SHORT", "RESISTANCE3_NAME" }, col = C_GRN, mMax = 100 },
        { id = "shaRes",   label = L["暗影抗性"], grp = 5, keys = { "ITEM_MOD_SHADOW_RESISTANCE_SHORT", "RESISTANCE5_NAME" }, col = { 0.74, 0.63, 1 }, mMax = 100 },
        { id = "holRes",   label = L["神圣抗性"], grp = 5, keys = { "ITEM_MOD_HOLY_RESISTANCE_SHORT", "RESISTANCE1_NAME" }, col = C_CRT, mMax = 100 },
    }
    local byId, byGrp = {}, {}
    for i, d in ipairs(defs) do
        d.ord = i
        byId[d.id] = d
        byGrp[d.grp] = byGrp[d.grp] or {}
        byGrp[d.grp][#byGrp[d.grp] + 1] = d
    end
    BG.__statCatalog = { groups = groups, defs = defs, byId = byId, byGrp = byGrp }
    return BG.__statCatalog
end

function BG.StatGroupForTab(tabKey)
    if tabKey == "phys" then return 2 elseif tabKey == "spell" then return 3 elseif tabKey == "def" then return 4 end
    return nil
end

function BG.StatMeterFrac(d, v)
    if d.id == "hit" then
        local h = BG.HitPlanData(v)
        local info = h.byKind and h.byKind[h.kinds and h.kinds[1]] or nil
        if info and info.cap and info.cap > 0 then
            return math.max(0, math.min(1, info.tot / info.cap)), info.met
        end
        return math.max(0, math.min(1, v / 80)), false
    end
    if not d.mMax or d.mMax <= 0 then return 0, nil end
    local ratioVal = v
    if d.id == "def" then
        local dp = BG.DefensePlanData and BG.DefensePlanData(v)
        if dp then ratioVal = dp.tot end
    elseif d.fmt == "pct" then
        local role = BG.StatRole()
        local crIdx = ((role == "spell" or role == "heal") and d.crS) and d.crS or d.crM
        local per = (d.id == "crit") and 14 or ((d.id == "dodge") and 12 or ((d.id == "parry") and 15 or ((d.id == "block") and 5 or 10)))
        ratioVal = BG.RatingBonus(crIdx, v, per)
    end
    return math.max(0, math.min(1, ratioVal / d.mMax)), nil
end

function BG.StatRole()
    if BG.cls == "hunter" then return "ranged" end
    for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
        if sr.key == BG.tspec then return sr.role or "phys" end
    end
    return BG.spec == "tank" and "tank" or "phys"
end

function BG.StatCoreProfile()
    if not BG.__coreProfiles then
        local tankPool = { "def", "armor", "sta", "dodge", "parry", "block", "blockVal", "hit", "str", "exp" }
        local tankRes = { "def", "armor", "sta", "dodge", "parry", "block", "hit" }
        local healPool = { "int", "sp", "heal", "spi", "mp5", "crit", "haste", "sta", "spen" }
        BG.__coreProfiles = {
            specs = {
                ["paladin:prot"] = { pool = tankPool, res = tankRes },
                ["warrior:prot"] = { pool = tankPool, res = tankRes },
                ["druid:bear"] = {
                    pool = { "sta", "armor", "agi", "dodge", "str", "def", "hit", "exp", "ap", "crit" },
                    res = { "sta", "armor", "agi", "dodge", "hit" },
                },
            },
            roles = {
                tank = {
                    pool = { "sta", "armor", "def", "dodge", "parry", "hit", "exp", "str", "block", "crit" },
                    res = { "sta", "armor", "def", "hit" },
                },
                heal = { pool = healPool, res = {} },
                spell = { pool = { "int", "sp", "sd", "hit", "crit", "haste", "spi", "spen", "sta", "mp5" }, res = { "hit" } },
                ranged = { pool = { "agi", "ap", "rap", "hit", "crit", "haste", "sta", "int", "dps" }, res = { "hit" } },
                phys = { pool = { "str", "agi", "ap", "hit", "crit", "haste", "exp", "arp", "sta", "dps" }, res = { "hit" } },
            },
        }
    end
    local key = (BG.cls or "") .. ":" .. tostring(BG.tspec or "")
    local cp = (BG.__coreProfiles.specs[key]) or (BG.__coreProfiles.roles[BG.StatRole()]) or BG.__coreProfiles.roles.phys
    return cp.pool, cp.res
end

function BG.StatPriority()
    local pool = BG.StatCoreProfile()
    return pool
end

function BG.ComputeGearStats()
    SumStats()
    local list = BG.__gearItemStats or {}
    local cat = BG.StatsCatalog()
    local cache = BG.__statValCache
    if cache and cache.n == #list and cache.cat == cat then
        local sameList = true
        for i = 1, #list do if cache.list[i] ~= list[i] then sameList = false break end end
        if sameList then return cache.vals end
    end
    local vals = {}
    for _, d in ipairs(cat.defs) do
        local v = 0
        for i = 1, #list do
            local s = list[i]
            local base = nil
            for _, k in ipairs(d.keys) do
                local kv = s[k]
                if type(kv) == "number" and kv ~= 0 then base = kv break end
            end
            if base then v = v + base end
            if d.addKeys then
                for _, k in ipairs(d.addKeys) do
                    local kv = s[k]
                    if type(kv) == "number" then v = v + kv end
                end
            end
        end
        vals[d.id] = v
    end
    BG.__statValCache = { n = #list, list = list, cat = cat, vals = vals }
    return vals
end

function BG.WornStatVals()
    local cat = BG.StatsCatalog()
    local ids = {}
    local links = {}
    local fnInv = GetInventoryItemLink
    for s = 1, 19 do
        local lnk = nil
        if type(fnInv) == "function" then
            local ok, v = pcall(fnInv, "player", s)
            if ok and type(v) == "string" then lnk = v end
        end
        if lnk then
            links[#links + 1] = lnk
            ids[#ids + 1] = lnk
        else
            ids[#ids + 1] = 0
        end
    end
    local sig = table.concat(ids, "|")
    BG.__wornSigNow = sig
    local c = BG.__wornStatCache
    if c and c.sig == sig then return c.vals, c.unitVals end
    local fn = GetItemStats or (C_Item and C_Item.GetItemStats)
    local list = {}
    for i = 1, #links do
        if type(fn) == "function" then
            local ok, st = pcall(fn, links[i])
            if ok and type(st) == "table" then
                local clean = {}
                for k, v in pairs(st) do
                    local sv = BG.SafePublicNum(v)
                    if sv then clean[k] = sv end
                end
                list[#list + 1] = clean
            end
        end
    end
    local vals = {}
    for _, d in ipairs(cat.defs) do
        local v = 0
        for i = 1, #list do
            local st = list[i]
            local base = nil
            for _, k in ipairs(d.keys) do
                local kv = st[k]
                if type(kv) == "number" and kv ~= 0 then base = kv break end
            end
            if base then v = v + base end
            if d.addKeys then
                for _, k in ipairs(d.addKeys) do
                    local kv = st[k]
                    if type(kv) == "number" then v = v + kv end
                end
            end
        end
        vals[d.id] = v
    end
    BG.__wornStatCache = { sig = sig, vals = vals }
    return vals
end

function BG.UnitStatSafe(idx)
    if type(UnitStat) ~= "function" then return nil end
    local ok, v = pcall(UnitStat, "player", idx)
    if not ok then return nil end
    return BG.SafePublicNum(v)
end

function BG.TrimPctNum(x)
    local s = string.format("%.1f", x or 0)
    return (s:gsub("%.0$", ""))
end

function BG.HitPlanData(planV)
    local key = (BG.cls or "") .. ":" .. tostring(BG.tspec or "")
    local spec = (BG.SPEC_CAPS and BG.SPEC_CAPS[key]) or nil
    local kinds = (spec and type(spec.hit) == "table" and #spec.hit > 0) and spec.hit or { "melee" }
    local thAll = (BG.SD and BG.SD.talentHit) and BG.SD.talentHit[key] or nil
    local rh = (BG.RaceHit and BG.RaceHit()) or nil
    local CR = function(n) return rawget(_G, n) end
    local kindCR = {
        melee = CR("CR_HIT_MELEE"),
        white = CR("CR_HIT_MELEE"),
        ranged = CR("CR_HIT_RANGED"),
        spell = CR("CR_HIT_SPELL"),
    }
    local caps = BG.HIT_CAPS or { melee = 8, ranged = 8, spell = 17, white = 27 }
    local byKind = {}
    local allMet = true
    for i = 1, #kinds do
        local k = kinds[i]
        local basePct = ((type(thAll) == "table" and tonumber(thAll[k])) or 0)
            + (type(rh) == "table" and ((k == "spell") and (tonumber(rh.s) or 0) or (tonumber(rh.m) or 0)) or 0)
        local per = (k == "spell") and 10 or 10
        local gearPct = BG.RatingBonus(kindCR[k], planV, per)
        local totPct = basePct + gearPct
        local cap = tonumber(caps[k]) or 8
        local met = (totPct >= cap - 0.05)
        if not met then allMet = false end
        byKind[k] = { base = basePct, gear = gearPct, tot = totPct, cap = cap, met = met }
    end
    local mainK = kinds[1]
    local mainInfo = byKind[mainK] or byKind.melee
    local mainGearPct = mainInfo and mainInfo.gear or 0
    if mainGearPct == 0 and planV > 0 then mainGearPct = BG.RatingBonus(CR("CR_HIT_SPELL"), planV, 10) end
    local gearShown = mainInfo and mainInfo.gear or 0
    local mainTxt = mainInfo and format("%.1f%%", mainInfo.tot) or format("%.1f%%", gearShown)
    local subC = mainInfo and format("(%s+%s)", BG.TrimPctNum(mainInfo.base), BG.TrimPctNum(gearShown)) or ""
    local subF = mainInfo and format("(%.1f%%+%.1f%%)", mainInfo.base, gearShown) or ""
    return {
        mainTxt = mainTxt, subC = subC, subF = subF,
        colorKind = allMet and "good" or "warn", byKind = byKind, kinds = kinds, allMet = allMet,
        planV = planV,
    }
end

local STAT_UNIT_IDX = { str = 1, agi = 2, sta = 3, int = 4, spi = 5 }

function BG.SafePublicNum(v)
    if type(v) ~= "number" then return nil end
    if type(issecretvalue) == "function" then
        local ok, sec = pcall(issecretvalue, v)
        if not ok or sec ~= false then return nil end
    end
    return v
end

function BG.ReadNativeSafe(fn, argCount, retIdx)
    if type(fn) ~= "function" then return nil end
    local ok, a, b
    if argCount == 0 then
        ok, a = pcall(fn)
    else
        ok, a, b = pcall(fn, "player")
    end
    if not ok then return nil end
    local v = a
    if retIdx == 2 then v = b end
    return BG.SafePublicNum(v)
end

function BG.NativeDefBreakdown()
    local lvRaw = (type(UnitLevel) == "function") and select(2, pcall(UnitLevel, "player")) or nil
    local lv = math.floor(BG.SafePublicNum(lvRaw) or 0)
    local key = tostring(lv) .. "|" .. tostring(BG.__wornSigNow or "") .. "|" .. tostring(BG.cls) .. ":" .. tostring(BG.tspec)
    local cache = BG.__nativeDefCache
    if cache and cache.key == key then return cache.vals end
    local vals = {}
    local worn = BG.WornStatVals()
    local CR = function(n) return rawget(_G, n) end

    local uds = rawget(_G, "UnitDefenseSkill")
    local dBase = BG.ReadNativeSafe(uds, 1, 1)
    local dMod = BG.ReadNativeSafe(uds, 1, 2)
    if dBase and dMod then
        vals.defBase = math.max(0, dBase)
        vals.defTot = math.max(0, dBase + dMod)
    elseif dBase then
        vals.defBase = math.max(0, dBase)
    elseif lv > 0 then
        vals.defBase = lv * 5
    end

    local armorEff = BG.ReadNativeSafe(rawget(_G, "UnitArmor"), 1, 2)
    if armorEff then
        vals.armorBase = math.max(0, armorEff - (worn.armor or 0))
        vals.armorTot = armorEff
    end

    local avDefs = {
        { id = "dodge", fn = rawget(_G, "GetDodgeChance"), cr = CR("CR_DODGE") or 3, per = 12 },
        { id = "parry", fn = rawget(_G, "GetParryChance"), cr = CR("CR_PARRY") or 4, per = 15 },
        { id = "block", fn = rawget(_G, "GetBlockChance"), cr = CR("CR_BLOCK") or 5, per = 5 },
    }
    for i = 1, #avDefs do
        local a = avDefs[i]
        local num = BG.ReadNativeSafe(a.fn, 0, 1)
        if num then
            local gearPct = BG.RatingBonus(a.cr, worn[a.id] or 0, a.per)
            vals[a.id .. "Base"] = math.max(0, num - gearPct)
            vals[a.id .. "Tot"] = num
        end
    end
    BG.__nativeDefCache = { key = key, vals = vals }
    return vals
end

function BG.DefensePlanData(planV)
    local CR = function(n) return rawget(_G, n) end
    local gear = BG.RatingBonus(CR("CR_DEFENSE_SKILL") or 2, planV, 1)
    local bd = BG.NativeDefBreakdown()
    local base = (bd and bd.defBase) or 0
    local baseI = math.max(0, math.floor(base + 0.5))
    local gearI = math.max(0, math.floor(gear + 0.5))
    local tot = baseI + gearI
    local sub = (gearI > 0) and format("(%d+%d)", baseI, gearI) or ""
    local curTot = (bd and bd.defTot) and math.floor(bd.defTot + 0.5) or baseI
    return { tot = tot, base = baseI, gear = gearI, curTot = curTot, sub = sub, diff = tot - curTot }
end

function BG.ArmorPlanData(planV)
    local bd = BG.NativeDefBreakdown()
    local base = (bd and bd.armorBase) or nil
    if not base then return nil end
    local baseI = math.floor(base + 0.5)
    local gearI = math.max(0, math.floor(planV + 0.5))
    local tot = baseI + gearI
    local curTot = math.floor((bd.armorTot or baseI) + 0.5)
    return { tot = tot, base = baseI, gear = gearI, curTot = curTot, diff = tot - curTot }
end

function BG.AvoidancePlanData(id, planV)
    local CR = function(n) return rawget(_G, n) end
    local bd = BG.NativeDefBreakdown()
    local bdBase = bd and bd[id .. "Base"] or nil
    if not bdBase then return nil end
    local cr, per
    if id == "dodge" then cr, per = CR("CR_DODGE") or 3, 12
    elseif id == "parry" then cr, per = CR("CR_PARRY") or 4, 15
    else cr, per = CR("CR_BLOCK") or 5, 5 end
    local gearPct = BG.RatingBonus(cr, planV, per)
    local totPct = bdBase + gearPct
    local curTot = (bd[id .. "Tot"]) or bdBase
    return {
        mTxt = format("%.1f%%", totPct),
        totPct = totPct, basePct = bdBase, gearPct = gearPct, curTot = curTot,
        diff = totPct - curTot, rawPlan = planV,
    }
end

function BG.StatResidentOk(id, resSet)
    if not (resSet and resSet[id]) then return false end
    if id == "dodge" or id == "parry" or id == "block" then
        local bd = BG.NativeDefBreakdown()
        if not bd then return false end
        return (bd[id .. "Base"] or 0) > 0.05
    end
    return true
end

function BG.StatRowParts(d, planV)
    if d.id == "hit" then
        local h = BG.HitPlanData(planV)
        return h.mainTxt, h.subC, h.subF, h.colorKind
    end
    if d.id == "def" then
        local dp = BG.DefensePlanData(planV)
        return tostring(dp.tot), dp.sub, dp.sub, nil
    end
    if d.id == "armor" then
        local ap = BG.ArmorPlanData(planV)
        if ap then return tostring(ap.tot), "", "", nil end
    end
    if d.id == "dodge" or d.id == "parry" or d.id == "block" then
        local ap = BG.AvoidancePlanData(d.id, planV)
        if ap then return ap.mTxt, "", "", nil end
    end
    local uIdx = STAT_UNIT_IDX[d.id]
    if uIdx then
        local unitTot = BG.UnitStatSafe(uIdx)
        if unitTot then
            local wornVals = BG.WornStatVals()
            local wornV = wornVals[d.id] or 0
            local baseP = math.max(0, math.floor(unitTot - wornV + 0.5))
            local planP = math.max(0, math.floor(planV + 0.5))
            local totP = baseP + planP
            local sub = (planP > 0) and format("(%d+%d)", baseP, planP) or ""
            return tostring(totP), sub, sub, nil
        end
    end
    return BG.StatDisplayText(d, planV, BG.StatRole()), "", "", nil
end

function BG.StatDisplayText(d, v, role)
    if d.fmt == "pct" then
        local crIdx = ((role == "spell" or role == "heal") and d.crS) and d.crS or d.crM
        local per = (d.id == "crit") and 14 or ((d.id == "dodge") and 12 or ((d.id == "parry") and 15 or ((d.id == "block") and 5 or 10)))
        local pct = BG.RatingBonus(crIdx, v, per)
        return format("%.1f%%", pct)
    elseif d.fmt == "dec1" then
        return format("%.1f", v)
    end
    return tostring(math.floor(v + 0.5))
end

function BG.ShowGearStatTip(owner)
    if not owner or not ns.Tip or type(ns.Tip.ShowText) ~= "function" then return end
    local d = owner.__statDef
    if not d then return end
    local v = owner.__statRaw or 0
    local role = BG.StatRole()
    local valTxt = owner.val and owner.val:GetText() or ""
    local lines = {}
    local function addLine(txt, r, g, b)
        lines[#lines + 1] = { text = txt, r = r, g = g, b = b, wrap = true }
    end
    local goldR, goldG, goldB = 0.9961, 0.8235, 0.0039

    if d.id == "hit" then
        local h = BG.HitPlanData(v)
        if h.allMet then
            addLine(L["命中结论：穿上此方案已达标"], 0.35, 0.92, 0.35)
        else
            addLine(L["命中结论：穿上此方案未达标（琥珀色提示）"], 1, 0.64, 0.22)
        end
        local kName = { melee = L["近战"], white = L["双持白字"], spell = L["法术"], ranged = L["远程"] }
        for i = 1, #h.kinds do
            local k = h.kinds[i]
            local info = h.byKind[k]
            if info then
                local nm = kName[k] or k
                local status = info.met and L["已达标"] or format(L["还差 %.1f%%"], math.max(0, info.cap - info.tot))
                local colR, colG, colB = info.met and 0.35 or 1, info.met and 0.92 or 0.64, info.met and 0.35 or 0.22
                addLine(format("%s：基础%.1f%% + 装备%.1f%% = %.1f%%（上限 %d%%，%s）", nm, info.base, info.gear, info.tot, info.cap, status), colR, colG, colB)
            end
        end
        local crM, crS = rawget(_G, "CR_HIT_MELEE"), rawget(_G, "CR_HIT_SPELL")
        local curGearHitM = (BG.RatingBonus(crM, (BG.WornStatVals()["hit"] or 0), 10))
        local curGearHitS = (BG.RatingBonus(crS, (BG.WornStatVals()["hit"] or 0), 10))
        addLine(format("%s：当前身上装备命中等级 %d（+%.1f%% / 法术 +%.1f%%）→ 方案等级 %d", L["命中对比"], math.floor((BG.WornStatVals()["hit"] or 0) + 0.5), curGearHitM, curGearHitS, math.floor(v + 0.5)), 0.85, 0.85, 0.85)
    elseif d.id == "def" then
        local dp = BG.DefensePlanData(v)
        if dp.tot >= 440 then
            addLine(L["防御免暴参考：已达到 440 点，团队首领无法对你暴击"], 0.35, 0.92, 0.35)
        else
            addLine(format("%s：%d / 440（%s %d）", L["防御免暴参考"], dp.tot, L["距离免暴线还差"], 440 - dp.tot), 1, 0.64, 0.22)
        end
        local bd = BG.NativeDefBreakdown()
        local curBonus = (bd and bd.defTot) and math.max(0, math.floor(bd.defTot - dp.base + 0.5)) or 0
        addLine(format("%s：%d（%s %d + %s %d）", L["当前角色防御"], dp.curTot, L["基础防御"], dp.base, L["当前加成"], curBonus), 0.85, 0.85, 0.85)
        local sign = dp.diff >= 0 and "+" or ""
        addLine(format("%s：%d（%d + %d）· %s %s%d", L["穿上方案预计"], dp.tot, dp.base, dp.gear, L["较当前变化"], sign, dp.diff), goldR, goldG, goldB)
        addLine(L["本客户端 1 点防御等级 = 1 点防御技能"], 0.72, 0.72, 0.72)
    elseif d.id == "armor" then
        local ap = BG.ArmorPlanData(v)
        if ap then
            local sign = ap.diff >= 0 and "+" or ""
            addLine(format("%s：%d（%s %d + %s %d）", L["当前角色护甲"], ap.curTot, L["基础"], ap.base, L["当前装备"], math.max(0, ap.curTot - ap.base)), 0.85, 0.85, 0.85)
            addLine(format("%s：%d（%d + %d）· %s %s%d", L["穿上方案预计"], ap.tot, ap.base, ap.gear, L["较当前变化"], sign, ap.diff), goldR, goldG, goldB)
        end
    elseif d.id == "dodge" or d.id == "parry" or d.id == "block" then
        local ap = BG.AvoidancePlanData(d.id, v)
        if ap then
            local sign = ap.diff >= 0 and "+" or ""
            addLine(format("%s：%.1f%%", L["当前角色总值"], ap.curTot), 0.85, 0.85, 0.85)
            addLine(format("%s：%.1f%%（%s %.1f%% + %s %.1f%%）· %s %s%.1f%%", L["穿上方案预计"], ap.totPct, L["基础"], ap.basePct, L["方案装备加成"], ap.gearPct, L["较当前变化"], sign, ap.diff), goldR, goldG, goldB)
        end
        local uWorn = BG.WornStatVals()[d.id] or 0
        addLine(format("%s：方案 %d / %s %d", L["属性等级"], math.floor(v + 0.5), L["身上装备"], math.floor(uWorn + 0.5)), 0.75, 0.75, 0.75)
    else
        local uIdx = STAT_UNIT_IDX[d.id]
        if uIdx then
            local unitTot = BG.UnitStatSafe(uIdx)
            local wornV = BG.WornStatVals()[d.id] or 0
            local planP = math.floor(v + 0.5)
            local baseP = unitTot and math.max(0, math.floor(unitTot - wornV + 0.5)) or 0
            addLine(format("%s：%d（自身基础 %d + 当前装备 %d）", L["当前角色总值"], unitTot and math.floor(unitTot + 0.5) or (baseP + math.floor(wornV + 0.5)), baseP, math.floor(wornV + 0.5)), 0.85, 0.85, 0.85)
            local totP = baseP + planP
            local diff = planP - math.floor(wornV + 0.5)
            local sign = diff >= 0 and "+" or ""
            addLine(format("%s：%d（%d + %d）· %s %s%d", L["穿上方案预计"], totP, baseP, planP, L["较当前变化"], sign, diff), goldR, goldG, goldB)
        elseif d.fmt == "pct" then
            addLine(format("%s：%d", L["原始属性等级"], math.floor(v + 0.5)), 0.85, 0.85, 0.85)
            local wornV = BG.WornStatVals()[d.id] or 0
            if d.crM and d.crS and (d.id == "crit" or d.id == "haste") then
                local pm = BG.RatingBonus(d.crM, v, d.id == "crit" and 14 or 10)
                local ps = BG.RatingBonus(d.crS, v, d.id == "crit" and 14 or 10)
                local mLbl = d.id == "crit" and L["近战暴击加成"] or L["近战急速加成"]
                local sLbl = d.id == "crit" and L["法术暴击加成"] or L["法术急速加成"]
                addLine(format("%s：+%.2f%%", mLbl, pm), 0.4, 0.9, 0.4)
                addLine(format("%s：+%.2f%%", sLbl, ps), 0.4, 0.9, 0.4)
            elseif d.crM then
                local per = (d.id == "dodge") and 12 or ((d.id == "parry") and 15 or ((d.id == "block") and 5 or 10))
                addLine(format("%s：+%.2f%%", L["装备换算加成"], BG.RatingBonus(d.crM, v, per)), 0.4, 0.9, 0.4)
            end
            addLine(format("%s：%d → %s：%d（%+d）", L["身上装备等级"], math.floor(wornV + 0.5), L["方案装备等级"], math.floor(v + 0.5), math.floor(v - wornV + 0.5)), 0.75, 0.75, 0.75)
        else
            local wornV = BG.WornStatVals()[d.id] or 0
            addLine(format("%s：%d → %s：%d（%+d）", L["当前身上装备"], math.floor(wornV + 0.5), L["方案装备"], math.floor(v + 0.5), math.floor(v - wornV + 0.5)), 0.85, 0.85, 0.85)
            if d.id == "mp5" then addLine(L["每 5 秒恢复的法力值（装备提供）"], 0.72, 0.72, 0.72) end
            if d.id == "hregen" then addLine(L["生命值回复属性（装备提供）"], 0.72, 0.72, 0.72) end
        end
    end
    addLine(L["统计范围：按方案装备基础属性估算，不含宝石附魔微调与战斗内触发"], 0.55, 0.55, 0.55)
    pcall(ns.Tip.ShowText, owner, d.label .. "  " .. valTxt, lines, { titleColor = { goldR, goldG, goldB } })
end

function BG.LayoutStatTabs()
    local m2 = BG.statParent
    local tbs = BG.statTabBtns
    if not m2 or not tbs or #tbs < 4 or not tbs[4] then return end
    local w = (m2.GetWidth and m2:GetWidth()) or 224
    local rightInset = 8
    local allBtn = BG.statAllBtn
    if allBtn and allBtn.GetPoint then
        local ok, _, _, _, ox = pcall(allBtn.GetPoint, allBtn, 1)
        if ok and type(ox) == "number" and ox < 0 then rightInset = math.abs(ox) end
    end
    local key = "t18v2:" .. math.floor(w * 100 + 0.5) .. ":" .. math.floor(rightInset * 100 + 0.5)
    if BG.__statTabLayoutKey == key then return end
    BG.__statTabLayoutKey = key
    local leftInset = 8
    local gap = 8
    local totalSpan = w - leftInset - rightInset
    local btnW = (totalSpan - 3 * gap) / 4
    if btnW < 30 then btnW = 30 end
    for i = 1, 4 do
        local tb = tbs[i]
        if tb then
            tb:ClearAllPoints()
            if i == 4 then
                tb:SetPoint("TOPRIGHT", m2, "TOPRIGHT", -rightInset, -35)
            else
                tb:SetPoint("TOPLEFT", m2, "TOPLEFT", leftInset + (i - 1) * (btnW + gap), -35)
            end
            tb:SetSize(btnW, 18)
        end
    end
end

local function PaintStats()
    local __ss0 = _G.DF_PROBE and debugprofilestop()
    local vals = BG.ComputeGearStats()
    if _G.DF_PROBE and __ss0 then local __d = debugprofilestop() - __ss0; if __d > (_G.DF_PROBE.sumStatsMax or 0) then _G.DF_PROBE.sumStatsMax = __d end end
    local allMode = (BG.statAll and true or false)
    local tabKey = BG.statTab or "core"
    if tabKey ~= "core" and not BG.StatGroupForTab(tabKey) then tabKey = "core" end
    local cat = BG.StatsCatalog()
    local role = BG.StatRole()
    local m2 = BG.statParent
    if not m2 then return end
    if BG.LayoutStatTabs then BG.LayoutStatTabs() end

    if BG.statAllBtn then
        local bt = BG.statAllBtn
        if bt.__allState ~= allMode then
            bt.__allState = allMode
            bt:SetText(allMode and L["只看非零"] or L["显示全部"])
            SetButtonSelected(bt, allMode)
        end
    end
    local tabBtns = BG.statTabBtns or {}
    for i = 1, #tabBtns do
        local tb = tabBtns[i]
        if allMode then
            if tb:IsShown() then tb:Hide() end
        else
            if not tb:IsShown() then tb:Show() end
            local on = (tb.__tabKey == tabKey)
            if tb.__selState ~= on then
                tb.__selState = on
                SetButtonSelected(tb, on)
            end
        end
    end

    if BG.__layoutMidPy ~= BG.py then
        if BG.LayoutMid then BG.LayoutMid() end
        BG.__layoutMidPy = BG.py
    end

    local compactRows = BG.statRows or {}
    local isCore2Col = (not allMode and tabKey == "core")

    if isCore2Col then
        if BG.statScroll then
            BG.statScroll:Hide()
            if BG.statBar and BG.statBar.track then BG.statBar.track:Hide() end
        end
        local pool, res = BG.StatCoreProfile()
        local resSet = {}
        for i = 1, #res do resSet[res[i]] = true end
        local nonZero = {}
        for i = 1, #pool do
            local id = pool[i]
            local d = cat.byId[id]
            if d then
                local v = vals[id] or 0
                if v > 0 or BG.StatResidentOk(id, resSet) then
                    nonZero[#nonZero + 1] = d
                end
            end
        end
        local hiSet = {}
        for i = 1, math.min(4, #pool) do hiSet[pool[i]] = true end
        local showN = math.min(10, #nonZero)
        for i = 1, #compactRows do
            local row = compactRows[i]
            local d = (i <= showN) and nonZero[i] or nil
            if d then
                local v = vals[d.id] or 0
                local col = (i > 5) and 2 or 1
                local r = (col == 1) and (i - 1) or (i - 6)
                local ry = 55 + r * 28
                local lx = (col == 1) and 8 or 114
                if row.__lx ~= lx or row.__ry ~= ry then
                    row:ClearAllPoints()
                    row:SetPoint("TOPLEFT", BG.statParent, "TOPLEFT", lx, -ry)
                    row.__lx, row.__ry = lx, ry
                end
                local mTxt, sC, _, ck = BG.StatRowParts(d, v)
                local tx = mTxt .. sC
                if row.__labTxt ~= d.label then row.lab:SetText(d.label); row.__labTxt = d.label end
                if row.__valTxt ~= tx then row.val:SetText(tx); row.__valTxt = tx end
                if row.__labColId ~= d.id then
                    row.__labColId = d.id
                    local c = d.col or C_TEXT
                    row.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                end
                local isHi = (hiSet[d.id] and not ck and true or false)
                local colKey = ck or (isHi and "hi" or "on")
                if row.__colKey ~= colKey then
                    row.__colKey = colKey
                    if colKey == "warn" then
                        row.val:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.64, 0.22))
                    elseif colKey == "good" or colKey == "on" then
                        row.val:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
                    else
                        row.val:SetTextColor(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039))
                    end
                end
                if row.mBg and row.mFill then
                    if d.id == "hit" then
                        local frac, met = BG.StatMeterFrac(d, v)
                        row.mBg:Show()
                        if frac > 0.01 then
                            local tw = 88
                            row.mFill:SetWidth(math.max(2, math.floor(tw * frac + 0.5)))
                            if met then
                                row.mFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.35, 0.92, 0.35, 0.9))
                            else
                                row.mFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.64, 0.22, 0.9))
                            end
                            row.mFill:Show()
                        else
                            row.mFill:Hide()
                        end
                    else
                        row.mBg:Hide()
                        row.mFill:Hide()
                    end
                end
                row.__statDef, row.__statRaw = d, v
                row:EnableMouse(true)
                row:Show()
            else
                row:Hide()
                row.__statDef = nil
            end
        end
        if showN == 0 and compactRows[1] then
            local row = compactRows[1]
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", BG.statParent, "TOPLEFT", 8, -72)
            row.__lx, row.__ry = 8, 72
            if row.lab.__txt ~= L["暂无非零装备属性"] then row.lab:SetText(L["暂无非零装备属性"]); row.lab.__txt = L["暂无非零装备属性"] end
            if row.__valTxt ~= "" then row.val:SetText(""); row.__valTxt = "" end
            row:EnableMouse(false)
            row:Show()
        end
        return
    end

    for i = 1, #compactRows do compactRows[i]:Hide() end
    local scroll, child, bar, pool = nil, nil, nil, nil
    if BG.EnsureStatScroll then scroll, child, bar, pool = BG.EnsureStatScroll(m2) end
    if not scroll or not child or not pool then return end
    scroll:Show()
    local scTop = allMode and 36 or 55
    if scroll.__topY ~= scTop then
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", m2, "TOPLEFT", 4, -scTop)
        scroll:SetPoint("BOTTOMRIGHT", m2, "BOTTOMRIGHT", -14, 8)
        scroll.__topY = scTop
    end
    local w = (m2.GetWidth and m2:GetWidth()) or 224
    local cw = math.max(120, w - 24)
    if child.__cw ~= cw then child:SetWidth(cw); child.__cw = cw end

    local entries = {}
    if allMode then
        for _, g in ipairs(cat.groups) do
            local list = cat.byGrp[g.id] or {}
            if #list > 0 then
                entries[#entries + 1] = { isHeader = true, title = g.title }
                for i = 1, #list do
                    local d = list[i]
                    entries[#entries + 1] = { isHeader = false, def = d, v = vals[d.id] or 0 }
                end
            end
        end
    else
        local grpId = BG.StatGroupForTab(tabKey)
        local list = (grpId and cat.byGrp[grpId]) or {}
        local nonZero = {}
        for i = 1, #list do
            local v = vals[list[i].id] or 0
            if v > 0 then nonZero[#nonZero + 1] = { isHeader = false, def = list[i], v = v } end
        end
        if #nonZero > 0 then
            for i = 1, #nonZero do entries[#entries + 1] = nonZero[i] end
        else
            entries[#entries + 1] = { isHeader = true, title = L["该分类暂无非零属性"], dimOnly = true }
        end
    end

    local yOff = 0
    local itemH, hdrH = 28, 24
    for i = 1, #entries do
        local e = entries[i]
        local rb = pool[i]
        if not rb then break end
        local h = e.isHeader and hdrH or itemH
        if rb.__yOff ~= yOff or rb.__h ~= h or rb.__w ~= cw then
            rb:ClearAllPoints()
            rb:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -yOff)
            rb:SetSize(cw, h)
            rb.__yOff, rb.__h, rb.__w = yOff, h, cw
        end
        if e.isHeader then
            rb:EnableMouse(false)
            if rb.sep and not rb.sep:IsShown() and not e.dimOnly then rb.sep:Show() elseif rb.sep and e.dimOnly and rb.sep:IsShown() then rb.sep:Hide() end
            if rb.mBg and rb.mBg:IsShown() then rb.mBg:Hide() end
            if rb.mFill and rb.mFill:IsShown() then rb.mFill:Hide() end
            if rb.__labHdr ~= true then
                rb.lab:ClearAllPoints()
                rb.lab:SetPoint("TOPLEFT", rb, "TOPLEFT", e.dimOnly and 4 or 2, -5)
                rb.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039))
                if e.dimOnly then rb.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM))) end
                rb.__labHdr = true
            end
            if rb.__labTxt ~= e.title then rb.lab:SetText(e.title); rb.__labTxt = e.title end
            if rb.__valTxt ~= "" then rb.val:SetText(""); rb.__valTxt = "" end
            rb.val:Hide()
            rb.__statDef = nil
        else
            local d, v = e.def, e.v
            rb:EnableMouse(true)
            if rb.sep and rb.sep:IsShown() then rb.sep:Hide() end
            if rb.__labHdr ~= false then
                rb.lab:ClearAllPoints()
                rb.lab:SetPoint("TOPLEFT", rb, "TOPLEFT", 8, -4)
                rb.__labHdr = false
            end
            rb.val:Show()
            if rb.__valRight ~= true then
                rb.val:ClearAllPoints()
                rb.val:SetPoint("TOPRIGHT", rb, "TOPRIGHT", -8, -4)
                rb.__valRight = true
            end
            if rb.__labTxt ~= d.label then rb.lab:SetText(d.label); rb.__labTxt = d.label end
            local mTxt, sC, sF, ck = BG.StatRowParts(d, v)
            local tx = (v > 0) and (sF ~= "" and (mTxt .. " " .. sF) or mTxt) or "0"
            if v == 0 and d.id == "hit" then tx = mTxt .. sC end
            if rb.__valTxt ~= tx then rb.val:SetText(tx); rb.__valTxt = tx end

            local colKey = ck or ((v > 0) and "on" or "off")
            if rb.__valColKey ~= colKey then
                rb.__valColKey = colKey
                if colKey == "warn" then
                    rb.val:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.64, 0.22))
                elseif colKey == "good" then
                    rb.val:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
                elseif colKey == "off" then
                    rb.val:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
                else
                    rb.val:SetTextColor(_G.DF_NS.VisualComp.RGB(0.96, 0.96, 0.96))
                end
            end
            if rb.__labColId ~= d.id or rb.__labZero ~= (v == 0) then
                rb.__labColId = d.id
                rb.__labZero = (v == 0)
                if v == 0 then
                    rb.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
                else
                    local c = d.col or C_TEXT
                    rb.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                end
            end

            if rb.mBg and rb.mFill then
                local mTargetOk = (d.mMax ~= nil or d.id == "hit")
                if mTargetOk and v >= 0 and (v > 0 or d.id == "hit") then
                    local frac, met = BG.StatMeterFrac(d, v)
                    local tw = math.max(30, cw - 16)
                    if rb.__mTop ~= tw then
                        rb.mBg:ClearAllPoints()
                        rb.mBg:SetPoint("TOPLEFT", rb, "TOPLEFT", 8, -(h - 6))
                        rb.mBg:SetWidth(tw)
                        rb.mFill:ClearAllPoints()
                        rb.mFill:SetPoint("TOPLEFT", rb.mBg, "TOPLEFT", 0, 0)
                        rb.__mTop = tw
                    end
                    rb.mBg:Show()
                    if frac > 0.005 then
                        local tw = rb.mBg:GetWidth() or (cw - 31)
                        rb.mFill:SetWidth(math.max(2, math.floor(tw * frac + 0.5)))
                        local mc = d.col or C_GREEN
                        if met == true then
                            rb.mFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.35, 0.92, 0.35, 0.9))
                        elseif d.id == "hit" and met == false then
                            rb.mFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.64, 0.22, 0.9))
                        else
                            rb.mFill:SetColorTexture(_G.DF_NS.VisualComp.RGB(mc[1], mc[2], mc[3], 0.85))
                        end
                        rb.mFill:Show()
                    else
                        rb.mFill:Hide()
                    end
                else
                    rb.mBg:Hide()
                    rb.mFill:Hide()
                end
            end
            rb.__statDef, rb.__statRaw = d, v
        end
        yOff = yOff + h
        rb:Show()
    end
    for i = #entries + 1, #pool do pool[i]:Hide() end
    child:SetHeight(yOff + 4)
    local viewH = scroll:GetHeight() or 140
    local mx = math.max(0, (yOff + 4) - viewH)
    local curV = (scroll.GetVerticalScroll and scroll:GetVerticalScroll()) or 0
    if curV > mx then scroll:SetVerticalScroll(mx) end
    if bar and bar.Update then bar.Update() end
end

function BG.LayoutMid()
    if not (BG.page and BG.py and BG.panels and BG.panels[2] and BG.panels[3]) then return end
    local statH = ENCH_CARD_H
    local p3 = BG.panels[3]
    p3:ClearAllPoints()
    p3:SetPoint("TOPLEFT", BG.page, "BOTTOMLEFT", 399, PAGE_INSET + statH)
    p3:SetPoint("BOTTOMRIGHT", BG.page, "BOTTOMLEFT", 623, PAGE_INSET)
    local p2 = BG.panels[2]
    p2:ClearAllPoints()
    p2:SetPoint("TOPLEFT", BG.page, "TOPLEFT", 399, -BG.py)
    p2:SetPoint("BOTTOMRIGHT", p3, "TOPLEFT", 224, 8)
end

do
local AUTO_SRC_KNOWN = { craft = true, quest = true, boss = true, rare = true, vendor = true }
local AUTO_SRC_DQ = { boss = true, quest = true }
local AUTO_SRC_DG = { boss = true }
local AUTO_SNAP_MAX = 6
BG.GENSPEED = {
    order = { "low", "mid", "fast" },
    ms = 1,
    levels = {
        low = { ms = 1, label = "低", desc = "每帧 1ms，最平滑" },
        mid = { ms = 4, label = "中", desc = "每帧 4ms，较平衡" },
        fast = { ms = 10, label = "快", desc = "每帧 10ms，最快但可能掉帧" },
    },
}
local AUTO_BUDGET_MS = 1

function BG.GenSpeed()
    local db = DB()
    local k = db and db.genSpeed
    if type(k) ~= "string" or not BG.GENSPEED.levels[k] then k = "low" end
    return k
end

function BG.SetGenSpeed(k)
    if not BG.GENSPEED.levels[k] then return end
    local db = DB()
    if type(db) == "table" then db.genSpeed = k end
    AUTO_BUDGET_MS = BG.GENSPEED.levels[k].ms
    if BG.SyncGenPop then BG.SyncGenPop() end
end

local function ApplyGenSpeed()
    AUTO_BUDGET_MS = BG.GENSPEED.levels[BG.GenSpeed()].ms
end
local AUTO_TOP_N = 40

BG.AUTO_SRC = { dungeon = AUTO_SRC_DG, known = AUTO_SRC_KNOWN, dq = AUTO_SRC_DQ }
BG.AUTO_GEN_REV = 37

local function ClampLv(lv)
    lv = math.floor(tonumber(lv) or 60)
    if lv < 1 then return 1 elseif lv > 60 then return 60 end
    return lv
end

function BG.AutoLevel()
    return ClampLv(PlayerLevel() or 60)
end

function BG.GenLevel()
    return ClampLv(tonumber(BG.filterLv) or PlayerLevel() or 60)
end

local function CopyCur(src)
    local out = {}
    if type(src) == "table" then
        for k, v in pairs(src) do out[k] = v end
    end
    return out
end

local function ManualSlot(cls, tspec)
    return tostring(cls or "") .. "|" .. tostring(tspec or "")
end

local function ManualGet()
    local t = DB().manual
    if type(t) ~= "table" then return nil end
    local p = t[ManualSlot(BG.cls, BG.tspec)]
    if type(p) == "table" and type(p.items) == "table" then return p end
    return nil
end
BG.ManualPlan = ManualGet

local function ManualPut(items, cls, tspec, lv, srcSet)
    local s = DB()
    local t = s.manual
    if type(t) ~= "table" then
        t = {}
        s.manual = t
    end
    local key = ManualSlot(cls, tspec)
    local p = t[key]
    if type(p) ~= "table" then
        p = {}
        t[key] = p
    end
    p.manual = true
    p.name = L["手动过滤生成的BIS结果"]
    p.cls = cls
    p.tspec = tspec
    p.vol = lv
    BG.FixWeaponPair(items)
    BG.FixDupTrinket(items)
    p.items = CopyCur(items)
    local ss = {}
    for k, v in pairs(srcSet or {}) do ss[k] = v end
    p.srcSet = ss
    return p
end

function BG.DropPlan(p)
    if type(p) ~= "table" then return false end
    if p.manual then
        local t = DB().manual
        if type(t) ~= "table" then return false end
        local key = ManualSlot(p.cls or BG.cls, p.tspec or BG.tspec)
        if t[key] == nil then return false end
        t[key] = nil
        return true
    end
    local plans = PlansFor(BG.cls)
    for i = 1, #plans do
        if plans[i] == p then table.remove(plans, i) return true end
    end
    return false
end

local autoVer

local function AutoVer()
    if autoVer then return autoVer end
    local fn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local v
    if type(fn) == "function" then
        local ok, r = pcall(fn, "DungeonsForever", "Version")
        if ok and type(r) == "string" and r ~= "" then v = r end
    end
    if not v then v = tostring(ns.version or "0") end
    autoVer = v
    return autoVer
end

local function AutoSig(mode, cap)
    return table.concat({ tostring(AutoVer()), tostring(BG.AUTO_GEN_REV or 0),
        tostring(BG.cls or ""),
        tostring(BG.spec or ""), tostring(BG.tspec or ""), tostring(mode),
        tostring(cap), tostring(BG.wGen or 0), tostring(BG.wActive or 0),
        tostring((BG.OneHandMode and BG.OneHandMode() and 1 or 0)
            + (BG.OneHandOnly and BG.OneHandOnly() and 2 or 0)
            + (BG.OneOnlyLock and BG.OneOnlyLock() and 4 or 0)),
        tostring(BG.instGen or 0),
        tostring(BG.ArmorMask()),
        tostring(BG.ProfWearSig and BG.ProfWearSig() or ""),
        PlayerFac() or "" }, "|")
end

local autoSnaps, autoSnapsLoaded = {}, false

local function NowSec()
    local f = time
    if type(f) ~= "function" then return 0 end
    local ok, v = pcall(f)
    if ok and type(v) == "number" then return v end
    return 0
end

local function LoadAutoSnaps()
    autoSnapsLoaded = true
    autoSnaps = {}
    local list = DB().autoSnaps
    if type(list) ~= "table" then return end
    for i = 1, #list do
        local e = list[i]
        if type(e) == "table" and type(e.sig) == "string" and type(e.items) == "table" and next(e.items) then
            autoSnaps[e.sig] = e
        end
    end
end

local function SaveAutoSnaps()
    local list = {}
    for _, e in pairs(autoSnaps) do list[#list + 1] = e end
    table.sort(list, function(a, b) return (a.t or 0) > (b.t or 0) end)
    while #list > AUTO_SNAP_MAX do table.remove(list) end
    local keep = {}
    for _, e in ipairs(list) do keep[e.sig] = e end
    autoSnaps = keep
    DB().autoSnaps = list
end

local function AutoStore(mode, cap, sig, items, cls)
    if not autoSnapsLoaded then LoadAutoSnaps() end
    if not (type(items) == "table" and next(items)) then return end
    BG.FixWeaponPair(items)
    BG.FixDupTrinket(items)
    autoSnaps[sig] = { sig = sig, mode = mode, cls = cls, lv = cap,
                       t = NowSec(), items = CopyCur(items) }
    SaveAutoSnaps()
end

local function AutoStale(mode)
    if not autoSnapsLoaded then LoadAutoSnaps() end
    local best
    for _, e in pairs(autoSnaps) do
        if e.cls == BG.cls and e.mode == mode and type(e.items) == "table" and next(e.items)
            and (not best or (e.t or 0) > (best.t or 0)) then
            best = e
        end
    end
    return best
end

local autoJob, autoJobSeq = nil, 0

function BG.PaintAutoProg(frac)
    local host = BG.panels and BG.panels[2]
    if not host then return end
    local h = BG.autoProg
    if frac == nil then
        if h and h:IsShown() then h:Hide() end
        if BG.saveBtn then BG.saveBtn:Show() end
        if BG.resetBtn then BG.resetBtn:Show() end
        return
    end
    if not h then
        h = CreateFrame("Frame", nil, host)
        h:SetHeight(24)
        h:SetPoint("TOPLEFT", host, "TOPLEFT", 8, -40)
        h:SetPoint("TOPRIGHT", host, "TOPRIGHT", -8, -40)
        h:SetFrameLevel((host:GetFrameLevel() or 0) + 5)
        h.fs = MakeFS(h, 14, C_GOLD, "LEFT")
        h.fs:SetPoint("TOPLEFT", h, "TOPLEFT", 0, 0)
        h.fs:SetWordWrap(false)
        local tr = CreateFrame("Frame", nil, h)
        tr:SetHeight(4)
        tr:SetPoint("BOTTOMLEFT", h, "BOTTOMLEFT", 0, 0)
        tr:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", 0, 0)
        if ns.hui and ns.hui.BuildCapsule then
            ns.hui.BuildCapsule(tr, 2, ns.hui.layer.L2)
        else
            local bt = tr:CreateTexture(nil, "BACKGROUND")
            bt:SetAllPoints()
            bt:SetColorTexture(0, 0, 0, 0.45)
        end
        local fill = CreateFrame("Frame", nil, tr)
        fill:SetHeight(4)
        fill:SetWidth(2)
        fill:SetPoint("LEFT", tr, "LEFT", 0, 0)
        if ns.hui and ns.hui.BuildCapsule then
            ns.hui.BuildCapsule(fill, 2, { 0.93, 0.76, 0.32 })
        else
            local ft = fill:CreateTexture(nil, "ARTWORK")
            ft:SetAllPoints()
            ft:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.93, 0.76, 0.32, 1))
        end
        h.track, h.fill = tr, fill
        BG.autoProg = h
    end
    if BG.saveBtn then BG.saveBtn:Hide() end
    if BG.resetBtn then BG.resetBtn:Hide() end
    h:Show()
    if h.track then h.track:SetAlpha(1) end
    h.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
    if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
    local pct = math.floor(frac * 100 + 0.5)
    if h.pct ~= pct then
        h.pct = pct
        h.fs:SetText(format(L["正在生成方案"] .. " %d%%", pct))
    end
    local w = h:GetWidth() or 0
    if w < 2 then w = 192 end
    local fw = math.floor(w * frac + 0.5)
    if fw < 2 then fw = 2 end
    h.fill:SetWidth(fw)
end

function BG.WarnEmpty()
    local names = {}
    for _, f in ipairs(FILTERS) do
        if BG.srcSet[f.id] then names[#names + 1] = f.label end
    end
    local src = (#names > 0) and table.concat(names, " · ") or L["未选来源"]
    local msg = format(L["%d级 · "], BG.GenLevel()) .. src .. " · " .. L["筛选范围内没有可用装备"]
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME, (_G.DF_NS.VisualComp.Code("ff7a66")) .. msg .. "|r")
    end
    local host = BG.panels and BG.panels[2]
    if not host then return end
    BG.PaintAutoProg(0)
    local h = BG.autoProg
    if not h then return end
    h.pct = nil
    h.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.45, 0.40))
    h.fs:SetText(L["没有可用装备"])
    if h.track then h.track:SetAlpha(0) end
    BG.emptySeq = (BG.emptySeq or 0) + 1
    local seq = BG.emptySeq
    C_Timer.After(4, function()
        if BG.emptySeq ~= seq then return end
        if h.track then h.track:SetAlpha(1) end
        h.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        BG.PaintAutoProg(nil)
    end)
end

function BG.JumpSearch(id, kind)
    if not (id and kind) then return end
    if ns.ModuleOn and not ns.ModuleOn("QuestSearch") then
        local msg = ns.NotifySearchDown()
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME, (_G.DF_NS.VisualComp.Code("ff7a66")) .. msg .. "|r")
        end
        return
    end
    ns.OpenPage("QuestSearch")
    local QS = ns.QuestSearchModule
    if QS and QS.OpenAt then QS.OpenAt(id, kind, tostring(id)) end
end

local function AutoJobCancel()
    local job = autoJob
    if not job and not BG.__autoCo then return end
    if job then job.cancelled = true end
    autoJobSeq = autoJobSeq + 1
    autoJob = nil
    BG.PaintAutoProg(nil)
    if BG.__autoCo then
        if ns.__ysLimit then ns.__ysLimit[BG.__autoCo] = nil end
        if ns.__ysT then ns.__ysT[BG.__autoCo] = nil end
        if BG.__noTipCo then BG.__noTipCo[BG.__autoCo] = nil end
        BG.__autoCo = nil
    end
end
BG.AutoJobCancel = AutoJobCancel

local autoKind = {}

local function AutoKind(id)
    local v = autoKind[id]
    if v == nil then
        v = CatKind(id)
        autoKind[id] = v
    end
    return v
end

local function AutoRawOK(id, cap)
    GearSrcReady()
    local qlv = ns.GearSrcQLv and ns.GearSrcQLv[id]
    if type(qlv) == "number" and qlv > 0 and qlv > cap then return false end
    local qid = ns.GearSrcQ and ns.GearSrcQ[id]
    local fac = qid and ns.GearQuestRace and ns.GearQuestRace[qid]
    if fac and fac ~= PlayerFac() then return false end
    if not BG.VendorFacOK(id) then return false end
    return true
end

function BG.AutoInstOK(job, id, kind)
    if kind ~= "boss" and kind ~= "quest" then
        local e = BG.EraLockOf(id)
        if e then
            local set = job.instSet
            if not set then return true end
            return set[e] == true
        end
        return true
    end
    local set = job.instSet
    if not set then return true end
    return BG.InstAllowed(set, id)
end

local function AutoBuckets(job)
    local cat = job.rows or job.cat
    if not cat or job.total < 1 then return true end
    if job.bucketReady then return true end
    local bc = BG.__autoBucketsCache
    local hit = job.ctxKey and bc and bc[job.ctxKey]
    if hit and type(hit.buckets) == "table" and hit.sorted then
        job.buckets = hit.buckets
        job.bucketsSorted = true
        job.sorted = true
        job.bucketReady = true
        job.ci = job.total
        return true
    end
    local buckets = job.buckets or {}
    job.buckets = buckets
    local i = job.ci or 0
    local tot = job.total
    local cap = job.cap
    local inCo = (coroutine.running() ~= nil)
    while i < tot do
        if job.cancelled then return false end
        local stop = math.min(tot, i + 16)
        for k = i + 1, stop do
            if inCo and k % 4 == 0 then ns.__yslice() end
            local r = cat[k]
            if r and r.id and r.s then
                local kind = AutoKind(r.id)
                if r.s and ClassWear(job.cls, r.c, r.u, job.tspec, r.s, job.cap) and ClsOK(r.id) and (r.req or 0) <= job.cap
                    and BG.PoolOK(r.id)
                    and AutoRawOK(r.id, job.cap)
                    and BG.ProfWearOK(r.id, job.cap)
                    and not (job.srcSet and not job.srcSet[kind])
                    and BG.AutoInstOK(job, r.id, kind) then
                    local b = buckets[r.s]
                    if not b then
                        b = {}
                        buckets[r.s] = b
                    end
                    b[#b + 1] = r
                end
            end
        end
        i = stop
        job.ci = i
        if not job.isPre then BG.AutoPaintProgress(job) end
    end
    job.bucketReady = true
    return true
end

local function AutoSort(job)
    job.sorted = true
    job.bucketsSorted = true
    return true
end

local function AutoWarmSlot(job)
    local reqFn = (C_Item and C_Item.RequestLoadItemDataByID)
    if type(reqFn) ~= "function" then return 0 end
    if not job.reqDone then job.reqDone = {} end
    local rd = job.reqDone
    local sent = 0
    for gi = 1, #(job.groups or {}) do
        local b = job.buckets[job.groups[gi]]
        if b then
            local lim = #b
            if lim > 24 then lim = 24 end
            for i = 1, lim do
                local r = b[i]
                if r and type(r.id) == "number" and not rd[r.id] and not StatsKnown(r.id) then
                    rd[r.id] = true
                    pcall(reqFn, r.id)
                    sent = sent + 1
                    if sent >= 48 then return 0 end
                end
            end
        end
    end
    return 0
end


function BG.DupPairBlocked(curKey, id, cur)
    if curKey == "finger" then return id == cur["finger2"] end
    if curKey == "finger2" then return id == cur["finger"] end
    if curKey == "trinket" then return id == cur["trinket2"] end
    if curKey == "trinket2" then return id == cur["trinket"] end
    return false
end

local function AutoPick(job)
    local keys = job.keys
    while job.ki <= #keys do
        if job.cancelled then return false end
        local curKey = job.curKey or keys[job.ki]
        job.curKey = curKey
        job.dk = job.dk or DataKey(job.sp, curKey)
        if job.dual and curKey == "main-hand" then job.dk = "main-hand" end
        local skipKey = false
        if job.curKey == "off-hand" and job.mk == "two-hand" then
            skipKey = true
        elseif (job.dual or job.oneLock) and job.curKey == "two-hand" then
            skipKey = true
        elseif job.oneOnly and job.curKey == "two-hand" then
            skipKey = true
        end
        if skipKey then
            job.cur[job.dk] = nil
        else
            local rkey = RowsKey(curKey)
            if rkey == "main-hand" then rkey = job.mk end
            if (job.dual or job.oneLock) and rkey == "off-hand" then rkey = "off-wep" end
            if job.shield and rkey == "off-hand" then rkey = "shield" end
            job.groups = SLOT_GEAR[rkey] or {}
            local sgList = {}
            for gi = 1, #job.groups do
                sgList[gi] = BG.AutoScGroup(job.groups[gi], job)
            end
            local bestId, bestScore = nil, nil
            local isOffDup = ((job.dual or job.oneLock) and curKey == "off-hand")
            local mainWep = job.cur["main-hand"]
            local dkLocal = job.dk
            for gi = 1, #sgList do
                local sg = sgList[gi]
                if sg then
                    for k = 1, #sg do
                        local rid = sg[k]
                        if not job.usedQ[rid]
                            and not (isOffDup and rid == mainWep)
                            and not BG.DupPairBlocked(curKey, rid, job.cur) then
                            local uAt = job.uAt
                            local okU = uAt[rid]
                            if okU == nil then
                                okU = UsableAt(rid, job.cap, (job.__reqM and job.__reqM[rid]) or 0) and BG.ProfWearOK(rid, job.cap) and true or false
                                uAt[rid] = okU
                            end
                            if okU then
                                local sc = ItemScore(rid, job.w, nil, nil)
                                if sc and (bestScore == nil or sc > bestScore) then
                                    bestId, bestScore = rid, sc
                                end
                                break
                            end
                        end
                    end
                end
            end
            if bestId then
                job.slotSc = job.slotSc or {}
                local prev = job.slotSc[dkLocal]
                if prev == nil or (bestScore or 0) > prev then
                    job.cur[dkLocal] = bestId
                    job.slotSc[dkLocal] = bestScore or 0
                    if AutoKind(bestId) == "quest" or (ns.GearUni and ns.GearUni[bestId]) then
                        job.usedQ[bestId] = true
                    end
                end
            end
        end
        job.ki = job.ki + 1
        job.curKey = nil
        job.dk = nil
        job.gi = #keys
        if coroutine.running() then ns.__yslice() end
        if not job.isPre then BG.AutoPaintProgress(job) end
    end
    return true
end

local function AutoBuildRows()
    local gc = ns.GearCatalog
    if not gc then return nil end
    if not (gc.Ensure and gc.Ensure()) then return nil end
    local out = {}
    local seen = {}
    local slotSeen = {}
    local gm = ns.GearModule
    for _, list in pairs(SLOT_GEAR) do
        for si = 1, #list do
            local nm = list[si]
            if not slotSeen[nm] then
                slotSeen[nm] = true
                local b = gc.SlotClassItems and gc.SlotClassItems(nm, BG.cls)
                if b then
                    for i = 1, #b do
                        if i % 8 == 1 then ns.__yslice() end
                        local r = b[i]
                        if type(r) == "number" and gm and gm.MakeRow then r = gm.MakeRow(r) end
                        if type(r) == "table" and type(r.id) == "number" and not seen[r.id] then
                            seen[r.id] = true
                            out[#out + 1] = r
                        end
                    end
                end
            end
        end
    end
    return out
end

function BG.AutoMergeSortIds(arr, scMap, ilMap)
    local n = #arr
    if n < 2 then return arr end
    local tmp = {}
    local width = 1
    local inArr, outArr = arr, tmp
    local inCoro = (coroutine.running() ~= nil)
    local ms = 0
    while width < n do
        local i = 1
        while i <= n do
            local r1 = math.min(n, i + width - 1)
            local l2, r2 = i + width, math.min(n, i + 2 * width - 1)
            local k = i
            local a, b = i, l2
            while a <= r1 and b <= r2 do
                local x, y = inArr[a], inArr[b]
                local sx, sy = scMap[x], scMap[y]
                local first
                if sx ~= sy then first = sx > sy
                else
                    local ix, iy = ilMap[x] or 0, ilMap[y] or 0
                    if ix ~= iy then first = ix > iy else first = x <= y end
                end
                if first then outArr[k] = x; a = a + 1
                else outArr[k] = y; b = b + 1 end
                k = k + 1
                ms = ms + 1
                if inCoro and ms % 24 == 0 then ns.__yslice() end
            end
            while a <= r1 do outArr[k] = inArr[a]; a = a + 1; k = k + 1 end
            while b <= r2 do outArr[k] = inArr[b]; b = b + 1; k = k + 1 end
            i = i + 2 * width
        end
        inArr, outArr = outArr, inArr
        width = width * 2
    end
    if inArr ~= arr then for i = 1, n do arr[i] = inArr[i] end end
    return arr
end

function BG.AutoScGroup(g, job)
    job.__scGroupsJob = job.__scGroupsJob or {}
    local memo = job.__scGroupsJob[g]
    if memo then return memo end
    local wSig = job.wSig
    if not wSig then wSig = BG.WeightSig(job.w or {}); job.wSig = wSig end
    local gKey = tostring(job.ctxKey) .. "|w:" .. wSig .. "|dg:" .. tostring(dpsGen) .. "|g:" .. tostring(g)
    local gc = BG.__autoScGroups
    if not gc then gc = {}; BG.__autoScGroups = gc end
    local nowT = (type(GetTime) == "function") and GetTime() or 0
    local hit = gc[gKey]
    if type(hit) == "table" and type(hit.ids) == "table" and nowT - (hit.t or 0) < 30 then
        job.__scGroupsJob[g] = hit.ids
        return hit.ids
    end
    if not job.__reqM then job.__reqM = {} end
    local reqM = job.__reqM
    local src = job.buckets[g]
    local out = {}
    local scMap, ilMap = {}, {}
    local nSrc = type(src) == "table" and #src or 0
    local miss = 0
    local inCo = (coroutine.running() ~= nil)
    for i = 1, nSrc do
        local r = src[i]
        if r and type(r.id) == "number" then
            local rid = r.id
            reqM[rid] = r.req or 0
            local stOk = (statCache[rid] ~= nil) or (ItemStatsOf(r.id) ~= nil)
            if stOk then
                local sc = ItemScore(r.id, job.w, nil, nil)
                if sc ~= nil then
                    out[#out + 1] = rid
                    scMap[rid] = sc
                    ilMap[rid] = r.ilvl or 0
                end
            else
                miss = miss + 1
                if i <= 20 then
                    job.missingStats = (job.missingStats or 0) + 1
                    if (job.passNo or 1) == 1 then
                        job.missIds = job.missIds or {}
                        if #job.missIds < 60 then job.missIds[#job.missIds + 1] = rid end
                    end
                end
            end
        end
        if inCo and i % 4 == 0 then ns.__yslice() end
    end
    BG.AutoMergeSortIds(out, scMap, ilMap)
    local cnt = 0
    for k, v in pairs(gc) do
        cnt = cnt + 1
        if type(v) ~= "table" or nowT - (v.t or 0) >= 60 then gc[k] = nil end
    end
    if cnt >= 256 then for k in pairs(gc) do gc[k] = nil end end
    gc[gKey] = { ids = out, t = nowT }
    job.__scGroupsJob[g] = out
    return out
end

function BG.AutoSortGroup(b)
    local n = #b
    if n < 2 then return b end
    local lvMap, levels = {}, {}
    for i = 1, n do
        local r = b[i]
        local il = r.ilvl or 0
        local arr = lvMap[il]
        if not arr then arr = {}; lvMap[il] = arr; levels[#levels + 1] = il end
        arr[#arr + 1] = r
    end
    if #levels > 1 then table.sort(levels, function(a, c) return a > c end) end
    local out, idx = {}, 1
    for li = 1, #levels do
        local arr = lvMap[levels[li]]
        if #arr > 1 then table.sort(arr, function(x, y) return (x.id or 0) < (y.id or 0) end) end
        for j = 1, #arr do out[idx] = arr[j]; idx = idx + 1 end
    end
    for i = 1, n do b[i] = out[i] end
    for i = n + 1, #b do b[i] = nil end
    return b
end

function BG.AutoAllRows()
    local cls = BG.cls
    local c = BG.__autoRowsCache
    if not c then c = {}; BG.__autoRowsCache = c end
    local ck = tostring(cls) .. "|" .. tostring(BG.LOOT_REV or 0)
    local e = c[ck]
    if e and type(e.rows) == "table" and #e.rows > 0 then return e.rows end
    local built = AutoBuildRows()
    if type(built) == "table" and #built > 0 then
        local n = 0
        for k in pairs(c) do n = n + 1 end
        if n >= 8 then for k in pairs(c) do c[k] = nil end end
        c[ck] = { rows = built }
        return built
    end
    return nil
end

function BG.AutoCacheBuckets(job)
    if not job.ctxKey or not job.sorted then return end
    local bc = BG.__autoBucketsCache
    if not bc then bc = {}; BG.__autoBucketsCache = bc end
    local n = 0
    for k in pairs(bc) do n = n + 1 end
    if n >= 8 and not bc[job.ctxKey] then
        for k in pairs(bc) do bc[k] = nil end
    end
    bc[job.ctxKey] = { buckets = job.buckets, sorted = true }
end

function BG.AutoResKey(job)
    if job.resKey then return job.resKey end
    local wSig = BG.WeightSig(job.w or {})
    if job.mode == "manual" then
        job.resKey = "m:" .. tostring(job.ctxKey) .. "|w:" .. wSig
    else
        job.resKey = "a:" .. tostring(job.sig) .. "|lo:" .. tostring(BG.LOOT_REV or 0) .. "|w:" .. wSig .. "|ctx:" .. tostring(job.srcSig)
    end
    return job.resKey
end

function BG.StoreAutoRes(job)
    local rk = BG.AutoResKey(job)
    if not rk or not (type(job.cur) == "table" and next(job.cur)) then return end
    local rc = BG.__autoResCache
    if not rc then rc = {}; BG.__autoResCache = rc end
    local n = 0
    for k in pairs(rc) do n = n + 1 end
    if n >= 16 and not rc[rk] then for k in pairs(rc) do rc[k] = nil end end
    rc[rk] = { items = CopyCur(job.cur), t = GetTime and GetTime() or 0 }
end

function BG.AutoPaintProgress(job)
    if job.isPre then return end
    local now = (type(debugprofilestop) == "function") and debugprofilestop() or 0
    local pctNow
    local frac
    if job.phase == 1 then
        frac = 0.35 * ((job.ci or 0) / math.max(1, job.total or 1))
    else
        local sub = 0
        if job.curKey and job.groups and #job.groups > 0 then
            sub = math.min(1, ((job.gi or 1) - 1) / #job.groups)
        end
        frac = 0.35 + 0.62 * math.min(1, ((job.ki or 1) - 1 + sub) / math.max(1, #job.keys))
    end
    pctNow = math.floor(math.max(0, math.min(1, frac)) * 100 + 0.5)
    if job.__lastPct == pctNow and now - (job.__lastPaintMs or 0) < 50 then return end
    job.__lastPct = pctNow
    job.__lastPaintMs = now
    BG.PaintAutoProg(frac)
end

function BG.AutoAsyncItem(rid, job)
    if type(rid) ~= "number" then return end
    if job and job.reqDone then
        if job.reqDone[rid] then return end
        job.reqDone[rid] = true
    end
    local fn = C_Item and C_Item.RequestLoadItemDataByID
    if type(fn) == "function" then pcall(fn, rid) end
end

function BG.AutoJobFinish(job)
    BG.__noTipCo = BG.__noTipCo or {}
    if job.co then BG.__noTipCo[job.co] = nil end
    if job.isPre then
        BG.StoreAutoRes(job)
        if BG.__autoPreCo == job.co then BG.__autoPreCo = nil end
        if BG.__autoPreJob == job then BG.__autoPreJob = nil end
        return true
    end
    BG.StoreAutoRes(job)
    if autoJob == job then autoJob = nil end
    if job.mode == "manual" then
        local p = ManualPut(job.cur, job.cls, job.tspec, job.cap, job.srcSet)
        if BG.cls == job.cls and BG.tspec == job.tspec then
            BG.usingPlan = p
            BG.cur = {}
            BG.autoStale = nil
            BG.RequestRender()
        end
        BG.PaintAutoProg(nil)
        local cnt = 0
        for _ in pairs(p.items or {}) do cnt = cnt + 1 end
        if cnt < 1 then
            BG.WarnEmpty()
        end
        return true
    end
    AutoStore(job.mode, job.cap, job.sig, job.cur, job.cls)
    if BG.cls == job.cls and BG.autoPlan == job.mode and BG.usingPlan == nil then
        BG.cur = CopyCur(job.cur)
        BG.autoStale = nil
        BG.RequestRender()
    end
    BG.PaintAutoProg(nil)
    return true
end

function BG.AutoRunLoop(job)
    if job.co == nil then job.co = coroutine.running() end
    BG.__noTipCo = BG.__noTipCo or {}
    if job.co then BG.__noTipCo[job.co] = true end
    if job.total < 1 or job.rows == nil then
        local built = BG.AutoAllRows()
        if type(built) == "table" and #built > 0 then
            job.rows = built
            job.cat = built
            job.total = #built
        end
    end
    while job.total < 1 and not job.cancelled do
        job.retry = (job.retry or 0) + 1
        if job.retry > 25 then
            if job.co then BG.__noTipCo[job.co] = nil end
            if job.isPre then
                if BG.__autoPreCo == job.co then BG.__autoPreCo = nil end
                if BG.__autoPreJob == job then BG.__autoPreJob = nil end
                local rk0 = BG.AutoResKey(job)
                if rk0 then
                    BG.__autoResCache = BG.__autoResCache or {}
                    BG.__autoResCache[rk0] = { items = {}, t = GetTime and GetTime() or 0, empty = true }
                end
            elseif autoJob == job then
                autoJob = nil
                BG.PaintAutoProg(nil)
            end
            return false
        end
        if not job.isPre then BG.PaintAutoProg(0) end
        for w = 1, 10 do coroutine.yield() end
        local built = BG.AutoAllRows()
        if type(built) == "table" and #built > 0 then
            job.rows = built
            job.cat = built
            job.total = #built
        end
    end

    while not job.cancelled and not AutoBuckets(job) do
        coroutine.yield()
    end
    if job.cancelled then
        if job.co then BG.__noTipCo[job.co] = nil end
        return false
    end
    while not job.sorted do
        AutoSort(job)
        if not job.sorted then ns.__yslice() end
    end
    if not job.cancelled then
        BG.AutoCacheBuckets(job)
        job.phase = 2
        for pass = 1, 2 do
            job.passNo = pass
            if job.cancelled then break end
            if pass > 1 then
                job.ki = 1
                job.curKey = nil
                job.cur = {}
                job.usedQ = {}
                job.slotSc = {}
                job.gi, job.bi = 1, 1
                job.best, job.bestScore = nil, nil
            end
            job.missingStats = 0
            job.missIds = {}
            job.__scGroupsJob = nil
            AutoPick(job)
            if job.cancelled or (job.missingStats or 0) == 0 then break end
            if pass < 2 then
                if not job.isPre then
                    job.__lastPct = nil
                    BG.PaintAutoProg(0.97)
                end
                for w = 1, 5 do coroutine.yield() end
                local mi = job.missIds
                local anyNew = false
                if mi then
                    for miI = 1, #mi do
                        local mid = mi[miI]
                        if statCache[mid] ~= nil or ItemStatsOf(mid) ~= nil then anyNew = true; break end
                    end
                end
                if not anyNew then break end
            end
        end
    end
    if job.co then BG.__noTipCo[job.co] = nil end
    if job.cancelled then
        if job.isPre then
            if BG.__autoPreCo == job.co then BG.__autoPreCo = nil end
            if BG.__autoPreJob == job then BG.__autoPreJob = nil end
        end
        return false
    end
    return BG.AutoJobFinish(job)
end

function BG.AutoStartCo(job)
    if job.co and coroutine.status(job.co) ~= "dead" then return job.co end
    local co = coroutine.create(function()
        local ok, err = BG.AutoRunLoop(job)
        if not ok and err then BG.__lastAutoErr = tostring(err) end
    end)
    job.co = co
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysLimit[co] = 0.10
    if job.isPre then
        BG.__autoPreCo = co
        BG.__autoPreJob = job
    else
        BG.__autoCo = co
    end
    if BG.PumpArm then BG.PumpArm() end
    return co
end

function BG.AutoMakeJob(mode, cap, sig, srcSet, isPre)
    local sp = SpecRec()
    if not sp then return nil end
    local dual = (BG.OneHandMode and BG.OneHandMode()) and true or nil
    local srcEff = srcSet or ((mode == "dungeon") and AUTO_SRC_DG)
        or ((mode == "known") and AUTO_SRC_KNOWN)
        or ((mode == "dq") and AUTO_SRC_DQ) or nil
    local srcList = {}
    for k, v in pairs(srcEff or {}) do if v then srcList[#srcList + 1] = tostring(k) end end
    table.sort(srcList)
    local instSet = BG.AutoInstCopy()
    local instList = {}
    for k, v in pairs(instSet or {}) do if v then instList[#instList + 1] = tostring(k) end end
    table.sort(instList)
    local srcSig = table.concat(srcList, ",")
    local instSig = table.concat(instList, ",")
    local job = {
        mode = mode, cap = cap, sig = sig, isPre = isPre and true or false,
        cls = BG.cls, tspec = BG.tspec, sp = sp,
        mk = dual and "main-hand" or MainKey(sp), dual = dual, w = EffWeights(),
        shield = BG.OneHandOnly() or nil,
        oneOnly = BG.OneOnly() or nil,
        oneLock = BG.OneOnlyLock() or nil,
        instSet = instSet,
        srcSet = srcEff,
        srcSig = srcSig,
        cat = nil, total = 0, ci = 0,
        phase = 1, buckets = {}, cur = {}, usedQ = {},
        keys = ALL_SLOT_KEYS, ki = 1,
        uAt = {}, reqDone = {},
    }
    job.ctxKey = table.concat({
        tostring(job.cls), tostring(job.tspec), tostring(cap), srcSig, instSig,
        tostring(BG.ArmorMask()), tostring(dual and 1 or 0), tostring(job.shield and 1 or 0),
        tostring(job.oneOnly and 1 or 0), tostring(job.oneLock and 1 or 0),
        tostring(BG.LOOT_REV or 0), tostring(instSet and 1 or 0),
        tostring(BG.ProfWearSig and BG.ProfWearSig() or "")
    }, "|")
    return job
end

function BG.AutoPreResKeyFor(mode, cap, sig)
    local mk = (BG.__autoPreKeyMap)
    if not mk then mk = {}; BG.__autoPreKeyMap = mk end
    local capUse = (mode == "manual") and BG.GenLevel() or cap
    local srcPart = ""
    if mode == "manual" then
        local sl = {}
        for _, f in ipairs(FILTERS) do
            if BG.srcSet and BG.srcSet[f.id] then sl[#sl + 1] = f.id end
        end
        table.sort(sl)
        srcPart = "|s:" .. table.concat(sl, ",")
    end
    local kk = tostring(sig) .. "|" .. tostring(BG.LOOT_REV or 0) .. "|" .. tostring(capUse) .. srcPart
    local rk = mk[kk]
    if rk then return rk end
    local job = nil
    if mode == "manual" then
        local ss = {}
        for k, v in pairs(BG.srcSet or {}) do ss[k] = v end
        job = BG.AutoMakeJob("manual", capUse, sig, ss, true)
    else
        job = BG.AutoMakeJob(mode, capUse, sig, nil, true)
    end
    rk = job and BG.AutoResKey(job) or nil
    local n = 0
    for _ in pairs(mk) do n = n + 1 end
    if n > 48 then for k in pairs(mk) do mk[k] = nil end end
    if rk then mk[kk] = rk end
    return rk
end

function BG.AutoPreNextMode()
    if not BG.built then return nil end
    local cap = BG.AutoLevel()
    for _, m in ipairs({ "dungeon", "known", "dq" }) do
        local sig = AutoSig(m, cap)
        local rk = BG.AutoPreResKeyFor(m, cap, sig)
        if not (rk and BG.__autoResCache and BG.__autoResCache[rk]) then return m, cap end
    end
    local capM = BG.GenLevel()
    local sigM = AutoSig("manual", capM)
    local rkM = BG.AutoPreResKeyFor("manual", capM, sigM)
    if not (rkM and BG.__autoResCache and BG.__autoResCache[rkM]) then return "manual", capM end
    return nil, nil
end

function BG.AutoPreTick(t0, clk)
    if not clk or type(t0) ~= "number" or not BG.built then return end
    local preEnd = t0 + 0.62
    if BG.__autoCo or autoJob then return end
    if not ns.PageVisible(BG.page) or BG.InputBusy() then return end

    local pco = BG.__autoPreCo
    if pco and (not BG.__autoPreJob or BG.__autoPreJob.cancelled) then
        local pj = BG.__autoPreJob
        if pj then pj.cancelled = true end
        if coroutine.status(pco) ~= "dead" then coroutine.resume(pco) end
        ns.__ysLimit[pco] = nil
        ns.__ysT[pco] = nil
        BG.__noTipCo = BG.__noTipCo or {}
        BG.__noTipCo[pco] = nil
        BG.__autoPreCo = nil
        BG.__autoPreJob = nil
        pco = nil
    end

    if not pco or coroutine.status(pco) == "dead" then
        if pco then
            ns.__ysLimit[pco] = nil
            ns.__ysT[pco] = nil
            if BG.__noTipCo then BG.__noTipCo[pco] = nil end
        end
        BG.__autoPreCo = nil
        BG.__autoPreJob = nil
        local nextMode, nextCap = BG.AutoPreNextMode()
        if not nextMode then return end
        local sig = AutoSig(nextMode, nextCap)
        local job = nil
        if nextMode == "manual" then
            local ss = {}
            for k, v in pairs(BG.srcSet or {}) do ss[k] = v end
            job = BG.AutoMakeJob("manual", nextCap, sig, ss, true)
        else
            job = BG.AutoMakeJob(nextMode, nextCap, sig, nil, true)
        end
        if not job then return end
        local co = BG.AutoStartCo(job)
        pco = co
    end

    while pco and coroutine.status(pco) ~= "dead" do
        local nowP = debugprofilestop()
        if nowP >= preEnd then break end
        if not ns.PageVisible(BG.page) or BG.__autoCo then break end
        ns.__ysLimit[pco] = math.max(0.03, math.min(0.42, preEnd - nowP - 0.22))
        ns.__ysT[pco] = nowP
        local ok, err = coroutine.resume(pco)
        if not ok then BG.__lastAutoPreErr = tostring(err); break end
    end
    if pco and coroutine.status(pco) == "dead" then
        ns.__ysLimit[pco] = nil
        ns.__ysT[pco] = nil
        if BG.__noTipCo then BG.__noTipCo[pco] = nil end
        if BG.__autoPreCo == pco then BG.__autoPreCo = nil end
        BG.__autoPreJob = nil
    end
end

function BG.AutoPreBusy()
    if not BG.built or BG.__autoCo then return false end
    if not ns.PageVisible(BG.page) then return false end
    if BG.__autoPreCo and coroutine.status(BG.__autoPreCo) ~= "dead" then return true end
    return (BG.AutoPreNextMode() ~= nil)
end

local function AutoPump(jobId)
    local job = autoJob
    if not job or job.id ~= jobId then return end
    if not BG.AutoRunLoop then return end
    local co = job.co
    if not co or coroutine.status(co) == "dead" then
        co = coroutine.create(function() BG.AutoRunLoop(job) end)
        job.co = co
    end
    while coroutine.status(co) ~= "dead" do
        coroutine.resume(co)
    end
end


function BG.AutoInstCopy()
    if BG.instReady ~= true then return nil end
    local t = {}
    for k, v in pairs(BG.instSet) do
        if v then t[k] = true end
    end
    return t
end

local function AutoJobStart(mode, cap, sig, srcSet)
    BG.lootWait = nil
    if autoJob then AutoJobCancel() end
    autoJobSeq = autoJobSeq + 1
    local job = BG.AutoMakeJob(mode, cap, sig, srcSet, false)
    if not job then return end
    job.id = autoJobSeq
    autoJob = job
    BG.emptySeq = (BG.emptySeq or 0) + 1
    BG.PaintAutoProg(0)
    if type(BG.AutoStartCo) == "function" and type(CreateFrame) == "function" then
        BG.AutoStartCo(job)
    else
        AutoPump(autoJobSeq)
    end
end

function BG.AutoJobState()
    if not autoJob then return nil end
    return autoJob.mode, autoJob.phase, autoJob.ki, autoJob.ci, autoJob.total
end

function BG.RegenerateAuto(mode)
    if not mode then return end
    if not autoSnapsLoaded then LoadAutoSnaps() end
    local cap = BG.AutoLevel()
    local sig = AutoSig(mode, cap)
    if autoSnaps then autoSnaps[sig] = nil end
    local list = DB().autoSnaps
    if type(list) == "table" then
        local keep = {}
        for i = 1, #list do
            local e = list[i]
            if type(e) == "table" and e.sig ~= sig then keep[#keep + 1] = e end
        end
        DB().autoSnaps = keep
    end
    BG.autoPlan = mode
    BG.usingPlan = nil
    BG.autoStale = nil
    AutoJobCancel()
    BG.cur = {}
    BG.ench = {}
    BG.RequestRender()
    AutoJobStart(mode, cap, sig)
end

function BG.UseAutoPlan(mode)
    if not mode then return end
    BG.autoPlan = mode
    BG.usingPlan = nil
    AutoJobCancel()
    if not autoSnapsLoaded then LoadAutoSnaps() end
    local cap = BG.AutoLevel()
    local sig = AutoSig(mode, cap)
    local snap = autoSnaps[sig]
    if snap and type(snap.items) == "table" and next(snap.items) then
        snap.t = NowSec()
        BG.autoStale = nil
        BG.cur = CopyCur(snap.items)
        BG.ench = {}
        BG.RequestRender()
        return
    end
    local prk = (mode ~= "manual" and BG.AutoPreResKeyFor) and BG.AutoPreResKeyFor(mode, cap, sig) or nil
    local pr = prk and BG.__autoResCache and BG.__autoResCache[prk]
    if pr and type(pr.items) == "table" and next(pr.items) then
        BG.autoStale = nil
        BG.cur = CopyCur(pr.items)
        BG.ench = {}
        BG.RequestRender()
        return
    end
    local old = AutoStale(mode)
    BG.cur = old and CopyCur(old.items) or {}
    BG.ench = {}
    BG.autoStale = old and old.lv or nil
    BG.RequestRender()
    AutoJobStart(mode, cap, sig)
end

function BG.UseDefaultPlan()
    if type(BG.tspec) ~= "string" then
        local tk, nt
        for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
            if sr.role == "tank" then tk = tk or sr.key else nt = nt or sr.key end
            if BG.wRole ~= nil and sr.key == BG.wRole then BG.tspec = sr.key end
        end
        if type(BG.tspec) ~= "string" then
            BG.tspec = (BG.spec == "tank" and tk) or nt
        end
    end
    local list = type(BG.PresetList) == "function" and BG.PresetList() or {}
    local first = type(list) == "table" and list[1] or nil
    if type(first) == "table" then
        if first.guide and type(BG.UseGuidePlan) == "function" then
            if BG.UseGuidePlan(first) then return true end
        elseif first.fixed and type(BG.PreRaidPlan) == "function" then
            local ok, used = pcall(BG.UsePreRaid)
            if ok and used then return true end
        end
    end
    BG.UseAutoPlan("dungeon")
    return false
end

function BG.UseManualPlan()
    local p = ManualGet()
    if not p then return end
    if BG.usingPlan ~= p then
        BG.cur = {}
        BG.ench = {}
    end
    BG.usingPlan = p
    BG.autoPlan = nil
    BG._sweepFails = 0
    BG._sweepMiss = nil
    if not (autoJob and autoJob.mode == "manual") then AutoJobCancel() end
    BG.RequestRender()
end

function BG.UseBlankPlan()
    BG.autoPlan = nil
    BG.usingPlan = { blank = true }
    BG.cur = {}
    BG.ench = {}
    BG._sweepFails = 0
    BG._sweepMiss = nil
    AutoJobCancel()
    BG.RequestRender()
end

function BG.StartManualGen()
    if not SpecRec() then return end
    BG.lootWait = nil
    AUTO_BUDGET_MS = BG.GENSPEED.levels[BG.GenSpeed()].ms
    local ss = {}
    for k, v in pairs(BG.srcSet) do ss[k] = v end
    local old = ManualGet()
    AutoJobCancel()
    BG.autoPlan = nil
    BG.usingPlan = old
    BG.cur = {}
    BG.ench = {}
    BG.RequestRender()
    local cap = BG.GenLevel()
    if BG.AutoMakeJob and BG.AutoResKey then
        local tj = BG.AutoMakeJob("manual", cap, AutoSig("manual", cap), ss, true)
        local rk = tj and BG.AutoResKey(tj)
        local pr = rk and BG.__autoResCache and BG.__autoResCache[rk]
        if pr and type(pr.items) == "table" and next(pr.items) then
            local p = ManualPut(pr.items, BG.cls, BG.tspec, cap, ss)
            BG.usingPlan = p
            BG.autoStale = nil
            BG.PaintAutoProg(nil)
            BG.RequestRender()
            return
        end
    end
    AutoJobStart("manual", cap, AutoSig("manual", cap), ss)
end
end

local function PresetList()
    local out = {}
    local src = BG.AUTO_SRC or {}
    local gp = BG.GuidePlans and BG.GuidePlans() or nil
    local hasGuide = (type(gp) == "table" and #gp > 0)
    local __pr = nil
    if not hasGuide then
        __pr = BG.PreRaidPlan and BG.PreRaidPlan()
        if __pr then
            out[#out + 1] = { fixed = "preraid", lv = 60 }
        end
    end
    if _G.DF_DEBUG_PLAN then
        print("[BIS-PLAN] PresetList cls=" .. tostring(BG.cls) .. " tspec=" .. tostring(BG.tspec)
              .. " guideN=" .. tostring(type(gp) == "table" and #gp or -1))
    end
    if hasGuide then
        for i = 1, #gp do
            local g = gp[i]
            out[#out + 1] = { guide = g.id, gtab = g.tab, lv = 60,
                              gitems = g.items, gmissing = g.missing, genchs = g.enchs }
        end
    end
    local __lv = BG.AutoLevel()
    out[#out + 1] = { auto = "dungeon", lv = __lv, srcSet = src.dungeon }
    out[#out + 1] = { auto = "known", lv = __lv, srcSet = src.known }
    out[#out + 1] = { auto = "dq", lv = __lv, srcSet = src.dq }
    local mp = BG.ManualPlan()
    if mp then
        out[#out + 1] = { manual = true, type = L["手动过滤生成的BIS结果"],
                          srcSet = mp.srcSet or BG.srcSet }
    end
    return out
end
BG.PresetList = PresetList

function BG.PresetKey(pe)
    if type(pe) ~= "table" then return nil end
    if pe.auto then return "auto:" .. tostring(pe.auto) end
    if pe.fixed then return "fixed:" .. tostring(pe.fixed) end
    if pe.guide then return "guide:" .. tostring(pe.guide) .. "|" .. tostring(pe.gtab or "") end
    return nil
end

function BG.HiddenPresets()
    local s = DB()
    local hp = s.hiddenPresets
    if type(hp) ~= "table" then
        hp = {}
        s.hiddenPresets = hp
    end
    return hp
end

function BG.IsPeHidden(pe)
    if type(pe) ~= "table" then return false end
    if pe.manual then
        local mp = BG.ManualPlan and BG.ManualPlan() or nil
        return (mp and mp.hidden) and true or false
    end
    local k = BG.PresetKey(pe)
    if not k then return false end
    return BG.HiddenPresets()[k] and true or false
end

function BG.SetPeHidden(pe, hid)
    if type(pe) ~= "table" then return end
    if pe.manual then
        local mp = BG.ManualPlan and BG.ManualPlan() or nil
        if mp then if hid then mp.hidden = true else mp.hidden = nil end end
    else
        local k = BG.PresetKey(pe)
        if k then BG.HiddenPresets()[k] = hid and true or nil end
    end
end

local function PresetText(pe)
    if pe.guide then return pe.gtab end
    if pe.fixed then return L["团前"] end
    if pe.manual then return pe.type end
    if pe.auto then return format(L["%d级 自动方案"], pe.lv) end
    return pe.type
end

BG.CHIP_INK_SRC = {
    craft = { 0.95, 0.70, 0.38 }, quest = { 0.50, 0.80, 0.98 },
    boss = { 0.94, 0.52, 0.50 }, rare = { 0.76, 0.60, 0.96 },
    vendor = { 0.50, 0.84, 0.62 }, pvp = { 0.72, 0.30, 0.38 },
    other = { 0.70, 0.72, 0.76 },
}

function BG.HideSrcFanTray(ownerR)
    local tr = BG.__srcFanTray
    if not tr then return end
    if ownerR and tr.__ownerR ~= ownerR then return end
    tr.__ownerR = nil
    if tr:IsShown() then tr:Hide() end
end

function BG.ScheduleSrcFanHide()
    BG.__srcFanGen = (BG.__srcFanGen or 0) + 1
    local g = BG.__srcFanGen
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then
        BG.HideSrcFanTray()
        return
    end
    C_Timer.After(0.12, function()
        if g ~= BG.__srcFanGen then return end
        local tr = BG.__srcFanTray
        if not tr or not tr:IsShown() then return end
        local rok, onRow = pcall(function() return tr.__ownerR and tr.__ownerR:IsMouseOver() end)
        local tok, onTray = pcall(function() return tr:IsMouseOver() end)
        if not (rok and onRow) and not (tok and onTray) then
            tr.__ownerR = nil
            tr:Hide()
        end
    end)
end

function BG.EnsureSrcFanTray(r)
    local tr = BG.__srcFanTray
    if tr then return tr end
    local host = (r and r.GetParent and r:GetParent() and r:GetParent():GetParent() and r:GetParent():GetParent():GetParent()) or BG.statParent or UIParent
    if not host then return nil end
    tr = CreateFrame("Frame", nil, host, "BackdropTemplate")
    tr:SetSize(156, 48)
    tr:SetFrameLevel((host:GetFrameLevel() or 1) + 150)
    if tr.SetBackdropColor then tr:SetBackdropColor(0, 0, 0, 0) end
    if tr.SetBackdropBorderColor then tr:SetBackdropBorderColor(0, 0, 0, 0) end
    local builtBg = false
    if ns.hui and ns.hui.BuildRoundedBG then
        local base, border = ns.hui.BuildRoundedBG(tr, 6, ns.hui.layer.L1, "both", true, 1)
        builtBg = (base ~= nil)
        if ns.ForeverSkin and base then ns.ForeverSkin.Card(tr, base, border, nil, true) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard and tr.__dfLook then ns.ForeverSkin.WardrobeCard(tr) end
    end
    if not builtBg and tr.SetBackdrop then
        tr:SetBackdrop({
            bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        tr:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.065, 0.07, 0.09, 0.98))
        tr:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039, 0.95))
    end
    tr:EnableMouse(true)
    tr.chips = {}
    local chH = (ns.hui.ChipH and ns.hui.ChipH(13)) or 14.5
    for i = 1, 7 do
        local tc = ns.hui.MakeSolidChip(tr, tr:GetFrameLevel() + 2, chH)
        tc:SetHeight(chH)
        tc:EnableMouse(false)
        tr.chips[i] = tc
    end
    tr:SetScript("OnEnter", function()
        BG.__srcFanGen = (BG.__srcFanGen or 0) + 1
    end)
    tr:SetScript("OnLeave", function()
        BG.ScheduleSrcFanHide()
    end)
    tr:Hide()
    BG.__srcFanTray = tr
    return tr
end

function BG.ShowSrcFanTray(r)
    if not r or not r.__srcFanOn or not r:IsShown() then return end
    if BG.page and ns.PageVisible and not ns.PageVisible(BG.page) then return end
    local items = r.__srcFanItems
    if type(items) ~= "table" or #items == 0 then return end
    if not (ns.hui and ns.hui.MakeSolidChip and ns.hui.PaintSolidChip) then return end
    local tr = BG.EnsureSrcFanTray(r)
    if not tr then return end
    BG.__srcFanGen = (BG.__srcFanGen or 0) + 1
    local n = math.min(7, #items)
    local cols = math.min(4, n)
    local rowsN = math.ceil(n / 4)
    local tw = 16 + (cols - 1) * 36 + 32
    local th = rowsN * 21 + 6
    tr:SetSize(tw, th)
    local chH = (ns.hui.ChipH and ns.hui.ChipH(13)) or 14.5
    for i = 1, #tr.chips do
        local tc = tr.chips[i]
        if i <= n then
            local it = items[i]
            tc:SetHeight(chH)
            ns.hui.PaintSolidChip(tc, it.label, it.ink, 32, 11)
            local col = (i - 1) % 4
            local rowI = math.floor((i - 1) / 4)
            tc:ClearAllPoints()
            tc:SetPoint("TOPLEFT", tr, "TOPLEFT", 8 + col * 36, -(6 + rowI * 21))
            tc:Show()
        else
            tc:Hide()
        end
    end
    tr.__ownerR = r
    tr:ClearAllPoints()
    local trTh = th
    local placeAbove = false
    if BG.planScroll and r.GetBottom and BG.planScroll.GetBottom then
        local ok1, rb = pcall(r.GetBottom, r)
        local ok2, sb = pcall(BG.planScroll.GetBottom, BG.planScroll)
        if ok1 and ok2 and type(rb) == "number" and type(sb) == "number" and (rb - trTh - 4) < sb then
            placeAbove = true
        end
    end
    if placeAbove then
        tr:SetPoint("BOTTOMLEFT", r, "TOPLEFT", 0, 4)
    else
        tr:SetPoint("TOPLEFT", r, "BOTTOMLEFT", 0, -4)
    end
    tr:Show()
    if ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive() and ns.ForeverSkin.Refresh then
        ns.ForeverSkin.Refresh(tr)
    end
end

function BG.HookPlanRowFan(r)
    if not r or r.__fanHooked then return end
    r.__fanHooked = true
    if type(HookScript) == "function" then
        HookScript(r, "OnEnter", function(self)
            if self.__srcFanOn and self:IsShown() then
                BG.ShowSrcFanTray(self)
            end
        end)
        HookScript(r, "OnLeave", function(self)
            if BG.__srcFanTray and BG.__srcFanTray:IsShown() and BG.__srcFanTray.__ownerR == self then
                BG.ScheduleSrcFanHide()
            end
        end)
        HookScript(r, "OnHide", function(self)
            BG.HideSrcFanTray(self)
        end)
        HookScript(r, "OnClick", function()
            BG.HideSrcFanTray()
        end)
    end
    if BG.planScroll and not BG.__planFanScrollHooked and type(HookScript) == "function" then
        BG.__planFanScrollHooked = true
        HookScript(BG.planScroll, "OnMouseWheel", function()
            BG.HideSrcFanTray()
        end)
    end
end

function BG.PaintSrcChips(r, set)
    if not r then return end
    local cs = r.__srcChips
    if not cs then
        cs = {}
        r.__srcChips = cs
    end
    r.__srcFanOn = false
    r.__srcFanItems = nil
    if not set then
        for i = 1, #cs do
            if cs[i] and cs[i]:IsShown() then cs[i]:Hide() end
        end
        BG.HideSrcFanTray(r)
        return
    end
    if not (ns.hui and ns.hui.MakeSolidChip and ns.hui.PaintSolidChip) then return end
    local inks = BG.CHIP_INK_SRC
    local items = {}
    for _, f in ipairs(FILTERS) do
        if set[f.id] then
            items[#items + 1] = { label = f.label, ink = inks[f.id] or inks.other }
        end
    end
    local used = #items
    local chH = 14
    local baseLvl = (r:GetFrameLevel() or 1) + 3

    BG.HookPlanRowFan(r)

    if used == 0 then
        local c = cs[1]
        if not c then
            c = ns.hui.MakeSolidChip(r, baseLvl, chH13)
            c:EnableMouse(false)
            cs[1] = c
        end
        c:SetHeight(chH)
        ns.hui.PaintSolidChip(c, L["未选来源"], inks.other)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -24)
        c:SetFrameLevel(baseLvl + 1)
        c:Show()
        for i = 2, #cs do
            if cs[i] and cs[i]:IsShown() then cs[i]:Hide() end
        end
        BG.HideSrcFanTray(r)
        return
    end

    BG.HideSrcFanTray(r)
    for i = 1, #cs do
        if cs[i] then cs[i]:EnableMouse(false) end
    end

    if used < 5 then
        for i = 1, used do
            local it = items[i]
            local c = cs[i]
            if not c then
                c = ns.hui.MakeSolidChip(r, baseLvl, chH)
                c:EnableMouse(false)
                cs[i] = c
            end
            c:SetHeight(chH)
            ns.hui.PaintSolidChip(c, it.label, it.ink, 32, 11)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", r, "TOPLEFT", 8 + (i - 1) * 40, -24)
            c:SetFrameLevel(baseLvl + i)
            c:Show()
        end
    elseif used == 5 then
        for i = 1, 5 do
            local it = items[i]
            local c = cs[i]
            if not c then
                c = ns.hui.MakeSolidChip(r, baseLvl, chH)
                c:EnableMouse(false)
                cs[i] = c
            end
            c:SetHeight(chH)
            ns.hui.PaintSolidChip(c, it.label, it.ink, 32, 11)
            c:ClearAllPoints()
            if i == 5 then
                c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -24)
            else
                c:SetPoint("TOPLEFT", r, "TOPLEFT", 8 + (i - 1) * 40, -24)
            end
            c:SetFrameLevel(baseLvl + i)
            c:Show()
        end
    else
        r.__srcFanOn = true
        r.__srcFanItems = items
        local w = 30
        local pitch = (used == 6) and 32.4 or 27
        for i = 1, used do
            local c = cs[i]
            if not c then
                c = ns.hui.MakeSolidChip(r, baseLvl, chH)
                c:EnableMouse(false)
                cs[i] = c
            end
            local it = items[i]
            c:SetHeight(chH)
            ns.hui.PaintSolidChip(c, it.label, it.ink, w, 10)
            c:ClearAllPoints()
            if i == used then
                c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -24)
            else
                c:SetPoint("TOPLEFT", r, "TOPLEFT", 8 + (i - 1) * pitch, -24)
            end
            c:SetFrameLevel(baseLvl + i)
            c:Show()
        end
    end
    for i = used + 1, #cs do
        if cs[i]:IsShown() then cs[i]:Hide() end
    end
end

local function PlanChip(r)
    if r.chip then return r.chip end
    local c
    if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH then
        c = ns.hui.MakeSolidChip(r, (r:GetFrameLevel() or 0) + 2, ns.hui.ChipH(14))
        ns.hui.PaintSolidChip(c, L["预设"], BG.CHIP_INK_PRESET)
    else
        c = CreateFrame("Frame", nil, r)
        c:SetSize(29, 14)
        c.t = MakeFS(c, 14, C_WHITE, "CENTER")
        c.t:SetAllPoints(c)
        c.t:SetWordWrap(false)
        c.t:SetText(L["预设"])
    end
    c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -5)
    r.chip = c
    BG.chipW = c:GetWidth() or 30
    return c
end

function BG.FitPlanRows()
    local sc = BG.planScroll
    if not sc then return end
    local vh = sc:GetHeight()
    if type(vh) ~= "number" or vh <= 0 then return end
    local off = 0
    if sc.GetVerticalScroll then
        local ok, v = pcall(sc.GetVerticalScroll, sc)
        if ok and type(v) == "number" then off = v end
    end
    for _, r in ipairs(BG.planRows) do
        local full = r.__fillH
        if full and r.__on then
            local top = (r.__top or 0) - off
            if top >= vh - 0.5 or top + full <= 0.5 then
                if r:IsShown() then r:Hide() end
            else
                if not r:IsShown() then r:Show() end
                local h = full
                if top + h > vh then h = vh - top end
                if h < 12 then h = 12 end
                if math.abs((r:GetHeight() or 0) - h) > 0.5 then r:SetHeight(h) end
            end
        end
    end
end

local function PaintPlans()
    if BG.HideSrcFanTray then BG.HideSrcFanTray() end
    local __p0 = _G.DF_PROBE and debugprofilestop()
    local plans = PlansFor(BG.cls)
    if _G.DF_PROBE and __p0 then local __d = debugprofilestop() - __p0; if __d > (_G.DF_PROBE.plansForMax or 0) then _G.DF_PROBE.plansForMax = __d end end
    ns.__yslice()
    local rows = BG.planRows
    local y = 0
    local __p1 = _G.DF_PROBE and debugprofilestop()
    local presets = PresetList()
    if _G.DF_PROBE and __p1 then local __d = debugprofilestop() - __p1; if __d > (_G.DF_PROBE.presetMax or 0) then _G.DF_PROBE.presetMax = __d end end
    if type(presets) == "table" and #presets > N_PRESET then
        N_PRESET = #presets
        if BG.EnsurePlanRows then BG.EnsurePlanRows() end
        rows = BG.planRows or rows
    end
    ns.__yslice()
    ns.__yslice()
    for i = 1, N_PRESET do
        ns.__yslice()
        local r = rows[i]
        local pe = presets[i]
        if pe and not (BG.IsPeHidden and BG.IsPeHidden(pe)) then
            r:Show()
            local active
            if pe.auto then
                active = (BG.usingPlan == nil and BG.autoPlan == pe.auto)
            elseif pe.fixed then
                active = (BG.usingPlan ~= nil and BG.usingPlan.fixed == pe.fixed)
            elseif pe.guide then
                active = (BG.usingPlan ~= nil and BG.usingPlan.guide == pe.guide)
            else
                active = (BG.usingPlan ~= nil and BG.usingPlan.manual == true)
            end
            local chip = (pe.auto or pe.manual) and true or false
            local rh = chip and BG.PLAN_TALL or PLAN_H
            if r.__chipOn ~= chip or r.__h ~= rh then
                r.__chipOn = chip
                r.__h = rh
                r.__chipInit = nil
                r:SetHeight(rh)
                r.title:ClearAllPoints()
                if chip then
                    local __cc0 = _G.DF_PROBE and debugprofilestop()
                    local c = PlanChip(r)
                    c:SetSize(30, 14)
                    c:ClearAllPoints()
                    c:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -5)
                    c:Show()
                    if _G.DF_PROBE and __cc0 then local __d = debugprofilestop() - __cc0; if __d > (_G.DF_PROBE.planChipMax or 0) then _G.DF_PROBE.planChipMax = __d end end
                    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -5)
                    r.title:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -(c:GetWidth() or 30) - 32, 24)
                    r.dot:ClearAllPoints()
                    r.dot:SetSize(13, 13)
                    r.dot:SetPoint("RIGHT", c, "LEFT", -5, 0)
                    r.__dotGbP = nil
                else
                    if r.chip then r.chip:Hide() end
                    r.dot:ClearAllPoints()
                    r.dot:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -(8 + (BG.chipW or 29) / 2 - 7), 7)
                    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -2)
                    r.title:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 8, 2)
                    r.title:SetPoint("RIGHT", r, "RIGHT", -30, 0)
                end
                r.title:SetWordWrap(false)
                r.title:SetJustifyH("LEFT")
                r.title:SetJustifyV("MIDDLE")
            end
            local gb = r.guideBtn
            if pe.fixed or pe.guide then
                if not gb then
                    gb = NewButton(r, L["查看详情"], 64, 18, 12)
                    gb:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -6, 5)
                    gb:SetFrameLevel((r:GetFrameLevel() or 0) + 3)
                    SetButtonSelected(gb, false)
                    r.guideBtn = gb
                end
                gb.__gbPeData = pe
                if gb.__gbClickV2 ~= true then
                    gb:SetScript("OnClick", function(self)
                        local peCur = self.__gbPeData
                        if not peCur then return end
                        if peCur.guide and BG.OpenGuidePlan then
                            BG.OpenGuidePlan(peCur)
                        else
                            BG.OpenPreraidGuide()
                        end
                    end)
                    gb.__gbClickV2 = true
                end
                if r.__gbShown ~= true then gb:Show(); r.__gbShown = true end
                if r.__dotGbP ~= true then
                    r.dot:ClearAllPoints()
                    r.dot:SetPoint("RIGHT", gb, "LEFT", -6, 0)
                    r.__dotGbP = true
                end
            elseif gb and gb.__gbVis ~= false then
                gb:Hide()
                r.__gbShown = false
            end
            local __pt0 = _G.DF_PROBE and debugprofilestop()
            local short, full = PresetText(pe)
            if r.__titleSig ~= tostring(full) .. "\1" .. tostring(short) then
                local chosen = full or short
                r.title:SetText(chosen)
                if full and (r.title:GetStringWidth() or 0) > 132 then
                    chosen = short
                    r.title:SetText(short)
                end
                r.__titleSig = tostring(full) .. "\1" .. tostring(short)
                r.__chosenT = chosen
            elseif r.title:GetText() ~= r.__chosenT then
                r.title:SetText(r.__chosenT)
            end
            if _G.DF_PROBE and __pt0 then local __d = debugprofilestop() - __pt0; if __d > (_G.DF_PROBE.planTextMax or 0) then _G.DF_PROBE.planTextMax = __d end end
            local __pc0 = _G.DF_PROBE and debugprofilestop()
            local wantSrcSet = chip and pe.srcSet or nil
            local srcSig = ""
            if wantSrcSet then
                local flags = {}
                for _, f in ipairs(FILTERS) do flags[#flags + 1] = wantSrcSet[f.id] and "1" or "0" end
                srcSig = table.concat(flags)
            end
            if r.__chipInit ~= true or r.__lastChipSig ~= srcSig then
                BG.PaintSrcChips(r, chip and pe.srcSet or nil)
                r.__chipInit = true
                r.__lastChipSig = srcSig
            end
            if _G.DF_PROBE and __pc0 then local __d = debugprofilestop() - __pc0; if __d > (_G.DF_PROBE.planChipsMax or 0) then _G.DF_PROBE.planChipsMax = __d end end
            r.dot:SetShown(active)
            r.__plan = nil
            r.__vol = nil
            r.__spec = nil
            r.__tspec = nil
            r.__key = nil
            r.__side = nil
            r.__auto = pe.auto
            r.__manual = pe.manual
            r.__fixed = pe.fixed
            r.__guide = pe
            r.__sel = active
            if r.__huiCard then
                ns.hui.HuiCardState(r, (active or r:IsMouseOver()) and "hover" or "norm")
            end
            if r.__lastActC ~= active then
                r.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(active and C_GOLD or C_TEXT)))
                r.__lastActC = active
            end
            r.__on = true
            r.__top = y
            r.__fillH = rh
            if r.__planY ~= y then
                r:SetPoint("TOPLEFT", BG.planChild, "TOPLEFT", 0, -y)
                r:SetPoint("RIGHT", BG.planChild, "RIGHT", 0, 0)
                r.__planY = y
            end
            y = y + rh + 2
        else
            r:Hide()
            r.__on = nil
            r.__key = nil
            r.__auto = nil
            r.__manual = nil
            r.__fixed = nil
        end
    end
    local shown = 0
    for _, p in ipairs(plans) do
        if shown >= N_USER then break end
        if not p.hidden and (p.tspec == nil or p.tspec == BG.tspec) then
            shown = shown + 1
            ns.__yslice()
            local r = rows[N_PRESET + shown]
            if not r:IsShown() then r:Show() end
            r.title:SetText(p.name)
            r.title:SetShown(not r.__renaming)
            BG.PaintSrcChips(r, nil)
            local active = p == BG.usingPlan
            r.dot:SetShown(false)
            r.__sel = active
            if r.__huiCard then
                ns.hui.HuiCardState(r, (active or r:IsMouseOver()) and "hover" or "norm")
            end
            r.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(active and C_GOLD or C_TEXT)))
            r.__plan = p
            r.__vol = nil
            r.__key = nil
            r.__on = true
            r.__top = y
            r.__fillH = PLAN_H
            r:SetPoint("TOPLEFT", BG.planChild, "TOPLEFT", 0, -y)
            r:SetPoint("RIGHT", BG.planChild, "RIGHT", 0, 0)
            y = y + PLAN_H + 2
        end
    end
    for i = shown + 1, N_USER do
        local r0 = rows[N_PRESET + i]
        if r0:IsShown() then r0:Hide() end
        r0.__plan = nil
        r0.__on = nil
    end
    if BG.regenBtn then
        local showRegen = (BG.usingPlan == nil and type(BG.autoPlan) == "string")
        BG.regenBtn:SetShown(showRegen)
        if BG.LayoutGenButtons then BG.LayoutGenButtons(showRegen) end
    end
    local br = rows[N_PRESET + N_USER + 1]
    br:Show()
    br.title:SetText(L["添加空白面板"])
    BG.PaintSrcChips(br, nil)
    local bact = BG.usingPlan ~= nil and BG.usingPlan.blank == true
    br.dot:SetShown(bact)
    br.__sel = bact
    if br.__huiCard then
        ns.hui.HuiCardState(br, (bact or br:IsMouseOver()) and "hover" or "norm")
    end
    br.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(bact and C_GOLD or C_TEXT)))
    br.__plan = nil
    br.__vol = nil
    br.__key = nil
    br.__blank = true
    br.__on = true
    br.__top = y
    br.__fillH = PLAN_H
    br:SetPoint("TOPLEFT", BG.planChild, "TOPLEFT", 0, -y)
    br:SetPoint("RIGHT", BG.planChild, "RIGHT", 0, 0)
    y = y + PLAN_H + 2
    if BG.manageBtn then
        SetButtonSelected(BG.manageBtn, (BG.planMgrPop and BG.planMgrPop:IsShown()) and true or false)
    end
    BG.planChild:SetHeight(y + 6)
    if BG.planScroll and BG.planScroll.GetVerticalScroll then
        local mx = math.max(0, y + 6 - (BG.planScroll:GetHeight() or 0))
        local ok, v = pcall(BG.planScroll.GetVerticalScroll, BG.planScroll)
        if ok and type(v) == "number" and v > mx then BG.planScroll:SetVerticalScroll(mx) end
    end
    BG.FitPlanRows()
    if BG.planBar then BG.planBar.Update() end
end

local FillBwRow

BG.ROW_PITCH = ROW_H + 2
BG.POOL_MAX = 120
BG.POOL_MIN = 10

function BG.BwVirtualOn()
    local db = DB()
    return not (type(db) == "table" and db.bisPool120)
end

function BG.BwPoolSize()
    if not BG.BwVirtualOn() then return BG.POOL_MAX end
    local sc = BG.bwScroll
    local h = sc and sc.GetHeight and sc:GetHeight()
    if type(h) ~= "number" or h <= 0 then h = 720 end
    local n = math.ceil(h / BG.ROW_PITCH) + 3
    if n < BG.POOL_MIN then n = BG.POOL_MIN end
    if n > BG.POOL_MAX then n = BG.POOL_MAX end
    return n
end

function BG.EnsureRowDetBt(r)
    if r.detBt then return r.detBt end
        r.detBt = NewButton(r, L["查看详情"], 32, 32, 11)
        r.detBt:SetPushedTextOffset(0, 0)
        r.detBt:SetFrameLevel((r:GetFrameLevel() or 0) + 6)
        SetButtonSelected(r.detBt, false)
        local dbbg = r.detBt:CreateTexture(nil, "BORDER")
        dbbg:SetAllPoints()
        dbbg:SetColorTexture(0, 0, 0, 0.80)
        r.detBt.__bg = dbbg
        local dfs = r.detBt:GetFontString()
        if dfs then
            dfs:SetPoint("CENTER", 0, 0)
            dfs:SetSize(30, 30)
            dfs:SetJustifyH("CENTER")
            dfs:SetJustifyV("MIDDLE")
            dfs:SetWordWrap(true)
            dfs:SetTextColor(1, 1, 1, 1)
        end
        r.detBt:SetAllPoints(r.icon)
        r.detBt:Hide()
        r.detBt:SetScript("OnClick", function()
            local row = r.__row
            if not row then return end
            ns.PlaySound(1)
            if r.__detQid then
                BG.JumpSearch(r.__detQid, "quest")
            else
                BG.JumpSearch(row.item, "item")
            end
        end)
        r.detBt:SetScript("OnEnter", function()
            local row = r.__row
            if row then
                local st = row.cat and CatSrcText(row.item) or SrcText(row.src)
                ItemTip(r, row.item, st ~= "" and { st } or nil)
            end
        end)
        r.detBt:SetScript("OnLeave", function()
            if not (r.IsMouseOver and r:IsMouseOver()) then r.detBt:Hide() end
        end)
    return r.detBt
end

function BG.BindBwWindow(first)
    local rows = BG.bwRows
    local child = BG.bwChild
    if not (rows and child) then return end
    local list = BG.bwList or {}
    local n = #rows
    if first < 1 then first = 1 end
    if #list > 0 then
        local maxFirst = #list - n + 1
        if maxFirst < 1 then maxFirst = 1 end
        if first > maxFirst then first = maxFirst end
    end
    local pitch = BG.ROW_PITCH
    for k = 1, n do
        if k % 8 == 1 then ns.__yslice() end
        local r = rows[k]
        local idx = first + k - 1
        local row = list[idx]
        if row then
            local vtop = (idx - 1) * pitch
            if (not r.__active) or r.__vtop ~= vtop then
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -vtop)
                r:SetPoint("RIGHT", child, "RIGHT", 0, 0)
            end
            if r.__idx ~= idx or r.__row ~= row then r.__painted = false end
            r.__active = true
            r.__row = row
            r.__idx = idx
            r.__vtop = vtop
            r.__vh = ROW_H
        else
            if r.__active or r.__idx ~= nil then r:Hide() end
            r.__active = false
            r.__row = nil
            r.__idx = nil
            r.__painted = false
        end
    end
    if #list == 0 and BG.sel and rows[1] then
        local r = rows[1]
        if r.__idx ~= 0 or r.__row ~= nil then r.__painted = false end
        r.__active = true
        r.__row = nil
        r.__idx = 0
        r.__vtop = 0
        r.__vh = ROW_H
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
        r:SetPoint("RIGHT", child, "RIGHT", 0, 0)
    end
    BG.bwFirst = first
end

local function CullBwRows()
    local sc = BG.bwScroll
    if not (sc and sc.GetTop) then return end
    local gt = sc:GetTop()
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(gt) ~= "number" or type(viewH) ~= "number" or viewH <= 0 then
        if BG.BwVirtualOn() then BG.BindBwWindow(1) end
        for _, r in ipairs(BG.bwRows or {}) do
            if r.__active then
                if not r.__painted then local __f0 = debugprofilestop(); FillBwRow(r); if ns.__yslice then ns.__yslice() end; if _G.DF_PROBE then local __fd = debugprofilestop() - __f0; if __fd > (_G.DF_PROBE.fillMax or 0) then _G.DF_PROBE.fillMax = __fd end end end
                r:Show()
            else
                r:Hide()
            end
        end
        if BG.needNames or BG.needScores then BG.ScheduleSweep() end
        return
    end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    if BG.BwVirtualOn() then
        local first = math.floor(v / BG.ROW_PITCH) + 1
        if first < 1 then first = 1 end
        local cnt = #(BG.bwList or {})
        if cnt > 0 then
            local maxFirst = cnt - #(BG.bwRows or {}) + 1
            if maxFirst < 1 then maxFirst = 1 end
            if first > maxFirst then first = maxFirst end
        end
        if first ~= BG.bwFirst then BG.BindBwWindow(first) end
    end
    local vTop, vBot = v - viewH - 2, v + viewH * 2 + 2
    local __cIdx = 0
    for _, r in ipairs(BG.bwRows or {}) do
        __cIdx = __cIdx + 1
        ns.__yslice()
        if not r.__active then
            r:Hide()
        else
            local cy = r.__vtop
            if type(cy) == "number" then
                local ch = r.__vh or ROW_H
                if (cy + ch) > vTop and cy < vBot then
                    if not r.__painted then local __f0 = debugprofilestop(); FillBwRow(r); if ns.__yslice then ns.__yslice() end; if _G.DF_PROBE then local __fd = debugprofilestop() - __f0; if __fd > (_G.DF_PROBE.fillMax or 0) then _G.DF_PROBE.fillMax = __fd end end end
                    r:Show()
                else
                    r:Hide()
                end
            end
        end
    end
    if BG.needNames or BG.needScores then BG.ScheduleSweep() end
end

function BG.FitCandidate(r, native)
    if BG.EnsureRowBadges then BG.EnsureRowBadges(r) end
    if not native and not r.__dfFitted then return end
    r.__dfFitted = native
    local room = r:GetParent():GetWidth() - 46
    local scoreW = 62
    if native then
        if r.chip2:IsShown() then scoreW = math.max(scoreW, r.chip2.lab:GetStringWidth()+8) end
        if r.chipCur:IsShown() then scoreW = math.max(scoreW, r.chipCur.lab:GetStringWidth()+8) end
        scoreW = math.min(90, math.ceil(scoreW))
    end
    r.chip2:SetWidth(scoreW)
    r.chipCur:SetWidth(scoreW)
    r.chip2:SetPoint("RIGHT",r,"RIGHT",-6,native and 9 or 7)
    r.chipCur:SetPoint("RIGHT",r,"RIGHT",-6,native and -9 or -7)
    r.wishBt:SetPoint("RIGHT",r,"RIGHT",-scoreW-10,0)
    r.chip3:ClearAllPoints()
    r.ownTag:ClearAllPoints()
    if native then
        local right = (r.chip2:IsShown() or r.chipCur:IsShown() or r.wishBt:IsShown()) and scoreW+10 or 6
        if r.wishBt:IsShown() then right = right+26 end
        ns.ForeverSkin.FitLabel(r.name,room-right,14,12)
        r.chip3:SetPoint("TOPRIGHT",r,"TOPRIGHT",-right,-26)
        if r.chip3:IsShown() then right = right + r.chip3:GetWidth() + 5 end
        r.ownTag:SetPoint("TOPRIGHT",r,"TOPRIGHT",-right,-27)
        if r.ownTag:IsShown() then right = right + r.ownTag:GetStringWidth() + 5 end
        r.src:SetPoint("RIGHT",r,"RIGHT",-right,0)
    else
        r.name:SetWidth(100)
        local path, size, flags = r.name:GetFont()
        if size ~= 14 then r.name:SetFont(path,14,flags or "") end
        r.chip3:SetPoint("LEFT",r.name,"RIGHT",6,0)
        r.ownTag:SetPoint("LEFT",r.chip3:IsShown() and r.chip3 or r.name,"RIGHT",6,0)
        r.src:SetPoint("RIGHT",r,"RIGHT",-92,0)
    end
end

function BG.FitEnchantment(r,native)
    if native then
        local room = r:GetParent():GetWidth() - 16
        local level = r.lvl:GetStringWidth()
        ns.ForeverSkin.FitLabel(r.name,room - (level>0 and level+8 or 0),14,12)
        r.note:SetWidth(room)
    else
        local path, size, flags = r.name:GetFont()
        if size ~= 14 then r.name:SetFont(path,14,flags or "") end
        r.name:SetWidth(0)
        r.note:SetWidth(230)
    end
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        for _, c in pairs(BG.dollCells or {}) do BG.FitSlot(c,native) end
        for _, r in ipairs(BG.enchRows or {}) do BG.FitEnchantment(r,native) end
        for _, r in ipairs(BG.bwRows or {}) do
            if r.__painted or r.__dfFitted then BG.FitCandidate(r,native) end
        end
    end)
end

function BG.BindEnchWindow(first)
    local rows = BG.enchRows
    local list = BG.enchList or {}
    local sp = BG.enchSp or SpecRec()
    local dk = BG.enchDk
    local cap = BG.enchCap
    local n = #rows
    if first == nil then first = BG.enchFirst or 1 end
    if first < 1 then first = 1 end
    if #list > 0 then
        local maxFirst = #list - n + 1
        if maxFirst < 1 then maxFirst = 1 end
        if first > maxFirst then first = maxFirst end
    end
    BG.enchFirst = first
    local capLv = nil
    if BG.usingPlan then capLv = BG.usingPlan.vol end
    for k = 1, n do
        ns.__yslice()
        local r = rows[k]
        local e = list[first + k - 1]
        if e then
            local absY = (first + k - 2) * 38
            r.__ench = e
            r.__enchOn = true
            r.__vtop = absY
            r.__vh = 36
            local over = cap and e.req and e.req > cap
            r.name:SetText(EnchLabel(e))
            if e.item then
                r.lvl:SetText(e.req and format(L["%d 级可用"], e.req) or "")
            else
                r.lvl:SetText(e.lvl and format(L["附魔 %d"], e.lvl) or "")
            end
            r.note:SetText(e.eff or "")
            if ns.ForeverSkin and ns.ForeverSkin.IsActive() then BG.FitEnchantment(r,true) end
            r.note:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(over and C_DIM or C_TEXT)))
            local sel = CurEnch(sp, dk, capLv) == EnchToken(e)
            r.__sel = sel
            if r.__huiCard then
                ns.hui.HuiCardState(r, (sel or r:IsMouseOver()) and "hover" or "norm")
            end
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(over and not sel and C_DIM or (sel and C_GOLD or C_TEXT))))
            r:SetPoint("TOPLEFT", BG.enchChild, "TOPLEFT", 0, -absY)
            r:SetPoint("RIGHT", BG.enchChild, "RIGHT", 0, 0)
            r:Show()
        else
            r.__ench = nil
            r.__enchOn = false
            r:Hide()
        end
    end
end

local function CullEnchRows()
    local sc = BG.enchScroll
    if not (sc and sc.GetTop) then return end
    local gt = sc:GetTop()
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(gt) ~= "number" or type(viewH) ~= "number" or viewH <= 0 then
        for _, r in ipairs(BG.enchRows or {}) do
            if r.__enchOn then r:Show() else r:Hide() end
        end
        return
    end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    local nRows = #(BG.enchRows or {})
    local list = BG.enchList or {}
    if nRows > 0 and #list > 0 and BG.BindEnchWindow then
        local first = math.floor(v / 38) + 1
        if first < 1 then first = 1 end
        local maxFirst = #list - nRows + 1
        if maxFirst < 1 then maxFirst = 1 end
        if first > maxFirst then first = maxFirst end
        if first ~= BG.enchFirst then BG.BindEnchWindow(first) end
    end
    for _, r in ipairs(BG.enchRows or {}) do
        if not r.__enchOn then
            r:Hide()
        else
            r:Show()
        end
    end
end

local function ScanOwned()
    local t = {}
    for slot = 1, 19 do
        local id = GetInventoryItemID and GetInventoryItemID("player", slot)
        if id and id > 0 then t[id] = true end
    end
    local BC = ns.BagCache
    if BC and type(BC.Slots) == "function" then
        local okS, snap = pcall(BC.Slots)
        if okS and type(snap) == "table" and type(snap.list) == "table" then
            for _, it in ipairs(snap.list) do
                local iid = type(it) == "table" and it.itemID or nil
                if type(iid) == "number" and iid > 0 and not (ns.IsSecretOrBlocked and ns.IsSecretOrBlocked(iid)) then
                    t[iid] = true
                end
            end
            return t
        end
    end
    for bag = 0, 11 do
        for s = 1, 32 do
            local iid
            if C_Container and C_Container.GetContainerItemInfo then
                local ok, ci = pcall(C_Container.GetContainerItemInfo, bag, s)
                if ok and type(ci) == "table" then iid = ci.itemID end
            elseif GetContainerItemInfo then
                local ok, id = pcall(GetContainerItemInfo, bag, s)
                if ok and type(id) == "number" then iid = id end
            end
            if iid and iid > 0 then t[iid] = true end
        end
    end
    return t
end

ns.GearBisOwnedDrop = function() BG.__ownedCache = nil end
local function dropOwnedCache()
    if ns.GearBisOwnedDrop then ns.GearBisOwnedDrop() end
end
if ns.BagBus and type(ns.BagBus.OnChanged) == "function" then
    ns.BagBus.OnChanged("BisUI.owned", dropOwnedCache)
else
    ns.EvtPool = ns.EvtPool or {}
    if not ns.EvtPool.bisOwned then
        ns.EvtPool.bisOwned = CreateFrame("Frame")
        ns.EvtPool.bisOwned:RegisterEvent("BAG_UPDATE_DELAYED")
        ns.EvtPool.bisOwned:SetScript("OnEvent", dropOwnedCache)
    end
end
if ns.EvtBus and type(ns.EvtBus.Register) == "function" then
    ns.EvtBus.Register("PLAYER_EQUIPMENT_CHANGED", "BisUI.owned", dropOwnedCache, { mode = "now" })
end
function BG.Owned()
    if BG.__ownedCache then return BG.__ownedCache end
    BG.__ownedCache = ScanOwned()
    return BG.__ownedCache
end
local CHIP_WISH_BG = { 0.78, 0.60, 0.10, 1 }
local CHIP_UP_BG = { 0.16, 0.52, 0.26, 1 }
local CHIP_DOWN_BG = { 0.36, 0.39, 0.44, 1 }
local CHIP_BOE_BG = { 0.18, 0.45, 0.66, 1 }

local __boeCache = {}
local function BindOnEquip(id)
    if __boeCache[id] ~= nil then return __boeCache[id] end
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) ~= "function" then return nil end
    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, id)
    end
    local ok, name = pcall(fn, id)
    if not ok or name == nil then return nil end
    local bind = select(15, pcall(fn, id))
    if bind == nil then return nil end
    __boeCache[id] = (bind == 2)
    local v = __boeCache[id]
    BG.__boeCacheN = (BG.__boeCacheN or 0) + 1
    if BG.__boeCacheN > 4000 then
        for k in pairs(__boeCache) do __boeCache[k] = nil end
        BG.__boeCacheN = 0
    end
    return v
end

local function ChipSet(b, text, col, rightOf)
    b.lab:SetText(text)
    DG.BadgeTint(b, col)
    b:ClearAllPoints()
    if rightOf then
        b:SetPoint("RIGHT", rightOf, "LEFT", -4, 0)
    else
        b:SetPoint("TOPRIGHT", b:GetParent(), "TOPRIGHT", -6, -4)
    end
    b:SetWidth((b.lab:GetStringWidth() or 20) + DG.Q_BADGE_PAD * 2)
    b:Show()
end

function BG.EnsureRowBadges(r)
    if r.chip2 and r.chipCur and r.chip3 then return end
    if not r.chip2 then
            r.chip2 = DG.MakeBadge(r)
            r.chip2:SetFrameLevel(r:GetFrameLevel() + 2)
            r.chip2:SetSize(62, 14)
            r.chip2:SetPoint("RIGHT", r, "RIGHT", -6, 7)
            r.chip2:Hide()
    end
    if not r.chipCur then
        if ns.__yslice then ns.__yslice() end
            r.chipCur = DG.MakeBadge(r)
            r.chipCur:SetFrameLevel(r:GetFrameLevel() + 2)
            r.chipCur:SetSize(62, 14)
            r.chipCur:SetPoint("RIGHT", r, "RIGHT", -6, -7)
            r.chipCur:Hide()
    end
    if not r.chip3 then
        if ns.__yslice then ns.__yslice() end
            r.chip3 = DG.MakeBadge(r)
            r.chip3:SetFrameLevel(r:GetFrameLevel() + 2)
            r.chip3:SetPoint("LEFT", r.name, "RIGHT", 6, 0)
            r.chip3:Hide()
    end
end

function BG.ChipFixed(b, text, col)
    b.lab:SetText(text)
    DG.BadgeTint(b, col)
    b:SetWidth(62)
    b:Show()
end

function BG.FcVis(w, on)
    if not w then return end
    local want = on and true or false
    local cur = w.__fcVis
    if cur == nil then
        cur = w:IsShown() and true or false
    end
    if cur ~= want then
        if want then w:Show() else w:Hide() end
        w.__fcVis = want
    end
end

function BG.FcText(fs, txt)
    if not fs then return end
    local t = txt or ""
    if fs.__fcTxt ~= t then
        fs:SetText(t)
        fs.__fcTxt = t
    end
end

function BG.ChipFixedIf(b, txt, col)
    if not txt then BG.FcVis(b, false); return end
    if b.__fcChipTxt ~= txt or b.__fcChipCol ~= col then
        b.lab:SetText(txt)
        DG.BadgeTint(b, col)
        b.__fcChipTxt = txt
        b.__fcChipCol = col
        b.lab.__fcTxt = txt
    end
    if not b.__fcW62 then b:SetWidth(62); b.__fcW62 = true end
    BG.FcVis(b, true)
end

function FillBwRow(r)
    GearSrcReady()
    if BG.EnsureRowBadges then BG.EnsureRowBadges(r) end
    local row = r.__row
    if r.__huiCard then ns.hui.HuiCardState(r, "norm") end
    if not row then
        if r.icon.__fcTex ~= "" then r.icon:SetTexture(""); r.icon.__fcTex = "" end
        if r.icon.__fcRingQ ~= -1 then if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(r.icon, nil) end; r.icon.__fcRingQ = -1 end
        local nt = BG.offLocked and L["副手已锁定"] or L["这个筛选下没有条目"]
        local st = BG.offLocked and L["主手为双手武器，副手不再装备"] or ""
        BG.FcText(r.name, nt)
        BG.FcText(r.src, st)
        if r.name.__fcQ ~= -2 then r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM))); r.name.__fcQ = -2 end
        BG.FcVis(r.eqTag, false)
        BG.FcVis(r.ownTag, false)
        BG.FcVis(r.sideTag, false)
        BG.FcVis(r.stTag, false)
        BG.FcVis(r.stTag2, false)
        BG.FcVis(r.chip, false)
        BG.FcVis(r.chip2, false)
        BG.FcVis(r.chip3, false)
        BG.FcVis(r.chipCur, false)
        BG.FcVis(r.wishBt, false)
        BG.FcVis(r.detBt, false)
        r.__detQid = nil
        r.__nmMiss = nil
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() and r.__fcFitKey ~= "empty" then
            BG.FitCandidate(r, true)
            r.__fcFitKey = "empty"
        end
        r.__painted = true
        return
    end
    local sp = SpecRec()
    local qv = ItemQuality(sp, row.item, row.q)
    local ic = ItemIcon(row.item)
    if r.icon.__fcTex ~= ic then r.icon:SetTexture(ic); r.icon.__fcTex = ic end
    local qkey = qv or -1
    if r.icon.__fcRingQ ~= qkey then
        if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(r.icon, { ns.hui.QColor(qv) }) end
        r.icon.__fcRingQ = qkey
    end
    local nm, okn = DG.ItemName(row.item)
    if not okn then
        BG.needNames = true
        DG.RequestItem(row.item)
        local rn = row.name
        if type(rn) == "string" and rn ~= "" and rn ~= L["暂时没有客户端数据"] then
            nm = rn
        else
            nm = (SLOT_NAMES and BG.sel and SLOT_NAMES[BG.sel]) or nm
        end
    end
    r.__nmMiss = (not okn) or nil
    BG.FcText(r.name, nm)
    if r.name.__fcQ ~= qkey then
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(QColor(qv))))
        r.name.__fcQ = qkey
    end
    local st = row.cat and CatSrcText(row.item) or SrcText(row.src)
    r.__detQid = nil
    local qid = nil
    if row.src and row.src.t == "quest" and row.src.q then
        qid = tonumber(row.src.q)
    elseif row.cat and CatKind(row.item) == "quest" then
        qid = ns.GearSrcQ and ns.GearSrcQ[row.item] or nil
    end
    if qid then
        local qn, qok = DG.QuestName(qid)
        if not qok then BG.needNames = true; r.__nmMiss = true end
        if row.cat and qok then st = L["任务奖励"] .. " · " .. qn end
        r.__detQid = qid
    end
    BG.FcVis(r.detBt, false)
    BG.FcText(r.src, st)
    if r.src.__fcCol ~= "g" then r.src:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY))); r.src.__fcCol = "g" end
    BG.FcVis(r.eqTag, false)
    BG.FcVis(r.sideTag, false)
    BG.FcVis(r.stTag, false)
    BG.FcVis(r.stTag2, false)
    BG.FcVis(r.chip, false)
    local isPlan = BG.baseId and row.item == BG.baseId
    local isEq = BG.wornId and row.item == BG.wornId
    local isOwn = BG.owned ~= nil and BG.owned[row.item] ~= nil
    local rsc = row.score
    if not BG.__NEUT_C then BG.__NEUT_C = { 0.55, 0.57, 0.62, 1 } end
    local neut = BG.__NEUT_C

    local ct1, cc1 = nil, nil
    if isEq then
        ct1, cc1 = L["已装备"], CHIP_UP_BG
    elseif BG.wornScore and BG.wornScore > 0 and rsc then
        local p = (rsc / BG.wornScore - 1) * 100
        local pt = (p > 0.5 or p < -0.5) and format("%+d%%", p) or L["—"]
        ct1 = L["当前"] .. " " .. pt
        cc1 = (p > 0.5) and CHIP_UP_BG or ((p < -0.5) and CHIP_DOWN_BG or neut)
    end
    if ns.__yslice then ns.__yslice() end
    BG.ChipFixedIf(r.chipCur, ct1, cc1)

    local ct2, cc2 = nil, nil
    if isPlan then
        ct2, cc2 = L["方案中"], CHIP_WISH_BG
    elseif BG.baseScore and BG.baseScore > 0 and rsc then
        local p = (rsc / BG.baseScore - 1) * 100
        local pt = (p > 0.5 or p < -0.5) and format("%+d%%", p) or L["—"]
        ct2 = L["配装"] .. " " .. pt
        cc2 = (p > 0.5) and CHIP_UP_BG or ((p < -0.5) and CHIP_DOWN_BG or neut)
    end
    BG.ChipFixedIf(r.chip2, ct2, cc2)

    if ns.__yslice then ns.__yslice() end
    local boe = BindOnEquip(row.item)
    if boe == nil then
        BG.needNames = true
        r.__nmMiss = true
        DG.RequestItem(row.item)
        BG.FcVis(r.chip3, false)
    elseif boe then
        local t3 = L["装绑"]
        if r.chip3.__fcTxt3 ~= t3 then
            ChipSet(r.chip3, L["装绑"], CHIP_BOE_BG, nil)
            r.chip3:ClearAllPoints()
            r.chip3:SetPoint("LEFT", r.name, "RIGHT", 6, 0)
            r.chip3.__fcTxt3 = t3
            r.chip3.lab.__fcTxt = t3
            r.chip3.__fcVis = true
        end
        BG.FcVis(r.chip3, true)
    else
        BG.FcVis(r.chip3, false)
    end
    local ownShow = (isOwn and not isEq) and true or false
    local c3On = (r.chip3.__fcVis == true)
    local okey = ownShow and (c3On and "c" or "n") or "h"
    if r.ownTag.__fcOKey ~= okey then
        r.ownTag:ClearAllPoints()
        if ownShow then
            if c3On then
                r.ownTag:SetPoint("LEFT", r.chip3, "RIGHT", 6, 0)
            else
                r.ownTag:SetPoint("LEFT", r.name, "RIGHT", 6, 0)
            end
            r.ownTag:Show()
            r.ownTag.__fcVis = true
        else
            r.ownTag:Hide()
            r.ownTag.__fcVis = false
        end
        r.ownTag.__fcOKey = okey
    end
    local gm = ns.GearModule
    if gm and gm.WishIs then
        local on = gm.WishIs(row.item) and true or false
        local wkey = on and "1" or "0"
        if r.wishBt.__fcWKey ~= wkey then
            r.wishBt.star:SetText(on and "★" or "☆")
            if on then
                r.wishBt.star:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
            else
                r.wishBt.star:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
            end
            r.wishBt.__fcWKey = wkey
        end
        BG.FcVis(r.wishBt, true)
    else
        r.wishBt.__fcWKey = "x"
        if r.wishBt.__fcVis ~= false then r.wishBt:Hide(); r.wishBt.__fcVis = false end
    end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
        local fkey = table.concat({
            tostring(r.chip2.__fcVis and 1 or 0), tostring(r.chip2.__fcChipTxt or ""),
            tostring(r.chipCur.__fcVis and 1 or 0), tostring(r.chipCur.__fcChipTxt or ""),
            tostring(r.wishBt.__fcVis and 1 or 0), tostring(r.name.__fcTxt or ""),
            tostring(r.chip3.__fcVis and 1 or 0), tostring(r.ownTag.__fcOKey or ""),
            tostring(math.floor((r:GetParent() and r:GetParent():GetWidth()) or 0)),
        }, "|")
        if r.__fcFitKey ~= fkey then
            BG.FitCandidate(r, true)
            r.__fcFitKey = fkey
        end
    end
    r.__painted = true
end

function BG.SortPool(arr, less)
    local n = #arr
    if n < 2 then return arr end
    local src = arr
    local dst = {}
    local width = 1
    local __mc = 0
    while width < n do
        local i = 1
        while i <= n do
            local mid = i + width - 1
            if mid > n then mid = n end
            local hi = i + 2 * width - 1
            if hi > n then hi = n end
            local li, ri, o = i, mid + 1, i
            while li <= mid and ri <= hi do
                __mc = __mc + 1
                if __mc % 16 == 0 then ns.__yslice() end
                if less(src[ri], src[li]) then dst[o] = src[ri]; ri = ri + 1 else dst[o] = src[li]; li = li + 1 end
                o = o + 1
            end
            while li <= mid do dst[o] = src[li]; li = li + 1; o = o + 1 end
            while ri <= hi do dst[o] = src[ri]; ri = ri + 1; o = o + 1 end
            i = i + 2 * width
            ns.__yslice()
        end
        src, dst = dst, src
        width = width * 2
    end
    if src ~= arr then
        for i = 1, n do arr[i] = src[i] end
    end
    return arr
end

function BG.BwViewKey(rkey, mainBoth, offLocked, listCtx, wSig, wishSig, lv)
    local parts = {
        tostring(rkey), mainBoth and "1" or "0", offLocked and "1" or "0",
        tostring(BG.sel), tostring(BG.cls), tostring(BG.tspec), tostring(BG.spec),
        tostring(BG.vol), tostring(listCtx and listCtx.sig), tostring(wSig), tostring(wishSig),
        tostring(lv), tostring(BG.onlyUsable and 1 or 0), tostring(BG.bwSrcTab or ""),
        tostring(BG.bwHidePvpInAll and 1 or 0), tostring(BG.search or ""),
        tostring(BG.ArmorMask()), tostring(BG.instGen or 0), tostring(BG.__bwDefRev or 0),
        tostring(BG.instReady and 1 or 0), tostring(BG.LOOT_REV or 0),
        tostring(UsableCap and UsableCap() or 60),
    }
    return table.concat(parts, "|")
end

function BG.BrowserWishSig()
    local gm = ns.GearModule
    local wids = gm and gm.WishIDs and gm.WishIDs() or nil
    if type(wids) ~= "table" or #wids == 0 then return "" end
    local t = {}
    for i = 1, #wids do t[i] = tostring(wids[i]) end
    return table.concat(t, ",")
end

function BG.BrowserPrep(sp, rkey, mainBoth, offLocked)
    local w = EffWeights()
    local lv = BG.onlyUsable and (BG.filterLv or PlayerLevel() or 60) or nil
    local wornSlot = BG.sel
    if wornSlot == "off-wep" or wornSlot == "shield" or wornSlot == "held" then wornSlot = "off-hand" end
    local wornId = (BG.EquippedInSlot and wornSlot) and BG.EquippedInSlot(wornSlot) or nil
    local listCtx = BG.CapCtx(BG.cls, BG.tspec, wornSlot, wornId)
    local wSig = BG.WeightSig(w)
    local wishSig = BG.BrowserWishSig()
    local vKey = BG.BwViewKey(rkey, mainBoth, offLocked, listCtx, wSig, wishSig, lv)
    return w, lv, wornId, listCtx, vKey
end

function BG.ScoreSortPool(pool, isWep, w, listCtx)
    _G.DF_SECDISP = "bwScore"
    local list = {}
    local sMap = {}
    if not BG.__statMiss then BG.__statMiss = {} end
    local sMiss = BG.__statMiss
    local wishOf = ns.GearModule and ns.GearModule.WishIs
    BG.scanBudget = 0
    local _scN = 0
    local __scanned = 0
    for i = 1, #pool do
        ns.__yslice()
        local r = pool[i]
        if statCache[r.id] == nil and not sMiss[r.id] and __scanned < 160 then
            __scanned = __scanned + 1
            pcall(ItemStatsOf, r.id)
        end
        if statCache[r.id] ~= nil then
            sMap[r] = ItemScore(r.id, w, nil, listCtx)
        elseif not sMiss[r.id] then
            _scN = _scN + 1
        end
    end
    BG.scanBudget = nil
    local needS = (_scN > 0)
    local wmap
    if wishOf then
        local wids = ns.GearModule.WishIDs and ns.GearModule.WishIDs()
        local wset = {}
        if type(wids) == "table" then for i = 1, #wids do wset[wids[i]] = true end end
        wmap = {}
        for i = 1, #pool do local r = pool[i]; wmap[r] = wset[r.id] == true end
    end
    _G.DF_SECDISP = "bwSort"
    BG.SortPool(pool, function(a, b)
        if wmap then
            local wa, wb = wmap[a], wmap[b]
            if wa ~= wb then return wa end
        end
        local sa, sb = sMap[a], sMap[b]
        if sa and sb then return sa > sb end
        if sa or sb then return sa ~= nil end
        return (a.req or 0) < (b.req or 0)
    end)
    local capN = 120
    local mx
    for i = 1, #pool do
        if i > capN then break end
        local r = pool[i]
        local sc = sMap[r]
        list[i] = { item = r.id, q = r.q, cat = true, isWep = isWep,
                    name = r.name, score = sc, req = r.req }
        if sc and sc > 0 and (mx == nil or sc > mx) then mx = sc end
    end
    for i = 1, #list do
        local row = list[i]
        if row.cat and statCache[row.item] == nil and not sMiss[row.item] then
            needS = true
            break
        end
    end
    return list, needS, mx
end

function BG.BuildBrowserList(sp, rkey, mainBoth, w, listCtx, lv)
    local pool = {}
    local isWep = rkey == "main-hand" or rkey == "two-hand"
        or rkey == "off-hand" or rkey == "off-wep" or rkey == "ranged"
    if not (BG.sel and rkey) then return pool, {}, false, nil, isWep end
    local searching = BG.search ~= ""
    local ckGen = tostring(BG.LOOT_REV or 0)
    if BG.__ckGen ~= ckGen then
        local m = BG.__catKindCache
        if m then for kk in pairs(m) do m[kk] = nil end else BG.__catKindCache = {} end
        BG.__ckGen = ckGen
    end
    local ckMap = BG.__catKindCache
    BG.BWEnsureInstSet()
    local fac = (PlayerFac and PlayerFac()) or ""
    local sig = table.concat({
        tostring(lv or 0), tostring(BG.bwSrcTab or ""), tostring(BG.bwHidePvpInAll and 1 or 0),
        tostring(BG.cls or ""), tostring(BG.ArmorMask and BG.ArmorMask() or ""),
        tostring(BG.instReady), tostring(BG.instGen or 0), tostring(BG.bwInstGen or 0),
        tostring(BG.__bwDefRev or 0), tostring(BG.__itemInfoVer or 1), tostring(fac),
        tostring(BG.ProfWearSig and BG.ProfWearSig() or "")
    }, ":")
    local fm = BG.__fltPass
    if not fm then fm = {}; BG.__fltPass = fm end
    if BG.__fltSig ~= sig then
        BG.__fltSig = sig
        BG.__fltVer = (BG.__fltVer or 0) + 1
    end
    local fVer = BG.__fltVer or 1
    _G.DF_SECDISP = "bwSrc"
    local __bwRowsSrc = mainBoth and BG.CatRowsForMain() or CatRowsFor(rkey)
    _G.DF_SECDISP = "bwFilter"
    for i = 1, #__bwRowsSrc do
        if i % 16 == 1 then ns.__yslice() end
        local r = __bwRowsSrc[i]
        if r and r.id then
            local rid = r.id
            local pass
            local ent = fm[rid]
            if ent and (ent == fVer or ent == -fVer) then
                pass = (ent > 0)
            else
                pass = true
                local eraKey = BG.EraLockOf(rid)
                if eraKey == "unavail" and BG.InstOf(rid) == "unavail" then
                    pass = false
                else
                    local kind = ckMap[rid]
                    if kind == nil then kind = CatKind(rid); ckMap[rid] = kind or "other" end
                    if BG.bwSrcTab ~= nil and kind ~= BG.bwSrcTab then pass = false end
                    if pass and BG.bwSrcTab == nil and BG.bwHidePvpInAll and kind == "pvp" then pass = false end
                    if pass and lv and not UsableAt(rid, lv, r.req or 0) then pass = false end
                    if pass then
                        if not BG.InstAllowed(BG.bwInstSet, r.id) then pass = false end
                    end
                end
                fm[rid] = pass and fVer or -fVer
            end
            if pass and not BG.PoolOK(rid) then pass = false end
            if pass and searching then
                local s1 = string.lower(tostring(r.name or ""))
                local s2 = string.lower(tostring(DG.ItemName(rid) or ""))
                pass = string.find(s1, BG.search, 1, true) ~= nil
                    or string.find(s2, BG.search, 1, true) ~= nil
            end
            if pass then pool[#pool + 1] = r end
        end
    end
    local list, needS, mx = BG.ScoreSortPool(pool, isWep, w, listCtx)
    return pool, list, needS, mx, isWep
end

function BG.FinishBrowserPaint(list, pool)
    _G.DF_SECDISP = "bwTail"
    BG.__pPool = pool
    BG.pool = list
    BG.owned = BG.Owned()
    BG.bwEquipped = BG.wornId
    local y = #list * BG.ROW_PITCH
    if BG.sel and #list == 0 then y = ROW_H end
    BG.bwList = list
    BG.bwChild:SetHeight(y + LIST_PAD)
    BG.BindBwWindow(1)
    if BG.bwBar then BG.bwBar.Update() end
    CullBwRows()
    if BG.needNames or BG.needScores then BG.ScheduleSweep() end
    if BG.__bwBusy then
        BG.__bwBusy = nil
        BG.__bwBusyT = nil
        BG.__bwBusySeq = (BG.__bwBusySeq or 0) + 1
    end
    BG.__progDirty = true
    if BG.UpdateProgress then BG.UpdateProgress() end
end

function BG.RefreshListScores(list, w, listCtx)
    if type(list) ~= "table" or #list == 0 then return list, nil, false end
    local oldBGS = BG.scanBudget
    BG.scanBudget = 0
    local mx = nil
    local anyCh = false
    for i = 1, #list do
        local row = list[i]
        if row and row.item then
            local sc = ItemScore(row.item, w, nil, listCtx)
            if row.score ~= sc then row.score = sc; anyCh = true end
            if sc and sc > 0 and (mx == nil or sc > mx) then mx = sc end
        end
    end
    BG.scanBudget = oldBGS
    if anyCh then
        local wset = nil
        local gm = ns.GearModule
        if gm and gm.WishIs then
            local wids = gm.WishIDs and gm.WishIDs() or nil
            if type(wids) == "table" and #wids > 0 then
                wset = {}
                for i = 1, #wids do wset[wids[i]] = true end
            end
        end
        BG.SortPool(list, function(a, b)
            if wset then
                local wa, wb = wset[a.item] == true, wset[b.item] == true
                if wa ~= wb then return wa end
            end
            local sa, sb = a.score, b.score
            if sa and sb then
                if sa ~= sb then return sa > sb end
                return (a.req or 0) < (b.req or 0)
            end
            if sa then return true end
            if sb then return false end
            return (a.req or 0) < (b.req or 0)
        end)
    end
    local doneCnt = 0
    for i = 1, #list do
        local rw = list[i]
        if rw and (rw.score ~= nil or (BG.__statMiss and BG.__statMiss[rw.item])) then doneCnt = doneCnt + 1 end
    end
    return list, mx, (doneCnt == #list)
end

function BG.PaintBrowserBase(sp, list, mx, w, listCtx, baseId, wornId)
    if BG.__noScan then BG.baseScore = nil else BG.baseScore = baseId and ItemScore(baseId, w, nil, listCtx) or nil end
    if not (BG.baseScore and BG.baseScore > 0) then BG.baseScore = mx end
    if BG.__noScan then BG.wornScore = nil else BG.wornScore = wornId and ItemScore(wornId, w, nil, listCtx) or nil end
end

local function PaintBrowser()
    local sp = SpecRec()
    if not sp then return end
    local rkey = BG.sel and RowsKey(BG.sel) or nil
    local mainBoth = false
    if rkey == "main-hand" then
        rkey = MainKey(sp)
        mainBoth = (BG.sel == "main")
    elseif rkey == "off-hand" and BG.OneHandOnly() then
        rkey = "shield"
    elseif rkey == "off-hand" and BG.OneOnlyLock() then
        rkey = "off-wep"
    end
    local offLocked = (BG.sel == "off" and BG.MainDisp(sp) == "two-hand")
    BG.offLocked = offLocked
    if BG.sel then
        BG.bwTitle:SetText(SLOT_NAMES[BG.sel] or BG.sel)
    else
        BG.bwTitle:SetText(ns.ForeverSkin and ns.ForeverSkin.IsActive() and L["备选"] or L["点左侧部位查看备选"])
    end
    _G.DF_SECDISP = "bwA"
    BG.wornId, BG.wornScore = nil, nil
    local bst = BG.__bwBrSt or { hit = 0, rescore = 0, miss = 0, stale = 0 }
    BG.__bwBrSt = bst
    local list, pool
    local ownedNow = BG.Owned()
    if BG.sel and rkey and not offLocked then
        local w, lv, wornId, listCtx, vKey = BG.BrowserPrep(sp, rkey, mainBoth, offLocked)
        BG.wornId = wornId
        local vc = BG.__bwViewCache
        local view = vc and vc[vKey]
        local baseId = CurItem(sp, BG.sel)
        BG.baseId = baseId
        local doPoolRebuild = (BG.__bwRescorePool == true)
        if view and view.pool and view.list and not doPoolRebuild then
            bst.hit = bst.hit + 1
            pool = view.pool
            list = view.list
            BG.baseWep = view.isWep
            local oldBS, oldWS = BG.baseScore, BG.wornScore
            local mx = view.mx
            local unresN = 0
            if not BG.__statMiss then BG.__statMiss = {} end
            local smH = BG.__statMiss
            local fillN = 0
            for i = 1, #list do
                local rw = list[i]
                if rw and rw.score == nil and not smH[rw.item] then
                    if rw.item and statCache[rw.item] ~= nil and fillN < 60 then
                        fillN = fillN + 1
                        local scV = ItemScore(rw.item, w, nil, listCtx)
                        if scV ~= nil then rw.score = scV end
                    end
                    if rw.score == nil and not smH[rw.item] then unresN = unresN + 1 end
                end
            end
            if unresN == 0 then
                BG.needScores = false
            else
                BG.needScores = true
            end
            BG.PaintBrowserBase(sp, list, mx, w, listCtx, baseId, wornId)
            if oldBS ~= BG.baseScore or oldWS ~= BG.wornScore
                or view.baseScore ~= BG.baseScore or view.wornScore ~= BG.wornScore
                or view.baseId ~= baseId or view.wornId ~= wornId or view.owned ~= ownedNow then
                local rws = BG.bwRows or {}
                for i = 1, #rws do rws[i].__painted = false end
            end
            view.baseScore = BG.baseScore
            view.wornScore = BG.wornScore
            view.baseId = baseId
            view.wornId = wornId
            view.owned = ownedNow
            BG.FinishBrowserPaint(list, pool)
            return
        end

        if view and view.pool and doPoolRebuild then
            bst.rescore = bst.rescore + 1
            BG.__bwRescorePool = nil
            pool = view.pool
            BG.baseWep = view.isWep
            local needS, mx
            list, needS, mx = BG.ScoreSortPool(pool, view.isWep, w, listCtx)
            view.list = list
            view.mx = mx
            BG.PaintBrowserBase(sp, list, mx, w, listCtx, baseId, wornId)
            if needS then BG.needScores = true end
            view.baseScore = BG.baseScore
            view.wornScore = BG.wornScore
            view.baseId = baseId
            view.wornId = wornId
            view.owned = ownedNow
            BG.FinishBrowserPaint(list, pool)
            return
        end

        BG.__bwRescorePool = nil
        bst.miss = bst.miss + 1
        local needS, mx, isWep
        pool, list, needS, mx, isWep = BG.BuildBrowserList(sp, rkey, mainBoth, w, listCtx, lv)
        BG.baseWep = isWep
        BG.PaintBrowserBase(sp, list, mx, w, listCtx, baseId, wornId)
        if needS then BG.needScores = true end
        if not vc then vc = {}; BG.__bwViewCache = vc end
        local cn = 0
        for _ in pairs(vc) do cn = cn + 1 end
        if cn >= 32 then for ck in pairs(vc) do vc[ck] = nil end end
        vc[vKey] = {
            pool = pool, list = list, mx = mx, isWep = isWep, needS = needS,
            stGen = BG.__statsGen or 0, dpsG = dpsGen, lootN = curLoot,
            baseScore = BG.baseScore, wornScore = BG.wornScore,
            baseId = baseId, wornId = wornId, owned = ownedNow,
        }
    else
        list = {}
        pool = {}
    end
    BG.FinishBrowserPaint(list, pool)
end

local function PaintEnchs()
    local sp = SpecRec()
    local rows = BG.enchRows
    for i = 1, #rows do
        rows[i]:Hide()
        rows[i].__enchOn = false
    end
    local dk = BG.sel and DataKey(sp, BG.sel) or nil
    local list = EnchRowsFor(sp, dk)
    if BG.enchSearch and BG.enchSearch ~= "" then
        local f = {}
        for _, e in ipairs(list) do
            local hay = string.lower(tostring(EnchName(e)) .. " " .. tostring(e.eff or "") .. " " .. tostring(e.effect or ""))
            if string.find(hay, BG.enchSearch, 1, true) then f[#f + 1] = e end
        end
        list = f
    end
    if BG.enchFilter then
        local f = {}
        for _, e in ipairs(list) do
            if EnchMatchFilter(e) then f[#f + 1] = e end
        end
        list = f
    end
    local cap = EnchCap(nil)
    BG.enchList = list
    BG.enchSp = sp
    BG.enchDk = dk
    BG.enchCap = cap
    local y = 0
    BG.BindEnchWindow()
    y = #list * 38
    if #list == 0 and rows[1] then
        local r = rows[1]
        r:Show()
        r.__ench = nil
        r.__enchOn = true
        r.__vtop = 0
        r.__vh = 36
        r.name:SetText(BG.sel and L["该部位没有附魔推荐"] or L["点左侧部位查看该部位的附魔"])
        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
        r.lvl:SetText("")
        r.note:SetText("")
        if ns.ForeverSkin and ns.ForeverSkin.IsActive() then BG.FitEnchantment(r,true) end
        if r.__huiCard then ns.hui.HuiCardState(r, "norm") end
        r:SetPoint("TOPLEFT", BG.enchChild, "TOPLEFT", 0, 0)
        r:SetPoint("RIGHT", BG.enchChild, "RIGHT", 0, 0)
        y = 38
    end
    BG.enchChild:SetHeight(y + 4)
    if BG.enchScroll and BG.enchScroll.SetVerticalScroll then
        local vCur = BG.enchScroll:GetVerticalScroll() or 0
        local viewH = BG.enchScroll.GetHeight and BG.enchScroll:GetHeight() or nil
        if type(vCur) == "number" and type(viewH) == "number" then
            local maxV = math.max(0, BG.enchChild:GetHeight() - viewH)
            if vCur > maxV then BG.enchScroll:SetVerticalScroll(maxV) end
        end
    end
    if BG.enchBar then BG.enchBar.Update() end
    CullEnchRows()
    if BG.needNames then BG.ScheduleSweep() end
end

local function PY()
    if coroutine.running and coroutine.running() then
        ns.__yslice()
    elseif _G.DF_PROBE then _G.DF_PROBE.pyNoCo = (_G.DF_PROBE.pyNoCo or 0) + 1 end
end

function BG.Render()
    if not BG.built then return end
    local myGen = BG.__renderGen or 0
    if not coroutine.running() then
        if _G.DF_PROBE then _G.DF_PROBE.renderNoCo = (_G.DF_PROBE.renderNoCo or 0) + 1 end
        if not BG.__renderDefer then
            BG.__renderDefer = true
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(0, function() BG.__renderDefer = false; if BG.built then BG.RequestRender() end end)
            end
        end
        return
    end
    ns.__yslice()
    if BG.__gcFirst and _G.DF_SGC ~= false then pcall(collectgarbage, "stop") end
    if _G.DF_PROBE then _G.DF_PROBE.sTopbar=0; _G.DF_PROBE.sDoll=0; _G.DF_PROBE.sStats=0; _G.DF_PROBE.sPlans=0; _G.DF_PROBE.sBrowser=0; _G.DF_PROBE.sEnchs=0; _G.DF_PROBE.sSetup=0; _G.DF_PROBE.renders=(_G.DF_PROBE.renders or 0)+1 end
    local __st = _G.DF_PROBE and debugprofilestop()
    EnsureBIS()
    if _G.DF_PROBE and __st then local __d = debugprofilestop() - __st; if __d > (_G.DF_PROBE.ensureBisMax or 0) then _G.DF_PROBE.ensureBisMax = __d end; __st = debugprofilestop() end
    ns.__yslice()
    BG.FixWeaponPair(BG.cur)
    if _G.DF_PROBE and __st then local __d = debugprofilestop() - __st; if __d > (_G.DF_PROBE.fixWeapMax or 0) then _G.DF_PROBE.fixWeapMax = __d end; __st = debugprofilestop() end
    ns.__yslice()
    BG.FixDupTrinket(BG.cur)
    if _G.DF_PROBE and __st then local __sd = debugprofilestop() - __st; if __sd > (_G.DF_PROBE.fixDupMax or 0) then _G.DF_PROBE.fixDupMax = __sd end end
    ns.__yslice()
    local __t = _G.DF_PROBE and debugprofilestop(); if not BG.vol then BG.vol = DefaultVol() end; if _G.DF_PROBE and __t then local __d = debugprofilestop() - __t; if __d > (_G.DF_PROBE.dvolMax or 0) then _G.DF_PROBE.dvolMax = __d end end
    if not BG.sel then BG.sel = SLOTS_LEFT[1] end
    ns.__yslice()
    if not BG.tspec and BG.__tspecSV then
        for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
            if sr.key == BG.__tspecSV then BG.tspec = sr.key break end
        end
        if BG.tspec and RoleOfKey(BG.cls, BG.tspec) == "tank" then BG.spec = "tank" end
    end
    if not BG.tspec then
        local tk, nt
        for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
            if sr.role == "tank" then tk = tk or sr.key else nt = nt or sr.key end
            if BG.wRole ~= nil and sr.key == BG.wRole then BG.tspec = sr.key end
        end
        if not BG.tspec then
            BG.tspec = (BG.spec == "tank" and tk) or nt
        end
    end
    if _G.DF_NSKIP then return end
    local __ph = BG.__phase
    local function doSec(n)
        if _G.DF_PROBE then
            local t = debugprofilestop()
            if n == 1 then
                _G.DF_SECDISP = "topbar"; PaintTopbar(); _G.DF_PROBE.sTopbar = (_G.DF_PROBE.sTopbar or 0) + (debugprofilestop() - t); t = debugprofilestop()
                _G.DF_SECDISP = "doll"; if not _G.DF_SDOL then PaintDoll() end; _G.DF_PROBE.sDoll = (_G.DF_PROBE.sDoll or 0) + (debugprofilestop() - t); PY()
            elseif n == 2 then
                _G.DF_SECDISP = "stats"; if not _G.DF_SSTATS then PaintStats() end; _G.DF_PROBE.sStats = (_G.DF_PROBE.sStats or 0) + (debugprofilestop() - t); PY()
            elseif n == 3 then
                _G.DF_SECDISP = "plans"; if not _G.DF_SPLANS then PaintPlans() end; _G.DF_PROBE.sPlans = (_G.DF_PROBE.sPlans or 0) + (debugprofilestop() - t); PY()
            elseif n == 4 then
                _G.DF_SECDISP = "browser"; if not _G.DF_NB then PaintBrowser() end; _G.DF_PROBE.sBrowser = (_G.DF_PROBE.sBrowser or 0) + (debugprofilestop() - t)
            elseif n == 5 then
                _G.DF_SECDISP = "enchs"; if not _G.DF_SENCH then PaintEnchs() end; _G.DF_PROBE.sEnchs = (_G.DF_PROBE.sEnchs or 0) + (debugprofilestop() - t); PY()
                _G.DF_SECDISP = nil
            end
        else
            if n == 1 then
                PaintTopbar(); PY(); PaintDoll(); PY()
            elseif n == 2 then PaintStats(); PY()
            elseif n == 3 then PaintPlans(); PY()
            elseif n == 4 then if not _G.DF_NB then PaintBrowser() end
            elseif n == 5 then PaintEnchs(); PY() end
        end
    end
    if __ph == nil then
        doSec(1)
        if (BG.__renderGen or 0) ~= myGen then return end
        doSec(4)
        if (BG.__renderGen or 0) ~= myGen then return end
        doSec(3)
        if (BG.__renderGen or 0) ~= myGen then return end
        doSec(5)
        if (BG.__renderGen or 0) ~= myGen then return end
        doSec(2)
    elseif type(__ph) == "number" and __ph >= 1 and __ph <= 5 then
        doSec(__ph)
    end
    if BG.__gcFirst then BG.__gcFirst = nil; if _G.DF_SGC ~= false then pcall(collectgarbage, "restart") end end
end

function BG.RequestRender(phase)
    if not BG.built then
        if phase == nil then BG.__earlyFull = true end
        return
    end
    BG.__renderSeq = (BG.__renderSeq or 0) + 1
    if type(CreateFrame) ~= "function" or type(coroutine) ~= "table" then
        BG.__phase = phase
        BG.Render()
        BG.__phase = nil
        return
    end
    local cur = BG.__renderCo
    if cur and coroutine.status(cur) ~= "dead" then
        if BG.__buildPaint and phase == nil then
            BG.__progDirty = true
            BG.PumpArm()
            return
        end
        BG.__pend = true
        if phase == nil then
            BG.__pendFull = true
            BG.__pendPhase = nil
        elseif not BG.__pendFull and BG.__pendPhase == nil then
            BG.__pendPhase = phase
        end
        BG.__progDirty = true
        BG.PumpArm()
        return
    end
    BG.__pend = false
    BG.__pendFull = false
    BG.__pendPhase = nil
    BG.__renderOnDone = nil
    if phase == nil then
        BG.__renderGen = (BG.__renderGen or 0) + 1
    end
    local co
    co = coroutine.create(function()
        BG.__phase = phase
        BG.Render()
        if BG.__renderCo == co then BG.__phase = nil end
    end)
    BG.__renderCo = co
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysLimit[co] = 0.10
    if type(debugprofilestop) == "function" then BG.__renderStartMs = debugprofilestop() end
    BG.__progDirty = true
    BG.PumpArm()
end

function BG.PumpEnsure()
    local fr = BG.__pumpFrame
    if fr then return fr end
    if type(CreateFrame) ~= "function" then return nil end
    fr = CreateFrame("Frame", nil, UIParent)
    fr:SetSize(1, 1)
    fr:SetFrameStrata("BACKGROUND")
    fr:Show()
    fr:SetScript("OnUpdate", nil)
    BG.__pumpFrame = fr
    return fr
end

function BG.PumpArm()
    local fr = BG.PumpEnsure()
    if fr and not BG.__pumpArmed then
        BG.__pumpArmed = true
        fr:SetScript("OnUpdate", BG.PumpTick)
    end
end

function BG.PumpActive()
    local rco = BG.__renderCo
    return rco ~= nil and coroutine.status(rco) ~= "dead"
end

function BG.PumpStatReset()
    BG.__pumpStat = { frames = 0, maxMs = 0, sumMs = 0, over1 = 0 }
    BG.__pumpDiag = { rMax = 0, sMax = 0, pwMax = 0 }
end

function BG.AutoJobFrac()
    local job = autoJob
    if not job then return nil end
    if job.phase == 1 then
        return 0.35 * ((job.ci or 0) / math.max(1, job.total or 1))
    end
    local sub = 0
    if job.curKey and job.groups and #job.groups > 0 then
        sub = math.min(1, ((job.gi or 1) - 1) / #job.groups)
    end
    return 0.35 + 0.62 * math.min(1, ((job.ki or 1) - 1 + sub) / math.max(1, #job.keys))
end

function BG.StartSpecProg(label, titleText, maxSec)
    local nowSec = (type(GetTime) == "function") and GetTime() or 0
    BG.__firstLoadProg = nil
    BG.__dollEnchReady = nil
    BG.__noScan = true
    BG.__specProg = { t0 = nowSec, label = tostring(label or BG.__switchLabel or ""), title = titleText and tostring(titleText) or nil,
        maxSec = tonumber(maxSec) or 4.0, lastReady = -1, lastRenT = 0, hiPct = 0 }
    BG.__progCooldownUntil = nil
    BG.__progBusySince = nil
    BG.__progIdleSince = nil
    if BG.UpdateProgress then BG.UpdateProgress(true) end
end

function BG.UpdateProgress(force)
    local P = _G.DF_BisProgress
    if not P then return end
    local pageVis = (BG.page == nil) or ns.PageVisible(BG.page)
    if not BG.built then
        if not pageVis then
            if P.hold and (P.owner == "bis" or BG.__progActive) then
                BG.__progActive = nil
                pcall(P.Release, "bis")
            end
            return
        end
        BG.__progActive = true
        pcall(P.Show, P.pct or BG.__buildPct or 0.03, L["准备中"], "bis")
        return
    end
    if not pageVis then
        BG.__progDoneSince = nil
        BG.__firstLoadProg = nil
        if P.hold and (P.owner == "bis" or BG.__progActive) then
            BG.__progActive = nil
            pcall(P.Release, "bis")
        end
        return
    end
    local nowMs = (type(debugprofilestop) == "function") and debugprofilestop() or ((GetTime and GetTime() or 0) * 1000)
    if not force and BG.__progLastMs and (nowMs - BG.__progLastMs) < 80 then return end
    BG.__progLastMs = nowMs

    local flP = BG.__firstLoadProg
    if flP then
        local nowSec = (type(GetTime) == "function") and GetTime() or (nowMs / 1000)
        local el = nowSec - (flP.t0 or nowSec)
        local function closeFirstProg()
            BG.__firstLoadProg = nil
            BG.__progShown = nil
            BG.__progShownT0 = nil
            BG.__progActive = nil
            BG.__progIdleSince = nil
            BG.__progBusySince = nil
            BG.__progCooldownUntil = nowSec + 0.8
            pcall(P.Release, "bis")
        end
        local jobBusy = (BG.AutoJobState and BG.AutoJobState() ~= nil) or (BG.__autoCo ~= nil)
        local dTot, dReady = 0, 0
        local spCur = SpecRec()
        if spCur then
            local seenD = {}
            for _, key in ipairs(ALL_SLOT_KEYS) do
                local id = CurItem(spCur, key)
                if type(id) == "number" and not seenD[id] then
                    seenD[id] = true
                    dTot = dTot + 1
                    local nm, ok = DG.ItemName(id)
                    if ok and type(nm) == "string" and nm ~= L["暂时没有客户端数据"] then dReady = dReady + 1 end
                end
            end
        end
        local bw = (type(BG.bwList) == "table") and BG.bwList or nil
        local pTot, pReady = 0, 0
        if bw then
            local lim = math.min(#bw, 120)
            for i = 1, lim do
                local rw = bw[i]
                local rid = rw and (rw.item or rw.id or rw[1])
                if type(rid) == "number" then
                    pTot = pTot + 1
                    local _, nok = DG.ItemName(rid)
                    if nok then pReady = pReady + 1 end
                end
            end
        end
        local planOk = (not jobBusy) or (el >= 7.5)
        local renderOk = (BG.__firstRenderDone == true) or (el >= 4.5)
        local dollOk = ((dTot == 0 and el >= 0.5) or (dReady >= dTot) or (el >= 6.0))
        local poolOk = ((pTot > 0 and pReady >= math.floor(pTot * 0.90)) or (el >= 7.5))
        local enchOk = (BG.__dollEnchReady == true) or (el >= 7.5)
        if (renderOk and dollOk and planOk and poolOk and enchOk and el >= 0.6) or el >= 9.5 then
            closeFirstProg()
            return
        end
        local dFrac = (dTot > 0) and (dReady / dTot) or 1
        local pFrac = (pTot > 0) and (pReady / pTot) or 0
        local renFrac = (BG.__firstRenderDone and 1) or math.min(0.85, 0.25 + el * 0.40)
        local enchFrac = (BG.__dollEnchReady and 1 or 0)
        local rawPct = 0.06 + 0.16 * renFrac + 0.28 * dFrac + 0.26 * pFrac + 0.24 * enchFrac
        if jobBusy and BG.AutoJobFrac then
            local jf = BG.AutoJobFrac() or 0
            if jf < 0 then jf = 0 elseif jf > 1 then jf = 1 end
            if 0.15 + 0.50 * jf > rawPct then rawPct = 0.15 + 0.50 * jf end
        end
        local creep = math.min(0.90, 0.10 + el * 0.32)
        local pct = math.min(0.94, math.max(flP.hiPct or 0.08, rawPct, creep))
        flP.hiPct = pct
        local lbl = (not planOk) and L["正在生成方案"] or ((dollOk and not enchOk) and L["正在加载附魔数据"] or L["正在加载装备数据"])
        if planOk and pTot > 0 and not poolOk then
            lbl = lbl .. format(" (%d/%d)", pReady, pTot)
        end
        BG.__progShown = true
        BG.__progShownT0 = BG.__progShownT0 or nowSec
        BG.__progActive = true
        pcall(P.Show, pct, lbl, "bis")
        return
    end

    local spP = BG.__specProg
    if spP then
        local nowSec = (type(GetTime) == "function") and GetTime() or (nowMs / 1000)
        local el = nowSec - (spP.t0 or nowSec)
        local totN, readyN = 0, 0
        local pend = {}
        for _, id in pairs(BG.cur or {}) do
            if type(id) == "number" then
                totN = totN + 1
                local nm, ok = DG.ItemName(id)
                if ok and type(nm) == "string" and nm ~= L["暂时没有客户端数据"] then
                    readyN = readyN + 1
                else
                    pend[#pend + 1] = id
                end
            end
        end
        local label = (spP.title or L["正在切换专精"]) .. " · " .. tostring(spP.label or "")
        local jobBusy = (BG.AutoJobState and BG.AutoJobState() ~= nil) or (BG.__autoCo ~= nil)
        local function closeSpecProg()
            BG.__specProg = nil
            BG.__noScan = false
            BG.__progShown = nil
            BG.__progShownT0 = nil
            BG.__progActive = nil
            BG.__progIdleSince = nil
            BG.__progBusySince = nil
            BG.__progCooldownUntil = nowSec + 0.5
            if BG.RequestRender then BG.RequestRender() end
            pcall(P.Release, "bis")
        end
        if el >= (spP.maxSec or 4.0) then
            closeSpecProg()
            return
        end
        if spP.finishing then
            if (not BG.__renderCo and not BG.__pend) or (nowSec - (spP.finT or nowSec) >= 1.2) then
                closeSpecProg()
                return
            end
            BG.__progShown = true
            BG.__progShownT0 = BG.__progShownT0 or nowSec
            BG.__progActive = true
            pcall(P.Show, 0.98, label, "bis")
            return
        end
        if totN == 0 or jobBusy then
            if not jobBusy and totN == 0 and (spP.sawBusy or el >= 0.4) then
                closeSpecProg()
                return
            end
            for i = 1, #pend do
                if DG.RequestItem then pcall(DG.RequestItem, pend[i]) end
            end
            local pct
            if jobBusy then
                spP.sawBusy = true
                local jf = (BG.AutoJobFrac and BG.AutoJobFrac()) or 0
                if jf < 0 then jf = 0 elseif jf > 1 then jf = 1 end
                local gPct = 0.06 + 0.86 * jf
                local creep = math.min(0.72, 0.08 + el * 0.22)
                pct = math.min(0.92, math.max(spP.hiPct or 0.08, gPct, creep))
                if totN > 0 and readyN ~= spP.lastReady and (nowSec - (spP.lastRenT or 0)) >= 0.15 then
                    spP.lastReady = readyN
                    spP.lastRenT = nowSec
                    if BG.RequestRender then BG.RequestRender(1) end
                end
            else
                pct = math.max(spP.hiPct or 0.08, math.min(0.2, 0.08 + el * 0.3))
            end
            spP.hiPct = pct
            BG.__progShown = true
            BG.__progShownT0 = BG.__progShownT0 or nowSec
            BG.__progActive = true
            pcall(P.Show, pct, label, "bis")
            return
        end
        for i = 1, #pend do
            if DG.RequestItem then pcall(DG.RequestItem, pend[i]) end
        end
        if readyN >= totN then
            spP.finishing = true
            spP.finT = nowSec
            BG.__noScan = false
            if BG.RequestRender then BG.RequestRender() end
            BG.__progShown = true
            BG.__progShownT0 = BG.__progShownT0 or nowSec
            BG.__progActive = true
            pcall(P.Show, 0.96, label, "bis")
            return
        end
        if readyN ~= spP.lastReady and (nowSec - (spP.lastRenT or 0)) >= 0.15 then
            spP.lastReady = readyN
            spP.lastRenT = nowSec
            if BG.RequestRender then BG.RequestRender(1) end
        end
        local pct = math.max(spP.hiPct or 0.08, math.min(0.92, 0.10 + 0.80 * (readyN / totN)))
        spP.hiPct = pct
        BG.__progShown = true
        BG.__progShownT0 = BG.__progShownT0 or nowSec
        BG.__progActive = true
        pcall(P.Show, pct, label, "bis")
        return
    end

    local rco = BG.__renderCo
    local rcoAlive = (rco ~= nil and coroutine.status(rco) ~= "dead")
    local renderWork = rcoAlive or (BG.__pend and true or false) or (BG.__buildPaint and true or false)
    local pendPh = nil
    if rcoAlive then
        pendPh = BG.__phase
    elseif BG.__pend and not BG.__pendFull then
        pendPh = BG.__pendPhase
    end
    local fullRenderBusy = (renderWork and pendPh == nil) or (BG.__buildPaint and true or false) or (rcoAlive and BG.__phase == nil)
    local sco = BG.__sweepCo
    local sweepBusy = (sco ~= nil and coroutine.status(sco) ~= "dead")
    local queuedBusy = BG._sweepQueued and true or false

    local bw = (type(BG.bwList) == "table") and BG.bwList or nil
    local scanN = bw and math.min(#bw, 120) or 0
    local totN, readyN = 0, 0
    local sMiss = BG.__statMiss
    local CItem = C_Item
    local isCached = CItem and CItem.IsItemDataCachedByID
    if not BG.__itemSlowT then BG.__itemSlowT = {} end
    if not BG.__lastReqT then BG.__lastReqT = {} end
    local slowT = BG.__itemSlowT
    local lastReqT = BG.__lastReqT
    for i = 1, scanN do
        local rw = bw[i]
        local rid = rw and (rw.item or rw.id or rw[1])
        if type(rid) == "number" then
            totN = totN + 1
            local _, nok = DG.ItemName(rid)
            local scOk = (rw.score ~= nil) or (sMiss and sMiss[rid] ~= nil) or (not rw.cat)
            if nok and scOk then
                readyN = readyN + 1
                slowT[rid] = nil
            else
                local t0 = slowT[rid]
                if not t0 then t0 = nowMs; slowT[rid] = t0 end
                if (nowMs - t0) > 4000 then
                    readyN = readyN + 1
                end
                if not nok and (nowMs - (lastReqT[rid] or -100000)) > 2000 then
                    lastReqT[rid] = nowMs
                    if DG.RequestItem then pcall(DG.RequestItem, rid) end
                end
            end
        end
    end

    if totN > 0 then BG.__bwEverLoaded = true end
    local itemLoadRaw = (totN > readyN) or (totN == 0 and not BG.__bwEverLoaded and (sweepBusy or queuedBusy or fullRenderBusy))
    if itemLoadRaw then
        if not BG.__itemLoadSince then BG.__itemLoadSince = nowMs end
    else
        BG.__itemLoadSince = nil
    end
    local rareUnready = (totN > 0 and readyN >= math.floor(totN * 0.85))
    local itemLoadPending = itemLoadRaw and not rareUnready and (nowMs - (BG.__itemLoadSince or nowMs) < 6000)
    local flagPending = (BG.needNames or BG.needScores) and true or false
    local nowSec = (type(GetTime) == "function") and GetTime() or (nowMs / 1000)
    local cooling = (BG.__progCooldownUntil and nowSec < BG.__progCooldownUntil)
    local busy = (itemLoadPending or BG.__bwBusy) and true or false
    local pct, lbl = 0, nil

    if busy then
        if totN > 0 and itemLoadPending then
            pct = math.max(0.02, math.min(0.97, readyN / totN))
            local sub = (flagPending or BG.needScores) and L["正在加载与评分候选装备"] or L["正在加载候选装备"]
            lbl = tostring(sub) .. " (" .. tostring(readyN) .. "/" .. tostring(totN) .. ")"
        else
            pct = 0.1 + ((nowSec * 0.35) % 0.5)
            lbl = L["正在加载候选装备"]
        end
    end

    if cooling then
        if P.hold and P.owner == "bis" then pcall(P.Release, "bis") end
        BG.__progShown = nil
        BG.__progActive = nil
        BG.__progBusySince = nil
        BG.__progIdleSince = nil
        return
    end

    if busy then
        BG.__progIdleSince = nil
        if not BG.__progBusySince then BG.__progBusySince = nowSec end
        if BG.__progShown then
            local shownSince = BG.__progShownT0 or nowSec
            if (nowSec - shownSince) >= 4.0 then
                BG.__progShown = nil
                BG.__progShownT0 = nil
                BG.__progActive = nil
                BG.__progBusySince = nil
                BG.__itemLoadSince = nil
                BG.__progCooldownUntil = nowSec + 2.5
                if P.hold then pcall(P.Release, "bis") end
                return
            end
            BG.__progActive = true
            pcall(P.Show, pct, lbl, "bis")
            return
        end
        if (nowSec - BG.__progBusySince) >= 0.6 then
            BG.__progDoneSince = nil
            BG.__progActive = true
            BG.__progShown = true
            BG.__progShownT0 = nowSec
            pcall(P.Show, pct, lbl, "bis")
        end
        return
    end

    BG.__progBusySince = nil
    if not BG.__progShown and not (P.hold and P.owner == "bis") then
        BG.__progActive = nil
        BG.__progDoneSince = nil
        return
    end
    if not BG.__progIdleSince then
        BG.__progIdleSince = nowSec
        return
    end
    if (nowSec - BG.__progIdleSince) < 0.25 then return end
    BG.__progIdleSince = nil
    BG.__progDoneSince = nil
    BG.__progActive = nil
    BG.__progShown = nil
    BG.__progShownT0 = nil
    pcall(P.Release, "bis")
end

function BG.PumpDriveCo(co, endMs, limVal)
    if not co then return false, true end
    local lims = ns.__ysLimit
    local clk = (type(debugprofilestop) == "function")
    local okRun, lastErr = true, nil
    while coroutine.status(co) ~= "dead" do
        if clk then
            local now = debugprofilestop()
            if now >= endMs then break end
            lims[co] = limVal
            ns.__ysT[co] = now
        else
            lims[co] = limVal
        end
        local ok, err = coroutine.resume(co)
        if not ok then okRun = false; lastErr = err; break end
        if coroutine.status(co) == "dead" then break end
    end
    return (coroutine.status(co) ~= "dead"), okRun, lastErr
end

function BG.PumpTick()
    local clk = (type(debugprofilestop) == "function")
    local t0 = clk and debugprofilestop() or 0
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysT = ns.__ysT or {}
    local lims = ns.__ysLimit

    local aco = BG.__autoCo
    if aco then
        if coroutine.status(aco) ~= "dead" then
            local acoCap = (BG.__renderCo ~= nil or BG.__pend or BG.__sweepCo ~= nil) and 0.36 or 0.58
            local taEnd = clk and (t0 + acoCap) or nil
            while coroutine.status(aco) ~= "dead" do
                local nowA = clk and debugprofilestop() or 0
                if taEnd and nowA >= taEnd then break end
                lims[aco] = taEnd and math.max(0.03, math.min(0.30, taEnd - nowA - 0.16)) or 0.30
                if clk then ns.__ysT[aco] = nowA end
                local ok, err = coroutine.resume(aco)
                if not ok then BG.__lastAutoErr = tostring(err); break end
                if coroutine.status(aco) == "dead" then break end
                if taEnd and debugprofilestop() >= taEnd then break end
            end
        end
        if coroutine.status(aco) == "dead" then
            lims[aco] = nil
            ns.__ysT[aco] = nil
            if BG.__noTipCo then BG.__noTipCo[aco] = nil end
            if BG.__autoCo == aco then BG.__autoCo = nil end
        end
    end

    local bco = BG.__buildCo
    if bco then
        if coroutine.status(bco) ~= "dead" and clk then
            local alive, okRun, errB = BG.PumpDriveCo(bco, t0 + 0.48, 0.20)
            if not okRun then BG.__lastBuildErr = tostring(errB) end
            if not alive then
                lims[bco] = nil
                ns.__ysT[bco] = nil
                if BG.__buildCo == bco then BG.__buildCo = nil end
            end
        elseif coroutine.status(bco) == "dead" then
            lims[bco] = nil
            ns.__ysT[bco] = nil
            if BG.__buildCo == bco then BG.__buildCo = nil end
        end
        if not BG.__buildCo and _G.DF_SGC ~= false and type(collectgarbage) == "function" and not BG.__buildGcDone then
            BG.__buildGcDone = true
            pcall(collectgarbage, "restart")
            pcall(collectgarbage, "setpause", 200)
            pcall(collectgarbage, "setstepmul", 200)
        end
    end

    local sco = BG.__sweepCo
    if sco and coroutine.status(sco) == "dead" then
        lims[sco] = nil
        ns.__ysT[sco] = nil
        if BG.__sweepCo == sco then BG.__sweepCo = nil end
        sco = nil
    end
    if sco and clk then
        local nowS = debugprofilestop()
        local sEnd = math.min(t0 + 0.50, math.max(nowS + 0.12, t0 + 0.36))
        local alive, okRun, errS = BG.PumpDriveCo(sco, sEnd, 0.08)
        if not okRun then BG.__lastSweepErr = tostring(errS) end
        if not alive or coroutine.status(sco) == "dead" then
            lims[sco] = nil
            ns.__ysT[sco] = nil
            if BG.__sweepCo == sco then BG.__sweepCo = nil end
        end
    end

    while true do
        local rco = BG.__renderCo
        if not rco then break end
        if coroutine.status(rco) ~= "dead" then
            if clk then
                local nowR0 = debugprofilestop()
                local rEnd = math.min(t0 + 0.82, math.max(nowR0 + 0.30, t0 + 0.56))
                local ok, err
                local guard = 0
                while coroutine.status(rco) ~= "dead" do
                    local nowR = debugprofilestop()
                    local rem = rEnd - nowR
                    if rem < 0.16 then break end
                    lims[rco] = math.min(0.45, math.max(0.12, rem - 0.15))
                    ns.__ysT[rco] = nowR
                    ok, err = coroutine.resume(rco)
                    if not ok then BG.__lastPumpErr = tostring(err); break end
                    guard = guard + 1
                    if guard > 8 then break end
                end
            else
                lims[rco] = 0.12
                local ok, err = coroutine.resume(rco)
                if not ok then BG.__lastPumpErr = tostring(err) end
            end
        end
        if coroutine.status(rco) == "dead" then
            lims[rco] = nil
            ns.__ysT[rco] = nil
            if BG.__renderCo == rco then BG.__renderCo = nil end
            if BG.__renderCo == nil then BG.__phase = nil end
            local doneFn = BG.__renderOnDone
            BG.__renderOnDone = nil
            if type(doneFn) == "function" then pcall(doneFn) end
            if BG.__pend then
                BG.__pend = false
                local pp = nil
                if not BG.__pendFull then pp = BG.__pendPhase end
                BG.__pendFull = false
                BG.__pendPhase = nil
                BG.RequestRender(pp)
            end
        end
        if BG.__renderCo == nil then break end
        if clk and debugprofilestop() >= t0 + 0.68 then break end
    end

    if BG.AutoPreTick and ns.PageVisible(BG.page) and BG.__sweepCo == nil and not BG.needNames and not BG.needScores
        and BG.__buildCo == nil and BG.__renderCo == nil and clk then
        BG.AutoPreTick(t0, clk)
    end

    if BG.__renderCo == nil and BG.__buildCo == nil and BG.__sweepCo == nil and BG.__autoCo == nil and not BG.__autoPreCo
        and not BG.needNames and not BG.needScores and ns.PageVisible(BG.page) and not BG.InputBusy() and clk and BG.PrewarmQuantum then
        local pwEnd = t0 + 0.55
        while debugprofilestop() < pwEnd do
            if not BG.PrewarmQuantum(pwEnd, clk, nil) then break end
        end
    end

    local st = BG.__pumpStat
    if not st then st = { frames = 0, maxMs = 0, sumMs = 0, over1 = 0 }; BG.__pumpStat = st end
    local dt = clk and (debugprofilestop() - t0) or 0
    st.frames = st.frames + 1
    st.sumMs = st.sumMs + dt
    if dt > st.maxMs then st.maxMs = dt end
    if dt >= 1.0 then st.over1 = st.over1 + 1 end

    local needPw = (type(BG.PrewarmHasWork) == "function") and BG.PrewarmHasWork() or false
    local preBusy = (type(BG.AutoPreBusy) == "function") and BG.AutoPreBusy() or false
    local busy = (BG.__autoCo ~= nil) or (BG.__buildCo ~= nil) or (BG.__renderCo ~= nil) or (BG.__sweepCo ~= nil) or preBusy or (needPw and ns.PageVisible(BG.page))
    if BG.__pumpFrame and BG.__pumpArmed and not busy then
        BG.__pumpArmed = false
        BG.__pumpFrame:SetScript("OnUpdate", nil)
    end
    if BG.UpdateProgress and (BG.__progDirty or (BG.__progActive and clk and debugprofilestop() - (BG.__progLastMs or 0) >= 100)) then
        BG.__progDirty = nil
        BG.UpdateProgress(false)
    end
end

function BG.PrewarmHasWork()
    if not BG.built or not ns.PageVisible(BG.page) then return false end
    if not BG.sel then return false end
    return BG.__pwDoneSig ~= BG.PrewarmSig()
end

function BG.PrewarmSig()
    return tostring(BG.cls) .. "|" .. tostring(BG.sel) .. "|" .. tostring(BG.wGen or 0)
end

function BG.PrewarmEnsureState()
    local sig = BG.PrewarmSig()
    local pw = BG.__pw
    if pw and pw.sig == sig then return pw end
    if pw and pw.co then
        ns.__ysLimit[pw.co] = nil
        ns.__ysT[pw.co] = nil
    end
    local dir = SPEC_DIR[BG.cls] or {}
    local order = {}
    for _, sr in ipairs(dir) do
        if sr.key ~= BG.tspec then order[#order + 1] = sr end
    end
    for _, sr in ipairs(dir) do
        if sr.key == BG.tspec then order[#order + 1] = sr end
    end
    local vol60 = BG.vol
    for i, v in ipairs(VOLS or {}) do
        if v.lv == 60 then vol60 = i break end
    end
    pw = { sig = sig, order = order, idx = 1, co = nil, doneT = nil, vol = vol60 }
    BG.__pw = pw
    return pw
end

function BG.PrewarmMakeCo(pw, sr)
    local doneT = { v = false }
    local rkeySel = BG.sel
    local trace = BG.__pwTrace or {}
    BG.__pwTrace = trace
    local targetKey = tostring(sr.key)
    local co = coroutine.create(function()
        trace[#trace+1] = "enter:" .. targetKey .. ":tspec=" .. tostring(BG.tspec) .. ":sel=" .. tostring(rkeySel)
        local sp = SpecRec()
        if not sp then doneT.v = true trace[#trace+1] = "nosp:" .. targetKey return end
        local rkey = rkeySel and RowsKey(rkeySel) or nil
        local mainBoth = false
        if rkey == "main-hand" then
            rkey = MainKey(sp)
            mainBoth = (rkeySel == "main")
        elseif rkey == "off-hand" and BG.OneHandOnly() then
            rkey = "shield"
        elseif rkey == "off-hand" and BG.OneOnlyLock() then
            rkey = "off-wep"
        end
        local offLocked = (rkeySel == "off" and BG.MainDisp(sp) == "two-hand")
        if rkeySel and rkey and not offLocked then
            local w, lv, wornId, listCtx, vKey = BG.BrowserPrep(sp, rkey, mainBoth, offLocked)
            local vc = BG.__bwViewCache
            local hasBefore = (vc and vc[vKey]) and true or false
            trace[#trace+1] = "prep:" .. targetKey .. ":keyTs=" .. tostring(string.match(vKey, "^[^|]*|[^|]*|[^|]*|[^|]*|[^|]*|([^|]*)|")) .. ":has=" .. tostring(hasBefore)
            if not hasBefore then
                local pool, list, needS, mx, isWep = BG.BuildBrowserList(sp, rkey, mainBoth, w, listCtx, lv)
                local vc2 = BG.__bwViewCache
                if not vc2 then vc2 = {}; BG.__bwViewCache = vc2 end
                local cn = 0
                for _ in pairs(vc2) do cn = cn + 1 end
                if cn >= 32 then for ck in pairs(vc2) do vc2[ck] = nil end end
                BG.__pwStoreCount = (BG.__pwStoreCount or 0) + 1
                vc2[vKey] = { pool = pool, list = list, mx = mx, isWep = isWep, needS = needS, stGen = BG.__statsGen or 0, dpsG = dpsGen, lootN = (BG.LOOT_LIVE and BG.LOOT_LIVE.n or 0), prew = true }
                trace[#trace+1] = "stored:" .. targetKey .. ":vc2same=" .. tostring(vc2 == BG.__bwViewCache)
            end
        else
            trace[#trace+1] = "skipcond:" .. targetKey .. ":rk=" .. tostring(rkey) .. ":ol=" .. tostring(offLocked)
        end
        doneT.v = true
    end)
    pw.doneT = doneT
    return co
end

function BG.PrewarmQuantum(tEnd, clk, dg)
    if not BG.PrewarmHasWork() then return false end
    local pw = BG.PrewarmEnsureState()
    if not pw or pw.idx > #(pw.order or {}) then return false end
    local sr = pw.order[pw.idx]
    if not sr or not sr.key then
        pw.idx = pw.idx + 1
        if pw.idx > #pw.order then BG.__pwDoneSig = pw.sig; BG.__pw = nil end
        return false
    end
    if not pw.co then
        pw.co = BG.PrewarmMakeCo(pw, sr)
    end
    local co = pw.co
    local lims = ns.__ysLimit
    local saved = pw.saved
    if not saved then saved = {}; pw.saved = saved end
    saved[1], saved[2], saved[3], saved[4] = BG.tspec, BG.spec, BG.wRole, BG.pkey
    saved[5], saved[6], saved[7], saved[8] = BG.vol, BG.bwArmorSel, BG.bwArmorSelKey, BG.scanBudget
    BG.tspec = sr.key
    BG.spec = (sr.role == "tank") and "tank" or "pve"
    BG.wRole = (sr.role == "tank") and nil or sr.key
    BG.pkey = nil
    BG.vol = pw.vol
    BG.bwArmorSel = nil
    BG.bwArmorSelKey = nil
    BG.scanBudget = 0
    lims[co] = 0.12
    local r0 = clk and debugprofilestop() or 0
    if clk then ns.__ysT[co] = r0 end
    local ok = coroutine.resume(co)
    BG.tspec = saved[1]
    BG.spec = saved[2]
    BG.wRole = saved[3]
    BG.pkey = saved[4]
    BG.vol = saved[5]
    BG.bwArmorSel = saved[6]
    BG.bwArmorSelKey = saved[7]
    BG.scanBudget = saved[8]
    if clk and dg then
        local pdt = debugprofilestop() - r0
        dg.pwMs = dg.pwMs + pdt
        if pdt > dg.pwMax then dg.pwMax = pdt end
        if pdt > 0.45 and #dg.slow < 40 then
            dg.slow[#dg.slow + 1] = string.format("W:%.2f@%s", pdt, tostring(_G.DF_SECDISP))
        end
    end
    if not ok then BG.__pwErrs = (BG.__pwErrs or 0) + 1 end
    if coroutine.status(co) == "dead" then
        lims[co] = nil
        ns.__ysT[co] = nil
        pw.co = nil
        pw.doneT = nil
        pw.idx = pw.idx + 1
        if pw.idx > #pw.order then BG.__pwDoneSig = pw.sig; BG.__pw = nil end
    end
    return true
end

function BG.Open()
    if not BG.built then return end
    if BG.PumpArm then BG.PumpArm() end
    BG.__phase = nil
    if BG.SyncFilterPop then BG.SyncFilterPop() end
    BG._sweepFails = 0
    BG.__wantDefault = nil
    if not BG.usingPlan then
        if BG.autoPlan then BG.UseAutoPlan(BG.autoPlan) else BG.UseDefaultPlan() end
    end
    if BG.needNames or BG.needScores then BG.ScheduleSweep() end
    BG.RequestRender()
    if BG.UpdateProgress then BG.UpdateProgress(true) end
end

function BG.Refresh()
    if not BG.built then return end
    BG.__phase = nil
    BG.RequestRender()
end

function BG.InputBusy()
    local focus = _G.GetCurrentKeyBoardFocus and _G.GetCurrentKeyBoardFocus()
    if focus and focus.HasFocus and focus:HasFocus() then return true end
    for _, r in ipairs(BG.planRows or {}) do
        if r.__renaming or (r.edit and r.edit.IsShown and r.edit:IsShown()) then return true end
    end
    return false
end

function BG.ToggleFilterPop()
    if not BG.filterPop then return end
    local show = not BG.filterPop:IsShown()
    if show and BG.InstView then BG.InstView(false) end
    BG.filterPop:SetShown(show)
    if BG.filterBtn then
        SetButtonSelected(BG.filterBtn, show)
    end
    if show and BG.SyncFilterPop then BG.SyncFilterPop() end
end

function BG.SyncFilterPop()
    if BG.usableTg then BG.usableTg:SetChecked(BG.onlyUsable) end
    if BG.filterLvBox then
        BG.filterLvBox:SetText(BG.filterLv and tostring(BG.filterLv) or "")
    end
    if BG.instBtnLbl then
        local sel, tot = BG.InstCount()
        BG.instBtnLbl:SetText(format(L["已选 %d/%d"], sel, tot))
    end
    if BG.PaintInstRows and BG.instView then BG.PaintInstRows() end
    for id, bt in pairs(BG.srcRows or {}) do
        local on = BG.srcSet[id] and true or false
        bt.ring:SetShown(not on)
        bt.disc:SetShown(on)
        bt.tick:SetShown(on)
        if on then
            bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
            bt.tick:SetVertexColor(1, 1, 1, 1)
            bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        else
            bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1))
        end
    end
end

function BG.GeneratePlan()
    BG.StartManualGen()
end

function BG.SetSlot(slotKey, itemID)
    if not slotKey then return end
    if itemID and BG.OneOnly() and BG.SlotOfAny and BG.SlotOfAny(itemID) == "two-hand" then return end
    local sp = SpecRec()
    local dk = DataKey(sp, slotKey)
    if slotKey == "off" then
        if itemID then BG.cur["two-hand"] = nil end
        dk = OffKey(sp)
    elseif slotKey == "main" or slotKey == "two-hand" or slotKey == "main-hand" then
        if itemID == nil then
            BG.cur["two-hand"] = nil
            BG.cur["main-hand"] = nil
        elseif BG.SlotOfAny and BG.SlotOfAny(itemID) == "two-hand" and not BG.OneHandOnly() then
            dk = "two-hand"
            BG.cur["main-hand"] = nil
            BG.cur["off-hand"] = nil
            BG.cur["held"] = nil
            BG.cur["shield"] = nil
        else
            dk = "main-hand"
            BG.cur["two-hand"] = nil
        end
    end
    if itemID == nil then
        BG.cur[dk] = nil
    else
        BG.cur[dk] = itemID
        if dk == "trinket" and BG.cur["trinket2"] == itemID then
            BG.cur["trinket2"] = nil
        elseif dk == "trinket2" and BG.cur["trinket"] == itemID then
            BG.cur["trinket"] = nil
        end
    end
    BG.RequestRender()
end

function BG.SelectSlot(slotKey)
    BG.sel = slotKey
    BG.__bwBusy = true
    BG.__bwBusyT = debugprofilestop()
    if _G.DF_BisProgress then pcall(_G.DF_BisProgress.Show, 0.05, L["正在筛选备选"], "bis") end
    if type(C_Timer) == "table" and C_Timer.After then
        BG.__bwBusySeq = (BG.__bwBusySeq or 0) + 1
        local seq = BG.__bwBusySeq
        C_Timer.After(12, function()
            if BG.__bwBusySeq ~= seq then return end
            if not (BG.__bwBusy or BG.__bwWaitSweep) then return end
            BG.__bwBusy = nil
            BG.__bwBusyT = nil
            BG.__bwWaitSweep = nil
            if BG.UpdateProgress then BG.UpdateProgress(true) end
        end)
    end
    if BG.UpdateProgress then BG.UpdateProgress(true) end
    BG.RequestRender()
end

function BG.SelectClass(slug)
    BG.__clsPicked = true
    BG.__dollEnchReady = nil
    BG.cls = slug
    BG.cur = {}
    BG.ench = {}
    BG.usingPlan = nil
    BG.autoPlan = nil
    BG.AutoJobCancel()
    BG.sel = nil
    BG.side = nil
    BG.pkey = nil
    local dir = SPEC_DIR[slug] or {}
    local first = dir[1]
    BG.tspec = first and first.key or nil
    local ds = (first and first.role == "tank") and "tank" or "pve"
    local c = ClassRec()
    local okSpec = false
    if c then
        for _, sp in ipairs(c.specs) do
            if sp.id == ds then okSpec = true break end
        end
        if not okSpec and c.specs[1] then ds = c.specs[1].id end
    end
    BG.spec = ds
    local wr = (first and first.role ~= "tank") and first.key or nil
    local wrChanged = (BG.wRole ~= wr)
    BG.wRole = wr
    BG.__userSwitchT = GetTime and GetTime() or 0
    BG.__userSwitchKey = BG.tspec
    BG.__switchLabel = (first and (L[first.label] or first.label)) or ClassName(slug)
    SyncSpecFromTspec()
    BG.__noScan = true
    PaintTopbar()
    if BG.built and BG.dollCells then PaintDoll() end
    if wrChanged then
        SaveWeightPrefs()
        BumpWeights()
    end
    BG._sweepFails = 0
    BG._sweepMiss = nil
    BG.needNames = true
    BG.needScores = true
    if not BG.UseDefaultPlan() then
        BG.RequestRender()
    end
    if BG.StartSpecProg then
        local specTxt = (first and (L[first.label] or first.label)) or ""
        BG.StartSpecProg(tostring(ClassName(slug)) .. " · " .. tostring(specTxt), L["正在切换职业"], 6.0)
    end
    if BG.UpdateProgress then BG.UpdateProgress(true) end
    if BG.PumpArm then BG.PumpArm() end
end

function BG.SelectSpec(id)
    BG.spec = id
    BG.pkey = nil
    BG.side = nil
    BG.cur = {}
    BG.ench = {}
    BG.usingPlan = nil
    BG.autoPlan = nil
    BG._sweepFails = 0
    BG._sweepMiss = nil
    if not BG.UseDefaultPlan() then
        BG.RequestRender()
    end
    if ns.BagArrow then ns.BagArrow.Revalidate() end
end

function BG.SavePlan()
    local sp = SpecRec()
    if not sp then return end
    local plans = PlansFor(BG.cls)
    local items, seen = {}, {}
    for _, key in ipairs(ALL_SLOT_KEYS) do
        local dk = DataKey(sp, key)
        if key == "two-hand" or key == "main-hand" then dk = BG.MainDisp(sp) end
        if not seen[dk] then
            seen[dk] = true
            local id = CurItem(sp, dk)
            if not id and BG.usingPlan == nil and BG.autoPlan == nil then id = RecItem(sp, dk) end
            if id then items[dk] = id end
        end
    end
    BG.FixWeaponPair(items)
    BG.FixDupTrinket(items)
    local enchs = {}
    for _, dk in ipairs(ALL_SLOT_KEYS) do
        local eid = CurEnch(sp, dk)
        if eid then enchs[dk] = eid end
    end
    if items.shield then
        local picked = BG.ench and BG.ench.shield
        if picked then
            for _, row in ipairs(BG.enchList or {}) do
                if row.__equipment == "shield" and (row.item or 0) == (picked or 0) then
                    enchs.shield = { slot = "shield", name = EnchLabel(row), eff = row.eff, item = row.item, spell = row.spell }
                    break
                end
            end
        else enchs.shield = nil end
    end
    local srcLv = (BG.usingPlan and BG.usingPlan.manual and BG.usingPlan.vol) or CurVol().lv
    local p = { name = format(L["%d级 · %s · 我的方案 %d"], srcLv, TSpecLabel(), #plans + 1),
                items = items, enchs = enchs, tspec = BG.tspec,
                vol = srcLv }
    plans[#plans + 1] = p
    BG.cur = {}
    BG.ench = {}
    BG.usingPlan = p
    BG.autoPlan = nil
    BG.AutoJobCancel()
    BG.RequestRender()
end

function BG.UsePlan(plan)
    BG.cur = {}
    BG.ench = {}
    BG.usingPlan = plan
    BG.autoPlan = nil
    BG.AutoJobCancel()
    BG.pkey = nil
    if plan then
        if plan.enchs and plan.enchs.shield then
            local row = plan.enchs.shield
            if type(row) == "table" and row.slot == "shield" and (row.spell or row.item) then BG.ench.shield = row.spell or row.item
            elseif type(row) == "string" then BG.ench.shield = row end
        end
        if plan.vol then
            for i, v in ipairs(VOLS) do
                if v.lv == plan.vol then BG.vol = i break end
            end
        end
        if plan.tspec and not plan.guide then
            for _, sr in ipairs(SPEC_DIR[BG.cls] or {}) do
                if sr.key == plan.tspec then
                    local __oldTs = BG.tspec
                    BG.tspec = sr.key
                    if __oldTs and __oldTs ~= sr.key and BG.StartSpecProg then BG.StartSpecProg(L[sr.label] or sr.label) end
                    if sr.role == "tank" then
                        if BG.wRole ~= nil then
                            BG.wRole = nil
                            SaveWeightPrefs()
                            BumpWeights()
                        end
                        BG.spec = "tank"
                    else
                        if BG.wRole ~= sr.key then
                            BG.wRole = sr.key
                            SaveWeightPrefs()
                            BumpWeights()
                        end
                        BG.spec = "pve"
                    end
                    SyncSpecFromTspec()
                    break
                end
            end
        elseif plan.spec then
            local c = ClassRec()
            if c then
                for _, sp in ipairs(c.specs) do
                    if sp.id == plan.spec then BG.spec = plan.spec end
                end
            end
        end
    end
    BG._sweepFails = 0
    BG._sweepMiss = nil
    BG.__appliedTSpec = plan and BG.tspec or nil
    BG.RequestRender()
end

function BG.ResetToRec()
    BG.cur = {}
    BG.ench = {}
    BG.usingPlan = nil
    BG.autoPlan = nil
    BG.AutoJobCancel()
    local sp = SpecRec()
    if sp and BG.tspec and sp.tspec ~= BG.tspec then
        BG.UseAutoPlan("dungeon")
        return
    end
    BG.RequestRender()
end

function BG.SweepNames()
    if not BG.built then
        BG._sweepQueued = false
        return
    end
    local wantScoresStart = BG.needScores and true or false
    if not ns.PageVisible(BG.page) then
        BG._sweepQueued = false
        return
    end
    BG.needNames = false
    BG.needScores = false
    local co = coroutine.running and coroutine.running() or nil
    local inCo = (co ~= nil)
    local __resume = (not inCo) and (BG.__swI ~= nil) or false
    if __resume then
        BG.needNames = BG.__swNeedN and true or false
        BG.needScores = BG.__swNeedS and true or false
    end
    local dpsScanN = __resume and (BG.__swDps or 0) or 0
    local miss = __resume and (BG.__swMiss or 0) or 0
    local gained = __resume and (BG.__swGain or 0) or 0
    local sp = SpecRec()
    BG.scanBudget = (wantScoresStart or __resume) and (__resume and (BG.__swScan or 0) or 4) or 0
    BG._sweepQueued = true
    local wEff = EffWeights()
    if not BG.__statMiss then BG.__statMiss = {} end
    local sMiss = BG.__statMiss
    if sp then
        if not __resume then
            for _, key in ipairs(ALL_SLOT_KEYS) do
                if ns.__yslice then ns.__yslice() end
                local id = CurItem(sp, key)
                if id then
                    local _, ok = DG.ItemName(id)
                    if not ok then
                        miss = miss + 1
                        BG.needNames = true
                        DG.RequestItem(id)
                    end
                end
                local eid = CurEnch(sp, key)
                if eid ~= nil then
                    local tok = (type(eid) == "table") and (eid.item or eid.spell) or eid
                    if type(tok) == "number" then
                        local mapItem = ns.BisEnchSpellItem and ns.BisEnchSpellItem[tok]
                        local mapName = ns.BisEnchSpellName and ns.BisEnchSpellName[tok]
                        local tokOk = false
                        if type(mapItem) == "number" then
                            local _, iok = DG.ItemName(mapItem)
                            if iok then tokOk = true end
                        elseif type(mapName) == "string" and mapName ~= "" then
                            tokOk = true
                        elseif C_Spell and type(C_Spell.GetSpellInfo) == "function" then
                            local sok, info = pcall(C_Spell.GetSpellInfo, tok)
                            if sok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
                                tokOk = true
                            end
                        end
                        if (not tokOk) and type(mapItem) ~= "number" then
                            local _, iok = DG.ItemName(tok)
                            if iok then tokOk = true end
                        end
                        if not tokOk then
                            miss = miss + 1
                            BG.needNames = true
                            if DG.RequestItem then
                                local reqId = (type(mapItem) == "number") and mapItem or tok
                                pcall(DG.RequestItem, reqId)
                            end
                        end
                    end
                end
            end
        end
        local __pool = BG.bwList
        if type(__pool) ~= "table" or #__pool == 0 then __pool = BG.pool or {} end
        local __i = __resume and (BG.__swI or 1) or 1
        local __stop = inCo and #__pool or math.min(#__pool, __i + 19)
        for k = __i, __stop do
            if inCo and k > __i and (k - __i) % 32 == 0 and not ns.PageVisible(BG.page) then
                BG.scanBudget = nil
                BG._sweepQueued = false
                return
            end
            if ns.__yslice then ns.__yslice() end
            local row = __pool[k]
            if row then
                local rid = row.item or row.id or row[1]
                if rid then
                    local _, ok = DG.ItemName(rid)
                    if not ok then
                        miss = miss + 1
                        BG.needNames = true
                        DG.RequestItem(rid)
                    end
                    if (wantScoresStart or __resume) and row.cat and statCache[rid] == nil and not sMiss[rid] then
                        if not askedItem[rid] then
                            askedItem[rid] = true
                            local gm = ns.GearModule
                            if gm and gm.AskItem then gm.AskItem(rid) end
                        end
                        local scSw = ItemScore(rid, wEff)
                        if type(scSw) == "number" and row.score == nil then row.score = scSw end
                        if statCache[rid] ~= nil then
                            gained = gained + 1
                        elseif not sMiss[rid] then
                            BG.needScores = true
                        end
                    end
                    if row.isWep and row.cat and dpsCache[rid] == nil and not dpsMiss[rid] then
                        if dpsScanN < 12 then
                            dpsScanN = dpsScanN + 1
                            ScanDps(rid)
                        else
                            BG.needScores = true
                        end
                    end
                end
                if row.src and row.src.t == "quest" and row.src.q and type(DG.QuestName) == "function" then
                    local qid = tonumber(row.src.q)
                    if qid then
                        local _, qok = DG.QuestName(qid)
                        if not qok then miss = miss + 1; BG.needNames = true end
                    end
                end
            end
        end
        if __stop < #__pool then
            BG.__swI = __stop + 1
            BG.__swMiss = miss
            BG.__swGain = gained
            BG.__swScan = (type(BG.scanBudget) == "number") and math.max(0, BG.scanBudget) or 0
            BG.__swDps = dpsScanN
            BG.__swNeedN = BG.needNames and true or false
            BG.__swNeedS = BG.needScores and true or false
            BG.scanBudget = nil
            BG._sweepQueued = true
            if type(C_Timer) == "table" and C_Timer.After then
                C_Timer.After(0, function() BG._sweepQueued = false; BG.SweepNames() end)
            else
                BG._sweepQueued = false
            end
            return
        end
        if (wantScoresStart or __resume) and BG.baseWep and BG.baseId and dpsCache[BG.baseId] == nil and not dpsMiss[BG.baseId] then
            if dpsScanN < 12 then
                dpsScanN = dpsScanN + 1
                ScanDps(BG.baseId)
            else
                BG.needScores = true
            end
        end
        for _, r in ipairs(BG.enchRows or {}) do
            if r.__ench and r.__ench.item then
                local _, ok = DG.ItemName(r.__ench.item)
                if not ok then miss = miss + 1; BG.needNames = true; DG.RequestItem(r.__ench.item) end
            end
        end
    end
    BG.scanBudget = nil
    BG.__swI = nil
    BG.__swMiss = nil
    BG.__swGain = nil
    BG.__swScan = nil
    BG.__swDps = nil
    BG.__swNeedN = nil
    BG.__swNeedS = nil
    BG._sweepQueued = false
    BG.__sweepRoundDone = true
    local prevMiss = BG._sweepMiss
    BG._sweepMiss = miss
    if miss < 1 or prevMiss == nil or miss < prevMiss or gained > 0 then
        BG._sweepFails = 0
    else
        BG._sweepFails = math.min((BG._sweepFails or 0) + 1, 6)
    end
    local finalClean = (miss == 0 and not BG.needNames and not BG.needScores)
    BG.__swLast = { miss = miss, gained = gained, prevMiss = prevMiss, needN = BG.needNames, needS = BG.needScores, fails = BG._sweepFails }
    local hadMissRows = false
    local resetP = (prevMiss == nil or miss < prevMiss or gained > 0 or finalClean)
    for _, r in ipairs(BG.bwRows or {}) do
        if r.__nmMiss then
            hadMissRows = true
            if resetP then r.__painted = false end
        end
    end
    local newWork = (gained > 0) or (prevMiss ~= nil and miss < prevMiss) or hadMissRows
    local shouldRender = false
    local doRescore = (gained > 0)
    if newWork then
        local nowSec = (type(GetTime) == "function") and GetTime() or 0
        local gap = nowSec - (BG.__lastSwRenderT or -10)
        local needGap = doRescore and 0.5 or 0.35
        if finalClean and hadMissRows and not doRescore then
            shouldRender = true
        elseif gap >= needGap then
            shouldRender = true
            if nowSec > 0 then BG.__lastSwRenderT = nowSec end
        end
    end
    if shouldRender then
        if doRescore then
            BG.__bwRescorePool = true
            BG.RequestRender()
        elseif (prevMiss ~= nil and miss < prevMiss) or (finalClean and hadMissRows) then
            BG.RequestRender()
        else
            BG.RequestRender(4)
        end
    end
    if (BG.needNames or BG.needScores) and (BG._sweepFails or 0) < 6 then
        BG.ScheduleSweep()
    end
    if BG.__bwWaitSweep then
        local first = BG.bwList and BG.bwList[1]
        local scored = first ~= nil and first.score ~= nil
        local empty = not (BG.bwList and #BG.bwList > 0)
        if scored or empty then BG.__bwWaitSweep = nil end
    end
    BG.__progDirty = true
    if BG.UpdateProgress then BG.UpdateProgress() end
end

function BG.ScheduleSweep()
    if BG._sweepQueued then return end
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    if (BG._sweepFails or 0) >= 6 then return end
    BG._sweepQueued = true
    local fails = BG._sweepFails or 0
    local wait = 0.05
    if fails > 0 then
        wait = 0.5 * (2 ^ math.min(fails, 5))
        if wait > 10 then wait = 10 end
    end
    C_Timer.After(wait, function()
        BG._sweepQueued = false
        if BG.RunSweepAsync then BG.RunSweepAsync() else BG.SweepNames() end
    end)
end

function BG.RunSweepAsync()
    if not BG.built or not ns.PageVisible(BG.page) then
        BG._sweepQueued = false
        return
    end
    if type(CreateFrame) ~= "function" or type(coroutine) ~= "table" then
        BG.SweepNames()
        return
    end
    local cur = BG.__sweepCo
    if cur and coroutine.status(cur) ~= "dead" then return end
    local co = coroutine.create(BG.SweepNames)
    BG.__sweepCo = co
    BG._sweepQueued = true
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysLimit[co] = 0.12
    BG.PumpArm()
end

local function IsTrackedBisItem(itemID)
    if type(itemID) ~= "number" then return true end
    if askedItem and askedItem[itemID] then return true end
    if BG.baseId == itemID then return true end
    local sp = SpecRec()
    if sp then
        for _, key in ipairs(ALL_SLOT_KEYS) do
            if CurItem(sp, key) == itemID or CurEnch(sp, key) == itemID then return true end
        end
    end
    local pool = BG.__pPool
    if type(pool) ~= "table" or #pool == 0 then pool = BG.pool end
    for i = 1, #(pool or {}) do
        local r = pool[i]
        local rid = type(r) == "table" and (r.item or r.id or r[1]) or nil
        if rid == itemID then return true end
    end
    for _, r in ipairs(BG.enchRows or {}) do
        if r.__ench and r.__ench.item == itemID then return true end
    end
    return false
end

function BG.OnItemData(itemID)
    if not BG.built then return end
    if not ns.PageVisible(BG.page) then return end
    if type(itemID) == "number" then
        if not IsTrackedBisItem(itemID) then return end
        scoreCache[itemID] = nil
        statCache[itemID] = nil
        if BG.__scCaches then
            for _, bk in pairs(BG.__scCaches) do bk[itemID] = nil end
        end
        if BG.__statMiss then BG.__statMiss[itemID] = nil end
        if tipStatCache then tipStatCache[itemID] = nil end
        BG.__statsGen = (BG.__statsGen or 0) + 1
        BG.__itemInfoVer = (BG.__itemInfoVer or 1) + 1
    else
        if BG.ClearScoreCache then BG.ClearScoreCache() end
    end
    BG.needNames = true
    BG.needScores = true
    if BG._itemRepaint then return end
    local nowMs = 0
    if type(debugprofilestop) == "function" then nowMs = debugprofilestop() end
    local wait = 0.05
    if nowMs > 0 and BG.__evtT and (nowMs - BG.__evtT) < 250 then wait = 0.25 end
    BG.__evtT = nowMs
    BG._itemRepaint = true
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(wait, function()
            BG._itemRepaint = false
            if not BG._sweepQueued and (BG.needNames or BG.needScores) then
                if BG.RunSweepAsync then BG.RunSweepAsync() else BG.SweepNames() end
            end
            if BG.__dollNameMiss and BG.RequestRender then BG.RequestRender(1) end
        end)
    else
        BG._itemRepaint = false
    end
end

function BG.EnsureCellDetBt(c)
    if c.detBt then return c.detBt end
    c.detBt = NewButton(c, L["查看详情"], 32, 32, 11)
    c.detBt:SetPushedTextOffset(0, 0)
    c.detBt:SetFrameLevel((c:GetFrameLevel() or 0) + 6)
    SetButtonSelected(c.detBt, false)
    local dbbg = c.detBt:CreateTexture(nil, "BORDER")
    dbbg:SetAllPoints()
    dbbg:SetColorTexture(0, 0, 0, 0.80)
    c.detBt.__bg = dbbg
    local dfs = c.detBt:GetFontString()
    if dfs then
        dfs:SetPoint("CENTER", 0, 0)
        dfs:SetSize(30, 30)
        dfs:SetJustifyH("CENTER")
        dfs:SetJustifyV("MIDDLE")
        dfs:SetWordWrap(true)
        dfs:SetTextColor(1, 1, 1, 1)
    end
    c.detBt:SetAllPoints(c.icon)
    c.detBt:Hide()
    c.detBt:SetScript("OnClick", function()
        local sp = SpecRec()
        local id = CurItem(sp, c.__key)
        if not id then return end
        if c.__key == "off" and BG.MainDisp(sp) == "two-hand" then return end
        ns.PlaySound(1)
        BG.JumpSearch(id, "item")
    end)
    c.detBt:SetScript("OnLeave", function()
        if not (c.IsMouseOver and c:IsMouseOver()) then c.detBt:Hide() end
    end)
    return c.detBt
end

local function MakeCell(parent, w, slotLabel, mirror)
    local c = CreateFrame("Button", nil, parent, BT)
    c:SetSize(w, 44)
    local hfx = ns.hui and ns.hui.HuiCardFX or nil
    if not (hfx and hfx(c, 6, 2)) then Cardify(c) end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(32, 32)
    c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(c.icon) end
    c.slotLabel = slotLabel
    c.name = MakeFS(c, 14, C_TEXT, "LEFT")
    c.name:SetWidth(w - 46 - 6)
    c.name:SetWordWrap(false)
    c.ench = MakeFS(c, 12, C_GREEN, "LEFT")
    c.ench:SetWordWrap(false)
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then c.ench:SetWidth(w-52) end
    c.dot = c:CreateTexture(nil, "OVERLAY")
    c.dot:SetSize(5, 5)
    c.dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.94, 0.71, 0.24, 1))
    c.dot:SetShown(false)
    if not mirror then
        c.icon:SetPoint("LEFT", c, "LEFT", 6, 0)
        c.name:SetPoint("TOPLEFT", c, "TOPLEFT", 46, -6)
        c.ench:SetPoint("TOPLEFT", c, "TOPLEFT", 46, -26)
    else
        c.icon:SetPoint("RIGHT", c, "RIGHT", -6, 0)
        c.name:SetPoint("TOPRIGHT", c, "TOPRIGHT", -46, -6)
        c.name:SetJustifyH("RIGHT")
        c.ench:SetPoint("TOPRIGHT", c, "TOPRIGHT", -46, -26)
        c.ench:SetJustifyH("RIGHT")
    end
    c:SetScript("OnEnter", function(self)
        if self.__huiCard then ns.hui.HuiCardState(self, "hover") end
        local sp = SpecRec()
        local id = CurItem(sp, self.__key)
        if id and not (self.__key == "off" and BG.MainDisp(sp) == "two-hand") then
            local clipped = ns.ForeverSkin and ns.ForeverSkin.IsActive() and self.ench:IsTruncated()
            ItemTip(self, id, clipped and { self.ench:GetText() } or nil)
            if BG.EnsureCellDetBt then BG.EnsureCellDetBt(self) end
            if self.detBt then self.detBt:Show() end
        elseif self.detBt then
            self.detBt:Hide()
        end
    end)
    c:SetScript("OnLeave", function(self)
        if self.__huiCard then ns.hui.HuiCardState(self, self.__sel and "hover" or "norm") end
        if not (self.IsMouseOver and self:IsMouseOver()) then
            TipOff()
            if self.detBt then self.detBt:Hide() end
        end
    end)
    return c
end

local function ClickSlot(key, dkey)
    return function(self)
        local sp = SpecRec()
        local id = CurItem(sp, key)
        if IsShiftKeyDown() then
            if id then
                LinkToChat(id)
                return
            end
        end
        if type(IsControlKeyDown) == "function" and IsControlKeyDown() then
            if id and DG and DG.TryOn then
                DG.TryOn(id)
                return
            end
        end
        BG.SelectSlot(dkey or key)
        ns.PlaySound(1)
    end
end

function BG.OpenClassMenu(owner)
    local items = {}
    for _, c in ipairs(BIS.classes or {}) do
        local color
        local rc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[CLASS_FILE[c.slug] or ""]
        if rc and rc.r then
            color = format("|cFF%02X%02X%02X",
                math.floor(rc.r * 255 + 0.5), math.floor(rc.g * 255 + 0.5),
                math.floor(rc.b * 255 + 0.5))
        end
        items[#items + 1] = {
            text = (c.slug == BG.cls and "● " or "") .. ClassName(c.slug),
            color = color,
            func = function() BG.SelectClass(c.slug) end,
        }
    end
    ns.hui.ShowMenu(items, { owner = owner })
end

local function BuildVBar(scroll, child, extra)
    local track = CreateFrame("Frame", nil, scroll:GetParent(), BT)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(track, 3, ns.hui.layer.L2)
    else
        track:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        track:SetBackdropColor(0, 0, 0, 0.25)
        track:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    track:SetWidth(7)
    track:SetFrameLevel((scroll:GetFrameLevel() or 0) + 10)
    track:Hide()
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    local tp = nil
    local tx = nil
    if ns.hui and ns.hui.BuildCapsule then
        tp = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
    else
        tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints()
        tx:SetColorTexture(1, 1, 1, 0.30)
    end
    thumb:SetScript("OnEnter", function()
        if tp then
            local L5 = ns.hui.layer.L5
            for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    thumb:SetScript("OnLeave", function()
        if tp then
            local L4 = ns.hui.layer.L4
            for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    local bar = { track = track }
    function bar.Update()
        local viewH = scroll:GetHeight()
        local contentH = child:GetHeight()
        if not scroll:IsVisible() or contentH <= viewH + 2 or viewH <= 0 then
            track:Hide()
            return
        end
        track:ClearAllPoints()
        track:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 7, -2)
        track:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 7, 2)
        track:Show()
        local trackH = track:GetHeight() - 2
        local maxScroll = contentH - viewH
        local vpos = scroll.GetVerticalScroll and scroll:GetVerticalScroll() or 0
        if type(vpos) ~= "number" then vpos = 0 end
        local frac = math.min(1, math.max(0, vpos / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (trackH - th))
    end
    scroll:SetScript("OnVerticalScroll", function()
        if extra then extra() end
        bar.Update()
    end)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = scroll:GetVerticalScroll()
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = track:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = child:GetHeight() - scroll:GetHeight()
            scroll:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    thumb:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
    return bar
end

function BG.AlignWhiteTitles()
    if BG.bwTitle then BG.bwTitle:SetWidth(44) end
    local names = { "specTitle", "planHead", "bwTitle", "statHead", "enchHead" }
    for _, k in ipairs(names) do
        local fs = BG[k]
        if fs and fs.SetPoint then
            local host = fs:GetParent()
            if host then
                fs:SetJustifyH("LEFT")
                fs:SetJustifyV("MIDDLE")
                fs:ClearAllPoints()
                fs:SetPoint("LEFT", host, "TOPLEFT", 8, -20)
            end
        end
    end
end

local function BuildSpecRow(parent, yt)
    local x, y = 8, yt
    BG.specTitle = MakeFS(parent, 16, C_WHITE, "LEFT")
    BG.specTitle:SetPoint("LEFT", parent, "TOPLEFT", 8, -20)
    BG.specTitle:SetText(L["配装"])
    local dd = NewButton(parent, ClassName(BG.cls), 91, 24, 14)
    dd:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    dd.lbl = dd:GetFontString()
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(dd, nil, nil, dd.lbl) end
    dd.lbl:ClearAllPoints()
    dd.lbl:SetPoint("LEFT", dd, "LEFT", 27, 0)
    local rc0 = RAID_CLASS_COLORS and RAID_CLASS_COLORS[CLASS_FILE[BG.cls] or ""]
    if rc0 and rc0.r then dd.lbl:SetTextColor(_G.DF_NS.VisualComp.RGB(rc0.r, rc0.g, rc0.b)) end
    local ic = dd:CreateTexture(nil, "ARTWORK")
    ic:SetSize(16, 16)
    ic:SetPoint("LEFT", dd, "LEFT", 6, 0)
    ic:SetTexture(ClassIconPath(BG.cls))
    dd.__icon = ic
    dd:SetScript("OnClick", function() BG.OpenClassMenu(dd) end)
    BG.ddBtn = dd
    x = x + 99
    BG.tspecBtns = {}
    for i = 1, 4 do
        local bt = NewButton(parent, "", 60, 24, 14)
        bt:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
        bt.lbl = bt:GetFontString()
        bt.lbl:ClearAllPoints()
        bt.lbl:SetPoint("LEFT", bt, "LEFT", 19, 0)
        bt.__icon = bt:CreateTexture(nil, "ARTWORK")
        bt.__icon:SetSize(14, 14)
        bt.__icon:SetPoint("LEFT", bt, "LEFT", 3, 0)
        bt.__icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        SetButtonSelected(bt, false)
        bt:SetScript("OnClick", function()
            local sr = (SPEC_DIR[BG.cls] or {})[i]
            if not sr then return end
            local already = (BG.tspec == sr.key)
            if already and BG.__paintedTSpec == sr.key and not BG.__renderCo and not BG.__pend and BG.usingPlan then return end
            ns.PlaySound(1)
            BG.__wantDefault = nil
            BG.__appliedTSpec = nil
            BG.__userSwitchT = GetTime and GetTime() or 0
            BG.__userSwitchKey = sr.key
            BG.__switchLabel = L[sr.label] or sr.label
            BG.tspec = sr.key
            BG.pkey = nil
            BG.cur = {}
            BG.ench = {}
            BG.usingPlan = nil
            if sr.role == "tank" then
                BG.spec = "tank"
                BG.wRole = nil
                SaveWeightPrefs()
            else
                BG.spec = "pve"
                if BG.wRole ~= sr.key then
                    BG.wRole = sr.key
                    SaveWeightPrefs()
                    BumpWeights()
                end
            end
            SyncSpecFromTspec()
            BG.spec = (sr.role == "tank") and "tank" or "pve"
            BG.pkey = nil
            BG._sweepFails = 0
            BG._sweepMiss = nil
            BG.needNames = true
            BG.needScores = true
            BG.__paintedTSpec = sr.key
            PaintTopbar()
            if BG.UpdateProgress then BG.UpdateProgress(true) end
            local seq0 = BG.__renderSeq or 0
            BG.UseDefaultPlan()
            if BG.StartSpecProg then BG.StartSpecProg(BG.__switchLabel) end
            if (BG.__renderSeq or 0) == seq0 then BG.RequestRender() end
            BG.__appliedTSpec = BG.usingPlan and BG.tspec or nil
            if BG.UpdateProgress then BG.UpdateProgress(true) end
            BG.PumpArm()
        end)
        BG.tspecBtns[i] = bt
        x = x + 68
    end
    return yt + 32
end

function BG.LayoutSpecBtns(force)
    local p1 = BG.panels and BG.panels[1]
    local tbs = BG.tspecBtns
    if not p1 or not tbs or #tbs < 1 then return end
    local dd = BG.ddBtn
    local leftOffset = 8
    local rightOffset = (p1:GetWidth() or 379) - 8
    if BG.dollCells then
        local minL, maxR = 1e9, -1e9
        for _, c in pairs(BG.dollCells) do
            local cl, cr = c:GetLeft(), c:GetRight()
            local pl = p1:GetLeft()
            if cl and cr and pl then
                if cl - pl < minL then minL = cl - pl end
                if cr - pl > maxR then maxR = cr - pl end
            end
        end
        if minL < 1e8 and maxR > -1e8 and maxR - minL > 40 then
            leftOffset = minL
            rightOffset = maxR
        end
    end
    local vis = {}
    for i = 1, #tbs do
        if tbs[i]:IsShown() then vis[#vis + 1] = tbs[i] end
    end
    local m = #vis
    if m < 1 then return end
    local gap = 8
    local btnVisInL, btnVisInR = 2.85, 3.0
    local ddVisInL, ddVisInR = 1.2, 1.5
    local frameLeft = leftOffset - btnVisInL
    local frameRight = rightOffset + btnVisInR
    local span = frameRight - frameLeft
    if span < 60 * m then return end
    local threeW = (span - 2 * gap) / 3
    local threeVisW = threeW - (btnVisInL + btnVisInR)
    local ddW = threeVisW + (ddVisInL + ddVisInR)
    local ddFrameRight = rightOffset + ddVisInR
    local btnW = (span - (m - 1) * gap) / m
    local pitch = btnW + gap
    local sig = string.format("%.2f|%.2f|%.2f|%d|%.2f", frameLeft, frameRight, btnW, m, ddW)
    if not force and p1.__specLaySig == sig then return end
    p1.__specLaySig = sig
    if dd then
        dd:ClearAllPoints()
        dd:SetSize(ddW, 24)
        dd:SetPoint("TOPRIGHT", p1, "TOPLEFT", ddFrameRight, -8)
    end
    for i = 1, #tbs do
        local bt = tbs[i]
        if bt then
            if i <= m and bt:IsShown() then
                bt:ClearAllPoints()
                bt:SetSize(btnW, 24)
                if i == m then
                    bt:SetPoint("TOPRIGHT", p1, "TOPLEFT", frameRight, -40)
                else
                    bt:SetPoint("TOPLEFT", p1, "TOPLEFT", frameLeft + (i - 1) * pitch, -40)
                end
                local lw = (bt.lbl and bt.lbl:GetStringWidth()) or 28
                if type(lw) ~= "number" or lw <= 0 then lw = 28 end
                local half = (14 + 5 + lw) / 2
                if bt.__icon then
                    bt.__icon:ClearAllPoints()
                    bt.__icon:SetPoint("LEFT", bt, "CENTER", -half, 0)
                end
                if bt.lbl then
                    bt.lbl:ClearAllPoints()
                    bt.lbl:SetPoint("LEFT", bt.__icon, "RIGHT", 5, 0)
                    bt.lbl:SetJustifyH("LEFT")
                end
            end
        end
    end
    if BG.AlignWhiteTitles then BG.AlignWhiteTitles() end
end

local function BuildDoll(parent, lt)
    BG.dollCells = {}
    local w, lh = 177, 52
    ns.__yslice()
    for i, key in ipairs(SLOTS_LEFT) do
        ns.__yslice()
        local c = MakeCell(parent, w, SLOT_NAMES[key] or key, false)
        c.__key = key
        c:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -(lt + (i - 1) * lh))
        c:SetScript("OnClick", ClickSlot(key))
        BG.dollCells[key] = c
    end
    local rx = 8 + w + 8
    for i, key in ipairs(SLOTS_RIGHT) do
        ns.__yslice()
        local c = MakeCell(parent, w, SLOT_NAMES[key] or key, true)
        c.__key = key
        c:SetPoint("TOPLEFT", parent, "TOPLEFT", rx, -(lt + (i - 1) * lh))
        c:SetScript("OnClick", ClickSlot(key))
        BG.dollCells[key] = c
    end
    local wy = lt + #SLOTS_RIGHT * lh
    for i, wk in ipairs({ { "main", L["主手"], false }, { "ranged", L["远程"], true } }) do
        local c = MakeCell(parent, w, wk[2], wk[3])
        c.__key = wk[1]
        c:SetPoint("TOPLEFT", parent, "TOPLEFT",
                   i == 1 and 8 or rx, -wy)
        c:SetScript("OnClick", ClickSlot(wk[1], wk[1] == "main" and "main" or nil))
        BG.dollCells[wk[1]] = c
    end
    local off = MakeCell(parent, w, L["副手"], false)
    off.__key = "off"
    off:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -(wy + 44 + 8))
    off:SetScript("OnClick", ClickSlot("off"))
    BG.dollCells["off"] = off
    local tg = CreateFrame("CheckButton", nil, parent)
    tg:SetSize(36, 20)
    tg:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
    tg:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -(wy + 44 + 8 + 44 + 6))
    if tg.SetHitRectInsets then tg:SetHitRectInsets(-8, -110, -6, -6) end
    tg:SetScript("OnClick", function(self)
        BG.fOneHand = not BG.fOneHand
        self:SetChecked(BG.fOneHand)
        SaveFilterPrefs()
        ns.PlaySound(1)
        if BG.usingPlan == nil and BG.autoPlan then
            BG.UseAutoPlan(BG.autoPlan)
        else
            BG.RequestRender()
        end
    end)
    tg:SetChecked(BG.fOneHand and true or false)
    BG.oneHandTg = tg
    local tl = MakeFS(parent, 14, C_TEXT, "LEFT")
    tl:SetPoint("LEFT", tg, "RIGHT", 6, 0)
    tl:SetWordWrap(false)
    tl:SetText(L["推荐单手武器"])
    BG.oneHandLbl = tl
    local tg2 = CreateFrame("CheckButton", nil, parent)
    tg2:SetSize(36, 20)
    tg2:EnableMouse(true)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg2) end
    tg2:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -(wy + 44 + 8 + 44 + 6 + 25))
    if tg2.SetHitRectInsets then tg2:SetHitRectInsets(-8, -120, -6, -6) end
    tg2:SetScript("OnClick", function(self)
        BG.fOneOnly = not BG.fOneOnly
        self:SetChecked(BG.fOneOnly)
        SaveFilterPrefs()
        ns.PlaySound(1)
        if BG.usingPlan == nil and BG.autoPlan then
            BG.UseAutoPlan(BG.autoPlan)
        else
            BG.RequestRender()
        end
    end)
    tg2:SetChecked(BG.fOneOnly and true or false)
    tg2:Hide()
    BG.oneOnlyTg = tg2
    local tl2 = MakeFS(parent, 14, C_TEXT, "LEFT")
    tl2:SetPoint("LEFT", tg2, "RIGHT", 6, 0)
    tl2:SetWordWrap(false)
    tl2:SetText(L["仅推荐单手武器"])
    tl2:Hide()
    BG.oneOnlyLbl = tl2
    if BG.LayoutSpecBtns then BG.LayoutSpecBtns(true) end
    return wy + 44 + 8 + 44
end

local function MakePlanRow(parent)
    local r = CreateFrame("Button", nil, parent, BT)
    r:SetHeight(PLAN_H)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local hfx = ns.hui and ns.hui.HuiCardFX or nil
    if not (hfx and hfx(r, 6, 2)) then Cardify(r) end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(r) end
    r.title = MakeFS(r, 14, C_TEXT, "LEFT")
    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -2)
    r.title:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 8, 2)
    r.title:SetWordWrap(false)
    r.title:SetPoint("RIGHT", r, "RIGHT", -30, 0)
    r.meta = MakeFS(r, 14, C_GREY, "LEFT")
    r.meta:SetShown(false)
    if r.SetClipsChildren then r:SetClipsChildren(true) end
    r.dot = CreateFrame("Frame", nil, r)
    r.dot:SetSize(14, 14)
    r.dot:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -8, 7)
    r.dot.ring = r.dot:CreateTexture(nil, "BACKGROUND")
    r.dot.ring:SetAllPoints()
    r.dot.ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
    r.dot.disc = r.dot:CreateTexture(nil, "BORDER")
    r.dot.disc:SetAllPoints()
    r.dot.disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    r.dot.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(C_GREEN[1], C_GREEN[2], C_GREEN[3]))
    r.dot.mark = r.dot:CreateTexture(nil, "OVERLAY")
    r.dot.mark:SetAllPoints()
    r.dot.mark:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
    r.dot:SetShown(false)
    r:SetScript("OnEnter", function(self)
        if self.__huiCard then ns.hui.HuiCardState(self, "hover") end
    end)
    r:SetScript("OnLeave", function(self)
        if self.__huiCard then ns.hui.HuiCardState(self, self.__sel and "hover" or "norm") end
    end)
    if ns.CreateEditBox then
        r.edit = ns.CreateEditBox(r, 190)
        r.edit:SetPoint("TOPLEFT", r, "TOPLEFT", 5, -3)
    else
        r.edit = CreateFrame("EditBox", nil, r, BT)
        r.edit:SetAllPoints()
    end
    r.edit:SetAutoFocus(false)
    r.edit:SetMaxLetters(16)
    r.edit:Hide()
    r.edit:SetScript("OnEnterPressed", function(self)
        local p = r.__plan
        local txt = self:GetText()
        if p and txt ~= "" then p.name = txt end
        self:ClearFocus()
        self:Hide()
        BG.RequestRender()
    end)
    r.edit:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        self:Hide()
    end)
    r.edit:SetScript("OnEditFocusLost", function(self)
        r.__renaming = nil
        r.title:Show()
        self:Hide()
    end)
    r:SetScript("OnClick", function(self, button)
        if button == "RightButton" and (self.__plan or self.__manual) then
            local p = self.__plan or BG.ManualPlan()
            if not p then return end
            if IsShiftKeyDown() then
                BG.DropPlan(p)
                if BG.usingPlan == p then BG.usingPlan = nil end
                BG.RequestRender()
                return
            end
            if p.manual then
                ns.hui.ShowMenu({
                    { text = L["应用此方案"], func = function() BG.UseManualPlan() end },
                    { text = L["删除方案"], func = function()
                        BG.DropPlan(p)
                        if BG.usingPlan == p then BG.usingPlan = nil end
                        BG.RequestRender()
                    end },
                }, { owner = self })
                return
            end
            self.edit:SetText(p.name or "")
            self.__renaming = true
            self.title:Hide()
            self.edit:Show()
            ns.FocusEdit(self.edit)
            return
        end
        if self.__blank then
            if button == "LeftButton" then
                BG.UseBlankPlan()
                ns.PlaySound(1)
            end
            return
        end
        if self.__plan then
            BG.UsePlan(self.__plan)
        elseif self.__auto then
            BG.UseAutoPlan(self.__auto)
        elseif self.__fixed then
            BG.UsePreRaid()
        elseif self.__manual then
            BG.UseManualPlan()
        elseif self.__guide and type(self.__guide.gitems) == "table" then
            if _G.DF_DEBUG_PLAN then
                local g = self.__guide
                local n = 0
                if type(g.gitems) == "table" then for _ in pairs(g.gitems) do n = n + 1 end end
                print("[BIS-PLAN] click guide id=" .. tostring(g.guide) .. " tab=" .. tostring(g.gtab) .. " gitems=" .. n)
            end
            local ok = BG.UseGuidePlan(self.__guide)
            if _G.DF_DEBUG_PLAN then print("[BIS-PLAN] UseGuidePlan ok=" .. tostring(ok)) end
        else
            BG.ResetToRec()
        end
        ns.PlaySound(1)
    end)
    return r
end

function BG.EnsureStatScroll(m2)
    if BG.statScroll and BG.statFullPool then
        return BG.statScroll, BG.statChild, BG.statBar, BG.statFullPool
    end
    local scroll = CreateFrame("ScrollFrame", nil, m2)
    if scroll.SetClipsChildren then scroll:SetClipsChildren(true) end
    scroll:EnableMouseWheel(true)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(196, 10)
    scroll:SetScrollChild(child)
    scroll:SetPoint("TOPLEFT", m2, "TOPLEFT", 4, -32)
    scroll:SetPoint("BOTTOMRIGHT", m2, "BOTTOMRIGHT", -14, 8)
    local bar = (BuildVBar and BuildVBar(scroll, child)) or nil
    scroll:SetScript("OnMouseWheel", function(_, delta)
        if DG.WheelScroll then DG.WheelScroll(scroll, child, delta) end
        if bar and bar.Update then bar.Update() end
    end)
    local pool = {}
    for i = 1, 64 do
        local rb = CreateFrame("Button", nil, child)
        rb:SetSize(196, 27)
        rb:EnableMouse(true)
        rb.mBg = rb:CreateTexture(nil, "ARTWORK")
        if rb.mBg then
            rb.mBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 1, 1, 0.09))
            rb.mBg:SetHeight(3)
            rb.mBg:Hide()
        end
        rb.mFill = rb:CreateTexture(nil, "ARTWORK")
        if rb.mFill then
            rb.mFill:SetHeight(3)
            rb.mFill:Hide()
        end
        rb.lab = MakeFS(rb, 13, C_TEXT, "LEFT")
        rb.lab:SetWordWrap(false)
        rb.val = MakeFS(rb, 13, C_GREEN, "RIGHT")
        rb.val:SetWordWrap(false)
        rb.sep = rb:CreateTexture(nil, "ARTWORK")
        if rb.sep then
            rb.sep:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.9961, 0.8235, 0.0039, 0.14))
            rb.sep:SetHeight(1)
            rb.sep:SetPoint("BOTTOMLEFT", rb, "BOTTOMLEFT", 2, 1)
            rb.sep:SetPoint("BOTTOMRIGHT", rb, "BOTTOMRIGHT", -6, 1)
            rb.sep:Hide()
        end
        rb:SetScript("OnEnter", function(self)
            if self.__statDef and BG.ShowGearStatTip then BG.ShowGearStatTip(self) end
        end)
        rb:SetScript("OnLeave", function()
            TipOff()
        end)
        rb:Hide()
        pool[i] = rb
    end
    scroll:Hide()
    BG.statScroll, BG.statChild, BG.statBar, BG.statFullPool = scroll, child, bar, pool
    return scroll, child, bar, pool
end

local function BuildMid(m1, m2)
    local x, w = 8, 208
    ns.__yslice()
    BG.planHead = MakeFS(m1, 16, C_WHITE, "LEFT")
    BG.planHead:SetPoint("LEFT", m1, "TOPLEFT", x, -20)
    BG.planHead:SetText(L["方案"])
    local tw = BG.planHead:GetStringWidth() or 0
    local save = NewButton(m1, L["另存当前"], (w - 8) / 2, 24, 14)
    save:SetPoint("TOPLEFT", m1, "TOPLEFT", x, -40)
    save:SetScript("OnClick", function() BG.SavePlan() end)
    local reset = NewButton(m1, L["恢复推荐"], (w - 8) / 2, 24, 14)
    reset:SetPoint("TOPLEFT", m1, "TOPLEFT", x + (w - 8) / 2 + 8, -40)
    reset:SetScript("OnClick", function() BG.ResetToRec() end)
    BG.saveBtn, BG.resetBtn = save, reset
    BG.manageBtn = NewButton(m1, L["方案管理"], (w - 8) / 2, 24, 14)
    BG.manageBtn.lbl = BG.manageBtn:GetFontString()
    BG.manageBtn:SetPoint("BOTTOMLEFT", reset, "TOPLEFT", 0, 8)
    BG.manageBtn:SetPoint("RIGHT", reset, "RIGHT", 0, 0)
    BG.manageBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.planMgrPop and BG.planMgrPop:IsShown() then
            if BG.ClosePlanMgr then BG.ClosePlanMgr() end
        elseif BG.OpenPlanMgr then
            BG.OpenPlanMgr()
        end
    end)
    BG.manageBtn:HookScript("OnEnter", function(self)
        if ns.Tip and ns.Tip.ShowText then
            local lines = {
                { text = L["打开方案管理窗口：改名、暂时隐藏（可恢复）或删除方案"], r = 0.88, g = 0.88, b = 0.88, wrap = true },
                { text = L["内置预设只能隐藏，不能删除"], r = 0.75, g = 0.75, b = 0.75, wrap = true },
            }
            pcall(ns.Tip.ShowText, self, L["方案管理"], lines, { titleColor = { 0.9961, 0.8235, 0.0039 } })
        end
    end)
    BG.manageBtn:HookScript("OnLeave", function() TipOff() end)

    local genEntry = ns.CreateButton(m1)
    do
        local gfs = genEntry:GetFontString()
        if gfs then gfs:SetFont(ns.FONT, 14, "") end
    end
    genEntry:SetText(L["＋ 生成方案"])
    genEntry:SetSize(w, 24)
    genEntry:SetPushedTextOffset(0, 0)
    genEntry:SetPoint("TOPLEFT", m1, "TOPLEFT", x, -72)

    local regen = NewButton(m1, L["重新生成"], (w - 8) / 2, 24, 14)
    regen:SetPoint("LEFT", genEntry, "RIGHT", 8, 0)
    regen:Hide()
    regen:SetScript("OnClick", function()
        ns.PlaySound(1)
        local mode = BG.autoPlan
        if not mode or BG.usingPlan ~= nil then return end
        if BG.RegenerateAuto then BG.RegenerateAuto(mode) end
    end)
    BG.regenBtn = regen
    genEntry:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.OpenGenPop then BG.OpenGenPop() end
    end)
    BG.genEntryBtn = genEntry

    function BG.LayoutGenButtons(showRegen)
        local save, reset, gen, reg = BG.saveBtn, BG.resetBtn, BG.genEntryBtn, BG.regenBtn
        if not (save and reset and gen and reg) then return end
        local key = showRegen and "R" or "N"
        if gen.__genBarKey == key then return end
        gen.__genBarKey = key
        local sw = save:GetWidth() or 100
        local rw = reset:GetWidth() or sw
        local span = sw + 8 + rw
        local halfW = (span - 8) / 2
        gen:ClearAllPoints()
        gen:SetPoint("TOPLEFT", save, "BOTTOMLEFT", 0, -8)
        if showRegen then
            gen:SetSize(halfW, 24)
            reg:ClearAllPoints()
            reg:SetPoint("LEFT", gen, "RIGHT", 8, 0)
            reg:SetSize(halfW, 24)
        else
            gen:SetSize(span, 24)
            reg:SetSize(halfW, 24)
        end
    end

    local pool = CreateFrame("ScrollFrame", nil, m1)
    if pool.SetClipsChildren then pool:SetClipsChildren(true) end
    pool:EnableMouseWheel(true)
    local child = CreateFrame("Frame", nil, pool)
    child:SetSize(w, 10)
    pool:SetScrollChild(child)
    pool:SetPoint("TOPLEFT", m1, "TOPLEFT", x, -104)
    pool:SetPoint("BOTTOMRIGHT", m1, "BOTTOMRIGHT", -8, 8)
    pool:SetScript("OnMouseWheel", function(_, delta)
        DG.WheelScroll(pool, child, delta)
        BG.FitPlanRows()
    end)
    BG.planScroll, BG.planChild = pool, child
    BG.planRows = {}
    for i = 1, N_PRESET + N_USER + 1 do
        ns.__yslice()
        local r = MakePlanRow(child)
        BG.planRows[i] = r
    end
    BG.planBar = BuildVBar(pool, child, function() BG.FitPlanRows() end)
    BG.EnsurePlanRows = function()
        local need = N_PRESET + N_USER + 1
        local have = BG.planRows and #BG.planRows or 0
        if need <= have then return end
        for i = have + 1, need do
            ns.__yslice()
            BG.planRows[i] = MakePlanRow(child)
        end
    end

    BG.statHead = MakeFS(m2, 16, C_WHITE, "LEFT")
    BG.statHead:SetPoint("LEFT", m2, "TOPLEFT", x, -20)
    BG.statHead:SetText(L["属性"])
    BG.statParent = m2
    if not BG.statAllBtn then
        local abW = (BG.manageBtn and BG.manageBtn:GetWidth()) or 100
        local ab = NewButton(m2, L["显示全部"], abW, 24, 14)
        ab:SetPoint("TOPRIGHT", m2, "TOPRIGHT", -8, -8)
        ab:SetScript("OnClick", function()
            BG.statAll = not (BG.statAll and true or false)
            ns.PlaySound(1)
            if not BG.statAll then
                if BG.statScroll then BG.statScroll:Hide() end
                if BG.statBar and BG.statBar.track then BG.statBar.track:Hide() end
                if BG.statScroll and BG.statScroll.SetVerticalScroll then BG.statScroll:SetVerticalScroll(0) end
            end
            if BG.PaintGearStatsNow then BG.PaintGearStatsNow() else PaintStats() end
        end)
        ab:SetScript("OnEnter", function(self)
            if ns.Tip and ns.Tip.ShowText then
                local lines = {
                    { text = L["默认只显示非零属性，按专精重要度排列"], r = 0.85, g = 0.85, b = 0.85, wrap = true },
                    { text = L["点击「显示全部」可分组查看所有属性，用滑块或滚轮上下浏览"], r = 0.65, g = 0.65, b = 0.65, wrap = true },
                }
                pcall(ns.Tip.ShowText, self, L["属性显示开关"], lines, { titleColor = { 0.9961, 0.8235, 0.0039 } })
            end
        end)
        ab:SetScript("OnLeave", function() TipOff() end)
        BG.statAllBtn = ab
    end
    BG.statRows = {}
    for i = 1, 10 do
        local rb = CreateFrame("Button", nil, m2)
        rb:SetSize(94, 27)
        rb:EnableMouse(true)
        rb.lab = MakeFS(rb, 11, C_GREY, "LEFT")
        rb.lab:SetPoint("TOPLEFT", rb, "TOPLEFT", 2, -1)
        rb.lab:SetWordWrap(false)
        rb.val = MakeFS(rb, 12, C_GREEN, "LEFT")
        rb.val:SetPoint("TOPLEFT", rb, "TOPLEFT", 2, -13)
        rb.val:SetWordWrap(false)
        rb.mBg = rb:CreateTexture(nil, "ARTWORK")
        if rb.mBg then
            rb.mBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 1, 1, 0.1))
            rb.mBg:SetHeight(2)
            rb.mBg:SetPoint("TOPLEFT", rb, "TOPLEFT", 2, -24)
            rb.mBg:SetWidth(88)
            rb.mBg:Hide()
        end
        rb.mFill = rb:CreateTexture(nil, "ARTWORK")
        if rb.mFill then
            rb.mFill:SetHeight(2)
            rb.mFill:SetPoint("TOPLEFT", rb, "TOPLEFT", 2, -24)
            rb.mFill:SetWidth(2)
            rb.mFill:Hide()
        end
        rb:SetScript("OnEnter", function(self)
            if self.__statDef and BG.ShowGearStatTip then BG.ShowGearStatTip(self) end
        end)
        rb:SetScript("OnLeave", function() TipOff() end)
        rb:Hide()
        BG.statRows[i] = rb
    end
    if not BG.statTabBtns then
        local tdefs = { { key = "core", label = L["核心"] }, { key = "phys", label = L["物理"] }, { key = "spell", label = L["法术"] }, { key = "def", label = L["防御"] } }
        BG.statTabBtns = {}
        for i = 1, 4 do
            local td = tdefs[i]
            local tb = NewButton(m2, td.label, 46, 18, 12)
            tb:SetPoint("TOPLEFT", m2, "TOPLEFT", 8 + (i - 1) * 54, -35)
            tb.__tabKey = td.key
            tb:SetScript("OnClick", function()
                BG.statTab = td.key
                BG.statAll = false
                ns.PlaySound(1)
                if BG.statScroll then BG.statScroll:Hide(); if BG.statScroll.SetVerticalScroll then BG.statScroll:SetVerticalScroll(0) end end
                if BG.statBar and BG.statBar.track then BG.statBar.track:Hide() end
                PaintStats()
            end)
            tb:SetScript("OnEnter", function(self)
                if ns.Tip and ns.Tip.ShowText then
                    local desc = (td.key == "core") and L["核心：显示非零精选属性与命中达标状态"]
                        or (td.key == "phys") and L["物理：查看物理攻击属性与参考量程"]
                        or (td.key == "spell") and L["法术：查看法术与治疗属性与参考量程"]
                        or L["防御：查看护甲、防御与三围闪招格属性"]
                    pcall(ns.Tip.ShowText, self, td.label, { { text = desc, r = 0.85, g = 0.85, b = 0.85, wrap = true } }, { titleColor = { 0.9961, 0.8235, 0.0039 } })
                end
            end)
            tb:SetScript("OnLeave", function() TipOff() end)
            BG.statTabBtns[i] = tb
        end
    end
    if BG.AlignWhiteTitles then BG.AlignWhiteTitles() end
end

local function BuildBrowser(parent)
    local x, w = 8, 309
    ns.__yslice()
    BG.bwTitle = MakeFS(parent, 16, C_WHITE, "LEFT")
    BG.bwTitle:SetPoint("LEFT", parent, "TOPLEFT", x, -20)
    BG.bwTitle:SetWidth(44)
    BG.bwTitle:SetWordWrap(false)

    ns.__yslice()
    local eb = ns.CreateEditBox and ns.CreateEditBox(parent, 150) or CreateFrame("EditBox", nil, parent)
    eb:SetSize(150, 22)
    eb:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -x, -8)
    eb:SetAutoFocus(false)
    eb:SetMaxLetters(30)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local ph = MakeFS(eb, 14, C_DIM, "LEFT")
    ph:SetPoint("LEFT", eb, "LEFT", 8, 0)
    ph:SetText(L["搜索物品…"])
    if ns.ForeverSkin and ns.ForeverSkin.SearchIcon then ns.ForeverSkin.SearchIcon(eb, eb, ph) end
    eb:SetScript("OnTextChanged", function(self)
        BG.search = string.lower(self:GetText() or "")
        ph:SetShown(self:GetText() == "")
        BG.RequestRender()
    end)

    local weightBtn = ns.CreateButton(parent)
    do
        local fs = weightBtn:GetFontString()
        if fs then fs:SetFont(ns.FONT, 14, "") end
    end
    weightBtn:SetText(L["权重"])
    do
        local fs = weightBtn:GetFontString()
        local tw = (fs and fs:GetStringWidth()) or 0
        weightBtn:SetSize(math.max(54, math.floor(tw + 18 + 0.5)), 24)
    end
    weightBtn:SetPushedTextOffset(0, 0)
    weightBtn:SetPoint("TOPRIGHT", eb, "TOPLEFT", -8, 0)
    weightBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.OpenWeightModal then BG.OpenWeightModal() end
    end)
    BG.weightBtn = weightBtn

    local filterBtn = ns.CreateButton(parent)
    do
        local fs = filterBtn:GetFontString()
        if fs then fs:SetFont(ns.FONT, 14, "") end
    end
    filterBtn:SetText(L["筛选"])
    do
        local fs = filterBtn:GetFontString()
        local tw = (fs and fs:GetStringWidth()) or 0
        filterBtn:SetSize(math.max(54, math.floor(tw + 18 + 0.5)), 24)
    end
    filterBtn:SetPushedTextOffset(0, 0)
    filterBtn:SetPoint("TOPRIGHT", weightBtn, "TOPLEFT", -8, 0)
    filterBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.OpenBwFilter then BG.OpenBwFilter() end
    end)
    BG.filterBtn = filterBtn
    if ns.ForeverSkin then
        local function fitBar(native)
            BG.bwTitle:SetWidth(44)
            if not BG.sel then BG.bwTitle:SetText(native and L["备选"] or L["点左侧部位查看备选"]) end
            if BG.LayoutBwSrcTabs then BG.LayoutBwSrcTabs(true) end
            if BG.AlignWhiteTitles then BG.AlignWhiteTitles() end
        end
        ns.ForeverSkin.OnChange(fitBar)
        if ns.ForeverSkin.IsActive() then fitBar(true) end
    end

    local tabDefs = {
        { nil, L["全部"] }, { "boss", L["副本"] }, { "quest", L["任务"] }, { "craft", L["制造"] },
        { "vendor", L["商人"] }, { "rare", L["稀有"] }, { "pvp", L["PvP"] },
    }
    BG.bwSrcTabs = {}
    BG.bwSrcTab = nil
    local function PaintSrcTabs()
        for _, t in ipairs(BG.bwSrcTabs) do
            SetButtonSelected(t.bt, BG.bwSrcTab == t.kind)
        end
        if BG.LayoutBwSrcTabs then BG.LayoutBwSrcTabs(false) end
    end
    for i, td in ipairs(tabDefs) do
        local kind, label = td[1], td[2]
        local bt = ns.CreateButton(parent)
        do
            local fs = bt:GetFontString()
            if fs then fs:SetFont(ns.FONT, 14, "") end
        end
        bt:SetText(label)
        bt:SetSize(40, 24)
        bt:SetPushedTextOffset(0, 0)
        bt:SetPoint("TOPLEFT", parent, "TOPLEFT", x + (i - 1) * 43, -40)
        bt:SetScript("OnClick", function()
            ns.PlaySound(1)
            BG.bwSrcTab = kind
            PaintSrcTabs()
            BG.RequestRender()
        end)
        BG.bwSrcTabs[#BG.bwSrcTabs + 1] = { bt = bt, kind = kind }
    end
    PaintSrcTabs()

    function BG.LayoutBwSrcTabs(force)
        local tbs = BG.bwSrcTabs
        if not tbs or #tbs < 7 then return end
        local b1 = tbs[1] and tbs[1].bt
        if not b1 then return end
        local host = b1:GetParent()
        if not host then return end
        local hostW = (host.GetWidth and host:GetWidth()) or 317
        local leftX = 8
        local rightInset = 8
        local span = hostW - leftX - rightInset
        if span < 120 then return end
        local key = math.floor(span * 100 + 0.5) .. ":" .. math.floor(hostW * 100 + 0.5)
        if not force and b1.__srcTabLayKey == key then return end
        b1.__srcTabLayKey = key
        local gap = 3
        local btnW = (span - 6 * gap) / 7
        local pitch = btnW + gap
        for i = 1, 7 do
            local bt = tbs[i] and tbs[i].bt
            if bt then
                bt:ClearAllPoints()
                bt:SetSize(btnW, 24)
                if i == 7 then
                    bt:SetPoint("TOPRIGHT", host, "TOPRIGHT", -rightInset, -40)
                else
                    bt:SetPoint("TOPLEFT", host, "TOPLEFT", leftX + (i - 1) * pitch, -40)
                end
            end
        end
        local tVendor = tbs[5] and tbs[5].bt
        local tPvp = tbs[7] and tbs[7].bt
        if eb and tVendor and tPvp then
            local ebW = (hostW - rightInset) - (leftX + 4 * pitch)
            if ebW > 40 then
                eb:SetSize(ebW, 22)
                eb:ClearAllPoints()
                eb:SetPoint("TOPRIGHT", tPvp, "TOPRIGHT", 0, 32)
            end
        end
    end
    BG.LayoutBwSrcTabs(true)
    if host and host.HookScript then
        host:HookScript("OnSizeChanged", function() if BG.LayoutBwSrcTabs then BG.LayoutBwSrcTabs(true) end end)
    end

    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:EnableMouseWheel(true)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(w - 8, 10)
    scroll:SetScrollChild(child)
    scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -76)
    scroll:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -x, 8)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        DG.WheelScroll(scroll, child, delta)
        CullBwRows()
    end)
    scroll:SetScript("OnVerticalScroll", function() CullBwRows() end)
    BG.bwScroll, BG.bwChild = scroll, child
    BG.bwBar = BuildVBar(scroll, child, CullBwRows)

    BG.bwRows = {}
    local poolN = BG.BwPoolSize()
    BG.bwPoolN = poolN
    for i = 1, poolN do
        ns.__yslice()
        local r = CreateFrame("Button", nil, child, BT)
        r:SetHeight(ROW_H)
        local hfx = ns.hui and ns.hui.HuiCardFX or nil
        if not (hfx and hfx(r, 6, 2)) then Cardify(r) end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(r) end
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(32, 32)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
        r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.name = MakeFS(r, 14, C_TEXT, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -7)
        r.name:SetWidth(100)
        r.name:SetWordWrap(false)
        r.src = MakeFS(r, 12, C_GREY, "LEFT")
        r.src:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -27)
        r.src:SetPoint("RIGHT", r, "RIGHT", -92, 0)
        r.src:SetWordWrap(false)
        r.stTag = MakeFS(r, 13, C_TEXT, "RIGHT")
        r.stTag:SetWordWrap(false)
        r.stTag:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -3)
        r.stTag:SetShown(false)
        r.stTag2 = MakeFS(r, 13, C_GREEN, "RIGHT")
        r.stTag2:SetWordWrap(false)
        r.stTag2:SetShown(false)
        r.eqTag = MakeFS(r, 14, C_GOLD, "LEFT")
        r.eqTag:SetPoint("LEFT", r.name, "RIGHT", 8, 0)
        r.eqTag:SetWordWrap(false)
        r.eqTag:SetText(L["已装备"])
        r.eqTag:SetShown(false)
        r.ownTag = MakeFS(r, 12, C_TEXT, "LEFT")
        r.ownTag:SetWordWrap(false)
        r.ownTag:SetText(L["已拥有"])
        r.ownTag:SetShown(false)
        r.sideTag = MakeFS(r, 12, C_GREY, "RIGHT")
        r.sideTag:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -27)
        r.sideTag:SetWordWrap(false)
        r.sideTag:Hide()
        r.wishBt = CreateFrame("Button", nil, r)
        r.wishBt:SetSize(22, 22)
        r.wishBt:SetPoint("RIGHT", r, "RIGHT", -72, 0)
        r.wishBt:EnableMouse(true)
        r.wishBt.star = MakeFS(r.wishBt, 18, C_GREY, "CENTER")
        r.wishBt.star:SetAllPoints()
        r.wishBt:SetScript("OnClick", function(self)
            local row = self:GetParent().__row
            local gm = ns.GearModule
            if not (row and row.item and gm and gm.WishToggle) then return end
            gm.WishToggle(row.item)
            ns.PlaySound(1)
            BG.RequestRender()
        end)
        r.wishBt:SetScript("OnEnter", function(self)
            local row = self:GetParent().__row
            local gm = ns.GearModule
            local on = gm and gm.WishIs and row and row.item and gm.WishIs(row.item)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText(on and L["移出心愿清单"] or L["加入心愿清单"], 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        r.wishBt:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r:SetScript("OnEnter", function(self)
            if self.__huiCard then ns.hui.HuiCardState(self, "hover") end
            local row = self.__row
            if not row then return end
            local st = row.cat and CatSrcText(row.item) or SrcText(row.src)
            ItemTip(self, row.item, st ~= "" and { st } or nil)
            if not self.detBt and BG.EnsureRowDetBt then BG.EnsureRowDetBt(self) end
            if self.detBt then self.detBt:Show() end
        end)
        r:SetScript("OnLeave", function(self)
            if self.__huiCard then ns.hui.HuiCardState(self, self.__sel and "hover" or "norm") end
            if not (self.IsMouseOver and self:IsMouseOver()) then
                TipOff()
                if self.detBt then self.detBt:Hide() end
            end
        end)
        r:SetScript("OnClick", function(self)
            local row = self.__row
            if not row then return end
            if IsShiftKeyDown() then
                LinkToChat(row.item)
                return
            end
            if type(IsControlKeyDown) == "function" and IsControlKeyDown() then
                if DG and DG.TryOn then
                    DG.TryOn(row.item)
                    return
                end
            end
            BG.SetSlot(BG.sel, row.item)
            ns.PlaySound(1)
        end)
        r:EnableMouseWheel(true)
        r:SetScript("OnMouseWheel", function(_, delta)
            DG.WheelScroll(scroll, child, delta)
        end)
        BG.bwRows[i] = r
        ns.__yslice()
    end

    local function NotifyFilter()
        if BG.usingPlan == nil and BG.autoPlan then
            BG.UseAutoPlan(BG.autoPlan)
        else
            BG.RequestRender()
        end
    end

    function BG.InstToggle(key)
        BG.instSet[key] = not BG.instSet[key]
        ns.PlaySound(1)
        BG.instGen = (BG.instGen or 0) + 1
        SaveFilterPrefs()
        NotifyFilter()
    end

    function BG.InstAll(gkey, val)
        local defs = BG.InstDefs()
        local lists = {}
        if gkey == "all" then
            for _, list in pairs(defs) do lists[#lists + 1] = list end
        elseif defs[gkey] then
            lists[1] = defs[gkey]
        end
        for li = 1, #lists do
            local list = lists[li]
            for i = 1, #list do
                BG.instSet[list[i].key] = val and true or false
            end
        end
        ns.PlaySound(1)
        BG.instGen = (BG.instGen or 0) + 1
        SaveFilterPrefs()
        NotifyFilter()
    end

    function BG.InstReset()
        local defs = BG.InstDefs()
        for _, list in pairs(defs) do
            for i = 1, #list do
                BG.instSet[list[i].key] = BG.InstOpen(list[i]) and true or false
            end
        end
        ns.PlaySound(1)
        BG.instGen = (BG.instGen or 0) + 1
        SaveFilterPrefs()
        NotifyFilter()
    end

    function BG.PaintInstRows() end

    function BG.InstView(on) BG.instView = on and true or false end

end

local function BuildEnchCard(parent)
    local x, w = 8, 309
    ns.__yslice()
    local baseLv = (parent.GetFrameLevel and type(parent:GetFrameLevel()) == "number")
        and parent:GetFrameLevel() or 0
    local clip = CreateFrame("Frame", nil, parent)
    clip:SetPoint("TOPLEFT", parent, "TOPLEFT", x, 0)
    clip:SetPoint("BOTTOMRIGHT", parent, "TOPLEFT", x + w - 8, -(8 + 24 + 8))
    clip:SetFrameLevel(baseLv + 6)
    if ns.hui and ns.hui.GlassPlate then
        local glass = ns.hui.GlassPlate(clip, ns.hui.layer.L1, "top")
        if ns.ForeverSkin then
            ns.ForeverSkin.Register(clip, "card")
            ns.ForeverSkin.Suppress(clip, glass)
        end
    else
        Cardify(clip, 0.05, 0.12)
    end
    BG.enchClip = clip
    ns.__yslice()
    local hdr = CreateFrame("Frame", nil, parent)
    hdr:SetAllPoints(parent)
    hdr:SetFrameLevel(baseLv + 10)
    BG.enchHead = MakeFS(hdr, 16, C_WHITE, "LEFT")
    BG.enchHead:SetPoint("LEFT", hdr, "TOPLEFT", x, -20)
    BG.enchHead:SetText(L["附魔"])
    ns.__yslice()
    local eb2 = ns.CreateEditBox and ns.CreateEditBox(hdr, 150) or CreateFrame("EditBox", nil, hdr)
    eb2:SetSize(150, 22)
    eb2:SetPoint("TOPRIGHT", hdr, "TOPRIGHT", -8, -8)
    eb2:SetAutoFocus(false)
    eb2:SetMaxLetters(30)
    eb2:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local ph2 = MakeFS(eb2, 14, C_DIM, "LEFT")
    ph2:SetPoint("LEFT", eb2, "LEFT", 8, 0)
    ph2:SetText(L["搜索附魔…"])
    if ns.ForeverSkin and ns.ForeverSkin.SearchIcon then ns.ForeverSkin.SearchIcon(eb2, eb2, ph2) end
    eb2:SetScript("OnTextChanged", function(self)
        BG.enchSearch = string.lower(self:GetText() or "")
        ph2:SetShown(self:GetText() == "")
        BG.RequestRender()
    end)
    local fbtn = NewButton(hdr, L["筛选"], 48, 24, 14)
    fbtn:SetPoint("TOPRIGHT", eb2, "TOPLEFT", -8, 0)
    fbtn.lbl = fbtn:GetFontString()
    BG.enchFilterBtn = fbtn
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(fbtn) end
    fbtn:SetScript("OnClick", function(self)
        local defs = {
            { key = nil, label = L["全部"] or "全部" },
            { key = "main", label = L["主属性"] or "主属性" },
            { key = "sta", label = L["耐力"] or "耐力" },
            { key = "pow", label = L["强度"] or "强度" },
            { key = "res", label = L["抗性"] or "抗性" },
            { key = "proc", label = L["触发"] or "触发" },
            { key = "misc", label = L["其他"] or "其他" },
        }
        local items = {}
        for _, d in ipairs(defs) do
            items[#items + 1] = {
                text = (BG.enchFilter == d.key and "● " or "") .. tostring(d.label),
                func = function()
                    BG.enchFilter = d.key
                    BG.RequestRender()
                end,
            }
        end
        if ns.hui and ns.hui.ShowMenu then
            ns.hui.ShowMenu(items, { owner = self })
        end
    end)
    local escroll = CreateFrame("ScrollFrame", nil, parent)
    escroll:EnableMouseWheel(true)
    local echild = CreateFrame("Frame", nil, escroll)
    echild:SetSize(w - 8, 10)
    escroll:SetScrollChild(echild)
    escroll:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -(8 + 24 + 8))
    escroll:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -x, 8)
    escroll:SetScript("OnMouseWheel", function(_, delta)
        DG.WheelScroll(escroll, echild, delta)
        CullEnchRows()
    end)
    escroll:SetScript("OnVerticalScroll", function() CullEnchRows() end)
    BG.enchScroll, BG.enchChild = escroll, echild
    ns.__yslice()
    BG.enchBar = BuildVBar(escroll, echild, CullEnchRows)
    BG.enchRows = {}
    for i = 1, 8 do
        ns.__yslice()
        local r = CreateFrame("Button", nil, echild, BT)
        r:SetHeight(36)
        r:RegisterForClicks("LeftButtonUp")
        local hfx = ns.hui and ns.hui.HuiCardFX or nil
        if not (hfx and hfx(r, 6, 2)) then Cardify(r) end
        r.name = MakeFS(r, 14, C_TEXT, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -2)
        r.name:SetWordWrap(false)
        r.lvl = MakeFS(r, 14, C_GREY, "RIGHT")
        r.lvl:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -4)
        r.lvl:SetWordWrap(false)
        r.note = MakeFS(r, 12, C_GREY, "LEFT")
        r.note:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -22)
        r.note:SetWidth(230)
        r.note:SetWordWrap(false)
        r:SetScript("OnEnter", function(self)
            if self.__huiCard then ns.hui.HuiCardState(self, "hover") end
            if self.__ench then
                if self.__ench.item then
                    ItemTip(self, self.__ench.item)
                else
                    EnchTip(self, self.__ench)
                end
            end
        end)
        r:SetScript("OnLeave", function(self)
            if self.__huiCard then ns.hui.HuiCardState(self, self.__sel and "hover" or "norm") end
            TipOff()
        end)
        r:SetScript("OnClick", function(self, button)
            if button == "RightButton" then return end
            local e = self.__ench
            if not e or not BG.sel then return end
            local dk = (BG.enchDk == "shield" and e.__equipment == "shield") and "shield" or DataKey(SpecRec(), BG.sel)
            local tok = EnchToken(e)
            if dk == "shield" then
                BG.ench.shield = (CurEnch(SpecRec(), dk) == tok) and nil or tok
            elseif CurEnch(SpecRec(), dk) == tok then
                BG.ench[dk] = nil
            else
                BG.ench[dk] = tok
            end
            BG.__curEnchCache = {}
            BG.__enchTextCache = {}
            BG.RequestRender()
            ns.PlaySound(1)
        end)
        BG.enchRows[i] = r
        ns.__yslice()
    end

end

function BG.BuildGenPop()
    if BG.genPop then return end
    local host = ns.MainFrame or UIParent
    local W, H = 588, 640
    local CheckRingTex = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing"
    local CheckDiscTex = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
    local CheckMarkTex = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark"

    local function MkBtn(parent, text, minW)
        local bt = ns.CreateButton(parent)
        local fs = bt:GetFontString()
        if fs then fs:SetFont(ns.FONT, 14, "") end
        bt:SetText(text)
        local tw = (fs and fs:GetStringWidth()) or 0
        bt:SetSize(math.max(minW or 0, math.floor(tw + 18 + 0.5)), 24)
        bt:SetPushedTextOffset(0, 0)
        return bt
    end

    local function MkCheck(parent, cw, label, onClick)
        local bt = CreateFrame("Button", nil, parent)
        bt:SetSize(cw, 22)
        local bx = CreateFrame("Frame", nil, bt)
        bx:SetSize(16, 16)
        bx:SetPoint("LEFT", bt, "LEFT", 2, 0)
        bt.ring = bx:CreateTexture(nil, "ARTWORK")
        bt.ring:SetAllPoints()
        bt.ring:SetTexture(CheckRingTex)
        bt.disc = bx:CreateTexture(nil, "ARTWORK")
        bt.disc:SetAllPoints()
        bt.disc:SetTexture(CheckDiscTex)
        bt.tick = bx:CreateTexture(nil, "OVERLAY")
        bt.tick:SetAllPoints()
        bt.tick:SetTexture(CheckMarkTex)
        bt.label = MakeFS(bt, 14, C_TEXT, "LEFT")
        bt.label:SetPoint("LEFT", bx, "RIGHT", 6, 0)
        bt.label:SetWordWrap(false)
        bt.label:SetText(label)
        bt:SetScript("OnClick", onClick)
        return bt
    end

    local function PaintCheck(bt, on)
        if not bt then return end
        if bt.ring then bt.ring:SetShown(not on) end
        if bt.disc then bt.disc:SetShown(on) end
        if bt.tick then bt.tick:SetShown(on) end
        if on then
            bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
            bt.tick:SetVertexColor(1, 1, 1, 1)
            bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        else
            bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1))
        end
    end

    local function Nudge()
        if BG.usingPlan == nil and BG.autoPlan then
            BG.UseAutoPlan(BG.autoPlan)
        else
            BG.RequestRender()
        end
    end

    local scrim = CreateFrame("Frame", nil, host)
    scrim:SetAllPoints(host)
    scrim:EnableMouse(true)
    scrim:SetFrameStrata("DIALOG")
    scrim:SetFrameLevel(200)
    local sbg = scrim:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    sbg:SetColorTexture(0, 0, 0, 0.45)
    scrim:Hide()
    scrim:SetScript("OnMouseDown", function()
        if BG.CloseGenPop then BG.CloseGenPop() end
    end)

    local pop = CreateFrame("Frame", "DungeonsForever_BisGenPop", host, "BackdropTemplate")
    pop:SetSize(W, H)
    pop:SetFrameStrata("DIALOG")
    pop:SetFrameLevel(202)
    pop:SetPoint("CENTER", host, "CENTER", 0, 0)
    pop:EnableMouse(true)
    pop:SetMovable(true)
    pop:Hide()
    if ns.hui and ns.hui.SkinPopup then ns.hui.SkinPopup(pop, 8, "both", ns.hui.layer.L0) end
    if ns.hui and ns.hui.SkinShadow then ns.hui.SkinShadow(pop) end
    BG.genPop, BG.genScrim = pop, scrim

    local tbar = CreateFrame("Frame", nil, pop)
    tbar:SetPoint("TOPLEFT", pop, "TOPLEFT", 0, 0)
    tbar:SetPoint("TOPRIGHT", pop, "TOPRIGHT", 0, 0)
    tbar:SetHeight(30)
    tbar:EnableMouse(true)
    tbar:RegisterForDrag("LeftButton")
    tbar:SetScript("OnDragStart", function() pop:StartMoving() end)
    tbar:SetScript("OnDragStop", function() pop:StopMovingOrSizing() end)
    local title = MakeFS(tbar, 16, C_WHITE, "LEFT")
    title:SetPoint("LEFT", tbar, "LEFT", 12, 0)
    title:SetText(L["生成 BiS 方案"] .. " · " .. L["生成设置"])
    local xb = MkBtn(tbar, "×", 24)
    xb:SetSize(24, 24)
    xb:SetPoint("RIGHT", tbar, "RIGHT", -8, 0)
    xb:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.CloseGenPop then BG.CloseGenPop() end
    end)

    local function Head(y, text)
        local fs = MakeFS(pop, 14, C_GOLD, "LEFT")
        fs:SetPoint("TOPLEFT", pop, "TOPLEFT", 14, y)
        fs:SetText(text)
        return fs
    end

    Head(-40, L["可用范围"])
    BG.genUsableChk = MkCheck(pop, 172, L["只显示可用种类"], function()
        BG.onlyUsable = not BG.onlyUsable
        SaveFilterPrefs()
        PaintCheck(BG.genUsableChk, BG.onlyUsable and true or false)
        Nudge()
    end)
    BG.genUsableChk:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, -62)

    local lvLab = MakeFS(pop, 14, C_TEXT, "LEFT")
    lvLab:SetPoint("TOPLEFT", pop, "TOPLEFT", 206, -62)
    lvLab:SetText(L["等级"])
    local lvEdit = ns.CreateEditBox and ns.CreateEditBox(pop, 52) or nil
    if lvEdit then
        lvEdit:SetPoint("TOPLEFT", pop, "TOPLEFT", 244, -60)
        lvEdit:SetNumeric(true)
    end
    BG.genLvEdit = lvEdit
    local function ApplyLv(txt)
        local n = tonumber(string.match(txt or "", "^%s*(%d+)%s*$"))
        if n then
            n = math.floor(n)
            if n < 1 then
                n = 1
            elseif n > 60 then
                n = 60
            end
        end
        BG.filterLv = n
        SaveFilterPrefs()
        if lvEdit and lvEdit.SetText then lvEdit:SetText(n and tostring(n) or "") end
        Nudge()
    end
    local nowBtn = MkBtn(pop, L["当前"], 0)
    nowBtn:SetPoint("LEFT", lvEdit or lvLab, "RIGHT", 8, 0)
    nowBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local lv = PlayerLevel() or 60
        if lv < 1 then
            lv = 1
        elseif lv > 60 then
            lv = 60
        end
        if lvEdit then lvEdit:SetText(tostring(lv)) end
        ApplyLv(tostring(lv))
    end)
    local maxBtn = MkBtn(pop, L["满级"], 0)
    maxBtn:SetPoint("LEFT", nowBtn, "RIGHT", 8, 0)
    maxBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if lvEdit then lvEdit:SetText("60") end
        ApplyLv("60")
    end)
    if lvEdit then
        lvEdit:SetScript("OnEnterPressed", function(self)
            ApplyLv(self:GetText())
            self:ClearFocus()
        end)
        lvEdit:SetScript("OnEditFocusLost", function(self)
            if self.RestoreBorder then self.RestoreBorder() end
            ApplyLv(self:GetText())
        end)
        lvEdit:SetScript("OnEscapePressed", function(self)
            if lvEdit.SetText then lvEdit:SetText(BG.filterLv and tostring(BG.filterLv) or "") end
            self:ClearFocus()
        end)
    end

    Head(-96, L["来源"])
    BG.genSrcChecks = {}
    for i, f in ipairs(FILTERS) do
        local row = math.floor((i - 1) / 4)
        local col = (i - 1) % 4
        local chk = MkCheck(pop, 134, f.label, function(self)
            BG.srcSet[f.id] = not BG.srcSet[f.id]
            SaveFilterPrefs()
            if BG.SyncFilterPop then BG.SyncFilterPop() end
            PaintCheck(self, BG.srcSet[f.id] and true or false)
            Nudge()
        end)
        chk:SetPoint("TOPLEFT", pop, "TOPLEFT", 16 + col * 136, -118 - row * 24)
        BG.genSrcChecks[#BG.genSrcChecks + 1] = { bt = chk, id = f.id }
    end

    Head(-176, L["副本筛选"])
    local instScroll = CreateFrame("ScrollFrame", nil, pop)
    instScroll:EnableMouseWheel(true)
    instScroll:SetPoint("TOPLEFT", pop, "TOPLEFT", 14, -196)
    instScroll:SetSize(546, 182)
    local instChild = CreateFrame("Frame", nil, instScroll)
    instChild:SetWidth(546)
    instScroll:SetScrollChild(instChild)
    instScroll:SetScript("OnMouseWheel", function(_, delta)
        if DG.WheelScroll then DG.WheelScroll(instScroll, instChild, delta) end
    end)
    BG.genInstScroll, BG.genInstChild = instScroll, instChild

    local groupDefs = { { "dungeon", L["5 人本"] }, { "raid", L["团本"] }, { "world", L["世界首领"] } }
    BG.genGroups = {}
    local defs = BG.InstDefs()
    for _, gd in ipairs(groupDefs) do
        local gkey, glabel = gd[1], gd[2]
        local list = defs[gkey] or {}
        local head = CreateFrame("Button", nil, instChild)
        head:SetHeight(24)
        local gf = MakeFS(head, 14, C_TEXT, "LEFT")
        gf:SetPoint("LEFT", head, "LEFT", 2, 0)
        gf:SetText(glabel .. "  " .. tostring(#list))
        local fold = MakeFS(head, 14, C_GREY, "RIGHT")
        fold:SetPoint("RIGHT", head, "RIGHT", -4, 0)
        local allBtn = MkBtn(head, L["全选"], 48)
        allBtn:SetPoint("RIGHT", head, "RIGHT", -22, 0)
        local body = CreateFrame("Frame", nil, instChild)
        body:SetWidth(546)
        local cols, colW = 3, 176
        local checks = {}
        for ci = 1, #list do
            local e = list[ci]
            local c = (ci - 1) % cols
            local r = math.floor((ci - 1) / cols)
            local chk = MkCheck(body, colW, BG.InstLabel(e), function()
                ns.PlaySound(1)
                if BG.InstToggle then BG.InstToggle(e.key) end
                if BG.PaintGenInst then BG.PaintGenInst() end
            end)
            chk:SetPoint("TOPLEFT", body, "TOPLEFT", c * colW, -(r * 22))
            checks[#checks + 1] = { bt = chk, key = e.key }
        end
        body:SetHeight(math.max(22, math.ceil(#list / cols) * 22))
        BG.genGroups[gkey] = { head = head, body = body, fold = fold, checks = checks, key = gkey }
        allBtn:SetScript("OnClick", function()
            ns.PlaySound(1)
            local allOn = true
            for _, ck in ipairs(checks) do
                if not (BG.instSet and BG.instSet[ck.key]) then
                    allOn = false
                    break
                end
            end
            if BG.InstAll then BG.InstAll(gkey, not allOn) end
            if BG.PaintGenInst then BG.PaintGenInst() end
        end)
        head:SetScript("OnClick", function()
            local g = BG.genGroups[gkey]
            g.collapsed = not g.collapsed
            if BG.LayoutGenInst then BG.LayoutGenInst() end
        end)
    end

    BG.LayoutGenInst = function()
        local cy = 0
        for _, gd in ipairs(groupDefs) do
            local g = BG.genGroups[gd[1]]
            if g then
                g.head:ClearAllPoints()
                g.head:SetPoint("TOPLEFT", instChild, "TOPLEFT", 0, -cy)
                g.head:SetPoint("TOPRIGHT", instChild, "TOPRIGHT", 0, -cy)
                cy = cy + 24
                if g.collapsed then
                    g.body:Hide()
                    g.fold:SetText("\226\134\146")
                else
                    g.body:Show()
                    g.body:ClearAllPoints()
                    g.body:SetPoint("TOPLEFT", instChild, "TOPLEFT", 0, -cy)
                    cy = cy + (g.body:GetHeight() or 0) + 6
                    g.fold:SetText("\226\150\189")
                end
            end
        end
        instChild:SetHeight(cy + 8)
        if BG.genInstBar and BG.genInstBar.Update then BG.genInstBar.Update() end
    end

    BG.PaintGenInst = function()
        for _, gd in ipairs(groupDefs) do
            local g = BG.genGroups[gd[1]]
            if g then
                for _, ck in ipairs(g.checks) do
                    PaintCheck(ck.bt, (BG.instSet and BG.instSet[ck.key]) and true or false)
                end
            end
        end
    end

    BG.genInstBar = BuildVBar(instScroll, instChild, function()
        if BG.LayoutGenInst then BG.LayoutGenInst() end
    end)

    Head(-392, L["品质"])
    BG.genQualChecks = {}
    local qualDefs = { { 2, L["优秀"] }, { 3, L["精良"] }, { 4, L["史诗"] }, { 5, L["传说"] } }
    for i, qd in ipairs(qualDefs) do
        local q = qd[1]
        local chk = MkCheck(pop, 130, qd[2], function(self)
            BG.genQual[q] = not BG.genQual[q]
            local s = DB()
            local gq = {}
            for qq in pairs(BG.genQual) do
                gq[qq] = BG.genQual[qq] and true or nil
            end
            s.genQual = gq
            PaintCheck(self, BG.genQual[q] and true or false)
        end)
        chk:SetPoint("TOPLEFT", pop, "TOPLEFT", 16 + (i - 1) * 132, -414)
        BG.genQualChecks[#BG.genQualChecks + 1] = { bt = chk, q = q }
    end

    Head(-444, L["权重"])
    BG.GenWeightLabel = function()
        local idx = nil
        if BG.tspec and BG.wBind and BG.wBind[BG.tspec] then idx = BG.wBind[BG.tspec] end
        if idx == nil and BG.wActive then idx = BG.wActive end
        local sch = idx and BG.wSchemes and BG.wSchemes[idx] or nil
        return (sch and sch.name) or L["默认（自动探测）"]
    end
    local wbtn = MkBtn(pop, L["默认（自动探测）"], 200)
    wbtn:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, -466)
    local wbtnFs = wbtn:GetFontString()
    BG.genWLabel = wbtnFs
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(wbtn) end
    wbtn:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local items = { { text = L["默认（自动探测）"], func = function()
            BG.wBind = BG.wBind or {}
            if BG.tspec then BG.wBind[BG.tspec] = nil end
            BumpWeights()
            SaveWeightPrefs()
            Nudge()
            if BG.SyncGenPop then BG.SyncGenPop() end
        end } }
        for i, sch in ipairs(BG.wSchemes or {}) do
            items[#items + 1] = { text = sch.name or "", func = function()
                BG.wBind = BG.wBind or {}
                if BG.tspec then BG.wBind[BG.tspec] = i end
                BumpWeights()
                SaveWeightPrefs()
                Nudge()
                if BG.SyncGenPop then BG.SyncGenPop() end
            end }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)

    Head(-496, L["生成速度"])
    BG.genSpeedBtns = {}
    local function PaintSpeed()
        local cur = BG.GenSpeed()
        for k, bt in pairs(BG.genSpeedBtns or {}) do
            if bt and bt.label then
                if k == cur then
                    bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
                else
                    bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.62, 0.64, 0.70))
                end
            end
        end
    end
    for i, key in ipairs(BG.GENSPEED.order) do
        local lv = BG.GENSPEED.levels[key]
        local bt = MkBtn(pop, lv.label, 56)
        bt:SetPoint("TOPLEFT", pop, "TOPLEFT", 16 + (i - 1) * 62, -518)
        bt.label = bt:GetFontString()
        bt:SetScript("OnClick", function()
            ns.PlaySound(1)
            BG.SetGenSpeed(key)
            PaintSpeed()
        end)
        bt:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(lv.label,_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
                GameTooltip:AddLine(lv.desc,_G.DF_NS.VisualComp.RGB( 0.8, 0.8, 0.8))
                GameTooltip:Show()
            end
        end)
        bt:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        BG.genSpeedBtns[key] = bt
    end
    local speedDesc = MakeFS(pop, 12, C_SUB or C_TEXT, "LEFT")
    speedDesc:SetPoint("TOPLEFT", pop, "TOPLEFT", 210, -524)
    speedDesc:SetWordWrap(false)
    BG.genSpeedDesc = speedDesc
    local function PaintSpeedDesc()
        local lv = BG.GENSPEED.levels[BG.GenSpeed()]
        if speedDesc then speedDesc:SetText(lv and lv.desc or "") end
    end
    PaintSpeed()
    PaintSpeedDesc()
    BG.PaintGenSpeed = function()
        PaintSpeed()
        PaintSpeedDesc()
    end

    local genBtn = MkBtn(pop, L["生成 BiS 方案"], 140)
    genBtn:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -12, 12)
    genBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.CloseGenPop then BG.CloseGenPop() end
        BG.GeneratePlan()
    end)
    local cancelBtn = MkBtn(pop, L["取消"], 72)
    cancelBtn:SetPoint("RIGHT", genBtn, "LEFT", -8, 0)
    cancelBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.CloseGenPop then BG.CloseGenPop() end
    end)

    local gq0 = DB().genQual
    BG.genQual = {}
    for _, q in ipairs({ 2, 3, 4, 5 }) do
        BG.genQual[q] = not (gq0 and gq0[q] == false)
    end

    BG.SyncGenPop = function()
        if not BG.genPop then return end
        if BG.PaintGenSpeed then BG.PaintGenSpeed() end
        PaintCheck(BG.genUsableChk, BG.onlyUsable and true or false)
        if lvEdit and lvEdit.SetText then
            lvEdit:SetText(BG.filterLv and tostring(BG.filterLv) or "")
        end
        for _, sc in ipairs(BG.genSrcChecks or {}) do
            PaintCheck(sc.bt, BG.srcSet and BG.srcSet[sc.id] and true or false)
        end
        if BG.PaintGenInst then BG.PaintGenInst() end
        for _, qc in ipairs(BG.genQualChecks or {}) do
            PaintCheck(qc.bt, BG.genQual and BG.genQual[qc.q] and true or false)
        end
        if BG.genWLabel and BG.GenWeightLabel then BG.genWLabel:SetText(BG.GenWeightLabel()) end
    end

    BG.OpenGenPop = function()
        if not BG.genPop then return end
        if BG.filterPop and BG.filterPop:IsShown() and BG.ToggleFilterPop then BG.ToggleFilterPop() end
        if BG.wModal and BG.wModal:IsShown() and BG.CloseWeightModal then BG.CloseWeightModal() end
        BG.LayoutGenInst()
        BG.SyncGenPop()
        BG.genScrim:Show()
        BG.genPop:Show()
    end

    BG.CloseGenPop = function()
        if BG.genPop then BG.genPop:Hide() end
        if BG.genScrim then BG.genScrim:Hide() end
    end
end

function BG.BWEnsureInstSet()
    if BG.instReady ~= true then
        if type(BG.bwInstSet) ~= "table" then BG.bwInstSet = {} end
        BG.bwInstSetKey = nil
        local defOn = BG.DefaultInstOn(BG.InstDefs())
        for k, v in pairs(defOn) do BG.bwInstSet[k] = v end
        if type(BG.instSet) == "table" then
            for k, v in pairs(BG.instSet) do BG.bwInstSet[k] = v end
        end
        return BG.bwInstSet
    end
    local key = tostring(BG.instGen or 0) .. ":" .. tostring(BG.__bwDefRev or 0)
    if type(BG.bwInstSet) == "table" and BG.bwInstSetKey == key then return BG.bwInstSet end
    if type(BG.bwInstSet) ~= "table" then
        local defOn = BG.DefaultInstOn(BG.InstDefs())
        BG.bwInstSet = {}
        for k, v in pairs(defOn) do BG.bwInstSet[k] = v end
        BG.bwInstSetKey = key
        return BG.bwInstSet
    end
    if type(BG.instSet) == "table" then
        for k, v in pairs(BG.instSet) do BG.bwInstSet[k] = v end
    end
    BG.bwInstSetKey = key
    return BG.bwInstSet
end

function BG.BWInstChanged()
    BG.bwInstGen = (BG.bwInstGen or 0) + 1
end

function BG.SkinHudPopup(pop)
    if not pop then return end
    local popFill = nil
    if ns.hui and ns.hui.SkinPopup then
        popFill = ns.hui.SkinPopup(pop, 8, "both", ns.hui.layer.L0)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(pop) end
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        if popFill then pop.__dfWindowFill = popFill end
        ns.ForeverSkin.Register(pop, "hudWindow")
    end
end


function BG.PlanMgrItems()
    local out = {}
    local onlyHid = BG.planMgrOnlyHidden and true or false
    local presets = PresetList()
    for i = 1, #presets do
        local pe = presets[i]
        if type(pe) == "table" then
            local hid = BG.IsPeHidden(pe)
            if not onlyHid or hid then
                local short, full = PresetText(pe)
                local label = L["预设"]
                if pe.manual then label = L["手动"] end
                local active = false
                if pe.auto then
                    active = (BG.usingPlan == nil and BG.autoPlan == pe.auto)
                elseif pe.fixed then
                    active = (BG.usingPlan ~= nil and BG.usingPlan.fixed == pe.fixed)
                elseif pe.guide then
                    active = (BG.usingPlan ~= nil and BG.usingPlan.guide == pe.guide)
                elseif pe.manual then
                    active = (BG.usingPlan ~= nil and BG.usingPlan.manual == true)
                end
                out[#out + 1] = {
                    key = pe.manual and "M|manual" or ("P|" .. tostring(BG.PresetKey(pe))),
                    ref = pe,
                    pe = pe,
                    name = tostring(full or short or L["方案"]),
                    nameShort = short and tostring(short) or nil,
                    tag = label,
                    kind = (pe.manual and "manual" or "preset"),
                    srcSet = pe.srcSet,
                    active = active,
                    hidden = hid and true or false,
                    canRename = false,
                    canDelete = (pe.manual and true or false),
                }
            end
        end
    end
    local plans = PlansFor(BG.cls)
    for i = 1, #plans do
        local p = plans[i]
        if type(p) == "table" and (p.tspec == nil or p.tspec == BG.tspec) then
            local hid = p.hidden and true or false
            if not onlyHid or hid then
                out[#out + 1] = {
                    key = "U@" .. tostring(p),
                    ref = p,
                    userPlan = p,
                    name = (type(p.name) == "string" and p.name ~= "") and p.name or format(L["方案 %d"], i),
                    nameShort = nil,
                    tag = L["自建"],
                    kind = "user",
                    srcSet = nil,
                    active = (BG.usingPlan == p),
                    hidden = hid,
                    canRename = true,
                    canDelete = true,
                }
            end
        end
    end
    return out
end

function BG.MgrPaintBtn(b, enabled, label, mode)
    if not b then return end
    b:SetText(label)
    b:SetEnabled(enabled and true or false)
    local fs = b:GetFontString()
    if fs then
        if not enabled then
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.45, 0.45, 0.48, 1))
        elseif mode == "ok" then
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.45, 0.95, 0.5, 1))
        elseif mode == "danger" then
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.42, 0.35, 1))
        else
            fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        end
    end
    if ns.ForeverSkin and ns.ForeverSkin.Refresh and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive() and b.__dfLook then
        pcall(ns.ForeverSkin.Refresh, b)
    end
end

function BG.MgrChip(rb, slot, label, ink, width)
    local c = rb[slot]
    if not c then
        if not (ns.hui and ns.hui.MakeSolidChip and ns.hui.PaintSolidChip) then return nil end
        c = ns.hui.MakeSolidChip(rb, (rb:GetFrameLevel() or 1) + 6, 14)
        c:EnableMouse(false)
        rb[slot] = c
    end
    c:SetHeight(14)
    local sig = tostring(label) .. "|" .. tostring(width or 0) .. "|" .. tostring(ink and ink[1] or 0)
    if c.__pmChipSig ~= sig then
        ns.hui.PaintSolidChip(c, label, ink, width, 11)
        c.__pmChipSig = sig
    else
        c:Show()
    end
    return c
end

function BG.MgrApplyCardGrey(rb, grey)
    grey = grey and true or false
    rb.__pmGrey = grey
    local lk = rb.__dfLook
    if lk and lk.art then
        for k, t in pairs(lk.art) do
            if type(k) == "string" and k:sub(1, 2) == "wb" and t and t.IsShown and t:IsShown() then
                t:SetDesaturated(grey)
                if grey then t:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.78, 0.8, 0.84, 1)) end
            end
        end
    end
    local allChips = { rb.chip, rb.kindChip }
    for _, ck in ipairs(rb.__srcChips or {}) do allChips[#allChips + 1] = ck end
    for _, c in ipairs(allChips) do
        if c then
            if grey then c:SetAlpha(0.5) else c:SetAlpha(1) end
            if type(c.__chipFill) == "table" then
                for _, t in ipairs(c.__chipFill) do if t.SetDesaturated then t:SetDesaturated(grey) end end
            end
            if type(c.__chipBorder) == "table" then
                for _, t in ipairs(c.__chipBorder) do if t.SetDesaturated then t:SetDesaturated(grey) end end
            end
            if c.t then
                if grey then c.t:SetTextColor(_G.DF_NS.VisualComp.RGB(0.65, 0.65, 0.68, 1)) else c.t:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 1, 1, 1)) end
            end
        end
    end
    if rb.dot then
        if grey then rb.dot:SetAlpha(0.5) else rb.dot:SetAlpha(1) end
    end
end

function BG.MgrPaintSel(rb, sel, hov)
    sel = sel and true or false
    hov = hov and true or false
    rb.__sel = sel
    if rb.__huiRowSelTex then rb.__huiRowSelTex:Hide() end
    local lk = rb.__dfLook
    local glow = false
    local grey = (rb.__item and rb.__item.hidden) and true or false
    if (sel or hov) and not grey then glow = true end
    if lk and lk.role == "card" then
        lk.selected = false
        lk.state = "norm"
        lk.over = glow
        lk.down = false
        if ns.ForeverSkin and ns.ForeverSkin.Refresh and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive() then
            pcall(ns.ForeverSkin.Refresh, rb)
        end
        if lk.art then
            if lk.art.chosen then lk.art.chosen:Hide() end
            if lk.art.hot then lk.art.hot:Hide() end
        end
    elseif rb.__huiCard and ns.hui and ns.hui.HuiCardState then
        ns.hui.HuiCardState(rb, glow and "hover" or "norm")
    end
    BG.MgrApplyCardGrey(rb, grey)
end

function BG.MgrStopEdit(rb)
    if not rb then return end
    rb.__renaming = nil
    rb.__renKey = nil
    if rb.edit then
        if rb.edit.ClearFocus then rb.edit:ClearFocus() end
        rb.edit:Hide()
    end
    if rb.title then rb.title:Show() end
end

function BG.PaintPlanMgrList()
    local pop = BG.planMgrPop
    if not pop or not pop.rows then return end
    local items = BG.PlanMgrItems()
    pop.__items = items
    local selIdx = nil
    for i = 1, #items do
        if items[i].key == pop.__selKey then selIdx = i break end
    end
    if not selIdx and #items > 0 then
        selIdx = 1
        pop.__selKey = items[1].key
    elseif not selIdx then
        pop.__selKey = nil
    end
    pop.__selItem = selIdx and items[selIdx] or nil

    local PAGE = pop.PAGE or 7
    local visRows = math.min(PAGE, #items)
    if visRows < 1 then visRows = 1 end
    pop:SetHeight(50 + visRows * 48 + (visRows - 1) * 4 + 18)
    local maxFirst = math.max(0, #items - PAGE)
    local first = math.max(0, math.min(BG.planMgrFirst or 0, maxFirst))
    if selIdx and selIdx <= first then first = selIdx - 1 end
    if selIdx and selIdx > first + PAGE then first = selIdx - PAGE end
    first = math.max(0, math.min(first, maxFirst))
    BG.planMgrFirst = first

    if pop.onlyBtn then
        if BG.planMgrOnlyHidden then pop.onlyBtn:SetText(L["显示全部"]) else pop.onlyBtn:SetText(L["只看已隐藏"]) end
    end

    for i = 1, #pop.rows do
        local rb = pop.rows[i]
        local it = items[first + i]
        if not it then
            BG.MgrStopEdit(rb)
            rb.__item = nil
            rb:Hide()
        else
            local sel = (it.key == pop.__selKey)
            if rb.__renaming and rb.__renKey ~= it.key then BG.MgrStopEdit(rb) end
            rb.__item = it
            rb:Show()

            local mainChip = nil
            local chipSpan = 30
            if it.pe and not it.pe.manual and type(PlanChip) == "function" then
                mainChip = PlanChip(rb)
                if rb.kindChip and rb.kindChip ~= mainChip then rb.kindChip:Hide() end
            elseif it.userPlan then
                mainChip = BG.MgrChip(rb, "kindChip", L["自建"], BG.CHIP_INK_SRC.craft or BG.CHIP_INK_SRC.other, nil)
            else
                mainChip = BG.MgrChip(rb, "kindChip", L["手动"], BG.CHIP_INK_SRC.quest or BG.CHIP_INK_SRC.other, nil)
            end
            if mainChip then
                mainChip:ClearAllPoints()
                mainChip:SetPoint("TOPRIGHT", rb, "TOPRIGHT", -8, -5)
                mainChip:Show()
                chipSpan = mainChip:GetWidth() or 30
            end
            if rb.hidChip then rb.hidChip:Hide() end

            local rw = rb:GetWidth() or 208
            rb.title:ClearAllPoints()
            rb.title:SetPoint("TOPLEFT", rb, "TOPLEFT", 8, -5)
            rb.title:SetPoint("TOPRIGHT", rb, "TOPRIGHT", -(chipSpan + 20), -5)
            rb.title:SetWordWrap(false)
            rb.title:SetJustifyH("LEFT")
            rb.title:SetJustifyV("MIDDLE")
            rb.title:SetText(it.name)
            if it.nameShort and it.nameShort ~= it.name then
                local tw = rb.title:GetStringWidth() or 0
                if type(tw) == "number" and tw > (rw - chipSpan - 32) then rb.title:SetText(it.nameShort) end
            end

            local hBtn = rb.hideBtn
            local delB = rb.delBtn
            local renB = rb.renBtn
            local canDel = it.canDelete and true or false
            local armed = (canDel and pop.__delArmKey == it.key) and true or false
            renB:Show()
            delB:Show()

            local topChip = mainChip
            if rb.dot then
                rb.dot:ClearAllPoints()
                rb.dot:SetSize(13, 13)
                if topChip then rb.dot:SetPoint("RIGHT", topChip, "LEFT", -5, 0) end
                if it.active and not rb.__renaming then rb.dot:Show() else rb.dot:Hide() end
            end

            if it.pe and it.pe.srcSet then
                BG.PaintSrcChips(rb, it.pe.srcSet)
            else
                BG.PaintSrcChips(rb, nil)
            end
            if rb.guideBtn then rb.guideBtn:Hide() end

            if rb.__renaming then
                rb.title:Hide()
                rb.edit:Show()
            else
                rb.title:Show()
                rb.edit:Hide()
            end
            if it.hidden then
                rb.title:SetTextColor(_G.DF_NS.VisualComp.RGB(0.6, 0.61, 0.65, 1))
            elseif sel then
                rb.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
            else
                rb.title:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            end

            BG.MgrPaintBtn(hBtn, true, it.hidden and L["恢复"] or L["隐藏"], it.hidden and "ok" or "norm")
            BG.MgrPaintBtn(renB, it.canRename, L["改名"], "norm")
            BG.MgrPaintBtn(delB, canDel, armed and L["确认"] or L["删除"], armed and "danger" or "norm")
            BG.MgrPaintSel(rb, sel, false)
        end
    end

    if pop.emptyFs then
        if #items == 0 then
            if BG.planMgrOnlyHidden then pop.emptyFs:SetText(L["暂无已隐藏的方案"]) else pop.emptyFs:SetText(L["当前没有可管理的方案"]) end
            pop.emptyFs:Show()
        else
            pop.emptyFs:Hide()
        end
    end
end

function BG.SyncPlanMgr()
    BG.PaintPlanMgrList()
end

function BG.BuildPlanMgr()
    if BG.planMgrPop then return end
    local host = ns.MainFrame or UIParent
    local cardW = 208
    local slotW = cardW + 16 + 3 * 52 + 2 * 6
    local W = slotW + 40
    local PAGE = 7
    local rowH, gap = 48, 4
    local pitch = rowH + gap
    local listH = PAGE * rowH + (PAGE - 1) * gap
    local H = 50 + listH + 18

    local function MkBtn(parent, text, w, h, fsz)
        local b = ns.CreateButton(parent)
        local fs = b:GetFontString()
        if fs then fs:SetFont(ns.FONT, fsz or 12, "") end
        b:SetText(text)
        b:SetSize(w, h or 24)
        b:SetPushedTextOffset(0, 0)
        b:SetFrameLevel((parent:GetFrameLevel() or 1) + 8)
        return b
    end

    local scrim = CreateFrame("Frame", nil, host)
    scrim:SetAllPoints(host)
    scrim:SetFrameStrata("FULLSCREEN_DIALOG")
    scrim:SetFrameLevel(260)
    scrim:EnableMouse(true)
    local sbg = scrim:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    sbg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0, 0, 0, 0.45))
    scrim:Hide()
    scrim:SetScript("OnMouseDown", function() BG.ClosePlanMgr() end)

    local pop = CreateFrame("Frame", "DungeonsForever_BisPlanMgrPop", host, "BackdropTemplate")
    pop:SetSize(W, H)
    pop:SetFrameStrata("FULLSCREEN_DIALOG")
    pop:SetFrameLevel(262)
    pop:SetPoint("CENTER", host, "CENTER", 0, 0)
    pop:SetMovable(true)
    pop:SetClampedToScreen(true)
    pop:EnableMouse(true)
    pop.PAGE = PAGE
    pop:Hide()
    BG.SkinHudPopup(pop)
    BG.planMgrPop, BG.planMgrScrim = pop, scrim
    if type(UISpecialFrames) == "table" then
        local hasIt = false
        for _, nm in ipairs(UISpecialFrames) do if nm == "DungeonsForever_BisPlanMgrPop" then hasIt = true break end end
        if not hasIt then table.insert(UISpecialFrames, "DungeonsForever_BisPlanMgrPop") end
    end

    pop:HookScript("OnHide", function()
        for _, r in ipairs(pop.rows or {}) do BG.MgrStopEdit(r) end
        pop.__delArmKey = nil
        scrim:Hide()
        if BG.manageBtn then SetButtonSelected(BG.manageBtn, false) end
    end)

    local tbar = CreateFrame("Frame", nil, pop)
    tbar:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, -15)
    tbar:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -160, -15)
    tbar:SetHeight(26)
    tbar:SetFrameLevel((pop:GetFrameLevel() or 1) + 2)
    tbar:EnableMouse(true)
    tbar:RegisterForDrag("LeftButton")
    tbar:SetScript("OnDragStart", function() pop:StartMoving() end)
    tbar:SetScript("OnDragStop", function() pop:StopMovingOrSizing() end)

    local title = MakeFS(pop, 16, C_GOLD, "LEFT")
    title:SetPoint("LEFT", tbar, "LEFT", 4, 0)
    title:SetText(L["管理方案"])

    local xb = MkBtn(pop, "×", 24, 24, 12)
    xb:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -20, -16)
    xb:SetScript("OnClick", function() ns.PlaySound(1); BG.ClosePlanMgr() end)

    local onlyBtn = MkBtn(pop, L["只看已隐藏"], 92, 24, 12)
    onlyBtn:SetPoint("RIGHT", xb, "LEFT", -8, 0)
    onlyBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        BG.planMgrOnlyHidden = not (BG.planMgrOnlyHidden and true or false)
        BG.planMgrFirst = 0
        pop.__selKey = nil
        pop.__delArmKey = nil
        BG.SyncPlanMgr()
    end)
    pop.onlyBtn = onlyBtn

    local listBox = CreateFrame("Frame", nil, pop)
    listBox:SetSize(slotW, listH)
    listBox:SetPoint("TOPLEFT", pop, "TOPLEFT", 20, -50)

    local function wheelScroll(delta)
        local items = pop.__items or BG.PlanMgrItems()
        local maxFirst = math.max(0, #items - PAGE)
        local cur = BG.planMgrFirst or 0
        local nxt = math.max(0, math.min(cur - delta, maxFirst))
        if nxt ~= cur then
            BG.planMgrFirst = nxt
            BG.PaintPlanMgrList()
        end
    end

    local emptyFs = MakeFS(listBox, 14, C_DIM, "CENTER")
    emptyFs:SetPoint("TOPLEFT", listBox, "TOPLEFT", 0, -26)
    emptyFs:SetWidth(slotW)
    emptyFs:Hide()
    pop.emptyFs = emptyFs

    pop.rows = {}
    for i = 1, PAGE do
        local rb = MakePlanRow(listBox)
        rb:SetSize(cardW, rowH)
        if rb.SetClipsChildren then rb:SetClipsChildren(false) end
        rb:SetPoint("TOPLEFT", listBox, "TOPLEFT", 0, -(i - 1) * pitch)
        rb:RegisterForClicks("LeftButtonUp")
        rb.edit:ClearAllPoints()
        rb.edit:SetPoint("TOPLEFT", rb, "TOPLEFT", 8, -5)
        rb.edit:SetPoint("TOPRIGHT", rb, "TOPRIGHT", -20, -5)
        rb.edit:SetHeight(22)
        rb.edit:SetMaxLetters(16)
        rb.edit:SetAutoFocus(false)
        local efs = rb.edit.GetFontString and rb.edit:GetFontString() or nil
        if efs and efs.SetFont then efs:SetFont(ns.FONT, 14, "") end

        local hBtn = MkBtn(rb, L["隐藏"], 52, 24, 12)
        local delB = MkBtn(rb, L["删除"], 52, 24, 12)
        local renB = MkBtn(rb, L["改名"], 52, 24, 12)
        hBtn:ClearAllPoints()
        hBtn:SetPoint("TOPLEFT", rb, "TOPLEFT", 340, -12)
        delB:ClearAllPoints()
        delB:SetPoint("TOPLEFT", rb, "TOPLEFT", 282, -12)
        renB:ClearAllPoints()
        renB:SetPoint("TOPLEFT", rb, "TOPLEFT", 224, -12)
        rb.hideBtn, rb.delBtn, rb.renBtn = hBtn, delB, renB

        hBtn:SetScript("OnClick", function(self)
            local row = self:GetParent()
            local it = row and row.__item or nil
            if not it then return end
            ns.PlaySound(1)
            if it.userPlan then
                if it.hidden then it.userPlan.hidden = nil else it.userPlan.hidden = true end
            elseif it.pe then
                BG.SetPeHidden(it.pe, not it.hidden)
            end
            pop.__delArmKey = nil
            if BG.RequestRender then BG.RequestRender() end
            BG.SyncPlanMgr()
        end)

        renB:SetScript("OnClick", function(self)
            local row = self:GetParent()
            local it = row and row.__item or nil
            if not (it and it.canRename and it.userPlan) then return end
            ns.PlaySound(1)
            pop.__selKey = it.key
            pop.__delArmKey = nil
            row.__renaming = true
            row.__renKey = it.key
            row.edit:SetText(it.name)
            BG.SyncPlanMgr()
            ns.FocusEdit(row.edit)
            if row.edit.HighlightText then row.edit:HighlightText() end
        end)

        delB:SetScript("OnClick", function(self)
            local row = self:GetParent()
            local it = row and row.__item or nil
            local canDel = (it and it.canDelete) and true or false
            if not canDel then return end
            ns.PlaySound(1)
            if pop.__delArmKey ~= it.key then
                pop.__delArmKey = it.key
                BG.SyncPlanMgr()
                if type(C_Timer) == "table" and C_Timer.After then
                    local k = it.key
                    C_Timer.After(2.5, function()
                        if pop.__delArmKey == k then
                            pop.__delArmKey = nil
                            if pop:IsShown() then BG.SyncPlanMgr() end
                        end
                    end)
                end
                return
            end
            pop.__delArmKey = nil
            local target = it.userPlan or (it.pe and it.pe.manual and BG.ManualPlan and BG.ManualPlan()) or nil
            if target and BG.DropPlan(target) then
                if BG.usingPlan == target then BG.usingPlan = nil end
                pop.__selKey = nil
            end
            if BG.RequestRender then BG.RequestRender() end
            BG.SyncPlanMgr()
        end)

        rb.edit:SetScript("OnEnterPressed", function(self)
            local it = rb.__item
            if it and it.userPlan then
                local nm = tostring(self:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if nm ~= "" then it.userPlan.name = nm end
            end
            self:ClearFocus()
            self:Hide()
            rb.__renaming = nil
            rb.title:Show()
            ns.PlaySound(1)
            if BG.RequestRender then BG.RequestRender() end
            BG.SyncPlanMgr()
        end)
        rb.edit:SetScript("OnEscapePressed", function(self)
            self:ClearFocus()
            self:Hide()
            rb.__renaming = nil
            rb.title:Show()
            BG.SyncPlanMgr()
        end)
        rb.edit:SetScript("OnEditFocusLost", function(self)
            if rb.__renaming then
                rb.__renaming = nil
                rb.title:Show()
                self:Hide()
            end
        end)

        rb:SetScript("OnClick", function(self)
            local it = self.__item
            if not it then return end
            ns.PlaySound(1)
            pop.__selKey = it.key
            pop.__delArmKey = nil
            BG.SyncPlanMgr()
        end)
        rb:SetScript("OnEnter", function(self)
            BG.MgrPaintSel(self, self.__sel, true)
        end)
        rb:SetScript("OnLeave", function(self)
            BG.MgrPaintSel(self, self.__sel, false)
        end)
        rb:SetScript("OnMouseWheel", function(_, delta) wheelScroll(delta) end)
        rb:Hide()
        pop.rows[i] = rb
    end
    listBox:EnableMouseWheel(true)
    listBox:SetScript("OnMouseWheel", function(_, delta) wheelScroll(delta) end)
end

function BG.OpenPlanMgr()
    if BG.BuildPlanMgr then BG.BuildPlanMgr() end
    local pop, scrim = BG.planMgrPop, BG.planMgrScrim
    if not pop or not scrim then return end
    if BG.HideSrcFanTray then BG.HideSrcFanTray() end
    for _, r in ipairs(pop.rows or {}) do BG.MgrStopEdit(r) end
    local items = BG.PlanMgrItems()
    pop.__selKey = nil
    for i = 1, #items do
        if items[i].active then pop.__selKey = items[i].key break end
    end
    if not pop.__selKey and #items > 0 then pop.__selKey = items[1].key end
    BG.planMgrFirst = 0
    BG.planMgrOnlyHidden = false
    pop.__delArmKey = nil
    scrim:Show()
    pop:Show()
    SetButtonSelected(BG.manageBtn, true)
    BG.SyncPlanMgr()
end

function BG.ClosePlanMgr()
    local pop, scrim = BG.planMgrPop, BG.planMgrScrim
    if pop then
        for _, r in ipairs(pop.rows or {}) do BG.MgrStopEdit(r) end
        pop.__delArmKey = nil
        pop:Hide()
    end
    if scrim then scrim:Hide() end
    if BG.manageBtn then SetButtonSelected(BG.manageBtn, false) end
end

function BG.BuildBwFilter()
    if BG.bwFilterPop then return end
    local host = ns.MainFrame or UIParent
    local RING = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing"
    local DISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
    local MARK = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark"
    local function MkBtn2(p, text, minw)
        local b = ns.CreateButton(p)
        local fs = b:GetFontString()
        if fs then fs:SetFont(ns.FONT, 14, "") end
        b:SetText(text)
        local tw = (fs and fs:GetStringWidth()) or 0
        b:SetSize(math.max(minw or 48, math.floor(tw + 18 + 0.5)), 24)
        b:SetPushedTextOffset(0, 0)
        return b
    end
    local scrim = CreateFrame("Frame", nil, host)
    scrim:SetAllPoints(host)
    scrim:SetFrameStrata("FULLSCREEN_DIALOG")
    scrim:SetFrameLevel(240)
    scrim:EnableMouse(true)
    local sbg = scrim:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    sbg:SetColorTexture(0, 0, 0, 0.45)
    scrim:Hide()
    scrim:SetScript("OnMouseDown", function() if BG.CloseBwFilter then BG.CloseBwFilter() end end)
    local pop = CreateFrame("Frame", "DungeonsForever_BisBwFilter", host, "BackdropTemplate")
    pop:SetFrameStrata("FULLSCREEN_DIALOG")
    pop:SetFrameLevel(242)
    pop:SetSize(990, 440)
    pop:SetPoint("CENTER", host, "CENTER", 0, 0)
    pop:SetMovable(true)
    pop:EnableMouse(true)
    pop:SetClampedToScreen(true)
    pop:Hide()
    BG.SkinHudPopup(pop)
    local tb = CreateFrame("Frame", nil, pop)
    tb:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, -16)
    tb:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -16, -16)
    tb:SetHeight(22)
    tb:EnableMouse(true)
    tb:RegisterForDrag("LeftButton")
    tb:SetScript("OnDragStart", function() pop:StartMoving() end)
    tb:SetScript("OnDragStop", function() pop:StopMovingOrSizing() end)
    local ttl = MakeFS(tb, 16, C_WHITE, "LEFT")
    ttl:SetPoint("LEFT", tb, "LEFT", 4, 0)
    ttl:SetText(L["筛选"])
    local y = -42
    local lvTitle = MakeFS(pop, 14, C_GOLD, "LEFT")
    lvTitle:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, y)
    lvTitle:SetText(L["等级筛选"])
    y = y - 28
    local lvLab = MakeFS(pop, 14, C_TEXT, "LEFT")
    lvLab:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, y)
    lvLab:SetText(L["等级"])
    local lvEb = ns.CreateEditBox and ns.CreateEditBox(pop, 48) or nil
    if lvEb then
        lvEb:SetSize(48, 24)
        lvEb:SetPoint("LEFT", lvLab, "RIGHT", 8, 0)
        lvEb:SetNumeric(true)
        local efs = lvEb.GetFontString and lvEb:GetFontString() or nil
        if efs and efs.SetFont then efs:SetFont(ns.FONT, 14, "") end
        lvEb:SetText(tostring(BG.filterLv or PlayerLevel() or 60))
        lvEb:SetScript("OnEnterPressed", function(self) BG.bwFilterApplyLv(); self:ClearFocus() end)
        lvEb:SetScript("OnEditFocusLost", function() BG.bwFilterApplyLv() end)
    end
    local curBtn = MkBtn2(pop, L["当前"], 48)
    curBtn:SetPoint("LEFT", lvEb or lvLab, "RIGHT", 8, 0)
    curBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        local pl = PlayerLevel() or 60
        BG.filterLv = pl
        BG.onlyUsable = true
        if lvEb then lvEb:SetText(tostring(pl)) end
        SaveFilterPrefs()
        if BG.RequestRender then BG.RequestRender() end
    end)
    local maxBtn = MkBtn2(pop, L["满级"], 52)
    maxBtn:SetPoint("LEFT", curBtn, "RIGHT", 8, 0)
    maxBtn:SetScript("OnClick", function() ns.PlaySound(1); if lvEb then lvEb:SetText("60") end; BG.bwFilterApplyLv() end)
    BG.bwFilterLvEb = lvEb
    BG.bwFilterCur, BG.bwFilterMax = curBtn, maxBtn
    BG.bwFilterApplyLv = function()
        local n = tonumber(lvEb and lvEb:GetText() or "") or PlayerLevel() or 60
        n = math.floor(n)
        if n < 1 then n = 1 elseif n > 60 then n = 60 end
        BG.filterLv = n
        BG.onlyUsable = true
        SaveFilterPrefs()
        if BG.RequestRender then BG.RequestRender() end
    end
    y = y - 30
    BG.EnsureArmorSel()
    local ARM = { { 1, L["布甲"] }, { 2, L["皮甲"] }, { 3, L["锁甲"] }, { 4, L["板甲"] } }
    BG.bwArmorChecks = {}
    local ax = 16
    for i = 1, #ARM do
        local u, lab = ARM[i][1], ARM[i][2]
        local bt = CreateFrame("Button", nil, pop)
        bt:SetSize(54, 20)
        local bx = CreateFrame("Frame", nil, bt)
        bx:SetSize(14, 14)
        bx:SetPoint("LEFT", bt, "LEFT", 2, 0)
        bt.ring = bx:CreateTexture(nil, "ARTWORK")
        bt.ring:SetAllPoints()
        bt.ring:SetTexture(RING)
        bt.disc = bx:CreateTexture(nil, "ARTWORK")
        bt.disc:SetAllPoints()
        bt.disc:SetTexture(DISC)
        bt.tick = bx:CreateTexture(nil, "OVERLAY")
        bt.tick:SetAllPoints()
        bt.tick:SetTexture(MARK)
        bt.label = MakeFS(bt, 14, C_TEXT, "LEFT")
        bt.label:SetPoint("LEFT", bx, "RIGHT", 5, 0)
        bt.label:SetWordWrap(false)
        bt.label:SetText(lab)
        bt.u = u
        local function paint(on)
            bt.ring:SetShown(not on)
            bt.disc:SetShown(on)
            bt.tick:SetShown(on)
            if on then
                bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
                bt.tick:SetVertexColor(1, 1, 1, 1)
                bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            else
                bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
                bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1))
            end
        end
        bt.SetChk = paint
        paint(BG.bwArmorSel and BG.bwArmorSel[u] and true or false)
        bt:SetScript("OnClick", function()
            BG.bwArmorSel[u] = not BG.bwArmorSel[u]
            paint(BG.bwArmorSel[u] and true or false)
            ns.PlaySound(1)
            SaveFilterPrefs()
            if BG.RequestRender then BG.RequestRender() end
        end)
        bt:SetPoint("TOPLEFT", pop, "TOPLEFT", ax, y)
        ax = ax + 57
        BG.bwArmorChecks[u] = bt
    end
    y = y - 30
    local pvpChk = CreateFrame("Button", nil, pop)
    pvpChk:SetSize(205, 20)
    pvpChk:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, y)
    local pvx = CreateFrame("Frame", nil, pvpChk)
    pvx:SetSize(14, 14)
    pvx:SetPoint("LEFT", pvpChk, "LEFT", 2, 0)
    pvpChk.ring = pvx:CreateTexture(nil, "ARTWORK")
    pvpChk.ring:SetAllPoints()
    pvpChk.ring:SetTexture(RING)
    pvpChk.disc = pvx:CreateTexture(nil, "ARTWORK")
    pvpChk.disc:SetAllPoints()
    pvpChk.disc:SetTexture(DISC)
    pvpChk.tick = pvx:CreateTexture(nil, "OVERLAY")
    pvpChk.tick:SetAllPoints()
    pvpChk.tick:SetTexture(MARK)
    pvpChk.label = MakeFS(pvpChk, 14, C_TEXT, "LEFT")
    pvpChk.label:SetPoint("LEFT", pvx, "RIGHT", 5, 0)
    pvpChk.label:SetWordWrap(false)
    pvpChk.label:SetText(L["全部中不显示 PVP"])
    local function paintPvp(on)
        pvpChk.ring:SetShown(not on)
        pvpChk.disc:SetShown(on)
        pvpChk.tick:SetShown(on)
        if on then
            pvpChk.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
            pvpChk.tick:SetVertexColor(1, 1, 1, 1)
            pvpChk.label:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        else
            pvpChk.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            pvpChk.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1))
        end
    end
    pvpChk.SetChk = paintPvp
    if BG.bwHidePvpInAll == nil then BG.bwHidePvpInAll = true end
    paintPvp(BG.bwHidePvpInAll)
    pvpChk:SetScript("OnClick", function()
        BG.bwHidePvpInAll = not BG.bwHidePvpInAll
        paintPvp(BG.bwHidePvpInAll)
        ns.PlaySound(1)
        SaveFilterPrefs()
        if BG.RequestRender then BG.RequestRender() end
    end)
    BG.bwPvpChk = pvpChk
    local rightX = 250
    local yR = -42
    local dTitle = MakeFS(pop, 14, C_GOLD, "LEFT")
    dTitle:SetPoint("TOPLEFT", pop, "TOPLEFT", rightX, yR)
    dTitle:SetText(L["副本筛选"])
    yR = yR - 22
    BG.BWEnsureInstSet()
    local defs = BG.InstDefs()
    local rowH = 18
    local innerCols, colW = 4, 180
    BG.bwFilterChecks = {}
    local function LevelHex(lo, hi, gkey)
        if gkey == "raid" or gkey == "world" then return _G.DF_NS.VisualComp.HexFromHex("ffffff") end
        lo = tonumber(lo)
        hi = tonumber(hi)
        if not lo or not hi then return _G.DF_NS.VisualComp.HexFromHex("ffffff") end
        local plv = tonumber((UnitLevel and UnitLevel("player")) or (PlayerLevel and PlayerLevel()) or 60) or 60
        if hi < plv then return _G.DF_NS.VisualComp.HexFromHex("9a9a9a") end
        if lo > plv then return _G.DF_NS.VisualComp.HexFromHex("ff4040") end
        return _G.DF_NS.VisualComp.HexFromHex("ffffff")
    end
    local function MkChk(parent, w, txt, key)
        local bt = CreateFrame("Button", nil, parent)
        bt:SetSize(w, rowH)
        local bx = CreateFrame("Frame", nil, bt)
        bx:SetSize(12, 12)
        bx:SetPoint("LEFT", bt, "LEFT", 2, 0)
        bt.ring = bx:CreateTexture(nil, "ARTWORK")
        bt.ring:SetAllPoints()
        bt.ring:SetTexture(RING)
        bt.disc = bx:CreateTexture(nil, "ARTWORK")
        bt.disc:SetAllPoints()
        bt.disc:SetTexture(DISC)
        bt.tick = bx:CreateTexture(nil, "OVERLAY")
        bt.tick:SetAllPoints()
        bt.tick:SetTexture(MARK)
        bt.label = MakeFS(bt, 14, C_TEXT, "LEFT")
        bt.label:SetPoint("LEFT", bx, "RIGHT", 4, 0)
        bt.label:SetWordWrap(false)
        bt.label:SetWidth(w - 18)
        bt.label:SetText(txt)
        bt.key = key
        local function paint(on)
            bt.ring:SetShown(not on)
            bt.disc:SetShown(on)
            bt.tick:SetShown(on)
            if on then
                bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.91, 0.78, 0.42))
                bt.tick:SetVertexColor(1, 1, 1, 1)
            else
                bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            end
        end
        bt.SetChk = paint
        bt:SetScript("OnClick", function()
            BG.bwInstSet[key] = not BG.bwInstSet[key]
            paint(BG.bwInstSet[key] and true or false)
            ns.PlaySound(1)
            if BG.RequestRender then BG.RequestRender() end
            if BG.bwRefreshGroups then BG.bwRefreshGroups() end
        end)
        paint(BG.bwInstSet[key] and true or false)
        return bt
    end
    local groupDefs = { { "dungeon", L["5 人本"] }, { "raid", L["团本"] }, { "world", L["世界首领"] } }
    BG.bwGroups = {}
    BG.bwGroupOpen = { dungeon = true, raid = true, world = true }
    for _, gd in ipairs(groupDefs) do
        local gkey, glabel = gd[1], gd[2]
        local list = defs[gkey] or {}
        local head = CreateFrame("Button", nil, pop)
        head:SetPoint("TOPLEFT", pop, "TOPLEFT", rightX, 0)
        head:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -12, 0)
        head:SetHeight(20)
        local arrow = head:CreateTexture(nil, "ARTWORK")
        arrow:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga")
        arrow:SetSize(13, 13)
        arrow:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
        arrow:SetPoint("LEFT", head, "LEFT", 0, 0)
        local hf = MakeFS(head, 14, C_GOLD, "LEFT")
        hf:SetPoint("LEFT", arrow, "RIGHT", 4, 0)
        hf:SetText(glabel .. "  " .. tostring(#list))
        local noneB = MkBtn2(head, L["全不选"], 56)
        noneB:SetHeight(18)
        noneB:SetPoint("RIGHT", head, "RIGHT", 0, 0)
        local allB = MkBtn2(head, L["全选"], 44)
        allB:SetHeight(18)
        allB:SetPoint("RIGHT", noneB, "LEFT", -6, 0)
        local selFs = MakeFS(head, 14, C_DIM, "RIGHT")
        selFs:SetPoint("RIGHT", allB, "LEFT", -8, 0)
        selFs:SetWordWrap(false)
        local checks = {}
        for i = 1, #list do
            local e = list[i]
            local lo = tonumber(e.levelMin)
            local hi = tonumber(e.levelMax)
            local hex = LevelHex(lo, hi, gkey)
            local txt = "|cff" .. hex .. BG.InstLabel(e) .. "|r"
            local chk = MkChk(pop, colW, txt, e.key)
            checks[#checks + 1] = chk
            BG.bwFilterChecks[#BG.bwFilterChecks + 1] = chk
        end
        local grp = { key = gkey, head = head, arrow = arrow, checks = checks, allB = allB, noneB = noneB, selFs = selFs, list = list }
        BG.bwGroups[#BG.bwGroups + 1] = grp
        allB:SetScript("OnClick", function()
            ns.PlaySound(1)
            for _, ck in ipairs(checks) do BG.bwInstSet[ck.key] = true; ck.SetChk(true) end
            if BG.RequestRender then BG.RequestRender() end
            BG.bwRefreshGroups()
        end)
        noneB:SetScript("OnClick", function()
            ns.PlaySound(1)
            for _, ck in ipairs(checks) do BG.bwInstSet[ck.key] = false; ck.SetChk(false) end
            if BG.RequestRender then BG.RequestRender() end
            BG.bwRefreshGroups()
        end)
        head:SetScript("OnMouseDown", function()
            BG.bwGroupOpen[gkey] = not BG.bwGroupOpen[gkey]
            BG.bwRefreshGroups()
        end)
    end
    BG.bwRefreshGroups = function()
        local yy = -64
        for gi = 1, #(BG.bwGroups or {}) do
            local g = BG.bwGroups[gi]
            g.head:ClearAllPoints()
            g.head:SetPoint("TOPLEFT", pop, "TOPLEFT", rightX, yy)
            g.head:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -12, yy)
            local on = BG.bwGroupOpen[g.key] and true or false
            if on then
                g.arrow:SetRotation(math.rad(180))
            else
                g.arrow:SetRotation(math.rad(-90))
            end
            local sel = 0
            for _, ck in ipairs(g.checks) do if BG.bwInstSet[ck.key] then sel = sel + 1 end end
            g.selFs:SetText(tostring(sel) .. "/" .. tostring(#g.list))
            yy = yy - 22
            if on then
                for i = 1, #g.checks do
                    local c = (i - 1) % innerCols
                    local rr = math.floor((i - 1) / innerCols)
                    local chk = g.checks[i]
                    chk:ClearAllPoints()
                    chk:SetPoint("TOPLEFT", pop, "TOPLEFT", rightX + c * colW, yy - rr * rowH)
                    chk:Show()
                end
                local rowsN = math.ceil(#g.checks / innerCols)
                yy = yy - rowsN * rowH - 6
            else
                for _, chk in ipairs(g.checks) do chk:Hide() end
                yy = yy - 6
            end
        end
    end
    BG.bwRefreshGroups()
    local close = MkBtn2(pop, L["关闭"], 84)
    close:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", -16, 14)
    close:SetScript("OnClick", function() ns.PlaySound(1); if BG.CloseBwFilter then BG.CloseBwFilter() end end)
    local resetB = MkBtn2(pop, L["恢复默认"], 96)
    resetB:SetPoint("BOTTOMLEFT", pop, "BOTTOMLEFT", 16, 14)
    resetB:SetScript("OnClick", function()
        ns.PlaySound(1)
        local defs2 = BG.InstDefs()
        local defOn2 = BG.DefaultInstOn(defs2)
        BG.bwInstSet = {}
        BG.instSet = BG.instSet or {}
        for _, list in pairs(defs2) do
            for i = 1, #list do
                local e = list[i]
                local on = defOn2[e.key] and true or false
                BG.bwInstSet[e.key] = on
                BG.instSet[e.key] = on
            end
        end
        BG.filterLv = PlayerLevel() or 60
        BG.onlyUsable = true
        BG.bwArmorSel = BG.ArmorDefaultSet(BG.cls)
        BG.bwArmorSelKey = BG.ArmorKey()
        BG.bwHidePvpInAll = true
        if BG.bwPvpChk then BG.bwPvpChk.SetChk(true) end
        for u, bt in pairs(BG.bwArmorChecks or {}) do bt.SetChk(BG.bwArmorSel[u] and true or false) end
        if lvEb then lvEb:SetText(tostring(BG.filterLv)) end
        for _, ck in ipairs(BG.bwFilterChecks or {}) do ck.SetChk(BG.bwInstSet[ck.key] and true or false) end
        if BG.bwRefreshGroups then BG.bwRefreshGroups() end
        SaveFilterPrefs()
        if BG.RequestRender then BG.RequestRender() end
    end)
    BG.bwFilterReset = resetB
    BG.bwFilterPop, BG.bwFilterScrim = pop, scrim
    BG.OpenBwFilter = function()
        BG.BWEnsureInstSet()
        if lvEb then lvEb:SetText(tostring(BG.filterLv or PlayerLevel() or 60)) end
        BG.EnsureArmorSel()
        for u, bt in pairs(BG.bwArmorChecks or {}) do bt.SetChk(BG.bwArmorSel[u] and true or false) end
        for _, ck in ipairs(BG.bwFilterChecks or {}) do ck.SetChk(BG.bwInstSet[ck.key] and true or false) end
        BG.bwGroupOpen = { dungeon = true, raid = true, world = true }
        if BG.bwPvpChk then BG.bwPvpChk.SetChk(BG.bwHidePvpInAll and true or false) end
        if BG.bwRefreshGroups then BG.bwRefreshGroups() end
        scrim:Show()
        pop:Show()
    end
    BG.CloseBwFilter = function()
        pop:Hide()
        scrim:Hide()
    end
end

function BG.PaintWeightRowTone(row, val)
    if not row then return end
    local num = tonumber(val) or 0
    if num == 0 then
        if row.lab then row.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1)) end
        if row.ro then row.ro:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1)) end
        if row.eb then row.eb:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1)) end
    else
        if row.lab then row.lab:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_WHITE))) end
        if row.ro then row.ro:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_WHITE))) end
        if row.eb then row.eb:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_WHITE))) end
    end
end

function BG.BuildWeightModal()
    if BG.wModal then return end
    local host = ns.MainFrame or UIParent
    local W, H = 700, 600
    local function MkBtn(parent, text, minW)
        local bt = ns.CreateButton(parent)
        local fs = bt:GetFontString()
        if fs then fs:SetFont(ns.FONT, 14, "") end
        bt:SetText(text)
        local tw = (fs and fs:GetStringWidth()) or 0
        bt:SetSize(math.max(minW or 0, math.floor(tw + 18 + 0.5)), 24)
        bt:SetPushedTextOffset(0, 0)
        return bt
    end

    local scrim = CreateFrame("Frame", nil, host)
    scrim:SetAllPoints(host)
    scrim:EnableMouse(true)
    scrim:SetFrameStrata("DIALOG")
    scrim:SetFrameLevel(200)
    local sbg = scrim:CreateTexture(nil, "BACKGROUND")
    sbg:SetAllPoints()
    sbg:SetColorTexture(0, 0, 0, 0.45)
    scrim:Hide()
    scrim:SetScript("OnMouseDown", function()
        if BG.CloseWeightModal then BG.CloseWeightModal() end
    end)

    local pop = CreateFrame("Frame", "DungeonsForever_BisWeightModal", host, "BackdropTemplate")
    pop:SetSize(W, H)
    pop:SetFrameStrata("DIALOG")
    pop:SetFrameLevel(202)
    pop:SetPoint("CENTER", host, "CENTER", 0, 0)
    pop:EnableMouse(true)
    pop:SetMovable(true)
    pop:Hide()
    BG.SkinHudPopup(pop)
    BG.wModal, BG.wScrim = pop, scrim

    local tbar = CreateFrame("Frame", nil, pop)
    tbar:SetPoint("TOPLEFT", pop, "TOPLEFT", 16, -16)
    tbar:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -16, -16)
    tbar:SetHeight(22)
    tbar:EnableMouse(true)
    tbar:RegisterForDrag("LeftButton")
    tbar:SetScript("OnDragStart", function() pop:StartMoving() end)
    tbar:SetScript("OnDragStop", function() pop:StopMovingOrSizing() end)
    BG.wTitle = MakeFS(tbar, 16, C_WHITE, "LEFT")
    BG.wTitle:SetPoint("LEFT", tbar, "LEFT", 4, 0)
    local xb = MkBtn(tbar, "×", 22)
    xb:SetSize(22, 22)
    xb:SetPoint("RIGHT", tbar, "RIGHT", 0, 0)
    xb:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.CloseWeightModal then BG.CloseWeightModal() end
    end)

    local editBtn = MkBtn(pop, L["权重编辑"], 0)
    editBtn:SetPoint("TOPLEFT", pop, "TOPLEFT", 18, -44)
    editBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        BG.wView = "edit"
        if BG.SyncWeightModal then BG.SyncWeightModal() end
    end)
    local allocBtn = MkBtn(pop, L["专精分配"], 0)
    allocBtn:SetPoint("LEFT", editBtn, "RIGHT", 8, 0)
    allocBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        BG.wView = "alloc"
        if BG.SyncWeightModal then BG.SyncWeightModal() end
    end)
    BG.wEditBtn, BG.wAllocBtn = editBtn, allocBtn

    local paEdit = CreateFrame("Frame", nil, pop)
    paEdit:SetPoint("TOPLEFT", pop, "TOPLEFT", 0, -72)
    paEdit:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", 0, 52)
    BG.wPaneEdit = paEdit
    local paAlloc = CreateFrame("Frame", nil, pop)
    paAlloc:SetPoint("TOPLEFT", pop, "TOPLEFT", 0, -72)
    paAlloc:SetPoint("BOTTOMRIGHT", pop, "BOTTOMRIGHT", 0, 52)
    paAlloc:Hide()
    BG.wPaneAlloc = paAlloc

    BG.wSchBtn = MkBtn(paEdit, L["默认（自动探测）"], 260)
    BG.wSchBtn:SetPoint("TOPLEFT", paEdit, "TOPLEFT", 16, -6)
    BG.wImportBtn = MkBtn(paEdit, L["导入"], 48)
    BG.wImportBtn:SetPoint("LEFT", BG.wSchBtn, "RIGHT", 8, 0)
    BG.wExportBtn = MkBtn(paEdit, L["导出"], 48)
    BG.wExportBtn:SetPoint("LEFT", BG.wImportBtn, "RIGHT", 8, 0)
    BG.wNewBtn = MkBtn(paEdit, L["新建"], 48)
    BG.wNewBtn:SetPoint("LEFT", BG.wExportBtn, "RIGHT", 8, 0)
    BG.wRenameBtn = MkBtn(paEdit, L["重命名"], 56)
    BG.wRenameBtn:SetPoint("LEFT", BG.wNewBtn, "RIGHT", 8, 0)
    BG.wDelBtn = MkBtn(paEdit, L["删除"], 48)
    BG.wDelBtn:SetPoint("LEFT", BG.wRenameBtn, "RIGHT", 8, 0)
    BG.wResetBtn = MkBtn(paEdit, L["重置"], 48)
    BG.wResetBtn:SetPoint("LEFT", BG.wDelBtn, "RIGHT", 8, 0)
    BG.wImportBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.OpenWeightStr then BG.OpenWeightStr("import") end
    end)
    BG.wExportBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.OpenWeightStr then BG.OpenWeightStr("export") end
    end)

    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(BG.wSchBtn) end
    BG.wSchBtn:SetScript("OnClick", function(self)
        ns.PlaySound(1)
        local items = { { text = L["默认（自动探测）"], func = function()
            BG.wActive = nil
            BumpWeights(); SaveWeightPrefs()
            if BG.SyncWeightModal then BG.SyncWeightModal() end
            BG.RequestRender()
        end } }
        for i, s in ipairs(BG.wSchemes or {}) do
            items[#items + 1] = { text = s.name or "", func = function()
                BG.wActive = i
                BumpWeights(); SaveWeightPrefs()
                if BG.SyncWeightModal then BG.SyncWeightModal() end
                BG.RequestRender()
            end }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)
    BG.wNewBtn:SetScript("OnClick", function() ns.PlaySound(1); OpenWeightDialog("new") end)
    BG.wRenameBtn:SetScript("OnClick", function()
        ns.PlaySound(1)
        if BG.wActive then OpenWeightDialog("edit", BG.wActive) end
    end)
    BG.wDelBtn:SetScript("OnClick", function()
        if not BG.wActive then return end
        ns.PlaySound(1)
        local idx = BG.wActive
        table.remove(BG.wSchemes, idx)
        if BG.wActive == idx then
            BG.wActive = nil
        elseif BG.wActive and BG.wActive > idx then
            BG.wActive = BG.wActive - 1
        end
        if BG.wBind then
            for k, v in pairs(BG.wBind) do
                if v == idx then
                    BG.wBind[k] = nil
                elseif v > idx then
                    BG.wBind[k] = v - 1
                end
            end
        end
        BumpWeights(); SaveWeightPrefs()
        if BG.SyncWeightModal then BG.SyncWeightModal() end
        BG.RequestRender()
    end)
    BG.wResetBtn:SetScript("OnClick", function()
        local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
        if not sch then return end
        ns.PlaySound(1)
        local base = SpecWeights(BG.cls, BG.spec)
        for _, wk in ipairs(W_KEYS) do sch.w[wk[1]] = base[wk[1]] or 0 end
        BumpWeights(); SaveWeightPrefs()
        if BG.SyncWeightModal then BG.SyncWeightModal() end
        BG.RequestRender()
    end)

    local scroll = CreateFrame("ScrollFrame", nil, paEdit)
    scroll:EnableMouseWheel(true)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(574, 10)
    scroll:SetScrollChild(child)
    scroll:SetPoint("TOPLEFT", paEdit, "TOPLEFT", 16, -40)
    scroll:SetPoint("BOTTOMRIGHT", paEdit, "BOTTOMRIGHT", -16, 4)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        if DG.WheelScroll then DG.WheelScroll(scroll, child, delta) end
    end)
    BG.wGridScroll = scroll
    if BuildVBar then BG.wGridBar = BuildVBar(scroll, child) end

    BG.wRowsM = {}
    local nk = #W_KEYS
    local half = math.ceil(nk / 2)
    local colW = 287
    local rowH = 22
    for i, wk in ipairs(W_KEYS) do
        local col = (i <= half) and 1 or 2
        local ri = (col == 1) and (i - 1) or (i - half - 1)
        local cxp = (col == 1) and 0 or colW
        local y = -4 - ri * rowH
        local lab = MakeFS(child, 14, C_TEXT, "LEFT")
        lab:SetPoint("TOPLEFT", child, "TOPLEFT", cxp + 2, y)
        lab:SetWidth(160)
        lab:SetWordWrap(false)
        lab:SetText(wk[2])
        local eb = ns.CreateEditBox and ns.CreateEditBox(child, 58) or nil
        if eb then
            eb:SetSize(58, 18)
            eb:SetPoint("TOPRIGHT", child, "TOPLEFT", cxp + 222, y + 1)
        end
        local ro = MakeFS(child, 14, C_DIM, "RIGHT")
        ro:SetPoint("TOPRIGHT", child, "TOPLEFT", cxp + 222, y + 2)
        ro:SetWordWrap(false)
        local row = { key = wk[1], lab = lab, eb = eb, ro = ro }
        local function WTone(txt)
            local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
            if not sch then return end
            local v = tonumber(string.match(txt or "", "^%s*(%d+%.?%d*)%s*$"))
            if v then
                if v < 0 then v = 0 elseif v > 500 then v = 500 end
                sch.w[row.key] = v
                BumpWeights(); SaveWeightPrefs()
                BG.RequestRender()
            end
            if eb then eb:SetText(format("%.2f", sch.w[row.key] or 0)) end
            if BG.PaintWeightRowTone then BG.PaintWeightRowTone(row, sch.w[row.key]) end
        end
        if eb then
            eb:SetScript("OnEnterPressed", function(self) WTone(self:GetText()); self:ClearFocus() end)
            eb:SetScript("OnEditFocusLost", function(self)
                if self.RestoreBorder then self.RestoreBorder() end
                WTone(self:GetText())
            end)
            eb:SetScript("OnEscapePressed", function(self)
                local sch2 = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
                local base = SpecWeights(BG.cls, BG.spec)
                local v = (sch2 and sch2.w[row.key]) or base[row.key] or 0
                self:SetText(format("%.2f", v))
                self:ClearFocus()
            end)
        end
            eb:SetScript("OnTextChanged", function(self)
                local n = tonumber(string.match(self:GetText() or "", "^%s*(%d+%.?%d*)"))
                if BG.PaintWeightRowTone then BG.PaintWeightRowTone(row, n or 0) end
            end)
        BG.wRowsM[i] = row
    end
    child:SetHeight(math.max(half, nk - half) * rowH + 8)

    BG.wHint = MakeFS(pop, 14, C_DIM, "LEFT")
    BG.wHint:SetPoint("BOTTOMLEFT", pop, "BOTTOMLEFT", 120, 18)
    BG.wHint:SetWordWrap(false)
    BG.wHint:SetText(L["默认只读，改数值另存为自定义方案"])
    local defBtn = MkBtn(pop, L["恢复默认"], 96)
    defBtn:SetPoint("BOTTOMLEFT", pop, "BOTTOMLEFT", 16, 14)
    defBtn:SetScript("OnClick", function()
        local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
        if not sch then return end
        ns.PlaySound(1)
        local base = SpecWeights(BG.cls, BG.spec)
        for _, wk in ipairs(W_KEYS) do sch.w[wk[1]] = base[wk[1]] or 0 end
        BumpWeights(); SaveWeightPrefs()
        if BG.SyncWeightModal then BG.SyncWeightModal() end
        BG.RequestRender()
    end)

    BG.wAllocRows = {}
    local specs = SPEC_DIR[BG.cls] or {}
    for idx, sr in ipairs(specs) do
        local rowY = -14 - (idx - 1) * 38
        local lab = MakeFS(paAlloc, 14, C_TEXT, "LEFT")
        lab:SetPoint("TOPLEFT", paAlloc, "TOPLEFT", 24, rowY)
        lab:SetWordWrap(false)
        lab:SetText(L[sr.label] or sr.label)
        local sel = MkBtn(paAlloc, L["默认（自动探测）"], 180)
        sel:SetPoint("TOPLEFT", paAlloc, "TOPLEFT", 180, rowY + 6)
        local key = sr.key
        if ns.ForeverSkin then ns.ForeverSkin.Dropdown(sel) end
        sel:SetScript("OnClick", function(self)
            ns.PlaySound(1)
            local items = { { text = L["默认（自动探测）"], func = function()
                BG.wBind = BG.wBind or {}
                BG.wBind[key] = nil
                SaveWeightPrefs()
                if key == BG.tspec then BumpWeights() end
                BG.RequestRender()
                if BG.SyncWeightModal then BG.SyncWeightModal() end
            end } }
            for i, s in ipairs(BG.wSchemes or {}) do
                items[#items + 1] = { text = s.name or "", func = function()
                    BG.wBind = BG.wBind or {}
                    BG.wBind[key] = i
                    SaveWeightPrefs()
                    if key == BG.tspec then BumpWeights() end
                    BG.RequestRender()
                    if BG.SyncWeightModal then BG.SyncWeightModal() end
                end }
            end
            ns.hui.ShowMenu(items, { owner = self })
        end)
        BG.wAllocRows[#BG.wAllocRows + 1] = { key = key, btn = sel }
    end

    BG.SyncWeightModal = function()
        if not BG.wModal then return end
        local cname = (ClassName and ClassName(BG.cls)) or tostring(BG.cls)
        local slbl = (BG.SpecLabel and BG.SpecLabel(BG.tspec)) or tostring(BG.tspec or "")
        BG.wTitle:SetText(L["评分权重"] .. " · " .. cname .. (slbl ~= "" and (" · " .. slbl) or ""))
        local view = BG.wView or "edit"
        BG.wPaneEdit:SetShown(view == "edit")
        BG.wPaneAlloc:SetShown(view == "alloc")
        SetButtonSelected(BG.wEditBtn, view == "edit")
        SetButtonSelected(BG.wAllocBtn, view == "alloc")
        local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
        BG.wSchBtn:GetFontString():SetText((sch and sch.name) or L["默认（自动探测）"])
        local base = SpecWeights(BG.cls, BG.spec)
        for _, row in ipairs(BG.wRowsM or {}) do
            local v = (sch and sch.w[row.key]) or base[row.key] or 0
            local txt = format("%.2f", v)
            if sch then
                if row.eb then row.eb:SetShown(true) end
                row.ro:SetShown(false)
                if row.eb then row.eb:SetText(txt) end
            else
                if row.eb then row.eb:SetShown(false) end
                row.ro:SetShown(true)
                row.ro:SetText(txt)
            end
            if BG.PaintWeightRowTone then BG.PaintWeightRowTone(row, v) end
        end
        if BG.wHint then BG.wHint:SetShown(not sch) end
        for _, row in ipairs(BG.wAllocRows or {}) do
            local bidx = BG.wBind and BG.wBind[row.key]
            local bs = bidx and BG.wSchemes and BG.wSchemes[bidx] or nil
            if row.btn and row.btn.GetFontString then
                local fs = row.btn:GetFontString()
                if fs then fs:SetText((bs and bs.name) or L["默认（自动探测）"]) end
            end
        end
    end

    local strPop, strEb, strTitle, strHint, strMode
    local function EnsureWeightStr()
        if strPop then return end
        strPop = CreateFrame("Frame", "DungeonsForever_BisWeightStr", host, "BackdropTemplate")
        strPop:SetSize(560, 300)
        strPop:SetFrameStrata("FULLSCREEN_DIALOG")
        strPop:SetFrameLevel(220)
        strPop:SetPoint("CENTER", host, "CENTER", 0, 0)
        strPop:EnableMouse(true)
        strPop:SetMovable(true)
        strPop:Hide()
    if ns.hui and ns.hui.SkinPopup then ns.hui.SkinPopup(strPop, 8, "both", ns.hui.layer.L0) end
    if ns.hui and ns.hui.SkinShadow then ns.hui.SkinShadow(strPop) end
    local tb = CreateFrame("Frame", nil, strPop)
        tb:SetPoint("TOPLEFT", strPop, "TOPLEFT", 0, 0)
        tb:SetPoint("TOPRIGHT", strPop, "TOPRIGHT", 0, 0)
        tb:SetHeight(30)
        tb:EnableMouse(true)
        tb:RegisterForDrag("LeftButton")
        tb:SetScript("OnDragStart", function() strPop:StartMoving() end)
        tb:SetScript("OnDragStop", function() strPop:StopMovingOrSizing() end)
        strTitle = MakeFS(tb, 16, C_WHITE, "LEFT")
        strTitle:SetPoint("LEFT", tb, "LEFT", 12, 0)
        strEb = CreateFrame("EditBox", nil, strPop, "BackdropTemplate")
        strEb:SetMultiLine(true)
        strEb:SetAutoFocus(false)
        strEb:SetFont(ns.FONT, 14, "")
        strEb:SetTextInsets(6, 6, 6, 6)
        strEb:SetMaxLetters(4000)
        if ns.hui and ns.hui.BuildRoundedBG then ns.hui.BuildRoundedBG(strEb, 6, ns.hui.layer.L2, "both", true) end
        strEb:SetPoint("TOPLEFT", strPop, "TOPLEFT", 16, -44)
        strEb:SetPoint("BOTTOMRIGHT", strPop, "BOTTOMRIGHT", -16, 56)
        strEb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        strHint = MakeFS(strPop, 14, C_RED_W, "LEFT")
        strHint:SetPoint("BOTTOMLEFT", strPop, "BOTTOMLEFT", 16, 36)
        strHint:SetWordWrap(false)
        strHint:Hide()
        local ok = MkBtn(strPop, L["确定"], 84)
        ok:SetPoint("BOTTOMRIGHT", strPop, "BOTTOMRIGHT", -12, 12)
        local cancel = MkBtn(strPop, L["取消"], 84)
        cancel:SetPoint("RIGHT", ok, "LEFT", -8, 0)
        cancel:SetScript("OnClick", function() ns.PlaySound(1); strPop:Hide() end)
        ok:SetScript("OnClick", function()
            ns.PlaySound(1)
            if strMode == "import" then
                local w = BG.ParseWeightString(strEb:GetText() or "")
                local cnt = 0
                for _ in pairs(w) do cnt = cnt + 1 end
                if cnt == 0 then
                    strHint:SetText(L["未识别到有效权重"])
                    strHint:Show()
                    return
                end
                BG.wSchemes = BG.wSchemes or {}
                BG.wSchemes[#BG.wSchemes + 1] = { name = L["导入的方案"], icon = (W_ICONS and W_ICONS[1]) or nil, w = w }
                local idx = #BG.wSchemes
                BG.wActive = idx
                BG.wBind = BG.wBind or {}
                if BG.tspec then BG.wBind[BG.tspec] = idx end
                BumpWeights()
                SaveWeightPrefs()
                if BG.SyncWeightModal then BG.SyncWeightModal() end
                BG.RequestRender()
            end
            strPop:Hide()
        end)
        BG._wStrPop = strPop
    end
    BG.OpenWeightStr = function(mode)
        EnsureWeightStr()
        strMode = mode
        strHint:Hide()
        if mode == "export" then
            local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
            if not sch then
                if BG.wHint then
                    BG.wHint:SetText(L["请先新建或选择一个方案"])
                    BG.wHint:Show()
                end
                return
            end
            strTitle:SetText(L["导出权重"])
            strEb:SetText(BG.WeightExportString(sch))
            strEb:SetFocus()
            if strEb.HighlightText then strEb:HighlightText() end
        else
            strTitle:SetText(L["导入权重"])
            strEb:SetText("")
            if ns.FocusEdit then ns.FocusEdit(strEb) else strEb:SetFocus() end
        end
        strPop:Show()
    end

    BG.OpenWeightModal = function()
        if not BG.wModal then return end
        if BG.genPop and BG.genPop:IsShown() and BG.CloseGenPop then BG.CloseGenPop() end
        if not BG.wView then BG.wView = "edit" end
        BG.SyncWeightModal()
        BG.wScrim:Show()
        BG.wModal:Show()
    end
    BG.CloseWeightModal = function()
        if BG.wModal then BG.wModal:Hide() end
        if BG.wScrim then BG.wScrim:Hide() end
        if BG._wStrPop then BG._wStrPop:Hide() end
    end
end

function BG.ApplyBisBackdrop(page)
    if not page or not page.CreateTexture then return end
    if not BG.pageBgUnder then
        local under = page:CreateTexture(nil, "BACKGROUND", nil, -8)
        if under then
            under:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.115, 0.092, 0.075, 1))
            under:SetAllPoints(page)
            BG.pageBgUnder = under
        end
    end
    if not BG.pageBgRock then
        local base = page:CreateTexture(nil, "BACKGROUND", nil, -7)
        if base then
            base:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock")
            base:SetTexCoord(0.05, 0.95, 0.05, 0.95)
            base:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.50, 0.43, 0.35, 0.50))
            base:SetAllPoints(page)
            BG.pageBgRock = base
        end
    end
end

function BG.LayoutBisPanels(page)
    local p = BG.panels
    if not p or not p[5] or not page then return end
    local py = BG.py or 8
    BG.py = py
    local pb = PAGE_INSET
    p[1]:ClearAllPoints()
    p[1]:SetPoint("TOPLEFT", page, "TOPLEFT", PAGE_INSET, -py)
    p[1]:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", 391, pb)
    p[4]:ClearAllPoints()
    p[4]:SetPoint("TOPLEFT", page, "TOPLEFT", 631, -py)
    p[4]:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", 948, pb + ENCH_CARD_H + 8)
    p[5]:ClearAllPoints()
    p[5]:SetPoint("TOPLEFT", page, "BOTTOMLEFT", 631, pb + ENCH_CARD_H)
    p[5]:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", 948, pb)
    if BG.LayoutMid then BG.LayoutMid(); BG.__layoutMidPy = py end
end

function BG.PrepareEarlyFrame(page)
    if not page then return end
    BG.page = page
    BG.py = 8
    pcall(BG.ApplyBisBackdrop, page)
    if not (BG.panels and BG.panels[5]) then
        BuildPanels(page)
    end
    pcall(BG.LayoutBisPanels, page)
end

function BG.Build(page)
    if BG.built or BG.building then return end
    BG.building = true
    BG.__buildTag = 2
    if _G.DF_BisProgress then _G.DF_BisProgress.Show(0.06, L["准备中"], "bis") end
    BG.__buildPct = 0.06
    BG.__firstLoadProg = { t0 = (type(GetTime) == "function") and GetTime() or 0, hiPct = 0.05 }
    ns.OpenPerf.Begin("BIS")

    pcall(BG.PrepareEarlyFrame, page)
    EnsureBIS()
    do
        local gm = ns.GearModule
        if gm and type(gm.EnsureGDCache) == "function" then pcall(gm.EnsureGDCache) end
    end
    if not BG.vol then BG.vol = DefaultVol() end
    MigratePlans()
    MigrateTSpec()
    LoadFilterPrefs()
    LoadWeightPrefs()
    if not BG.__clsPicked then
        local slug = PlayerClassSlug()
        if slug and slug ~= BG.cls then
            BG.cls = slug
            BG.cur = {}
            BG.ench = {}
            BG.usingPlan = nil
            BG.autoPlan = nil
            BG.sel = nil
            BG.pkey = nil
            BG.tspec = nil
            BG.spec = "pve"
        end
        if BG.wRole and not RoleOfKey(BG.cls, BG.wRole) then
            BG.wRole = nil
            SaveWeightPrefs()
            BumpWeights()
        end
    end

    local py = 8
    BG.py = py
    BG.page = page
    if not (BG.panels and BG.panels[5]) then BuildPanels(page) end
    local dollTop = BuildSpecRow(BG.panels[1], 40)
    BuildDoll(BG.panels[1], dollTop)
    BuildMid(BG.panels[2], BG.panels[3])
    BuildBrowser(BG.panels[4])

    BG.OpenGenPop = function()
        local prev = BG.OpenGenPop
        BG.BuildGenPop()
        if BG.OpenGenPop and BG.OpenGenPop ~= prev then BG.OpenGenPop() end
    end
    BG.OpenWeightModal = function()
        local prev = BG.OpenWeightModal
        BG.BuildWeightModal()
        if BG.OpenWeightModal and BG.OpenWeightModal ~= prev then BG.OpenWeightModal() end
    end
    BG.OpenBwFilter = function()
        local prev = BG.OpenBwFilter
        BG.BuildBwFilter()
        if BG.OpenBwFilter and BG.OpenBwFilter ~= prev then BG.OpenBwFilter() end
    end
    ns.GetBisSettingsPop = function() return nil end

    if not _G.DF_NENCH then BuildEnchCard(BG.panels[5]) end
    if BG.AlignWhiteTitles then BG.AlignWhiteTitles() end

    BG.LayoutBisPanels(page)
    BG.__layoutMidPy = py
    if BG.statRows then PaintStats() end

    BG.built = true
    BG.building = false
    BG.needNames = true
    BG.__wantDefault = true
    if BG.UpdateProgress then BG.UpdateProgress(true) end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if BG.built and BG.__wantDefault then
                BG.__wantDefault = nil
                if not BG.usingPlan then BG.UseDefaultPlan() else BG.RequestRender() end
            end
        end)
    end
    ns.EvtPool = ns.EvtPool or {}
    if not ns.EvtPool.bisTal then
        local ev = CreateFrame("Frame")
        ns.EvtPool.bisTal = ev
        ev:RegisterEvent("CHARACTER_POINTS_CHANGED")
        ev:RegisterEvent("PLAYER_LEVEL_UP")
        ev:SetScript("OnEvent", function(_, e)
            if e == "PLAYER_LEVEL_UP" then
                if BG.built then
                    if BG.usingPlan == nil and BG.autoPlan then
                        BG.UseAutoPlan(BG.autoPlan)
                    else
                        BG.RequestRender()
                    end
                end
                return
            end
            if BG.built and not BG.wActive and not BG.wRole then
                BumpWeights()
                BG.RequestRender()
            end
        end)
    end
    if _G.DF_SGC ~= false and type(collectgarbage) == "function" then pcall(collectgarbage, "restart") end
    BG.__gcFirst = true
    BG.FirstPaintChain()
    ns.OpenPerf.Mark("首绘")
    BG.ScheduleSweep()
    if _G.DF_SGC ~= false and type(C_Timer) == "table" and C_Timer.After then
        C_Timer.After(3, function() if BG.GCDrain then BG.GCDrain() end end)
    end

    local wco = coroutine.create(function()
        pcall(EnsureEnchDB)
        if coroutine.running() then coroutine.yield() end
    do
        pcall(function() if BG.EnsureArmorSel then BG.EnsureArmorSel() end end)
        local sp0 = SpecRec and SpecRec()
        if sp0 then
            local cap0 = BG.usingPlan and BG.usingPlan.vol or nil
            local dkSet = {}
            local function warm(dk0)
                ns.__yslice()
                if dk0 == nil or dkSet[dk0] then return end
                dkSet[dk0] = true
                local ok0, e0 = pcall(CurEnch, sp0, dk0, cap0)
                if ok0 and e0 ~= nil then pcall(EnchText, sp0, e0) end
            end
            for _, key0 in ipairs(ALL_SLOT_KEYS) do
                local dk0 = key0
                if key0 == "two-hand" or key0 == "main-hand" then dk0 = BG.MainDisp(sp0) end
                warm(dk0)
            end
            warm(BG.MainDisp(sp0))
            warm(OffKey(sp0))
            warm("ranged")
            for _, key0 in ipairs(SLOTS_LEFT) do warm(key0) end
            for _, key0 in ipairs(SLOTS_RIGHT) do warm(key0) end
        end
    end
    end)
    BG.__buildCo = wco
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysLimit[wco] = 0.08
    BG.PumpArm()
end

function BG.GCDrain()
    if type(collectgarbage) ~= "function" then BG.__noScan = false; return end
    local n = 0
    local function step()
        n = n + 1
        if not BG.built then BG.__noScan = false; pcall(collectgarbage, "restart"); return end
        pcall(collectgarbage, "step", 8)
        if n < 8 then
            if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(0.05, step) else BG.__noScan = false; pcall(collectgarbage, "restart") end
        else
            BG.__noScan = false
            pcall(collectgarbage, "restart")
            if BG.built and BG.RequestRender then BG.RequestRender() end
        end
    end
    if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(0.1, step) else BG.__noScan = false; pcall(collectgarbage, "restart") end
end

function BG.FirstPaintChain()
    if not BG.built then return end
    BG.__noScan = true
    if type(C_Timer) == "table" and C_Timer.After then C_Timer.After(0.6, function() BG.__noScan = false; if BG.built and BG.RequestRender then BG.RequestRender(1) end end) end
    if _G.DF_SGC ~= false and type(collectgarbage) == "function" then pcall(collectgarbage, "stop") end
    BG.__phase = nil
    if type(CreateFrame) ~= "function" or type(coroutine) ~= "table" then
        BG.Render()
        if BG.UpdateProgress then BG.UpdateProgress(true) end
        if _G.DF_SGC ~= false and type(collectgarbage) == "function" then BG.GCDrain() end
        return
    end
    if _G.DF_BisProgress and not BG.__firstLoadProg then _G.DF_BisProgress.Show(0.90, L["绘制中"], "bis") end
    BG.FirstPaintChain2()
end

function BG.FirstPaintChain2()
    BG.__buildPaint = true
    BG.__phase = nil
    if BG.__renderCo and coroutine.status(BG.__renderCo) ~= "dead" then
        BG.__pend = true
        BG.__pendFull = true
        BG.PumpArm()
        return
    end
    BG.__renderGen = (BG.__renderGen or 0) + 1
    local co = coroutine.create(BG.Render)
    BG.__renderCo = co
    ns.__ysLimit = ns.__ysLimit or {}
    ns.__ysLimit[co] = 0.10
    if type(debugprofilestop) == "function" then BG.__renderStartMs = debugprofilestop() end
    BG.__renderOnDone = function()
        BG.__firstRenderDone = true
        BG.__buildPaint = nil
        if BG.UpdateProgress then BG.UpdateProgress(true) end
        if _G.DF_SGC ~= false and type(collectgarbage) == "function" then BG.GCDrain() end
    end
    BG.PumpArm()
end

local slotById, slotByIdKey
local function CatalogSlotOf(id)
    local cat = EnsureCatalog()
    if type(cat) ~= "table" then return nil end
    local key = tostring(BG.cls or "") .. ":" .. tostring(#cat)
    if slotByIdKey ~= key or not slotById then
        local map = {}
        for i = 1, #cat do
            local r = cat[i]
            local rid = type(r) == "table" and (r.id or r[1]) or nil
            if type(rid) == "number" then map[rid] = r.s or r[3] end
        end
        slotById, slotByIdKey = map, key
    end
    return slotById[id]
end

local INV_SLOT_NAME = {
    back = "BackSlot", chest = "ChestSlot", feet = "FeetSlot",
    finger = "Finger0Slot", finger2 = "Finger1Slot",
    hands = "HandsSlot", head = "HeadSlot", held = "SecondaryHandSlot",
    legs = "LegsSlot", ["main-hand"] = "MainHandSlot", neck = "NeckSlot",
    ["off-hand"] = "SecondaryHandSlot", ranged = "RangedSlot", relic = "RangedSlot",
    shield = "SecondaryHandSlot", shoulder = "ShoulderSlot",
    trinket = "Trinket0Slot", trinket2 = "Trinket1Slot",
    ["two-hand"] = "MainHandSlot", waist = "WaistSlot", wrist = "WristSlot",
}
local PAIR_SLOT = { finger = "finger2", finger2 = "finger", trinket = "trinket2", trinket2 = "trinket" }

local function InvIdOf(name)
    if type(name) ~= "string" or type(GetInventorySlotInfo) ~= "function" then return nil end
    local ok, idx = pcall(GetInventorySlotInfo, name)
    if not ok or type(idx) ~= "number" then return nil end
    local ok2, eid = pcall(GetInventoryItemID, "player", idx)
    local link
    local fn = GetInventoryItemLink or (C_Item and C_Item.GetInventoryItemLink)
    if type(fn) == "function" then
        local ok3, l = pcall(fn, "player", idx)
        if ok3 and type(l) == "string" and l ~= "" then link = l end
    end
    if type(link) == "string" then
        local lid = tonumber(link:match("item:(%d+)"))
        if lid and lid > 0 then return lid, link end
    end
    if ok2 and type(eid) == "number" and eid > 0 then return eid, link end
    return nil, link
end

local function EquippedInSlot(slot, exceptId)
    if type(slot) ~= "string" then return nil end
    local eid = InvIdOf(INV_SLOT_NAME[slot])
    if eid and eid ~= exceptId then return eid end
    local pair = PAIR_SLOT[slot]
    if pair then
        local pid = InvIdOf(INV_SLOT_NAME[pair])
        if pid and pid ~= exceptId then return pid end
    end
    return nil
end
BG.EquippedInSlot = EquippedInSlot

local function BaseCfgs(slot, id)
    local cfgs = {}
    if type(slot) ~= "string" then return cfgs end
    if PAIR_SLOT[slot] then
        local b1, l1 = InvIdOf(INV_SLOT_NAME[slot])
        local b2, l2 = InvIdOf(INV_SLOT_NAME[PAIR_SLOT[slot]])
        if b1 == id or b2 == id then return cfgs end
        if b1 then cfgs[#cfgs + 1] = { items = { { id = b1, link = l1 } } } end
        if b2 then cfgs[#cfgs + 1] = { items = { { id = b2, link = l2 } } } end
        if #cfgs == 0 then cfgs[1] = { items = {} } end
        return cfgs
    end
    local eid, el = InvIdOf(INV_SLOT_NAME[slot])
    if slot == "two-hand" then
        if eid == id then return cfgs end
        local cfg = { items = {} }
        if eid then cfg.items[#cfg.items + 1] = { id = eid, link = el } end
        local oid, ol = InvIdOf(INV_SLOT_NAME["off-hand"])
        if oid and oid ~= id then cfg.items[#cfg.items + 1] = { id = oid, link = ol, off = true } end
        cfgs[1] = cfg
        return cfgs
    end
    if eid == id then return cfgs end
    if eid then cfgs[1] = { items = { { id = eid, link = el, off = (slot == "off-hand") } } }
    else cfgs[1] = { items = {} } end
    return cfgs
end

local INVTYPE_SLOT = {
    INVTYPE_BACK = "back", INVTYPE_CLOAK = "back", INVTYPE_CHEST = "chest", INVTYPE_ROBE = "chest",
    INVTYPE_FEET = "feet", INVTYPE_FINGER = "finger", INVTYPE_HAND = "hands",
    INVTYPE_HEAD = "head", INVTYPE_LEGS = "legs", INVTYPE_NECK = "neck",
    INVTYPE_RANGED = "ranged", INVTYPE_RANGEDRIGHT = "ranged",
    INVTYPE_SHOULDER = "shoulder", INVTYPE_TRINKET = "trinket",
    INVTYPE_2HWEAPON = "two-hand", INVTYPE_WAIST = "waist", INVTYPE_WRIST = "wrist",
    INVTYPE_WEAPON = "main-hand", INVTYPE_WEAPONMAINHAND = "main-hand",
    INVTYPE_WEAPONOFFHAND = "off-hand", INVTYPE_SHIELD = "shield",
    INVTYPE_HOLDABLE = "held", INVTYPE_RELIC = "relic",
}

local CAT_SLOT_NORM = {
    ["main hand"] = "main-hand", ["off hand"] = "off-hand",
    ["held in off-hand"] = "held", ["one-hand"] = "main-hand",
    ["thrown"] = "ranged",
}

local function SlotOfAny(id)
    local s = CatalogSlotOf(id)
    if type(s) == "string" then
        s = string.lower(s)
        return CAT_SLOT_NORM[s] or s
    end
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) ~= "function" then return nil end
    local ok, _, _, _, eq = pcall(fn, id)
    if ok and type(eq) == "string" then return INVTYPE_SLOT[eq] end
    return nil
end

local function ScoreFloor()
    local lv = 1
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" and v > 0 then lv = v end
    end
    if lv > 60 then lv = 60 end
    return 0.05 + 0.0125 * lv
end

local function ScorePct(delta, bs)
    if type(bs) ~= "number" or bs <= 0 then return nil end
    local f = ScoreFloor()
    if bs < f then bs = f end
    local p = delta / bs * 100
    return p < 0 and math.ceil(p - 0.5) or math.floor(p + 0.5)
end

local function ScoreVsBis(id, link)
    if type(id) ~= "number" then return nil end
    local slot = SlotOfAny(id)
    if type(slot) ~= "string" then return nil end
    if slot == "two-hand" and BG.spec == "tank" and BG.cls ~= "druid" then return nil end
    local cfgs = BaseCfgs(slot, id)
    if #cfgs == 0 then return nil end
    local cfg = cfgs[1]
    local w = EffWeights()
    local bsts = {}
    for j = 1, #cfg.items do
        local it = cfg.items[j]
        local bst = it.link and BG.StatsFromLink(it.link) or nil
        if not bst then bst = ItemStatsOf(it.id) end
        bsts[j] = bst
    end
    local ctx = BG.CapCtx(BG.cls, BG.tspec, slot, cfg.items[1] and cfg.items[1].id, bsts[1], cfg.items[2] and cfg.items[2].id, bsts[2])
    local my = ItemScore(id, w, type(link) == "string" and link or nil, ctx)
    if not my or my <= 0 then
        local DG2 = ns.DungeonModule
        if DG2 and DG2.RequestItem then pcall(DG2.RequestItem, id) end
        return nil
    end
    local b0 = 0
    for j = 1, #cfg.items do
        local it = cfg.items[j]
        local bst = bsts[j]
        local c = ctx
        if #cfg.items > 1 then c = BG.CapCtx(BG.cls, BG.tspec, it.off and "off-hand" or "main-hand", it.id, bst) end
        if bst then
            local v = BG.ScoreOfStats(bst, it.id, w, c)
            if type(v) == "number" then b0 = b0 + v end
        else
            local v = ItemScore(it.id, w, nil, c)
            if type(v) == "number" then
                b0 = b0 + v
            elseif not (statSeen[it.id] or dpsCache[it.id]) then
                local DG2 = ns.DungeonModule
                if DG2 and DG2.RequestItem then pcall(DG2.RequestItem, it.id) end
                return nil
            end
        end
    end
    local delta = my - b0 + BG.SetDelta(BG.cls, BG.tspec, w, cfg.items[1] and cfg.items[1].id, id, cfg.items[2] and cfg.items[2].id)
    return delta, ScorePct(delta, b0)
end

BG.ScoreVsBis = ScoreVsBis
BG.SlotOfAny = SlotOfAny

function BG.ScoreVsBisAll(id, link, forCls)
    if type(id) ~= "number" then return nil end
    local slot = SlotOfAny(id)
    if type(slot) ~= "string" then return nil end
    local cls = forCls or (BG.PlayerClassSlug and BG.PlayerClassSlug()) or PlayerClassSlug() or BG.cls
    local plv = 60
    if type(UnitLevel) == "function" then
        local ok, v = pcall(UnitLevel, "player")
        if ok and type(v) == "number" and v > 0 then plv = v end
    end
    local function bisUsable(x)
        if type(x) ~= "number" then return false end
        if BG.IsT05(x) and plv < 60 then return false end
        if not BG.VendorFacOK(x) then return false end
        return true
    end
    if not bisUsable(id) then return nil end
    local cfgs = BaseCfgs(slot, id)
    local keep = {}
    for i = 1, #cfgs do
        local cfg = cfgs[i]
        local all = true
        for j = 1, #cfg.items do
            if not bisUsable(cfg.items[j].id) then all = false break end
        end
        if all then keep[#keep + 1] = cfg end
    end
    cfgs = keep
    if #cfgs == 0 then return nil end
    local st
    if type(link) == "string" then st = BG.StatsFromLink(link) end
    if not st then st = ItemStatsOf(id) end
    if BG.StatlessArmor(st) then return nil end
    local csts, names = {}, {}
    local anyBaseSt = false
    for i = 1, #cfgs do
        local cfg = cfgs[i]
        local sts = {}
        for j = 1, #cfg.items do
            local it = cfg.items[j]
            local bst = it.link and BG.StatsFromLink(it.link) or nil
            if not bst then bst = ItemStatsOf(it.id) end
            sts[j] = bst
            if type(bst) == "table" then anyBaseSt = true end
        end
        csts[i] = sts
        names[i] = "#" .. i
    end
    if type(st) ~= "table" and not anyBaseSt then
        local E = BG.SD and BG.SD.effects
        local has = E and E[id] ~= nil
        if not has then
            for i = 1, #cfgs do
                for j = 1, #cfgs[i].items do
                    if E and E[cfgs[i].items[j].id] ~= nil then has = true break end
                end
                if has then break end
            end
        end
        if not has then return nil end
    end
    local sch = BG.wActive and BG.wSchemes and BG.wSchemes[BG.wActive] or nil
    local rows = {}
    local twoHand = slot == "two-hand"
    for _, sr in ipairs(SPEC_DIR[cls] or {}) do
        local skip = twoHand and sr.role == "tank" and cls ~= "druid"
        if not skip then
            local sid = (sr.role == "tank") and "tank" or "pve"
            local w = SpecWeights(cls, sid, sr.role, sr.key)
            if cls == BG.cls and sch and type(sch.w) == "table" then for k, v in pairs(sch.w) do w[k] = v end end
            local pcts, deltas, lows = nil, nil, nil
            local my = nil
            for i = 1, #cfgs do
                local cfg = cfgs[i]
                local sts = csts[i]
                local c = BG.CapCtx(cls, sr.key, slot, cfg.items[1] and cfg.items[1].id, sts[1], cfg.items[2] and cfg.items[2].id, sts[2])
                local mi = BG.ScoreOfStats(st, id, w, c)
                if type(mi) == "number" then
                    my = my or mi
                    local bs = 0
                    for j = 1, #cfg.items do
                        local it = cfg.items[j]
                        local bst = sts[j]
                        local cj = c
                        if #cfg.items > 1 then cj = BG.CapCtx(cls, sr.key, it.off and "off-hand" or "main-hand", it.id, bst) end
                        local v = BG.ScoreOfStats(bst, it.id, w, cj)
                        if type(v) == "number" then bs = bs + v end
                    end
                    local sd = BG.SetDelta(cls, sr.key, w, cfg.items[1] and cfg.items[1].id, id, cfg.items[2] and cfg.items[2].id)
                    pcts = pcts or {}
                    deltas = deltas or {}
                    lows = lows or {}
                    deltas[i] = mi - bs + sd
                    pcts[i] = ScorePct(mi - bs + sd, bs)
                    lows[i] = bs < ScoreFloor()
                end
            end
            if type(my) == "number" and my > 0 and pcts then
                local bi = 1
                if #cfgs > 1 then
                    local l1, l2 = lows[1], lows[2]
                    if l1 ~= l2 then
                        bi = l1 and 2 or 1
                    elseif l1 then
                        if type(deltas[2]) == "number" and type(deltas[1]) == "number" and deltas[2] > deltas[1] then bi = 2 end
                    elseif type(pcts[2]) == "number" and type(pcts[1]) == "number" and pcts[2] > pcts[1] then
                        bi = 2
                    end
                end
                rows[#rows + 1] = { key = sr.key, label = L[sr.label] or sr.label, role = sr.role,
                                    pct = pcts[bi], delta = deltas[bi],
                                    p1 = pcts[1], d1 = deltas[1], b1 = names[1],
                                    p2 = pcts[2], d2 = deltas[2], b2 = names[2],
                                    low = lows[bi] == true, low1 = lows[1] == true, low2 = lows[2] == true }
            end
        end
    end
    if #rows == 0 then return nil end
    local rank = { phys = 1, spell = 1, tank = 2, heal = 3 }
    table.sort(rows, function(a, b)
        local ra, rb = rank[a.role] or 9, rank[b.role] or 9
        if ra ~= rb then return ra < rb end
        return (a.key or "") < (b.key or "")
    end)
    return rows
end

BG.TreeSpecMap = {
    warrior = { "arms", "fury", "prot" },
    paladin = { "holy", "prot", "ret" },
    hunter = { "bm", "mm", "surv" },
    rogue = { "assa", "combat", "sub" },
    priest = { "disc", "holy", "shadow" },
    shaman = { "ele", "enh", "resto" },
    mage = { "arcane", "fire", "frost" },
    warlock = { "affli", "demo", "destro" },
    druid = { "balance", "cat", "resto" },
}

function BG.InvalidateSpec()
    BG.__specCfg = nil
    BG.__specCls = nil
    BG.__specKey = nil
end

function BG.DetectSpec()
    local playerCls = (BG.PlayerClassSlug and BG.PlayerClassSlug()) or PlayerClassSlug()
    if not playerCls then return nil end
    local CT = _G.C_ClassTalents
    local T = _G.C_Traits
    if type(CT) ~= "table" or type(T) ~= "table" then return nil end
    local okCfg, configID = pcall(CT.GetActiveConfigID)
    if not okCfg or configID == nil then return nil end
    if BG.__specCfg == configID and BG.__specCls == playerCls and BG.__specKey then return BG.__specKey end
    local okCI, ci = pcall(T.GetConfigInfo, configID)
    if not okCI or type(ci) ~= "table" or type(ci.treeIDs) ~= "table" then return nil end
    local treeID = ci.treeIDs[1]
    if not treeID then return nil end
    local okN, nodes = pcall(T.GetTreeNodes, treeID)
    if not okN or type(nodes) ~= "table" or #nodes < 3 then return nil end
    local pts, xs = {}, {}
    for i = 1, #nodes do
        local okI, n = pcall(T.GetNodeInfo, configID, nodes[i])
        if okI and type(n) == "table" then
            local x = tonumber(n.posX)
            if x then
                pts[#pts + 1] = { x = x, rp = tonumber(n.ranksPurchased) or 0 }
                xs[#xs + 1] = x
            end
        end
    end
    if #pts < 3 then return nil end
    table.sort(xs)
    local dedup = {}
    for i = 1, #xs do
        if dedup[#dedup] ~= xs[i] then dedup[#dedup + 1] = xs[i] end
    end
    if #dedup < 3 then return nil end
    local g1, g2, b1, b2 = -1, -1, nil, nil
    for i = 1, #dedup - 1 do
        local d = dedup[i + 1] - dedup[i]
        if d > g1 then
            g2, b2 = g1, b1
            g1, b1 = d, (dedup[i] + dedup[i + 1]) / 2
        elseif d > g2 then
            g2, b2 = d, (dedup[i] + dedup[i + 1]) / 2
        end
    end
    if not (b1 and b2) then return nil end
    if b2 < b1 then b1, b2 = b2, b1 end
    local sums = { 0, 0, 0 }
    for i = 1, #pts do
        local p = pts[i]
        local k = (p.x < b1 and 1) or (p.x < b2 and 2) or 3
        sums[k] = sums[k] + p.rp
    end
    local best, bi = 0, nil
    for k = 1, 3 do
        if sums[k] > best then best, bi = sums[k], k end
    end
    if not bi then return nil end
    local key = (BG.TreeSpecMap[playerCls] or {})[bi]
    for _, sr in ipairs(SPEC_DIR[playerCls] or {}) do
        if sr.key == key then
            BG.__specCfg = configID
            BG.__specCls = playerCls
            BG.__specKey = key
            return key
        end
    end
    return nil
end

function BG.SpecLabel(key, cls)
    for _, sr in ipairs(SPEC_DIR[cls or BG.cls] or {}) do
        if sr.key == key then return L[sr.label] or sr.label end
    end
    return nil
end

function BG.ArrowScopeText()
    local s = ns.BagArrow and ns.BagArrow.Scope() or "spec"
    if s == "all" then return L["任一专精"] end
    if s == "manual" then return L["跟随 BiS 选择"] end
    local lbl = BG.SpecLabel(BG.DetectSpec(), (BG.PlayerClassSlug and BG.PlayerClassSlug()) or PlayerClassSlug())
    return L["当前天赋"] .. "：" .. (lbl or L["未识别"])
end
function BG.PreRaidPlan()
    local key = tostring(BG.cls) .. "|" .. tostring(BG.tspec)
    if BG.__preKey == key then return BG.__preVal end
    BG.__preKey = key
    BG.__preVal = nil
    if type(BG.tspec) ~= "string" then return nil end
    local raw
    local R = ns.BisRank
    local rk = R and R[BG.cls] and R[BG.cls][BG.tspec]
    if type(rk) == "table" then
        raw = {}
        local __prc = 0
        for slot, rows in pairs(rk) do
            if type(rows) == "table" then
                for ri = 1, #rows do
                    __prc = __prc + 1
                    ns.__yslice()
                    local id = rows[ri] and rows[ri][1]
                    if id ~= nil and (not BG.PoolOK or BG.PoolOK(id)) then
                        raw[slot] = id
                        break
                    end
                end
            end
        end
    end
    if type(raw) ~= "table" then
        local src = ns.BisPreset
        if type(src) == "table" then
            for i = 1, #src do
                local cl = src[i]
                if type(cl) == "table" and cl.slug == BG.cls then
                    local list = cl.specs
                    if type(list) == "table" then
                        for j = 1, #list do
                            local sp = list[j]
                            if type(sp) == "table" and sp.key == BG.tspec then
                                local pr = sp.presets and sp.presets[1]
                                if type(pr) == "table" then raw = pr.items end
                                break
                            end
                        end
                    end
                    break
                end
            end
        end
    end
    if type(raw) ~= "table" then return nil end
    local items, n, slotOk = {}, 0, true
    local secondOf = {}
    for k, v in pairs(raw) do
        ns.__yslice()
        local id = (type(v) == "table") and v[1] or v
        if type(id) == "number" and not BG.EraBlocked(id)
            and not (BG.IsT05(id) and (PlayerLevel() or 60) < 60) and BG.PoolOK(id) then
            local dk
            if k == "main" then
                local s = SlotOfAny(id)
                if s == nil then slotOk = false end
                dk = (s == "two-hand") and "two-hand" or "main-hand"
            elseif k == "off" then
                local s = SlotOfAny(id)
                if s == nil then slotOk = false end
                dk = ((s == "shield" or s == "held") and s) or "off-hand"
            else
                dk = k
            end
            if type(dk) == "string" and not items[dk] then
                items[dk] = id
                n = n + 1
                if dk == "finger" then secondOf.finger = id end
                if dk == "trinket" then secondOf.trinket = id end
            end
            if k == "off" and type(dk) == "string" then
                for _, alt in ipairs({ "off-hand", "held", "shield" }) do
                    if not items[alt] then items[alt] = id end
                end
            end
        end
    end
    local firstRing = secondOf.finger
    if firstRing and not items["finger2"] then
        local rows = rk and rk.finger
        if type(rows) == "table" then
            for ri = 1, #rows do
                local id = rows[ri] and rows[ri][1]
                if type(id) == "number" and id ~= firstRing and not BG.EraBlocked(id)
                    and not (BG.IsT05(id) and (PlayerLevel() or 60) < 60) and BG.PoolOK(id) then
                    items["finger2"] = id
                    n = n + 1
                    break
                end
            end
        end
    end
    local firstTrinket = secondOf.trinket
    if firstTrinket and not items["trinket2"] then
        local rows = rk and rk.trinket
        if type(rows) == "table" then
            for ri = 1, #rows do
                local id = rows[ri] and rows[ri][1]
                if type(id) == "number" and id ~= firstTrinket and not BG.EraBlocked(id)
                    and not (BG.IsT05(id) and (PlayerLevel() or 60) < 60) and BG.PoolOK(id) then
                    items["trinket2"] = id
                    n = n + 1
                    break
                end
            end
        end
    end
    if n < 1 then return nil end
    local p = { name = L["团前"], vol = 60, tspec = BG.tspec, items = items,
                fixed = "preraid" }
    if slotOk then BG.__preVal = p else BG.__preKey = nil end
    return p
end

function BG.UsePreRaid()
    local p = BG.PreRaidPlan()
    if type(p) ~= "table" then return false end
    BG.UsePlan(p)
    local c = {}
    for k, v in pairs(p.items) do c[k] = v end
    BG.cur = c
    BG.ench = {}
    BG.RequestRender()
    return true
end

local function GuideSpecKeys()
    local out = {}
    local bgskey = tostring(BG.skey or BG.tspec or "")
    local bgtspec = tostring(BG.tspec or "")
    if bgskey ~= "" then out[#out + 1] = bgskey end
    if bgtspec ~= "" and bgtspec ~= bgskey then out[#out + 1] = bgtspec end
    local SPEC_ALIAS = { protection = "prot", retribution = "ret", beastmastery = "bm",
                         marksmanship = "mm", survival = "surv", assassination = "assa",
                         combat = "combat", subtlety = "sub", discipline = "disc",
                         holy = "holy", shadow = "shadow", elemental = "ele",
                         enhancement = "enh", restoration = "resto", balance = "balance",
                         feral = "cat", guardian = "bear", arcane = "arcane",
                         fire = "fire", frost = "frost", affliction = "affli",
                         demonology = "demo", destruction = "destro", arms = "arms",
                         fury = "fury" }
    local k2 = SPEC_ALIAS[bgskey] or SPEC_ALIAS[bgtspec]
    if k2 and k2 ~= bgskey then out[#out + 1] = k2 end
    return out
end

function BG.GuidePlans()
    local BP = ns.BisPreset
    if type(BP) ~= "table" then return nil end
    local slug = tostring(BG.cls or "")
    if slug == "" then return nil end
    local keys = GuideSpecKeys()
    if #keys == 0 then return nil end
    for i = 1, #BP do
        local c = BP[i]
        if type(c) == "table" and c.slug == slug and type(c.specs) == "table" then
            for j = 1, #c.specs do
                local sp = c.specs[j]
                if type(sp) == "table" and type(sp.presets) == "table" then
                    local match = false
                    for _, k in ipairs(keys) do
                        if sp.key == k then match = true break end
                    end
                    if match then
                        local out = {}
                        for pi = 1, #sp.presets do
                            local pr = sp.presets[pi]
                            local tab = type(pr) == "table" and (pr.tab or pr.label) or nil
                            local items = type(pr) == "table" and pr.items or nil
                            if type(items) == "table" and type(tab) == "string" and tab ~= "" then
                                local flat, missing, n = {}, {}, 0
                                for k, v in pairs(items) do
                                    local iid = type(v) == "table" and tonumber(v[1]) or nil
                                    if iid then
                                        flat[k] = iid
                                        n = n + 1
                                    end
                                end
                                if n > 0 then
                                    missing = type(pr.missingSlots) == "table" and pr.missingSlots or {}
                                    if type(missing) == "table" then
                                        local m = {}
                                        for k, v in pairs(missing) do m[k] = v end
                                        missing = m
                                    end
                                    local en = {}
                                    if type(pr.enchs) == "table" then
                                        for k, v in pairs(pr.enchs) do
                                            local tok = type(v) == "table" and (tonumber(v.spell) or tonumber(v.item)) or tonumber(v)
                                            if tok then en[k] = tok end
                                        end
                                    end
                                    out[#out + 1] = { id = pr.id or ("g" .. pi), tab = tab,
                                                      items = flat, missing = missing, enchs = en }
                                end
                            end
                        end
                        if #out > 0 then return out end
                    end
                end
            end
        end
    end
    return nil
end

function BG.UseGuidePlan(pe)
    if type(pe) ~= "table" or type(pe.gitems) ~= "table" then return false end
    local sp = SpecRec()
    local items = {}
    for k, v in pairs(pe.gitems) do
        local iid = type(v) == "table" and v[1] or v
        if iid then
            local dk = k
            if k == "main" then
                dk = (not BG.OneOnly() and BG.IsTwoHandItem(iid)) and "two-hand" or "main-hand"
            elseif k == "off" or k == "off-hand" or k == "held" or k == "shield" then
                dk = OffKey(sp)
            end
            items[dk] = iid
        end
    end
    if next(items) == nil then return false end
    local enchs = {}
    if type(pe.genchs) == "table" then
        for k, v in pairs(pe.genchs) do enchs[k] = v end
    end
    local p = { name = tostring(pe.gtab or L["团前"]), vol = 60,
                items = items, missing = pe.gmissing, enchs = enchs,
                guide = tostring(pe.guide or "guide") }
    local seqB = BG.__renderSeq or 0
    BG.UsePlan(p)
    for k, v in pairs(items) do BG.cur[k] = v end
    BG.ench = {}
    BG.__curEnchCache = {}
    BG._sweepFails = 0
    BG._sweepMiss = nil
    BG.needNames = true
    BG.needScores = true
    if (BG.__renderSeq or 0) == seqB then BG.RequestRender() end
    return true
end

function BG.OpenPreraidGuide()
    if not (ns.TierModule and ns.ClassDB) then return end
    local cg = ns.EnsureClassGuide and ns.EnsureClassGuide()
    if type(cg) ~= "table" or type(cg.specs) ~= "table" then return end
    local clsUp = string.upper(tostring(BG.cls))
    local rec = cg.specs[clsUp]
    if type(rec) ~= "table" then return end
    local tierDB
    local ok, t = pcall(ns.ClassDB)
    if ok and type(t) == "table" then tierDB = t.tier end
    if type(tierDB) ~= "table" then return end
    tierDB.nav = "spec"
    tierDB.cls = clsUp
    tierDB.mode = "bis"
    local sp = BG.tspec
    if sp == "cat" then sp = "feral" end
    if type(sp) == "string" and rec[sp] then tierDB.spec = sp end
    ns.OpenPage("Tier")
    if ns.TierModule.RequestRender then ns.TierModule.RequestRender() end
    ns.PlaySound(1)
end

function BG.OpenGuidePlan(pe)
    BG.OpenPreraidGuide()
    local CB = ns.ClassBisUI
    if type(CB) ~= "table" or not CB.PresetList then
        CB = ns.ClassCombatUI
    end
    if type(CB) ~= "table" or not CB.PresetList then return end
    local tab = type(pe) == "table" and pe.gtab or nil
    if type(tab) ~= "string" or tab == "" then return end
    local sp = BG.tspec
    local list = CB.PresetList and CB.PresetList(tostring(BG.cls or ""), tostring(sp or ""))
    if type(list) ~= "table" then return end
    if CB.SortedPresets then list = CB.SortedPresets(list) end
    for i = 1, #list do
        local pr = list[i]
        local t2 = type(pr) == "table" and (pr.tab or pr.label) or nil
        if t2 == tab then
            CB.presetIdx = i
            if CB.Paint then pcall(CB.Paint) end
            break
        end
    end
end

if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
    C_Timer.After(2, function()
        if type(BG) == "table" and type(BG.InstBuild) == "function" then pcall(BG.InstBuild) end
        if type(BG) == "table" and type(BG.InstDefs) == "function" then pcall(BG.InstDefs) end
    end)
end
