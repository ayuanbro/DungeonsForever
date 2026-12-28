local ns = _G.DF_NS or {}
_G.DF_NS = ns

if not ns.IsTitan then return end

local L = ns.L or function(s) return s end

local Host = ns.ProfHost
local DG = Host.DG
if not Host then return end
local TT = ns.TierModule
if not TT then return end

local format = string.format
local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local C_GOLD = Host.C_GOLD
local C_WHITE = Host.C_WHITE
local C_TEXT = Host.C_TEXT
local C_GREY = Host.C_GREY
local C_DIM = Host.C_DIM
local C_GREEN = Host.C_GREEN
local PAGE_INSET = Host.PAGE_INSET
local FALLBACK_ICON = Host.FALLBACK_ICON

local hui = ns.hui
local LAYER = hui and hui.layer
local L1 = (LAYER and LAYER.L1) or { 0.062, 0.074, 0.102 }
local L2 = (LAYER and LAYER.L2) or { 0.086, 0.102, 0.133 }
local L3 = (LAYER and LAYER.L3) or { 0.125, 0.145, 0.196 }

local SL = {}
ns.SetLookUI = SL

SL.EDGE = PAGE_INSET
SL.BOTTOM_GAP = 20
SL.INSET = 8
SL.GUTTER = 8
SL.LEFT_W = 288
SL.HDR_Y = 16
SL.HDR_H = 24
SL.BODY_TOP = TT.SUB_Y
SL.RIGHT_X = TT.RIGHT_X + SL.LEFT_W + SL.GUTTER
SL.RIGHT_W = TT.RIGHT_X + TT.RIGHT_W - SL.RIGHT_X
SL.PARTS_H = 72
SL.PART_ICON = 32
SL.CARD_TOP = SL.PARTS_H + SL.GUTTER
SL.PAD = 12
SL.ROW_H = 26
SL.ROW_ICON = 20
SL.ROW_GAP = 1
SL.ROW_TEXT_X = 12
SL.ITEM_H = 44
SL.TITLE_FS = 16
SL.TEXT_FS = 14
SL.CARD_R = 6
SL.BAR_W = 7
SL.BAR_PAD = 9

SL.INK_NAV = { 0.74, 0.76, 0.80 }
SL.INK_TOK = { 1, 0.82, 0 }
SL.INK_OWN = { 0.25, 0.85, 0.35 }
SL.INK_DIM = { 0.55, 0.55, 0.55 }
SL.INK_LOC = { 1, 0.82, 0.36 }

local CLASS_ORDER = TT.CLASS_ORDER or {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
    "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}

local CLASS_ICON_DIR = TT.CLASS_ICON_DIR or "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\"

local SLOT_TEXT = {
    INVTYPE_HEAD = "头部",
    INVTYPE_SHOULDER = "肩部",
    INVTYPE_CHEST = "胸甲",
    INVTYPE_ROBE = "胸甲",
    INVTYPE_HAND = "手部",
    INVTYPE_LEGS = "腿部",
    INVTYPE_FEET = "靴子",
    INVTYPE_WRIST = "护腕",
    INVTYPE_WAIST = "腰带",
}

local function DB()
    return ns.ClassDB and ns.ClassDB() or {}
end

local function Tier()
    local t = DB().tier
    if not t then
        t = {}
        DB().tier = t
    end
    return t
end

local function ClassIconPath(cls)
    return CLASS_ICON_DIR .. "ClassIcon_" .. cls:sub(1, 1) .. cls:sub(2):lower()
end

local function ClassColor(cls)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end

local function IconOf(id)
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, ic = pcall(C_Item.GetItemIconByID, id)
        if ok and ic then return ic end
    end
    local m = ns.T1Icons
    local v = m and m[id]
    if v then return v end
    return FALLBACK_ICON
end

local function SetTexture(tex, path)
    if type(path) == "number" then
        tex:SetTexture(path)
    elseif type(path) == "string" and path ~= "" then
        tex:SetTexture(path)
    else
        tex:SetTexture(FALLBACK_ICON)
    end
end

local ICON_CROP = { 0.08, 0.92, 0.08, 0.92 }

local function StyleIcon(tex)
    if not tex then return end
    tex:SetTexCoord(ICON_CROP[1], ICON_CROP[2], ICON_CROP[3], ICON_CROP[4])
    if hui and hui.RoundIcon then hui.RoundIcon(tex) end
end

local function SkinCard(f, lvl)
    if hui and hui.HuiCardFX and hui.HuiCardFX(f, nil, lvl or 2) then
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
        return f
    end
    if hui and hui.SkinPopup then
        hui.SkinPopup(f, SL.CARD_R, nil, (lvl == 1) and L1 or L2)
    end
    return f
end

local function MakeBar(parent, sc)
    if not (hui and hui.BuildCapsule) then return nil, nil end
    local track = CreateFrame("Frame", nil, parent)
    hui.BuildCapsule(track, 3, L2)
    track:SetWidth(SL.BAR_W)
    track:SetPoint("TOPLEFT", sc, "TOPRIGHT", SL.BAR_W, -2)
    track:SetPoint("BOTTOMLEFT", sc, "BOTTOMRIGHT", SL.BAR_W, 2)
    track:SetFrameLevel((sc:GetFrameLevel() or 0) + 10)

    local thumb = CreateFrame("Frame", nil, track)
    hui.BuildCapsule(thumb, 2, (LAYER and LAYER.L4) or L3)
    thumb:SetWidth(SL.BAR_W - 2)
    thumb:SetHeight(24)
    thumb:SetPoint("TOP", track, "TOP", 0, -1)
    if ns.ForeverSkin then ns.ForeverSkin.Scroll(track, thumb) end
    return track, thumb
end

function SL.Init(page)
    if SL.built then return end
    SL.page = page
    SL.built = true
    SL.shown = false
    SL.rows = {}
    SL.cells = {}
    SL.cellSel = CreateFrame("Button", nil, nil, "BackdropTemplate")
    SL.cellSel:EnableMouse(false)
    if hui and hui.SkinButton then pcall(hui.SkinButton, SL.cellSel) end
    if SL.cellSel.SetFrameLevel then SL.cellSel:SetFrameLevel(5) end
    SL.cellSel:Hide()
    SL.navSel = CreateFrame("Button", nil, nil, "BackdropTemplate")
    SL.navSel:SetSize(SL.LEFT_W - 20, SL.ROW_H)
    SL.navSel:EnableMouse(false)
    if hui and hui.SkinButton then pcall(hui.SkinButton, SL.navSel) end
    if SL.navSel.SetFrameLevel then SL.navSel:SetFrameLevel(1) end
    SL.navSel:Hide()
end

function SL.Left(page)
    if SL.listCard then return end
    local card = SkinCard(CreateFrame("Frame", nil, page, "BackdropTemplate"), 1)
    card:SetPoint("TOPLEFT", page, "TOPLEFT", TT.RIGHT_X, -SL.BODY_TOP)
    card:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", TT.RIGHT_X, SL.BOTTOM_GAP)
    card:SetWidth(SL.LEFT_W)
    card:SetFrameLevel((page:GetFrameLevel() or 0) + 2)
    SL.listCard = card
    if SL.navSel then SL.navSel:SetParent(card) end

    local innerW = SL.LEFT_W - SL.PAD * 2 - SL.BAR_PAD
    local sc = CreateFrame("ScrollFrame", nil, card)
    sc:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, -SL.PAD)
    sc:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -(SL.PAD + SL.BAR_PAD), SL.PAD)
    sc.__childH = 10
    SL.sc = sc

    local ch = CreateFrame("Frame", nil, sc)
    ch:SetWidth(innerW)
    ch:SetHeight(10)
    sc:SetScrollChild(ch)
    SL.ch = ch

    local track, thumb = MakeBar(card, sc)
    SL.track, SL.thumb = track, thumb

    local function wheel(_, delta)
        local v = sc:GetVerticalScroll()
        if type(v) ~= "number" then v = 0 end
        local maxS = math.max(0, (sc.__childH or 0) - (sc:GetHeight() or 0))
        v = v - delta * 48
        if v < 0 then v = 0 elseif v > maxS then v = maxS end
        sc:SetVerticalScroll(v)
        SL.UpdateBar()
    end
    sc:EnableMouseWheel(true)
    sc:SetScript("OnMouseWheel", wheel)

    for i = 1, 18 do
        local r = CreateFrame("Button", nil, ch)
        r:SetSize(innerW, SL.ROW_H)
        if r.SetFrameLevel then r:SetFrameLevel(2) end
        r:SetPoint("TOPLEFT", ch, "TOPLEFT", 10, -((i - 1) * (SL.ROW_H + SL.ROW_GAP)))
        r.__i = i

        local tile = CreateFrame("Frame", nil, r)
        tile:SetSize(SL.ROW_ICON, SL.ROW_ICON)
        tile:SetPoint("LEFT", r, "LEFT", SL.ROW_TEXT_X, 0)
        local tex = tile:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints()
        StyleIcon(tex)
        r.tex = tex

        local nm = MakeFS(r, SL.TEXT_FS, SL.INK_NAV, "LEFT")
        nm:SetPoint("LEFT", r, "LEFT", SL.ROW_TEXT_X + SL.ROW_ICON + 6, 0)
        nm:SetWordWrap(false)
        r.nm = nm

        local sp = MakeFS(r, SL.TEXT_FS, SL.INK_NAV, "RIGHT")
        sp:SetPoint("RIGHT", r, "RIGHT", -SL.PAD, 0)
        sp:SetWordWrap(false)
        r.sp = sp

        r:SetScript("OnClick", function(self)
            if not self.__setID then return end
            Tier().lookSel = self.__setID
            SL.Paint()
            ns.PlaySound(1)
        end)
        r:SetScript("OnEnter", function(self)
            if self.__sel then return end
            if self.nm then self.nm:SetTextColor(1, 1, 1) end
            if self.sp then self.sp:SetTextColor(1, 1, 1) end
        end)
        r:SetScript("OnLeave", function(self)
            if self.__sel then return end
            local c = self.__ink
            if not c then return end
            if self.nm then self.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
            if self.sp then self.sp:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
        end)
        if ns.ForeverSkin then ns.ForeverSkin.SideRow(r) end
        SL.rows[i] = r
    end
end

function SL.Right(page)
    if SL.host then return end
    local host = CreateFrame("Frame", nil, page)
    host:SetPoint("TOPLEFT", page, "TOPLEFT", SL.RIGHT_X, -SL.BODY_TOP)
    host:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(TT.EDGE + TT.INSET), SL.BOTTOM_GAP)
    host:SetFrameLevel((page:GetFrameLevel() or 0) + 3)
    SL.host = host
    if SL.cellSel then SL.cellSel:SetParent(host) end

    local cellW = (SL.RIGHT_W - 5 * SL.GUTTER) / 6
    for i = 1, 6 do
        local c = CreateFrame("Button", nil, host, "BackdropTemplate")
        if hui and hui.HuiCardFX and hui.HuiCardFX(c, 6, 2) then
            if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(c) end
        elseif hui and hui.SkinPopup then
            hui.SkinPopup(c, SL.CARD_R, nil, L2)
        end
        c:SetSize(cellW, SL.PARTS_H)
        c:SetPoint("TOPLEFT", host, "TOPLEFT", (i - 1) * (cellW + SL.GUTTER), 0)
        c:SetFrameLevel((host:GetFrameLevel() or 0) + 2)

        local tex = c:CreateTexture(nil, "ARTWORK")
        tex:SetSize(SL.PART_ICON, SL.PART_ICON)
        tex:SetPoint("TOP", c, "TOP", 0, -SL.PAD)
        StyleIcon(tex)
        c.tex = tex

        local nm = MakeFS(c, SL.TEXT_FS, C_WHITE, "CENTER")
        nm:SetPoint("TOP", tex, "BOTTOM", 0, -4)
        nm:SetWidth(cellW - 6)
        nm:SetWordWrap(false)
        c.nm = nm

        local st = MakeFS(c, SL.TEXT_FS, C_DIM, "CENTER")
        st:SetPoint("TOP", nm, "BOTTOM", 0, 0)
        c.st = st

        c:EnableMouse(true)
        c:SetScript("OnEnter", function(self)
            if ns.ForeverSkin and ns.ForeverSkin.IsActive() and hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "hover") end
            local id = self.__itemID
            if not id then return end
            local host = SL.host
            if host and GameTooltip.SetOwner then
                pcall(GameTooltip.SetOwner, GameTooltip, host, "ANCHOR_RIGHT")
            end
            GameTooltip:SetItemByID(id)
            GameTooltip:Show()
        end)
        c:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
            if ns.ForeverSkin and ns.ForeverSkin.IsActive() and hui and hui.HuiCardState then pcall(hui.HuiCardState, self, self.__sel and "hover" or "norm") end
            if not self.__sel then return end
            if hui and hui.SetButtonSelected then pcall(hui.SetButtonSelected, self, true, "tab") end
        end)

        c:SetScript("OnClick", function(self)
            local id = self.__itemID
            if not id then return end
            Tier().lookItem = id
            Tier().lookSlot = self.__slot
            local A = ns.T1Access
            if A and SL.__rec then
                SL.PaintParts(SL.__rec, A)
                SL.PaintQuest(SL.__rec, A)
            end
            ns.PlaySound(1)
        end)
        SL.cells[i] = c
    end

    local card = SkinCard(CreateFrame("Frame", nil, host, "BackdropTemplate"), 1)
    card:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -SL.CARD_TOP)
    card:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
    card:SetFrameLevel((host:GetFrameLevel() or 0) + 1)
    SL.qcard = card

    local bang = MakeFS(card, SL.TEXT_FS, C_GOLD, "LEFT")
    bang:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, -SL.PAD)
    bang:SetText("!")
    SL.bang = bang

    local qt = MakeFS(card, SL.TEXT_FS, C_GOLD, "LEFT")
    qt:SetPoint("LEFT", bang, "RIGHT", 5, 0)
    qt:SetWordWrap(false)
    SL.qt = qt

    local qm = MakeFS(card, SL.TEXT_FS, C_GREY, "RIGHT")
    qm:SetPoint("TOPRIGHT", card, "TOPRIGHT", -SL.PAD, -SL.PAD)
    qm:SetWordWrap(false)
    SL.qm = qm

    local div = card:CreateTexture(nil, "ARTWORK")
    div:SetHeight(1)
    div:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, -(SL.PAD + SL.HDR_H))
    div:SetPoint("TOPRIGHT", card, "TOPRIGHT", -SL.PAD, -(SL.PAD + SL.HDR_H))
    div:SetColorTexture(1, 1, 1, 0.06)
    SL.qdiv = div

    local LAB_W = 52
    local y = -(SL.PAD + SL.HDR_H + SL.GUTTER)

    local lNpc = MakeFS(card, SL.TEXT_FS, C_GREY, "LEFT")
    lNpc:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y)
    lNpc:SetText(L["起 / 终"])

    local npcName = MakeFS(card, SL.TEXT_FS, C_WHITE, "LEFT")
    npcName:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD + LAB_W, y)
    npcName:SetWordWrap(false)
    SL.npcName = npcName

    local npcLoc = MakeFS(card, SL.TEXT_FS, SL.INK_LOC, "LEFT")
    npcLoc:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD + LAB_W, y - 24)
    npcLoc:SetWordWrap(false)
    SL.npcLoc = npcLoc

    local btn = NewButton(card, "", 24, 24, SL.TEXT_FS)
    if btn.SetPushedTextOffset then btn:SetPushedTextOffset(0, 0) end
    local bfs = btn:GetFontString()
    if bfs then
        bfs:SetText("")
        bfs:Hide()
    end
    local pin = btn:CreateTexture(nil, "OVERLAY")
    pin:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\EntryPin")
    pin:SetSize(14, 14)
    pin:SetPoint("CENTER", btn, "CENTER", 0, 0)
    btn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -SL.PAD, y - 4)
    btn:SetScript("OnClick", function()
        SL.LookAt()
    end)
    btn:SetScript("OnEnter", function(self)
        if DG and DG.ShowNpcTip and SL.__npc then DG.ShowNpcTip(self, SL.__npc.id, SL.LocOf(SL.__npc)) end
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    SL.locBtn = btn

    y = y - 24 - 24 - SL.GUTTER

    local lObj = MakeFS(card, SL.TEXT_FS, C_GREY, "LEFT")
    lObj:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y)
    lObj:SetText(L["目标"])

    SL.objCards = {}
    for i = 1, 3 do
        local r = SL.MakeItemCard(card, "Button")
        r:SetSize(SL.RIGHT_W - SL.PAD * 2, SL.ITEM_H)
        r:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y - 22 - (i - 1) * (SL.ITEM_H + SL.GUTTER))
        r:Hide()
        SL.objCards[i] = r
    end
    y = y - 22 - 3 * (SL.ITEM_H + SL.GUTTER)

    local lDesc = MakeFS(card, SL.TEXT_FS, C_GREY, "LEFT")
    lDesc:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y)
    lDesc:SetText(L["描述"])

    local desc = MakeFS(card, SL.TEXT_FS, C_TEXT, "LEFT")
    desc:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD + LAB_W, y)
    desc:SetWidth(SL.RIGHT_W - SL.PAD * 2 - LAB_W)
    desc:SetWordWrap(true)
    desc:SetJustifyV("TOP")
    desc:SetHeight(72)
    SL.desc = desc

    y = y - 78 - SL.GUTTER

    local lRew = MakeFS(card, SL.TEXT_FS, C_GREY, "LEFT")
    lRew:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y)
    lRew:SetText(L["奖励"])

    local rew = SL.MakeItemCard(card, "Button")
    rew:SetSize(SL.RIGHT_W - SL.PAD * 2, SL.ITEM_H)
    rew:SetPoint("TOPLEFT", card, "TOPLEFT", SL.PAD, y - 22)
    rew:Hide()
    SL.rewCard = rew

end

function SL.Build(page)
    SL.Init(page)
    SL.Left(page)
    SL.Right(page)
end

function SL.SetList()
    local sets = ns.RaidSetData and ns.RaidSetData.sets or {}
    local order = {}
    for i, cls in ipairs(CLASS_ORDER) do order[cls] = i end
    local role = { dps = 1, tank = 2, heal = 3 }
    local out = {}
    for _, rec in ipairs(sets) do out[#out + 1] = rec end
    table.sort(out, function(a, b)
        local ac = order[a.class] or 99
        local bc = order[b.class] or 99
        if ac ~= bc then return ac < bc end
        local ar = role[a.role] or 9
        local br = role[b.role] or 9
        if ar ~= br then return ar < br end
        return (a.id or 0) < (b.id or 0)
    end)
    return out
end

function SL.Current()
    local list = SL.SetList()
    local sel = Tier().lookSel
    for _, rec in ipairs(list) do
        if rec.id == sel then return rec, list end
    end
    local first = list[1]
    if first then Tier().lookSel = first.id end
    return first, list
end

function SL.SetName(rec)
    local fn = C_Item and C_Item.GetItemSetInfo
    if type(fn) == "function" and rec and rec.id then
        local ok, nm = pcall(fn, rec.id)
        if ok and type(nm) == "string" and nm ~= "" then return nm end
    end
    return rec and rec.name or ""
end

function SL.SyncHover()
    for _, r in ipairs(SL.rows) do
        if r:IsShown() then
            local over = r:IsMouseOver()
            local c = r.__ink
            if c then
                if over or r.__sel then
                    r.nm:SetTextColor(1, 1, 1)
                else
                    r.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                end
                if not r.__sel then
                    if over then
                        r.sp:SetTextColor(1, 1, 1)
                    else
                        r.sp:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                    end
                end
            end
        end
    end
end

function SL.PlaceSel(owner)
    local sel = SL.navSel
    if not (sel and owner) then return end
    sel:ClearAllPoints()
    sel:SetPoint("TOPLEFT", owner, "TOPLEFT", 0, 0)
    sel:SetSize(owner:GetWidth(), owner:GetHeight())
    if hui and hui.SetButtonSelected then pcall(hui.SetButtonSelected, sel, true, "tab") end
    sel:Show()
end

function SL.PlaceCellSel(owner)
    local sel = SL.cellSel
    if not (sel and owner) then return end
    if ns.ForeverSkin and ns.ForeverSkin.IsActive() then sel:Hide() return end
    sel:ClearAllPoints()
    sel:SetPoint("TOPLEFT", owner, "TOPLEFT", 0, 0)
    sel:SetSize(owner:GetWidth(), owner:GetHeight())
    if hui and hui.SetButtonSelected then pcall(hui.SetButtonSelected, sel, true, "tab") end
    sel:Show()
end

local function PlaceSetRow(r, native)
    if native then
        local w = SL.ch:GetWidth()
        r:SetPoint("TOPLEFT", SL.ch, "TOPLEFT", 0, -((r.__i - 1) * (SL.ROW_H + SL.ROW_GAP)))
        local room = w - SL.ROW_TEXT_X - SL.ROW_ICON - 6 - SL.PAD - 8 - r.sp:GetStringWidth()
        ns.ForeverSkin.FitLabel(r.nm, room, SL.TEXT_FS, 12)
    elseif r.__setNative then
        r:SetPoint("TOPLEFT", SL.ch, "TOPLEFT", 10, -((r.__i - 1) * (SL.ROW_H + SL.ROW_GAP)))
        local path, size, flags = r.nm:GetFont()
        if size ~= SL.TEXT_FS then r.nm:SetFont(path, SL.TEXT_FS, flags or "") end
        r.nm:SetWidth(0)
    end
    r.__setNative = native
end

if ns.ForeverSkin then
    ns.ForeverSkin.OnChange(function(native)
        if not SL.built then return end
        for _, r in ipairs(SL.rows) do
            if r:IsShown() and r.__setID then
                PlaceSetRow(r, native)
                if not native and r.__sel then SL.PlaceSel(r) end
            end
        end
        for _, c in ipairs(SL.cells or {}) do
            if hui and hui.HuiCardState and c.__huiCard then
                pcall(hui.HuiCardState, c, (native and c.__sel) and "hover" or "norm")
            end
            if not native and c.__sel then SL.PlaceCellSel(c) end
        end
        if native and SL.cellSel then SL.cellSel:Hide() end
        if native and SL.navSel then SL.navSel:Hide() end
    end)
end

function SL.PaintList()
    local native = ns.ForeverSkin and ns.ForeverSkin.IsActive()
    local _, list = SL.Current()
    if list then
        if SL.RegisterSetPieces then pcall(SL.RegisterSetPieces, list) end
        for i = 1, #list do
            local ids = list[i].ids or {}
            for k = 1, #ids do
                if C_Item and type(C_Item.GetItemInfo) == "function" then
                    pcall(C_Item.GetItemInfo, ids[k])
                end
            end
        end
    end
    local innerW = SL.LEFT_W - SL.PAD * 2 - SL.BAR_PAD
    for i, r in ipairs(SL.rows) do
        local rec = list[i]
        if not rec then
            r:Hide()
        else
            r:Show()
            r:SetWidth(innerW)
            r.__setID = rec.id
            local on = (rec.id == Tier().lookSel)
            r.__sel = on
            if ns.ForeverSkin then ns.ForeverSkin.Select(r, on) end
            local cr, cg, cb = ClassColor(rec.class)
            r.__ink = { cr, cg, cb }
            if on then
                if not native then SL.PlaceSel(r) end
                r.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
                r.sp:SetTextColor(1, 1, 1)
            else
                r.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
                r.sp:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
            end
            SetTexture(r.tex, ClassIconPath(rec.class))
            r.nm:SetText(SL.SetName(rec))

            r.sp:SetText(rec.spec or "")
            PlaceSetRow(r, native)
        end
    end
    local n = #list
    local found = false
    for _, r in ipairs(SL.rows) do if r.__sel and r:IsShown() then found = true break end end
    if not found and SL.navSel then SL.navSel:Hide() end
    local h = math.max(10, n * (SL.ROW_H + SL.ROW_GAP) - SL.ROW_GAP)
    SL.ch:SetHeight(h)
    if not SL.hovTicker then
        SL.hovTicker = CreateFrame("Frame")
        local acc = 0
        SL.hovTicker:SetScript("OnUpdate", function(self, dt)
            acc = acc + dt
            if acc < 0.1 then return end
            acc = 0
            if not SL.shown then return end
            SL.SyncHover()
        end)
    end
    SL.sc.__childH = h
    local viewH = SL.sc:GetHeight() or 0
    local maxS = math.max(0, h - viewH)
    local v = SL.sc:GetVerticalScroll()
    if type(v) ~= "number" then v = 0 end
    if v > maxS then SL.sc:SetVerticalScroll(maxS) end
    SL.UpdateBar()
end

function SL.UpdateBar()
    local sc, track, thumb = SL.sc, SL.track, SL.thumb
    if not (sc and track and thumb) then return end
    local viewH = sc:GetHeight()
    local contH = sc.__childH or 0
    if type(viewH) ~= "number" or contH <= viewH + 2 then
        track:Hide()
        thumb:Hide()
        return
    end
    track:Show()
    thumb:Show()
    local trackH = track:GetHeight() or 0
    local th = math.max(24, trackH * viewH / contH)
    thumb:SetHeight(th)
    local frac = 0
    local v = sc:GetVerticalScroll()
    if type(v) == "number" and contH > viewH then frac = v / (contH - viewH) end
    if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -(1 + frac * (trackH - th)))
end

function SL.PaintParts(rec, A)
    local ids = rec.ids or {}
    local group = A.groupOfClass(rec.class)
    local selSlot = SL.SlotOf(rec, A)
    for i, c in ipairs(SL.cells) do
        local id = ids[i]
        if not id then
            c:Hide()
        else
            c:Show()
            c.__itemID = id
            c.__slot = i
            SetTexture(c.tex, IconOf(id))
            local inv = nil
            if C_Item and C_Item.GetItemInfoInstant then
                local ok, _, _, _, iv = pcall(C_Item.GetItemInfoInstant, id)
                if ok then inv = iv end
            end
            c.nm:SetText(SLOT_TEXT[inv] or L["部位"])
            if c.st then c.st:SetText("") end
            local selID = Tier().lookItem
            local on = (selID == id)
            c.__sel = on
            if hui and hui.HuiCardState and c.__huiCard then
                local st = (on and ns.ForeverSkin and ns.ForeverSkin.IsActive()) and "hover" or "norm"
                pcall(hui.HuiCardState, c, st)
            end
            if on then SL.PlaceCellSel(c) end
        end
    end
end

SL.NAME_CACHE = {}

function SL.ItemNameOf(id)
    if not id then return nil end
    local cached = SL.NAME_CACHE[id]
    if cached then return cached end

    local ci = C_Item and C_Item.GetItemInfo
    if type(ci) == "function" then
        local ok, nm = pcall(ci, id)
        if ok and type(nm) == "string" and nm ~= "" then
            local plain = nm:match("%[(.-)%]")
            plain = plain or nm
            SL.NAME_CACHE[id] = plain
            return plain
        end
    end

    local fb = SL.NameFallback(id)
    if fb then
        SL.NAME_CACHE[id] = fb
        return fb
    end

    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, id)
        SL.RequestRepaint()
    end
    return nil
end

function SL.RequestRepaint()
    if SL.__repaintQueued then return end
    SL.__repaintQueued = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.2, function()
            SL.__repaintQueued = nil
            if SL.shown and SL.Paint then pcall(SL.Paint) end
        end)
    else
        SL.__repaintQueued = nil
    end
end

SL.TOKEN_NAME = {
    [279024] = "守望者的腐化胸甲", [279028] = "守望者的腐化肩铠", [279031] = "守望者的腐化头盔",
    [279034] = "守望者的腐化手套", [279037] = "守望者的腐化腿甲", [279040] = "守望者的腐化鞋子",
    [279025] = "哨兵的腐化胸甲", [279029] = "哨兵的腐化肩铠", [279032] = "哨兵的腐化头盔",
    [279035] = "哨兵的腐化手套", [279038] = "哨兵的腐化腿甲", [279041] = "哨兵的腐化鞋子",
    [279026] = "先驱的腐化胸甲", [279030] = "先驱的腐化肩铠", [279033] = "先驱的腐化头盔",
    [279036] = "先驱的腐化手套", [279039] = "先驱的腐化腿甲", [279042] = "先驱的腐化鞋子",
}

SL.NAME_FIX = {
    [285808] = "黑手之眼",
    [285868] = "达基萨斯之眼",
    [285872] = "大十字军斗篷",
    [285873] = "瑞文戴尔破碎肩甲",
}

SL.SETPIECE_NAME = {}

function SL.RegisterSetPieces(sets)
    return
end

function SL.NameFallback(iid)
    local fix = SL.NAME_FIX[iid]
    if fix then return fix end
    local A = ns.T1Access
    if A and A.tokens and A.tokens[iid] and SL.TOKEN_NAME then
        return SL.TOKEN_NAME[iid]
    end
    local sp = SL.SETPIECE_NAME[iid]
    if sp then return sp end
    return nil
end

function SL.MakeItemCard(parent, kind)
    local r = CreateFrame(kind or "Button", nil, parent, "BackdropTemplate")
    r:SetSize(100, SL.ITEM_H)
    if hui and hui.HuiCardFX then pcall(hui.HuiCardFX, r, 6, 2) end
    if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then pcall(ns.ForeverSkin.WardrobeCard, r) end
    r:EnableMouse(true)

    local icon = r:CreateTexture(nil, "ARTWORK")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if hui and hui.RoundIcon then hui.RoundIcon(icon) end
    icon:SetSize(32, 32)
    icon:SetPoint("LEFT", r, "LEFT", 6, 0)
    r.icon = icon

    local nm = MakeFS(r, SL.TEXT_FS, C_TEXT, "LEFT")
    nm:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -6)
    nm:SetWordWrap(false)
    r.nm = nm

    local sub = MakeFS(r, SL.TEXT_FS, C_GREY, "LEFT")
    sub:SetPoint("TOPLEFT", r, "TOPLEFT", 46, -26)
    sub:SetWordWrap(false)
    r.sub = sub

    local badge = MakeFS(r, SL.TEXT_FS, C_GREY, "RIGHT")
    badge:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -26)
    badge:SetWordWrap(false)
    r.badge = badge

    r:SetScript("OnEnter", function(self)
        if hui and hui.HuiCardFX then
            if hui.HuiCardState then pcall(hui.HuiCardState, self, "hover") end
        end
        local iid = self.__it
        if iid then
            if DG and DG.ShowItemTip then
                pcall(DG.ShowItemTip, self, { iid })
            else
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(iid)
                GameTooltip:Show()
            end
        end
    end)
    r:SetScript("OnLeave", function(self)
        if hui and hui.HuiCardState then pcall(hui.HuiCardState, self, "norm") end
        GameTooltip:Hide()
    end)
    r:SetScript("OnClick", function(self, button)
        if self.__it and DG and DG.ItemShiftClick then pcall(DG.ItemShiftClick, self, button) end
    end)
    return r
end

function SL.SlotOf(rec, A)
    local ids = rec.ids or {}
    local sel = Tier().lookItem
    for i = 1, #ids do
        if ids[i] == sel and A.SLOTS[i] then return A.SLOTS[i], ids[i] end
    end
    local idx = Tier().lookSlot
    if idx and A.SLOTS[idx] and ids[idx] then return A.SLOTS[idx], ids[idx] end
    return A.SLOTS[1], ids[1]
end

function SL.PaintQuest(rec, A)
    local group = A.groupOfClass(rec.class)
    local slot, itemID = SL.SlotOf(rec, A)
    local tid, tokRec = A.tokenOfSlot(slot, group)
    local q, qid = A.questOfSlot(slot, group)
    local npc = A.npc

    local SLOT_CN = { head = "头部", shoulder = "肩部", chest = "胸甲",
                      hand = "手部", legs = "腿部", feet = "靴子" }

    if q then
        SL.qt:SetText(q.name or L["未知"])
        SL.qm:SetText(format("#%d · %s", qid, q.dungeon or ""))
    else
        SL.qt:SetText(format("%s · %s", SLOT_CN[slot] or slot, L["获取方式未知"]))
        SL.qm:SetText("")
    end

    if npc then
        SL.npcName:SetText(npc.name or "")
        local ax = npc.anchor or {}
        SL.npcLoc:SetText(format("%s %.1f, %.1f", npc.zoneName or "", ax[1] or 0, ax[2] or 0))
        SL.__npc = npc
    else
        SL.npcName:SetText(L["未知"])
        SL.npcLoc:SetText("")
        SL.__npc = nil
    end

    local function fillCard(r, iid, label, subTxt)
        r.__it = iid
        r.icon:SetTexture(IconOf(iid))
        local nm = SL.ItemNameOf(iid) or SL.NameFallback(iid)
        r.nm:SetText(nm or format("#%d", iid))
        r.nm:SetWidth(SL.RIGHT_W - SL.PAD * 2 - 54)
        local sub = subTxt or ""
        r.sub:SetText(sub)
        r.badge:SetText(label or "")
        r:Show()
    end

    local groups = A.groupOfClass(rec.class)
    local tokID = A.tokenOfSlot(slot, groups)

    local oi = 0
    for _, c in ipairs(SL.objCards) do c:Hide() end

    local goals = (q and q.goalList) or nil
    local oi = 0

    if tokID then
        oi = oi + 1
        local c = SL.objCards[oi]
        if c then
            fillCard(c, tokID, L["目标"], tokRec and tokRec.drop or "")
        end
    end
    if goals then
        for i = 1, #goals do
            oi = oi + 1
            local c = SL.objCards[oi]
            if c then
                fillCard(c, goals[i].iid, L["目标"], goals[i].sub or "")
            end
        end
    end
    for i = oi + 1, #SL.objCards do SL.objCards[i]:Hide() end

    SL.rewCard:Hide()
    if itemID then
        local slotName = SL.SLOT_CN and SL.SLOT_CN[slot] or ""
        fillCard(SL.rewCard, itemID, L["奖励"], slotName)
    end

    local qtitle = nil
    if C_QuestLog and C_QuestLog.GetTitleForQuestID and q then
        local ok, t = pcall(C_QuestLog.GetTitleForQuestID, q.id)
        if ok and type(t) == "string" and t ~= "" then qtitle = t end
    end
    local descTxt = q and q.desc
    if not descTxt then
        descTxt = format("%s：前往 %s 收集目标物品，交予海加尔山的 %s。",
            qtitle or (q and q.name) or "", (q and q.dungeon) or "", npc and npc.name or "")
    end
    SL.desc:SetText(descTxt)

end

function SL.Paint()
    if not SL.built or not SL.shown then return end
    if not (SL.page and SL.page:IsVisible()) then
        SL.shown = false
        return
    end
    local A = ns.T1Access
    if not A then return end
    SL.PaintList()
    local rec = SL.Current()
    if not rec then
        SL.host:Hide()
        return
    end
    SL.host:Show()
    SL.__rec = rec
    SL.PaintParts(rec, A)
    SL.PaintQuest(rec, A)
end

function SL.LocOf(npc)
    if not npc then return nil end
    local ax = npc.anchor or {}
    local x, y = ax[1], ax[2]
    if not x or not y then return nil end
    return { npc.uiMapId or 2482, x, y, npc.zoneName or "" }
end

function SL.LookAt()
    local npc = SL.__npc
    if not npc then return end
    local loc = SL.LocOf(npc)
    if not loc then return end
    if DG and DG.MarkNPC then
        DG.MarkNPC(npc.id, loc)
    end
end

function SL.Hide()
    if not SL.built then return end
    SL.shown = false
    if SL.host then SL.host:Hide() end
    if SL.listCard then SL.listCard:Hide() end
end

function SL.Show(page)
    if not SL.built then
        local pg = page or TT.page
        if not pg then return end
        SL.Build(pg)
    end
    SL.shown = true
    if SL.listCard then SL.listCard:Show() end
    SL.host:Show()
    SL.Paint()
end
