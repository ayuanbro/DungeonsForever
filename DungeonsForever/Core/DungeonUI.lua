local _, ns = ...

local L = ns.L
local skin = ns.ForeverSkin

if not ns.IsTitan then return end

local U = {}
ns.DungeonUI = U

local FONT_BASE
local CONTENT_W = 960
local PAGE_INSET = 12
local HDR_H = 142
local CARD_H = 484
local CREDIT_H = 22
local CONTENT_H = HDR_H + CARD_H + CREDIT_H

local ROW_SUB = 0
local ROW_CLASS = 30

local FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local C_GOLD = { 1, 0.82, 0.0 }
local C_GREEN = { 0.25, 0.85, 0.35 }
local C_RED = { 0.9, 0.35, 0.35 }
local C_GREY = { 0.55, 0.55, 0.55 }
local C_DIM = { 0.63, 0.63, 0.63 }
local C_DARKGREY = { 0.30, 0.30, 0.30 }
local C_WHITE = { 1, 1, 1 }
local C_TEXT = { 0.88, 0.88, 0.88 }
local C_LINK_Q = { 0.53, 0.81, 0.98 }
local C_LINK_NPC = C_GOLD

local function DB()
    DungeonsForeverDB = DungeonsForeverDB or {}
    local s = DungeonsForeverDB.dungeon
    if not s then
        s = {}
        DungeonsForeverDB.dungeon = s
    end
    return s
end

local function CharKey()
    local n = UnitName("player") or "?"
    local realm
    if UnitFullName then
        local _, r = UnitFullName("player")
        realm = r
    end
    if realm == nil or realm == "" then
        if _G.GetNormalizedRealmName then realm = _G.GetNormalizedRealmName() end
        if realm == nil or realm == "" then
            realm = _G.GetRealmName and _G.GetRealmName() or "?"
        end
    end
    return n .. "-" .. realm
end

local function ItemDoneSaved(qid)
    local t = DB().charItemDone
    if type(t) ~= "table" then return false end
    local mine = t[CharKey()]
    if type(mine) ~= "table" then return false end
    return mine[qid] == true
end

local function SaveItemDone(qid)
    local s = DB()
    if type(s.charItemDone) ~= "table" then s.charItemDone = {} end
    local key = CharKey()
    if type(s.charItemDone[key]) ~= "table" then s.charItemDone[key] = {} end
    s.charItemDone[key][qid] = true
end

local function IsHui()
    return ns.huiTheme == "hui"
end

local function Fnt(size)
    local face = FONT_BASE or ns.FONT or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    local flags = "OUTLINE"
    if ns.hui and ns.hui.FontFlags then
        local ok, f = pcall(ns.hui.FontFlags, "OUTLINE")
        if ok and type(f) == "string" then flags = f end
    end
    return face, size, flags
end

local function Unpack(c)
    return c[1], c[2], c[3]
end

local function MakeFS(parent, size, color, justify, outline)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    local face, sz, flags = Fnt(size)
    fs:SetFont(face, sz, outline or flags)
    if color then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(color))) end
    if justify then fs:SetJustifyH(justify) end
    return fs
end

local function FSW(fs, dflt)
    local w = fs and fs.GetStringWidth and fs:GetStringWidth()
    if type(w) == "number" then return w end
    local t = fs and fs.GetText and fs:GetText()
    if type(t) == "string" and #t > 0 then return #t * 7 end
    return dflt or 0
end

local function FSH(fs, dflt)
    local h = fs and fs.GetStringHeight and fs:GetStringHeight()
    if type(h) == "number" then return h end
    local t = fs and fs.GetText and fs:GetText()
    if type(t) == "string" and #t > 0 then return 14 end
    return dflt or 14
end

local function FitName(fs)
    if not (fs and fs.SetFont and fs.GetWidth) then return end
    local mw = fs:GetWidth()
    if type(mw) ~= "number" or mw <= 0 then return end
    if skin and skin.IsActive() then return skin.FitLabel(fs, mw, 14, 11) end
    local face, _, flags = Fnt(14)
    fs:SetFont(face, 14, flags)
    if FSW(fs) <= mw then return end
    for s = 13, 11, -1 do
        local f2, _, g2 = Fnt(s)
        fs:SetFont(f2, s, g2)
        if FSW(fs) <= mw then return end
    end
end

local function NewButton(parent, text, w, h, size)
    local bt = ns.CreateButton(parent)
    bt:SetSize(w, h)
    if text then bt:SetText(text) end
    bt:GetFontString():SetFont(Fnt(size or 13))
    return bt
end

local function AddBtnIcon(bt, tex, size, pad)
    local fs = bt:GetFontString()
    local t = bt:CreateTexture(nil, "OVERLAY")
    t:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\" .. tex)
    t:SetSize(size, size)
    t:SetPoint("LEFT", bt, "LEFT", pad or 5, 0)
    if fs then
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", bt, "TOPLEFT", (pad or 5) + size + 2, 0)
        fs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
        fs:SetJustifyH("CENTER")
    end
    bt.__icon = t
    return t
end

local function MakeOutline(bt, r, g, b)
    if IsHui() and ns.hui and ns.hui.BuildRoundBorder then
        local f = CreateFrame("Frame", nil, bt)
        f:SetAllPoints()
        f:SetFrameLevel((bt:GetFrameLevel() or 0) + 5)
        local pieces = ns.hui.BuildRoundBorder(f, 6, { r or 1, g or 1, b or 1, 1 }, f, "OVERLAY", "both", 1) or {}
        for _, tex in ipairs(pieces) do tex:SetShown(true) end
        f:Hide()
        bt.__outlineFrame = f
        bt.__bars = pieces
        return
    end
    bt.__outlineFrame = false
    local bars = {}
    local function mk(w, h, pt1, ox1, oy1, pt2, ox2, oy2)
        local tex = bt:CreateTexture(nil, "OVERLAY")
        tex:SetTexture("Interface\\Buttons\\WHITE8x8")
        tex:SetPoint(pt1, bt, pt1, ox1, oy1)
        tex:SetPoint(pt2, bt, pt2, ox2, oy2)
        if w then tex:SetWidth(w) end
        if h then tex:SetHeight(h) end
        tex:Hide()
        bars[#bars + 1] = tex
    end
    mk(nil, 2, "TOPLEFT", -2, 2, "TOPRIGHT", 2, 2)
    mk(nil, 2, "BOTTOMLEFT", -2, -2, "BOTTOMRIGHT", 2, -2)
    mk(2, nil, "TOPLEFT", -2, 0, "BOTTOMLEFT", -2, 0)
    mk(2, nil, "TOPRIGHT", 2, 0, "BOTTOMRIGHT", 2, 0)
    bt.__bars = bars
    return bars
end

local function HuiCardFX(f, hoverR, baseN)
    if not (IsHui() and ns.hui and ns.hui.BuildRoundedBG) then return false end
    local lv = ns.hui.layer
    local base, hov = lv.L1, lv.L3
    if baseN == 2 then base, hov = lv.L2, lv.L4
    elseif baseN == 3 then base, hov = lv.L3, lv.L5
    elseif baseN == 4 then base, hov = lv.L4, lv.L5 end
    if f.SetBackdropColor then f:SetBackdropColor(0, 0, 0, 0) end
    if f.SetBackdropBorderColor then f:SetBackdropBorderColor(0, 0, 0, 0) end
    local fill, border, covers = ns.hui.BuildRoundedBG(f, 6, base, "both", true, 1)
    f.__huiCard = { fill = fill, border = border }
    if hoverR and ns.hui.BuildCapsule then
        local hp = ns.hui.BuildCapsule(f, 6, hov, 1, 2)
        for _, t in ipairs(hp) do t:Hide() end
        f.__hov = hp
    end
    if skin then
        skin.Card(f,fill,border,f.__hov,not hoverR)
        if f.__dfLook and f.__dfLook.role=="card" then skin.Suppress(f,covers) end
    end
    return true
end

local function HuiCardState(f, st)
    local bp = f.__huiCard
    if not bp then return false end
    if skin and skin.CardState(f,st) then return true end
    local showBase = (st ~= "flat")
    if bp.fill then for _, t in ipairs(bp.fill) do t:SetShown(showBase) end end
    if bp.border then for _, t in ipairs(bp.border) do t:SetShown(showBase) end end
    local hov = (st == "hover")
    if f.__hov then for _, t in ipairs(f.__hov) do t:SetShown(hov) end end
    return true
end
ns.hui.HuiCardFX = HuiCardFX
ns.hui.HuiCardState = HuiCardState

local function SetOutline(bt, on, r, g, b)
    if bt.__outlineFrame then
        bt.__outlineFrame:SetShown(on and true or false)
        return
    end
    for _, tex in ipairs(bt.__bars or {}) do
        if on then
            tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(r or 1, g or 1, b or 1, 1))
            tex:Show()
        else
            tex:Hide()
        end
    end
end

local function SetTip(frame, tip)
    local T = ns.Tip
    if T and T.BindText then
        T.BindText(frame, tip, { anchor = "ANCHOR_TOP" })
    end
end

local function EnsureContent()
    if U.panel then return U.panel end
    local host = ns.TalentSimFrame
    local panel = CreateFrame("Frame", nil, host, "BackdropTemplate")
    panel:SetSize(CONTENT_W, CONTENT_H)
    panel:SetPoint("TOP", host, "TOP", 0, -(IsHui() and 44 or 76))
    U.panel = panel
    return panel
end
local DG = {}
ns.DungeonModule = DG

function DG.RowPaint(f)
    if IsHui() then
        local l2 = ns.hui.layer.L2
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(l2[1], l2[2], l2[3], 0.95))
        f:SetBackdropBorderColor(1, 1, 1, 0.10)
    else
        f:SetBackdropColor(0, 0, 0, 0.35)
        f:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.30, 0.30, 0.30, 1))
    end
end

DG.AX0, DG.AX1, DG.LO, DG.HI = 78, 838, 13, 60
DG.BARMAX, DG.MINW, DG.GAPX = 924, 100, 4
DG.LANE_H, DG.BAR_H = 35, 31
DG.CUR_H, DG.TICK_H, DG.BOT_PAD = 16, 20, 10
DG.TICKS = { 13, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60 }
DG.NEW_EDGE = { 0.19, 0.62, 0.47 }
DG.OLD_EDGE = { 0.30, 0.35, 0.50 }
DG.NOART_COLOR = { 0.26, 0.28, 0.32 }

DG.HERO_H = 144
DG.HERO_PLATE_H = 52
DG.HERO_TITLE_Y, DG.HERO_META_Y = DG.HERO_H - 24, DG.HERO_H - 16
DG.HERO_TITLE_MAXW = 300
DG.ENT_CHIP_ICONW = 21
DG.ENT_CHIP_TXTPAD = 8
DG.ENT_CHIP_MINW = 60
DG.ENT_CHIP_MAXW = 150
DG.ENT_CHIP_H = 24
DG.ENT_CHIP_GAP = 6
DG.ENT_CHIP_LEAD = 10
DG.FILTER_Y = DG.HERO_H + 8
DG.SCROLL_Y = DG.FILTER_Y + 32
DG.GUIDE_TOP_Y = DG.HERO_H + 8
DG.HERO_FADE_REVERSED = false
DG.HERO_FADE = {
    { 0.00, 0.10, 0.85, 0.65 },
    { 0.10, 0.25, 0.65, 0.15 },
    { 0.25, 0.40, 0.15, 0.00 },
}
DG.HERO_TEX_OFFICIAL = { 0.02, 0.98, 0.422, 0.668 }
DG.HERO_TEX_CAMELOT = { 0.00, 1.00, 0.372, 0.628 }
DG.WIDE_TEX_OFFICIAL = { 0.115, 0.885, 0.295, 0.805 }
DG.WIDE_TEX_CAMELOT  = { 0.000, 1.000, 0.169, 0.831 }
DG.HERO_FDID = {
    ragefire_chasm = 131862, wailing_caverns = 131882, the_deadmines = 131833,
    shadowfang_keep = 131869, blackfathom_deeps = 131823, the_stockade = 131870,
    gnomeregan = 131841, razorfen_kraul = 131865, razorfen_downs = 131864,
    sm_graveyard = 131852, sm_library = 131852, sm_armory = 131852, sm_cathedral = 131852,
    uldaman = 131876, zul_farrak = 131885, maraudon = 131850, sunken_temple = 131872,
    blackrock_depths = 131824, dire_maul_east = 131835, dire_maul_north = 131835,
    dire_maul_west = 131835, lower_blackrock_spire = 131825, upper_blackrock_spire = 131825,
    scholomance = 131868, stratholme_main = 131871, stratholme_service = 131859,
    onyxias_lair = 131863,
}
DG.HERO_CAMELOT = {
    city_of_dalaran = 7963775,
    excavation_wetlands = 7963777,
    ruins_of_lordaeron = 7963782,
    hall_of_thanes = 7963781,
    the_drowned_city = 7963741,
    alcaz_prison = 7963734,
    blackmaw_hold = 7963784,
    shapers_terrace = 7963783,
    kroldok_stronghold = 7963780,
    barrow_deeps = 7963774,
    hyjal_summit = 7963778,
}
function DG.ArtOf(d, kind)
    local wide = (kind == "wide")
    if ns.IsForever then
        local cam = DG.HERO_CAMELOT[d.id]
        if cam then return cam, (wide and DG.WIDE_TEX_CAMELOT or DG.HERO_TEX_CAMELOT) end
    end
    local fd = DG.HERO_FDID[d.id]
    if fd then return fd, (wide and DG.WIDE_TEX_OFFICIAL or DG.HERO_TEX_OFFICIAL) end
    return nil
end

function DG.CardArtFor(d)
    return DG.ArtOf(d, "wide")
end
U.CardArtFor = DG.CardArtFor

function DG.PaintArt(tex, d, kind)
    tex:SetDrawLayer("BACKGROUND", 2)
    local art, coord = DG.ArtOf(d, kind)
    if art then
        tex:SetTexture(art)
        if coord then tex:SetTexCoord(coord[1], coord[2], coord[3], coord[4])
        else tex:SetTexCoord(0, 1, 0, 1) end
        return true
    end
    if IsHui() and ns.hui and ns.hui.layer then
        local c = ns.hui.layer.L2
        tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
    else
        tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(DG.NOART_COLOR[1], DG.NOART_COLOR[2], DG.NOART_COLOR[3], 1))
    end
    return false
end

function DG.X(level)
    return DG.AX0 + (level - DG.LO) / (DG.HI - DG.LO) * (DG.AX1 - DG.AX0)
end

function DG.Pack(list)
    local sorted = {}
    for _, d in ipairs(list) do
        if not d.noList then sorted[#sorted + 1] = d end
    end
    table.sort(sorted, function(a, b)
        if a.levelMin ~= b.levelMin then return a.levelMin < b.levelMin end
        return a.levelMax < b.levelMax
    end)
    local right, out = {}, {}
    for _, d in ipairs(sorted) do
        local x1 = DG.X(d.levelMin)
        local x2 = math.max(DG.X(d.levelMax), x1 + DG.MINW)
        if x2 > DG.BARMAX then x2 = DG.BARMAX end
        local lane
        for i = 1, #right do
            if right[i] + DG.GAPX <= x1 then
                lane = i
                break
            end
        end
        if not lane then
            right[#right + 1] = 0
            lane = #right
        end
        right[lane] = x2
        out[#out + 1] = { d = d, lane = lane, x1 = x1, x2 = x2 }
    end
    return out, #right
end

DG.CARD_COLS, DG.CARD_H, DG.CARD_GAP = 5, 58, 8
DG.GUTTER = 8
DG.CHILD_W = CONTENT_W - PAGE_INSET * 2
DG.CARD_W = math.floor((DG.CHILD_W - DG.GUTTER * 2 - (DG.CARD_COLS - 1) * DG.CARD_GAP) / DG.CARD_COLS)
DG.CARD_GLOW_K = { 0.16, 0.12, 0.09, 0.06, 0.04, 0.02 }
DG.CARD_STROKE = false
DG.CARD_TEXT_OUTLINE = "OUTLINE"
DG.CARD_MASK = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFCardMaskRect"
DG.CARD_SHADE = { { 1, 0.22, 0.78, 0.82, 0.92 } }
DG.HERE_BREATH = 2.2
DG.HERE_TAG_H = 15
DG.HERE_TAG_FS = 11
DG.HERE_TAG_W = 58
DG.HERE_TAG_X = 8
DG.HERE_TAG_Y = -1

local hereCards = {}
local hereTicker
local hereJob

local function HereKey(s)
    if type(s) ~= "string" then return nil end
    local t = s:gsub("[%s%p]", "")
    if t == "" then return nil end
    return t:lower()
end

local HERE_SUB
local function HereSubIndex()
    if HERE_SUB then return HERE_SUB end
    local out = {}
    local src = ns.SubzoneWing
    if type(src) ~= "table" then
        HERE_SUB = out
        return out
    end
    for iid, row in pairs(src) do
        if type(row) == "table" then
            local m = {}
            for k, slug in pairs(row) do
                local kk = HereKey(k)
                if kk and type(slug) == "string" and m[kk] == nil then m[kk] = slug end
            end
            out[tonumber(iid) or iid] = m
        end
    end
    HERE_SUB = out
    return out
end

function DG.HereSlug()
    if type(GetInstanceInfo) ~= "function" then return nil end
    local ok, nm, itype, _, _, _, _, _, iid = pcall(GetInstanceInfo)
    if not ok then return nil end
    iid = tonumber(iid)
    local inside = (type(itype) == "string" and itype ~= "none") or (iid and iid > 0) or false
    if not inside and type(IsInInstance) == "function" then
        local ok2, a, b = pcall(IsInInstance)
        if ok2 and b then inside = a and true or false end
    end
    if not inside then return nil end
    local sub
    if type(GetSubZoneText) == "function" then
        local ok3, v = pcall(GetSubZoneText)
        if ok3 and type(v) == "string" and v ~= "" then sub = v end
    end
    local sk = HereKey(sub)
    local row = iid and HereSubIndex()[iid] or nil
    if sk and row and row[sk] then return row[sk] end
    local IM = ns.InstanceMap
    local one = (iid and IM and type(IM.inst) == "table") and IM.inst[iid] or nil
    if type(one) == "string" then return one end
    local list = ns.DungeonData and ns.DungeonData.dungeons
    if type(list) ~= "table" then return nil end
    local cands = {}
    local k1 = HereKey(nm)
    if k1 then cands[#cands + 1] = k1 end
    if type(GetRealZoneText) == "function" then
        local ok4, z = pcall(GetRealZoneText)
        local k2 = ok4 and HereKey(z) or nil
        if k2 and k2 ~= k1 then cands[#cands + 1] = k2 end
    end
    for i = 1, #cands do
        local k = cands[i]
        for j = 1, #list do
            local d = list[j]
            if HereKey(d.name) == k or HereKey(d.nameEn) == k then return d.id end
        end
    end
    return nil
end

local function HereRing(card, a)
    local ring = card.__hereRing
    if not ring then return end
    for i = 1, #ring do
        local t = ring[i]
        if t then t:SetAlpha(a) end
    end
end

local function HereClear()
    for i = 1, #hereCards do HereRing(hereCards[i], 0) end
    for i = #hereCards, 1, -1 do hereCards[i] = nil end
end

local function HereStop()
    if hereTicker then
        hereTicker:Cancel()
        hereTicker = nil
    end
end

local function HereStep()
    local sc = U.dungeonListScroll
    if not (sc and sc:IsShown()) then
        HereClear()
        HereStop()
        return
    end
    local a = 0.34 + 0.66 * (0.5 + 0.5 * math.sin(GetTime() * (2 * math.pi / DG.HERE_BREATH)))
    for i = #hereCards, 1, -1 do
        local c = hereCards[i]
        if not (c and c.__hereOn) then
            HereRing(c, 0)
            table.remove(hereCards, i)
        else
            HereRing(c, c.__hovOn and 0 or a)
        end
    end
    if #hereCards == 0 then HereStop() end
end

function DG.HereRescan()
    for i = #hereCards, 1, -1 do hereCards[i] = nil end
    local pool = U.dungeonListPool
    if pool then
        for i = 1, #pool.card do
            local c = pool.card[i]
            if c.__active and c.__hereOn then hereCards[#hereCards + 1] = c end
        end
    end
    if #hereCards == 0 then
        HereStop()
        return
    end
    if not hereTicker and C_Timer and C_Timer.NewTicker then
        hereTicker = C_Timer.NewTicker(0.05, HereStep)
    end
end

function DG.PaintHere(card, on)
    if not card then return end
    on = on and true or false
    local changed = (not not card.__hereOn) ~= on
    card.__hereOn = on
    if skin and changed then skin.Refresh(card) end
    if card.badge then card.badge:Hide() end
    local tag = card.hereTag
    if tag then
        if on then
            local ac = (ns.hui and ns.hui.ACCENT) or { 0.27, 0.75, 0.45 }
            if ns.hui and ns.hui.PaintSolidChip then
                ns.hui.PaintSolidChip(tag, L["当前所在"], ac, nil, DG.HERE_TAG_FS)
            end
            tag:ClearAllPoints()
            tag:SetPoint("LEFT", card, "LEFT", DG.HERE_TAG_X, DG.HERE_TAG_Y)
            tag:Show()
        else
            tag:Hide()
        end
    end
    local rfs, rico = card.rfs, card.rico
    local realW = 0
    if rfs and rfs:IsShown() then
        realW = (rfs:GetStringWidth() or 0) + 16 + 8
        rfs:ClearAllPoints()
        rfs:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -5)
        if rico then
            rico:ClearAllPoints()
            rico:SetPoint("RIGHT", rfs, "LEFT", -4, 0)
            if card.ricoHi then
                card.ricoHi:ClearAllPoints()
                card.ricoHi:SetPoint("RIGHT", rfs, "LEFT", -4, 0)
            end
        end
    end
    if card.name then
        local reserve = 8 + realW
        card.name:SetPoint("RIGHT", card, "RIGHT", -reserve, 0)
    end
    HereRing(card, 0)
end

function DG.HereZoneChanged()
    if hereJob then hereJob:Cancel() end
    hereJob = C_Timer.After(0.6, function()
        hereJob = nil
        local sc = U.dungeonListScroll
        if sc and sc:IsShown() then DG.BuildList() end
    end)
end

local function HereRegister()
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    ev:RegisterEvent("ZONE_CHANGED")
    ev:SetScript("OnEvent", function() DG.HereZoneChanged() end)
    DG.__hereEvt = ev
end

if ns.Init then ns.Init(HereRegister) end

local function CardRoundTex(tex)
    if not (tex and tex.AddMaskTexture) then return end
    local f = tex:GetParent()
    if not f then return end
    local m = f:CreateMaskTexture(nil, "OVERLAY")
    m:SetAllPoints(tex)
    m:SetTexture(DG.CARD_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    tex:AddMaskTexture(m)
    tex.__dfMask = m
end

function DG.WheelScroll(scroll, child, delta)
    if not (scroll and child) then return end
    local maxScroll = math.max(0, child:GetHeight() - scroll:GetHeight())
    scroll:SetVerticalScroll(math.max(0, math.min(maxScroll, scroll:GetVerticalScroll() - delta * 48)))
    if scroll == U.dungeonQuestScroll then DG.CullQuestRows()
    elseif scroll == U.dungeonGuideScroll then DG.CullGuideCards()
    elseif scroll == U.dungeonDetailScroll then DG.CullLootCards() end
end

function DG.ClampScroll(sf, child, val)
    if not (sf and child) then return end
    local cw = tonumber(child.GetHeight and child:GetHeight()) or 0
    local vw = tonumber(sf.GetHeight and sf:GetHeight()) or 0
    local mx = math.max(0, cw - vw)
    local v = tonumber(val) or 0
    if v < 0 then v = 0 end
    if v > mx then v = mx end
    sf:SetVerticalScroll(v)
end

local function CardEdge(card, r, g, b, a)
    if skin then skin.Refresh(card) end
    a = a or 1
    if card.__rborder then
        for _, t in ipairs(card.__rborder) do
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
            t:SetAlpha(a)
        end
    elseif not card.__noStroke then
        card:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(r, g, b, a))
    end
    local gl = card.__rglow
    if gl then
        for i = 1, #gl do
            local e = gl[i]
            local al = a * e[2]
            for _, t in ipairs(e[1]) do
                t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
                t:SetAlpha(al)
            end
        end
    end
end

local function PaintCardName(card)
    local native = skin and skin.IsActive()
    local color = card.__upcoming and C_DIM or C_WHITE
    if native then
        color = card.__upcoming and C_TEXT or ns.hui.ACCENT
    end
    if card.rfs:IsShown() then
        local progress = card.__upcoming and (native and C_TEXT or C_DIM) or C_WHITE
        card.rfs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(progress)))
    end
    card.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(color)))
    if not skin or (not not card.__dfNative)==native then return end
    card.__dfNative = native
    card.dim:SetAlpha(native and 0.65 or 1)
    card.name:SetFont(FONT_BASE or ns.FONT,native and 15 or 16,DG.CARD_TEXT_OUTLINE)
    card.meta:SetFont(FONT_BASE or ns.FONT,native and 12 or 14,DG.CARD_TEXT_OUTLINE)
    card.meta:SetPoint("BOTTOMLEFT",card,"BOTTOMLEFT",8,native and 5 or 3)
    if native then card.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(0.91,0.84,0.70))
    else card.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY))) end
end

function DG.PaintListHeader(ui)
    local native = skin and skin.IsActive()
    local color = ui.__groupColor
    if not color then return end
    if skin and (not not ui.__dfNative)~=native then
        ui.__dfNative = native
        ui.txt:SetFont(Fnt(native and 15 or 16))
        ui.hint:SetFont(Fnt(native and 12 or 14))
        local size = native and 11 or 14
        ui.arrU:SetSize(size,size)
        ui.arrD:SetSize(size,size)
        if native then ui.hint:SetTextColor(_G.DF_NS.VisualComp.RGB(0.76,0.70,0.60))
        else ui.hint:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM))) end
    end
    if native then
        color = ui.__hasEntries and C_WHITE or C_DIM
        if ui.hit.__key=="rec" and ui.__hasEntries then color = C_GOLD end
        ui.div:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.46,0.35,0.18,ui.__hasEntries and 0.78 or 0.44))
    else
        ui.div:SetColorTexture(_G.DF_NS.VisualComp.RGB(color[1],color[2],color[3],0.30))
    end
    ui.txt:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(color)))
    local arrow = native and ui.__hasEntries and C_GOLD or color
    ui.arrU:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(arrow)))
    ui.arrD:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(arrow)))
end

function DG.NewCard(parent)
    local card = CreateFrame("Button", nil, parent, "BackdropTemplate")
    card:SetSize(DG.CARD_W, DG.CARD_H)
    card:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    card:SetBackdropColor(0, 0, 0, 0)
    local rounded = false
    if IsHui() and ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(card, 6, ns.hui.layer.L2, "both", false)
        card:SetBackdropBorderColor(0, 0, 0, 0)
        if ns.hui.BuildRoundBorder then
            if DG.CARD_STROKE == false then
                card.__noStroke = true
            else
                card.__rborder = ns.hui.BuildRoundBorder(card, 6, ns.hui.CARD_BORDER, card, "OVERLAY", "both", 1)
                local gl = {}
                for step, k in ipairs(DG.CARD_GLOW_K) do
                    local pc = ns.hui.BuildRoundBorder(card, 6, ns.hui.CARD_BORDER, card, "OVERLAY", "both", 1, nil, nil, nil, step)
                    if pc then gl[#gl + 1] = { pc, k } end
                end
                card.__rglow = gl
            end
            local sh = {}
            for i = 1, #DG.CARD_SHADE do
                local e = DG.CARD_SHADE[i]
                local pc = ns.hui.BuildRoundBorder(card, 6, { e[3], e[4], e[5], e[2] },
                    card, "OVERLAY", "both", 1, nil, nil, nil, e[1])
                if pc then
                    for _, t in ipairs(pc) do t:SetAlpha(e[2]) end
                    sh[#sh + 1] = pc
                end
            end
            card.__rshade = sh
        end
        rounded = true
    end
    card.art = card:CreateTexture(nil, "BACKGROUND")
    card.art:SetAllPoints()
    if rounded then CardRoundTex(card.art) end
    card.dim = card:CreateTexture(nil, "ARTWORK")
    card.dim:SetAllPoints()
    if rounded then CardRoundTex(card.dim) end
    card.plate = card:CreateTexture(nil, "ARTWORK")
    card.plate:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 1, 1)
    card.plate:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -1, 1)
    card.plate:SetHeight(20)
    if rounded then CardRoundTex(card.plate) end
    if IsHui() then
        card.plate:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\VGradient")
    else
        card.plate:SetColorTexture(0, 0, 0, 0.55)
    end
    card.name = MakeFS(card, 16, C_WHITE, "LEFT", DG.CARD_TEXT_OUTLINE)
    card.name:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -5)
    card.name:SetWordWrap(false)
    card.name:SetShadowColor(0, 0, 0, 1)
    card.name:SetShadowOffset(1, -1)
    card.meta = MakeFS(card, 14, C_GREY, "LEFT", DG.CARD_TEXT_OUTLINE)
    card.meta:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 8, 3)
    card.meta:SetShadowColor(0, 0, 0, 1)
    card.meta:SetShadowOffset(1, -1)
    card.badge = MakeFS(card, 14, { 0.42, 0.94, 0.62 }, "RIGHT", DG.CARD_TEXT_OUTLINE)
    card.badge:SetPoint("TOPRIGHT", card, "TOPRIGHT", -7, -4)
    card.badge:SetShadowColor(0, 0, 0, 1)
    card.badge:SetShadowOffset(1, -1)
    card.badge:SetText(L["新"])
    card.rfs = MakeFS(card, 16, { 1, 1, 1 }, "RIGHT", DG.CARD_TEXT_OUTLINE)
    card.rfs:SetPoint("TOPRIGHT", card, "TOPRIGHT", -8, -5)
    card.rfs:SetShadowColor(0, 0, 0, 1)
    card.rfs:SetShadowOffset(1, -1)
    card.rfs:Hide()
    card.rico = card:CreateTexture(nil, "ARTWORK")
    card.rico:SetSize(16, 16)
    card.rico:SetPoint("RIGHT", card.rfs, "LEFT", -4, 0)
    if card.rico.AddMaskTexture and card.CreateMaskTexture then
        local rmask = card:CreateMaskTexture(nil, "OVERLAY")
        rmask:SetAllPoints(card.rico)
        rmask:SetTexture("Interface/AddOns/DungeonsForever/Media/LibHUI/HUICircle",
            "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        card.rico:AddMaskTexture(rmask)
    end
    card.rico:Hide()
    card.ricoHi = card:CreateTexture(nil, "OVERLAY")
    card.ricoHi:SetSize(16, 16)
    card.ricoHi:SetPoint("RIGHT", card.rfs, "LEFT", -4, 0)
    card.ricoHi:SetBlendMode("ADD")
    card.ricoHi:SetAlpha(0.45)
    CardRoundTex(card.ricoHi)
    card.ricoHi:Hide()
    card.__hovOn = false
    if IsHui() and ns.hui then
        if ns.hui.MakeSolidChip then
            card.hereTag = ns.hui.MakeSolidChip(card, nil, DG.HERE_TAG_H)
            if card.hereTag.t then
                card.hereTag.t:SetFont(ns.FONT, DG.HERE_TAG_FS, DG.CARD_TEXT_OUTLINE)
                card.hereTag.t.__chipFs = DG.HERE_TAG_FS
            end
            card.hereTag:Hide()
        end
        if rounded and ns.hui.BuildRoundBorder then
            local ac = ns.hui.ACCENT
            if ac then
                local ring = ns.hui.BuildRoundBorder(card, 6, { ac[1], ac[2], ac[3], 1 },
                    card, "OVERLAY", "both", 1)
                if ring then
                    for i = 1, #ring do ring[i]:SetAlpha(0) end
                    card.__hereRing = ring
                end
            end
        end
    end
    if skin then
        skin.Register(card,"poster",{legacyCard=true})
        skin.Suppress(card,card.__rborder,card.__rshade)
        for _,layer in ipairs(card.__rglow or {}) do skin.Suppress(card,layer[1]) end
    end
    card:SetScript("OnEnter", function(self)
        self.__hovOn = true
        CardEdge(self, 1, 1, 1, 0.9)
        if not self.__tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(self.__tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    card:SetScript("OnLeave", function(self)
        self.__hovOn = false
        local e = self.__edge
        if e then CardEdge(self, e[1], e[2], e[3], e[4])
        elseif skin then skin.Refresh(self) end
        GameTooltip:Hide()
    end)
    card:EnableMouseWheel(true)
    card:SetScript("OnMouseWheel", function(self, delta)
        DG.WheelScroll(U.dungeonListScroll, U.dungeonListChild, delta)
    end)
    card:SetScript("OnClick", function(self)
        if self.__d then U:ShowDungeonDetail(self.__d) end
        ns.PlaySound(1)
    end)
    return card
end

function DG.GroupOf(d, lv)
    if d.levelMin > lv then return "up" end
    if d.levelMax and lv <= d.levelMax then return "rec" end
    return "now"
end

local function questDiffColor(qlv, lv)
    local ok, c = pcall(GetQuestDifficultyColor, qlv)
    if ok and type(c) == "table" and c.r then return c.r, c.g, c.b end
    local dlt = qlv - lv
    if dlt >= 3 then return 1, 0.3, 0.25 end
    if dlt >= -2 then return 1, 0.82, 0 end
    if dlt >= -5 then return 0.25, 0.78, 0.27 end
    return 0.6, 0.6, 0.6
end

function DG.DiffColor(d, lv)
    local lo, hi = d and d.levelMin, d and d.levelMax
    if type(lo) ~= "number" or lo <= 0 then return nil end
    lv = lv or 0
    if lv < lo then return questDiffColor(lo, lv) end
    if hi and lv > hi then return questDiffColor(hi, lv) end
    return 0.25, 0.78, 0.27
end

function DG.NameHit(d, q)
    if q == "" then return true end
    if d.name and string.find(string.lower(d.name), q, 1, true) then return true end
    if d.nameEn and string.find(string.lower(d.nameEn), q, 1, true) then return true end
    if d.alias and string.find(string.lower(d.alias), q, 1, true) then return true end
    return false
end

function DG.BuildList()
    local data = ns.DungeonData
    local scroll, child, pool = U.dungeonListScroll, U.dungeonListChild, U.dungeonListPool
    if not (data and data.dungeons and scroll and child and pool) then return end

    local lv = UnitLevel("player") or 0
    U.dungeonListLevel = lv
    local hereSlug = DG.HereSlug()
    local q = string.lower(U.dungeonSearchText or "")

    local cols, gx = DG.CARD_COLS, DG.CARD_GAP
    local cardW = DG.CARD_W

    local collapsed = U.dungeonListCollapsed
    if type(collapsed) ~= "table" then collapsed = {} end
    U.dungeonListCollapsed = collapsed

    local groups = {
        { key = "rec", label = L["推荐"],         hint = L["等级正合适，优先前往"], color = C_GOLD },
        { key = "now", label = L["现在可以进入"], hint = L["等级已超出，仍可前往"], color = { 0.74, 0.80, 0.90 } },
        { key = "up",  label = L["还需升级"],     hint = L["等级达到下限后开放"],   color = { 0.74, 0.72, 0.68 } },
    }
    local buckets = { now = {}, rec = {}, up = {} }
    for _, d in ipairs(data.dungeons) do
        if not d.noList and DG.NameHit(d, q) then
            local b = buckets[DG.GroupOf(d, lv)]
            b[#b + 1] = d
        end
    end

    if q ~= "" then
        local vg = {}
        for _, g in ipairs(groups) do
            if #buckets[g.key] > 0 then vg[#vg + 1] = g end
        end
        groups = vg
    end
    for _, g in ipairs(groups) do
        local list = buckets[g.key]
        table.sort(list, function(a, b)
            if a.levelMin ~= b.levelMin then return a.levelMin < b.levelMin end
            return a.levelMax < b.levelMax
        end)
    end

    DG.__bl = {
        child = child, pool = pool, groups = groups, buckets = buckets,
        collapsed = collapsed, q = q, hereSlug = hereSlug,
        cols = cols, gx = gx, cardW = cardW,
        gi = 1, ii = 0, y = -4, nCard = 0, nHdr = 0,
    }
    DG.BuildListNext()
end

function DG.BuildListNext()
    local st = DG.__bl
    if not st then return end
    local child, pool, groups, buckets = st.child, st.pool, st.groups, st.buckets
    local cols, gx, cardW = st.cols, st.gx, st.cardW
    local collapsed, q, hereSlug = st.collapsed, st.q, st.hereSlug
    local t0 = debugprofilestop and debugprofilestop() or 0
    local cap = 1.0
    local more = true
    while more do
        if st.gi > #groups then
            more = false
            break
        end
        local g = groups[st.gi]
        local list = buckets[g.key]
        if st.ii == 0 then
            st.nHdr = st.nHdr + 1
            local ui = pool.hdr[st.nHdr]
            if not ui then
                ui = {
                    txt = MakeFS(child, 16, C_GOLD, "LEFT"),
                    hint = MakeFS(child, 14, C_DIM, "LEFT"),
                    div = child:CreateTexture(nil, "ARTWORK"),
                }
                ui.div:SetHeight(1)
                ui.arrD = child:CreateTexture(nil, "ARTWORK")
                ui.arrD:SetSize(14, 14)
                ui.arrD:SetTexture("Interface/AddOns/DungeonsForever/Media/textures/arrow.tga")
                ui.arrD:SetRotation(math.pi)
                ui.arrU = child:CreateTexture(nil, "ARTWORK")
                ui.arrU:SetSize(14, 14)
                ui.arrU:SetTexture("Interface/AddOns/DungeonsForever/Media/textures/arrow.tga")
                ui.hit = CreateFrame("Button", nil, child)
                ui.hit:SetHeight(26)
                ui.hit:RegisterForClicks("LeftButtonUp")
                ui.hit:SetScript("OnClick", function(self)
                    local key = self.__key
                    if not key then return end
                    collapsed[key] = not collapsed[key] or nil
                    ns.PlaySound(1)
                    DG.BuildList()
                end)
                ui.hit:SetScript("OnEnter", function(self)
                    if not self.__key then return end
                    GameTooltip:SetOwner(self, "ANCHOR_TOP")
                    GameTooltip:ClearLines()
                    GameTooltip:AddLine(L["点击折叠 / 展开该组"], 1, 1, 1, true)
                    GameTooltip:Show()
                end)
                ui.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
                ui.hit:EnableMouseWheel(true)
                ui.hit:SetScript("OnMouseWheel", function(self, delta)
                    DG.WheelScroll(U.dungeonListScroll, U.dungeonListChild, delta)
                    DG.CullListRows()
                end)
                pool.hdr[st.nHdr] = ui
            end
            local y = st.y
            local isClosed = collapsed[g.key] == true
            ui.__closed = isClosed
            ui.__active = true
            ui.__groupColor,ui.__hasEntries = g.color,#list>0
            ui.hit.__key = g.key
            DG.PaintListHeader(ui)
            ui.txt:SetText(g.label .. " · " .. #list .. L[" 个"])
            ui.txt:ClearAllPoints()
            ui.txt:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUTTER + 18, y)
            for _, at in ipairs({ ui.arrD, ui.arrU }) do
                at:ClearAllPoints()
                at:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUTTER, y - 2)
            end
            ui.arrD:SetShown(not isClosed)
            ui.arrU:SetShown(isClosed)
            ui.hint:SetText(g.hint)
            ui.hint:ClearAllPoints()
            ui.hint:SetPoint("LEFT", ui.txt, "RIGHT", 10, 0)
            ui.div:ClearAllPoints()
            ui.div:SetPoint("TOPLEFT", ui.txt, "BOTTOMLEFT", -(DG.GUTTER + 14), -6)
            ui.div:SetPoint("RIGHT", child, "RIGHT", -DG.GUTTER, 0)
            ui.div:Show()
            ui.hit:ClearAllPoints()
            ui.hit:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUTTER, y)
            ui.hit:SetPoint("RIGHT", child, "RIGHT", -DG.GUTTER, 0)
            ui.hit:Show()
            ui.__vtop = -y
            ui.__vh = 28
            st.y = y - 28
            if isClosed then
                st.y = st.y - 2
                st.ii = #list + 1
            end
            st.ii = st.ii + 1
            if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
                break
            end
        elseif st.ii > #list then
            local rows = math.ceil(#list / cols)
            st.y = st.y - rows * (DG.CARD_H + gx) - 12
            st.gi = st.gi + 1
            st.ii = 0
            if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
                break
            end
        else
            local i = st.ii
            local d = list[i]
            local col = (i - 1) % cols
            local row = math.floor((i - 1) / cols)
            st.nCard = st.nCard + 1
            local card = pool.card[st.nCard]
            if not card then
                card = DG.NewCard(child)
                pool.card[st.nCard] = card
            end
            local y = st.y
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUTTER + col * (cardW + gx), y - row * (DG.CARD_H + gx))
            local ea = (g.key == "up") and 0.30 or 0.70
            if q ~= "" then
                card.__edge = { 1, 1, 1, 0.9 }
                CardEdge(card, 1, 1, 1, 0.9)
            else
                card.__edge = { g.color[1], g.color[2], g.color[3], ea }
                CardEdge(card, g.color[1], g.color[2], g.color[3], ea)
            end
            DG.PaintArt(card.art, d, "wide")
            card.dim:SetColorTexture(0, 0, 0,
                (g.key == "rec") and 0.38 or ((g.key == "now") and 0.52 or 0.66))
            card.__upcoming = g.key == "up"
            card.name:SetText(d.name)
            card.name:ClearAllPoints()
            card.name:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -5)
            card.name:SetPoint("RIGHT", card, "RIGHT", d.isNew and -24 or -8, 0)
            local qd, qt = DG.QuestProgress(d)
            card.meta:SetText(d.levelMin .. "–" .. d.levelMax ..
                (qt > 0 and format(L[" · 任务 %d/%d"], qd, qt) or ""))
            card.badge:SetShown(false)
            local rtk = ns.RealTrack
            if rtk and card.rico then
                local rd, rtodo, rnone, rtotal = rtk.Counts(d.id)
                if not d.raid and rtotal and rtotal > 0 then
                    card.rico:SetTexture(rtk.CurIcon())
                    card.rico:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                    if card.ricoHi then
                        card.ricoHi:SetTexture(rtk.CurIcon())
                        card.ricoHi:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                        card.ricoHi:Show()
                    end
                    card.rfs:SetText(rd .. "/" .. rtotal)
                    card.rico:Show()
                    card.rfs:Show()
                else
                    card.rico:Hide()
                    if card.ricoHi then card.ricoHi:Hide() end
                    card.rfs:Hide()
                end
            end
            PaintCardName(card)
            card.__tip = d.name .. "  " .. d.nameEn .. "\n" ..
                format(L["等级 %d–%d · %s"], d.levelMin, d.levelMax, d.zone or L["位置未知"])
            card.__d = d
            card.__active = true
            card.__vtop = -y + row * (DG.CARD_H + gx)
            card.__vh = DG.CARD_H
            if card.IsMouseOver and card:IsMouseOver() then
                card.__hovOn = true
                CardEdge(card, 1, 1, 1, 0.9)
            else
                card.__hovOn = false
                local e = card.__edge
                CardEdge(card, e[1], e[2], e[3], e[4])
            end
            card:Show()
            DG.PaintHere(card, hereSlug and d.id == hereSlug)
            st.ii = st.ii + 1
            if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
                break
            end
        end
    end

    if st.gi <= #groups then
        DG.PushStep(DG.BuildListNext)
        DG.RunSteps()
        return
    end

    local nCard, nHdr, y = st.nCard, st.nHdr, st.y
    for i = nCard + 1, #pool.card do
        pool.card[i].__active = false
        DG.PaintHere(pool.card[i], false)
        pool.card[i]:Hide()
    end
    for i = nHdr + 1, #pool.hdr do
        pool.hdr[i].__active = false
        pool.hdr[i].txt:Hide()
        pool.hdr[i].hint:Hide()
        pool.hdr[i].div:Hide()
        pool.hdr[i].arrD:Hide()
        pool.hdr[i].arrU:Hide()
        pool.hdr[i].hit:Hide()
    end
    child:SetHeight(math.max(10, -y + 10))
    DG.CullListRows(true)
    DG.HereRescan()
    DG.__bl = nil
end

function DG.CullListRows(force)
    local sc, pool = U.dungeonListScroll, U.dungeonListPool
    if not (sc and pool and sc:IsShown()) then return end
    local gt = sc.GetTop and sc:GetTop()
    if type(gt) ~= "number" then return end
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(viewH) ~= "number" then return end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    local last = pool.__cullSig
    if not force and last and last.gt == gt and last.h == viewH and last.v == v then return end
    local vTop, vBot = v - 2, v + viewH + 2
    for _, card in ipairs(pool.card) do
        if not card.__active then
            card:Hide()
        else
            local cy = card.__vtop
            if type(cy) == "number" then
                local ch = card.__vh or DG.CARD_H
                if (cy + ch) > vTop and cy < vBot then card:Show() else card:Hide() end
            end
        end
    end
    for _, ui in ipairs(pool.hdr) do
        local parts = { ui.txt, ui.hint, ui.div, ui.hit }
        if not ui.__active then
            for _, part in ipairs(parts) do
                if part then part:Hide() end
            end
        else
            local cy = ui.__vtop
            local vis = false
            if type(cy) == "number" then
                local ch = ui.__vh or 28
                vis = (cy + ch) > vTop and cy < vBot
            end
            for _, part in ipairs(parts) do
                if part then
                    if vis then part:Show() else part:Hide() end
                end
            end
            if ui.arrD and ui.arrU then
                if vis and not ui.__closed then ui.arrD:Show() else ui.arrD:Hide() end
                if vis and ui.__closed then ui.arrU:Show() else ui.arrU:Hide() end
            end
        end
    end
    pool.__cullSig = { gt = gt, h = viewH, v = v }
end

function DG.ListFadesVisible(vis)
    local fades = U.dungeonListFades
    if not fades then return end
    for _, f in ipairs(fades) do
        if vis then f:Show() else f:Hide() end
    end
end

function DG.DetailTopMask(topY)
    local detail = U.dungeonDetail
    local base = U.dungeonDetailBase
    if not (detail and base) then return end
    if not (IsHui() and ns.hui and ns.hui.layer and ns.hui.layer.L0) then return end
    local L0 = ns.hui.layer.L0
    local mask = CreateFrame("Frame", nil, detail)
    mask:SetFrameLevel(base + 2)
    mask:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 8)
    mask:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, 8)
    mask:SetPoint("BOTTOMLEFT", detail, "TOPLEFT", 0, -topY)
    mask:SetPoint("BOTTOMRIGHT", detail, "TOPRIGHT", 0, -topY)
    local tex = mask:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints()
    tex:SetTexture("Interface\\Buttons\\WHITE8x8")
    tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(L0[1], L0[2], L0[3], L0[4] or 1))
    mask:Hide()
    return mask
end

function DG.RaiseDetailChrome()
    local base = U.dungeonDetailBase
    if not base then return end
    if U.dungeonDetailHero then U.dungeonDetailHero:SetFrameLevel(base + 3) end
    if U.dungeonDetailTipZone then U.dungeonDetailTipZone:SetFrameLevel(base + 3) end
    if U.dungeonBack then U.dungeonBack:SetFrameLevel(base + 3) end
    local lv = base + 4
    for _, bt in pairs(U.dungeonTabBtns or {}) do bt:SetFrameLevel(lv) end
    for _, chip in ipairs(U.dungeonEntChips or {}) do chip:SetFrameLevel(lv) end
    for _, bt in ipairs(U.dungeonFilterBtns or {}) do bt:SetFrameLevel(lv) end
    if U.dungeonQDoneTg then U.dungeonQDoneTg:SetFrameLevel(lv) end
    if U.dungeonLootBossDd then U.dungeonLootBossDd:SetFrameLevel(lv) end
    if U.dungeonLootEquipBtn then U.dungeonLootEquipBtn:SetFrameLevel(lv) end
    for _, bt in ipairs(U.dungeonLootViewBtns or {}) do bt:SetFrameLevel(lv) end
    if U.lootFilterBar then U.lootFilterBar:SetFrameLevel(lv) end
    if U.dungeonLootBar then
        U.dungeonLootBar.track:SetFrameLevel(lv)
        U.dungeonLootBar.thumb:SetFrameLevel(lv + 1)
    end
    if DG.SyncLootBar then DG.SyncLootBar() end
end

local function VScrollBounds(sc)
    local gt = sc.GetTop and sc:GetTop()
    if type(gt) ~= "number" then return nil end
    local viewH = sc.GetHeight and sc:GetHeight()
    if type(viewH) ~= "number" then return nil end
    local v = sc.GetVerticalScroll and sc:GetVerticalScroll() or 0
    if type(v) ~= "number" then v = 0 end
    return v - 2, v + viewH + 2
end

local function CullVItems(sc, items, defH, clipBot)
    if type(items) ~= "table" then return end
    local vTop, vBot = VScrollBounds(sc)
    if not vTop then return end
    for _, el in ipairs(items) do
        if el.__vgen == DG.__vgen and type(el.__vtop) == "number" then
            local bot = el.__vtop + (el.__vh or defH)
            local inn = bot > vTop and (not clipBot or bot <= vBot)
            if inn then
                if el.__shown == false then el:Hide() else el:Show() end
            else
                el:Hide()
            end
        end
    end
end

function DG.CullQuestRows()
    local sc, pool = U.dungeonQuestScroll, U.dungeonQuestPool
    if not (sc and pool and sc.IsShown and sc:IsShown()) then return end
    CullVItems(sc, pool.row, DG.Q_ROW_H, true)
    local vTop, vBot = VScrollBounds(sc)
    if not vTop then return end
    for _, hd in ipairs(pool.hdr or {}) do
        if hd.__vgen == DG.__vgen and type(hd.__vtop) == "number" then
            local bot = hd.__vtop + (hd.__vh or DG.Q_HDR_H)
            local vis = bot > vTop and bot <= vBot
            if vis then hd.name:Show() hd.cnt:Show() else hd.name:Hide() hd.cnt:Hide() end
        end
    end
end

function DG.CullGuideCards()
    local sc, pool = U.dungeonGuideScroll, U.dungeonGuidePool
    if not (sc and pool and sc.IsShown and sc:IsShown()) then return end
    if DG.RG and DG.RG.body and DG.RG.body:IsShown() then return end
    CullVItems(sc, pool.card, 100)
end

function DG.CullLootCards()
    local sc, pool = U.dungeonDetailScroll, U.dungeonDetailPool
    if not (sc and pool and sc.IsShown and sc:IsShown()) then return end
    DG.SyncLootBar()
    CullVItems(sc, pool.card, DG.LOOT_CARD_MIN_H)
    CullVItems(sc, pool.item, DG.LOOT_CARD_H)
    local vTop, vBot = VScrollBounds(sc)
    if not vTop then return end
    for _, hd in ipairs(pool.hdr or {}) do
        if hd.__vgen == DG.__vgen and type(hd.__vtop) == "number" then
            local vis = (hd.__vtop + (hd.__vh or DG.LOOT_HDR_H)) > vTop and hd.__vtop < vBot
            if vis then hd.name:Show() hd.cnt:Show() else hd.name:Hide() hd.cnt:Hide() end
        end
    end
end

function DG.BuildDungeons()
    if U.dungeonBuilt then return end
    local data = ns.DungeonData
    if not (data and data.dungeons and #data.dungeons > 0) then return end
    local page = U.dungeonPage
    if not page then return end
    U.dungeonBuilt = true

    local CARD_TOP = DG.GUTTER
    local DETAIL_Y = DG.GUTTER
    local LIST_Y = CARD_TOP + DG.GUTTER
    local CARD_BOTTOM = PAGE_INSET
    local listW = CONTENT_W - PAGE_INSET * 2

    local listCard = CreateFrame("Frame", nil, page)
    listCard:SetPoint("TOPLEFT", page, "TOPLEFT", PAGE_INSET, -CARD_TOP)
    listCard:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -PAGE_INSET, CARD_BOTTOM)
    if IsHui() and ns.hui and ns.hui.BuildRoundedBG then
        local border, covers = select(2, ns.hui.BuildRoundedBG(listCard, 6, ns.hui.layer.L1, "both", true, 1))
        if skin then
            skin.Register(listCard, "panel", { chamfer = 6 })
            skin.Suppress(listCard, border, covers)
        end
    end
    U.dungeonListCard = listCard

    local baseLv = page:GetFrameLevel()
    listCard:SetFrameLevel(baseLv + 1)

    local listScroll = CreateFrame("ScrollFrame", nil, page)
    if listScroll.SetClipsChildren then listScroll:SetClipsChildren(true) end
    listScroll:SetFrameLevel(baseLv + 2)
    listScroll:SetPoint("TOPLEFT", page, "TOPLEFT", PAGE_INSET, -LIST_Y)
    listScroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -PAGE_INSET, CARD_BOTTOM)
    local listChild = CreateFrame("Frame", nil, listScroll)
    listChild:SetSize(DG.CHILD_W, 10)
    listScroll:SetScrollChild(listChild)
    listScroll:EnableMouseWheel(true)
    listScroll:SetScript("OnMouseWheel", function(self, delta)
        local ch = U.dungeonListChild
        if not ch then return end
        local maxScroll = math.max(0, ch:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 48)))
        DG.CullListRows()
    end)
    listScroll:HookScript("OnShow", function()
        DG.CullListRows(true)
        DG.HereRescan()
    end)
    listScroll:HookScript("OnHide", function()
        for i = #hereCards, 1, -1 do hereCards[i] = nil end
        HereStop()
    end)
    listScroll:HookScript("OnVerticalScroll", function() DG.CullListRows() end)
    U.dungeonListScroll = listScroll

    if IsHui() and ns.hui and ns.hui.layer and ns.hui.layer.L0 then
        local L0 = ns.hui.layer.L0
        local mask = CreateFrame("Frame", nil, page)
        mask:SetFrameLevel(baseLv + 3)
        mask:SetPoint("TOPLEFT", listCard, "BOTTOMLEFT", 0, -1)
        mask:SetPoint("TOPRIGHT", listCard, "BOTTOMRIGHT", 0, -1)
        mask:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)
        mask:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        local tex = mask:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        tex:SetTexture("Interface\\Buttons\\WHITE8x8")
        tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(L0[1], L0[2], L0[3], L0[4] or 1))
        mask:Hide()
        U.dungeonListFades = { mask }
    end
    U.dungeonListChild = listChild
    U.dungeonListPool = { card = {}, hdr = {} }

    U.dungeonSearchText = ""
    local sb = CreateFrame("Frame", nil, listChild, "BackdropTemplate")
    sb:SetFrameLevel((listChild:GetFrameLevel() or 0) + 6)
    sb:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", -DG.GUTTER, -2)
    sb:SetSize(190, 24)
    if IsHui() and ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(sb, 5, ns.hui.layer.L2, "both", true, 1)
    else
        sb:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        sb:SetBackdropColor(0, 0, 0, 0.25)
        sb:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    local eb = CreateFrame("EditBox", nil, sb)
    eb:SetAllPoints()
    eb:SetFont(Fnt(12))
    eb:SetTextInsets(6, 6, 0, 0)
    eb:SetAutoFocus(false)
    eb:SetMaxLetters(30)
    eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local ph = MakeFS(sb, 12, C_DIM, "LEFT")
    ph:SetPoint("LEFT", sb, "LEFT", 8, 0)
    ph:SetText(L["搜索副本名称"])
    if skin then
        skin.Register(sb, "search", { edit = eb })
        if skin.SearchIcon then skin.SearchIcon(sb, eb, ph) end
    end
    eb:SetScript("OnTextChanged", function(self)
        U.dungeonSearchText = string.lower(self:GetText() or "")
        ph:SetShown(self:GetText() == "")
        DG.BuildList()
    end)
    U.dungeonSearch = sb
    U.dungeonSearchEdit = eb
    U.dungeonSearchPH = ph

    local detail = CreateFrame("Frame", nil, page)
    detail:SetPoint("TOPLEFT", page, "TOPLEFT", PAGE_INSET, -DETAIL_Y)
    detail:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -PAGE_INSET, PAGE_INSET)
    detail:SetFrameLevel(baseLv + 2)
    detail:Hide()
    U.dungeonDetail = detail
    if skin then
        detail:HookScript("OnShow", function(self)
            if self.__dfLayout then DG.RefreshDetailSkin(self) end
        end)
    end

    local oscroll = CreateFrame("ScrollFrame", nil, page)
    if oscroll.SetClipsChildren then oscroll:SetClipsChildren(true) end
    oscroll:SetFrameLevel(baseLv + 2)
    oscroll:SetPoint("TOPLEFT", page, "TOPLEFT", PAGE_INSET, -LIST_Y)
    oscroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -PAGE_INSET, PAGE_INSET)
    local ochild = CreateFrame("Frame", nil, oscroll)
    ochild:SetSize(listW - 20, 10)
    oscroll:SetScrollChild(ochild)
    oscroll:EnableMouseWheel(true)
    oscroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, ochild:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 48)))
    end)
    U.dungeonOverviewScroll = oscroll
    U.dungeonOverviewChild = ochild
    oscroll:Hide()

    DG.BuildList()
end

DG.Loader = {
    budgetMs = 4,
    preset   = "normal",
    budgetFactor = 0.05,
    capMin = 1,
    capMax = 2,
}
DG.LOADER_PRESETS = { eco = 2, normal = 4, turbo = 8 }
DG.LOADER_LABEL = { eco = L["省电"], normal = L["标准"], turbo = L["激进"] }

DG.LOADER_FACTOR = { eco = 0.6, normal = 0.8, turbo = 1.0 }

function DG.Loader.CurCap(remaining)
    local L0 = DG.Loader
    if L0.__cap then return L0.__cap end
    local dt = L0.__dt
    if type(dt) ~= "number" or dt <= 0 then dt = 16 end
    local cap = dt * (L0.budgetFactor or 0.05)
    local lo = L0.capMin or 1
    local hi = L0.capMax or 2
    if cap < lo then cap = lo end
    if cap > hi then cap = hi end
    return cap
end

function DG.Loader.SetBudget(k)
    local v = DG.LOADER_PRESETS[k]
    DG.Loader.budgetFactor = DG.LOADER_FACTOR[k] or 0.8
    if type(v) ~= "number" then return false end
    DG.Loader.budgetMs = v
    DG.Loader.preset = k
    DB().loadBudget = (k ~= "normal") and k or nil
    return true
end

function DG.Loader.Init()
    local k = DB().loadBudget
    if DG.LOADER_PRESETS[k] then
        DG.Loader.budgetMs = DG.LOADER_PRESETS[k]
        DG.Loader.budgetFactor = DG.LOADER_FACTOR[k] or 0.8
        DG.Loader.preset = k
    else
        DG.Loader.preset = "normal"
        DG.Loader.budgetMs = DG.LOADER_PRESETS.normal
        DG.Loader.budgetFactor = DG.LOADER_FACTOR.normal
    end
end

function DG.__nowMs()
    local f = debugprofilestop
    if type(f) == "function" then
        local ok, v = pcall(f)
        if ok and type(v) == "number" then return v end
    end
    return nil
end

DG.Gate = { on = false, total = 0, done = 0, minSteps = 2, skipped = false, w = CONTENT_W }

function DG.Gate.Ensure()
    if not (ns.ShowTopToast and ns.SetTopToastHold and ns.HideTopToast) then return false end
    DG.Gate.bar = nil
    DG.Gate.pill = nil
    return true
end

function DG.Gate.Paint()
    local total = DG.Gate.total
    local done = DG.Gate.done
    if total <= 0 then total = 1 end
    local pct = math.floor(done / total * 100 + 0.5)
    if pct < 0 then pct = 0 end
    local lim = (done < total) and 99 or 100
    if pct > lim then pct = lim end
    if DG.Gate.pctShow and pct < DG.Gate.pctShow then pct = DG.Gate.pctShow end
    DG.Gate.pctShow = pct
    if not ns.ShowTopToast then return end
    local eta = ""
    local t0 = DG.Gate.t0
    if t0 and done > 0 and type(debugprofilestop) == "function" then
        local el = debugprofilestop() - t0
        local left = total - done
        if left > 0 and el > 400 then
            local s = math.floor(el / done * left / 1000 + 0.5)
            if s >= 0 and s < 600 then eta = " · " .. s .. "s" end
        end
    end
    pcall(ns.ShowTopToast, L["正在载入…"] .. " " .. pct .. "%" .. eta)
end

function DG.Gate.HideUI()
    if ns.SetTopToastHold then pcall(ns.SetTopToastHold, false) end
    if ns.HideTopToast then pcall(ns.HideTopToast) end
end

function DG.Gate.Begin(n)
    DG.Gate.total = (type(n) == "number" and n > 0) and math.floor(n) or 1
    DG.Gate.done = 0
    DG.Gate.pctShow = nil
    DG.Gate.paintT = 0
    DG.Gate.skipped = false
    DG.Loader.__cap = nil
    DG.Loader.__buildT0 = type(debugprofilestop) == "function" and debugprofilestop() or nil
    DG.Gate.t0 = DG.Loader.__buildT0
    if DG.Gate.total < DG.Gate.minSteps then
        if not DG.Gate.on then DG.Gate.HideUI() end
        return
    end
    DG.Gate.on = true
    if DG.Gate.Ensure() and ns.SetTopToastHold then
        pcall(ns.SetTopToastHold, true)
    end
    local wd = DG.Gate.__wd
    if not wd then
        wd = CreateFrame("Frame")
        DG.Gate.__wd = wd
    end
    wd.__lastDone = -1
    wd.__stall = 0
    wd.__printT = 0
    wd.__lastGT = nil
    wd.__lastDP = nil
    wd:SetScript("OnUpdate", function(self)
            local gt = type(GetTime) == "function" and GetTime() or nil
            local el = 0
            if gt then
                if self.__lastGT and gt > self.__lastGT then el = (gt - self.__lastGT) * 1000 end
                self.__lastGT = gt
            elseif type(debugprofilestop) == "function" then
                local dp = debugprofilestop()
                if self.__lastDP then
                    local gap = dp - self.__lastDP
                    if gap >= 5 and gap < 5000 then el = gap end
                end
                self.__lastDP = dp
            end
            if el > 0 and el < 5000 then
                DG.Loader.__dt = math.min(math.max((DG.Loader.__dt or 16) * 0.8 + el * 0.2, 1), 5000)
                self.__printT = self.__printT + el
            end
            if not DG.Gate.on then
                self:SetScript("OnUpdate", nil)
                return
            end
            if self.__printT >= 10000 then
                self.__printT = 0
                local L0 = DG.Loader
                local fps = L0.__dt and L0.__dt > 0 and math.floor(1000 / L0.__dt) or -1
                local pct = DG.Gate.total > 0 and math.floor(DG.Gate.done / DG.Gate.total * 100 + 0.5) or 0
                local msg = (_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册] 载入中|r "))
                    .. DG.Gate.done .. "/" .. DG.Gate.total .. "（" .. pct .. "%）"
                    .. " fps～" .. tostring(fps)
                    .. string.format(ns.TR(" 切片～%sms 预算～%dms"),
                        tostring(L0.__sliceMs and math.floor(L0.__sliceMs * 10) / 10 or "?"), math.floor(L0.CurCap(DG.Gate.total - DG.Gate.done)))
                print(msg)
            end
            if DG.Gate.done ~= self.__lastDone then
                self.__lastDone = DG.Gate.done
                self.__stall = 0
            else
                self.__stall = self.__stall + el
                if self.__stall > 6000 then
                    self:SetScript("OnUpdate", nil)
                    DG.Gate.Finish()
                    print((_G.DF_NS.VisualComp.Code("ffaa40") .. ns.TR("[无限副本手册] 载入停滞已跳过，可重新打开界面重试|r")))
                end
            end
    end)
    DG.Gate.Paint()
end

function DG.Gate.Advance(k)
    DG.Gate.done = DG.Gate.done + (k or 1)
    if DG.Gate.done > DG.Gate.total then DG.Gate.total = DG.Gate.done end
    if DG.Gate.on then
        local now = type(GetTime) == "function" and GetTime() or nil
        if now then
            if now - (DG.Gate.paintT or 0) >= 0.035 then
                DG.Gate.paintT = now
                DG.Gate.Paint()
            end
        else
            DG.Gate.Paint()
        end
    end
end

function DG.Gate.Skip()
    DG.Gate.skipped = true
    DG.Gate.on = false
    DG.Loader.__buildT0 = nil
    DG.Gate.HideUI()
    if DG.DEMO_SAVE then DG.Loader.EndDemo() end
end

function DG.Gate.Finish()
    DG.Gate.done = DG.Gate.total
    if DG.Gate.on then DG.Gate.Paint() end
    DG.Gate.on = false
    DG.Loader.__buildT0 = nil
    DG.Gate.HideUI()
    if DG.DEMO_SAVE then DG.Loader.EndDemo() end
end

if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERDIAG1 = "/dfdiag"
    SlashCmdList["DUNGEONSFOREVERDIAG"] = function()
        local ok, err = pcall(function()
            local L0 = DG.Loader
            local fps = L0.__dt and L0.__dt > 0 and math.floor(1000 / L0.__dt) or -1
            local n = 0
            if GetNumAddOns and IsAddOnLoaded then
                for i = 1, GetNumAddOns() do
                    if IsAddOnLoaded(i) then n = n + 1 end
                end
            end
            local msg = (_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册] 载入诊断|r"))
                .. " fps～" .. tostring(fps)
                .. string.format(ns.TR(" 切片～%sms 预算～%dms"),
                    tostring(L0.__sliceMs and math.floor(L0.__sliceMs * 10) / 10 or "?"), math.floor(L0.CurCap(DG.Gate.total - DG.Gate.done)))
                .. string.format(ns.TR(" 进度～%s/%s 插件～%d 堆～%dMB"),
                    tostring(DG.Gate.done), tostring(DG.Gate.total), n, math.floor(collectgarbage("count") / 1024))
                print(msg)
            return msg
        end)
        if not ok then
            DEFAULT_CHAT_FRAME:AddMessage((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[dfdiag 执行出错]|r ")) .. tostring(err))
        end
    end
    SLASH_DUNGEONSFOREVERCPU1 = "/dfcpu"
    SlashCmdList["DUNGEONSFOREVERCPU"] = function()
        if not (ResetCPUUsage and UpdateAddOnCPUUsage and GetAddOnCPUUsage and C_Timer) then
            print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册]|r 本客户端不支持 CPU 采样")))
            return
        end
        local function NOW()
            if type(debugprofilestop) == "function" then return debugprofilestop() end
            return (GetTime() or 0) * 1000
        end
        local t0 = NOW()
        ResetCPUUsage()
        local api = ns.ProfAPI
        local renders = 0
        local restoreRender
        if type(api) == "table" and type(api.WrapRenderForProfile) == "function" and not ns.__dfcpuBusy then
            restoreRender = api.WrapRenderForProfile(function(origRender, ...)
                renders = renders + 1
                return origRender(...)
            end)
            if restoreRender then ns.__dfcpuBusy = true end
        end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册]|r CPU 采样 5 秒，请停在当前页面不要操作")))
        C_Timer.After(5, function()
            if restoreRender and ns.__dfcpuBusy then
                restoreRender()
                ns.__dfcpuBusy = nil
            end
            UpdateAddOnCPUUsage()
            local dt = (NOW() - t0) / 1000
            if dt <= 0 then dt = 5 end
            local me = GetAddOnCPUUsage("DungeonsForever") or 0
            local top, topName = 0, "-"
            if C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetAddOnInfo then
                for i = 1, C_AddOns.GetNumAddOns() do
                    local nm = C_AddOns.GetAddOnInfo(i)
                    if nm and nm ~= "DungeonsForever" then
                        local v = GetAddOnCPUUsage(nm) or 0
                        if v > top then top, topName = v, nm end
                    end
                end
            end
            print(string.format(
                (_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册]|r %.0f 秒内：本插件 %.1fms（%.2f%% 单核）｜专业页重绘 %d 次｜其他最高 %s %.1fms｜fps %.0f")),
                dt, me, me / dt / 10, renders, topName, top, GetFramerate and GetFramerate() or -1))
        end)
    end
end
if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERSPEED1 = "/dfspeed"
    SlashCmdList["DUNGEONSFOREVERSPEED"] = function(msg)
        local k = tostring(msg or ""):lower():gsub("%s+", "")
        if DG.LOADER_PRESETS[k] then
            DG.Loader.SetBudget(k)
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["载入速度"] .. " = "
                  .. (DG.LOADER_LABEL[k] or k) .. string.format(ns.TR("（%dms/帧）"), math.floor(DG.Loader.CurCap())))
            return
        end
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["载入速度"] .. "："
              .. L["省电"] .. " / " .. L["标准"] .. " / " .. L["激进"]
              .. "（" .. L["当前"] .. " = " .. (DG.LOADER_LABEL[DG.Loader.preset] or "standard") .. "）")
    end
end

DG.__pendRows = {}

DG.GATE_MIN_SHOW = 24
DG.ROW_SYNC_MAX = 20

function DG.RealizePendingRow(e)
    local rows = U.dungeonDetailPool and U.dungeonDetailPool.item
    if not (rows and e) then return end
    local r = rows[e.idx]
    if not r then
        if not e.make then return end
        local ok, made = pcall(e.make)
        if ok and made then
            rows[e.idx] = made
            r = made
        end
    end
    if r and e.paint then pcall(e.paint, r) end
    return r
end

function DG.BuildPendRows()
    local list = DG.__pendRows
    local rows = U.dungeonDetailPool and U.dungeonDetailPool.item
    if not (list and rows) then
        DG.__pendRows = {}
        DG.Gate.Finish()
        return
    end
    local t0 = DG.__nowMs()
    local left = DG.LOOT_ROW_FRAME_CAP
    local LF = ns.LootFilter
    while #list > 0 and left > 0 do
        local r = DG.RealizePendingRow(table.remove(list, 1))
        if r and LF and LF.Apply then pcall(LF.Apply, r) end
        DG.Gate.Advance(1)
        left = left - 1
        local t1 = t0 and DG.__nowMs()
        if t1 and (t1 - t0) >= DG.Loader.CurCap() then break end
    end
    if #list > 0 then
        DG.PushStep(DG.BuildPendRows)
    else
        DG.Gate.Finish()
    end
    DG.CullLootCards()
end

function DG.FlushPendingRows()
    local n = #DG.__pendRows
    if n == 0 then
        DG.Gate.Finish()
        return
    end
    if n < DG.ROW_SYNC_MAX then
        local t0 = DG.__nowMs and DG.__nowMs() or nil
        local k = 0
        local syncBudget = math.min(DG.Loader.CurCap() or 1, 1)
        local LF = ns.LootFilter
        while k < n do
            k = k + 1
            local r = DG.RealizePendingRow(DG.__pendRows[k])
            if r and LF and LF.Apply then pcall(LF.Apply, r) end
            local t1 = t0 and DG.__nowMs and DG.__nowMs() or nil
            if t1 and t0 and (t1 - t0) >= syncBudget then break end
        end
        if k >= n then
            DG.__pendRows = {}
            DG.Gate.Finish()
            return
        end
        local rest = {}
        for j = k + 1, n do rest[#rest + 1] = DG.__pendRows[j] end
        DG.__pendRows = rest
        DG.Gate.Begin(#rest)
        DG.PushStep(DG.BuildPendRows)
        DG.RunSteps()
        return
    end
    DG.Gate.Begin(n)
    DG.PushStep(DG.BuildPendRows)
    DG.RunSteps()
end

DG.LOOT_ROW_FRAME_CAP = 64

DG.DEMO_SAVE = nil

function DG.Loader.StartDemo()
    if DG.DEMO_SAVE then DG.Loader.EndDemo() end
    DG.DEMO_SAVE = {
        minSteps = DG.Gate.minSteps,
        syncMax  = DG.ROW_SYNC_MAX,
        rowCap   = DG.LOOT_ROW_FRAME_CAP,
        cardCap  = DG.CARD_POOL_CAP,
    }
    DG.Gate.minSteps      = 0
    DG.ROW_SYNC_MAX       = 0
    DG.LOOT_ROW_FRAME_CAP = 2
    DG.CARD_POOL_CAP      = 1
    local it = U.dungeonDetailPool and U.dungeonDetailPool.item
    if it then
        for i = #it, 1, -1 do it[i]:Hide() end
        U.dungeonDetailPool.item = {}
    end
    if (U.lootView or "list") == "card" and U.dungeonDetailPool then
        local cs = U.dungeonDetailPool.card
        if cs then
            for i = #cs, 1, -1 do cs[i]:Hide() end
        end
        U.cardPoolBuilt = nil
        DG.__cardPoolI = 0
    end
    if U.dungeonDetailCur then U:SetDungeonTab("loot") end
end

function DG.Loader.EndDemo()
    local s = DG.DEMO_SAVE
    DG.DEMO_SAVE = nil
    if not s then return end
    DG.Gate.minSteps      = s.minSteps
    DG.ROW_SYNC_MAX       = s.syncMax
    DG.LOOT_ROW_FRAME_CAP = s.rowCap
    DG.CARD_POOL_CAP      = s.cardCap or 24
end

if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERGATE1 = "/dfgate"
    SlashCmdList["DUNGEONSFOREVERGATE"] = function(msg)
        local a = tostring(msg or ""):lower():gsub("%s+", "")
        if a == "demo" then
            if not U.dungeonDetailCur then
                print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["先点开一个副本的掉落页，再运行这个命令。"])
                return
            end
            DG.Loader.StartDemo()
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["演示：每帧只建 2 行，进度条会走完一遍。"])
            return
        end
        if a == "off" then
            DG.Loader.EndDemo()
            print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["已还原。"])
            return
        end
        local pool = U.dungeonDetailPool
        local n = (pool and pool.item) and #pool.item or 0
        print((_G.DF_NS.VisualComp.Code("46bf72") .. "[" .. ns.TR("无限副本手册") .. "]|r ") .. L["载入速度"] .. " = "
              .. (DG.LOADER_LABEL[DG.Loader.preset] or DG.Loader.preset) .. string.format(ns.TR("（%dms/帧）"), math.floor(DG.Loader.CurCap())))
        print("  " .. L["进度条"] .. " " .. DG.Gate.done .. "/" .. DG.Gate.total
              .. " · " .. L["待建行"] .. " " .. #DG.__pendRows
              .. " · " .. L["行池"] .. " " .. n)
        print("  /dfgate demo — " .. L["演示：每帧只建 2 行，进度条会走完一遍。"])
    end
end

DG.pendingSteps = {}
DG.stepping = false
function DG.PushStep(fn)
    DG.pendingSteps[#DG.pendingSteps + 1] = fn
end
function DG.RunSteps()
    if DG.stepping then return end
    DG.stepping = true
    local function finish()
        DG.stepping = false
        DG.Gate.Finish()
    end
    local function drainAll()
        while #DG.pendingSteps > 0 do
            local fn = table.remove(DG.pendingSteps, 1)
            local ok, err = pcall(fn)
            if not ok then
                print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 分帧构建出错（已跳过该块）：|r")) .. tostring(err))
            end
        end
        finish()
    end
    if not DG.__nowMs() then
        drainAll()
        return
    end
    local f = DG.__pumpFrame
    if not f then
        f = CreateFrame("Frame", nil, UIParent)
        f:SetWidth(1)
        f:SetHeight(1)
        f:SetFrameStrata("TOOLTIP")
        f:SetFrameLevel(1)
        DG.__pumpFrame = f
    end
    f:SetScript("OnUpdate", function(self, el)
        if type(el) == "number" and el > 0 and el < 5 then
            local L0 = DG.Loader
            L0.__dt = math.min(math.max((L0.__dt or 16) * 0.7 + el * 1000 * 0.3, 1), 5000)
        end
        if #DG.pendingSteps == 0 then
            self:SetScript("OnUpdate", nil)
            finish()
            return
        end
        local t0 = DG.__nowMs()
        local cap = DG.Loader.CurCap(DG.Gate.total - DG.Gate.done)
        while #DG.pendingSteps > 0 do
            local fn = table.remove(DG.pendingSteps, 1)
            local s0 = DG.__nowMs()
            local ok, err = pcall(fn)
            local s1 = DG.__nowMs()
            if s0 and s1 then
                local sm = s1 - s0
                DG.Loader.__sliceMs = (DG.Loader.__sliceMs or sm) * 0.7 + sm * 0.3
            end
            if not ok then
                print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 分帧构建出错（已跳过该块）：|r")) .. tostring(err))
            end
            if s1 and (s1 - t0) >= cap then break end
        end
        if #DG.pendingSteps == 0 then
            self:SetScript("OnUpdate", nil)
            finish()
        end
    end)
    f:Show()
end

ns.PhasedStart = function(total, body, onFail)
    if type(collectgarbage) == "function" then
        pcall(collectgarbage, "setpause", 150)
        pcall(collectgarbage, "setstepmul", 300)
    end
    local co = type(body) == "thread" and body or coroutine.create(body)
    local __sliceN = 0
    local function gcRestore()
        if type(collectgarbage) == "function" then
            pcall(collectgarbage, "restart")
            pcall(collectgarbage, "setpause", 200)
            pcall(collectgarbage, "setstepmul", 200)
        end
    end
    local function step()
        local done = false
        local ok, err = pcall(function()
            if coroutine.status(co) == "dead" then
                done = true
                return
            end
            local t0 = DG.__nowMs()
            local cap = DG.Loader.CurCap(DG.Gate.total - DG.Gate.done)
            while true do
                local s0 = DG.__nowMs()
                __sliceN = __sliceN + 1
                local rok, rerr = coroutine.resume(co)
                if not rok then
                    local sok, sst = pcall(coroutine.status, co)
                    error(tostring(rerr) .. " @slice" .. __sliceN .. "|costat=" .. tostring(sst) .. "|body=" .. type(body), 0)
                end
                local s1 = DG.__nowMs()
                if s0 and s1 then
                    local sm = s1 - s0
                    DG.Loader.__sliceMs = (DG.Loader.__sliceMs or sm) * 0.7 + sm * 0.3
                end
                DG.Gate.Advance(1)
                if coroutine.status(co) == "dead" then
                    done = true
                    return
                end
                local t1 = t0 and DG.__nowMs()
                if t1 and (t1 - t0) >= cap then return end
            end
        end)
        if not ok then
            gcRestore()
            _G.DF_LAST_BUILD_ERR = tostring(err)
                .. " || " .. (type(debugstack) == "function" and debugstack(co, 2, 1, 12) or "")
            DG.Gate.Finish()
            if type(onFail) == "function" then pcall(onFail) end
            print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 分帧构建出错（已跳过该块）：|r")) .. tostring(err))
            return
        end
        if done then
            gcRestore()
            if ns.IdleJobs then ns.IdleJobs.StepGC(60, 512) end
            return
        end
        DG.PushStep(step)
    end
    DG.Gate.Begin(total)
    DG.PushStep(step)
    DG.RunSteps()
end

function DG.NewBossCard(dchild, arrow)
            local c = CreateFrame("Frame", nil, dchild)
            c:EnableMouse(false)
            if ns.hui and ns.hui.BuildRoundedBG then
                local base, border = ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L1, "both", true, 1)
                if skin then skin.Card(c,base,border,nil,true) end
            end
            c.hit = CreateFrame("Button", nil, c)
            c.hit:RegisterForClicks("LeftButtonUp")
            c.hit:SetHeight(DG.LOOT_CARD_MIN_H)
            c.arrD = c:CreateTexture(nil, "ARTWORK")
            c.arrD:SetSize(DG.LOOT_CARD_ARROW, DG.LOOT_CARD_ARROW)
            c.arrD:SetTexture(arrow)
            c.arrD:SetRotation(math.pi)
            c.arrU = c:CreateTexture(nil, "ARTWORK")
            c.arrU:SetSize(DG.LOOT_CARD_ARROW, DG.LOOT_CARD_ARROW)
            c.arrU:SetTexture(arrow)
            for _, at in ipairs({ c.arrD, c.arrU }) do
                at:SetVertexColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
                at:SetPoint("TOPRIGHT", c, "TOPRIGHT", -DG.LOOT_CARD_PAD,
                            -(DG.LOOT_CARD_HDR_H - DG.LOOT_CARD_ARROW) / 2)
            end
            c.name = MakeFS(c, DG.LOOT_FS_HDR, C_TEXT, "LEFT")
            c.name:SetWordWrap(false)
            c.name:SetPoint("LEFT", c, "TOPLEFT", DG.LOOT_CARD_PAD, -DG.LOOT_CARD_HDR_H / 2)
            c.cnt = MakeFS(c, DG.LOOT_FS_META, C_GREY, "RIGHT")
            c.cnt:SetPoint("RIGHT", c.arrD, "LEFT", -6, 0)
            c.hit:SetScript("OnClick", function(self)
                local key = self.__key
                if not key then return end
                DG.LootFoldToggle(key)
            end)
            c.hit:SetScript("OnEnter", function(self)
                local g = self.__g or {}
                local n = g.gi and #(g.items or {}) or 0
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:ClearLines()
                GameTooltip:AddLine(g.srcName or "", 1, 1, 1, true)
                if g.enName and g.enName ~= "" then
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, g.enName, 0.55, 0.55, 0.55, true)
                end
                _G.DF_NS.VisualComp.AddLine(GameTooltip, format(L["%d 件"], n), 1, 0.82, 0, true)
                _G.DF_NS.VisualComp.AddLine(GameTooltip, L["点击折叠 / 展开该组"], 0.55, 0.55, 0.55, true)
                GameTooltip:Show()
                local hi = self.__hi
                if type(hi) == "table" then
                    for _, t in ipairs(hi) do t:Show() end
                else
                    hi:Show()
                end
            end)
            c.hit:SetScript("OnLeave", function(self)
                GameTooltip:Hide()
                local hi = self.__hi
                if type(hi) == "table" then
                    for _, t in ipairs(hi) do t:Hide() end
                else
                    hi:Hide()
                end
            end)
            c.hit:EnableMouseWheel(true)
            c.hit:SetScript("OnMouseWheel", function(self, delta)
                DG.WheelScroll(U.dungeonDetailScroll, U.dungeonDetailChild, delta)
            end)
            if IsHui() and ns.hui and ns.hui.BuildCapsule then
                local hp = ns.hui.BuildCapsule(c.hit, 8, { 1, 1, 1, 0.08 }, 0, 2)
                for _, t in ipairs(hp) do t:Hide() end
                c.hit.__hi = hp
            else
                local htx = c.hit:CreateTexture(nil, "OVERLAY")
                htx:SetAllPoints()
                htx:SetColorTexture(1, 1, 1, 0.06)
                htx:Hide()
                c.hit.__hi = htx
            end
            c:Hide()
    return c
end

DG.CARD_POOL_CAP = 24
function DG.CardPoolReady()
    return (DG.__cardPoolI or 0) >= (DG.LOOT_CARD_MAX or 0)
end

function DG.BuildCardPool()
    local dchild = U.dungeonDetailChild
    local pool = U.dungeonDetailPool
    if not (dchild and pool and pool.card) then return end
    local n = DG.LOOT_CARD_MAX or 0
    local i = DG.__cardPoolI or 0
    if not DG.__cardPoolBegun then
        DG.__cardPoolBegun = true
        DG.Gate.Begin(n)
    end
    local t0 = DG.__nowMs()
    local left = DG.CARD_POOL_CAP
    local arrow = "Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga"
    while i < n and left > 0 do
        i = i + 1
        pool.card[i] = DG.NewBossCard(dchild, arrow)
        DG.Gate.Advance(1)
        left = left - 1
        local t1 = t0 and DG.__nowMs()
        if t1 and (t1 - t0) >= DG.Loader.CurCap() then break end
    end
    DG.__cardPoolI = i
    if i < n then
        DG.PushStep(DG.BuildCardPool)
    elseif (U.lootView or "list") == "card" and U.dungeonDetailCur then
        DG.PushStep(function() U:RenderDungeonLoot() end)
    end
end

function DG.EnsureCardPool()
    if U.cardPoolBuilt then return end
    local dchild, pool = U.dungeonDetailChild, U.dungeonDetailPool
    if not (dchild and pool) then return end
    U.cardPoolBuilt = true
    pool.card = {}
    local maxG = 0
    local per = DG.LOOT_CARD_ITEMS_MAX
    for _, srcs in pairs(ns.DungeonLoot or {}) do
        local n = 0
        for _, s in ipairs(srcs) do
            local cnt = #(s[5] or {})
            if DG.IsTrashSrc(s) and cnt > per then
                n = n + math.ceil(cnt / per)
            else
                n = n + 1
            end
        end
        if n > maxG then maxG = n end
    end
    DG.LOOT_CARD_MAX = math.max(maxG, 6)
    DG.__cardPoolI = 0
    DG.__cardPoolBegun = nil
    DG.PushStep(DG.BuildCardPool)
    DG.RunSteps()
end

DG.Q_OV_DONE = { 0.25, 0.85, 0.35, 1 }
DG.Q_OV_READY = { 0.15, 0.82, 0.78, 1 }
DG.Q_OV_ACT = { 1, 0.82, 0, 1 }
DG.Q_OV_TODO = { 0.55, 0.55, 0.55, 1 }
DG.Q_OV_REP = { 0.62, 0.50, 0.86, 1 }
function DG.QuestRepeat(id)
    local t = ns.DungeonQuestRepeat
    if not t or not id then return false end
    return t[id] == true
end
function DG.QuestBadgeState(id)
    local st = DG.QuestState(id)
    if st == "todo" and DG.QuestRepeat(id) then return "rep" end
    return st
end
function DG.QuestPreLocked(id)
    if not id then return nil end
    local row = DG.ExtQuestRow(id) or DG.QuestRowByID(id)
    local pre = row and row[9]
    if type(pre) ~= "table" then return nil end
    pre = DG.PreForSide(pre, DG.ViewSide())
    if type(pre) ~= "table" then return nil end
    for i = 1, #pre do
        local pid = pre[i]
        if type(pid) == "number" and not DG.IsOptPre(id, pid) and DG.QuestState(pid) ~= "done" then
            return pid
        end
    end
    return nil
end
function DG.QStateColor(s)
    if s == "done" then return C_GREEN end
    if s == "ready" then return DG.Q_OV_READY end
    if s == "active" then return C_GOLD end
    if s == "rep" then return DG.Q_OV_REP end
    return C_GREY
end

function DG.EnsureQuestLane()
    if U.questLaneBuilt then return end
    local detail = U.dungeonDetail
    if not detail then return end
    U.questLaneBuilt = true
    local ilc = CreateFrame("Frame", nil, detail)
    local sep = ilc:CreateTexture(nil, "ARTWORK")
    sep:SetPoint("TOPLEFT", ilc, "TOPLEFT", 0, 0)
    sep:SetPoint("TOPRIGHT", ilc, "TOPRIGHT", 0, 0)
    sep:SetHeight(1)
    sep:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.40, 0.31, 0.17, 1))
    ilc.sep = sep
    ilc:SetFrameLevel(U.dungeonDetailBase + 4)
    ilc:SetPoint("TOPLEFT", detail, "TOPLEFT", 8, -(DG.FILTER_Y + DG.Q_HEAD_H))
    ilc:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", DG.Q_LIST_W - 8, 8)
    ilc:Hide()
    U.dungeonQListCard = ilc
    local qscroll = CreateFrame("ScrollFrame", nil, detail)
    qscroll:SetFrameLevel(U.dungeonDetailBase + 1)
    qscroll:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -(DG.FILTER_Y + DG.Q_HEAD_H))
    qscroll:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", DG.Q_LIST_W, 8)
    local qchild = CreateFrame("Frame", nil, qscroll)
    qchild:SetSize(DG.Q_LIST_W, 10)
    qscroll:SetScrollChild(qchild)
    qscroll:EnableMouseWheel(true)
    qscroll:SetScript("OnMouseWheel", function(self, delta)
        DG.WheelScroll(self, U.dungeonQuestChild, delta)
    end)
    qscroll:Hide()
    qscroll:HookScript("OnShow", function() DG.CullQuestRows() end)
    U.dungeonQuestScroll = qscroll
    U.dungeonQuestChild = qchild
    U.dungeonQuestPool = { hdr = {}, row = {} }
    U.dungeonQMask = DG.DetailTopMask(DG.FILTER_Y)
    DG.RaiseDetailChrome()
    U.dungeonQuestSum = MakeFS(qchild, 14, C_GOLD, "LEFT")
    U.dungeonQuestNote = MakeFS(qchild, 14, C_GREY, "LEFT")

    local qdet = CreateFrame("ScrollFrame", nil, detail)
    qdet:SetFrameLevel(U.dungeonDetailBase + 1)
    qdet:SetPoint("TOPLEFT", detail, "TOPLEFT",
                  DG.Q_LIST_W + DG.Q_DET_GAP + DG.Q_PAD, -DG.FILTER_Y)
    qdet:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", -(DG.Q_PAD), 0)
    local qdchild = CreateFrame("Frame", nil, qdet)
    qdchild:SetSize(DG.Q_DET_W, 10)
    qdet:SetScrollChild(qdchild)
    qdet:EnableMouseWheel(true)
    qdet:SetScript("OnMouseWheel", function(self, delta)
        DG.WheelScroll(self, U.dungeonQDetChild, delta)
    end)
    qdet:Hide()
    qdet:HookScript("OnShow", function() DG.CullQuestRows() end)
    U.dungeonQDet = qdet
    U.dungeonQDetChild = qdchild

    local qdTrack = CreateFrame("Frame", nil, detail)
    qdTrack:SetFrameLevel(U.dungeonDetailBase + 11)
    local qdRail
    if ns.hui and ns.hui.BuildCapsule then
        qdRail = ns.hui.BuildCapsule(qdTrack, 3, ns.hui.layer.L2)
    else
        qdTrack:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        qdTrack:SetBackdropColor(0, 0, 0, 0.25)
        qdTrack:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    qdTrack:SetWidth(7)
    qdTrack:SetPoint("TOPRIGHT", qdet, "TOPRIGHT", 7, -2)
    qdTrack:SetPoint("BOTTOMRIGHT", qdet, "BOTTOMRIGHT", 7, 2)
    qdTrack:Hide()
    U.dungeonQDetBar = qdTrack
    local qdThumb = CreateFrame("Button", nil, qdTrack)
    qdThumb:SetWidth(5)
    qdThumb:EnableMouse(true)
    local qdTP, qdTX = nil, nil
    if ns.hui and ns.hui.BuildCapsule then
        qdTP = ns.hui.BuildCapsule(qdThumb, 2, ns.hui.layer.L4)
    else
        qdTX = qdThumb:CreateTexture(nil, "OVERLAY")
        qdTX:SetAllPoints()
        qdTX:SetColorTexture(1, 1, 1, 0.30)
    end
    qdThumb:SetScript("OnEnter", function()
        if qdTP then
            local L5 = ns.hui.layer.L5
            for _, t in ipairs(qdTP) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif qdTX then
            qdTX:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    qdThumb:SetScript("OnLeave", function()
        if qdTP then
            local L4 = ns.hui.layer.L4
            for _, t in ipairs(qdTP) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif qdTX then
            qdTX:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    qdThumb:SetPoint("TOP", qdTrack, "TOP", 0, -1)
    qdThumb:Hide()

    function DG.UpdateQDetBar()
        if not qdet:IsShown() then qdTrack:Hide() qdThumb:Hide() return end
        local viewH = qdet:GetHeight()
        local contentH = qdchild:GetHeight()
        if type(viewH) ~= "number" or type(contentH) ~= "number"
            or contentH <= viewH + 2 then
            qdTrack:Hide()
            qdThumb:Hide()
            return
        end
        qdTrack:Show()
        qdThumb:Show()
        local vpos = qdet:GetVerticalScroll()
        if type(vpos) ~= "number" then vpos = 0 end
        local trackH = qdTrack:GetHeight() - 2
        local maxScroll = contentH - viewH
        local frac = math.min(1, math.max(0, vpos / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        qdThumb:SetHeight(th)
        qdThumb:ClearAllPoints()
        qdThumb:SetPoint("TOP", qdTrack, "TOP", 0, -1 - frac * (trackH - th))
    end
    qdet:HookScript("OnVerticalScroll", function() DG.UpdateQDetBar() end)
    qdThumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = qdet:GetVerticalScroll()
        if type(sc0) ~= "number" then sc0 = 0 end
        self:SetScript("OnUpdate", function(self)
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = qdTrack:GetHeight() - 2
            local span = trackH - qdThumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = qdchild:GetHeight() - qdet:GetHeight()
            qdet:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
        end)
    end)
    qdThumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    qdThumb:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    if skin then skin.Scroll(qdTrack, qdThumb, qdRail, qdTP or qdTX) end
    U.dungeonQDetPool = {
        lab = {}, kv = {}, txt = {}, node = {}, chip = {}, npc = {}, jump = {}, badge = {},
        spawn = {}, fLab = {}, fTxt = {}, fLink = {}, fNum = {},
    }
    U.dungeonQDetName = MakeFS(qdchild, 16, C_GOLD, "LEFT")
    U.dungeonQDetName:SetWordWrap(false)
    U.dungeonQDetName:SetWidth(DG.Q_DET_W - 8)
    U.dungeonQDetSt = MakeFS(qdchild, 14, C_GREY, "LEFT")
    do
        local sb = NewButton(qdchild, L["跳转搜索"], 88, 24, 14)
        local tw = sb:GetFontString() and sb:GetFontString():GetStringWidth() or 0
        if type(tw) ~= "number" or tw <= 0 then tw = 56 end
        sb:SetWidth(tw + 18)
        sb:EnableMouseWheel(true)
        sb:SetScript("OnMouseWheel", function(_, delta)
            DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
        end)
        sb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(L["在搜索模块中查看这个任务"], 1, 1, 1, true)
            GameTooltip:Show()
        end)
        sb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        sb:SetScript("OnClick", function(self)
            local qid = self.__qid
            if not qid then return end
            if ns.ModuleOn and not ns.ModuleOn("QuestSearch") then
                if ns.NotifySearchDown then ns.NotifySearchDown() end
                return
            end
            if ns.PlaySound then ns.PlaySound(1) end
            ns.OpenPage("QuestSearch")
            local QS = ns.QuestSearchModule
            if QS and QS.OpenAt then
                local qn = DG.QuestName and DG.QuestName(qid)
                if type(qn) ~= "string" or qn == "" then qn = tostring(qid) end
                QS.OpenAt(qid, "quest", qn)
            end
        end)
        sb:Hide()
        U.dungeonQDetSearch = sb
    end

    local function questPlate()
        local p = CreateFrame("Frame", nil, detail, "BackdropTemplate")
        p:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        if not HuiCardFX(p) then
            p:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
            p:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
        end
        if skin then skin.Chamfer(p, 6) end
        p:Hide()
        return p
    end
    local plateL = questPlate()
    plateL:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -DG.FILTER_Y)
    plateL:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", DG.Q_LIST_W, 0)
    plateL:SetFrameLevel(qscroll:GetFrameLevel() - 1)
    local plateR = questPlate()
    plateR:SetPoint("TOPLEFT", detail, "TOPLEFT",
                    DG.Q_LIST_W + DG.Q_DET_GAP, -DG.FILTER_Y)
    plateR:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    plateR:SetFrameLevel(qdet:GetFrameLevel() - 1)
    U.dungeonQPlateL = plateL
    U.dungeonQPlateR = plateR

    local ovTop = DG.FILTER_Y + DG.Q_HEAD_H
    local card = CreateFrame("Frame", nil, detail, "BackdropTemplate")
    card:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    if not HuiCardFX(card, nil, 1) then
        card:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
        card:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
    end
    if skin then skin.Chamfer(card, 6) end
    card:SetPoint("TOPLEFT", detail, "TOPLEFT", 8, -ovTop)
    card:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", DG.Q_LIST_W - 8, 8)
    card:SetFrameLevel(U.dungeonDetailBase + 1)
    card:EnableMouse(true)
    card:EnableMouseWheel(true)
    card:SetScript("OnMouseWheel", function(_, delta)
        if U.dungeonQOVWheel then U.dungeonQOVWheel(delta) end
    end)
    card:SetScript("OnMouseDown", function(_, b)
        if b == "LeftButton" and U.dungeonQOVDragStart then U.dungeonQOVDragStart(card) end
    end)
    card:SetScript("OnMouseUp", function()
        if U.dungeonQOVDragStop then U.dungeonQOVDragStop() end
    end)
    card:Hide()
    U.dungeonQOVCard = card

    local sf = CreateFrame("ScrollFrame", nil, detail)
    sf:SetFrameLevel(U.dungeonDetailBase + 2)
    sf:SetPoint("TOPLEFT", detail, "TOPLEFT", 12, -(ovTop + 4))
    sf:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", DG.Q_LIST_W - 22, 12)
    sf:EnableMouse(false)
    sf:EnableMouseWheel(false)
    sf:Hide()
    U.dungeonQOverviewF = sf

    local zoomf = CreateFrame("Frame", nil, sf)
    zoomf:SetSize(DG.Q_LIST_W - 24, 10)
    sf:SetScrollChild(zoomf)
    local ovc = CreateFrame("Button", nil, zoomf)
    ovc:SetPoint("TOPLEFT", zoomf, "TOPLEFT", 0, 0)
    ovc:SetSize(DG.Q_LIST_W - 24, 10)
    U.dungeonQOVCanvas = ovc
    U.dungeonQOVPool = { node = {}, line = {}, lab = {}, arc = {}, fil = {} }
    U.dungeonQOVOff = 0
    U.dungeonQOVZoom = 1.25

    local function sync_ov_zoom()
        local z = U.dungeonQOVZoom or 1
        zoomf:SetSize(ovc:GetWidth() * z, ovc:GetHeight() * z)
        ovc:SetScale(z)
    end
    U.dungeonQOVSync = sync_ov_zoom
    local function clampScroll()
        sync_ov_zoom()
        local vw, vh = sf:GetWidth(), sf:GetHeight()
        local mx = math.max(0, zoomf:GetWidth() - vw)
        local my = math.max(0, zoomf:GetHeight() - vh)
        sf:SetHorizontalScroll(math.max(0, math.min(mx, sf:GetHorizontalScroll())))
        sf:SetVerticalScroll(math.max(0, math.min(my, sf:GetVerticalScroll())))
        if U.dungeonQOVBar then U.dungeonQOVBar() end
    end
    U.dungeonQOVClamp = clampScroll
    local function applyZoom(z, cx, cy)
        z = math.max(0.5, math.min(2, z))
        local old = U.dungeonQOVZoom or 1
        if z == old then return end
        local vs, hs = sf:GetVerticalScroll(), sf:GetHorizontalScroll()
        local vw, vh = sf:GetWidth(), sf:GetHeight()
        if not cx then cx, cy = vw / 2, vh / 2 end
        local wx, wy = (hs + cx) / old, (vs + cy) / old
        U.dungeonQOVZoom = z
        sync_ov_zoom()
        sf:UpdateScrollChildRect()
        sf:SetHorizontalScroll(wx * z - cx)
        sf:SetVerticalScroll(wy * z - cy)
        clampScroll()
    end
    U.dungeonQOVZoomBy = function(delta)
        applyZoom((U.dungeonQOVZoom or 1) * (delta > 0 and 1.15 or 1 / 1.15))
    end

    local proxy = CreateFrame("Frame", nil, detail)
    proxy:SetSize(1, 1)
    proxy:EnableMouse(false)
    proxy:SetMovable(true)
    proxy:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 0, 0)
    proxy:SetFrameLevel(U.dungeonDetailBase)
    U.dungeonQOVProxy = proxy

    local function ovWheel(delta)
        local step = delta * 40
        if IsShiftKeyDown() then
            sf:SetHorizontalScroll(sf:GetHorizontalScroll() - step)
        else
            sf:SetVerticalScroll(sf:GetVerticalScroll() - step)
        end
        clampScroll()
    end
    U.dungeonQOVWheel = ovWheel
    local function ovDragStop()
        U.__ovDrag = nil
        U.__ovDragDist = nil
        ovc:SetScript("OnUpdate", nil)
        if card and card.SetScript then card:SetScript("OnUpdate", nil) end
        pcall(proxy.StopMovingOrSizing, proxy)
    end
    U.dungeonQOVDragStop = ovDragStop
    local function ovDragStart(host)
        proxy:ClearAllPoints()
        proxy:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 0, 0)
        pcall(proxy.StartMoving, proxy)
        local px, py = GetCursorPosition()
        U.__ovDrag = {
            l = proxy:GetLeft(), b = proxy:GetBottom(), px = px, py = py,
            hs = sf:GetHorizontalScroll(), vs = sf:GetVerticalScroll(), d = 0,
        }
        local function tick(s)
            local st = U.__ovDrag
            if not st or not sf:IsShown() then
                ovDragStop()
                return
            end
            local okDown, down = pcall(IsMouseButtonDown, "LeftButton")
            if okDown and down == false then
                ovDragStop()
                return
            end
            local dx, dy
            local cx, cy = GetCursorPosition()
            if cx ~= st.px or cy ~= st.py then
                local sc = sf:GetEffectiveScale() or 1
                dx, dy = (cx - st.px) / sc, (cy - st.py) / sc
                st.px, st.py = cx, cy
                st.l, st.b = proxy:GetLeft(), proxy:GetBottom()
            else
                local l, bt = proxy:GetLeft(), proxy:GetBottom()
                if not l or not st.l then return end
                dx, dy = l - st.l, bt - st.b
                st.l, st.b = l, bt
            end
            if dx == 0 and dy == 0 then return end
            st.d = st.d + math.abs(dx) + math.abs(dy)
            U.__ovDragDist = st.d
            local mx = math.max(0, zoomf:GetWidth() - sf:GetWidth())
            local my = math.max(0, zoomf:GetHeight() - sf:GetHeight())
            st.hs = math.max(0, math.min(mx, st.hs - dx))
            st.vs = math.max(0, math.min(my, st.vs + dy))
            sf:SetHorizontalScroll(st.hs)
            sf:SetVerticalScroll(st.vs)
            if U.dungeonQOVBar then U.dungeonQOVBar() end
        end
        if host then host:SetScript("OnUpdate", tick) else ovc:SetScript("OnUpdate", tick) end
    end
    U.dungeonQOVDragStart = ovDragStart
    ovc:EnableMouse(true)
    ovc:EnableMouseWheel(true)
    ovc:SetScript("OnMouseWheel", function(_, delta)
        ovWheel(delta)
    end)
    ovc:SetScript("OnMouseDown", function(_, b)
        if b == "LeftButton" then ovDragStart(ovc) end
    end)
    ovc:SetScript("OnMouseUp", function()
        ovDragStop()
    end)

    local zpill = CreateFrame("Frame", nil, card, "BackdropTemplate")
    zpill:SetSize(96, 24)
    zpill:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -6, 6)
    zpill:SetFrameLevel(sf:GetFrameLevel() + 10)
    zpill:EnableMouse(true)
    zpill:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
    if IsHui() and ns.hui and ns.hui.layer and ns.hui.layer.L2 then
        local c2 = ns.hui.layer.L2
        zpill:SetBackdropColor(_G.DF_NS.VisualComp.RGB(c2[1], c2[2], c2[3], 1))
    else
        zpill:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1a / 255, 0x22 / 255, 1))
    end
    if IsHui() and ns.hui and ns.hui.BuildRoundBorder then
        local zbf = CreateFrame("Frame", nil, zpill)
        zbf:SetAllPoints()
        ns.hui.BuildRoundBorder(zbf, 12, { 0x55 / 255, 0x58 / 255, 0x5e / 255 })
    end
    U.dungeonQOVPill = zpill
    local zlab = MakeFS(zpill, 14, { 0.91, 0.93, 0.94 }, "CENTER")
    zlab:SetPoint("CENTER", zpill, "CENTER", 0, 0)
    zlab:SetText("125%")
    local function refreshZoomLabel()
        zlab:SetText(math.floor((U.dungeonQOVZoom or 1) * 100 + 0.5) .. "%")
    end
    local function zoomStep(dir)
        U.dungeonQOVZoomBy(dir)
        refreshZoomLabel()
    end
    local Z_GLYPH = { 0.67, 0.70, 0.73 }
    for i = 1, 2 do
        local bt = CreateFrame("Button", nil, zpill)
        bt:SetSize(24, 24)
        if i == 1 then
            bt:SetPoint("LEFT", zpill, "LEFT", 2, 0)
        else
            bt:SetPoint("RIGHT", zpill, "RIGHT", -2, 0)
        end
        bt:SetFrameLevel(zpill:GetFrameLevel() + 3)
        bt:EnableMouse(true)
        if IsHui() and ns.hui and ns.hui.BuildCapsule then
            bt.__hov = ns.hui.BuildCapsule(bt, 8, ns.hui.layer.L4, 1, 2)
            for _, hv in ipairs(bt.__hov) do hv:Hide() end
        end
        local t = MakeFS(bt, 28, { Z_GLYPH[1], Z_GLYPH[2], Z_GLYPH[3] })
        t:ClearAllPoints()
        t:SetPoint("CENTER", 0, 1)
        t:SetText(i == 1 and "-" or "+")
        bt:SetScript("OnEnter", function(self)
            if self.__hov then
                for _, hv in ipairs(self.__hov) do hv:Show() end
            end
            if ns.hui and ns.hui.ACCENT then
                t:SetTextColor(_G.DF_NS.VisualComp.RGB(ns.hui.ACCENT[1], ns.hui.ACCENT[2], ns.hui.ACCENT[3]))
            else
                t:SetTextColor(1, 1, 1)
            end
        end)
        bt:SetScript("OnLeave", function(self)
            if self.__hov then
                for _, hv in ipairs(self.__hov) do hv:Hide() end
            end
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Z_GLYPH[1], Z_GLYPH[2], Z_GLYPH[3]))
        end)
        bt:SetScript("OnClick", function()
            zoomStep(i == 1 and -1 or 1)
        end)
    end
    refreshZoomLabel()
    U.dungeonQOVLabel = refreshZoomLabel

    local legend = {
        { "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", DG.Q_OV_DONE, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark", { 0.043, 0.239, 0.102 }, DG.Q_OV_DONE, L["任务完成"] },
        { "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", DG.Q_OV_READY, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn", { 0.020, 0.180, 0.172 }, DG.Q_OV_READY, L["完成未上交"] },
        { "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", DG.Q_OV_ACT, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk", { 0.227, 0.165, 0 }, DG.Q_OV_ACT, L["已接取"] },
        { "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", DG.Q_OV_TODO, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl", { 0.102, 0.102, 0.102 }, DG.Q_OV_TODO, L["未接取"] },
        { "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", DG.Q_OV_REP, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk", { 0.18, 0.14, 0.26 }, DG.Q_OV_REP, L["可重复"] },
    }
    local legf = CreateFrame("Frame", nil, card)
    legf:SetFrameLevel(sf:GetFrameLevel() + 10)
    legf:SetHeight(22)
    local legParts, legW = {}, 0
    for _, it in ipairs(legend) do
        local fs = MakeFS(legf, 11, it[5], "LEFT")
        fs:SetText(it[6])
        legParts[#legParts + 1] = { it, fs, FSW(fs) }
        legW = legW + DG.Q_BADGE_H + 4 + FSW(fs)
    end
    legW = legW + 8 * (#legend - 1)
    legf:SetWidth(legW)
    legf:SetPoint("RIGHT", zpill, "LEFT", -10, 0)
    local legX = 0
    for _, part in ipairs(legParts) do
        local it, fs, tw = part[1], part[2], part[3]
        local d = legf:CreateTexture(nil, "ARTWORK")
        d:SetTexture(it[1])
        d:SetSize(DG.Q_BADGE_H, DG.Q_BADGE_H)
        d:SetPoint("LEFT", legf, "LEFT", legX, 0)
        d:SetVertexColor(_G.DF_NS.VisualComp.RGB(it[2][1], it[2][2], it[2][3], 1))
        local s = legf:CreateTexture(nil, "OVERLAY")
        s:SetTexture(it[3])
        s:SetAllPoints(d)
        s:SetVertexColor(_G.DF_NS.VisualComp.RGB(it[4][1], it[4][2], it[4][3], 1))
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", d, "RIGHT", 4, 0)
        legX = legX + DG.Q_BADGE_H + 4 + tw + 8
    end

    local vbar = CreateFrame("Frame", nil, card, "BackdropTemplate")
    local vRail
    if ns.hui and ns.hui.BuildCapsule then
        vRail = ns.hui.BuildCapsule(vbar, 3, ns.hui.layer.L2)
    else
        vbar:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        vbar:SetBackdropColor(0, 0, 0, 0.25)
        vbar:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    vbar:SetWidth(9)
    vbar:SetFrameLevel(sf:GetFrameLevel() + 12)
    vbar:Hide()
    local vthumb = CreateFrame("Button", nil, vbar)
    vthumb:SetWidth(6)
    vthumb:EnableMouse(true)
    local vtTex = nil
    if ns.hui and ns.hui.BuildCapsule then
        vtTex = ns.hui.BuildCapsule(vthumb, 2, ns.hui.layer.L4)
    else
        vtTex = vthumb:CreateTexture(nil, "OVERLAY")
        vtTex:SetAllPoints()
        vtTex:SetColorTexture(1, 1, 1, 0.30)
    end
    vthumb:SetScript("OnEnter", function()
        if type(vtTex) == "table" then
            local L5 = ns.hui.layer.L5
            for _, t in ipairs(vtTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif vtTex then
            vtTex:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    vthumb:SetScript("OnLeave", function()
        if type(vtTex) == "table" then
            local L4 = ns.hui.layer.L4
            for _, t in ipairs(vtTex) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif vtTex then
            vtTex:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    vthumb:SetPoint("TOP", vbar, "TOP", 0, -1)
    local function ovBarUpdate()
        local viewH = sf:GetHeight()
        local contentH = zoomf:GetHeight()
        if not sf:IsShown() or viewH <= 0 or contentH <= viewH + 2 then
            vbar:Hide()
            return
        end
        vbar:ClearAllPoints()
        vbar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", 11, -2)
        vbar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", 11, 30)
        vbar:Show()
        local trackH = vbar:GetHeight() - 2
        local maxScroll = contentH - viewH
        local vpos = sf:GetVerticalScroll() or 0
        if type(vpos) ~= "number" then vpos = 0 end
        local frac = math.max(0, math.min(1, vpos / maxScroll))
        local th = math.max(24, trackH * viewH / contentH)
        vthumb:SetHeight(th)
        vthumb:ClearAllPoints()
        vthumb:SetPoint("TOP", vbar, "TOP", 0, -1 - frac * (trackH - th))
    end
    U.dungeonQOVBar = ovBarUpdate
    vthumb:SetScript("OnMouseDown", function(self, b)
        if b ~= "LeftButton" then return end
        local scale = sf:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = sf:GetVerticalScroll()
        self:SetScript("OnUpdate", function(s)
            local okDown, down = pcall(IsMouseButtonDown, "LeftButton")
            if okDown and down == false then
                s:SetScript("OnUpdate", nil)
                return
            end
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = vbar:GetHeight() - 2
            local span = trackH - vthumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = math.max(0, zoomf:GetHeight() - sf:GetHeight())
            sf:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
            ovBarUpdate()
        end)
    end)
    vthumb:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    vthumb:SetScript("OnHide", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    if skin then skin.Scroll(vbar, vthumb, vRail, vtTex) end
    sf:SetScript("OnShow", function()
        if U.dungeonQOVBar then U.dungeonQOVBar() end
    end)
    sf:SetScript("OnSizeChanged", function()
        if U.dungeonQOVBar then U.dungeonQOVBar() end
    end)
end

DG.Q_OV_W = 170
DG.Q_OV_H = 42
DG.Q_OV_GAP = 20
DG.Q_OV_FOOT = 34
DG.Q_OV_RAD = 6
DG.Q_OV_COL = { 8, 8 + 170 + 24 }
function DG.PaintQuestOverview(d)
    local ov, canvas, pool = U.dungeonQOverviewF, U.dungeonQOVCanvas, U.dungeonQOVPool
    if not (ov and canvas and pool and d) then return end
    local gcOn = type(collectgarbage) == "function"
    if gcOn then pcall(collectgarbage, "stop") end
    local qovOk, qovErr = pcall(function()
    local list = DG.QuestList(d)
    DG.PrefetchQuestData(list)
    local side = U.dungeonQSide
    do
        local fl = {}
        for i = 1, #list do
            local q = list[i]
            if not DG.IsOptQuest(q[1])
                and (not (side == "A" or side == "H") or q[2] == side or not q[2]) then
                fl[#fl + 1] = q
            end
        end
        list = fl
    end
    local takeOnly = (ns.MapModule and ns.MapModule.QuestTakeableOnly and ns.MapModule.QuestTakeableOnly()) and true or false
    if takeOnly then
        local fl = {}
        for i = 1, #list do
            local q = list[i]
            if DG.QuestTakeable(q[1]) then fl[#fl + 1] = q end
        end
        list = fl
    end
    local inside = {}
    for i = 1, #list do inside[list[i][1]] = list[i] end
    local parent, extOf, extSeen, extAll = {}, {}, {}, {}
    local parentsAll = {}
    for i = 1, #list do
        local q = list[i]
        local pres = DG.PreForSide(q[9], side)
        if type(pres) == "table" then
            local ps = {}
            parentsAll[q[1]] = ps
            for _, pid in ipairs(pres) do
                if type(pid) == "number" then
                    local dup = false
                    for k = 1, #ps do if ps[k] == pid then dup = true break end end
                    if not dup then ps[#ps + 1] = pid end
                end
                if inside[pid] then
                    if not parent[q[1]] then parent[q[1]] = pid end
                else
                    if not extSeen[pid] then
                        extSeen[pid] = true
                        extOf[q[1]] = pid
                    end
                    extAll[q[1]] = pid
                end
            end
        end
    end
    local depth, listIdx = {}, {}
    for i = 1, #list do listIdx[list[i][1]] = i end
    local function rootOf(qid)
        local cur, n = qid, 0
        while parent[cur] do
            cur = parent[cur]
            n = n + 1
        end
        depth[qid] = n
        return cur
    end
    local chains, colOrder = {}, {}
    for i = 1, #list do
        local q = list[i]
        local r = rootOf(q[1])
        if not chains[r] then
            chains[r] = {}
            colOrder[#colOrder + 1] = r
        end
        local ch = chains[r]
        ch[#ch + 1] = q
    end
    for _, r in ipairs(colOrder) do
        local ch = chains[r]
        table.sort(ch, function(a, b)
            local da, db = depth[a[1]] or 0, depth[b[1]] or 0
            if da ~= db then return da < db end
            return (listIdx[a[1]] or 0) < (listIdx[b[1]] or 0)
        end)
    end
    local subOf, extMain, subMainOf = {}, {}, {}
    for _, r in ipairs(colOrder) do
        local e = extAll[chains[r][1][1]]
        if e and extMain[e] then
            subMainOf[r] = extMain[e]
            subOf[extMain[e]] = subOf[extMain[e]] or {}
            subOf[extMain[e]][#subOf[extMain[e]] + 1] = r
        elseif e then
            extMain[e] = r
        end
    end
    do
        local flatOrder = {}
        for _, r in ipairs(colOrder) do
            if not subMainOf[r] then
                flatOrder[#flatOrder + 1] = r
                if subOf[r] then
                    for _, sr in ipairs(subOf[r]) do flatOrder[#flatOrder + 1] = sr end
                end
            end
        end
        colOrder = flatOrder
    end
    do
        local colUsed, colOut, skipSub
        local function pushCol(r)
            if not r then return end
            local m = subMainOf[r] or r
            if colUsed[m] then return end
            colUsed[m] = true
            colOut[#colOut + 1] = m
            for _, sr in ipairs(colOrder) do
                if not colUsed[sr] and subMainOf[sr] == m and not (skipSub and skipSub[sr]) then
                    colUsed[sr] = true
                    colOut[#colOut + 1] = sr
                end
            end
        end
        local function reorder(ids, toTail)
            if type(ids) ~= "table" or #ids == 0 then return end
            local head = {}
            for i = 1, #ids do
                local pid = ids[i]
                for _, r in ipairs(colOrder) do
                    local ch = chains[r]
                    local has = false
                    for k = 1, #ch do
                        if ch[k][1] == pid then has = true break end
                    end
                    if has then head[#head + 1] = r break end
                end
            end
            if #head == 0 then return end
            colUsed, colOut, skipSub = {}, {}, nil
            if toTail then
                local tail = {}
                for i = 1, #head do tail[head[i]] = true end
                skipSub = tail
                for _, r in ipairs(colOrder) do
                    if not tail[subMainOf[r] or r] then pushCol(r) end
                end
                skipSub = nil
                for i = 1, #head do pushCol(head[i]) end
            else
                for i = 1, #head do pushCol(head[i]) end
                for _, r in ipairs(colOrder) do pushCol(r) end
            end
            colOrder = colOut
        end
        reorder(ns.DungeonQuestColFirst and ns.DungeonQuestColFirst[d.id], false)
        reorder(ns.DungeonQuestColLast and ns.DungeonQuestColLast[d.id], true)
    end
    local extRowOf, extNodeOf, subFirstOf = {}, {}, {}
    local extPos, subSrcNode, subRowOf = {}, {}, {}
    local chainLab = {}
    local labRoots = {}
    for _, r in ipairs(colOrder) do
        labRoots[#labRoots + 1] = r
        if subOf[r] then
            for _, sr in ipairs(subOf[r]) do labRoots[#labRoots + 1] = sr end
        end
    end
    for _, r in ipairs(labRoots) do
        local anchor
        for k = 1, #chains[r] do
            if DG.QLCall("GetQuestType", chains[r][k][1]) == 81 then anchor = k break end
        end
        if anchor then
            for k = 1, #chains[r] do
                if k ~= anchor and DG.QLCall("GetQuestType", chains[r][k][1]) ~= 81 then
                    if k < anchor then
                        chainLab[chains[r][k][1]] = DG.IsOptPre(chains[r][anchor][1], chains[r][k][1]) and L["可选前置"] or L["前置"]
                    else
                        chainLab[chains[r][k][1]] = L["后续"]
                    end
                end
            end
        end
    end
    local packs = {}
    for _, r in ipairs(colOrder) do
        packs[#packs + 1] = { r }
    end
    local nCols = #packs
    local COL_GAP = 12
    local availW = ov:GetWidth() or (DG.Q_LIST_W - 24)
    local nw = DG.Q_OV_W
    if nCols > 0 then
        nw = math.floor((availW - 16 - 4 * COL_GAP) / 5)
        if nw < 72 then nw = 72 end
    end
    local qovHasBranch = false
    do
        local qovPreT = ns.DungeonQuestPreExtra
        if type(qovPreT) == "table" then
            local function qovChainBr(pid, seen)
                if seen[pid] then return false end
                seen[pid] = true
                local pe = qovPreT[pid]
                if type(pe) == "table" then
                    local ii = 2
                    while type(pe[ii]) == "number" do
                        if not inside[pe[ii]] then return true end
                        ii = ii + 1
                    end
                    local p1 = pe[1]
                    if type(p1) == "number" and not inside[p1] then
                        return qovChainBr(p1, seen)
                    end
                end
                return false
            end
            for i = 1, #list do
                local pres = DG.PreForSide(list[i][9], side)
                if type(pres) == "table" then
                    for _, pid in ipairs(pres) do
                        if type(pid) == "number" and not inside[pid] then
                            if qovChainBr(pid, {}) then qovHasBranch = true break end
                        end
                    end
                end
                if qovHasBranch then break end
            end
        end
    end
    local qovBrShift = qovHasBranch and (nw + COL_GAP) or 0
    local qovBranchX = 8
    local colX = {}
    for c = 1, nCols do colX[c] = 8 + qovBrShift + (c - 1) * (nw + COL_GAP) end

    local nodes = {}
    local nNode = 0
    local QOV_L2 = ns.hui and ns.hui.layer and ns.hui.layer.L2
    local QOV_ACC = ns.hui and ns.hui.ACCENT
    local function pQovNodeState(n, st)
        if skin then
            skin.Select(n,st=="sel")
            skin.CardHover(n,st=="hover")
        end
        local bp = n.__huiCard
        if type(bp) ~= "table" or type(bp.fill) ~= "table" then return end
        if not (ns.hui and ns.hui.GlassPaint and QOV_L2 and QOV_ACC) then return end
        local function tintAlpha()
            if n.tint and n.__tintC then
                local a = (st == "norm") and 0.2 or 0.05
                n.tint:SetVertexColor(_G.DF_NS.VisualComp.RGB(n.__tintC[1], n.__tintC[2], n.__tintC[3], a))
            end
        end
        if n.__qovSt == st then tintAlpha() return end
        n.__qovSt = st
        local col = QOV_L2
        if st == "hover" then
            col = (ns.hui.layer and ns.hui.layer.L4) or QOV_L2
        elseif st == "sel" then
            col = {
                QOV_L2[1] + (QOV_ACC[1] - QOV_L2[1]) * 0.28,
                QOV_L2[2] + (QOV_ACC[2] - QOV_L2[2]) * 0.28,
                QOV_L2[3] + (QOV_ACC[3] - QOV_L2[3]) * 0.28,
                1,
            }
        end
        for i = 1, #bp.fill do
            local t = bp.fill[i]
            if t and t.__huiGlass then
                t.__huiGlass.c = col
                ns.hui.GlassPaint(t)
            end
        end
        tintAlpha()
    end
    local function takeNode()
        nNode = nNode + 1
        local n = pool.node[nNode]
        if not n then
            n = CreateFrame("Button", nil, canvas, "BackdropTemplate")
            n:SetSize(DG.Q_OV_W, DG.Q_OV_H)
            n:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            HuiCardFX(n, 12, 2)
            n:EnableMouseWheel(true)
            n:SetScript("OnMouseWheel", function(_, delta)
                if U.dungeonQOVWheel then U.dungeonQOVWheel(delta) end
            end)
            n.name = MakeFS(n, 14, C_TEXT, "LEFT")
            n.name:SetPoint("TOPLEFT", n, "TOPLEFT", 4, -5)
            n.name:SetWidth(DG.Q_OV_W - 12)
            n.name:SetWordWrap(false)
            n.sub = MakeFS(n, 12, C_GREY, "LEFT")
            n.sub:SetPoint("TOPLEFT", n, "TOPLEFT", 4, -25)
            n.sub:SetWidth(DG.Q_OV_W - 12)
            n.sub:SetWordWrap(false)
            n.stbar = n:CreateTexture(nil, "ARTWORK")
            n.stbar:SetSize(4, 24)
            n.stbar:SetPoint("LEFT", n, "LEFT", 3, 0)
            n.posB = DG.MakeBadge(n, DG.Q_BADGE_PRE_BG)
            n.clsB = DG.MakeBadge(n, DG.Q_BADGE_CLS_BG)
            n.profB = DG.MakeBadge(n, DG.Q_BADGE_PROF_BG)
            n.tint = n:CreateTexture(nil, "ARTWORK")
            n.tint:SetAllPoints()
            n.tint:Hide()
            n.okD = n:CreateTexture(nil, "ARTWORK")
            n.okD:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
            n.okD:SetSize(DG.Q_BADGE_H, DG.Q_BADGE_H)
            n.okD:SetPoint("BOTTOMRIGHT", n, "BOTTOMRIGHT", -6, DG.Q_OV_H - 24 - DG.Q_BADGE_H)
            n.okD:Hide()
            n.okT = n:CreateTexture(nil, "OVERLAY")
            n.okT:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
            n.okT:SetAllPoints(n.okD)
            n.okT:Hide()
            n:SetScript("OnEnter", function(self)
                pQovNodeState(self, self.__selNow and "sel" or "hover")
                if self.__q then
                    DG.ShowQuestTip(self, self.__q)
                elseif self.__ext then
                    local exrow = DG.ExtQuestRow(self.__ext)
                    if exrow then DG.ShowQuestTip(self, exrow) end
                end
            end)
            n:SetScript("OnLeave", function(self)
                pQovNodeState(self, self.__selNow and "sel" or "norm")
                GameTooltip:Hide()
            end)
            n:SetScript("OnClick", function(self)
                if U.__ovDragDist then return end
                if self.__q then
                    DG.OpenQuest(self.__q[1])
                elseif self.__ext then
                    DG.OpenQuest(self.__ext)
                end
            end)
            pool.node[nNode] = n
        end
        n:Show()
        return n
    end
    for _, l in ipairs(pool.line) do l:Hide() end
    for _, t in ipairs(pool.arc) do t:Hide() end
    for _, t in ipairs(pool.fil) do t:Hide() end
    local nArc = 0
    local nFil = 0
    local nLine = 0
    local function takeLine()
        nLine = nLine + 1
        local l = pool.line[nLine]
        if not l then
            l = canvas:CreateLine(nil, "ARTWORK", nil, 1)
            l:SetThickness(2.5)
            pool.line[nLine] = l
        end
        l:Show()
        return l
    end

    local function ovState(id)
        local st = DG.QuestBadgeState(id)
        if st == "done" then return DG.Q_OV_DONE end
        if st == "ready" then return DG.Q_OV_READY end
        if st == "active" then return DG.Q_OV_ACT end
        if st == "rep" then return DG.Q_OV_REP end
        return DG.Q_OV_TODO
    end
    local MARK_ICON = {
        [DG.Q_OV_DONE] = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
        [DG.Q_OV_READY] = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
        [DG.Q_OV_ACT] = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
        [DG.Q_OV_TODO] = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
        [DG.Q_OV_REP] = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    }
    local function nodeBorder(n, c)
        local hc = n.__huiCard
        local bd = hc and hc.border
        if bd and #bd > 0 then
            for i = 1, #bd do
                local t = bd[i]
                if c then
                    t:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                    t:SetAlpha(c[4] or 1)
                else
                    t:SetVertexColor(1, 1, 1)
                    t:SetAlpha(0.1)
                end
            end
            return
        end
        if n.SetBackdropBorderColor then
            if c then
                n:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], c[4]))
            else
                n:SetBackdropBorderColor(1, 1, 1, 0.1)
            end
        end
    end
    local MARK_INK = {
        [DG.Q_OV_DONE] = { 0.043, 0.239, 0.102 },
        [DG.Q_OV_READY] = { 0.020, 0.180, 0.172 },
        [DG.Q_OV_ACT] = { 0.227, 0.165, 0 },
        [DG.Q_OV_TODO] = { 0.102, 0.102, 0.102 },
        [DG.Q_OV_REP] = { 0.18, 0.14, 0.26 },
    }
    local function setMark(n, c)
        if n.okD then
            n.okD:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
            n.okD:Show()
        end
        if n.okT then
            n.okT:SetTexture(MARK_ICON[c] or MARK_ICON[DG.Q_OV_TODO])
            local k = MARK_INK[c]
            if k then
                n.okT:SetVertexColor(_G.DF_NS.VisualComp.RGB(k[1], k[2], k[3], 1))
            else
                n.okT:SetVertexColor(1, 1, 1, 1)
            end
            n.okT:Show()
        end
    end
    local function applyState(n, c)
        if n.stbar then n.stbar:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], c[4])) end
        nodeBorder(n, (c == DG.Q_OV_TODO) and nil or c)
        setMark(n, c)
    end
    local function place(q, c, y, xo)
        local n = takeNode()
        n:SetSize(nw, DG.Q_OV_H)
        n.name:SetWidth(nw - 8)
        n.sub:SetWidth(nw - 8)
        n.__q = q
        n.__ext = nil
        local nm = DG.QuestName(q[1])
        DG.ClipTo(n.name, nm, nw - 8)
        n.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1], C_TEXT[2], C_TEXT[3], 1))
        n.stbar:Show()
        n.stbar:SetSize(4, 24)
        local chainText = chainLab[q[1]]
        local chainOpt = chainText == L["可选前置"]
        n.posB.__wantCol = chainText and (chainOpt and DG.Q_BADGE_OPT_BG or DG.Q_BADGE_PRE_BG) or DG.Q_BADGE_IN_BG
        DG.BadgeTint(n.posB, n.posB.__wantCol)
        n.posB.lab:SetText(chainText or ((DG.QLCall("GetQuestType", q[1]) == 81) and L["地下城"] or L["副本内"]))
        local bw = FSW(n.posB.lab, 20) + DG.Q_BADGE_PAD * 2
        n.posB:SetWidth(bw)
        n.posB:ClearAllPoints()
        n.posB:SetPoint("TOPLEFT", n, "TOPLEFT", 6, -24)
        n.posB:Show()
        DG.QuestOverviewClsBadge(n, q[15])
        DG.QuestOverviewProfBadge(n, DG.QuestProf(q[1]))
        n.sub:SetText("")
        applyState(n, ovState(q[1]))
        n.tint:Hide()
        n.__tintC = nil
        n.__selNow = (q[1] == U.dungeonQuestSel)
        pQovNodeState(n, n.__selNow and "sel" or "norm")
        local qx = xo or colX[c]
        n:ClearAllPoints()
        n:SetPoint("TOPLEFT", canvas, "TOPLEFT", qx, -y)
        n.__ox = qx
        n.__oy = y
        return n
    end
    local function placeExt(pid, c, y, xo, mid)
        local n = takeNode()
        n:SetSize(nw, DG.Q_OV_H)
        n.name:SetWidth(nw - 8)
        n.sub:SetWidth(nw - 8)
        n.__q = nil
        n.__ext = pid
        local nm = DG.QuestName(pid)
        DG.ClipTo(n.name, nm, nw - 8)
        n.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1], C_TEXT[2], C_TEXT[3], 1))
        local exinfo = ns.EnsureDungeonQuestExtInfo()[pid]
        DG.QuestOverviewClsBadge(n, exinfo and exinfo.cls)
        n.sub:SetText("")
        n.stbar:Show()
        n.stbar:SetSize(4, 24)
        local optPre = false
        if mid then
            optPre = DG.IsOptPre(mid, pid)
        else
            local opts = ns.DungeonQuestOptPre
            if opts then
                for _, olist in pairs(opts) do
                    for i = 1, #olist do
                        if olist[i] == pid then optPre = true break end
                    end
                    if optPre then break end
                end
            end
        end
        n.posB.__wantCol = optPre and DG.Q_BADGE_OPT_BG or DG.Q_BADGE_PRE_BG
        DG.BadgeTint(n.posB, n.posB.__wantCol)
        n.posB.lab:SetText(optPre and L["可选前置"] or L["前置"])
        local bw = FSW(n.posB.lab, 20) + DG.Q_BADGE_PAD * 2
        n.posB:SetWidth(bw)
        n.posB:ClearAllPoints()
        n.posB:SetPoint("TOPLEFT", n, "TOPLEFT", 6, -24)
        n.posB:Show()
        if n.clsB then n.clsB:Hide() end
        if n.profB then n.profB:Hide() end
        applyState(n, ovState(pid))
        n.tint:Hide()
        n.__tintC = nil
        n.__selNow = (U.dungeonQDetExt ~= nil and pid == U.dungeonQDetExt)
        pQovNodeState(n, n.__selNow and "sel" or "norm")
        local ex = xo or colX[c]
        n:ClearAllPoints()
        n:SetPoint("TOPLEFT", canvas, "TOPLEFT", ex, -y)
        n.__ox = ex
        n.__oy = y
        return n
    end
    local function placeMark(title, subText, tintC, x, y, bC, subC)
        local n = takeNode()
        n:SetSize(nw, DG.Q_OV_H)
        n.name:SetWidth(nw - 8)
        n.sub:SetWidth(nw - 8)
        n.__q = nil
        n.__ext = nil
        n.name:SetText(title)
        n.name:SetTextColor(_G.DF_NS.VisualComp.RGB(tintC[1], tintC[2], tintC[3], 1))
        n.sub:SetText(subText)
        if subC then
            n.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(subC[1], subC[2], subC[3], 1))
        else
            n.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREY[1], C_GREY[2], C_GREY[3], 1))
        end
        if n.posB then n.posB:Hide() end
        if n.clsB then n.clsB:Hide() end
        if n.profB then n.profB:Hide() end
        n.stbar:Hide()
        if n.okD then n.okD:Hide() end
        if n.okT then n.okT:Hide() end
        nodeBorder(n, bC)
        n.__tintC = tintC
        n.__selNow = false
        n.tint:SetVertexColor(_G.DF_NS.VisualComp.RGB(tintC[1], tintC[2], tintC[3], 0.2))
        n.tint:Show()
        pQovNodeState(n, "norm")
        n:ClearAllPoints()
        n:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, -y)
        n.__ox = x
        n.__oy = y
        return n
    end

    local ROWH = DG.Q_OV_H + DG.Q_OV_GAP
    local function rowY(rr)
        return ROWH * (rr + 1)
    end
    local RAD = DG.Q_OV_RAD or 6
    local function lineLvl(lc)
        if lc == DG.Q_OV_DONE then return 4 end
        if lc == DG.Q_OV_READY then return 3 end
        if lc == DG.Q_OV_ACT then return 2 end
        if lc == DG.Q_OV_REP then return 1 end
        return 0
    end
    local function rawSeg(x1, y1, x2, y2, lc)
        if math.abs(x2 - x1) < 0.05 and math.abs(y2 - y1) < 0.05 then return end
        local l = takeLine()
        l:SetColorTexture(_G.DF_NS.VisualComp.RGB(lc[1], lc[2], lc[3], 0.9))
        l:SetDrawLayer("ARTWORK", lineLvl(lc))
        l:SetStartPoint("TOPLEFT", canvas, x1, -y1)
        l:SetEndPoint("TOPLEFT", canvas, x2, -y2)
    end
    local LINEW = 2.5
    local ARC_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFLineArc"
    local function takeArc()
        nArc = nArc + 1
        local t = pool.arc[nArc]
        if not t then
            t = canvas:CreateTexture(nil, "ARTWORK")
            t:SetTexture(ARC_TEX)
            pool.arc[nArc] = t
        end
        t:Show()
        return t
    end
    local function arcLvl(lc)
        return lineLvl(lc) + 1
    end
    local function rawArc(px, py, ix, iy, ox, oy, r, lc)
        local cx = px - ix * r + ox * r
        local cy = py - iy * r + oy * r
        local out = r + LINEW / 2
        local sx = (ox ~= 0) and -ox or ix
        local sy = (oy ~= 0) and -oy or iy
        local x0 = (sx > 0) and cx or cx - out
        local y0 = (sy > 0) and cy or cy - out
        local u = (r + LINEW / 2) / 16
        local a, b, c, d = 0, 0, 0, u
        local e, f, g, h = u, 0, u, u
        if sx < 0 then a, c, e, g = u, u, 0, 0 end
        if sy < 0 then b, d, f, h = u, 0, u, 0 end
        local t = takeArc()
        t:SetTexCoord(a, b, c, d, e, f, g, h)
        t:SetDrawLayer("ARTWORK", arcLvl(lc))
        t:SetSize(out, out)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", canvas, "TOPLEFT", x0, -y0)
        t:SetVertexColor(_G.DF_NS.VisualComp.RGB(lc[1], lc[2], lc[3], 0.9))
    end
    local FIL_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFLineFil"
    local FIL_R = 8
    local FIL_OUT = FIL_R + LINEW / 2
    local FIL_UV = FIL_OUT / 16
    local function fillet(cx, cy, sx, sy, lc)
        local u = FIL_UV
        local a, b, c, d = 0, 0, 0, u
        local e, f, g, h = u, 0, u, u
        if sx < 0 then a, c, e, g = u, u, 0, 0 end
        if sy < 0 then b, d, f, h = u, 0, u, 0 end
        nFil = nFil + 1
        local t = pool.fil[nFil]
        if not t then
            t = canvas:CreateTexture(nil, "ARTWORK")
            t:SetTexture(FIL_TEX)
            pool.fil[nFil] = t
        end
        t:Show()
        t:SetTexCoord(a, b, c, d, e, f, g, h)
        t:SetDrawLayer("ARTWORK", arcLvl(lc))
        t:SetSize(FIL_OUT, FIL_OUT)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", canvas, "TOPLEFT", (sx > 0) and cx or (cx - FIL_OUT), -((sy > 0) and cy or (cy - FIL_OUT)))
        t:SetVertexColor(_G.DF_NS.VisualComp.RGB(lc[1], lc[2], lc[3], 0.9))
    end
    local function path(lc, pts)
        local n = #pts
        if n < 2 then return end
        local seg = {}
        for i = 1, n - 1 do
            local dx = pts[i + 1][1] - pts[i][1]
            local dy = pts[i + 1][2] - pts[i][2]
            seg[i] = { x = dx, y = dy, len = math.sqrt(dx * dx + dy * dy) }
        end
        local cutIn, cutOut = {}, {}
        for i = 1, n do cutIn[i], cutOut[i] = 0, 0 end
        for i = 2, n - 1 do
            local a, b = seg[i - 1], seg[i]
            if a.len > 0.05 and b.len > 0.05 then
                local ax, ay = a.x / a.len, a.y / a.len
                local bx, by = b.x / b.len, b.y / b.len
                if math.abs(ax - bx) > 0.01 or math.abs(ay - by) > 0.01 then
                    local r = math.min(RAD, a.len - cutOut[i - 1], b.len)
                    if r >= 1.5 then
                        cutIn[i], cutOut[i] = r, r
                    end
                end
            end
        end
        for i = 1, n - 1 do
            local s = seg[i]
            local ux, uy = 0, 0
            if s.len > 0.05 then ux, uy = s.x / s.len, s.y / s.len end
            rawSeg(pts[i][1] + ux * cutOut[i], pts[i][2] + uy * cutOut[i],
                    pts[i + 1][1] - ux * cutIn[i + 1], pts[i + 1][2] - uy * cutIn[i + 1], lc)
            local r = cutIn[i + 1]
            if r > 0 and i < n - 1 then
                local px, py = pts[i + 1][1], pts[i + 1][2]
                local o = seg[i + 1]
                local vx, vy = 0, 0
                if o.len > 0.05 then vx, vy = o.x / o.len, o.y / o.len end
                rawArc(px, py, ux, uy, vx, vy, r, lc)
            end
        end
    end
    local function vline(x, yTop, yBot, lc)
        rawSeg(x, yTop, x, yBot, lc)
    end
    local function elbow(x1, y1, x2, y2, lc)
        if x1 == x2 then
            vline(x1, y1, y2, lc)
            return
        end
        local midY = (y1 + y2) / 2
        path(lc, { { x1, y1 }, { x1, midY }, { x2, midY }, { x2, y2 } })
    end
    local function lineColor(childQ, srcQ)
        local c = ovState(childQ[1])
        if not srcQ then return c end
        local s = ovState(srcQ[1])
        if (lineLvl(s) or 0) > (lineLvl(c) or 0) then return s end
        return c
    end

    local function hline(y, x1, x2, lc)
        rawSeg(x1, y, x2, y, lc)
    end
    local function laneElbow(x, y1, y2, lc)
        if y2 - y1 < ROWH then
            vline(x, y1, y2, lc)
            return
        end
        local lx = math.max(0, x - nw / 2 - 6)
        path(lc, { { x, y1 }, { x, y1 + 8 }, { lx, y1 + 8 }, { lx, y2 - 8 }, { x, y2 - 8 }, { x, y2 } })
    end

    local multiPre = false
    for _, ps in pairs(parentsAll) do
        local cnt = 0
        for k = 1, #ps do
            if inside[ps[k]] then cnt = cnt + 1 end
        end
        if cnt > 1 then multiPre = true break end
    end
    local ovMap = ns.DungeonQuestOVMap and ns.DungeonQuestOVMap[d.id]
    local ovSpec = type(ovMap) == "table" and ovMap[side] or nil
    if type(ovSpec) ~= "table" or type(ovSpec.at) ~= "table" then ovSpec = nil end
    if ovSpec then
        local ovMaxCol = 0
        for _, cr in pairs(ovSpec.at) do
            if type(cr) == "table" and type(cr[1]) == "number" and cr[1] > ovMaxCol then
                ovMaxCol = cr[1]
            end
        end
        if ovMaxCol < 1 then
            ovSpec = nil
        elseif ovMaxCol > nCols then
            nCols = ovMaxCol
            for c = 1, nCols do colX[c] = 8 + (c - 1) * (nw + COL_GAP) end
        end
    end
    if ovSpec and qovBrShift > 0 then
        for c = 1, nCols do
            colX[c] = 8 + (c - 1) * (nw + COL_GAP)
        end
    end
    local fwCard = nw * 2 + COL_GAP
    local hasCard = (nCols > 0) and (DG.CurQuestFlow(d) ~= nil)
    local canvasW = (nCols > 0) and (colX[nCols] + nw + 8) or math.max(DG.Q_LIST_W - 24, 200)
    if hasCard then
        canvasW = math.max(canvasW, nw * 5 + COL_GAP * 2 + 32)
    end
    local startCX = math.max(8, (canvasW - nw) / 2)
    local cardX = startCX + nw + 8
    local maxRR = 0
    if nCols == 0 and U.dungeonQOVFlowCard then U.dungeonQOVFlowCard:Hide() end
    if ovSpec then
        local minLv, maxLv = nil, nil
        for i = 1, #list do
            local lv = tonumber(list[i][3])
            if lv then
                if not minLv or lv < minLv then minLv = lv end
                if not maxLv or lv > maxLv then maxLv = lv end
            end
        end
        local dMin = (minLv and DG.DifficultyColor(minLv)) or DG.Q_OV_DONE
        local dMax = (maxLv and DG.DifficultyColor(maxLv)) or { 1, 0.5, 0.25, 1 }
        local lvB = (maxLv and (UnitLevel("player") or 0) >= maxLv) and DG.Q_OV_DONE or nil

        local nodeOf, colOf, rowOf = {}, {}, {}
        local maxR = 0
        for qid, cr in pairs(ovSpec.at) do
            local c, r = cr[1], cr[2]
            local row = inside[qid] and DG.QuestRowByID(qid) or nil
            if row then
                nodeOf[qid] = place(row, c, rowY(r))
            else
                nodeOf[qid] = placeExt(qid, c, rowY(r))
            end
            colOf[qid] = c
            rowOf[qid] = r
            if r > maxR then maxR = r end
        end

        local function ovPre(qid)
            local row = inside[qid] and DG.QuestRowByID(qid) or nil
            local src = row and row[9] or (ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[qid])
            local ps = DG.PreForSide(src, side)
            local out = {}
            if type(ps) == "table" then
                for i = 1, #ps do
                    if type(ps[i]) == "number" then out[#out + 1] = ps[i] end
                end
            end
            return out
        end

        local ovNoIn = type(ovSpec.noIn) == "table" and ovSpec.noIn or nil
        local ovNoStart = type(ovSpec.noStart) == "table" and ovSpec.noStart or nil
        local ovNoTail = type(ovSpec.noTail) == "table" and ovSpec.noTail or nil
        local ovExtra = type(ovSpec.extra) == "table" and ovSpec.extra or nil
        local extraOf = {}
        if ovExtra then
            for i = 1, #ovExtra do
                if type(ovExtra[i]) == "table" then
                    local ea, eb = ovExtra[i][1], ovExtra[i][2]
                    if type(ea) == "number" and type(eb) == "number" then
                        extraOf[eb] = extraOf[eb] or {}
                        extraOf[eb][#extraOf[eb] + 1] = ea
                    end
                end
            end
        end
        for qid in pairs(nodeOf) do
            local cc, cxl = colOf[qid], colX[colOf[qid]]
            local kids = ovPre(qid)
            local ex = extraOf[qid]
            if ex then
                for i = 1, #ex do kids[#kids + 1] = ex[i] end
            end
            local show = not (ovNoIn and (ovNoIn[cc] or ovNoIn[qid]))
            for i = 1, show and #kids or 0 do
                local pid = kids[i]
                if nodeOf[pid] then
                    local pc, pxl = colOf[pid], colX[colOf[pid]]
                    local pedge = (pc > cc) and pxl or (pxl + nw)
                    local lc = ovState(qid) or DG.Q_OV_TODO
                    local py = rowY(rowOf[pid])
                    local cy = rowY(rowOf[qid])
                    if pc == cc then
                        vline(pxl + nw / 2, py + DG.Q_OV_H, cy, lc)
                    elseif rowOf[pid] == rowOf[qid] then
                        hline(py + DG.Q_OV_H / 2, pxl + nw, cxl, lc)
                    else
                        path(lc, {
                            { pedge, py + DG.Q_OV_H / 2 },
                            { cxl + nw / 2, py + DG.Q_OV_H / 2 },
                            { cxl + nw / 2, cy },
                        })
                    end
                end
            end
        end

        local spr = ovSpec.start
        if type(spr) == "table" then
            placeMark(format(L["最低 %d 级"], minLv or 1), format(L["最高 %d 级"], maxLv or minLv or 1),
                      dMin, colX[spr[1]], rowY(spr[2]), lvB, dMax)
            local busY = rowY(spr[2]) + DG.Q_OV_H + 10
            local scx = colX[spr[1]] + nw / 2
            local stop = rowY(spr[2]) + DG.Q_OV_H
            local hasPar, topOf = {}, {}
            for qid in pairs(nodeOf) do
                local pk = ovPre(qid)
                local ex = extraOf[qid]
                if ex then
                    for i = 1, #ex do pk[#pk + 1] = ex[i] end
                end
                for i = 1, #pk do
                    if nodeOf[pk[i]] then hasPar[qid] = true end
                end
                local c0 = colOf[qid]
                if not topOf[c0] or rowOf[qid] < rowOf[topOf[c0]] then topOf[c0] = qid end
            end
            for c0, qid in pairs(topOf) do
                if not hasPar[qid] and not (ovNoIn and ovNoIn[c0]) and not (ovNoStart and ovNoStart[qid]) then
                    local cx = colX[c0] + nw / 2
                    if math.abs(cx - scx) < 0.5 then
                        vline(cx, stop, rowY(rowOf[qid]), DG.Q_OV_TODO)
                    else
                        path(DG.Q_OV_TODO, { { scx, stop }, { scx, busY }, { cx, busY }, { cx, rowY(rowOf[qid]) } })
                    end
                end
            end
        end

        local fin = ovSpec.finish
        if type(fin) == "table" then
            local tailRow, tailOn = {}, {}
            for qid in pairs(colOf) do
                local c = colOf[qid]
                if not (ovNoIn and ovNoIn[c]) and not (ovNoTail and ovNoTail[c]) then
                    tailOn[c] = true
                    if not tailRow[c] or rowOf[qid] > tailRow[c] then tailRow[c] = rowOf[qid] end
                end
            end
            local allDone = true
            for i = 1, #list do
                if ovState(list[i][1]) ~= DG.Q_OV_DONE then allDone = false break end
            end
            local endY = rowY(fin[2])
            local endCX = colX[fin[1]]
            if allDone then
                placeMark(L["已完成"], L["任务路线"], DG.Q_OV_DONE, endCX, endY, DG.Q_OV_DONE)
            else
                placeMark(L["未完成"], L["任务路线"], { 0.85, 0.25, 0.25, 1 }, endCX, endY)
            end
            local busY = endY - 10
            local ecx = endCX + nw / 2
            for c in pairs(tailOn) do
                local cx = colX[c] + nw / 2
                local yb = rowY(tailRow[c] or 0) + DG.Q_OV_H
                if math.abs(cx - ecx) < 0.5 then
                    vline(cx, yb, endY, DG.Q_OV_TODO)
                else
                    path(DG.Q_OV_TODO, { { cx, yb }, { cx, busY }, { ecx, busY }, { ecx, endY } })
                end
            end
            if fin[2] > maxR then maxR = fin[2] end
        end
        maxRR = maxR
    elseif nCols > 0 and not multiPre then
        local minLv, maxLv = nil, nil
        for i = 1, #list do
            local lv = tonumber(list[i][3])
            if lv then
                if not minLv or lv < minLv then minLv = lv end
                if not maxLv or lv > maxLv then maxLv = lv end
            end
        end
        local dMin = (minLv and DG.DifficultyColor(minLv)) or DG.Q_OV_DONE
        local dMax = (maxLv and DG.DifficultyColor(maxLv)) or { 1, 0.5, 0.25, 1 }
        local lvB = (maxLv and (UnitLevel("player") or 0) >= maxLv) and DG.Q_OV_DONE or nil
        placeMark(format(L["最低 %d 级"], minLv or 1), format(L["最高 %d 级"], maxLv or minLv or 1), dMin, startCX, 0, lvB, dMax)

        local nodeByQid, nodeByExt = {}, {}
        local extDone = {}
        local placed = {}
        local colBot = {}
        local colTop = {}
        local cardPos = {}
        local colOfQ = {}
        for c = 1, nCols do
            local chq = chains[packs[c][1]]
            for k = 1, #chq do colOfQ[chq[k][1]] = c end
        end
        local pOrder, pDone = {}, {}
        local grew = true
        while grew do
            grew = false
            for c = 1, nCols do
                if not pDone[c] then
                    local gp = ns.DungeonQuestGraft and ns.DungeonQuestGraft[chains[packs[c][1]][1][1]]
                    local dep = gp and colOfQ[gp] or nil
                    if not dep or pDone[dep] then
                        pDone[c] = true
                        pOrder[#pOrder + 1] = c
                        grew = true
                    end
                end
            end
        end
        for c = 1, nCols do
            if not pDone[c] then
                pDone[c] = true
                pOrder[#pOrder + 1] = c
            end
        end
        for _, c in ipairs(pOrder) do
            local rr = 0
            local prev = nil
            local extLast, extRow = nil, nil
            for _, r in ipairs(packs[c]) do
                local ch = chains[r]
                local subMain = subMainOf[r]
                if subMain then
                    local rr0 = (extRowOf[subMain] or 0) + 1
                    if rr < rr0 then rr = rr0 end
                end
                if not subMainOf[r] then
                    local pv, guard, src = chains[r][1][1], 0, nil
                    local gp = ns.DungeonQuestGraft and ns.DungeonQuestGraft[pv]
                    if gp then
                        src = cardPos[gp] or extPos[gp]
                    end
                    while not src and guard < 16 do
                        guard = guard + 1
                        local pe = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[pv]
                        local pid = (type(pe) == "table" and pe[1]) or nil
                        if not pid then break end
                        if extPos[pid] then src = extPos[pid] break end
                        pv = pid
                    end
                    if src then
                        subMainOf[r] = src.root
                        subSrcNode[r] = src.n
                        subRowOf[r] = src.row + 1
                        if rr < src.row + 1 then rr = src.row + 1 end
                    end
                end
                for k = 1, #ch do
                    local q = ch[k]
                    local pres = DG.PreForSide(q[9], side)
                    if type(pres) == "table" then
                        for _, pid in ipairs(pres) do
                            if type(pid) == "number" and not inside[pid] and not extDone[pid] then
                                extDone[pid] = true
                                local chainEx = { pid }
                                local cur = pid
                                while true do
                                    local pe = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[cur]
                                    cur = (type(pe) == "table" and pe[1] and not inside[pe[1]]) and pe[1] or nil
                                    if not cur or extDone[cur] then break end
                                    extDone[cur] = true
                                    table.insert(chainEx, 1, cur)
                                end
                                local xh = chainEx[1]
                                local peh = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[xh]
                                local ph = (type(peh) == "table" and peh[1]) or nil
                                local sh = ph and (extPos[ph] or cardPos[ph])
                                if sh and sh.root ~= r then
                                    subMainOf[r] = sh.root
                                    subSrcNode[r] = sh.n
                                    subRowOf[r] = sh.row + 1
                                    if rr < sh.row + 1 then rr = sh.row + 1 end
                                end
                                local lastN = nil
                                for _, xid in ipairs(chainEx) do
                                    local en = placeExt(xid, c, rowY(rr), nil, q[1])
                                    nodeByExt[xid] = en
                                    if not colTop[c] then colTop[c] = en end
                                    if not extPos[xid] then extPos[xid] = { n = en, row = rr, root = r } end
                                    rr = rr + 1
                                    if lastN then
                                        vline(colX[c] + nw / 2, lastN.__oy + DG.Q_OV_H, en.__oy, lineColor({ en.__ext }, { lastN.__ext }))
                                    end
                                    lastN = en
                                    extLast, extRow = en, rr - 1
                                end
                                if extRow then
                                    extRowOf[r] = extRow
                                    extNodeOf[r] = lastN
                                end
                            end
                        end
                    end
                    local n = place(q, c, rowY(rr))
                    nodeByQid[q[1]] = n
                    if not cardPos[q[1]] then cardPos[q[1]] = { n = n, row = rr, root = r } end
                    if not colTop[c] then colTop[c] = n end
                    if k == 1 and subMainOf[r] then subFirstOf[r] = n end
                    placed[#placed + 1] = { q = q, n = n }
                    if prev then
                        local x = colX[c] + nw / 2
                        local y1 = prev.__oy + DG.Q_OV_H
                        local y2 = n.__oy
                        local lc = lineColor(q, prev.__q)
                        if y2 - y1 <= ROWH + 1 then
                            vline(x, y1, y2, lc)
                        else
                            laneElbow(x, y1, y2, lc)
                        end
                    end
                    prev = n
                    rr = rr + 1
                end
            end
            if rr > maxRR then maxRR = rr end
            colBot[c] = prev
        end

        do
            local function cellTaken(x, y)
                for _, nn in pairs(nodeByQid) do
                    if nn and math.abs((nn.__ox or 0) - x) < 2 and math.abs((nn.__oy or 0) - y) < 2 then return true end
                end
                for _, nn in pairs(nodeByExt) do
                    if nn and math.abs((nn.__ox or 0) - x) < 2 and math.abs((nn.__oy or 0) - y) < 2 then return true end
                end
                return false
            end
            local function parentCol(x)
                local best, bd = 1, 1e9
                for cc = 1, nCols do
                    local d = math.abs(colX[cc] - x)
                    if d < bd then bd, best = d, cc end
                end
                return best
            end
            local extra = {}
            for xid, pn in pairs(nodeByExt) do
                local pe = ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[xid]
                if type(pe) == "table" then
                    local ii = 2
                    while type(pe[ii]) == "number" do
                        local bid = pe[ii]
                        if not inside[bid] and not nodeByExt[bid] then
                            extra[#extra + 1] = { bid, xid, pn }
                        end
                        ii = ii + 1
                    end
                end
            end
            for _, ex in ipairs(extra) do
                local bid, xid, pn = ex[1], ex[2], ex[3]
                local pc = parentCol(pn.__ox or colX[1])
                local py = pn.__oy or rowY(0)
                local bx, by = qovBranchX, py
                local guard = 0
                while cellTaken(bx, by) and guard < 24 do guard = guard + 1; by = by + ROWH end
                local bn = placeExt(bid, pc, by, bx, xid)
                nodeByExt[bid] = bn
                if not colTop[pc] then colTop[pc] = bn end
                if not extPos[bid] then extPos[bid] = { n = bn, row = math.floor(by / ROWH), root = 0 } end
                hline(py + DG.Q_OV_H / 2, bx + nw, pn.__ox or colX[1], lineColor({ bid }, { xid }))
            end
        end

        local spineY = (DG.Q_OV_H + rowY(0)) / 2
        local xTop = startCX + nw / 2
        local xL, xR = xTop, 0
        for c = 1, nCols do
            if not subMainOf[packs[c][1]] then
                local xc = colX[c] + nw / 2
                if xc < xL then xL = xc end
                if xc > xR then xR = xc end
            end
        end
        if xR == 0 then xR = colX[nCols] + nw / 2 end
        local bendR = math.min(RAD, rowY(0) - spineY)
        local bend = (xR - xL) > bendR * 2
        local lo = bend and (xL + bendR) or xL
        local hi = bend and (xR - bendR) or xR
        local anyDone, anyRdy, anyAct = false, false, false
        local marks = {}
        for c = 1, nCols do
            local tq = chains[packs[c][1]][1]
            local tst = (tq and ovState(tq[1])) or DG.Q_OV_TODO
            local dn = (tst == DG.Q_OV_DONE)
            local rd = (tst == DG.Q_OV_READY)
            local ac = (tst == DG.Q_OV_ACT)
            if dn then anyDone = true end
            if rd then anyRdy = true end
            if ac then anyAct = true end
            if not subMainOf[packs[c][1]] then
                marks[#marks + 1] = { x = colX[c] + nw / 2, dn = dn, rd = rd, ac = ac, c = c, lc = lineColor(tq, nil) }
            end
        end
        local onCol = false
        for c = 1, nCols do
            if math.abs(colX[c] + nw / 2 - xTop) < 0.5 then onCol = true break end
        end
        if not onCol then marks[#marks + 1] = { x = xTop, dn = false, rd = false, ac = false } end
        table.sort(marks, function(p, r) return p.x < r.x end)
        local splitR = 0
        if not onCol and (spineY - DG.Q_OV_H) > RAD + 1 then
            local iTrunk
            for i = 1, #marks do
                if math.abs(marks[i].x - xTop) < 0.5 then iTrunk = i break end
            end
            if iTrunk and iTrunk > 1 and iTrunk < #marks then
                local gl = xTop - marks[iTrunk - 1].x
                local gr = marks[iTrunk + 1].x - xTop
                if gl > RAD + 2 and gr > RAD + 2 then splitR = RAD end
            end
        end
        local vtop = {}
        for i = 1, #marks do
            local m = marks[i]
            m.junc = false
            if m.c and i > 1 and i < #marks then
                local onHub = onCol and (math.abs(m.x - xTop) < 0.5)
                if not onHub and (m.x - marks[i - 1].x) > FIL_R + 2 and (marks[i + 1].x - m.x) > FIL_R + 2 then
                    m.junc = true
                end
            end
            if m.c then vtop[m.c] = spineY + (m.junc and FIL_R or LINEW / 2) end
        end
        local rDoneL, rDoneR, rRdyL, rRdyR, rActL, rActR = 0, 0, 0, 0, 0, 0
        for i = 1, #marks do
            local m = marks[i]
            local dl = xTop - m.x
            local dr = m.x - xTop
            if m.dn then
                if dl > rDoneL then rDoneL = dl end
                if dr > rDoneR then rDoneR = dr end
            end
            if m.rd then
                if dl > rRdyL then rRdyL = dl end
                if dr > rRdyR then rRdyR = dr end
            end
            if m.ac then
                if dl > rActL then rActL = dl end
                if dr > rActR then rActR = dr end
            end
        end
        local lcNearL, lcNearR
        for i = 1, #marks - 1 do
            local a, b = marks[i], marks[i + 1]
            local outer = math.max(math.abs(a.x - xTop), math.abs(b.x - xTop))
            local left = ((a.x + b.x) / 2 < xTop)
            local lc = DG.Q_OV_TODO
            if outer <= (left and rDoneL or rDoneR) + 0.5 then
                lc = DG.Q_OV_DONE
            elseif outer <= (left and rRdyL or rRdyR) + 0.5 then
                lc = DG.Q_OV_READY
            elseif outer <= (left and rActL or rActR) + 0.5 then
                lc = DG.Q_OV_ACT
            end
            if splitR > 0 then
                if math.abs(b.x - xTop) < 0.5 then lcNearL = lc end
                if math.abs(a.x - xTop) < 0.5 then lcNearR = lc end
            end
            a.segr = lc
            b.segl = lc
            local s1, s2 = a.x, b.x
            if a.junc then s1 = a.x + ((a.x < xTop) and FIL_R or -FIL_R) end
            if b.junc then s2 = b.x + ((b.x < xTop) and FIL_R or -FIL_R) end
            s1 = math.max(s1, lo)
            s2 = math.min(s2, hi)
            if splitR > 0 then
                if a.x >= xTop - 0.5 then s1 = math.max(s1, xTop + splitR) end
                if b.x <= xTop + 0.5 then s2 = math.min(s2, xTop - splitR) end
            end
            if s2 - s1 > 0.25 then hline(spineY, s1, s2, lc) end
        end
        for i = 1, #marks do
            local m = marks[i]
            if m.junc then
                local lc = m.lc or DG.Q_OV_TODO
                if m.x < xTop then
                    fillet(m.x + FIL_R, spineY + FIL_R, -1, -1, lc)
                else
                    fillet(m.x - FIL_R, spineY + FIL_R, 1, -1, lc)
                end
            end
        end
        if splitR > 0 then
            local lcT = DG.Q_OV_TODO
            if lcNearL == DG.Q_OV_DONE or lcNearR == DG.Q_OV_DONE then
                lcT = DG.Q_OV_DONE
            elseif lcNearL == DG.Q_OV_READY or lcNearR == DG.Q_OV_READY then
                lcT = DG.Q_OV_READY
            elseif lcNearL == DG.Q_OV_ACT or lcNearR == DG.Q_OV_ACT then
                lcT = DG.Q_OV_ACT
            end
            vline(xTop, DG.Q_OV_H, spineY - splitR, lcT)
            rawArc(xTop, spineY, 0, 1, -1, 0, splitR, lcNearL or lcT)
            rawArc(xTop, spineY, 0, 1, 1, 0, splitR, lcNearR or lcT)
        else
            local lcT = DG.Q_OV_TODO
            if anyDone then
                lcT = DG.Q_OV_DONE
            elseif anyRdy then
                lcT = DG.Q_OV_READY
            elseif anyAct then
                lcT = DG.Q_OV_ACT
            end
            if not (nCols == 1 and onCol) then vline(xTop, DG.Q_OV_H, spineY, lcT) end
        end
        local oneCol = (nCols == 1 and onCol)
        for c = 1, nCols do
            local topQ = chains[packs[c][1]][1]
            local lc = lineColor(topQ, nil)
            local xc = colX[c] + nw / 2
            local subHead = subMainOf[packs[c][1]]
            local subRow = subRowOf[packs[c][1]]
            local yBot = subHead and rowY(subRow or ((extRowOf[subHead] or 0) + 1)) or rowY(0)
            local srcN = subHead and (subSrcNode[packs[c][1]] or extNodeOf[subHead]) or nil
            local fN = subHead and (colTop[c] or subFirstOf[packs[c][1]]) or nil
            if subHead and srcN and fN then
                local x1 = (xc < srcN.__ox + nw / 2) and srcN.__ox or (srcN.__ox + nw)
                local y1 = srcN.__oy + DG.Q_OV_H / 2
                local y2 = fN.__oy
                if y2 <= y1 + 1 then
                    vline(xc, math.min(y1, y2), math.max(y1, y2), lc)
                else
                    path(lc, { { x1, y1 }, { xc, y1 }, { xc, y2 } })
                end
            elseif bend and xc == xL then
                path(lc, { { xL + bendR, spineY }, { xL, spineY }, { xL, yBot } })
            elseif bend and xc == xR then
                path(lc, { { xR - bendR, spineY }, { xR, spineY }, { xR, yBot } })
            elseif oneCol then
                vline(xc, DG.Q_OV_H, yBot, lc)
            else
                vline(xc, vtop[c] or (spineY + LINEW / 2), yBot, lc)
            end
        end

        local endY = rowY(maxRR)
        local endCX = startCX
        local allDone = true
        for i = 1, #list do
            if ovState(list[i][1]) ~= DG.Q_OV_DONE then
                allDone = false
                break
            end
        end
        if allDone then
            local en = placeMark(L["已完成"], L["任务路线"], DG.Q_OV_DONE, endCX, endY, DG.Q_OV_DONE)
            setMark(en, DG.Q_OV_DONE)
        else
            placeMark(L["未完成"], L["任务路线"], { 0.85, 0.25, 0.25, 1 }, endCX, endY)
        end
        local corrY = endY - 10
        local xEndC = endCX + nw / 2
        local function markColor(m)
            if m.dn then return DG.Q_OV_DONE end
            if m.rd then return DG.Q_OV_READY end
            if m.ac then return DG.Q_OV_ACT end
            return DG.Q_OV_TODO
        end
        local bmarks = {}
        for c = 1, nCols do
            local bn = colBot[c]
            if bn then
                bmarks[#bmarks + 1] = {
                    x = colX[c] + nw / 2,
                    y = bn.__oy + DG.Q_OV_H,
                    dn = (bn.__q and ovState(bn.__q[1]) == DG.Q_OV_DONE) and true or false,
                    rd = (bn.__q and ovState(bn.__q[1]) == DG.Q_OV_READY) and true or false,
                    ac = (bn.__q and ovState(bn.__q[1]) == DG.Q_OV_ACT) and true or false,
                }
            end
        end
        bmarks[#bmarks + 1] = { x = xEndC, y = corrY, dn = allDone, rd = false, ac = false }
        table.sort(bmarks, function(p, r) return p.x < r.x end)
        local endOnCol = false
        for c = 1, nCols do
            if math.abs(colX[c] + nw / 2 - xEndC) < 0.5 then endOnCol = true break end
        end
        local hubR = 0
        if not endOnCol and (endY - corrY) > RAD + 1 then
            local iHub
            for i = 1, #bmarks do
                if math.abs(bmarks[i].x - xEndC) < 0.5 then iHub = i break end
            end
            if iHub and iHub > 1 and iHub < #bmarks then
                if (xEndC - bmarks[iHub - 1].x) > RAD + 2 and (bmarks[iHub + 1].x - xEndC) > RAD + 2 then
                    hubR = RAD
                end
            end
        end
        for i = 1, #bmarks do
            local m = bmarks[i]
            m.junc = false
            local isHub = (hubR > 0) and (math.abs(m.x - xEndC) < 0.5)
            local onHub = endOnCol and (math.abs(m.x - xEndC) < 0.5)
            if not isHub and not onHub and i > 1 and i < #bmarks then
                if (m.x - bmarks[i - 1].x) > FIL_R + 2 and (bmarks[i + 1].x - m.x) > FIL_R + 2
                    and (corrY - m.y) > FIL_R + LINEW / 2 then
                    m.junc = true
                end
            end
        end
        local cLo = bmarks[1].x + RAD
        local cHi = bmarks[#bmarks].x - RAD
        local hDoneL, hDoneR, hRdyL, hRdyR, hActL, hActR = 0, 0, 0, 0, 0, 0
        for i = 1, #bmarks do
            local m = bmarks[i]
            local dl = xEndC - m.x
            local dr = m.x - xEndC
            if m.dn then
                if dl > hDoneL then hDoneL = dl end
                if dr > hDoneR then hDoneR = dr end
            end
            if m.rd then
                if dl > hRdyL then hRdyL = dl end
                if dr > hRdyR then hRdyR = dr end
            end
            if m.ac then
                if dl > hActL then hActL = dl end
                if dr > hActR then hActR = dr end
            end
        end
        local lcHubL, lcHubR
        for i = 1, #bmarks - 1 do
            local a, b = bmarks[i], bmarks[i + 1]
            local outer = math.max(math.abs(a.x - xEndC), math.abs(b.x - xEndC))
            local left = ((a.x + b.x) / 2 < xEndC)
            local lc = DG.Q_OV_TODO
            if outer <= (left and hDoneL or hDoneR) + 0.5 then
                lc = DG.Q_OV_DONE
            elseif outer <= (left and hRdyL or hRdyR) + 0.5 then
                lc = DG.Q_OV_READY
            elseif outer <= (left and hActL or hActR) + 0.5 then
                lc = DG.Q_OV_ACT
            end
            if hubR > 0 then
                if math.abs(b.x - xEndC) < 0.5 then lcHubL = lc end
                if math.abs(a.x - xEndC) < 0.5 then lcHubR = lc end
            end
            a.segr = lc
            b.segl = lc
            local s1, s2 = a.x, b.x
            if a.junc then s1 = a.x + ((a.x < xEndC) and FIL_R or -FIL_R) end
            if b.junc then s2 = b.x + ((b.x < xEndC) and FIL_R or -FIL_R) end
            s1 = math.max(s1, cLo)
            s2 = math.min(s2, cHi)
            if hubR > 0 then
                if a.x >= xEndC - 0.5 then s1 = math.max(s1, xEndC + hubR) end
                if b.x <= xEndC + 0.5 then s2 = math.min(s2, xEndC - hubR) end
            end
            if s2 - s1 > 0.25 then hline(corrY, s1, s2, lc) end
        end
        local singleCol = (#bmarks > 1) and (math.abs(bmarks[1].x - bmarks[#bmarks].x) < 0.5)
        for i = 1, #bmarks do
            local m = bmarks[i]
            local lc = markColor(m)
            local isHub = (hubR > 0) and (math.abs(m.x - xEndC) < 0.5)
            if i == 1 and not singleCol then
                path(lc, { { m.x, m.y }, { m.x, corrY }, { m.x + RAD, corrY } })
            elseif i == #bmarks and not singleCol then
                path(lc, { { m.x, m.y }, { m.x, corrY }, { m.x - RAD, corrY } })
            elseif not isHub and math.abs(m.y - corrY) > 0.25 then
                local ey
                if m.junc then
                    ey = corrY - FIL_R
                elseif singleCol then
                    ey = corrY
                else
                    ey = corrY + ((m.y < corrY) and -LINEW / 2 or LINEW / 2)
                end
                vline(m.x, math.min(m.y, ey), math.max(m.y, ey), lc)
            end
        end
        for i = 1, #bmarks do
            local m = bmarks[i]
            if m.junc then
                local lc = markColor(m)
                if m.x < xEndC then
                    fillet(m.x + FIL_R, corrY - FIL_R, -1, 1, lc)
                else
                    fillet(m.x - FIL_R, corrY - FIL_R, 1, 1, lc)
                end
            end
        end
        if hubR > 0 then
            local lcE = allDone and DG.Q_OV_DONE or DG.Q_OV_TODO
            rawArc(xEndC, corrY, 1, 0, 0, 1, hubR, lcHubL or lcE)
            rawArc(xEndC, corrY, -1, 0, 0, 1, hubR, lcHubR or lcE)
            vline(xEndC, corrY + hubR, endY, lcE)
        else
            vline(xEndC, corrY, endY, allDone and DG.Q_OV_DONE or DG.Q_OV_TODO)
        end

        for i = 1, #list do
            local q = list[i]
            local cn = nodeByQid[q[1]]
            local pres = DG.PreForSide(q[9], side)
            if cn and type(pres) == "table" then
                for _, pid in ipairs(pres) do
                    if inside[pid] then
                        if parent[q[1]] ~= pid then
                            local pn = nodeByQid[pid]
                            if pn then
                                elbow(pn.__ox + nw / 2, pn.__oy + DG.Q_OV_H, cn.__ox + nw / 2, cn.__oy, lineColor(q, pn.__q))
                            end
                        end
                    else
                        local en = nodeByExt[pid]
                        if en then
                            vline(cn.__ox + nw / 2, en.__oy + DG.Q_OV_H, cn.__oy, lineColor(q, { en.__ext }))
                        end
                    end
                end
            end
        end

        local curN = nil
        for i = 1, #placed do
            if DG.QuestActive(placed[i].q[1]) then
                curN = placed[i].n
                break
            end
        end
        if curN then
            curN.name:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
            curN.stbar:SetSize(6, 28)
        end
    end

    if nCols > 0 and multiPre then
        local extInfo = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo() or {}
        local graph, order, gpre = {}, {}, {}
        local function addNode(qid, row)
            if graph[qid] then return end
            graph[qid] = { row = row }
            order[#order + 1] = qid
            local pres = DG.PreForSide(row and row[9] or (extInfo[qid] and extInfo[qid].pre), DG.ViewSide())
            if type(pres) == "table" then
                local ps = {}
                for _, pid in ipairs(pres) do
                    if type(pid) == "number" then
                        local dup = false
                        for k = 1, #ps do if ps[k] == pid then dup = true break end end
                        if not dup then
                            ps[#ps + 1] = pid
                            addNode(pid, inside[pid])
                        end
                    end
                end
                if #ps > 0 then gpre[qid] = ps end
            end
        end
        for i = 1, #list do addNode(list[i][1], list[i]) end

        local rank, rankBusy = {}, {}
        local function rankOf(qid)
            local r = rank[qid]
            if r then return r end
            if rankBusy[qid] then return 0 end
            rankBusy[qid] = true
            local best = 0
            local ps = gpre[qid]
            if ps then
                for k = 1, #ps do
                    local pr = rankOf(ps[k]) + 1
                    if pr > best then best = pr end
                end
            end
            rankBusy[qid] = nil
            rank[qid] = best
            return best
        end
        for i = 1, #order do rankOf(order[i]) end

        local byRank, maxRank = {}, 0
        for i = 1, #order do
            local qid = order[i]
            local r = rank[qid] or 0
            if r > maxRank then maxRank = r end
            local t = byRank[r]
            if not t then t = {} byRank[r] = t end
            t[#t + 1] = qid
        end

        local posC = {}
        local r0 = byRank[0] or {}
        local rowW0 = #r0 * nw + math.max(0, #r0 - 1) * COL_GAP
        if rowW0 + 16 > canvasW then canvasW = rowW0 + 16 end
        cardX = canvasW / 2 + nw / 2 + 8
        local x0 = 8 + math.max(0, (canvasW - 16 - rowW0) / 2)
        local cur = x0
        for k = 1, #r0 do
            posC[r0[k]] = cur + nw / 2
            cur = cur + nw + COL_GAP
        end

        for r = 1, maxRank do
            local nd = byRank[r]
            if nd and #nd > 0 then
                local pref = {}
                for k = 1, #nd do
                    local qid = nd[k]
                    local ps = gpre[qid] or {}
                    local s, n = 0, 0
                    for j = 1, #ps do
                        local px = posC[ps[j]]
                        if px then s = s + px n = n + 1 end
                    end
                    pref[qid] = (n > 0) and (s / n) or (canvasW / 2)
                end
                table.sort(nd, function(a, b)
                    if pref[a] ~= pref[b] then return pref[a] < pref[b] end
                    return a < b
                end)
                local left = 8
                for k = 1, #nd do
                    local qid = nd[k]
                    local cx = pref[qid]
                    local lo = left + nw / 2
                    local hi = canvasW - 8 - nw / 2
                    if hi < lo then hi = lo end
                    if cx < lo then cx = lo end
                    if cx > hi then cx = hi end
                    posC[qid] = cx
                    left = cx + nw / 2 + COL_GAP
                end
            end
        end

        local placed = {}
        for i = 1, #order do
            local qid = order[i]
            local g = graph[qid]
            local r = rank[qid] or 0
            local xo = (posC[qid] or (canvasW / 2)) - nw / 2
            if g.row then
                local n = place(g.row, 1, rowY(r), xo)
                placed[#placed + 1] = { q = g.row, n = n }
            else
                placeExt(qid, 1, rowY(r), xo)
            end
        end

        local minLv, maxLv = nil, nil
        for i = 1, #list do
            local lv = tonumber(list[i][3])
            if lv then
                if not minLv or lv < minLv then minLv = lv end
                if not maxLv or lv > maxLv then maxLv = lv end
            end
        end
        local dMin = (minLv and DG.DifficultyColor(minLv)) or DG.Q_OV_DONE
        local dMax = (maxLv and DG.DifficultyColor(maxLv)) or { 1, 0.5, 0.25, 1 }
        local lvB = (maxLv and (UnitLevel("player") or 0) >= maxLv) and DG.Q_OV_DONE or nil
        placeMark(format(L["最低 %d 级"], minLv or 1), format(L["最高 %d 级"], maxLv or minLv or 1), dMin, canvasW / 2 - nw / 2, 0, lvB, dMax)

        local spineY = (DG.Q_OV_H + rowY(0)) / 2
        local sortedR0 = {}
        for k = 1, #r0 do sortedR0[#sortedR0 + 1] = r0[k] end
        table.sort(sortedR0, function(a, b) return (posC[a] or 0) < (posC[b] or 0) end)
        if #sortedR0 > 0 then
            local xTop = canvasW / 2
            local xL = posC[sortedR0[1]] or xTop
            local xR = posC[sortedR0[#sortedR0]] or xTop
            local bendR = math.min(RAD, rowY(0) - spineY)
            local bend = (xR - xL) > bendR * 2
            local lo = bend and (xL + bendR) or xL
            local hi = bend and (xR - bendR) or xR
            local splitR = 0
            if #sortedR0 > 1 and (xTop - lo) > RAD + 2 and (hi - xTop) > RAD + 2 then
                splitR = RAD
            end
            local lcT = DG.Q_OV_TODO
            vline(xTop, DG.Q_OV_H, spineY - splitR, lcT)
            if splitR > 0 then
                rawArc(xTop, spineY, 0, 1, -1, 0, splitR, lcT)
                rawArc(xTop, spineY, 0, 1, 1, 0, splitR, lcT)
            end
            if hi - lo > 0.25 then hline(spineY, lo, hi, lcT) end
            for k = 1, #sortedR0 do
                local qid = sortedR0[k]
                local xc = posC[qid] or xTop
                local lc = lineColor({ qid }, nil)
                if bend and k == 1 then
                    path(lc, { { xL + bendR, spineY }, { xL, spineY }, { xL, rowY(0) } })
                elseif bend and k == #sortedR0 then
                    path(lc, { { xR - bendR, spineY }, { xR, spineY }, { xR, rowY(0) } })
                elseif splitR > 0 and math.abs(xc - xTop) < 0.5 then
                    vline(xc, spineY + splitR, rowY(0), lc)
                else
                    vline(xc, spineY, rowY(0), lc)
                end
            end
        end

        for i = 1, #order do
            local qid = order[i]
            local ps = gpre[qid]
            if ps and #ps > 0 then
                local cy = rowY(rank[qid] or 0)
                local cx = posC[qid] or (canvasW / 2)
                local childQ = graph[qid].row or { qid }
                if #ps == 1 then
                    local p = ps[1]
                    local px = posC[p] or cx
                    local py = rowY(rank[p] or 0) + DG.Q_OV_H
                    local lc = lineColor(childQ, graph[p].row or { p })
                    if math.abs(px - cx) < 0.5 then
                        vline(px, py, cy, lc)
                    else
                        elbow(px, py, cx, cy, lc)
                    end
                else
                    local topY = 0
                    for k = 1, #ps do
                        local py = rowY(rank[ps[k]] or 0) + DG.Q_OV_H
                        if py > topY then topY = py end
                    end
                    local jc = lineColor(childQ, nil)
                    local splitR = math.min(RAD, (cy - topY) / 2 - 2)
                    if splitR < 1.5 then splitR = 0 end
                    local joinY = cy - math.max(splitR + 6, 8)
                    local lcL, lcR, dL, dR = nil, nil, nil, nil
                    for k = 1, #ps do
                        local p = ps[k]
                        local px = posC[p] or cx
                        local py = rowY(rank[p] or 0) + DG.Q_OV_H
                        local lc = lineColor(childQ, graph[p].row or { p })
                        local d = math.abs(px - cx)
                        if d < 1 then
                            vline(px, py, joinY, lc)
                        else
                            local off = math.min(splitR, d - 0.5)
                            local ex = cx + ((px < cx) and -off or off)
                            path(lc, { { px, py }, { px, joinY }, { ex, joinY } })
                            if px < cx then
                                if not dL or d < dL then dL, lcL = d, lc end
                            else
                                if not dR or d < dR then dR, lcR = d, lc end
                            end
                        end
                    end
                    if splitR > 0 then
                        vline(cx, joinY + splitR, cy, jc)
                        rawArc(cx, joinY, 0, -1, -1, 0, splitR, lcL or jc)
                        rawArc(cx, joinY, 0, -1, 1, 0, splitR, lcR or jc)
                    else
                        vline(cx, joinY, cy, jc)
                    end
                end
            end
        end

        maxRR = maxRank

        local curN = nil
        for i = 1, #placed do
            if DG.QuestActive(placed[i].q[1]) then
                curN = placed[i].n
                break
            end
        end
        if curN then
            curN.name:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
            curN.stbar:SetSize(6, 28)
        end
    end

    local cvh = (nCols > 0) and (rowY(maxRR) + DG.Q_OV_H + 8 + DG.Q_OV_FOOT) or 10
    canvas:SetSize(canvasW, cvh)
    if hasCard then
        DG.PaintOverviewFlow(d, canvas, cardX, fwCard)
    end
    if U.__ovFitW ~= math.floor(canvasW) then
        U.__ovFitW = math.floor(canvasW)
        U.dungeonQOVZoom = math.max(0.5, math.min(1, availW / canvasW))
        if U.dungeonQOVLabel then U.dungeonQOVLabel() end
    end
    canvas:SetScale(U.dungeonQOVZoom or 1)
    if U.dungeonQOVSync then U.dungeonQOVSync() end
    if U.dungeonQOVClamp then U.dungeonQOVClamp() end
    for i = nNode + 1, #(pool.node) do pool.node[i]:Hide() end
    for i = nLine + 1, #(pool.line) do pool.line[i]:Hide() end
    for i = nArc + 1, #(pool.arc) do pool.arc[i]:Hide() end
    for i = nFil + 1, #(pool.fil) do pool.fil[i]:Hide() end
    end)
    if gcOn then pcall(collectgarbage, "restart") end
    if not qovOk then _G.DF_QOV_ERR = tostring(qovErr) end
end

function DG.EnsureGuideLane()
    if U.guideLaneBuilt then return end
    local detail = U.dungeonDetail
    if not detail then return end
    U.guideLaneBuilt = true
    local gscroll = CreateFrame("ScrollFrame", nil, detail)
    gscroll:SetFrameLevel(U.dungeonDetailBase + 1)
    gscroll:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -DG.GUIDE_TOP_Y)
    gscroll:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    local gchild = CreateFrame("Frame", nil, gscroll)
    gchild:SetSize(DG.CHILD_W, 10)
    gscroll:SetScrollChild(gchild)
    gscroll:EnableMouseWheel(true)
    gscroll:SetScript("OnMouseWheel", function(self, delta)
        local cards = U.dungeonGuidePool and U.dungeonGuidePool.card
        for i = 1, #(cards or {}) do
            local c = cards[i]
            if c and c.inner and c.body and c:IsShown() and c:IsMouseOver() then
                local maxScroll = math.max(0, (c.body:GetHeight() or 0) - (c.inner:GetHeight() or 0))
                local cur = c.inner:GetVerticalScroll()
                if type(cur) ~= "number" then cur = 0 end
                c.inner:SetVerticalScroll(math.max(0, math.min(maxScroll, cur - delta * 48)))
                if DG.guideBarSync then DG.guideBarSync() end
                return
            end
        end
        DG.WheelScroll(self, U.dungeonGuideChild, delta)
    end)
    gscroll:Hide()
    gscroll:HookScript("OnShow", function() DG.CullGuideCards() end)
    U.dungeonGuideScroll = gscroll
    U.dungeonGuideChild = gchild
    U.dungeonGuidePool = { card = {} }
    U.dungeonGMask = DG.DetailTopMask(DG.GUIDE_TOP_Y)
    DG.RaiseDetailChrome()

end

function DG.EnsureMapPage()
    if U.mapPageBuilt then return end
    local detail, hero = U.dungeonDetail, U.dungeonDetailHero
    if not (detail and hero) then return end
    U.mapPageBuilt = true
    if ns.MapModule then
        U.dungeonMapFrame = ns.MapModule.Build(detail, hero)
    end

end

function DG.EnsureDetailBuilt()
    if U.detailBuilt then return end
    local detail = U.dungeonDetail
    local listScroll = U.dungeonListScroll
    if not (detail and listScroll) then return end
    U.detailBuilt = true
    local hero = CreateFrame("Frame", nil, detail)
    hero:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
    hero:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, 0)
    hero:SetHeight(DG.HERO_H)
    hero.art = hero:CreateTexture(nil, "BACKGROUND")
    hero.art:SetAllPoints()
    hero.fade = {}
    for i = 1, #DG.HERO_FADE do
        local seg = DG.HERO_FADE[i]
        local t = hero:CreateTexture(nil, "ARTWORK")
        t:SetTexture("Interface/Buttons/WHITE8X8")
        local a1, a2 = seg[3], seg[4]
        if DG.HERO_FADE_REVERSED then a1, a2 = a2, a1 end
        t:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, a1), CreateColor(0, 0, 0, a2))
        hero.fade[i] = t
    end
    local function LayoutHeroFade()
        local w = (hero.GetWidth and hero:GetWidth()) or 0
        if type(w) ~= "number" or w <= 0 then return end
        for i = 1, #DG.HERO_FADE do
            local seg = DG.HERO_FADE[i]
            local t = hero.fade[i]
            if t then
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", hero, "TOPLEFT", math.floor(w * seg[1] + 0.5), 0)
                t:SetPoint("BOTTOMRIGHT", hero, "BOTTOMLEFT", math.floor(w * seg[2] + 0.5), 0)
            end
        end
    end
    hero.LayoutFade = LayoutHeroFade
    LayoutHeroFade()
    hero:HookScript("OnSizeChanged", LayoutHeroFade)
    local heroPlate = hero:CreateTexture(nil, "ARTWORK")
    heroPlate:SetPoint("BOTTOMLEFT", hero, "BOTTOMLEFT", 0, 0)
    heroPlate:SetPoint("BOTTOMRIGHT", hero, "BOTTOMRIGHT", 0, 0)
    heroPlate:SetHeight(DG.HERO_PLATE_H)
    heroPlate:SetTexture("Interface/Buttons/WHITE8X8")
    heroPlate:SetGradient("VERTICAL", CreateColor(0, 0, 0, 1.00), CreateColor(0, 0, 0, 0))
    U.dungeonDetailHero = hero
    U.dungeonDetailBase = hero:GetFrameLevel()

    local back = NewButton(detail, L["副本"], 76, 24, 14)
    back:SetFrameLevel(hero:GetFrameLevel() + 1)
    back:SetPoint("TOPLEFT", detail, "TOPLEFT", 8, -8)
    back:SetScript("OnClick", function()
        if U.dungeonDetailCur and U.dungeonDetailCur.raid and U.SwitchSub then
            U:SwitchSub("Raids")
            ns.PlaySound(1)
            return
        end
        detail:Hide()
        listScroll:Show()
        if U.dungeonListCard then U.dungeonListCard:Show() end
        DG.ListFadesVisible(true)
        DG.CullListRows()
        ns.PlaySound(1)
    end)
    local bicon = back:CreateTexture(nil, "OVERLAY")
    bicon:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\BackChevron.tga")
    bicon:SetSize(16, 16)
    bicon:SetPoint("LEFT", back, "LEFT", 7, 0)
    back.__backIcon = bicon
    local bfs = back:GetFontString()
    if bfs then
        bfs:ClearAllPoints()
        bfs:SetPoint("LEFT", 28, 0)
        bfs:SetJustifyH("LEFT")
    end
    U.dungeonBack = back
    U.dungeonDetailTitle = MakeFS(hero, 16, C_WHITE, "LEFT")
    U.dungeonDetailTitle:SetShadowColor(0, 0, 0, 1)
    U.dungeonDetailTitle:SetShadowOffset(1, -1)
    U.dungeonDetailTitle:SetPoint("TOPLEFT", hero, "TOPLEFT", 12, -DG.HERO_TITLE_Y)
    if skin then skin.Register(U.dungeonDetailTitle, "title") end
    U.dungeonDetailTitle:EnableMouse(true)
    U.dungeonDetailTitle:SetScript("OnMouseUp", function()
        local dd = U.dungeonDetailCur
        if dd then DG.MarkEntrance(dd.id) end
    end)
    U.dungeonDetailTitle:SetScript("OnEnter", function(self) DG.ShowEntranceTip(self) end)
    U.dungeonDetailTitle:SetScript("OnLeave", function() GameTooltip:Hide() end)
    U.dungeonEntChips = {}
    U.dungeonDetailMeta = MakeFS(hero, 14, C_GREY, "LEFT")
    U.dungeonDetailMeta:SetShadowColor(0, 0, 0, 1)
    U.dungeonDetailMeta:SetShadowOffset(1, -1)
    U.dungeonDetailMeta:SetPoint("TOPLEFT", hero, "TOPLEFT", 12, -DG.HERO_META_Y)
    U.dungeonDetailMeta:Hide()
    U.dungeonDetailTipZone = CreateFrame("Frame", nil, detail)
    U.dungeonDetailTipZone:SetPoint("TOPLEFT", detail, "TOPLEFT", 10, -DG.HERO_TITLE_Y + 4)
    U.dungeonDetailTipZone:SetPoint("TOPRIGHT", detail, "TOPRIGHT", 0, -DG.HERO_TITLE_Y + 4)
    U.dungeonDetailTipZone:SetHeight(36)
    U.dungeonDetailTipZone:EnableMouse(true)

    local dscroll = CreateFrame("ScrollFrame", nil, detail)
    if dscroll.SetClipsChildren then dscroll:SetClipsChildren(true) end
    dscroll:SetFrameLevel(U.dungeonDetailBase + 1)
    dscroll:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -DG.SCROLL_Y)
    dscroll:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", 0, 0)
    local dchild = CreateFrame("Frame", nil, dscroll)
    dchild:SetSize(DG.CHILD_W, 10)
    dscroll:SetScrollChild(dchild)
    dscroll:EnableMouseWheel(true)
    dscroll:SetScript("OnMouseWheel", function(self, delta)
        DG.WheelScroll(self, U.dungeonDetailChild, delta)
    end)
    dscroll:SetScript("OnVerticalScroll", function() DG.SyncLootBar() DG.CullLootCards() end)
    U.dungeonDetailScroll = dscroll
    U.dungeonDetailBar = nil
    U.dungeonDetailChild = dchild
    U.dungeonDetailPool = { hdr = {}, item = {} }
    DG.EnsureLootBar()
    U.dungeonDetailNote = MakeFS(dchild, 14, C_GREY, "LEFT")
    dscroll:HookScript("OnShow", function() DG.CullLootCards() end)
    U.dungeonLMask = DG.DetailTopMask(DG.SCROLL_Y)
    DG.RaiseDetailChrome()

    local rov = CreateFrame("Frame", nil, detail, "BackdropTemplate")
    rov:SetSize(DG.REAL_PANEL_W, DG.REAL_H)
    rov:SetPoint("TOPRIGHT", detail, "TOPRIGHT", -8, -8)
    rov:SetFrameLevel((U.dungeonDetailBase or 1) + 3)
    rov.bg = CreateFrame("Frame", nil, rov)
    rov.bg:SetAllPoints(rov)
    DG.PaintRealBgGrad(rov.bg, 12)
    rov.stats = {}
    for i = 1, 3 do
        rov.stats[i] = DG.NewStatChip(rov)
    end
    rov.avs = {}
    for i = 1, 16 do
        rov.avs[i] = DG.NewRealAvatar(rov)
    end
    rov.btn = NewButton(rov, L["雷亚尔进度"], 150, 22, 14)
    rov.btn:SetScript("OnClick", function()
        local db = DB()
        db.realCollapsed = not (db.realCollapsed == true)
        if U.dungeonDetailCur then DG.PaintRealOverview(U.dungeonDetailCur) end
        if ns.PlaySound then ns.PlaySound(1) end
    end)
    rov:SetScript("OnUpdate", function(self, el)
        local avs = self.avs
        if not avs then return end
        local t = GetTime and GetTime() or 0
        local k = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 6))
        for i = 1, #avs do
            local av = avs[i]
            if av:IsShown() then
                if av.__state == "killed" then
                    av.ring:SetAlpha(k)
                    if av.legacyRing then av.legacyRing:SetAlpha(k) end
                    av.base:SetAlpha(k)
                    av.face:SetAlpha(k)
                else
                    if av.ring:GetAlpha() ~= 1 then av.ring:SetAlpha(1) end
                    if av.legacyRing and av.legacyRing:GetAlpha() ~= 1 then av.legacyRing:SetAlpha(1) end
                    if av.base:GetAlpha() ~= 1 then av.base:SetAlpha(1) end
                    if av.face:GetAlpha() ~= 1 then av.face:SetAlpha(1) end
                end
            end
        end
    end)
    rov:Hide()
    U.dungeonRealOv = rov

    U.dungeonTabBtns = {}
    U.dungeonFilterBtns = {}
    U.dungeonLootViewBtns = {}
    DG.PushStep(DG.BuildDetailTabs)
    DG.PushStep(DG.BuildDetailChips)
    DG.PushStep(DG.BuildDetailFilterRow)
    DG.PushStep(DG.BuildDetailLootView)
    DG.PushStep(DG.EnsureQuestLane)
    DG.PushStep(DG.EnsureGuideLane)
    DG.RunSteps()
end

local function ChipTextFor(chip, label, maxw)
    local room = maxw - DG.ENT_CHIP_ICONW - DG.ENT_CHIP_TXTPAD - 4
    if room < 20 then room = 20 end
    local nm = DG.ClipTo(chip, label, room)
    if nm ~= label then
        if nm == "" then nm = "…" else nm = nm .. "…" end
    end
    return nm
end

local function ChipMeasure(chip, label)
    chip:SetSize(DG.ENT_CHIP_MAXW, DG.ENT_CHIP_H)
    chip:SetText(label)
    local fs = chip:GetFontString()
    local tw = (fs and FSW(fs)) or 0
    if type(tw) ~= "number" then tw = 0 end
    return DG.ENT_CHIP_ICONW + tw + DG.ENT_CHIP_TXTPAD
end

local function ChipResize(chip, w)
    if w < DG.ENT_CHIP_MINW then w = DG.ENT_CHIP_MINW end
    if w > DG.ENT_CHIP_MAXW then w = DG.ENT_CHIP_MAXW end
    chip:SetSize(w, DG.ENT_CHIP_H)
    return w
end

function DG.PaintEntChips(d)
    local chips = U.dungeonEntChips
    if not (d and chips) then return end
    local pts = DG.EntrancePoints(d.id)
    local n = pts and #pts or 0
    local hero = U.dungeonDetailHero
    local title = U.dungeonDetailTitle
    local heroW = (hero and hero.GetWidth and hero:GetWidth()) or 0
    local titleW = FSW(title)
    local rightLimit = 0
    if type(heroW) == "number" and heroW > 0 then rightLimit = heroW - 12 end
    local used = 12 + (type(titleW) == "number" and titleW or 0) + DG.ENT_CHIP_LEAD
    for ci = 1, #chips do
        local chip = chips[ci]
        if ci <= n then
            local p = pts[ci]
            local label = p.label or L["入口"]
            local w = ChipMeasure(chip, label)
            if w > DG.ENT_CHIP_MAXW then
                chip:SetText(ChipTextFor(chip, label, DG.ENT_CHIP_MAXW))
                w = DG.ENT_CHIP_MAXW
            end
            if rightLimit > 0 and used + w > rightLimit then
                local avail = rightLimit - used
                if avail >= DG.ENT_CHIP_MINW and avail < w then
                    chip:SetText(ChipTextFor(chip, label, avail))
                    w = avail
                end
            end
            w = ChipResize(chip, w)
            chip:ClearAllPoints()
            if ci == 1 then
                chip:SetPoint("LEFT", title, "RIGHT", DG.ENT_CHIP_LEAD, 0)
            else
                chip:SetPoint("LEFT", chips[ci - 1], "RIGHT", DG.ENT_CHIP_GAP, 0)
            end
            used = used + w + DG.ENT_CHIP_GAP
            chip:Show()
        else
            chip:Hide()
        end
    end
end

function DG.RefreshFilterRow()
    local cur = U.dungeonTab or "loot"
    if cur == "guide" or cur == "map" then
        for i = 1, #(U.dungeonFilterBtns or {}) do U.dungeonFilterBtns[i]:Hide() end
        return
    end
    if cur == "quest" then DG.EnsureQuestLane() end
    DG.__chromeOnly = true
    local ok, err = pcall(function()
        if cur == "quest" then U:RenderDungeonQuests() else U:RenderDungeonLoot() end
    end)
    DG.__chromeOnly = nil
    if not ok then
        print((_G.DF_NS.VisualComp.Code("ff5040") .. ns.TR("[无限副本手册] 分帧构建出错（已跳过该块）：|r")) .. tostring(err))
    end
end

function DG.ApplyDetailChrome(cur)
    cur = cur or U.dungeonTab or "loot"
    DG.RaiseDetailChrome()
    local isQuest = (cur == "quest")
    local isGuide = (cur == "guide")
    local isMap   = (cur == "map")
    local native  = (skin and skin.IsActive()) and true or false
    if #(U.dungeonLootViewBtns or {}) > 0 then
        if cur == "loot" then U:RefreshLootViewBtns() end
        for i = 1, #U.dungeonLootViewBtns do
            U.dungeonLootViewBtns[i]:SetShown(cur == "loot")
        end
    end
    if U.dungeonLootBossDd then
        U.dungeonLootBossDd:SetShown(cur == "loot")
    end
    if U.dungeonLootEquipBtn then
        U.dungeonLootEquipBtn:SetShown(cur == "loot")
        if cur == "loot" and ns.hui and ns.hui.SetButtonSelected then
            ns.hui.SetButtonSelected(U.dungeonLootEquipBtn, U.lootEquipOnly and true or false)
        end
    end
    if isGuide or isMap then
        for i = 1, #(U.dungeonFilterBtns or {}) do
            U.dungeonFilterBtns[i]:Hide()
        end
    end
    for i = 1, #(U.dungeonFilterBtns or {}) do
        local bt = U.dungeonFilterBtns[i]
        if bt and bt.__em then
            if isQuest and (i == 1 or i == 2) then
                local tex = DG.Q_FAC_ICON[(i == 1) and "A" or "H"]
                if tex then
                    bt.__em:SetTexture(tex)
                    bt.__em:Show()
                else
                    bt.__em:Hide()
                end
            else
                bt.__em:Hide()
            end
        end
    end
    if isQuest and U.dungeonQPlateL then
        local plateL = U.dungeonQPlateL
        for i = 1, #(U.dungeonFilterBtns or {}) do
            local bt = U.dungeonFilterBtns[i]
            if bt then
                local gap = native and 4 or 8
                local bx = DG.Q_PAD + (native and 12 or 0)
                for k = 1, i - 1 do bx = bx + ((k <= 2) and 84 or 42) + gap end
                bt:ClearAllPoints()
                bt:SetPoint("TOPLEFT", plateL, "TOPLEFT", bx, -DG.Q_PAD)
                bt:SetWidth((i <= 2) and 84 or 42)
                bt:SetFrameLevel(plateL:GetFrameLevel() + 5)
            end
        end
    elseif U.dungeonDetail then
        for i = 1, #(U.dungeonFilterBtns or {}) do
            local bt = U.dungeonFilterBtns[i]
            if bt then
                local bx = (cur == "loot" and i == 1) and 0 or DG.GUTTER + (i - 1) * 100
                bt:ClearAllPoints()
                bt:SetPoint("TOPLEFT", U.dungeonDetail, "TOPLEFT", bx, -DG.FILTER_Y)
                if not (cur == "loot" and i == 1) then bt:SetWidth(92) end
            end
        end
    end
    if U.dungeonQDoneTg then
        local tg = U.dungeonQDoneTg
        if isQuest and U.dungeonQPlateL then
            local plateL = U.dungeonQPlateL
            tg:ClearAllPoints()
            tg:SetPoint("TOPRIGHT", plateL, "TOPRIGHT", -DG.Q_PAD - (native and 12 or 0), -DG.Q_PAD - 2)
            tg:SetFrameLevel(plateL:GetFrameLevel() + 5)
            tg:Show()
        else
            tg:Hide()
        end
    end
    if U.dungeonQuestPinTg then
        local tg = U.dungeonQuestPinTg
        if isQuest and U.dungeonQDoneTg then
            tg:ClearAllPoints()
            tg:SetPoint("RIGHT", U.dungeonQDoneTg.label, "LEFT", -(native and 4 or 8), 0)
            tg:SetFrameLevel(U.dungeonQDoneTg:GetFrameLevel())
            tg:Show()
        else
            tg:Hide()
        end
    end
    if U.dungeonQuestPinCfg then
        local bt = U.dungeonQuestPinCfg
        if isQuest and U.dungeonQuestPinTg then
            bt:ClearAllPoints()
            bt:SetPoint("RIGHT", U.dungeonQuestPinTg.label, "LEFT", -(native and 4 or 6), 0)
            bt:SetFrameLevel(U.dungeonQuestPinTg:GetFrameLevel())
            bt:Show()
        else
            bt:Hide()
        end
    end
    for key, bt in pairs(U.dungeonTabBtns or {}) do
        local sel = (key == cur)
        ns.hui.SetButtonSelected(bt, sel)
    end
end

function DG.BuildDetailTabs()
    local detail, hero = U.dungeonDetail, U.dungeonDetailHero
    if not (detail and hero) then return end
    if next(U.dungeonTabBtns or {}) then return end
    local tabs = { { key = "loot", text = L["掉落"] }, { key = "quest", text = L["任务"] }, { key = "guide", text = L["攻略"] }, { key = "map", text = L["地图"] } }
    for i, def in ipairs(tabs) do
        local bt = NewButton(detail, def.text, 70, 24, 14)
        if skin then skin.Register(bt, "tab") end
        bt:SetFrameLevel(hero:GetFrameLevel() + 1)
        bt:SetPoint("TOPRIGHT", detail, "TOPRIGHT", -8 - (i - 1) * 78, -(DG.HERO_META_Y - 12))
        bt:SetScript("OnClick", function()
            U:SetDungeonTab(def.key)
        end)
        U.dungeonTabBtns[def.key] = bt
    end
    DG.ApplyDetailChrome(U.dungeonTab or "loot")
end

function DG.BuildDetailChips()
    local detail, hero = U.dungeonDetail, U.dungeonDetailHero
    if not (detail and hero) then return end
    if next(U.dungeonEntChips or {}) then return end
    for i = 1, 3 do
        local chip = NewButton(detail, "", DG.ENT_CHIP_MINW, DG.ENT_CHIP_H, 14)
        AddBtnIcon(chip, "EntryPin", 14, 5)
        chip:SetFrameLevel(hero:GetFrameLevel() + 1)
        chip.__entIdx = i
        chip:SetScript("OnClick", function(self)
            local dd = U.dungeonDetailCur
            if dd then DG.MarkEntranceAt(dd.id, self.__entIdx) end
        end)
        chip:SetScript("OnEnter", function(self) DG.ShowEntrancePointTip(self, self.__entIdx) end)
        chip:SetScript("OnLeave", function() GameTooltip:Hide() end)
        chip:Hide()
        U.dungeonEntChips[i] = chip
    end
    DG.PaintEntChips(U.dungeonDetailCur)
end

function DG.BuildDetailFilterRow()
    local detail, hero = U.dungeonDetail, U.dungeonDetailHero
    if not (detail and hero) then return end
    if next(U.dungeonFilterBtns or {}) then return end
    for i = 1, DG.FILTER_MAX do
        local bt = NewButton(detail, "", 92, 24, 14)
        bt:SetPushedTextOffset(0, 0)
        bt:SetPoint("TOPLEFT", detail, "TOPLEFT", DG.GUTTER + (i - 1) * 100, -DG.FILTER_Y)
        bt.__mode, bt.__key = "loot", "all"
        local em = bt:CreateTexture(nil, "OVERLAY")
        em:SetSize(16, 16)
        em:SetPoint("LEFT", bt, "LEFT", 7, 0)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(em) end
        em:Hide()
        bt.__em = em
        bt:SetScript("OnClick", function()
            if bt.__mode == "loot" and bt.__key == "__typeMenu" then
                DG.OpenLootTypeMenu(bt)
            elseif bt.__mode == "quest" then
                if bt.__key == "A" or bt.__key == "H" then
                    U:SetQuestSide(bt.__key)
                elseif bt.__key == "qov" then
                    U.dungeonQView = "overview"
                    U:RenderDungeonQuests()
                elseif bt.__key == "qlist" then
                    U.dungeonQView = "list"
                    U:RenderDungeonQuests()
                else
                    U:SetQuestFilter(bt.__key)
                end
            else
                U:SetDungeonFilter(bt.__key)
            end
            ns.PlaySound(1)
        end)
        U.dungeonFilterBtns[i] = bt
    end
    if not U.dungeonQDoneTg then
        local tg = CreateFrame("CheckButton", nil, detail)
        tg:SetSize(36, 20)
        tg:EnableMouse(true)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
        tg.label = MakeFS(tg, 14, C_TEXT, "RIGHT")
        tg.label:SetPoint("RIGHT", tg, "LEFT", -6, 0)
        tg.label:SetText(L["已完成"])
        tg:SetHitRectInsets(-(FSW(tg.label, 60) + 6), 0, 0, 0)
        tg:Hide()
        tg:SetScript("OnClick", function(self)
            U:SetQuestShowDone(self:GetChecked() and true or false)
        end)
        U.dungeonQDoneTg = tg
    end
    if not U.dungeonQuestPinTg then
        local tg = CreateFrame("CheckButton", nil, detail)
        tg:SetSize(36, 20)
        tg:EnableMouse(true)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(tg) end
        tg.label = MakeFS(tg, 14, C_TEXT, "RIGHT")
        tg.label:SetPoint("RIGHT", tg, "LEFT", -6, 0)
        tg.label:SetText(L["地图图钉"])
        tg:SetHitRectInsets(-(FSW(tg.label, 60) + 6), 0, 0, 0)
        tg:SetChecked(DB().mapQuestPins ~= false)
        tg:SetScript("OnClick", function(self)
            local s = DB()
            s.mapQuestPins = self:GetChecked() and true or false
            self:SetChecked(s.mapQuestPins ~= false)
            if ns.MapModule and ns.MapModule.SyncPins then ns.MapModule.SyncPins() end
            if ns.MapModule and ns.MapModule.SyncWorldQuestPins then ns.MapModule.SyncWorldQuestPins() end
        end)
        tg:Hide()
        U.dungeonQuestPinTg = tg
    end
    if not U.dungeonQuestPinCfg then
        local bt = CreateFrame("Button", nil, detail)
        bt:SetSize(16, 16)
        bt:EnableMouse(true)
        bt.tex = bt:CreateTexture(nil, "ARTWORK")
        bt.tex:SetSize(14, 14)
        bt.tex:SetPoint("CENTER")
        bt.tex:SetTexture(ns.SET_ICON or "Interface\\AddOns\\DungeonsForever\\Media\\textures\\DF_Settings")
        bt.SyncIconState = function(self)
            local open = (ns.MapModule and ns.MapModule.QuestPinPanel and ns.MapModule.QuestPinPanel()) and true or false
            if open then
                self.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
            elseif self.hot then
                self.tex:SetVertexColor(1, 1, 1)
            else
                self.tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.62, 0.62, 0.62))
            end
        end
        bt:SetScript("OnEnter", function(self)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(L["任务设置"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
                GameTooltip:Show()
            end
            self.hot = true
            self:SyncIconState()
        end)
        bt:SetScript("OnLeave", function(self)
            if GameTooltip then GameTooltip:Hide() end
            self.hot = nil
            self:SyncIconState()
        end)
        bt:SetScript("OnClick", function()
            ns.PlaySound(1)
            if ns.MapModule and ns.MapModule.ToggleQuestPinPanel then
                ns.MapModule.ToggleQuestPinPanel()
            end
            if U.dungeonQuestPinCfg then U.dungeonQuestPinCfg:SyncIconState() end
        end)
        bt:Hide()
        U.dungeonQuestPinCfg = bt
    end
    DG.RefreshFilterRow()
    DG.ApplyDetailChrome(U.dungeonTab or "loot")
end

function DG.BuildDetailLootView()
    local detail = U.dungeonDetail
    if not detail then return end
    if next(U.dungeonLootViewBtns or {}) then return end

    for vi = 1, 2 do
        local vk = (vi == 1) and "list" or "card"
        local bt = NewButton(detail, (vk == "list") and L["列表"] or L["卡片"],
                             DG.LOOT_VIEW_W, 24, 14)
        bt:SetPoint("TOPLEFT", detail, "TOPLEFT",
                    DG.LOOT_VIEW_X + (vi - 1) * (DG.LOOT_VIEW_W + DG.LOOT_VIEW_GAP), -DG.FILTER_Y)
        bt.__lootView = vk
        bt.__mode = "lootview"
        if skin then skin.Register(bt, "tab") end
        bt:SetScript("OnClick", function() U:SetLootView(vk) end)
        U.dungeonLootViewBtns[vi] = bt
    end
    if not U.dungeonLootEquipBtn then
        local eq = NewButton(detail, L["只显示装备"], DG.LOOT_EQUIP_W, 24, 14)
        eq:SetPoint("TOPLEFT", detail, "TOPLEFT",
                    DG.LOOT_VIEW_X + 2 * (DG.LOOT_VIEW_W + DG.LOOT_VIEW_GAP), -DG.FILTER_Y)
        eq.__mode = "lootview"
        eq:SetScript("OnClick", function() U:SetLootEquipOnly(not U.lootEquipOnly) end)
        U.dungeonLootEquipBtn = eq
    end
    if not U.dungeonLootBossDd then
        local dd = NewButton(detail, "", DG.LOOT_BOSS_W, 24, 14)
        if skin then skin.Dropdown(dd) end
        dd:SetPoint("TOPLEFT", detail, "TOPLEFT", DG.LOOT_BOSS_X, -DG.FILTER_Y)
        dd:SetScript("OnClick", function() DG.OpenLootBossMenu(dd) end)
        U.dungeonLootBossDd = dd
    end
    DG.ApplyLootDropdownChrome()
    DG.ApplyDetailChrome(U.dungeonTab or "loot")
end

function DG.EnsureOverviewBuilt()
    if U.overviewBuilt then return end
    if not U.dungeonOverviewChild then return end
    U.overviewBuilt = true
    DG.BuildDungeonOverview()
end

function DG.PaintCurrentLevel()
    local ov, line, tag = U.dungeonCurOverlay, U.dungeonCurLine, U.dungeonCurTag
    if not (ov and line and tag) then return end
    local lv = UnitLevel("player") or 0
    if lv < DG.LO or lv > DG.HI then
        ov:Hide()
        return
    end
    ov:Show()
    local mx = DG.X(lv)
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", ov, "TOPLEFT", mx, -(U.dungeonGridTop or 0))
    tag:ClearAllPoints()
    tag:SetPoint("CENTER", ov, "TOPLEFT", mx, -(DG.CUR_H / 2))
    tag:SetText(format(L["当前等级 %d"], lv))
end

function DG.BuildDungeonOverview()
    local data = ns.DungeonData
    local child = U.dungeonOverviewChild
    if not (child and data and data.dungeons) then return end

    local places, lanes = DG.Pack(data.dungeons)

    local yRow = DG.CUR_H + DG.TICK_H + 4
    local totalH = yRow + lanes * DG.LANE_H + DG.BOT_PAD
    child:SetHeight(totalH)

    local gridTop = DG.CUR_H + DG.TICK_H - 4
    U.dungeonGridTop = gridTop
    for _, lv in ipairs(DG.TICKS) do
        local gx = DG.X(lv)
        local ln = child:CreateTexture(nil, "BACKGROUND")
        ln:SetWidth(1)
        ln:SetHeight(totalH - gridTop)
        ln:SetPoint("TOPLEFT", child, "TOPLEFT", gx, -gridTop)
        ln:SetColorTexture(1, 1, 1, 0.06)
        local fs = MakeFS(child, 14, C_GREY, "CENTER")
        fs:SetPoint("CENTER", child, "TOPLEFT", gx, -(DG.CUR_H + DG.TICK_H / 2))
        fs:SetText(tostring(lv))
    end

    local function drawBar(p)
        local d = p.d
        local bar = CreateFrame("Button", nil, child, "BackdropTemplate")
        bar:SetSize(p.x2 - p.x1, DG.BAR_H)
        bar:SetPoint("TOPLEFT", child, "TOPLEFT", p.x1, -(yRow + (p.lane - 1) * DG.LANE_H))
        bar:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        bar:SetBackdropColor(0, 0, 0, 0)
        local edge = d.isNew and DG.NEW_EDGE or DG.OLD_EDGE
        bar:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(edge[1], edge[2], edge[3], 0.90))

        local art = bar:CreateTexture(nil, "BACKGROUND")
        art:SetAllPoints()
        DG.PaintArt(art, d, "wide")
        local dim = bar:CreateTexture(nil, "ARTWORK")
        dim:SetAllPoints()
        dim:SetColorTexture(0, 0, 0, d.isNew and 0.42 or 0.52)

        local nm = MakeFS(bar, 14, C_WHITE, "LEFT")
        nm:SetPoint("TOPLEFT", bar, "TOPLEFT", 7, -4)
        nm:SetWordWrap(false)
        nm:SetText(d.name)
        local barW = p.x2 - p.x1
        local nameW = FSW(nm)
        if type(nameW) ~= "number" or nameW <= 0 then nameW = (#d.name / 3) * 12 end
        if not d.isNew then
            nm:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
        else
            local badge = MakeFS(bar, 14, { 0.42, 0.94, 0.62 }, "LEFT")
            badge:SetText(L["新"])
            if nameW + 14 <= barW - 14 then
                badge:SetPoint("LEFT", nm, "RIGHT", 4, 0)
            else
                nm:SetPoint("RIGHT", bar, "RIGHT", -18, 0)
                badge:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
            end
        end
        local bossList = ns.MapModule and ns.MapModule.BossesFor and ns.MapModule.BossesFor(d.id)
        local bossNum = (bossList and #bossList > 0) and #bossList or d.bossCount
        local lv = MakeFS(bar, 14, C_GREY, "LEFT")
        lv:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 7, 4)
        lv:SetText(d.levelMin .. "–" .. d.levelMax .. (bossNum and (" · BOSS " .. bossNum) or ""))

        SetTip(bar, d.name .. "  " .. d.nameEn .. "\n" ..
            format(L["等级 %d–%d · %s"], d.levelMin, d.levelMax, d.zone or L["位置未知"]))
        bar:SetScript("OnClick", function()
            U:SetDungeonView("list")
            U:ShowDungeonDetail(d)
            ns.PlaySound(1)
        end)
    end

    for _, p in ipairs(places) do drawBar(p) end

    local ov = CreateFrame("Frame", nil, child)
    ov:SetAllPoints(child)
    ov:EnableMouse(false)
    ov:SetFrameLevel((child:GetFrameLevel() or 1) + 30)
    U.dungeonCurOverlay = ov
    U.dungeonCurLine = ov:CreateTexture(nil, "ARTWORK")
    U.dungeonCurLine:SetWidth(1)
    U.dungeonCurLine:SetHeight(totalH - gridTop)
    U.dungeonCurLine:SetColorTexture(_G.DF_NS.VisualComp.RGB(C_GOLD[1], C_GOLD[2], C_GOLD[3], 0.60))
    U.dungeonCurTag = MakeFS(ov, 14, C_GOLD, "CENTER")
    DG.PaintCurrentLevel()
end

function U:SetDungeonView(view)
    local v = (view == "overview") and "overview" or "list"
    local changed = (v ~= U.dungeonView)
    U.dungeonView = v
    DB().dungeonView = v
    if changed and U.dungeonDetail then U.dungeonDetail:Hide() end
    U:UpdateDungeons()
end

function U:UpdateDungeons()
    if not U.dungeonBuilt then return end
    local view = "list"
    local lv = UnitLevel("player") or 0
    local isOverview = (view == "overview")
    if isOverview then DG.EnsureOverviewBuilt() end
    if U.dungeonOverviewScroll then U.dungeonOverviewScroll:SetShown(isOverview) end
    if isOverview then
        DG.PaintCurrentLevel()
        if U.dungeonListScroll then U.dungeonListScroll:Hide() end
        if U.dungeonListCard then U.dungeonListCard:Hide() end
        DG.ListFadesVisible(false)
        if U.dungeonDetail then U.dungeonDetail:Hide() end
    else
        local detailOpen = (U.dungeonDetail and U.dungeonDetail:IsShown()) or false
        if U.dungeonListCard then U.dungeonListCard:SetShown(not detailOpen) end
        if U.dungeonListScroll then
            U.dungeonListScroll:SetShown(not detailOpen)
            DG.ListFadesVisible(not detailOpen)
            if (U.dungeonListLevel or -1) ~= lv then
                DG.BuildList()
            end
            U.dungeonListScroll:SetVerticalScroll(0)
            DG.CullListRows()
        end
    end
end

DG.LOOT_COLS = 4
DG.LOOT_GAP_X = 8
DG.LOOT_GAP_Y = 8
DG.LOOT_CARD_H = 44
DG.LOOT_PAD_X = 6
DG.LOOT_ICON = 32
DG.LOOT_ICON_GAP = 5
DG.LOOT_TEXT_R = 30
DG.LOOT_TAG_W = 50
DG.LOOT_FS_NAME = 14
DG.LOOT_FS_META = 14
DG.LOOT_FS_SUB = 12
DG.LOOT_FS_TAG = 14
DG.LOOT_FS_HDR = 14
DG.LOOT_HDR_H = 24
DG.LOOT_GRP_GAP = 8
DG.LOOT_CARD_BG, DG.LOOT_CARD_EDGE = 0.03, 0.05
DG.LOOT_CARD_BG_HOVER, DG.LOOT_CARD_EDGE_HOVER = 0.09, 0.18
DG.LOOT_ROW_HOVER = 0.06
DG.LOOT_CARD_W = math.floor((DG.CHILD_W - (DG.LOOT_COLS - 1) * DG.LOOT_GAP_X) / DG.LOOT_COLS)

DG.LOOT_VIEW_W = 60
DG.LOOT_VIEW_GAP = 8
DG.LOOT_EQUIP_W = 96
DG.LOOT_BOSS_W = 150
DG.LOOT_BOSS_X = DG.LOOT_BOSS_W + DG.GUTTER
DG.LOOT_VIEW_X = DG.LOOT_BOSS_X + DG.LOOT_BOSS_W + DG.GUTTER
DG.LOOT_DD_TEXT_W = 140
DG.LOOT_CARD_PAD = 6
DG.LOOT_CARD_ARROW = 14
DG.LOOT_CARD_ROW_GAP = 4
DG.LOOT_CARD_NAME_R = 52
DG.LOOT_CARD_HDR_H = DG.LOOT_HDR_H
DG.LOOT_CARD_MIN_H = DG.LOOT_CARD_HDR_H + DG.LOOT_CARD_PAD
DG.LOOT_CARD_ITEMS_MAX = 8

DG.LOOT_TRASH = "__trash"
DG.LOOT_TRASH_LABEL = L["小怪"]

DG.LOOT_COLS3 = 3
DG.LOOT_MODEL_W = 160
DG.LOOT_MODEL_H = 256
DG.LOOT_CARD_W3 = math.floor((DG.CHILD_W - DG.LOOT_MODEL_W - DG.LOOT_COLS3 * DG.LOOT_GAP_X) / DG.LOOT_COLS3)
DG.LOOT_MODEL_X = DG.CHILD_W - DG.LOOT_MODEL_W

DG.LOOT_SIDE_W = DG.LOOT_CARD_W
DG.LOOT_SIDE_GAP = DG.LOOT_GAP_X
DG.LOOT_SIDE_X = DG.LOOT_SIDE_W + DG.LOOT_SIDE_GAP
DG.LOOT_COLS_LIST = 3
DG.LOOT_SIDE_ROW_H = 38
DG.LOOT_SIDE_ROW_GAP = 3
DG.LOOT_SIDE_MAX = 40

DG.GUIDE_COLS, DG.GUIDE_GAP_X, DG.GUIDE_GAP_Y = 2, 8, 8
DG.GUIDE_PAD, DG.GUIDE_HDR_H = 10, 26
DG.GUIDE_SIDE = 0
DG.GUIDE_GRID_W = CONTENT_W - PAGE_INSET * 2 - DG.GUIDE_SIDE * 2
DG.GUIDE_CARD_W = math.floor((DG.GUIDE_GRID_W - (DG.GUIDE_COLS - 1) * DG.GUIDE_GAP_X) / DG.GUIDE_COLS)
DG.GUIDE_ACCENT = {
    { 0.42, 0.72, 0.94 },
    { 0.19, 0.62, 0.47 },
    { 0.85, 0.65, 0.13 },
    { 0.78, 0.45, 0.42 },
}
DG.FILTERS = { "all", "weapon", "armor", "quest", "new" }
DG.FILTER_LABEL = {
    all = L["全部"], weapon = L["武器"], armor = L["护甲"],
    quest = L["任务物品"], new = L["仅新增"],
}
DG.FILTER_MAX = 5

DG.QUALTAB = {
    { 0.62, 0.62, 0.62 },
    { 1.00, 1.00, 1.00 },
    { 0.12, 1.00, 0.00 },
    { 0.00, 0.44, 0.87 },
    { 0.64, 0.21, 0.93 },
    { 1.00, 0.50, 0.00 },
}
function DG.QColor(q)
    local t = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q or 1]
    if t and t.r then return t.r, t.g, t.b end
    local d = DG.QUALTAB[(q or 1) + 1] or DG.QUALTAB[1]
    return d[1], d[2], d[3]
end
function DG.ItemInfo(id)
    if id == nil then return nil end
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) ~= "function" then return nil end
    return fn(id)
end
function DG.ItemInfoInstant(id)
    if id == nil then return nil end
    local fn = GetItemInfoInstant or (C_Item and C_Item.GetItemInfoInstant)
    if type(fn) ~= "function" then return nil end
    return fn(id)
end
function DG.ItemApiName()
    if type(GetItemInfo) == "function" then return "GetItemInfo（全局）" end
    if C_Item and type(C_Item.GetItemInfo) == "function" then return "C_Item.GetItemInfo（命名空间）" end
    return nil
end

function DG.QualOf(id)
    if id then
        local _, _, q = DG.ItemInfo(id)
        if type(q) == "number" then return q end
        q = DG.NsCall("GetItemQualityByID", id)
        if type(q) == "number" then return q end
    end
    return nil
end

function DG.NsCall(name, id)
    if id == nil then return nil end
    local fn = C_Item and C_Item[name]
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, id)
    if ok then return v end
    return nil
end

function DG.ContinueOnItemLoad(id, cb)
    local mk = _G.Item and _G.Item.CreateFromItemID
    if id == nil or type(mk) ~= "function" then return false end
    local ok, item = pcall(mk, _G.Item, id)
    if not ok or not item then return false end
    local ok2 = pcall(item.ContinueOnItemLoad, item, cb)
    return ok2 and true or false
end

function DG.RefreshItemCards(itemID)
    if not itemID then return end
    local q = DG.__rcQ
    if not q then q = {} DG.__rcQ = q end
    q[itemID] = true
    if DG.__rcT then return end
    DG.__rcT = C_Timer.NewTimer(0.1, function()
        DG.__rcT = nil
        local qq = DG.__rcQ
        DG.__rcQ = nil
        if not qq then return end
        for id in pairs(qq) do DG.FlushItemCards(id) end
        if DG.__fcPending then DG.FlushPendingItems() end
    end)
end

function DG.HarvestTipName(id)
    if not id then return nil end
    local cache = DG.__tipName
    local hit = cache and cache[id]
    if hit then
        if hit[2] then DG.__tipColor = { hit[2], hit[3], hit[4] } end
        return hit[1]
    end
    if DG.__tipDead and DG.__tipDead[id] then return nil end
    if DungeonsForeverDB and DungeonsForeverDB.dfNoTipWarm then return nil end
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    local nm, _, _, q
    if fn then nm, _, _, q = fn(id) end
    nm = ns.Dot(nm)
    if type(nm) == "string" and nm ~= "" then
        local r, g, b
        if type(q) == "number" and GetItemQualityColor then r, g, b = GetItemQualityColor(q) end
        if not cache then cache = {} DG.__tipName = cache end
        cache[id] = { nm, r, g, b }
        DG.__tipCapN = (DG.__tipCapN or 0) + 1
        if DG.__tipCapN > 3000 then
            for k in pairs(cache) do cache[k] = nil end
            DG.__tipCapN = 0
            cache[id] = { nm, r, g, b }
        end
        if r then DG.__tipColor = { r, g, b } end
        return nm
    end
    if not (DG.__asked and DG.__asked[id]) then DG.RequestItem(id) end
    DG.RequestItem(id)
    return nil
end

function DG.FlushItemCards(itemID)
    local df = debugprofilestop
    local now = type(df) == "function" and df() or nil
    local last = DG.__rcLast
    if not last then last = {} DG.__rcLast = last end
    local waitMap = DG.__rcWait
    if not waitMap then waitMap = {} DG.__rcWait = waitMap end
    local wait = waitMap[itemID] or 0
    if now and now - (last[itemID] or 0) < wait * 1000 then return end
    if now then last[itemID] = now end
    local pend = DG.__fcPending
    if not pend then pend = {} DG.__fcPending = pend end
    pend[itemID] = true
    if not DG.__fcT then
        DG.__fcT = true
        if C_Timer and C_Timer.NewTimer then
            C_Timer.NewTimer(0, function()
                DG.__fcT = nil
                DG.FlushPendingItems()
            end)
        else
            DG.__fcT = nil
            DG.FlushPendingItems()
        end
    end
end

function DG.BroadcastItemData(itemID)
    local PVM = ns.PvPModule
    if PVM and PVM.OnItemData then PVM.OnItemData(itemID) end
    local EGM = ns.ExploreModule
    if EGM and EGM.OnItemData then EGM.OnItemData(itemID) end
    local CGM = ns.CollectionModule
    if CGM and CGM.OnItemData then CGM.OnItemData(itemID) end
    local FCM = ns.FactionModule
    if FCM and FCM.OnItemData then FCM.OnItemData(itemID) end
    local BM = ns.BisModule
    if BM and BM.OnItemData then BM.OnItemData(itemID) end
    local CQM = ns.ClassQuestUI
    if CQM and CQM.OnItemData then CQM.OnItemData(itemID) end
    local CBT = ns.ClassBisUI
    if CBT and CBT.OnItemData then CBT.OnItemData(itemID) end
    local BUI = ns.BiomeUI
    if BUI and BUI.OnItemData then BUI.OnItemData(itemID) end
    local MM = ns.MapModule
    if MM and MM.OnItemData then MM.OnItemData(itemID) end
    local profApi = ns.ProfAPI
    if type(profApi) == "table" and type(profApi.OnItemData) == "function" then profApi.OnItemData(itemID) end
end

function DG.FlushPendingItems()
    local pend = DG.__fcPending
    DG.__fcPending = nil
    if not pend then return end
    local LF = ns.LootFilter
    local waitMap = DG.__rcWait
    for id in pairs(pend) do
        if LF then LF.Invalidate(id) end
        DG.BroadcastItemData(id)
        if waitMap then
            local _, hasName = DG.ItemName(id)
            if hasName then
                waitMap[id] = 1
            else
                local w = waitMap[id] or 1
                waitMap[id] = math.min((w > 1 and w or 1) * 2, 60)
            end
        end
    end
    DG.PoolApplyItems(pend)
end

function DG.PoolApplyItems(ids)
    local LF = ns.LootFilter
    local pool = U.dungeonDetailPool and U.dungeonDetailPool.item
    if pool then
        for i = 1, #pool do
            local c = pool[i]
            local it = c and c.__it
            local iid = it and it[1]
            if iid and ids[iid] then
                DG.PaintItemRow(c, iid)
                if LF and LF.Apply then LF.Apply(c) end
            end
        end
    end
    local qpool = U.dungeonQDetPool and U.dungeonQDetPool.chip
    if qpool then
        for i = 1, #qpool do
            local c = qpool[i]
            local it = c and c.__it
            local iid = it and it[1]
            if iid and ids[iid] then
                DG.PaintItemChip(c, iid)
            end
        end
    end
end

function DG.FlushItemCardsNow(itemID)
    local LF = ns.LootFilter
    if LF then LF.Invalidate(itemID) end
    DG.BroadcastItemData(itemID)
    DG.PoolApplyItems({ [itemID] = true })
end

function DG.LootTokenItems(itemID)
    local tk = ns.LootToken and ns.LootToken.tokens
    return tk and tk[itemID] or nil
end

function DG.EnsureTokIcons(r, n)
    DG.__tokMap = DG.__tokMap or {}
    local store = DG.__tokMap[r]
    if type(store) ~= "table" then store = {} DG.__tokMap[r] = store end
    r.tokIcons = store
    local TOK_SZ, TOK_GAP = 16, 5
    local tx = r.tokTokX or 0
    for ti = 1, n do
        if not store[ti] then
            local b = CreateFrame("Button", nil, r)
            b:SetSize(TOK_SZ, TOK_SZ)
            b:SetPoint("TOPLEFT", r, "TOPLEFT", tx + (ti - 1) * (TOK_SZ + TOK_GAP), -24)
            b.tex = b:CreateTexture(nil, "ARTWORK")
            b.tex:SetAllPoints()
            b.tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(b.tex) end
            b:Hide()
            b:SetScript("OnEnter", function(self)
                local iid = self.__iid
                if not iid then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                local ok = false
                if GameTooltip.SetItemByID then
                    ok = pcall(GameTooltip.SetItemByID, GameTooltip, iid)
                end
                if not ok then
                    local nm = DG.ItemName(iid)
                    GameTooltip:SetText(nm, 1, 1, 1, 1, true)
                end
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            b:SetScript("OnClick", function(self)
                local iid = self.__iid
                if iid and type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
                    DG.InsertItemLink(iid)
                end
            end)
            store[ti] = b
        end
    end
    for ti = n + 1, #store do
        store[ti]:Hide()
        store[ti].__iid = nil
    end
end

function DG.LayoutLootItem(r, card)
    if not skin then return end
    local native = skin.IsActive()
    local it = r.__it
    local tx = r.tokTokX
    local width = r:GetWidth()
    if not native and not r.__dfLoot then return end
    r.wishBt:SetShown(not native or it ~= nil)
    r.__dfLoot = native
    if not native then
        r.name:SetWidth(width - tx - (card and DG.LOOT_TEXT_R or 22))
        if card or not it then r.name:SetFont(Fnt(14)) else FitName(r.name) end
        r.tp:SetFont(Fnt(DG.LOOT_FS_SUB))
        r.tp:SetWidth(0)
        r.tp:SetWordWrap(true)
        if r.tokIcons then
            for i,b in ipairs(r.tokIcons) do
                b:SetSize(16,16)
                b:SetPoint("TOPLEFT", r, "TOPLEFT", tx + (i-1)*21, -24)
            end
        end
    end
    if not it then
        if native and r.tokIcons then DG.EnsureTokIcons(r,0) end
        return
    end
    local slots = DG.LootTokenItems(it[1])
    local n = math.min(slots and #slots or 0, r.tokMax)
    local space = width - tx - DG.LOOT_TEXT_R
    local room = space - FSW(r.ch) - 6
    local step, sz = 21, 16
    if native then
        skin.FitLabel(r.name, space, 14, 11)
        if n > 0 then
            step = math.min(step, math.floor((room + 3) / n))
            sz = math.max(1, math.min(sz, step - 3))
        end
    end
    if n > 0 then
        DG.EnsureTokIcons(r,n)
        for i=1,n do
            local b = r.tokIcons[i]
            if b.__iid ~= slots[i] then
                b.__iid = slots[i]
                b.tex:SetTexture(DG.ItemIcon(b.__iid))
                if ns.hui.SetIconRing then ns.hui.SetIconRing(b.tex, { ns.hui.QColor(DG.QualOf(b.__iid)) }) end
            end
            if native then
                b:SetSize(sz,sz)
                b:SetPoint("TOPLEFT", r, "TOPLEFT", tx + (i-1)*step, -24 - math.floor((16-sz)/2))
            end
            b:Show()
        end
    elseif r.tokIcons then DG.EnsureTokIcons(r,0) end
    local offset = n > 0 and n * step + 2 or 0
    r.tp:SetPoint("TOPLEFT", r, "TOPLEFT", tx + offset, -26)
    if native then
        local text = r.__dfSource or DG.ItemMeta(it[1])
        r.tp:SetText(text)
        skin.FitLabel(r.tp, room-offset, DG.LOOT_FS_SUB, 11)
        r.tp:SetShown(room-offset >= 22)
    else
        r.tp:Show()
    end
end

function DG.LayoutLootHeading(c)
    local g = c.hit.__g
    if not g then return end
    local width = c:GetWidth()
    if skin and skin.IsActive() then
        local room = width - DG.LOOT_CARD_PAD*2 - DG.LOOT_CARD_ARROW - FSW(c.cnt) - 12
        c.name:SetText(g.srcName)
        skin.FitLabel(c.name, room, DG.LOOT_FS_HDR, 12)
    else
        local room = width - DG.LOOT_CARD_PAD - DG.LOOT_CARD_NAME_R
        c.name:SetText(DG.FitText(g.srcName, DG.LOOT_FS_HDR, room))
        c.name:SetWidth(room)
        if skin then c.name:SetFont(Fnt(DG.LOOT_FS_HDR)) end
    end
end

function DG.PaintItemRow(c, itemID)
    if not (c and itemID) then return end
    if c.name then
        local nm, hasName = DG.ItemName(itemID)
        c.name:SetText(nm)
        if hasName then
            c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(DG.QColor(DG.QualOf(itemID))))
        else
            c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        end
        c.__named = hasName
    end
    if c.icon and c.icon.SetTexture then
        c.icon:SetTexture(DG.ItemIcon(itemID))
        if ns.hui and ns.hui.SetIconRing then
            ns.hui.SetIconRing(c.icon, { ns.hui.QColor(DG.QualOf(itemID)) })
        end
    end
    if skin and skin.IsActive() and c.wishBt then
        DG.LayoutLootItem(c)
        return
    end
    if c.tp then c.tp:SetText(DG.ItemMeta(itemID)) end
    do
        local list = DG.LootTokenItems(itemID) or {}
        local n = #list
        if n > c.tokMax then n = c.tokMax end
        local tx0 = c.tokTokX or (DG.LOOT_PAD_X + DG.LOOT_ICON + DG.LOOT_ICON_GAP)
        if n > 0 then DG.EnsureTokIcons(c, n) end
        local ticons = DG.__tokMap and DG.__tokMap[c]
        if type(ticons) ~= "table" then ticons = nil end
        for ti = 1, (ticons and #ticons or 0) do
            local b = ticons[ti]
            if ti <= n then
                local iid = list[ti]
                b.__iid = iid
                b.tex:SetTexture(DG.ItemIcon(iid))
                if ns.hui and ns.hui.SetIconRing then
                    ns.hui.SetIconRing(b.tex, { ns.hui.QColor(DG.QualOf(iid)) })
                end
                b:Show()
            else
                b.__iid = nil
                b:Hide()
            end
        end
        if c.tp and c.tp.SetPoint then
            c.tp:ClearAllPoints()
            if n > 0 then
                c.tp:SetPoint("TOPLEFT", c, "TOPLEFT", tx0 + n * 21 + 2, -26)
            else
                c.tp:SetPoint("TOPLEFT", c, "TOPLEFT", tx0, -26)
            end
        end
    end
end

function DG.PaintItemChip(c, itemID)
    if not (c and c.name and itemID) then return end
    local nm, hasName = DG.ItemName(itemID)
    c.name:SetText(nm)
    FitName(c.name)
    if hasName then
        local qr, qg, qb = DG.QColor(DG.QualOf(itemID))
        if qr then
            c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
        else
            c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        end
    else
        c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
    end
    c.__named = hasName
    if skin and skin.IsActive() and c.sub then
        c.sub:SetText(DG.ItemMeta(itemID) or "")
        DG.ApplyChipBadge(c)
    end
end

-- raw：要客户端原名（拍卖行搜索用），不统一间隔号
function DG.ItemName(id, raw)
    if id then
        local nm = DG.ItemInfo(id)
        if type(nm) == "string" and nm ~= "" then return raw and nm or ns.Dot(nm), true end
        nm = DG.NsCall("GetItemNameByID", id)
        if type(nm) == "string" and nm ~= "" then return raw and nm or ns.Dot(nm), true end
    end
    return L["暂时没有客户端数据"], false
end

function DG.Pct(v)
    if type(v) ~= "number" then return nil end
    if v >= 10 then return format("%d%%", math.floor(v + 0.5)) end
    return tostring(v) .. "%"
end

function DG.ItemLink(id)
    if id == nil then return nil end
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) == "function" then
        local ok, _, link = pcall(fn, id)
        if ok and type(link) == "string" and link ~= "" then return link end
    end
    return "item:" .. tostring(id) .. ":0:0:0:0:0:0:0"
end

function DG.InsertItemLink(id)
    local link = DG.ItemLink(id)
    if link == nil then return false end
    if type(ChatEdit_GetActiveWindow) == "function"
       and type(ChatEdit_InsertLink) == "function"
       and ChatEdit_GetActiveWindow() then
        ChatEdit_InsertLink(link)
        return true
    end
    if type(ChatFrame_OpenChat) == "function" then
        ChatFrame_OpenChat(link)
        return true
    end
    return false
end

function DG.TryOn(id)
    if id == nil then return false end
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return false end
    if type(DressUpItemLink) ~= "function" then return false end
    local link = DG.ItemLink(id)
    if link == nil then return false end
    DressUpItemLink(link)
    return true
end

function DG.ItemShiftClick(row, button)
    if button ~= "LeftButton" then return false end
    local it = row and row.__it
    if it == nil then return false end
    if type(it) ~= "table" then it = { it } end
    if type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then
        return DG.InsertItemLink(it[1])
    end
    if type(IsControlKeyDown) == "function" and IsControlKeyDown() then
        return DG.TryOn(it[1])
    end
    return false
end

function DG.Hex(c)
    return _G.DF_NS.VisualComp.CodeRGB(c[1], c[2], c[3])
end

DG.CAT_BY_CLASS = { [2] = "weapon", [6] = "weapon", [4] = "armor", [12] = "quest" }
DG.BOSS_TAGS = {
    [14516] = "PALADIN_MOUNT",
    [14506] = "WARLOCK_MOUNT",
    [16118] = "QUEST_EVENT",
    [16097] = "QUEST_EVENT",
    [16101] = "QUEST_EVENT",
    [16059] = "QUEST_EVENT",
    [16042] = "QUEST_EVENT",
    [16080] = "QUEST_EVENT",
}
function DG.BossTagText(key)
    if key == "PALADIN_MOUNT" then return L["骑士坐骑任务"] end
    if key == "WARLOCK_MOUNT" then return L["术士坐骑任务"] end
    if key == "QUEST_EVENT" then return L["T0.5任务"] end
    return nil
end
function DG.CatOf(id)
    local _, _, _, _, _, classID = DG.ItemInfoInstant(id)
    return DG.CAT_BY_CLASS[classID] or "other"
end

function DG.ItemIcon(id)
    local tex = select(10, DG.ItemInfo(id))
    if type(tex) ~= "string" or tex == "" then
        local ic = select(5, DG.ItemInfoInstant(id))
        if type(ic) == "string" or type(ic) == "number" then tex = ic end
    end
    if type(tex) == "string" and tex ~= "" then return tex end
    if type(tex) == "number" then return tex end
    return FALLBACK_ICON
end

function DG.ItemMeta(id)
    local _, _, subType, loc, _, _, subID = DG.ItemInfoInstant(id)
    local a
    if type(loc) == "string" then
        a = _G[loc]
        if type(a) ~= "string" and loc:sub(1, 8) ~= "INVTYPE_" then a = loc end
    end
    if type(a) ~= "string" or a == "" then return "" end
    if type(subID) == "number" and subID ~= 0
        and type(subType) == "string" and subType ~= "" then
        return a .. " · " .. subType
    end
    return a
end

function DG.PlansSource(loot, id)
    local names = {}
    for _, s in ipairs(loot or {}) do
        if s[1] ~= "Plans" then
            for _, it in ipairs(s[5] or {}) do
                if it[1] == id then
                    names[#names + 1] = s[2]
                    break
                end
            end
        end
    end
    if #names == 0 then return "" end
    return table.concat(names, "、")
end

function DG.LootTypeKey(id)
    local m = DG.ItemMeta(id)
    if type(m) ~= "string" or m == "" then return L["其它"] end
    local b = m:match("^(.-) · (.+)$")
    if type(b) == "string" and b ~= "" then return b end
    return m
end

DG.__asked = {}
DG.__qAsked = {}
DG.__reqTime = {}
DG.__reqN = {}
DG.REQ_BACKOFF = { 0.4, 1.2, 3, 7, 14, 28 }
DG.REQ_MAXN = 8
function DG.ItemCached(id)
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) == "function" then
        local ok, nm = pcall(fn, id)
        if ok and type(nm) == "string" and nm ~= "" then return true end
    end
    local ok2, nm2 = pcall(DG.NsCall, "GetItemNameByID", id)
    if ok2 and type(nm2) == "string" and nm2 ~= "" then return true end
    return false
end
function DG.RequestItem(id, force)
    if type(id) ~= "number" or id < 1 or id > 2147483647 or id ~= math.floor(id) then return end
    if DG.ItemCached(id) then return end
    local now = (type(debugprofilestop) == "function" and debugprofilestop() or 0)
    local n = DG.__reqN[id] or 0
    if not force then
        local last = DG.__reqTime[id]
        if last then
            if n >= DG.REQ_MAXN then return end
            local wait = DG.REQ_BACKOFF[n] or DG.REQ_BACKOFF[#DG.REQ_BACKOFF]
            if now - last < wait then return end
        end
    end
    DG.__asked[id] = true
    DG.__reqTime[id] = now
    DG.__reqN[id] = n + 1
    DG.__askedN = (DG.__askedN or 0) + 1
    if DG.__askedN > 4000 then
        for k in pairs(DG.__asked) do DG.__asked[k] = nil end
        for k in pairs(DG.__reqTime) do DG.__reqTime[k] = nil end
        for k in pairs(DG.__reqN) do DG.__reqN[k] = nil end
        DG.__askedN = 0
        DG.__asked[id] = true
        DG.__reqTime[id] = now
        DG.__reqN[id] = 1
    end
    DG.EnsureItemListener()
    if C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, id)
    end
    local fn = GetItemInfo or (C_Item and C_Item.GetItemInfo)
    if type(fn) == "function" then pcall(fn, id) end
    DG.ContinueOnItemLoad(id, function() DG.RefreshItemCards(id) end)
end

function DG.EnsureItemListener()
    if DG.__itemEvt then return end
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    pcall(ev.RegisterEvent, ev, "ITEM_DATA_LOAD_RESULT")
    pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function(_, event, itemID, success)
        if event == "PLAYER_ENTERING_WORLD" then
            DG.__tipDead = nil
            if DG.__reqTime then for k in pairs(DG.__reqTime) do DG.__reqTime[k] = nil end end
            if DG.__reqN then for k in pairs(DG.__reqN) do DG.__reqN[k] = nil end end
            return
        end
        if success == false then return end
        if not (itemID and DG.__asked[itemID]) then return end
        if DG.__tipDead then DG.__tipDead[itemID] = nil end
        if DG.__reqN then DG.__reqN[itemID] = nil end
        if DG.__reqTime then DG.__reqTime[itemID] = nil end
        C_Timer.After(0, function()
            local r = U.dungeonDetailHover
            if r and r.__it and r.__it[1] == itemID and r:IsMouseOver()
               and r.__tipReshown ~= itemID then
                r.__tipReshown = itemID
                DG.ShowItemTip(r, r.__it)
            end
            local profApi = ns.ProfAPI
            local pr = type(profApi) == "table" and type(profApi.HoverRow) == "function" and profApi.HoverRow() or nil
            if pr and pr.__it and pr.__it[1] == itemID and pr:IsMouseOver()
               and pr.__tipReshown ~= itemID then
                pr.__tipReshown = itemID
                DG.ShowItemTip(pr, pr.__it)
            end
            DG.RefreshItemCards(itemID)
        end)
    end)
    DG.__itemEvt = ev
end

function DG.PrewarmLoot(d)
    if not d then return end
    local loot = (ns.DungeonLoot or {})[d.id]
    if not loot then return end
    DG.EnsureItemListener()
    local list, n = {}, 0
    for _, s in ipairs(loot) do
        local its = s[5]
        for k = 1, #(its or {}) do
            n = n + 1
            list[n] = its[k]
        end
    end
    local i = 1
    local function warmChunk()
        local stop = i + DG.ITEM_WARM_CHUNK - 1
        if stop > n then stop = n end
        for k = i, stop do
            local it = list[k]
            local _, hasName = DG.ItemName(it[1])
            DG.RequestItem(it[1], not hasName)
        end
        i = stop + 1
        if i <= n then DG.PushStep(warmChunk) end
    end
    if n > 0 then
        DG.PushStep(warmChunk)
        DG.RunSteps()
    end
    DG.ScheduleNameSweep()
end

DG.ITEM_WARM_CHUNK = 6

DG.SWEEP_AT = { 0.5, 1.5, 4, 9 }

function DG.SweepMissingNames()
    local LF = ns.LootFilter
    local left = DG.ITEM_WARM_CHUNK * 2
    local more = false
    local named = 0
    local pool = U.dungeonDetailPool and U.dungeonDetailPool.item
    if pool then
        for i = 1, #pool do
            local c = pool[i]
            local it = c and c.__it
            if it and not c.__named then
                if DG.__tipDead and DG.__tipDead[it[1]] then
                    c.__named = true
                else
                DG.PaintItemRow(c, it[1])
                if LF then LF.Invalidate(it[1]) end
                if not c.__named and DG.HarvestTipName then
                    if left <= 0 then
                        more = true
                    else
                        left = left - 1
                        local nm = DG.HarvestTipName(it[1])
                        if nm and c.name then
                            c.name:SetText(nm)
                            if skin and skin.IsActive() and c.wishBt then DG.LayoutLootItem(c) end
                            local col = DG.__tipColor
                            if col then
                                c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1] or 1, col[2] or 1, col[3] or 1))
                                DG.__tipColor = nil
                            else
                                c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                            end
                            c.__named = true
                            named = named + 1
                        end
                    end
                end
                end
            end
        end
    end
    local qpool = U.dungeonQDetPool and U.dungeonQDetPool.chip
    local needQRender = false
    if qpool then
        for i = 1, #qpool do
            local c = qpool[i]
            local it = c and c.__it
            if it and not c.__named then
                DG.PaintItemChip(c, it[1])
                if LF then LF.Invalidate(it[1]) end
                if not c.__named and DG.HarvestTipName then
                    if left <= 0 then
                        more = true
                    else
                        left = left - 1
                        local nm = DG.HarvestTipName(it[1])
                        if nm and c.name then
                            c.name:SetText(nm)
                            FitName(c.name)
                            local col = DG.__tipColor
                            if col then
                                c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1] or 1, col[2] or 1, col[3] or 1))
                                DG.__tipColor = nil
                            else
                                c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                            end
                            c.__named = true
                            named = named + 1
                            DG.ApplyChipBadge(c)
                            if c.__q then needQRender = true end
                        end
                    end
                end
            end
        end
    end
    if more then
        if named > 0 then
            DG.__sweepStall = 0
            DG.PushStep(DG.SweepMissingNames)
            DG.RunSteps()
            return
        end
        local stall = (DG.__sweepStall or 0) + 1
        DG.__sweepStall = stall
        if stall >= 2 then return end
        DG.PushStep(DG.SweepMissingNames)
        DG.RunSteps()
        return
    end
    DG.__sweepStall = 0
    if needQRender and U.RenderQuestDetail and U.dungeonQDet
       and U.dungeonQDet.IsShown and U.dungeonQDet:IsShown() then
        U:RenderQuestDetail()
    end
    if LF then LF.ApplyAll() end
end

function DG.ScheduleNameSweep()
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    DG.__sweepStall = 0
    for _, t in ipairs(DG.SWEEP_AT) do
        C_Timer.After(t, function() DG.SweepMissingNames() end)
    end
end

function DG.ShowItemTip(owner, it, extra, title)
    if DG.__tipBusy then return end
    DG.__tipBusy = true
    local ok, err = pcall(DG.ShowItemTipBody, owner, it, extra, title)
    DG.__tipBusy = nil
    if not ok then error(err, 0) end
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if GameTooltip:IsShown() then GameTooltip:Show() end
        end)
    end
end

function DG.TipAppendLines(lines)
    if type(lines) ~= "table" or #lines == 0 then return end
    local T = ns.TipLines
    if T and T.Append then
        T.Append(GameTooltip, lines)
        return
    end
    GameTooltip:AddLine(" ")
    for _, ln in ipairs(lines) do
        if type(ln) == "table" and type(ln[1]) == "string" then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, ln[1], ln[2] or 1, ln[3] or 1, ln[4] or 1, true)
        end
    end
end

function DG.TipAppendMerged(a, b)
    if not a then DG.TipAppendLines(b) return end
    if not b then DG.TipAppendLines(a) return end
    local m = {}
    for _, ln in ipairs(a) do m[#m + 1] = ln end
    for _, ln in ipairs(b) do m[#m + 1] = ln end
    DG.TipAppendLines(m)
end

function DG.ShowItemTipBody(owner, it, extra, title)
    local id = it[1]
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()

    local native = false
    local cached = false
    if id then
        local info = DG.ItemInfo(id)
        cached = (type(info) == "string" and info ~= "")
    end
    if id and cached and GameTooltip.SetHyperlink then
        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(id))
        if ok then
            GameTooltip:Show()
            local n = GameTooltip.NumLines and GameTooltip:NumLines() or 0
            native = (type(n) == "number" and not issecretvalue(n) and n > 1)
        end
    end
    if not native and id then DG.RequestItem(id) end

    local tlOpts = (type(extra) == "table" and #extra > 0) and { skipCraftPrice = true } or nil
    if skin and skin.IsActive() and owner and owner.__dfSource and owner.tp
        and (not owner.tp:IsShown() or owner.tp:IsTruncated()) and not extra then
        extra = { { owner.__dfSource, 0.89, 0.79, 0.58 } }
    end
    if native then
        local l1 = _G["GameTooltipTextLeft1"]
        local tipTitle = title
        if not tipTitle and l1 and l1.GetText then
            local okT, t = pcall(l1.GetText, l1)
            if okT and type(t) == "string" and not issecretvalue(t) and t ~= "" then tipTitle = t end
        end
        local tl = ns.TipLines and ns.TipLines.Lines(id, nil, tipTitle, tlOpts)
        DG.TipAppendMerged(extra, tl)
        if title and l1 then l1:SetText(title) end
        GameTooltip:Show()
        return
    end

    GameTooltip:ClearLines()
    local nm, hasName = DG.ItemName(id)
    if title then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, title, 1, 0.82, 0, true)
    elseif hasName then
        local r, g, b = DG.QColor(DG.QualOf(id))
        _G.DF_NS.VisualComp.AddLine(GameTooltip, nm, r, g, b, true)
    else
        local meta = id and DG.ItemMeta(id) or ""
        if meta ~= "" then
            GameTooltip:AddLine(meta,_G.DF_NS.VisualComp.RGB( 0.85, 0.85, 0.85))
        else
            GameTooltip:AddLine(format(L["物品 #%d"], id or 0),_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
        end
    end
    if id and DG.ItemInfoInstant(id) then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["客户端详细数据加载中，稍后自动刷新"], 0.5, 0.5, 0.5, true)
    else
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["客户端未收录此物品"], 0.5, 0.5, 0.5, true)
    end
    local tl = ns.TipLines and ns.TipLines.Lines(id, nil, title or (hasName and nm or nil), tlOpts)
    DG.TipAppendMerged(extra, tl)
    GameTooltip:Show()
end

function DG.FitText(s, fs, maxw)
    if type(s) ~= "string" then return "" end
    local H = ns.hui
    if H and H.Fit and type(maxw) == "number" and maxw > 0 then
        return H.Fit(s, fs, maxw)
    end
    local profApi = ns.ProfAPI
    if type(profApi) == "table" and type(profApi.Fit) == "function" then return profApi.Fit(s, fs, maxw) end
    return s
end
function DG.ClipTo(f, s, maxw)
    if type(s) ~= "string" or not f then return "" end
    f:SetText(s)
    if FSW(f) <= maxw then return s end
    local step = ns.hui and ns.hui.CharStep
    if not step then return s end
    local n, i = #s, 1
    local starts = {}
    while i <= n do
        starts[#starts + 1] = i
        local _, st = step(s, i)
        i = i + st
    end
    for k = #starts, 1, -1 do
        local cand = s:sub(1, starts[k] - 1)
        f:SetText(cand)
        if FSW(f) <= maxw then return cand end
    end
    f:SetText("")
    return ""
end

function U:SetDungeonFilter(key)
    U.dungeonFilter = key
    DB().dungeonFilter = key
    U:RenderDungeonLoot()
    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
    end
end

function DG.IsTrashSrc(s)
    if type(s) ~= "table" then return false end
    if s[1] == "Trash mobs" then return true end
    local note = s[3]
    if type(note) ~= "string" then return false end
    return note:find("敌人", 1, true) ~= nil or note:find("敵人", 1, true) ~= nil
end

function DG.LootBossNames(loot)
    local seen, out = {}, {}
    for _, s in ipairs(loot or {}) do
        local nm = s[2]
        local note = s[3] or ""
        local special = DG.IsTrashSrc(s) or note:find("物件", 1, true)
        if not special and type(nm) == "string" and nm ~= "" and not seen[nm] then
            seen[nm] = true
            out[#out + 1] = nm
        end
    end
    return out
end

function U:SetLootBoss(name, silent)
    if name == "" then name = nil end
    local listView = (U.lootView or "list") ~= "card"
    if listView then
        U.dungeonLootBoss = nil
        DB().dungeonLootBoss = nil
        local targetZh
        if name == nil then
            targetZh = nil
        elseif name == DG.LOOT_TRASH then
            targetZh = DG.LOOT_TRASH_LABEL
        else
            targetZh = name
        end
        if targetZh and U.dungeonLootAnchor and U.dungeonLootAnchor[targetZh] then
            DG.LootSideJump(targetZh)
        else
            U.dungeonLootSideSel = nil
            if U.dungeonLootJumpHl then U.dungeonLootJumpHl:Hide() end
            for _, rr in ipairs(DG.lootSideRows or {}) do
                if rr:IsShown() then
                    rr.__sel = false
                    if skin then skin.Select(rr, false) end
                    if rr.__huiCard then HuiCardState(rr, "norm") elseif rr.__bg then rr.__bg:Hide() end
                end
            end
            if U.dungeonDetailScroll then
                U.dungeonDetailScroll:SetVerticalScroll(0)
                DG.CullLootCards()
            end
        end
        DG.ApplyLootDropdownChrome()
        if not silent then ns.PlaySound(1) end
        return
    end
    U.dungeonLootBoss = name
    DB().dungeonLootBoss = name
    U.dungeonLootSideSel = nil
    U:RenderDungeonLoot()
    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
    end
    DG.ApplyLootDropdownChrome()
    if not silent then ns.PlaySound(1) end
end

function DG.OpenLootTypeMenu(owner)
    local items = {}
    for _, key in ipairs(DG.FILTERS) do
        items[#items + 1] = {
            text = (DG.FILTER_LABEL[key] or key) .. " " .. tostring(DG.__filterCounts and DG.__filterCounts[key] or 0),
            nativeSelected = key == (U.dungeonFilter or "all"),
            func = function() U:SetDungeonFilter(key) end,
        }
    end
    ns.hui.ShowMenu(items, { owner = owner })
end

function DG.OpenLootBossMenu(owner)
    local d = U.dungeonDetailCur
    if not d then return end
    local loot = (ns.DungeonLoot or {})[d.id] or {}
    local current = U.lootView == "card" and U.dungeonLootBoss or nil
    local items = { { text = L["全部"], nativeSelected = not current, func = function() U:SetLootBoss(nil) end } }
    local hasTrash = false
    for _, s in ipairs(loot) do
        if DG.IsTrashSrc(s) then hasTrash = true break end
    end
    if hasTrash then
        items[#items + 1] = { text = DG.LOOT_TRASH_LABEL, nativeSelected = current == DG.LOOT_TRASH,
                              func = function() U:SetLootBoss(DG.LOOT_TRASH) end }
    end
    for _, nm in ipairs(DG.LootBossNames(loot)) do
        items[#items + 1] = { text = nm, nativeSelected = current == nm, func = function() U:SetLootBoss(nm) end }
    end
    ns.hui.ShowMenu(items, { owner = owner })
end

local function PaintBossLabel(dd)
    local boss = (U.lootView == "card") and U.dungeonLootBoss or nil
    local label = (boss == DG.LOOT_TRASH and DG.LOOT_TRASH_LABEL or boss) or L["全部"]
    local native = skin and skin.IsActive() or false
    if native then
        dd:SetText(DG.FitText(L["BOSS："] .. label, 14, DG.LOOT_BOSS_W - 28))
    else
        dd:SetText(L["BOSS："] .. DG.FitText(label, 14, 112))
    end
    return boss
end

function DG.ApplyLootDropdownChrome(labelsOnly)
    local bossDd = U.dungeonLootBossDd
    if bossDd and not labelsOnly then
        bossDd:SetShown((U.dungeonTab or "loot") == "loot")
        local bossSel = PaintBossLabel(bossDd)
        ns.hui.SetButtonSelected(bossDd, bossSel ~= nil)
    end
    local bt1 = U.dungeonFilterBtns and U.dungeonFilterBtns[1]
    if bt1 and bt1.__mode == "loot" and bt1.__key == "__typeMenu" then
        local filter = U.dungeonFilter or "all"
        local lab = DG.FILTER_LABEL[filter] or filter
        if filter ~= "all" then
            lab = lab .. " " .. tostring(DG.__filterCounts and DG.__filterCounts[filter] or 0)
        end
        bt1:SetWidth(DG.LOOT_BOSS_W)
        local native = skin and skin.IsActive()
        bt1:SetText(DG.FitText(L["类型："] .. lab, 14, native and DG.LOOT_BOSS_W-28 or DG.LOOT_DD_TEXT_W))
        if bt1.__em then bt1.__em:Hide() end
        local bfs = bt1.GetFontString and bt1:GetFontString()
        if bfs then
            bfs:ClearAllPoints()
            bfs:SetPoint("CENTER", bt1, "CENTER", native and -8 or 0, 0)
            bfs:SetJustifyH("CENTER")
        end
        if skin then skin.Dropdown(bt1,nil,nil,bfs) end
        ns.hui.SetButtonSelected(bt1, filter ~= "all")
        if bfs then
            if filter ~= "all" then
                bfs:SetTextColor(1, 1, 1)
            else
                bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            end
        end
    end
end

function U:SetQuestFilter(key)
    local cur = U.dungeonQFilter or "all"
    U.dungeonQFilter = (key == cur) and "all" or key
    DB().dungeonQuestFilter = (U.dungeonQFilter ~= "all") and U.dungeonQFilter or nil
    U:RenderDungeonQuests()
end

function U:SetQuestShowDone(on)
    U.dungeonQFilter = on and "all" or "todo"
    DB().dungeonQuestFilter = (U.dungeonQFilter ~= "all") and U.dungeonQFilter or nil
    U:RenderDungeonQuests()
end

function U:SetQuestSide(key)
    local k = (key == "A" or key == "H") and key or nil
    U.dungeonQSide = k
    U:RenderDungeonQuests()
    ns.PlaySound(1)
end

function U:SelectDungeonQuest(qid)
    if not qid then return end
    local row = DG.QuestRowByID and DG.QuestRowByID(qid)
    local side = (type(row) == "table") and row[2] or nil
    if side ~= "A" and side ~= "H" then
        local ext = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo() or nil
        local info = (type(ext) == "table") and ext[qid] or nil
        side = (type(info) == "table") and info.side or nil
    end
    U.dungeonQView = "list"
    U.dungeonQFlow = nil
    U.dungeonQDetExt = nil
    if side == "A" or side == "H" then U.dungeonQSide = side end
    if U.dungeonQFilter == "todo" and DG.QuestDone and DG.QuestDone(qid) then
        U.dungeonQFilter = "all"
    end
    U.dungeonQuestSel = qid
    U.dungeonQListKey = nil
    U.dungeonQDetKey = nil
    U:RenderDungeonQuests()
end

function U:ShowDungeonDetail(d)
    if not U.dungeonBuilt then return end
    DG.EnsureDetailBuilt()

    local detail = U.dungeonDetail
    local child, pool = U.dungeonDetailChild, U.dungeonDetailPool
    if not (detail and U.dungeonDetailScroll and child and pool) then return end
    U.dungeonListScroll:Hide()
    if U.dungeonListCard then U.dungeonListCard:Hide() end
    DG.ListFadesVisible(false)
    detail.__dfLayout = nil
    detail:Show()
    local hero = U.dungeonDetailHero
    if hero then
        DG.PaintArt(hero.art, d, "hero")
        if hero.LayoutFade then hero.LayoutFade() end
    end

    U.dungeonDetailCur = d
    U.dungeonQFlow = nil
    U.dungeonQDetKey = nil
    U.dungeonQListKey = nil
    if U.dungeonTab == "quest" then DG.QuestPageDefault(d) end
    if U.dungeonBack then U.dungeonBack:SetText(d.raid and L["团本"] or L["副本"]) end
    DG.PrewarmLoot(d)

    local titleFs = U.dungeonDetailTitle
    local loc = (type(DF_Locale) == "function" and DF_Locale()) or "zhCN"
    local nameTxt = d.name
    if loc ~= "zhCN" and loc ~= "zhTW" then nameTxt = d.nameEn or d.name end
    local tail = ("  " .. _G.DF_NS.VisualComp.Code("8b8b8b")) .. format(L["等级 %d-%d"], d.levelMin, d.levelMax) .. "|r"
    titleFs:SetText(tail)
    local tailW = FSW(titleFs)
    local room = DG.HERO_TITLE_MAXW - tailW - 10
    if room < 30 then room = 30 end
    local nm = DG.ClipTo(titleFs, nameTxt, room)
    if nm ~= nameTxt then
        if nm == "" then nm = "…" else nm = nm .. "…" end
    end
    titleFs:SetText(nm .. tail)

    DG.PaintEntChips(d)

    SetTip(U.dungeonDetailTipZone, d.isNew and L["新副本的 boss 名单来自 beta 客户端，标「新」的是无限版新增的物品；没有掉落数据的 boss 只列名字。"]
        or L["谁掉什么、掉率多少是经典旧世的数据。标「新」的是无限版新增的掉落；其余物品无限版的属性可能有改动，以正式版为准。"])

    DG.PaintRealOverview(d)

    if (U.dungeonTab or "loot") == "loot" then
        U.lootView = "list"
        DB().lootView = "list"
    end
    U:RenderDungeonTab()

    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
    end

end

DG.REAL_AV = 38
DG.REAL_PITCH = 46
DG.REAL_PANEL_W = 360
DG.REAL_H = 82

function DG.PaintRealBg(rov, cr, r, g, b, a)
    cr = cr or 6
    local base = "Interface\\AddOns\\DungeonsForever\\Media\\LibHUI\\"
    local function T(path, w, h)
        local t = rov:CreateTexture(nil, "BACKGROUND", nil, 1)
        t:SetTexture(path)
        t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
        t:SetAlpha(a)
        if w then t:SetSize(w, h) end
        return t
    end
    local tl = T(base .. "HUIRoundCornerFill", cr, cr)
    tl:SetPoint("TOPLEFT", rov, "TOPLEFT", 0, 0)
    local tr = T(base .. "HUIRoundCornerFillTR", cr, cr)
    tr:SetPoint("TOPRIGHT", rov, "TOPRIGHT", 0, 0)
    local bl = T(base .. "HUIRoundCornerFillBL", cr, cr)
    bl:SetPoint("BOTTOMLEFT", rov, "BOTTOMLEFT", 0, 0)
    local br = T(base .. "HUIRoundCornerFillBR", cr, cr)
    br:SetPoint("BOTTOMRIGHT", rov, "BOTTOMRIGHT", 0, 0)
    local top = T("Interface\\Buttons\\WHITE8x8")
    top:SetPoint("TOPLEFT", tl, "TOPRIGHT", 0, 0)
    top:SetPoint("TOPRIGHT", tr, "TOPLEFT", 0, 0)
    top:SetHeight(cr)
    local bot = T("Interface\\Buttons\\WHITE8x8")
    bot:SetPoint("BOTTOMLEFT", bl, "BOTTOMRIGHT", 0, 0)
    bot:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT", 0, 0)
    bot:SetHeight(cr)
    local lf = T("Interface\\Buttons\\WHITE8x8")
    lf:SetPoint("TOPLEFT", tl, "BOTTOMLEFT", 0, 0)
    lf:SetPoint("BOTTOMLEFT", bl, "TOPLEFT", 0, 0)
    lf:SetWidth(cr)
    local rt = T("Interface\\Buttons\\WHITE8x8")
    rt:SetPoint("TOPRIGHT", tr, "BOTTOMRIGHT", 0, 0)
    rt:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT", 0, 0)
    rt:SetWidth(cr)
    local ce = T("Interface\\Buttons\\WHITE8x8")
    ce:SetPoint("TOPLEFT", rov, "TOPLEFT", cr, -cr)
    ce:SetPoint("BOTTOMRIGHT", rov, "BOTTOMRIGHT", -cr, cr)
end

function DG.PaintRealBgGrad(f, cr)
    cr = cr or 12
    local base = "Interface\\AddOns\\DungeonsForever\\Media\\LibHUI\\"
    local function corner(path, point, a)
        local t = f:CreateTexture(nil, "ARTWORK")
        t:SetTexture(path)
        t:SetVertexColor(0, 0, 0)
        t:SetAlpha(a)
        t:SetSize(cr, cr)
        t:SetPoint(point, f, point, 0, 0)
        return t
    end
    local tl = corner(base .. "HUIRoundCornerFill", "TOPLEFT", 0.0)
    local tr = corner(base .. "HUIRoundCornerFillTR", "TOPRIGHT", 0.80)
    local bl = corner(base .. "HUIRoundCornerFillBL", "BOTTOMLEFT", 0.0)
    local br = corner(base .. "HUIRoundCornerFillBR", "BOTTOMRIGHT", 0.80)
    local function hgrad()
        local t = f:CreateTexture(nil, "ARTWORK")
        t:SetTexture("Interface\\Buttons\\WHITE8x8")
        t:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, 0.0), CreateColor(0, 0, 0, 0.80))
        t:SetAlpha(1)
        return t
    end
    local te = hgrad()
    te:SetPoint("TOPLEFT", tl, "TOPRIGHT", 0, 0)
    te:SetPoint("TOPRIGHT", tr, "TOPLEFT", 0, 0)
    te:SetHeight(cr)
    local be = hgrad()
    be:SetPoint("BOTTOMLEFT", bl, "BOTTOMRIGHT", 0, 0)
    be:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT", 0, 0)
    be:SetHeight(cr)
    local lf = f:CreateTexture(nil, "ARTWORK")
    lf:SetTexture("Interface\\Buttons\\WHITE8x8")
    lf:SetVertexColor(0, 0, 0)
    lf:SetAlpha(0.0)
    lf:SetPoint("TOPLEFT", tl, "BOTTOMLEFT", 0, 0)
    lf:SetPoint("BOTTOMLEFT", bl, "TOPLEFT", 0, 0)
    lf:SetWidth(cr)
    local rt = f:CreateTexture(nil, "ARTWORK")
    rt:SetTexture("Interface\\Buttons\\WHITE8x8")
    rt:SetVertexColor(0, 0, 0)
    rt:SetAlpha(0.80)
    rt:SetPoint("TOPRIGHT", tr, "BOTTOMRIGHT", 0, 0)
    rt:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT", 0, 0)
    rt:SetWidth(cr)
    local ce = hgrad()
    ce:SetPoint("TOPLEFT", f, "TOPLEFT", cr, -cr)
    ce:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -cr, cr)
end

function DG.NewStatChip(rov)
    local f = CreateFrame("Frame", nil, rov)
    f:SetHeight(18)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(f, 6, "both", ns.hui.layer.L1)
    end
    f.ic = f:CreateTexture(nil, "OVERLAY", nil, 1)
    f.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    f.ic:SetSize(14, 14)
    f.ic:SetPoint("LEFT", f, "LEFT", 7, 0)
    f.ig = f:CreateTexture(nil, "OVERLAY", nil, 2)
    f.ig:SetSize(14, 14)
    f.ig:SetPoint("CENTER", f.ic, "CENTER", 0, 0)
    f.ig:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
    f.t = f:CreateFontString(nil, "OVERLAY")
    f.t:SetFont(ns.FONT, 11, "")
    f.t:SetPoint("LEFT", f.ic, "RIGHT", 4, 0)
    f:Hide()
    return f
end

local REAL_LEGACY_RING_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DFLegacyRing.tga"

function DG.NewRealAvatar(rov)
    local S = DG.REAL_AV
    local av = CreateFrame("Frame", nil, rov)
    av:SetSize(S, S)
    av:EnableMouse(true)
    av.ring = av:CreateTexture(nil, "ARTWORK")
    av.ring:SetAllPoints()
    av.ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\LibHUI\\HUICircle")
    av.legacyRing = av:CreateTexture(nil, "OVERLAY", nil, 0)
    av.legacyRing:SetTexture(REAL_LEGACY_RING_TEX)
    av.legacyRing:SetPoint("CENTER", av, "CENTER", 0, 0)
    av.legacyRing:SetSize(S + 4, S + 4)
    av.legacyRing:Hide()
    av.base = av:CreateTexture(nil, "ARTWORK")
    av.base:SetPoint("TOPLEFT", 2, -2)
    av.base:SetPoint("BOTTOMRIGHT", -2, 2)
    av.base:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\LibHUI\\HUICircle")
    av.base:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.07, 0.08, 0.10, 1))
    av.face = av:CreateTexture(nil, "ARTWORK")
    av.face:SetPoint("TOPLEFT", av.base, "TOPLEFT", 1, -1)
    av.face:SetPoint("BOTTOMRIGHT", av.base, "BOTTOMRIGHT", -1, 1)
    if av.CreateMaskTexture then
        local m = av:CreateMaskTexture(nil, "OVERLAY")
        m:SetAllPoints(av.face)
        m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        av.face:AddMaskTexture(m)
    end
    av.bDisc = av:CreateTexture(nil, "OVERLAY", nil, 1)
    av.bDisc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    av.bDisc:SetSize(18, 18)
    av.bDisc:SetPoint("BOTTOMRIGHT", av, "BOTTOMRIGHT", 4, -4)
    av.bDisc:Hide()
    av.bGlyph = av:CreateTexture(nil, "OVERLAY", nil, 2)
    av.bGlyph:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
    av.bGlyph:SetSize(18, 18)
    av.bGlyph:SetPoint("CENTER", av.bDisc, "CENTER", 0, 0)
    av.bGlyph:Hide()
    av:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(self.__zh or self.__en or "?", 1, 1, 1)
        local st = self.__state
        if st == "claimed" then
            GameTooltip:AddLine(L["已领取"],_G.DF_NS.VisualComp.RGB( 0.25, 0.85, 0.35))
        elseif st == "killed" then
            GameTooltip:AddLine(L["待拾取"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
        else
            GameTooltip:AddLine(L["未击杀"],_G.DF_NS.VisualComp.RGB( 0.60, 0.60, 0.60))
        end
        if self.__lv then
            GameTooltip:AddLine(format(L["等级%d"], self.__lv),_G.DF_NS.VisualComp.RGB( 0.70, 0.70, 0.70))
        end
        GameTooltip:Show()
    end)
    av:SetScript("OnLeave", function() GameTooltip:Hide() end)
    av:Hide()
    return av
end

function DG.PaintRealAvatar(av, d, g, b1, state)
    local en = g.en
    local disp = ns.BossModelDisplay and ns.BossModelDisplay[d.id] and ns.BossModelDisplay[d.id][en]
    local cr, cg, cb = 0.85, 0.85, 0.85
    local mm = ns.MapModule
    if mm and mm.BossColor then
        local r1, g1, b1c = mm.BossColor(d.id, en)
        if r1 then cr, cg, cb = r1, g1, b1c end
    end
    av.__en = en
    av.__zh = (b1 and (b1.zh or b1.en)) or en
    av.__lv = b1 and b1.lv or nil
    av.__state = state
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
        and ns.ForeverSkin.InHandbook and ns.ForeverSkin.InHandbook(av)
    if native then
        av.ring:Hide()
        if av.legacyRing then
            av.legacyRing:SetSize((av:GetWidth() or DG.REAL_AV) + 4, (av:GetHeight() or DG.REAL_AV) + 4)
            av.legacyRing:Show()
        end
    else
        if av.legacyRing then av.legacyRing:Hide() end
        av.ring:Show()
    end
    local face = av.face
    local okp = false
    if disp and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
        okp = pcall(SetPortraitTextureFromCreatureDisplayID, face, disp)
    end
    if not okp then
        face:SetTexture(mm and mm.PIN_BOSS_TEX or "Interface\\Icons\\INV_Misc_QuestionMark")
        face:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        face:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
    else
        face:SetVertexColor(1, 1, 1)
    end
    local dc, gk
    if state == "claimed" then
        av.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.40, 0.40, 0.40, 1))
        face:SetDesaturated(true)
        dc = DG.Q_OV_DONE
        av.bGlyph:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
        gk = { 0.043, 0.239, 0.102 }
    elseif state == "killed" then
        av.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb, 1))
        face:SetDesaturated(false)
        dc = DG.Q_OV_ACT
        av.bGlyph:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk")
        gk = { 0.227, 0.165, 0 }
    else
        av.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb, 1))
        face:SetDesaturated(false)
        dc = DG.Q_OV_TODO
        av.bGlyph:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl")
        gk = { 0.102, 0.102, 0.102 }
    end
    av.bDisc:SetVertexColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3], 1))
    av.bDisc:Show()
    av.bGlyph:SetVertexColor(_G.DF_NS.VisualComp.RGB(gk[1], gk[2], gk[3], 1))
    av.bGlyph:Show()
end

function DG.PaintRealOverview(d)
    local rov = U.dungeonRealOv
    if not rov then return end
    local rt = ns.RealTrack
    if not (d and rt) or d.raid then
        rov:Hide()
        return
    end
    local done, todo, none, total = rt.Counts(d.id)
    if not total or total <= 0 then
        rov:Hide()
        return
    end
    local db = DB()
    local collapsed = (db.realCollapsed == true)
    local gs = rt.Groups(d.id)
    local n = #gs
    local gap = 8
    rov.btn:SetText(collapsed and L["雷亚尔进度"] or (L["雷亚尔"] .. " · " .. L["今日进度"]))
    if collapsed then
        rov.bg:Hide()
        for i = 1, #rov.stats do rov.stats[i]:Hide() end
        for i = 1, #rov.avs do rov.avs[i]:Hide() end
        rov:SetSize((rov.btn:GetWidth() or 150) + 12, 34)
        rov.btn:ClearAllPoints()
        rov.btn:SetPoint("TOPRIGHT", rov, "TOPRIGHT", -6, -6)
        rov:Show()
        return
    end
    rov.bg:Show()
    local btnW = rov.btn:GetWidth() or 150
    local avRowW = 24 + n * DG.REAL_AV + math.max(0, n - 1) * gap
    local items = {
        { L["已领取"], done, { 0.48, 0.94, 0.48 }, DG.Q_OV_DONE, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark", { 0.043, 0.239, 0.102 } },
        { L["待拾取"], todo, { 1.00, 0.90, 0.50 }, DG.Q_OV_ACT, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk", { 0.227, 0.165, 0 } },
        { L["未击杀"], none, { 0.81, 0.79, 0.75 }, DG.Q_OV_TODO, "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl", { 0.102, 0.102, 0.102 } },
    }
    local cw = {}
    local chipsW = 24
    for idx = 1, 3 do
        local f = rov.stats[idx]
        local it = items[idx]
        f.t:SetText(it[1] .. " " .. it[2])
        f.t:SetTextColor(_G.DF_NS.VisualComp.RGB(it[3][1], it[3][2], it[3][3]))
        f.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(it[4][1], it[4][2], it[4][3], 1))
        f.ig:SetTexture(it[5])
        f.ig:SetVertexColor(_G.DF_NS.VisualComp.RGB(it[6][1], it[6][2], it[6][3], 1))
        local w = (f.t:GetStringWidth() or 20) + 34
        if w < 60 then w = 60 end
        cw[idx] = w
        chipsW = chipsW + w
    end
    chipsW = chipsW + 12
    rov:SetWidth(math.max(avRowW, chipsW, btnW + 16))
    local rowAv = -32
    local rowStat = rowAv - DG.REAL_AV - 4
    rov:SetHeight((-rowStat) + 18 + 6)
    rov.btn:ClearAllPoints()
    rov.btn:SetPoint("TOPRIGHT", rov, "TOPRIGHT", -8, -8)
    local avs = rov.avs or {}
    for i = 1, n do
        local g = gs[i]
        local av = avs[i]
        if av then
            local state = g.claimed and "claimed" or (g.killed and "killed" or "none")
            DG.PaintRealAvatar(av, d, g, g.members[1], state)
            av:ClearAllPoints()
            av:SetPoint("TOPRIGHT", rov, "TOPRIGHT", -(12 + (i - 1) * (DG.REAL_AV + gap)), rowAv)
            av:Show()
        end
    end
    for i = n + 1, #avs do avs[i]:Hide() end
    local right = -12
    for idx = 3, 1, -1 do
        local f = rov.stats[idx]
        f:SetWidth(cw[idx])
        f:ClearAllPoints()
        f:SetPoint("TOPRIGHT", rov, "TOPRIGHT", right, rowStat)
        f:Show()
        right = right - cw[idx] - 6
    end
    rov:Show()
end

function U:RefreshReal()
    if not U.dungeonBuilt then return end
    if U.dungeonListScroll and U.dungeonListScroll:IsShown() then DG.BuildList() end
    local d = U.dungeonDetailCur
    if d and U.dungeonDetail and U.dungeonDetail:IsShown() then DG.PaintRealOverview(d) end
end

local function PaintWishStar(bt, id)
    local gm = ns.GearModule
    local on = gm and gm.WishIs and id and gm.WishIs(id)
    bt.star:SetText(on and "★" or "☆")
    if on then
        bt.star:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
    else
        bt.star:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.58, 0.65, 1))
    end
end

DG.lootSideRows = DG.lootSideRows or {}

function DG.NewLootSideRow(parent)
    local r = CreateFrame("Button", nil, parent)
    r:SetHeight(DG.LOOT_SIDE_ROW_H)
    local carded = HuiCardFX(r, 6, 2)
    r.av = CreateFrame("Frame", nil, r)
    r.av:SetSize(30, 30)
    r.av:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.name = MakeFS(r, 14, C_TEXT, "LEFT")
    r.name:SetPoint("LEFT", r.av, "RIGHT", 6, 0)
    r.name:SetWordWrap(false)
    r.name:SetWidth(DG.LOOT_SIDE_W - 70)
    r.cnt = MakeFS(r, 12, C_GREY, "RIGHT")
    r.cnt:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH then
        local lv = (r:GetFrameLevel() or 0) + 2
        r.chipRare = ns.hui.MakeSolidChip(r, lv, ns.hui.ChipH(12))
        r.chipQuest = ns.hui.MakeSolidChip(r, lv, ns.hui.ChipH(12))
    end
    r:SetScript("OnClick", function(self)
        if self.__zh then DG.LootSideJump(self.__zh) end
    end)
    r:SetScript("OnEnter", function(self)
        if not carded then
            if self.__bg then self.__bg:Show() end
        elseif not self.__sel then
            HuiCardState(self, "hover")
        end
    end)
    r:SetScript("OnLeave", function(self)
        if not carded then
            if self.__bg then self.__bg:Hide() end
        else
            HuiCardState(self, self.__sel and "hover" or "norm")
        end
    end)
    if not carded then
        r.__bg = r:CreateTexture(nil, "BACKGROUND")
        r.__bg:SetAllPoints()
        r.__bg:SetColorTexture(1, 1, 1, 0.06)
        r.__bg:Hide()
    else
        HuiCardState(r, "norm")
    end
    if skin and not carded then skin.Register(r, "nav") end
    r:Hide()
    return r
end

DG.LOOT_BAR_GAP = 4
DG.LOOT_BAR_TRACK_W = 7
DG.LOOT_BAR_THUMB_W = 5
DG.LOOT_BAR_THUMB_MIN = 24

function DG.EnsureLootBar()
    if U.dungeonLootBar then return U.dungeonLootBar end
    local detail = U.dungeonDetail
    local sc = U.dungeonDetailScroll
    if not (detail and sc) then return nil end
    local hui = ns.hui
    local track = CreateFrame("Frame", nil, detail, "BackdropTemplate")
    local rail
    if hui and hui.BuildCapsule and hui.layer then
        rail = hui.BuildCapsule(track, 3, hui.layer.L2)
    else
        track:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        track:SetBackdropColor(0, 0, 0, 0.25)
        track:SetBackdropBorderColor(1, 1, 1, 0.08)
    end
    track:SetWidth(DG.LOOT_BAR_TRACK_W)
    track:SetFrameLevel((sc:GetFrameLevel() or 0) + 10)
    track:Hide()
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(DG.LOOT_BAR_THUMB_W)
    thumb:EnableMouse(true)
    local tp, tx = nil, nil
    if hui and hui.BuildCapsule and hui.layer then
        tp = hui.BuildCapsule(thumb, 2, hui.layer.L4)
    else
        tx = thumb:CreateTexture(nil, "OVERLAY")
        tx:SetAllPoints()
        tx:SetColorTexture(1, 1, 1, 0.30)
    end
    thumb:SetScript("OnEnter", function()
        if tp and hui and hui.layer then
            local L5 = hui.layer.L5
            for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L5[1], L5[2], L5[3])) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.45)
        end
    end)
    thumb:SetScript("OnLeave", function()
        if tp and hui and hui.layer then
            local L4 = hui.layer.L4
            for _, t in ipairs(tp) do t:SetVertexColor(_G.DF_NS.VisualComp.RGB(L4[1], L4[2], L4[3])) end
        elseif tx then
            tx:SetColorTexture(1, 1, 1, 0.30)
        end
    end)
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local cur = U.dungeonDetailScroll
        local ch = U.dungeonDetailChild
        if not (cur and ch) then return end
        local scale = UIParent and UIParent:GetEffectiveScale() or 1
        local cy0 = select(2, GetCursorPosition()) / scale
        local sc0 = cur:GetVerticalScroll()
        if type(sc0) ~= "number" then sc0 = 0 end
        self:SetScript("OnUpdate", function()
            local cy = select(2, GetCursorPosition()) / scale
            local trackH = track:GetHeight() - 2
            local span = trackH - thumb:GetHeight()
            if span <= 0 then return end
            local maxScroll = ch:GetHeight() - cur:GetHeight()
            if maxScroll <= 0 then return end
            cur:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
            DG.SyncLootBar()
            DG.CullLootCards()
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    if skin then skin.Scroll(track, thumb, rail, tp or tx) end
    thumb:Hide()
    DG.RaiseDetailChrome()
    U.dungeonLootBar = { track = track, thumb = thumb }
    return U.dungeonLootBar
end

function DG.SyncLootBar()
    local bar = U.dungeonLootBar
    if not bar then return end
    local track, thumb = bar.track, bar.thumb
    local cur = U.dungeonDetailScroll
    local ch = U.dungeonDetailChild
    local ok = cur and ch and cur:IsShown() and (U.dungeonTab or "loot") == "loot"
    if not ok then track:Hide() thumb:Hide() return end
    local viewH = cur:GetHeight()
    local contentH = ch:GetHeight()
    if type(viewH) ~= "number" or type(contentH) ~= "number" or viewH <= 0 or contentH <= viewH + 2 then
        track:Hide()
        thumb:Hide()
        return
    end
    local posX = -(DG.LOOT_BAR_GAP + DG.LOOT_BAR_TRACK_W - 18)
    if (U.lootView or "card") == "card" or not (U.dungeonLootSide and U.dungeonLootSide:IsShown()) then
        posX = posX - DG.LOOT_SIDE_W - DG.LOOT_SIDE_GAP
    end
    local anchor = U.dungeonDetail
    if anchor and anchor.GetWidth then
        local w = anchor:GetWidth()
        if type(w) ~= "number" or w <= 0 then anchor = nil end
    else
        anchor = nil
    end
    if not anchor then
        track:Hide()
        thumb:Hide()
        return
    end
    if posX ~= bar.__posX then
        bar.__posX = posX
        track:ClearAllPoints()
        track:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", posX, -(DG.SCROLL_Y + 2))
        track:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", posX, 2)
    end
    track:Show()
    thumb:Show()
    local vpos = cur.GetVerticalScroll and cur:GetVerticalScroll() or 0
    if type(vpos) ~= "number" then vpos = 0 end
    local trackH = track:GetHeight() - 2
    local maxScroll = contentH - viewH
    local frac = math.min(1, math.max(0, vpos / maxScroll))
    local th = math.max(DG.LOOT_BAR_THUMB_MIN, trackH * viewH / contentH)
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -1 - frac * (trackH - th))
end

function DG.EnsureLootSide()
    if U.dungeonLootSide then return U.dungeonLootSide end
    local detail = U.dungeonDetail
    if not detail then return nil end
    local sf = CreateFrame("ScrollFrame", nil, detail)
    if sf.SetClipsChildren then sf:SetClipsChildren(true) end
    sf:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, -DG.SCROLL_Y)
    sf:SetPoint("BOTTOMRIGHT", detail, "BOTTOMRIGHT", DG.LOOT_SIDE_W, 0)
    local sc = CreateFrame("Frame", nil, sf)
    sc:SetSize(DG.LOOT_SIDE_W, 10)
    sf:SetScrollChild(sc)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local ch = self:GetScrollChild()
        if not ch then return end
        local maxS = math.max(0, ch:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxS, self:GetVerticalScroll() - delta * 48)))
    end)
    sf.hdr = MakeFS(sc, DG.LOOT_FS_HDR, C_GOLD, "LEFT")
    sf.hdr:SetHeight(DG.LOOT_HDR_H)
    sf.hdr:SetJustifyV("MIDDLE")
    sf.hdr:SetPoint("TOPLEFT", sc, "TOPLEFT", 6, 0)
    sf.scroll = sc
    sf:Hide()
    U.dungeonLootSide = sf
    return sf
end

function DG.SetLootSideActive(on)
    local sc = U.dungeonDetailScroll
    local child = U.dungeonDetailChild
    local sf = U.dungeonLootSide
    if on then sf = sf or DG.EnsureLootSide() end
    if sc then
        sc:ClearAllPoints()
        if on then
            sc:SetPoint("TOPLEFT", U.dungeonDetail, "TOPLEFT", DG.LOOT_SIDE_X, -DG.SCROLL_Y)
        else
            sc:SetPoint("TOPLEFT", U.dungeonDetail, "TOPLEFT", 0, -DG.SCROLL_Y)
        end
        sc:SetPoint("BOTTOMRIGHT", U.dungeonDetail, "BOTTOMRIGHT", 0, 0)
    end
    if child then
        child:SetWidth(on and (DG.CHILD_W - DG.LOOT_SIDE_X) or DG.CHILD_W)
    end
    if sf then sf:SetShown(on and true or false) end
    if U.dungeonLootJumpHl then U.dungeonLootJumpHl:Hide() end
    DG.SyncLootBar()
end

function DG.PaintLootSide(sideList, selZh)
    local sf = U.dungeonLootSide
    if not sf then return end
    local n = #(sideList or {})
    if n > DG.LOOT_SIDE_MAX then n = DG.LOOT_SIDE_MAX end
    DG.__pls = { sf = sf, sc = sf.scroll, rows = DG.lootSideRows, list = sideList, sel = selZh, n = n, i = 0, y = -DG.LOOT_HDR_H, phase = 1 }
    DG.PaintLootSideStep()
end

function DG.LayoutBossLabel(r)
    if not r.__dfBaseWidth then return end
    if skin and skin.IsActive() then
        local room = r.__dfBaseWidth - 10 - FSW(r.cnt)
        skin.FitLabel(r.name,room,14,12)
    else
        r.name:SetWidth(r.__dfBaseWidth)
        if skin then r.name:SetFont(Fnt(14)) end
    end
end

function DG.PaintLootSideStep()
    local st = DG.__pls
    if not st then return end
    local sf, sc, rows, sideList = st.sf, st.sc, st.rows, st.list
    local t0 = debugprofilestop and debugprofilestop() or 0
    if st.phase == 1 then
        while st.i < st.n do
            st.i = st.i + 1
            local i = st.i
            if not rows[i] then
                rows[i] = DG.NewLootSideRow(sc)
            end
            if (debugprofilestop and debugprofilestop() or 0) - t0 >= 1.2 then
                if st.i < st.n then
                    DG.PushStep(DG.PaintLootSideStep)
                    DG.RunSteps()
                    return
                end
                break
            end
        end
        st.i = 0
        st.phase = 2
    end
    local id = U.dungeonDetailCur and U.dungeonDetailCur.id
    while st.i < st.n do
        st.i = st.i + 1
        local i = st.i
        local it = sideList[i]
        local r = rows[i]
        local y = st.y
        r:SetWidth(DG.LOOT_SIDE_W - 2)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", sc, "TOPLEFT", 1, y)
        r.__zh = it.zh
        r.__sel = (it.zh == st.sel) and true or false
        if skin then skin.Select(r, r.__sel) end
        r.name:SetText(it.zh)
        r.cnt:SetText(it.n > 0 and tostring(it.n) or "")
        local cr, cg, cb = 0.6, 0.62, 0.66
        if ns.MapModule and ns.MapModule.BossColor and it.en and id then
            cr, cg, cb = ns.MapModule.BossColor(id, it.en)
        end
        local disp = it.disp
        if ns.MapModule and ns.MapModule.PaintBossPin then
            ns.MapModule.PaintBossPin(r.av, disp, cr, cg, cb, 30)
        end
        if ns.MapModule and ns.MapModule.PaintBossDead then
            ns.MapModule.PaintBossDead(r.av, it.killed, 30)
        end
        local hasRare = it.rare and true or false
        local hasQuest = it.questTag and true or false
        local reserve = 10
        if r.chipRare then
            if hasRare then ns.hui.PaintSolidChip(r.chipRare, L["稀有"], { 0.80, 0.66, 1.00 }); r.chipRare:Show() else r.chipRare:Hide() end
            if hasQuest then ns.hui.PaintSolidChip(r.chipQuest, L["任务"], { 0.95, 0.78, 0.30 }); r.chipQuest:Show() else r.chipQuest:Hide() end
            r.chipRare:ClearAllPoints()
            r.chipRare:SetPoint("RIGHT", r.cnt, "LEFT", -6, 0)
            r.chipQuest:ClearAllPoints()
            if hasRare then
                r.chipQuest:SetPoint("RIGHT", r.chipRare, "LEFT", -4, 0)
            else
                r.chipQuest:SetPoint("RIGHT", r.cnt, "LEFT", -6, 0)
            end
            if hasRare then reserve = reserve + (r.chipRare:GetWidth() or 34) + 6 end
            if hasQuest then reserve = reserve + (r.chipQuest:GetWidth() or 34) + 4 end
        end
        r.__dfBaseWidth = DG.LOOT_SIDE_W - 30 - 8 - reserve
        DG.LayoutBossLabel(r)
        if it.rare then
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(0.81, 0.65, 1.0))
        else
            r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        end
        if r.__huiCard then
            HuiCardState(r, r.__sel and "hover" or "norm")
        elseif r.__bg then
            r.__bg:SetShown(r.__sel and true or false)
        end
        r:Show()
        st.y = y - (DG.LOOT_SIDE_ROW_H + DG.LOOT_SIDE_ROW_GAP)
        if (debugprofilestop and debugprofilestop() or 0) - t0 >= 1.2 then
            break
        end
    end
    if st.i < st.n then
        DG.PushStep(DG.PaintLootSideStep)
        DG.RunSteps()
        return
    end
    local n = st.n
    for k = n + 1, #rows do rows[k]:Hide() end
    sf.hdr:SetText("BOSS " .. n)
    sc:SetHeight(math.max(10, -st.y + 6))
    sf:SetVerticalScroll(0)
    DG.__pls = nil
end

function DG.LootSideJump(zh)
    if not zh then return end
    local target = U.dungeonLootAnchor and U.dungeonLootAnchor[zh]
    if type(target) ~= "number" then return end
    local sc = U.dungeonDetailScroll
    local child = U.dungeonDetailChild
    if not (sc and child) then return end
    U.dungeonLootSideSel = zh
    for _, rr in ipairs(DG.lootSideRows or {}) do
        if rr:IsShown() then
            rr.__sel = (rr.__zh == zh) and true or false
            if skin then skin.Select(rr, rr.__sel) end
            if rr.__huiCard then HuiCardState(rr, rr.__sel and "hover" or "norm")
            elseif rr.__bg then rr.__bg:SetShown(rr.__sel) end
        end
    end
    local maxS = math.max(0, child:GetHeight() - sc:GetHeight())
    local v = math.max(0, math.min(maxS, target - 4))
    sc:SetVerticalScroll(v)
    DG.CullLootCards()
    local hl = U.dungeonLootJumpHl
    if hl and child then
        local bot = U.dungeonLootGroupBot and U.dungeonLootGroupBot[zh]
        local h = (bot and bot > target) and (bot - target) or DG.LOOT_HDR_H
        hl:ClearAllPoints()
        hl:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -target)
        hl:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, -target)
        hl:SetHeight(h)
        hl:Show()
    end
end

function U:RenderDungeonLoot()
    local LF = ns.LootFilter
    local d = U.dungeonDetailCur
    local child, pool = U.dungeonDetailChild, U.dungeonDetailPool
    if not (d and child and pool) then return end
    local loot = (ns.DungeonLoot or {})[d.id] or {}
    if not DG.__chromeOnly then DG.__pendRows = {} DG.__vgen = (DG.__vgen or 0) + 1 end

    local bossSel = U.dungeonLootBoss or DB().dungeonLootBoss
    if (U.lootView or "list") ~= "card" then
        bossSel = nil
        U.dungeonLootBoss = nil
        DB().dungeonLootBoss = nil
    end
    if bossSel == DG.LOOT_TRASH then
        local has = false
        for _, s in ipairs(loot) do
            if DG.IsTrashSrc(s) then has = true break end
        end
        if not has then bossSel = nil end
    elseif bossSel then
        local seen = {}
        for _, nm in ipairs(DG.LootBossNames(loot)) do seen[nm] = true end
        if not seen[bossSel] then
            bossSel = nil
        end
    end
    U.dungeonLootBoss = bossSel
    DB().dungeonLootBoss = bossSel

    local srcs = loot
    if bossSel then
        srcs = {}
        for _, s in ipairs(loot) do
            if bossSel == DG.LOOT_TRASH then
                if DG.IsTrashSrc(s) then srcs[#srcs + 1] = s end
            elseif s[2] == bossSel then
                srcs[#srcs + 1] = s
            end
        end
    end

    local merged, byKey, seenItem = {}, {}, {}
    for _, s in ipairs(srcs) do
        local key = (s[1] or "") .. "\0" .. (s[2] or "")
        local g = byKey[key]
        if not g then
            g = { s[1], s[2], s[3], s[4], {} }
            byKey[key] = g
            merged[#merged + 1] = g
        end
        for _, it in ipairs(s[5] or {}) do
            local ik = key .. "\0" .. tostring(it[1])
            if not seenItem[ik] then
                seenItem[ik] = true
                g[5][#g[5] + 1] = it
            end
        end
    end
    srcs = merged

    local counts = { all = 0, weapon = 0, armor = 0, quest = 0, new = 0 }
    for _, s in ipairs(srcs) do
        for _, it in ipairs(s[5]) do
            counts.all = counts.all + 1
            local cat = DG.CatOf(it[1])
            if counts[cat] then counts[cat] = counts[cat] + 1 end
            if it[3] then counts.new = counts.new + 1 end
        end
    end

    local filter = U.dungeonFilter or "all"
    if filter ~= "all" and (not counts[filter] or counts[filter] == 0) then
        filter = "all"
        U.dungeonFilter = "all"
        DB().dungeonFilter = "all"
    end
    local equipOnly = U.lootEquipOnly and true or false
    local function passEquip(cat) return (not equipOnly) or cat == "weapon" or cat == "armor" end
    DG.__filterCounts = counts
    for i, key in ipairs(DG.FILTERS) do
        local bt = U.dungeonFilterBtns and U.dungeonFilterBtns[i]
        if bt then
            bt.__mode = "loot"
            local sel
            if i == 1 then
                bt.__key = "__typeMenu"
                bt:SetShown(true)
                sel = (filter ~= "all")
            else
                bt.__key = key
                bt:SetShown(false)
                sel = false
            end
            ns.hui.SetButtonSelected(bt, sel)
        end
    end
    for i = #DG.FILTERS + 1, #(U.dungeonFilterBtns or {}) do
        U.dungeonFilterBtns[i]:Hide()
    end
    if U.dungeonLootEquipBtn and ns.hui and ns.hui.SetButtonSelected then
        ns.hui.SetButtonSelected(U.dungeonLootEquipBtn, U.lootEquipOnly and true or false)
    end
    DG.ApplyLootDropdownChrome()
    if DG.__chromeOnly then return end

    local trashMode = bossSel == DG.LOOT_TRASH
    local bossMode = bossSel ~= nil and not trashMode
    local typeMode = bossMode or trashMode
    local bossEn, bossNpc
    local groups
    if typeMode then
        if bossMode then
            for _, s in ipairs(srcs) do
                if not bossEn and s[4] ~= "" then
                    bossEn, bossNpc = s[1], tonumber(s[4])
                end
            end
        end
        local byKey, tg = {}, {}
        for _, s in ipairs(srcs) do
            for _, it in ipairs(s[5]) do
                local cat = DG.CatOf(it[1])
                if (filter == "all" or cat == filter or (filter == "new" and it[3])) and passEquip(cat) then
                    local tk = DG.LootTypeKey(it[1])
                    local g = byKey[tk]
                    if not g then
                        g = { src = { "", tk, "", "", {} }, items = {}, trash = trashMode }
                        byKey[tk] = g
                        tg[#tg + 1] = g
                    end
                    g.items[#g.items + 1] = it
                end
            end
        end
        groups = tg
    else
        local named, special = {}, {}
        for _, s in ipairs(srcs) do
            local items = {}
            for _, it in ipairs(s[5]) do
                local cat = DG.CatOf(it[1])
                if (filter == "all" or cat == filter or (filter == "new" and it[3])) and passEquip(cat) then
                    items[#items + 1] = it
                end
            end
            local g = { src = s, items = items, trash = DG.IsTrashSrc(s) }
            if (not equipOnly) or #items > 0 then
                if s[4] ~= "" then named[#named + 1] = g else special[#special + 1] = g end
            end
        end
        groups = {}
        for _, g in ipairs(named) do groups[#groups + 1] = g end
        for _, g in ipairs(special) do groups[#groups + 1] = g end
    end

    local sideOn = (U.lootView or "list") ~= "card" and not bossMode and not trashMode
    DG.SetLootSideActive(sideOn)
    if sideOn then U.dungeonLootAnchor = {} U.dungeonLootGroupBot = {} end
    if U.dungeonLootSideFor ~= d.id then
        U.dungeonLootSideFor = d.id
        U.dungeonLootSideSel = nil
    end

    local hdr, rows = pool.hdr, pool.item
    local nH, nI, y = 0, 0, 0
    local cols = DG.LOOT_COLS
    local cw = DG.LOOT_CARD_W
    local stepX, stepY = cw + DG.LOOT_GAP_X, DG.LOOT_CARD_H + DG.LOOT_GAP_Y
    local tx = DG.LOOT_PAD_X + DG.LOOT_ICON + DG.LOOT_ICON_GAP
    if bossMode then
        cols, cw = DG.LOOT_COLS3, DG.LOOT_CARD_W3
        stepX = cw + DG.LOOT_GAP_X
    elseif sideOn then
        cols = DG.LOOT_COLS_LIST
    end

    local function makeRow()
        local r = CreateFrame("Button", nil, child, "BackdropTemplate")
        r:SetSize(cw, DG.LOOT_CARD_H)
        r:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        HuiCardFX(r, 12)
        if skin and skin.WardrobeCard then skin.WardrobeCard(r) end
        r:EnableMouse(true)
        r:EnableMouseWheel(true)
        r:SetScript("OnMouseWheel", function(self, delta)
            DG.WheelScroll(U.dungeonDetailScroll, U.dungeonDetailChild, delta)
        end)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(DG.LOOT_ICON, DG.LOOT_ICON)
        r.icon:SetPoint("LEFT", r, "LEFT", DG.LOOT_PAD_X, 0)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
        r.name = MakeFS(r, DG.LOOT_FS_NAME, C_TEXT, "LEFT")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", tx, -6)
        r.name:SetWidth(cw - tx - DG.LOOT_TEXT_R)
        r.name:SetWordWrap(false)
        r.wishBt = CreateFrame("Button", nil, r)
        r.wishBt:SetSize(24, 24)
        r.wishBt:SetPoint("RIGHT", r, "RIGHT", -4, 0)
        r.wishBt:EnableMouse(true)
        r.wishBt.star = MakeFS(r.wishBt, 20, C_GREY, "CENTER")
        r.wishBt.star:SetAllPoints()
        r.wishBt:SetScript("OnClick", function(self)
            local gm = ns.GearModule
            local row = self:GetParent()
            local id = row.__it and row.__it[1]
            if not (gm and gm.WishToggle and id) then return end
            gm.WishToggle(id)
            PaintWishStar(self, id)
            ns.PlaySound(1)
        end)
        r.wishBt:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            local gm = ns.GearModule
            local row = self:GetParent()
            local id = row.__it and row.__it[1]
            local on = gm and gm.WishIs and id and gm.WishIs(id)
            GameTooltip:SetText(on and L["移出心愿清单"] or L["加入心愿清单"], 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        r.wishBt:SetScript("OnLeave", function() GameTooltip:Hide() end)
        r.tag = MakeFS(r, DG.LOOT_FS_TAG, { 0.42, 0.94, 0.62 }, "RIGHT")
        r.tag:SetText(L["新"])
        r.tag:SetPoint("TOPRIGHT", r, "TOPRIGHT", -30, -6)
        r.tp = MakeFS(r, DG.LOOT_FS_SUB, C_GREY, "LEFT")
        r.tp:SetPoint("TOPLEFT", r, "TOPLEFT", tx, -26)
        r.tp.__baseX = tx
        r.tokMax = 6
        r.tokTokX = tx
        r.ch = MakeFS(r, DG.LOOT_FS_SUB, C_GREY, "RIGHT")
        r.ch:SetPoint("TOPRIGHT", r, "TOPRIGHT", -30, -26)
        r.note = MakeFS(r, DG.LOOT_FS_META, C_GREY, "LEFT")
        r.note:SetPoint("LEFT", r, "LEFT", 8, 0)
        r:SetScript("OnEnter", function(self)
            U.dungeonDetailHover = self
            if self.__huiCard then
                HuiCardState(self, (U.lootView or "list") == "card" and "flat" or "hover")
            elseif (U.lootView or "list") == "card" then
                self:SetBackdropColor(1, 1, 1, DG.LOOT_ROW_HOVER)
                self:SetBackdropBorderColor(1, 1, 1, 0)
            else
                self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE_HOVER)
            end
            if self.__it then DG.ShowItemTip(self, self.__it) end
        end)
        r:SetScript("OnLeave", function(self)
            if U.dungeonDetailHover == self then U.dungeonDetailHover = nil end
            self.__tipReshown = nil
            if self.__huiCard then
                HuiCardState(self, (U.lootView or "list") == "card" and "flat" or "norm")
            elseif (U.lootView or "list") == "card" then
                self:SetBackdropColor(1, 1, 1, 0)
                self:SetBackdropBorderColor(1, 1, 1, 0)
            else
                self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
            end
            GameTooltip:Hide()
        end)
        r:SetScript("OnClick", function(self, button) DG.ItemShiftClick(self, button) end)
        return r
    end

    local function takeRow(make, paint)
        nI = nI + 1
        local idx = nI
        local r = rows[idx]
        if r then
            DG.__pendRows[#DG.__pendRows + 1] = { idx = idx, paint = paint }
            return
        end
        DG.__pendRows[#DG.__pendRows + 1] = { idx = idx, make = make, paint = paint }
    end

    if (U.lootView or "list") == "card" then
        U:RenderDungeonLootCards(groups, filter, takeRow, makeRow, bossMode, bossEn, bossNpc)
        return
    end
    for _, g in ipairs(groups) do
        local items = g.items
        if filter == "all" or #items > 0 then
            local s = g.src
            nH = nH + 1
            local hd = hdr[nH]
            if not hd then
                hd = { name = MakeFS(child, DG.LOOT_FS_HDR, C_TEXT, "LEFT"),
                       cnt = MakeFS(child, DG.LOOT_FS_META, C_GREY, "RIGHT") }
                hdr[nH] = hd
            end
            local meta = s[3] or ""
            local lv = meta:match("(%d+)%s*级") or meta:match("(%d+)%s*級")
            local gnote
            local btag = DG.BossTagText(DG.BOSS_TAGS[tonumber(s[4] or "")])
            if btag then
                gnote = btag
            elseif meta:find("稀有", 1, true) or meta:find("Rare", 1, true) then gnote = L["稀有"]
            elseif meta:find("物件", 1, true) then gnote = L["物件"]
            elseif meta:find("任意敌人", 1, true) or meta:find("任意敵人", 1, true) then gnote = L["小怪"] end
            local htxt = s[2]
            if lv then htxt = htxt .. "  " .. lv .. L["级"] end
            if gnote then htxt = htxt .. "  " .. DG.Hex(C_GREY) .. gnote .. "|r" end
            hd.name:SetText(htxt)
            hd.name:ClearAllPoints()
            hd.name:SetHeight(DG.LOOT_HDR_H)
            hd.name:SetJustifyV("MIDDLE")
            hd.name:SetPoint("TOPLEFT", child, "TOPLEFT", 6, y)
            hd.__vtop, hd.__vh, hd.__vgen = -y, DG.LOOT_HDR_H, DG.__vgen
            hd.name:Show()
            hd.cnt:SetText(format(L["%d 件"], #items))
            hd.cnt:ClearAllPoints()
            hd.cnt:SetHeight(DG.LOOT_HDR_H)
            hd.cnt:SetJustifyV("MIDDLE")
            hd.cnt:SetPoint("TOPRIGHT", child, "TOPRIGHT", -6, y)
            hd.cnt:Show()
            if sideOn then
                U.dungeonLootAnchor = U.dungeonLootAnchor or {}
                U.dungeonLootAnchor[s[2]] = -y
            end
            y = y - DG.LOOT_HDR_H

            if #items == 0 then
                local baseY = y
                takeRow(makeRow, function(r)
                    r:SetSize(cw, DG.LOOT_CARD_H)
                    r.icon:Hide(); r.name:Hide(); r.tag:Hide(); r.tp:Hide(); r.ch:Hide()
                    if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(r.icon, nil) end
                    r.__it = nil
                    r.__dfSource = nil
                    DG.LayoutLootItem(r)
                    r:SetAlpha(1)
                    r.note:SetText(L["暂无掉落数据"])
                    r.note:Show()
                    if r.__huiCard then
                        HuiCardState(r, "norm")
                    else
                        r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                        r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
                    end
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", child, "TOPLEFT", 0, baseY)
                    r.__vtop, r.__vh, r.__vgen = -baseY, DG.LOOT_CARD_H, DG.__vgen
                    r:Show()
                end)
                y = y - stepY
            else
                local baseY = y
                local function paintRow(r, it, rx, ry)
                    r:SetSize(cw, DG.LOOT_CARD_H)
                    r.note:Hide()
                    r.icon:SetTexture(DG.ItemIcon(it[1]))
                    r.icon:Show()
                    if ns.hui and ns.hui.SetIconRing then
                        ns.hui.SetIconRing(r.icon, { ns.hui.QColor(DG.QualOf(it[1])) })
                    end
                    local nm, hasName = DG.ItemName(it[1])
                    r.name:SetText(nm)
                    if hasName then
                        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(DG.QColor(DG.QualOf(it[1]))))
                    else
                        r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                    end
                    r.__named = hasName
                    r.name:Show()
                    if not (skin and skin.IsActive()) then
                        r.name:SetWidth(cw - tx - 22)
                        FitName(r.name)
                    end
                    r.__dfSource = nil
                    r.tag:Hide()
                    if s and s[1] == "Plans" then
                        local src = DG.PlansSource(loot, it[1])
                        r.__dfSource = src ~= "" and src or nil
                        if not (skin and skin.IsActive()) then r.tp:SetText(r.__dfSource or DG.ItemMeta(it[1])) end
                    elseif not (skin and skin.IsActive()) then
                        r.tp:SetText(DG.ItemMeta(it[1]))
                    end
                    r.tp:Show()
                    if not (skin and skin.IsActive()) then
                        local tlist = DG.LootTokenItems(it[1]) or {}
                        local n = #tlist
                        if n > r.tokMax then n = r.tokMax end
                        if n > 0 then DG.EnsureTokIcons(r, n) end
                        local ticons = DG.__tokMap and DG.__tokMap[r]
                        if type(ticons) ~= "table" then ticons = nil end
                        for ti = 1, (ticons and #ticons or 0) do
                            local b = ticons[ti]
                            if ti <= n then
                                local iid = tlist[ti]
                                b.__iid = iid
                                b.tex:SetTexture(DG.ItemIcon(iid))
                                if ns.hui and ns.hui.SetIconRing then
                                    ns.hui.SetIconRing(b.tex, { ns.hui.QColor(DG.QualOf(iid)) })
                                end
                                b:Show()
                            else
                                b.__iid = nil
                                b:Hide()
                            end
                        end
                        r.tp:ClearAllPoints()
                        if n > 0 then
                            r.tp:SetPoint("TOPLEFT", r, "TOPLEFT", tx + n * 21 + 2, -26)
                        else
                            r.tp:SetPoint("TOPLEFT", r, "TOPLEFT", tx, -26)
                        end
                    end
                    r.ch:SetText(DG.Pct(it[2]) or "")
                    r.ch:Show()
                    r.__it = it
                    DG.LayoutLootItem(r)
                    PaintWishStar(r.wishBt, it[1])
                    if LF and LF.Apply then LF.Apply(r) end
                    if r.__huiCard then
                        HuiCardState(r, "norm")
                    else
                        r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                        r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
                    end
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", child, "TOPLEFT", rx, ry)
                    r.__vtop, r.__vh, r.__vgen = -ry, DG.LOOT_CARD_H, DG.__vgen
                    r:Show()
                end
                for i, it in ipairs(items) do
                    local rx = ((i - 1) % cols) * stepX
                    local ry = baseY - math.floor((i - 1) / cols) * stepY
                    takeRow(makeRow, function(r) paintRow(r, it, rx, ry) end)
                end
                y = y - math.ceil(#items / cols) * stepY
            end
            if sideOn then
                U.dungeonLootGroupBot = U.dungeonLootGroupBot or {}
                U.dungeonLootGroupBot[s[2]] = -y
            end
            y = y - DG.LOOT_GRP_GAP
        end
    end
    if sideOn then
        local sideList = {}
        local dispTbl = ns.BossModelDisplay and ns.BossModelDisplay[d.id]
        for _, g in ipairs(groups) do
            local s = g.src
            if filter == "all" or #(g.items or {}) > 0 then
                sideList[#sideList + 1] = {
                    zh = s[2] or "",
                    en = s[1] or "",
                    n = #(g.items or {}),
                    disp = dispTbl and s[1] and dispTbl[s[1]] or nil,
                    rare = ns.MapModule and ns.MapModule.RareBoss and ns.MapModule.RareBoss(d.id, s[1]) or false,
                    killed = (ns.MapModule and ns.MapModule.BossKilled and ns.MapModule.BossKilled(d.id, s[1])) and true or false,
                    questTag = DG.BOSS_TAGS[tonumber(s[4] or "")],
                }
            end
        end
        DG.PaintLootSide(sideList, U.dungeonLootSideSel)
        if not U.dungeonLootJumpHl then
            local hl = CreateFrame("Frame", nil, child)
            hl:SetFrameLevel((child:GetFrameLevel() or 1) + 5)
            hl:SetSize(child:GetWidth(), DG.LOOT_HDR_H)
            local pcs = {}
            local function hollowRing(cr, thick, alpha, outside, outExtra)
                local fill, border, covers = ns.hui.BuildRoundedBG(hl, cr, { 1, 0.82, 0.25, 0.0 }, "both", true, thick, true, outside, outExtra)
                if type(fill) == "table" then for _, t in ipairs(fill) do t:Hide() end end
                if type(covers) == "table" then for _, t in ipairs(covers) do t:Hide() end end
                if type(border) == "table" then
                    for _, t in ipairs(border) do
                        t:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.25))
                        t:SetAlpha(alpha)
                        t:Show()
                        pcs[#pcs + 1] = t
                    end
                end
            end
            if IsHui() and ns.hui and ns.hui.BuildRoundedBG then
                hollowRing(6, 1, 1.0, false, nil)
            end
            hl.__glow = pcs
            hl:Hide()
            U.dungeonLootJumpHl = hl
        end
        if U.dungeonLootJumpHl then
            if U.dungeonLootSideSel and U.dungeonLootAnchor and U.dungeonLootAnchor[U.dungeonLootSideSel] then
                local tgt = U.dungeonLootAnchor[U.dungeonLootSideSel]
                local bot = U.dungeonLootGroupBot and U.dungeonLootGroupBot[U.dungeonLootSideSel]
                local h = (bot and bot > tgt) and (bot - tgt) or DG.LOOT_HDR_H
                local hl = U.dungeonLootJumpHl
                hl:ClearAllPoints()
                hl:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -tgt)
                hl:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, -tgt)
                hl:SetHeight(h)
            else
                U.dungeonLootJumpHl:Hide()
            end
        end
    else
        if U.dungeonLootJumpHl then U.dungeonLootJumpHl:Hide() end
    end
    for i = nH + 1, #hdr do hdr[i].name:Hide(); hdr[i].cnt:Hide() end
    for i = nI + 1, #rows do rows[i]:Hide() end
    DG.FlushPendingRows()
    DG.CullLootCards()

    local note = U.dungeonDetailNote
    if nH == 0 then
        note:ClearAllPoints()
        note:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
        if #loot == 0 then
            note:SetText(L["尚未收录这个副本的 boss 名单，数据补上后会自动出现。"])
        else
            note:SetText(L["该分类下暂无掉落。"])
        end
        note:Show()
        y = y - 26
    else
        note:Hide()
    end

    for i = 1, #(pool.card or {}) do pool.card[i]:Hide() end

    local listH = math.max(10, -y + 12)
    if bossMode then
        listH = math.max(listH, DG.LootModelCardH() + DG.LOOT_GAP_Y)
        DG.PaintLootBossModel(d, bossSel, bossEn, bossNpc)
    else
        DG.HideLootBossModel()
    end
    child:SetHeight(listH)
    U.dungeonDetailScroll:SetVerticalScroll(0)
    DG.CullLootCards()
    DG.SyncLootBar()
end

function DG.LootCardUnits(groups, filter, fold, id, per, raidWide)
    local units = {}
    fold = fold or {}
    per = per or DG.LOOT_CARD_ITEMS_MAX
    for gi = 1, #groups do
        local g = groups[gi]
        local items = g.items or {}
        if filter == "all" or #items > 0 then
            local key = id .. "#" .. gi
            local closed = fold[key] and true or false
            local parts = 1
            if g.trash and not raidWide and #items > per then
                parts = math.ceil(#items / per)
            end
            for p = 1, parts do
                if not (closed and p > 1) then
                    local sub = items
                    if parts > 1 then
                        sub = {}
                        for k = (p - 1) * per + 1, math.min(p * per, #items) do
                            sub[#sub + 1] = items[k]
                        end
                    end
                    units[#units + 1] = { gi = gi, key = key, src = g.src,
                                          items = sub, all = items, closed = closed }
                end
            end
        end
    end
    return units
end

function U:RenderDungeonLootCards(groups, filter, takeRow, makeRow, bossMode, bossEn, bossNpc)
    DG.EnsureCardPool()
    local d = U.dungeonDetailCur
    local child, pool = U.dungeonDetailChild, U.dungeonDetailPool
    if not (d and child and pool and takeRow and makeRow) then return end
    local cards, rows = pool.card, pool.item
    if not (cards and rows) then return end
    if not DG.CardPoolReady() then return end
    local loot = (ns.DungeonLoot or {})[d.id] or {}
    DG.__pendRows = {}

    local cols = DG.LOOT_COLS
    local cw = DG.LOOT_CARD_W
    if bossMode then
        cols, cw = DG.LOOT_COLS3, DG.LOOT_CARD_W3
    end
    local stepX = cw + DG.LOOT_GAP_X
    local rowW = cw - DG.LOOT_CARD_PAD * 2
    local ix = DG.LOOT_CARD_PAD + DG.LOOT_ICON + DG.LOOT_ICON_GAP

    local raidWide = false
    local wideCols = DG.LOOT_COLS
    local wideStepY = DG.LOOT_CARD_H + DG.LOOT_CARD_ROW_GAP
    if raidWide then
        cols = 1
        cw = DG.CHILD_W
        stepX = 0
        rowW = math.floor((cw - DG.LOOT_CARD_PAD * 2 - (wideCols - 1) * DG.LOOT_GAP_X) / wideCols)
    end

    local fold = DB().dungeonLootFold
    if type(fold) ~= "table" then
        fold = {}
        DB().dungeonLootFold = fold
    end

    local colY = {}
    for c = 1, cols do colY[c] = 0 end

    local per = DG.LOOT_CARD_ITEMS_MAX
    local units = DG.LootCardUnits(groups, filter, fold, d.id, per, raidWide)

    if #units > (DG.LOOT_CARD_MAX or 0) then
        DG.LOOT_CARD_MAX = #units
        DG.PushStep(DG.BuildCardPool)
        DG.RunSteps()
        return
    end

    local nC, nR = 0, 0
    for ui = 1, #units do
        local u = units[ui]
        local items = u.items
        nC = nC + 1
        local card = cards[nC]
        if not card then break end
        local s = u.src
        local key = u.key
        local closed = u.closed
        local n = closed and 0 or #items
        local visRows = n
        if raidWide and n > 0 then visRows = math.ceil(n / wideCols) end
        local h = DG.LOOT_CARD_HDR_H + DG.LOOT_CARD_PAD
        if n > 0 then h = h + visRows * DG.LOOT_CARD_H + (visRows - 1) * DG.LOOT_CARD_ROW_GAP end
        local col = ((nC - 1) % cols) + 1
        local cx, cy = (col - 1) * stepX, colY[col]
        colY[col] = cy - (h + DG.LOOT_GAP_Y)

        local en = s[1] or ""
        local sub = s[3] or ""
        if sub ~= "" then en = (en ~= "" and (en .. " · " .. sub) or sub) end
        card.__gid = key
        card.hit.__key = key
        card.hit.__g = { gi = u.gi, items = u.all, srcName = s[2] or "", enName = en }
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", child, "TOPLEFT", cx, cy)
        card:SetSize(cw, h)
        card.__vtop, card.__vh, card.__vgen = -cy, h, DG.__vgen
        card.hit:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
        card.hit:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
        card.arrD:SetShown(not closed)
        card.arrU:SetShown(closed)
        card.cnt:SetText(format(L["%d 件"], closed and #u.all or #items))
        DG.LayoutLootHeading(card)
        card:Show()
        card.hit:SetHeight(DG.LOOT_CARD_MIN_H)

        for ii = 1, n do
            nR = nR + 1
            local it = items[ii]
            local rx = cx + DG.LOOT_CARD_PAD
            local ry = cy - DG.LOOT_CARD_HDR_H - (ii - 1) * (DG.LOOT_CARD_H + DG.LOOT_CARD_ROW_GAP)
            if raidWide then
                local cc = ((ii - 1) % wideCols) + 1
                local rr = math.floor((ii - 1) / wideCols)
                rx = rx + (cc - 1) * (rowW + DG.LOOT_GAP_X)
                ry = cy - DG.LOOT_CARD_HDR_H - rr * wideStepY
            end
            takeRow(makeRow, function(r)
                r:SetSize(rowW, DG.LOOT_CARD_H)
                r.note:Hide()
                r.icon:SetTexture(DG.ItemIcon(it[1]))
                r.icon:Show()
                if ns.hui and ns.hui.SetIconRing then
                    ns.hui.SetIconRing(r.icon, { ns.hui.QColor(DG.QualOf(it[1])) })
                end
                local nm, hasName = DG.ItemName(it[1])
                r.name:SetText(nm)
                if hasName then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(DG.QColor(DG.QualOf(it[1]))))
                else
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                end
                r.__named = hasName
                r.name:Show()
                r.name:SetWidth(rowW - ix - DG.LOOT_TEXT_R)
                r.tag:Hide()
                r.__dfSource = nil
                if not (skin and skin.IsActive()) then r.tp:SetText(DG.ItemMeta(it[1])) end
                r.tp:Show()
                r.ch:SetText(DG.Pct(it[2]) or "")
                r.ch:Show()
                r.__it = it
                DG.LayoutLootItem(r,true)
                PaintWishStar(r.wishBt, it[1])
                local LF = ns.LootFilter
                if LF and LF.Apply then LF.Apply(r) end
                if r.__huiCard then
                    HuiCardState(r, "flat")
                else
                    r:SetBackdropColor(1, 1, 1, 0)
                    r:SetBackdropBorderColor(1, 1, 1, 0)
                end
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", child, "TOPLEFT", rx, ry)
                r.__vtop, r.__vh, r.__vgen = -ry, DG.LOOT_CARD_H, DG.__vgen
                r:Show()
            end)
        end
    end

    for i = nC + 1, #cards do cards[i]:Hide() end
    for i = nR + 1, #rows do rows[i]:Hide() end
    DG.FlushPendingRows()
    DG.CullLootCards()
    for i = 1, #(pool.hdr or {}) do
        pool.hdr[i].name:Hide()
        pool.hdr[i].cnt:Hide()
    end

    local note = U.dungeonDetailNote
    if nC == 0 then
        note:ClearAllPoints()
        note:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
        if #loot == 0 then
            note:SetText(L["尚未收录这个副本的 boss 名单，数据补上后会自动出现。"])
        else
            note:SetText(L["该分类下暂无掉落。"])
        end
        note:Show()
    else
        note:Hide()
    end

    local bottom = 0
    for c = 1, cols do
        if colY[c] < bottom then bottom = colY[c] end
    end
    local cardH = math.max(10, -bottom + DG.LOOT_GAP_Y)
    if bossMode then
        cardH = math.max(cardH, DG.LootModelCardH() + DG.LOOT_GAP_Y)
        DG.PaintLootBossModel(d, U.dungeonLootBoss, bossEn, bossNpc)
    else
        DG.HideLootBossModel()
    end
    child:SetHeight(cardH)
    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
        DG.SyncLootBar()
    end
end

local LOOT_MODEL_LATE = { 0.6, 3.5 }

function DG.LootModelProbe(m)
    local ok, v = pcall(m.GetDisplayInfo, m)
    return (ok and type(v) == "number" and v ~= 0) or false
end

function DG.LootModelAlpha(m, v)
    if m.SetAlpha then pcall(m.SetAlpha, m, v) end
end

function DG.LootModelPose(m)
    pcall(m.SetRotation, m, math.rad(-15))
end

function DG.LootModelApply(m, npc, disp)
    if disp and type(m.SetDisplayInfo) == "function" then
        pcall(m.SetDisplayInfo, m, disp)
    elseif npc then
        if m.ClearModel then pcall(m.ClearModel, m) end
        pcall(m.SetCreature, m, npc)
    end
end

function DG.LootModelLateCheck(c, npc, disp)
    if type(C_Timer) ~= "table" or type(C_Timer.After) ~= "function" then return end
    local m = c and c.model
    if not m then return end
    for i = 1, #LOOT_MODEL_LATE do
        C_Timer.After(LOOT_MODEL_LATE[i], function()
            if not (c:IsShown() and c.__disp == disp and c.__npc == npc) then return end
            if DG.LootModelProbe(m) then return end
            if i < #LOOT_MODEL_LATE then
                DG.LootModelApply(m, npc, disp)
                DG.LootModelPose(m)
            else
                c.__disp, c.__npc = nil, nil
                m:Hide()
            end
        end)
    end
end

function DG.EnsureLootBossCard()
    local child = U.dungeonDetailChild
    if not child then return nil end
    local c = U.dungeonLootBossCard
    if c and c:GetParent() == child then return c end
    c = CreateFrame("Frame", nil, child, "BackdropTemplate")
    c:SetWidth(DG.LOOT_MODEL_W)
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    c:SetBackdropColor(0, 0, 0, 0)
    c:SetBackdropBorderColor(0, 0, 0, 0)
    if IsHui() and ns.hui and ns.hui.BuildRoundedBG then
        local base, border = ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L1, "both", true, 1)
        if skin then skin.Card(c,base,border,nil,true) end
    else
        c:SetBackdropColor(1, 1, 1, 0.03)
        c:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    c.name = MakeFS(c, DG.LOOT_FS_HDR, C_TEXT, "LEFT")
    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
    c.name:SetWidth(DG.LOOT_MODEL_W - 16)
    c.name:SetWordWrap(false)
    local m = CreateFrame("PlayerModel", nil, c)
    m:EnableMouse(false)
    m:EnableMouseWheel(false)
    if m.SetKeepModelOnHide then m:SetKeepModelOnHide(true) end
    m:SetPoint("TOPLEFT", c, "TOPLEFT", 6, -(DG.LOOT_CARD_HDR_H + 6))
    m:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -6, 6)
    m:Hide()
    c.model = m
    c:Hide()
    U.dungeonLootBossCard = c
    return c
end

function DG.LootModelCardH()
    local sc = U.dungeonDetailScroll
    local vh = sc and sc.GetHeight and sc:GetHeight()
    if type(vh) == "number" and vh > 0 then
        return math.floor(vh - PAGE_INSET - DG.GUTTER)
    end
    return DG.LOOT_MODEL_H
end

function DG.PaintLootBossModel(d, bossSel, bossEn, bossNpc)
    local c = DG.EnsureLootBossCard()
    if not (c and c.model) then return end
    if not U.dungeonDetailChild then return end
    c:SetHeight(DG.LootModelCardH())
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", U.dungeonDetailChild, "TOPLEFT", DG.LOOT_MODEL_X, 0)
    c.name:SetText(bossSel or "")
    c:Show()
    local m = c.model
    local row = (d and ns.BossModelDisplay and ns.BossModelDisplay[d.id]) or nil
    local disp = (row and bossEn) and row[bossEn] or nil
    if not bossNpc and not disp then
        m:Hide()
        c.__disp, c.__npc = nil, nil
        return
    end
    m:Show()
    if c.__disp ~= disp or c.__npc ~= bossNpc then
        c.__disp, c.__npc = disp, bossNpc
        DG.LootModelApply(m, bossNpc, disp)
        DG.LootModelPose(m)
        DG.LootModelLateCheck(c, bossNpc, disp)
    end
end

function DG.HideLootBossModel()
    local c = U.dungeonLootBossCard
    if c then c:Hide() end
end

function DG.LootFoldToggle(key)
    local s = DB()
    local f = s.dungeonLootFold
    if type(f) ~= "table" then
        f = {}
        s.dungeonLootFold = f
    end
    f[key] = (not f[key]) or nil
    local sc = ns.DungeonUI and ns.DungeonUI.dungeonDetailScroll
    local keep = sc and sc:GetVerticalScroll() or 0
    ns.DungeonUI:RenderDungeonLoot()
    if sc then sc:SetVerticalScroll(keep) end
    ns.PlaySound(1)
end

function U:SetLootEquipOnly(on)
    U.lootEquipOnly = on and true or false
    DB().lootEquipOnly = U.lootEquipOnly
    U:RenderDungeonLoot()
    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
    end
    if U.dungeonLootEquipBtn and ns.hui and ns.hui.SetButtonSelected then
        ns.hui.SetButtonSelected(U.dungeonLootEquipBtn, U.lootEquipOnly)
    end
    ns.PlaySound(1)
end

function U:SetLootView(v)
    local nv = (v == "card") and "card" or "list"
    U.lootView = nv
    DB().lootView = nv
    if nv == "card" then DG.EnsureCardPool() end
    U:RefreshLootViewBtns()
    U:RenderDungeonLoot()
    if U.dungeonDetailScroll then
        U.dungeonDetailScroll:SetVerticalScroll(0)
        DG.CullLootCards()
    end
    ns.PlaySound(1)
end

function U:RefreshLootViewBtns()
    local cur = U.lootView or "list"
    for i = 1, #(U.dungeonLootViewBtns or {}) do
        local bt = U.dungeonLootViewBtns[i]
        if bt then
            local sel = (bt.__lootView == cur)
            ns.hui.SetButtonSelected(bt, sel)
        end
    end
end

function DG.QLFn(name)
    local fn = C_QuestLog and C_QuestLog[name]
    if type(fn) == "function" then return fn end
    return nil
end

function DG.QLCall(name, id)
    if id == nil then return nil end
    local fn = DG.QLFn(name)
    if not fn then return nil end
    local ok, v = pcall(fn, id)
    if ok then return v end
    return nil
end

DG.questDoneCache = {}
DG.questDoneStamp = {}
function DG.QuestSnapReset()
    DG.questDoneSet = nil
    DG.questDoneCache = {}
    DG.questDoneStamp = {}
end
function DG.BuildQuestSnap()
    DG.QuestSnapReset()
    local fn = DG.QLFn("GetAllCompletedQuestIDs")
    if not fn then return false end
    local ok, list = pcall(fn)
    if not ok or type(list) ~= "table" then return false end
    local set = {}
    for i = 1, #list do
        local q = list[i]
        if q then set[q] = true end
    end
    DG.questDoneSet = set
    return true
end

function DG.InvalidateQuestDone(doneID)
    DG.questDoneCache = {}
    DG.questDoneStamp = {}
    DG.questRev = (DG.questRev or 0) + 1
    local v = tonumber(doneID)
    if v then
        DG.questDoneCache[v] = true
        if DG.questDoneSet then DG.questDoneSet[v] = true end
    end
end

DG.QUEST_DONE_BY_ITEM = { [9240] = 9240 }

local function ItemDoneNow(id)
    if ItemDoneSaved(id) then return true end
    local item = DG.QUEST_DONE_BY_ITEM[id]
    if item and DG.BagItemCount(item) > 0 then
        SaveItemDone(id)
        return true
    end
    return false
end

function DG.SyncItemDone()
    for id in pairs(DG.QUEST_DONE_BY_ITEM) do
        if not ItemDoneSaved(id) then
            local item = DG.QUEST_DONE_BY_ITEM[id]
            if DG.BagItemCount(item) > 0 then SaveItemDone(id) end
        end
    end
end

local function QuestTurnedInSaved(qid)
    local t = DB().charQuestDone
    if type(t) ~= "table" then return false end
    local mine = t[CharKey()]
    if type(mine) ~= "table" then return false end
    return mine[qid] == true
end

local function SaveQuestTurnedIn(qid)
    if type(qid) ~= "number" then return end
    local s = DB()
    if type(s.charQuestDone) ~= "table" then s.charQuestDone = {} end
    local key = CharKey()
    if type(s.charQuestDone[key]) ~= "table" then s.charQuestDone[key] = {} end
    s.charQuestDone[key][qid] = true
end

function DG.QuestTurnedInSaved(id)
    if not id then return false end
    return QuestTurnedInSaved(id)
end

function DG.QuestDone(id)
    if not id then return false end
    local sim = DG.questSim
    if sim then
        local st = sim[id]
        if st ~= nil then return st == "done" end
    end
    if DG.QUEST_DONE_BY_ITEM[id] and ItemDoneNow(id) then return true end
    if DG.questDoneCache[id] == true then return true end
    local set = DG.questDoneSet
    if set and set[id] then return true end
    local gt = type(GetTime) == "function" and GetTime() or 0
    local now = type(gt) == "number" and gt or 0
    local stamp = DG.questDoneStamp[id]
    if DG.questDoneCache[id] == false and stamp and (now - stamp) < 2 then return false end
    local v = (DG.QLCall("IsQuestFlaggedCompleted", id) == true)
    DG.questDoneCache[id] = v
    if v then
        DG.questDoneStamp[id] = nil
    else
        DG.questDoneStamp[id] = now
    end
    return v
end
function DG.IsOptPre(mid, pid)
    local t = ns.DungeonQuestOptPre
    if not (t and t[mid]) then return false end
    for i = 1, #t[mid] do
        if t[mid][i] == pid then return true end
    end
    return false
end
function DG.QuestActive(id)
    if not id then return false end
    local sim = DG.questSim
    if sim then
        local st = sim[id]
        if st ~= nil then return st == "active" end
    end
    return DG.QLCall("IsOnQuest", id) == true
end
function DG.QuestReady(id)
    if not id then return false end
    local sim = DG.questSim
    if sim then
        local st = sim[id]
        if st ~= nil then return st == "ready" end
    end
    if DG.QuestDone(id) then return false end
    if not DG.QuestActive(id) then return false end
    local fn = C_QuestLog and C_QuestLog.ReadyForTurnIn
    if not fn then return false end
    local ok, r = pcall(fn, id)
    return ok and r == true
end
DG.questSim = nil
DG.QUEST_SIM_CYCLE = { "done", "ready", "active", "none" }
DG.QUEST_SIM_TEXT = { done = ns.TR("已完成"), ready = ns.TR("完成未上交"), active = ns.TR("已接取"), none = ns.TR("未接取") }
function DG.SimQuests(key, mode)
    local d
    for _, x in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
        if x.id == key then d = x break end
    end
    if not d then return nil end
    if mode ~= "done" and mode ~= "ready" and mode ~= "active" and mode ~= "none" then mode = nil end
    local list = DG.QuestList(d)
    local sim, out = {}, {}
    for i = 1, #list do
        local id = list[i][1]
        if type(id) == "number" then
            local st = mode or DG.QUEST_SIM_CYCLE[((i - 1) % 4) + 1]
            sim[id] = st
            out[#out + 1] = { id = id, st = st }
        end
    end
    local nq = #out
    for i = 1, #list do
        local pre = list[i][9]
        if type(pre) == "table" then
            for k = 1, #pre do
                local pid = tonumber(pre[k])
                if pid and not sim[pid] then
                    nq = nq + 1
                    local st = mode or DG.QUEST_SIM_CYCLE[((nq - 1) % 4) + 1]
                    sim[pid] = st
                    out[#out + 1] = { id = pid, st = st }
                end
            end
        end
    end
    DG.questSim = sim
    DG.questRev = (DG.questRev or 0) + 1
    return d, out
end
function DG.ClearQuestSim()
    DG.questSim = nil
    DG.questRev = (DG.questRev or 0) + 1
end
if type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERQUESTSIM1 = "/dfsim"
    SLASH_DUNGEONSFOREVERQUESTSIM2 = "/dfsimq"
    SlashCmdList["DUNGEONSFOREVERQUESTSIM"] = function(msg)
        local a, b = tostring(msg or ""):match("^%s*(%S*)%s*(%S*)")
        a = (a or ""):lower()
        b = (b or ""):lower()
        local head = (_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册·任务模拟]|r "))
        if a == "off" or a == "0" or a == "clear" then
            DG.ClearQuestSim()
            if U.dungeonBuilt and U.dungeonDetailCur then U:RenderDungeonQuests() end
            print(head .. ns.TR("模拟已关闭，恢复真实任务状态。"))
            return
        end
        local key = (a == "" or a == "demo" or a == "on") and "hall_of_thanes" or a
        local d, out = DG.SimQuests(key, b)
        if not d then
            print(head .. string.format(ns.TR("找不到副本 %s。用法：/dfsim [副本id] [done|ready|active|none] / /dfsim off"), key))
            return
        end
        local n = out and #out or 0
        if ns.ShowDungeonDetail then ns.ShowDungeonDetail(d.id) end
        U.dungeonQFlow = nil
        U.dungeonQView = "overview"
        if U.dungeonBuilt then U:RenderDungeonQuests() end
        local sub = (b == "done" or b == "ready" or b == "active" or b == "none") and string.format(ns.TR("全部 %s"), DG.QUEST_SIM_TEXT[b]) or ns.TR("四态轮转")
        print(head .. string.format(ns.TR("%s · %d 条任务 · %s"), d.name or key, n, sub))
        for i = 1, n do
            local e = out[i]
            local nm = DG.QuestName(e.id)
            print(("  " .. _G.DF_NS.VisualComp.Code("9a9a9a")) .. i .. ".|r " .. tostring(nm) .. "  |cff" .. (e.st == "done" and "40d95a" or (e.st == "ready" and "26d1c7" or (e.st == "active" and "ffd100" or "8c8c8c"))) .. DG.QUEST_SIM_TEXT[e.st] .. "|r")
        end
    end
end
DG.__qWatch = {}
DG.__qDataHooks = {}
function DG.OnQuestData(id)
    local MM = ns.MapModule
    if MM and MM.OnQuestData then MM.OnQuestData(id) end
    local hl = DG.__qDataHooks
    if hl then
        for i = 1, #hl do
            local fn = hl[i]
            if type(fn) == "function" then pcall(fn, id) end
        end
    end
end
function DG.RequestQuest(id)
    if type(id) ~= "number" or id < 1 or id ~= math.floor(id) then return end
    if not DG.__qEvt then
        local ev = CreateFrame("Frame")
        pcall(ev.RegisterEvent, ev, "QUEST_DATA_LOAD_RESULT")
        ev:SetScript("OnEvent", function(_, _, qid)
            if qid then
                C_Timer.After(0, function() DG.OnQuestData(qid) end)
            end
        end)
        DG.__qEvt = ev
    end
    if not DG.__qAsked[id] then
        DG.__qAsked[id] = true
        if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
            pcall(C_QuestLog.RequestLoadQuestByID, id)
        end
        local n0 = DG.QLCall("GetTitleForQuestID", id)
        if type(n0) == "string" and n0 ~= "" then
            DG.OnQuestData(id)
            return
        end
    end
    if not (C_Timer and C_Timer.After) then return end
    if DG.__qWatch[id] then return end
    DG.__qWatch[id] = true
    for _, d in ipairs({ 0.3, 0.8, 1.5, 3 }) do
        C_Timer.After(d, function()
            local n = DG.QLCall("GetTitleForQuestID", id)
            if type(n) == "string" and n ~= "" then
                DG.__qWatch[id] = nil
                DG.OnQuestData(id)
            elseif d == 3 then
                DG.__qWatch[id] = nil
            end
        end)
    end
end
function DG.QuestName(id)
    if not id then return nil, false end
    if type(id) ~= "number" then return tostring(id), false end
    local n = DG.QLCall("GetTitleForQuestID", id)
    if type(n) == "string" and n ~= "" then return ns.Dot(n), true end
    if not DG.__qAsked[id] then
        DG.__qAsked[id] = true
        if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
            pcall(C_QuestLog.RequestLoadQuestByID, id)
        end
        n = DG.QLCall("GetTitleForQuestID", id)
        if type(n) == "string" and n ~= "" then return ns.Dot(n), true end
    end
    local ex = ns.EnsureDungeonQuestExtInfo()[id]
    if ex and type(ex.nm) == "string" and ex.nm ~= "" then return ex.nm, true end
    return format(L["任务 #%d"], id), false
end
function DG.QuestLevel(id)
    local n = DG.QLCall("GetQuestDifficultyLevel", id)
    if type(n) == "number" and n > 0 then return n end
    return nil
end
function DG.QuestLink(id, lvl)
    if not id or type(GetQuestLink) ~= "function" then return nil end
    local ok, s = pcall(GetQuestLink, id)
    if ok and type(s) == "string" and s ~= "" then return s end
    local title = DG.QLCall("GetTitleForQuestID", id)
    if type(title) ~= "string" or title == "" then title = "?" end
    return format((_G.DF_NS.VisualComp.Code("ffff00") .. "|Hquest:%d:%d|h[%s]|h|r"), id, lvl or 1, title)
end

DG.__qDataAsked = DG.__qDataAsked or {}
function DG.QuestPreChains(qid, maxChains, maxDepth)
    local limitC = maxChains or 6
    local limitD = maxDepth or 30
    local function rowOf(id)
        if type(id) ~= "number" then return nil end
        local r = DG.QuestRowByID(id) or DG.ExtQuestRow(id)
        if not r and ns.DungeonQuestPreExtra then
            local ex = ns.DungeonQuestPreExtra[id]
            if ex then r = { [1] = id, [9] = ex } end
        end
        return r
    end
    local function preOf(id)
        local r = rowOf(id)
        if not r then return nil end
        local p = r[9]
        if type(p) ~= "table" then return nil end
        return DG.PreForSide(p, DG.ViewSide())
    end
    local chains = {}
    local function walk(id, path)
        if #chains >= limitC then return end
        local p = preOf(id)
        local nxt
        if p then
            for i = 1, #p do
                local seg = p[i]
                if type(seg) == "number" or type(seg) == "string" then
                    nxt = nxt or {}
                    nxt[#nxt + 1] = seg
                end
            end
        end
        if not nxt then
            local ch = {}
            for k = #path, 1, -1 do ch[#ch + 1] = path[k] end
            chains[#chains + 1] = ch
            return
        end
        if #path >= limitD then return end
        for i = 1, #nxt do
            local seg = nxt[i]
            local dup = false
            for k = 1, #path do
                if path[k] == seg then dup = true break end
            end
            if not dup then
                path[#path + 1] = seg
                walk(seg, path)
                path[#path] = nil
            end
        end
    end
    local roots = preOf(qid)
    if roots then
        for i = 1, #roots do
            local seg = roots[i]
            if type(seg) == "number" or type(seg) == "string" then
                walk(seg, { seg })
            end
        end
    end
    return chains
end

function DG.PrefetchQuestData(list)
    local req = DG.QLFn("RequestLoadQuestByID")
    if not req then return end
    for i = 1, #(list or {}) do
        local id = type(list[i]) == "table" and list[i][1] or nil
        if id and not DG.__qDataAsked[id] then
            DG.__qDataAsked[id] = true
            pcall(req, id)
        end
    end
end

function DG.AskQuestData(id)
    if id == nil or DG.__qDataAsked[id] then return end
    DG.__qDataAsked[id] = true
    local req = DG.QLFn("RequestLoadQuestByID")
    if req then pcall(req, id) end
end

function DG.DifficultyColor(level)
    if type(level) ~= "number" or type(GetQuestDifficultyColor) ~= "function" then return nil end
    local ok, c1, c2, c3 = pcall(GetQuestDifficultyColor, level)
    if not ok then return nil end
    if type(c1) == "table" and type(c1.r) == "number" then
        return { c1.r, c1.g, c1.b }
    end
    if type(c1) == "number" and type(c2) == "number" and type(c3) == "number" then
        return { c1, c2, c3 }
    end
    return nil
end

function DG.ExtQuestRow(pid)
    local info = ns.EnsureDungeonQuestExtInfo()[pid]
    local mq = DG.QuestRowByID(pid)
    local oq = ns.DungeonQuestObj
    if type(oq) ~= "table" then oq = nil end
    local otxt = oq and oq[pid] or nil
    if not info and not mq and not otxt then return nil end
    if not info then info = {} end
    local req
    if info.goals then
        for _, g in ipairs(info.goals) do
            if g[1] == "i" then
                req = req or {}
                req[#req + 1] = g[2]
            end
        end
    elseif mq and type(mq[14]) == "table" then
        req = mq[14]
    end
    local lv = info.lv or (mq and mq[3])
    local lvStd = info.lvStd or (mq and mq[4])
    local diff
    if lv and lvStd then
        local t1 = lv
        local t2 = math.max(t1 + 1, lv + 3)
        local t3 = math.max(t2 + 1, lvStd - 2)
        local t4 = math.max(t3 + 1, lvStd + 3)
        local t5 = math.max(t4 + 1, lvStd + 7)
        diff = { { t1, 1 }, { t2, 2 }, { t3, 3 }, { t4, 4 }, { t5, 5 } }
    end
    local pre = info.pre
    if not pre and ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[pid] then
        local ex = ns.DungeonQuestPreExtra[pid]
        if type(ex) == "table" and type(ex[1]) == "number" then
            pre = {}
            for i = 1, #ex do
                if type(ex[i]) == "number" then pre[#pre + 1] = ex[i] end
            end
        end
    end
    if not pre and mq and type(mq[9]) == "table" then pre = mq[9] end
    local npc = info.npc or (mq and mq[5])
    local obj = info.obj or (mq and mq[11]) or nil
    if not obj then obj = otxt end
    return {
        pid, info.side or (mq and mq[2]), lv, lvStd, npc, info.zone or (mq and mq[6]), nil,
        info.si or (mq and mq[8]) or nil, pre,
        info.rew or (mq and mq[10]) or nil,
        obj,
        info.text or (mq and mq[12]) or nil,
        diff, req,
        info.cls or (mq and mq[15]) or nil,
        info.npcid or (mq and mq[16]) or nil,
        info.npc or (mq and mq[17]) or npc,
        info.gains or (mq and mq[18]) or nil,
        true, obj,
    }
end

function DG.QuestDescription(id)
    if id == nil then return nil end
    DG.AskQuestData(id)
    local d = DG.QLCall("GetQuestDescription", id)
    if type(d) == "string" and d ~= "" then return ns.Dot(d) end
    local link = DG.QuestLink(id)
    if not link then return nil end
    local title = DG.QLCall("GetTitleForQuestID", id)
    local function take(txt, parts)
        if txt == "" or txt:find("^%s*$") or txt:find("^　*$")
           or txt:find("^任务等级") or txt:find("^Level ") or txt:find("^等级")
           or txt:find("你已经在做") or txt:find("你已经完成")
           or txt:find("^You are already") or txt:find("^You have already") then
            return parts
        end
        parts = parts or {}
        parts[#parts + 1] = txt
        return parts
    end
    local parts
    if type(C_TooltipInfo) == "table" and type(C_TooltipInfo.GetHyperlink) == "function" then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
        if ok and type(data) == "table" and type(data.lines) == "table" then
            local start = 0
            for i = 1, #data.lines do
                local ln = data.lines[i]
                local txt = (type(ln) == "table" and type(ln.leftText) == "string") and ln.leftText or nil
                if txt and title and txt ~= "" and txt:find(title, 1, true) then
                    start = i
                    break
                end
            end
            for i = start + 1, #data.lines do
                local ln = data.lines[i]
                local txt = (type(ln) == "table" and type(ln.leftText) == "string") and ln.leftText or nil
                if txt and (txt:find("^要求") or txt:find("^Requirements")
                   or txt:find("^任务 ID") or txt:find("^Quest ID")) then
                    break
                end
                if txt then parts = take(txt, parts) end
            end
        end
    end
    if not parts or #parts == 0 then return nil end
    return ns.Dot(table.concat(parts, "\n"))
end

DG.GAINS_FALLBACK = false

function DG.Thousand(n)
    local s = tostring(n)
    local k = #s % 3
    local out = (k > 0 and s:sub(1, k)) or ""
    for i = k + 1, #s, 3 do
        out = out .. (out ~= "" and "," or "") .. s:sub(i, i + 2)
    end
    return out
end

function DG.QuestRewardXP(id)
    if id == nil or type(GetQuestLogRewardXP) ~= "function" then return nil end
    local ok, v = pcall(GetQuestLogRewardXP, id)
    if ok and type(v) == "number" and v > 0 then return v end
    return nil
end

function DG.QuestRewardMoney(id)
    if id == nil or type(GetQuestLogRewardMoney) ~= "function" then return nil end
    local ok, v = pcall(GetQuestLogRewardMoney, id)
    if ok and type(v) == "number" and v > 0 then return v end
    return nil
end

function DG.QuestObjectiveList(id)
    if id == nil then return nil end
    local fn = DG.QLFn("GetQuestObjectives")
    if not fn then return nil end
    local ok, list = pcall(fn, id)
    if not ok or type(list) ~= "table" then return nil end
    local out = {}
    for _, o in ipairs(list) do
        if type(o) == "table" and type(o.text) == "string" and o.text ~= "" then
            local need = tonumber(o.numRequired) or 0
            local done = tonumber(o.numFulfilled)
            if done == nil then done = (o.finished and need) or 0 end
            out[#out + 1] = { ns.Dot(o.text), done, need }
        end
    end
    if #out == 0 then return nil end
    return out
end

function DG.QuestObjectives(id)
    local list = DG.QuestObjectiveList(id)
    if not list then return nil end
    local parts = {}
    for _, ob in ipairs(list) do
        local need = ob[3]
        if need > 0 and not ob[1]:find("%d+/%d+") then
            parts[#parts + 1] = format("%s（%d/%d）", ob[1], ob[2], need)
        else
            parts[#parts + 1] = ob[1]
        end
    end
    return table.concat(parts, "\n")
end

function DG.BagItemCount(itemID)
    if type(itemID) ~= "number" then return 0 end
    if ns.BagCache and type(ns.BagCache.Count) == "function" then
        return ns.BagCache.Count(itemID, "bank")
    end
    local gen = DG.__bagGen or 0
    local cache = DG.__bagCnt
    if not cache or cache.gen ~= gen then
        cache = { gen = gen }
        DG.__bagCnt = cache
    end
    local hit = cache[itemID]
    if hit ~= nil then return hit end
    local n = 0
    local api = C_Item
    if api and api.GetItemCount then
        local ok, got = pcall(api.GetItemCount, itemID, true, false, false)
        if ok then
            n = tonumber(got) or 0
        end
    end
    if n < 0 then n = 0 end
    cache[itemID] = n
    return n
end

function DG.ItemObjectiveProgress(questID, itemID)
    if questID == nil or itemID == nil then return nil end
    local nm, ok = DG.ItemName(itemID)
    if not ok then return nil end
    local list = DG.QuestObjectiveList(questID)
    if not list then return nil end
    for _, ob in ipairs(list) do
        if ob[3] > 0 and ob[1]:find(nm, 1, true) then
            local have = DG.BagItemCount(itemID)
            if ob[2] > have then have = ob[2] end
            if have > ob[3] then have = ob[3] end
            return have, ob[3]
        end
    end
    return nil
end

function DG.ApplyChipBadge(c)
    if not (c and c.badge) then return end
    local full = (c:GetWidth() or 0) - 54
    if full < 40 then full = 40 end
    local native = skin and skin.IsActive()
    if not native and c.__dfBadge then
        c.badge:SetWidth(46)
        c.sub:SetFont(Fnt(12))
        c.__dfBadge = nil
    end
    local have, need
    if c.__q then have, need = DG.ItemObjectiveProgress(c.__q, c.__it and c.__it[1]) end
    if have then
        c.badge:SetText(format("%d/%d", have, need))
        if have >= need then
            c.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
        else
            c.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        end
        c.badge:Show()
        if native then
            local count = math.ceil(c.badge:GetUnboundedStringWidth()) + 2
            c.badge:SetWidth(math.min(count, full - 8))
            full = full - c.badge:GetWidth() - 4
        else
            full = full - 50
        end
    else
        c.badge:Hide()
    end
    if native and c.sub then
        c.__dfBadge = true
        skin.FitLabel(c.sub, full, 12, 11)
    elseif c.sub then c.sub:SetWidth(full) end
end

function DG.NeedObjectivesText(questID, items)
    local list = DG.QuestObjectiveList(questID)
    if not list then return nil end
    local names = {}
    if items then
        for _, iid in ipairs(items) do
            local nm, ok = DG.ItemName(iid)
            if ok then names[#names + 1] = nm end
        end
    end
    local parts = {}
    for _, ob in ipairs(list) do
        local taken = false
        if ob[3] > 0 then
            for _, nm in ipairs(names) do
                if ob[1]:find(nm, 1, true) then taken = true break end
            end
        end
        if not taken then
            if ob[3] > 0 and not ob[1]:find("%d+/%d+") then
                parts[#parts + 1] = format("%s（%d/%d）", ob[1], ob[2], ob[3])
            else
                parts[#parts + 1] = ob[1]
            end
        end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, "\n")
end

function DG.QuestDataSig(id)
    local objLen, prog = 0, 0
    local list = DG.QuestObjectiveList(id)
    if list then
        for _, ob in ipairs(list) do
            objLen = objLen + #ob[1]
            prog = prog + ob[2] * 100 + ob[3]
        end
    end
    local desc = DG.QuestDescription(id)
    return format("%d:%d:%d:%d:%d", DG.QuestRewardXP(id) or 0, DG.QuestRewardMoney(id) or 0,
        objLen, prog, desc and #desc or 0)
end

function DG.GainsSegs(q)
    if not q or q[1] == nil then return nil end
    local g = q[18]
    local seg = {}
    local apiXp = DG.QuestRewardXP(q[1])
    local apiMoney = DG.QuestRewardMoney(q[1])
    local xp = apiXp or ((DG.GAINS_FALLBACK or q[19]) and g and g.xp or nil)
    if xp then seg[#seg + 1] = DG.Thousand(xp) .. L[" 经验"] end
    local money = apiMoney or ((DG.GAINS_FALLBACK or q[19]) and g and g.money or nil)
    if money then
        local go, si, co = math.floor(money / 10000), math.floor((money % 10000) / 100), money % 100
        local ms = ""
        if go > 0 then ms = ms .. go .. L["金"] end
        if si > 0 then ms = ms .. si .. L["银"] end
        if co > 0 or ms == "" then ms = ms .. co .. L["铜"] end
        seg[#seg + 1] = ms
    end
    if g and g.rep and #g.rep > 0 then
        local rs = {}
        for _, rr in ipairs(g.rep) do
            rs[#rs + 1] = rr[3] .. " +" .. rr[2]
        end
        seg[#seg + 1] = table.concat(rs, "、")
    end
    return seg
end

function DG.RewardsArrived(id)
    local sig = DG.QuestDataSig(id)
    local g = U.dungeonQDetGains
    if g and g.questID == id and sig ~= g.sig then
        g.sig = sig
        if U.RenderQuestDetail and U.dungeonQDet
           and U.dungeonQDet.IsShown and U.dungeonQDet:IsShown() then
            U:RenderQuestDetail()
        end
    end
    local w = DG.__bagGains
    if w and w.questID == id and sig ~= w.sig then
        w.sig = sig
        if w.apply then pcall(w.apply) end
    end
end

DG.__rewAsked = {}
function DG.RequestQuestRewardData(id)
    if not id or DG.__rewAsked[id] then return end
    DG.__rewAsked[id] = true
    DG.EnsureQuestRewardListener()
    local req = DG.QLFn("RequestLoadQuestByID")
    if req then pcall(req, id) end
    local pre = C_TaskQuest and type(C_TaskQuest.RequestPreloadRewardData) == "function"
        and C_TaskQuest.RequestPreloadRewardData or nil
    if pre then
        local hv = type(HaveQuestRewardData) == "function" and HaveQuestRewardData or nil
        local ok, ready
        if hv then ok, ready = pcall(hv, id) end
        if not ok or not ready then pcall(pre, id) end
    end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        local step = 0
        local function tick()
            if not DG.__rewAsked[id] then return end
            step = step + 1
            if step < 3 and type(HaveQuestRewardData) == "function"
               and C_TaskQuest and type(C_TaskQuest.RequestPreloadRewardData) == "function" then
                local ok, ready = pcall(HaveQuestRewardData, id)
                if ok and not ready then pcall(C_TaskQuest.RequestPreloadRewardData, id) end
            end
            DG.RewardsArrived(id)
            if step < 3 then C_Timer.After(step * 1.2, tick) end
        end
        C_Timer.After(1.2, tick)
    end
end

function DG.EnsureQuestRewardListener()
    if DG.__rewEvt then return DG.__rewEvt end
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("QUEST_LOG_UPDATE")
    pcall(ev.RegisterEvent, ev, "QUEST_DATA_LOAD_RESULT")
    pcall(ev.RegisterEvent, ev, "TOOLTIP_DATA_UPDATE")
    ev:SetScript("OnEvent", function(_, event, arg1)
        C_Timer.After(0, function()
            if event == "QUEST_DATA_LOAD_RESULT" then
                if arg1 then DG.RewardsArrived(arg1) end
            else
                local g = U.dungeonQDetGains
                if g then DG.RewardsArrived(g.questID) end
            end
        end)
    end)
    DG.__rewEvt = ev
    return ev
end

function DG.EnsureQuestListener()
    if DG.__questEvt then return DG.__questEvt end
    if ns.BagBus and type(ns.BagBus.OnChanged) == "function" then
        ns.BagBus.OnChanged("DungeonUI.questBag", function()
            DG.__bagGen = (DG.__bagGen or 0) + 1
            DG.SyncItemDone()
            if U.RefreshQuestRows then U.RefreshQuestRows() end
        end)
    end
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("QUEST_TURNED_IN")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("PLAYER_LOGIN")
    ev:RegisterEvent("QUEST_LOG_UPDATE")
    pcall(ev.RegisterEvent, ev, "QUEST_ACCEPTED")
    pcall(ev.RegisterEvent, ev, "QUEST_REMOVED")
    if not (ns.BagBus and type(ns.BagBus.OnChanged) == "function") then
        pcall(ev.RegisterEvent, ev, "BAG_UPDATE_DELAYED")
    end
    ev:SetScript("OnEvent", function(_, event, arg1)
        C_Timer.After(0, function()
            if event == "QUEST_TURNED_IN" then
                SaveQuestTurnedIn(arg1)
                DG.InvalidateQuestDone(arg1)
                local function retry()
                    pcall(DG.InvalidateQuestDone)
                    if U.RefreshQuestRows then pcall(U.RefreshQuestRows, U) end
                end
                C_Timer.After(1.5, retry)
                C_Timer.After(4, retry)
            elseif event == "QUEST_LOG_UPDATE" then
                DG.InvalidateQuestDone()
            elseif event == "QUEST_ACCEPTED" then
                DG.InvalidateQuestDone()
            elseif event == "QUEST_REMOVED" then
                DG.InvalidateQuestDone()
            elseif event == "BAG_UPDATE_DELAYED" and not (ns.BagBus and type(ns.BagBus.OnChanged) == "function") then
                DG.__bagGen = (DG.__bagGen or 0) + 1
                DG.SyncItemDone()
            else
                DG.BuildQuestSnap()
                DG.SyncItemDone()
            end
            if U.RefreshQuestRows then U.RefreshQuestRows() end
        end)
    end)
    DG.__questEvt = ev
    if DG.questDoneSet == nil then
        C_Timer.After(0.5, function() pcall(DG.BuildQuestSnap) end)
    end
    return ev
end
if ns.Init then ns.Init(function() DG.EnsureQuestListener() end) end

function DG.ShowQuestTip(owner, q)
    if not q then return end
    DG.AskQuestData(q[1])
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    local link = DG.QuestLink(q[1], q[3])
    local native = false
    if link and GameTooltip.SetHyperlink and not string.find(link, "[?]", 1, true) then
        local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, link)
        if ok then
            GameTooltip:Show()
            local n = GameTooltip.NumLines and GameTooltip:NumLines() or 0
            native = (type(n) == "number" and not issecretvalue(n) and n > 1)
        end
    end
    if native then return end

    GameTooltip:ClearLines()
    local nm, hasName = DG.QuestName(q[1])
    GameTooltip:AddLine(nm, 1, 1, 1, true)
    local st = DG.QuestBadgeState(q[1])
    if st == "done" then
        GameTooltip:AddLine(L["已完成"],_G.DF_NS.VisualComp.RGB( 0.25, 0.85, 0.35))
    elseif st == "ready" then
        GameTooltip:AddLine(L["完成未上交"],_G.DF_NS.VisualComp.RGB( 0.15, 0.82, 0.78))
    elseif st == "active" then
        GameTooltip:AddLine(L["进行中"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    elseif st == "rep" then
        GameTooltip:AddLine(L["可重复"],_G.DF_NS.VisualComp.RGB( 0.62, 0.50, 0.86))
    else
        GameTooltip:AddLine(L["未完成"],_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
    end
    if q[3] then GameTooltip:AddLine(format(L["%d 级可接"], q[3]),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75)) end
    local smap, sx, sy, szone = DG.StartLoc(q[1], q[16])
    local sloc = (smap and DG.LocText(smap, sx, sy, szone)) or DG.ZoneShort(q[6])
    local where = (q[17] and q[17] ~= "" and q[17]) or q[5] or ""
    if q[17] and q[17] ~= "" and q[16] then where = where .. " #" .. q[16] end
    if not q[16] then
        local slrT = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]]
        if not (slrT and tonumber(slrT[1])) then
            local inm = DG.TriggerItemName(where) or DG.TriggerItemName(slrT and slrT[2])
            if inm then where = DG.TriggerItemTag(inm) end
        end
    end
    if sloc and sloc ~= "" then where = (where ~= "" and (where .. " · " .. sloc) or sloc) end
    if where ~= "" then _G.DF_NS.VisualComp.AddLine(GameTooltip, L["起始："] .. where, 0.75, 0.75, 0.75, true) end
    do
        local pslug, pteach, pname = DG.QuestProf(q[1])
        if pslug then
            local line = L["专业："] .. (DG.ProfLabel(pslug) or pslug)
            local tn = DG.SpellLabel(pteach) or (pname and L[pname])
            if tn then line = line .. " · " .. format(L["学会技能：%s"], tn) end
            _G.DF_NS.VisualComp.AddLine(GameTooltip, line, 0.86, 0.80, 0.58, true)
        end
    end
    do
        local en = DG.QuestEndNpc(q[1])
        if DG.Q_END_INSTANCE[q[1]] and en then
            local label = (en[6] and en[6] ~= "") and en[6] or L["副本内"]
            local nm = (en[2] and en[2] ~= "") and en[2] or ""
            local idp = en[1] and (" #" .. en[1]) or ""
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["结束："] .. label .. " " .. nm .. idp, 0.75, 0.75, 0.75, true)
        elseif en then
            local txt = (en[2] and en[2] ~= "" and en[2]) or ""
            if en[1] then txt = (txt ~= "" and (txt .. " #" .. en[1]) or ("#" .. en[1])) end
            if (not en[1]) and DG.Q_END_OBJ[q[1]] == true and txt ~= "" then
                txt = L["物品触发"] .. " · " .. txt
            end
            local zl = DG.LocText(en[3], en[4], en[5], en[6])
            if zl and zl ~= "" then txt = (txt ~= "" and (txt .. " · " .. zl) or zl) end
            if txt ~= "" then _G.DF_NS.VisualComp.AddLine(GameTooltip, L["结束："] .. txt, 0.75, 0.75, 0.75, true) end
        end
    end
    local preTip = DG.PreForSide(q[9], DG.ViewSide())
    if preTip and #preTip > 0 then
        local parts = {}
        local optParts = {}
        for _, seg in ipairs(preTip) do
            local isOpt = type(seg) == "number" and DG.IsOptPre(q[1], seg)
            local txt
            if type(seg) == "number" then
                local pnm, pok = DG.QuestName(seg)
                if pok then
                    txt = pnm .. " #" .. seg
                elseif q[7] then
                    txt = q[7]
                else
                    txt = pnm
                end
            else
                txt = tostring(seg)
            end
            if isOpt then
                optParts[#optParts + 1] = txt
            else
                parts[#parts + 1] = txt
            end
        end
        if #parts > 0 then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["前置："] .. table.concat(parts, "、"), 0.75, 0.75, 0.75, true)
        end
        if #optParts > 0 then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, L["可选前置："] .. table.concat(optParts, "、"), C_GREY[1], C_GREY[2], C_GREY[3], true)
        end
    elseif q[7] then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["前置："] .. q[7], 0.75, 0.75, 0.75, true)
    end
    if not hasName then
        _G.DF_NS.VisualComp.AddLine(GameTooltip, L["客户端未收录此任务，暂时没有客户端数据"], 0.5, 0.5, 0.5, true)
    end
    GameTooltip:Show()
end

DG.Q_LIST_W = 520
DG.Q_DET_GAP = 8
DG.Q_PAD = 8
DG.Q_DET_W = DG.CHILD_W - DG.Q_LIST_W - DG.Q_DET_GAP - DG.Q_PAD * 2
DG.Q_ROW_H = 34
DG.Q_GAP_Y = 4
DG.Q_CHAIN_GAP = 6
DG.Q_CHAIN_INSET = 8
DG.Q_X_NAME = 30
DG.Q_X_LOC = 248
DG.Q_X_LV = 340
DG.Q_W_NAME = 150
DG.Q_W_LOC = 90
DG.Q_BADGE_H = (ns.hui and ns.hui.ChipH and ns.hui.ChipH(14)) or 13.7
DG.Q_BADGE_GAP = 4
DG.Q_BADGE_PAD = 5
DG.Q_BADGE_FS = 11
DG.Q_BADGE_MIN_W = 24
DG.Q_BADGE_CLS_BG = { 0.64, 0.61, 0.55, 1 }
DG.Q_BADGE_PRE_BG = { 0.78, 0.60, 0.10, 1 }
DG.Q_BADGE_OPT_BG = { 0.13, 0.50, 0.24, 1 }
DG.Q_BADGE_SHARE_BG = { 0.16, 0.52, 0.26, 1 }
DG.Q_BADGE_RACE_BG = { 0.78, 0.14, 0.12, 1 }
DG.Q_BADGE_IN_BG = { 0.20, 0.45, 0.55, 1 }
DG.Q_BADGE_BUY_BG = { 0.16, 0.38, 0.62, 1 }
DG.Q_BADGE_MID_BG = { 0.42, 0.26, 0.60, 1 }
DG.Q_BADGE_PROF_BG = { 0.62, 0.36, 0.18, 1 }
DG.Q_BADGE_ELITE_BG = { 0.85, 0.45, 0.10, 1 }
DG.Q_BADGE_T05_BG = { 0.36, 0.24, 0.55, 1 }
DG.Q_BADGE_NOREC_BG = { 0.55, 0.07, 0.07, 1 }
DG.Q_RACE_TAG = { [1049] = { ok = { 2, 6, 8 }, label = "非亡灵" } }
DG.Q_RACE_TAG_L = { ["非亡灵"] = L["非亡灵"] }
function DG.QuestRaceOK(qid)
    local rt = qid and DG.Q_RACE_TAG[qid]
    if type(rt) ~= "table" then return true end
    if not UnitRace then return true end
    local _, _, rid = UnitRace("player")
    if not rid then return true end
    for k = 1, #rt.ok do
        if rt.ok[k] == rid then return true end
    end
    return false
end
function DG.QuestRaceTag(qid)
    local rt = DG.Q_RACE_TAG[qid]
    if not rt then return nil end
    if DG.QuestRaceOK(qid) then return nil end
    return DG.Q_RACE_TAG_L[rt.label] or rt.label
end
DG.Q_FS_DET = 14
DG.Q_FLOW_H = 18
DG.Q_FLOW_DOT = 16
DG.Q_FLOW_MARK = 14
DG.Q_MARK_SYM = {
    done = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark",
    ready = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn",
    active = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
    todo = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl",
    rep = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk",
}
DG.Q_MARK_INK = {
    done = { 0.043, 0.239, 0.102 },
    ready = { 0.020, 0.180, 0.172 },
    active = { 0.227, 0.165, 0 },
    todo = { 0.102, 0.102, 0.102 },
    rep = { 0.18, 0.14, 0.26 },
}
DG.Q_FLOW_SEC_GAP = 6
DG.Q_FLOW_ST_GAP = 3
DG.Q_FLOW_IDEO = "\227\128\128" .. " "
DG.Q_LINK_ITEM = { 1, 0.92, 0.72 }
DG.C_FAC_A = { 0.45, 0.65, 1 }
DG.C_FAC_H = { 1, 0.40, 0.40 }
DG.Q_FS_NAME = 14
DG.Q_FS_META = 14
DG.Q_FS_HDR = 16
DG.Q_HDR_H = 26
DG.Q_GRP_GAP = 8
DG.Q_SUM_H = 28
DG.Q_HEAD_H = DG.Q_PAD + 24 + DG.Q_PAD
DG.Q_STATUS_TAG = { done = L["已完成"], ready = L["完成未上交"], active = L["进行中"], todo = L["未完成"], rep = L["可重复"] }
DG.QFILTERS = { "all", "todo", "done" }
DG.QFILTER_LABEL = { all = L["全部"], todo = L["未完成"], done = L["已完成"] }
DG.QSIDE_LABEL = { all = L["全部"], A = L["联盟"], H = L["部落"] }
DG.Q_DIFF_COLOR = {
    [1] = { 1, 0.12, 0.12 }, [2] = { 1, 0.5, 0.25 }, [3] = { 1, 0.82, 0 },
    [4] = { 0.12, 1, 0 }, [5] = { 0.6, 0.6, 0.6 },
}
DG.QCLASS_DIM = 0.78
DG.QCLASS_LUM = 0.62
DG.QCLASS_TOKEN = {
    [ns.DL("战士")] = "WARRIOR", [ns.DL("圣骑士")] = "PALADIN", [ns.DL("猎人")] = "HUNTER", [ns.DL("盗贼")] = "ROGUE",
    [ns.DL("牧师")] = "PRIEST", [ns.DL("萨满")] = "SHAMAN", [ns.DL("法师")] = "MAGE", [ns.DL("术士")] = "WARLOCK", [ns.DL("德鲁伊")] = "DRUID",
}
function DG.QClassColor(cls)
    local t = RAID_CLASS_COLORS and RAID_CLASS_COLORS[DG.QCLASS_TOKEN[cls] or ""]
    if t and t.r then return { t.r, t.g, t.b } end
    return C_GOLD
end
function DG.QClassFill(cls)
    local c = DG.QClassColor(cls)
    local avg = (c[1] + c[2] + c[3]) / 3
    local k = DG.QCLASS_DIM
    if avg > 0 and avg * k > DG.QCLASS_LUM then k = DG.QCLASS_LUM / avg end
    return { c[1] * k, c[2] * k, c[3] * k, 1 }
end
function DG.QClassList(cls)
    if not cls or cls == "" then return nil end
    local s = string.gsub(string.gsub(cls, "、", "/"), ",", "/")
    local out = {}
    for seg in string.gmatch(s, "[^/]+") do
        seg = string.gsub(seg, "^%s*(.-)%s*$", "%1")
        if seg ~= "" then out[#out + 1] = seg end
    end
    if #out == 0 then return nil end
    return out
end
function DG.QClassLabel(cls)
    if not cls or cls == "" then return nil end
    local nm = L[cls] or cls
    if DG.QCLASS_TOKEN[cls] == "PALADIN" then
        nm = string.gsub(nm, "^圣", "")
        nm = string.gsub(nm, "^聖", "")
    end
    return nm
end

function DG.QClassShort(cls)
    local nm = DG.QClassLabel(cls)
    if not nm or nm == "" then return nil end
    local b = string.byte(nm, 1)
    if not b or b < 192 then return nm end
    local n = 2
    if b >= 240 then
        n = 4
    elseif b >= 224 then
        n = 3
    end
    return string.sub(nm, 1, n)
end

function DG.QuestOverviewClsBadge(n, cls)
    local b = n.clsB
    if not b then return end
    if not cls or cls == "" then
        b:Hide()
        n.__clsOn = false
        return
    end
    local lab = DG.QClassShort(cls) or cls
    b.lab:SetText(lab)
    local bw = FSW(b.lab, 20) + DG.Q_BADGE_PAD * 2
    if bw < DG.Q_BADGE_MIN_W then bw = DG.Q_BADGE_MIN_W end
    if ns.hui and ns.hui.PaintSolidChip and b.__chipFill then
        ns.hui.PaintSolidChip(b, lab, DG.QClassColor(cls), bw)
    else
        b:SetWidth(bw)
        DG.BadgeTint(b, DG.QClassColor(cls))
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", n.posB, "TOPRIGHT", 3, 0)
    b:Show()
    n.__clsOn = true
end

function DG.QuestOverviewProfBadge(n, slug)
    local b = n.profB
    if not b then return end
    if not slug then
        b:Hide()
        return
    end
    local lab = DG.ProfLabel(slug) or slug
    b.lab:SetText(lab)
    local bw = FSW(b.lab, 20) + DG.Q_BADGE_PAD * 2
    if bw < DG.Q_BADGE_MIN_W then bw = DG.Q_BADGE_MIN_W end
    if ns.hui and ns.hui.PaintSolidChip and b.__chipFill then
        ns.hui.PaintSolidChip(b, lab, DG.Q_BADGE_PROF_BG, bw)
    else
        b:SetWidth(bw)
        DG.BadgeTint(b, DG.Q_BADGE_PROF_BG)
    end
    b:ClearAllPoints()
    if n.__clsOn then
        b:SetPoint("TOPLEFT", n.clsB, "TOPRIGHT", 3, 0)
    else
        b:SetPoint("TOPLEFT", n.posB, "TOPRIGHT", 3, 0)
    end
    b:Show()
end

function DG.QuestShare(id)
    if not id then return false end
    local v = DG.QLCall("IsPushableQuest", id)
    if v ~= nil then return v == true end
    return (ns.DungeonQuestShare and ns.DungeonQuestShare[id]) and true or false
end

function DG.QuestMapName(s)
    if not s or s == "" then return s end
    s = s:gsub("%s*[%d%.]+%s*,%s*[%d%.]+%s*$", "")
    s = s:gsub("%s*%-%s*[^%-]*$", "")
    return s
end

function DG.ZoneShort(s)
    if type(s) ~= "string" or s == "" then return s end
    s = ns.TR(s)
    local head, rest = s:match("^(.-)%s*%-%s*(.+)$")
    if not head or head == "" then return s end
    local c = rest:match("([%d%.]+%s*,%s*[%d%.]+)$")
    if not c then return s end
    return head .. " " .. c
end

function DG.LocText(mapID, x, y, fb)
    local z = DG.ZoneLabel(mapID, fb)
    if z and z ~= "" and x and y then
        return z .. format(" %.1f,%.1f", x, y)
    end
    return nil
end

function DG.StartLoc(qid, npcID)
    local t = ns.DungeonQuestStartLoc
    local r = t and t[qid]
    if not r then return nil end
    if npcID and r[1] and tonumber(r[1]) ~= tonumber(npcID) then return nil end
    if r[3] and r[4] and r[5] then return r[3], r[4], r[5], ns.TR(r[6]) end
    return nil
end

function DG.ItemTriggerStart(qid, npcID)
    if npcID then return false end
    if DG.QuestStartNpc(qid) then return true end
    local sl = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[qid]
    if not sl then return false end
    if tonumber(sl[1]) then return false end
    if sl[2] == "物品触发" then return true end
    return DG.TriggerItemName(sl[2]) ~= nil
end

function DG.NodeLoc(qid, npcID, fb)
    if DG.ItemTriggerStart(qid, npcID) then return L["副本"] end
    local m, x, y, z = DG.StartLoc(qid, npcID)
    local t = m and DG.LocText(m, x, y, z)
    if t and t ~= "" then return t end
    return DG.ZoneShort(fb)
end

DG.BADGE_CAP_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\HUIPillCap"
DG.BADGE_CAP_W = 8

function DG.MakeBadge(parent, bg)
    local b
    if ns.hui and ns.hui.MakeSolidChip then
        b = ns.hui.MakeSolidChip(parent, nil, DG.Q_BADGE_H)
    else
        b = CreateFrame("Frame", nil, parent)
        b:SetSize(10, DG.Q_BADGE_H)
        local cw = DG.BADGE_CAP_W
        b.capL = b:CreateTexture(nil, "BACKGROUND")
        b.capL:SetTexture(DG.BADGE_CAP_TEX)
        b.capL:SetTexCoord(0, 0.5, 0, 1)
        b.capL:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        b.capL:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        b.capL:SetWidth(cw)
        b.capR = b:CreateTexture(nil, "BACKGROUND")
        b.capR:SetTexture(DG.BADGE_CAP_TEX)
        b.capR:SetTexCoord(0.5, 1, 0, 1)
        b.capR:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
        b.capR:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
        b.capR:SetWidth(cw)
        b.mid = b:CreateTexture(nil, "BACKGROUND")
        b.mid:SetColorTexture(1, 1, 1, 1)
        b.mid:SetPoint("TOPLEFT", b.capL, "TOPRIGHT", 0, 0)
        b.mid:SetPoint("BOTTOMRIGHT", b.capR, "BOTTOMLEFT", 0, 0)
        b.lab = MakeFS(b, DG.Q_BADGE_FS, C_WHITE, "CENTER")
        b.lab:SetPoint("CENTER", b, "CENTER", 0, 0.5)
    end
    local col = bg
    if not col then
        col = (ns.hui and ns.hui.layer and ns.hui.layer.L3) or { 0.12, 0.12, 0.13, 1 }
    end
    b.__huiCard = { fill = b.__chipFill or { b.capL, b.mid, b.capR }, border = b.__chipBorder or {} }
    DG.BadgeTint(b, col)
    b:Hide()
    return b
end

function DG.PlaceBadge(b, x, text, maxX)
    b.lab:SetText(text)
    local w = FSW(b.lab, 20) + DG.Q_BADGE_PAD * 2
    local minW = DG.Q_BADGE_MIN_W
    if w < minW then w = minW end
    if maxX and x + w > maxX then
        b:Hide()
        return x
    end
    if ns.hui and ns.hui.PaintSolidChip and b.__chipFill then
        ns.hui.PaintSolidChip(b, text, b.__chipCol, w)
    else
        b:SetWidth(w)
    end
    b:ClearAllPoints()
    local host = b:GetParent()
    local nm = host and host.name
    local nh = FSH(nm)
    if nh <= 0 then nh = DG.Q_FS_NAME end
    if nm then
        b:SetPoint("TOPLEFT", nm, "TOPLEFT", x - DG.Q_X_NAME, -(nh - DG.Q_BADGE_H) / 2)
    else
        b:SetPoint("TOPLEFT", host, "TOPLEFT", x, -(DG.Q_ROW_H - DG.Q_BADGE_H) / 2)
    end
    b:Show()
    return x + w + DG.Q_BADGE_GAP
end

function DG.BadgeTint(b, col)
    if not (b and col) then return end
    b.__chipCol = col
    if b.__chipFill and ns.hui and ns.hui.PaintSolidFill and ns.hui.ChipSolidBase then
        ns.hui.PaintSolidFill(b.__chipFill, ns.hui.ChipSolidBase(col))
        if b.__chipBorder then
            for _, tex in ipairs(b.__chipBorder) do
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
                tex:SetAlpha(1)
            end
        end
        if b.t then b.t:SetTextColor(1, 1, 1) end
        return
    end
    local a = col[4] or 1
    if b.mid then
        b.mid:SetColorTexture(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], a))
        if b.capL then
            b.capL:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], a))
            b.capL.__huiGlass = { c = col }
        end
        if b.capR then b.capR:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], a)) end
        return
    end
    local hc = b.__huiCard
    local fill = type(hc) == "table" and hc.fill or nil
    if type(fill) == "table" then
        for i = 1, #fill do
            local t = fill[i]
            if t and t.__huiGlass and ns.hui and ns.hui.GlassPaint then
                t.__huiGlass.c = col
                ns.hui.GlassPaint(t)
            end
        end
    elseif b.SetBackdropColor then
        b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 1))
    end
end

function DG.ClsBadgeAt(r, i)
    local t = r.clsB
    if type(t) ~= "table" then
        t = {}
        r.clsB = t
    end
    local b = t[i]
    if not b then
        b = DG.MakeBadge(r, DG.Q_BADGE_CLS_BG)
        t[i] = b
    end
    return b
end

function DG.QuestState(id)
    if DG.QuestDone(id) then return "done" end
    if DG.QuestReady(id) then return "ready" end
    if DG.QuestActive(id) then return "active" end
    return "todo"
end

function DG.PlayerSide()
    local f = UnitFactionGroup and UnitFactionGroup("player")
    if f == "Alliance" then return "A" end
    if f == "Horde" then return "H" end
    return nil
end

function DG.QuestRows(d)
    local all = DG.QuestList(d)
    local n = #all
    local ps = DG.PlayerSide()
    if not ps or n == 0 then return all, n, nil end
    local keep, m, other = {}, 0, false
    for i = 1, n do
        local s = all[i][2]
        if not s or s == "" or s == ps then
            m = m + 1
            keep[m] = all[i]
        else
            other = true
        end
    end
    if m == 0 then return all, n, (other and "fallback" or nil) end
    return keep, m, (other and "filtered" or nil)
end

function DG.IsOptQuest(id)
    local ex = ns.EnsureDungeonQuestExtInfo()[id]
    return (ex and ex.opt == true) or false
end

function DG.IsEliteQuest(id)
    local ex = ns.EnsureDungeonQuestExtInfo()[id]
    return (ex and ex.elite == true) or false
end

function DG.IsT05Quest(id)
    local ex = ns.EnsureDungeonQuestExtInfo()[id]
    return (ex and ex.t05 == true) or false
end

function DG.IsNoRecQuest(id)
    local ex = ns.EnsureDungeonQuestExtInfo()[id]
    return (ex and ex.norec == true) or false
end

function DG.QuestList(d)
    local alias = ns.DungeonQuestAlias and ns.DungeonQuestAlias[d.id]
    if alias then
        DG.EnsureRowByID()
        local out = {}
        for i = 1, #alias do
            local r = DG.__rowByID[alias[i]]
            if r then out[#out + 1] = r end
        end
        return out
    end
    return (ns.DungeonQuests or {})[d.id] or {}
end

function DG.QuestClassOK(qid)
    local row = DG.QuestRowByID(qid)
    local cls = (type(row) == "table") and row[15] or nil
    if type(cls) ~= "string" or cls == "" then return true end
    if not UnitClass then return true end
    local cn, tok = UnitClass("player")
    if not cn then return true end
    local list = DG.QClassList(cls)
    if not list then
        if cn == cls then return true end
        local t = DG.QCLASS_TOKEN[cls]
        return (t and tok and t == tok) and true or false
    end
    for i = 1, #list do
        local s = list[i]
        if s == cn then return true end
        local t = DG.QCLASS_TOKEN[s]
        if t and tok and t == tok then return true end
    end
    return false
end

DG.PROF_LABEL = {
    blacksmithing = "锻造", leatherworking = "制皮", tailoring = "裁缝",
    engineering = "工程学", alchemy = "炼金术", herbalism = "草药学",
    mining = "采矿", skinning = "剥皮", enchanting = "附魔",
    jewelcrafting = "珠宝加工", cooking = "烹饪", fishing = "钓鱼",
    ["first-aid"] = "急救",
}

function DG.QuestProf(qid)
    local t = ns.DungeonQuestProf
    local r = t and qid and t[qid]
    if type(r) ~= "table" then return nil end
    return r[1], r[2], r[3]
end

function DG.ProfLabel(slug)
    if not slug then return nil end
    return L[DG.PROF_LABEL[slug] or slug]
end

function DG.QuestProfOK(qid)
    local slug = DG.QuestProf(qid)
    if not slug then return true end
    if type(ns.HasProf) ~= "function" then return true end
    return ns.HasProf(slug)
end

function DG.SpellLabel(id)
    if not id then return nil end
    local n
    if C_Spell and C_Spell.GetSpellName then
        local ok, v = pcall(C_Spell.GetSpellName, id)
        if ok then n = v end
    end
    if (type(n) ~= "string" or n == "") and type(GetSpellInfo) == "function" then
        local ok, v = pcall(GetSpellInfo, id)
        if ok and type(v) == "string" then n = v end
    end
    if type(n) ~= "string" or n == "" then return nil end
    return ns.Dot(n)
end

DG.__optQuests = nil
function DG.EnsureOptQuests()
    if DG.__optQuests then return DG.__optQuests end
    local set = {}
    for _, pids in pairs(ns.DungeonQuestOptPre or {}) do
        if type(pids) == "table" then
            for i = 1, #pids do
                local pid = tonumber(pids[i])
                if pid then set[pid] = true end
            end
        end
    end
    DG.__optQuests = set
    return set
end

DG.__qProgCache = nil
function DG.QuestProgress(d)
    if not d or not d.id then return 0, 0 end
    local rev = DG.questRev or 0
    local ps = DG.PlayerSide()
    local pc = UnitClass and UnitClass("player") or nil
    local prid
    if UnitRace then
        local _, _, rid = UnitRace("player")
        prid = rid
    end
    local c = DG.__qProgCache
    local hit = c and c[d.id]
    if hit and hit.rev == rev and hit.side == ps and hit.cls == pc and hit.rid == prid then
        return hit.done, hit.total
    end
    local list = DG.FilterBranchHeads(DG.QuestList(d), ps)
    local opt = DG.EnsureOptQuests()
    local done, total = 0, 0
    for i = 1, #(list or {}) do
        local q = list[i]
        local qid = type(q) == "table" and q[1] or nil
        local side = type(q) == "table" and q[2] or nil
        if type(qid) == "number" and not opt[qid] and not DG.IsT05Quest(qid)
            and (not side or side == "" or side == ps)
            and DG.QuestClassOK(qid) and DG.QuestRaceOK(qid) then
            if not DG.QuestRepeat(qid) then
                total = total + 1
                if DG.QuestDone(qid) then done = done + 1 end
            end
        end
    end
    DG.__qProgCache = DG.__qProgCache or {}
    DG.__qProgCache[d.id] = { rev = rev, side = ps, cls = pc, rid = prid, done = done, total = total }
    return done, total
end

DG.__rowByID = nil
function DG.EnsureRowByID()
    if DG.__rowByID then return end
    local map, keys = {}, {}
    for k in pairs(ns.DungeonQuests or {}) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for i = 1, #keys do
        local rows = ns.DungeonQuests[keys[i]]
        if type(rows) == "table" then
            for _, q in ipairs(rows) do
                if type(q) == "table" and type(q[1]) == "number" then map[q[1]] = q end
            end
        end
    end
    DG.__rowByID = map
end

function DG.QuestRowByID(id)
    DG.EnsureRowByID()
    return DG.__rowByID[id]
end

function DG.ViewSide()
    local vs = U.dungeonQSide
    if vs == "A" or vs == "H" then return vs end
    local ps = DG.PlayerSide()
    if ps == "A" or ps == "H" then return ps end
    return nil
end

function DG.QuestSideOf(qid)
    if type(qid) ~= "number" then return nil end
    local row = DG.QuestRowByID(qid)
    local sd = (type(row) == "table") and row[2] or nil
    if sd ~= "A" and sd ~= "H" then
        local ext = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo() or nil
        local info = (type(ext) == "table") and ext[qid] or nil
        sd = (type(info) == "table") and info.side or nil
    end
    if sd ~= "A" and sd ~= "H" then
        local t = ns.DungeonQuestSide
        local v = (type(t) == "table") and t[qid] or nil
        sd = (v == "A" or v == "H") and v or nil
    end
    if sd ~= "A" and sd ~= "H" then return nil end
    return sd
end

function DG.PreForSide(pre, side)
    if type(pre) ~= "table" or #pre == 0 then return pre end
    if side ~= "A" and side ~= "H" then return pre end
    local drop = false
    for i = 1, #pre do
        local ps = DG.QuestSideOf(pre[i])
        if ps and ps ~= side then drop = true break end
    end
    if not drop then return pre end
    local out = {}
    for i = 1, #pre do
        local ps = DG.QuestSideOf(pre[i])
        if not (ps and ps ~= side) then out[#out + 1] = pre[i] end
    end
    return out
end

DG.__followers = nil
function DG.QuestFollowers(id)
    if not DG.__followers then
        local ids = {}
        local function add(prevId, fid)
            if type(prevId) ~= "number" or type(fid) ~= "number" then return end
            local t = ids[prevId]
            if not t then
                t = {}
                ids[prevId] = t
            end
            for _, v in ipairs(t) do
                if v == fid then return end
            end
            t[#t + 1] = fid
        end
        for _, rows in pairs(ns.DungeonQuests or {}) do
            if type(rows) == "table" then
                for _, q in ipairs(rows) do
                    if type(q) == "table" and type(q[9]) == "table" then
                        for _, seg in ipairs(q[9]) do
                            if type(seg) == "number" then add(seg, q[1]) end
                        end
                    end
                end
            end
        end
        for fid, pe in pairs(ns.DungeonQuestPreExtra or {}) do
            if type(pe) == "table" then add(pe[1], fid) end
        end
        for fid, info in pairs(ns.EnsureDungeonQuestExtInfo()) do
            if type(info) == "table" and type(info.pre) == "table" then
                for _, p in ipairs(info.pre) do add(p, fid) end
            end
        end
        for _, t in pairs(ids) do table.sort(t) end
        DG.__followers = ids
    end
    local out = {}
    local t = DG.__followers[id]
    if t then
        for _, fid in ipairs(t) do
            local row = DG.QuestRowByID(fid) or DG.ExtQuestRow(fid)
            if row then out[#out + 1] = row end
        end
    end
    return out
end

function DG.QuestFollowersDeep(id)
    local seen = { [id] = true }
    local out, queue = {}, { id }
    while #queue > 0 do
        local cur = table.remove(queue, 1)
        for _, row in ipairs(DG.QuestFollowers(cur)) do
            local fid = row[1]
            if not seen[fid] then
                seen[fid] = true
                out[#out + 1] = row
                queue[#queue + 1] = fid
            end
        end
    end
    return out
end

DG.__qtCache = DG.__qtCache or {}

function DG.QuestKind(qid)
    if not qid then return nil end
    local c = DG.__qtCache
    local v = c[qid]
    if v ~= nil then return v end
    v = DG.QLCall("GetQuestType", qid)
    if type(v) == "number" then c[qid] = v end
    return v
end

function DG.QuestTakeable(qid)
    if not DG.QuestClassOK(qid) then return false end
    if not DG.QuestProfOK(qid) then return false end
    if DG.QuestRaceOK and not DG.QuestRaceOK(qid) then return false end
    return true
end

function DG.FilterBranchHeads(list, side)
    local takeOnly = (ns.MapModule and ns.MapModule.QuestTakeableOnly and ns.MapModule.QuestTakeableOnly()) and true or false
    local pool = {}
    for i = 1, #list do
        local q = list[i]
        if (not side or q[2] == side or not q[2]) and (not takeOnly or DG.QuestTakeable(q[1])) then
            pool[#pool + 1] = q
        end
    end
    local inPool, idx = {}, {}
    for i = 1, #pool do
        inPool[pool[i][1]] = true
        idx[pool[i][1]] = i
    end
    local parent = {}
    for i = 1, #pool do
        local q = pool[i]
        local pre = q[9]
        if type(pre) == "table" then
            for k = 1, #pre do
                local pid = pre[k]
                if type(pid) == "number" and inPool[pid] then
                    parent[q[1]] = pid
                    break
                end
            end
        end
    end
    local depth = {}
    for i = 1, #pool do
        local id = pool[i][1]
        local cur, n = id, 0
        while parent[cur] and n < 64 do
            cur = parent[cur]
            n = n + 1
        end
        depth[id] = n
    end
    local chains, order = {}, {}
    for i = 1, #pool do
        local q = pool[i]
        local cur = q[1]
        local guard = 0
        while parent[cur] and guard < 64 do
            cur = parent[cur]
            guard = guard + 1
        end
        local ch = chains[cur]
        if not ch then
            ch = {}
            chains[cur] = ch
            order[#order + 1] = cur
        end
        ch[#ch + 1] = q
    end
    local pick = {}
    for i = 1, #order do
        local ch = chains[order[i]]
        table.sort(ch, function(a, b)
            local da, db = depth[a[1]] or 0, depth[b[1]] or 0
            if da ~= db then return da < db end
            return (idx[a[1]] or 0) < (idx[b[1]] or 0)
        end)
        local chosen = nil
        for k = 1, #ch do
            if DG.QuestKind(ch[k][1]) == 81 then
                chosen = ch[k]
                break
            end
        end
        if not chosen then chosen = ch[1] end
        pick[chosen[1]] = true
    end
    local out = {}
    for i = 1, #list do
        local q = list[i]
        if pick[q[1]] then out[#out + 1] = q end
    end
    return out
end

DG.Q_FAC_ICON = {
    A = "Interface\\FriendsFrame\\PlusManz-Alliance",
    H = "Interface\\FriendsFrame\\PlusManz-Horde",
}
DG.Q_FAC_ICON_SZ = 16

DG.QLIST_SEL_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\DF_RowSelGrad496"

function DG.PaintQListRow(r, st)
    if not r then return end
    local hui = ns.hui
    local lv = hui and hui.layer
    local sel = (st == "sel")
    if skin then skin.CardHover(r,st=="hover") end
    if r.__qlSt ~= st then
        r.__qlSt = st
        if hui and lv and hui.GlassPaint and r.__huiCard then
            local col = (st == "hover") and lv.L4 or lv.L2
            local bp = r.__huiCard
            for i = 1, #bp.fill do
                local t = bp.fill[i]
                if t and t.__huiGlass then
                    t.__huiGlass.c = col
                    hui.GlassPaint(t)
                end
            end
            if r.__hov then
                for i = 1, #r.__hov do r.__hov[i]:Hide() end
            end
            if hui.PaintRowSelect then hui.PaintRowSelect(r, sel, DG.QLIST_SEL_TEX) end
        elseif r.SetBackdropColor then
            local ac = (hui and hui.ACCENT) or { 1, 1, 1 }
            if sel then
                r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                r:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(ac[1], ac[2], ac[3], 0.95))
            elseif st == "hover" then
                r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE_HOVER)
            else
                r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
            end
        end
    end
    if r.sub then
        if sel then
            r.sub:SetTextColor(1, 1, 1, 1)
        else
            r.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREY[1], C_GREY[2], C_GREY[3], 1))
        end
    end
    if r.meta then
        local mc = r.__metaCol
        if sel and (mc == C_GREY or mc == C_DARKGREY) then
            r.meta:SetTextColor(1, 1, 1, 1)
        elseif mc then
            r.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(mc[1], mc[2], mc[3], 1))
        end
    end
end

function U:RenderDungeonQuests()
    local d = U.dungeonDetailCur
    DG.EnsureQuestLane()
    local child, pool = U.dungeonQuestChild, U.dungeonQuestPool
    if not (d and child and pool) then return end
    DG.EnsureQuestListener()
    local list = DG.QuestList(d)
    DG.PrefetchQuestData(list)
    local nAll = #list
    local selInFull = false
    for _, q in ipairs(list) do
        if q[1] == U.dungeonQuestSel then selInFull = true break end
    end
    U.__qaSelInFull = selInFull

    local fhA = DG.FilterBranchHeads(list, "A")
    local fhH = DG.FilterBranchHeads(list, "H")
    local nA, nH = 0, 0
    for i = 1, #fhA do if not DG.IsOptQuest(fhA[i][1]) then nA = nA + 1 end end
    for i = 1, #fhH do if not DG.IsOptQuest(fhH[i][1]) then nH = nH + 1 end end
    local cnt = { all = nA, A = nA, H = nH, todo = 0, done = 0 }
    local doneN, repN = 0, 0
    for i = 1, #fhA do
        if not DG.IsOptQuest(fhA[i][1]) then
            if DG.QuestDone(fhA[i][1]) then doneN = doneN + 1 end
            if DG.QuestRepeat(fhA[i][1]) then repN = repN + 1 end
        end
    end
    cnt.done = doneN
    cnt.todo = nA - doneN - repN

    local view = U.dungeonQView
    if view ~= "overview" then view = "list" end
    U.dungeonQView = view
    local side = U.dungeonQSide
    if side ~= "A" and side ~= "H" then
        local ps = DG.PlayerSide()
        side = (ps == "A" or ps == "H") and ps or "A"
    end
    U.dungeonQSide = side
    local status = U.dungeonQFilter or "all"

    local listKey = tostring(d.id) .. "|" .. tostring(side) .. "|" .. tostring(view) .. "|" .. tostring(status)
    local keepList = (listKey == U.dungeonQListKey)
        and (U.dungeonQuestScroll and U.dungeonQuestScroll:GetVerticalScroll() or 0) or 0
    U.dungeonQListKey = listKey

    for i = 1, #(U.dungeonFilterBtns or {}) do
        local bt = U.dungeonFilterBtns[i]
        if bt and i > 4 then
            bt.__mode, bt.__key = "quest", nil
            bt:Hide()
            if bt.__em then bt.__em:Hide() end
        elseif bt then
            local key, label, n, tex
            if i == 1 then
                key, label, n, tex = "A", DG.QSIDE_LABEL.A, cnt.A, DG.Q_FAC_ICON.A
            elseif i == 2 then
                key, label, n, tex = "H", DG.QSIDE_LABEL.H, cnt.H, DG.Q_FAC_ICON.H
            elseif i == 3 then
                key, label = "qov", L["总览"]
            else
                key, label = "qlist", L["列表"]
            end
            if i == 1 and skin then skin.Dropdown(bt,false) end
            bt.__mode, bt.__key = "quest", key
            bt:SetWidth((i <= 2) and 84 or 42)
            if n then
                bt:SetText(label .. " " .. n)
            else
                bt:SetText(label)
            end
            local bfs = bt:GetFontString()
            if bfs then
                bfs:ClearAllPoints()
                if tex then
                    bfs:SetPoint("TOPLEFT", bt, "TOPLEFT", 26, 0)
                    bfs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
                else
                    bfs:SetPoint("CENTER", bt, "CENTER", 0, 0)
                end
                bfs:SetJustifyH("CENTER")
            end
            if tex then
                bt.__em:SetTexture(tex)
                bt.__em:Show()
            else
                bt.__em:Hide()
            end
            bt:SetShown(true)
            local sel = (i == 3 and view == "overview") or (i == 4 and view == "list")
                or (i == 1 and side == "A") or (i == 2 and side == "H")
            ns.hui.SetButtonSelected(bt, sel)
            if bfs and not sel then
                if i == 1 then
                    bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.40, 0.62, 1.00, 1))
                elseif i == 2 then
                    bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.36, 0.26, 1))
                else
                    bfs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                end
            end
            if bfs then
                bfs:ClearAllPoints()
                if tex then
                    bfs:SetPoint("TOPLEFT", bt, "TOPLEFT", 26, 0)
                    bfs:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 0)
                else
                    bfs:SetPoint("CENTER", bt, "CENTER", 0, 0)
                end
                bfs:SetJustifyH("CENTER")
            end
        end
    end

    if DG.__chromeOnly then return end

    if view == "overview" then
        U.dungeonQuestScroll:SetShown(false)
        U.dungeonQuestChild:SetShown(false)
        U.dungeonQDet:SetShown(true)
        U.dungeonQPlateL:SetShown(true)
        U.dungeonQPlateR:SetShown(true)
        if U.dungeonQListCard then U.dungeonQListCard:SetShown(false) end
        if U.dungeonQOverviewF then U.dungeonQOverviewF:SetShown(true) end
        if U.dungeonQOVCard then U.dungeonQOVCard:SetShown(true) end
        U.dungeonQListKey = nil
        DG.PaintQuestOverview(d)
        U:RenderQuestDetail()
        DG.UpdateQDetBar()
        return
    end
    if U.dungeonQOverviewF then U.dungeonQOverviewF:SetShown(false) end
    if U.dungeonQOVCard then U.dungeonQOVCard:SetShown(false) end
    if U.dungeonQOVFlowCard then U.dungeonQOVFlowCard:SetShown(false) end
    if U.dungeonQListCard then U.dungeonQListCard:SetShown(true) end
    U.dungeonQuestScroll:SetShown(true)
    U.dungeonQuestChild:SetShown(true)

    list = DG.FilterBranchHeads(list, side)
    nAll = #list

    local nVis, doneVis = 0, 0
    for i = 1, nAll do
        local q = list[i]
        if (q[2] == side or not q[2]) and not DG.IsOptQuest(q[1]) then
            if not DG.QuestRepeat(q[1]) then
                nVis = nVis + 1
                if DG.QuestDone(q[1]) then doneVis = doneVis + 1 end
            end
        end
    end
    local seg = ""
    if side == DG.PlayerSide() then
        seg = L["（已按你的阵营筛选）"]
    else
        seg = format(L["（只看%s阵营任务）"], DG.QSIDE_LABEL[side] or side)
    end
    U.dungeonQuestSum:ClearAllPoints()
    U.dungeonQuestSum:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_PAD, 2)
    U.dungeonQuestSum:SetText(format(L["已完成 %d / %d"], doneVis, nVis) .. seg)
    U.dungeonQuestSum:Hide()
    if U.dungeonQDoneTg then U.dungeonQDoneTg:SetChecked(status ~= "todo") end

    local isRaidDungeon = false
    local RMd = ns.RaidModule
    local dslug0 = d and (d.id or d.key or d.slug)
    if RMd and type(RMd.DETAILS) == "table" and dslug0 then
        for _, rd in pairs(RMd.DETAILS) do
            if type(rd) == "table" and rd.id == dslug0 then isRaidDungeon = true break end
        end
    end
    local groups = { { kind = 1, rows = {} }, { kind = 2, rows = {} }, { kind = 3, rows = {} }, { kind = 4, rows = {} }, { kind = 5, rows = {} }, { kind = 6, rows = {} } }
    for i = 1, nAll do
        local q = list[i]
        if q[2] == side or not q[2] then
            local qn = q[5] or ""
            local isItem = qn:find("^由物品", 1, true) ~= nil
                or (qn == "" and q[8] and true or false)
            local gate = (ns.DungeonQuestGateDone and ns.DungeonQuestGateDone[q[1]]) and true or false
            local key = DG.IsOptQuest(q[1]) and 4 or (gate and 5 or (isRaidDungeon and 6 or (isItem and 3 or (q[8] and 2 or 1))))
            local st = DG.QuestState(q[1])
            local hit = true
            if status == "done" then hit = (st == "done")
            elseif status == "todo" then hit = (st ~= "done") end
            if hit then
                local g = groups[key]
                g.rows[#g.rows + 1] = q
            end
        end
    end

    local selOk = false
    for gi = 1, 6 do
        for _, q in ipairs(groups[gi].rows) do
            if q[1] == U.dungeonQuestSel then selOk = true break end
        end
        if selOk then break end
    end
    if not selOk and not selInFull and not U.dungeonQDetExt and not U.dungeonQFlow then
        local first = groups[6].rows[1] or groups[1].rows[1] or groups[2].rows[1] or groups[3].rows[1] or groups[5].rows[1] or groups[4].rows[1]
        U.dungeonQuestSel = first and first[1] or nil
    end

    DG.__vgen = (DG.__vgen or 0) + 1
    local hdr, rows = pool.hdr, pool.row
    local nH, nR, y = 0, 0, -4

    local flow = DG.CurQuestFlow(d)
    if flow then
        local c = DG.EnsureFlowCard(child)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_PAD + 4, y)
        c.name:SetText(L["副本任务总览"])
        local lside = flow.side
        if lside ~= "A" and lside ~= "H" then lside = U.dungeonQSide end
        local ico = (lside == "A" or lside == "H") and DG.Q_FAC_ICON[lside] or nil
        if ico then
            c.fac:SetTexture(ico)
            c.fac:Show()
            c.name:SetPoint("LEFT", c, "LEFT", 10 + DG.Q_FAC_ICON_SZ + 6, 0)
        else
            c.fac:Hide()
            c.name:SetPoint("LEFT", c, "LEFT", 12, 0)
        end
        c.sub:SetText(L["点击查看详细副本任务流程"])
        DG.PaintQListRow(c, (U.dungeonQFlow == true) and "sel" or "norm")
        c:Show()
        y = y - DG.Q_ROW_H - DG.Q_GAP_Y
    elseif U.dungeonQFlowCard then
        U.dungeonQFlow = nil
        U.dungeonQFlowCard:Hide()
    end

    local function takeRow()
        nR = nR + 1
        local r = rows[nR]
        if not r then
            r = CreateFrame("Button", nil, child, "BackdropTemplate")
            r:SetSize(DG.Q_LIST_W - DG.Q_PAD * 2 - 8, DG.Q_ROW_H)
            r:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            HuiCardFX(r, 12, 2)
            r:EnableMouse(true)
            r:EnableMouseWheel(true)
            r:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQuestScroll, U.dungeonQuestChild, delta)
            end)
            r:SetScript("OnClick", function()
                if r.__q then DG.OpenQuest(r.__q[1]) end
            end)
            r.em = r:CreateTexture(nil, "ARTWORK")
            r.em:SetSize(DG.Q_FAC_ICON_SZ, DG.Q_FAC_ICON_SZ)
            r.em:SetPoint("TOPLEFT", r, "TOPLEFT", 12 + (18 - DG.Q_FAC_ICON_SZ) / 2,
                          -(DG.Q_ROW_H - DG.Q_FAC_ICON_SZ) / 2)
            r.name = MakeFS(r, DG.Q_FS_NAME, C_TEXT, "LEFT")
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", DG.Q_X_NAME, -(DG.Q_ROW_H - DG.Q_FS_NAME) / 2 - 1)
            r.name:SetWidth(DG.Q_W_NAME)
            r.name:SetWordWrap(false)
            r.sub = MakeFS(r, DG.Q_FS_META, C_GREY, "LEFT")
            r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", DG.Q_X_LOC, -(DG.Q_ROW_H - DG.Q_FS_META) / 2 - 1)
            r.sub:SetWidth(DG.Q_W_LOC)
            r.sub:SetWordWrap(false)
            r.lv = MakeFS(r, DG.Q_FS_META, C_GREY, "LEFT")
            r.lv:SetPoint("TOPLEFT", r, "TOPLEFT", DG.Q_X_LV, -(DG.Q_ROW_H - DG.Q_FS_META) / 2 - 1)
            r.optB = DG.MakeBadge(r, DG.Q_BADGE_OPT_BG)
            r.eliteB = DG.MakeBadge(r, DG.Q_BADGE_ELITE_BG)
            r.preB = DG.MakeBadge(r, DG.Q_BADGE_PRE_BG)
            r.shareB = DG.MakeBadge(r, DG.Q_BADGE_SHARE_BG)
            r.raceB = DG.MakeBadge(r, DG.Q_BADGE_RACE_BG)
            r.profB = DG.MakeBadge(r, DG.Q_BADGE_PROF_BG)
            r.t05B = DG.MakeBadge(r, DG.Q_BADGE_T05_BG)
            r.norecB = DG.MakeBadge(r, DG.Q_BADGE_NOREC_BG)
            r.meta = MakeFS(r, DG.Q_FS_META, C_GREY, "RIGHT")
            r.meta:SetPoint("TOPRIGHT", r, "TOPRIGHT", -6, -(DG.Q_ROW_H - DG.Q_FS_META) / 2 - 1)
            r:SetScript("OnEnter", function(self)
                U.dungeonQuestHover = self
                DG.PaintQListRow(self, self.__selNow and "sel" or "hover")
                if self.__q then DG.ShowQuestTip(self, self.__q) end
            end)
            r:SetScript("OnLeave", function(self)
                if U.dungeonQuestHover == self then U.dungeonQuestHover = nil end
                DG.PaintQListRow(self, self.__selNow and "sel" or "norm")
                GameTooltip:Hide()
            end)
            rows[nR] = r
        end
        return r
    end

    for gi = 1, 6 do
        local g = groups[gi]
        if #g.rows > 0 then
            nH = nH + 1
            local hd = hdr[nH]
            if not hd then
                hd = { name = MakeFS(child, DG.Q_FS_HDR, C_TEXT, "LEFT"),
                       cnt = MakeFS(child, DG.Q_FS_META, C_GREY, "RIGHT") }
                hdr[nH] = hd
            end
            hd.name:SetText(g.kind == 6 and L["团本任务"] or (g.kind == 4 and L["可选任务"] or (g.kind == 2 and L["副本内接取"]
                or (g.kind == 3 and L["拾取物品接取"] or (g.kind == 5 and L["副本门口外完成"] or L["进本前先去接"])))))
            hd.name:ClearAllPoints()
            hd.name:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_PAD + 4, y)
            hd.__vtop, hd.__vh, hd.__vgen = -y, DG.Q_HDR_H, DG.__vgen
            hd.name:Show()
            hd.cnt:SetText(format(L["%d 个"], #g.rows))
            hd.cnt:ClearAllPoints()
            hd.cnt:SetPoint("TOPRIGHT", child, "TOPRIGHT", -(DG.Q_PAD + 4), y - 1)
            hd.cnt:Show()
            y = y - DG.Q_HDR_H

            for i = 1, #g.rows do
                local q = g.rows[i]
                local r = takeRow()
                local st = DG.QuestBadgeState(q[1])
                local col = DG.QStateColor(st)
                local nm, hasName = DG.QuestName(q[1])
                local ftex = q[2] and DG.Q_FAC_ICON[q[2]] or nil
                if ftex then
                    r.em:SetTexture(ftex)
                    r.em:Show()
                else
                    r.em:Hide()
                end
                local clsList = DG.QClassList(q[15])
                r.name:SetText(nm)
                if not hasName then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                elseif st == "done" then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREEN)))
                elseif st == "ready" then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(DG.Q_OV_READY)))
                elseif st == "active" then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
                else
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
                end
                r.name:Show()
                local loc = q[6] or ""
                if loc == "" and q[8] then loc = L["副本任务"] end
                r.sub:SetText(ns.TR(DG.QuestMapName(loc)))
                r.sub:Show()
                if hasName and q[3] then
                    r.lv:SetText(format(L["%d 级可接"], q[3]))
                    r.lv:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GOLD)))
                    r.lv:Show()
                else
                    r.lv:Hide()
                end
                local bmax = DG.Q_X_LOC - 4
                local bx = DG.Q_X_NAME + FSW(r.name) + DG.Q_BADGE_GAP
                local ci = 0
                if hasName and DG.IsNoRecQuest(q[1]) then
                    bx = DG.PlaceBadge(r.norecB, bx, L["不推荐"], bmax)
                else
                    r.norecB:Hide()
                end
                if hasName and DG.IsT05Quest(q[1]) then
                    bx = DG.PlaceBadge(r.t05B, bx, L["T0.5"], bmax)
                else
                    r.t05B:Hide()
                end
                if hasName and DG.IsOptQuest(q[1]) then
                    bx = DG.PlaceBadge(r.optB, bx, L["可选"], bmax)
                else
                    r.optB:Hide()
                end
                if hasName and DG.IsEliteQuest(q[1]) then
                    bx = DG.PlaceBadge(r.eliteB, bx, L["精英"], bmax)
                else
                    r.eliteB:Hide()
                end
                if hasName and clsList then
                    for k = 1, #clsList do
                        local cnm = DG.QClassLabel(clsList[k])
                        if cnm then
                            ci = ci + 1
                            local cb = DG.ClsBadgeAt(r, ci)
                            DG.BadgeTint(cb, DG.QClassColor(clsList[k]))
                            bx = DG.PlaceBadge(cb, bx, cnm, bmax)
                        end
                    end
                end
                local cbs = r.clsB
                if type(cbs) == "table" then
                    for k = ci + 1, #cbs do cbs[k]:Hide() end
                end
                local pslug = hasName and DG.QuestProf(q[1]) or nil
                if pslug then
                    bx = DG.PlaceBadge(r.profB, bx, DG.ProfLabel(pslug), bmax)
                else
                    r.profB:Hide()
                end
                if hasName and q[9] then
                    local preAllOpt = true
                    for _, pid in ipairs(q[9]) do
                        if type(pid) ~= "number" or not DG.IsOptPre(q[1], pid) then preAllOpt = false end
                    end
                    bx = DG.PlaceBadge(r.preB, bx, preAllOpt and L["可选前置"] or L["前置"], bmax)
                else
                    r.preB:Hide()
                end
                if hasName and DG.QuestShare(q[1]) then
                    bx = DG.PlaceBadge(r.shareB, bx, L["可共享"], bmax)
                else
                    r.shareB:Hide()
                end
                if hasName then
                    local rtag = DG.QuestRaceTag(q[1])
                    if rtag then
                        DG.PlaceBadge(r.raceB, bx, rtag, bmax)
                    else
                        r.raceB:Hide()
                    end
                else
                    r.raceB:Hide()
                end
                local stag = DG.Q_STATUS_TAG[st]
                if st == "todo" and DG.QuestPreLocked(q[1]) then stag = L["前置未完成"] end
                r.meta:SetText(hasName and (stag or "") or L["暂时没有客户端数据"])
                r.__metaCol = hasName and col or C_DARKGREY
                r.meta:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.__metaCol)))
                r.meta:Show()
                r.__q = q
                r.__selNow = (q[1] == U.dungeonQuestSel)
                DG.PaintQListRow(r, r.__selNow and "sel" or "norm")
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_PAD + 4, y - (i - 1) * (DG.Q_ROW_H + DG.Q_GAP_Y))
                r.__vtop, r.__vh, r.__vgen = -(y - (i - 1) * (DG.Q_ROW_H + DG.Q_GAP_Y)), DG.Q_ROW_H, DG.__vgen
                r:Show()
            end
            y = y - #g.rows * (DG.Q_ROW_H + DG.Q_GAP_Y) - DG.Q_GRP_GAP
        end
    end

    for i = nH + 1, #hdr do hdr[i].name:Hide(); hdr[i].cnt:Hide() end
    for i = nR + 1, #rows do rows[i]:Hide() end

    local note = U.dungeonQuestNote
    if nH == 0 then
        note:ClearAllPoints()
        note:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_PAD, y)
        if nAll == 0 then
            note:SetText(L["本站资料里这个副本还没有任务清单，数据补上后会自动出现。"])
        else
            note:SetText(L["该分类下暂无任务。"])
        end
        note:Show()
        y = y - 26
    else
        note:Hide()
    end

    child:SetHeight(math.max(10, -y + 4))
    DG.ClampScroll(U.dungeonQuestScroll, child, keepList)
    DG.CullQuestRows()
    U:RenderQuestDetail()
end

function U:RefreshQuestRows()
    if not U.dungeonBuilt then return end
    if (U.dungeonTab or "loot") ~= "quest" then return end
    if not (U.dungeonDetail and U.dungeonDetail:IsShown()) then return end
    U:RenderDungeonQuests()
end

function DG.QuestStartNpc(qid)
    local t = ns.DungeonQuestStartNpc
    if not t then return nil end
    return t[qid]
end

function DG.QuestEndNpc(qid)
    local t = ns.DungeonQuestEndNpc
    if not t then return nil end
    return t[qid]
end

function DG.ZoneLabel(mapID, fb)
    if mapID and C_Map and C_Map.GetMapInfo then
        local ok, info = pcall(C_Map.GetMapInfo, mapID)
        if ok and info and type(info.name) == "string" and info.name ~= "" then
            return info.name
        end
    end
    return fb
end

local function MapUsable(mapID)
    if not (C_Map and C_Map.GetMapInfo) then return true end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    return ok and info ~= nil
end

function DG.QuestieNpcLoc(npcID)
    if type(npcID) ~= "number" or npcID <= 0 then return nil end
    if not (ns.QuestieOn and ns.QuestieOn()) then return nil end
    local ql = _G.QuestieLoader
    local m = type(ql) == "table" and ql._modules
    local DB = type(m) == "table" and m.QuestieDB
    if type(DB) ~= "table" or type(DB.QueryNPCSingle) ~= "function" then return nil end
    local ok, sp = pcall(DB.QueryNPCSingle, npcID, "spawns")
    if not ok or type(sp) ~= "table" then return nil end
    local Z = type(m) == "table" and m.ZoneDB
    local spare
    for area, pts in pairs(sp) do
        local an = tonumber(area)
        if an and type(pts) == "table" then
            local mp = an
            if Z and type(Z.GetUiMapIdByAreaId) == "function" then
                local okz, v = pcall(Z.GetUiMapIdByAreaId, Z, an)
                if okz and type(v) == "number" and v > 0 then mp = v end
            end
            for i = 1, #pts do
                local p = pts[i]
                local x = type(p) == "table" and tonumber(p[1]) or nil
                local y = type(p) == "table" and tonumber(p[2]) or nil
                if x and y and x > 0 and y > 0 then
                    local rec = { mp, x, y, "" }
                    if MapUsable(mp) then return rec end
                    spare = spare or rec
                end
            end
        end
    end
    return spare
end

function DG.NpcLocFallback(npcID, slug)
    if type(npcID) ~= "number" or npcID <= 0 then return nil, nil end
    local loc = ns.NPCLoc and ns.NPCLoc[npcID]
    if loc and loc[1] and loc[2] and loc[3] and MapUsable(loc[1]) then
        return { loc[1], loc[2], loc[3] }, nil
    end
    local q = DG.QuestieNpcLoc(npcID)
    if q and q[1] and MapUsable(q[1]) then
        return { q[1], q[2], q[3] }, nil
    end
    local e = slug and ns.DungeonEntry and ns.DungeonEntry[slug]
    if e and e[1] and MapUsable(e[1]) then
        return { e[1], e[2], e[3] }, L["副本入口"]
    end
    if loc and loc[1] and loc[2] and loc[3] then return { loc[1], loc[2], loc[3] }, nil end
    if q and q[1] and q[2] and q[3] then return { q[1], q[2], q[3] }, nil end
    return nil, nil
end

DG.ENTRY_NEAR = 7
DG.MARK_WORLD_ONLY = { [3216] = true }

DG.ITEM_TAG_SKIP = {
    ["守护者奇尔加"] = true,
    ["博学者诺克"] = true,
    ["梅森·康纳利"] = true,
    ["雷克西·铜钳"] = true,
    ["守護者奇爾加"] = true,
    ["博學者諾克"] = true,
    ["石匠康納利"] = true,
    ["瑞克希·銅鉗"] = true,
}

DG.Q_END_OBJ = {
    [1193] = true,
    [2278] = true,
    [2945] = true,
    [2951] = true,
    [2952] = true,
    [2953] = true,
    [3373] = true,
    [7761] = true,
}

DG.Q_END_INSTANCE = {
    [5463] = true,
    [8945] = true,
}

function DG.TriggerItemName(s)
    if type(s) ~= "string" or s == "" then return nil end
    local inner = s:match("由物品%[(.-)%]")
    if inner and inner ~= "" then return inner end
    if s == "物品触发" or s == "未收录" then return nil end
    if DG.ITEM_TAG_SKIP[s] then return nil end
    return s
end

function DG.TriggerItemTag(name)
    if type(name) == "string" and name ~= "" then
        return L["物品触发"] .. " · " .. ns.TR(name)
    end
    return L["物品触发"]
end

function DG.LocInDungeon(loc, slug, ref)
    if type(loc) ~= "table" or not slug then return false end
    if type(ref) == "number" and DG.MARK_WORLD_ONLY[ref] then return false end
    local e = ns.DungeonEntry and ns.DungeonEntry[slug]
    if type(e) ~= "table" then return false end
    local map, x, y = tonumber(loc[1]), tonumber(loc[2]), tonumber(loc[3])
    if not (map and x and y) or tonumber(e[1]) ~= map then return false end
    local ex, ey = tonumber(e[2]), tonumber(e[3])
    if not (ex and ey) then return false end
    local dx, dy = x - ex, y - ey
    return (dx * dx + dy * dy) <= (DG.ENTRY_NEAR * DG.ENTRY_NEAR)
end

function DG.MarkNPC(npcID, locOverride)
    local ver = select(4, GetBuildInfo()) or 0
    if ver < 16000 or ver > 16999 then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["地图标记仅无限客户端支持"], 1, 0.6, 0.2)
        end
        return
    end
    local loc = locOverride or (ns.NPCLoc and ns.NPCLoc[npcID])
    if not loc then loc = DG.QuestieNpcLoc(npcID) end
    if not loc then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, format(L["NPC #%d 未收录地图位置"], npcID), 1, 0.4, 0.4)
        end
        return
    end
    local mapID = loc[1]
    if not MapUsable(mapID) then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该位置的地图，无法标记"], 1, 0.4, 0.4)
        end
        return
    end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D
        and (not C_Map.CanSetUserWaypointOnMap or pcall(C_Map.CanSetUserWaypointOnMap, mapID)) then
        local pt = { uiMapID = mapID, position = _G.CreateVector2D(loc[2] / 100, loc[3] / 100) }
        pcall(C_Map.SetUserWaypoint, pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    ns.OpenWorldMapSafe(mapID)
end

function DG.ShowNpcTip(owner, npcID, locOverride, inDungeon)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(inDungeon and L["点击：在地图上标记此位置"] or L["点击：在地图上标记该 NPC"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    local loc = locOverride or (ns.NPCLoc and ns.NPCLoc[npcID])
    if loc then
        GameTooltip:AddLine(format("%s %.1f, %.1f", tostring(loc[4] or ""), loc[2], loc[3]),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
    else
        GameTooltip:AddLine(L["未收录该 NPC 的地图位置"],_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
    end
    GameTooltip:Show()
end

function DG.MarkEntrance(dungeonID)
    local ver = select(4, GetBuildInfo()) or 0
    if ver < 16000 or ver > 16999 then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["地图标记仅无限客户端支持"], 1, 0.6, 0.2)
        end
        return
    end
    local loc = dungeonID and ns.DungeonEntry and ns.DungeonEntry[dungeonID]
    if not loc then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该副本的入口位置"], 1, 0.4, 0.4)
        end
        return
    end
    local mapID = loc[1]
    if not MapUsable(mapID) then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该位置的地图，无法标记"], 1, 0.4, 0.4)
        end
        return
    end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D
        and (not C_Map.CanSetUserWaypointOnMap or pcall(C_Map.CanSetUserWaypointOnMap, mapID)) then
        local pt = { uiMapID = mapID, position = _G.CreateVector2D(loc[2] / 100, loc[3] / 100) }
        pcall(C_Map.SetUserWaypoint, pt)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    ns.OpenWorldMapSafe(mapID)
end

function DG.ShowEntranceTip(owner, dungeonID)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["点击：在地图上标记副本入口"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    local d = dungeonID and { id = dungeonID } or U.dungeonDetailCur
    local loc = d and ns.DungeonEntry and ns.DungeonEntry[d.id]
    if loc then
        local route = d and ns.DungeonEntryRoute and ns.DungeonEntryRoute[d.id]
        GameTooltip:AddLine((route and (L["副本入口"] .. " ") or "") ..
            format("%s %.1f, %.1f", tostring(loc[4] or ""), loc[2], loc[3]),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
        if route then
            for i = 1, #route do
                local p = route[i]
                GameTooltip:AddLine(tostring(p[4] or "") .. " " .. tostring(p[5] or "") .. " " ..
                    format("%.1f, %.1f", p[2], p[3]),_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
            end
        end
    else
        GameTooltip:AddLine(L["未收录该副本的入口位置"],_G.DF_NS.VisualComp.RGB( 0.6, 0.6, 0.6))
    end
    GameTooltip:Show()
end

function DG.EntrancePoints(dungeonID)
    local loc = dungeonID and ns.DungeonEntry and ns.DungeonEntry[dungeonID]
    if not loc then return nil end
    local route = dungeonID and ns.DungeonEntryRoute and ns.DungeonEntryRoute[dungeonID]
    local label = nil
    if route and type(loc[4]) == "string" and loc[4] ~= "" then
        for i = 1, #route do
            local p = route[i]
            if type(p) == "table" and p[1] ~= loc[1] then
                label = format(L["%s入口"], loc[4])
                break
            end
        end
    end
    local pts = { { mapID = loc[1], x = loc[2], y = loc[3], label = label, mapName = loc[4] } }
    if route then
        for i = 1, #route do
            local p = route[i]
            pts[#pts + 1] = { mapID = p[1], x = p[2], y = p[3], label = p[4], mapName = p[5] }
        end
    end
    return pts
end

function DG.MarkEntranceAt(dungeonID, idx)
    local ver = select(4, GetBuildInfo()) or 0
    if ver < 16000 or ver > 16999 then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["地图标记仅无限客户端支持"], 1, 0.6, 0.2)
        end
        return
    end
    local pts = DG.EntrancePoints(dungeonID)
    local p = pts and pts[idx or 1]
    if not p then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该副本的入口位置"], 1, 0.4, 0.4)
        end
        return
    end
    if not MapUsable(p.mapID) then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, L["未收录该位置的地图，无法标记"], 1, 0.4, 0.4)
        end
        return
    end
    if C_Map and C_Map.SetUserWaypoint and _G.CreateVector2D
        and (not C_Map.CanSetUserWaypointOnMap or pcall(C_Map.CanSetUserWaypointOnMap, p.mapID)) then
        local wp = { uiMapID = p.mapID, position = _G.CreateVector2D(p.x / 100, p.y / 100) }
        pcall(C_Map.SetUserWaypoint, wp)
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, false)
        end
    end
    ns.OpenWorldMapSafe(p.mapID)
end

function DG.ShowEntrancePointTip(owner, idx)
    if not GameTooltip then return end
    local d = U.dungeonDetailCur
    local pts = d and DG.EntrancePoints(d.id)
    local p = pts and pts[idx or 1]
    if not p then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["点击：在地图上标记此点"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    GameTooltip:AddLine(tostring(p.label or L["副本入口"]) .. " " .. tostring(p.mapName or "") .. " " ..
        format("%.1f, %.1f", p.x, p.y),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
    GameTooltip:Show()
end

function DG.QuestFlow(d)
    local t = ns.EnsureDungeonQuestFlow and ns.EnsureDungeonQuestFlow()
    if not t or not d then return nil end
    local f = t[d.id]
    if not f then return nil end
    if type(f.sec) == "table" and #f.sec > 0 then return f end
    if type(f.secA) == "table" or type(f.secH) == "table" then return f end
    return nil
end

function DG.CurQuestFlow(d)
    local f = DG.QuestFlow(d)
    if not f then return nil end
    local vs = U.dungeonQSide
    if vs ~= "A" and vs ~= "H" then vs = DG.PlayerSide() end
    if vs ~= "A" and vs ~= "H" then vs = "A" end
    local alt = f["sec" .. vs]
    if type(alt) == "table" and #alt > 0 then
        return { side = vs, sec = alt }
    end
    if f.secA or f.secH then return nil end
    if not f.side then return f end
    if f.side ~= vs then return nil end
    return f
end

function DG.QuestPageDefault(d)
    local ps = DG.PlayerSide()
    U.dungeonQSide = (ps == "A" or ps == "H") and ps or "A"
    U.dungeonQView = "list"
    U.dungeonQuestSel = nil
    U.dungeonQDetExt = nil
    U.dungeonQFlow = nil
    if d and DG.CurQuestFlow(d) then
        U.dungeonQFlow = true
    end
end

function DG.FlowQuestRow(id)
    if not id then return nil end
    DG.EnsureRowByID()
    local r = DG.__rowByID and DG.__rowByID[id]
    if r then return r end
    local list = DG.QuestList(U.dungeonDetailCur)
    for i = 1, #list do
        if list[i][1] == id then return list[i] end
    end
    return nil
end

function DG.FlowQuestStub(id)
    if not id then return nil end
    local ext = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo()
    local e = ext and ext[id]
    local row = {}
    row[1] = id
    if e then
        row[3] = e.lv
        row[5] = e.npc
        row[6] = e.zone
        row[16] = e.npcid
        row[17] = e.npc
    end
    return row
end

function DG.OpenQuest(id)
    if not id then return end
    U.dungeonQFlow = nil
    U.dungeonQuestSel = nil
    U.dungeonQDetExt = nil
    local inList = false
    local cur = U.dungeonDetailCur
    if cur then
        local ql = DG.QuestList(cur)
        for i = 1, #ql do
            if ql[i][1] == id then inList = true break end
        end
    end
    if inList then
        U.dungeonQuestSel = id
    else
        local ext = ns.EnsureDungeonQuestExtInfo and ns.EnsureDungeonQuestExtInfo()
        local oq = ns.DungeonQuestObj
        if (ext and ext[id]) or (type(oq) == "table" and oq[id]) then
            U.dungeonQDetExt = id
        else
            U.dungeonQuestSel = id
        end
    end
    U:RenderDungeonQuests()
    if ns.PlaySound then ns.PlaySound(1) end
end

function DG.HideFlowRows(pool)
    if not pool then return end
    local i
    for i = 1, #pool.fLab do pool.fLab[i]:Hide() end
    for i = 1, #pool.fTxt do pool.fTxt[i]:Hide() end
    for i = 1, #pool.fLink do pool.fLink[i]:Hide() end
    for i = 1, #pool.fNum do
        pool.fNum[i].ic:Hide()
        pool.fNum[i].fs:Hide()
        if pool.fNum[i].bt then pool.fNum[i].bt:Hide() end
    end
    pool.nFLab, pool.nFTxt, pool.nFLink, pool.nFNum = 0, 0, 0, 0
end

function DG.HideDetailRows(pool)
    if not pool then return end
    local i
    for i = 1, #pool.lab do pool.lab[i]:Hide() end
    for i = 1, #pool.kv do pool.kv[i]:Hide() end
    for i = 1, #pool.txt do pool.txt[i]:Hide() end
    for i = 1, #pool.node do pool.node[i]:Hide() end
    for i = 1, #pool.chip do pool.chip[i]:Hide() end
    for i = 1, #pool.npc do pool.npc[i]:Hide() end
    for i = 1, #pool.jump do pool.jump[i]:Hide() end
    if pool.spawn then for i = 1, #pool.spawn do pool.spawn[i]:Hide() end end
    if pool.badge then for i = 1, #pool.badge do pool.badge[i]:Hide() end end
    pool.nLab, pool.nKv, pool.nTxt, pool.nNode, pool.nChip, pool.nNpc, pool.nJump = 0, 0, 0, 0, 0, 0, 0
    pool.nSpawn = 0
    pool.nBadge = 0
    if U.dungeonQDetName then U.dungeonQDetName:Hide() end
    if U.dungeonQDetSt then U.dungeonQDetSt:Hide() end
    if U.dungeonQDetSearch then U.dungeonQDetSearch:Hide() end
end

function DG.FlowTakeTxt(child, pool)
    pool.nFTxt = pool.nFTxt + 1
    local i = pool.nFTxt
    local f = pool.fTxt[i]
    if not f then
        f = MakeFS(child, DG.Q_FS_DET, C_TEXT, "LEFT")
        f:SetWordWrap(false)
        pool.fTxt[i] = f
    end
    f:Show()
    return f
end

function DG.FlowTakeLink(child, pool)
    pool.nFLink = pool.nFLink + 1
    local i = pool.nFLink
    local b = pool.fLink[i]
    if not b then
        b = CreateFrame("Button", nil, child)
        b:EnableMouse(true)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel", function(_, delta)
            DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
        end)
        b.fs = MakeFS(b, DG.Q_FS_DET, C_TEXT, "LEFT")
        b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, -3)
        b.fs:SetWordWrap(false)
        b.ic = b:CreateTexture(nil, "ARTWORK")
        b.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        b.ic:SetSize(DG.Q_FLOW_MARK, DG.Q_FLOW_MARK)
        b.ic:SetPoint("LEFT", b, "LEFT", 0, 0)
        b.ic:Hide()
        b.icT = b:CreateTexture(nil, "OVERLAY")
        b.icT:SetAllPoints(b.ic)
        b.icT:Hide()
        b:SetScript("OnEnter", function(self)
            self.fs:SetTextColor(1, 1, 1, 1)
            if self.__npc then
                DG.ShowNpcTip(self, self.__npc)
            elseif self.__q then
                DG.ShowQuestTip(self, DG.FlowQuestRow(self.__q) or DG.FlowQuestStub(self.__q))
            elseif self.__item then
                DG.ShowItemTip(self, { self.__item })
            end
        end)
        b:SetScript("OnLeave", function(self)
            local c = self.__col or C_TEXT
            self.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
            GameTooltip:Hide()
        end)
        b:SetScript("OnClick", function(self)
            if self.__npc then
                DG.MarkNPC(self.__npc)
            elseif self.__q then
                DG.OpenQuest(self.__q)
            end
        end)
        pool.fLink[i] = b
    end
    b:Show()
    return b
end

local function FlowWrapLines(fs, lh, tw, avail)
    if tw and avail and avail > 0 then
        return math.max(1, math.ceil(tw / (avail * 0.95)))
    end
    local h = FSH(fs, lh)
    return math.max(1, math.ceil((h - 2) / lh))
end

function DG.FlowMark(b, st, col)
    if not b or not b.ic then return end
    if st and col then
        b.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        b.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 1))
        b.icT:SetTexture(DG.Q_MARK_SYM[st] or DG.Q_MARK_SYM.todo)
        local k = DG.Q_MARK_INK[st]
        if k then b.icT:SetVertexColor(_G.DF_NS.VisualComp.RGB(k[1], k[2], k[3], 1)) else b.icT:SetVertexColor(1, 1, 1, 1) end
        b.ic:Show()
        b.icT:Show()
    else
        b.ic:Hide()
        b.icT:Hide()
    end
end

function DG.FlowLine(child, pool, seg, x0, xEnd, y)
    local cx = x0
    for k = 1, #seg do
        local tk = seg[k]
        local tw
        if tk.n or tk.q or tk.i then
            local b = DG.FlowTakeLink(child, pool)
            local col, txt, icx, ob = C_LINK_NPC, nil, 0, nil
            if tk.n then
                txt = tk.n
                b.__npc, b.__q, b.__item = tk.id, nil, nil
                DG.FlowMark(b, nil)
            elseif tk.i then
                local inm, inHas = DG.ItemName(tk.id)
                if not inHas or not inm or inm == "" then inm = tk.i end
                local iq = DG.QualOf(tk.id)
                if type(iq) == "number" and iq >= 2 then
                    col = { DG.QColor(iq) }
                else
                    col = DG.Q_LINK_ITEM
                end
                b.__npc, b.__q, b.__item = nil, nil, tk.id
                DG.FlowMark(b, nil)
                b.ic:SetTexture(DG.ItemIcon(tk.id))
                b.ic:SetVertexColor(1, 1, 1, 1)
                b.ic:Show()
                txt = format("「%s%s」", DG.Q_FLOW_IDEO, inm)
                ob = "「"
            else
                local nm, hasName = DG.QuestName(tk.id)
                if not hasName or not nm or nm == "" then nm = tk.q end
                col = C_LINK_Q
                b.__npc, b.__q, b.__item = nil, tk.id, nil
                if hasName then
                    local st = DG.QuestBadgeState(tk.id)
                    local mc = DG.QStateColor(st)
                    DG.FlowMark(b, st, mc)
                    txt = format("《%s%s》", DG.Q_FLOW_IDEO, nm)
                    ob = "《"
                else
                    DG.FlowMark(b, nil)
                    txt = format("《%s》", nm)
                end
            end
            b.__col = col
            b.fs:ClearAllPoints()
            b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, -3)
            b.fs:SetWidth(0)
            b.fs:SetWordWrap(false)
            if ob and b.ic:IsShown() then
                b.fs:SetText(ob)
                icx = FSW(b.fs) or 0
            end
            b.ic:ClearAllPoints()
            b.ic:SetPoint("LEFT", b, "LEFT", icx, 0)
            b.fs:SetText(txt)
            b.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(col)))
            tw = FSW(b.fs) or 0
            if cx + tw > xEnd and cx > x0 then
                y = y - DG.Q_FLOW_H
                cx = x0
            end
            local avail = xEnd - cx
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", child, "TOPLEFT", cx, y)
            if tw > avail then
                local fw = avail
                if fw < 10 then fw = 10 end
                b.fs:SetWidth(fw)
                b.fs:SetWordWrap(true)
                local lns = FlowWrapLines(b.fs, DG.Q_FLOW_H, tw, fw)
                b:SetSize(avail, lns * DG.Q_FLOW_H)
                y = y - (lns - 1) * DG.Q_FLOW_H
                cx = xEnd
            else
                b:SetSize(tw, DG.Q_FLOW_H)
                cx = cx + tw
            end
        else
            local f = DG.FlowTakeTxt(child, pool)
            f:SetWidth(0)
            f:SetWordWrap(false)
            f:SetText(tk.t or "")
            tw = FSW(f)
            if cx + tw > xEnd and cx > x0 then
                y = y - DG.Q_FLOW_H
                cx = x0
            end
            local avail = xEnd - cx
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", child, "TOPLEFT", cx, y - 3)
            if tw > avail then
                f:SetWidth(avail)
                f:SetWordWrap(true)
                local lns = FlowWrapLines(f, DG.Q_FLOW_H, tw, avail)
                y = y - (lns - 1) * DG.Q_FLOW_H
                cx = xEnd
            else
                cx = cx + tw
            end
        end
    end
    return y - DG.Q_FLOW_H
end

function DG.FlowStepText(seg)
    if type(seg) ~= "table" then return "" end
    local out = {}
    for k = 1, #seg do
        local tk = seg[k]
        if type(tk) == "table" then
            local s
            if tk.n then
                s = tk.n
            elseif tk.q then
                local nm = DG.QuestName(tk.id)
                if not nm or nm == "" then nm = tk.q end
                s = format("《%s》", nm)
            elseif tk.i then
                local nm, hasName = DG.ItemName(tk.id)
                if not hasName or not nm or nm == "" then nm = tk.i end
                s = format("「%s」", nm)
            else
                s = tk.t
            end
            if type(s) == "string" and s ~= "" then out[#out + 1] = s end
        end
    end
    local txt = table.concat(out)
    txt = txt:gsub("^%s+", "")
    txt = txt:gsub("%s+$", "")
    return txt
end

function DG.SendFlowStepToChat(text)
    if type(text) ~= "string" or text == "" then return false end
    if type(ChatFrame_OpenChat) ~= "function" then return false end
    ChatFrame_OpenChat(text)
    return true
end

function DG.RenderQuestFlow(child, pool, d, keep)
    local flow = DG.CurQuestFlow(d)
    if not flow then return end
    local xEnd = DG.Q_DET_W - 16
    local y = -DG.Q_PAD
    pool.nFLab, pool.nFTxt, pool.nFLink, pool.nFNum = 0, 0, 0, 0
    for si = 1, #flow.sec do
        local sec = flow.sec[si]
        pool.nFLab = pool.nFLab + 1
        local li = pool.nFLab
        local lab = pool.fLab[li]
        if not lab then
            lab = MakeFS(child, DG.Q_FS_DET, C_GOLD, "LEFT")
            lab:SetWordWrap(false)
            pool.fLab[li] = lab
        end
        lab:SetText(sec.hd)
        lab:ClearAllPoints()
        lab:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y)
        lab:Show()
        y = y - DG.Q_FLOW_H
        for i = 1, #(sec.st or {}) do
            pool.nFNum = pool.nFNum + 1
            local ni = pool.nFNum
            local num = pool.fNum[ni]
            if not num then
                num = {}
                num.ic = child:CreateTexture(nil, "ARTWORK")
                num.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                num.ic:SetSize(DG.Q_FLOW_DOT, DG.Q_FLOW_DOT)
                num.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.22, 0.25, 0.30, 1))
                num.fs = MakeFS(child, 12, C_GREY, "CENTER")
                num.fs:SetSize(DG.Q_FLOW_DOT, DG.Q_FLOW_DOT)
                num.bt = CreateFrame("Button", nil, child)
                num.bt:SetSize(DG.Q_FLOW_DOT + 4, DG.Q_FLOW_DOT + 2)
                num.bt:EnableMouseWheel(true)
                num.bt:SetScript("OnMouseWheel", function(_, delta)
                    DG.WheelScroll(U.dungeonQDet, child, delta)
                end)
                num.bt:SetScript("OnEnter", function(self)
                    local acc = ns.hui and ns.hui.ACCENT
                    if acc then
                        num.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(acc[1], acc[2], acc[3], 1))
                    else
                        num.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.32, 0.38, 0.46, 1))
                    end
                    num.fs:SetTextColor(1, 1, 1, 1)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(L["点击：填入聊天输入框"], 1, 1, 1)
                end)
                num.bt:SetScript("OnLeave", function()
                    num.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.22, 0.25, 0.30, 1))
                    num.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C_GREY[1], C_GREY[2], C_GREY[3], 1))
                    GameTooltip:Hide()
                end)
                num.bt:SetScript("OnClick", function(self)
                    if DG.SendFlowStepToChat(self.__txt) then
                        if ns.PlaySound then ns.PlaySound(1) end
                    end
                end)
                pool.fNum[ni] = num
            end
            num.bt.__txt = DG.FlowStepText(sec.st[i])
            num.bt:ClearAllPoints()
            num.bt:SetPoint("CENTER", num.ic, "CENTER", 0, 0)
            num.bt:Show()
            num.ic:ClearAllPoints()
            num.ic:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y - 2)
            num.ic:Show()
            num.fs:ClearAllPoints()
            num.fs:SetPoint("CENTER", num.ic, "CENTER", 0, 0)
            num.fs:SetText(tostring(i))
            num.fs:Show()
            y = DG.FlowLine(child, pool, sec.st[i], DG.Q_FLOW_DOT + 6, xEnd, y)
            y = y - DG.Q_FLOW_ST_GAP
        end
        y = y - DG.Q_FLOW_SEC_GAP
    end
    local i
    for i = pool.nFLab + 1, #pool.fLab do pool.fLab[i]:Hide() end
    for i = pool.nFTxt + 1, #pool.fTxt do pool.fTxt[i]:Hide() end
    for i = pool.nFLink + 1, #pool.fLink do pool.fLink[i]:Hide() end
    for i = pool.nFNum + 1, #pool.fNum do
        pool.fNum[i].ic:Hide()
        pool.fNum[i].fs:Hide()
        if pool.fNum[i].bt then pool.fNum[i].bt:Hide() end
    end
    child:SetHeight(math.max(10, -y + 12))
    DG.ClampScroll(U.dungeonQDet, child, keep)
    DG.UpdateQDetBar()
end

function DG.EnsureFlowCard(child)
    if U.dungeonQFlowCard then return U.dungeonQFlowCard end
    local c = CreateFrame("Button", nil, child, "BackdropTemplate")
    c:SetSize(DG.Q_LIST_W - DG.Q_PAD * 2 - 8, DG.Q_ROW_H)
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    HuiCardFX(c, 12, 2)
    c:EnableMouse(true)
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel", function(_, delta)
        DG.WheelScroll(U.dungeonQuestScroll, U.dungeonQuestChild, delta)
    end)
    c:SetScript("OnClick", function()
        U.dungeonQFlow = true
        U.dungeonQuestSel = nil
        U.dungeonQDetExt = nil
        U.dungeonQView = "list"
        U:RenderDungeonQuests()
        if ns.PlaySound then ns.PlaySound(1) end
    end)
    c:SetScript("OnEnter", function(self)
        DG.PaintQListRow(self, (U.dungeonQFlow == true) and "sel" or "hover")
    end)
    c:SetScript("OnLeave", function(self)
        DG.PaintQListRow(self, (U.dungeonQFlow == true) and "sel" or "norm")
    end)
    c.fac = c:CreateTexture(nil, "ARTWORK")
    c.fac:SetSize(DG.Q_FAC_ICON_SZ, DG.Q_FAC_ICON_SZ)
    c.fac:SetPoint("LEFT", c, "LEFT", 10, 0)
    c.name = MakeFS(c, DG.Q_FS_NAME, C_TEXT, "LEFT")
    c.name:SetPoint("LEFT", c, "LEFT", 10 + DG.Q_FAC_ICON_SZ + 6, 0)
    c.name:SetWidth(200)
    c.name:SetWordWrap(false)
    c.sub = MakeFS(c, 14, C_GREY, "RIGHT")
    c.sub:SetPoint("RIGHT", c, "RIGHT", -10, 0)
    c.sub:SetWidth(240)
    c.sub:SetWordWrap(false)
    U.dungeonQFlowCard = c
    return c
end

function DG.PaintOVFlowCard(st)
    local c = U.dungeonQOVFlowCard
    if not c then return end
    if c.__ovSt == st then return end
    c.__ovSt = st
    local hui = ns.hui
    local lv = hui and hui.layer
    if not (hui and lv and hui.GlassPaint and c.__huiCard) then
        if st == "sel" then
            c:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
            c:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 0.9))
        else
            c:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
            c:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
        end
        return
    end
    local ACC = hui.ACCENT
    local col
    if st == "sel" then
        col = {
            lv.L2[1] + (ACC[1] - lv.L2[1]) * 0.28,
            lv.L2[2] + (ACC[2] - lv.L2[2]) * 0.28,
            lv.L2[3] + (ACC[3] - lv.L2[3]) * 0.28,
            1,
        }
    elseif st == "hover" then
        col = lv.L4
    else
        col = lv.L2
    end
    local bp = c.__huiCard
    for i = 1, #bp.fill do
        local t = bp.fill[i]
        if t and t.__huiGlass then
            t.__huiGlass.c = col
            hui.GlassPaint(t)
        end
    end
    if c.__hov then
        for i = 1, #c.__hov do c.__hov[i]:Hide() end
    end
    if hui.PaintRowSelect then
        hui.PaintRowSelect(c, st == "sel")
        if c.__huiRowSelTex then c.__huiRowSelTex:Hide() end
        if skin then skin.Select(c,st=="sel"); skin.CardHover(c,st=="hover") end
    end
    if c.name then
        if st == "sel" then
            c.name:SetTextColor(1, 1, 1, 1)
        else
            c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(C_TEXT[1], C_TEXT[2], C_TEXT[3], 1))
        end
    end
end

function DG.SyncOverviewFlowCard()
    local c = U.dungeonQOVFlowCard
    if not c or not c:IsShown() then return end
    DG.PaintOVFlowCard((U.dungeonQFlow == true) and "sel" or "norm")
end

function DG.EnsureOVFlowCard(canvas)
    if U.dungeonQOVFlowCard then return U.dungeonQOVFlowCard end
    local c = CreateFrame("Button", nil, canvas, "BackdropTemplate")
    c:SetSize(DG.Q_OV_W, DG.Q_OV_H)
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    HuiCardFX(c, 12, 2)
    c:EnableMouse(true)
    c:EnableMouseWheel(true)
    c:SetScript("OnMouseWheel", function(_, delta)
        if U.dungeonQOVWheel then U.dungeonQOVWheel(delta) end
    end)
    c:SetScript("OnClick", function()
        U.dungeonQFlow = true
        U.dungeonQuestSel = nil
        U.dungeonQDetExt = nil
        U:RenderQuestDetail()
        DG.SyncOverviewFlowCard()
        if ns.PlaySound then ns.PlaySound(1) end
    end)
    c:SetScript("OnEnter", function()
        DG.PaintOVFlowCard((U.dungeonQFlow == true) and "sel" or "hover")
    end)
    c:SetScript("OnLeave", function()
        DG.SyncOverviewFlowCard()
    end)
    c.fac = c:CreateTexture(nil, "ARTWORK")
    c.fac:SetSize(DG.Q_FAC_ICON_SZ, DG.Q_FAC_ICON_SZ)
    c.fac:SetPoint("LEFT", c, "LEFT", 6, 0)
    c.name = MakeFS(c, DG.Q_FS_NAME, C_TEXT, "LEFT")
    c.name:SetWordWrap(false)
    c.sub = MakeFS(c, 12, C_GREY, "LEFT")
    c.sub:SetWordWrap(false)
    U.dungeonQOVFlowCard = c
    return c
end

function DG.PaintOverviewFlow(d, canvas, x, w)
    local flow = DG.CurQuestFlow(d)
    local c = U.dungeonQOVFlowCard
    if not flow then
        if c then c:Hide() end
        return
    end
    if not c then c = DG.EnsureOVFlowCard(canvas) end
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, 0)
    c:SetSize(w, DG.Q_OV_H)
    local nx = 6
    local oside = flow.side
    if oside ~= "A" and oside ~= "H" then oside = U.dungeonQSide end
    local ico = (oside == "A" or oside == "H") and DG.Q_FAC_ICON[oside] or nil
    if ico then
        c.fac:SetTexture(ico)
        c.fac:Show()
        nx = nx + DG.Q_FAC_ICON_SZ + 4
    else
        c.fac:Hide()
    end
    c.name:ClearAllPoints()
    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", nx, -5)
    c.name:SetWidth(w - nx - 6)
    c.name:SetText(L["副本任务总览"])
    c.sub:ClearAllPoints()
    c.sub:SetPoint("TOPLEFT", c, "TOPLEFT", nx, -25)
    c.sub:SetWidth(w - nx - 6)
    c.sub:SetText(L["点击查看详细副本任务流程"])
    c:Show()
    DG.SyncOverviewFlowCard()
end

function U:RenderQuestDetail(layoutOnly)
    local native = skin and skin.IsActive() or false
    if not layoutOnly then DG.__bagGen = (DG.__bagGen or 0) + 1 end
    local d = U.dungeonDetailCur
    local child, pool = U.dungeonQDetChild, U.dungeonQDetPool
    if not (d and child and pool) then return end
    local detW = DG.Q_DET_W

    local flow = U.dungeonQFlow and DG.CurQuestFlow(d) or nil
    local detKey
    if flow then
        detKey = "F:" .. tostring(d.id) .. ":" .. tostring(flow.side or "-")
    elseif U.dungeonQDetExt then
        detKey = "E:" .. tostring(U.dungeonQDetExt) .. ":" .. tostring(d.id)
    else
        detKey = "Q:" .. tostring(U.dungeonQuestSel) .. ":" .. tostring(d.id)
    end
    local keepDet = (detKey == U.dungeonQDetKey)
        and (U.dungeonQDet and U.dungeonQDet:GetVerticalScroll() or 0) or 0
    U.dungeonQDetKey = detKey

    if flow then
        DG.HideDetailRows(pool)
        DG.RenderQuestFlow(child, pool, d, keepDet)
        DG.SyncOverviewFlowCard()
        return
    end
    U.dungeonQFlow = nil
    DG.HideFlowRows(pool)
    DG.SyncOverviewFlowCard()

    local q
    if U.dungeonQDetExt then
        q = DG.ExtQuestRow(U.dungeonQDetExt)
    else
        local qlist = DG.QuestList(d)
        for _, row in ipairs(qlist) do
            if row[1] == U.dungeonQuestSel then q = row end
        end
        if not q and U.dungeonQuestSel then q = DG.QuestRowByID(U.dungeonQuestSel) end
    end

    DG.HideDetailRows(pool)
    local y = -DG.Q_PAD

    local MARK_SYM = DG.Q_MARK_SYM
    local MARK_SYM_INK = DG.Q_MARK_INK
    local function rowMark(r, st, col)
        if not r.ic then return end
        if st and col then
            r.ic:SetVertexColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 1))
            r.icT:SetTexture(MARK_SYM[st] or MARK_SYM.todo)
            local k = MARK_SYM_INK[st]
            if k then
                r.icT:SetVertexColor(_G.DF_NS.VisualComp.RGB(k[1], k[2], k[3], 1))
            else
                r.icT:SetVertexColor(1, 1, 1, 1)
            end
            r.ic:Show()
            r.icT:Show()
        else
            r.ic:Hide()
            r.icT:Hide()
        end
    end
    local function takeLab()
        pool.nLab = pool.nLab + 1
        local i = pool.nLab
        local f = pool.lab[i]
        if not f then
            f = MakeFS(child, 14, C_GREY, "LEFT")
            pool.lab[i] = f
        end
        if skin then f:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(native and C_GOLD or C_GREY))) end
        return f
    end
    local function takeKv()
        pool.nKv = pool.nKv + 1
        local i = pool.nKv
        local f = pool.kv[i]
        if not f then
            f = MakeFS(child, DG.Q_FS_DET, C_TEXT, "LEFT")
            f:SetWidth(detW - 8)
            f:SetWordWrap(false)
            pool.kv[i] = f
        end
        if skin then f:SetWordWrap(native) end
        return f
    end
    local function takeBadge()
        pool.nBadge = (pool.nBadge or 0) + 1
        local i = pool.nBadge
        local b = pool.badge[i]
        if not b then
            b = DG.MakeBadge(child, DG.Q_BADGE_CLS_BG)
            pool.badge[i] = b
        end
        return b
    end
    local function fitChip(b, text, col)
        if col then DG.BadgeTint(b, col) end
        if native then b.lab:SetText(text) end
        local w = FSW(b.lab, 20) + DG.Q_BADGE_PAD * 2
        if w < DG.Q_BADGE_MIN_W then w = DG.Q_BADGE_MIN_W end
        if ns.hui and ns.hui.PaintSolidChip and b.__chipFill then
            ns.hui.PaintSolidChip(b, text, b.__chipCol, w)
        else
            b.lab:SetText(text)
            b:SetWidth(w)
        end
        b:Show()
        return w
    end
    local function nodeClsChip(r, prow)
        local cbs = r.clsB
        if type(cbs) == "table" then
            for k = 1, #cbs do cbs[k]:Hide() end
        end
        local pcls = prow and prow[15] or nil
        local plist = pcls and DG.QClassList(pcls) or nil
        if not (plist and #plist > 0) then
            r.sub:SetWidth(detW - 18)
            return 0
        end
        local cb = DG.ClsBadgeAt(r, 1)
        local clab = DG.QClassLabel(plist[1]) or plist[1]
        local cw = fitChip(cb, clab, DG.QClassColor(plist[1]))
        cb:ClearAllPoints()
        cb:SetPoint("TOPRIGHT", r, "TOPRIGHT", -12, -25)
        r.sub:SetWidth(detW - 18 - cw - 8)
        return cw
    end
    local function takeNpc()
        pool.nNpc = pool.nNpc + 1
        local i = pool.nNpc
        local f = pool.npc[i]
        if not f then
            f = CreateFrame("Button", nil, child)
            f:SetSize(detW, 24)
            f:EnableMouse(true)
            f:EnableMouseWheel(true)
            f:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
            end)
            f.fs = MakeFS(f, DG.Q_FS_DET, C_TEXT, "LEFT")
            f.fs:SetWidth(detW - 76)
            f.fs:SetWordWrap(false)
            f.fs:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
            local mb = NewButton(f, L["地图"], 68, 24, 14)
            AddBtnIcon(mb, "EntryPin", 14, 5)
            mb:SetPoint("RIGHT", f.fs, "RIGHT", 74, 0)
            mb:SetScript("OnClick", function(self)
                local p = self:GetParent()
                if p.__npc or p.__loc then
                    DG.MarkNPC(p.__npc, p.__loc)
                elseif UIErrorsFrame and UIErrorsFrame.AddMessage then
                    pcall(UIErrorsFrame.AddMessage, UIErrorsFrame,
                          L["该任务没有可标记的位置"], 1, 0.7, 0.3)
                end
            end)
            mb:SetScript("OnEnter", function(self)
                local p = self:GetParent()
                if p.__npc or p.__loc then DG.ShowNpcTip(self, p.__npc, p.__loc, p.__inDungeon) end
            end)
            mb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            f.mark = mb
            pool.npc[i] = f
        end
        if skin then
            f.fs:SetWordWrap(native)
            f:SetHeight(24)
            f.mark:ClearAllPoints()
            if native then f.mark:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, 0)
            else f.mark:SetPoint("RIGHT", f.fs, "RIGHT", 74, 0) end
        end
        return f
    end
    local function markLabel(f, loc, force)
        if not f.mark then return end
        local inside = (force == true) or DG.LocInDungeon(loc, d.id, f.__npc)
        f.__inDungeon = inside
        f.mark:SetText(inside and L["副本"] or L["地图"])
    end
    local function takeSpawn()
        pool.nSpawn = (pool.nSpawn or 0) + 1
        local i = pool.nSpawn
        local f = pool.spawn[i]
        if not f then
            f = CreateFrame("Button", nil, child)
            f:SetSize(90, 22)
            f:EnableMouse(true)
            f:EnableMouseWheel(true)
            f:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
            end)
            f.fs = MakeFS(f, DG.Q_FS_DET, C_DIM, "LEFT")
            f.fs:SetWordWrap(false)
            f.fs:SetPoint("LEFT", f, "LEFT", 0, 0)
            f:SetScript("OnClick", function(self)
                if self.__loc then DG.MarkNPC(self.__npc, self.__loc) end
            end)
            f:SetScript("OnEnter", function(self)
                if self.fs then self.fs:SetTextColor(1, 1, 1) end
                if not self.__loc or not GameTooltip then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(L["点击：在地图上标记此位置"],_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
                GameTooltip:AddLine(format("%s %.1f, %.1f", self.__zoneTxt or "",
                                           self.__loc[2], self.__loc[3]),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
                GameTooltip:Show()
            end)
            f:SetScript("OnLeave", function(self)
                if self.fs then self.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM))) end
                GameTooltip:Hide()
            end)
            pool.spawn[i] = f
        end
        return f
    end
    local function takeJump()
        pool.nJump = pool.nJump + 1
        local i = pool.nJump
        local f = pool.jump[i]
        if not f then
            f = CreateFrame("Button", nil, child, "BackdropTemplate")
            f:SetHeight(30)
            f:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            if not f.__huiCard then HuiCardFX(f, 6, 2) end
            f:EnableMouse(true)
            f:EnableMouseWheel(true)
            f:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
            end)
            f.lab = MakeFS(f, 13, C_GOLD, "LEFT")
            f.lab:SetPoint("LEFT", f, "LEFT", 10, 0)
            f:SetScript("OnEnter", function(self)
                if not HuiCardState(self, "hover") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE_HOVER)
                end
            end)
            f:SetScript("OnLeave", function(self)
                if not HuiCardState(self, "norm") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
                end
            end)
            f:SetScript("OnClick", function(self)
                local CQ = ns.ClassQuestUI
                if self.__qid and CQ and CQ.FocusByQuest then
                    ns.OpenPage("Tier")
                    CQ.FocusByQuest(self.__qid)
                end
            end)
            pool.jump[i] = f
        end
        if not f.__huiCard then
            f:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
            f:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
        end
        return f
    end
    local function takeTxt()
        pool.nTxt = pool.nTxt + 1
        local i = pool.nTxt
        local f = pool.txt[i]
        if not f then
            f = MakeFS(child, DG.Q_FS_DET, C_TEXT, "LEFT")
            f:SetWidth(detW - 8)
            pool.txt[i] = f
        end
        return f
    end
    local CHAIN_GLOW_INK = { 1, 0.72, 0.25 }
    local function nodeGlow(r, on)
        local h = ns.hui
        if not (h and type(h.SkinShadow) == "function") then return end
        local pcs = r.__huiShadow
        if on and not pcs then
            local ok, v = pcall(h.SkinShadow, r, 8, 0.85)
            if ok and type(v) == "table" then pcs = v end
        end
        if type(pcs) ~= "table" then return end
        for i = 1, #pcs do
            local t = pcs[i]
            if on then
                pcall(t.SetVertexColor, t,_G.DF_NS.VisualComp.RGB( CHAIN_GLOW_INK[1], CHAIN_GLOW_INK[2], CHAIN_GLOW_INK[3]))
                if t.SetAlpha then t:SetAlpha(0.85) end
                t:Show()
            else
                t:Hide()
            end
        end
    end
    local function chainHeight(r)
        if not native then return 38 end
        local width = r:GetWidth()
        local status = r.st:IsShown() and (FSW(r.st) + 26) or 8
        if r.curTag and r.curTag:IsShown() then status = status + FSW(r.curTag) + 8 end
        r.name:SetWidth(math.max(40, width - 16 - status))
        local second = 9 + math.max(16, FSH(r.name))
        local cb = r.clsB and r.clsB[1]
        local chip = cb and cb:IsShown()
        r.sub:SetWidth(math.max(40, width - 16 - (chip and cb:GetWidth() + 12 or 0)))
        r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -second)
        if chip then cb:SetPoint("TOPRIGHT", r, "TOPRIGHT", -12, -second) end
        local h = second + math.max(FSH(r.sub), chip and DG.Q_BADGE_H or 14) + 6
        r:SetHeight(h)
        return h
    end
    local function takeNode()
        pool.nNode = pool.nNode + 1
        local i = pool.nNode
        local r = pool.node[i]
        if not r then
            r = CreateFrame("Button", nil, child, "BackdropTemplate")
            r:SetSize(detW - DG.Q_CHAIN_INSET * 2, 38)
            r:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            HuiCardFX(r, 10, 2)
            if skin and skin.WardrobeCard then skin.WardrobeCard(r) end
            r:EnableMouse(true)
            r:EnableMouseWheel(true)
            r:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
            end)
            r:SetScript("OnEnter", function(self)
                if not HuiCardState(self, "hover") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE_HOVER)
                end
                if self.__q then DG.ShowQuestTip(self, self.__q) end
            end)
            r:SetScript("OnLeave", function(self)
                if not HuiCardState(self, "norm") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
                end
                GameTooltip:Hide()
            end)
            r:SetScript("OnClick", function()
                if r.__q then
                    DG.OpenQuest(r.__q[1])
                    return
                end
                if r.__npc or r.__loc then DG.MarkNPC(r.__npc, r.__loc) end
            end)
            r.name = MakeFS(r, 14, C_TEXT, "LEFT")
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -3)
            r.name:SetWidth(detW - 126)
            r.name:SetWordWrap(false)
            r.st = MakeFS(r, 14, C_GREY, "RIGHT")
            r.st:SetPoint("TOPRIGHT", r, "TOPRIGHT", -26, -3)
            r.ic = r:CreateTexture(nil, "ARTWORK")
            r.ic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
            r.ic:SetSize(DG.Q_BADGE_H, DG.Q_BADGE_H)
            r.ic:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -4)
            r.ic:Hide()
            r.icT = r:CreateTexture(nil, "OVERLAY")
            r.icT:SetAllPoints(r.ic)
            r.icT:Hide()
            r.sub = MakeFS(r, 12, C_GREY, "LEFT")
            r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -23)
            r.sub:SetWidth(detW - 18)
            r.sub:SetWordWrap(false)
            pool.node[i] = r
        end
        r:SetSize(detW - DG.Q_CHAIN_INSET * 2, 38)
        if not r.__huiCard then
            r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
            r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
        end
        if skin then
            r.name:SetWordWrap(native)
            r.sub:SetWordWrap(native)
            if native then skin.LargeCard(r)
            else
                r.name:SetWidth(detW - 126)
                r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 8, -23)
            end
        end
        nodeGlow(r, false)
        if type(r.curTag) == "table" then r.curTag:Hide() end
        return r
    end
    local function takeChip()
        pool.nChip = pool.nChip + 1
        local i = pool.nChip
        local r = pool.chip[i]
        if not r then
            r = CreateFrame("Button", nil, child, "BackdropTemplate")
            r:SetSize(detW, 44)
            r:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            if not r.__huiCard then HuiCardFX(r, 6, 2) end
            if skin and skin.WardrobeCard then skin.WardrobeCard(r) end
            r:EnableMouse(true)
            r:EnableMouseWheel(true)
            r:SetScript("OnMouseWheel", function(_, delta)
                DG.WheelScroll(U.dungeonQDet, U.dungeonQDetChild, delta)
            end)
            r:SetScript("OnEnter", function(self)
                if not HuiCardState(self, "hover") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG_HOVER)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE_HOVER)
                end
                if self.__it then DG.ShowItemTip(self, self.__it) end
            end)
            r:SetScript("OnLeave", function(self)
                if not HuiCardState(self, "norm") then
                    self:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                    self:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
                end
                GameTooltip:Hide()
            end)
            r:SetScript("OnClick", function(self, button) DG.ItemShiftClick(self, button) end)
            r.icon = r:CreateTexture(nil, "ARTWORK")
            r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
            r.icon:SetSize(32, 32)
            r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
            r.name = MakeFS(r, DG.Q_FS_DET, C_TEXT, "LEFT")
            r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -6)
            r.name:SetWidth(detW - 46 - 8)
            r.name:SetWordWrap(false)
            r.sub = MakeFS(r, 12, C_GREY, "LEFT")
            r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -26)
            r.sub:SetWordWrap(false)
            r.badge = MakeFS(r, 12, C_GREY, "RIGHT")
            r.badge:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -26)
            r.badge:SetWidth(46)
            r.badge:SetWordWrap(false)
            pool.chip[i] = r
        end
        if not r.__huiCard then
            r:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
            r:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
        end
        return r
    end

    local function put(f, h)
        if native then
            if f.mark then
                h = math.max(28, FSH(f.fs) + 8)
                f:SetHeight(h)
            elseif f.GetStringHeight and f:IsObjectType("FontString") then
                h = math.max(h, FSH(f) + 4)
            end
        end
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", child, "TOPLEFT", 0, y)
        f:Show()
        y = y - h
    end

    local name = U.dungeonQDetName
    if skin then name:SetWordWrap(native) end
    local stf = U.dungeonQDetSt
    if not q then
        U.dungeonQDetGains = nil
        name:ClearAllPoints()
        name:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -DG.Q_PAD)
        name:SetWidth(DG.Q_DET_W - 8)
        name:SetText(L["点左侧任务查看详情"])
        name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        name:Show()
        stf:Hide()
        if U.dungeonQDetSearch then U.dungeonQDetSearch:Hide() end
        child:SetHeight(DG.Q_PAD + 24 + DG.Q_PAD)
        return
    end

    U.dungeonQDetGains = { questID = q[1], sig = DG.QuestDataSig(q[1]) }
    if not layoutOnly then DG.RequestQuestRewardData(q[1]) end

    local nm, hasName = DG.QuestName(q[1])
    local st = DG.QuestBadgeState(q[1])
    local col = DG.QStateColor(st)
    if hasName then nm = nm .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), q[1]) end
    name:SetText(nm)
    name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(hasName and C_GOLD or C_GREY)))
    name:ClearAllPoints()
    name:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -DG.Q_PAD)
    name:Show()
    local qsBtn = U.dungeonQDetSearch
    if qsBtn then
        qsBtn.__qid = q[1]
        qsBtn:ClearAllPoints()
        qsBtn:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, -DG.Q_PAD)
        qsBtn:Show()
        name:SetWidth(detW - 8 - qsBtn:GetWidth() - 8)
    end
    y = -(DG.Q_PAD + (native and math.max(28, FSH(name) + 7) or 26))
    stf:SetText(hasName and (L["状态："] .. (DG.Q_STATUS_TAG[st] or "")) or L["暂时没有客户端数据"])
    stf:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(hasName and col or C_DARKGREY)))
    put(stf, 22)

    local lvClient = DG.QuestLevel(q[1])
    local attain = q[3] and format(L["%d 级可接"], q[3]) or nil
    local lvCol = lvClient and DG.DifficultyColor(lvClient) or nil
    local lvTxt = ""
    if attain then
        lvTxt = DG.Hex(C_GOLD) .. attain .. "|r"
        if lvClient or q[4] then
            local lvSeg = format(L[" · 任务等级 Lv%s"], tostring(lvClient or q[4]))
            lvTxt = lvTxt .. (lvCol and DG.Hex(lvCol) .. lvSeg .. "|r" or lvSeg)
        end
    elseif lvClient or q[4] then
        local lvSeg = format(L["任务等级 Lv%s"], tostring(lvClient or q[4]))
        lvTxt = lvCol and DG.Hex(lvCol) .. lvSeg .. "|r" or lvSeg
    end
    local shareSeg
    do
        local push = DG.QLCall("IsPushableQuest", q[1])
        if push ~= nil then
            shareSeg = DG.Hex(C_GREY) .. L["共享"] .. "：|r"
                .. (push and DG.Hex(C_GREEN) .. L["可分享"] .. "|r"
                        or DG.Hex(C_RED) .. L["不可共享"] .. "|r")
        end
    end
    if lvTxt ~= "" then
        local f = takeKv()
        f:SetText(DG.Hex(C_GREY) .. L["可接等级"] .. "：|r" .. lvTxt
            .. (shareSeg and " · " .. shareSeg or ""))
        put(f, 24)
    elseif shareSeg then
        local f = takeKv()
        f:SetText(shareSeg)
        put(f, 24)
    end
    if q[13] and #q[13] > 0 then
        local parts = {}
        for _, d in ipairs(q[13]) do
            local dc = DG.Q_DIFF_COLOR[d[2]] or C_GREY
            parts[#parts + 1] = DG.Hex(dc) .. tostring(d[1]) .. "|r"
        end
        local f = takeKv()
        f:SetText(DG.Hex(C_GREY) .. L["任务难度"] .. "：|r" .. table.concat(parts, "  "))
        put(f, 24)
    end
    local startNpcID = q[16]
    local sn = (not q[16]) and DG.QuestStartNpc(q[1]) or nil
    if not startNpcID and sn then startNpcID = sn[1] end
    local smap, sx, sy, szone = DG.StartLoc(q[1], startNpcID)
    local slocFull = (smap and DG.LocText(smap, sx, sy, szone)) or DG.ZoneShort(q[6])
    local slocShort = (smap and DG.ZoneLabel(smap, szone)) or DG.ZoneShort(q[6])
    local where = q[5] or ""
    if where == "" then
        local slr0 = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]]
        if slr0 and type(slr0[2]) == "string" and slr0[2] ~= "" then
            where = slr0[2]
        end
    end
    local startItem, itemStart
    if not q[16] then
        local slrI = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]]
        if not (slrI and tonumber(slrI[1])) then
            startItem = DG.TriggerItemName(where)
            if startItem then
                itemStart = true
                where = DG.TriggerItemTag(startItem)
            elseif where == "物品触发" or q[8] == true then
                itemStart = true
                where = L["物品触发"]
            end
        end
    end
    if itemStart then
        slocFull, slocShort = L["副本"], L["副本"]
    end
    where = ns.TR(where)
    local wplain = where
    if where ~= "" and not q[16] then
        where = (_G.DF_NS.VisualComp.Code("ffd100")) .. where .. "|r"
    end
    do
        local sid = q[16]
        if not sid then
            local slr1 = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]]
            sid = slr1 and tonumber(slr1[1]) or nil
        end
        if sid then
            local nm = (q[17] and q[17] ~= "" and q[17]) or q[5] or wplain
            where = (_G.DF_NS.VisualComp.Code("ffd100")) .. nm .. "|r" .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), sid)
        end
    end
    local whereFull, whereShort = where, where
    if slocFull and slocFull ~= "" then
        whereFull = (where ~= "" and (where .. " · " .. slocFull) or slocFull)
    end
    if slocShort and slocShort ~= "" then
        whereShort = (where ~= "" and (where .. " · " .. slocShort) or slocShort)
    end
    if where ~= "" then
        local f
        local slr = (not q[16]) and (not sn) and ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]] or nil
        if q[16] or sn or (slr and smap) then
            f = takeNpc()
            local suffix = ""
            if sn and sn[2] then
                suffix = DG.Hex(C_DIM) .. format(L["（%s 掉落）"], ns.TR(sn[2])) .. "|r"
            end
            f.fs:SetText(DG.Hex(C_GREY) .. L["起始："] .. "|r" .. whereFull .. suffix)
            if not native and FSW(f.fs) > DG.Q_DET_W - 76 then
                f.fs:SetText(DG.Hex(C_GREY) .. L["起始："] .. "|r" .. whereShort .. suffix)
            end
            f.__npc = q[16] or (sn and sn[1]) or (slr and tonumber(slr[1])) or nil
            local floc, ftag
            if smap then
                floc = { smap, sx, sy }
            elseif sn and sn[3] then
                floc = { sn[3], sn[4], sn[5] }
            else
                floc, ftag = DG.NpcLocFallback(f.__npc, d.id)
            end
            if ftag then
                f.fs:SetText(f.fs:GetText() .. DG.Hex(C_DIM) .. " · " .. ftag .. "|r")
            end
            f.__loc = floc
            markLabel(f, floc, sn ~= nil)
        else
            f = takeNpc()
            f.fs:SetText(DG.Hex(C_GREY) .. L["起始："] .. "|r" .. whereFull)
            if not native and FSW(f.fs) > DG.Q_DET_W - 76 then
                f.fs:SetText(DG.Hex(C_GREY) .. L["起始："] .. "|r" .. whereShort)
            end
            f.__npc = nil
            f.__loc = nil
            markLabel(f, nil)
        end
        put(f, 24)
    elseif q[9] == nil and q[14] and d and ns.DungeonLoot then
        local srcs = ns.DungeonLoot[d.id] or {}
        local itemID, bossCN
        for _, iid in ipairs(q[14]) do
            for _, b in ipairs(srcs) do
                for _, it in ipairs(b[5] or {}) do
                    if it[1] == iid then
                        itemID, bossCN = iid, b[2] or b[1]
                        break
                    end
                end
                if bossCN then break end
            end
            if itemID then break end
        end
        if itemID then
            local nm = ns.Dot((DG.ItemInfo(itemID)))
            local nmTxt = (type(nm) == "string" and nm ~= "")
                and (_G.DF_NS.VisualComp.Code("ffd100")) .. nm .. "|r"
                or DG.Hex(C_DIM) .. format("#%d", itemID) .. "|r"
            local f = takeKv()
            f:SetText(DG.Hex(C_GREY) .. L["起始："] .. "|r" .. nmTxt
                .. (bossCN and (DG.Hex(C_DIM) .. format(L["（%s 掉落）"], bossCN) .. "|r") or ""))
            put(f, 24)
        end
    end
    do
        local slr = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]]
        local sp = slr and slr[7]
        if type(sp) == "table" and #sp > 0 then
            local pts = {}
            for i = 1, #sp do
                local pt = sp[i]
                if type(pt) == "table" then
                    local pm, px, py = tonumber(pt[1]), tonumber(pt[2]), tonumber(pt[3])
                    if pm and px and py then pts[#pts + 1] = { pm, px, py } end
                end
            end
            if #pts > 0 then
                local zone = ns.TR(slr[6] or "")
                local hf = takeKv()
                hf:SetText(DG.Hex(C_GREY) .. L["刷新位置"] .. "：" .. zone .. "|r")
                put(hf, 22)
                local npcID = tonumber(slr[1])
                local indent = 16
                local rowY = y
                local curX = indent
                for i = 1, #pts do
                    local pt = pts[i]
                    local f = takeSpawn()
                    f.fs:SetText(format("%.1f, %.1f", pt[2], pt[3]))
                    local w = FSW(f.fs, 40) + 12
                    if curX > indent and curX + w > detW - 8 then
                        rowY = rowY - 22
                        curX = indent
                    end
                    f.__npc = npcID
                    f.__zoneTxt = DG.ZoneLabel(pt[1], zone) or zone
                    f.__loc = { pt[1], pt[2], pt[3], f.__zoneTxt }
                    f:SetSize(w, 22)
                    f:ClearAllPoints()
                    f:SetPoint("TOPLEFT", child, "TOPLEFT", curX, rowY)
                    f:Show()
                    curX = curX + w + 8
                end
                y = rowY - 24
            end
        end
    end
    do
        local en = DG.QuestEndNpc(q[1])
        if DG.Q_END_INSTANCE[q[1]] and en then
            local label = (en[6] and en[6] ~= "") and en[6] or L["副本内"]
            local nm = (en[2] and en[2] ~= "") and en[2] or ""
            local idp = en[1] and format(" #%d", en[1]) or ""
            local f = takeKv()
            f:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. label .. " " .. nm .. idp)
            put(f, 24)
        elseif en then
            local enid, ename, emap, ex, ey, ezone = en[1], en[2], en[3], en[4], en[5], en[6]
            local endObj = (not enid) and DG.Q_END_OBJ[q[1]] == true
            local txt
            if ename and ename ~= "" then
                txt = (endObj and (L["物品触发"] .. " · ") or "") .. (_G.DF_NS.VisualComp.Code("ffd100")) .. ename .. "|r"
                if enid then txt = txt .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), enid) end
            elseif enid then
                txt = format((_G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), enid)
            else
                txt = ""
            end
            local zlFull = endObj and L["副本"] or DG.LocText(emap, ex, ey, ezone)
            local zlShort = endObj and L["副本"] or ((emap and DG.ZoneLabel(emap, ezone)) or nil)
            local txtFull, txtShort = txt, txt
            if zlFull and zlFull ~= "" then txtFull = txt .. " · " .. zlFull end
            if zlShort and zlShort ~= "" then txtShort = txt .. " · " .. zlShort end
            local f
            local eloc, etag
            if emap and ex and ey and MapUsable(emap) then
                eloc = { emap, ex, ey }
            else
                eloc, etag = DG.NpcLocFallback(enid, d.id)
            end
            if eloc then
                local tag = etag and (DG.Hex(C_DIM) .. " · " .. etag .. "|r") or ""
                f = takeNpc()
                f.fs:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtFull .. tag)
                if not native and FSW(f.fs) > DG.Q_DET_W - 76 then
                    f.fs:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtShort .. tag)
                end
                f.__npc = enid
                f.__loc = eloc
                markLabel(f, eloc)
            elseif enid then
                f = takeNpc()
                f.fs:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtFull)
                if not native and FSW(f.fs) > DG.Q_DET_W - 76 then
                    f.fs:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtShort)
                end
                f.__npc = enid
                f.__loc = nil
                markLabel(f, nil)
            else
                f = takeKv()
                f:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtFull)
                if not native and FSW(f) > DG.Q_DET_W - 8 then
                    f:SetText(DG.Hex(C_GREY) .. L["结束："] .. "|r" .. txtShort)
                end
            end
            put(f, 24)
        end
    end
    do
        local f = takeKv()
        local fac, facCol
        if q[2] == "A" then
            fac, facCol = L["联盟专属"], DG.C_FAC_A
        elseif q[2] == "H" then
            fac, facCol = L["部落专属"], DG.C_FAC_H
        else
            fac = L["双阵营共有"]
        end
        f:SetText(DG.Hex(C_GREY) .. L["阵营"] .. "：|r"
            .. (facCol and DG.Hex(facCol) .. fac .. "|r" or fac))
        put(f, 24)
    end
    if q[15] then
        local f = takeKv()
        local lab = format(L["%s专属"], q[15])
        f:SetText(DG.Hex(C_GREY) .. L["职业"] .. "：|r"
            .. DG.Hex(DG.QClassColor(q[15])) .. lab .. "|r")
        put(f, 24)
    end
    y = y - 4

    do
        local chains = DG.QuestPreChains(q[1], 6, 30)
        local nodes = {}
        local total, deep, nc = 0, false, #chains
        local minLen = 99
        for ci = 1, nc do
            total = total + #chains[ci]
            if #chains[ci] > 1 then deep = true end
            if #chains[ci] < minLen then minLen = #chains[ci] end
        end
        local common = 0
        if nc > 1 then
            local go = true
            while go do
                local pick
                for ci = 1, nc do
                    local ch = chains[ci]
                    local idx = #ch - common
                    if idx < 1 then
                        go = false
                        break
                    end
                    local v = ch[idx]
                    if pick == nil then
                        pick = v
                    elseif v ~= pick then
                        go = false
                        break
                    end
                end
                if go then common = common + 1 end
            end
            if common >= minLen then common = minLen - 1 end
            total = total - common * nc
        end
        if nc > 1 and deep and nc <= 4 and total <= 12 then
            local shown = 0
            for ci = 1, nc do
                local ch = chains[ci]
                local bodyLen = #ch - common
                if bodyLen > 0 then
                    shown = shown + 1
                    nodes[#nodes + 1] = { chain = shown }
                    for k = 1, bodyLen do nodes[#nodes + 1] = ch[k] end
                end
            end
            if common > 0 then
                nodes[#nodes + 1] = { tail = true }
                local last = chains[1]
                for k = #last - common + 1, #last do nodes[#nodes + 1] = last[k] end
            end
        else
            local seen = { [q[1]] = true }
            local function collect(row, depth)
                if not row or depth > 30 or #nodes >= 30 then return end
                local pre = DG.PreForSide(row[9], DG.ViewSide())
                if not pre then return end
                for k = 1, #pre do
                    local seg = pre[k]
                    if type(seg) == "number" and not seen[seg] then
                        seen[seg] = true
                        local prow = DG.QuestRowByID(seg) or DG.ExtQuestRow(seg)
                        if not prow and ns.DungeonQuestPreExtra then
                            local ex = ns.DungeonQuestPreExtra[seg]
                            if ex then prow = { [1] = seg, [9] = ex } end
                        end
                        collect(prow, depth + 1)
                        nodes[#nodes + 1] = seg
                    elseif type(seg) == "string" then
                        nodes[#nodes + 1] = seg
                    end
                end
            end
            collect(q, 1)
        end
        local pnote = ns.DungeonQuestPreNote and ns.DungeonQuestPreNote[q[1]]
        local fol = DG.QuestFollowersDeep(q[1])
        if #nodes > 0 or pnote or #fol > 0 then
            local f = takeLab()
            f:SetText(L["任务链"])
            put(f, 20)
            local frontier = true
            for _, seg in ipairs(nodes) do
                if type(seg) == "table" then
                    local lab2 = takeLab()
                    if seg.tail then
                        lab2:SetText(L["汇合"])
                    else
                        lab2:SetText(format(L["前置任务链 %d"], seg.chain))
                    end
                    put(lab2, 18)
                    frontier = true
                else
                local r = takeNode()
                if type(seg) == "number" then
                    local pnm, pok = DG.QuestName(seg)
                    local pst = DG.QuestBadgeState(seg)
                    local pcol = DG.QStateColor(pst)
                    local prow = DG.QuestRowByID(seg) or DG.ExtQuestRow(seg)
                    local plv = prow and prow[3] or nil
                    if not plv and ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[seg] then
                        plv = ns.DungeonQuestPreExtra[seg].lv
                    end
                    local optTag = DG.IsOptPre(q[1], seg) and ((" " .. _G.DF_NS.VisualComp.Code("7fd287") .. "[") .. L["可选前置"] .. "]|r") or ""
                    r.name:SetText(pok and (pnm .. optTag .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), seg)
                        .. (plv and ((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "· ") .. format(L["%d 级可接"], plv) .. "|r") or "")) or (pnm .. optTag))
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(pok and pcol or C_GREY)))
                    local stag = (pok and DG.Q_STATUS_TAG[pst]) or ""
                    local shex = _G.DF_NS.VisualComp.Hex6(pcol[1], pcol[2], pcol[3])
                    if frontier and pok and pst ~= "done" then
                        stag = (_G.DF_NS.VisualComp.Code("ffd100")) .. L["下一步"] .. "|r" .. (stag ~= "" and (" · |cff" .. shex .. stag .. "|r") or "")
                        frontier = false
                    end
                    r.st:SetText(stag)
                    r.st:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(pok and pcol or C_GREY)))
                    r.st:Show()
                    rowMark(r, pok and pst or nil, pcol)
                    local sub = ""
                    if prow then
                        sub = prow[5] or ""
                        local nl = DG.NodeLoc(seg, prow[16], prow[6])
                        if nl and nl ~= "" then sub = (sub ~= "" and (sub .. " · " .. nl) or nl) end
                    elseif ns.DungeonQuestPreExtra and ns.DungeonQuestPreExtra[seg] then
                        local ex = ns.DungeonQuestPreExtra[seg]
                        if ex.src and ex.src ~= "" then
                            sub = ex.src
                        elseif ex.npc and ex.npc ~= "" then
                            sub = ex.npc
                        end
                    end
                    if sub == "" then sub = L["本表未收录起始信息"] end
                    nodeClsChip(r, prow)
                    r.sub:SetText(sub)
                    r.__q = prow
                    r.__preID = seg
                    local nid = prow and prow[16] or nil
                    if not nid and ns.QuestPreNpcID then nid = ns.QuestPreNpcID[seg] end
                    local sn = (not nid) and DG.QuestStartNpc(seg) or nil
                    if sn then nid = sn[1] end
                    local slp = (not nid) and (not sn) and ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[seg] or nil
                    if slp and not nid then nid = tonumber(slp[1]) or nid end
                    r.__npc = nid
                    local sm, sx, sy = DG.StartLoc(seg, nid)
                    r.__loc = (sm and { sm, sx, sy }) or (sn and sn[3] and { sn[3], sn[4], sn[5] }) or nil
                else
                    r.name:SetText(seg)
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
                    r.st:Hide()
                    rowMark(r, nil)
                    nodeClsChip(r, nil)
                    r.sub:SetText(L["前置 ID 未收录，查不了状态"])
                    r.__q = nil
                    r.__preID = nil
                    r.__npc = nil
                    r.__loc = nil
                end
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_CHAIN_INSET, y)
                r:Show()
                y = y - chainHeight(r) - DG.Q_CHAIN_GAP
                end
            end
        end
        if pnote then
            local t = takeTxt()
            t:SetText(pnote)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
            local h = FSH(t)
            put(t, (type(h) == "number" and h or 18) + 2)
        end
        if #nodes > 0 or pnote or #fol > 0 then
            local cur = takeNode()
            local cnm, cok = DG.QuestName(q[1])
            local cst = DG.QuestBadgeState(q[1])
            local ccol = DG.QStateColor(cst)
            cur.name:SetText(cok and (cnm .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), q[1])
                .. (q[3] and ((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "· ") .. format(L["%d 级可接"], q[3]) .. "|r") or "")) or cnm)
            cur.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(cok and ccol or C_GREY)))
            cur.st:SetText(cok and (DG.Q_STATUS_TAG[cst] or "") or "")
            cur.st:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(cok and ccol or C_GREY)))
            cur.st:Show()
            rowMark(cur, cok and cst or nil, ccol)
            local csub = q[5] or ""
            local cnl = DG.NodeLoc(q[1], q[16], q[6])
            if cnl and cnl ~= "" then csub = (csub ~= "" and (csub .. " · " .. cnl) or cnl) end
            if csub == "" then csub = L["本表未收录起始信息"] end
            nodeClsChip(cur, q)
            cur.sub:SetText(csub)
            cur.__q = q
            local csn = (not q[16]) and DG.QuestStartNpc(q[1]) or nil
            local csl = (not q[16]) and (not csn) and ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[q[1]] or nil
            cur.__npc = q[16] or (csn and csn[1]) or (csl and tonumber(csl[1])) or nil
            local cm, cx, cy = DG.StartLoc(q[1], cur.__npc)
            cur.__loc = (cm and { cm, cx, cy }) or (csn and csn[3] and { csn[3], csn[4], csn[5] }) or nil
            if type(cur.curTag) ~= "table" then
                cur.curTag = MakeFS(cur, 14, C_GOLD, "RIGHT")
                cur.curTag:SetWordWrap(false)
                cur.curTag:SetPoint("RIGHT", cur.st, "LEFT", -8, 0)
                cur.curTag:SetText(L["当前任务"])
            end
            cur.curTag:Show()
            nodeGlow(cur, true)
            cur:ClearAllPoints()
            cur:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_CHAIN_INSET, y)
            cur:Show()
            y = y - chainHeight(cur) - DG.Q_CHAIN_GAP
            for _, fq in ipairs(fol) do
                local r = takeNode()
                local fnm, fok = DG.QuestName(fq[1])
                local fst = DG.QuestBadgeState(fq[1])
                local fcol = DG.QStateColor(fst)
                r.name:SetText(fok and (fnm .. format((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "#%d|r"), fq[1])
                    .. (fq[3] and ((" " .. _G.DF_NS.VisualComp.Code("9a9a9a") .. "· ") .. format(L["%d 级可接"], fq[3]) .. "|r") or "")) or fnm)
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(fok and fcol or C_GREY)))
                r.st:SetText(fok and (DG.Q_STATUS_TAG[fst] or "") or "")
                r.st:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(fok and fcol or C_GREY)))
                r.st:Show()
                rowMark(r, fok and fst or nil, fcol)
                local sub = fq[5] or ""
                local nl = DG.NodeLoc(fq[1], fq[16], fq[6])
                if nl and nl ~= "" then sub = (sub ~= "" and (sub .. " · " .. nl) or nl) end
                if sub == "" then sub = L["本表未收录起始信息"] end
                nodeClsChip(r, fq)
                r.sub:SetText(sub)
                r.__q = fq
                local fsn = (not fq[16]) and DG.QuestStartNpc(fq[1]) or nil
                local fsl = (not fq[16]) and (not fsn) and ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[fq[1]] or nil
                r.__npc = fq[16] or (fsn and fsn[1]) or (fsl and tonumber(fsl[1])) or nil
                local fm, fx, fy = DG.StartLoc(fq[1], r.__npc)
                r.__loc = (fm and { fm, fx, fy }) or (fsn and fsn[3] and { fsn[3], fsn[4], fsn[5] }) or nil
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", child, "TOPLEFT", DG.Q_CHAIN_INSET, y)
                r:Show()
                y = y - chainHeight(r) - DG.Q_CHAIN_GAP
            end
        end
        y = y - 4
    end

    do
        local desc = DG.QuestDescription(q[1]) or q[20]
        if desc then
            local f = takeLab()
            f:SetText(L["任务说明"])
            put(f, 20)
            local t = takeTxt()
            t:SetText(desc)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            local h = FSH(t)
            put(t, (type(h) == "number" and h or 18) + 4)
            y = y - 2
        end
    end

    do
        local note = q[12]
        if note then
            local f = takeLab()
            f:SetText(L["任务注释"])
            put(f, 20)
            local t = takeTxt()
            t:SetText(note)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            local h = FSH(t)
            put(t, (type(h) == "number" and h or 18) + 4)
            y = y - 2
        end
        local CQ = ns.ClassQuestUI
        if q[15] and CQ and CQ.QuestChainKey and CQ.FocusByQuest and CQ.QuestChainKey(q[1]) then
            local f = takeJump()
            f.__qid = q[1]
            f.lab:SetText(format(L["查看职业指南 · %s 职业任务"], q[15]))
            f:SetWidth(detW)
            put(f, 30)
            y = y - 2
        end
    end

    local function renderChips(items, ncol, questID)
        local colW = math.floor((detW - 8) / ncol)
        for idx, iid in ipairs(items) do
            local r = takeChip()
            r:SetSize(colW, 44)
            local nw = colW - 46 - 8
            if questID then
                r.__q = questID
            else
                r.__q = nil
            end
            r.name:SetWidth(nw)
            r.sub:SetWidth(nw)
            r.icon:SetTexture(DG.ItemIcon(iid))
            if ns.hui and ns.hui.SetIconRing then
                ns.hui.SetIconRing(r.icon, { ns.hui.QColor(DG.QualOf(iid)) })
            end
            local inm, iok = DG.ItemName(iid)
            r.name:SetText(inm)
            FitName(r.name)
            r.sub:SetText(DG.ItemMeta(iid) or "")
            if iok then
                local qr, qg, qb = DG.QColor(DG.QualOf(iid))
                if qr then
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
                else
                    r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
                end
            else
                r.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
            end
            r.__named = iok
            r.__it = { iid }
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", child, "TOPLEFT",
                (idx - 1) % ncol * (colW + 8), y - math.floor((idx - 1) / ncol) * 52)
            HuiCardState(r, "norm")
            r:Show()
            DG.ApplyChipBadge(r)
        end
        if not layoutOnly then
            for _, iid in ipairs(items) do
                local _, iok = DG.ItemName(iid)
                DG.RequestItem(iid, not iok)
            end
        end
        return math.ceil(#items / ncol)
    end
    do
        local objTxt = DG.NeedObjectivesText(q[1], q[14])
        if not objTxt and not DG.QuestObjectiveList(q[1]) and (DG.GAINS_FALLBACK or not q[11]) then
            objTxt = q[11]
        end
        local hasChips = q[14] and #q[14] > 0
        if hasChips or objTxt then
            local f = takeLab()
            f:SetText(L["任务需求"])
            put(f, 20)
            if hasChips then
                y = y - renderChips(q[14], 2, q[1]) * 52 - 2
            end
            if objTxt then
                local t = takeTxt()
                t:SetText(objTxt)
                t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
                local h = FSH(t)
                put(t, (type(h) == "number" and h or 18) + 4)
                y = y - 2
            end
        end
    end
    local pslug, pteach, pname = DG.QuestProf(q[1])
    if pslug then
        local f = takeLab()
        f:SetText(L["所属专业"])
        put(f, 20)
        local t = takeTxt()
        local txt = DG.ProfLabel(pslug) or pslug
        if type(ns.HasProf) == "function" and not ns.HasProf(pslug) then
            txt = txt .. " · " .. L["当前角色未学这个专业"]
        end
        t:SetText(txt)
        t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
        local h = FSH(t)
        put(t, (type(h) == "number" and h or 18) + 4)
        y = y - 2
    end
    local rew = q[10]
    if rew and #rew > 0 then
        local f = takeLab()
        f:SetText(L["任务奖励"])
        put(f, 20)
        y = y - renderChips(rew, 2) * 52 - 2
    end
    if pteach then
        local tn = DG.SpellLabel(pteach) or (pname and L[pname])
        if tn then
            local t = takeTxt()
            t:SetText(format(L["学会技能：%s"], tn))
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(0.86, 0.80, 0.58))
            local h = FSH(t)
            put(t, (type(h) == "number" and h or 18) + 4)
            y = y - 2
        end
    end
    do
        local seg = DG.GainsSegs(q)
        if seg and #seg > 0 then
            local f = takeLab()
            f:SetText(L["收获"])
            put(f, 20)
            local txt = table.concat(seg, " · ")
            local t = takeTxt()
            t:SetText(txt)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
            local h = FSH(t)
            put(t, (type(h) == "number" and h or 18) + 4)
            y = y - 2
        end
    end

    do
        local t = takeTxt()
        t:SetText(L["状态来自你自己的任务日志，交完任务这里会自动变。"])
        t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DARKGREY)))
        put(t, 22)
    end

    for i = pool.nLab + 1, #pool.lab do pool.lab[i]:Hide() end
    for i = pool.nKv + 1, #pool.kv do pool.kv[i]:Hide() end
    for i = pool.nTxt + 1, #pool.txt do pool.txt[i]:Hide() end
    for i = pool.nNode + 1, #pool.node do pool.node[i]:Hide() end
    for i = pool.nChip + 1, #pool.chip do pool.chip[i]:Hide() end
    for i = pool.nNpc + 1, #pool.npc do pool.npc[i]:Hide() end
    for i = (pool.nSpawn or 0) + 1, #pool.spawn do pool.spawn[i]:Hide() end

    child:SetHeight(math.max(10, -y + 12))
    DG.ClampScroll(U.dungeonQDet, child, keepDet)
    DG.UpdateQDetBar()
end

function DG.GuideBossName(dungeonID, en)
    local loot = (ns.DungeonLoot or {})[dungeonID]
    if loot then
        for i = 1, #loot do
            if loot[i][1] == en then return loot[i][2] or en end
        end
    end
    return en
end

local RG = {}
DG.RG = RG

DG.RG_TABS = { "overview", "role", "skill", "prep", "wipe", "notice" }
DG.RG_TAB_LABEL = {
    overview = ns.TR("概述"), role = ns.TR("职责"), skill = ns.TR("技能"), prep = ns.TR("备战清单"), wipe = ns.TR("灭团原因"), notice = ns.TR("须知"),
}
DG.RG_TAB = "overview"
DG.RG_BOSS = {}
DG.RG_PAGE = 1

local RG_BAR_H = 38
local RG_TAB_W = 86
local RG_TAB_H = 26
local RG_TAB_GAP = 6
local RG_ICON = 36
local RG_SKILL_C1 = 176
local RG_PADX = 26
local RG_MODEL_W = 260
local RG_MODEL_H = DG.HERO_H - 8
local RG_MODEL_TOP = -4

local RG_C_TXT = { 0.84, 0.86, 0.90 }
local RG_C_DIM = { 0.55, 0.58, 0.62 }
local RG_C_BLUE = { 0.55, 0.78, 1.00 }
local RG_C_GREEN = { 0.56, 0.79, 0.60 }
local RG_C_GOLD = { 0.91, 0.75, 0.36 }

function RG.RoleVisual(name)
    local s = tostring(name or "")
    local base, suf = s:match("^(.-)·(.*)$")
    if base then return base, suf end
    return s, ""
end

function RG.BossName(d, b)
    return b.zh or DG.GuideBossName(d.id, b.en)
end

function RG.RoleName(r)
    local b, s = RG.RoleVisual(r[1])
    if s and s ~= "" then return b .. "·" .. s end
    return b
end

function RG.SkillSplit(sk)
    local name = sk[1] or ""
    local eff, ct = sk[2] or "", sk[3] or ""
    if type(sk[3]) ~= "string" then
        local text = sk[2] or ""
        local i = text:find("：", 1, true)
        if i then eff, ct = text:sub(1, i - 1), text:sub(i + 3) else eff, ct = text, "" end
    end
    return name, eff, ct
end

function RG.CurTab()
    local t = DG.RG_TAB
    if type(t) ~= "string" then t = "overview" end
    return t
end

function RG.CurBoss(d, g)
    local n = g and g.bosses and #g.bosses or 0
    if n < 1 then return 0 end
    local idx = DG.RG_BOSS[d.id]
    if type(idx) ~= "number" or idx < 1 or idx > n then idx = 1 end
    DG.RG_BOSS[d.id] = idx
    return idx
end

function RG.TabCount(t, b)
    if t == "skill" then return b.skills and #b.skills or 0 end
    if t == "role" then return b.roles and #b.roles or 0 end
    if t == "prep" then return b.prep and #b.prep or 0 end
    if t == "wipe" then return b.wipe and #b.wipe or 0 end
    return nil
end

function RG.OnTab(t)
    DG.RG_TAB = t
    DG.RG_PAGE = 1
    U:RenderDungeonGuide()
    if ns.PlaySound then ns.PlaySound(1) end
end

function RG.OnBoss(i, max)
    local d = U.dungeonDetailCur
    if not d then return end
    if type(max) ~= "number" or max < 1 then max = 1 end
    i = math.max(1, math.min(max, i))
    DG.RG_BOSS[d.id] = i
    DG.RG_PAGE = 1
    U:RenderDungeonGuide()
    if ns.PlaySound then ns.PlaySound(1) end
end

function RG.OpenBossMenu(owner, d, g)
    local items = {}
    for i, b in ipairs(g.bosses or {}) do
        local idx = i
        items[#items + 1] = {
            text = tostring(i) .. ". " .. RG.BossName(d, b),
            nativeSelected = i == (DG.RG_BOSS[d.id] or 1),
            func = function() RG.OnBoss(idx, #g.bosses) end,
        }
    end
    if ns.hui and ns.hui.ShowMenu then ns.hui.ShowMenu(items, { owner = owner }) end
end

function RG.SkillSpell(did, b, sk)
    local bs = (ns.BossSkills or {})[did]
    local rows = bs and bs[b.en]
    local nm = sk[1]
    if type(rows) == "table" then
        for i = 1, #rows do
            local r = rows[i]
            if type(r) == "table" and r[2] == nm and type(r[3]) == "number" then
                return r[3], (type(r[4]) == "string" and r[4] ~= "") and ("Interface\\Icons\\" .. r[4]) or nil
            end
        end
    end
    local sid = DG.GuideSkillSpellID(did, nm)
    return sid, nil
end

function RG.MakeBar(child)
    if RG.bar then return RG.bar end
    local barf = CreateFrame("Frame", nil, child)
    local bar = barf
    bar:SetSize(DG.GUIDE_GRID_W, RG_BAR_H)
    bar.tabs = {}
    for i, key in ipairs(DG.RG_TABS) do
        local bt = NewButton(bar, DG.RG_TAB_LABEL[key], RG_TAB_W, RG_TAB_H, 14)
        if skin then skin.Register(bt, "tab") end
        bt:SetScript("OnClick", function() RG.OnTab(key) end)
        bt.__key = key
        bar.tabs[i] = bt
    end
    local prev = NewButton(bar, ns.TR("‹"), 26, RG_TAB_H, 14)
    prev:SetScript("OnClick", function()
        local d = U.dungeonDetailCur
        local g = d and ns.DungeonGuide and ns.DungeonGuide[d.id]
        if d and g then RG.OnBoss(RG.CurBoss(d, g) - 1, #g.bosses) end
    end)
    local nextb = NewButton(bar, ns.TR("›"), 26, RG_TAB_H, 14)
    nextb:SetScript("OnClick", function()
        local d = U.dungeonDetailCur
        local g = d and ns.DungeonGuide and ns.DungeonGuide[d.id]
        if d and g then RG.OnBoss(RG.CurBoss(d, g) + 1, #g.bosses) end
    end)
    local pick = NewButton(bar, "", 216, RG_TAB_H, 14)
    do
        local fs = pick:GetFontString()
        if fs then fs:SetPoint("LEFT", pick, "LEFT", 10, 0); fs:SetPoint("TOP", pick, "TOP", 0, 0); fs:SetPoint("BOTTOM", pick, "BOTTOM", 0, 0); fs:SetJustifyH("LEFT") end
    end
    pick:SetScript("OnClick", function()
        local d = U.dungeonDetailCur
        local g = d and ns.DungeonGuide and ns.DungeonGuide[d.id]
        if g then RG.OpenBossMenu(pick, d, g) end
    end)
    bar.prev, bar.next, bar.pick = prev, nextb, pick
    RG.bar = bar
    return bar
end

function RG.PaintPickerLabel(bar)
    if not bar or not bar.pickLabel then return end
    local label = bar.pickLabel
    if skin and skin.IsActive() then label = DG.FitText(label, 14, bar.pick:GetWidth() - 34) end
    bar.pick:SetText(label)
end

function RG.PaintBar(d, g, idx, b)
    local bar = RG.MakeBar(U.dungeonGuideChild)
    local cur = RG.CurTab()
    local curIdx = 1
    for k = 1, #DG.RG_TABS do if DG.RG_TABS[k] == cur then curIdx = k end end
    local x = 0
    for i = 1, #DG.RG_TABS do
        local bt = bar.tabs[i]
        local key = bt.__key
        local cnt = RG.TabCount(key, b)
        local label = DG.RG_TAB_LABEL[key]
        if cnt then label = label .. "  " .. tostring(cnt) end
        bt:SetText(label)
        local w = math.max(RG_TAB_W, FSW(bt:GetFontString(), 0) + 26)
        bt:SetSize(w, RG_TAB_H)
        bt:ClearAllPoints()
        bt:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -3)
        bt:Show()
        x = x + w + RG_TAB_GAP
        ns.hui.SetButtonSelected(bt, i == curIdx)
    end
    local total = #g.bosses
    bar.next:ClearAllPoints()
    bar.next:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -2, -3)
    bar.pick:ClearAllPoints()
    bar.pick:SetPoint("TOPRIGHT", bar.next, "TOPLEFT", -4, 0)
    bar.prev:ClearAllPoints()
    bar.prev:SetPoint("TOPRIGHT", bar.pick, "TOPLEFT", -4, 0)
    bar.pickLabel = tostring(idx) .. " / " .. tostring(total) .. "  " .. RG.BossName(d, b)
    RG.PaintPickerLabel(bar)
    if not bar.pickArr then
        bar.pickArr = bar.pick:CreateTexture(nil, "ARTWORK")
        bar.pickArr:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\arrow.tga")
        bar.pickArr:SetSize(10, 10)
        bar.pickArr:SetPoint("RIGHT", bar.pick, "RIGHT", -8, 0)
        bar.pickArr:SetRotation(math.pi)
    end
    bar.pickArr:Show()
    if skin then skin.Dropdown(bar.pick,bar.pickArr,nil,bar.pick:GetFontString()) end
    bar.prev:SetShown(idx > 1)
    bar.next:SetShown(idx < total)
    bar:Show()
    return bar
end

local function RG_FS(host, pool, n, size, color, justify)
    local list = host[pool]
    if type(list) ~= "table" then list = {} host[pool] = list end
    local fs = list[n]
    if not fs then
        fs = MakeFS(host, size or 14, color or RG_C_TXT, justify or "LEFT")
        fs:SetWordWrap(true)
        list[n] = fs
    end
    fs:SetFont(Fnt(size or 14))
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color and color[1] or 0.84, color and color[2] or 0.86, color and color[3] or 0.90))
    fs:SetJustifyH(justify or "LEFT")
    fs:Show()
    return fs
end

local function RG_HideFrom(host, pool, fromN)
    local list = host[pool]
    if type(list) ~= "table" then return end
    for i, fs in pairs(list) do
        if type(i) == "number" and i > fromN and fs and fs.Hide then fs:Hide() end
    end
end

function RG.ResetBody(body)
    body.__rgN = 0
    body.__rgSkillN = 0
    body.__rgRoleN = 0
    RG_HideFrom(body, "rgT", 0)
    if type(body.rgIcons) == "table" then
        for _, ic in ipairs(body.rgIcons) do ic:Hide() end
    end
    if type(body.rgHits) == "table" then
        for _, h in ipairs(body.rgHits) do h:Hide() end
    end
end

function RG.Line(body, text, color, size, x, w, gap)
    body.__rgN = (body.__rgN or 0) + 1
    local n = body.__rgN
    local fs = RG_FS(body, "rgT", n, size or 14, color or RG_C_TXT, "LEFT")
    fs:ClearAllPoints()
    fs:SetWidth(w or (DG.GUIDE_GRID_W - RG_PADX * 2))
    fs:SetText(text or "")
    fs:SetPoint("TOPLEFT", body, "TOPLEFT", x or RG_PADX, -(body.__rgY or 0))
    local h = FSH(fs, 18)
    body.__rgY = (body.__rgY or 0) + h + (gap or 6)
    return fs, h
end

function RG.Section(body, title, small)
    body.__rgY = (body.__rgY or 0) + 8
    local fs = RG_FS(body, "rgT", (body.__rgN or 0) + 1, 15, RG_C_GOLD, "LEFT")
    body.__rgN = (body.__rgN or 0) + 1
    fs:SetWidth(400)
    fs:SetText("◆  " .. title)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", body, "TOPLEFT", RG_PADX - 12, -(body.__rgY or 0))
    body.__rgY = (body.__rgY or 0) + 28
    if small then
        local s = RG_FS(body, "rgT", (body.__rgN or 0) + 1, 12, RG_C_DIM, "RIGHT")
        body.__rgN = (body.__rgN or 0) + 1
        s:SetWidth(300)
        s:SetText(small)
        s:ClearAllPoints()
        s:SetPoint("TOPRIGHT", body, "TOPLEFT", DG.GUIDE_GRID_W - RG_PADX, -(body.__rgY or 0) + 22)
        s:SetPoint("TOPLEFT", body, "TOPLEFT", 200, -(body.__rgY or 0) + 22)
    end
end

function RG.Para(body, text, gap)
    return RG.Line(body, text, RG_C_TXT, 14, RG_PADX, DG.GUIDE_GRID_W - RG_PADX * 2, gap or 12)
end

function RG.Rule(tex)
    if skin and skin.IsActive() then
        tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.40, 0.31, 0.17, 0.75))
    else
        tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.12, 0.14, 0.18, 1))
    end
end

function RG.SkillRow(body, d, b, sk, y, x, w)
    local name, eff, ct = RG.SkillSplit(sk)
    local sid, icon = RG.SkillSpell(d.id, b, sk)
    local tex = icon or (sid and DG.GuideSpellTex(sid)) or "Interface\\Icons\\INV_Misc_QuestionMark"
    body.__rgSkillN = (body.__rgSkillN or 0) + 1
    local n = body.__rgSkillN
    if type(body.rgIcons) ~= "table" then body.rgIcons = {} body.rgHits = {} body.rgNm = {} body.rgEff = {} body.rgCt = {} end
    local ic = body.rgIcons[n]
    if not ic then
        ic = body:CreateTexture(nil, "ARTWORK")
        ic:SetSize(RG_ICON, RG_ICON)
        ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        body.rgIcons[n] = ic
    end
    local nm = body.rgNm[n]
    if not nm then nm = RG_FS(body, "rgNm", n, 14, RG_C_GOLD, "LEFT") end
    if skin and skin.IsActive() then
        nm:SetWidth(RG_SKILL_C1 - RG_ICON - 18)
        nm:SetWordWrap(true)
    else
        if skin then nm:SetWidth(0) end
        nm:SetWordWrap(false)
    end
    nm:SetText(name)
    local colW = math.floor((w - RG_SKILL_C1 - 30) / 2)
    local c2x = x + RG_SKILL_C1
    local c3x = c2x + colW + 30
    local ef = body.rgEff[n]
    if not ef then ef = RG_FS(body, "rgEff", n, 13, RG_C_TXT, "LEFT") end
    ef:SetWidth(colW)
    ef:SetText(eff)
    local cc = body.rgCt[n]
    if not cc then cc = RG_FS(body, "rgCt", n, 13, RG_C_GREEN, "LEFT") end
    cc:SetWidth(colW)
    cc:SetText(ct)
    local contentH = math.max(FSH(ef, 18), FSH(cc, 18), FSH(nm, 18), RG_ICON)
    local slotH = math.max(contentH + 14, 54)
    local off = math.floor((slotH - contentH) / 2)
    ic:SetTexture(tex)
    ic:ClearAllPoints()
    ic:SetPoint("TOPLEFT", body, "TOPLEFT", x, -(y + off))
    ic:Show()
    nm:ClearAllPoints()
    nm:SetPoint("TOPLEFT", body, "TOPLEFT", x + RG_ICON + 9, -(y + off + math.floor((contentH - FSH(nm, 18)) / 2)))
    nm:Show()
    ef:ClearAllPoints()
    ef:SetPoint("TOPLEFT", body, "TOPLEFT", c2x, -(y + off))
    ef:Show()
    cc:ClearAllPoints()
    cc:SetPoint("TOPLEFT", body, "TOPLEFT", c3x, -(y + off))
    cc:Show()
    local sep = body.rgSep and body.rgSep[n]
    if not sep then
        sep = body:CreateTexture(nil, "ARTWORK")
        if type(body.rgSep) ~= "table" then body.rgSep = {} end
        body.rgSep[n] = sep
    end
    RG.Rule(sep)
    sep:ClearAllPoints()
    sep:SetSize(w, 1)
    sep:SetPoint("TOPLEFT", body, "TOPLEFT", x, -(y + slotH))
    sep:Show()
    local hit = body.rgHits[n]
    if not hit then
        hit = CreateFrame("Frame", nil, body)
        hit:SetScript("OnEnter", function(self) DG.GuideSpellTip(self) end)
        hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        body.rgHits[n] = hit
    end
    hit.__sid = sid
    hit:SetFrameLevel((body:GetFrameLevel() or 0) + 5)
    hit:SetSize(w, slotH)
    hit:ClearAllPoints()
    hit:SetPoint("TOPLEFT", body, "TOPLEFT", x, -y)
    hit:EnableMouse(true)
    hit:Show()
    return slotH, sid
end

local function RG_Text(body, text, color, size, x, w)
    return RG.Line(body, text, color, size or 14, x or RG_PADX, w or (DG.GUIDE_GRID_W - RG_PADX * 2), 8)
end

function RG.PaintOverview(body, d, b)
    RG.Section(body, ns.TR("打法"))
    RG.Para(body, b.overview or "", 12)
    RG.Section(body, ns.TR("按职责"), ns.TR("见「职责」页签"))
    local roles = b.roles or {}
    local n = #roles
    if n > 0 then
        local gap = 8
        local w = math.floor((DG.GUIDE_GRID_W - RG_PADX * 2 - gap * (n - 1)) / n)
        local x0 = RG_PADX
        local topY = body.__rgY or 0
        local maxh = 0
        for i = 1, n do
            local r = roles[i]
            local vx = x0 + (i - 1) * (w + gap)
            local y = topY
            local hd = RG_FS(body, "rgRoleHd", i, 13, RG_C_BLUE, "LEFT")
            hd:SetWidth(w - 16)
            hd:SetText(RG.RoleName(r))
            hd:ClearAllPoints()
            hd:SetPoint("TOPLEFT", body, "TOPLEFT", vx + 8, -y)
            hd:Show()
            y = y + FSH(hd, 18) + 4
            for j, it in ipairs(r[2] or {}) do
                local body2 = RG_FS(body, "rgRoleT", (i - 1) * 10 + j, 12, RG_C_TXT, "LEFT")
                body2:SetWidth(w - 16)
                body2:SetText((_G.DF_NS.VisualComp.Code("d9c060")) .. tostring(it[1] or "") .. "|r " .. tostring(it[2] or ""))
                body2:ClearAllPoints()
                body2:SetPoint("TOPLEFT", body, "TOPLEFT", vx + 8, -y)
                body2:Show()
                y = y + FSH(body2, 18) + 3
            end
            if y - topY > maxh then maxh = y - topY end
        end
        body.__rgY = topY + maxh + 8
    end
end

function RG.PaintRole(body, d, b)
    RG.Section(body, ns.TR("按职责"))
    local roles = b.roles or {}
    local n = #roles
    if n == 0 then RG.Line(body, ns.TR("暂无职责说明。"), RG_C_DIM, 14); return end
    local gap = 8
    local w = math.floor((DG.GUIDE_GRID_W - RG_PADX * 2 - gap * (n - 1)) / n)
    local topY = body.__rgY or 0
    local maxh = 0
    for i = 1, n do
        local r = roles[i]
        local vx = RG_PADX + (i - 1) * (w + gap)
        local y = topY + 8
        local hd = RG_FS(body, "rgRoleHd", i, 13, RG_C_BLUE, "LEFT")
        hd:SetWidth(w - 16)
        hd:SetText((_G.DF_NS.VisualComp.Code("8dc2ff")) .. RG.RoleName(r))
        hd:ClearAllPoints()
        hd:SetPoint("TOPLEFT", body, "TOPLEFT", vx + 8, -y)
        hd:Show()
        y = y + FSH(hd, 18) + 4
        for j, it in ipairs(r[2] or {}) do
            local kv = RG_FS(body, "rgRoleT", (i - 1) * 10 + j, 13, RG_C_TXT, "LEFT")
            kv:SetWidth(w - 16)
            kv:SetText((_G.DF_NS.VisualComp.Code("e8c05c")) .. tostring(it[1] or "") .. "|r " .. tostring(it[2] or ""))
            kv:ClearAllPoints()
            kv:SetPoint("TOPLEFT", body, "TOPLEFT", vx + 8, -y)
            kv:Show()
            y = y + FSH(kv, 18) + 3
        end
        if y - topY > maxh then maxh = y - topY end
    end
    body.__rgY = topY + maxh + 8
end

function RG.PaintPager(body, viewH)
    local pg = RG.page or 1
    local total = RG.pageCount or 1
    local btn = RG.pagerBtn
    if not btn then
        btn = NewButton(body, "", 150, 24, 13)
        btn:SetScript("OnClick", function()
            DG.RG_PAGE = math.max(1, (DG.RG_PAGE or 1) - 1)
            U:RenderDungeonGuide()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        RG.pagerBtn = btn
        local nx = NewButton(body, "", 150, 24, 13)
        nx:SetScript("OnClick", function()
            DG.RG_PAGE = (DG.RG_PAGE or 1) + 1
            U:RenderDungeonGuide()
            if ns.PlaySound then ns.PlaySound(1) end
        end)
        RG.nextBtn = nx
    end
    local nx = RG.nextBtn
    if total <= 1 then
        btn:Hide()
        nx:Hide()
        return
    end
    local py = -(body.__rgY or 0) - 6
    if pg > 1 then
        btn:SetText(ns.TR("‹ 上一页"))
        btn:ClearAllPoints()
        btn:SetPoint("TOPRIGHT", body, "TOPRIGHT", -RG_PADX, py)
        btn:Show()
    else
        btn:Hide()
    end
    if pg < total then
        nx:SetText(ns.TR("下一页 ›"))
        nx:ClearAllPoints()
        if pg > 1 then
            nx:SetPoint("TOPRIGHT", btn, "TOPLEFT", -6, 0)
        else
            nx:SetPoint("TOPRIGHT", body, "TOPRIGHT", -RG_PADX, py)
        end
        nx:Show()
    else
        nx:Hide()
    end
    body.__rgY = (body.__rgY or 0) + 34
end

function RG.PaintSkill(body, d, b)
    local skills = b.skills or {}
    local x = RG_PADX
    local w = DG.GUIDE_GRID_W - RG_PADX * 2
    local y = 2
    local c1x = x + RG_SKILL_C1
    local colW = math.floor((w - RG_SKILL_C1 - 30) / 2)
    local hd1 = RG_FS(body, "rgSkHd", 1, 14, RG_C_GREY, "LEFT")
    hd1:SetText(ns.TR("技能")); hd1:SetWordWrap(false)
    hd1:ClearAllPoints(); hd1:SetPoint("TOPLEFT", body, "TOPLEFT", x + 2, -y); hd1:Show()
    local hd2 = RG_FS(body, "rgSkHd", 2, 14, RG_C_GREY, "LEFT")
    hd2:SetText(ns.TR("效果")); hd2:ClearAllPoints(); hd2:SetPoint("TOPLEFT", body, "TOPLEFT", c1x, -y); hd2:Show()
    local hd3 = RG_FS(body, "rgSkHd", 3, 14, RG_C_GREY, "LEFT")
    hd3:SetText(ns.TR("应对")); hd3:ClearAllPoints(); hd3:SetPoint("TOPLEFT", body, "TOPLEFT", c1x + colW + 30, -y); hd3:Show()
    local hdH = math.max(FSH(hd1, 18), FSH(hd2, 18), FSH(hd3, 18))
    y = y + hdH + 2
    local hdSep = body.rgSkSep
    if not hdSep then
        hdSep = body:CreateTexture(nil, "ARTWORK")
        body.rgSkSep = hdSep
    end
    RG.Rule(hdSep)
    hdSep:ClearAllPoints()
    hdSep:SetSize(w, 1)
    hdSep:SetPoint("TOPLEFT", body, "TOPLEFT", x, -y)
    hdSep:Show()
    y = y + 6
    local avail = RG.avail or 400
    local page = RG.page or 1

    local probe = RG_FS(body, "rgProbe", 1, 13, RG_C_TXT, "LEFT")
    probe:SetWidth(colW)
    local nameProbe
    if skin and skin.IsActive() then
        nameProbe = RG_FS(body, "rgProbe", 2, 14, RG_C_GOLD, "LEFT")
        nameProbe:SetWidth(RG_SKILL_C1 - RG_ICON - 18)
    end
    local heights = {}
    for i, sk in ipairs(skills) do
        local nm, eff, ct = RG.SkillSplit(sk)
        probe:SetText(eff ~= "" and eff or (ct ~= "" and ct or " "))
        local he = FSH(probe, 18)
        probe:SetText(ct ~= "" and ct or (eff ~= "" and eff or " "))
        local hc = FSH(probe, 18)
        if nameProbe then
            nameProbe:SetText(nm)
            he = math.max(he, FSH(nameProbe, 18))
        end
        heights[i] = math.max(math.max(he, hc, RG_ICON) + 14, 54)
    end
    if nameProbe then nameProbe:Hide() end
    probe:Hide()

    local pages = { {} }
    local cy = y
    for i = 1, #skills do
        local hh = heights[i]
        if #pages[#pages] > 0 and cy + hh > avail then
            pages[#pages + 1] = {}
            cy = y
        end
        pages[#pages][#pages[#pages] + 1] = i
        cy = cy + hh
    end
    if #pages > 1 then
        local limit = avail - 34
        pages = { {} }
        cy = y
        for i = 1, #skills do
            local hh = heights[i]
            if #pages[#pages] > 0 and cy + hh > limit then
                pages[#pages + 1] = {}
                cy = y
            end
            pages[#pages][#pages[#pages] + 1] = i
            cy = cy + hh
        end
    end
    if page < 1 then page = 1 end
    if page > #pages then page = #pages end
    RG.pageCount = #pages
    if skin and skin.IsActive() then RG.page, DG.RG_PAGE = page, page end
    if page < #pages then RG.more = true end

    local rowY = y
    for _, i in ipairs(pages[page] or {}) do
        local h = RG.SkillRow(body, d, b, skills[i], rowY, x, w)
        rowY = rowY + h
    end
    body.__rgY = rowY + 4
end

function RG.PaintPrep(body, d, b)
    RG.Section(body, ns.TR("备战清单"))
    if not b.prep or #b.prep == 0 then
        RG.Line(body, ns.TR("暂无这位首领的备战清单。"), RG_C_DIM, 14)
        return
    end
    for i = 1, #b.prep do
        RG.Line(body, b.prep[i], RG_C_TXT, 14, RG_PADX + 4, DG.GUIDE_GRID_W - RG_PADX * 2 - 4, 6)
    end
end

function RG.PaintWipe(body, d, b)
    RG.Section(body, ns.TR("灭团原因"))
    if not b.wipe or #b.wipe == 0 then
        RG.Line(body, ns.TR("暂无这位首领的灭团统计。"), RG_C_DIM, 14)
        return
    end
    for i = 1, #b.wipe do
        RG.Line(body, b.wipe[i], RG_C_TXT, 14, RG_PADX, DG.GUIDE_GRID_W - RG_PADX * 2, 10)
    end
end

function RG.PaintNotice(body, d, g)
    RG.Section(body, ns.TR("这个本是什么"))
    RG.Para(body, g.tagline or "", 10)
    RG.Section(body, ns.TR("开荒前先知道"), string.format(ns.TR("%d 条"), #(g.tips or {})))
    local tips = g.tips or {}
    local avail = RG.avail or 400
    local page = RG.page or 1
    local gap = 6
    local bottomLimit = avail
    local y = body.__rgY or 0
    local probe = RG_FS(body, "rgProbe", 1, 14, RG_C_TXT, "LEFT")
    probe:SetWidth(DG.GUIDE_GRID_W - RG_PADX * 2 - 4)
    local heights = {}
    for i, t in ipairs(tips) do
        probe:SetText(t)
        heights[i] = FSH(probe, 18) + 2
    end
    probe:Hide()
    local pages = { {} }
    local cy = y
    for i = 1, #tips do
        local hh = heights[i]
        if #pages[#pages] > 0 and cy + hh > bottomLimit then
            pages[#pages + 1] = {}
            cy = y
        end
        pages[#pages][#pages[#pages] + 1] = i
        cy = cy + hh + gap
    end
    if #pages > 1 then
        bottomLimit = avail - 36
        pages = { {} }
        cy = y
        for i = 1, #tips do
            local hh = heights[i]
            if #pages[#pages] > 0 and cy + hh > bottomLimit then
                pages[#pages + 1] = {}
                cy = y
            end
            pages[#pages][#pages[#pages] + 1] = i
            cy = cy + hh + gap
        end
    end
    if page < 1 then page = 1 end
    if page > #pages then page = #pages end
    RG.pageCount = #pages
    if skin and skin.IsActive() then RG.page, DG.RG_PAGE = page, page end
    if page < #pages then RG.more = true end
    for _, i in ipairs(pages[page] or {}) do
        RG.Line(body, tips[i], RG_C_TXT, 14, RG_PADX + 4, DG.GUIDE_GRID_W - RG_PADX * 2 - 4, gap)
    end
end

function RG.Hide()
    if RG.bar then RG.bar:Hide() end
    if RG.body then RG.body:Hide() end
    if RG.pagerBtn then RG.pagerBtn:Hide() end
    if RG.nextBtn then RG.nextBtn:Hide() end
    RG.HideModel()
end

function RG.EnsureModel()
    if RG.model then return RG.model end
    local detail, hero = U.dungeonDetail, U.dungeonDetailHero
    if not (detail and hero) then return nil end
    local m = CreateFrame("PlayerModel", nil, hero)
    m:SetSize(RG_MODEL_W, RG_MODEL_H)
    m:SetPoint("TOP", hero, "TOP", 0, RG_MODEL_TOP)
    m:EnableMouse(false)
    m:EnableMouseWheel(false)
    if m.SetKeepModelOnHide then m:SetKeepModelOnHide(true) end
    m:Hide()
    RG.model = m
    return m
end

local function RG_ApplyModel(m, npc, disp)
    if disp and type(m.SetDisplayInfo) == "function" then
        pcall(m.SetDisplayInfo, m, disp)
    elseif npc then
        if m.ClearModel then pcall(m.ClearModel, m) end
        m:SetCreature(npc)
    end
end

function RG.SyncModel(en)
    if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
    local d = U.dungeonDetailCur
    if not (d and en) then RG.HideModel() return end
    local npc, disp
    local bosses = ns.MapModule and ns.MapModule.BossesFor and ns.MapModule.BossesFor(d.id)
    for i = 1, #(bosses or {}) do
        if bosses[i].en == en then
            npc = tonumber(bosses[i].npc)
            break
        end
    end
    local row = ns.BossModelDisplay and ns.BossModelDisplay[d.id]
    disp = row and row[en] or nil
    local m = RG.model
    if not m then
        if not npc and not disp then return end
        m = RG.EnsureModel()
        if not m then return end
    end
    if not npc and not disp then RG.HideModel() return end
    m:Show()
    m:SetSize(RG_MODEL_W, RG_MODEL_H)
    m:ClearAllPoints()
    m:SetPoint("TOP", U.dungeonDetailHero, "TOP", 0, RG_MODEL_TOP)
    m:SetRotation(math.rad(-15))
    if m.SetPortraitZoom then pcall(m.SetPortraitZoom, m, 0.52) end
    if m.SetFacing then pcall(m.SetFacing, m, 0) end
    if m.Type ~= en or m.__npc ~= npc or m.__disp ~= disp then
        m.Type, m.__npc, m.__disp = en, npc, disp
        RG_ApplyModel(m, npc, disp)
    end
end

function RG.HideModel()
    local m = RG.model
    if m and m:IsShown() then m:Hide() end
end

function RG.Render()
    local d = U.dungeonDetailCur
    local child = U.dungeonGuideChild
    if not (d and child) then return end
    local pool = U.dungeonGuidePool
    if pool and type(pool.card) == "table" then
        for i = 1, #pool.card do
            if pool.card[i] then pool.card[i]:Hide() end
        end
    end
    local g = (ns.DungeonGuide or {})[d.id]
    if not g then return end
    local idx = RG.CurBoss(d, g)
    local b = g.bosses and g.bosses[idx]
    if not b then return end
    RG.SyncModel(b.en)

    if skin and skin.IsActive() and pool and pool.note then pool.note:Hide() end
    child:SetHeight(10)
    local bar = RG.PaintBar(d, g, idx, b)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -10)
    bar:SetPoint("TOPRIGHT", child, "TOPRIGHT", 0, -10)

    local body = RG.body
    if not body then
        body = CreateFrame("Frame", nil, child)
        body:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -(RG_BAR_H + 14))
        body:SetSize(DG.GUIDE_GRID_W, 10)
        RG.body = body
    end
    body:Show()
    body.__rgY = 0
    body.__rgN = 0
    body.__rgRoleN = 0
    body.__rgSkillN = 0
    RG_HideFrom(body, "rgT", 0)
    RG_HideFrom(body, "rgRoleHd", 0)
    RG_HideFrom(body, "rgRoleT", 0)
    RG_HideFrom(body, "rgSkHd", 0)
    if body.rgSkSep then body.rgSkSep:Hide() end
    if type(body.rgIcons) == "table" then for _, ic in ipairs(body.rgIcons) do ic:Hide() end end
    if type(body.rgHits) == "table" then for _, h in ipairs(body.rgHits) do h:Hide() end end
    if type(body.rgNm) == "table" then for _, f in ipairs(body.rgNm) do f:Hide() end end
    if type(body.rgEff) == "table" then for _, f in ipairs(body.rgEff) do f:Hide() end end
    if type(body.rgCt) == "table" then for _, f in ipairs(body.rgCt) do f:Hide() end end
    if type(body.rgSep) == "table" then for _, f in pairs(body.rgSep) do f:Hide() end end

    local tab = RG.CurTab()
    local sc = child:GetParent()
    local viewH = 476
    if sc and sc.GetHeight then
        local h = sc:GetHeight()
        if type(h) == "number" and h > 80 then viewH = h end
    end
    RG.avail = viewH - (RG_BAR_H + 14) - 2
    RG.pageCount = 1
    RG.page = (type(DG.RG_PAGE) == "number") and DG.RG_PAGE or 1
    RG.more = false
    if tab == "overview" then RG.PaintOverview(body, d, b)
    elseif tab == "role" then RG.PaintRole(body, d, b)
    elseif tab == "skill" then RG.PaintSkill(body, d, b)
    elseif tab == "prep" then RG.PaintPrep(body, d, b)
    elseif tab == "wipe" then RG.PaintWipe(body, d, b)
    else RG.PaintNotice(body, d, g) end
    RG.PaintPager(body, viewH)

    local totalH = (body.__rgY or 0) + 8
    local fullH = RG_BAR_H + 14 + totalH
    if skin and skin.IsActive() then
        if sc and sc.GetVerticalScroll and sc:GetVerticalScroll() > 0 then sc:SetVerticalScroll(0) end
    elseif (RG.pageCount or 1) <= 1 and fullH > viewH then fullH = viewH end
    if fullH < viewH then fullH = viewH end
    body:SetHeight(math.max(totalH, viewH - (RG_BAR_H + 14)))
    child:SetHeight(fullH)
end

function U:RenderDungeonGuide()
    local d = U.dungeonDetailCur
    local child, pool = U.dungeonGuideChild, U.dungeonGuidePool
    if not (d and child and pool) then return end
    local g = (ns.DungeonGuide or {})[d.id]
    if g and g.bosses then
        local isRaid = false
        for _i = 1, #g.bosses do
            if g.bosses[_i] and g.bosses[_i].skills then isRaid = true break end
        end
        if isRaid then
            if DG.RG and DG.RG.Render then DG.RG.Render() end
            return
        end
    end
    if DG.RG and DG.RG.Hide then DG.RG.Hide() end
    local cards = pool.card
    local nC = 0
    DG.__vgen = (DG.__vgen or 0) + 1

    local function takeCard(fullW)
        nC = nC + 1
        local c = cards[nC]
        if not c then
            c = CreateFrame("Frame", nil, child, "BackdropTemplate")
            c:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = 1,
            })
            if not HuiCardFX(c) then
                c:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
                c:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
            end
            if skin and skin.WardrobeCard then skin.WardrobeCard(c) end
            if fullW then
                local inner = CreateFrame("ScrollFrame", nil, c)
                inner:SetPoint("TOPLEFT", c, "TOPLEFT", 0, 0)
                inner:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", 0, 0)
                inner:EnableMouseWheel(true)
                inner:SetScript("OnMouseWheel", function(self, delta)
                    DG.WheelScroll(self, c.body, delta)
                    DG.guideBarSync()
                end)
                inner:SetScript("OnVerticalScroll", function() DG.guideBarSync() end)
                local body = CreateFrame("Frame", nil, inner)
                body:SetSize(DG.GUIDE_GRID_W, 10)
                inner:SetScrollChild(body)
                c.inner, c.body = inner, body
            end
            c.host = c.body or c
            c.title = MakeFS(c.host, 16, C_GOLD, "LEFT")
            c.title:SetPoint("TOPLEFT", c.host, "TOPLEFT", DG.GUIDE_PAD, -DG.GUIDE_PAD)
            c.__titleX = DG.GUIDE_PAD
            c.rows = {}
            cards[nC] = c
        end
        c.__fullW = fullW and true or nil
        c:Show()
        return c
    end

    local function takeT(c, w)
        local n = (c.n or 0) + 1
        c.n = n
        local f = c.rows[n]
        if not f then
            f = MakeFS(c, 14, C_TEXT, "LEFT")
            f:SetWordWrap(true)
            c.rows[n] = f
        end
        f:SetWidth(w)
        f:Show()
        return f
    end

    local function fillCard(c, def, y0, bias)
        c.n = 0
        c.sn = 0
        c.title:SetText(def.label)
        local cy = y0
        if type(cy) ~= "number" then cy = -(DG.GUIDE_PAD + DG.GUIDE_HDR_H) end
        local rows, last = def.rows, #def.rows
        local host = c.host or c
        for pass = 1, 2 do
            cy = (y0 ~= nil and type(y0) == "number") and y0 or -(DG.GUIDE_PAD + DG.GUIDE_HDR_H)
            c.n = 0
            c.sn = 0
            for i = 1, last do
                local r = rows[i]
                local padL = tonumber(c.__padL) or DG.GUIDE_PAD
                local cw = tonumber(c.__cardW) or (c.__fullW and DG.GUIDE_GRID_W or DG.GUIDE_CARD_W)
                local w = cw - padL - DG.GUIDE_PAD - (r.x or 0)
                if c.__fullW then w = w - 10 end
                local extra = (i == last) and 0 or (r.gap or 4)
                if r.spell then
                    local h = DG.GuideSpellRow(c, w, padL + (r.x or 0), cy, r.spell, r.t, r.nm)
                    if type(h) ~= "number" then h = 20 end
                    cy = cy - h - extra
                else
                    local f = takeT(c, w)
                    f:SetWidth(w)
                    f:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(r.c or C_TEXT)))
                    f:SetText(r.t)
                    f:ClearAllPoints()
                    local sh = FSH(f)
                    if type(sh) ~= "number" then sh = 18 end
                    f:SetPoint("TOPLEFT", host, "TOPLEFT", padL + (r.x or 0), cy)
                    cy = cy - sh - extra
                end
            end
        end
        for i = c.n + 1, #c.rows do c.rows[i]:Hide() end
        if type(c.spans) == "table" then
            for i = (c.sn or 0) + 1, #c.spans do
                c.spans[i]:Hide()
                if type(c.spIcons) == "table" and c.spIcons[i] then c.spIcons[i]:Hide() end
                if type(c.spHits) == "table" and c.spHits[i] then c.spHits[i]:Hide() end
                if type(c.spNames) == "table" and c.spNames[i] then c.spNames[i]:Hide() end
            end
        end
        return -cy + DG.GUIDE_PAD
    end

    local defs = {}
    if g then
        if g.tagline or (g.tips and #g.tips > 0) then
            local rows = {}
            if g.tagline then
                rows[#rows + 1] = { t = "· " .. g.tagline, c = C_TEXT, x = 0, gap = 5 }
            end
            if g.tips then
                for i = 1, #g.tips do
                    rows[#rows + 1] = { t = "· " .. g.tips[i], c = C_TEXT, x = 0, gap = 5 }
                end
            end
            defs[#defs + 1] = { label = L["副本须知"], accent = DG.GUIDE_ACCENT[1], rows = rows }
        end
        if g.entrance and (g.entrance.H or (g.entrance.A and #g.entrance.A > 0)) then
            local rows = {}
            if g.entrance.H then
                rows[#rows + 1] = { t = L["部落："] .. g.entrance.H, c = C_TEXT, x = 0, gap = 6 }
            end
            if g.entrance.A and #g.entrance.A > 0 then
                rows[#rows + 1] = { t = L["联盟："], c = C_TEXT, x = 0, gap = 2 }
                for i = 1, #g.entrance.A do
                    rows[#rows + 1] = { t = i .. ". " .. g.entrance.A[i], c = C_TEXT, x = 12, gap = 4 }
                end
            end
            defs[#defs + 1] = { label = L["怎么进本"], accent = DG.GUIDE_ACCENT[2], rows = rows }
        end
        if g.bosses and #g.bosses > 0 then
            local isRaid = false
            for i = 1, #g.bosses do
                if g.bosses[i] and g.bosses[i].skills then isRaid = true break end
            end
            if isRaid then
            DG.__browsed = true
            if not DG.__bossPick then DG.__bossPick = {} end
            local idx = DG.__bossPick[d.id] or 0
            if idx < 0 or idx > #g.bosses then idx = 0 end
            DG.__bossPick[d.id] = idx
            if idx > 0 then
                local b = g.bosses[idx]
                local bcn = b.zh or DG.GuideBossName(d.id, b.en)
                local rows = {}
                if b.phases then
                    for pi = 1, #b.phases do
                        local ph = b.phases[pi]
                        rows[#rows + 1] = { t = tostring(ph[1] or "") .. "　" .. tostring(ph[2] or ""),
                                            c = C_GOLD, x = 0, gap = 3 }
                        if ph[3] then rows[#rows + 1] = { t = ph[3], c = C_TEXT, x = 0, gap = 8 } end
                    end
                end
                if b.text then rows[#rows + 1] = { t = b.text, c = C_TEXT, x = 0, gap = 6 } end
                if b.overview then rows[#rows + 1] = { t = b.overview, c = C_TEXT, x = 0, gap = 6 } end
                if b.roles then
                    for ri = 1, #b.roles do
                        local rl = b.roles[ri]
                        rows[#rows + 1] = { t = "— " .. tostring(rl[1] or "") .. " —",
                                            c = { 0.55, 0.78, 1 }, x = 0, gap = 4 }
                        local items = rl[2]
                        for ii = 1, #(items or {}) do
                            local it = items[ii]
                            rows[#rows + 1] = { t = tostring(it[1] or "") .. "：" .. tostring(it[2] or ""),
                                                c = C_TEXT, x = 0, gap = 4 }
                        end
                    end
                    rows[#rows + 1] = { t = "", c = C_TEXT, x = 0, gap = 4 }
                end
                if b.skills then
                    local bs = (ns.BossSkills or {})[d.id]
                    local srow = bs and bs[b.en]
                    for si = 1, #b.skills do
                        local sid
                        if srow and srow[si] and type(srow[si][3]) == "number" then sid = srow[si][3] end
                        if not sid then sid = DG.GuideSkillSpellID(d.id, b.skills[si][1]) end
                        rows[#rows + 1] = { t = b.skills[si][2], c = C_TEXT, x = 0, gap = 6,
                                            spell = sid, nm = b.skills[si][1] }
                    end
                end
                defs[#defs + 1] = { label = L["BOSS 打法"], accent = DG.GUIDE_ACCENT[3], rows = rows,
                                    name = (bcn ~= b.en) and (bcn .. "（" .. b.en .. "）") or b.en,
                                    idx = idx, total = #g.bosses, boss = true }
            else
                defs[#defs + 1] = { label = L["BOSS 打法"], accent = DG.GUIDE_ACCENT[3], rows = {},
                                    idx = 0, total = #g.bosses, boss = true }
            end
            else
                local rows = {}
                for bi = 1, #g.bosses do
                    local b = g.bosses[bi]
                    local bcn = b.zh or DG.GuideBossName(d.id, b.en)
                    rows[#rows + 1] = { t = (bcn ~= b.en) and (bcn .. "（" .. b.en .. "）") or b.en,
                                        c = C_GOLD, x = 0, gap = 3 }
                    if b.text then rows[#rows + 1] = { t = b.text, c = C_TEXT, x = 0, gap = 9 } end
                end
                defs[#defs + 1] = { label = L["BOSS 打法"], accent = DG.GUIDE_ACCENT[3], rows = rows }
            end
        end
        if g.trash and #g.trash > 0 then
            local rows = {}
            for i = 1, #g.trash do
                rows[#rows + 1] = { t = g.trash[i].title, c = C_GOLD, x = 0, gap = 3 }
                rows[#rows + 1] = { t = g.trash[i].text, c = C_TEXT, x = 0, gap = 9 }
            end
            defs[#defs + 1] = { label = L["小怪应对"], accent = DG.GUIDE_ACCENT[4], rows = rows }
        end
    end

    if #defs == 0 then
        if not pool.note then
            pool.note = MakeFS(child, 14, C_GREY, "LEFT")
            pool.note:SetWordWrap(true)
        end
        local f = pool.note
        f:SetWidth(DG.CHILD_W)
        f:SetText(L["这个副本还没有攻略，数据补上后会自动出现。"])
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
        f:Show()
        for i = 1, #cards do cards[i]:Hide() end
        child:SetHeight(30)
        U.dungeonGuideScroll:SetVerticalScroll(0)
        return
    end
    if pool.note then pool.note:Hide() end

    local list = {}
    local Y0 = -(DG.GUIDE_PAD + DG.GUIDE_HDR_H)
    local bossDef, plain = nil, {}
    for k = 1, #defs do
        if defs[k].boss then bossDef = defs[k] else plain[#plain + 1] = defs[k] end
    end
    local top = 0
    local function place(c, w, rh)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUIDE_SIDE, top)
        c:SetSize(w, rh)
        c.__vtop, c.__vh, c.__vgen = -top, rh, DG.__vgen
        top = top - rh - DG.GUIDE_GAP_Y
    end
    if bossDef then
        local c = takeCard(true)
        c.title:SetText(L["BOSS 打法"])
        local idx = bossDef.idx or 0
        local navKey = DG.GuideNavKey()
        local isNotice = (navKey == "notice")
        local rows = {}
        if isNotice then
            c.title:SetText(L["副本须知"])
            for _, def in ipairs(plain) do
                rows[#rows + 1] = { t = def.label, c = C_GOLD, x = 0, gap = 4 }
                for i = 1, #def.rows do
                    local r = def.rows[i]
                    rows[#rows + 1] = { t = r.t, c = r.c, x = r.x,
                                        gap = (i == #def.rows) and 10 or (r.gap or 4) }
                end
            end
        elseif idx > 0 then
            local boss = ((ns.DungeonGuide or {})[d.id] or {}).bosses
            boss = boss and boss[idx]
            rows[#rows + 1] = { t = bossDef.name, c = C_GOLD, x = 0, gap = 8 }
            if boss then
                local pane = DG.GuidePaneRows(boss, navKey, d.id)
                for i = 1, #pane do rows[#rows + 1] = pane[i] end
            else
                for i = 1, #bossDef.rows do
                    local r = bossDef.rows[i]
                    rows[#rows + 1] = { t = r.t, c = r.c, x = r.x, gap = r.gap,
                                        spell = r.spell, nm = r.nm }
                end
            end
            c.title:SetText(L["BOSS 打法"])
        end
        c.__padL = DG.GUIDE_PAD
        c.__cardW = DG.GUIDE_GRID_W - DG.GUIDE_NAV_W - DG.GUIDE_NAV_GAP
        DG.GuideNav(0)
        if c.title then
            c.title:ClearAllPoints()
            c.title:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", c.__padL, -DG.GUIDE_PAD)
        end
        local tankY
        if isNotice then
            for k, bt in pairs(DG.guideTabs or {}) do bt:Hide() end
            tankY = -DG.GUIDE_PAD
        else
            tankY = DG.GuideTabs(c, d.id, bossDef.total or 0, idx, -DG.GUIDE_PAD)
        end
        local h = fillCard(c, { rows = rows }, tankY)
        local lastY = -h + DG.GUIDE_PAD
        if type(c.spans) == "table" and #c.spans > 0 then
            local lf = c.spans[#c.spans]
            local _, _, _, _, ly = lf:GetPoint(1)
            if type(ly) == "number" then lastY = ly end
            local sh = FSH(lf)
            local lh = (type(sh) == "number" and sh or 27)
            if lh > 400 then lh = 27 end
            lastY = lastY - lh
        end
        if type(h) ~= "number" or h < 1 then h = 120 end
        local need = -lastY + DG.GUIDE_PAD
        if type(need) == "number" and need > h then h = need end
        c.__hdr = h
        local viewH = DG.GuideViewH()
        if c.body then c.body:SetHeight(math.max(viewH, h)) end
        if c.inner then c.inner:SetVerticalScroll(0) end
        list[1] = { frame = c, h = viewH }
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUIDE_SIDE + DG.GUIDE_NAV_W + DG.GUIDE_NAV_GAP, 0)
        c:SetSize(c.__cardW, viewH)
        if type(DG.guideNavCard) == "table" then
            local nc = DG.guideNavCard
            nc:ClearAllPoints()
            nc:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUIDE_SIDE, 0)
            nc:SetSize(DG.GUIDE_NAV_W, nc.__h or 260)
            nc:Show()
            top = 0
        end
        top = 0 - viewH - DG.GUIDE_GAP_Y
        c.__bar = DG.GuideBar(c, c.body, h, viewH)
    else
        if type(DG.guideTabs) == "table" then
            for _, bt in pairs(DG.guideTabs) do bt:Hide() end
        end
        if type(DG.guideNav) == "table" then
            for _, bt in pairs(DG.guideNav) do bt:Hide() end
        end
        for k = 1, #plain do
            local c = takeCard(false)
            list[#list + 1] = { frame = c, h = fillCard(c, plain[k]) }
        end
        local i = 1
        while i <= #list do
            local a, b = list[i], list[i + 1]
            local rh = a.h
            if b and b.h > rh then rh = b.h end
            place(a.frame, DG.GUIDE_CARD_W, rh)
            if b then
                b.frame:ClearAllPoints()
                b.frame:SetPoint("TOPLEFT", child, "TOPLEFT", DG.GUIDE_SIDE + DG.GUIDE_CARD_W + DG.GUIDE_GAP_X,
                                 skin and skin.IsActive() and -a.frame.__vtop or a.frame.__vtop)
                b.frame:SetSize(DG.GUIDE_CARD_W, rh)
                b.frame.__vtop, b.frame.__vh, b.frame.__vgen = a.frame.__vtop, rh, DG.__vgen
            end
            i = i + (b and 2 or 1)
        end
        if not (skin and skin.IsActive()) then
            top = 0
            for k = 1, #list do
                top = top - list[k].frame.__vh - DG.GUIDE_GAP_Y
            end
        end
    end

    for i = nC + 1, #cards do cards[i]:Hide() end
    child:SetHeight(math.max(10, -top - DG.GUIDE_GAP_Y + DG.GUIDE_PAD))
    U.dungeonGuideScroll:SetVerticalScroll(0)
    DG.CullGuideCards()
    if DG.guideBarSync then DG.guideBarSync() end
end

function DG.GuideViewH()
    local sc = U.dungeonGuideScroll
    local h = sc and sc.GetHeight and sc:GetHeight()
    if type(h) == "number" and h > 80 then return h end
    return DG.GUIDE_VIEW_H or 400
end

function DG.GuideBar(c, body, contentH, viewH)
    if type(DG.guideBars) ~= "table" then DG.guideBars = {} end
    local bt = DG.guideBars[c]
    if not bt then
        local sc = c.inner
        local track = CreateFrame("Button", nil, c)
        track:SetFrameLevel((c:GetFrameLevel() or 0) + 30)
        track:EnableMouse(true)
        local rail
        if ns.hui and ns.hui.BuildCapsule then
            rail = ns.hui.BuildCapsule(track, 3, ns.hui.layer.L2)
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
        track:SetPoint("TOPRIGHT", c, "TOPRIGHT", -1, -2)
        track:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", -1, 2)
        track:Hide()

        local thumb = CreateFrame("Button", nil, track)
        thumb:SetWidth(5)
        thumb:SetHeight(24)
        thumb:SetFrameLevel((track:GetFrameLevel() or 0) + 5)
        thumb:EnableMouse(true)
        local ttex = thumb:CreateTexture(nil, "OVERLAY")
        ttex:SetAllPoints(thumb)
        ttex:SetColorTexture(1, 1, 1, 0.38)
        thumb:SetPoint("TOP", track, "TOP", 0, -1)
        thumb:Hide()

        local function paint(hover)
            ttex:SetColorTexture(1, 1, 1, hover and 0.62 or 0.38)
        end
        thumb:SetScript("OnEnter", function() paint(true) end)
        thumb:SetScript("OnLeave", function() paint(false) end)
        thumb:SetScript("OnMouseDown", function(self, btn)
            if btn ~= "LeftButton" then return end
            local scale = UIParent and UIParent:GetEffectiveScale() or 1
            local cy0 = select(2, GetCursorPosition()) / scale
            local sc0 = sc:GetVerticalScroll()
            if type(sc0) ~= "number" then sc0 = 0 end
            self:SetScript("OnUpdate", function(self)
                local cy = select(2, GetCursorPosition()) / scale
                local trackH = track:GetHeight() - 2
                local span = trackH - self:GetHeight()
                if span <= 0 then return end
                local maxScroll = (body:GetHeight() or 0) - (sc:GetHeight() or 0)
                if maxScroll <= 0 then return end
                sc:SetVerticalScroll(math.min(maxScroll, math.max(0, sc0 + (cy0 - cy) / span * maxScroll)))
                DG.guideBarSync()
            end)
        end)
        thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
        thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)

        if skin then skin.Scroll(track, thumb, rail, ttex) end
        bt = { track = track, thumb = thumb }
        DG.guideBars[c] = bt
    end
    bt.contentH, bt.viewH = contentH, viewH
    return bt
end

function DG.guideBarSync()
    for c, bt in pairs(DG.guideBars or {}) do
        local sc = c.inner
        local contentH, viewH = bt.contentH, bt.viewH
        if not (c:IsShown() and sc and type(contentH) == "number" and type(viewH) == "number") then
            bt.track:Hide()
            bt.thumb:Hide()
        elseif contentH <= viewH + 2 then
            bt.track:Hide()
            bt.thumb:Hide()
        else
            bt.track:Show()
            bt.thumb:Show()
            local vpos = sc:GetVerticalScroll()
            if type(vpos) ~= "number" then vpos = 0 end
            local trackH = bt.track:GetHeight() - 2
            if type(trackH) ~= "number" or trackH <= 0 then trackH = 100 end
            local th = math.max(24, trackH * viewH / contentH)
            local maxScroll = contentH - viewH
            local frac = math.min(1, math.max(0, vpos / maxScroll))
            bt.thumb:SetHeight(th)
            bt.thumb:ClearAllPoints()
            bt.thumb:SetPoint("TOP", bt.track, "TOP", 0, -1 - frac * (trackH - th))
        end
    end
end

function DG.GuideSpellRow(c, w, x, y, sid, text, name)
    local ICON, GAP = 18, 6
    if type(c.spans) ~= "table" then c.spans, c.spIcons, c.spHits = {}, {}, {} end
    c.sn = (c.sn or 0) + 1
    local n = c.sn
    local nmW = 0
    if type(name) == "string" and name ~= "" then
        local nf = c.spNames and c.spNames[n]
        if not nf then
            nf = MakeFS(c.host or c, 14, C_GOLD, "LEFT")
            nf:SetWordWrap(false)
            if type(c.spNames) ~= "table" then c.spNames = {} end
            c.spNames[n] = nf
        end
        nf:SetText(name)
        nf:ClearAllPoints()
        nf:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", x + ICON + GAP, y)
        nf:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.82, 0.42))
        nf:Show()
        local sw = nf.GetStringWidth and nf:GetStringWidth()
        if type(sw) == "number" and sw > 0 then nmW = sw + 8 end
    elseif type(c.spNames) == "table" and c.spNames[n] then
        c.spNames[n]:Hide()
    end
    local fs = c.spans[n]
    if not fs then
        fs = MakeFS(c, 14, C_TEXT, "LEFT")
        fs:SetWordWrap(true)
        c.spans[n] = fs
    end
    fs:SetWidth(w - ICON - GAP - nmW)
    local body = text or ""
    if nmW > 0 then body = (_G.DF_NS.VisualComp.Code("d9d9d9")) .. body .. "|r" end
    fs:SetText(body)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", x + ICON + GAP + nmW, y)
    if nmW > 0 then fs:SetJustifyH("LEFT") end
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_TEXT)))
    fs:Show()
    local ih = ICON
    local ic = c.spIcons[n]
    if not ic then
        ic = (c.host or c):CreateTexture(nil, "ARTWORK")
        ic:SetSize(ICON, ICON)
        c.spIcons[n] = ic
    end
    local tex = DG.GuideSpellTex(sid)
    if tex then
        ic:SetTexture(tex)
        ic:ClearAllPoints()
        ic:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", x, y - 1)
        ic:Show()
        ih = ICON
    else
        ic:Hide()
        ih = 0
    end
    local hit = c.spHits[n]
    if not hit then
        hit = CreateFrame("Frame", nil, c.host or c)
        hit:SetScript("OnEnter", function(self) DG.GuideSpellTip(self) end)
        hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        c.spHits[n] = hit
    end
    hit.__sid = sid
    hit:SetSize(w, math.max(ih, FSH(fs)))
    hit:ClearAllPoints()
    hit:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", x, y)
    hit:SetFrameLevel((c:GetFrameLevel() or 0) + 3)
    hit:EnableMouse(true)
    hit:Show()
    local sh = FSH(fs)
    local h = (type(sh) == "number" and sh or 18)
    if type(nmW) == "number" and nmW > 0 and h < 20 then h = 20 end
    if h > 400 then
        local est = 18
        if type(text) == "string" then
            local len = 0
            for _ in 1, #text do len = len + 1 end
            est = math.max(18, math.ceil(len / math.max(1, (w - ICON - GAP) / 14)) * 18)
        end
        h = est
    end
    if ih > h then h = ih end
    return h
end

DG.GUIDE_NAME_TO_ID = {
    ["火息术"] = 18435, ["龙翼攻击"] = 18500, ["龙尾扫击"] = 15847, ["顺劈斩"] = 19983,
    ["击退"] = 19633, ["火球术"] = 18392, ["吐息"] = 17086, ["低沉咆哮"] = 22686,
}

function DG.GuideSkillSpellID(did, name)
    if type(name) ~= "string" then return nil end
    if DG.GUIDE_NAME_TO_ID[name] then return DG.GUIDE_NAME_TO_ID[name] end
    local bs = (ns.BossSkills or {})[did]
    for _, row in pairs(bs or {}) do
        if type(row) == "table" then
            for i = 1, #row do
                local r = row[i]
                if type(r) == "table" and r[2] == name and type(r[3]) == "number" then return r[3] end
            end
        end
    end
    return nil
end

function DG.GuideSpellTex(sid)
    if type(sid) ~= "number" then return nil end
    local c = DG.__spellTex
    if type(c) ~= "table" then c = {} DG.__spellTex = c end
    if c[sid] ~= nil then
        local v = c[sid]
        return (v ~= false) and v or nil
    end
    local tex
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, sid)
        if ok then tex = t end
    end
    if (not tex or tex == "") and type(GetSpellTexture) == "function" then
        local ok, t = pcall(GetSpellTexture, sid)
        if ok then tex = t end
    end
    if not tex or tex == "" then tex = false end
    c[sid] = tex
    return (tex ~= false) and tex or nil
end

function DG.GuideSpellTip(hit)
    local sid = hit and hit.__sid
    if type(sid) ~= "number" then return end
    GameTooltip:SetOwner(hit, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    local ok = false
    if GameTooltip.SetSpellByID then
        ok = pcall(GameTooltip.SetSpellByID, GameTooltip, sid)
    end
    if (not ok) or (GameTooltip.NumLines and (GameTooltip:NumLines() or 0) == 0) then
        pcall(GameTooltip.SetHyperlink, GameTooltip, "spell:" .. tostring(sid))
    end
    GameTooltip:Show()
end

DG.GUIDE_NAV_W = 132
DG.GUIDE_NAV_GAP = 12

DG.GUIDE_NAV = { "notice", "overview", "tank", "healer", "melee", "ranged", "skills", "wipe", "prep" }

DG.GUIDE_NAV_LABEL = {
    notice = "副本须知", overview = "总览", tank = "坦克", healer = "治疗", melee = "近战",
    ranged = "远程", skills = "技能表", wipe = "灭团原因", prep = "备战清单",
}

local ROLE_KEY = { tank = ns.TR("坦克"), healer = ns.TR("治疗"), melee = ns.TR("近战"), ranged = ns.TR("远程") }

function DG.GuideNavKey()
    local k = DG.__navKey
    if type(k) ~= "string" then k = "overview" end
    local ok = false
    for i = 1, #DG.GUIDE_NAV do
        if DG.GUIDE_NAV[i] == k then ok = true end
    end
    if not ok then k = "overview" end
    return k
end

function DG.GuideNavPick(k)
    DG.__navKey = k
    if k == "notice" then
        DG.GuidePick(0)
        return
    end
    if (DG.__bossPick and DG.__bossPick[U.dungeonDetailCur and U.dungeonDetailCur.id] or 0) == 0 then
        DG.GuidePick(1)
        return
    end
    if U.dungeonGuideScroll then U.dungeonGuideScroll:SetVerticalScroll(0) end
    U:RenderDungeonGuide()
    ns.PlaySound(1)
end

local function roleOf(boss, rname)
    if type(boss.roles) ~= "table" then return nil end
    for i = 1, #boss.roles do
        local r = boss.roles[i]
        if r and r[1] == rname then return r[2] end
    end
    return nil
end

local function rosterOf(boss)
    local rt = boss and boss.roster
    if type(rt) ~= "table" or #rt == 0 then return nil end
    return rt
end

local function skillLines(boss, did)
    local out = {}
    if type(boss.skills) ~= "table" then return out end
    local bs = (ns.BossSkills or {})[did]
    local srow = bs and bs[boss.en]
    local own = {}
    if type(srow) == "table" then
        for i = 1, #srow do
            local r = srow[i]
            if type(r) == "table" and type(r[2]) == "string" and type(r[3]) == "number" then
                if own[r[2]] == nil then own[r[2]] = r[3] end
            end
        end
    end
    for si = 1, #boss.skills do
        local item = boss.skills[si]
        local nm = item[1]
        local sid
        local orow = srow and srow[si]
        if orow and type(orow[3]) == "number" and orow[2] == nm then sid = orow[3] end
        if not sid then sid = own[nm] end
        if not sid then sid = DG.GuideSkillSpellID(did, nm) end
        out[#out + 1] = { t = item[2], c = C_TEXT, x = 0, gap = 6, spell = sid, nm = nm }
    end
    return out
end

function DG.GuidePaneRows(boss, key, did)
    local rows = {}
    local function head(t) rows[#rows + 1] = { t = t, c = C_GOLD, x = 0, gap = 5 } end
    local function body(t, gap) rows[#rows + 1] = { t = t, c = C_TEXT, x = 0, gap = gap or 5 } end
    local function sub(t) rows[#rows + 1] = { t = t, c = { 0.55, 0.78, 1 }, x = 0, gap = 4 } end
    local function kv(k, v)
        rows[#rows + 1] = { t = k .. "：" .. v, c = C_TEXT, x = 10, gap = 4 }
    end

    if key == "overview" then
        if boss.overview then body(boss.overview, 8) end
        if type(boss.phases) == "table" then
            for i = 1, #boss.phases do
                local ph = boss.phases[i]
                head(tostring(ph[1] or "") .. "　" .. tostring(ph[2] or ""))
                if ph[3] then body(ph[3], 8) end
            end
        end
        for rk = 1, 4 do
            local rn = ({ ns.TR("坦克"), ns.TR("治疗"), ns.TR("近战"), ns.TR("远程") })[rk]
            local items = roleOf(boss, rn)
            if items then
                local first = items[1]
                if first then kv(rn, tostring(first[2] or "")) end
            end
        end
        if boss.wipe then body(boss.wipe, 8) end
        if type(boss.wipePoints) == "table" then
            head(ns.TR("灭团点"))
            for i = 1, #boss.wipePoints do body("· " .. tostring(boss.wipePoints[i]), 5) end
        end
    elseif ROLE_KEY[key] then
        local rname = ROLE_KEY[key]
        local items = roleOf(boss, rname)
        head(string.format(ns.TR("%s · 这场要注意什么"), rname))
        if type(items) == "table" then
            for i = 1, #items do
                local it = items[i]
                kv(tostring(it[1] or ""), tostring(it[2] or ""))
            end
        end
        local rl = rosterOf(boss)
        if rl then
            rows[#rows + 1] = { t = "", c = C_TEXT, x = 0, gap = 4 }
            sub(ns.TR("本场分工：") .. table.concat(rl, " / "))
        end
        local sk = skillLines(boss, did)
        if #sk > 0 then
            rows[#rows + 1] = { t = "", c = C_TEXT, x = 0, gap = 6 }
            head(ns.TR("对应技能"))
            for i = 1, #sk do rows[#rows + 1] = sk[i] end
        end
    elseif key == "skills" then
        head(string.format(ns.TR("技能表 · %d 个"), type(boss.skills) == "table" and #boss.skills or 0))
        local sk = skillLines(boss, did)
        for i = 1, #sk do sk[i].gap = 8 rows[#rows + 1] = sk[i] end
    elseif key == "wipe" then
        head(ns.TR("灭团原因"))
        if boss.wipe then
            body(boss.wipe, 8)
        else
            body(ns.TR("本场暂无按死亡原因分类的击杀统计，先按「技能表」里标出的灭团点处理。"), 8)
        end
        if type(boss.wipePoints) == "table" and #boss.wipePoints > 0 then
            rows[#rows + 1] = { t = "", c = C_TEXT, x = 0, gap = 6 }
            head(ns.TR("已知的灭团点"))
            for i = 1, #boss.wipePoints do body("· " .. tostring(boss.wipePoints[i]), 5) end
        else
            rows[#rows + 1] = { t = "", c = C_TEXT, x = 0, gap = 6 }
            head(ns.TR("已知的灭团点"))
            local wp = skillLines(boss, did)
            for i = 1, #wp do
                body("· " .. tostring(wp[i].nm) .. "：" .. tostring(wp[i].t), 5)
            end
        end
    elseif key == "prep" then
        head(ns.TR("备战清单"))
        if type(boss.prep) == "table" and #boss.prep > 0 then
            for i = 1, #boss.prep do body("· " .. tostring(boss.prep[i]), 5) end
        else
            body(ns.TR("通用准备："), 6)
            local base = {
                ns.TR("冰霜 / 自然抗性装备与消耗品（本团两大伤害类型）"),
                ns.TR("治疗药水与法力药水各备一叠"),
                ns.TR("团队减伤与免疫的轮转提前排好"),
                ns.TR("开怪前把附近小怪清掉或绕开"),
            }
            for i = 1, #base do body("· " .. base[i], 5) end
        end
    end
    return rows
end

function DG.GuideTabs(c, did, total, cur, y)
    local BTN_H, GAP = 24, 6
    if type(DG.guideTabs) ~= "table" then DG.guideTabs = {} end
    local tabs = DG.guideTabs
    local n = total + 1
    for i = 1, n - 1 do
        local idx = i
        local bt = tabs[i]
        if not bt then
            bt = NewButton(c, "", 76, BTN_H, 14)
            if skin then skin.Register(bt, "tab") end
            bt:SetFrameLevel((c:GetFrameLevel() or 0) + 2)
            bt:SetScript("OnClick", function() DG.GuidePick(idx) end)
            tabs[i] = bt
        end
        local label = tostring(idx)
        local g = (ns.DungeonGuide or {})[did]
        local b = g and g.bosses and g.bosses[idx]
        label = (b and (b.zh or DG.GuideBossName(did, b.en))) or tostring(idx)
        bt:SetText(label)
        local w = bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0
        if type(w) ~= "number" then w = 0 end
        if idx == cur then w = w + 8 end
        w = w + 24
        if w < 76 then w = 76 end
        bt:SetSize(w, BTN_H)
        bt:Show()
        tabs[i] = bt
    end
    for k, bt in pairs(tabs) do
        if k >= n or k == 0 then bt:Hide() end
    end
    local avail = (tonumber(c.__cardW) or DG.GUIDE_GRID_W) - DG.GUIDE_PAD * 2
    local lineY, x = y, 0
    for i = 1, n - 1 do
        local bt = tabs[i]
        local w = bt:GetWidth()
        if type(w) ~= "number" then w = 76 end
        if x > 0 and x + w > avail then
            lineY = lineY - BTN_H - GAP
            x = 0
        end
        bt:ClearAllPoints()
        bt:SetPoint("TOPLEFT", c.host or c, "TOPLEFT", DG.GUIDE_PAD + x, lineY)
        ns.hui.SetButtonSelected(bt, i == cur)
        x = x + w + GAP
    end
    return lineY - BTN_H - DG.GUIDE_GAP_Y - 4
end

function DG.GuideNavCard()
    if DG.guideNavCard then return DG.guideNavCard end
    local child = U.dungeonGuideChild
    if not child then return nil end
    local c = CreateFrame("Frame", nil, child, "BackdropTemplate")
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    c:SetBackdropColor(1, 1, 1, DG.LOOT_CARD_BG)
    c:SetBackdropBorderColor(1, 1, 1, DG.LOOT_CARD_EDGE)
    c:SetFrameLevel((child:GetFrameLevel() or 0) + 2)
    c.title = MakeFS(c, 16, C_GOLD, "LEFT")
    c.title:SetPoint("TOPLEFT", c, "TOPLEFT", DG.GUIDE_PAD, -DG.GUIDE_PAD)
    c.title:SetText(L["导航"])
    if skin then skin.Register(c, "panel") end
    DG.guideNavCard = c
    return c
end

function DG.GuideNav(y)
    local card = DG.GuideNavCard()
    if not card then return y end
    local BTN_H, GAP = 26, 4
    local W = DG.GUIDE_NAV_W - DG.GUIDE_PAD * 2
    local headerY = -(DG.GUIDE_PAD + DG.GUIDE_HDR_H)
    if type(DG.guideNav) ~= "table" then DG.guideNav = {} end
    local pool = DG.guideNav
    local cur = DG.GuideNavKey()
    for i = 1, #DG.GUIDE_NAV do
        local k = DG.GUIDE_NAV[i]
        local bt = pool[i]
        if not bt then
            bt = NewButton(card, "", W, BTN_H, 13)
            if skin then skin.Register(bt, "nav") end
            bt:SetFrameLevel((card:GetFrameLevel() or 0) + 2)
            bt:SetScript("OnClick", function() DG.GuideNavPick(k) end)
            pool[i] = bt
        end
        bt:SetText(L[DG.GUIDE_NAV_LABEL[k]])
        bt:SetSize(W, BTN_H)
        bt:ClearAllPoints()
        bt:SetPoint("TOPLEFT", card, "TOPLEFT", DG.GUIDE_PAD,
                    headerY - (i - 1) * (BTN_H + GAP))
        bt:Show()
        if ns.hui and ns.hui.SetButtonSelected then
            ns.hui.SetButtonSelected(bt, k == cur)
        end
    end
    for i = #DG.GUIDE_NAV + 1, #pool do pool[i]:Hide() end
    local h = -headerY + #DG.GUIDE_NAV * (BTN_H + GAP) + DG.GUIDE_PAD
    card:SetSize(DG.GUIDE_NAV_W, h)
    card.__h = h
    card:Show()
    return y
end

function DG.GuidePick(idx)
    local d = U.dungeonDetailCur
    if not d then return end
    local g = (ns.DungeonGuide or {})[d.id]
    local n = g and g.bosses and #g.bosses or 0
    if idx < 0 then idx = 0 end
    if idx > n then idx = n end
    if not DG.__bossPick then DG.__bossPick = {} end
    DG.__bossPick[d.id] = idx
    if U.dungeonGuideScroll then U.dungeonGuideScroll:SetVerticalScroll(0) end
    U:RenderDungeonGuide()
    ns.PlaySound(1)
end

function U:SetDungeonTab(tab)
    local t = "loot"
    if tab == "quest" then t = "quest" elseif tab == "guide" then t = "guide" elseif tab == "map" then t = "map" end
    if t == "loot" then
        U.lootView = "list"
        DB().lootView = "list"
    end
    U.dungeonTab = t
    DB().dungeonTab = t
    U.dungeonQDetKey = nil
    U.dungeonQListKey = nil
    if t == "quest" then DG.QuestPageDefault(U.dungeonDetailCur) end
    U:RenderDungeonTab()
    ns.PlaySound(1)
end

function U:RenderDungeonTab()
    local cur = U.dungeonTab or "loot"
    local isQuest = (cur == "quest")
    local isGuide = (cur == "guide")
    local isMap = (cur == "map")

    if (isQuest or isGuide or isMap) and DG.SetLootSideActive then DG.SetLootSideActive(false) end

    if isQuest then
        DG.EnsureQuestLane()
        U:RenderDungeonQuests()
    elseif isGuide then
        DG.EnsureGuideLane()
        if U.dungeonDetail and U.dungeonDetail:IsShown() then
            if U.dungeonListScroll then U.dungeonListScroll:Hide() end
            if U.dungeonListCard then U.dungeonListCard:Hide() end
        end
        U:RenderDungeonGuide()
    elseif isMap then
        DG.EnsureMapPage()
        if ns.MapModule then ns.MapModule.Paint(U.dungeonDetailCur) end
    else
        U:RenderDungeonLoot()
    end
    if U.dungeonDetailScroll then U.dungeonDetailScroll:SetShown(not isQuest and not isGuide and not isMap) end
    if U.dungeonGuideScroll then U.dungeonGuideScroll:SetShown(isGuide) end
    if U.dungeonMapFrame then U.dungeonMapFrame:SetShown(isMap) end
    if not isMap and ns.MapModule and ns.MapModule.HideBossModel then ns.MapModule.HideBossModel() end
    if not isGuide and DG.RG and DG.RG.HideModel then DG.RG.HideModel() end
    if U.dungeonQuestScroll then U.dungeonQuestScroll:SetShown(isQuest and (U.dungeonQView ~= "overview")) end
    if U.dungeonQDet then U.dungeonQDet:SetShown(isQuest) end
    if U.dungeonQDetBar then
        U.dungeonQDetBar:SetShown(isQuest and DG.UpdateQDetBar ~= nil)
        if isQuest then DG.UpdateQDetBar() end
    end
    if U.dungeonQPlateL then U.dungeonQPlateL:SetShown(isQuest) end
    if U.dungeonQListCard then U.dungeonQListCard:SetShown(isQuest and U.dungeonQView ~= "overview") end
    if U.dungeonQPlateR then U.dungeonQPlateR:SetShown(isQuest) end
    if U.dungeonQOverviewF then U.dungeonQOverviewF:SetShown(isQuest and (U.dungeonQView == "overview")) end
    if U.dungeonQOVCard then U.dungeonQOVCard:SetShown(isQuest and (U.dungeonQView == "overview")) end
    if U.dungeonQOVFlowCard then
        U.dungeonQOVFlowCard:SetShown(isQuest and (U.dungeonQView == "overview")
            and (DG.CurQuestFlow(U.dungeonDetailCur) ~= nil))
    end
    if U.dungeonQMask then U.dungeonQMask:SetShown(isQuest) end
    if U.dungeonGMask then U.dungeonGMask:SetShown(isGuide) end
    if U.dungeonLMask then U.dungeonLMask:SetShown(not isQuest and not isGuide and not isMap) end
    do
        local LFUI = ns.LootFilterUI
        if cur == "loot" then
            if LFUI then LFUI:EnsureBar(); LFUI:RefreshBar() end
            if U.lootFilterBar then U.lootFilterBar:Show() end
        else
            if U.lootFilterBar then U.lootFilterBar:Hide() end
        end
    end
    DG.ApplyDetailChrome(cur)
end
DG.CAPSULE_LIFT = 20
DG.CAPSULE_W = 72
local function BuildSubTabs()
    local defs = {
        { key = "Dungeons", text = L["5人本"], width = DG.CAPSULE_W },
        { key = "Raids",    text = L["团本"],  width = DG.CAPSULE_W },
    }
    if ns.LoadForeverPages then
        for _, t in ipairs({
            { key = "Professions", text = L["专业"] },
            { key = "Explore", text = L["探索"] },
            { key = "Collections", text = L["藏品"] },
            { key = "Factions", text = L["声望"] },
            { key = "Bis", text = L["BIS配装"] },
            { key = "Tier", text = L["职业指南"] },
            { key = "PvP", text = L["PvP"] },
            { key = "Gear", text = L["装备库"] },
            { key = "QuestSearch", text = L["搜索"] },
        }) do
            defs[#defs + 1] = { key = t.key, text = t.text, width = DG.CAPSULE_W }
        end
    end
    local BTN_H = IsHui() and 20 or 26
    local GAP = IsHui() and 0 or 6
    local totalW = 0
    for i, t in ipairs(defs) do
        totalW = totalW + t.width
        if i > 1 then totalW = totalW + GAP end
    end
    local host = CreateFrame("Frame", nil, U.panel)
    host:SetSize(totalW, BTN_H)
    host:SetPoint("TOP", U.panel, "TOP", 0, DG.CAPSULE_LIFT - ROW_SUB)

    local ctrl
    if IsHui() and ns.hui and ns.hui.CreateSegmentedControl then
        ctrl = ns.hui.CreateSegmentedControl(host)
    end

    local btns, prev = {}, nil
    for _, tab in ipairs(defs) do
        local bt
        if ctrl then
            bt = CreateFrame("Button", nil, host)
            bt:SetSize(tab.width, BTN_H)
            if prev then
                bt:SetPoint("LEFT", prev, "RIGHT", 0, 0)
            else
                bt:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            end
            local t = bt:CreateFontString()
            t:SetAllPoints()
            t:SetFont(Fnt(14))
            t:SetText(tab.text)
            t:SetWordWrap(false)
            t:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_DIM)))
            bt:SetFontString(t)
        else
            bt = NewButton(host, tab.text, tab.width, BTN_H, 14)
            if prev then
                bt:SetPoint("LEFT", prev, "RIGHT", GAP, 0)
            else
                bt:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            end
        end
        prev = bt
        btns[#btns + 1] = bt
        tab.button = bt
        if skin then skin.Register(bt, "tab", {tabRow = true, talent = true}) end
        bt:SetScript("OnClick", function()
            U:SwitchSub(tab.key)
            ns.PlaySound(1)
        end)
    end
    if ctrl then ctrl:AttachButtons(btns) end
    U.subTabs = defs
    U.subCtrl = ctrl
    ns.ApplyTabVisibility()
end

function ns.ApplyTabVisibility(layoutOnly)
    if not U.subTabs then return end
    local cfg = ns.QuickCfg().tabs or {}
    local native = skin and skin.IsActive()
    local BTN_H = native and (skin.TAB_HEIGHT or 30) or IsHui() and 20 or 26
    local GAP = native and (skin.TAB_GAP or 0) or IsHui() and 0 or 6
    local vis = {}
    for _, tab in ipairs(U.subTabs) do
        local bt = tab.button
        if bt then
            local show = (cfg[tab.key] ~= false) and ns.ModuleOn(tab.key)
            bt:SetShown(show)
            if show then vis[#vis + 1] = tab end
        end
    end
    if #vis == 0 then return end
    local host = vis[1].button:GetParent()
    local padL = native and (skin.TAB_PAD_LEFT or 0) or 0
    local padR = native and (skin.TAB_PAD_RIGHT or 0) or 0
    local fillW = native and (DG.CHILD_W + padL + padR) or 0
    local width = native and (fillW - GAP * (#vis - 1)) / #vis or 0
    local totalW, prev, firstVis = 0, nil, nil
    for _, tab in ipairs(vis) do
        local bt = tab.button
        local w = native and width or tab.width
        if skin then bt:SetSize(w, BTN_H) end
        bt:ClearAllPoints()
        if prev then
            bt:SetPoint("LEFT", prev, "RIGHT", GAP, 0)
            totalW = totalW + GAP
        else
            bt:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
        end
        totalW = totalW + w
        prev = bt
        firstVis = firstVis or tab.key
    end
    if native then totalW = fillW end
    if host and host.SetSize then host:SetSize(totalW, BTN_H) end
    if skin then
        U.panel:SetPoint("TOP", ns.TalentSimFrame, "TOP", 0, native and -53 or -44)
        host:ClearAllPoints()
        if native then
            host:SetPoint("BOTTOMLEFT", U.panel, "TOPLEFT", PAGE_INSET - padL, 0)
        else
            host:SetPoint("TOP", U.panel, "TOP", 0, DG.CAPSULE_LIFT - ROW_SUB)
        end
    end
    if U.subCtrl then
        local btns = {}
        for _, tab in ipairs(vis) do btns[#btns + 1] = tab.button end
        U.subCtrl:AttachButtons(btns)
    end
    local cur = U.curSub
    if layoutOnly ~= true and cur and (cfg[cur] == false or not ns.ModuleOn(cur)) then
        U.curSub = firstVis
        if U.built and firstVis then U:SwitchSub(firstVis) end
    end
end

function U:EnsureBuilt(k)
    if k == "Dungeons" then
        DG.BuildDungeons()
        return
    end
    if not U.subBuilt then U.subBuilt = {} end
    if U.subBuilt[k] then return end
    if k == "Raids" and ns.RaidModule and U.raidPage then
        U.subBuilt[k] = true
        ns.RaidModule.Build(U.raidPage)
    elseif k == "Professions" and type(ns.ProfAPI) == "table" and type(ns.ProfAPI.Build) == "function" and U.profPage then
        U.subBuilt[k] = true
        ns.ProfAPI.Build(U.profPage)
    elseif k == "Explore" and ns.ExploreModule and U.explorePage then
        U.subBuilt[k] = true
        ns.ExploreModule.Build(U.explorePage)
    elseif k == "Collections" and ns.CollectionModule and U.collectionPage then
        U.subBuilt[k] = true
        ns.CollectionModule.Build(U.collectionPage)
    elseif k == "Factions" and ns.FactionModule and U.factionPage then
        U.subBuilt[k] = true
        ns.FactionModule.Build(U.factionPage)
    elseif k == "Bis" and ns.BisModule and U.bisPage then
        U.subBuilt[k] = true
        ns.BisModule.Build(U.bisPage)
    elseif k == "Tier" and ns.TierModule and U.tierPage then
        U.subBuilt[k] = true
        ns.TierModule.Build(U.tierPage)
    elseif k == "PvP" and ns.PvPModule and U.pvpPage then
        U.subBuilt[k] = true
        ns.PvPModule.Build(U.pvpPage)
    elseif k == "Gear" and ns.GearModule and U.gearPage then
        U.subBuilt[k] = true
        ns.GearModule.Build(U.gearPage)
    elseif k == "QuestSearch" and ns.QuestSearchModule and U.questSearchPage then
        U.subBuilt[k] = true
        ns.QuestSearchModule.Build(U.questSearchPage)
    end
end

function U:SchedulePrebuild()
    return
end

function U:SwitchSub(key)
    local k = "Dungeons"
    if key == "Raids" then
        k = "Raids"
    elseif key == "Professions" and ns.ModuleOn("Professions") then
        k = "Professions"
    elseif key == "Explore" and ns.ModuleOn("Explore") then
        k = "Explore"
    elseif key == "Collections" and ns.ModuleOn("Collections") then
        k = "Collections"
    elseif key == "Factions" and ns.ModuleOn("Factions") then
        k = "Factions"
    elseif key == "Bis" and ns.ModuleOn("Bis") then
        k = "Bis"
    elseif key == "Tier" and ns.ModuleOn("Tier") then
        k = "Tier"
    elseif key == "PvP" and ns.ModuleOn("PvP") then
        k = "PvP"
    elseif key == "Gear" and ns.ModuleOn("Gear") then
        k = "Gear"
    elseif key == "QuestSearch" and ns.ModuleOn("QuestSearch") then
        k = "QuestSearch"
    end
    if skin and U.curSub ~= k then ns.hui.HideHandbookMenu() end
    U.curSub = k
    DB().subTab = k
    DG.Gate.HideUI()
    ns.OpenPerf.Begin(({ Dungeons = "副本", Raids = "团本", Professions = "专业", Explore = "探索", Collections = "收藏", Factions = "阵营", Bis = "BIS", Tier = "职业指南", PvP = "PvP", Gear = "装备库", QuestSearch = "搜索" })[k] or k)
    local isDun, isRaid, isProf, isExpl, isColl, isBis, isTier = (k == "Dungeons"), (k == "Raids"), (k == "Professions"), (k == "Explore"), (k == "Collections"), (k == "Bis"), (k == "Tier")
    local isPvP = (k == "PvP")
    local isFac = (k == "Factions")
    local isGear = (k == "Gear")
    local isQS = (k == "QuestSearch")
    local function applyPages()
        if U.dungeonPage then U.dungeonPage:SetShown(isDun) end
        if U.raidPage then U.raidPage:SetShown(isRaid) end
        if U.profPage then U.profPage:SetShown(isProf) end
        if U.explorePage then U.explorePage:SetShown(isExpl) end
        if U.collectionPage then U.collectionPage:SetShown(isColl) end
        if U.bisPage then U.bisPage:SetShown(isBis) end
        if U.tierPage then U.tierPage:SetShown(isTier) end
        if U.pvpPage then U.pvpPage:SetShown(isPvP) end
        if U.factionPage then U.factionPage:SetShown(isFac) end
        if U.gearPage then U.gearPage:SetShown(isGear) end
        if U.questSearchPage then U.questSearchPage:SetShown(isQS) end
    end
    applyPages()
    if isRaid then
        U:EnsureBuilt("Raids")
    elseif isDun then
        if U.dungeonDetail and U.dungeonDetailCur and U.dungeonDetailCur.raid
            and U.dungeonDetail:IsShown() then
            U.dungeonDetail:Hide()
        end
        DG.BuildDungeons()
        U:UpdateDungeons()
    elseif isProf and type(ns.ProfAPI) == "table" and type(ns.ProfAPI.Open) == "function" then
        U:EnsureBuilt("Professions")
        ns.ProfAPI.Open()
    elseif isExpl and ns.ExploreModule then
        U:EnsureBuilt("Explore")
        ns.ExploreModule.Open()
    elseif isColl and ns.CollectionModule then
        U:EnsureBuilt("Collections")
        ns.CollectionModule.Open()
    elseif isBis and ns.BisModule then
        U:EnsureBuilt("Bis")
        ns.BisModule.Open()
    elseif isTier and ns.TierModule then
        U:EnsureBuilt("Tier")
        ns.TierModule.Refresh()
    elseif isPvP and ns.PvPModule then
        U:EnsureBuilt("PvP")
        ns.PvPModule.Open()
    elseif isFac and ns.FactionModule then
        U:EnsureBuilt("Factions")
        ns.FactionModule.Open()
    elseif isGear and ns.GearModule then
        U:EnsureBuilt("Gear")
        ns.GearModule.Open()
    elseif isQS then
        U:EnsureBuilt("QuestSearch")
        if ns.QuestSearchModule and ns.QuestSearchModule.Open then
            ns.QuestSearchModule.Open()
        end
    end
    applyPages()
    ns.OpenPerf.Mark("就绪")
    U:SetSubCapsule(k)
end

local function PaintSubTabs(key, applySelection)
    local native = skin and skin.IsActive()
    for _, tab in ipairs(U.subTabs or {}) do
        local selected = (tab.key == key)
        if applySelection then
            if U.subCtrl and selected then U.subCtrl:SetSelected(tab.button, true) end
            if skin then skin.Select(tab.button, selected) end
        end
        if not native then
            tab.button:GetFontString():SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(selected and C_WHITE or C_DIM)))
        end
    end
end

function U:SetSubCapsule(key)
    U.subHighlight = key
    PaintSubTabs(key, true)
end

if skin then
    function DG.RefreshDetailSkin(detail)
        detail.__dfLayout = nil
        if not U.dungeonDetailCur then return end
        if U.dungeonTab == "guide" and U.dungeonGuidePool then
            local sc = U.dungeonGuideScroll
            local offset = sc:GetVerticalScroll()
            U:RenderDungeonGuide()
            DG.ClampScroll(sc, U.dungeonGuideChild, offset)
            DG.CullGuideCards()
        elseif U.dungeonTab == "quest" and U.dungeonQDetPool and not U.dungeonQFlow then
            U:RenderQuestDetail(true)
        end
    end

    skin.OnChange(function()
        if U.dungeonDetail and U.dungeonDetailCur then DG.ApplyDetailChrome(U.dungeonTab or "loot") end
        if U.dungeonDetailCur then DG.PaintRealOverview(U.dungeonDetailCur) end
        if U.dungeonLootBossDd then PaintBossLabel(U.dungeonLootBossDd) end
        DG.RG.PaintPickerLabel(DG.RG.bar)
        DG.ApplyLootDropdownChrome(true)
        local loot = U.dungeonDetailPool
        if loot then
            for _,r in ipairs(loot.item) do DG.LayoutLootItem(r,U.lootView=="card") end
            for _,c in ipairs(loot.card or {}) do DG.LayoutLootHeading(c) end
            for _,r in ipairs(DG.lootSideRows) do DG.LayoutBossLabel(r) end
        end
        local detail = U.dungeonDetail
        if detail and U.dungeonDetailCur and detail:IsShown() then
            if detail:IsVisible() then DG.RefreshDetailSkin(detail)
            else detail.__dfLayout = true end
        end
        if U.dungeonListPool then
            for _, card in ipairs(U.dungeonListPool.card) do PaintCardName(card) end
            for _, hdr in ipairs(U.dungeonListPool.hdr) do DG.PaintListHeader(hdr) end
        end
        if U.subTabs then
            ns.ApplyTabVisibility(true)
            PaintSubTabs(U.subHighlight or U.curSub, false)
        end
    end)
end

function U:UpdateActiveSub()
    if self.curSub == "Raids" then return end
    if self.curSub == "Professions" then
        if type(ns.ProfAPI) == "table" and type(ns.ProfAPI.Refresh) == "function" then ns.ProfAPI.Refresh() end
        return
    end
    if self.curSub == "Explore" then
        if ns.ExploreModule then ns.ExploreModule.Refresh() end
        return
    end
    if self.curSub == "Collections" then
        if ns.CollectionModule then ns.CollectionModule.Refresh() end
        return
    end
    if self.curSub == "Bis" then
        if ns.BisModule then ns.BisModule.Refresh() end
        return
    end
    if self.curSub == "Tier" then
        if ns.TierModule then ns.TierModule.Refresh() end
        return
    end
    if self.curSub == "PvP" then
        if ns.PvPModule then ns.PvPModule.Refresh() end
        return
    end
    if self.curSub == "Factions" then
        if ns.FactionModule then ns.FactionModule.Refresh() end
        return
    end
    if self.curSub == "Gear" then
        if ns.GearModule then ns.GearModule.Refresh() end
        return
    end
    if self.curSub == "QuestSearch" then
        if ns.QuestSearchModule then ns.QuestSearchModule.Refresh() end
        return
    end
    self:UpdateDungeons()
end

function U:Build()
    if U.built or U.building then return end
    FONT_BASE = FONT_BASE or ns.FONT
    if not FONT_BASE then return end
    U.building = true
    DG.Loader.Init()

    local saved = DB().subTab
    if saved == "Raids" then
        U.curSub = "Raids"
    elseif saved == "Professions" and ns.ModuleOn("Professions") then
        U.curSub = "Professions"
    elseif saved == "Explore" and ns.ModuleOn("Explore") then
        U.curSub = "Explore"
    elseif saved == "Collections" and ns.ModuleOn("Collections") then
        U.curSub = "Collections"
    elseif saved == "Bis" and ns.ModuleOn("Bis") then
        U.curSub = "Bis"
    elseif saved == "Tier" and ns.ModuleOn("Tier") then
        U.curSub = "Tier"
    elseif saved == "PvP" and ns.ModuleOn("PvP") then
        U.curSub = "PvP"
    elseif saved == "Factions" and ns.ModuleOn("Factions") then
        U.curSub = "Factions"
    elseif saved == "Gear" and ns.ModuleOn("Gear") then
        U.curSub = "Gear"
    elseif saved == "QuestSearch" and ns.ModuleOn("QuestSearch") then
        U.curSub = "QuestSearch"
    else
        U.curSub = "Dungeons"
    end

    local panel = EnsureContent()
    U.dungeonPage = CreateFrame("Frame", nil, panel)
    U.dungeonPage:SetAllPoints(panel)
    U.dungeonPage:Hide()

    U.raidPage = CreateFrame("Frame", nil, panel)
    U.raidPage:SetAllPoints(panel)
    U.raidPage:Hide()

    if ns.LoadForeverPages then
        U.profPage = CreateFrame("Frame", nil, panel)
        U.profPage:SetAllPoints(panel)
        U.profPage:Hide()
        U.explorePage = CreateFrame("Frame", nil, panel)
        U.explorePage:SetAllPoints(panel)
        U.explorePage:Hide()
        U.collectionPage = CreateFrame("Frame", nil, panel)
        U.collectionPage:SetAllPoints(panel)
        U.collectionPage:Hide()
        U.bisPage = CreateFrame("Frame", nil, panel)
        U.bisPage:SetAllPoints(panel)
        U.bisPage:Hide()
        U.tierPage = CreateFrame("Frame", nil, panel)
        U.tierPage:SetAllPoints(panel)
        U.tierPage:Hide()
        U.factionPage = CreateFrame("Frame", nil, panel)
        U.factionPage:SetAllPoints(panel)
        U.factionPage:Hide()
        U.pvpPage = CreateFrame("Frame", nil, panel)
        U.pvpPage:SetAllPoints(panel)
        U.pvpPage:Hide()
        U.gearPage = CreateFrame("Frame", nil, panel)
        U.gearPage:SetAllPoints(panel)
        U.gearPage:Hide()
        U.questSearchPage = CreateFrame("Frame", nil, panel)
        U.questSearchPage:SetAllPoints(panel)
        U.questSearchPage:Hide()
    end

    U.dungeonBuilt = false
    DG.__chromeOnly = nil
    U.detailBuilt = nil
    U.overviewBuilt = nil
    U.cardPoolBuilt = nil
    U.questLaneBuilt = nil
    U.guideLaneBuilt = nil
    U.mapPageBuilt = nil
    U.dungeonListChild = nil
    U.dungeonListPool = nil
    U.dungeonListCard = nil
    U.dungeonListLevel = nil
    U.dungeonDetailChild = nil
    U.dungeonDetailHero = nil
    U.dungeonDetailPool = nil
    U.dungeonDetailNote = nil
    U.dungeonLootSide = nil
    U.dungeonLootBar = nil
    U.dungeonLootJumpHl = nil
    U.dungeonLootAnchor = nil
    U.dungeonLootGroupBot = nil
    U.dungeonLootSideSel = nil
    U.dungeonLootSideFor = nil
    DG.lootSideRows = {}
    DG.__jumpTok = nil
    U.dungeonDetailCur = nil
    U.dungeonFilterBtns = nil
    U.dungeonLootViewBtns = nil
    U.dungeonLootEquipBtn = nil
    U.dungeonDetailTipZone = nil
    U.dungeonDetailHover = nil
    U.dungeonQuestScroll = nil
    U.dungeonQuestChild = nil
    U.dungeonQuestPool = nil
    U.dungeonQListCard = nil
    U.dungeonQuestSum = nil
    U.dungeonQuestNote = nil
    U.dungeonQuestHover = nil
    U.dungeonGuideScroll = nil
    U.dungeonGuideChild = nil
    U.dungeonGuidePool = nil
    if DG.RG then DG.RG.model = nil end
    U.dungeonMapFrame = nil
    U.dungeonTabBtns = nil
    U.dungeonQDet = nil
    U.dungeonQDetChild = nil
    U.dungeonQDetBar = nil
    DG.UpdateQDetBar = nil
    U.dungeonQDetPool = nil
    U.dungeonQDetName = nil
    U.dungeonQDetSt = nil
    U.dungeonQuestSel = nil
    U.dungeonQDetExt = nil
    U.dungeonQFlow = nil
    U.dungeonQDetKey = nil
    U.dungeonQListKey = nil
    U.dungeonQFlowCard = nil
    U.dungeonQOVFlowCard = nil
    U.dungeonQSide = nil
    U.dungeonQView = nil
    U.dungeonQMask = nil
    U.dungeonGMask = nil
    U.dungeonLMask = nil
    U.dungeonDetailBase = nil
    DG.__vgen = nil
    U.dungeonView = "list"
    if DB().dungeonView ~= "list" then DB().dungeonView = "list" end
    U.dungeonFilter = DB().dungeonFilter or "all"
    U.dungeonLootBoss = DB().dungeonLootBoss
    U.dungeonQFilter = DB().dungeonQuestFilter or "all"
    if U.dungeonQFilter == "done" then U.dungeonQFilter = "all" end
    U.lootView = (DB().lootView == "card") and "card" or "list"
    U.lootEquipOnly = (DB().lootEquipOnly == nil) and true or (DB().lootEquipOnly and true or false)
    do
        local dt = DB().dungeonTab
        U.dungeonTab = (dt == "quest" or dt == "guide" or dt == "map") and dt or "loot"
    end
    U.subBuilt = {}

    BuildSubTabs()

    U:SwitchSub(U.curSub)
    U.building = false
    U.built = true
end

function U:Refresh()
    if not U.built then return end
    self:UpdateDungeons()
end

ns.Init(function()
    local frame = ns.TalentSimFrame
    if not frame then return end
    frame:SetScript("OnShow", function()
        FONT_BASE = FONT_BASE or ns.FONT
        if not U.built then
            U.building = false
            local ok, err = xpcall(U.Build, function(e)
                return tostring(e) .. "\n" .. debugstack(2, 40)
            end, U)
            if not ok then
                U.building = false
                U.built = false
                print((_G.DF_NS.VisualComp.Code("46bf72") .. ns.TR("[无限副本手册] 界面构建出错：|r")) .. tostring(err))
                return
            end
        end
        if U.built then
            U:EnsureBuilt(U.curSub or "Dungeons")
        end
        U:UpdateActiveSub()
        U:SchedulePrebuild()
    end)
    frame:SetScript("OnHide", function()
        if skin then ns.hui.HideHandbookMenu() end
        GameTooltip:Hide()
        U.dungeonDetailHover, U.dungeonQuestHover = nil, nil
        U.dungeonMapHover = nil
        if ns.IdleJobs then
            ns.IdleJobs.StepGC(90, 512)
        else
            collectgarbage("step", 512)
        end
    end)
end)

ns.DungeonDG = DG

ns.ProfHost = {
    U = U, DG = DG,
    MakeFS = MakeFS, NewButton = NewButton, MakeOutline = MakeOutline,
    AddBtnIcon = AddBtnIcon,
    SetOutline = SetOutline, SetTip = SetTip, Unpack = Unpack,
    SetButtonSelected = ns.hui.SetButtonSelected,
    C_GOLD = C_GOLD, C_GREEN = C_GREEN, C_GREY = C_GREY,
    C_DIM = C_DIM, C_WHITE = C_WHITE, C_TEXT = C_TEXT,
    CONTENT_W = CONTENT_W, CONTENT_H = CONTENT_H,
    PAGE_INSET = PAGE_INSET, ROW_CLASS = ROW_CLASS,
    FALLBACK_ICON = FALLBACK_ICON,
}

function ns.OpenPage(key)
    local frame = ns.TalentSimFrame
    if not frame then return end
    if not frame:IsShown() then frame:Show() end
    frame:Raise()
    if not ns.ModuleOn(key) then key = "Dungeons" end
    if U.built then U:SwitchSub(key) end
end

function ns.ShowDungeonDetail(id)
    local d
    for _, x in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
        if x.id == id then d = x break end
    end
    if not d then return end
    ns.OpenPage("Dungeons")
    if U.built and U.dungeonBuilt then
        U:SetDungeonView("list")
        U:ShowDungeonDetail(d)
    end
end
