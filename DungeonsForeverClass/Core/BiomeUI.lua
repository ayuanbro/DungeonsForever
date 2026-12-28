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
local BT = BackdropTemplateMixin and "BackdropTemplate" or nil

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
BI.cards = {}
BI.cardsN = 0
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
    local cardsMax = PoolMax(BI.cards)
    if cardsMax < #BI.cards then cardsMax = #BI.cards end
    for i = 1, cardsMax do
        local o = BI.cards[i]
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
    BI.cardsN = 0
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

local function CardBtn(parent, w, h)
    BI.cardsN = BI.cardsN + 1
    local o = BI.cards[BI.cardsN]
    if not o then
        local bt = CreateFrame("Button", nil, parent or BI.ch, BT)
        o = { bt = bt }
        BI.cards[BI.cardsN] = o
        local hfx = ns.hui and ns.hui.HuiCardFX or nil
        if not (hfx and hfx(bt, 6, 2)) then
            if bt.SetBackdrop then
                bt:SetBackdrop({
                    bgFile = "Interface\\Buttons\\WHITE8x8",
                    edgeFile = "Interface\\Buttons\\WHITE8x8",
                    edgeSize = 1,
                })
                bt:SetBackdropColor(1, 1, 1, 0.035)
                bt:SetBackdropBorderColor(1, 1, 1, 0.09)
            end
        end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(bt) end
    end
    local bt = o.bt
    bt:SetParent(parent or BI.ch)
    bt:ClearAllPoints()
    bt:SetSize(w, h)
    bt:SetScript("OnEnter", nil)
    bt:SetScript("OnLeave", nil)
    bt:SetScript("OnClick", nil)
    bt.__id = nil
    bt.__it = nil
    if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(bt, "norm") end
    bt:Show()
    return bt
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
        if self.__huiCard and ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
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
    btn:SetScript("OnLeave", function(self)
        if self.__huiCard and ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
        if GameTooltip then GameTooltip:Hide() end
    end)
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
                local btn = CardBtn(BI.ch, CW, rowH)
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
        local btn = CardBtn(BI.ch, CW, cardH)
        btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
        btn:SetScript("OnEnter", function(self)
            if self.__huiCard and ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
        end)
        btn:SetScript("OnLeave", function(self)
            if self.__huiCard and ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
        end)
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
        local btn = CardBtn(BI.ch, W, rowH[i] or 44)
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
                local btn = CardBtn(BI.ch, CW, rowH)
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
                local btn = CardBtn(BI.ch, CW, rowH)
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
