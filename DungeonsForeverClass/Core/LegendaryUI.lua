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
        if hui.HuiCardFX(f, 6, lv or 2) then
            if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(f) end
            return
        end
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


local QUAL_LABEL = { [3] = "精良品质", [4] = "史诗品质", [5] = "传说品质" }

local function LivePage(p)
    if type(p) ~= "table" or type(p.kvs) ~= "table" then return p end
    local out = {}
    for k, v in pairs(p) do out[k] = v end
    local kvs = {}
    for i = 1, #p.kvs do
        local kv = p.kvs[i]
        local row = { kv[1], kv[2], kv[3], kv[4] }
        local kdot = row[3]
        local kid = (type(kdot) == "string" and (tonumber(kdot:match("^(%d+)%s*$")) or tonumber(kdot:match("^(%d+)%s*·")))) or nil
        if kid and type(GetInfo) == "function" then
            local info = { GetInfo(kid) }
            local nm, q, ilvl, minLv = info[1], info[3], info[4], info[5]
            local ready = (type(nm) == "string" and nm ~= "" and type(ilvl) == "number" and ilvl > 0)
            if ready then
                if type(kdot) == "string" and kdot:match("^%d+%s*·") then
                    local suffix = QUAL_LABEL[q] or (kdot:gsub("^%d+%s*·%s*", ""))
                    row[3] = tostring(kid) .. " · " .. suffix
                    row[2] = nm
                end
                if (row[1] == "等级" or (type(row[2]) == "string" and row[2]:find("物品等级", 1, true))) then
                    local minPart = (type(minLv) == "number" and minLv > 0) and format("需要等级 %d", minLv) or "无等级要求"
                    row[2] = minPart .. " · " .. format("物品等级 %d", ilvl)
                end
            end
        end
        kvs[i] = row
    end
    out.kvs = kvs
    return out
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
    PaintRight(LivePage(p))
end


if type(CreateFrame) == "function" then
    local evF = CreateFrame("Frame")
    if evF and type(evF.RegisterEvent) == "function" then
        evF:RegisterEvent("GET_ITEM_INFO_RECEIVED")
        evF:SetScript("OnEvent", function()
            if not LG.shown then return end
            local now = (type(GetTime) == "function" and GetTime()) or 0
            if now - (LG.__lastInfoRender or 0) < 0.25 then return end
            LG.__lastInfoRender = now
            LG.Render()
        end)
    end
end

LG.Has = function()
    return type(G) == "table" and type(G.pages) == "table" and #G.pages > 0
end
