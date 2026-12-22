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
local FALLBACK = Host.FALLBACK_ICON
local L = ns.L
local format = string.format

local BI = {}
ns.BiomeUI = BI

local W = TT.RIGHT_W or 748
local HDR_Y = 14
local SUB_Y = 42
local SUB_H = 24
local SUB_W = ns.WIDE_UI and 110 or 70
local SUB_STEP = ns.WIDE_UI and 118 or 78
local VP_Y = 74
local VP_H = 546

local SUBLABEL = { L["地形物品"], L["区域查询"], L["区域专属"] }
local ZFLAB = { L["东部王国"], L["卡利姆多"], L["副本"], L["战场"] }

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
    if type(s.biomeSub) ~= "number" or s.biomeSub < 1 or s.biomeSub > 3 then s.biomeSub = 1 end
    if type(s.biomeIdx) ~= "number" or s.biomeIdx < 1 or s.biomeIdx > #D.biomes then s.biomeIdx = 1 end
    if type(s.biomeZf) ~= "number" or s.biomeZf < 1 or s.biomeZf > 4 then s.biomeZf = 1 end
    if type(s.biomeLv) ~= "number" or s.biomeLv < 1 or s.biomeLv > 5 then s.biomeLv = 1 end
    if type(s.biomeTf) ~= "number" or s.biomeTf < 1 or s.biomeTf > #D.biomes + 1 then s.biomeTf = 1 end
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
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local _, _, _, q = C_Item.GetItemInfo(id)
        if tonumber(q) then return tonumber(q) end
    end
    return 1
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
    title:SetText(L["地形加成"])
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

    local sc = CreateFrame("ScrollFrame", nil, vp)
    sc:SetPoint("TOPLEFT", vp, "TOPLEFT", 0, 0)
    sc:SetPoint("BOTTOMRIGHT", vp, "BOTTOMRIGHT", 0, 0)
    sc:EnableMouseWheel(true)
    local ch = CreateFrame("Frame", nil, sc)
    ch:SetSize(W, 10)
    if sc.SetScrollChild then sc:SetScrollChild(ch) end
    sc:SetScript("OnMouseWheel", function(_, delta)
        local cur = sc:GetVerticalScroll() or 0
        local mx = math.max(0, (ch:GetHeight() or 0) - (vp:GetHeight() or 0))
        cur = cur - delta * 48
        if cur < 0 then cur = 0 end
        if cur > mx then cur = mx end
        sc:SetVerticalScroll(cur)
    end)
    ch:EnableMouseWheel(true)
    ch:SetScript("OnMouseWheel", function(_, delta)
        local cur = sc:GetVerticalScroll() or 0
        local mx = math.max(0, (ch:GetHeight() or 0) - (vp:GetHeight() or 0))
        cur = cur - delta * 48
        if cur < 0 then cur = 0 end
        if cur > mx then cur = mx end
        sc:SetVerticalScroll(cur)
    end)
    BI.sc, BI.ch = sc, ch

    local mfs = MakeFS(host, 14, C_TEXT, "LEFT")
    mfs:Hide()
    BI.mfs = mfs

    BI.built = true
end

local Paint

local function HideAll()
    for i = 1, #BI.objs do
        local o = BI.objs[i]
        if o and o.frame and o.frame.Hide then o.frame:Hide() end
    end
    for i = 1, #BI.btns do
        local o = BI.btns[i]
        if o and o.bt and o.bt.Hide then o.bt:Hide() end
    end
    for i = 1, #BI.chips do
        local c = BI.chips[i]
        if c and c.Hide then c:Hide() end
    end
    BI.objsN = 0
    BI.btnsN = 0
    BI.chipsN = 0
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

local function Btn(parent, text, w, h, size)
    BI.btnsN = BI.btnsN + 1
    local o = BI.btns[BI.btnsN]
    if not o then
        o = {}
        o.bt = NewButton(parent or BI.ch, text, w, h, size or 12)
        BI.btns[BI.btnsN] = o
    else
        o.bt:SetParent(parent or BI.ch)
        o.bt:ClearAllPoints()
        o.bt:SetSize(w, h)
        o.bt:SetText(text or "")
        o.bt:GetFontString():SetFont(ns.FONT or "Fonts\\FRIZQT__.TTF", size or 12, "OUTLINE")
        SetButtonSelected(o.bt, false, "tab")
        local s = o.bt.__s
        if s then
            for _, wv in pairs(s) do
                if wv and wv.Hide then wv:Hide() end
            end
        end
    end
    o.bt:Show()
    return o.bt
end

local PaintItems, PaintZones, PaintZoneitems

Paint = function(keep, again)
    local db = DB()
    local sv = keep and BI.sc and BI.sc:GetVerticalScroll() or 0
    HideAll()
    if db.biomeSub == 1 then PaintItems(db)
    elseif db.biomeSub == 2 then PaintZones(db)
    else PaintZoneitems(db) end
    if keep and BI.sc and sv > 0 then
        local mx = math.max(0, (BI.ch:GetHeight() or 0) - (BI.vp:GetHeight() or 0))
        if sv > mx then sv = mx end
        BI.sc:SetVerticalScroll(sv)
    end
    for i = 1, #SUBLABEL do
        local bt = BI.subBtns and BI.subBtns[i]
        if bt then SetButtonSelected(bt, i == db.biomeSub, "tab") end
    end
    if not again and C_Timer and C_Timer.After then
        C_Timer.After(0, function()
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
        fs:SetTextColor(col and col[1] or 1, col and col[2] or 1, col and col[3] or 1)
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
        local bt = Btn(BI.ch, lab, 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        if x > 0 and (x + want) > XR then
            x = 0
            y = y + 24 + GAP
        end
        bt:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", x, -y)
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
    y = y + 24 + GAP

    TextAt(0, y, W, 16, C_WHITE, format(L["%s · 共 %d 条物品"], (ns.WIDE_UI and b.en) or b.cn, #(b.list or {})))
    y = y + 26

    local CW = math.floor((W - GAP) / 2)
    local list = b.list or {}
    local PADX = 46
    local TW = CW - PADX - 10
    local LH = 18
    local TDY = 6

    local mfs = BI.mfs
    local function LinesOf(txt)
        if not mfs or type(txt) ~= "string" or txt == "" then return 1 end
        mfs:SetText(txt)
        local w = mfs.GetStringWidth and mfs:GetStringWidth() or nil
        if type(w) ~= "number" or w <= 0 then return 1 end
        local n = math.ceil(w / TW)
        if n < 1 then n = 1 end
        if n > 4 then n = 4 end
        return n
    end

    local hs = {}
    for i = 1, #list do
        local it = list[i]
        local ev, ib = it[5], it[6]
        if ev and ev ~= "" then
            hs[i] = TDY + LH + 4 + LinesOf(L["平常："] .. ev) * LH + LinesOf(L["本地形："] .. (ib or "")) * LH + 6
        else
            hs[i] = TDY + LH + 4 + LinesOf(L["仅本地形："] .. (ib or "")) * LH + 6
        end
    end

    local rows = math.ceil(#list / 2)
    for row = 1, rows do
        local i1, i2 = (row - 1) * 2 + 1, (row - 1) * 2 + 2
        local h1 = hs[i1] or 64
        local h2 = hs[i2] or h1
        local rowH = math.max(h1, h2)
        for c = 1, 2 do
            local i = (c == 1) and i1 or i2
            local it = list[i]
            if it then
                local h = hs[i] or 64
                local cx = (c - 1) * (CW + GAP)
                local cy = y
                local btn = Btn(BI.ch, "", CW, h, 14)
                btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
                btn.__id = it[1]
                SetItemTip(btn)
                local s = Sub(btn)
                for _, w in pairs(s) do if w and w.Hide then w:Hide() end end
                s.ic = s.ic or btn:CreateTexture(nil, "ARTWORK")
                s.ic:SetSize(32, 32)
                s.ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(s.ic) end
                s.ic:ClearAllPoints()
                s.ic:SetPoint("TOPLEFT", btn, "TOPLEFT", 8, -TDY)
                s.ic:Show(); s.ic:SetTexture(ItemIcon(it[1]))
                local q = ItemQual(it[1]) or 1
                local r, g, bb = QualColor(q)
                s.nm = s.nm or MakeFS(btn, 14, C_WHITE, "LEFT")
                s.nm:SetTextColor(r, g, bb)
                s.nm:ClearAllPoints()
                s.nm:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -TDY)
                s.nm:SetWidth(CW - PADX - 8)
                s.nm:SetWordWrap(false)
                s.nm:Show(); s.nm:SetText(ItemName(it[1]))
                s.meta = s.meta or MakeFS(btn, 14, C_DIM, "RIGHT")
                s.meta:ClearAllPoints()
                s.meta:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -8, -TDY)
                local ilev = L["装等"] .. " " .. (it[3] and tostring(it[3]) or "—")
                local req = L["需"] .. " " .. (it[4] and tostring(it[4]) or "—")
                s.meta:Show(); s.meta:SetText(tostring(it[2] or "") .. " · " .. ilev .. " · " .. req)
                if ns.WIDE_UI then s.nm:SetWidth(CW - PADX - 16 - (s.meta:GetStringWidth() or 0)) end
                local ev, ib = it[5], it[6]
                s.e1 = s.e1 or MakeFS(btn, 14, C_DIM, "LEFT")
                s.e2 = s.e2 or MakeFS(btn, 14, C_GOLD, "LEFT")
                s.e1:SetWidth(TW)
                s.e1:SetWordWrap(true)
                s.e2:SetWidth(TW)
                s.e2:SetWordWrap(true)
                local yy = TDY + LH + 4
                if ev and ev ~= "" then
                    s.e1:SetTextColor(C_DIM[1], C_DIM[2], C_DIM[3])
                    s.e1:ClearAllPoints()
                    s.e1:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -yy)
                    s.e1:Show(); s.e1:SetText(L["平常："] .. ev)
                    yy = yy + LinesOf(L["平常："] .. ev) * LH
                    s.e2:ClearAllPoints()
                    s.e2:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -yy)
                    s.e2:Show(); s.e2:SetText(L["本地形："] .. (ib or ""))
                else
                    s.e1:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
                    s.e1:ClearAllPoints()
                    s.e1:SetPoint("TOPLEFT", btn, "TOPLEFT", PADX, -yy)
                    s.e1:Show(); s.e1:SetText(L["仅本地形："] .. (ib or ""))
                    s.e2:Hide()
                end
            end
        end
        y = y + rowH + GAP
    end
    local bottom = y + 8
    SetCh(bottom)
    if BI.sc then BI.sc:SetVerticalScroll(0) end
end

local LVLABEL = { L["全部"], "0-20", "20-40", "40-50", "50-60" }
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
for i = 1, #D.biomes do
    local b = D.biomes[i]
    if b.zh and b.cn and BIOME_INK[b.zh] then BIOME_INK[b.cn] = BIOME_INK[b.zh] end
end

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
        base = string.gsub(base, "%s*%(.-%)", "")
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
    if ns.WIDE_UI then
        b = string.gsub(b, ":.*$", "")
        b = string.gsub(b, "^Upper ", "")
        b = string.gsub(b, "^Lower ", "")
    end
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
        local inner = string.match(name, "（(.+)）") or string.match(name, "%((.+)%)")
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
        local bt = Btn(BI.ch, ZFLAB[i], 60, 24, 14)
        local want = (bt.GetFontString and bt:GetFontString() and bt:GetFontString():GetStringWidth() or 0) + 18
        if want < 24 then want = 24 end
        bt:SetSize(want, 24)
        bt:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", x, -y)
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
    local lvlab = L["等级："] .. LVLABEL[lvIdx]
    local lbt = Btn(BI.ch, lvlab, 60, 24, 14)
    local lw = (lbt.GetFontString and lbt:GetFontString() and lbt:GetFontString():GetStringWidth() or 0) + 30
    if lw < 24 then lw = 24 end
    lbt:SetSize(lw, 24)
    lbt:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", W - lw, 0)
    SetButtonSelected(lbt, lvIdx ~= 1, "tab")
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
    local TFLAB = { L["全部"] }
    for i = 1, #D.biomes do TFLAB[#TFLAB + 1] = D.biomes[i].cn or (L["地形"] .. i) end
    if tfIdx < 1 or tfIdx > #TFLAB then tfIdx = 1 end
    local tflab = L["地形："] .. TFLAB[tfIdx]
    local tbt = Btn(BI.ch, tflab, 60, 24, 14)
    local tw = (tbt.GetFontString and tbt:GetFontString() and tbt:GetFontString():GetStringWidth() or 0) + 30
    if tw < 24 then tw = 24 end
    tbt:SetSize(tw, 24)
    tbt:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", W - lw - GAP - tw, 0)
    SetButtonSelected(tbt, tfIdx ~= 1, "tab")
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
    y = y + 24 + GAP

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
    local head = format(L["%s · %d 个区域"], L[z.cn], #shown)
    local hparts = {}
    if tfIdx ~= 1 then hparts[#hparts + 1] = L["地形"] .. " " .. TFLAB[tfIdx] end
    if lvIdx ~= 1 then hparts[#hparts + 1] = L["等级"] .. " " .. LVLABEL[lvIdx] end
    if #hparts > 0 then head = head .. format(L["（%s）"], table.concat(hparts, " · ")) end
    TextAt(0, y, 400, 16, C_WHITE, head)
    y = y + 26

    local COLS = 3
    local CW = math.floor((W - (COLS - 1) * GAP) / COLS)
    local CH = 52
    local chipH = (ns.hui and ns.hui.ChipH and ns.hui.ChipH(14)) or 14
    for i = 1, #shown do
        local r = shown[i]
        local col = (i - 1) % COLS
        local row = math.floor((i - 1) / COLS)
        local cx = col * (CW + GAP)
        local cy = y + row * (CH + GAP)
        local btn = Btn(BI.ch, "", CW, CH, 14)
        btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", cx, -cy)
        btn:SetScript("OnEnter", nil)
        btn:SetScript("OnLeave", nil)
        btn:SetScript("OnClick", nil)
        local s = Sub(btn)
        for _, w in pairs(s) do if w and w.Hide then w:Hide() end end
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
            s.lv:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
        else
            s.lv:SetTextColor(C_DIM[1], C_DIM[2], C_DIM[3])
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
    local bottom = y + nRows * (CH + GAP) + 8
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
    TextAt(0, y, W, 16, C_WHITE, format(L["区域专属 · 只在指定区域生效的物品（%d 条）"], #(D.zoneitems or {})))
    y = y + 26
    TextAt(0, y, W, 14, C_DIM, L["这些物品只在「生效区域」列出的地点起作用（离开即失效），平常无效果。"])
    y = y + 24
    local colx = { 0, 200, 264, 330, 396, 520 }
    local heads = { L["物品"], L["部位"], ns.WIDE_UI and L["装等"] or L["物品等级"], ns.WIDE_UI and L["需"] or L["需要等级"], L["效果"], L["生效区域"] }
    for i = 1, #heads do
        TextAt(colx[i] + 8, y, 120, 14, C_DIM, heads[i])
    end
    y = y + 24
    local zs = D.zoneitems or {}
    for i = 1, #zs do
        local z = zs[i]
        local ry = y + (i - 1) * (44 + 8)
        local btn = Btn(BI.ch, "", W, 44, 14)
        btn:SetPoint("TOPLEFT", BI.ch, "TOPLEFT", 0, -ry)
        btn.__id = z[1]
        SetItemTip(btn)
        local s = Sub(btn)
        for _, w in pairs(s) do if w and w.Hide then w:Hide() end end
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
        s.nm:SetTextColor(r, g, b)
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
        s.e:SetWidth(220)
        s.e:SetWordWrap(true)
        s.e:Show(); s.e:SetText(z[6] or "")
    end
    SetCh(y + #zs * 52 + 8)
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
