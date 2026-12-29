local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local format = string.format
local L = ns.L
local skin = ns.ForeverSkin

local Host = ns.ProfHost
if not Host then return end

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton, SetButtonSelected = Host.NewButton, Host.SetButtonSelected
local Unpack = Host.Unpack
local C_GOLD = Host.C_GOLD
local C_GREY, C_DIM, C_WHITE, C_TEXT = Host.C_GREY, Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local PAGE_INSET, CONTENT_W = Host.PAGE_INSET, Host.CONTENT_W
local ROW_CLASS = Host.ROW_CLASS
local FALLBACK_ICON = Host.FALLBACK_ICON

local T = ns.ClassTier
if not T or type(T.pages) ~= "table" or #T.pages == 0 then return end

local TT = {}
ns.TierModule = TT

TT.EDGE = PAGE_INSET
TT.CARD_TOP = 8
TT.NAV_X, TT.NAV_PAD = TT.EDGE, 8
TT.NAV_TOP = TT.CARD_TOP + 8
TT.NAV_W = ((type(DF_Locale) == "function") and DF_Locale() == "enUS") and 184 or 148
TT.NAV_ITEM_H, TT.NAV_ICON, TT.NAV_FS = 24, 20, 16
TT.NAV_ITEM_GAP = 8
TT.NAV_ITEM_STEP = TT.NAV_ITEM_H + TT.NAV_ITEM_GAP
TT.NAV_HEAD_Y  = TT.NAV_TOP + 2
TT.NAV_RANK_Y  = TT.NAV_TOP + 22
TT.NAV_PREP_Y  = TT.NAV_TOP + 54
TT.NAV_LOOK_Y  = TT.NAV_TOP + 82
TT.NAV_ENCHANT_Y = TT.NAV_TOP + 110
TT.NAV_RAIDCONS_Y = TT.NAV_TOP + 138
TT.NAV_LEG_Y = TT.NAV_TOP + 170
TT.NAV_BIOME_Y = TT.NAV_TOP + 202
TT.NAV_GROUP_Y = TT.NAV_TOP + 232
TT.NAV_FIRST_Y = TT.NAV_TOP + 258
TT.NAV_HEAD_FS = 16
TT.TAB_FS = 14
TT.CLASS_ICON_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\"
TT.X0 = TT.NAV_X + TT.NAV_PAD + TT.NAV_W + TT.NAV_PAD + 8
TT.INSET = 8
TT.RIGHT_X = TT.X0 + TT.INSET
TT.RIGHT_W = CONTENT_W - TT.RIGHT_X - TT.EDGE - TT.INSET
TT.SUB_Y, TT.SUB_H, TT.SUB_W, TT.SUB_STEP = TT.CARD_TOP + TT.INSET, 24, 70, 78
TT.BODY_TOP = TT.SUB_Y + TT.SUB_H + 8
TT.TOPCARD_TOP  = TT.CARD_TOP + TT.INSET
TT.TOPCARD_H    = 92
TT.TOPCARD_BOT  = TT.TOPCARD_TOP + TT.TOPCARD_H
TT.HERO_ICON_Y  = TT.TOPCARD_TOP + TT.INSET
TT.SPEC_BTN_W   = 52
TT.SPEC_BTN_GAP = 8
TT.SPEC_BTN_PAD = 10
TT.SPEC_BTN_Y   = TT.TOPCARD_TOP + TT.INSET + 20
TT.SPEC_META_Y  = TT.TOPCARD_TOP + 10
TT.MODE_KEYS    = { "bis", "rotation", "macro", "talents", "cq", "text" }
TT.MODE_H       = 24
TT.MODE_GAP     = 8
TT.MODE_Y       = TT.TOPCARD_TOP + TT.INSET + 52
TT.MODE_TOP     = TT.TOPCARD_BOT + 8
TT.LIST_PAD = 5
TT.CARD_W = TT.RIGHT_W

TT.GRID_COLS = 8
TT.GRID_ROWS = 1
TT.ICON = 28
TT.CELL_H = 40
TT.CELL_GAP = 8
TT.EMPTY_H = 26
TT.BADGE_W = 44
TT.CARD_GAP = 8

TT.OUTER_PAD = 0
TT.COL_GAP = 8
TT.FULL_W = TT.CARD_W
TT.COL_W = (TT.FULL_W - TT.COL_GAP) / 2
TT.CARD_PAD = 10
TT.HDR_H = 26
TT.SPEC_GAP = 8
TT.SPEC_EMPTY_H = 88
TT.SPEC_ICON = 32
TT.HERO_H = TT.SPEC_ICON
TT.SPEC_TITLE_X = TT.INSET + TT.SPEC_ICON + TT.INSET
TT.INNER_W = TT.COL_W - 2 * TT.CARD_PAD
TT.INNER_FULL_W = TT.FULL_W - 2 * TT.CARD_PAD
TT.SPEC_TOP = TT.TOPCARD_BOT

TT.SEC_TAB_H    = 24
TT.SEC_TAB_GAP  = 8
TT.SEC_TAB_STEP = 8
TT.SEC_TAB_PAD  = 24
TT.SEC_TAB_MAX  = 9
TT.SEC_TAB_Y    = TT.SPEC_TOP + TT.SEC_TAB_GAP
TT.SEC_DROP     = 16
TT.SEC_TOP      = TT.SEC_TAB_Y + TT.SEC_TAB_H + TT.SEC_DROP
TT.SEC_TEXT_W   = TT.FULL_W - 2 * TT.CARD_PAD
TT.SEC_ORDER = { "viability", "sw", "systems", "stats", "races", "prof" }

TT.CARD_RADIUS = 6
TT.PAIR_GAP = 12
TT.CHIP_H = 20
TT.CHIP_GAP = 5
TT.ROW_MAX = 120
TT.CARD_MAX = 14
TT.CHIP_MAX = 10
TT.SPAN_FULL = 2
TT.GOOD = { 0.37, 0.66, 0.37 }
TT.BAD = { 0.76, 0.39, 0.36 }
TT.HELP_ROW = 4
TT.HELP_HEAD = 6

TT.COLOR = {
    S = { 1.00, 0.50, 0.00 },
    A = { 0.64, 0.21, 0.93 },
    B = { 0.00, 0.44, 0.87 },
    C = { 0.12, 0.60, 0.00 },
    D = { 0.62, 0.62, 0.62 },
}
TT.BADGE_TEXT = { 0.08, 0.08, 0.08 }
TT.BADGE_R = 6

TT.PAGE_NAME = {
    dps = L["输出"],
    tank = L["坦克"],
    healer = L["治疗"],
}

local SPEC_INDEX = {}
for cls, list in pairs(T.specs or {}) do
    SPEC_INDEX[cls] = SPEC_INDEX[cls] or {}
    for _, sp in ipairs(list) do SPEC_INDEX[cls][sp.key] = sp end
end

local function DB()
    local s = ns.ClassDB().tier
    if not s then
        s = {}
        ns.ClassDB().tier = s
    end
    if not s.tab then s.tab = T.pages[1].key end
    if s.nav ~= "spec" and s.nav ~= "prep" and s.nav ~= "look" and s.nav ~= "enchant" and s.nav ~= "raidcons" and s.nav ~= "legendary" and s.nav ~= "biome" then s.nav = "rank" end
    if s.mode == "route" then s.mode = "bis" end
    if s.mode ~= "rotation" and s.mode ~= "macro" and s.mode ~= "talents" and s.mode ~= "cq" and s.mode ~= "bis" then s.mode = "text" end
    return s
end

function TT.SetMode(key)
    local s = DB()
    s.mode = key
    TT.RequestRender()
end

local function PageFor(key)
    for _, p in ipairs(T.pages) do
        if p.key == key then return p end
    end
    return T.pages[1]
end

local function SpecRec(cls, key)
    local m = SPEC_INDEX[cls]
    return m and m[key]
end

local function ClassName(cls)
    local n = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls]
    return n or cls
end

local function ClassColor(cls)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end

local function SpecGrade(cls, spec)
    local pages = T.pages
    if type(pages) ~= "table" then return nil end
    for _, p in ipairs(pages) do
        for _, tr in ipairs(p.tiers or {}) do
            for _, e in ipairs(tr.specs or {}) do
                if e.class == cls and e.spec == spec then
                    return tr.key, p.key
                end
            end
        end
    end
    return nil
end

local FONT_BASE
local function Fnt(size)
    FONT_BASE = FONT_BASE or ns.FONT or "Fonts\\FRIZQT__.TTF"
    local flags = "OUTLINE"
    if ns.hui and ns.hui.FontFlags then flags = ns.hui.FontFlags("OUTLINE") end
    return FONT_BASE, size, flags
end

local function SetFont(fs, size)
    local a, b, c = Fnt(size)
    if a and fs.SetFont then fs:SetFont(a, b, c) end
end

local function SetIcon(tex, path)
    if type(path) == "string" and path ~= "" then
        tex:SetTexture(path)
    else
        tex:SetTexture(FALLBACK_ICON)
    end
end

local function ClassIconPath(cls)
    return TT.CLASS_ICON_DIR .. "ClassIcon_" .. cls:sub(1, 1) .. cls:sub(2):lower()
end

local function MakeIconTile(parent, size)
    local fr = CreateFrame("Frame", nil, parent)
    fr:SetSize(size, size)
    local tex = fr:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(tex) end
    return fr, tex
end

local function FSHeight(fs)
    local h = fs.GetStringHeight and fs:GetStringHeight()
    return tonumber(h) or 16
end

local function TextChars(s)
    local n, i, len = 0, 1, #s
    while i <= len do
        local c = string.byte(s, i)
        local step = 1
        if c >= 240 then step = 4
        elseif c >= 224 then step = 3
        elseif c >= 192 then step = 2 end
        i = i + step
        n = n + 1
    end
    return n
end

local function MobileCls()
    local _, cls = UnitClass("player")
    return cls
end

local function PatchBadge(frame)
    if not frame.SetBackdrop then return end
    frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
end

local G
local function EnsureCG()
    if not G then
        local cg = ns.EnsureClassGuide and ns.EnsureClassGuide() or nil
        G = (cg and type(cg.specs) == "table") and cg or nil
    end
    return G
end

TT.CLASS_ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

TT.SPEC_ART = {
    WARRIOR = { arms = "WarriorArms", fury = "WarriorFury", prot = "WarriorProtection" },
    PALADIN = { holy = "PaladinHoly", prot = "PaladinProtection", ret = "PaladinCombat" },
    HUNTER = { bm = "HunterBeastMastery", mm = "HunterMarksmanship", surv = "HunterSurvival" },
    ROGUE = { assa = "RogueAssassination", combat = "RogueCombat", sub = "RogueSubtlety" },
    PRIEST = { disc = "PriestDiscipline", holy = "PriestHoly", shadow = "PriestShadow" },
    SHAMAN = { ele = "ShamanElementalCombat", enh = "ShamanEnhancement", resto = "ShamanRestoration" },
    MAGE = { arcane = "MageArcane", fire = "MageFire", frost = "MageFrost" },
    WARLOCK = { affli = "WarlockCurses", demo = "WarlockSummoning", destro = "WarlockDestruction" },
    DRUID = { balance = "DruidBalance", feral = "DruidFeralCombat", bear = "DruidFeralCombat", resto = "DruidRestoration" },
}
TT.SPEC_ART_DIR = "Interface\\TalentFrame\\"
TT.SPEC_ART_ALPHA = 0.75
TT.SPEC_ART_SUFFIX = "-TopLeft"
TT.SPEC_ART_RATIO = (0.8 * 246) / ((2 / 3) * 442)

TT.SEC_TITLE = {
    changes = L["改动速览"],
    viability = L["定位评估"],
    sw = L["优缺点"],
    beginner = L["新手上手"],
    systems = L["职业系统"],
    rotation = L["输出循环"],
    stats = L["属性优先级"],
    races = L["种族推荐"],
    prof = L["专业推荐"],
}

TT.MODE_TITLE = {
    bis = L["BIS配装"],
    rotation = L["输出循环"],
    macro = L["宏命令"],
    talents = L["天赋"],
    cq = L["职业任务"],
    text = L["文字攻略"],
}

TT.RACE_SIDE = {
    alliance = L["联盟"],
    horde = L["部落"],
    both = L["新增"],
}
TT.RACE_ORDER = { "alliance", "horde", "both" }

local function SpellName(id)
    if not id then return nil end
    local nm
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(id)
        nm = info and info.name
    end
    if (type(nm) ~= "string" or nm == "") and type(GetSpellInfo) == "function" then
        nm = GetSpellInfo(id)
    end
    if type(nm) == "string" and nm ~= "" then return nm end
    return format(L["法术 #%d"], id)
end

local function SpellTex(id)
    local tex
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, id)
        if ok and t then tex = t end
    end
    if (not tex or tex == "") and type(GetSpellInfo) == "function" then
        local ok, _, _, t = pcall(GetSpellInfo, id)
        if ok and t then tex = t end
    end
    return tex
end

local function Spellify(text)
    if type(text) ~= "string" or text == "" then return text or "" end
    if not string.find(text, "|s", 1, true) then return text end
    return string.gsub(text, "|s(%d+)|", function(id)
        local sid = tonumber(id)
        local nm = SpellName(sid)
        local tex = SpellTex(sid)
        local icon = tex and format("|T%s:16:16:0:0:16:16|t ", tex) or ""
        return format((_G.DF_NS.VisualComp.Code("71d5ff") .. "|Hspell:%s|h%s[%s]|h|r"), id, icon, nm)
    end)
end

local function Prep(text)
    if type(text) ~= "string" then return tostring(text or "") end
    local s = string.gsub(text, "|l|", "\n")
    return Spellify(s)
end

local function HyperTip(frame, link)
    if not link or not GameTooltip then return end
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, link)
    if not ok or (GameTooltip.NumLines and (GameTooltip:NumLines() or 0) == 0) then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, link, 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
end

local function Cardify(frame, alpha, asCard)
    if asCard and ns.hui and ns.hui.HuiCardFX and ns.hui.HuiCardFX(frame, nil, 2) then
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(frame) end
        return
    end
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(frame, 6, nil, ns.hui.layer.L2)
    elseif frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        frame:SetBackdropColor(1, 1, 1, alpha or 0.03)
    end
end

local function SkinChip(frame)
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(frame, 6, nil, ns.hui.layer.L3)
    elseif frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        frame:SetBackdropColor(1, 1, 1, 0.06)
    end
end

local function RoundButtonFill(bt)
    if not (ns.hui and ns.hui.BuildRoundedBG) then return end
    bt:SetBackdrop({ edgeFile = "Interface/ChatFrame/ChatFrameBackground", edgeSize = 1 })
    bt:SetBackdropBorderColor(0, 0, 0, 0)
    if bt.SetBackdropColor then bt:SetBackdropColor(0, 0, 0, 0) end
    bt.__huiBaseLv = "L3"
end
TT.RoundButtonFill = RoundButtonFill

local function PaintCell(cell, own, hover)
    if cell.__own or cell.__hov then
        local hv = hover == true
        if cell.__hov then
            for _, t in ipairs(cell.__hov) do t:SetShown(hv) end
        end
        if cell.__own then
            for _, t in ipairs(cell.__own) do t:SetShown(own == true and not hv) end
        end
    elseif cell.bg then
        cell.bg:SetShown(own == true or hover == true)
    end
end

local function CellTip(cell)
    local rec, cls = cell.rec, cell.cls
    if not rec then return end
    GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    local tc = TT.COLOR[cell.tierKey] or TT.COLOR.D
    GameTooltip:AddLine(format(L["%s 档"], cell.tierKey),_G.DF_NS.VisualComp.RGB( tc[1], tc[2], tc[3]))
    local cr, cg, cb = ClassColor(cls)
    GameTooltip:AddLine(ClassName(cls) .. " · " .. rec.name,_G.DF_NS.VisualComp.RGB( cr, cg, cb))
    if rec.nameEn and rec.nameEn ~= "" then
        GameTooltip:AddLine(rec.nameEn,_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
    end
    if cls == cell.own then
        GameTooltip:AddLine(L["你的职业"],_G.DF_NS.VisualComp.RGB( 0.47, 0.75, 0.45))
    end
    GameTooltip:Show()
end

local function PlaceNav(bt, native)
    local tile, fs = bt.__tile, bt:GetFontString()
    local size = native and 18 or TT.NAV_ICON
    tile:SetSize(size, size)
    tile:SetPoint("LEFT", bt, "LEFT", native and 8 or 5, 0)
    fs:SetPoint("LEFT", bt, "LEFT", native and 32 or 10 + TT.NAV_ICON, 0)
    local font, height, flags = Fnt(native and 14 or TT.NAV_FS)
    fs:SetFont(font, height, flags)
    if bt.__rankNavY then
        bt:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD,
            native and -bt.__rankNavY or -bt.__defaultNavY)
    end
    if bt == TT.navLegBtn then
        SetIcon(bt.__icon, native and "Interface\\Icons\\inv_hammer_unique_sulfuras"
            or "Interface\\Icons\\INV_Misc_DarkPortal2")
    end
end

local function RegisterNav(bt)
    if not skin then return end
    skin.SideRow(bt)
    if not bt.__cls then
        bt.__defaultNavY = -select(5, bt:GetPoint())
        bt.__rankNavY = TT.NAV_RANK_Y + 2 + #TT.nav * 29
    end
    TT.nav[#TT.nav + 1] = bt
    if skin.IsActive() then PlaceNav(bt, true) end
end

local RefreshTierLayout

local function BuildNav(page)
    TT.nav = {}
    if skin then
        page.__tierNative = skin.IsActive()
        ns.hui.AddRepaint(page, RefreshTierLayout)
    end
    local label = MakeFS(page, TT.NAV_HEAD_FS, C_GREY, "LEFT")
    label:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD + 2, -TT.NAV_HEAD_Y)
    label:SetText(L["指南"])
    TT.navLabel = label
    if skin then skin.Register(label, "rowLabel", { size = 14 }) end

    local bt = NewButton(page, L["职业排行"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    bt:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_RANK_Y)
    SetButtonSelected(bt, false, "tab")
    bt.__name = L["职业排行"]
    local fs = bt:GetFontString()
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", bt, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    fs:SetJustifyH("LEFT")
    local btile, bicon = MakeIconTile(bt, TT.NAV_ICON)
    btile:SetPoint("LEFT", bt, "LEFT", 5, 0)
    SetIcon(bicon, "Interface\\Icons\\inv_misc_book_11")
    bt.__tile = btile
    bt.__icon = bicon
    bt:SetScript("OnClick", function()
        DB().nav = "rank"
        TT.RequestRender()
        ns.PlaySound(1)
    end)
    TT.navBtn = bt

    local pb = NewButton(page, L["团前任务"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    pb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_PREP_Y)
    SetButtonSelected(pb, false, "tab")
    pb.__name = L["团前任务"]
    local pfs = pb:GetFontString()
    pfs:ClearAllPoints()
    pfs:SetPoint("LEFT", pb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    pfs:SetJustifyH("LEFT")
    local ptile, picon = MakeIconTile(pb, TT.NAV_ICON)
    ptile:SetPoint("LEFT", pb, "LEFT", 5, 0)
    SetIcon(picon, "Interface\\Icons\\inv_scroll_02")
    pb.__tile = ptile
    pb.__icon = picon
    pb:SetScript("OnClick", function()
        DB().nav = "prep"
        TT.RequestRender()
        ns.PlaySound(1)
    end)
    TT.navPrepBtn = pb

    local lb = NewButton(page, L["T1 套装"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    lb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_LOOK_Y)
    SetButtonSelected(lb, false, "tab")
    lb.__name = L["T1 套装"]
    local lfs = lb:GetFontString()
    lfs:ClearAllPoints()
    lfs:SetPoint("LEFT", lb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    lfs:SetJustifyH("LEFT")
    local ltile, licon = MakeIconTile(lb, TT.NAV_ICON)
    ltile:SetPoint("LEFT", lb, "LEFT", 5, 0)
    SetIcon(licon, "Interface\\Icons\\INV_Helmet_24")
    lb.__tile = ltile
    lb.__icon = licon
    lb:SetScript("OnClick", function()
        DB().nav = "look"
        TT.RequestRender()
        ns.PlaySound(1)
    end)
    TT.navLookBtn = lb

    local eb = NewButton(page, L["头腿附魔"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    eb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_ENCHANT_Y)
    SetButtonSelected(eb, false, "tab")
    eb.__name = L["头腿附魔"]
    local efs = eb:GetFontString()
    efs:ClearAllPoints()
    efs:SetPoint("LEFT", eb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    efs:SetJustifyH("LEFT")
    local etile, eicon = MakeIconTile(eb, TT.NAV_ICON)
    etile:SetPoint("LEFT", eb, "LEFT", 5, 0)
    SetIcon(eicon, "Interface\\Icons\\INV_Enchant_Disenchant")
    eb.__tile = etile
    eb.__icon = eicon
    eb:SetScript("OnClick", function()
        DB().nav = "enchant"
        TT.RequestRender()
        ns.PlaySound(1)
    end)
    TT.navEnchantBtn = eb

    local rb = NewButton(page, L["团本物资"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    rb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_RAIDCONS_Y)
    SetButtonSelected(rb, false, "tab")
    rb.__name = L["团本物资"]
    local rfs = rb:GetFontString()
    rfs:ClearAllPoints()
    rfs:SetPoint("LEFT", rb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    rfs:SetJustifyH("LEFT")
    local rtile, ricon = MakeIconTile(rb, TT.NAV_ICON)
    rtile:SetPoint("LEFT", rb, "LEFT", 5, 0)
    SetIcon(ricon, "Interface\\Icons\\INV_Potion_93")
    rb.__tile = rtile
    rb.__icon = ricon
    rb:SetScript("OnClick", function()
        DB().nav = "raidcons"
        TT.RequestRender()
        ns.PlaySound(1)
    end)
    TT.navRaidConsBtn = rb

    local gb = NewButton(page, L["橙装"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    gb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_LEG_Y)
    SetButtonSelected(gb, false, "tab")
    gb.__name = L["橙装"]
    local gfs = gb:GetFontString()
    gfs:ClearAllPoints()
    gfs:SetPoint("LEFT", gb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    gfs:SetJustifyH("LEFT")
    local gtile, gicon = MakeIconTile(gb, TT.NAV_ICON)
    gtile:SetPoint("LEFT", gb, "LEFT", 5, 0)
    SetIcon(gicon, "Interface\\Icons\\INV_Misc_DarkPortal2")
    gb.__tile = gtile
    gb.__icon = gicon
    gb:SetScript("OnClick", function()
        local db = DB()
        if db then db.nav = "legendary" end
        TT.RequestRender()
        if db and db.nav == "legendary" and TT.built and ns.LegendaryUI and type(ns.LegendaryUI.Render) == "function" then
            local ok = pcall(ns.LegendaryUI.Render)
            if ok then
                if TT.PaintNav then TT.PaintNav() end
                if ns.PlaySound then ns.PlaySound(1) end
                return
            end
        end
        ns.PlaySound(1)
    end)
    TT.navLegBtn = gb

    local bb = NewButton(page, L["特殊装备"], TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
    bb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -TT.NAV_BIOME_Y)
    SetButtonSelected(bb, false, "tab")
    bb.__name = L["特殊装备"]
    local bfs = bb:GetFontString()
    bfs:ClearAllPoints()
    bfs:SetPoint("LEFT", bb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
    bfs:SetJustifyH("LEFT")
    local btile, bicon = MakeIconTile(bb, TT.NAV_ICON)
    btile:SetPoint("LEFT", bb, "LEFT", 5, 0)
    SetIcon(bicon, "Interface\\Icons\\INV_Misc_Map_01")
    bb.__tile = btile
    bb.__icon = bicon
    bb:SetScript("OnClick", function()
        local db = DB()
        if db then db.nav = "biome" end
        TT.RequestRender()
        if db and db.nav == "biome" and TT.built and ns.BiomeUI and type(ns.BiomeUI.Render) == "function" then
            local ok = pcall(ns.BiomeUI.Render)
            if ok then
                if TT.PaintNav then TT.PaintNav() end
                if ns.PlaySound then ns.PlaySound(1) end
                return
            end
        end
        ns.PlaySound(1)
    end)
    TT.navBiomeBtn = bb
    for _, button in ipairs({bt, pb, lb, eb, rb, gb, bb}) do RegisterNav(button) end

    G = EnsureCG()
    if not G then return end
    local glabel = MakeFS(page, TT.NAV_HEAD_FS, C_GREY, "LEFT")
    glabel:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD + 2, -TT.NAV_GROUP_Y)
    glabel:SetText(L["专精指南"])
    TT.navGroup = glabel
    if skin then skin.Register(glabel, "rowLabel", { size = 14 }) end

    TT.classBtns = {}
    local y = TT.NAV_FIRST_Y
    local _ncls = 0
    for _, cls in ipairs(TT.CLASS_ORDER) do
        _ncls = _ncls + 1
        if _ncls % 2 == 0 then coroutine.yield() end
        if G.specs[cls] then
            local cb = NewButton(page, ClassName(cls), TT.NAV_W, TT.NAV_ITEM_H, TT.NAV_FS)
            if not (ns.hui and ns.hui.BuildCapsule) then
                cb:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
                local hl = cb:GetHighlightTexture()
                if hl then hl:SetAlpha(0.08) end
            end
            cb.__huiKeepTextColor = true
            SetButtonSelected(cb, false, "tab")
            local cfs = cb:GetFontString()
            cfs:ClearAllPoints()
            cfs:SetPoint("LEFT", cb, "LEFT", 5 + TT.NAV_ICON + 5, 0)
            cfs:SetJustifyH("LEFT")
            local tile, ic = MakeIconTile(cb, TT.NAV_ICON)
            tile:SetPoint("LEFT", cb, "LEFT", 5, 0)
            SetIcon(ic, ClassIconPath(cls))
            cb:SetScript("OnClick", function()
                TT.OpenSpec(cls)
            end)
            cb.__cls = cls
            cb.__txt = cfs
            cb.__icon = ic
            cb.__tile = tile
            TT.classBtns[cls] = cb
            RegisterNav(cb)
            cb:SetPoint("TOPLEFT", page, "TOPLEFT", TT.NAV_X + TT.NAV_PAD, -y)
            y = y + TT.NAV_ITEM_STEP
        end
    end
end

local function BuildSubTabs(page)
    TT.subBtns = {}
    local x = 0
    for _, p in ipairs(T.pages) do
        local bt = NewButton(page, TT.PAGE_NAME[p.key] or p.key, TT.SUB_W, TT.SUB_H, TT.TAB_FS)
        SetButtonSelected(bt, false, "tab")
        bt:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X + x, -TT.SUB_Y)
        bt:SetScript("OnClick", function()
            DB().tab = p.key
            DB().nav = "rank"
            TT.RequestRender()
            ns.PlaySound(1)
        end)
        TT.subBtns[p.key] = bt
        if skin then skin.Register(bt, "action", { size = TT.TAB_FS }) end
        x = x + TT.SUB_STEP
    end

    G = EnsureCG()
    if not G then return end
    TT.specTabs = {}
    for i = 1, 4 do
        local bt = NewButton(page, "", TT.SPEC_BTN_W, TT.SUB_H, TT.TAB_FS)
        RoundButtonFill(bt)
        SetButtonSelected(bt, false, "tab")
        bt:SetPoint("TOPLEFT", page, "TOPLEFT",
            TT.RIGHT_X + TT.SPEC_TITLE_X + (i - 1) * (TT.SPEC_BTN_W + TT.SPEC_BTN_GAP), -TT.SPEC_BTN_Y)
        bt:Hide()
        bt:SetScript("OnClick", function()
            local db = DB()
            if bt.__specKey then
                db.spec = bt.__specKey
                TT.RequestRender()
                ns.PlaySound(1)
            end
        end)
        TT.specTabs[i] = bt
    end

    TT.modeBtns = {}
    local mcount = #TT.MODE_KEYS
    local mavail = TT.RIGHT_W - 2 * TT.INSET
    local mw = math.floor((mavail - (mcount - 1) * TT.MODE_GAP) / mcount)
    local mx = TT.RIGHT_X + TT.INSET
    for i, key in ipairs(TT.MODE_KEYS) do
        local w = mw
        if i == mcount then w = mavail - (mcount - 1) * (mw + TT.MODE_GAP) end
        local bt = NewButton(page, TT.MODE_TITLE[key], w, TT.MODE_H, TT.TAB_FS)
        RoundButtonFill(bt)
        bt.__huiBaseLv = "L2"
        SetButtonSelected(bt, false, "tab")
        bt:SetPoint("TOPLEFT", page, "TOPLEFT", mx, -TT.MODE_Y)
        mx = mx + w + TT.MODE_GAP
        bt.__modeKey = key
        bt:Hide()
        bt:SetScript("OnClick", function(self)
            DB().mode = self.__modeKey
            TT.RequestRender()
            ns.PlaySound(1)
        end)
        TT.modeBtns[i] = bt
    end
end

local RenderSpec
local RenderPrep

local PREP = {}
TT.PREP = PREP
local PREP_W = 244
local PREP_GAP = 8
local PREP_HDR_Y = 16
local PREP_HDR_H = 24
local PREP_DIV_Y = 44
local PREP_BODY = 48
local PREP_PAD = 12
local PREP_STEP_H = 88
local PREP_STEP_INSET = 9
local PREP_DX = TT.RIGHT_X + PREP_W + PREP_GAP
local PREP_DW = CONTENT_W - TT.EDGE - TT.INSET - PREP_DX
local PREP_INK = {
    done = { 0.498, 0.690, 0.412 },
    ready = { 0.150, 0.820, 0.780 },
    active = { 0.906, 0.808, 0.561 },
    todo = { 0.620, 0.620, 0.680 },
    rep = { 0.620, 0.500, 0.860 },
}
local PREP_FILL = {
    done = { 0.250, 0.850, 0.350 },
    ready = { 0.150, 0.820, 0.780 },
    active = { 1.000, 0.820, 0.000 },
    todo = { 0.550, 0.550, 0.550 },
    rep = { 0.620, 0.500, 0.860 },
}
local PREP_MARK_INK = {
    done = { 0.043, 0.239, 0.102 },
    ready = { 0.020, 0.180, 0.172 },
    active = { 0.227, 0.165, 0 },
    todo = { 0.102, 0.102, 0.102 },
    rep = { 0.180, 0.140, 0.260 },
}
local PREP_FAC_TXT = {
    H = { 1.00, 0.36, 0.26 },
    A = { 0.40, 0.62, 1.00 },
}
local PREP_DISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"
local PREP_MARK = {
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    rep = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
}
local PREP_GLOW = { 1.00, 0.72, 0.25, 1 }

local PREP_STAGE_NAME = { "护腕", "腰带手套", "靴子腿甲肩甲", "头盔胸甲" }
local PREP_STAGE_SHORT = { "护腕", "腰手", "靴腿肩", "头胸" }
local PREP_T05_CLS_ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local PREP_T05_CLS_CN = {
    WARRIOR = "战士", PALADIN = "圣骑士", HUNTER = "猎人", ROGUE = "潜行者",
    PRIEST = "牧师", SHAMAN = "萨满", MAGE = "法师", WARLOCK = "术士", DRUID = "德鲁伊",
}
local function PrepClassToken()
    local _, cls = UnitClass("player")
    return cls or "WARRIOR"
end
local function PrepT05Avail(side)
    local bycls = ns.ClassPrepT05 and ns.ClassPrepT05[side]
    local out = {}
    if not bycls then return out end
    for _, tok in ipairs(PREP_T05_CLS_ORDER) do
        if bycls[tok] then out[#out + 1] = tok end
    end
    return out
end
local function PrepT05Class(side)
    local bycls = ns.ClassPrepT05 and ns.ClassPrepT05[side]
    if not bycls then return nil end
    local want = PREP.t05Class
    if (not want) or (not bycls[want]) then want = PrepClassToken() end
    if not bycls[want] then
        local avail = PrepT05Avail(side)
        want = avail[1]
    end
    return (want and bycls[want]) and want or nil
end
local function PrepT05Data(side)
    local bycls = ns.ClassPrepT05 and ns.ClassPrepT05[side]
    local cls = PrepT05Class(side)
    return (bycls and cls) and bycls[cls] or nil
end
local function PrepT05Card(side)
    local src = ns.ClassPrepT05Card
    if not src then return nil end
    local t = PrepT05Data(side)
    if not t then return nil end
    local cur = t[PREP.t05Stage or 1]
    local d = {}
    for k, v in pairs(src) do d[k] = v end
    local mine = ns.ClassPrepT05Rewards and ns.ClassPrepT05Rewards[PrepClassToken()]
    local all = {}
    for i = 1, 4 do
        local rw = mine and mine[i] or ((t[i] and t[i].rew) or {})
        for j = 1, #rw do all[#all + 1] = rw[j] end
    end
    d.rew = {}
    for i = 1, math.min(4, #all) do d.rew[i] = all[i] end
    d.rewA = d.rew
    d.flow = cur and cur.flow or {}
    return d
end
local function PrepList(side)
    local base = ns.ClassPrep or {}
    local t05 = PrepT05Card(side)
    if not t05 then return base end
    local out = {}
    for i = 1, #base do out[i] = base[i] end
    out[#out + 1] = t05
    return out
end

local function PrepCardBG(f, lvl, hover)
    if ns.hui and ns.hui.HuiCardFX and ns.hui.HuiCardFX(f, hover and 6 or nil, lvl) then
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
        return
    end
    Cardify(f, 0.03)
end

local function SetStepGlow(f, on)
    if not (f and ns.hui and type(ns.hui.SkinShadow) == "function") then return end
    local pieces = f.__huiShadow
    if on and not pieces then
        local ok, v = pcall(ns.hui.SkinShadow, f, 8, 0.85)
        if ok and type(v) == "table" then pieces = v end
    end
    if type(pieces) ~= "table" then return end
    for i = 1, #pieces do
        local t = pieces[i]
        if on then
            pcall(t.SetVertexColor, t,_G.DF_NS.VisualComp.RGB( PREP_GLOW[1], PREP_GLOW[2], PREP_GLOW[3]))
            if t.SetAlpha then t:SetAlpha(0.85) end
            t:Show()
        else
            t:Hide()
        end
    end
end

local function PrepStateText(st)
    if st == "done" then return L["任务完成"] end
    if st == "ready" then return L["完成未上交"] end
    if st == "active" then return L["已接取"] end
    if st == "rep" then return L["可重复"] end
    return L["未接取"]
end

local function PrepStateColor(st)
    local c = PREP_FILL[st] or PREP_FILL.todo
    return c[1], c[2], c[3]
end

local function PrepQuestState(qid)
    if not qid then return "todo" end
    if DG and type(DG.QuestTurnedInSaved) == "function" and DG.QuestTurnedInSaved(qid) then return "done" end
    local st = (DG and type(DG.QuestState) == "function") and DG.QuestState(qid) or "todo"
    if st ~= "todo" then return st end
    if DG and type(DG.QuestRepeat) == "function" and DG.QuestRepeat(qid) then return "rep" end
    if C_QuestLog and type(C_QuestLog.IsRepeatableQuest) == "function" then
        local ok, rep = pcall(C_QuestLog.IsRepeatableQuest, qid)
        if ok and rep == true then return "rep" end
    end
    return "todo"
end

local function PrepFlowStates(flow)
    local n = #flow
    local st = {}
    for i = 1, n do
        st[i] = PrepQuestState(flow[i].id)
    end
    local nextProg = false
    for i = n, 1, -1 do
        if nextProg and st[i] == "todo" then st[i] = "done" end
        if st[i] == "done" or st[i] == "ready" or st[i] == "active" then nextProg = true end
    end
    return st
end

local function PrepIcon(id)
    if not id then return FALLBACK_ICON end
    local ok, _, _, _, _, icon = pcall(DG.ItemInfoInstant, id)
    if ok and icon then return icon end
    return FALLBACK_ICON
end

local function PrepQual(id)
    local ok, q = pcall(DG.QualOf, id)
    if ok and type(q) == "number" then return q end
    return 1
end

local function PrepItemColor(id)
    local ok, r, g, b = pcall(DG.QColor, PrepQual(id))
    if ok and r then return r, g, b end
    return 1, 1, 1
end

local function PrepTip(btn, id, host)
    if not id then return end
    btn:SetScript("OnEnter", function(self)
        if DG.ShowItemTip then DG.ShowItemTip(self, { id }) end
        if host and ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(host, "hover") end
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
        if host and ns.hui and ns.hui.HuiCardState then
            ns.hui.HuiCardState(host, host.__on and "hover" or "norm")
        end
    end)
    btn:EnableMouse(true)
end

local function PrepMakeItem(parent, size)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.__sz = size
    b.ic = b:CreateTexture(nil, "ARTWORK")
    b.ic:SetSize(size, size)
    b.ic:SetPoint("LEFT", b, "LEFT", 0, 0)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(b.ic) end
    b.nm = MakeFS(b, 14, C_TEXT, "LEFT")
    b.nm:SetPoint("LEFT", b, "LEFT", size + 6, 0)
    b.nm:SetWordWrap(false)
    b:Hide()
    return b
end

local function PrepPlaceItem(b, id, host)
    b.ic:SetTexture(PrepIcon(id))
    b.__id = id
    if DG.RequestItem then DG.RequestItem(id) end
    PrepTip(b, id, host)
    local r, g, bb = PrepItemColor(id)
    b.nm:SetText(DG.ItemName(id))
    b.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, bb))
    local tw = b.nm:GetStringWidth()
    if type(tw) ~= "number" or tw < 10 then tw = #(DG.ItemName(id)) * 12 end
    b:SetWidth(b.__sz + 6 + tw)
    b:Show()
    return b.__sz + 6 + tw
end

local function PrepMapBtn(parent)
    local b = NewButton(parent, "", 24, 24, 14)
    b:SetPushedTextOffset(0, 0)
    local fs = b:GetFontString()
    if fs then
        fs:SetText("")
        fs:Hide()
    end
    local t = b:CreateTexture(nil, "OVERLAY")
    t:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\EntryPin")
    t:SetSize(14, 14)
    t:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.__pin = t
    b:SetScript("OnClick", function(self)
        if self.__npc or self.__loc then
            DG.MarkNPC(self.__npc, self.__loc)
        elseif UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["该任务没有可标记的位置"], 1, 0.7, 0.3)
        end
    end)
    b:SetScript("OnEnter", function(self)
        if self.__npc or self.__loc then DG.ShowNpcTip(self, self.__npc, self.__loc) end
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    return b
end

function PREP.StateOf(d, side)
    local all = d.flow or {}
    local hH, hA = false, false
    for i = 1, #all do
        local s = all[i].s
        if s == "H" then hH = true elseif s == "A" then hA = true end
    end
    local flow = all
    if side and hH and hA then
        flow = {}
        for i = 1, #all do
            local f = all[i]
            if f.s == side then flow[#flow + 1] = f end
        end
    end
    local stt = PrepFlowStates(flow)
    local prog, total, ready, act, rep = 0, 0, false, false, 0
    for i = 1, #stt do
        total = total + 1
        local s = stt[i]
        if s == "done" then prog = prog + 1
        elseif s == "ready" then ready = true
        elseif s == "active" then act = true
        elseif s == "rep" then rep = rep + 1 end
    end
    if total > 0 and prog >= total then return "done" end
    if act then return "active" end
    if ready then return "ready" end
    if prog > 0 then return "active" end
    if rep > 0 and rep >= total then return "rep" end
    return "todo"
end

local function PrepT05StageStates(side)
    local t = PrepT05Data(side)
    if not t then return nil, 0, 0, 0 end
    local n = #t
    local st = {}
    local done, cur = 0, 0
    for i = 1, n do
        local s = (t[i] and PREP.StateOf(t[i], side)) or "todo"
        st[i] = s
        if s == "done" then
            done = done + 1
        elseif cur == 0 then
            cur = i
        end
    end
    return st, done, cur, n
end

local function PrepT05CardState(side)
    local st, done, cur, n = PrepT05StageStates(side)
    if not st or n == 0 then return "todo" end
    if done >= n then return "done" end
    local s = st[cur] or "todo"
    local sh = PREP_STAGE_SHORT[cur] or ""
    if s == "ready" then return "ready", format(L["%s可交付"], sh) end
    if s == "active" or s == "rep" then return "active", format(L["%s进行中"], sh) end
    if cur > 1 then
        return "done", format(L["%s完成"], PREP_STAGE_SHORT[cur - 1] or "")
    end
    return "todo"
end

function PREP.BuildHeader()
    if PREP.host then return end
    local host = CreateFrame("Frame", nil, TT.page)
    host:SetAllPoints(TT.page)
    host:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 0) + 6)
    PREP.host = host

    PREP.title = MakeFS(host, 16, C_WHITE, "LEFT")
    PREP.title:SetPoint("LEFT", TT.page, "TOPLEFT", TT.RIGHT_X, -(PREP_HDR_Y + PREP_HDR_H / 2))
    PREP.title:SetText(L["团前任务"])
    PREP.title:SetWordWrap(false)

    host:EnableMouseWheel(true)
    host:SetScript("OnMouseWheel", function(_, delta)
        if not PREP.shown then return end
        local scale = (UIParent and UIParent:GetEffectiveScale()) or 1
        local cx = select(1, GetCursorPosition()) / scale
        local edge = PREP.card and PREP.card:GetLeft()
        if edge and cx < edge then
            if PREP.LeftWheel then PREP.LeftWheel(delta) end
        elseif PREP.RightWheel then
            PREP.RightWheel(delta)
        end
    end)

    local div = host:CreateTexture(nil, "ARTWORK")
    div:SetHeight(1)
    div:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.RIGHT_X, -PREP_DIV_Y)
    div:SetPoint("TOPRIGHT", TT.page, "TOPRIGHT", -(TT.EDGE + TT.INSET), -PREP_DIV_Y)
    div:SetColorTexture(1, 1, 1, 0.06)
    PREP.div = div

    PREP.fac = {}
    for k = 1, 2 do
        local key = (k == 1) and "H" or "A"
        local label = (k == 1) and L["部落"] or L["联盟"]
        local bt = NewButton(host, label, 72, PREP_HDR_H, 14)
        bt:SetPushedTextOffset(0, 0)
        bt.__fac = key
        bt.__huiKeepTextColor = true
        local fs = bt:GetFontString()
        local ic = bt:CreateTexture(nil, "OVERLAY")
        ic:SetTexture(DG.Q_FAC_ICON and DG.Q_FAC_ICON[key] or nil)
        ic:SetSize(16, 16)
        ic:SetPoint("LEFT", bt, "LEFT", 7, 0)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ic) end
        bt.__facIc = ic
        local tw = fs:GetStringWidth()
        if type(tw) ~= "number" or tw <= 0 then tw = #label * 14 end
        bt:SetWidth(7 + 16 + 5 + tw + 9)
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", bt, "LEFT", 7 + 16 + 5, 0)
        fs:SetJustifyH("LEFT")
        local c = PREP_FAC_TXT[key]
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
        bt:SetScript("OnClick", function(self)
            PREP.side = self.__fac
            DB().prepSide = self.__fac
            PREP.Refresh()
            ns.PlaySound(1)
        end)
        bt:Hide()
        PREP.fac[k] = bt
    end
end

function PREP.PaintHeader(side, both)
    local fx = -(TT.EDGE + TT.INSET)
    local right = PREP.fac[2]
    local left = PREP.fac[1]
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", TT.page, "TOPRIGHT", fx, -PREP_HDR_Y)
    left:ClearAllPoints()
    left:SetPoint("RIGHT", right, "LEFT", -8, 0)
    for k = 1, 2 do
        local bt = PREP.fac[k]
        bt:SetShown(true)
        SetButtonSelected(bt, side == bt.__fac)
        local c = PREP_FAC_TXT[bt.__fac]
        local fs = bt:GetFontString()
        if fs then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
    end
end

function PREP.BuildLeftScroll()
    if PREP.ls then return end
    local pageH = TT.page:GetHeight() or 648
    local h = pageH - PREP_BODY - (TT.EDGE + TT.INSET)
    local ls = CreateFrame("ScrollFrame", nil, TT.page)
    ls:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.RIGHT_X, -PREP_BODY)
    ls:SetSize(PREP_W, h)
    ls:EnableMouseWheel(true)
    local lc = CreateFrame("Frame", nil, ls)
    lc:SetSize(PREP_W, 10)
    if ls.SetScrollChild then ls:SetScrollChild(lc) end
    PREP.ls, PREP.lc = ls, lc

    local track = CreateFrame("Frame", nil, TT.page)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(track, 3, ns.hui.layer.L2)
    end
    track:SetWidth(7)
    track:SetPoint("TOPRIGHT", TT.page, "TOPLEFT", PREP_DX - 1, -PREP_BODY)
    track:SetPoint("BOTTOMRIGHT", TT.page, "TOPLEFT", PREP_DX - 1, -(PREP_BODY + h))
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
        thumb.__hov = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L5)
        for _, t in ipairs(thumb.__hov) do t:Hide() end
        thumb:SetScript("OnEnter", function(self) for _, t in ipairs(self.__hov) do t:Show() end end)
        thumb:SetScript("OnLeave", function(self) for _, t in ipairs(self.__hov) do t:Hide() end end)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    thumb:Hide()
    track:Hide()
    PREP.trackL, PREP.thumbL = track, thumb

    local function maxScroll()
        local mh = (lc.GetHeight and lc:GetHeight()) or 0
        local vh = (ls.GetHeight and ls:GetHeight()) or 0
        return math.max(0, mh - vh)
    end
    local function syncRange()
        if ls.UpdateScrollChildRect then pcall(ls.UpdateScrollChildRect, ls) end
    end
    local function setV(v)
        local ms = maxScroll()
        if v < 0 then v = 0 elseif v > ms then v = ms end
        syncRange()
        ls:SetVerticalScroll(v)
        local cur = ls:GetVerticalScroll()
        if type(cur) ~= "number" then cur = v end
        if v > 0 and cur < 1 and ms > 0 then
            pcall(ls.SetScrollChild, ls, lc)
            syncRange()
            ls:SetVerticalScroll(v)
            cur = ls:GetVerticalScroll()
            if type(cur) ~= "number" then cur = v end
        end
        if v > 0 and cur < 1 then
            lc:SetPoint("TOPLEFT", ls, "TOPLEFT", 0, v)
            cur = v
        end
        PREP.lv = cur
        PREP.UpdateBarL()
    end
    PREP.SyncRangeL = syncRange
    PREP.SetLeftV = setV
    PREP.LeftWheel = function(delta) setV((PREP.lv or 0) - delta * 48) end

    ls:SetScript("OnMouseWheel", function(_, delta) PREP.LeftWheel(delta) end)
    lc:EnableMouseWheel(true)
    lc:SetScript("OnMouseWheel", function(_, delta) PREP.LeftWheel(delta) end)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local v0 = PREP.lv or 0
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local th = self:GetHeight()
            local span = (track:GetHeight() or 0) - th
            if span <= 0 then return end
            setV(v0 + (cy0 - cy) / span * maxScroll())
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
end

function PREP.UpdateBarL()
    local ls, lc, track, thumb = PREP.ls, PREP.lc, PREP.trackL, PREP.thumbL
    if not (ls and lc and track and thumb) then return end
    local vh = (ls.GetHeight and ls:GetHeight()) or 0
    local mh = (lc.GetHeight and lc:GetHeight()) or 0
    if mh <= vh + 2 then
        track:Hide()
        thumb:Hide()
        return
    end
    track:Show()
    track:SetFrameLevel((TT.contentCard:GetFrameLevel() or 0) + 10)
    local th2 = (track:GetHeight() or 0) - 2
    local maxS = mh - vh
    local frac = math.min(1, math.max(0, (PREP.lv or 0) / maxS))
    local th = math.max(24, th2 * vh / mh)
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (th2 - th))
    thumb:Show()
end

function PREP.BuildCards()
    PREP.cards = PREP.cards or {}
    local list = PrepList(PREP.side or DB().prepSide)
    local pool = #(ns.ClassPrep or {}) + ((ns.ClassPrepT05 and next(ns.ClassPrepT05)) and 1 or 0)
    for i = 1, pool do
        local c = PREP.cards[i]
        if not c then
            c = CreateFrame("Button", nil, PREP.lc)
            c:SetSize(PREP_W, 64)
            PrepCardBG(c, 2, true)
            c.no = MakeFS(c, 14, C_GOLD, "LEFT")
            c.no:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -10)
            c.nm = MakeFS(c, 14, C_WHITE, "LEFT")
            c.nm:SetPoint("LEFT", c.no, "RIGHT", 6, 0)
            c.nm:SetWidth(146)
            c.nm:SetWordWrap(false)
            c.st = MakeFS(c, 14, C_GREY, "RIGHT")
            c.st:SetPoint("TOPRIGHT", c, "TOPRIGHT", -12, -10)
            c.zone = MakeFS(c, 14, C_DIM, "LEFT")
            c.zone:SetPoint("TOPLEFT", c, "TOPLEFT", 32, -36)
            c.zone:SetWidth(132)
            c.zone:SetWordWrap(false)
            c.lv = MakeFS(c, 14, C_GREY, "RIGHT")
            c.lv:SetPoint("TOPRIGHT", c, "TOPRIGHT", -12, -36)
            c:EnableMouseWheel(true)
            c:SetScript("OnMouseWheel", function(_, delta) PREP.LeftWheel(delta) end)
            c:SetScript("OnClick", function(self)
                if not self.__idx then return end
                PREP.cur = self.__idx
                PREP.Refresh()
                ns.PlaySound(1)
            end)
            c:SetScript("OnEnter", function(self)
                if self.__on then return end
                if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
            end)
            c:SetScript("OnLeave", function(self)
                if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, self.__on and "hover" or "norm") end
            end)
            PREP.cards[i] = c
        end
        c:Show()
    end
    for i = #list + 1, #PREP.cards do PREP.cards[i]:Hide() end
end

local PREP_CARD_GAP = 8
local PREP_CARD_H = 64

local function PrepVisible(d, side)
    local h, a = false, false
    for i = 1, #(d.flow or {}) do
        local v = d.flow[i].s
        if v == "H" then h = true elseif v == "A" then a = true end
    end
    if not h and not a then return true end
    if side == "A" then return a end
    return h
end

function PREP.PaintCards()
    local side = PREP.side or DB().prepSide
    if side ~= "H" and side ~= "A" then
        side = (DG.PlayerSide and DG.PlayerSide()) or "H"
        if side ~= "H" and side ~= "A" then side = "H" end
    end
    local list = PrepList(side)
    local n = #list
    if n == 0 then return end
    local order = {}
    for i = 1, n do order[i] = i end
    table.sort(order, function(a, b)
        local la, lb = list[a].lv or 0, list[b].lv or 0
        if la ~= lb then return la < lb end
        return a < b
    end)
    local vis = {}
    for k = 1, n do
        local i = order[k]
        if PrepVisible(list[i], side) then vis[#vis + 1] = i end
    end
    if #vis == 0 then
        for i = 1, #(PREP.cards or {}) do PREP.cards[i]:Hide() end
        PREP.lc:SetHeight(10)
        return
    end
    local ok = false
    for k = 1, #vis do
        if vis[k] == PREP.cur then ok = true end
    end
    if not ok then PREP.cur = vis[1] end
    local y = 0
    for k = 1, #vis do
        local i = vis[k]
        local d = list[i]
        local c = PREP.cards[k]
        c.__idx = i
        c:Show()
        local on = (i == PREP.cur)
        c.__on = on
        if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(c, on and "hover" or "norm") end
        c.no:SetText(format("%02d", k))
        c.nm:SetText("《" .. d.name .. "》")
        c.lv:SetText(format(L["%d 级起"], d.lv))
        c.zone:SetText(d.zone or "")
        local st, stTxt
        if d.__t05 then
            st, stTxt = PrepT05CardState(side)
        else
            st = PREP.StateOf(d, side)
        end
        c.st:SetText(stTxt or PrepStateText(st))
        c.st:SetTextColor(_G.DF_NS.VisualComp.RGB(PrepStateColor(st)))
        if skin then
            skin.Select(c, on)
            if skin.IsActive() then
                skin.FitLabel(c.nm, PREP_W - 40 - 18 - c.st:GetStringWidth(), 14, 12)
                skin.FitLabel(c.zone, PREP_W - 32 - 18 - c.lv:GetStringWidth(), 14, 12)
            elseif c.__prepNative then
                local path, size, flags = c.nm:GetFont()
                if size ~= 14 then c.nm:SetFont(path, 14, flags or "") end
                path, size, flags = c.zone:GetFont()
                if size ~= 14 then c.zone:SetFont(path, 14, flags or "") end
                c.nm:SetWidth(146)
                c.zone:SetWidth(132)
            end
            c.__prepNative = skin.IsActive()
        end
        c:SetHeight(PREP_CARD_H)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", PREP.lc, "TOPLEFT", 0, -y)
        y = y + PREP_CARD_H + PREP_CARD_GAP
    end
    for k = #vis + 1, #(PREP.cards or {}) do
        PREP.cards[k].__idx = nil
        PREP.cards[k]:Hide()
    end
    PREP.lc:SetHeight(math.max(10, y - PREP_CARD_GAP))
    if PREP.SyncRangeL then PREP.SyncRangeL() end
    PREP.SetLeftV(PREP.lv or 0)
end

function PREP.BuildRight()
    if PREP.rs then return end
    local card = CreateFrame("Frame", nil, TT.page, "BackdropTemplate")
    Cardify(card, 0.03, true)
    card:SetPoint("TOPLEFT", TT.page, "TOPLEFT", PREP_DX, -PREP_BODY)
    card:SetPoint("BOTTOMRIGHT", TT.page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    card:EnableMouse(true)
    PREP.card = card

    local w = PREP_DW - PREP_PAD * 2
    local cw = w - PREP_STEP_INSET * 2
    local sc = CreateFrame("ScrollFrame", nil, card)
    sc:SetPoint("TOPLEFT", card, "TOPLEFT", PREP_PAD, -PREP_PAD)
    sc:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -PREP_PAD, PREP_PAD)
    sc:EnableMouseWheel(true)
    local ch = CreateFrame("Frame", nil, sc)
    ch:SetSize(w, 10)
    if sc.SetScrollChild then sc:SetScrollChild(ch) end
    PREP.rs, PREP.rc = sc, ch

    local track = CreateFrame("Frame", nil, card)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(track, 3, ns.hui.layer.L2)
    end
    track:SetWidth(7)
    track:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -PREP_PAD)
    track:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, PREP_PAD)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
        thumb.__hov = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L5)
        for _, t in ipairs(thumb.__hov) do t:Hide() end
        thumb:SetScript("OnEnter", function(self) for _, t in ipairs(self.__hov) do t:Show() end end)
        thumb:SetScript("OnLeave", function(self) for _, t in ipairs(self.__hov) do t:Hide() end end)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    thumb:Hide()
    track:Hide()
    PREP.track, PREP.thumb = track, thumb

    local function maxScroll()
        local mh = (ch.GetHeight and ch:GetHeight()) or 0
        local vh = (sc.GetHeight and sc:GetHeight()) or 0
        return math.max(0, mh - vh)
    end
    local function syncRange()
        if sc.UpdateScrollChildRect then pcall(sc.UpdateScrollChildRect, sc) end
    end
    local function setV(v)
        local ms = maxScroll()
        if v < 0 then v = 0 elseif v > ms then v = ms end
        syncRange()
        sc:SetVerticalScroll(v)
        local cur = sc:GetVerticalScroll()
        if type(cur) ~= "number" then cur = v end
        if v > 0 and cur < 1 and ms > 0 then
            pcall(sc.SetScrollChild, sc, ch)
            syncRange()
            sc:SetVerticalScroll(v)
            cur = sc:GetVerticalScroll()
            if type(cur) ~= "number" then cur = v end
        end
        if v > 0 and cur < 1 then
            ch:SetPoint("TOPLEFT", sc, "TOPLEFT", 0, v)
            cur = v
        end
        PREP.v = cur
        PREP.UpdateBar()
    end
    PREP.SyncRangeR = syncRange
    PREP.SetV = setV

    local function wheel(delta) setV((PREP.v or 0) - delta * 48) end
    PREP.RightWheel = wheel
    local function hookWheel(f)
        f:EnableMouseWheel(true)
        f:SetScript("OnMouseWheel", function(_, delta) wheel(delta) end)
    end
    hookWheel(card)
    hookWheel(ch)

    hookWheel(sc)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = PREP.v or 0
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local th = self:GetHeight()
            local span = (track:GetHeight() or 0) - th
            if span <= 0 then return end
            setV(sc0 + (cy0 - cy) / span * maxScroll())
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
    hookWheel(thumb)

    ch.title = MakeFS(ch, 18, C_WHITE, "LEFT")
    ch.title:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, -4)
    ch.title:SetWidth(w - 120)
    ch.title:SetWordWrap(false)

    if ns.hui and ns.hui.MakeSolidChip then
        ch.stChip = ns.hui.MakeSolidChip(ch, nil, ns.hui.ChipH(14) + 4)
        ch.stChip:SetPoint("TOPRIGHT", ch, "TOPRIGHT", 0, -4)
    end

    ch.rwLab = MakeFS(ch, 14, C_DIM, "LEFT")
    ch.rwLab:SetText(L["物品奖励"])
    ch.rw = {}
    for k = 1, 5 do
        local b = PrepMakeItem(ch, 22)
        hookWheel(b)
        b:Hide()
        ch.rw[k] = b
    end

    ch.kv = {}
    for k = 1, 3 do
        local f = MakeFS(ch, 14, C_TEXT, "LEFT")
        f:SetWidth(w)
        f:SetWordWrap(false)
        ch.kv[k] = f
    end

    ch.t05Btns = {}
    for i = 1, 4 do
        local bt = NewButton(ch, PREP_STAGE_NAME[i], 108, 24, 12)
        bt.__stage = i
        bt:SetPushedTextOffset(0, 0)
        bt:SetScript("OnClick", function(self)
            PREP.t05Stage = self.__stage
            PREP.Refresh()
            ns.PlaySound(1)
        end)
        bt:Hide()
        ch.t05Btns[i] = bt
    end

    ch.sec = MakeFS(ch, 14, C_GOLD, "LEFT")
    ch.sec:SetText(L["路线"])

    ch.jumpBtn = NewButton(ch, L["跳转到当前"], 92, 22, 12)
    ch.jumpBtn:SetPushedTextOffset(0, 0)
    ch.jumpBtn:SetScript("OnClick", function() PREP.JumpToCurrent() end)
    hookWheel(ch.jumpBtn)
    ch.jumpBtn:Hide()

    if coroutine.running and coroutine.running() then coroutine.yield() end
    ch.steps = {}
    for i = 1, 40 do
        local f = CreateFrame("Frame", nil, ch)
        f:SetSize(cw, PREP_STEP_H)
        PrepCardBG(f, 2, false)
        f.disc = f:CreateTexture(nil, "ARTWORK")
        f.disc:SetSize(14, 14)
        f.disc:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -11)
        f.mark = f:CreateTexture(nil, "OVERLAY")
        f.mark:SetAllPoints(f.disc)
        hookWheel(f)
        f.q = MakeFS(f, 14, C_WHITE, "LEFT")
        f.q:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -10)
        f.q:SetWidth(cw - 230)
        f.q:SetWordWrap(false)
        f.qid = MakeFS(f, 14, C_DIM, "LEFT")
        f.qid:SetWordWrap(false)
        f.lvl = MakeFS(f, 14, C_DIM, "LEFT")
        f.lvl:SetWordWrap(false)
        f.from = MakeFS(f, 14, C_TEXT, "LEFT")
        f.from:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -36)
        f.from:SetWidth(cw - 78)
        f.from:SetWordWrap(false)
        f.to = MakeFS(f, 14, C_TEXT, "LEFT")
        f.to:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -62)
        f.to:SetWidth(cw - 78)
        f.to:SetWordWrap(false)
        f.go = MakeFS(f, 14, C_DIM, "LEFT")
        f.go:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -88)
        f.go:SetWidth(cw - 46)
        f.go:SetWordWrap(true)
        f.mapS = PrepMapBtn(f)
        f.mapS:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -31)
        f.mapE = PrepMapBtn(f)
        f.mapE:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -57)
        f.rw = {}
        for k = 1, 2 do
            local b = PrepMakeItem(f, 22)
            hookWheel(b)
            b.nm:Hide()
            b:SetSize(22, 22)
            f.rw[k] = b
        end
        ch.steps[i] = f
        if coroutine.running and coroutine.running() then coroutine.yield() end
    end

    ch.note = MakeFS(ch, 14, C_DIM, "LEFT")
    ch.note:SetWidth(w)
    ch.note:SetWordWrap(true)
    if skin then
        skin.OnChange(function()
            if PREP.shown and TT.page:IsVisible() then PREP.Refresh() end
        end)
    end
end

function PREP.UpdateBar()
    local sc, ch, track, thumb = PREP.rs, PREP.rc, PREP.track, PREP.thumb
    if not (sc and ch and track and thumb) then return end
    local vh = (sc.GetHeight and sc:GetHeight()) or 0
    local mh = (ch.GetHeight and ch:GetHeight()) or 0
    if mh <= vh + 2 then
        track:Hide()
        thumb:Hide()
        return
    end
    track:Show()
    track:SetFrameLevel((PREP.card:GetFrameLevel() or 0) + 10)
    local th2 = (track:GetHeight() or 0) - 2
    local maxS = mh - vh
    local frac = math.min(1, math.max(0, (PREP.v or 0) / maxS))
    local th = math.max(24, th2 * vh / mh)
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (th2 - th))
    thumb:Show()
end

function PREP.PaintRight()
    PREP.ResolveSide()
    local side = PREP.side or "H"
    local list = PrepList(side)
    local d = list[PREP.cur] or list[1]
    local t05on = d and d.__t05
    if d and d.__t05 then
        local t = PrepT05Data(side)
        local cur = t and t[PREP.t05Stage or 1]
        if cur then
            d = cur
            local mine = ns.ClassPrepT05Rewards and ns.ClassPrepT05Rewards[PrepClassToken()]
            if mine then
                local mr = mine[PREP.t05Stage or 1]
                if mr then
                    d = {}
                    for k, v in pairs(cur) do d[k] = v end
                    d.rew = mr
                    d.rewA = mr
                end
            end
        end
    end
    if not d then return end
    local ch = PREP.rc
    local w = ch:GetWidth() or 1
    local cw = w - PREP_STEP_INSET * 2
    local native = skin and skin.IsActive()

    local hH, hA = false, false
    for i = 1, #(d.flow or {}) do
        local s = d.flow[i].s
        if s == "H" then hH = true elseif s == "A" then hA = true end
    end
    local both = hH and hA
    if t05on then both = true end
    local hasSide = false
    for i = 1, #(d.flow or {}) do
        if d.flow[i].s == side then hasSide = true break end
    end
    if both and not hasSide then
        side = (side == "H") and "A" or "H"
        PREP.side = side
    end

    PREP.PaintHeader(side, both)

    ch.title:SetText("《" .. d.name .. "》")
    local st = PREP.StateOf(d, side)
    if ch.stChip then
        ns.hui.PaintSolidChip(ch.stChip, PrepStateText(st), PREP_INK[st] or PREP_INK.todo, nil, 14)
    end

    local rw = (both and side == "A" and d.rewA) or d.rew or {}
    ch.rwLab:ClearAllPoints()
    ch.rwLab:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, -40)
    local labW = ch.rwLab:GetStringWidth()
    if type(labW) ~= "number" then labW = 56 end
    local rx = labW + 12
    local ry = -36
    for k = 1, 5 do
        local b = ch.rw[k]
        local id = rw[k]
        if id then
            PrepPlaceItem(b, id)
            local bw = b:GetWidth()
            if rx > labW + 12 and rx + bw > w then
                rx = labW + 12
                ry = ry - 26
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", ch, "TOPLEFT", rx, ry)
            rx = rx + bw + 12
        else
            b:Hide()
        end
    end
    local y = ry - 30

    local flow = {}
    for i = 1, #(d.flow or {}) do
        local f = d.flow[i]
        if (not both) or f.s == side then flow[#flow + 1] = f end
    end
    local istates = PrepFlowStates(flow)
    local curIdx
    for i = 1, #flow do
        if (istates[i] or "todo") ~= "done" then curIdx = i break end
    end
    PREP.curStep = curIdx
    PREP.stepTop = PREP.stepTop or {}
    local first = flow[1] or {}
    local last = flow[#flow] or {}
    local fac
    if both then
        fac = format("%s %d %s", (side == "H") and L["部落"] or L["联盟"], #flow, L["步"])
    elseif hH then fac = L["部落专属"]
    elseif hA then fac = L["联盟专属"]
    else fac = L["双阵营通用"] end

    local kv = ch.kv
    kv[1]:ClearAllPoints()
    kv[1]:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y)
    kv[1]:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r  " .. _G.DF_NS.VisualComp.Code("c8a95b") .. "%s|r " .. _G.DF_NS.VisualComp.Code("6b7484") .. "· %s|r"), L["起始"], first.f or "", first.fl or ""))
    kv[2]:ClearAllPoints()
    kv[2]:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y - 22)
    kv[2]:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r  " .. _G.DF_NS.VisualComp.Code("c8a95b") .. "%s|r " .. _G.DF_NS.VisualComp.Code("6b7484") .. "· %s|r"), L["结束"], last.t or "", last.tl or ""))
    kv[3]:ClearAllPoints()
    kv[3]:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y - 44)
    kv[3]:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r  " .. _G.DF_NS.VisualComp.Code("d8dce4") .. "%s · %s|r"), L["等级"], format(L["%d 级起"], d.lv), fac))
    if native then
        for i = 1, 3 do
            local line = kv[i]
            line:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y)
            line:SetWordWrap(true)
            y = y - math.max(22, math.ceil(line:GetStringHeight()) + 6)
        end
        y = y - 6
    else
        if ch.__prepNative then
            for i = 1, 3 do kv[i]:SetWordWrap(false) end
        end
        y = y - 72
    end
    ch.__prepNative = native

    for i = 1, 4 do
        local bt = ch.t05Btns and ch.t05Btns[i]
        if bt then
            if t05on then
                bt:ClearAllPoints()
                bt:SetPoint("TOPLEFT", ch, "TOPLEFT", (i - 1) * 114, y)
                SetButtonSelected(bt, i == (PREP.t05Stage or 1))
                bt:SetShown(true)
            else
                bt:SetShown(false)
            end
        end
    end
    if t05on then y = y - 30 end

    ch.sec:ClearAllPoints()
    ch.sec:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y)
    if ch.jumpBtn then
        ch.jumpBtn:ClearAllPoints()
        ch.jumpBtn:SetPoint("LEFT", ch.sec, "RIGHT", 12, 0)
        ch.jumpBtn:SetShown(curIdx ~= nil)
    end
    y = y - 26

    for i = 1, 40 do
        local f = ch.steps[i]
        local s = flow[i]
        if s and f then
            local ist = istates[i] or PrepQuestState(s.id)
            local mk = PREP_MARK[ist] and ist or "todo"
            local fill = PREP_FILL[mk] or PREP_FILL.todo
            local ink = PREP_MARK_INK[mk] or PREP_MARK_INK.todo
            f.disc:SetTexture(PREP_DISC)
            f.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(fill[1], fill[2], fill[3], 1))
            f.mark:SetTexture(PREP_MARK[mk])
            f.mark:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3], 1))
            local qt = "《" .. (s.q or "") .. "》"
            if native or f.__prepNative then
                f.q:SetWordWrap(native)
                f.q:SetWidth(native and (cw - 46) or (cw - 230))
                f.from:SetWordWrap(native)
                f.to:SetWordWrap(native)
            end
            f.q:SetText(qt)
            local qw = f.q:GetStringWidth()
            if type(qw) ~= "number" or qw <= 0 then qw = TextChars(qt) * 14 end
            if not native and qw > cw - 300 then qw = cw - 300 end
            local qid = "#" .. tostring(s.id or "")
            f.qid:SetText(qid)
            local qidw = f.qid:GetStringWidth()
            if type(qidw) ~= "number" or qidw <= 0 then qidw = #qid * 8 end
            local metaY = native and (10 + math.max(20, math.ceil(f.q:GetStringHeight()) + 5)) or 10
            local metaX = native and 34 or (34 + qw + 6)
            f.qid:ClearAllPoints()
            f.qid:SetPoint("TOPLEFT", f, "TOPLEFT", metaX, -metaY)
            f.qid:Show()
            local anc = f.qid
            if s.sl then
                f.lvl:SetText(format(L["%d 级可接"], s.sl))
                f.lvl:ClearAllPoints()
                f.lvl:SetPoint("TOPLEFT", f, "TOPLEFT", metaX + qidw + 10, -metaY - 1)
                f.lvl:Show()
                anc = f.lvl
            else
                f.lvl:Hide()
            end
            f.from:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r " .. _G.DF_NS.VisualComp.Code("c8a95b") .. "%s|r " .. _G.DF_NS.VisualComp.Code("6b7484") .. "· %s|r"), L["起始"], s.f or "", s.fl or ""))
            f.to:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r " .. _G.DF_NS.VisualComp.Code("c8a95b") .. "%s|r " .. _G.DF_NS.VisualComp.Code("6b7484") .. "· %s|r"), L["结束"], s.t or "", s.tl or ""))
            f.go:SetText(s.go or "")
            local chars = TextChars(s.go or "")
            local per = math.max(8, math.floor((cw - 48) / 14))
            local lines = math.max(1, math.ceil(chars / per))
            local h = 118 + (lines - 1) * 18
            if native or f.__prepNative then
                local fromY = metaY + 26
                local toY = fromY + (native and math.max(26, math.ceil(f.from:GetStringHeight()) + 6) or 26)
                local goY = toY + (native and math.max(26, math.ceil(f.to:GetStringHeight()) + 6) or 26)
                f.from:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -fromY)
                f.to:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -toY)
                f.mapS:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, 5 - fromY)
                f.mapE:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, 5 - toY)
                f.go:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -goY)
                if native then h = goY + math.max(16, math.ceil(f.go:GetStringHeight())) + 12 end
                f.__prepNative = native
            end
            f:SetHeight(h)
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", ch, "TOPLEFT", PREP_STEP_INSET, y)
            PREP.stepTop[i] = -y
            local rl = s.rw or {}
            for k = 1, 2 do
                local b = f.rw[k]
                if rl[k] then
                    PrepPlaceItem(b, rl[k])
                    b.nm:Hide()
                    b:SetSize(22, 22)
                    b:ClearAllPoints()
                    b:SetPoint("LEFT", anc, "RIGHT", 8 + (k - 1) * 26, 0)
                    b:Show()
                else
                    b:Hide()
                end
            end
            f.mapS.__npc, f.mapS.__loc = s.fn, s.floc
            f.mapE.__npc, f.mapE.__loc = s.tn, s.tloc
            f.mapS:SetShown(s.fn ~= nil or s.floc ~= nil)
            f.mapE:SetShown(s.tn ~= nil or s.tloc ~= nil)
            f:Show()
            SetStepGlow(f, i == curIdx)
            y = y - h - 8
        elseif f then
            f:Hide()
        end
        if s and (i % 4 == 0) and coroutine.running and coroutine.running() then coroutine.yield() end
    end

    ch.note:ClearAllPoints()
    ch.note:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, y - 6)
    local noteTxt = (both and side == "A" and d.noteA) or d.note or ""
    ch.note:SetText(noteTxt)
    local nh = ch.note:GetStringHeight()
    if type(nh) ~= "number" or nh < 14 then nh = 14 end
    y = y - 6 - nh

    ch:SetHeight(math.max(10, -y + PREP_PAD))
    if PREP.SyncRangeR then PREP.SyncRangeR() end
    PREP.UpdateBar()
end

function PREP.ResolveSide()
    local side = PREP.side or DB().prepSide
    if side ~= "H" and side ~= "A" then
        side = (DG.PlayerSide and DG.PlayerSide()) or "H"
        if side ~= "H" and side ~= "A" then side = "H" end
    end
    PREP.side = side
end

local prepWatch = CreateFrame("Frame")
prepWatch:RegisterEvent("QUEST_TURNED_IN")
prepWatch:RegisterEvent("QUEST_LOG_UPDATE")
local function schedulePrepRepaint()
    if not PREP.shown or PREP.__repaint then return end
    PREP.__repaint = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.15, function()
            PREP.__repaint = nil
            if PREP.shown and PREP.built then
                PREP.PaintCards()
                PREP.PaintRight()
                if PREP.SetV then PREP.SetV(PREP.v or 0) end
            end
        end)
    end
end
prepWatch:SetScript("OnEvent", function() schedulePrepRepaint() end)
if ns.BagBus and type(ns.BagBus.OnItemData) == "function" then
    ns.BagBus.OnItemData("TierUI.itemdata", schedulePrepRepaint)
else
    prepWatch:RegisterEvent("GET_ITEM_INFO_RECEIVED")
end

function PREP.JumpToCurrent()
    local idx = PREP.curStep
    if not idx then return end
    local top = PREP.stepTop and PREP.stepTop[idx]
    if top and PREP.SetV then PREP.SetV(math.max(0, top - 8)) end
    local f = PREP.rc and PREP.rc.steps and PREP.rc.steps[idx]
    if f then SetStepGlow(f, true) end
    if ns.PlaySound then ns.PlaySound(1) end
end

function PREP.Refresh()
    if not PREP.built then return end
    PREP.ResolveSide()
    PREP.PaintCards()
    PREP.PaintRight()
    if PREP.SetV then PREP.SetV(PREP.v or 0) end
end

function TT.HidePrep()
    if PREP.host then PREP.host:EnableMouseWheel(false) end
    for i = 1, #(PREP.cards or {}) do PREP.cards[i]:Hide() end
    if PREP.title then PREP.title:Hide() end
    if PREP.div then PREP.div:Hide() end
    if PREP.fac then
        for k = 1, #PREP.fac do PREP.fac[k]:Hide() end
    end
    if PREP.card then PREP.card:Hide() end
    if PREP.rs then PREP.rs:Hide() end
    if PREP.ls then PREP.ls:Hide() end
    if PREP.track then PREP.track:Hide() end
    if PREP.trackL then PREP.trackL:Hide() end
    PREP.shown = false
end

RenderPrep = function()
    if not PREP.built then
        PREP.BuildHeader()
        PREP.BuildLeftScroll()
        PREP.BuildCards()
        PREP.BuildRight()
        PREP.cur = PREP.cur or 1
        PREP.built = true
    end
    if PREP.host then PREP.host:EnableMouseWheel(true) end
    if PREP.title then PREP.title:Show() end
    if PREP.div then PREP.div:Show() end
    if PREP.card then PREP.card:Show() end
    if PREP.ls then PREP.ls:Show() end
    PREP.rs:Show()
    PREP.ResolveSide()
    if PREP.t05Stage == nil then
        local _, _, cur = PrepT05StageStates(PREP.side)
        PREP.t05Stage = (cur and cur > 0) and cur or 1
    end
    PREP.PaintCards()
    PREP.PaintRight()
    if PREP.SetV then PREP.SetV(PREP.v or 0) end
    PREP.shown = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.6, function()
            if PREP.shown and PREP.built then
                PREP.PaintCards()
                PREP.PaintRight()
                if PREP.SetV then PREP.SetV(PREP.v or 0) end
            end
        end)
    end
end

local function BuildSecTabs(page)
    G = EnsureCG()
    if not G then return end
    TT.secTabs = {}
    for i = 1, TT.SEC_TAB_MAX do
        local bt = NewButton(page, "", 60, TT.SEC_TAB_H, TT.TAB_FS)
        SetButtonSelected(bt, false, "tab")
        bt:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X + 8, -TT.SEC_TAB_Y)
        bt:SetScript("OnClick", function(self)
            if self.__secKey then
                DB().sec = self.__secKey
                RenderSpec()
                ns.PlaySound(1)
            end
        end)
        bt:Hide()
        TT.secTabs[i] = bt
    end
end

local function BuildCards(parent)
    TT.cards = {}
    local maxSpecs = 0
    for _, p in ipairs(T.pages) do
        for _, t in ipairs(p.tiers or {}) do
            local n = #(t.specs or {})
            if n > maxSpecs then maxSpecs = n end
        end
    end
    TT.GRID_ROWS = math.max(1, math.ceil(maxSpecs / TT.GRID_COLS))
    local gridW = TT.CARD_W - 2 * TT.LIST_PAD - TT.BADGE_W - 16
    local cellW = gridW / TT.GRID_COLS
    for i = 1, 5 do
        local card = CreateFrame("Frame", nil, parent)
        card:SetWidth(TT.CARD_W)
        Cardify(card, 0.03, true)
        local badge = CreateFrame("Frame", nil, card, "BackdropTemplate")
        badge:SetSize(TT.BADGE_W, TT.EMPTY_H)
        local badgeColor = { 1, 1, 1, 1 }
        local badgeRepaint
        if ns.hui and ns.hui.SkinPopup and ns.huiTheme == "hui" then
            ns.hui.SkinPopup(badge, 6, nil, badgeColor)
            local reps = badge.__huiRepaints
            if reps and #reps > 0 then
                badgeRepaint = function()
                    for _, fn in ipairs(reps) do pcall(fn) end
                end
            end
        else
            PatchBadge(badge)
        end
        if ns.ForeverSkin and ns.ForeverSkin.Register then
            ns.ForeverSkin.Register(badge, "card", { plain = true })
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(badge) end
        end
        local letter = MakeFS(badge, 18, TT.BADGE_TEXT, "CENTER")
        letter:SetAllPoints()
        local empty = MakeFS(card, 14, C_GREY, "LEFT")
        empty:SetText(L["本档为空"])
        local cells = {}
        for c = 1, TT.GRID_COLS * TT.GRID_ROWS do
            local cell = CreateFrame("Button", nil, card)
            cell:SetSize(cellW, TT.CELL_H)
            if ns.hui and ns.hui.BuildCapsule then
                cell.__own = ns.hui.BuildCapsule(cell, 4, ns.hui.layer.L2, 0, 2)
                cell.__hov = ns.hui.BuildCapsule(cell, 4, ns.hui.layer.L4, 0, 2)
                for _, t in ipairs(cell.__own) do t:Hide() end
                for _, t in ipairs(cell.__hov) do t:Hide() end
            else
                cell.bg = cell:CreateTexture(nil, "BACKGROUND")
                cell.bg:SetAllPoints()
                cell.bg:SetColorTexture(1, 1, 1, 0.05)
                cell.bg:Hide()
            end
            local ic = CreateFrame("Frame", nil, cell)
            ic:SetSize(TT.ICON, TT.ICON)
            ic:SetPoint("TOP", cell, "TOP", 0, 0)
            cell.icon = ic:CreateTexture(nil, "ARTWORK")
            cell.icon:SetAllPoints()
            cell.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(cell.icon) end
            cell.name = MakeFS(cell, 14, C_TEXT, "CENTER")
            cell.name:SetPoint("TOP", ic, "BOTTOM", 0, 0)
            cell.name:SetWordWrap(false)
            cell:RegisterForClicks("LeftButtonUp")
            cell:SetScript("OnEnter", function(self)
                PaintCell(self, self.own, true)
                CellTip(self)
            end)
            cell:SetScript("OnLeave", function(self)
                PaintCell(self, self.own, false)
                GameTooltip:Hide()
            end)
            cell:SetScript("OnClick", function(self)
                local cg = EnsureCG()
                if self.cls and self.spec and cg and cg.specs[self.cls] and cg.specs[self.cls][self.spec] then
                    TT.OpenSpec(self.cls, self.spec)
                end
            end)
            cells[c] = cell
        end
        TT.cards[i] = { frame = card, badge = badge, letter = letter, empty = empty, cells = cells, cellW = cellW, badgeColor = badgeColor, badgeRepaint = badgeRepaint }
    end
end

local function BuildNotes(parent)
    TT.factorTitle = MakeFS(parent, 14, C_WHITE, "LEFT")
    TT.factorTitle:SetText(L["排名依据"])
    TT.factorRows = {}
    for i = 1, 6 do
        local row = MakeFS(parent, 14, C_DIM, "LEFT")
        TT.factorRows[i] = row
    end
    TT.noteRows = {}
    for i = 1, 10 do
        local row = MakeFS(parent, 14, C_DIM, "LEFT")
        TT.noteRows[i] = row
    end
end

local function BuildSpecHero(page)
    G = EnsureCG()
    if not G then return end
    local topCard = CreateFrame("Frame", nil, page, "BackdropTemplate")
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(topCard, 6, nil, ns.hui.layer.L2)
        if ns.ForeverSkin then ns.ForeverSkin.Chamfer(topCard,6) end
    else
        topCard:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        topCard:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.086, 0.102, 0.133, 1))
        topCard:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    topCard:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -TT.TOPCARD_TOP)
    topCard:SetSize(TT.RIGHT_W, TT.TOPCARD_H)
    topCard:Hide()
    TT.specTopCard = topCard

    local art = CreateFrame("Frame", nil, topCard)
    art:SetAllPoints(topCard)
    local AW, AH = TT.RIGHT_W, TT.TOPCARD_H
    local A = TT.SPEC_ART_RATIO
    local s = math.max(AW / A, AH)
    local artW, artH = A * s, s
    local ox, oy = (AW - artW) / 2, (AH - artH) / 2
    local artTex = art:CreateTexture(nil, "BACKGROUND", nil, 2)
    artTex:SetAlpha(TT.SPEC_ART_ALPHA)
    artTex:SetPoint("TOPLEFT", art, "TOPLEFT", 0, 0)
    artTex:SetSize(AW, AH)
    artTex:SetTexCoord(-ox / artW, (AW - ox) / artW, -oy / artH, (AH - oy) / artH)
    artTex:Hide()
    TT.specArt, TT.specArtTex = art, artTex

    local hero = CreateFrame("Frame", nil, page)
    hero:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X + TT.INSET, -TT.HERO_ICON_Y)
    hero:SetSize(TT.RIGHT_W - 2 * TT.INSET, TT.HERO_H)
    hero:Hide()
    TT.hero = hero

    local iconFrame = CreateFrame("Frame", nil, hero)
    iconFrame:SetSize(TT.SPEC_ICON, TT.SPEC_ICON)
    iconFrame:SetPoint("TOPLEFT", hero, "TOPLEFT", 0, -(TT.HERO_H - TT.SPEC_ICON) / 2)
    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(icon) end
    TT.heroIcon = icon

    local tx = TT.SPEC_ICON + 10
    local title = MakeFS(hero, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", hero, "TOPLEFT", tx, -2)
    TT.specTitle = title

    local meta = MakeFS(page, 14, C_GREY, "LEFT")
    meta:SetPoint("RIGHT", page, "TOPRIGHT", -(TT.EDGE + TT.INSET), -TT.SPEC_META_Y)
    TT.specMeta = meta

    local grade = DG.MakeBadge(hero, ns.hui and ns.hui.layer.L3)
    grade:SetPoint("LEFT", title, "RIGHT", 8, 0)
    grade:Hide()
    TT.heroGrade = grade

    local sep = topCard:CreateTexture(nil, "ARTWORK")
    sep:SetHeight(1)
    sep:SetColorTexture(1, 1, 1, 0.08)
    sep:SetPoint("TOPLEFT", topCard, "TOPLEFT", TT.INSET, -(TT.MODE_Y - TT.TOPCARD_TOP - 4))
    sep:SetWidth(TT.RIGHT_W - 2 * TT.INSET)
    TT.topSep = sep
end

local UpdateScrollUI, CullScrollContent, TierWheel

local function BuildSpecPool(parent)
    G = EnsureCG()
    if not G then return end
    local child = TT.child

    TT.scCards = {}
    for i = 1, TT.CARD_MAX do
        if i % 2 == 0 then coroutine.yield() end
        local fr = CreateFrame("Frame", nil, child)
        fr:SetWidth(TT.FULL_W)
        if ns.ForeverSkin then
            ns.ForeverSkin.Register(fr, "card", { plain = true })
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(fr) end
        end
        fr:Hide()
        local title = MakeFS(fr, 14, C_WHITE, "LEFT")
        title:SetPoint("TOPLEFT", fr, "TOPLEFT", TT.CARD_PAD, -TT.CARD_PAD)
        local divider = fr:CreateTexture(nil, "ARTWORK")
        divider:SetWidth(1)
        divider:SetColorTexture(1, 1, 1, 0.1)
        divider:Hide()
        if TT.scCards then TT.scCards[i] = { frame = fr, title = title, divider = divider, n = 0, H = 0 } end
    end

    TT.rowPool = {}
    for i = 1, TT.ROW_MAX do
        if i % 4 == 0 then coroutine.yield() end
        local fs = MakeFS(TT.rowHost, 14, C_TEXT, "LEFT")
        fs:SetWordWrap(true)
        fs:Hide()
        if fs.EnableHyperlinks then
            fs:EnableHyperlinks()
        elseif fs.SetHyperlinksEnabled then
            fs:SetHyperlinksEnabled(true)
        end
        TT.rowPool[i] = fs
    end

    TT.segPool = {}
    TT.spellPool = {}
    TT.iconPool = {}
    TT.__segs = 0
    TT.__spells = 0
    TT.__icons = 0
    TT.meas = MakeFS(TT.rowHost, 14, C_TEXT, "LEFT")
    TT.meas:SetWordWrap(false)
    TT.meas:Hide()

    TT.chipPool = {}
    for i = 1, TT.CHIP_MAX do
        local cf = CreateFrame("Frame", nil, child)
        cf:SetHeight(TT.CHIP_H)
        cf:Hide()
        SkinChip(cf)
        if ns.ForeverSkin and ns.ForeverSkin.Register then
            ns.ForeverSkin.Register(cf, "card", { plain = true })
            if ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(cf) end
        end
        local cfs = MakeFS(cf, 14, C_TEXT, "CENTER")
        cfs:SetPoint("CENTER", cf, "CENTER", 0, 0)
        TT.chipPool[i] = { frame = cf, fs = cfs }
    end

    local topLvl = 0
    for i = 1, TT.CARD_MAX do
        local lv = TT.scCards[i] and TT.scCards[i].frame:GetFrameLevel() or 0
        if lv > topLvl then topLvl = lv end
    end
    TT.rowHost:SetFrameLevel(topLvl + 1)

    local fr = child
    fr:EnableMouse(true)
    if fr.SetHyperlinksEnabled then
        fr:SetHyperlinksEnabled(true)
    end
    fr:SetScript("OnHyperlinkEnter", HyperTip)
    fr:SetScript("OnHyperlinkLeave", function() GameTooltip:Hide() end)
    fr:SetScript("OnMouseWheel", function(_, delta)
        TierWheel(delta)
    end)
end

local function TakeSpecCard()
    TT.__cards = (TT.__cards or 0) + 1
    return TT.scCards[TT.__cards]
end

local function Elide()
    local card = TT.__cur
    if not card or not card.lastFS or card.elided then return end
    card.elided = true
    local fs = card.lastFS
    local txt = fs.GetText and fs:GetText()
    if type(txt) ~= "string" then txt = "" end
    if string.sub(txt, -3) ~= "…" then
        fs:SetText(txt .. "…")
    end
    local nh = FSHeight(fs)
    local d = nh - (card.lastH or 0)
    if d > 0.01 then
        card.elideDelta = (card.elideDelta or 0) + d
    end
    card.lastH = nh
end

local function TakeRowFS()
    TT.__rows = (TT.__rows or 0) + 1
    local fs = TT.rowPool[TT.__rows]
    if not fs then
        TT.__overflow = (TT.__overflow or 0) + 1
        Elide()
        return nil
    end
    return fs
end

local function TakeSpecChip()
    TT.__chips = (TT.__chips or 0) + 1
    return TT.chipPool[TT.__chips]
end

local function FlowMeasure(text, size)
    SetFont(TT.meas, size)
    TT.meas:SetText(text)
    return (TT.meas.GetStringWidth and TT.meas:GetStringWidth()) or 0
end

local function UChars(s)
    local i, n = 1, #s
    return function()
        if i > n then return nil end
        local b = s:byte(i)
        local l = 1
        if b >= 240 then l = 4 elseif b >= 224 then l = 3 elseif b >= 192 then l = 2 end
        local ch = s:sub(i, i + l - 1)
        i = i + l
        return ch
    end
end

local function TakeSeg()
    TT.__segs = (TT.__segs or 0) + 1
    local fs = TT.segPool[TT.__segs]
    if not fs then
        fs = MakeFS(TT.rowHost, 14, C_TEXT, "LEFT")
        fs:SetWordWrap(false)
        TT.segPool[TT.__segs] = fs
    end
    return fs
end

local function TakeSpellBtn()
    TT.__spells = (TT.__spells or 0) + 1
    local b = TT.spellPool[TT.__spells]
    if not b then
        b = CreateFrame("Button", nil, TT.rowHost)
        b:SetHeight(18)
        b:EnableMouse(true)
        b:SetFrameLevel(20)
        b:SetScript("OnEnter", function(self)
            if not self.__id then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            local ok = pcall(GameTooltip.SetSpellByID, GameTooltip, self.__id)
            if not ok or (GameTooltip.NumLines and GameTooltip:NumLines() == 0) then
                pcall(GameTooltip.SetHyperlink, GameTooltip, "spell:" .. tostring(self.__id))
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        TT.spellPool[TT.__spells] = b
    end
    return b
end

local function TakeIcon()
    TT.__icons = (TT.__icons or 0) + 1
    local tx = TT.iconPool[TT.__icons]
    if not tx then
        tx = TT.rowHost:CreateTexture(nil, "ARTWORK")
        TT.iconPool[TT.__icons] = tx
    end
    return tx
end

local function RichFlow(text, size, color, x, y, w)
    local card = TT.__cur
    if not card or not TT.meas then return nil end
    text = tostring(text or "")
    text = text:gsub("|l|", "\n")
    local units = {}
    local pos = 1
    while true do
        local s, e, id = text:find("|s(%d+)|", pos)
        if not s then
            for ch in UChars(text:sub(pos)) do units[#units + 1] = { ch = ch } end
            break
        end
        if s > pos then
            for ch in UChars(text:sub(pos, s - 1)) do units[#units + 1] = { ch = ch } end
        end
        units[#units + 1] = { sp = tonumber(id) }
        pos = e + 1
    end
    local lineH = size + 4
    local ICON = size
    local GAP = 2
    local cy = y
    local segs = {}
    local function lineW()
        local s = 0
        for i = 1, #segs do s = s + segs[i].w + 2 end
        return s
    end
    local function flush()
        local lx = x
        for _, sg in ipairs(segs) do
            if sg.kind == "t" then
                local fs = TakeSeg()
                if fs then
                    SetFont(fs, size)
                    fs:SetWidth((FlowMeasure(sg.text, size)) + 4)
                    fs:SetText(sg.text)
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
                    fs:Show()
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", card.frame, "TOPLEFT", lx, cy)
                    fs.__cgen = TT.__renderGen
                end
            else
                local nameW = FlowMeasure(sg.name, size)
                local fs = TakeSeg()
                if fs then
                    SetFont(fs, size)
                    fs:SetWidth(nameW + 4)
                    fs:SetText(sg.name)
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.44, 0.72, 1))
                    fs:Show()
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", card.frame, "TOPLEFT", lx + ICON + GAP, cy)
                    fs.__cgen = TT.__renderGen
                end
                local tex = SpellTex(sg.id)
                local ic = TakeIcon()
                if ic then
                    if tex then
                        ic:SetTexture(tex)
                        ic:SetSize(ICON, ICON)
                        ic:ClearAllPoints()
                        if fs then
                            ic:SetPoint("RIGHT", fs, "LEFT", -GAP, 0)
                        else
                            ic:SetPoint("TOPLEFT", card.frame, "TOPLEFT", lx, cy)
                        end
                        ic:Show()
                    else
                        ic:Hide()
                    end
                end
                local b = TakeSpellBtn()
                if b then
                    b.__id = sg.id
                    b:SetWidth(sg.w)
                    b:SetHeight(size + 4)
                    b:Show()
                    b:ClearAllPoints()
                    b:SetPoint("TOPLEFT", card.frame, "TOPLEFT", lx, cy)
                end
            end
            lx = lx + sg.w + 2
        end
        segs = {}
        cy = cy - lineH
    end
    for _, u in ipairs(units) do
        if u.ch == "\n" then
            if #segs > 0 then flush() else cy = cy - lineH end
        elseif u.sp then
            local nm = SpellName(u.sp) or tostring(u.sp)
            local uw = ICON + GAP + FlowMeasure(nm, size) + 2
            if lineW() + uw > w and #segs > 0 then flush() end
            segs[#segs + 1] = { kind = "s", id = u.sp, name = nm, w = uw }
        else
            local last = segs[#segs]
            if last and last.kind == "t" then
                local nt = last.text .. u.ch
                local nw = FlowMeasure(nt, size)
                if lineW() - last.w + nw > w and #segs > 0 then
                    flush()
                    last = nil
                end
                if last and last.kind == "t" then
                    last.text = nt
                    last.w = nw
                else
                    local cw = FlowMeasure(u.ch, size)
                    segs[#segs + 1] = { kind = "t", text = u.ch, w = cw }
                end
            else
                local cw = FlowMeasure(u.ch, size)
                segs[#segs + 1] = { kind = "t", text = u.ch, w = cw }
            end
        end
    end
    if #segs > 0 then flush() end
    card.lastFS = nil
    card.lastH = y - cy
    return y - cy
end

local function PutRow(text, size, color, x, y, w)
    if type(text) == "string" and string.find(text, "|s", 1, true)
        and not string.find(text, "|c", 1, true)
        and not string.find(text, "|T", 1, true)
        and not string.find(text, "|H", 1, true) then
        local fh = RichFlow(text, size, color, x, y, w)
        if fh then return fh end
    end
    local card = TT.__cur
    local fs = TakeRowFS()
    if not fs then return nil end
    card.n = card.n + 1
    SetFont(fs, size)
    fs:SetWidth(w)
    fs:SetText(Prep(text))
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
    fs:Show()
    local h = FSHeight(fs)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", card.frame, "TOPLEFT", x, y)
    fs.__cy, fs.__ch = -y, h
    fs.__cgen = TT.__renderGen
    card.lastFS = fs
    card.lastH = h
    return h
end

local function AddRow(text, size, color, indent, gap, w)
    local w2 = w or (TT.__innerW - (indent or 0))
    local h = PutRow(text, size, color, TT.CARD_PAD + (indent or 0), TT.__cy, w2)
    if not h then return false end
    TT.__cy = TT.__cy - h - (gap or TT.HELP_ROW)
    return true
end

local function AddPair(goods, bads, innerW)
    local card = TT.__cur
    local gap = TT.PAIR_GAP
    local colW = math.floor((innerW - (gap * 2 + 1)) / 2)
    local leftX = TT.CARD_PAD
    local lineX = TT.CARD_PAD + colW + gap
    local rightX = lineX + 1 + gap
    local startY = TT.__cy
    local ly, ry = startY, startY
    for _, item in ipairs(goods) do
        local h = PutRow(item, 14, TT.GOOD, leftX, ly, colW)
        if not h then break end
        ly = ly - h - TT.HELP_ROW
    end
    for _, item in ipairs(bads) do
        local h = PutRow(item, 14, TT.BAD, rightX, ry, colW)
        if not h then break end
        ry = ry - h - TT.HELP_ROW
    end
    local bot = math.max(ly, ry)
    card.pairLineX = lineX
    card.pairBot = bot
    card.divider:ClearAllPoints()
    card.divider:SetPoint("TOPLEFT", card.frame, "TOPLEFT", lineX, startY - 1)
    card.divider:SetPoint("BOTTOMLEFT", card.frame, "TOPLEFT", lineX, bot + 5)
    card.divider:Show()
    card.divider.__cy = -(bot + 5)
    card.divider.__ch = (bot - startY) + 6
    card.divider.__cgen = TT.__renderGen
    TT.__cy = bot - TT.SPEC_GAP
end

local function AddRaces(items, innerW)
    local card = TT.__cur
    local groups = {}
    local seen = {}
    local order = {}
    for _, r in ipairs(items) do
        local name = r.race or r.name or ""
        local side = r.side or "both"
        if not groups[side] then
            groups[side] = {}
            seen[side] = true
            order[#order + 1] = side
        end
        groups[side][#groups[side] + 1] = { name = name, mark = r.mark }
    end
    local seq = {}
    for _, s in ipairs(TT.RACE_ORDER) do
        if groups[s] then seq[#seq + 1] = s end
    end
    for _, s in ipairs(order) do
        if not (s == "alliance" or s == "horde" or s == "both") then seq[#seq + 1] = s end
    end
    for _, side in ipairs(seq) do
        local label = TT.RACE_SIDE[side] or side
        local rowY = TT.__cy
        local lfs = TakeRowFS()
        if not lfs then break end
        card.n = card.n + 1
        SetFont(lfs, 14)
        lfs:SetWidth(innerW)
        lfs:SetText(label)
        lfs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
        local lw = tonumber(lfs:GetStringWidth()) or 30
        lfs:ClearAllPoints()
        lfs:SetPoint("TOPLEFT", card.frame, "TOPLEFT", TT.CARD_PAD, rowY)
        lfs:Show()
        card.lastFS = lfs
        card.lastH = FSHeight(lfs)
        lfs.__cy, lfs.__ch = -rowY, card.lastH
        lfs.__cgen = TT.__renderGen
        local cx = TT.CARD_PAD + lw + TT.CHIP_GAP
        local cy2 = rowY
        for _, item in ipairs(groups[side]) do
            local chip = TakeSpecChip()
            if not chip then break end
            local text = ((item.mark == "star") and "★" or "") .. item.name
            local cfs = chip.fs
            cfs:SetText(text)
            chip.frame:Show()
            local tw = tonumber(cfs:GetStringWidth()) or 30
            local cw = math.max(24, tw + 12)
            if cx + cw > TT.CARD_PAD + innerW then
                cx = TT.CARD_PAD
                cy2 = cy2 - TT.CHIP_H - TT.HELP_ROW
            end
            chip.frame:SetWidth(cw)
            chip.frame:ClearAllPoints()
            chip.frame:SetPoint("TOPLEFT", card.frame, "TOPLEFT", cx, cy2)
            chip.frame.__cy, chip.frame.__ch = -cy2, TT.CHIP_H
            chip.frame.__cgen = TT.__renderGen
            cx = cx + cw + TT.CHIP_GAP
        end
        TT.__cy = cy2 - TT.CHIP_H - TT.HELP_HEAD
    end
end

local function SectionSpan(sec)
    local hasGood, hasBad = false, false
    for _, e in ipairs(sec.flow or {}) do
        if e.t == "good" and e.v and #e.v > 0 then hasGood = true end
        if e.t == "bad" and e.v and #e.v > 0 then hasBad = true end
    end
    if hasGood and hasBad then return TT.SPAN_FULL end
    for _, e in ipairs(sec.flow or {}) do
        if e.t == "tb" or e.t == "races" then return TT.SPAN_FULL end
    end
    return 1
end

local function SectionHas(sec)
    for _, e in ipairs(sec.flow or {}) do
        local t = e.t
        if t == "p" or t == "h4" then
            if type(e.v) == "string" and e.v ~= "" then return true end
        elseif e.v and #e.v > 0 then
            return true
        end
    end
    return false
end

local function SpecSectionKeys(data)
    local have = {}
    for _, sec in ipairs(data.sections or {}) do
        local k = sec.key
        if k and TT.SEC_TITLE[k] and SectionHas(sec) then have[k] = true end
    end
    local keys = {}
    for _, k in ipairs(TT.SEC_ORDER) do
        if have[k] then keys[#keys + 1] = k end
    end
    return keys
end

local function SecTabWidth(bt, text)
    bt:SetWidth(TT.RIGHT_W)
    bt:SetText(text)
    local fs = bt.GetFontString and bt:GetFontString()
    local n
    if fs and fs.GetStringWidth then n = tonumber(fs:GetStringWidth()) end
    if not n or n <= 0 then n = TextChars(text) * TT.TAB_FS end
    return n
end

local function PaintSecTabs(data)
    local db = DB()
    local keys = SpecSectionKeys(data)
    local tabs = TT.secTabs
    if not tabs then return keys end
    local n = #keys
    if n > 0 then
        local found = false
        for _, k in ipairs(keys) do
            if k == db.sec then found = true break end
        end
        if not found then db.sec = keys[1] end
    end
    local sel = n > 0 and db.sec or nil
    local maxW = n > 0 and math.floor((TT.RIGHT_W - (n - 1) * TT.SEC_TAB_STEP) / n) or 48
    local x = 0
    for i = 1, TT.SEC_TAB_MAX do
        local bt = tabs[i]
        if bt and i <= n then
            local key = keys[i]
            local w = SecTabWidth(bt, TT.SEC_TITLE[key] or key)
            w = math.max(48, math.min(w + TT.SEC_TAB_PAD, maxW))
            bt:SetWidth(w)
            bt:ClearAllPoints()
            bt:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.RIGHT_X + 8 + x, -TT.SEC_TAB_Y)
            x = x + w + TT.SEC_TAB_STEP
            bt.__secKey = key
            local on = (key == sel)
            SetButtonSelected(bt, on, "tab")
            bt.__sel = on and true or false
            bt:Show()
        elseif bt then
            bt.__sel = false
            bt:Hide()
        end
    end
    return keys
end

local function BuildSpecCard(sec)
    local card = TakeSpecCard()
    if not card then return nil end
    local span = TT.SPAN_FULL
    local w = TT.FULL_W
    local innerW = TT.INNER_FULL_W
    card.frame:SetWidth(w)
    card.frame:Show()
    card.divider:Hide()
    card.title:Hide()
    card.n = 0
    card.lastFS = nil
    card.lastH = 0
    card.elided = false
    card.elideDelta = 0
    card.pairLineX = nil
    card.pairBot = nil

    TT.__cur = card
    TT.__innerW = innerW
    TT.__cy = -TT.CARD_PAD

    local goods, bads = {}, {}
    for _, e in ipairs(sec.flow or {}) do
        if e.t == "good" then
            for _, item in ipairs(e.v or {}) do goods[#goods + 1] = item end
        elseif e.t == "bad" then
            for _, item in ipairs(e.v or {}) do bads[#bads + 1] = item end
        end
    end
    local pair = (#goods > 0) and (#bads > 0)
    local pairDone = false

    for _, e in ipairs(sec.flow or {}) do
        local t = e.t
        if t == "good" or t == "bad" then
            if not pairDone then
                pairDone = true
                if pair then
                    AddPair(goods, bads, innerW)
                else
                    local items = (#goods > 0) and goods or bads
                    for _, item in ipairs(items) do
                        if not AddRow(item, 14, C_TEXT, 0, TT.CHIP_GAP, TT.SEC_TEXT_W) then break end
                    end
                end
            end
        elseif t == "tb" then
            for _, cells in ipairs(e.v or {}) do
                if type(cells) == "table" then
                    local label = tostring(cells[1] or "")
                    local rest = {}
                    for i = 2, #cells do
                        local cc = cells[i]
                        if cc ~= nil and cc ~= "" then rest[#rest + 1] = tostring(cc) end
                    end
                    local body = table.concat(rest, "　")
                    if label ~= "" then
                        if not AddRow(label, 14, C_GOLD, 0, body ~= "" and 3 or 9) then break end
                    end
                    if body ~= "" then
                        if not AddRow(body, 14, C_TEXT, 0, 9) then break end
                    end
                end
            end
        elseif t == "ul" then
            for _, it in ipairs(e.v or {}) do
                local term, txt = it.term or "", it.text or ""
                if txt ~= "" then
                    if term ~= "" then
                        if not AddRow(term, 14, C_GOLD, 0, 3, TT.SEC_TEXT_W) then break end
                    end
                    if not AddRow(txt, 14, C_TEXT, 0, 6, TT.SEC_TEXT_W) then break end
                elseif term ~= "" then
                    if not AddRow(term, 14, C_GOLD, 0, 6, TT.SEC_TEXT_W) then break end
                end
            end
        elseif t == "races" then
            AddRaces(e.v or {}, innerW)
        elseif t == "h4" then
            TT.__cy = TT.__cy - TT.HELP_HEAD
            if not AddRow(e.v, 14, C_WHITE, 0, 8, TT.SEC_TEXT_W) then break end
        else
            if type(e.v) == "string" and e.v ~= "" then
                if not AddRow(e.v, 14, C_TEXT, 0, 6, TT.SEC_TEXT_W) then break end
            end
        end
    end

    if (card.elideDelta or 0) > 0.01 then
        TT.__cy = TT.__cy - card.elideDelta
        if card.pairLineX and card.pairBot and card.divider:IsShown() then
            card.divider:SetPoint("BOTTOMLEFT", card.frame, "TOPLEFT",
                card.pairLineX, card.pairBot - card.elideDelta + 5)
        end
    end
    card.H = -TT.__cy + TT.CARD_PAD
    card.frame:SetHeight(card.H)
    return { card = card, span = span }
end

TT.PaintHeader = function()
    if TT.specTopCard then TT.specTopCard:Show() end
    if TT.topSep then TT.topSep:Show() end
    G = EnsureCG()
    if not G then return nil end
    local db = DB()
    local cls = db.cls or TT.CLASS_ORDER[1]
    local rec = G.specs[cls]
    if not rec then
        for _, c in ipairs(TT.CLASS_ORDER) do
            if G.specs[c] then cls = c rec = G.specs[c] break end
        end
        if not rec then return nil end
    end
    local spec = db.spec
    if not spec or not rec[spec] then
        local list = T.specs and T.specs[cls]
        if list then
            for _, sp in ipairs(list) do
                if rec[sp.key] then spec = sp.key break end
            end
        end
        if not spec or not rec[spec] then
            spec = next(rec)
        end
    end
    db.cls, db.spec = cls, spec
    local data = rec[spec]
    local spRec = SpecRec(cls, spec)

    local cr, cg, cb = ClassColor(cls)
    TT.specTitle:SetText(ClassName(cls) .. " · " .. (spRec and spRec.name or spec))
    TT.specTitle:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
    TT.specMeta:SetText("")
    TT.specMeta:Hide()
    SetIcon(TT.heroIcon, spRec and spRec.icon)
    local gk, pk = SpecGrade(cls, spec)
    if gk then
        local gc = TT.COLOR[gk] or TT.COLOR.D
        local txt = format(L["%s级 · %s"], gk, TT.PAGE_NAME[pk] or "")
        TT.heroGrade.lab:SetText(txt)
        local w = (TT.heroGrade.lab:GetStringWidth() or 20) + DG.Q_BADGE_PAD * 2
        if w < DG.Q_BADGE_MIN_W then w = DG.Q_BADGE_MIN_W end
        if ns.hui and ns.hui.PaintSolidChip and TT.heroGrade.__chipFill then
            ns.hui.PaintSolidChip(TT.heroGrade, txt, gc, w)
        else
            if DG.BadgeTint then DG.BadgeTint(TT.heroGrade, gc) end
            TT.heroGrade:SetWidth(w)
        end
        TT.heroGrade:Show()
    else
        TT.heroGrade:Hide()
    end
    TT.hero:Show()
    if TT.specArtTex then
        local artName = (TT.SPEC_ART[cls] or {})[spec]
        local ok, r = false, nil
        if artName then
            ok, r = pcall(TT.specArtTex.SetTexture, TT.specArtTex,
                          TT.SPEC_ART_DIR .. artName .. TT.SPEC_ART_SUFFIX)
        end
        if ok and r ~= false then
            TT.specArtTex:Show()
        else
            TT.specArtTex:Hide()
        end
    end
    return cls, spec, data
end

RenderSpec = function()
    TT.__renderGen = (TT.__renderGen or 0) + 1
    local cls, spec, data = TT.PaintHeader()
    if ns.TalentTabUI then ns.TalentTabUI.Hide() end
    if ns.LegendaryUI and ns.LegendaryUI.Hide then ns.LegendaryUI.Hide() end
    if ns.BiomeUI and ns.BiomeUI.Hide then ns.BiomeUI.Hide() end
    if TT.specEmpty then TT.specEmpty:Hide() end
    if not data then return end
    local db = DB()

    TT.__rows = 0
    TT.__cards = 0
    TT.__chips = 0
    TT.__overflow = 0
    TT.__segs = 0
    TT.__spells = 0
    TT.__icons = 0
    if TT.segPool then for i = 1, #TT.segPool do TT.segPool[i]:Hide() end end
    if TT.spellPool then for i = 1, #TT.spellPool do TT.spellPool[i]:Hide() end end
    if TT.iconPool then for i = 1, #TT.iconPool do TT.iconPool[i]:Hide() end end

    local keys = PaintSecTabs(data)

    if #keys == 0 then
        TT.curSec = nil
        TT.HideSpecContent()
        if not TT.specEmpty then
            local ef = CreateFrame("Frame", nil, TT.child)
            ef:SetPoint("TOPLEFT", TT.child, "TOPLEFT", TT.OUTER_PAD, 0)
            ef:SetPoint("TOPRIGHT", TT.child, "TOPRIGHT", -TT.OUTER_PAD, 0)
            ef:SetHeight(TT.SPEC_EMPTY_H - TT.SPEC_GAP)
            ef:SetFrameLevel((TT.child:GetFrameLevel() or 1) + 1)
            ef.main = MakeFS(ef, 16, C_TEXT, "CENTER")
            ef.main:SetPoint("TOP", ef, "TOP", 0, -18)
            ef.main:SetText(L["待补充"])
            ef.sub = MakeFS(ef, 14, C_GREY, "CENTER")
            ef.sub:SetPoint("TOP", ef.main, "BOTTOM", 0, -10)
            ef.sub:SetText(L["该专精暂无攻略内容"])
            TT.specEmpty = ef
        end
        TT.specEmpty:Show()
        TT.child:SetHeight(TT.SPEC_EMPTY_H)
        TT.scroll:SetVerticalScroll(0)
        TT.overflowed = false
        return
    end

    local plan
    for _, sec in ipairs(data.sections or {}) do
        if sec.key == db.sec and TT.SEC_TITLE[sec.key] and SectionHas(sec) then
            plan = BuildSpecCard(sec)
            break
        end
    end

    for i = (TT.__cards or 0) + 1, TT.CARD_MAX do
        TT.scCards[i].frame:Hide()
        TT.scCards[i].divider:Hide()
    end
    for i = (TT.__rows or 0) + 1, TT.ROW_MAX do TT.rowPool[i]:Hide() end
    for i = (TT.__chips or 0) + 1, TT.CHIP_MAX do TT.chipPool[i].frame:Hide() end

    TT.curSec = db.sec
    if plan then
        local card = plan.card
        card.frame:ClearAllPoints()
        card.frame:SetPoint("TOPLEFT", TT.child, "TOPLEFT", TT.OUTER_PAD, 0)
        TT.child:SetHeight(card.H + TT.SPEC_GAP)
    else
        TT.child:SetHeight(TT.SPEC_GAP)
    end
    TT.__v = 0
    TT.child:SetPoint("TOPLEFT", TT.scroll, "TOPLEFT", 0, 0)
    CullScrollContent()
    TT.overflowed = (TT.__overflow or 0) > 0
end

local function BuildScroll(page)
    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:EnableMouseWheel(true)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -TT.BODY_TOP)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT",
                    -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        TierWheel(delta)
    end)
    scroll:SetScript("OnVerticalScroll", function()
        CullScrollContent()
    end)
    local track = CreateFrame("Frame", nil, scroll, "BackdropTemplate")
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
    track:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 7, 0)
    track:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 7, 0)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    if ns.hui and ns.hui.BuildCapsule then
        ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L4)
        thumb.__hov = ns.hui.BuildCapsule(thumb, 2, ns.hui.layer.L5)
        for _, t in ipairs(thumb.__hov) do t:Hide() end
        thumb:SetScript("OnEnter", function(self)
            for _, t in ipairs(self.__hov) do t:Show() end
        end)
        thumb:SetScript("OnLeave", function(self)
            for _, t in ipairs(self.__hov) do t:Hide() end
        end)
    else
        local tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints()
        tx:SetColorTexture(1, 1, 1, 0.30)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    thumb:Hide()
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = TT.__v or 0
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = track:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = TT.child:GetHeight() - TT.scroll:GetHeight()
            TT.__v = math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll))
            TT.child:SetPoint("TOPLEFT", TT.scroll, "TOPLEFT", 0, TT.__v)
            CullScrollContent()
            UpdateScrollUI()
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
    TT.sbarTrack, TT.sbarThumb = track, thumb
    local child = CreateFrame("Frame", nil, page)
    child:SetSize(TT.FULL_W + 2 * TT.OUTER_PAD, 10)
    child:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
    if scroll.SetScrollChild then scroll:SetScrollChild(child) end
    TT.scroll, TT.child = scroll, child
end

CullScrollContent = function()
    local scroll = TT.scroll
    if not scroll then return end
    local viewH = scroll.GetHeight and scroll:GetHeight()
    if type(viewH) ~= "number" then return end
    local vTop, vBot = (TT.__v or 0), (TT.__v or 0) + viewH
    local gen = TT.__renderGen
    local function cull(el)
        if not el or el.__cgen ~= gen then return end
        local cy, ch = el.__cy, el.__ch
        if type(cy) ~= "number" or type(ch) ~= "number" then return end
        local show = ((cy + ch) > vTop) and (cy < vBot)
        if show then
            el:Show()
        else
            el:Hide()
        end
    end
    for i = 1, TT.CARD_MAX do
        local c = TT.cards and TT.cards[i]
        if c then cull(c.frame) end
    end
    cull(TT.factorTitle)
    cull(TT.intro)
    if TT.factorRows then for i = 1, #TT.factorRows do cull(TT.factorRows[i]) end end
    if TT.noteRows then for i = 1, #TT.noteRows do cull(TT.noteRows[i]) end end
    if TT.rowPool then for i = 1, #TT.rowPool do cull(TT.rowPool[i]) end end
    if TT.chipPool then
        for i = 1, #TT.chipPool do
            local chip = TT.chipPool[i]
            if chip then cull(chip.frame) end
        end
    end
    if TT.scCards then
        for i = 1, TT.CARD_MAX do
            local c = TT.scCards[i]
            if c then cull(c.divider) end
        end
    end
    if ns.ClassCombatUI then ns.ClassCombatUI.Cull(gen, vTop, vBot) end
    if ns.ClassQuestUI then ns.ClassQuestUI.Cull(gen, vTop, vBot) end
end

UpdateScrollUI = function()
    local scroll, child = TT.scroll, TT.child
    if not (scroll and child and TT.sbarTrack) then return end
    local viewH, contentH = scroll.GetHeight and scroll:GetHeight(), child.GetHeight and child:GetHeight()
    if type(viewH) ~= "number" or type(contentH) ~= "number" then return end
    if contentH <= viewH + 2 then
        TT.sbarTrack:Hide()
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        return
    end
    TT.sbarTrack:Show()
    TT.sbarTrack:SetFrameLevel(TT.scroll:GetFrameLevel() + 10)
    local trackH = TT.sbarTrack:GetHeight() - 2
    local maxScroll = contentH - viewH
    local frac = math.min(1, math.max(0, (TT.__v or 0) / maxScroll))
    local th = math.max(24, trackH * viewH / contentH)
    local thumb = TT.sbarThumb
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", TT.sbarTrack, "TOP", 0, -1 - frac * (trackH - th))
    thumb:Show()
end

TierWheel = function(delta)
    local maxScroll = math.max(0, (TT.child.GetHeight and TT.child:GetHeight() or 0)
                                  - (TT.scroll.GetHeight and TT.scroll:GetHeight() or 0))
    if type(maxScroll) ~= "number" then return end
    TT.__v = math.max(0, math.min(maxScroll, (TT.__v or 0) - delta * 48))
    TT.child:SetPoint("TOPLEFT", TT.scroll, "TOPLEFT", 0, TT.__v)
    CullScrollContent()
    UpdateScrollUI()
end

function TT.PlaceScroll(top)
    local scroll = TT.scroll
    if not scroll or not TT.page then return end
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.RIGHT_X, -(top or TT.BODY_TOP))
    scroll:SetPoint("BOTTOMRIGHT", TT.page, "BOTTOMRIGHT",
                    -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
end

function TT.Build(page)
    if TT.built or TT.building then return end
    ns.OpenPerf.Begin("职业指南")
    TT.building = true
    TT.__buildPage = page
    TT.__buildTry = (TT.__buildTry or 0) + 1
    local tryN = TT.__buildTry
    ns.ClassPhased(10, coroutine.create(function()
    TT.page = page

    do
        local navCard = CreateFrame("Frame", nil, page, "BackdropTemplate")
        local contentCard = CreateFrame("Frame", nil, page, "BackdropTemplate")
        navCard:SetPoint("TOPLEFT", page, "TOPLEFT", TT.EDGE, -TT.CARD_TOP)
        navCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", TT.X0 - TT.INSET, TT.EDGE)
        contentCard:SetPoint("TOPLEFT", page, "TOPLEFT", TT.X0, -TT.CARD_TOP)
        contentCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -TT.EDGE, TT.EDGE)
        if ns.hui and ns.hui.SkinPopup then
            ns.hui.SkinPopup(navCard, 6)
            ns.hui.SkinPopup(contentCard, 6)
            if ns.ForeverSkin then
                ns.ForeverSkin.Chamfer(navCard,6)
                ns.ForeverSkin.Chamfer(contentCard,6)
            end
        else
            for _, f in ipairs({ navCard, contentCard }) do
                f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8",
                                edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
                f:SetBackdropColor(1, 1, 1, 0.03)
                f:SetBackdropBorderColor(1, 1, 1, 0.05)
            end
        end
        TT.navCard, TT.contentCard = navCard, contentCard
    end
    coroutine.yield()

    BuildNav(page)
    coroutine.yield()
    BuildSubTabs(page)
    coroutine.yield()
    BuildScroll(page)
    coroutine.yield()

    local child = TT.child
    local rowHost = CreateFrame("Frame", nil, child)
    rowHost:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
    TT.rowHost = rowHost
    TT.meta = MakeFS(page, 14, C_GREY, "LEFT")
    TT.meta:SetPoint("RIGHT", page, "TOPRIGHT", -(TT.EDGE + TT.INSET), -(TT.SUB_Y + TT.SUB_H / 2))
    TT.intro = MakeFS(TT.rowHost, 14, C_DIM, "LEFT")
    TT.intro:SetWidth(TT.CARD_W - 100)
    coroutine.yield()

    local rankHost = CreateFrame("Frame", nil, page)
    rankHost:SetAllPoints(page)
    rankHost:SetFrameLevel(TT.contentCard:GetFrameLevel() + 4)
    TT.rankHost = rankHost
    BuildCards(rankHost)
    coroutine.yield()
    BuildNotes(TT.rowHost)
    coroutine.yield()
    BuildSpecHero(page)
    coroutine.yield()
    BuildSecTabs(page)
    coroutine.yield()
    BuildSpecPool(child)
    coroutine.yield()

    TT.built = true
    TT.building = false
    ns.OpenPerf.Mark("就绪")

    do
        local cardLvl = TT.navCard:GetFrameLevel()
        TT.contentCard:SetFrameLevel(cardLvl)
        local tl = CreateFrame("Frame", nil, page)
        tl:SetFrameLevel(cardLvl + 2)
        for _, rg in ipairs({ page:GetRegions() }) do
            rg:SetParent(tl)
        end
        TT.textLayer = tl
        for _, fr in ipairs({ page:GetChildren() }) do
            if fr ~= TT.navCard and fr ~= TT.contentCard and fr ~= tl then
                fr:SetFrameLevel(math.max(fr:GetFrameLevel(), cardLvl + 2))
            end
        end
        if TT.rowHost then TT.rowHost:SetFrameLevel(cardLvl + 2) end
        for i = 1, TT.CARD_MAX do
            if TT.scCards[i] then TT.scCards[i].frame:SetFrameLevel(cardLvl + 2) end
        end
        if TT.chipPool then
            for i = 1, #TT.chipPool do
                if TT.chipPool[i] then TT.chipPool[i].frame:SetFrameLevel(cardLvl + 2) end
            end
        end
        if TT.specTopCard then TT.specTopCard:SetFrameLevel(cardLvl + 1) end
        local fixLvl = cardLvl + 7
        if TT.hero then TT.hero:SetFrameLevel(fixLvl) end
        if TT.textLayer then TT.textLayer:SetFrameLevel(fixLvl) end
        for _, bt in pairs(TT.specTabs or {}) do bt:SetFrameLevel(fixLvl) end
        for _, bt in pairs(TT.modeBtns or {}) do bt:SetFrameLevel(fixLvl) end
        for _, bt in pairs(TT.secTabs or {}) do bt:SetFrameLevel(fixLvl) end
        for _, bt in pairs(TT.subBtns or {}) do bt:SetFrameLevel(fixLvl) end
    end
    coroutine.yield()

    if TT.RequestRender then TT.RequestRender() else TT.Render() end
    end), function()
        TT.building = false
        if TT.built then return end
        local msg = _G.DF_LAST_BUILD_ERR
        if msg and tryN < 3 and TT.__buildPage and tryN == TT.__buildTry then
            C_Timer.After(0.5, function()
                if TT.built or TT.building then return end
                TT.Build(TT.__buildPage)
            end)
        else
            print((_G.DF_NS.VisualComp.Code("ff5040") .. "[无限副本手册] 职业指南界面构建失败：|r") .. tostring(msg))
        end
    end)
end

function TT.PaintNav()
    local db = DB()
    local prepMode = (db.nav == "prep")
    local enchantMode = (db.nav == "enchant")
    local raidconsMode = (db.nav == "raidcons")
    local lookMode = (db.nav == "look")
    local legMode = (db.nav == "legendary") and ns.LegendaryUI ~= nil
    local biomeMode = (db.nav == "biome") and ns.BiomeUI ~= nil
    local specMode = (db.nav == "spec") and (EnsureCG() ~= nil) or false
    local rankSel = not specMode and not prepMode and not enchantMode and not raidconsMode and not lookMode and not legMode and not biomeMode
    SetButtonSelected(TT.navBtn, rankSel, "tab")
    if TT.navLookBtn then SetButtonSelected(TT.navLookBtn, lookMode, "tab") end
    if TT.navPrepBtn then SetButtonSelected(TT.navPrepBtn, prepMode, "tab") end
    if TT.navEnchantBtn then SetButtonSelected(TT.navEnchantBtn, enchantMode, "tab") end
    if TT.navRaidConsBtn then SetButtonSelected(TT.navRaidConsBtn, raidconsMode, "tab") end
    if TT.navLegBtn then SetButtonSelected(TT.navLegBtn, legMode, "tab") end
    if TT.navBiomeBtn then SetButtonSelected(TT.navBiomeBtn, biomeMode, "tab") end
    if TT.classBtns then
        for cls, cb in pairs(TT.classBtns) do
            local sel = specMode and (cls == db.cls)
            SetButtonSelected(cb, sel, "tab")
            local cr, cg, cbc = ClassColor(cls)
            cb.__txt:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cbc))
            cb.__txt:SetAlpha(sel and 1 or 0.82)
        end
    end
    for _, bt in pairs(TT.subBtns) do
        bt:SetShown(rankSel)
    end
    if TT.specTabs then
        for _, bt in pairs(TT.specTabs) do
            bt:Hide()
        end
        if specMode then
            local list = T.specs and T.specs[db.cls]
            local i = 0
            local x = TT.RIGHT_X + TT.SPEC_TITLE_X
            for _, sp in ipairs(list or {}) do
                if G.specs[db.cls] and G.specs[db.cls][sp.key] then
                    i = i + 1
                    local bt = TT.specTabs[i]
                    if bt then
                        bt.__specKey = sp.key
                        bt:SetText(sp.name)
                        local w = tonumber(bt:GetFontString():GetStringWidth()) or 0
                        w = math.max(TT.SPEC_BTN_W, w + 2 * TT.SPEC_BTN_PAD)
                        bt:SetWidth(w)
                        bt:ClearAllPoints()
                        bt:SetPoint("TOPLEFT", TT.page, "TOPLEFT", x, -TT.SPEC_BTN_Y)
                        x = x + w + TT.SPEC_BTN_GAP
                        bt:Show()
                        local sel = (sp.key == db.spec)
                        SetButtonSelected(bt, sel, "tab")
                    end
                end
            end
        end
    end
    if TT.modeBtns then
        for _, bt in pairs(TT.modeBtns) do bt:Hide() end
        if specMode then
            for _, bt in pairs(TT.modeBtns) do
                local sel = (bt.__modeKey == db.mode)
                SetButtonSelected(bt, sel, "tab")
                bt:Show()
            end
        end
    end
    if TT.secTabs and not specMode then
        for i = 1, TT.SEC_TAB_MAX do
            if TT.secTabs[i] then TT.secTabs[i]:Hide() end
        end
    end
    return specMode
end

function TT.OpenSpec(cls, spec)
    G = EnsureCG()
    if not G then return end
    local db = DB()
    db.nav = "spec"
    db.cls = cls
    if spec then db.spec = spec end
    TT.RequestRender()
    ns.PlaySound(1)
end

function TT.HideRank()
    TT.meta:Hide()
    TT.intro:Hide()
    for i = 1, 5 do
        TT.cards[i].frame:Hide()
    end
    TT.factorTitle:Hide()
    for i = 1, 6 do TT.factorRows[i]:Hide() end
    for i = 1, 10 do TT.noteRows[i]:Hide() end
end

function TT.HideSpecContent()
    if TT.secTabs then
        for i = 1, TT.SEC_TAB_MAX do
            if TT.secTabs[i] then TT.secTabs[i]:Hide() end
        end
    end
    if TT.scCards then
        for i = 1, TT.CARD_MAX do
            if TT.scCards[i] then
                TT.scCards[i].frame:Hide()
                TT.scCards[i].divider:Hide()
            end
        end
    end
    if TT.rowPool then
        for i = 1, TT.ROW_MAX do
            if TT.rowPool[i] then TT.rowPool[i]:Hide() end
        end
    end
    if TT.chipPool then
        for i = 1, TT.CHIP_MAX do
            if TT.chipPool[i] then TT.chipPool[i].frame:Hide() end
        end
    end
    if TT.segPool then
        for i = 1, #TT.segPool do TT.segPool[i]:Hide() end
    end
    if TT.spellPool then
        for i = 1, #TT.spellPool do TT.spellPool[i]:Hide() end
    end
    if TT.iconPool then
        for i = 1, #TT.iconPool do TT.iconPool[i]:Hide() end
    end
    if TT.specEmpty then TT.specEmpty:Hide() end
end

function TT.HideSpec()
    if not TT.specTitle then return end
    if TT.specTopCard then TT.specTopCard:Hide() end
    if TT.topSep then TT.topSep:Hide() end
    if TT.hero then TT.hero:Hide() end
    if TT.heroGrade then TT.heroGrade:Hide() end
    if TT.specMeta then TT.specMeta:Hide() end
    if TT.secTabs then
        for i = 1, TT.SEC_TAB_MAX do
            if TT.secTabs[i] then TT.secTabs[i]:Hide() end
        end
    end
    if TT.modeBtns then
        for i = 1, #TT.MODE_KEYS do
            if TT.modeBtns[i] then TT.modeBtns[i]:Hide() end
        end
    end
    TT.HideSpecContent()
    if ns.ClassBisUI then ns.ClassBisUI.Hide() end
    if ns.ClassCombatUI then ns.ClassCombatUI.HideRows() end
    if ns.ClassQuestUI then ns.ClassQuestUI.Hide() end
    if ns.TalentTabUI then ns.TalentTabUI.Hide() end
    if ns.LegendaryUI and ns.LegendaryUI.Hide then ns.LegendaryUI.Hide() end
    if ns.BiomeUI and ns.BiomeUI.Hide then ns.BiomeUI.Hide() end
    if TT.sbarTrack then TT.sbarTrack:Hide() end
    if TT.sbarThumb then TT.sbarThumb:Hide() end
end

local function PY()
    if coroutine.running and coroutine.running() then coroutine.yield() end
end

function TT.Render()
    if not TT.built then return end
    TT.__renderGen = (TT.__renderGen or 0) + 1
    local db0 = DB()
    if db0.nav == "enchant" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        if TT.HidePrep then TT.HidePrep() end
        TT.__mode = "enchant"
        if ns.SetLookUI then ns.SetLookUI.Hide() end
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        if ns.RaidConsumablesUI then ns.RaidConsumablesUI.Hide() end
        if ns.EnchantUI then ns.EnchantUI.Render() end
        return
    end
    if ns.EnchantUI then ns.EnchantUI.Hide() end
    if db0.nav == "raidcons" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        if TT.HidePrep then TT.HidePrep() end
        TT.__mode = "raidcons"
        if ns.SetLookUI then ns.SetLookUI.Hide() end
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        if ns.RaidConsumablesUI then ns.RaidConsumablesUI.Render() end
        return
    end
    if ns.RaidConsumablesUI then ns.RaidConsumablesUI.Hide() end
    if db0.nav == "look" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        if TT.HidePrep then TT.HidePrep() end
        TT.__mode = "look"
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        if ns.SetLookUI then
            ns.SetLookUI.Show(TT.page)
        end
        return
    end
    if ns.SetLookUI then ns.SetLookUI.Hide() end
    if db0.nav == "legendary" and ns.LegendaryUI and type(ns.LegendaryUI.Render) == "function" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        if TT.HidePrep then TT.HidePrep() end
        TT.__mode = "legendary"
        if ns.SetLookUI then ns.SetLookUI.Hide() end
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        if ns.RaidConsumablesUI then ns.RaidConsumablesUI.Hide() end
        if ns.EnchantUI then ns.EnchantUI.Hide() end
        if ns.BiomeUI and ns.BiomeUI.Hide then ns.BiomeUI.Hide() end
        ns.LegendaryUI.Render()
        return
    end
    if db0.nav == "biome" and ns.BiomeUI and type(ns.BiomeUI.Render) == "function" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        if TT.HidePrep then TT.HidePrep() end
        TT.__mode = "biome"
        if ns.SetLookUI then ns.SetLookUI.Hide() end
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        if ns.RaidConsumablesUI then ns.RaidConsumablesUI.Hide() end
        if ns.EnchantUI then ns.EnchantUI.Hide() end
        if ns.LegendaryUI and ns.LegendaryUI.Hide then ns.LegendaryUI.Hide() end
        ns.BiomeUI.Render()
        return
    end
    if db0.nav == "prep" then
        TT.PaintNav()
        TT.HideRank()
        TT.HideSpec()
        TT.__mode = "prep"
        if TT.scroll then TT.scroll:Hide() end
        if TT.sbarTrack then TT.sbarTrack:Hide() end
        if TT.sbarThumb then TT.sbarThumb:Hide() end
        RenderPrep()
        return
    end
    if TT.HidePrep then TT.HidePrep() end
    if TT.scroll then TT.scroll:Show() end
    local specMode = TT.PaintNav()
    TT.__mode = specMode and "spec" or "rank"
    PY()
    if specMode then
        TT.HideRank()
        if ns.LegendaryUI and ns.LegendaryUI.Hide then ns.LegendaryUI.Hide() end
        if ns.BiomeUI and ns.BiomeUI.Hide then ns.BiomeUI.Hide() end
        local CU = ns.ClassCombatUI
        local mode = DB().mode
        local CQUI = ns.ClassQuestUI
        local cqLive = (CQUI and CQUI.active and CQUI.cls == DB().cls) and true or false
        if CQUI then CQUI.Hide() end
        local TUI = ns.TalentTabUI
        if TUI then TUI.Hide() end
        if ns.ClassBisUI then ns.ClassBisUI.Hide() end
        if mode == "bis" and ns.ClassBisUI then
            TT.PlaceScroll(TT.MODE_TOP)
            TT.HideSpecContent()
            if CU then CU.HideRows() end
            ns.ClassBisUI.Render()
        elseif mode == "rotation" and CU then
            TT.PlaceScroll(TT.MODE_TOP)
            TT.HideSpecContent()
            CU.RenderRotation()
        elseif mode == "macro" and CU then
            TT.PlaceScroll(TT.MODE_TOP)
            TT.HideSpecContent()
            CU.RenderMacro()
        elseif mode == "talents" and ns.TalentTrees then
            TT.PlaceScroll(TT.MODE_TOP)
            TT.HideSpecContent()
            if CU then CU.HideRows() end
            if TUI then TUI.Render() end
        elseif mode == "cq" and CQUI then
            TT.PlaceScroll(TT.MODE_TOP)
            TT.HideSpecContent()
            if CU then CU.HideRows() end
            CQUI.__keepV = cqLive and (TT.__v or 0) or nil
            CQUI.Render()
        else
            TT.PlaceScroll(TT.SEC_TOP)
            if CU then CU.HideRows() end
            RenderSpec()
        end
        local kv = cqLive and (mode == "cq") and CQUI and tonumber(CQUI.__keepV) or nil
        if CQUI then CQUI.__keepV = nil end
        if kv then
            local mx = math.max(0, (tonumber(TT.child:GetHeight()) or 0)
                - (tonumber(TT.scroll:GetHeight()) or 0))
            TT.__v = math.min(kv, mx)
        else
            TT.__v = 0
        end
        TT.child:SetPoint("TOPLEFT", TT.scroll, "TOPLEFT", 0, TT.__v)
        CullScrollContent()
        UpdateScrollUI()
    else
        TT.HideSpec()
        TT.RenderRank()
        TT.PlaceScroll(TT.__rankTop or TT.BODY_TOP)
        TT.__v = 0
        TT.child:SetPoint("TOPLEFT", TT.scroll, "TOPLEFT", 0, 0)
        CullScrollContent()
        UpdateScrollUI()
    end
end

local function PlaceTier(ui, tier, y, native)
    local count, key = #tier.specs, tier.key
    local col = TT.COLOR[key] or TT.COLOR.D
    local bc = ui.badgeColor
    local strength = native and 0.17 or 1
    bc[1], bc[2], bc[3], bc[4] = col[1] * strength, col[2] * strength, col[3] * strength, 1
    if ui.badgeRepaint then
        ui.badgeRepaint()
    elseif ui.badge.SetBackdropColor then
        ui.badge:SetBackdropColor(_G.DF_NS.VisualComp.RGB(bc[1], bc[2], bc[3], 1))
    end
    if native then
        ui.letter:SetTextColor(_G.DF_NS.VisualComp.RGB(
            0.43 + 0.57 * col[1], 0.43 + 0.57 * col[2], 0.43 + 0.57 * col[3]))
    else
        ui.letter:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(TT.BADGE_TEXT)))
    end
    local x = native and 52 or TT.LIST_PAD + TT.BADGE_W + 16
    local gridW = TT.CARD_W - x - TT.LIST_PAD
    local cols = native and gridW >= 9 * 74 and 9 or TT.GRID_COLS
    local rowH = native and 50 or TT.CELL_H
    local h = math.max(TT.EMPTY_H, math.ceil(count / cols) * rowH + 2 * TT.LIST_PAD)
    ui.frame:SetHeight(h)
    ui.frame:ClearAllPoints()
    ui.frame:SetPoint("TOPLEFT", TT.page, "TOPLEFT", TT.RIGHT_X, -(TT.BODY_TOP + y))
    ui.badge:ClearAllPoints()
    if native then
        ui.badge:SetSize(48, 48)
        ui.badge:SetPoint("LEFT", ui.frame, "LEFT", 4, 0)
    else
        ui.badge:SetSize(TT.BADGE_W, h - 2 * TT.LIST_PAD)
        ui.badge:SetPoint("TOPLEFT", ui.frame, "TOPLEFT", TT.LIST_PAD, -TT.LIST_PAD)
    end
    local width = native and gridW / cols or ui.cellW
    for c = 1, count do
        local cell = ui.cells[c]
        local gridCol, gridRow = (c - 1) % cols, math.floor((c - 1) / cols)
        cell:SetSize(width, rowH)
        cell:SetPoint("TOPLEFT", ui.frame, "TOPLEFT", x + gridCol * width, -TT.LIST_PAD - gridRow * rowH)
        local ic = cell.icon:GetParent()
        ic:SetPoint("TOP", cell, "TOP", 0, native and -2 or 0)
        cell.name:SetPoint("TOP", ic, "BOTTOM", 0, native and -3 or 0)
    end
    return y + h + TT.CARD_GAP
end

local function PlaceRank(tiers)
    local native = skin and skin.IsActive()
    local y = 0
    for i, ui in ipairs(TT.cards) do
        local tier = tiers[i]
        if tier and tier.specs and #tier.specs > 0 then y = PlaceTier(ui, tier, y, native) end
    end
    TT.__rankTop = TT.BODY_TOP + y
end

RefreshTierLayout = function()
    local native = skin.IsActive()
    if not TT.page or TT.page.__tierNative == native then return end
    TT.page.__tierNative = native
    for _, bt in ipairs(TT.nav) do PlaceNav(bt, native) end
    if not TT.built or TT.__mode ~= "rank" then return end
    PlaceRank(PageFor(DB().tab).tiers or {})
    TT.PlaceScroll(TT.__rankTop)
    TierWheel(0)
end

function TT.RenderRank()
    TT.__renderGen = (TT.__renderGen or 0) + 1
    if not TT.built then return end
    local p = PageFor(DB().tab)
    local own = MobileCls()

    for k, bt in pairs(TT.subBtns) do
        local sel = (k == p.key)
        SetButtonSelected(bt, sel, "tab")
    end

    TT.meta:SetText("")
    TT.meta:Hide()
    TT.intro:SetText(p.intro or "")
    local leadW = 100
    if TT.factorTitle and TT.factorTitle.GetStringWidth then
        local w = TT.factorTitle:GetStringWidth()
        if tonumber(w) then leadW = w + 20 end
    end
    TT.intro:SetWidth(math.max(160, TT.CARD_W - leadW))

    local tiers = p.tiers or {}
    PlaceRank(tiers)
    for i = 1, 5 do
        local ui = TT.cards[i]
        local tier = tiers[i]
        ui.frame:Hide()
        if i % 2 == 0 then PY() end
        if tier and tier.specs and #tier.specs > 0 then
            local key = tier.key
            local specs = tier.specs or {}
            ui.letter:SetText(key)
            ui.empty:Hide()
            for c = 1, TT.GRID_COLS * TT.GRID_ROWS do
                local cell = ui.cells[c]
                local e = specs[c]
                if e then
                    local rec = SpecRec(e.class, e.spec)
                    cell.cls = e.class
                    cell.spec = e.spec
                    cell.rec = rec
                    cell.tierKey = key
                    cell.own = (e.class == own) and true or false
                    SetIcon(cell.icon, rec and rec.icon)
                    cell.name:SetText(rec and rec.name or "?")
                    local cr2, cg2, cb2 = ClassColor(e.class)
                    cell.name:SetTextColor(_G.DF_NS.VisualComp.RGB(cr2, cg2, cb2))
                    cell:Show()
                    PaintCell(cell, cell.own, false)
                else
                    cell.cls, cell.spec, cell.rec, cell.tierKey = nil, nil, nil, nil
                    cell.own = false
                    cell:Hide()
                end
                if c % 2 == 0 then PY() end
            end
            ui.frame:Show()
        end
    end

    local y = 8
    TT.factorTitle:ClearAllPoints()
    TT.factorTitle:SetPoint("TOPLEFT", TT.child, "TOPLEFT", 0, -y)
    TT.factorTitle.__cy, TT.factorTitle.__ch = y, FSHeight(TT.factorTitle)
    TT.factorTitle.__cgen = TT.__renderGen
    TT.intro:ClearAllPoints()
    TT.intro:SetPoint("LEFT", TT.factorTitle, "RIGHT", 16, 0)
    TT.intro.__cy, TT.intro.__ch = TT.factorTitle.__cy, FSHeight(TT.intro)
    TT.intro.__cgen = TT.__renderGen
    y = y + math.max(FSHeight(TT.factorTitle), FSHeight(TT.intro)) + 8

    local factors = p.factors or {}
    for i = 1, 6 do
        local row = TT.factorRows[i]
        local f = factors[i]
        if f then
            row:SetWidth(TT.CARD_W)
            row:SetText(format((_G.DF_NS.VisualComp.Code("ffd100") .. "%s|r  %s"), f[1] or "", f[2] or ""))
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", TT.child, "TOPLEFT", 0, -y)
            row:Show()
            local rh = FSHeight(row)
            row.__cy, row.__ch = y, rh
            row.__cgen = TT.__renderGen
            y = y + rh + 5
        else
            row:Hide()
        end
    end

    y = y + 8
    local notes = p.notes or {}
    for i = 1, 10 do
        local row = TT.noteRows[i]
        local n = notes[i]
        if n then
            row:SetWidth(TT.CARD_W)
            row:SetText(n)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", TT.child, "TOPLEFT", 0, -y)
            row:Show()
            local rh = FSHeight(row)
            row.__cy, row.__ch = y, rh
            row.__cgen = TT.__renderGen
            y = y + rh + 7
        else
            row:Hide()
        end
    end

    TT.child:SetHeight(y + 10)
end

function TT.RequestRender()
    if not TT.built then return end
    if not (ns.ClassPaint and ns.ClassIdle) then
        TT.Render()
        return
    end
    if ns.ClassPaint.Active("Tier") then
        TT.__pend = true
        return
    end
    ns.ClassPaint.Run("Tier", function() TT.Render() end, function()
        if TT.__pend then
            TT.__pend = false
            TT.RequestRender()
        end
    end)
end

function TT.Refresh()
    if not TT.built then return end
    TT.RequestRender()
end

function TT.OnThemeChange()
    if not TT.built then return end
    TT.RequestRender()
end

do
local ns = _G.DF_NS or ns
ns.ClassLegendary = {
    meta = { author = "Serenal", source = "wowhead", updated = "2026-12-18" },

    qual = {
        [266151] = 5,
        [266152] = 5,
        [266153] = 5,
    },

    names = {
        [266132] = "祝福的月亮井水配方",
        [266133] = "黑铁火盆配方",
        [266134] = "鬼火灯笼配方",
        [266135] = "逐月者之镜配方",
        [266136] = "荣耀之鼓配方",
        [266137] = "星辰之幕配方",
        [266138] = "奇异的真菌",
        [266139] = "焚化者的怒火",
        [266140] = "通灵学院仪式蜡烛",
        [266141] = "光辉能量水晶",
        [266142] = "野兽的闷燃之皮",
        [266143] = "妖术之布",
        [266144] = "祝福的月亮井水",
        [266145] = "黑铁火盆",
        [266146] = "鬼火灯笼",
        [266147] = "逐月者之镜",
        [266149] = "荣耀之鼓",
        [266150] = "星辰之幕",
        [266151] = "泰达希尔，低语的森林",
        [266152] = "泰达希尔，低语的森林",
        [266153] = "泰达希尔，低语的森林",
        [266217] = "世界之树的种子",
        [267246] = "仪式之瓶",
        [267247] = "火焰之心",
        [267360] = "纯净的月井水",
        [268189] = "月光井之水",
        [268269] = "黑铁锭样本",
        [268299] = "锻炉之火",
        [268313] = "焚化者的余烬",
        [268515] = "鬼火之烛",
        [268517] = "幽魂之尘",
        [268525] = "逐月者镜片",
        [268538] = "月能核心",
        [268546] = "月之水晶",
        [268605] = "炼金推荐信",
        [268606] = "锻造推荐信",
        [268607] = "附魔推荐信",
        [268608] = "工程推荐信",
        [268609] = "制皮推荐信",
        [268610] = "裁缝推荐信",
        [268828] = "战鼓骨架",
        [268870] = "兽筋绳",
        [268872] = "鼓钉",
        [268874] = "荣耀之鼓皮",
        [268927] = "星尘",
        [268928] = "星之碎片",
        [268980] = "星辰纺线",
        [268984] = "星辰之幕布",
        [268985] = "月蛛丝",
        [268986] = "星纱",
        [268987] = "月布线",
        [268988] = "星之绣线",
        [268989] = "星尘纺",
        [271789] = "诺达希尔的希望",
    },
    pages = {
        {
            key = "overview", title = "泰达希尔，低语的森林", badge = "mined", sub = "传说 · 治疗 · 法杖",
            kvs = { {"物品", "泰达希尔，低语的森林", "266153 · 传说品质"}, {"类型", "法杖（双手）", "牧师 / 萨满 / 德鲁伊"}, {"等级", "需要等级 60 · 物品等级 65", "团本：海加尔峰"} },
            note = "《魔兽世界：无限》第一把传说级武器，面向治疗职业。整条任务线既有单人大战，也有全团合作。",
            steps = {
            { title = "三阶成长", state = "mined", rows = { {"起始", "第一阶段", "首领 250078 掉落"}, {"结束", "第三阶段", "任务待定"}, {"第一阶段", "法杖·一阶 [266151]", "首领 250078 掉落"}, {"第二阶段", "法杖·二阶 [266152]", "阶段待定"}, {"第三阶段", "法杖·三阶 [266153]", "任务待定"} }, go = "目前只有法杖这一种形态，圣骑士无法装备；只有牧师 / 萨满 / 德鲁伊可以获取。" },
            { title = "流程 8 步", state = "todo", rows = { {"起始", "海加尔峰", "第一步"}, {"结束", "海加尔峰", "最终步"}, {"1-2", "一阶法杖 → 海加尔峰旅店 诺鲁 → 永恒之井取种子", "Part 1"}, {"3", "怒风兽穴：交流 / 偷书 / 仪式笔记", "Part 2"}, {"4", "单人大战 阿克蒙德之陨", "Part 3"} }, go = "5 · 六专业 300 做六件容器（Part 4）→ 6 · 兽穴仪式（Part 5）→ 7 · 海加尔峰 20 人击败荒野之王（Part 6）。" },
            },
        },
        {
            key = "p1", title = "世界之树的种子", badge = "ok", sub = "海加尔峰 · 永恒之井",
            kvs = { {"起始", "诺鲁", "海加尔峰旅店外", 258908}, {"结束", "诺鲁", "海加尔峰旅店外", 258908}, {"等级", "60 级起", "主线第 1 段"} },
            note = "要开始任务线，必须先拾取并装备一阶法杖，掉落自首领 250078。",
            steps = {
            { title = "饱和的能量", qid = 94859, lvl = 60, state = "glow", rows = { {"起始", "诺鲁", "海加尔峰旅店外", 258908}, {"结束", "诺鲁", "海加尔峰旅店外", 258908} }, go = "装备好新法杖，前往海加尔峰的旅店；诺鲁在旅店外等着你。种子在永恒之井的湖底，即海加尔峰诺达希尔下方的湖里。", note = "物品：世界之树的种子 · /way #2482 74.4, 36.4 · 提示：带上水下呼吸手段。" },
            },
        },
        {
            key = "p2", title = "怒风兽穴", badge = "ok", sub = "月光林地 · 怒风兽穴",
            kvs = { {"起始", "埃拉伦·星林", "怒风兽穴 · 月光林地", 258912}, {"结束", "扎维拉克", "兽穴南侧", 259021}, {"等级", "60 级起", "3 步 · 主线第 2 段"} },
            note = "这里的部分步骤可能顺序有误或缺少信息；顺序可能调整。",
            steps = {
            { title = "与梦境交流", qid = 94874, lvl = 60, state = "glow", rows = { {"起始", "埃拉伦·星林", "怒风兽穴", 258912}, {"结束", "埃拉伦·星林", "怒风兽穴", 258912} }, go = "任务从埃拉伦·星林开始；法杖自带「与沉睡的德鲁伊交流」使用效果，目标：沉睡的德鲁伊，地点 /way 66.8 59.6。" },
            { title = "窃书贼", qid = 95013, lvl = 60, state = "todo", rows = { {"起始", "埃拉伦·星林", "怒风兽穴", 258912}, {"结束", "埃拉伦·星林", "怒风兽穴", 258912} }, go = "从孢子间乱跑的恶魔身上拾取：恶魔在驱散部分孢子前无法点击——绿色驱毒、橙色驱疾病、紫色驱诅咒。不必驱散全部孢子，它被晕住后即可拾取。" },
            { title = "仪式笔记", qid = 95249, lvl = 60, state = "todo", rows = { {"起始", "埃拉伦·星林", "怒风兽穴", 258912}, {"结束", "埃拉伦·星林", "怒风兽穴", 258912} }, go = "一份极详细的「购物清单」。完成后可前往 Part 5；另外会卡在任务「不朽之叶」94915：从海加尔峰收集 25 片不朽之叶交给扎维拉克。" },
            },
        },
        {
            key = "p3", title = "阿克蒙德之陨", badge = "unk", sub = "海加尔山之战 · 单人",
            kvs = { {"起始", "阿克蒙德之陨", "海加尔山之战（1 人副本）"}, {"结束", "阿克蒙德", "击败即传送下一阶段", 259590}, {"等级", "60 级起", "单人大战 · 主线第 3 段"} },
            note = "这一阶段迎战阿克蒙德，据信需要鬼火与生命之树的协助。",
            steps = {
            { title = "进入阿克蒙德之陨", state = "glow", rows = { {"起始", "阿克蒙德之陨", "海加尔山之战（1 人副本）"}, {"结束", "阿克蒙德之陨", "海加尔山之战（1 人副本）"} }, go = "入口法术 1282595；地点：海加尔山之战（1 人副本）；完成：任务待定。" },
            { title = "击败阿克蒙德", state = "todo", rows = { {"起始", "阿克蒙德", "海加尔山之战（1 人副本）", 259590}, {"结束", "阿克蒙德", "击败即传送下一阶段", 259590}, {"首领", "阿克蒙德", "259590"}, {"盟友", "生命之树 259614 / 鬼火 259593", ""} }, go = "生命之树开场处于瘫痪，需要把它治疗起来才能参战，治得越多越强。目前只知道技能，尚无打法。", skills = { mine = { {1283387, "召唤小精灵", 1100178, "召唤小精灵协助你。生命值每高于一定比例，便额外召唤一只小精灵，最多召唤数只。"}, {1283418, "法力灌注的小精灵", 132849, "为小精灵灌注过剩的法力，使英雄在接触时可一次性恢复最大法力值。"}, {1280359, "精灵轻翔", 135864, "接触小精灵即可获得赐福，移动速度提高，并免疫坠落伤害。"}, {1280290, "引爆", 136115, "牺牲自己，对阿克蒙德造成等同于你当前生命值的伤害。"} }, tree = { {1280442, "生命之树", 136243, ""}, {1280443, "焦枯树皮", 5351060, "生命值降至一定比例时将恢复活力，并开始召唤小精灵。生命值越高，每次施法召唤的数量就越多。"} }, boss = { {1280555, "末日之手", 136151, "对所有敌人造成火焰伤害，并使其受到此效果的伤害提高。永久持续。"}, {1283582, "末日之火", 135822, "向海加尔山投掷烈焰陨石，令目标区域永久陷入火海。"}, {1280639, "军团之握", 0, "以军团之拳死死攥住敌人，持续造成暗影伤害。"}, {1280601, "空气爆裂", 136116, "造成自然伤害，并将敌人高高击飞。"}, {1283557, "碾压践踏", 1508512, "碾碎可悲的凡人，将其瞬间击杀。"}, {1283567, "死亡之指", 136157, "以死亡之指痛击敌方小精灵，将其无情抹杀。"} } } },
            },
        },
        {
            key = "p4", title = "埃拉伦的六件容器", badge = "ok", sub = "各专业地点 · 六专业",
            kvs = { {"起始", "阵营营地", "艾泽拉斯商业管理局 / 杜隆塔尔补给与后勤"}, {"结束", "六件容器", "六专业 300 制作"}, {"等级", "60 级起", "主线第 4 段"} },
            note = "从这里开始变贵：每件容器 = 专业 300 + 专属地点 + 任务/谜题 + 副本里的稀有材料。",
            steps = {
            { title = "推荐信", state = "glow", rows = { {"起始", "阵营营地", "艾泽拉斯商业管理局 / 杜隆塔尔补给与后勤"}, {"结束", "六专业商人", "推荐信"}, {"联盟", "赤脊山 · 艾泽拉斯商业管理局", ""}, {"部落", "十字路口外 · 杜隆塔尔补给与后勤", ""}, {"推荐信", "炼金 [268605]", ""}, {"推荐信", "锻造 [268606]", ""}, {"推荐信", "附魔 [268607]", ""}, {"推荐信", "工程 [268608]", ""}, {"推荐信", "制皮 [268609]", ""}, {"推荐信", "裁缝 [268610]", ""} }, go = "领到六封推荐信（炼金 / 锻造 / 附魔 / 工程 / 制皮 / 裁缝）。自己有对应专业可做两件，否则需要技能 300 的工匠。" },
            { title = "六件容器", state = "todo", rows = { {"起始", "六专业 300", "专属制作地"}, {"结束", "六件容器", "埃拉伦·星林"}, {"炼金", "祝福的月亮井水", "奇异的真菌 · 加德纳尔腐蚀的月亮井 · 黑喉要塞"}, {"锻造", "黑铁火盆", "焚化者的怒火 · 铁砧 · 黑石深渊"}, {"附魔", "鬼火灯笼", "通灵学院仪式蜡烛 · 神圣的月石 · 通灵学院"}, {"工程", "逐月者之镜", "光辉能量水晶 · 任意 · 塑造者平台"}, {"制皮", "荣耀之鼓", "野兽的闷燃之皮 · 任意 · 黑石塔上层"}, {"裁缝", "星辰之幕", "妖术之布 · 任意 · 阿塔哈卡神庙"} }, go = "专业各自的任务/谜题拿稀有材料（见「容器材料」页）：炼金 奇异的真菌 · 锻造 焚化者的怒火 · 附魔 通灵学院仪式蜡烛 · 工程 光辉能量水晶 · 制皮 野兽的闷燃之皮 · 裁缝 妖术之布。" },
            },
        },
        {
            key = "vessels", title = "六件仪式容器", badge = "ok", sub = "六专业 300 · 稀有材料",
            kvs = { {"范围", "6 专业 · 技能 300", "Part 4"}, {"产出", "六件容器", "各 1 件"}, {"等级", "60 级起", ""} },
            note = "六件容器各自由一个专业制作：先在专属地点完成任务/谜题拿稀有材料，再在指定地点制作。",
            cards = {
                { title = "炼金 · 祝福的月亮井水", prof = "炼金", mats = { {13468, 12}, {13463, 32} }, rare = "稀有：奇异的真菌", place = "加德纳尔腐蚀的月亮井 · 黑喉要塞", rid = 266138, cin = 266144 , rareid = 266138, npc = { "菌类学大师舒罗姆", 259585, "费伍德 · 加德纳尔" }, quest = { {268189, 0}, {267360, 0}, {267246, 0} }, extra = { "谜题：按特定顺序点亮蘑菇可获得奇异的真菌。" } },
                { title = "锻造 · 黑铁火盆", prof = "锻造", mats = { {12360, 12}, {11371, 8} }, rare = "稀有：焚化者的怒火", place = "铁砧 · 黑石深渊", rid = 266139, cin = 266145 , rareid = 266139, npc = { "伊格萨尔·铸怒", 259901, "黑石山 · 灼热峡谷 · 燃烧平原" }, quest = { {268269, 0}, {11371, 20}, {268313, 0}, {268299, 0}, {267247, 0} } },
                { title = "附魔 · 鬼火灯笼", prof = "附魔", mats = { {20725, 12}, {16203, 8} }, rare = "稀有：通灵学院仪式蜡烛", place = "神圣的月石 · 通灵学院", rid = 266140, cin = 266146 , rareid = 266140, npc = { "奈娅·月歌", 259908, "冬泉谷 · 隐秘之林" }, quest = { {268515, 0}, {268517, 4}, {16204, 4} } },
                { title = "工程 · 逐月者之镜", prof = "工程", mats = { {16006, 12}, {16000, 4}, {7191, 5} }, rare = "稀有：光辉能量水晶", place = "任意 · 塑造者平台", rid = 266141, cin = 266147 , rareid = 266141, npc = { "凯莱娜·春语", 249235, "海加尔峰 · 安格洛环形山" }, quest = { {268525, 0}, {268546, 0}, {268927, 0}, {268928, 0}, {268538, 0} }, extra = { "炸弹材料：3 保险丝、1 瑟银管、6 致密炸药粉。", "塔谜题：蓝色能量水晶、绿宝石、红宝石、黄水晶。" } },
                { title = "制皮 · 荣耀之鼓", prof = "制皮", mats = { {15407, 12}, {8170, 48} }, rare = "稀有：野兽的闷燃之皮", place = "任意 · 黑石塔上层", rid = 266142, cin = 266149 , rareid = 266142, npc = { "奥尔库格", 259909, "奥格瑞玛 · 黑石塔上层" }, quest = { {268874, 0}, {268828, 0}, {268872, 5}, {268870, 0} } },
                { title = "裁缝 · 星辰之幕", prof = "裁缝", mats = { {14342, 12}, {14048, 32} }, rare = "稀有：妖术之布", place = "任意 · 阿塔哈卡神庙", rid = 266143, cin = 266150 , rareid = 266143, npc = { "", 0, "任意月光井" }, quest = { {268980, 0}, {268985, 5}, {268986, 5}, {268987, 5}, {268988, 5}, {268989, 5} }, extra = { "产出：星辰之幕布（268984）。" } },
            },
            foot = "配方：件 266144/266132 · 266145/266133 · 266146/266134 · 266147/266135 · 266149/266136 · 266150/266137。材料数量可能不是最终数值。",
        },
        {
            key = "p5", title = "兽穴中的仪式", badge = "unk", sub = "月光林地 · 怒风兽穴",
            kvs = { {"起始", "埃拉伦·星林", "怒风兽穴 · 月光林地", 258912}, {"结束", "诺达希尔的希望", "271789"}, {"等级", "60 级起", "3 步 · 主线第 5 段"} },
            note = "拿到六件容器后，完成仪式与传奇的最后阶段。",
            steps = {
            { title = "放置六件容器", state = "glow", rows = { {"起始", "埃拉伦·星林", "怒风兽穴 · 月光林地", 258912}, {"结束", "埃拉伦·星林", "怒风兽穴 · 月光林地", 258912}, {"NPC", "埃拉伦·星林", "怒风兽穴 · 月光林地"} }, go = "任务待定。拿到容器后，回到怒风兽穴完成仪式。" },
            { title = "唤醒鬼火", state = "todo", rows = { {"起始", "怒风兽穴", "月光林地"}, {"结束", "怒风兽穴", "月光林地"} }, go = "步骤法术 1296149；所需物品：世界之树的树枝。" },
            { title = "诺达希尔的希望", state = "todo", rows = { {"起始", "埃拉伦·星林", "怒风兽穴", 258912}, {"结束", "埃拉伦·星林", "诺达希尔的希望", 258912}, {"奖励", "诺达希尔的希望", "271789"} }, go = "技能 1296356；奖励物品 诺达希尔的希望。" },
            },
        },
        {
            key = "p6", title = "荒野之王", badge = "unk", sub = "海加尔峰 · 20 人团本",
            kvs = { {"起始", "荒野之王", "海加尔峰 · 20 人团本", 256409}, {"结束", "泰达希尔，低语的森林", "传说法杖 266153"}, {"等级", "60 级起", "主线第 6 段"} },
            note = "海加尔峰 20 人团本，击败最终首领取回传说武器。",
            steps = {
            { title = "击败荒野之王", state = "glow", rows = { {"起始", "荒野之王", "海加尔峰 · 20 人团本", 256409}, {"结束", "荒野之王", "海加尔峰", 256409}, {"首领", "荒野之王", "256409"}, {"团本", "海加尔峰（最终首领）", "20 人"} }, go = "所需物品：诺达希尔的希望。" },
            { title = "唤醒泰达希尔", state = "todo", rows = { {"起始", "荒野之王", "海加尔峰", 256409}, {"结束", "泰达希尔，低语的森林", "奖励"}, {"奖励", "泰达希尔，低语的森林", "266153"} }, go = "任务待定。恭喜拿到传说武器！" },
            },
        },
        {
            key = "effect", title = "装备效果", badge = "mined", sub = "关联法术 · 物品",
            kvs = { {"物品", "泰达希尔，低语的森林", "266153 · 传说品质"}, {"类型", "法杖（双手）", "牧师 / 萨满 / 德鲁伊"}, {"等级", "需要等级 60 · 物品等级 65", ""} },
            note = "目前还没有人实际使用过这把传说武器，以下为关联法术。",
            steps = {
            { title = "装备效果", state = "glow", rows = { {"起始", "泰达希尔，低语的森林", "物品等级 65"}, {"结束", "泰达希尔，低语的森林", "传说品质"}, {"装备", "1277872", "低语森林"}, {"持续治疗", "1278877", ""}, {"紧急治疗", "1278906", "生命值低于 20%"} }, go = "内置冷却 10 秒。+38 智力 · +15 精神 · +10 耐力；使所有法术和魔法效果造成的治疗效果提高最多 176 点，伤害提高最多 58 点。" },
            },
        },
    },
}
end
do
(function()
local ns = _G.DF_NS or {}

local Host = ns.ProfHost
if type(Host) ~= "table" then return end
local TT = ns.TierModule
if type(TT) ~= "table" then return end
local G = ns.ClassLegendary
if type(G) ~= "table" or type(G.pages) ~= "table" then return end
local hui = ns.hui

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local C_GOLD, C_GREY, C_DIM, C_WHITE, C_TEXT = Host.C_GOLD, Host.C_GREY, Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local FALLBACK = Host.FALLBACK_ICON
local L = ns.L
local format = string.format

local LG = {}
ns.LegendaryUI = LG

local HDR_Y = 16
local BODY = 48
local LEFT_W = 244
local GAP = 8
local PAD = 12
local CARD_H = 57.3333
local CARD_GAP = 8
local STEP_W = 454
local STEP_H = 88
local STEP_INSET = 9
local STEP_GAP = 8

local LG_STATE_FILL = {
    done = { 0.250, 0.850, 0.350 },
    ready = { 0.150, 0.820, 0.780 },
    active = { 1.000, 0.820, 0.000 },
    todo = { 0.550, 0.550, 0.550 },
    rep = { 0.620, 0.500, 0.860 },
}
local LG_STATE_MARK_INK = {
    done = { 0.043, 0.239, 0.102 },
    ready = { 0.020, 0.180, 0.172 },
    active = { 0.227, 0.165, 0 },
    todo = { 0.102, 0.102, 0.102 },
    rep = { 0.180, 0.140, 0.260 },
}
local LG_STATE_MARK = {
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    rep = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
}
local LG_STATE_DISC = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc"

local INK_OK = { 0.498, 0.690, 0.412 }
local INK_UNK = { 0.906, 0.808, 0.561 }
local INK_MINE = { 0.620, 0.620, 0.680 }
local FILL_DONE = { 0.250, 0.850, 0.350 }
local FILL_TODO = { 0.550, 0.550, 0.550 }

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

local function GetInfo(id)
    if not id then return nil end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local a, b, c, d, e, f, gg, h, i, j = C_Item.GetItemInfo(id)
        return a, b, c, d, e, f, gg, h, i, j
    end
    if type(GetItemInfo) == "function" then return GetItemInfo(id) end
    return nil
end

local function ItemName(id)
    if not id then return "?" end
    local n = GetInfo(id)
    if type(n) == "string" and n ~= "" then return n end
    local d = safeCall(DG.ItemName, id)
    if type(d) == "string" and d ~= "" and d ~= tostring(id) and d ~= L["暂时没有客户端数据"] then return d end
    if type(G.names) == "table" then
        local fn = G.names[id]
        if type(fn) == "string" and fn ~= "" then return fn end
    end
    if C_Item and C_Item.RequestLoadItemDataByID then safeCall(C_Item.RequestLoadItemDataByID, id) end
    return format(L["物品 #%d"], id)
end

local function ItemColor(id)
    if type(id) ~= "number" then return 1, 1, 1 end
    local q = safeCall(DG.QualOf, id)
    if type(q) ~= "number" and type(G.qual) == "table" then
        local qq = G.qual[id]
        if type(qq) == "number" then q = qq end
    end
    if type(DG.QColor) == "function" then
        local ok, r, gg, b = pcall(DG.QColor, type(q) == "number" and q or 1)
        if ok and type(r) == "number" then return r, gg or 1, b or 1 end
    end
    return 1, 1, 1
end

local function SpellName(id)
    if not id then return nil end
    if type(DG.SpellLabel) == "function" then
        local ok, v = pcall(DG.SpellLabel, id)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    if C_Spell and C_Spell.GetSpellName then
        local ok, v = pcall(C_Spell.GetSpellName, id)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    if type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, id)
        if ok and type(v) == "string" and v ~= "" then return v end
    end
    return nil
end

local function IdKind(id)
    if type(id) ~= "number" then return nil end
    local n = GetInfo(id)
    if type(n) == "string" and n ~= "" then return "item" end
    local q = safeCall(DG.QualOf, id)
    if type(q) == "number" then return "item" end
    if type(G.names) == "table" and type(G.names[id]) == "string" and G.names[id] ~= "" then return "item" end
    if SpellName(id) then return "spell" end
    return nil
end

local function ItemIcon(id)
    if not id then return FALLBACK end
    local ic = safeCall(C_Item and C_Item.GetItemIconByID, id)
    if ic then return ic end
    local _, _, _, _, _, _, _, _, _, icon = GetInfo(id)
    return icon or FALLBACK
end

local function LGItemToken(s)
    if type(s) ~= "string" then return nil end
    local id = s:match("%[(%d+)%]")
    if id then return tonumber(id), s:gsub("%[%d+%]", "") end
    return nil
end

local function ItemTip(btn, id)
    if not (btn and id) then return end
    btn:EnableMouse(true)
    btn:SetScript("OnEnter", function(self)
        if DG.ShowItemTip then DG.ShowItemTip(self, { id }) end
    end)
    btn:SetScript("OnLeave", function(self) if ns.Tip then ns.Tip.Hide(self) elseif GameTooltip then GameTooltip:Hide() end end)
    btn:SetScript("OnClick", function(self, button)
        if DG.ItemShiftClick then
            self.__it = { id }
            DG.ItemShiftClick(self, button)
        end
    end)
end

local function DB()
    local db = ns.ClassDB and ns.ClassDB()
    return db and db.tier or nil
end

local function Pages()
    return G.pages or {}
end

local function CurPage()
    local db = DB()
    local idx = tonumber(db and db.legPage) or 1
    local list = Pages()
    if idx < 1 or idx > #list then idx = 1 end
    return idx, list[idx]
end

local function RoundBG(f, lv)
    if hui and hui.HuiCardFX then
        if hui.HuiCardFX(f, 6, lv or 2) then return end
    end
    if hui and hui.SkinPopup then
        if hui.SkinPopup(f, 6, nil, hui.layer["L" .. tostring(lv or 2)]) then return end
    end
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.086, 0.102, 0.133, 1))
        f:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
end

local function CardState(c, on)
    if hui and hui.HuiCardState then
        hui.HuiCardState(c, on and "hover" or "norm")
    end
end

local function SetChip(chip, text, ink)
    if not chip then return end
    if hui and hui.PaintSolidChip then
        hui.PaintSolidChip(chip, text, ink, nil, 14)
    elseif chip.t then
        chip.t:SetText(text or "")
    end
end

local function HoverBox(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(16)
    b:Hide()
    return b
end

local function PlaceHover(b, fs, id)
    if not (b and fs) then return end
    local w = fs.GetStringWidth and (fs:GetStringWidth() or 0) or 0
    if type(w) ~= "number" or w < 8 then w = 8 end
    b:ClearAllPoints()
    b:SetPoint("LEFT", fs, "LEFT", 0, 0)
    b:SetSize(w, 16)
    b.__id = id
    b:SetScript("OnEnter", function(self)
        if DG.ShowItemTip then DG.ShowItemTip(self, { self.__id }) end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self, button)
        if DG.ItemShiftClick then
            self.__it = { self.__id }
            DG.ItemShiftClick(self, button)
        end
    end)
    b:Show()
end

local function LGMapBtn(parent)
    local b = NewButton(parent, "", 24, 24, 14)
    if b.SetPushedTextOffset then b:SetPushedTextOffset(0, 0) end
    local fs = b.GetFontString and b:GetFontString()
    if fs then
        fs:SetText("")
        fs:Hide()
    end
    local t = b:CreateTexture(nil, "OVERLAY")
    t:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\EntryPin")
    t:SetSize(14, 14)
    t:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.__pin = t
    b:SetScript("OnClick", function(self)
        if self.__npc or self.__loc then
            if DG.MarkNPC then DG.MarkNPC(self.__npc, self.__loc) end
        elseif UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["该任务没有可标记的位置"], 1, 0.7, 0.3)
        end
    end)
    b:SetScript("OnEnter", function(self)
        if self.__npc or self.__loc then
            if DG.ShowNpcTip then DG.ShowNpcTip(self, self.__npc, self.__loc) end
        end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:Hide()
    return b
end

local function Build()
    if LG.built then return end
    local page = TT.page
    if not page then return end
    local host = CreateFrame("Frame", nil, page)
    host:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -HDR_Y)
    host:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    host:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 1) + 6)
    host:Hide()
    LG.host = host

    local title = MakeFS(host, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    title:SetText(L["橙装"])
    title:SetWordWrap(false)
    LG.title = title

    local card = CreateFrame("Frame", nil, page, "BackdropTemplate")
    card:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X + LEFT_W + GAP, -BODY)
    card:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    RoundBG(card, 1)
    LG.card = card

    local innerW = (Host.CONTENT_W or 960) - TT.RIGHT_X - (TT.EDGE + TT.INSET) - LEFT_W - GAP - PAD * 2
    local innerX = LEFT_W + GAP + PAD
    local innerY = (BODY - HDR_Y) + PAD
    local contentH = (Host.CONTENT_H or 648) - BODY - (TT.EDGE + TT.INSET) - PAD * 2
    local contentW = (Host.CONTENT_W or 960) - TT.RIGHT_X - (TT.EDGE + TT.INSET) - LEFT_W - GAP - PAD * 2
    LG.innerW, LG.innerH = contentW, contentH
    LG.innerX, LG.innerY = innerX, innerY

    local sc = CreateFrame("ScrollFrame", nil, card)
    sc:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -PAD)
    sc:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -PAD, PAD)
    sc:EnableMouseWheel(true)
    local ch = CreateFrame("Frame", nil, sc)
    ch:SetSize(contentW, 10)
    if sc.SetScrollChild then sc:SetScrollChild(ch) end
    LG.sc, LG.ch = sc, ch

    local track = CreateFrame("Frame", nil, card)
    if hui and hui.BuildCapsule then hui.BuildCapsule(track, 3, hui.layer.L2) end
    track:SetWidth(7)
    track:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -PAD)
    track:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, PAD)
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(5)
    thumb:EnableMouse(true)
    if hui and hui.BuildCapsule then
        hui.BuildCapsule(thumb, 2, hui.layer.L4)
        thumb.__hov = hui.BuildCapsule(thumb, 2, hui.layer.L5)
        for _, t in ipairs(thumb.__hov) do t:Hide() end
        thumb:SetScript("OnEnter", function(self) for _, t in ipairs(self.__hov) do t:Show() end end)
        thumb:SetScript("OnLeave", function(self) for _, t in ipairs(self.__hov) do t:Hide() end end)
    end
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    thumb:Hide()
    track:Hide()
    LG.track, LG.thumb = track, thumb

    LG.lv = 0
    local function maxScroll()
        local mh = (ch.GetHeight and ch:GetHeight()) or 0
        local vh = (sc.GetHeight and sc:GetHeight()) or 0
        return math.max(0, mh - vh)
    end
    local function setV(v)
        if v < 0 then v = 0 end
        local ms = maxScroll()
        if v > ms then v = ms end
        sc:SetVerticalScroll(v)
        LG.lv = v
        LG.UpdateBar()
    end
    LG.SetV = setV
    LG.ScrollWheel = function(delta) setV((LG.lv or 0) - delta * 48) end
    sc:SetScript("OnMouseWheel", function(_, delta) LG.ScrollWheel(delta) end)
    ch:EnableMouseWheel(true)
    ch:SetScript("OnMouseWheel", function(_, delta) LG.ScrollWheel(delta) end)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local v0 = LG.lv or 0
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local th = self:GetHeight()
            local span = (track:GetHeight() or 0) - th
            if span <= 0 then return end
            setV(v0 + (cy0 - cy) / span * maxScroll())
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end

    local ttl = MakeFS(ch, 18, C_WHITE, "LEFT")
    ttl:SetPoint("TOPLEFT", ch, "TOPLEFT", 0, -4)
    ttl:SetWidth(contentW - 120)
    ttl:SetWordWrap(false)
    LG.rTitle = ttl

    local sub = MakeFS(ch, 14, C_GREY, "LEFT")
    sub:SetPoint("LEFT", ttl, "RIGHT", 10, 0)
    sub:SetWordWrap(false)
    LG.rSub = sub

    LG.rows = {}
    for i = 1, 4 do
        local r = {}
        r.lab = MakeFS(ch, 14, C_GREY, "LEFT")
        r.lab:SetWidth(64)
        r.val = MakeFS(ch, 14, C_WHITE, "LEFT")
        r.val:SetWordWrap(false)
        r.dot = MakeFS(ch, 14, C_DIM, "LEFT")
        r.dot:SetWordWrap(false)
        r.itBtn = CreateFrame("Button", nil, ch)
        r.itBtn:SetSize(16, 16)
        r.itBtn:Hide()
        r.itIc = r.itBtn:CreateTexture(nil, "ARTWORK")
        r.itIc:SetAllPoints()
        if hui and hui.RoundIcon then hui.RoundIcon(r.itIc) end
        r.itName = MakeFS(ch, 14, C_WHITE, "LEFT")
        r.itName:SetWordWrap(false)
        r.itName:Hide()
        r.nhb = HoverBox(ch)
        LG.rows[i] = r
    end

    local note = MakeFS(ch, 14, C_DIM, "LEFT")
    note:SetWidth(contentW)
    note:SetWordWrap(true)
    note:SetJustifyH("LEFT")
    LG.note = note

    LG.steps = {}
    for i = 1, 12 do
        local f = CreateFrame("Frame", nil, ch, "BackdropTemplate")
        RoundBG(f, 2)
        local disc = f:CreateTexture(nil, "ARTWORK")
        disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        disc:SetSize(14, 14)
        disc:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -11)
        local mark = f:CreateTexture(nil, "OVERLAY")
        mark:SetAllPoints(disc)
        local stTitle = MakeFS(f, 14, C_WHITE, "LEFT")
        stTitle:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -9)
        stTitle:SetWordWrap(false)
        local qid = MakeFS(f, 14, C_DIM, "LEFT")
        qid:SetWordWrap(false)
        local lvl = MakeFS(f, 14, C_DIM, "LEFT")
        lvl:SetWordWrap(false)
        local fromFS = MakeFS(f, 14, C_TEXT, "LEFT")
        fromFS:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -36)
        fromFS:SetWidth(STEP_W - 78)
        fromFS:SetWordWrap(false)
        local toFS = MakeFS(f, 14, C_TEXT, "LEFT")
        toFS:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -62)
        toFS:SetWidth(STEP_W - 78)
        toFS:SetWordWrap(false)
        local mapS = LGMapBtn(f)
        mapS:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -31)
        local mapE = LGMapBtn(f)
        mapE:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -57)
        f.fromFS, f.toFS = fromFS, toFS
        f.mapS, f.mapE = mapS, mapE
        local rows = {}
        for k = 1, 12 do
            local rr = {}
            rr.frame = CreateFrame("Frame", nil, f)
            rr.frame:SetHeight(18)
            rr.lab = MakeFS(rr.frame, 14, C_GREY, "LEFT")
            rr.val = MakeFS(rr.frame, 14, C_WHITE, "LEFT")
            rr.val:SetWordWrap(false)
            rr.dot = MakeFS(rr.frame, 14, C_DIM, "LEFT")
            rr.dot:SetWordWrap(false)
            rr.itBtn = CreateFrame("Button", nil, rr.frame)
            rr.itBtn:SetSize(16, 16)
            rr.itBtn:Hide()
            rr.itIc = rr.itBtn:CreateTexture(nil, "ARTWORK")
            rr.itIc:SetAllPoints()
            if hui and hui.RoundIcon then hui.RoundIcon(rr.itIc) end
            rr.itName = MakeFS(rr.frame, 14, C_WHITE, "LEFT")
            rr.itName:SetWordWrap(false)
            rr.itName:Hide()
            rr.nhb = HoverBox(rr.frame)
            rows[k] = rr
        end
        local go = MakeFS(f, 14, C_DIM, "LEFT")
        go:SetWordWrap(true)
        go:SetJustifyH("LEFT")
        local fn = MakeFS(f, 14, C_DIM, "LEFT")
        fn:SetWordWrap(true)
        fn:SetJustifyH("LEFT")
        f.disc, f.mark = disc, mark
        local sk = { hdr = {}, rows = {} }
        for col = 1, 2 do
            local h = MakeFS(f, 14, C_GOLD, "LEFT")
            h:SetWordWrap(false)
            h:Hide()
            sk.hdr[col] = h
        end
        for col = 1, 2 do
            sk.rows[col] = {}
            for k = 1, 8 do
                local r = {}
                r.btn = CreateFrame("Button", nil, f)
                r.btn:SetSize(16, 16)
                r.btn:Hide()
                r.ic = r.btn:CreateTexture(nil, "ARTWORK")
                r.ic:SetAllPoints()
                if hui and hui.RoundIcon then hui.RoundIcon(r.ic) end
                r.nm = MakeFS(f, 14, C_WHITE, "LEFT")
                r.nm:SetWordWrap(false)
                r.nm:Hide()
                r.hb = HoverBox(f)
                sk.rows[col][k] = r
            end
        end
        local function skillTip(btn, skd)
            btn.__sk = skd
            btn:SetScript("OnEnter", function(self)
                local d = self.__sk
                if not d then return end
                if GameTooltip then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:ClearLines()
                    GameTooltip:AddLine(d[2] or "", 1, 1, 1)
                    if d[4] and d[4] ~= "" then
                        _G.DF_NS.VisualComp.AddLine(GameTooltip, d[4], 0.85, 0.85, 0.85, true)
                    end
                    GameTooltip:AddLine("技能 #" .. tostring(d[1]),_G.DF_NS.VisualComp.RGB( 0.55, 0.55, 0.55))
                    GameTooltip:Show()
                end
            end)
            btn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        end
        for col = 1, 2 do
            for k = 1, 8 do
                local r = sk.rows[col][k]
                skillTip(r.btn, nil)
            end
        end
        f.sk = sk
        f.stTitle, f.qid, f.lvl = stTitle, qid, lvl
        f.rows = rows
        f.go, f.fn = go, fn
        f:Hide()
        LG.steps[i] = f
    end

    LG.vcards = {}
    for i = 1, 8 do
        local c = CreateFrame("Frame", nil, ch, "BackdropTemplate")
        RoundBG(c, 2)
        local vt = MakeFS(c, 14, C_WHITE, "LEFT")
        vt:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -7)
        vt:SetWordWrap(false)
        local cbtn = CreateFrame("Button", nil, c, "BackdropTemplate")
        cbtn:SetSize(16, 16)
        cbtn:Hide()
        local cic = cbtn:CreateTexture(nil, "ARTWORK")
        cic:SetAllPoints()
        if hui and hui.RoundIcon then hui.RoundIcon(cic) end
        local chip = nil
        if hui and hui.MakeSolidChip then
            chip = hui.MakeSolidChip(c, nil, hui.ChipH(14))
            chip:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -8)
        end
        local mats = {}
        for k = 1, 6 do
            local m = {}
            m.btn = CreateFrame("Button", nil, c, "BackdropTemplate")
            m.btn:SetSize(16, 16)
            m.btn:Hide()
            m.ic = m.btn:CreateTexture(nil, "ARTWORK")
            m.ic:SetAllPoints()
            if hui and hui.RoundIcon then hui.RoundIcon(m.ic) end
            m.nm = MakeFS(c, 14, C_WHITE, "LEFT")
            m.nm:SetWordWrap(false)
            m.nm:Hide()
            m.cnt = MakeFS(c, 14, C_GOLD, "LEFT")
            m.cnt:SetWordWrap(false)
            m.cnt:Hide()
            m.hb = HoverBox(c)
            mats[k] = m
        end
        local vr = MakeFS(c, 14, C_GREY, "LEFT")
        vr:SetWordWrap(true)
        local vs = MakeFS(c, 14, C_GREY, "LEFT")
        vs:SetWordWrap(true)
        local npcFS = MakeFS(c, 14, C_DIM, "LEFT")
        npcFS:SetWordWrap(true)
        local xPool = {}
        for k = 1, 4 do
            local xf = MakeFS(c, 14, C_GREY, "LEFT")
            xf:SetWordWrap(true)
            xf:SetJustifyH("LEFT")
            xf:Hide()
            xPool[k] = xf
        end
        local qPool = {}
        for k = 1, 6 do
            local q = {}
            q.btn = CreateFrame("Button", nil, c)
            q.btn:SetSize(16, 16)
            q.btn:Hide()
            q.ic = q.btn:CreateTexture(nil, "ARTWORK")
            q.ic:SetAllPoints()
            if hui and hui.RoundIcon then hui.RoundIcon(q.ic) end
            q.nm = MakeFS(c, 14, C_WHITE, "LEFT")
            q.nm:SetWordWrap(false)
            q.nm:Hide()
            q.cnt = MakeFS(c, 14, C_GOLD, "LEFT")
            q.cnt:SetWordWrap(false)
            q.cnt:Hide()
            q.hb = HoverBox(c)
            qPool[k] = q
        end
        local qlab = MakeFS(c, 14, C_DIM, "LEFT")
        qlab:SetWordWrap(false)
        qlab:Hide()
        c.qlab = qlab
        c.qPool = qPool
        c.npcFS = npcFS
        c.xPool = xPool
        local rbtn = CreateFrame("Button", nil, c)
        rbtn:SetSize(16, 16)
        rbtn:Hide()
        local ric = rbtn:CreateTexture(nil, "ARTWORK")
        ric:SetAllPoints()
        if hui and hui.RoundIcon then hui.RoundIcon(ric) end
        local rnm = MakeFS(c, 14, C_WHITE, "LEFT")
        rnm:SetWordWrap(false)
        rnm:Hide()
        c.rhb = HoverBox(c)
        c.rbtn, c.ric, c.rnm = rbtn, ric, rnm
        c.vt, c.vchip, c.vr, c.vs = vt, chip, vr, vs
        c.cbtn, c.cic = cbtn, cic
        c.thb = HoverBox(c)
        c.mats = mats
        c:Hide()
        LG.vcards[i] = c
    end

    local foot = MakeFS(ch, 14, C_DIM, "LEFT")
    foot:SetWordWrap(true)
    foot:SetJustifyH("LEFT")
    foot:Hide()
    LG.foot = foot

    LG.lcards = {}
    for i = 1, #Pages() do
        local c = CreateFrame("Button", nil, host, "BackdropTemplate")
        c:SetSize(LEFT_W, CARD_H)
        c:EnableMouse(true)
        c:RegisterForClicks("LeftButtonUp")
        RoundBG(c, 2)
        local no = MakeFS(c, 14, C_GOLD, "LEFT")
        no:SetPoint("TOPLEFT", c, "TOPLEFT", 12, -10)
        local nm = MakeFS(c, 14, C_WHITE, "LEFT")
        nm:SetPoint("LEFT", no, "RIGHT", 6, 0)
        nm:SetWidth(LEFT_W - 46)
        nm:SetWordWrap(false)
        local zn = MakeFS(c, 14, C_DIM, "LEFT")
        zn:SetPoint("TOPLEFT", c, "TOPLEFT", 32, -33)
        zn:SetWidth(160)
        zn:SetWordWrap(false)
        c.no, c.nm, c.zn = no, nm, zn
        c.__idx = i
        c:SetScript("OnClick", function(self)
            local db = DB()
            if not db then return end
            db.legPage = self.__idx
            LG.Render()
            if ns.PlaySound then pcall(ns.PlaySound, 1) end
        end)
        c:SetScript("OnEnter", function(self)
            if not self.__on then CardState(self, true) end
        end)
        c:SetScript("OnLeave", function(self)
            CardState(self, self.__on)
            if GameTooltip then GameTooltip:Hide() end
        end)
        c:Hide()
        LG.lcards[i] = c
    end

    function LG.UpdateBar()
        local vh = (sc.GetHeight and sc:GetHeight()) or 0
        local mh = (ch.GetHeight and ch:GetHeight()) or 0
        if mh <= vh + 2 then
            track:Hide()
            thumb:Hide()
            return
        end
        track:Show()
        track:SetFrameLevel((card:GetFrameLevel() or 0) + 10)
        local th2 = (track:GetHeight() or 0) - 2
        local maxS = mh - vh
        local frac = math.min(1, math.max(0, (LG.lv or 0) / maxS))
        local th = math.max(24, th2 * vh / mh)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (th2 - th))
        thumb:Show()
    end

    LG.built = true
end

local function PaintLeft(idx)
    local list = Pages()
    local baseY = 64 - 16
    for i = 1, #list do
        local c = LG.lcards[i]
        if c then
            local p = list[i]
            c.__idx = i
            c.__on = (i == idx)
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", LG.host, "TOPLEFT", 0, -(BODY - HDR_Y) - (i - 1) * (CARD_H + CARD_GAP))
            c.no:SetText(format("%02d", i))
            c.nm:SetText("《" .. (p.title or "") .. "》")
            c.zn:SetText(p.sub or "")
            c:Show()
            CardState(c, i == idx)
        end
    end
    for i = #list + 1, #LG.lcards do LG.lcards[i]:Hide() end
end

local function PaintRight(p)
    if not p then return end
    LG.__glowDone = nil
    local w = LG.innerW or 472
    LG.rTitle:SetText("《" .. (p.title or "") .. "》")
    LG.rSub:SetText(p.sub or "")
    local y = 4 + 4 + 24 + 6
    local kvs = p.kvs or {}
    for i = 1, #LG.rows do
        local r = LG.rows[i]
        local kv = kvs[i]
        if kv then
            r.lab:ClearAllPoints()
            r.lab:SetPoint("TOPLEFT", LG.ch, "TOPLEFT", 0, -y)
            r.val:ClearAllPoints()
            r.val:SetPoint("LEFT", r.lab, "RIGHT", 8, 0)
            r.dot:ClearAllPoints()
            r.dot:SetPoint("LEFT", r.val, "RIGHT", 8, 0)
            r.lab:SetText(kv[1] or "")
            local kdot = kv[3] or ""
            local kid = tonumber(kdot:match("^(%d+)%s*$")) or tonumber(kdot:match("^(%d+)%s*·"))
            local kvd = kv[2] or ""
            local kvpure = tonumber(kvd:match("^%s*(%d+)%s*$"))
            local kUse = nil
            if kid and IdKind(kid) == "item" then kUse = kid end
            if not kUse and kvpure and IdKind(kvpure) == "item" then kUse = kvpure end
            if kUse then
                r.val:SetText("")
                r.itBtn:ClearAllPoints()
                r.itBtn:SetPoint("LEFT", r.lab, "RIGHT", 8, 0)
                r.itBtn:SetSize(16, 16)
                r.itIc:SetTexture(ItemIcon(kUse))
                ItemTip(r.itBtn, kUse)
                local ir, ig, ib = ItemColor(kUse)
                r.itName:ClearAllPoints()
                r.itName:SetPoint("LEFT", r.itBtn, "RIGHT", 4, 0)
                r.itName:SetText(ItemName(kUse))
                r.itName:SetTextColor(_G.DF_NS.VisualComp.RGB(ir, ig, ib))
                r.itBtn:Show()
                r.itName:Show()
                PlaceHover(r.nhb, r.itName, kUse)
                r.dot:ClearAllPoints()
                r.dot:SetPoint("LEFT", r.itName, "RIGHT", 8, 0)
                local rest = nil
                if kdot ~= "" then rest = kdot:gsub("^" .. tostring(kUse) .. "%s*", "") end
                if rest then rest = rest:gsub("^%s*·%s*", "") end
                if rest and rest ~= "" then
                    r.dot:SetText("· " .. rest)
                else
                    r.dot:SetText("")
                end
            else
                r.itBtn:Hide()
                r.itName:Hide()
                if r.nhb then r.nhb:Hide() end
                r.val:ClearAllPoints()
                r.val:SetPoint("LEFT", r.lab, "RIGHT", 8, 0)
                r.val:SetText(kvd)
                r.val:Show()
                r.dot:ClearAllPoints()
                r.dot:SetPoint("LEFT", r.val, "RIGHT", 8, 0)
                r.dot:SetText(kdot ~= "" and ("· " .. kdot) or "")
            end
            r.lab:Show()
            r.dot:Show()
            y = y + 20
        else
            r.lab:Hide()
            r.val:Hide()
            r.dot:Hide()
            if r.itBtn then r.itBtn:Hide() end
            if r.itName then r.itName:Hide() end
        end
    end
    if p.note and p.note ~= "" then
        LG.note:ClearAllPoints()
        LG.note:SetPoint("TOPLEFT", LG.ch, "TOPLEFT", 0, -y)
        LG.note:SetWidth(w)
        LG.note:SetText(p.note)
        LG.note:Show()
        local nh = LG.note.GetStringHeight and LG.note:GetStringHeight() or 18
        y = y + math.max(18, nh) + 6
    else
        LG.note:Hide()
    end

    local steps = p.steps or {}
    local cards = p.cards or {}
    local i
    for i = 1, #LG.steps do
        local f = LG.steps[i]
        local st = steps[i]
        if st then
            f:SetSize(STEP_W, STEP_H)
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", LG.ch, "TOPLEFT", STEP_INSET, -y)
            f.stTitle:SetText("《" .. (st.title or "") .. "》")
            local titleW = f.stTitle.GetStringWidth and (f.stTitle:GetStringWidth() or 0) or 0
            if type(titleW) ~= "number" or titleW < 10 then titleW = #(st.title or "") * 14 end
            local x = 34 + titleW + 8
            if st.qid then
                f.qid:SetText("#" .. tostring(st.qid))
                f.qid:ClearAllPoints()
                f.qid:SetPoint("TOPLEFT", f, "TOPLEFT", x, -10)
                f.qid:Show()
                local qw = f.qid:GetStringWidth() or (#tostring(st.qid) * 8 + 8)
                x = x + qw + 10
            else
                f.qid:Hide()
            end
            if st.lvl then
                f.lvl:SetText(format(L["%d 级可接"], st.lvl))
                f.lvl:ClearAllPoints()
                f.lvl:SetPoint("TOPLEFT", f, "TOPLEFT", x, -10)
                f.lvl:Show()
            else
                f.lvl:Hide()
            end
                        local qst = "todo"
            if st.qid and type(DG.QuestState) == "function" then
                local okq, vq = pcall(DG.QuestState, st.qid)
                if okq and type(vq) == "string" and LG_STATE_MARK[vq] then qst = vq end
            end
            local mk = qst
            local fill = LG_STATE_FILL[mk] or LG_STATE_FILL.todo
            local ink = LG_STATE_MARK_INK[mk] or LG_STATE_MARK_INK.todo
            f.disc:SetTexture(LG_STATE_DISC)
            if f.disc.SetVertexColor then f.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(fill[1], fill[2], fill[3], 1)) end
            f.mark:SetTexture(LG_STATE_MARK[mk] or LG_STATE_MARK.todo)
            if f.mark.SetVertexColor then f.mark:SetVertexColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3], 1)) end
            local fromRow, toRow = nil, nil
            local rest = {}
            for k = 1, #(st.rows or {}) do
                local rv = st.rows[k]
                local lab = rv[1] or ""
                if lab == "起始" then fromRow = rv
                elseif lab == "结束" then toRow = rv
                else rest[#rest + 1] = rv end
            end
            local function paintFromTo(fs, rv)
                if not rv then fs:Hide() return end
                local nm, loc = rv[2] or "", rv[3] or ""
                local lab = rv[1] or ""
                fs:SetText(format((_G.DF_NS.VisualComp.Code("8a93a6") .. "%s|r " .. _G.DF_NS.VisualComp.Code("c8a95b") .. "%s|r " .. _G.DF_NS.VisualComp.Code("6b7484") .. "· %s|r"), lab, nm, loc))
                fs:Show()
            end
            paintFromTo(f.fromFS, fromRow)
            paintFromTo(f.toFS, toRow)
            f.mapS.__npc, f.mapS.__loc = tonumber(fromRow and fromRow[4] or nil), nil
            f.mapE.__npc, f.mapE.__loc = tonumber(toRow and toRow[4] or nil), nil
            f.mapS:SetShown(fromRow ~= nil)
            f.mapE:SetShown(toRow ~= nil)
            local ry = (fromRow or toRow) and 86 or 34
            for k = 1, #rest do
                local rv = rest[k]
                local rf = f.rows[k]
                if rf and rv then
                    rf.frame:ClearAllPoints()
                    rf.frame:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -ry)
                    rf.frame:SetSize(STEP_W - 34 - 12, 18)
                    rf.lab:ClearAllPoints()
                    rf.lab:SetPoint("LEFT", rf.frame, "LEFT", 0, 0)
                    rf.lab:SetText(rv[1] or "")
                    rf.lab:Show()
                    local vtxt = rv[2] or ""
                    local vid, vpre = LGItemToken(vtxt)
                    local vpure = nil
                    if not vid then vpure = tonumber(tostring(vtxt):match("^%s*(%d+)%s*$")) end
                    local showItem, prefix = nil, nil
                    if vid then showItem, prefix = vid, vpre or ""
                    elseif vpure then
                        local k = IdKind(vpure)
                        if k == "item" then showItem, prefix = vpure, ""
                        elseif k == "spell" then
                            local sp = SpellName(vpure)
                            if sp then vtxt = sp; vpure = nil end
                        end
                    end
                    if showItem then
                        rf.val:ClearAllPoints()
                        rf.val:SetPoint("LEFT", rf.lab, "RIGHT", 8, 0)
                        rf.val:SetText(prefix)
                        rf.val:Show()
                        rf.itBtn:ClearAllPoints()
                        if prefix ~= "" then
                            rf.itBtn:SetPoint("LEFT", rf.val, "RIGHT", 8, 0)
                        else
                            rf.itBtn:SetPoint("LEFT", rf.lab, "RIGHT", 8, 0)
                        end
                        rf.itBtn:SetSize(16, 16)
                        rf.itIc:SetTexture(ItemIcon(showItem))
                        ItemTip(rf.itBtn, showItem)
                        local ir, ig, ib = ItemColor(showItem)
                        rf.itName:ClearAllPoints()
                        rf.itName:SetPoint("LEFT", rf.itBtn, "RIGHT", 4, 0)
                        rf.itName:SetText(ItemName(showItem))
                        rf.itName:SetTextColor(_G.DF_NS.VisualComp.RGB(ir, ig, ib))
                        rf.itBtn:Show()
                        rf.itName:Show()
                        PlaceHover(rf.nhb, rf.itName, showItem)
                        rf.dot:ClearAllPoints()
                        rf.dot:SetPoint("LEFT", rf.itName, "RIGHT", 8, 0)
                    else
                        rf.itBtn:Hide()
                        rf.itName:Hide()
                        if rf.nhb then rf.nhb:Hide() end
                        rf.val:ClearAllPoints()
                        rf.val:SetPoint("LEFT", rf.lab, "RIGHT", 8, 0)
                        rf.val:SetText(vtxt)
                        rf.val:Show()
                        rf.dot:ClearAllPoints()
                        rf.dot:SetPoint("LEFT", rf.val, "RIGHT", 8, 0)
                    end
                    local dotTxt = ""
                    if rv[3] and rv[3] ~= "" then
                        local dnum = tonumber(tostring(rv[3]):match("^%s*(%d+)%s*$"))
                        if dnum and not showItem and IdKind(dnum) == "item" then
                            rf.val:SetText("")
                            rf.itBtn:ClearAllPoints()
                            rf.itBtn:SetPoint("LEFT", rf.lab, "RIGHT", 8, 0)
                            rf.itBtn:SetSize(16, 16)
                            rf.itIc:SetTexture(ItemIcon(dnum))
                            ItemTip(rf.itBtn, dnum)
                            local dr, dg, db = ItemColor(dnum)
                            rf.itName:ClearAllPoints()
                            rf.itName:SetPoint("LEFT", rf.itBtn, "RIGHT", 4, 0)
                            rf.itName:SetText(ItemName(dnum))
                            rf.itName:SetTextColor(_G.DF_NS.VisualComp.RGB(dr, dg, db))
                            rf.itBtn:Show()
                            rf.itName:Show()
                            PlaceHover(rf.nhb, rf.itName, dnum)
                            rf.dot:ClearAllPoints()
                            rf.dot:SetPoint("LEFT", rf.itName, "RIGHT", 8, 0)
                            dotTxt = ""
                        else
                            dotTxt = "· " .. tostring(rv[3])
                        end
                    end
                    if not rf.itName:IsShown() then
                        if rf.nhb then rf.nhb:Hide() end
                    end
                    rf.dot:SetText(dotTxt)
                    if dotTxt ~= "" then rf.dot:Show() else rf.dot:Hide() end
                    rf.frame:Show()
                    ry = ry + 20
                end
            end
            for k = #rest + 1, 12 do
                local rf = f.rows[k]
                if rf then
                    rf.frame:Hide()
                    if rf.itBtn then rf.itBtn:Hide() end
                    if rf.itName then rf.itName:Hide() end
                end
            end
            local gy = ry
            local goH = 0
            if st.go and st.go ~= "" then
                f.go:ClearAllPoints()
                f.go:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -gy)
                f.go:SetWidth(STEP_W - 34 - 12)
                f.go:SetText(st.go)
                f.go:Show()
                goH = f.go.GetStringHeight and (f.go:GetStringHeight() or 18) or 18
                if type(goH) ~= "number" or goH < 14 then goH = 18 end
                gy = gy + goH + 4
            else
                f.go:Hide()
            end
            if st.note and st.note ~= "" then
                f.fn:ClearAllPoints()
                f.fn:SetPoint("TOPLEFT", f, "TOPLEFT", 34, -gy)
                f.fn:SetWidth(STEP_W - 34 - 12)
                f.fn:SetText(st.note)
                f.fn:Show()
                local nh = f.fn.GetStringHeight and (f.fn:GetStringHeight() or 18) or 18
                if type(nh) ~= "number" or nh < 14 then nh = 18 end
                gy = gy + nh + 2
            else
                f.fn:Hide()
            end
            local skd = st.skills
            if skd and f.sk then
                local colW = math.floor((STEP_W - 34 - 12 - 8) / 2)
                local colX = { 34, 34 + colW + 8 }
                local function listOf(col)
                    local l = {}
                    if col == 1 then
                        for i = 1, #(skd.mine or {}) do l[#l + 1] = skd.mine[i] end
                        for i = 1, #(skd.tree or {}) do l[#l + 1] = skd.tree[i] end
                    else
                        for i = 1, #(skd.boss or {}) do l[#l + 1] = skd.boss[i] end
                    end
                    return l
                end
                local titles = { "我的技能", "阿克蒙德的技能" }
                local maxRows = 0
                for col = 1, 2 do
                    local h = f.sk.hdr[col]
                    h:ClearAllPoints()
                    h:SetPoint("TOPLEFT", f, "TOPLEFT", colX[col], -gy)
                    h:SetText(titles[col])
                    h:Show()
                    local l = listOf(col)
                    if #l > maxRows then maxRows = #l end
                    for k = 1, 8 do
                        local r = f.sk.rows[col][k]
                        local skd2 = l[k]
                        if skd2 then
                            r.btn:ClearAllPoints()
                            r.btn:SetPoint("TOPLEFT", f, "TOPLEFT", colX[col], -(gy + 20 + (k - 1) * 20))
                            r.ic:SetTexture(skd2[3] and skd2[3] > 0 and skd2[3] or FALLBACK)
                            r.btn.__sk = skd2
                            r.btn:Show()
                            r.nm:ClearAllPoints()
                            r.nm:SetPoint("LEFT", r.btn, "RIGHT", 5, 0)
                            r.nm:SetWidth(colW - 21)
                            r.nm:SetText(skd2[2] or "")
                            r.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
                            r.nm:Show()
                            if r.hb then
                                local hw = r.nm.GetStringWidth and (r.nm:GetStringWidth() or 0) or 0
                                if type(hw) ~= "number" or hw < 8 then hw = 8 end
                                r.hb:ClearAllPoints()
                                r.hb:SetPoint("LEFT", r.nm, "LEFT", 0, 0)
                                r.hb:SetSize(hw, 16)
                                r.hb:SetScript("OnEnter", function(bb)
                                    if GameTooltip then
                                        GameTooltip:SetOwner(bb, "ANCHOR_RIGHT")
                                        GameTooltip:ClearLines()
                                        GameTooltip:AddLine(skd2[2] or "", 1, 1, 1)
                                        if skd2[4] and skd2[4] ~= "" then
                                            _G.DF_NS.VisualComp.AddLine(GameTooltip, skd2[4], 0.85, 0.85, 0.85, true)
                                        end
                                        GameTooltip:AddLine("技能 #" .. tostring(skd2[1]),_G.DF_NS.VisualComp.RGB( 0.55, 0.55, 0.55))
                                        GameTooltip:Show()
                                    end
                                end)
                                r.hb:Show()
                            end
                        else
                            r.btn:Hide()
                            r.nm:Hide()
                            if r.hb then r.hb:Hide() end
                        end
                    end
                end
                gy = gy + 20 + maxRows * 20 + 4
            elseif f.sk then
                for col = 1, 2 do
                    f.sk.hdr[col]:Hide()
                    for k = 1, 8 do
                        local r = f.sk.rows[col][k]
                        r.btn:Hide()
                        r.nm:Hide()
                        if r.hb then r.hb:Hide() end
                    end
                end
            end
            f:SetHeight(math.max(STEP_H, gy + 6))
            f:Show()
            if SetStepGlow then SetStepGlow(f, (qst ~= "done") and not LG.__glowDone) end
            if (qst ~= "done") and not LG.__glowDone then LG.__glowDone = true end
            y = y + f:GetHeight() + STEP_GAP
        else
            f:Hide()
        end
    end
    for i = #steps + 1, #LG.steps do LG.steps[i]:Hide() end

    local vi = 0
    local maxCards = #cards
    local cardW = math.floor((w - GAP) / 2)
    local cardX = { 0, cardW + GAP }
    local rowY = y
    local rowH = 0
    for i = 1, maxCards do
        local c = LG.vcards[i]
        local cd = cards[i]
        if c and cd then
            local col = (i - 1) % 2
            if col == 0 then rowY = y; rowH = 0 end
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", LG.ch, "TOPLEFT", cardX[col + 1], -rowY)
            local cin = cd.cin or cd.rid
            if cin then
                c.cbtn:ClearAllPoints()
                c.cbtn:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -6)
                c.cbtn:SetSize(16, 16)
                c.cic:SetTexture(ItemIcon(cin))
                ItemTip(c.cbtn, cin)
                c.cbtn:Show()
                c.vt:SetPoint("LEFT", c.cbtn, "RIGHT", 5, 0)
            else
                c.cbtn:Hide()
                c.vt:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -7)
            end
            c.vt:SetText(cd.title or "")
            if cin then
                PlaceHover(c.thb, c.vt, cin)
            else
                if c.thb then c.thb:Hide() end
            end
            if c.vchip then
                c.vchip:ClearAllPoints()
                c.vchip:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -8)
                SetChip(c.vchip, cd.prof or "", hui and hui.ChipColors and hui.ChipColors.info or INK_MINE)
            end
            local my = 8 + 18 + 4
            local k = 1
            local ms = cd.mats
            if type(ms) == "table" then
                for j = 1, #ms do
                    local m = c.mats[k]
                    if m then
                        local pair = ms[j]
                        local mid, cnt = pair[1], pair[2]
                        if mid then
                            local mr, mg, mb = ItemColor(mid)
                            m.btn:ClearAllPoints()
                            m.btn:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                            m.btn:SetSize(16, 16)
                            m.ic:SetTexture(ItemIcon(mid))
                            ItemTip(m.btn, mid)
                            m.btn:Show()
                            m.nm:ClearAllPoints()
                            m.nm:SetPoint("LEFT", m.btn, "RIGHT", 4, 0)
                            m.nm:SetText(ItemName(mid))
                            m.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(mr, mg, mb))
                            m.nm:Show()
                            PlaceHover(m.hb, m.nm, mid)
                            m.cnt:ClearAllPoints()
                            m.cnt:SetPoint("RIGHT", c, "RIGHT", -10, 0)
                            m.cnt:SetPoint("LEFT", m.nm, "RIGHT", 4, 0)
                            m.cnt:SetText("×" .. tostring(cnt or 1))
                            m.cnt:Show()
                        end
                        k = k + 1
                        my = my + 20
                    end
                end
            end
            for j = k, #c.mats do
                local m = c.mats[j]
                m.btn:Hide()
                m.nm:Hide()
                m.cnt:Hide()
                if m.hb then m.hb:Hide() end
            end
            if cd.npc and cd.npc[1] and cd.npc[1] ~= "" then
                c.npcFS:ClearAllPoints()
                c.npcFS:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                c.npcFS:SetWidth(cardW - 20)
                c.npcFS:SetText("NPC " .. cd.npc[1] .. (cd.npc[3] and (" · " .. cd.npc[3]) or ""))
                c.npcFS:Show()
                local nh = c.npcFS.GetStringHeight and (c.npcFS:GetStringHeight() or 18) or 18
                if type(nh) ~= "number" or nh < 14 then nh = 18 end
                my = my + nh + 2
            else
                c.npcFS:Hide()
            end
            local qn = 0
            if type(cd.quest) == "table" and #cd.quest > 0 then
                c.qlab:ClearAllPoints()
                c.qlab:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                c.qlab:SetText("任务物品")
                c.qlab:Show()
                my = my + 20
                for j = 1, #cd.quest do
                    local q = c.qPool[qn + 1]
                    local qd = cd.quest[j]
                    if q and qd then
                        local qid, qcnt = qd[1], qd[2]
                        if qid then
                            q.btn:ClearAllPoints()
                            q.btn:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                            q.btn:SetSize(16, 16)
                            q.ic:SetTexture(ItemIcon(qid))
                            ItemTip(q.btn, qid)
                            q.btn:Show()
                            local qr, qg, qb = ItemColor(qid)
                            q.nm:ClearAllPoints()
                            q.nm:SetPoint("LEFT", q.btn, "RIGHT", 4, 0)
                            q.nm:SetText(ItemName(qid))
                            q.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
                            q.nm:Show()
                            PlaceHover(q.hb, q.nm, qid)
                            if qcnt and qcnt > 0 then
                                q.cnt:ClearAllPoints()
                                q.cnt:SetPoint("LEFT", q.nm, "RIGHT", 4, 0)
                                q.cnt:SetText("×" .. tostring(qcnt))
                                q.cnt:Show()
                            else
                                q.cnt:Hide()
                            end
                            qn = qn + 1
                            my = my + 20
                        end
                    end
                end
            else
                c.qlab:Hide()
            end
            for j = qn + 1, #c.qPool do
                local q = c.qPool[j]
                q.btn:Hide()
                q.nm:Hide()
                q.cnt:Hide()
                if q.hb then q.hb:Hide() end
            end
            local xn = 0
            if type(cd.extra) == "table" then
                for j = 1, #cd.extra do
                    local xf = c.xPool[xn + 1]
                    if xf then
                        xf:ClearAllPoints()
                        xf:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                        xf:SetWidth(cardW - 20)
                        xf:SetText(cd.extra[j] or "")
                        xf:Show()
                        local xh = xf.GetStringHeight and (xf:GetStringHeight() or 18) or 18
                        if type(xh) ~= "number" or xh < 14 then xh = 18 end
                        my = my + xh + 4
                        xn = xn + 1
                    end
                end
            end
            for j = xn + 1, #c.xPool do c.xPool[j]:Hide() end
            c.vr:ClearAllPoints()
            c.vr:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
            c.vr:SetWidth(cardW - 20)
            c.vr:SetText(cd.rare or "")
            if cd.rareid then
                c.vr:Hide()
                c.rbtn:ClearAllPoints()
                c.rbtn:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
                c.rbtn:SetSize(16, 16)
                c.ric:SetTexture(ItemIcon(cd.rareid))
                ItemTip(c.rbtn, cd.rareid)
                local rr2, rg2, rb2 = ItemColor(cd.rareid)
                c.rnm:ClearAllPoints()
                c.rnm:SetPoint("LEFT", c.rbtn, "RIGHT", 4, 0)
                c.rnm:SetText(ItemName(cd.rareid))
                c.rnm:SetTextColor(_G.DF_NS.VisualComp.RGB(rr2, rg2, rb2))
                c.rbtn:Show()
                c.rnm:Show()
                PlaceHover(c.rhb, c.rnm, cd.rareid)
                my = my + 20
            else
                c.rbtn:Hide()
                c.rnm:Hide()
                if c.rhb then c.rhb:Hide() end
                local rh = c.vr.GetStringHeight and (c.vr:GetStringHeight() or 18) or 18
                if type(rh) ~= "number" or rh < 14 then rh = 18 end
                my = my + rh + 4
            end
            c.vs:ClearAllPoints()
            c.vs:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -my)
            c.vs:SetWidth(cardW - 20)
            c.vs:SetText(cd.place or "")
            local sh = c.vs.GetStringHeight and (c.vs:GetStringHeight() or 18) or 18
            if type(sh) ~= "number" or sh < 14 then sh = 18 end
            my = my + sh + 8
            local h1 = math.max(92, my)
            c:SetSize(cardW, h1)
            c:Show()
            if h1 > rowH then rowH = h1 end
            if col == 1 then y = rowY + rowH + GAP end
            vi = i
        else
            if c then c:Hide() end
        end
    end
    if vi % 2 == 1 then y = rowY + rowH + GAP end
    for i = maxCards + 1, #LG.vcards do LG.vcards[i]:Hide() end

    if p.foot and p.foot ~= "" then
        LG.foot:ClearAllPoints()
        LG.foot:SetPoint("TOPLEFT", LG.ch, "TOPLEFT", 0, -y)
        LG.foot:SetWidth(w)
        LG.foot:SetText(p.foot)
        LG.foot:Show()
        local fh = LG.foot.GetStringHeight and (LG.foot:GetStringHeight() or 18) or 18
        if type(fh) ~= "number" or fh < 14 then fh = 18 end
        y = y + fh
    else
        LG.foot:Hide()
    end

    LG.ch:SetHeight(math.max(10, y + 10))
    LG.lv = 0
    LG.SetV(0)
end

function LG.Hide()
    if LG.host then LG.host:Hide() end
    for i = 1, #(LG.lcards or {}) do LG.lcards[i]:Hide() end
    for i = 1, #(LG.steps or {}) do
        local f = LG.steps[i]
        f:Hide()
        for k = 1, 12 do
            local rf = f.rows and f.rows[k]
            if rf then
                if rf.itBtn then rf.itBtn:Hide() end
                if rf.itName then rf.itName:Hide() end
            end
        end
        if f.sk then
            for col = 1, 2 do
                if f.sk.hdr[col] then f.sk.hdr[col]:Hide() end
                for k = 1, 8 do
                    local r = f.sk.rows[col][k]
                    if r then
                        r.btn:Hide()
                        r.nm:Hide()
                        if r.hb then r.hb:Hide() end
                    end
                end
            end
        end
    end
    for i = 1, #(LG.vcards or {}) do
        local c = LG.vcards[i]
        c:Hide()
        for j = 1, #(c.mats or {}) do
            local m = c.mats[j]
            m.btn:Hide()
            m.nm:Hide()
            m.cnt:Hide()
        end
        if c.rbtn then c.rbtn:Hide() end
        if c.rnm then c.rnm:Hide() end
        if c.npcFS then c.npcFS:Hide() end
        if c.qlab then c.qlab:Hide() end
        for j = 1, #(c.qPool or {}) do
            local q = c.qPool[j]
            q.btn:Hide()
            q.nm:Hide()
            q.cnt:Hide()
            if q.hb then q.hb:Hide() end
        end
        for j = 1, #(c.xPool or {}) do c.xPool[j]:Hide() end
    end
    if LG.card then LG.card:Hide() end
    if LG.title then LG.title:Hide() end
    if LG.rTitle then LG.rTitle:Hide() end
    if LG.rSub then LG.rSub:Hide() end
    if LG.foot then LG.foot:Hide() end
    if LG.note then LG.note:Hide() end
    for i = 1, #(LG.rows or {}) do
        local r = LG.rows[i]
        if r.lab then r.lab:Hide() end
        if r.val then r.val:Hide() end
        if r.dot then r.dot:Hide() end
        if r.itBtn then r.itBtn:Hide() end
        if r.itName then r.itName:Hide() end
        if r.nhb then r.nhb:Hide() end
    end
    if LG.track then LG.track:Hide() end
    if LG.thumb then LG.thumb:Hide() end
    LG.shown = false
end

function LG.Render()
    if not TT.built then return end
    Build()
    if not LG.built then return end
    LG.host:Show()
    LG.card:Show()
    LG.title:Show()
    LG.rTitle:Show()
    LG.rSub:Show()
    LG.shown = true
    local idx, p = CurPage()
    PaintLeft(idx)
    PaintRight(p)
end

LG.Has = function()
    return type(G) == "table" and type(G.pages) == "table" and #G.pages > 0
end
end)()
end

do
local ns = _G.DF_NS or ns
ns.ClassBiome = {
    meta = { source = "wowhead", updated = "2026-12-21" },

    biomes = {
        {
            key = "forest", cn = "森林与草原", en = "Forest and Grassland",
             tips = { "森林", "草地" },
            areas = "50", items = "22",
            areasBy = { ek = { "阿拉希高地", "藏宝海湾（荆棘谷）", "丹莫罗", "暮色森林", "东瘟疫之地", "艾尔文森林", "希尔斯布莱德丘陵", "辛特兰", "洛克莫丹", "赤脊山", "河林", "银松森林", "暴风城", "荆棘谷", "悲伤沼泽", "提瑞斯法林地", "西瘟疫之地", "西部荒野", "湿地" }, kali = { "灰谷", "艾萨拉", "黑海岸", "达纳苏斯", "尘泥沼泽", "费伍德森林", "菲拉斯", "月光林地", "海加尔山", "莫高雷", "辛德拉", "石爪山脉", "泰达希尔", "萨兰纳尔（菲拉斯）", "安戈洛环形山", "冬泉谷" }, dun = { "奥特兰克山谷", "阿拉希盆地", "黑喉要塞", "暗矛群岛", "厄运之槌", "挖掘场：湿地", "克罗多克要塞", "影牙城堡", "塑造者平台", "瓦拉纳尔（泽弗拉斯岛）", "战歌峡谷", "泽风岛", "祖尔格拉布" } },
            list = {
                { 287043, "戒指", 60, 55, "", "移动速度提高" },
                { 279891, "披风", 57, 1, "", "移动速度提高" },
                { 279892, "披风", 57, 1, "", "每 5 秒恢复法力" },
                { 18470, "饰品", 62, nil, "", "精神提高" },
                { 19120, "饰品", 51, nil, "攻击强度提高", "攻击强度加成变为 3 倍" },
                { 270275, "饰品", 51, nil, "攻击强度提高", "攻击强度加成变为 3 倍" },
                { 270225, "饰品", 51, nil, "法术伤害与治疗提高", "法术伤害与治疗加成变为 3 倍" },
                { 270276, "饰品", 51, nil, "法术伤害与治疗提高", "法术伤害与治疗加成变为 3 倍" },
                { 270226, "饰品", 50, nil, "短时间内全属性提高", "效果与持续时间翻倍" },
                { 277910, "饰品", 40, 35, "昏迷并持续治疗自己", "短时间额外获得耐力" },
                { 21566, "饰品", 25, 20, "法术穿透魔法抗性", "额外获得法术穿透" },
                { 21565, "饰品", 45, 40, "法术穿透魔法抗性", "额外获得法术穿透" },
                { 21568, "饰品", 25, 20, "所有抗性提高", "额外获得抗性" },
                { 21567, "饰品", 45, 40, "所有抗性提高", "额外获得抗性" },
                { 271905, "饰品", 38, 33, "每 5 秒恢复法力", "每 5 秒额外恢复法力" },
                { 271903, "饰品", 53, 48, "每 5 秒恢复法力", "每 5 秒额外恢复法力" },
                { 272059, "饰品", 38, 33, "每 5 秒恢复法力", "每 5 秒额外恢复法力" },
                { 272061, "饰品", 53, 48, "每 5 秒恢复法力", "每 5 秒额外恢复法力" },
                { 271904, "饰品", 38, 33, "所有抗性提高", "额外获得抗性" },
                { 271906, "饰品", 53, 48, "所有抗性提高", "额外获得抗性" },
                { 272062, "饰品", 38, 33, "所有抗性提高", "额外获得抗性" },
                { 272060, "饰品", 53, 48, "所有抗性提高", "额外获得抗性" },
            },
        },
        {
            key = "marsh", cn = "泥沼与沼泽", en = "Marsh and Swamp",
             tips = { "泥沼", "沼泽" },
            areas = "13", items = "1",
            areasBy = { ek = { "河林", "悲伤沼泽", "湿地" }, kali = { "黑海岸", "尘泥沼泽", "菲拉斯", "安戈洛环形山" }, dun = { "沉没之城", "挖掘场：湿地", "玛拉顿", "塑造者平台", "阿塔哈卡神庙", "哀嚎洞穴" } },
            list = {
                { 12930, "饰品", 60, 55, "法术伤害与治疗提高", "法术伤害与治疗加成翻倍" },
            },
        },
        {
            key = "wasteland", cn = "废土", en = "Wasteland",
             tips = { "废土" },
            areas = "24", items = "3",
            areasBy = { ek = { "荒芜之地", "诅咒之地", "燃烧平原", "逆风小径", "东瘟疫之地", "灼热峡谷", "银松森林", "提瑞斯法林地", "幽暗城", "西瘟疫之地", "西部荒野" }, kali = { "贫瘠之地", "凄凉之地", "杜隆塔尔", "费伍德森林", "奥格瑞玛", "辛德拉", "希利苏斯", "塔纳利斯" }, dun = { "剃刀高地", "剃刀沼泽", "洛丹伦废墟", "斯坦索姆", "祖尔法拉克" } },
            list = {
                { 277950, "饰品", 40, 35, "「吃饱喝足」增益持续时间延长", "「吃饱喝足」增益持续时间进一步延长" },
                { 11302, "饰品", 52, 47, "近战受击时几率获得吸收伤害的神圣护盾", "触发几率翻倍" },
                { 20512, "饰品", 52, nil, "恢复法力", "恢复的法力翻倍" },
            },
        },
        {
            key = "desert", cn = "沙漠", en = "Desert",
             tips = { "沙漠" },
            areas = "15", items = "3",
            areasBy = { ek = { "荒芜之地", "诅咒之地" }, kali = { "贫瘠之地", "凄凉之地", "杜隆塔尔", "安其拉大门", "奥格瑞玛", "希利苏斯", "塔纳利斯", "千针石林" }, dun = { "安其拉", "安其拉废墟", "安其拉神殿", "奥达曼", "祖尔法拉克" } },
            list = {
                { 274648, "饰品", 47, 42, "", "坐骑速度提高" },
                { 277844, "饰品", 40, 35, "短时间内移动速度提高", "脱战时额外获得移动速度与隐身" },
                { 286556, "饰品", 53, nil, "降低附近敌人的移动速度", "减速效果更强" },
            },
        },
        {
            key = "snowy", cn = "雪地", en = "Snowy",
             tips = { "雪地", "冰雪" },
            areas = "4", items = "2",
            areasBy = { ek = { "奥特兰克山脉", "丹莫罗" }, kali = { "冬泉谷" }, dun = { "奥特兰克山谷" } },
            list = {
                { 249469, "饰品", 55, nil, "短时间内冰霜与暗影法术伤害提高", "法术伤害加成翻倍" },
                { 274760, "饰品", 55, nil, "标记一个目标，在你命中若干次法术或攻击后造成火焰伤害", "所需法术或攻击次数减半" },
            },
        },
        {
            key = "mountainous", cn = "山地", en = "Mountainous",
             tips = { "山地" },
            areas = "26", items = "1",
            areasBy = { ek = { "奥特兰克山脉", "阿拉希高地", "荒芜之地", "黑石山", "燃烧平原", "逆风小径", "丹莫罗", "希尔斯布莱德丘陵", "辛特兰", "洛克莫丹", "赤脊山", "灼热峡谷", "荆棘谷" }, kali = { "艾萨拉", "贫瘠之地", "海加尔山", "莫高雷", "石爪山脉", "千针石林", "雷霆崖", "冬泉谷" }, dun = { "奥特兰克山谷", "阿拉希盆地", "黑喉要塞", "克罗多克要塞", "泽风岛" } },
            list = {
                { 11819, "饰品", 59, nil, "持续恢复法力", "恢复的法力翻倍" },
            },
        },
        {
            key = "haunted", cn = "魂萦", en = "Haunted",
             tips = { "魂萦" },
            areas = "27", items = "3",
            areasBy = { ek = { "逆风小径", "暮色森林", "东瘟疫之地", "银松森林", "悲伤沼泽", "提瑞斯法林地", "幽暗城", "西瘟疫之地" }, kali = { "费伍德森林", "辛德拉" }, dun = { "厄运之槌", "沉没之城", "领主大厅", "玛拉顿", "纳克萨玛斯", "剃刀高地", "洛丹伦废墟", "血色修道院", "通灵学院", "影牙城堡", "斯坦索姆", "阿塔哈卡神庙", "祖尔法拉克", "祖尔格拉布" } },
            list = {
                { 11302, "饰品", 52, nil, "近战受击时几率获得吸收伤害的神圣护盾", "触发几率翻倍" },
                { 20512, "饰品", 52, nil, "恢复法力", "恢复的法力翻倍" },
                { 18472, "饰品", 62, nil, "", "每 5 秒恢复法力" },
            },
        },
        {
            key = "underground", cn = "地下", en = "Cavernous or Underground",
             tips = { "地下", "洞穴" },
            areas = "17", items = "1",
            areasBy = { ek = { "铁炉堡", "幽暗城" }, kali = { "-" }, dun = { "奥卡兹监狱", "黑喉要塞", "黑石深渊", "黑石塔", "黑翼之巢", "死亡矿井", "诺莫瑞根", "领主大厅", "玛拉顿", "熔火之心", "奥妮克希亚的巢穴", "怒焰裂谷", "监狱", "奥达曼", "哀嚎洞穴" } },
            list = {
                { 18469, "饰品", 62, nil, "", "精神提高" },
            },
        },
        {
            key = "stronghold", cn = "要塞与城市", en = "Stronghold or City",
             tips = { "要塞", "城市" },
            areas = "46", items = "1",
            areasBy = { ek = { "黑石山", "藏宝海湾（荆棘谷）", "铁炉堡", "暴风城", "幽暗城" }, kali = { "达纳苏斯", "永望镇（冬泉谷）", "加基森（塔纳利斯）", "安其拉大门", "奥格瑞玛", "雷霆崖" }, dun = { "安其拉", "奥卡兹监狱", "黑暗深渊", "黑喉要塞", "黑石深渊", "黑石塔", "黑翼之巢", "达拉然城", "达拉然（达拉然城）", "死亡矿井", "厄运之槌", "沉没之城", "诺莫瑞根", "领主大厅", "克罗多克要塞", "纳克萨玛斯", "剃刀高地", "剃刀沼泽", "安其拉废墟", "洛丹伦废墟", "血色修道院", "通灵学院", "影牙城堡", "监狱", "斯坦索姆", "安其拉神殿", "阿塔哈卡神庙", "奥达曼", "瓦拉纳尔（泽弗拉斯岛）", "战歌峡谷", "祖尔法拉克", "祖尔格拉布" } },
            list = {
                { 279863, "颈部", 43, 38, "法术与效果的治疗量最多 +11、伤害最多 +4", "翻倍" },
                { 19287, "饰品", 65, 60, "近战伤害敌人时几率治疗持有者 158 到 238 点", "触发频率翻倍" },
            },
        },
        {
            key = "volcanic", cn = "火山", en = "Volcanic",
             tips = { "火山" },
            areas = "-", items = "1",
            areasBy = { ek = {  }, kali = {  }, dun = {  } },
            list = {
                { 249470, "饰品", 55, 50, "短时间内攻击强度提高", "攻击强度加成翻倍" },
            },
        },
    },

    byzone = {
        { key = "ek", cn = "东部王国", en = "Eastern Kingdoms", rows = {
            { "奥特兰克山脉", "雪地, 山地" },
            { "阿拉希高地", "森林与草原, 山地" },
            { "荒芜之地", "废土, 沙漠, 山地" },
            { "黑石山", "山地, 要塞与城市" },
            { "诅咒之地", "废土, 沙漠" },
            { "藏宝海湾（荆棘谷）", "森林与草原, 要塞与城市" },
            { "燃烧平原", "废土, 山地" },
            { "逆风小径", "废土, 山地, 魂萦" },
            { "丹莫罗", "森林与草原, 雪地, 山地" },
            { "暮色森林", "森林与草原, 魂萦" },
            { "东瘟疫之地", "森林与草原, 废土, 魂萦" },
            { "艾尔文森林", "森林与草原" },
            { "希尔斯布莱德丘陵", "森林与草原, 山地" },
            { "辛特兰", "森林与草原, 山地" },
            { "铁炉堡", "地下, 要塞与城市" },
            { "洛克莫丹", "森林与草原, 山地" },
            { "赤脊山", "森林与草原, 山地" },
            { "河林", "森林与草原, 泥沼与沼泽" },
            { "灼热峡谷", "废土, 山地" },
            { "银松森林", "森林与草原, 废土, 魂萦" },
            { "暴风城", "森林与草原, 要塞与城市" },
            { "荆棘谷", "森林与草原, 山地" },
            { "悲伤沼泽", "森林与草原, 泥沼与沼泽, 魂萦" },
            { "提瑞斯法林地", "森林与草原, 废土, 魂萦" },
            { "幽暗城", "废土, 魂萦, 地下, 要塞与城市" },
            { "西瘟疫之地", "森林与草原, 废土, 魂萦" },
            { "西部荒野", "森林与草原, 废土" },
            { "湿地", "森林与草原, 泥沼与沼泽" },
        } },
        { key = "kali", cn = "卡利姆多", en = "Kalimdor", rows = {
            { "灰谷", "森林与草原" },
            { "艾萨拉", "森林与草原, 山地" },
            { "贫瘠之地", "废土, 沙漠, 山地" },
            { "黑海岸", "森林与草原, 泥沼与沼泽" },
            { "达纳苏斯", "森林与草原, 要塞与城市" },
            { "凄凉之地", "废土, 沙漠" },
            { "杜隆塔尔", "废土, 沙漠" },
            { "尘泥沼泽", "森林与草原, 泥沼与沼泽" },
            { "永望镇（冬泉谷）", "要塞与城市" },
            { "费伍德森林", "森林与草原, 废土, 魂萦" },
            { "菲拉斯", "森林与草原, 泥沼与沼泽" },
            { "加基森（塔纳利斯）", "要塞与城市" },
            { "安其拉大门", "沙漠, 要塞与城市" },
            { "月光林地", "森林与草原" },
            { "海加尔山", "森林与草原, 山地" },
            { "莫高雷", "森林与草原, 山地" },
            { "奥格瑞玛", "废土, 沙漠, 要塞与城市" },
            { "辛德拉", "森林与草原, 废土, 魂萦" },
            { "希利苏斯", "废土, 沙漠" },
            { "石爪山脉", "森林与草原, 山地" },
            { "塔纳利斯", "废土, 沙漠" },
            { "泰达希尔", "森林与草原" },
            { "萨兰纳尔（菲拉斯）", "森林与草原" },
            { "千针石林", "沙漠, 山地" },
            { "雷霆崖", "山地, 要塞与城市" },
            { "安戈洛环形山", "森林与草原, 泥沼与沼泽" },
            { "冬泉谷", "森林与草原, 雪地, 山地" },
        } },
        { key = "dun", cn = "副本", en = "Dungeon, Raid and Other Area", rows = {
            { "奥卡兹监狱", "地下, 要塞与城市" },
            { "黑暗深渊", "要塞与城市" },
            { "黑喉要塞", "森林与草原, 山地, 地下, 要塞与城市" },
            { "黑石深渊", "地下, 要塞与城市" },
            { "黑石塔", "地下, 要塞与城市" },
            { "黑翼之巢", "地下, 要塞与城市" },
            { "达拉然城", "要塞与城市" },
            { "达拉然（达拉然城）", "要塞与城市" },
            { "死亡矿井", "地下, 要塞与城市" },
            { "厄运之槌", "森林与草原, 魂萦, 要塞与城市" },
            { "沉没之城", "泥沼与沼泽, 魂萦, 要塞与城市" },
            { "挖掘场：湿地", "森林与草原, 泥沼与沼泽" },
            { "诺莫瑞根", "地下, 要塞与城市" },
            { "领主大厅", "魂萦, 地下, 要塞与城市" },
            { "克罗多克要塞", "森林与草原, 山地, 要塞与城市" },
            { "玛拉顿", "泥沼与沼泽, 魂萦, 地下" },
            { "熔火之心", "地下" },
            { "奥妮克希亚的巢穴", "地下" },
            { "怒焰裂谷", "地下" },
            { "剃刀高地", "废土, 魂萦, 要塞与城市" },
            { "剃刀沼泽", "废土, 要塞与城市" },
            { "洛丹伦废墟", "废土, 魂萦, 要塞与城市" },
            { "血色修道院", "魂萦, 要塞与城市" },
            { "通灵学院", "魂萦, 要塞与城市" },
            { "影牙城堡", "森林与草原, 魂萦, 要塞与城市" },
            { "塑造者平台", "森林与草原, 泥沼与沼泽" },
            { "监狱", "地下, 要塞与城市" },
            { "斯坦索姆", "废土, 魂萦, 要塞与城市" },
            { "奥达曼", "沙漠, 地下, 要塞与城市" },
            { "哀嚎洞穴", "泥沼与沼泽, 地下" },
            { "泽风岛", "森林与草原, 山地" },
            { "祖尔法拉克", "废土, 沙漠, 魂萦, 要塞与城市" },
        } },
        { key = "pvp", cn = "战场", en = "PvP Battleground", rows = {
            { "奥特兰克山谷", "森林与草原, 雪地, 山地" },
            { "阿拉希盆地", "森林与草原, 山地" },
            { "战歌峡谷", "森林与草原, 要塞与城市" },
            { "暗矛群岛", "森林与草原" },
        } },
    },

    zoneitems = {
        { 2042, "双手法杖", 24, nil, "移动速度提高", "艾尔文森林、西部荒野、赤脊山、死亡矿井" },
        { 251533, "双手斧", 24, nil, "移动速度提高", "银松森林、希尔斯布莱德丘陵" },
        { 251534, "双手法杖", 24, nil, "移动速度提高", "银松森林、希尔斯布莱德丘陵" },
        { 6321, "戒指", 26, 21, "移动速度提高", "提瑞斯法林地、银松森林、影牙城堡" },
        { 6693, "戒指", 35, 30, "移动速度提高", "贫瘠之地、千针石林、剃刀沼泽、剃刀高地" },
        { 285089, "戒指", 39, 34, "移动速度提高", "尘泥沼泽、悲伤沼泽" },
        { 281598, "颈部", 57, 52, "移动速度提高", "海加尔山" },
        { 18706, "饰品", 40, 35, "受到的伤害降低", "战争之环、大兽穴" },
        { 19024, "饰品", 55, 50, "受到的伤害降低", "战争之环、大兽穴" },
    },

    setbonuses = {
        { "腐根者礼装", "魂萦 + 废土", "-" },
    },
    creatures = {
        { key = "beast", cn = "野兽", tip = "野兽", ink = { 0.8, 0.55, 0.25 }, items = {
            1465, 3566, 4771, 6314, 7756, 8180, 10727, 11906, 11907, 15782, 15783, 16658,
            19991, 217314, 219345, 272998, 274292, 274609, 275296, 276338, 278278, 284573, 285100, 286534,
            286568,
        } },
        { key = "dragonkin", cn = "龙类", tip = "龙类", ink = { 0.9, 0.38, 0.22 }, items = {
            12463, 18348, 22268, 278461, 282778, 289302,
        } },
        { key = "demon", cn = "恶魔", tip = "恶魔", ink = { 0.68, 0.45, 0.9 }, items = {
            10659, 10696, 10697, 10698, 13044, 18467, 18471, 18715, 23206, 23207, 219345, 275742,
            276337, 276786, 278990, 280206, 280573,
        } },
        { key = "undead", cn = "亡灵", tip = "亡灵", ink = { 0.55, 0.78, 0.95 }, items = {
            867, 6695, 7731, 10573, 10758, 10805, 11920, 13017, 13209, 13246, 13382, 13544,
            19812, 23078, 23081, 23082, 23084, 23206, 23207, 249397, 273817, 275347, 276419, 278229,
            278440, 279864, 279888, 280206,
        } },
        { key = "elemental", cn = "元素", tip = "元素生物", ink = { 0.25, 0.62, 0.6 }, items = {
            2169, 5444, 6953, 8708, 9391, 9418, 17733, 17943, 18388, 279835, 279836,
        } },
        { key = "humanoid", cn = "人形生物", tip = "人形生物", ink = { 0.6, 0.6, 0.66 }, items = {
            7683, 10726, 11702, 13019, 273456, 273809, 279899, 284231, 284702, 285095, 285328, 286568,
        } },
        { key = "mechanical", cn = "机械", tip = "机械", ink = { 0.35, 0.42, 0.85 }, items = {
            7506, 9418, 9446, 17733, 18388, 18537, 275700,
        } },
    },
    utilities = {
        { key = "speed", cn = "移动速度", kw = { "移动速度", "奔跑速度", "坐骑速度", "游泳速度" }, items = {
                2042, 2820, 4984, 6321, 6693, 7391, 10724, 11122, 13505, 18410, 20048, 20049,
                20050, 20051, 20052, 20053, 20054, 20091, 20092, 20093, 20094, 20095, 20096, 20100,
                20101, 20102, 20109, 20110, 20111, 20112, 20113, 20114, 20121, 20122, 20123, 20127,
                20128, 20129, 20154, 20155, 20156, 20157, 20159, 20160, 20161, 20162, 20167, 20168,
                20169, 20170, 20181, 20182, 20183, 20185, 20186, 20187, 20188, 20189, 20199, 20200,
                20201, 20202, 20208, 20209, 20210, 20211, 251533, 251534, 274648, 276895, 277844, 278211,
                278316, 278975, 279861, 279862, 279891, 280074, 281598, 282631, 284266, 285089, 287010, 287043,
        } },
        { key = "water", cn = "水下与游泳", kw = { "水下", "游泳", "呼吸" }, items = {
                7052, 9452, 10506, 18411, 19979, 21526, 260308, 273084, 284699, 286646, 286998,
        } },
        { key = "stealth", cn = "潜行", kw = { "潜行" }, items = {
                7953, 8197, 10625, 13385, 20255, 22003, 226829, 226831, 226851, 274042, 278480, 278503,
                279488,
        } },
        { key = "detect", cn = "侦测潜行", kw = { "侦测", "察觉" }, items = {
                6319, 10501, 16397, 16448, 16496, 16555, 18313, 19998, 22863, 23280, 272464, 272520,
                272614, 272709, 272757, 273368, 273377, 273382, 273391, 273399, 273411, 273419, 275671, 276877,
                278419,
        } },
        { key = "prof", cn = "专业技能", kw = { "钓鱼技能", "采矿技能", "草药学技能", "剥皮技能", "锻造技能", "制皮技能", "裁缝技能", "附魔技能", "炼金技能", "工程学技能", "烹饪技能", "急救技能" }, items = {
                5444, 6365, 6367, 7349, 7996, 10542, 10919, 12225, 12709, 19022, 19969, 19970,
                19972, 269716, 275028, 282655, 284400, 285094,
        } },
        { key = "wskill", cn = "武器技能", kw = { "技能提高" }, items = {
                4548, 7951, 9414, 12775, 13056, 20005, 21126, 274929, 275669, 276102, 278477, 280016,
                280988, 286616,
        } },
        { key = "cc", cn = "控制抗性", kw = { "击中的几率降低" }, items = {
                1155, 6723, 10837, 11726, 12556, 17739, 17759, 18425, 19986, 22257, 270095, 273645,
                273820, 278236, 278259, 278436, 278504, 278944, 278965, 280081, 280213,
        } },
    },
}
end
do
(function()
local ns = _G.DF_NS or {}

local Host = ns.ProfHost
if type(Host) ~= "table" then return end
local TT = ns.TierModule
if type(TT) ~= "table" then return end
local D = ns.ClassBiome
if type(D) ~= "table" or type(D.biomes) ~= "table" then return end

local DG = Host.DG
local MakeFS = Host.MakeFS
local NewButton, SetButtonSelected = Host.NewButton, Host.SetButtonSelected
local C_GOLD, C_GREY, C_DIM, C_WHITE, C_TEXT = Host.C_GOLD, Host.C_GREY, Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local C_GREEN = Host.C_GREEN or { 0.25, 0.85, 0.35 }
local FALLBACK = Host.FALLBACK_ICON
local L = ns.L
local format = string.format

local BI = {}
ns.BiomeUI = BI

local W = TT.RIGHT_W or 748
local HDR_Y = 14
local SUB_Y = 42
local SUB_H = 24
local SUB_W = 70
local SUB_STEP = 78
local VP_Y = 74
local VP_H = 546

local SUBLABEL = { "地形物品", "区域查询", "区域专属", "生物类型", "功能装备" }
local ZFLAB = { "东部王国", "卡利姆多", "副本", "战场" }

local function DB()
    local db = ns.ClassDB and ns.ClassDB()
    if not db then return { biomeSub = 1, biomeIdx = 1, biomeZf = 1 } end
    if not db.tier then db.tier = {} end
    local s = db.tier
    if s.biomeSubV ~= 2 then
        if s.biomeSub == 4 then s.biomeSub = 3
        elseif s.biomeSub == 3 then s.biomeSub = 2
        elseif s.biomeSub == 2 then s.biomeSub = 1
        end
        s.biomeSubV = 2
    end
    if type(s.biomeSub) ~= "number" or s.biomeSub < 1 or s.biomeSub > #SUBLABEL then s.biomeSub = 1 end
    if type(s.biomeIdx) ~= "number" or s.biomeIdx < 1 or s.biomeIdx > #D.biomes then s.biomeIdx = 1 end
    if type(s.biomeZf) ~= "number" or s.biomeZf < 1 or s.biomeZf > 4 then s.biomeZf = 1 end
    if type(s.biomeLv) ~= "number" or s.biomeLv < 1 or s.biomeLv > 5 then s.biomeLv = 1 end
    if type(s.biomeTf) ~= "number" or s.biomeTf < 1 or s.biomeTf > #D.biomes + 1 then s.biomeTf = 1 end
    local nCr = (type(D.creatures) == "table") and #D.creatures or 0
    if type(s.biomeCrSlot) ~= "number" or s.biomeCrSlot < 1 then s.biomeCrSlot = 1 end
    if type(s.biomeCrEff) ~= "number" or s.biomeCrEff < 1 or s.biomeCrEff > 6 then s.biomeCrEff = 1 end
    if type(s.biomeCr) ~= "number" or s.biomeCr < 1 or s.biomeCr > nCr then s.biomeCr = 1 end
    local nUtil = (type(D.utilities) == "table") and #D.utilities or 0
    if type(s.biomeUtil) ~= "number" or s.biomeUtil < 1 or s.biomeUtil > nUtil then s.biomeUtil = 1 end
    if type(s.biomeUtilSlot) ~= "number" or s.biomeUtilSlot < 1 then s.biomeUtilSlot = 1 end
    return s
end

local function ItemName(id)
    if not id then return "" end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local n = C_Item.GetItemInfo(id)
        if type(n) == "string" and n ~= "" then return n end
    end
    if type(GetItemInfo) == "function" then
        local n = GetItemInfo(id)
        if type(n) == "string" and n ~= "" then return n end
    end
    if DG and type(DG.RequestItem) == "function" then
        pcall(DG.RequestItem, id)
    end
    if DG and type(DG.ItemName) == "function" then
        local ok, n = pcall(DG.ItemName, id)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    return L["暂时没有客户端数据"] or format("物品 #%d", id)
end

local function ItemIcon(id)
    if not id then return FALLBACK end
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, ic = pcall(C_Item.GetItemIconByID, id)
        if ok and ic then return ic end
    end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local _, _, _, _, _, _, _, _, _, ic = C_Item.GetItemInfo(id)
        if ic then return ic end
    end
    return FALLBACK
end

local function ItemQual(id)
    if not id then return 1 end
    if C_Item and type(C_Item.GetItemQualityByID) == "function" then
        local ok, q = pcall(C_Item.GetItemQualityByID, id)
        if ok and tonumber(q) then return tonumber(q) end
    end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local _, _, q = C_Item.GetItemInfo(id)
        if tonumber(q) then return tonumber(q) end
    end
    return 1
end

local function ItemLevel(id)
    if not id then return 0 end
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local _, _, _, ilvl = C_Item.GetItemInfo(id)
        if tonumber(ilvl) then return tonumber(ilvl) end
    end
    if type(GetItemInfo) == "function" then
        local _, _, _, ilvl = GetItemInfo(id)
        if tonumber(ilvl) then return tonumber(ilvl) end
    end
    return 0
end

local QCOL = {
    [0] = { 0.62, 0.62, 0.62 },
    { 1, 1, 1 },
    { 0.12, 1, 0 },
    { 0.16, 0.48, 1 },
    { 0.64, 0.21, 0.93 },
    { 1, 0.5, 0 },
}

local function QualColor(q)
    local t = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if t and t.r then return t.r, t.g, t.b end
    local c = QCOL[q] or QCOL[1]
    return c[1], c[2], c[3]
end

BI.built = false
BI.objs = {}
BI.objsN = 0
BI.btns = {}
BI.btnsN = 0
BI.chips = {}
BI.chipsN = 0

local function Build()
    if BI.built then return end
    local page = TT.page
    if not page then return end

    local host = CreateFrame("Frame", nil, page)
    host:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -HDR_Y)
    host:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), TT.EDGE + TT.INSET)
    host:SetFrameLevel((TT.contentCard and TT.contentCard:GetFrameLevel() or 1) + 6)
    host:Hide()
    BI.host = host

    local title = MakeFS(host, 16, C_WHITE, "LEFT")
    title:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
    title:SetText("特殊装备")
    title:SetWordWrap(false)
    BI.title = title

    BI.subBtns = {}
    for i = 1, #SUBLABEL do
        local bt = NewButton(host, SUBLABEL[i], SUB_W, SUB_H, 14)
        bt:SetPoint("TOPLEFT", host, "TOPLEFT", (i - 1) * SUB_STEP, -(SUB_Y - HDR_Y))
        SetButtonSelected(bt, false, "tab")
        bt.__i = i
        bt:SetScript("OnClick", function(self)
            DB().biomeSub = self.__i
            BI.Paint()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        BI.subBtns[i] = bt
    end

    local vp = CreateFrame("Frame", nil, host)
    vp:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -(VP_Y - HDR_Y))
    vp:SetSize(W, VP_H)
    vp:SetFrameLevel((host:GetFrameLevel() or 0) + 1)
    vp:Hide()
    BI.vp = vp

    local top = CreateFrame("Frame", nil, vp)
    top:SetPoint("TOPLEFT", vp, "TOPLEFT", 0, 0)
    top:SetSize(W, SUB_H)
    top:SetFrameLevel((vp:GetFrameLevel() or 0) + 6)
    BI.top = top

    local sc = CreateFrame("ScrollFrame", nil, vp)
    sc:SetPoint("TOPLEFT", vp, "TOPLEFT", 0, -(SUB_H + 8))
    sc:SetPoint("BOTTOMRIGHT", vp, "BOTTOMRIGHT", 0, 0)
    sc:EnableMouseWheel(true)
    local ch = CreateFrame("Frame", nil, sc)
    ch:SetSize(W, 10)
    if sc.SetScrollChild then sc:SetScrollChild(ch) end
    sc:SetScript("OnMouseWheel", function(_, delta)
        local cur = sc:GetVerticalScroll() or 0
        local mx = math.max(0, (ch:GetHeight() or 0) - (sc:GetHeight() or 0))
        cur = cur - delta * 48
        if cur < 0 then cur = 0 end
        if cur > mx then cur = mx end
        sc:SetVerticalScroll(cur)
    end)
    ch:EnableMouseWheel(true)
    ch:SetScript("OnMouseWheel", function(_, delta)
        local cur = sc:GetVerticalScroll() or 0
        local mx = math.max(0, (ch:GetHeight() or 0) - (sc:GetHeight() or 0))
        cur = cur - delta * 48
        if cur < 0 then cur = 0 end
        if cur > mx then cur = mx end
        sc:SetVerticalScroll(cur)
    end)
    local function wheel(delta)
        local cur = sc:GetVerticalScroll() or 0
        local mx = math.max(0, (ch:GetHeight() or 0) - (sc:GetHeight() or 0))
        cur = cur - delta * 48
        if cur < 0 then cur = 0 end
        if cur > mx then cur = mx end
        sc:SetVerticalScroll(cur)
    end
    local okf, ferr = pcall(function()
        top:EnableMouseWheel(true)
        top:SetScript("OnMouseWheel", function(_, delta) wheel(delta) end)
    end)
    sc:SetScript("OnMouseWheel", function(_, delta) wheel(delta) end)
    ch:SetScript("OnMouseWheel", function(_, delta) wheel(delta) end)
    BI.sc, BI.ch = sc, ch

    local mfs = MakeFS(host, 14, C_TEXT, "LEFT")
    mfs:SetWordWrap(true)
    mfs:SetAlpha(0)
    BI.mfs = mfs

    BI.built = true
end

local Paint

local function PoolMax(t)
    local mx = 0
    for k in pairs(t) do
        if type(k) == "number" and k > mx then mx = k end
    end
    return mx
end

local function HideAll()
    local objsMax = PoolMax(BI.objs)
    if objsMax < #BI.objs then objsMax = #BI.objs end
    for i = 1, objsMax do
        local o = BI.objs[i]
        if o and o.frame and o.frame.Hide then o.frame:Hide() end
    end
    local btnsMax = PoolMax(BI.btns)
    if btnsMax < #BI.btns then btnsMax = #BI.btns end
    for i = 1, btnsMax do
        local o = BI.btns[i]
        if o and o.bt and o.bt.Hide then o.bt:Hide() end
    end
    local chipsMax = PoolMax(BI.chips)
    if chipsMax < #BI.chips then chipsMax = #BI.chips end
    for i = 1, chipsMax do
        local c = BI.chips[i]
        if c and c.Hide then c:Hide() end
    end
    BI.objsN = 0
    BI.btnsN = 0
    BI.chipsN = 0
    if GameTooltip and GameTooltip.Hide then GameTooltip:Hide() end
end

local function NewObj(parent)
    BI.objsN = BI.objsN + 1
    local o = BI.objs[BI.objsN]
    if not o then
        o = {}
        o.frame = CreateFrame("Frame", nil, parent or BI.ch)
        BI.objs[BI.objsN] = o
    end
    o.frame:SetParent(parent or BI.ch)
    o.frame:ClearAllPoints()
    o.frame:Show()
    return o
end

local function Btn(parent, text, w, h, size, dropdown)
    BI.btnsN = BI.btnsN + 1
    local o = BI.btns[BI.btnsN]
    if not o then
        o = {}
        o.bt = NewButton(parent or BI.ch, text, w, h, size or 12)
        BI.btns[BI.btnsN] = o
    else
        if o.dropdown and not dropdown and ns.ForeverSkin then ns.ForeverSkin.Dropdown(o.bt, false) end
        o.bt:SetParent(parent or BI.ch)
        o.bt:ClearAllPoints()
        o.bt:SetSize(w, h)
        o.bt:SetText(text or "")
        o.bt.__id = nil
        o.bt.__it = nil
        o.bt:GetFontString():SetFont(ns.FONT or "Fonts\\FRIZQT__.TTF", size or 12, "OUTLINE")
        SetButtonSelected(o.bt, false, "tab")
        local s = o.bt.__s
        if s then
            for _, wv in pairs(s) do
                if wv and wv.Hide then wv:Hide() end
            end
        end
    end
    o.dropdown = dropdown
    o.bt:Show()
    return o.bt
end

local PaintItems, PaintZones, PaintZoneitems, PaintCreatures, PaintUtilities

local BUILD_BUDGET_MS = 4
local SYNC_DRAW_MAX = 100

local function CancelBuild()
    local b = BI.build
    if not b then return end
    BI.build = nil
    if b.timer then
        if b.timer.Cancel then b.timer:Cancel() end
    end
end

local function StartBuild(jobs, onDone)
    CancelBuild()
    local st = { idx = 0, jobs = jobs, onDone = onDone }
    st.alive = function() return BI.build == st end
    BI.build = st
    BI.buildGen = (BI.buildGen or 0) + 1
    st.gen = BI.buildGen
    local function step()
        if BI.build ~= st then return end
        local t0 = debugprofilestop and debugprofilestop() or 0
        while st.idx < #st.jobs do
            if BI.build ~= st then return end
            local idx = st.idx + 1
            local job = st.jobs[idx]
            local okJob, res = pcall(job or function() end)
            if job and okJob and res == false then break end
            st.idx = idx
            if debugprofilestop and (debugprofilestop() - t0) > BUILD_BUDGET_MS then break end
        end
        if BI.build ~= st then return end
        if st.idx >= #st.jobs then
            BI.build = nil
            if st.onDone then pcall(st.onDone) end
            return
        end
        if C_Timer and C_Timer.After then
            st.timer = C_Timer.After(0, step)
        else
            step()
        end
    end
    if C_Timer and C_Timer.After then
        st.timer = C_Timer.After(0, step)
    else
        step()
    end
end

Paint = function(keep, again)
    CancelBuild()
    if not keep then BI.pendingScroll = nil end
    local db = DB()
    local sv = keep and BI.sc and BI.sc:GetVerticalScroll() or 0
    HideAll()
    if db.biomeSub == 1 then PaintItems(db)
    elseif db.biomeSub == 2 then PaintZones(db)
    elseif db.biomeSub == 3 then PaintZoneitems(db)
    elseif db.biomeSub == 4 then PaintCreatures(db)
    else PaintUtilities(db) end
    if keep and BI.sc and sv > 0 then
        BI.pendingScroll = sv
        local mx = math.max(0, (BI.ch:GetHeight() or 0) - (BI.sc:GetHeight() or 0))
        BI.sc:SetVerticalScroll(math.min(sv, mx))
    end
    for i = 1, #SUBLABEL do
        local bt = BI.subBtns and BI.subBtns[i]
        if bt then SetButtonSelected(bt, i == db.biomeSub, "tab") end
    end
    if not again and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if BI.build then return end
            if BI.shown and BI.built then Paint(true, true) end
        end)
    end
end

function BI.Hide()
    if BI.host then BI.host:Hide() end
    if BI.vp then BI.vp:Hide() end
    BI.shown = false
end

function BI.Paint()
    if not BI.built then return end
    Paint()
end

function BI.Render()
    if not TT.built then return end
    Build()
    if not BI.built then return end
    if BI.host then BI.host:Show() end
    if BI.vp then BI.vp:Show() end
    BI.shown = true
    Paint()
end

local function SetCh(v)
    if BI.ch and BI.ch.SetHeight then
        BI.ch:SetHeight(math.max(10, v))
    end
end

local function TextAt(x, y, w, size, col, txt, justify)
    local o = NewObj()
    local fs = o.fs
    if not fs then
        fs = MakeFS(o.frame, size or 12, col or C_WHITE, justify or "LEFT")
        fs:SetPoint("TOPLEFT", o.frame, "TOPLEFT", 0, 0)
        fs:SetPoint("TOPRIGHT", o.frame, "TOPRIGHT", 0, 0)
        o.fs = fs
    else
        local face = ns.FONT or "Fonts\\FRIZQT__.TTF"
        local flags = "OUTLINE"
        if ns.hui and ns.hui.FontFlags then
            local ok, f = pcall(ns.hui.FontFlags, "OUTLINE")
            if ok and type(f) == "string" then flags = f end
        end
        fs:SetFont(face, size or 12, flags)
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(col and col[1] or 1, col and col[2] or 1, col and col[3] or 1))
        fs:SetJustifyH(justify or "LEFT")
    end
    o.frame:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", x, -y)
    o.frame:SetSize(w or 400, (size or 12) + 8)
    fs:SetWordWrap(true)
    fs:SetText(txt or "")
    local hh = fs.GetStringHeight and fs:GetStringHeight() or nil
    if type(hh) == "number" and hh > 0 then
        o.frame:SetHeight(hh + 2)
    end
    return o, fs
end

local function Sub(bt)
    bt.__s = bt.__s or {}
    return bt.__s
end

local function HideSubs(s)
    if type(s) ~= "table" then return end
    for _, w in pairs(s) do
        if w then
            if w.Hide then
                w:Hide()
            elseif type(w) == "table" then
                for _, w2 in pairs(w) do
                    if w2 and w2.Hide then w2:Hide() end
                end
            end
        end
    end
end

local function SetItemTip(btn)
    btn:EnableMouse(true)
    btn:SetScript("OnEnter", function(self)
        if self.__id and GameTooltip then
            if DG and type(DG.ShowItemTip) == "function" then
                DG.ShowItemTip(self, { self.__id })
            else
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(self.__id)
                GameTooltip:Show()
            end
        end
    end)
    btn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    btn:SetScript("OnClick", function(self, button)
        if self.__id and button == "LeftButton" and IsShiftKeyDown and IsShiftKeyDown() and DG and DG.ItemShiftClick then
            self.__it = { self.__id }
            DG.ItemShiftClick(self, button)
        end
    end)
end

local function TipLines(id, maxN)
    if not C_TooltipInfo or not C_TooltipInfo.GetItemByID then return nil end
    local ok, t = pcall(C_TooltipInfo.GetItemByID, id)
    if not ok or type(t) ~= "table" then return nil end
    local out = {}
    local lim = maxN or 6
    for _, ln in ipairs(t.lines or {}) do
        local s = ln and ln.leftText or ""
        if s ~= "" and not string.find(s, "正在获取", 1, true) then
            if string.find(s, "装备：", 1, true)
                or string.find(s, "使用：", 1, true)
                or string.find(s, "击中时可能", 1, true) then
                out[#out + 1] = s
                if #out >= lim then break end
            end
        end
    end
    if #out == 0 then return nil end
    return out
end

local function TextH(txt, tw)
    if type(txt) ~= "string" or txt == "" then return 18 end
    if type(tw) ~= "number" or tw <= 0 then tw = 600 end
    local mfs = BI.mfs
    if not mfs then return 18 end
    mfs:SetWidth(tw)
    mfs:SetText(txt)
    local h = mfs.GetStringHeight and mfs:GetStringHeight() or nil
    if type(h) == "number" and h > 0 then return math.ceil(h) + 2 end
    local w = mfs.GetStringWidth and mfs:GetStringWidth() or nil
    if type(w) == "number" and w > 0 then
        local n = math.ceil(w / tw)
        if n < 1 then n = 1 end
        return n * 20
    end
    return 20
end

PaintItems = function(db)
    local bi = db.biomeIdx
    local b = D.biomes[bi]
    if not b then return end
    local GAP = 8
    local x = 0
    local y = 0
    local XR = W
    for i = 1, #D.biomes do
        local lab = D.biomes[i].cn or ""
        local bt = Btn(BI.top or BI.ch, lab, 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        if x > 0 and (x + want) > XR then
            x = 0
            y = y + 24 + GAP
        end
        bt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", x, 0)
        SetButtonSelected(bt, i == bi, "tab")
        bt.__i = i
        bt:SetScript("OnClick", function(self)
            local d = DB()
            d.biomeIdx = self.__i
            Paint()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        x = x + want + GAP
    end

    local COLS = 3
    local CW = math.floor((W - (COLS - 1) * GAP) / COLS)
    local list = b.list or {}
    local PADX = 46
    local TW = CW - PADX - 10
    local LH = 18
    local TDY = 6
    local words = b.tips

    local hs = {}
    local tips = {}
    for i = 1, #list do
        local it = list[i]
        local lines = TipLines(it[1], 6)
        local picked = {}
        if lines and type(words) == "table" then
            for j = 1, #lines do
                local txt = lines[j]
                for w = 1, #words do
                    if string.find(txt, words[w], 1, true) then
                        picked[#picked + 1] = txt
                        break
                    end
                end
            end
        end
        if #picked == 0 then picked = lines or {} end
        if #picked == 0 then picked = { "查看客户端物品详情" } end
        tips[i] = picked
        local h = TDY + LH + LH + 4 + 2
        for j = 1, #picked do h = h + TextH(picked[j], TW) end
        hs[i] = h
    end

    local rowsN = math.ceil(#list / COLS)
    for row = 1, rowsN do
        local cy = y
        local rowH = 0
        for col = 1, COLS do
            local i = (row - 1) * COLS + col
            local hh = hs[i] or 62
            if hh > rowH then rowH = hh end
        end
        for col = 1, COLS do
            local i = (row - 1) * COLS + col
            local it = list[i]
            if it then
                local cx = (col - 1) * (CW + GAP)
                local btn = Btn(BI.ch, "", CW, rowH, 14)
                btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
                btn.__id = it[1]
                SetItemTip(btn)
                local s = Sub(btn)
                HideSubs(s)
                s.ic = s.ic or btn:CreateTexture(nil, "ARTWORK")
                s.ic:SetSize(32, 32)
                s.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(s.ic) end
                s.ic:ClearAllPoints()
                s.ic:SetPoint("TOPLEFT", btn, "TOPLEFT", 8, -TDY)
                s.ic:Show(); s.ic:SetTexture(ItemIcon(it[1]))
                local q = ItemQual(it[1]) or 1
                local r, g, bb = QualColor(q)
                local slot = DG.ItemMeta and DG.ItemMeta(it[1]) or tostring(it[2] or "")
                local ilvl = ItemLevel(it[1]) or (tonumber(it[3]) or 0)
                local meta = slot
                if ilvl and ilvl > 0 then
                    meta = (meta ~= "" and (meta .. " · ") or "") .. "装等 " .. tostring(ilvl)
                end
                s.meta = s.meta or MakeFS(btn, 12, C_DIM, "LEFT")
                s.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
                s.meta:ClearAllPoints()
                s.meta:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -(TDY + LH))
                s.meta:SetWordWrap(false)
                s.meta:SetJustifyH("LEFT")
                s.meta:Show(); s.meta:SetText(meta)
                s.nm = s.nm or MakeFS(btn, 14, C_WHITE, "LEFT")
                s.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, bb))
                s.nm:ClearAllPoints()
                s.nm:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -TDY)
                s.nm:SetWidth(CW - PADX - 8)
                s.nm:SetWordWrap(false)
                s.nm:Show(); s.nm:SetText(ItemName(it[1]))
                s.effs = s.effs or {}
                local yy = TDY + LH + LH + 4
                local lines = tips[i] or { "查看客户端物品详情" }
                for j = 1, #s.effs do
                    local fs = s.effs[j]
                    if j > #lines then fs:Hide() end
                end
                for j = 1, #lines do
                    local fs = s.effs[j]
                    if not fs then
                        fs = MakeFS(btn, 14, C_GREEN, "LEFT")
                        s.effs[j] = fs
                    end
                    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREEN[1], C_GREEN[2], C_GREEN[3]))
                    fs:SetWidth(TW)
                    fs:SetWordWrap(true)
                    fs:ClearAllPoints()
                    fs:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -yy)
                    fs:Show(); fs:SetText(lines[j])
                    yy = yy + TextH(lines[j], TW)
                end
            end
        end
        y = y + rowH + GAP
    end
    local bottom = y + 8
    SetCh(bottom)
    if BI.sc then BI.sc:SetVerticalScroll(0) end
end

local LVLABEL = { "全部", "0-20", "20-40", "40-50", "50-60" }
local LV_BRACKET = { nil, { 0, 20 }, { 20, 40 }, { 40, 50 }, { 50, 60 } }

local BIOME_INK = {
    ["森林与草原"] = { 0.35, 0.72, 0.38 },
    ["泥沼与沼泽"] = { 0.25, 0.62, 0.60 },
    ["废土"] = { 0.80, 0.55, 0.25 },
    ["沙漠"] = { 0.85, 0.72, 0.35 },
    ["雪地"] = { 0.55, 0.78, 0.95 },
    ["山地"] = { 0.60, 0.60, 0.66 },
    ["魂萦"] = { 0.68, 0.45, 0.90 },
    ["地下"] = { 0.35, 0.42, 0.85 },
    ["要塞与城市"] = { 0.82, 0.40, 0.45 },
    ["火山"] = { 0.90, 0.38, 0.22 },
}
local BIOME_INK_DEF = { 0.62, 0.62, 0.68 }

local function ZoneLvMap()
    if BI.zoneLv ~= nil then return BI.zoneLv end
    local QS = ns.QuestSearchModule
    if not (QS and QS.ZoneAllKeys and QS.ZoneName and QS.ZoneLevelRange) then return nil end
    local ok, keys = pcall(QS.ZoneAllKeys)
    if not ok or type(keys) ~= "table" then return nil end
    local map, nmap = {}, 0
    for i = 1, #keys do
        local k = keys[i]
        local okn, nm = pcall(QS.ZoneName, k)
        if okn and type(nm) == "string" and nm ~= "" then
            local okr, lo, hi = pcall(QS.ZoneLevelRange, k)
            lo, hi = tonumber(lo) or 0, tonumber(hi) or 0
            if okr and hi > 0 then
                if tostring(k):sub(1, 2) == "m:" then nmap = nmap + 1 end
                local cur = map[nm]
                if cur then
                    if lo > 0 and (cur[1] == 0 or lo < cur[1]) then cur[1] = lo end
                    if hi > cur[2] then cur[2] = hi end
                else
                    map[nm] = { lo, hi }
                end
            end
        end
    end
    if nmap == 0 then return nil end
    BI.zoneLv = map
    return map
end

local function LvOf(map, name)
    if not map then return nil end
    local e = map[name]
    if not e then
        local base = string.gsub(name, "（.-）", "")
        e = map[base]
    end
    if not e then return nil end
    local lo, hi = e[1], e[2]
    if not hi or hi <= 0 then return nil end
    if lo and lo > 0 and lo ~= hi then return tostring(lo) .. "-" .. tostring(hi) end
    return tostring(hi)
end

local function LvPass(lvstr, idx)
    if idx == 1 then return true end
    if not lvstr then return false end
    local lo, hi = string.match(lvstr, "^(%d+)%-(%d+)$")
    if lo then
        lo, hi = tonumber(lo), tonumber(hi)
    else
        lo = tonumber(lvstr)
        hi = lo
    end
    if not (lo and hi) then return false end
    local br = LV_BRACKET[idx]
    return lo <= br[2] and br[1] <= hi
end

local function NewChip()
    BI.chipsN = BI.chipsN + 1
    local o = BI.chips[BI.chipsN]
    if not o then
        if not (ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH) then return nil end
        o = ns.hui.MakeSolidChip(BI.ch, (BI.ch:GetFrameLevel() or 1) + 2, ns.hui.ChipH(14))
        BI.chips[BI.chipsN] = o
    end
    o:SetParent(BI.ch)
    o:ClearAllPoints()
    return o
end

local function BaseZoneName(nm)
    local b = string.match(nm, "^([^：]+)") or nm
    b = string.gsub(b, "正门$", "")
    b = string.gsub(b, "侧门$", "")
    b = string.gsub(b, "上层$", "")
    b = string.gsub(b, "下层$", "")
    return b
end

local function DungeonLvMap()
    if BI.dunLv ~= nil then return BI.dunLv or nil end
    local DD = ns.DungeonData
    local list = DD and DD.dungeons
    if type(list) ~= "table" then BI.dunLv = false return nil end
    local full, base = {}, {}
    for i = 1, #list do
        local d = list[i]
        if type(d) == "table" and type(d.name) == "string" then
            local lo = tonumber(d.levelMin) or 0
            local hi = tonumber(d.levelMax) or 0
            if lo > 0 then
                if hi < lo then hi = lo end
                full[d.name] = { lo, hi }
                local b = BaseZoneName(d.name)
                local cur = base[b]
                if cur then
                    if lo < cur[1] then cur[1] = lo end
                    if hi > cur[2] then cur[2] = hi end
                else
                    base[b] = { lo, hi }
                end
            end
        end
    end
    if next(full) == nil then BI.dunLv = false return nil end
    BI.dunLv = { full = full, base = base }
    return BI.dunLv
end

local function DunLvOf(name)
    local m = DungeonLvMap()
    if not m then return nil end
    local e = m.full[name]
    if not e then e = m.base[BaseZoneName(name)] end
    if not e then
        local inner = string.match(name, "（(.+)）")
        if inner then e = m.full[inner] end
    end
    if not e then return nil end
    if e[1] == e[2] then return tostring(e[1]) end
    return tostring(e[1]) .. "-" .. tostring(e[2])
end

local function TfPass(bstr, tf)
    if not tf or tf <= 1 then return true end
    if type(bstr) ~= "string" or bstr == "" then return false end
    local nm = D.biomes[tf - 1] and D.biomes[tf - 1].cn or nil
    if not nm then return true end
    return string.find(bstr, nm, 1, true) ~= nil
end

PaintZones = function(db)
    local zf = db.biomeZf
    local z = D.byzone and D.byzone[zf]
    if not z then return end
    local lvIdx = db.biomeLv or 1
    if lvIdx < 1 or lvIdx > #LVLABEL then lvIdx = 1 end
    local GAP = 8
    local x = 0
    local y = 0
    for i = 1, #ZFLAB do
        local bt = Btn(BI.top or BI.ch, ZFLAB[i], 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        bt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", x, 0)
        SetButtonSelected(bt, i == zf, "tab")
        bt.__i = i
        bt:SetScript("OnClick", function(self)
            local d = DB()
            d.biomeZf = self.__i
            Paint()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        x = x + want + GAP
    end
    local lvlab = "等级：" .. LVLABEL[lvIdx]
    local lbt = Btn(BI.top or BI.ch, lvlab, 60, 24, 14, true)
    local lw = (lbt.GetFontString and lbt:GetFontString() and lbt:GetFontString():GetStringWidth() or 0) + 30
    if lw < 24 then lw = 24 end
    lbt:SetSize(lw, 24)
    lbt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", W - lw, 0)
    SetButtonSelected(lbt, lvIdx ~= 1, "tab")
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(lbt) end
    lbt:SetScript("OnClick", function(self)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local items = {}
        for i = 1, #LVLABEL do
            local idx = i
            items[#items + 1] = {
                text = LVLABEL[i],
                func = function()
                    local d = DB()
                    d.biomeLv = idx
                    Paint()
                    if ns.PlaySound then ns.PlaySound(1) end
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)
    local tfIdx = db.biomeTf or 1
    local TFLAB = { "全部" }
    for i = 1, #D.biomes do TFLAB[#TFLAB + 1] = D.biomes[i].cn or ("地形" .. i) end
    if tfIdx < 1 or tfIdx > #TFLAB then tfIdx = 1 end
    local tflab = "地形：" .. TFLAB[tfIdx]
    local tbt = Btn(BI.top or BI.ch, tflab, 60, 24, 14, true)
    local tw = (tbt.GetFontString and tbt:GetFontString() and tbt:GetFontString():GetStringWidth() or 0) + 30
    if tw < 24 then tw = 24 end
    tbt:SetSize(tw, 24)
    tbt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", W - lw - GAP - tw, 0)
    SetButtonSelected(tbt, tfIdx ~= 1, "tab")
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(tbt) end
    tbt:SetScript("OnClick", function(self)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local items = {}
        for i = 1, #TFLAB do
            local idx = i
            items[#items + 1] = {
                text = TFLAB[i],
                func = function()
                    local d = DB()
                    d.biomeTf = idx
                    Paint()
                    if ns.PlaySound then ns.PlaySound(1) end
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)

    local lvmap = ZoneLvMap()
    local rows = z.rows or {}
    local shown = {}
    for i = 1, #rows do
        local r = rows[i][1]
        local lvs = nil
        if zf == 3 then lvs = DunLvOf(r) end
        if not lvs then lvs = LvOf(lvmap, r) end
        if LvPass(lvs, lvIdx) and TfPass(rows[i][2], tfIdx) then
            local lo, hi = 0, 0
            if lvs then
                local a, b = string.match(lvs, "^(%d+)%-(%d+)$")
                if a then
                    lo, hi = tonumber(a) or 0, tonumber(b) or 0
                else
                    lo = tonumber(lvs) or 0
                    hi = lo
                end
            end
            shown[#shown + 1] = { r, rows[i][2], lvs, lo, hi, i }
        end
    end
    table.sort(shown, function(a, b)
        if (a[4] == 0) ~= (b[4] == 0) then return a[4] ~= 0 end
        if a[4] ~= b[4] then return a[4] < b[4] end
        if a[5] ~= b[5] then return a[5] < b[5] end
        return a[6] < b[6]
    end)
    local head = z.cn .. " · " .. tostring(#shown) .. " 个区域"
    local hparts = {}
    if tfIdx ~= 1 then hparts[#hparts + 1] = "地形 " .. TFLAB[tfIdx] end
    if lvIdx ~= 1 then hparts[#hparts + 1] = "等级 " .. LVLABEL[lvIdx] end
    if #hparts > 0 then head = head .. "（" .. table.concat(hparts, " · ") .. "）" end
    TextAt(0, y, 400, 16, C_WHITE, head)
    y = y + 26

    local COLS = 3
    local CW = math.floor((W - (COLS - 1) * GAP) / COLS)
    local CH = 52
    local chipH = (ns.hui and ns.hui.ChipH and ns.hui.ChipH(14)) or 14
    local chipGap = 2
    local headH = 26
    local padB = 6
    local mfsZ = BI.mfs
    local function ZoneChipRows(r)
        local list = {}
        for t in string.gmatch(r[2] or "", "[^,]+") do
            local nm = string.gsub(t, "^%s+", "")
            nm = string.gsub(nm, "%s+$", "")
            if nm ~= "" then list[#list + 1] = nm end
        end
        if #list == 0 then return 1, list end
        local rows, xx = 1, 8
        for j = 1, #list do
            local w = 40
            if mfsZ and mfsZ.GetStringWidth then
                mfsZ:SetWidth(600)
                mfsZ:SetText(list[j])
                w = (mfsZ:GetStringWidth() or 0) + 12
            end
            if xx + w > CW - 6 and xx > 8 then
                rows = rows + 1
                xx = 8
            end
            xx = xx + w + 4
        end
        return rows, list
    end
    local zHeights = {}
    for i = 1, #shown do
        local rows = ZoneChipRows(shown[i])
        zHeights[i] = headH + rows * chipH + (rows - 1) * chipGap + padB
    end
    local zRowHeights = {}
    for row = 1, math.ceil(#shown / COLS) do
        local mx = CH
        for col = 1, COLS do
            local i = (row - 1) * COLS + col
            local hh = zHeights[i]
            if hh and hh > mx then mx = hh end
        end
        zRowHeights[row] = mx
    end
    local zOffsets = {}
    do
        local acc = 0
        for row = 1, math.ceil(#shown / COLS) do
            zOffsets[row] = acc
            acc = acc + zRowHeights[row] + GAP
        end
    end
    for i = 1, #shown do
        local r = shown[i]
        local col = (i - 1) % COLS
        local row = math.floor((i - 1) / COLS) + 1
        local cx = col * (CW + GAP)
        local cy = y + (zOffsets[row] or 0)
        local cardH = zRowHeights[row] or CH
        local btn = Btn(BI.ch, "", CW, cardH, 14)
        btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
        btn:SetScript("OnEnter", nil)
        btn:SetScript("OnLeave", nil)
        btn:SetScript("OnClick", nil)
        local s = Sub(btn)
        HideSubs(s)
        s.nm = s.nm or MakeFS(btn, 14, C_TEXT, "LEFT")
        s.nm:ClearAllPoints()
        s.nm:SetPoint("TOPLEFT", btn, "TOPLEFT", 8, -5)
        s.nm:SetWidth(CW - 78)
        s.nm:SetWordWrap(false)
        s.nm:Show(); s.nm:SetText(r[1])
        s.lv = s.lv or MakeFS(btn, 14, C_GOLD, "RIGHT")
        s.lv:ClearAllPoints()
        s.lv:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -8, -5)
        s.lv:SetWidth(64)
        s.lv:SetJustifyH("RIGHT")
        s.lv:Show(); s.lv:SetText(r[3] or "—")
        if r[3] then
            s.lv:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GOLD[1], C_GOLD[2], C_GOLD[3]))
        else
            s.lv:SetTextColor(_G.DF_NS.VisualComp.RGB(C_DIM[1], C_DIM[2], C_DIM[3]))
        end
        local parts = {}
        for t in string.gmatch(r[2] or "", "[^,]+") do
            local nm = string.gsub(t, "^%s+", "")
            nm = string.gsub(nm, "%s+$", "")
            if nm ~= "" then parts[#parts + 1] = nm end
        end
        local xx = cx + 8
        local yy = cy + 26
        for j = 1, #parts do
            local c = NewChip()
            if c and ns.hui and ns.hui.PaintSolidChip then
                local ink = BIOME_INK[parts[j]] or BIOME_INK_DEF
                ns.hui.PaintSolidChip(c, parts[j], ink)
                local cw = (c:GetWidth() or 30)
                if xx + cw > cx + CW - 6 and xx > cx + 8 then
                    xx = cx + 8
                    yy = yy + chipH + 2
                end
                c:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", xx, -yy)
                xx = xx + cw + 4
            end
        end
    end
    local nRows = math.ceil(#shown / COLS)
    local totalH = (zOffsets[nRows] or 0) + (zRowHeights[nRows] or CH)
    local bottom = y + totalH + 8
    SetCh(bottom)
    if BI.sc then BI.sc:SetVerticalScroll(0) end
    if not lvmap and lvIdx >= 1 then
        BI.__lvTry = (BI.__lvTry or 0) + 1
        if BI.__lvTry <= 6 and C_Timer and C_Timer.After and not BI.__lvT then
            BI.__lvT = true
            C_Timer.After(0.8, function()
                BI.__lvT = nil
                if BI.shown and BI.built then Paint(true, true) end
            end)
        end
    end
end

PaintZoneitems = function(db)
    local y = 0
    local colx = { 0, 200, 264, 330, 396, 520 }
    local heads = { "物品", "部位", "物品等级", "需要等级", "效果", "生效区域" }
    for i = 1, #heads do
        TextAt(colx[i] + 8, y, 120, 14, C_DIM, heads[i])
    end
    y = y + 24
    local zs = D.zoneitems or {}
    local AREA_W = 220
    local rowH = {}
    for i = 1, #zs do
        local z = zs[i]
        local h = 44
        local ah = TextH(z[6] or "", AREA_W)
        if ah > 14 then h = h + (ah - 14) end
        local eh = TextH(z[5] or "", 120)
        if eh > 14 then h = h + (eh - 14) end
        rowH[i] = h
    end
    local rowY = {}
    do
        local acc = 0
        for i = 1, #zs do
            rowY[i] = acc
            acc = acc + rowH[i] + 8
        end
    end
    for i = 1, #zs do
        local z = zs[i]
        local ry = y + (rowY[i] or 0)
        local btn = Btn(BI.ch, "", W, rowH[i] or 44, 14)
        btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", 0, -ry)
        btn.__id = z[1]
        SetItemTip(btn)
        local s = Sub(btn)
        HideSubs(s)
        s.ic = s.ic or btn:CreateTexture(nil, "ARTWORK")
        s.ic:SetSize(32, 32)
        s.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(s.ic) end
        s.ic:ClearAllPoints()
        s.ic:SetPoint("TOPLEFT", btn, "TOPLEFT", 4, -6)
        s.ic:Show(); s.ic:SetTexture(ItemIcon(z[1]))
        local q = ItemQual(z[1]) or 1
        local r, g, b = QualColor(q)
        s.nm = s.nm or MakeFS(btn, 14, C_WHITE, "LEFT")
        s.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, b))
        s.nm:ClearAllPoints()
        s.nm:SetPoint("LEFT", btn, "LEFT", 44, 0)
        s.nm:SetWidth(150)
        s.nm:Show(); s.nm:SetText(ItemName(z[1]))
        s.a = s.a or MakeFS(btn, 14, C_TEXT, "LEFT")
        s.a:ClearAllPoints()
        s.a:SetPoint("LEFT", btn, "LEFT", colx[2] + 8, 0)
        s.a:Show(); s.a:SetText(z[2] or "")
        s.b = s.b or MakeFS(btn, 14, C_TEXT, "LEFT")
        s.b:ClearAllPoints()
        s.b:SetPoint("LEFT", btn, "LEFT", colx[3] + 8, 0)
        s.b:Show(); s.b:SetText(z[3] and tostring(z[3]) or "—")
        s.c = s.c or MakeFS(btn, 14, C_TEXT, "LEFT")
        s.c:ClearAllPoints()
        s.c:SetPoint("LEFT", btn, "LEFT", colx[4] + 8, 0)
        s.c:Show(); s.c:SetText(z[4] and tostring(z[4]) or "—")
        s.d = s.d or MakeFS(btn, 14, C_GOLD, "LEFT")
        s.d:ClearAllPoints()
        s.d:SetPoint("LEFT", btn, "LEFT", colx[5] + 8, 0)
        s.d:SetWidth(120)
        s.d:SetWordWrap(true)
        s.d:Show(); s.d:SetText(z[5] or "")
        s.e = s.e or MakeFS(btn, 14, C_TEXT, "LEFT")
        s.e:ClearAllPoints()
        s.e:SetPoint("TOPLEFT", btn, "TOPLEFT", colx[6] + 8, -4)
        s.e:SetWidth(AREA_W)
        s.e:SetWordWrap(true)
        s.e:Show(); s.e:SetText(z[6] or "")
    end
    local total = y
    if #zs > 0 then total = y + (rowY[#zs] or 0) + (rowH[#zs] or 44) end
    SetCh(total + 12)
    if BI.sc then BI.sc:SetVerticalScroll(0) end
end

local function TipKeyword(kws, id)
    if type(kws) ~= "table" or #kws == 0 then return nil end
    if not C_TooltipInfo or not C_TooltipInfo.GetItemByID then return nil end
    local ok, t = pcall(C_TooltipInfo.GetItemByID, id)
    if not ok or type(t) ~= "table" then return nil end
    local wantDown = false
    for w = 1, #kws do
        if string.find(kws[w], "降低", 1, true) then wantDown = true end
    end
    local out = {}
    for i = 1, #(t.lines or {}) do
        local line = t.lines[i]
        local txt = line and line.leftText or ""
        if txt ~= "" and not string.find(txt, "正在获取", 1, true) then
            local hit = false
            for w = 1, #kws do
                if string.find(txt, kws[w], 1, true) then hit = true break end
            end
            if hit and not wantDown then
                if string.find(txt, "降低", 1, true) and not string.find(txt, "提高", 1, true) then
                    hit = false
                end
            end
            if hit then
                out[#out + 1] = txt
                if #out >= 4 then break end
            end
        end
    end
    if #out == 0 then return nil end
    return table.concat(out, "\n")
end

local function CreatureSorted(ids)
    local out = {}
    for i = 1, #ids do
        local id = ids[i]
        local name = ItemName(id)
        if name and name ~= "" then
            out[#out + 1] = { id, ItemLevel(id) }
        end
    end
    table.sort(out, function(a, b)
        if a[2] ~= b[2] then return a[2] > b[2] end
        return a[1] < b[1]
    end)
    return out
end

local EFFLAB = { "全部", "攻击强度", "法术伤害", "使用效果", "触发效果", "其他" }

local function SlotGroup(id)
    local meta = DG.ItemMeta and DG.ItemMeta(id) or ""
    if type(meta) ~= "string" or meta == "" then return "其他" end
    local head = meta
    local p = string.find(meta, "·", 1, true)
    if p then head = string.sub(meta, 1, p - 1) end
    head = string.gsub(head, "^%s+", "")
    head = string.gsub(head, "%s+$", "")
    if head == "" then return "其他" end
    return head
end

local function CrSlotList()
    local out = { "全部" }
    local seen = {}
    for ci = 1, #D.creatures do
        local items = D.creatures[ci].items or {}
        for i = 1, #items do
            local g = SlotGroup(items[i])
            if g ~= "" and not seen[g] then
                seen[g] = true
                out[#out + 1] = g
            end
        end
    end
    table.sort(out, function(a, b)
        if a == "全部" then return true end
        if b == "全部" then return false end
        return a < b
    end)
    return out
end

PaintUtilities = function(db)
    local list = D.utilities
    if type(list) ~= "table" or #list == 0 then return end
    local ci = db.biomeUtil or 1
    if ci < 1 or ci > #list then ci = 1 end
    local c = list[ci]
    local GAP = 8
    local x = 0
    local y = 0
    for i = 1, #list do
        local lab = list[i].cn or ""
        local bt = Btn(BI.top or BI.ch, lab, 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        bt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", x, 0)
        SetButtonSelected(bt, i == ci, "tab")
        bt.__i = i
        bt:SetScript("OnClick", function(self)
            local d = DB()
            d.biomeUtil = self.__i
            Paint()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        x = x + want + GAP
    end
    local SLOTS = CrSlotList()
    local slotIdx = db.biomeUtilSlot or 1
    if slotIdx < 1 or slotIdx > #SLOTS then slotIdx = 1 end
    local slab = "部位：" .. SLOTS[slotIdx]
    local sbt = Btn(BI.top or BI.ch, slab, 60, 24, 14, true)
    local sw = (sbt.GetFontString and sbt:GetFontString() and sbt:GetFontString():GetStringWidth() or 0) + 30
    if sw < 24 then sw = 24 end
    sbt:SetSize(sw, 24)
    sbt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", W - sw, 0)
    SetButtonSelected(sbt, slotIdx ~= 1, "tab")
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(sbt) end
    sbt:SetScript("OnClick", function(self)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local items = {}
        for i = 1, #SLOTS do
            local idx = i
            items[#items + 1] = {
                text = SLOTS[i],
                func = function()
                    local d = DB()
                    d.biomeUtilSlot = idx
                    Paint()
                    if ns.PlaySound then ns.PlaySound(1) end
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)
    local wantSlot = (slotIdx > 1) and SLOTS[slotIdx] or nil
    local all = CreatureSorted(c.items or {})
    local sorted = {}
    for i = 1, #all do
        local id = all[i][1]
        if not wantSlot or SlotGroup(id) == wantSlot then
            sorted[#sorted + 1] = all[i]
        end
    end

    local COLS = 3
    local CW = math.floor((W - (COLS - 1) * GAP) / COLS)
    local TDY = 6
    local LH = 18
    local TW = CW - 46 - 8
    local hs, effs = {}, {}
    local rowsN = math.ceil(#sorted / COLS)
    local y0 = y
    local jobs = {}
    local pending = #sorted
    local function Layout()
        local acc = y0
        for row = 1, rowsN do
            local rowH = 0
            for col = 1, COLS do
                local i = (row - 1) * COLS + col
                local hh = hs[i] or 62
                if hh > rowH then rowH = hh end
            end
            jobs[#jobs + 1] = { row = row, cy = acc }
            acc = acc + rowH + GAP
        end
        SetCh(acc + 8)
    end
    local function BuildRow(job)
        local cy = job.cy
        local rowH = 0
        for col = 1, COLS do
            local i = (job.row - 1) * COLS + col
            local hh = hs[i] or 62
            if hh > rowH then rowH = hh end
        end
        for col = 1, COLS do
            local i = (job.row - 1) * COLS + col
            local id = sorted[i] and sorted[i][1]
            if id then
                local cx = (col - 1) * (CW + GAP)
                local btn = Btn(BI.ch, "", CW, rowH, 14)
                btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
                btn.__id = id
                SetItemTip(btn)
                local sub = Sub(btn)
                HideSubs(sub)
                sub.ic = sub.ic or btn:CreateTexture(nil, "ARTWORK")
                sub.ic:SetSize(32, 32)
                sub.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(sub.ic) end
                sub.ic:ClearAllPoints()
                sub.ic:SetPoint("TOPLEFT", btn, "TOPLEFT", 8, -TDY)
                sub.ic:Show(); sub.ic:SetTexture(ItemIcon(id))
                local q = ItemQual(id) or 1
                local r, g, bb = QualColor(q)
                local slot = (DG.ItemMeta and DG.ItemMeta(id)) or ""
                local ilvl = ItemLevel(id)
                local meta = slot
                if ilvl and ilvl > 0 then
                    meta = (meta ~= "" and (meta .. " · ") or "") .. "装等 " .. tostring(ilvl)
                end
                sub.sl = sub.sl or MakeFS(btn, 12, C_DIM, "LEFT")
                sub.sl:ClearAllPoints()
                sub.sl:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -(TDY + LH))
                sub.sl:SetWordWrap(false)
                sub.sl:SetJustifyH("LEFT")
                sub.sl:Show(); sub.sl:SetText(meta)
                sub.nm = sub.nm or MakeFS(btn, 14, C_WHITE, "LEFT")
                sub.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, bb))
                sub.nm:ClearAllPoints()
                sub.nm:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -TDY)
                sub.nm:SetWidth(CW - 54)
                sub.nm:SetWordWrap(false)
                sub.nm:Show(); sub.nm:SetText(ItemName(id))
                sub.ef = sub.ef or MakeFS(btn, 14, C_GREEN, "LEFT")
                sub.ef:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREEN[1], C_GREEN[2], C_GREEN[3]))
                sub.ef:SetWidth(TW)
                sub.ef:SetWordWrap(true)
                sub.ef:ClearAllPoints()
                sub.ef:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -(TDY + LH + LH + 4))
                sub.ef:Show(); sub.ef:SetText(effs[i] or "查看客户端物品详情")
            end
        end
    end
    local measure = {}
    for i = 1, #sorted do
        measure[#measure + 1] = i
    end
    local mi = 0
    local allJobs = {}
    local function MeasureChunk()
        local t0 = debugprofilestop and debugprofilestop() or 0
        while mi < #measure do
            mi = mi + 1
            local idx = measure[mi]
            local id = sorted[idx][1]
            local eff = TipKeyword(c.kw, id) or "查看客户端物品详情"
            effs[idx] = eff
            hs[idx] = TDY + LH + LH + 4 + TextH(eff, TW) + 2
            pending = pending - 1
            if debugprofilestop and (debugprofilestop() - t0) > BUILD_BUDGET_MS then break end
        end
        if mi >= #measure then
            Layout()
            for r = 1, #jobs do
                local job = jobs[r]
                allJobs[#allJobs + 1] = function()
                    if not (BI.build and BI.build.alive and BI.build.alive()) then return end
                    BuildRow(job)
                end
            end
            return true
        end
        return false
    end
    if #sorted == 0 then
        SetCh(y0 + 8)
        return
    end
    local keepScroll = BI.pendingScroll
    BI.pendingScroll = nil
    if #sorted <= SYNC_DRAW_MAX then
        for i = 1, #measure do
            local idx = measure[i]
            local id = sorted[idx][1]
            local eff = TipKeyword(c.kw, id) or "查看客户端物品详情"
            effs[idx] = eff
            hs[idx] = TDY + LH + LH + 4 + TextH(eff, TW) + 2
        end
        Layout()
        for r = 1, #jobs do
            BuildRow(jobs[r])
        end
        if BI.sc and keepScroll and keepScroll > 0 then
            local mx = math.max(0, (BI.ch:GetHeight() or 0) - (BI.sc:GetHeight() or 0))
            BI.sc:SetVerticalScroll(math.min(keepScroll, mx))
        end
        return
    end
    table.insert(allJobs, 1, MeasureChunk)
    StartBuild(allJobs, function()
        if BI.sc and keepScroll and keepScroll > 0 then
            local mx = math.max(0, (BI.ch:GetHeight() or 0) - (BI.sc:GetHeight() or 0))
            BI.sc:SetVerticalScroll(math.min(keepScroll, mx))
        end
    end)
end

local function TipEffect(id, tipword)
    if not C_TooltipInfo or not C_TooltipInfo.GetItemByID then return nil end
    local ok, t = pcall(C_TooltipInfo.GetItemByID, id)
    if not ok or type(t) ~= "table" then return nil end
    local lines = t.lines or {}
    local fallback = nil
    for i = 1, #lines do
        local s = lines[i] and lines[i].leftText or ""
        if s ~= "" and not string.find(s, "正在获取", 1, true) then
            if string.find(s, "装备：", 1, true) or string.find(s, "使用：", 1, true) or string.find(s, "击中时可能", 1, true) then
                if not fallback then fallback = s end
                if tipword and string.find(s, tipword, 1, true) then return s end
            end
        end
    end
    return fallback
end

local function EffGroup(id)
    if not C_TooltipInfo or not C_TooltipInfo.GetItemByID then return 0 end
    local ok, t = pcall(C_TooltipInfo.GetItemByID, id)
    if not ok or type(t) ~= "table" then return 0 end
    local hasUse, hasProc, hasAP, hasSD = false, false, false, false
    for _, ln in ipairs(t.lines or {}) do
        local s = ln and ln.leftText or ""
        if s ~= "" then
            if string.find(s, "使用：", 1, true) then hasUse = true end
            if string.find(s, "击中时可能", 1, true) then hasProc = true end
            if string.find(s, "对", 1, true) and string.find(s, "攻击强度", 1, true) then hasAP = true end
            if string.find(s, "法术和魔法效果", 1, true) and string.find(s, "伤害", 1, true) then hasSD = true end
        end
    end
    if hasUse then return 4 end
    if hasProc then return 5 end
    if hasSD then return 3 end
    if hasAP then return 2 end
    return 6
end

PaintCreatures = function(db)
    local ci = db.biomeCr or 1
    local list = D.creatures
    if type(list) ~= "table" or #list == 0 then return end
    if ci < 1 or ci > #list then ci = 1 end
    local c = list[ci]
    local GAP = 8
    local x = 0
    local y = 0
    for i = 1, #list do
        local cn = list[i].cn or ""
        local bt = Btn(BI.top or BI.ch, cn, 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        bt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", x, 0)
        SetButtonSelected(bt, i == ci, "tab")
        bt.__i = i
        bt:SetScript("OnClick", function(self)
            local d = DB()
            d.biomeCr = self.__i
            Paint()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        x = x + want + GAP
    end
    local SLOTS = CrSlotList()
    local slotIdx = db.biomeCrSlot or 1
    if slotIdx < 1 or slotIdx > #SLOTS then slotIdx = 1 end
    local effIdx = db.biomeCrEff or 1
    if effIdx < 1 or effIdx > #EFFLAB then effIdx = 1 end
    local elab = "特效：" .. EFFLAB[effIdx]
    local ebt = Btn(BI.top or BI.ch, elab, 60, 24, 14, true)
    local ew = (ebt.GetFontString and ebt:GetFontString() and ebt:GetFontString():GetStringWidth() or 0) + 30
    if ew < 24 then ew = 24 end
    ebt:SetSize(ew, 24)
    ebt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", W - ew, 0)
    SetButtonSelected(ebt, effIdx ~= 1, "tab")
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(ebt) end
    ebt:SetScript("OnClick", function(self)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local items = {}
        for i = 1, #EFFLAB do
            local idx = i
            items[#items + 1] = {
                text = EFFLAB[i],
                func = function()
                    local d = DB()
                    d.biomeCrEff = idx
                    Paint()
                    if ns.PlaySound then ns.PlaySound(1) end
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)
    local slab = "部位：" .. SLOTS[slotIdx]
    local sbt = Btn(BI.top or BI.ch, slab, 60, 24, 14, true)
    local sw = (sbt.GetFontString and sbt:GetFontString() and sbt:GetFontString():GetStringWidth() or 0) + 30
    if sw < 24 then sw = 24 end
    sbt:SetSize(sw, 24)
    sbt:SetPoint("TOPLEFT", (BI.top or BI.ch), "TOPLEFT", W - ew - GAP - sw, 0)
    SetButtonSelected(sbt, slotIdx ~= 1, "tab")
    if ns.ForeverSkin then ns.ForeverSkin.Dropdown(sbt) end
    sbt:SetScript("OnClick", function(self)
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local items = {}
        for i = 1, #SLOTS do
            local idx = i
            items[#items + 1] = {
                text = SLOTS[i],
                func = function()
                    local d = DB()
                    d.biomeCrSlot = idx
                    Paint()
                    if ns.PlaySound then ns.PlaySound(1) end
                end,
            }
        end
        ns.hui.ShowMenu(items, { owner = self })
    end)

    local all = CreatureSorted(c.items or {})
    local sorted = {}
    do
        local wantSlot = (slotIdx > 1) and SLOTS[slotIdx] or nil
        for i = 1, #all do
            local id = all[i][1]
            local okSlot = true
            if wantSlot then okSlot = (SlotGroup(id) == wantSlot) end
            local okEff = true
            if effIdx ~= 1 then okEff = (EffGroup(id) == effIdx) end
            if okSlot and okEff then sorted[#sorted + 1] = all[i] end
        end
    end
    local COLS = 3
    local CW = math.floor((W - (COLS - 1) * GAP) / COLS)
    local CH = 62
    local TDY = 6
    local LH = 18
    local TW = CW - 46 - 8
    local hs = {}
    local effs = {}
    for i = 1, #sorted do
        local id = sorted[i][1]
        local eff = TipEffect(id, c.tip) or "查看客户端物品详情"
        effs[i] = eff
        hs[i] = TDY + LH + LH + 4 + TextH(eff, TW) + 2
    end

    local rowsN = math.ceil(#sorted / COLS)
    for row = 1, rowsN do
        local cy = y
        local rowH = 0
        for col = 1, COLS do
            local i = (row - 1) * COLS + col
            local hh = hs[i] or 62
            if hh > rowH then rowH = hh end
        end
        for col = 1, COLS do
            local i = (row - 1) * COLS + col
            local id = sorted[i] and sorted[i][1]
            if id then
                local cx = (col - 1) * (CW + GAP)
                local btn = Btn(BI.ch, "", CW, rowH, 14)
                btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
                btn.__id = id
                SetItemTip(btn)
                local s = Sub(btn)
                HideSubs(s)
                s.ic = s.ic or btn:CreateTexture(nil, "ARTWORK")
                s.ic:SetSize(32, 32)
                s.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(s.ic) end
                s.ic:ClearAllPoints()
                s.ic:SetPoint("TOPLEFT", btn, "TOPLEFT", 8, -TDY)
                s.ic:Show(); s.ic:SetTexture(ItemIcon(id))
                local q = ItemQual(id) or 1
                local r, g, bb = QualColor(q)
                local slot = DG.ItemMeta and DG.ItemMeta(id) or ""
                local ilvl = ItemLevel(id)
                local meta = slot
                if ilvl and ilvl > 0 then
                    meta = (meta ~= "" and (meta .. " · ") or "") .. "装等 " .. tostring(ilvl)
                end
                s.sl = s.sl or MakeFS(btn, 12, C_DIM, "LEFT")
                s.sl:ClearAllPoints()
                s.sl:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -(TDY + LH))
                s.sl:SetWordWrap(false)
                s.sl:SetJustifyH("LEFT")
                s.sl:Show(); s.sl:SetText(meta)
                s.nm = s.nm or MakeFS(btn, 14, C_WHITE, "LEFT")
                s.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, bb))
                s.nm:ClearAllPoints()
                s.nm:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -TDY)
                s.nm:SetWidth(CW - 54)
                s.nm:SetWordWrap(false)
                s.nm:Show(); s.nm:SetText(ItemName(id))
                s.ef = s.ef or MakeFS(btn, 14, C_GREEN, "LEFT")
                s.ef:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREEN[1], C_GREEN[2], C_GREEN[3]))
                s.ef:ClearAllPoints()
                s.ef:SetPoint("TOPLEFT", btn, "TOPLEFT", 46, -(TDY + LH + LH + 4))
                s.ef:SetWidth(TW)
                s.ef:SetWordWrap(true)
                s.ef:Show(); s.ef:SetText(effs[i] or "查看客户端物品详情")
            end
        end
        y = y + rowH + GAP
    end
    local bottom = y + 8
    SetCh(bottom)
    if BI.sc then BI.sc:SetVerticalScroll(0) end
end

function BI.OnItemData(id)
    if not BI.shown then return end
    if BI.__itPending then return end
    BI.__itPending = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.25, function()
            BI.__itPending = nil
            if BI.shown and BI.built then Paint(true) end
        end)
    else
        BI.__itPending = nil
        Paint(true)
    end
end

return BI
end)()
end
