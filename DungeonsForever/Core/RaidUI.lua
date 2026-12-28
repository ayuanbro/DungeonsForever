local _, ns = ...

local format = string.format
local floor = math.floor
local L = ns.L
local skin = ns.ForeverSkin

local Host = ns.ProfHost
if not Host then return end

local MakeFS = Host.MakeFS
local NewButton = Host.NewButton
local MakeOutline, SetOutline, SetButtonSelected = Host.MakeOutline, Host.SetOutline, Host.SetButtonSelected
local Unpack = Host.Unpack
local C_GOLD, C_GREY = Host.C_GOLD, Host.C_GREY
local C_DIM, C_WHITE, C_TEXT = Host.C_DIM, Host.C_WHITE, Host.C_TEXT
local C_GREEN = Host.C_GREEN
local PAGE_INSET = Host.PAGE_INSET
local CONTENT_W = Host.CONTENT_W

local RU = {}
ns.RaidModule = RU

RU.X = PAGE_INSET
RU.W = CONTENT_W - 2 * PAGE_INSET
RU.CARD_TOP = 8
RU.LIST_Y = 16
RU.CARD_BOTTOM = PAGE_INSET

RU.GRID_PAD = 8
RU.GRID_X = 0
RU.LS_LABEL_H = 26
RU.LS_COLS = 2
RU.LS_COL_H = 145
RU.LS_GAP = 8
RU.LS_COL_W = math.floor((RU.W - 2 * RU.GRID_PAD - (RU.LS_COLS - 1) * RU.LS_GAP) / RU.LS_COLS)

RU.CN_SHIFT = 1

RU.DATA = {
    updated = "2026-09-24",
    unlockAt = 1796850000,
    firstOpen = { y = 2026, m = 12, d = 9 },
    raids = {
        { name = "深穴", size = 10, first = true },
        { name = "海加尔峰", size = 20, zone = "海加尔山", first = true },
        { name = "奥妮克希亚的巢穴", size = 40, zone = "尘泥沼泽", first = true, entry = true },
        { size = 10, date = "2027 春季" },
        { size = 20, date = "2027 春季" },
        { name = "经典团本重制", date = "2027 夏季" },
        { date = "2027 夏季" },
    },
    rules = {
        { "单一难度", "团本不分普通 / 英雄 / 史诗，只有一档" },
        { "固定人数", "10 / 20 / 40 人三档，没有弹性人数" },
        { "无随机团本", "需自行组队，再跑本到团本门口" },
        { "等级上限 60", "后续团本横向铺开，不抬等级上限" },
        { "套装跨团本", "新职业套装件分散在不同团本里" },
        { "禁止 GDKP", "官方明确不支持金币分配团" },
    },
}

RU.DETAILS = {
    ["奥妮克希亚的巢穴"] = {
        id = "onyxias_lair",
        nameEn = "Onyxia's Lair",
        levelMin = 60,
        levelMax = 60,
        zone = "尘泥沼泽",
        bosses = { "奥妮克希亚" },
    },
    ["深穴"] = {
        id = "barrow_deeps",
        nameEn = "Barrow Deeps",
        levelMin = 60,
        levelMax = 60,
        zone = "冬泉谷 / 海加尔山",
        bosses = { "寒嚎", "恐网者卡利斯", "阿梅斯拉克斯", "拉弗斯与达莉莎", "长者纠爪", "悲伤之井", "德利纳尔·歌木", "索尼娅·暗影之谷", "翁布里诺斯" },
    },
    ["海加尔峰"] = {
        id = "hyjal_summit",
        nameEn = "Hyjal Summit",
        levelMin = 60,
        levelMax = 60,
        zone = "海加尔山",
        bosses = { "班达拉尔", "迷时军团", "老暮暗潜伏者", "鬼影缠身的卡斯里斯", "长者敏德雷尔", "荆棘议会", "荒野之王", "腐朽古树", "希尔维斯翠丝·暮歌", "深渊者加拉里斯", "阿娜拉·寒风", "追踪者静风", "缚梦者尼苏斯" },
    },
}

if ns.MapWorldModule and ns.MapWorldModule.ResetEntryIndex then pcall(ns.MapWorldModule.ResetEntryIndex) end

local function DB()
    local db = ns.DB()
    db.raid = db.raid or {}
    return db.raid
end

local function SizeColor(n)
    if n == 10 then return 0.42, 0.66, 0.86 end
    if n == 20 then return 0.52, 0.77, 0.55 end
    if n == 40 then return 0.91, 0.65, 0.29 end
    return 0.40, 0.40, 0.40
end

local function SizeText(n)
    if type(n) == "number" then return format("%d%s", n, L["人"]) end
    return L["未公布"]
end

local function IsCnClient()
    return type(DF_Locale) == "function" and DF_Locale() == "zhCN"
end

function RU.DayShift(cn)
    if cn == nil then cn = IsCnClient() end
    return cn and RU.CN_SHIFT or 0
end

function RU.UnlockAt(shift)
    return RU.DATA.unlockAt + RU.DayShift(shift) * 86400
end

function RU.FirstOpenText(shift)
    local f = RU.DATA.firstOpen
    return format(L["%d 年 %d 月 %d 日"], f.y, f.m, f.d + RU.DayShift(shift))
end

function RU.PickClock(env)
    if type(env) ~= "table" then return nil end
    if type(env.time) == "function" then return env.time end
    if type(env.serverTime) == "function" then return env.serverTime end
    if type(env.os) == "table" and type(env.os.time) == "function" then
        return env.os.time
    end
    return nil
end

local Clock = RU.PickClock({ time = _G.time,
                             serverTime = _G.GetServerTime,
                             os = _G.os })

function RU.NowSec()
    if Clock then return Clock() end
    return nil
end

function RU.CountdownText(nowSec, shift)
    local now = nowSec or RU.NowSec()
    local target = RU.UnlockAt(shift)
    if type(now) ~= "number" or type(target) ~= "number" then return "" end
    local remain = target - now
    if remain <= 0 then return L["已开启"] end
    local d = floor(remain / 86400)
    local h = floor(remain % 86400 / 3600)
    local m = floor(remain % 3600 / 60)
    return format(L["距首批开放还有 %d 天 %d 小时 %d 分"], d, h, m)
end

local function BuildTiers()
    local big, small = {}, {}
    for _, rec in ipairs(RU.DATA.raids) do
        if rec.first then big[#big + 1] = rec else small[#small + 1] = rec end
    end
    return big, small
end

local function CardEdge(c, r, g, b, a)
    if skin then skin.Refresh(c) end
    a = a or 1
    if c.__rborder then
        for _, t in ipairs(c.__rborder) do
            t:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b))
            t:SetAlpha(a)
        end
    else
        c:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(r, g, b, a))
    end
end

function RU.LayoutCards(list, w, h, y0)
    local perRow = math.max(1, floor((RU.W + RU.LS_GAP) / (w + RU.LS_GAP)))
    local out, col, row = {}, 0, 0
    for i = 1, #list do
        if col >= perRow then
            col, row = 0, row + 1
        end
        out[i] = {
            x = RU.GRID_X + col * (w + RU.LS_GAP),
            y = -(y0 + row * (h + RU.LS_GAP)),
        }
        col = col + 1
    end
    out.rows = row + 1
    out.bottom = y0 + row * (h + RU.LS_GAP) + h
    return out
end

function RU.NewCard(page)
    local c = CreateFrame("Button", nil, page, "BackdropTemplate")
    c:EnableMouse(true)
    c:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    c:SetBackdropColor(0, 0, 0, 0)
    c:SetBackdropBorderColor(1, 1, 1, 0.10)
    local rounded = false
    local layer = ns.hui and ns.hui.layer
    if ns.hui and ns.hui.BuildRoundedBG and layer then
        ns.hui.BuildRoundedBG(c, 6, layer.L2, "both", false)
        c:SetBackdropBorderColor(0, 0, 0, 0)
        if ns.hui.BuildRoundBorder then
            c.__rborder = ns.hui.BuildRoundBorder(c, 6, ns.hui.CARD_BORDER, c, "OVERLAY", "both", 1)
        end
        rounded = true
    end
    c.bg = c:CreateTexture(nil, "BACKGROUND")
    c.bg:SetAllPoints(c)
    c.bg:SetColorTexture(0, 0, 0, 0.35)
    c.bg:SetShown(not rounded)
    c.art = c:CreateTexture(nil, "BACKGROUND", nil, 2)
    c.art:SetAllPoints(c)
    c.art:Hide()
    if rounded and ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(c.art) end
    c.dim = c:CreateTexture(nil, "ARTWORK")
    c.dim:SetAllPoints(c)
    c.dim:SetColorTexture(0, 0, 0, 0.38)
    c.dim:Hide()
    c.name = MakeFS(c, 16, C_WHITE, "LEFT")
    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -30)
    c.size = MakeFS(c, 14, C_GREY, "RIGHT")
    c.size:SetPoint("TOPRIGHT", c, "TOPRIGHT", -20, -32)
    c.boss = MakeFS(c, 14, C_GREY, "LEFT")
    c.boss:SetPoint("TOPLEFT", c, "TOPLEFT", 20, -54)
    c.prog = MakeFS(c, 14, C_GOLD, "LEFT")
    c.prog:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 20, 18)
    c.prog:Hide()
    c.__hovOn = false
    if skin then
        skin.Register(c,"poster",{legacyCard=true})
        skin.Suppress(c,c.__rborder)
    end
    c:SetScript("OnEnter", function(self)
        self.__hovOn = true
        CardEdge(self, 1, 1, 1, 0.9)
        if self.rec and RU.DETAILS[self.rec.name] then
            GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
            GameTooltip:ClearLines()
            GameTooltip:SetText(L["点击查看详情"])
            GameTooltip:Show()
        end
    end)
    c:SetScript("OnLeave", function(self)
        self.__hovOn = false
        local e = self.__edge
        if e then CardEdge(self, e[1], e[2], e[3], e[4])
        elseif skin then skin.Refresh(self) end
        GameTooltip:Hide()
    end)
    c:SetScript("OnClick", function(self)
        if self.rec and RU.DETAILS[self.rec.name] then RU.OpenDetail(self.rec.name) end
    end)
    return c
end

local function PaintRaidName(c)
    local native = skin and skin.IsActive()
    local color = c.rec.first and (native and ns.hui.ACCENT or C_WHITE) or (native and C_TEXT or C_DIM)
    c.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(color)))
    if skin then c.boss:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(native and C_TEXT or C_GREY))) end
end

if skin then
    skin.OnChange(function()
        if not RU.cards then return end
        for _, card in ipairs(RU.cards) do
            if card.rec then PaintRaidName(card) end
        end
    end)
end

function RU.PaintCard(c, rec, ec, ea)
    c.rec = rec
    c.__upcoming = not rec.first
    local det = RU.DETAILS[rec.name]
    c.name:SetText(rec.name or L["未定名团本"])
    PaintRaidName(c)
    c.size:SetText(SizeText(rec.size))
    local cr, cg, cb = SizeColor(rec.size)
    c.size:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
    local nBoss = det and det.bosses and #det.bosses or nil
    c.boss:SetText(nBoss and (nBoss .. " " .. L["个首领"]) or L["首领数量未知"])
    local killed, total = 0, 0
    if det and det.id and ns.RaidLockout and type(ns.RaidLockout.Progress) == "function" then
        local ok, a, b = pcall(ns.RaidLockout.Progress, det.id)
        if ok then
            killed = tonumber(a) or 0
            total = tonumber(b) or 0
        end
    end
    if total > 0 then
        c.prog:SetText(format(L["本周进度：%d/%d"], killed, total))
        c.prog:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(killed >= total and C_GREEN or C_GOLD)))
        c.prog:Show()
    else
        c.prog:SetText("")
        c.prog:Hide()
    end
    c.__edge = { ec[1], ec[2], ec[3], ea or 0.7 }
    if c.IsMouseOver and c:IsMouseOver() then
        c.__hovOn = true
        CardEdge(c, 1, 1, 1, 0.9)
    else
        c.__hovOn = false
        CardEdge(c, ec[1], ec[2], ec[3], ea or 0.7)
    end
    local art, coord
    if det and ns.DungeonUI and ns.DungeonUI.CardArtFor then
        art, coord = ns.DungeonUI.CardArtFor({ id = det.id })
    end
    if art then
        c.art:SetTexture(art)
        if coord then c.art:SetTexCoord(coord[1], coord[2], coord[3], coord[4])
        else c.art:SetTexCoord(0, 1, 0, 1) end
        c.art:SetShown(true)
        c.dim:SetShown(true)
        c.bg:SetAlpha(0)
    else
        c.art:SetShown(false)
        c.dim:SetShown(false)
        c.bg:SetAlpha(1)
    end
    c:SetShown(true)
end

RU.TAB_H, RU.TAB_W = 24, 76
RU.SET_PAD      = 14
RU.SET_ICON     = 24
RU.SET_HEAD_Y   = 14
RU.SET_BODY_Y   = 46
RU.SET_SUB_GAP  = 12
RU.SET_LABEL_W  = 34
RU.SET_TEXT_X   = 16 + RU.SET_LABEL_W + 8
RU.SET_BADGE_W, RU.SET_BADGE_H = 46, 20
RU.SET_CHIP_H   = RU.TAB_H
RU.SET_CHIP_W   = RU.TAB_W
RU.SET_CHIP_GAP = 8
RU.SET_CHIP_FS  = 14
RU.SET_RADIUS   = 6
RU.SET_BATCH_Y  = 90
RU.SET_TOP      = 124
RU.SET_SEC_H    = 26
RU.SET_DD_W     = 128
RU.SET_DD_H     = RU.TAB_H
RU.SET_LINE_H   = 18
RU.SET_LIST_W   = 252
RU.SET_LIST_GAP = 12
RU.SET_DETAIL_W = RU.W - RU.SET_LIST_W - RU.SET_LIST_GAP
RU.SET_ROW_H    = 30
RU.SET_ROW_ICON = 20
RU.SET_TEXT_W   = RU.SET_DETAIL_W - RU.SET_TEXT_X - 16
RU.SET_BONUS_ROWS = 6
RU.SET_PIECE_H    = 44
RU.SET_PIECE_ICON = 32
RU.SET_PIECE_TX   = 6 + RU.SET_PIECE_ICON + 5
RU.SET_PIECE_NAME_R = 7
RU.SET_PIECE_COLS = 2
RU.SET_PIECE_GAP  = 8
RU.SET_PIECE_W    = floor((RU.SET_DETAIL_W - 32 - RU.SET_PIECE_GAP) / RU.SET_PIECE_COLS)
RU.SET_PIECE_MAX  = 9

local SET_ICON_DIR = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\CLASS\\ClassIcon_"
local SET_ICON_FILE = {
    WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue",
    PRIEST = "Priest", SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
}
local SET_CHIPS = { "ALL", "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
                    "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local SET_ROLE_LABEL = { dps = L["输出"], tank = L["坦克"], heal = L["治疗"] }
local SET_ROLE_COLOR = { dps = { 0.95, 0.45, 0.40 },
                         tank = { 0.45, 0.65, 1.00 },
                         heal = { 0.45, 0.95, 0.60 } }
local SET_BATCH_ALL = "ALL"
local SET_BATCH_EXCL = "exclusive"
local SET_WAIT_LABEL = L["效果未揭示"]
local SET_IDS_LABEL  = L["部件编号"]
local SET_SEC_OPEN   = L["效果已公开"]
local SET_SEC_HIDDEN = L["效果未揭示"]

local function Utf8Len(s)
    local n = 0
    for i = 1, #s do
        local b = s:byte(i)
        if b and (b < 0x80 or b >= 0xC0) then n = n + 1 end
    end
    return n
end

local function TextW(fs, text)
    local w = fs and fs.GetStringWidth and fs:GetStringWidth()
    if type(w) == "number" and w > 0 then return w end
    return Utf8Len(text) * 11
end

local function ClassNameOf(cls)
    local n = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls]
    return n or cls
end

local function ClassColorOf(cls)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then return c.r, c.g, c.b end
    return 0.70, 0.70, 0.70
end

local function MyClass()
    if type(UnitClass) == "function" then
        local _, cls = UnitClass("player")
        if cls and SET_ICON_FILE[cls] then return cls end
    end
    return "ALL"
end

local function SetsData()
    return ns.RaidSetData
end

local function BatchList(data)
    data = data or SetsData()
    if not data then return {} end
    if data.batches and #data.batches > 0 then return data.batches end
    local order, seen = {}, {}
    for _, rec in ipairs(data.sets or {}) do
        local b = rec.batch or "t1"
        if not seen[b] then
            seen[b] = { key = b, label = b, count = 0, revealed = true }
            order[#order + 1] = seen[b]
        end
        seen[b].count = seen[b].count + 1
    end
    return order
end

local function CurBatch()
    local b = DB().setBatch
    if type(b) ~= "string" then b = SET_BATCH_ALL end
    if b ~= SET_BATCH_ALL then
        local ok = false
        for _, bt in ipairs(BatchList()) do
            if bt.key == b then ok = true break end
        end
        if not ok then b = SET_BATCH_ALL end
    end
    return b
end

local function CurFilter()
    local f = DB().setFilter
    if type(f) ~= "string" then
        f = MyClass()
        DB().setFilter = f
    end
    if f ~= "ALL" and not SET_ICON_FILE[f] then f = "ALL" end
    return f
end

local function FSHeight(fs, fallback)
    local h = fs and fs.GetStringHeight and fs:GetStringHeight()
    if type(h) ~= "number" or h <= 0 then return fallback or 14 end
    return h
end

local function SetsClassCount(data)
    local seen, n = {}, 0
    for _, rec in ipairs((data and data.sets) or {}) do
        if rec.class and not seen[rec.class] then
            seen[rec.class] = true
            n = n + 1
        end
    end
    return n
end

function RU.NewSetRow(parent)
    local bt = NewButton(parent, "", RU.SET_LIST_W, RU.SET_ROW_H, 14)
    if skin then skin.Register(bt, "nav") end
    SetButtonSelected(bt, false)
    local it = bt:CreateTexture(nil, "ARTWORK")
    it:SetSize(RU.SET_ROW_ICON, RU.SET_ROW_ICON)
    it:SetPoint("LEFT", bt, "LEFT", 6, 0)
    it:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(it) end
    local fs = bt:GetFontString()
    fs:ClearAllPoints()
    fs:SetPoint("LEFT", it, "RIGHT", 6, 0)
    fs:SetJustifyH("LEFT")
    local count = MakeFS(bt, 14, C_GREY, "RIGHT")
    count:SetPoint("RIGHT", bt, "RIGHT", -8, 0)
    bt.iconTex = it
    bt.countFs = count
    bt:SetScript("OnClick", function(self)
        if self.rec then RU.SelectSet(self.rec.name) end
    end)
    return bt
end

function RU.NewPieceCard(parent)
    local f = CreateFrame("Button", nil, parent)
    f:SetSize(RU.SET_PIECE_W, RU.SET_PIECE_H)
    local layer = ns.hui and ns.hui.layer
    if ns.hui and ns.hui.BuildRoundedBG and layer then
        local base, border = ns.hui.BuildRoundedBG(f, 4, layer.L3, "both", true, 1)
        if skin then skin.Card(f,base,border) end
    else
        f.edge = f:CreateTexture(nil, "BACKGROUND")
        f.edge:SetAllPoints(f)
        f.edge:SetColorTexture(1, 1, 1, 0.10)
        f.bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
        f.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
        f.bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
        f.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
    end
    local it = f:CreateTexture(nil, "ARTWORK")
    it:SetSize(RU.SET_PIECE_ICON, RU.SET_PIECE_ICON)
    it:SetPoint("LEFT", f, "LEFT", 6, 0)
    it:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(it) end
    f.iconTex = it
    f.name = MakeFS(f, 14, C_TEXT, "LEFT")
    f.name:SetPoint("TOPLEFT", f, "TOPLEFT", RU.SET_PIECE_TX, -6)
    f.name:SetWidth(RU.SET_PIECE_W - RU.SET_PIECE_TX - RU.SET_PIECE_NAME_R)
    f.name:SetWordWrap(false)
    f.meta = MakeFS(f, 12, C_GREY, "LEFT")
    f.meta:SetPoint("TOPLEFT", f, "TOPLEFT", RU.SET_PIECE_TX, -26)
    f.meta:SetWordWrap(false)
    f.hover = f:CreateTexture(nil, "OVERLAY")
    f.hover:SetAllPoints(f)
    f.hover:SetColorTexture(1, 1, 1, 0.06)
    f.hover:Hide()
    f:EnableMouse(true)
    f:SetScript("OnEnter", function(self)
        self.hover:Show()
        if self.__id and Host.DG and Host.DG.ShowItemTip then
            Host.DG.ShowItemTip(self, { self.__id })
        end
    end)
    f:SetScript("OnLeave", function(self)
        self.hover:Hide()
        GameTooltip:Hide()
    end)
    f:SetScript("OnClick", function(self, button)
        if Host.DG and Host.DG.ItemShiftClick then Host.DG.ItemShiftClick(self, button) end
    end)
    if skin then skin.CardMouse(f,f.hover) end
    return f
end

function RU.NewSetDetail(parent)
    local d = CreateFrame("Frame", nil, parent)
    local layer = ns.hui and ns.hui.layer
    if ns.hui and ns.hui.BuildRoundedBG and layer then
        local base, border = ns.hui.BuildRoundedBG(d, RU.SET_RADIUS, layer.L2, "both", true, 1)
        if skin then skin.Card(d,base,border,nil,true) end
    else
        d.edge = d:CreateTexture(nil, "BACKGROUND")
        d.edge:SetAllPoints(d)
        d.edge:SetColorTexture(1, 1, 1, 0.10)
        d.bg = d:CreateTexture(nil, "BACKGROUND", nil, 1)
        d.bg:SetPoint("TOPLEFT", d, "TOPLEFT", 1, -1)
        d.bg:SetPoint("BOTTOMRIGHT", d, "BOTTOMRIGHT", -1, 1)
        d.bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x16 / 255, 0x1A / 255, 0x22 / 255, 1))
    end

    local ih = CreateFrame("Frame", nil, d)
    ih:SetSize(RU.SET_ICON, RU.SET_ICON)
    ih:SetPoint("TOPLEFT", d, "TOPLEFT", 16, -RU.SET_HEAD_Y)
    local it = ih:CreateTexture(nil, "ARTWORK")
    it:SetAllPoints(ih)
    it:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(it) end
    d.iconTex = it

    d.name = MakeFS(d, 16, C_WHITE, "LEFT")
    d.name:SetPoint("TOPLEFT", d, "TOPLEFT", 48, -(RU.SET_HEAD_Y + 1))
    if skin then skin.Register(d.name, "title") end
    d.badgeBG = d:CreateTexture(nil, "ARTWORK")
    d.badgeBG:SetSize(RU.SET_BADGE_W, RU.SET_BADGE_H)
    d.badgeBG:SetPoint("TOPRIGHT", d, "TOPRIGHT", -16, -(RU.SET_HEAD_Y + 3))
    d.badge = MakeFS(d, 14, C_TEXT, "CENTER")
    d.badge:SetPoint("CENTER", d.badgeBG, "CENTER", 0, 0)

    d.sub = MakeFS(d, 14, C_GREY, "LEFT")
    d.sub:SetPoint("LEFT", d.name, "RIGHT", RU.SET_SUB_GAP, 0)

    d.labels, d.texts = {}, {}
    for i = 1, RU.SET_BONUS_ROWS do
        d.labels[i] = MakeFS(d, 14, C_GOLD, "LEFT")
        d.texts[i] = MakeFS(d, 14, C_TEXT, "LEFT")
        d.texts[i]:SetWidth(RU.SET_TEXT_W)
        d.texts[i]:SetWordWrap(true)
    end

    d.idsLabel = MakeFS(d, 14, C_GOLD, "LEFT")
    d.idsLabel:Hide()
    d.pieces = {}
    for i = 1, RU.SET_PIECE_MAX do
        d.pieces[i] = RU.NewPieceCard(d)
        d.pieces[i]:Hide()
    end
    return d
end

local function SetIconForRec(tex, rec)
    local file = SET_ICON_FILE[rec.class]
    if file then
        tex:SetTexture(SET_ICON_DIR .. file)
    else
        local ids = rec.ids or {}
        local t = Host.FALLBACK_ICON
        if ids[1] and Host.DG and Host.DG.ItemIcon then t = Host.DG.ItemIcon(ids[1]) end
        tex:SetTexture(t)
    end
    tex:SetAlpha(1)
    if ns.hui and ns.hui.SetIconRing then ns.hui.SetIconRing(tex, nil) end
end

function RU.PaintSetRow(row, rec)
    local revealed = (rec.revealed ~= false)
    SetIconForRec(row.iconTex, rec)
    local fs = row:GetFontString()
    fs:SetText(rec.name or "")
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(revealed and C_TEXT or C_DIM)))
    row.countFs:SetText(format("%d", #(rec.ids or {})))
end

function RU.PaintPieceCard(f, id)
    f.__id = id
    local nm, ok
    if Host.DG and Host.DG.ItemName then nm, ok = Host.DG.ItemName(id) end
    local txt = (ok and nm) or format(L["物品 #%d"], id or 0)
    if Host.DG and Host.DG.FitText then
        txt = Host.DG.FitText(txt, 14,
            RU.SET_PIECE_W - RU.SET_PIECE_TX - RU.SET_PIECE_NAME_R)
    end
    f.name:SetText(txt)
    f.meta:SetText("")
    if ok then
        if Host.DG.QColor and Host.DG.QualOf then
            local qr, qg, qb = Host.DG.QColor(Host.DG.QualOf(id))
            if qr then f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb)) end
        end
        if Host.DG and Host.DG.ItemMeta then
            local meta = Host.DG.ItemMeta(id)
            if type(meta) == "string" and meta ~= "" then f.meta:SetText(meta) end
        end
    else
        f.name:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
        if Host.DG and Host.DG.RequestItem then Host.DG.RequestItem(id) end
    end
    local tex = Host.FALLBACK_ICON
    if Host.DG and Host.DG.ItemIcon then tex = Host.DG.ItemIcon(id) end
    f.iconTex:SetTexture(tex)
    if ns.hui and ns.hui.SetIconRing then
        local pq = (Host.DG and Host.DG.QualOf) and Host.DG.QualOf(id) or nil
        ns.hui.SetIconRing(f.iconTex, pq and { ns.hui.QColor(pq) } or nil)
    end
end

function RU.OnItemData(itemID)
    local d = RU.setDetail
    if not (d and d:IsShown()) then return end
    for i = 1, RU.SET_PIECE_MAX do
        local f = d.pieces[i]
        if f and f.__id == itemID and f:IsShown() then RU.PaintPieceCard(f, itemID) end
    end
end

function RU.PaintSetDetail(rec)
    local d = RU.setDetail
    if not d then return end
    if not rec then d:Hide() return end
    d:Show()
    local revealed = (rec.revealed ~= false)
    d.__rec = rec
    d.__placeholder = not revealed

    SetIconForRec(d.iconTex, rec)

    d.name:SetText(rec.name or "")

    local hasClass = (rec.class ~= nil and rec.class ~= "")
    if revealed and hasClass then
        local role = rec.role or "dps"
        local rc = SET_ROLE_COLOR[role] or SET_ROLE_COLOR.dps
        d.badgeBG:SetColorTexture(_G.DF_NS.VisualComp.RGB(rc[1], rc[2], rc[3], 0.18))
        d.badge:SetText(SET_ROLE_LABEL[role] or L["输出"])
        d.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(rc[1], rc[2], rc[3]))
    else
        d.badgeBG:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.55, 0.52, 0.42, 0.20))
        d.badge:SetText(L["专属"])
        d.badge:SetTextColor(_G.DF_NS.VisualComp.RGB(0.82, 0.76, 0.55))
    end

    if revealed and hasClass then
        d.sub:SetText(format("%s · %s · %s · %d%s",
            ClassNameOf(rec.class), rec.spec or "", rec.armor or "",
            (SetsData() and SetsData().pieces) or 6, L[" 件套"]))
        d.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(Host.C_GREY[1], Host.C_GREY[2], Host.C_GREY[3]))
    elseif revealed then
        d.sub:SetText(format("%d%s", #(rec.ids or {}), L[" 件套"]))
        d.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(Host.C_GREY[1], Host.C_GREY[2], Host.C_GREY[3]))
    else
        d.sub:SetText(format("%s · %s %d",
            SET_WAIT_LABEL, SET_IDS_LABEL, #(rec.ids or {})))
        d.sub:SetTextColor(_G.DF_NS.VisualComp.RGB(Host.C_DIM[1], Host.C_DIM[2], Host.C_DIM[3]))
    end

    local y = RU.SET_BODY_Y
    if not revealed then
        for i = 1, RU.SET_BONUS_ROWS do
            d.labels[i]:Hide()
            d.texts[i]:Hide()
        end
    else
        for i = 1, RU.SET_BONUS_ROWS do
            local n = i + 1
            local txt = rec.bonuses and rec.bonuses[n]
            local lb, fs = d.labels[i], d.texts[i]
            if txt then
                lb:SetText(format("%d%s", n, L["件"]))
                lb:SetTextColor(_G.DF_NS.VisualComp.RGB(Host.C_GOLD[1], Host.C_GOLD[2], Host.C_GOLD[3]))
                lb:SetPoint("TOPLEFT", d, "TOPLEFT", 16, -y)
                lb:Show()
                fs:SetText(txt)
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(0.86, 0.87, 0.88))
                fs:SetPoint("TOPLEFT", d, "TOPLEFT", RU.SET_TEXT_X, -y)
                fs:Show()
                y = y + FSHeight(fs, RU.SET_LINE_H) + 5
            else
                lb:Hide()
                fs:Hide()
            end
            y = y + 4
        end
    end

    d.idsLabel:SetPoint("TOPLEFT", d, "TOPLEFT", 16, -y)
    d.idsLabel:Show()
    y = y + FSHeight(d.idsLabel, RU.SET_LINE_H) + 6
    local ids = rec.ids or {}
    local col, rowY = 0, y
    for i = 1, RU.SET_PIECE_MAX do
        local f = d.pieces[i]
        local id = ids[i]
        if id and id > 0 then
            RU.PaintPieceCard(f, id)
            f:SetPoint("TOPLEFT", d, "TOPLEFT",
                16 + col * (RU.SET_PIECE_W + RU.SET_PIECE_GAP), -rowY)
            f:Show()
            col = col + 1
            if col >= RU.SET_PIECE_COLS then
                col = 0
                rowY = rowY + RU.SET_PIECE_H + RU.SET_PIECE_GAP
            end
        else
            f:Hide()
        end
    end
end

function RU.SelectSet(name)
    if RU.setSelName == name then return end
    RU.setSelName = name
    RU.RenderSets()
    if ns.PlaySound then ns.PlaySound(1) end
end

function RU.SetFilter(key)
    if key == CurFilter() and key ~= "ALL" then key = "ALL" end
    DB().setFilter = key
    RU.RenderSets()
    if ns.PlaySound then ns.PlaySound(1) end
end

function RU.SetBatch(key)
    if type(key) ~= "string" then key = SET_BATCH_ALL end
    if key ~= SET_BATCH_ALL then
        local ok = false
        for _, bt in ipairs(BatchList()) do
            if bt.key == key then ok = true break end
        end
        if not ok then key = SET_BATCH_ALL end
    end
    if key == CurBatch() and key ~= SET_BATCH_ALL then key = SET_BATCH_ALL end
    DB().setBatch = key
    if key == SET_BATCH_EXCL then DB().setFilter = "ALL" end
    RU.RenderSets()
    if ns.PlaySound then ns.PlaySound(1) end
end

function RU.PaintBatchChips()
    local cur = CurBatch()
    for i = 1, #(RU.batchChips or {}) do
        local item = RU.batchChips[i]
        if item and item.bt then
            local sel = (item.key == cur)
            SetButtonSelected(item.bt, sel)
            local fs = item.bt.GetFontString and item.bt:GetFontString()
            if fs then fs:SetAlpha(sel and 1 or 0.82) end
        end
    end
end

function RU.PaintDropButton()
    if not RU.ddBtn then return end
    RU.ddBtn:SetShown(CurBatch() ~= SET_BATCH_EXCL)
    local cur = CurFilter()
    local fs = RU.ddBtn:GetFontString()
    if cur == "ALL" then
        fs:SetText(L["职业："] .. L["全部职业"])
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(C_GREY)))
    else
        fs:SetText(L["职业："] .. ClassNameOf(cur))
        fs:SetTextColor(_G.DF_NS.VisualComp.RGB(ClassColorOf(cur)))
    end
    SetButtonSelected(RU.ddBtn, cur ~= "ALL")
end

function RU.OpenClassMenu(owner)
    local batch, current = CurBatch(), CurFilter()
    local counts = {}
    for _, rec in ipairs((SetsData() and SetsData().sets) or {}) do
        if batch == SET_BATCH_ALL or rec.batch == batch then
            counts[rec.class or ""] = (counts[rec.class or ""] or 0) + 1
        end
    end
    local items = {}
    for _, key in ipairs(SET_CHIPS) do
        local n = (key == "ALL") and 0 or (counts[key] or 0)
        local name = (key == "ALL") and L["全部职业"] or ClassNameOf(key)
        local color
        if key ~= "ALL" then
            local rc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[key]
            if rc then
                color = format("|cFF%02X%02X%02X",
                    floor(rc.r * 255 + 0.5), floor(rc.g * 255 + 0.5), floor(rc.b * 255 + 0.5))
            end
        end
        items[#items + 1] = {
            text = (key ~= "ALL" and n > 0) and format("%s · %d", name, n) or name,
            color = color,
            nativeSelected = current == key,
            func = function() RU.SetFilter(key) end,
        }
    end
    ns.hui.ShowMenu(items, { owner = owner })
end

function RU.PaintChips()
    RU.PaintBatchChips()
    RU.PaintDropButton()
end

function RU.RenderSets()
    if not RU.setRows then return end
    RU.PaintChips()
    local data = SetsData()
    local filter = CurFilter()
    local batch = CurBatch()
    local shown = {}
    for _, rec in ipairs((data and data.sets) or {}) do
        local okB = (batch == SET_BATCH_ALL) or (rec.batch == batch)
        local okC = (filter == "ALL") or (rec.class == filter)
        if okB and okC then shown[#shown + 1] = rec end
    end

    local sel
    for _, rec in ipairs(shown) do
        if rec.name == RU.setSelName then sel = rec break end
    end
    if not sel then
        for _, rec in ipairs(shown) do
            if rec.revealed ~= false then sel = rec break end
        end
        sel = sel or shown[1]
    end

    local segs = { { revealed = true, label = SET_SEC_OPEN },
                   { revealed = false, label = SET_SEC_HIDDEN } }

    local idx, y = 0, 0
    local secI = 0
    for _, seg in ipairs(segs) do
        local list = {}
        for _, rec in ipairs(shown) do
            local rv = (rec.revealed ~= false)
            if rv == seg.revealed then list[#list + 1] = rec end
        end
        if #list > 0 then
            secI = secI + 1
            local lb = RU.secLabels and RU.secLabels[secI]
            if lb then
                lb:SetText(format("%s · %d", seg.label, #list))
                lb:SetTextColor(_G.DF_NS.VisualComp.RGB(Unpack(seg.revealed and C_GOLD or C_TEXT)))
                lb:SetPoint("TOPLEFT", RU.setChild, "TOPLEFT", 2, -y)
                lb:Show()
            end
            y = y + RU.SET_SEC_H
            for _, rec in ipairs(list) do
                idx = idx + 1
                local row = RU.setRows[idx]
                if row then
                    RU.PaintSetRow(row, rec)
                    row.rec = rec
                    row:SetWidth(RU.SET_LIST_W)
                    row:SetPoint("TOPLEFT", RU.setChild, "TOPLEFT", 0, -y)
                    SetButtonSelected(row, sel ~= nil and rec == sel)
                    row:Show()
                end
                y = y + RU.SET_ROW_H + 2
            end
        end
    end
    for j = secI + 1, #(RU.secLabels or {}) do RU.secLabels[j]:Hide() end
    for j = idx + 1, #RU.setRows do RU.setRows[j]:Hide() end
    RU.setChild:SetHeight(math.max(10, y))

    if RU.setEmpty then
        if #shown == 0 then RU.setEmpty:Show() else RU.setEmpty:Hide() end
    end

    RU.PaintSetDetail(sel)
end

function RU.BuildSets(page)
    local sets = CreateFrame("Frame", nil, page)
    sets:SetAllPoints(page)
    RU.sets = sets

    local scroll = CreateFrame("ScrollFrame", nil, sets)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", RU.X, -RU.SET_TOP)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT",
        -(RU.X + RU.SET_DETAIL_W + RU.SET_LIST_GAP), RU.X)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        if Host.DG and Host.DG.WheelScroll then
            Host.DG.WheelScroll(RU.setScroll, RU.setChild, delta)
        end
    end)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(RU.SET_LIST_W, 10)
    scroll:SetScrollChild(child)
    RU.setScroll, RU.setChild = scroll, child

    local data = SetsData()
    local pool = #((data and data.sets) or {})
    if pool < 1 then pool = 1 end
    RU.setRows = {}
    for i = 1, pool do
        local row = RU.NewSetRow(child)
        row:Hide()
        RU.setRows[i] = row
    end
    RU.secLabels = {}
    for i = 1, 2 do
        local lb = MakeFS(child, 14, C_GOLD, "LEFT")
        lb:Hide()
        RU.secLabels[i] = lb
    end

    local d = RU.NewSetDetail(sets)
    d:SetPoint("TOPLEFT", page, "TOPLEFT", RU.X + RU.SET_LIST_W + RU.SET_LIST_GAP, -RU.SET_TOP)
    d:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -RU.X, RU.X)
    RU.setDetail = d
    RU.setEmpty = MakeFS(sets, 14, C_GREY, "LEFT")
    RU.setEmpty:SetPoint("TOPLEFT", sets, "TOPLEFT",
        RU.X + RU.SET_LIST_W + RU.SET_LIST_GAP + 16, -(RU.SET_TOP + 40))
    RU.setEmpty:SetText(L["没有匹配的套装"])
    RU.setEmpty:Hide()

    local batches = BatchList(data)
    local nb = #batches + 1
    RU.batchChips = {}
    local texts = {}
    for i = 1, nb do
        local key = (i == 1) and SET_BATCH_ALL or batches[i - 1].key
        local label = (key == SET_BATCH_ALL) and L["全部"] or (L[batches[i - 1].label] or batches[i - 1].label)
        local bt = NewButton(sets, label, RU.SET_CHIP_W, RU.SET_CHIP_H, RU.SET_CHIP_FS)
        if skin then skin.Register(bt, "tab") end
        SetButtonSelected(bt, false)
        bt:SetScript("OnClick", function() RU.SetBatch(key) end)
        texts[i] = TextW(bt:GetFontString(), label)
        RU.batchChips[i] = { key = key, bt = bt }
    end

    local ddRight = RU.X + RU.W - 2
    local ddX = ddRight - RU.SET_DD_W
    local left = RU.X + 2
    local room = ddX - 8 - left
    local gap = RU.SET_CHIP_GAP
    local widest = 0
    for i = 1, nb do
        if texts[i] > widest then widest = texts[i] end
    end
    local w = floor((room - gap * (nb - 1)) / nb)
    if w > RU.SET_CHIP_W then w = RU.SET_CHIP_W end
    if w < widest + 10 then w = widest + 10 end
    local x = left
    for i = 1, nb do
        local item = RU.batchChips[i]
        item.w = w
        item.bt:SetWidth(w)
        item.bt:SetPoint("TOPLEFT", page, "TOPLEFT", x, -RU.SET_BATCH_Y)
        x = x + w + gap
    end

    local dd = NewButton(sets, L["职业："] .. L["全部职业"], RU.SET_DD_W, RU.SET_DD_H, RU.SET_CHIP_FS)
    if skin then
        dd.__huiKeepTextColor = true
        skin.Register(dd, "dropdown")
    end
    SetButtonSelected(dd, false)
    dd:SetPoint("TOPRIGHT", page, "TOPRIGHT", -(RU.X + 2), -RU.SET_BATCH_Y)
    dd:SetScript("OnClick", function() RU.OpenClassMenu(dd) end)
    RU.ddBtn = dd
end

function RU.CullCards()
    local sc = RU.listScroll
    if not (sc and RU.listChild) then return end
    local top = 0
    if sc.GetVerticalScroll then top = sc:GetVerticalScroll() end
    if type(top) ~= "number" then top = 0 end
    local vh = 0
    if sc.GetHeight then vh = sc:GetHeight() end
    if type(vh) ~= "number" then vh = 0 end
    if vh <= 0 then return end
    local bot = top + vh
    local native = skin and skin.IsActive()
    for _, e in ipairs(RU.cullables or {}) do
        local ok = e.yTop >= top and e.yBot <= bot
        if native then ok = e.yTop < bot and e.yBot > top end
        if e.card then
            e.f:SetShown(ok and e.card.__shown)
        else
            e.f:SetShown(ok)
        end
    end
    if RU.cnNote and native then RU.cnNote:SetShown(RU.gdkpDesc:IsShown()) end
end

local function CullAdd(f, yTop, yBot, card)
    local entry = { f = f, yTop = yTop, yBot = yBot, card = card }
    RU.cullables[#RU.cullables + 1] = entry
    return entry
end

local RULE_ROW, RULE_COLUMN, RULE_DESC = 26, 478, 96

local function PositionRule(entry, x, y, width, native)
    local f = entry.f
    entry.yTop, entry.yBot = y, y + RULE_ROW
    f:SetPoint("TOPLEFT", RU.listChild, "TOPLEFT", x, -y)
    if native then
        if entry.wrap == nil then entry.wrap = f:CanWordWrap() end
        skin.FitLabel(f, width, 14, 12)
    elseif entry.wrap ~= nil then
        f:SetWidth(0)
        f:SetWordWrap(entry.wrap)
        local path, size, flags = f:GetFont()
        if size ~= 14 then f:SetFont(path,14,flags or "") end
        entry.wrap = nil
    end
end

local function LayoutRules()
    local native = skin and skin.IsActive()
    local layer = ns.hui and ns.hui.layer
    local div = layer and layer.DIV
    if div then RU.ruleLine:SetColorTexture(_G.DF_NS.VisualComp.RGB(div[1], div[2], div[3], 1)) end
    local stride = native and RU.LS_COL_W + RU.LS_GAP or RULE_COLUMN
    local top = RU.rulesTop + (native and 42 or 32)
    for i, row in ipairs(RU.ruleRows) do
        local x = RU.GRID_X + ((i - 1) % 2) * stride
        local y = top + floor((i - 1) / 2) * RULE_ROW
        local reserve = 0
        if native and row.desc.f == RU.gdkpDesc then reserve = RU.cnNote:GetStringWidth() + 14 end
        PositionRule(row.label, x, y, RULE_DESC - 8, native)
        PositionRule(row.desc, x + RULE_DESC, y, RU.LS_COL_W - RULE_DESC - 8 - reserve, native)
    end
    if not native and RU.cnNote then RU.cnNote:Show() end
    local height = top + floor((#RU.ruleRows + 1) / 2) * RULE_ROW + 16
    RU.listChild:SetHeight(height)
    local scroll = RU.listScroll
    if scroll:GetHeight() > 0 then
        local maxOffset = math.max(0,height - scroll:GetHeight())
        if scroll:GetVerticalScroll() > maxOffset then scroll:SetVerticalScroll(maxOffset) end
    end
    RU.rulesDirty = nil
end

if skin then
    skin.OnChange(function()
        if not RU.built then return end
        if not ns.PageVisible(RU.page) then RU.rulesDirty = true return end
        LayoutRules()
        RU.CullCards()
    end)
end

function RU.DungeonRec(name)
    local d = name and RU.DETAILS[name]
    if not d then return nil end
    return {
        id = d.id,
        name = name,
        nameEn = d.nameEn,
        levelMin = d.levelMin,
        levelMax = d.levelMax or d.levelMin,
        zone = d.zone,
        bossCount = d.bosses and #d.bosses or nil,
        raid = true,
    }
end

function RU.RaidRowOk(name)
    local d = type(name) == "string" and RU.DETAILS[name] or nil
    return (d and d.id) and true or false
end

function RU.OpenDetail(name)
    local rec = RU.DungeonRec(name)
    local MJ = ns.DungeonUI
    if not (rec and MJ and MJ.SwitchSub and MJ.ShowDungeonDetail) then return end
    if MJ.curSub == "Dungeons" and MJ.dungeonDetailCur and MJ.dungeonDetailCur.id == rec.id
        and (MJ.dungeonTab or "loot") == "loot" and (MJ.lootView or "list") == "list"
        and MJ.dungeonDetail and MJ.dungeonDetail:IsShown() then
        if MJ.SetSubCapsule then MJ:SetSubCapsule("Raids") end
        if ns.PlaySound then ns.PlaySound(1) end
        return
    end
    MJ:SwitchSub("Dungeons")
    MJ.lootView = "list"
    MJ.dungeonTab = "loot"
    MJ.dungeonQDetKey = nil
    MJ.dungeonQListKey = nil
    if type(DungeonsForeverDB) == "table" then
        local db = DungeonsForeverDB.dungeon
        if type(db) == "table" then
            db.lootView = "list"
            db.dungeonTab = "loot"
        end
    end
    MJ:SetDungeonView("list")
    MJ:ShowDungeonDetail(rec)
    if MJ.SetSubCapsule then MJ:SetSubCapsule("Raids") end
    if ns.PlaySound then ns.PlaySound(1) end
end

function RU.RenderList()
    if RU.rulesDirty and ns.PageVisible(RU.page) then LayoutRules() end
    local ci = 0
    for gi, g in ipairs(RU.groups) do
        local lb = RU.wallLabels[(gi - 1) * 2 + 1]
        local nt = RU.wallLabels[(gi - 1) * 2 + 2]
        lb:SetText(g.title)
        nt:SetText(g.note)
        for i, rec in ipairs(g.list) do
            ci = ci + 1
            RU.PaintCard(RU.cards[ci], rec, g.edge, g.ea)
            RU.cards[ci].__shown = true
        end
    end
    for j = ci + 1, #RU.cards do
        RU.cards[j].__shown = false
        RU.cards[j]:Hide()
    end
    RU.CullCards()
end

function RU.Render()
    if not RU.built then return end
    RU.RenderList()
end

function RU.Build(page)
    if RU.built or RU.__bld then return end
    RU.page = page
    page:HookScript("OnShow", function()
        if ns.RaidLockout and type(ns.RaidLockout.Request) == "function" then pcall(ns.RaidLockout.Request) end
        if RU.built then RU.Render() end
    end)
    RU.tiers = { BuildTiers() }
    RU.cards, RU.wallLabels, RU.groups, RU.cullables = {}, {}, {}, {}

    local layer = ns.hui and ns.hui.layer
    local card = CreateFrame("Frame", nil, page)
    card:SetPoint("TOPLEFT", page, "TOPLEFT", RU.X, -RU.CARD_TOP)
    card:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -RU.X, RU.CARD_BOTTOM)
    if ns.hui and ns.hui.BuildRoundedBG and layer then
        local base, border = ns.hui.BuildRoundedBG(card, 6, layer.L1, "both", true, 1)
        if skin then
            skin.Card(card,base,border,nil,true)
            skin.Chamfer(card,6)
        end
    end
    local baseLv = page:GetFrameLevel() or 0
    card:SetFrameLevel(baseLv + 1)
    RU.listCard = card

    local scroll = CreateFrame("ScrollFrame", nil, page)
    if scroll.SetClipsChildren then scroll:SetClipsChildren(true) end
    scroll:SetFrameLevel(baseLv + 2)
    scroll:SetPoint("TOPLEFT", page, "TOPLEFT", RU.X + RU.GRID_PAD, -RU.LIST_Y)
    scroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(RU.X + RU.GRID_PAD), RU.CARD_BOTTOM)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local ch = RU.listChild
        if not ch then return end
        local maxScroll = math.max(0, ch:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maxScroll, self:GetVerticalScroll() - delta * 48)))
        RU.CullCards()
    end)
    scroll:HookScript("OnShow", function() RU.CullCards() end)
    RU.listScroll = scroll

    if ns.hui and ns.hui.layer and ns.hui.layer.L0 then
        local L0 = ns.hui.layer.L0
        local mask = CreateFrame("Frame", nil, page)
        mask:SetFrameLevel(baseLv + 3)
        mask:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -1)
        mask:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -1)
        mask:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)
        mask:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        local tex = mask:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        tex:SetTexture("Interface\\Buttons\\WHITE8x8")
        tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(L0[1], L0[2], L0[3], L0[4] or 1))
        mask:Hide()
        RU.listFades = { mask }
    end

    local child = CreateFrame("Frame", nil, scroll)
    RU.listChild = child
    child:SetSize(RU.W - 2 * RU.GRID_PAD, 10)
    scroll:SetScrollChild(child)

    for i = 1, 4 do
        if i % 2 == 1 then
            RU.wallLabels[i] = MakeFS(child, 14, C_GOLD, "LEFT")
            if skin then skin.Register(RU.wallLabels[i], "title", {size=16}) end
        else
            RU.wallLabels[i] = MakeFS(child, 14, C_GREY, "RIGHT")
        end
    end

    RU.__bld = { child = child }
    RU.BuildNext()
end

function RU.BuildNext()
    local st = RU.__bld
    if not st then return end
    local child = st.child
    local t0 = debugprofilestop and debugprofilestop() or 0
    local cap = 1.0
    local more = false
    if not st.cards then
        st.cards = 0
    end
    while st.cards < #RU.DATA.raids do
        st.cards = st.cards + 1
        RU.cards[#RU.cards + 1] = RU.NewCard(child)
        if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
            more = true
            break
        end
    end
    if more then
        if Host.DG and Host.DG.PushStep then
            Host.DG.PushStep(RU.BuildNext)
            Host.DG.RunSteps()
        else
            RU.BuildNext()
        end
        return
    end
    if not st.groupsDone then
        local y = RU.GRID_PAD
        local groups = {
            { list = RU.tiers[1],
              title = L["首批开放"], note = RU.FirstOpenText() .. " · " .. L["同日开启"],
              edge = C_GOLD, ea = 0.70 },
            { list = RU.tiers[2],
              title = L["后续预告"], note = L["官方只给了窗口，名称与地点均未公布"],
              edge = { 0.60, 0.63, 0.68 }, ea = 0.30 },
        }
        local ci = 0
        for gi, g in ipairs(groups) do
            local lb = RU.wallLabels[(gi - 1) * 2 + 1]
            local nt = RU.wallLabels[(gi - 1) * 2 + 2]
            lb:SetPoint("TOPLEFT", child, "TOPLEFT", RU.GRID_X, -y)
            nt:SetPoint("TOPRIGHT", child, "TOPRIGHT", -RU.GRID_X, -y)
            CullAdd(lb, y, y + RU.LS_LABEL_H)
            CullAdd(nt, y, y + RU.LS_LABEL_H)
            y = y + RU.LS_LABEL_H
            local pos = RU.LayoutCards(g.list, RU.LS_COL_W, RU.LS_COL_H, y)
            for i, rec in ipairs(g.list) do
                ci = ci + 1
                local c = RU.cards[ci]
                c:SetSize(RU.LS_COL_W, RU.LS_COL_H)
                c:SetPoint("TOPLEFT", child, "TOPLEFT", pos[i].x, pos[i].y)
                CullAdd(c, -pos[i].y, -pos[i].y + RU.LS_COL_H, c)
            end
            g.pos = pos
            y = pos.bottom + RU.LS_LABEL_H
            RU.groups[gi] = g
        end
        st.y = y
        st.groupsDone = true
        if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
            if Host.DG and Host.DG.PushStep then
                Host.DG.PushStep(RU.BuildNext)
                Host.DG.RunSteps()
            else
                RU.BuildNext()
            end
            return
        end
    end
    if not st.rulesDone then
        local y = st.y
        local rulesTop = y + 4
        local ruleRule = child:CreateTexture(nil, "ARTWORK")
        RU.ruleLine = ruleRule
        RU.rulesTop, RU.ruleRows = rulesTop, {}
        ruleRule:SetColorTexture(1, 1, 1, 0.10)
        ruleRule:SetPoint("TOPLEFT", child, "TOPLEFT", RU.GRID_X, -rulesTop)
        ruleRule:SetSize(RU.W - 2 * RU.GRID_PAD, 1)
        CullAdd(ruleRule, rulesTop, rulesTop + 1)
        local rtitle = MakeFS(child, 16, C_WHITE, "LEFT")
        rtitle:SetPoint("TOPLEFT", child, "TOPLEFT", RU.GRID_X, -(rulesTop + 14))
        rtitle:SetText(L["团本规则"])
        if skin then skin.Register(rtitle, "title", {size=16}) end
        CullAdd(rtitle, rulesTop + 14, rulesTop + 34)
        st.rulesIdx = 1
        st.rulesDone = true
    end
    while st.rulesIdx <= #RU.DATA.rules do
        local i = st.rulesIdx
        local rule = RU.DATA.rules[i]
        local rx = RU.GRID_X + ((i - 1) % 2) * RULE_COLUMN
        local ry = RU.rulesTop + 32 + floor((i - 1) / 2) * RULE_ROW
        local rn = MakeFS(child, 14, C_TEXT, "LEFT")
        rn:SetPoint("TOPLEFT", child, "TOPLEFT", rx, -ry)
        rn:SetText(L[rule[1]])
        local rd = MakeFS(child, 14, C_DIM, "LEFT")
        rd:SetPoint("TOPLEFT", child, "TOPLEFT", rx + RULE_DESC, -ry)
        rd:SetText(L[rule[2]])
        RU.ruleRows[i] = {
            label = CullAdd(rn, ry, ry + RULE_ROW),
            desc = CullAdd(rd, ry, ry + RULE_ROW),
        }
        if rule[1] == "禁止 GDKP" then RU.gdkpDesc = rd end
        st.rulesIdx = i + 1
        if (debugprofilestop and debugprofilestop() or 0) - t0 >= cap then
            if Host.DG and Host.DG.PushStep then
                Host.DG.PushStep(RU.BuildNext)
                Host.DG.RunSteps()
            else
                RU.BuildNext()
            end
            return
        end
    end
    if RU.gdkpDesc and not st.cnNoteDone then
        local gdkpDesc = RU.gdkpDesc
        RU.cnNote = MakeFS(child, 14, C_GREY, "LEFT")
        RU.cnNote:SetPoint("LEFT", gdkpDesc, "RIGHT", 14, 0)
        RU.cnNote:SetText(L["国服待确定"])
        st.cnNoteDone = true
    end
    LayoutRules()
    RU.__bld = nil
    RU.built = true
    RU.Render()
end

if ns.RaidLockout and type(ns.RaidLockout.AddListener) == "function" then
    ns.RaidLockout.AddListener(function()
        if RU.built then RU.Render() end
    end)
end
