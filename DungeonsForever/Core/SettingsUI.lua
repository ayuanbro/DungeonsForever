local _, ns = ...
if type(ns) ~= "table" or not ns.IsTitan then ns = _G.DF_NS end

if not ns or not ns.IsTitan then return end

local FONT = ns.FONT
local Skin = ns.IsForever and ns.ForeverSkin

local SW = {}
ns.SettingsWindow = SW

local C = {
    txt = { 0.90, 0.90, 0.90 },
    dim = { 0.58, 0.60, 0.64 },
    hdr = { 0.88, 0.77, 0.52 },
    note = { 0.55, 0.58, 0.62 },
    nav = { 0.74, 0.76, 0.80 },
    white = { 1, 1, 1 },
    native = { 1, 0.82, 0 },
}

local WIN_W, WIN_H = 1000, 680
local LEFT_W = 232
local FOOT_H = 52
local PAD = 14
local GAP = 26
local SCROLL_W = WIN_W - LEFT_W - 30
local PAGE_H = WIN_H - 96 - FOOT_H - 8
local SIDE_GAP = 16
local TIP_PREVIEW_H = WIN_H - 96 - 4 - FOOT_H - SIDE_GAP

local win, sidebar, contentScroll, contentChild, titleFS, subFS, tabBar, searchBox, searchHolder
local pages = {}
local navButtons = {}
local tabButtons = {}
local tabFrames = {}
local currentPage, currentTab

local H = {}
H.T = ns.TR
local P = {}

H.index = {}
H.indexReady = false
H.building = nil
H.indexing = nil
H.matches = {}
H.sel = 0
H.searchActive = false
H.DROP_ROWS = 8
H.DROP_ROW_H = 38

H.PAGE_MASTERS = {
    tooltip = { label = "提示框",
        get = function() return H.tip().global end,
        set = function(v) local c = H.tip(); c.global = v; if ns.TipLines and ns.TipLines.RefreshPreview then pcall(ns.TipLines.RefreshPreview) end; if ns.BagArrow and ns.BagArrow.Refresh then pcall(ns.BagArrow.Refresh) end end },
    reminders = { label = "地图待办",
        get = function() return H.zone().on end,
        set = function(v) local c = H.zone(); c.on = v; if ns.ZoneHint and ns.ZoneHint.CheckNow then pcall(ns.ZoneHint.CheckNow, "manual") end end },
    quickbar = { label = "快捷按钮栏",
        get = function() return H.quick().on end,
        set = function(v) local q = H.quick(); q.on = v; if H.applyQuick then H.applyQuick() end end },
}

function H.syncPageMaster()
    local m = currentPage and H.PAGE_MASTERS[currentPage.key]
    if not (m and H.pageMaster) then if H.pageMaster then H.pageMaster:Hide() end return end
    H.pageMasterLabel:SetText(H.T(m.label))
    H.pageMasterTog:SetChecked(m.get() and true or false)
    H.pageMaster:Show()
end

local function ping()
    if ns.PlaySound then ns.PlaySound(1) end
end

function H.fs(parent, size, color, flags)
    local t = parent:CreateFontString(nil, "OVERLAY")
    t:SetFont(FONT, size, flags or "")
    if color then t:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end
    if Skin and not (H.building and H.building.capture) then
        if color == C.hdr then Skin.Register(t, "title")
        elseif color == C.dim or color == C.note then Skin.Register(t, "label") end
    end
    return t
end

function H.divc(t)
    local d = ns.hui and ns.hui.layer and ns.hui.layer.DIV
    if d then t:SetColorTexture(_G.DF_NS.VisualComp.RGB(d[1], d[2], d[3], d[4])) else t:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.106, 0.125, 0.161, 1)) end
end

function H.card(parent, x, y, w, heading, size)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    f:SetWidth(w)
    f:SetHeight(10)
    local pieces, border, covers
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        pieces, border, covers = ns.hui.BuildRoundedBG(f, 8, ns.hui.layer.L2, "both", true, 1)
    else
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.10, 0.11, 0.13, 1))
    end
    local register = Skin and not (H.building and H.building.capture)
    if heading then
        local hd = H.fs(f, size or 14, C.hdr)
        hd:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -10)
        hd:SetText(H.T(heading))
        if register then
            Skin.Register(hd, "legend", {size = 14})
            Skin.Register(f, "section", {legend = hd})
            Skin.Suppress(f, pieces, border, covers)
        end
    elseif register and pieces then
        Skin.Register(f, "panel")
        Skin.Suppress(f, border, covers)
    end
    return f
end

function H.uiDB()
    local db = ns.DB and ns.DB()
    return db and db.ui or {}
end

function H.quick()
    return (ns.QuickCfg and ns.QuickCfg()) or { tabs = {}, groups = {} }
end

function H.tip()
    return (ns.TipCfg and ns.TipCfg()) or {}
end

function H.zone()
    return (ns.ZoneHint and ns.ZoneHint.CFG and ns.ZoneHint.CFG()) or {}
end

function H.zoneCountOn(key)
    local Z = ns.ZoneHint
    if Z and Z.CountOn then
        local ok, v = pcall(Z.CountOn, key)
        if ok then return v and true or false end
    end
    return true
end

function H.zoneCounted(key)
    local Z = ns.ZoneHint
    if not Z then return false end
    local ok, t = pcall(function() return Z.COUNTED end)
    return ok and type(t) == "table" and t[key] and true or false
end

function H.zoneSetCountOn(key, on)
    local Z = ns.ZoneHint
    if Z and Z.SetCountOn then pcall(Z.SetCountOn, key, on) end
end

function H.applyQuick()
    if ns.QuickBar and ns.QuickBar.Apply then pcall(ns.QuickBar.Apply, ns.QuickBar) end
    if ns.ApplyTabVisibility then pcall(ns.ApplyTabVisibility) end
end

function H.setTab(key, v)
    local q = H.quick()
    if type(q.tabs) ~= "table" then q.tabs = {} end
    if not v then
        local left = 0
        if ns.QUICK_TABS then
            for _, k in ipairs(ns.QUICK_TABS) do
                if k ~= key and q.tabs[k] ~= false then left = left + 1 end
            end
        else
            left = 1
        end
        if left == 0 then v = true end
    end
    local m = ns.ModuleDesc and ns.ModuleDesc(key) or nil
    local before = (m and ns.ModuleWant) and (ns.ModuleWant(m) and true or false) or false
    q.tabs[key] = v
    if m and ns.ModuleWant then
        local want = ns.ModuleWant(m) and true or false
        if want ~= before and m.addon then
            if type(C_AddOns) == "table" and C_AddOns.EnableAddOn and C_AddOns.DisableAddOn then
                if want then pcall(C_AddOns.EnableAddOn, m.addon) else pcall(C_AddOns.DisableAddOn, m.addon) end
            end
            if ns.ConfirmReload then
                local nm = (ns.L and ns.L[key]) or key
                if want then
                    ns.ConfirmReload(string.format(H.T("「%s」已开启，重载界面后生效"), nm))
                else
                    ns.ConfirmReload(string.format(H.T("「%s」已关闭，重载后整套不再加载"), nm))
                end
            end
        end
    end
    H.applyQuick()
end

local function settleRowTag(r)
    if r.__tagPending and r.__labelFS then
        r.__tagPending:SetPoint("LEFT", r.__labelFS, "RIGHT", 8, 0)
        r.__tagPending = nil
    end
end

local function enhRowTag(r, spec, inset)
    if Skin then r.__reserve = inset end
    if not spec.tag then return nil end
    local t = H.fs(r, 12, C.dim)
    t:SetJustifyH("LEFT")
    if t.SetWordWrap then t:SetWordWrap(false) end
    t:SetText(spec.tag)
    r.__tagPending = t
    if Skin then r.__tag = t end
    return t
end

function H.toggle(card, spec, w)
    local h = (spec.help and not spec.inlineHelp) and 44 or 30
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local cb = CreateFrame("CheckButton", nil, r)
    cb:SetSize(36, 20)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(cb, 36, 20) end
    cb:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    cb:SetChecked((spec.get and spec.get()) and true or false)
    cb:SetScript("OnClick", function(self)
        ping()
        local nv = not ((spec.get and spec.get()) and true or false)
        if spec.set then spec.set(nv) end
        H.__last = spec; if H.onChange then H.onChange() end
        self:SetChecked((spec.get and spec.get()) and true or false)
    end)
    r.__cb = cb
    if spec.onCheckButton then spec.onCheckButton(cb) end
    local sideBt, sideW = nil, 0
    local extraReserve = tonumber(spec.reserveExtra) or 0
    if spec.sideButton then
        sideBt = spec.sideButton(r, cb)
        if sideBt then
            sideW = tonumber(spec.sideWidth) or 80
            r.__sideButton = sideBt
            r.__sideWidth = sideW
        end
    end
    enhRowTag(r, spec, (spec.countKey and 106 or 48) + (sideBt and (sideW + 6) or 0) + extraReserve)
    if spec.countKey then
        local bt = ns.CreateButton(r)
        bt:SetSize(52, 22)
        bt:SetPoint("RIGHT", cb, "LEFT", -6, 0)
        local bfs = bt.GetFontString and bt:GetFontString()
        if bfs then bfs:SetFont(FONT, 12, ""); bfs:SetText((ns.L and ns.L["计数"]) or "计数") end
        local function paintCnt()
            local sel = H.zoneCountOn(spec.countKey)
            if ns.hui and ns.hui.SetButtonSelected then pcall(ns.hui.SetButtonSelected, bt, sel, "tab") end
        end
        paintCnt()
        bt:SetScript("OnClick", function()
            ping()
            H.zoneSetCountOn(spec.countKey, not H.zoneCountOn(spec.countKey))
            paintCnt()
            if ns.ZoneOrb and ns.ZoneOrb.Refresh then pcall(ns.ZoneOrb.Refresh) end
        end)
        r.__cntBt = bt
    end
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(H.T(spec.label))
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        local reserve = (spec.countKey and 108 or 52) + extraReserve
        if sideBt then reserve = reserve + sideW + 6 end
        if spec.inlineHelp then
            if Skin then r.__inlineHelp = true end
            hl:SetPoint("LEFT", l, "RIGHT", 8, 0)
            hl:SetJustifyH("LEFT")
            if hl.SetWordWrap then hl:SetWordWrap(false) end
            local lw = tonumber(l:GetStringWidth()) or 0
            local maxw = (w - reserve) - lw - 8
            if maxw < 20 then maxw = 20 end
            hl:SetWidth(maxw)
        else
            hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
            hl:SetWidth(w - reserve)
            hl:SetJustifyH("LEFT")
        end
        hl:SetText(H.T(spec.help))
        if Skin and not spec.inlineHelp then r.__help = hl end
        if spec.countKey and not spec.inlineHelp then
            local hh = hl.GetStringHeight and hl:GetStringHeight() or 0
            if hh > 14 then
                local nh = 5 + 14 + 3 + hh + 6
                if nh > h then
                    h = nh
                    r:SetHeight(h)
                    r.__h = h
                end
            end
        end
    end
    r.__labelFS = l
    settleRowTag(r)
    return r
end

function H.note(card, spec, w)
    local h = 28
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local l = H.fs(r, 12, C.note)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -4)
    l:SetWidth(w - 12)
    l:SetJustifyH("LEFT")
    l:SetWordWrap(true)
    l:SetText(H.T(spec.text or ""))
    if Skin then r.__note = l end
    return r
end

function H.select(card, spec, w)
    local h = spec.help and 44 or 30
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local btn = ns.CreateButton(r)
    local bw = math.min(96, math.floor(w * 0.42))
    if bw < 72 then bw = 72 end
    btn:SetSize(bw, 24)
    btn:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    if Skin and not (H.building and H.building.capture) then
        Skin.Register(btn, "dropdown")
        r.__choice = btn
    end
    local function labelOf(v)
        for _, o in ipairs(spec.options) do if o[1] == v then return o[2] end end
        return tostring(v)
    end
    local function paint()
        local fs = btn:GetFontString()
        if fs then
            fs:SetFont(FONT, 14, "")
            fs:SetText(H.T(labelOf(spec.get and spec.get())))
            if r.__choice and Skin.IsActive() then H.fitChoice(btn) end
        end
    end
    paint()
    btn:SetScript("OnClick", function(self)
        ping()
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = spec.get and spec.get()
        local items = {}
        for _, o in ipairs(spec.options) do
            local val = o[1]
            items[#items + 1] = { text = H.T(o[2]), checked = (cur == val), func = function() if spec.set then spec.set(val) end paint(); H.__last = spec; if H.onChange then H.onChange() end end }
        end
        ns.hui.ShowMenu(items, { owner = self, anchor = self })
    end)
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(H.T(spec.label))
    enhRowTag(r, spec, bw + 12)
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 52)
        hl:SetJustifyH("LEFT")
        hl:SetText(H.T(spec.help))
        if Skin then r.__help = hl end
    end
    r.__labelFS = l
    settleRowTag(r)
    return r
end

function H.stepper(card, spec, w)
    local h = spec.help and 44 or 30
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local plus = ns.CreateButton(r)
    plus:SetSize(22, 24)
    plus:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    local valFS = H.fs(r, 14, C.txt)
    valFS:SetPoint("RIGHT", r, "RIGHT", -44, 0)
    valFS:SetWidth(44)
    valFS:SetJustifyH("CENTER")
    local minus = ns.CreateButton(r)
    minus:SetSize(22, 24)
    minus:SetPoint("RIGHT", r, "RIGHT", -92, 0)
    local edit = CreateFrame("EditBox", nil, r)
    edit:SetSize(44, 22)
    edit:SetPoint("CENTER", valFS, "CENTER", 0, 0)
    edit:SetFont(FONT, 14, "")
    edit:SetAutoFocus(false)
    edit:SetNumeric(true)
    edit:SetMaxLetters(6)
    edit:SetTextInsets(0, 0, 0, 0)
    edit:SetJustifyH("CENTER")
    edit:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3]))
    edit:EnableMouse(true)
    edit:Hide()
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(edit, 6, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", false)
    end
    valFS:EnableMouse(true)
    valFS:SetScript("OnEnter", function()
        valFS:SetTextColor(_G.DF_NS.VisualComp.RGB(C.hdr[1], C.hdr[2], C.hdr[3]))
    end)
    valFS:SetScript("OnLeave", function()
        valFS:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3]))
    end)
    local function setText(bt, s)
        local fs = bt:GetFontString()
        if fs then fs:SetFont(FONT, 14, ""); fs:SetText(s) end
    end
    setText(plus, "+")
    setText(minus, "-")
    if Skin and not (H.building and H.building.capture) then
        Skin.Register(minus, "step", {size = 15})
        Skin.Register(plus, "step", {size = 15})
    end
    local function clamp(v)
        v = tonumber(v)
        if v == nil then return nil end
        v = math.floor(v + 0.5)
        if spec.min and v < spec.min then v = spec.min end
        if spec.max and v > spec.max then v = spec.max end
        return v
    end
    local function commit(v)
        v = clamp(v)
        if v == nil then return false end
        if spec.set then spec.set(v) end
        H.__last = spec; if H.onChange then H.onChange() end
        return true
    end
    local function paint()
        local v = tonumber(spec.get and spec.get() or 0) or 0
        valFS:SetText(tostring(v) .. (spec.unit or ""))
    end
    local function step(d)
        local v = (tonumber(spec.get and spec.get() or 0) or 0) + d * spec.step
        if spec.min and v < spec.min then v = spec.min end
        if spec.max and v > spec.max then v = spec.max end
        if spec.set then spec.set(v) end
        H.__last = spec; if H.onChange then H.onChange() end
        paint()
    end
    minus:SetScript("OnClick", function() ping(); step(-1) end)
    plus:SetScript("OnClick", function() ping(); step(1) end)
    local ending = false
    local function beginEdit()
        local cur = spec.get and spec.get() or 0
        edit:SetText(tostring(tonumber(cur) or 0))
        valFS:Hide()
        edit:Show()
        edit:SetFocus()
        edit:HighlightText()
    end
    local function endEdit(commitValue)
        if ending then return end
        if edit:IsShown() then
            ending = true
            if commitValue then
                local v = commit(edit:GetText())
                if not v then ping() end
            end
            edit:ClearFocus()
            edit:Hide()
            valFS:Show()
            paint()
            ending = false
        end
    end
    valFS:SetScript("OnMouseUp", function() beginEdit() end)
    edit:SetScript("OnEnterPressed", function() endEdit(true) end)
    edit:SetScript("OnEscapePressed", function() endEdit(false) end)
    edit:SetScript("OnEditFocusLost", function() endEdit(false) end)
    paint()
    enhRowTag(r, spec, 122)
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(H.T(spec.label))
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 100)
        hl:SetJustifyH("LEFT")
        hl:SetText(H.T(spec.help))
        if Skin then r.__help = hl end
    end
    r.__labelFS = l
    settleRowTag(r)
    return r
end

function H.button(card, spec, w)
    local h = spec.stack and 54 or (spec.help and 44 or 34)
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local btn = ns.CreateButton(r)
    if spec.stack then
        btn:SetSize(w - 12, 24)
        btn:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -26)
    else
        btn:SetSize(140, 24)
        btn:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    end
    local function paint()
        local fs = btn:GetFontString()
        if fs then
            fs:SetFont(FONT, 14, "")
            local txt = spec.text
            if type(txt) == "function" then txt = txt() end
            fs:SetText(H.T(txt or "打开"))
        end
    end
    paint()
    if Skin and not (H.building and H.building.capture) then Skin.Register(btn,"action") end
    if spec.onButton then spec.onButton(btn) end
    btn:SetScript("OnClick", function()
        ping()
        if spec.onClick then spec.onClick(btn) end
        if spec.repaint then paint() end
    end)
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(H.T(spec.label))
    enhRowTag(r, spec, 152)
    if Skin and spec.stack then r.__reserve = nil end
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 154)
        hl:SetJustifyH("LEFT")
        hl:SetText(H.T(spec.help))
        if Skin then r.__help = hl end
    end
    r.paint = paint
    r.__labelFS = l
    return r
end

function H.swatch(card, spec, w)
    local h = 30 + 26
    local r = CreateFrame("Frame", nil, card)
    r:SetWidth(w)
    r:SetHeight(h)
    r.__h = h
    r.__label = spec.label
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(H.T(spec.label))
    if spec.modern then spec.__caption = l end
    local x = 6
    local y = -26
    for _, o in ipairs(spec.options) do
        local bt = CreateFrame("Button", nil, r)
        bt:SetSize(18, 18)
        bt:SetPoint("TOPLEFT", r, "TOPLEFT", x, y)
        local dot = bt:CreateTexture(nil, "ARTWORK")
        dot:SetAllPoints()
        dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(o[3][1], o[3][2], o[3][3]))
        local ring = bt:CreateTexture(nil, "OVERLAY")
        ring:SetPoint("TOPLEFT", bt, "TOPLEFT", -2, 2)
        ring:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", 2, -2)
        ring:SetColorTexture(0, 0, 0, 0.35)
        ring:SetDrawLayer("BACKGROUND")
        bt:SetScript("OnClick", function()
            ping()
            if spec.set then spec.set(o[1]) end
            H.__last = spec; if H.onChange then H.onChange() end
            if spec.modern then return end
            for _, b in ipairs(spec.__dots or {}) do b.hl:Hide() end
            bt.hl:Show()
        end)
        local hl = bt:CreateTexture(nil, "OVERLAY")
        hl:SetPoint("TOPLEFT", bt, "TOPLEFT", -3, 3)
        hl:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", 3, -3)
        hl:SetColorTexture(1, 1, 1, 0.9)
        if spec.modern then hl:SetDrawLayer("BORDER") else hl:SetDrawLayer("OVERLAY", 7) end
        hl:Hide()
        bt.hl = hl
        spec.__dots = spec.__dots or {}
        spec.__dots[#spec.__dots + 1] = bt
        x = x + 24
    end
    r.__labelFS = l
    settleRowTag(r)
    return r
end

function H.row(card, spec, w)
    local kind = spec.kind
    local rf
    if kind == "note" then rf = H.note(card, spec, w)
    elseif kind == "toggle" then rf = H.toggle(card, spec, w)
    elseif kind == "select" then rf = H.select(card, spec, w)
    elseif kind == "stepper" then rf = H.stepper(card, spec, w)
    elseif kind == "button" then rf = H.button(card, spec, w)
    elseif kind == "swatch" then rf = H.swatch(card, spec, w)
    else rf = H.note(card, spec, w) end
    if rf and rf.__labelFS then
        rf.__labelFS:SetJustifyH("LEFT")
        if Skin and not (H.building and H.building.capture) then
            Skin.Register(rf.__labelFS, "rowLabel", {size = 14})
        end
    end
    if rf and spec.dim then
        rf:SetAlpha(0.40)
        rf.__dim = true
    end
    if rf and H.building and H.indexing and kind ~= "note" and (not Skin or H.building.capture) then
        H.recordIndex(rf, spec)
    end
    return rf
end

function H.filter(pf, q)
    if not pf then return end
    local ql = string.lower(q or "")
    local cards = {}
    for _, ch in ipairs({ pf:GetChildren() }) do
        if ch.__isSection then
            cards[#cards + 1] = ch
        else
            for _, sc in ipairs({ ch:GetChildren() }) do
                if sc.__isSection then cards[#cards + 1] = sc end
            end
        end
    end
    for _, card in ipairs(cards) do
        local any = false
        for _, row in ipairs({ card:GetChildren() }) do
            if row.__label then
                local hit = (ql == "") or (string.find(string.lower(row.__label), ql, 1, true) ~= nil)
                    or (string.find(string.lower(H.T(row.__label)), ql, 1, true) ~= nil)
                row:SetShown(hit)
                if hit then any = true end
            end
        end
        card:SetShown((ql == "") or any)
    end
end

H.ALIAS = {
    { "提示框", "tooltip", "鼠标提示", "鼠标" },
    { "缩放", "scale", "大小", "尺寸" },
    { "图钉", "pin", "标记" },
    { "重载", "reload", "reloadui", "重启" },
    { "关于", "about" },
    { "睡袋", "bag", "背包" },
    { "提醒", "reminder", "待办" },
    { "快捷栏", "quickbar", "快捷按钮", "快捷" },
    { "主题", "theme", "配色" },
    { "描边", "ring", "边框" },
    { "音效", "sound", "声音", "音量" },
    { "小地图", "minimap" },
    { "地图", "map" },
    { "图标", "icon" },
    { "技能", "spell" },
    { "天赋", "talent" },
    { "自动", "auto" },
    { "专业", "profession" },
    { "装备", "gear" },
    { "任务", "quest" },
    { "坐标", "coord" },
    { "颜色", "color" },
}

H.PINYIN = {
    ["提示框"] = "tishikuang tsk",
    ["鼠标提示"] = "shubiaotishi sbt",
    ["缩放"] = "suofang sf",
    ["界面缩放"] = "jiemiansuofang jmsf",
    ["图钉"] = "tubing tb",
    ["重载"] = "chongzai cz",
    ["主题"] = "zhuti zt",
    ["描边"] = "miaobian mb",
    ["快捷栏"] = "kuaijielan kjl",
    ["音效"] = "yinxiaoyx",
    ["小地图"] = "xiaoditu xdt",
    ["地图"] = "ditu dt",
    ["技能"] = "jineng jn",
    ["天赋"] = "tianfu tf",
    ["自动"] = "zidong zd",
    ["专业"] = "zhuanye zy",
    ["装备"] = "zhuangbei zb",
    ["任务"] = "renwu rw",
    ["提醒"] = "tixing tx",
    ["关于"] = "guanyu gy",
    ["睡袋"] = "shuidai sd",
    ["探索"] = "tansuo ts",
    ["增益"] = "zengyi zey",
    ["图标"] = "tubiao tb",
    ["坐标"] = "zuobiao zb",
    ["颜色"] = "yanse ys",
    ["大小"] = "daxiao dx",
    ["关闭"] = "guanbi gb",
    ["显示"] = "xianshi xs",
}

H.FILLER = {
    ["怎么"] = true, ["怎样"] = true, ["如何"] = true, ["什么"] = true, ["哪里"] = true,
    ["在哪"] = true, ["可以"] = true, ["请问"] = true, ["为什么"] = true, ["吗"] = true,
    ["呢"] = true, ["的"] = true, ["了"] = true, ["是"] = true, ["我"] = true, ["想"] = true,
    ["要"] = true, ["把"] = true, ["请"] = true, ["有没有"] = true,
}

do
    local add = {}
    for w in pairs(H.FILLER) do add[#add + 1] = H.T(w) end
    for _, w in ipairs(add) do H.FILLER[w] = true end
end

H.EFILLER = {
    ["how"] = true, ["do"] = true, ["i"] = true, ["the"] = true, ["to"] = true, ["turn"] = true,
    ["off"] = true, ["on"] = true, ["show"] = true, ["hide"] = true, ["me"] = true, ["my"] = true,
    ["can"] = true, ["where"] = true, ["what"] = true, ["is"] = true, ["are"] = true, ["a"] = true,
    ["an"] = true, ["for"] = true, ["of"] = true, ["setting"] = true, ["settings"] = true,
    ["option"] = true, ["please"] = true, ["and"] = true,
}

H.SEARCH_FIELDS = { { "label", 100 }, { "aliasText", 55 }, { "key", 42 }, { "help", 28 }, { "tabName", 26 }, { "pageTitle", 22 }, { "section", 18 } }

function H.isCJK(s)
    if not s then return false end
    local i = 1
    while i <= #s do
        if string.byte(s, i) >= 128 then return true end
        i = i + 1
    end
    return false
end

function H.tokenize(q)
    local s = string.lower(q or "")
    for _, p in ipairs({ "？", "！", "，", "。", "、", "：", "；", "（", "）", "【", "】", "《", "》", "「", "」", "『", "』", "“", "”", "‘", "’" }) do
        s = string.gsub(s, p, " ")
    end
    s = string.gsub(s, "%p", " ")
    local out = {}
    for w in string.gmatch(s, "%S+") do out[#out + 1] = w end
    return out
end

function H.effectiveTokens(q)
    local raw = H.tokenize(q)
    if #raw == 0 then return {} end
    local non = {}
    for _, t in ipairs(raw) do
        if not H.FILLER[t] and not H.EFILLER[t] then non[#non + 1] = t end
    end
    if #non > 0 then return non end
    return raw
end

function H.osa(a, b)
    a = a or ""
    b = b or ""
    local n, m = #a, #b
    if math.abs(n - m) > 2 then return 9 end
    local prev0, prev1, cur = {}, {}, {}
    for j = 0, m do prev0[j] = j end
    for i = 1, n do
        cur = { [0] = i }
        for j = 1, m do
            local c = 0
            if string.byte(a, i) ~= string.byte(b, j) then c = 1 end
            local v = prev0[j - 1] + c
            if prev0[j] + 1 < v then v = prev0[j] + 1 end
            if cur[j - 1] + 1 < v then v = cur[j - 1] + 1 end
            if i > 1 and j > 1 and string.byte(a, i) == string.byte(b, j - 1) and string.byte(a, i - 1) == string.byte(b, j) then
                local t = prev1[j - 2]
                if t ~= nil then t = t + 1; if t < v then v = t end end
            end
            cur[j] = v
        end
        prev1 = prev0
        prev0 = cur
    end
    return prev0[m]
end

function H.fieldMatchToken(tok, text)
    local t = string.lower(text or "")
    if t == "" then return 0 end
    if H.isCJK(tok) then
        if string.find(t, tok, 1, true) then return 1 end
        return 0
    end
    local best = 0
    for w in string.gmatch(t, "[a-z0-9]+") do
        if w == tok then return 1 end
        if #tok >= 2 and string.sub(w, 1, #tok) == tok then
            if 0.82 > best then best = 0.82 end
        elseif #tok >= 3 and string.find(w, tok, 1, true) then
            if 0.62 > best then best = 0.62 end
        elseif #tok >= 4 and H.osa(w, tok) <= 1 then
            if 0.55 > best then best = 0.55 end
        end
    end
    return best
end

function H.scoreRecord(rec, toks)
    local total = 0
    for _, tok in ipairs(toks) do
        local best = 0
        for _, f in ipairs(H.SEARCH_FIELDS) do
            local m = H.fieldMatchToken(tok, rec[f[1]])
            if m > 0 and f[2] * m > best then best = f[2] * m end
        end
        if best <= 0 then return 0 end
        total = total + best
    end
    local lab = string.lower(rec.label or "")
    local allIn = true
    for _, t in ipairs(toks) do
        if not string.find(lab, t, 1, true) then allIn = false; break end
    end
    if allIn then total = total + 25 end
    if lab == table.concat(toks) then total = total + 15 end
    return total
end

function H.search(q)
    local toks = H.effectiveTokens(q)
    if #toks == 0 then return {} end
    local scope = toks[1]
    local out = {}
    for i, rec in ipairs(H.index) do
        local sc = H.scoreRecord(rec, toks)
        if sc > 0 then
            if rec.pageTitle == scope then sc = sc + 30 end
            out[#out + 1] = { rec = rec, score = sc, idx = i }
        end
    end
    table.sort(out, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        local la = #(a.rec.label or "")
        local lb = #(b.rec.label or "")
        if la ~= lb then return la < lb end
        return a.idx < b.idx
    end)
    return out
end

function H.valueText(rec)
    if not rec then return "" end
    if rec.kind == "button" then return "动作" end
    if not rec.get then return "" end
    local ok, v = pcall(rec.get)
    if not ok then return "" end
    if rec.kind == "toggle" then
        if v then return "开" end
        return "关"
    end
    if rec.kind == "select" or rec.kind == "swatch" then
        if rec.options then
            for _, o in ipairs(rec.options) do
                if o[1] == v then return tostring(o[2]) end
            end
        end
        return tostring(v)
    end
    if rec.kind == "stepper" then
        return tostring(v) .. (rec.unit or "")
    end
    return tostring(v)
end

function H.markText(text, toks)
    text = text or ""
    if not toks or #toks == 0 then return text end
    local lower = string.lower(text)
    local ranges = {}
    for _, tok in ipairs(toks) do
        if tok ~= "" then
            local tl = string.lower(tok)
            local init = 1
            while true do
                local s, e = string.find(lower, tl, init, true)
                if not s then break end
                ranges[#ranges + 1] = { s, e }
                init = e + 1
            end
        end
    end
    if #ranges == 0 then return text end
    table.sort(ranges, function(a, b)
        if a[1] ~= b[1] then return a[1] < b[1] end
        return a[2] < b[2]
    end)
    local parts = {}
    local pos = 1
    local i = 1
    while i <= #ranges do
        local s, e = ranges[i][1], ranges[i][2]
        local j = i + 1
        while j <= #ranges and ranges[j][1] <= e + 1 do
            if ranges[j][2] > e then e = ranges[j][2] end
            j = j + 1
        end
        if s > pos then parts[#parts + 1] = string.sub(text, pos, s - 1) end
        parts[#parts + 1] = (_G.DF_NS.VisualComp.Code("ffd100")) .. string.sub(text, s, e) .. "|r"
        pos = e + 1
        i = j
    end
    if pos <= #text then parts[#parts + 1] = string.sub(text, pos) end
    return table.concat(parts)
end

function H.aliasTextFor(label, alias)
    local parts = {}
    if type(alias) == "table" then
        for _, a in ipairs(alias) do parts[#parts + 1] = a end
    elseif type(alias) == "string" then
        parts[#parts + 1] = alias
    end
    for _, grp in ipairs(H.ALIAS) do
        local hit = false
        for _, w in ipairs(grp) do
            if string.find(label, w, 1, true) then hit = true; break end
        end
        if hit then
            for _, w in ipairs(grp) do parts[#parts + 1] = w end
        end
    end
    for k, v in pairs(H.PINYIN) do
        if string.find(label, k, 1, true) then parts[#parts + 1] = v end
    end
    -- 显示文字有译文时，原文和译文都能搜到
    for i = 1, #parts do
        local v = H.T(parts[i])
        if v ~= parts[i] then parts[#parts + 1] = v end
    end
    if H.T(label) ~= label then parts[#parts + 1] = label end
    return table.concat(parts, " ")
end

function H.recordIndex(rf, spec)
    local b = H.building
    if not b or not spec or not spec.label then return end
    H.index[#H.index + 1] = {
        pageKey = b.page.key,
        pageTitle = H.T(b.page.title),
        group = H.T(b.page.group),
        ti = b.ti,
        tabName = H.T(b.tabName),
        section = H.T(b.section or ""),
        rawSection = b.section or "",
        kind = spec.kind,
        label = H.T(spec.label),
        rawLabel = spec.label,
        help = spec.help and (spec.tag and (H.T(spec.help) .. " " .. spec.tag) or H.T(spec.help)) or spec.tag,
        key = spec.key,
        unit = spec.unit,
        options = spec.options,
        get = spec.get,
        aliasText = H.aliasTextFor(spec.label, spec.alias),
        rowFrame = rf,
        labelFS = rf.__labelFS,
    }
end

local function captureTab(page, ti, sandbox, w)
    local pf = CreateFrame("Frame", nil, sandbox)
    pf:SetWidth(w)
    local body = CreateFrame("Frame", nil, pf)
    body:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, 0)
    body:SetWidth(w)
    local prevB = H.building
    H.building = { page = page, ti = ti, tabName = page.tabs[ti].name, capture = true }
    pcall(page.tabs[ti].build, body, w)
    H.building = prevB
end

function H.buildIndex()
    if H.indexReady then return end
    if H.indexBuilding then return end
    H.indexBuilding = true
    H.indexing = true
    local sandbox = H.__indexSandbox
    if not sandbox then
        sandbox = CreateFrame("Frame", nil, win)
        sandbox:Hide()
        sandbox.__dfSkinIgnore = true
        H.__indexSandbox = sandbox
    end
    local tasks = {}
    for _, p in ipairs(pages) do
        for ti = 1, #p.tabs do
            tasks[#tasks + 1] = { p, ti }
        end
    end
    local pos = 0
    local n = #tasks
    local function step()
        local t0 = debugprofilestop and debugprofilestop() or 0
        while pos < n do
            if debugprofilestop and (debugprofilestop() - t0) > 2 then break end
            pos = pos + 1
            local tk = tasks[pos]
            pcall(captureTab, tk[1], tk[2], sandbox, SCROLL_W)
        end
        if pos < n then
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0, step)
            else
                step()
            end
        else
            H.indexing = nil
            H.indexBuilding = nil
            H.indexReady = true
            if ns and type(ns.__settingsIndexDone) == "function" then pcall(ns.__settingsIndexDone) end
        end
    end
    step()
end

function H.dropShown()
    return (H.dropFrame and H.dropFrame:IsShown()) and true or false
end

function H.hideDrop()
    if H.dropFrame then H.dropFrame:Hide() end
    H.sel = 0
    H.paintLit()
end

function H.fitResult(row,native)
    local all = row.goFS ~= nil
    local lab,crumb,val = row.labelFS,row.crumbFS,row.valFS
    if native then
        local room = row:GetWidth() - (all and 92 or 8) - val:GetWidth() - 18
        Skin.FitLabel(lab,room,all and not row.rec and 12 or 14,12)
        Skin.FitLabel(crumb,room,12,11)
        Skin.FitLabel(val,val:GetWidth(),12,11)
    else
        local w = all and SCROLL_W-200 or 250
        lab:SetWidth(w)
        lab:SetFont(FONT,all and not row.rec and 12 or 14,"")
        crumb:SetWidth(w)
        crumb:SetFont(FONT,12,"")
        val:SetFont(FONT,12,"")
        crumb:SetWordWrap(true)
        val:SetWordWrap(true)
    end
    if all then
        local hot = row.rec and row:IsVisible() and row:IsMouseOver() or false
        row.hl:SetShown(not native and hot)
        Skin.CardHover(row,hot)
    end
end

function H.paintLit()
    if not H.dropRows then return end
    for i, row in ipairs(H.dropRows) do
        local sel = row:IsShown() and i == H.sel
        if Skin then Skin.Select(row,sel) end
        if row.hl then row.hl:SetShown(sel and not (Skin and Skin.IsActive())) end
    end
end

function H.layoutDrop(n)
    if not H.dropFrame then return end
    n = math.max(1, math.min(n or 1, H.DROP_ROWS))
    H.dropFrame:SetHeight(6 + n * H.DROP_ROW_H + 34)
end

function H.renderDrop(q)
    local toks = H.effectiveTokens(q)
    H.matches = H.search(q)
    local matches = H.matches
    local n = #matches
    if n == 0 then
        for i = 1, H.DROP_ROWS do
            H.dropRows[i].rec = nil
            H.dropRows[i]:Hide()
        end
        H.dropEmpty:Show()
        H.dropFoot:Hide()
        H.dropFrame:SetHeight(52)
        H.sel = 0
    else
        H.dropEmpty:Hide()
        H.dropFoot:Show()
        local shown = math.min(n, H.DROP_ROWS)
        for i = 1, H.DROP_ROWS do
            local row = H.dropRows[i]
            if i <= shown then
                local rec = matches[i].rec
                row.rec = rec
                row.labelFS:SetText(H.markText(rec.label, toks))
                local crumb = rec.pageTitle .. " · " .. rec.tabName
                if rec.section and rec.section ~= "" then crumb = crumb .. " · " .. rec.section end
                row.crumbFS:SetText(crumb)
                row.valFS:SetText(H.T(H.valueText(rec)))
                if Skin and Skin.IsActive() then H.fitResult(row,true) end
                row:Show()
            else
                row.rec = nil
                row:Hide()
            end
        end
        H.dropFoot.fs:SetText(string.format(H.T("查看全部 %d 项结果  ·  上下键选择 · Enter 跳转 · Esc 关闭"), n))
        H.layoutDrop(shown)
        if H.sel < 1 then H.sel = 1 end
        if H.sel > shown then H.sel = shown end
    end
    H.paintLit()
end

function H.globalSearch(q)
    if Skin and Skin.IsActive() and H.seeFrame and H.seeFrame:IsShown() then H.closeSeeAll() end
    q = q or ""
    if q == "" then
        H.searchActive = false
        H.hideDrop()
        return
    end
    H.buildIndex()
    H.searchActive = true
    H.renderDrop(q)
    if H.dropFrame then H.dropFrame:Show() end
end

function H.flash(row)
    if not row then return end
    local t = row.__flash
    if not t then
        t = row:CreateTexture(nil, "OVERLAY")
        t:SetAllPoints()
        t:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.95, 0.78, 0.35, 0.30))
        t:SetDrawLayer("OVERLAY", 7)
        row.__flash = t
    end
    t:SetAlpha(1)
    t:Show()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.9, function()
            if t then
                t:SetAlpha(0)
                t:Hide()
            end
        end)
    end
end

function H.findLiveRow(rec)
    if not rec then return nil end
    local ck = (rec.pageKey or "") .. "#" .. (rec.ti or 1)
    local pf = tabFrames[ck]
    if not pf then return nil end
    local sections = {}
    for _, ch in ipairs({ pf:GetChildren() }) do
        if ch.__isSection then
            sections[#sections + 1] = ch
        else
            for _, sc in ipairs({ ch:GetChildren() }) do
                if sc.__isSection then sections[#sections + 1] = sc end
            end
        end
    end
    local fallback
    for _, card in ipairs(sections) do
        local secok = (not rec.rawSection or rec.rawSection == "") or (card.__secTitle == rec.rawSection)
        for _, r in ipairs({ card:GetChildren() }) do
            if r.__label == rec.rawLabel then
                if secok then return r end
                if not fallback then fallback = r end
            end
        end
    end
    return fallback
end

function H.jump(rec)
    if not rec or not rec.pageKey then return end
    H.searchActive = true
    H.hideDrop()
    if H.seeFrame then H.seeFrame:Hide() end
    SW.Select(rec.pageKey)
    SW.SelectTab(rec.ti)
    local pf = H.ensureFrame(currentPage, rec.ti)
    if pf then H.filter(pf, "") end
    local row = H.findLiveRow(rec)
    if row and contentChild and contentScroll then
        local ok, delta = pcall(function() return contentChild:GetTop() - row:GetTop() end)
        if ok and delta then
            local vh = (contentScroll.GetHeight and contentScroll:GetHeight()) or 0
            local ch = (contentChild.GetHeight and contentChild:GetHeight()) or 0
            local maxr = ch - vh
            if maxr < 0 then maxr = 0 end
            if maxr <= 0 then
                local gr = (contentScroll.GetVerticalScrollRange and contentScroll:GetVerticalScrollRange()) or 0
                if gr and gr > maxr then maxr = gr end
            end
            local s = (contentScroll.GetVerticalScroll and contentScroll:GetVerticalScroll()) or 0
            local rowH = (row.GetHeight and row:GetHeight()) or 0
            local topInView = delta - s
            local target = s
            if topInView < 0 then
                target = delta - 8
            elseif topInView + rowH > vh then
                target = delta + rowH - vh + 8
            end
            if target < 0 then target = 0 end
            if target > maxr then target = maxr end
            contentScroll:SetVerticalScroll(target)
        end
        H.flash(row)
    end
    H.searchActive = false
    if searchBox then
        if searchBox.ClearFocus then searchBox:ClearFocus() end
        searchBox:SetText("")
    end
    if searchHolder then searchHolder:SetShown(true) end
end

function H.seeGetRow(i)
    local row = H.seeRows[i]
    if row then return row end
    row = CreateFrame("Button", nil, H.seeChild)
    row:SetWidth(SCROLL_W - 20)
    row:SetHeight(34)
    local hl = row:CreateTexture(nil, "BACKGROUND")
    hl:SetAllPoints()
    hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.83, 0.66, 0.33, 0.12))
    hl:Hide()
    row.hl = hl
    local lab = H.fs(row, 14, { 0.93, 0.94, 0.96 })
    lab:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -4)
    lab:SetWidth(SCROLL_W - 200)
    lab:SetJustifyH("LEFT")
    lab:SetWordWrap(false)
    row.labelFS = lab
    local crumb = H.fs(row, 12, C.dim)
    crumb:SetPoint("TOPLEFT", lab, "BOTTOMLEFT", 0, -2)
    crumb:SetWidth(SCROLL_W - 200)
    crumb:SetJustifyH("LEFT")
    row.crumbFS = crumb
    local val = H.fs(row, 12, { 0.72, 0.74, 0.78 })
    val:SetPoint("TOPRIGHT", row, "TOPRIGHT", -92, -6)
    val:SetWidth(140)
    val:SetJustifyH("RIGHT")
    row.valFS = val
    local go = H.fs(row, 12, { 0.90, 0.77, 0.52 })
    go:SetPoint("TOPRIGHT", row, "TOPRIGHT", -10, -6)
    go:SetWidth(64)
    go:SetJustifyH("RIGHT")
    go:SetText(H.T("跳转 >"))
    row.goFS = go
    row:SetScript("OnClick", function() if row.rec then H.jump(row.rec) end end)
    if Skin then Skin.Register(row,"listRow") end
    row:SetScript("OnEnter", function()
        if not row.rec then return end
        if Skin and Skin.IsActive() then Skin.CardHover(row,true) else row.hl:Show() end
    end)
    row:SetScript("OnLeave", function()
        if Skin then Skin.CardHover(row,false) end
        row.hl:Hide()
    end)
    H.seeRows[i] = row
    return row
end

function H.buildSeeAll()
    if H.seeFrame then return end
    local f = CreateFrame("Frame", nil, win, "BackdropTemplate")
    f:SetPoint("TOPLEFT", contentScroll, "TOPLEFT", 0, 0)
    f:SetPoint("BOTTOMRIGHT", contentScroll, "BOTTOMRIGHT", 0, 0)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(win:GetFrameLevel() + 20)
    f:EnableMouse(true)
    f:Hide()
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(f, 8, "both", ns.hui.layer and ns.hui.layer.L1 or nil)
    else
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.99))
        f:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    H.seeFrame = f
    local title = H.fs(f, 15, { 0.96, 0.93, 0.86 })
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -12)
    title:SetWidth(SCROLL_W - 120)
    title:SetJustifyH("LEFT")
    H.seeTitle = title
    local sub = H.fs(f, 12, C.dim)
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
    sub:SetWidth(SCROLL_W - 120)
    sub:SetJustifyH("LEFT")
    H.seeSub = sub
    local back = ns.CreateButton(f)
    back:SetSize(72, 24)
    back:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -10)
    local bfs = back:GetFontString()
    if bfs then
        bfs:SetFont(FONT, 14, "")
        bfs:SetTextColor(1, 1, 1)
        bfs:SetText(H.T("返回"))
    end
    back:SetScript("OnClick", function() H.closeSeeAll() end)
    local sf = CreateFrame("ScrollFrame", nil, f)
    sf:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -52)
    sf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local maxr = self:GetVerticalScrollRange() or 0
        if maxr <= 0 then return end
        local cur = (self:GetVerticalScroll() or 0) - delta * 40
        self:SetVerticalScroll(math.max(0, math.min(maxr, cur)))
    end)
    local child = CreateFrame("Frame", nil, sf)
    child:SetWidth(SCROLL_W - 20)
    child:SetHeight(10)
    sf:SetScrollChild(child)
    H.seeScroll = sf
    H.seeChild = child
    H.seeRows = {}
end

function H.fitResultHeader(native)
    if native then
        Skin.FitLabel(H.seeTitle,SCROLL_W-120,15,12)
        Skin.FitLabel(H.seeSub,SCROLL_W-120,12,11)
    else
        H.seeTitle:SetFont(FONT,15,"")
        H.seeSub:SetFont(FONT,12,"")
        H.seeTitle:SetWordWrap(true)
        H.seeSub:SetWordWrap(true)
    end
end

function H.closeSeeAll()
    if H.seeFrame then H.seeFrame:Hide() end
end

function H.openSeeAll()
    if not H.seeFrame then H.buildSeeAll() end
    local q = (searchBox and searchBox:GetText()) or ""
    local toks = H.effectiveTokens(q)
    local matches = H.search(q)
    H.hideDrop()
    H.seeTitle:SetText(q ~= "" and (H.T("搜索：") .. q) or H.T("搜索：（空）"))
    local sub = string.format(H.T("%d 项设置匹配"), #matches)
    if #toks > 0 then sub = sub .. string.format(H.T("（关键词：%s）"), table.concat(toks, " / ")) end
    H.seeSub:SetText(sub)
    if Skin and Skin.IsActive() then H.fitResultHeader(true) end
    local entries = {}
    if #matches == 0 then
        entries[1] = { header = true, title = H.T("没有找到匹配的设置。") }
    else
        local order = {}
        local gmap = {}
        for _, m in ipairs(matches) do
            local rec = m.rec
            local gk = rec.pageKey .. "#" .. rec.ti
            local g = gmap[gk]
            if not g then
                g = { title = rec.pageTitle .. " · " .. rec.tabName, items = {} }
                gmap[gk] = g
                order[#order + 1] = gk
            end
            g.items[#g.items + 1] = rec
        end
        for _, gk in ipairs(order) do
            local g = gmap[gk]
            entries[#entries + 1] = { header = true, title = g.title }
            for _, rec in ipairs(g.items) do
                entries[#entries + 1] = { header = false, rec = rec }
            end
        end
    end
    local y = 0
    for i, e in ipairs(entries) do
        local row = H.seeGetRow(i)
        if e.header then
            row:SetHeight(26)
            row.labelFS:SetFont(FONT, 12, "")
            row.labelFS:SetTextColor(_G.DF_NS.VisualComp.RGB(0.88, 0.77, 0.52))
            row.labelFS:SetText(e.title)
            row.crumbFS:SetText("")
            row.valFS:SetText("")
            row.goFS:SetText("")
            row.rec = nil
        else
            row:SetHeight(34)
            row.labelFS:SetFont(FONT, 14, "")
            row.labelFS:SetTextColor(_G.DF_NS.VisualComp.RGB(0.93, 0.94, 0.96))
            row.labelFS:SetText(H.markText(e.rec.label, toks))
            row.crumbFS:SetText(e.rec.section or "")
            row.valFS:SetText(H.T(H.valueText(e.rec)))
            row.goFS:SetText(H.T("跳转 >"))
            row.rec = e.rec
        end
        row:SetPoint("TOPLEFT", H.seeChild, "TOPLEFT", 0, -y)
        row:Show()
        if Skin and Skin.IsActive() then H.fitResult(row,true) end
        y = y + row:GetHeight()
    end
    for i = #entries + 1, #H.seeRows do H.seeRows[i]:Hide() end
    H.seeChild:SetHeight(math.max(y, 10))
    H.seeScroll:SetVerticalScroll(0)
    H.seeFrame:Show()
end

function H.buildSearchUI()
    if H.dropFrame then return end
    local df = CreateFrame("Frame", nil, win, "BackdropTemplate")
    df:SetWidth(380)
    df:SetHeight(60)
    df:SetPoint("TOPRIGHT", searchBox, "BOTTOMRIGHT", 0, -6)
    df:SetFrameStrata("DIALOG")
    df:SetFrameLevel(win:GetFrameLevel() + 40)
    df:EnableMouse(true)
    df:EnableMouseWheel(true)
    df:SetScript("OnMouseWheel", function() end)
    df:Hide()
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(df, 8, "both", ns.hui.layer and ns.hui.layer.L1 or nil)
    else
        df:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        df:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
        df:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    H.dropFrame = df
    H.dropRows = {}
    local rowh = H.DROP_ROW_H
    for i = 1, H.DROP_ROWS do
        local row = CreateFrame("Button", nil, df)
        row:SetHeight(rowh - 2)
        row:SetWidth(368)
        row:SetPoint("TOPLEFT", df, "TOPLEFT", 6, -6 - (i - 1) * rowh)
        local hl = row:CreateTexture(nil, "BACKGROUND")
        hl:SetAllPoints()
        hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.83, 0.66, 0.33, 0.18))
        hl:Hide()
        row.hl = hl
        local lab = H.fs(row, 14, { 0.93, 0.94, 0.96 })
        lab:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -4)
        lab:SetWidth(250)
        lab:SetJustifyH("LEFT")
        lab:SetWordWrap(false)
        row.labelFS = lab
        local crumb = H.fs(row, 12, C.dim)
        crumb:SetPoint("TOPLEFT", lab, "BOTTOMLEFT", 0, -2)
        crumb:SetWidth(250)
        crumb:SetJustifyH("LEFT")
        row.crumbFS = crumb
        local val = H.fs(row, 12, { 0.72, 0.74, 0.78 })
        val:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -5)
        val:SetWidth(104)
        val:SetJustifyH("RIGHT")
        row.valFS = val
        local idx = i
        if Skin then Skin.Register(row,"listRow") end
        row:SetScript("OnClick", function() if row.rec then H.jump(row.rec) end end)
        row:SetScript("OnEnter", function() H.sel = idx; H.paintLit() end)
        H.dropRows[i] = row
    end
    local empty = H.fs(df, 12, C.dim)
    empty:SetPoint("TOPLEFT", df, "TOPLEFT", 12, -14)
    empty:SetWidth(356)
    empty:SetJustifyH("LEFT")
    empty:SetText(H.T("没有找到匹配的设置，试试更短的关键词、英文或拼音首字母。"))
    empty:Hide()
    H.dropEmpty = empty
    local foot = CreateFrame("Button", nil, df)
    foot:SetHeight(24)
    foot:SetPoint("BOTTOMLEFT", df, "BOTTOMLEFT", 6, 5)
    foot:SetPoint("BOTTOMRIGHT", df, "BOTTOMRIGHT", -6, 5)
    local footfs = H.fs(foot, 12, { 0.90, 0.77, 0.52 })
    footfs:SetPoint("LEFT", foot, "LEFT", 6, 0)
    footfs:SetText("")
    foot.fs = footfs
    foot:SetScript("OnClick", function() H.openSeeAll() end)
    H.dropFoot = foot
    H.buildSeeAll()
end

function H.fitChoice(btn)
    local fs = btn:GetFontString()
    if fs then Skin.FitLabel(fs, btn:GetWidth() - (btn.__dfLook.showArrow and 24 or 8), 14, 11) end
end

local function fitSetting(r, native)
    local h = r.__h
    local label, help = r.__labelFS, r.__help
    if label and r.__reserve and not r.__inlineHelp then
        if native then
            local avail = r:GetWidth() - r.__reserve - 8
            if r.__tag then avail = avail - r.__tag:GetStringWidth() - 8 end
            Skin.FitLabel(label, avail, 14, 11)
        else
            label:SetWidth(0)
            label:SetWordWrap(true)
        end
    end
    if r.__choice then
        if native then H.fitChoice(r.__choice)
        else
            local fs = r.__choice:GetFontString()
            fs:SetWidth(0)
            fs:SetWordWrap(true)
            fs:SetFont(FONT,14,"")
        end
    end
    if help then
        if not r.__helpW then r.__helpW = help:GetWidth() end
        help:SetWidth(native and math.min(r.__helpW,r:GetWidth()-(r.__reserve or 0)-8) or r.__helpW)
        if native then h = math.max(h, 14 + label:GetStringHeight() + help:GetStringHeight()) end
    elseif native and r.__note then
        h = math.max(h, 10 + r.__note:GetStringHeight())
    end
    r:SetHeight(h)
    return h
end

local function chamferPanelBoxes(f, depth)
    if depth > 8 then return end
    for _, c in ipairs({f:GetChildren()}) do
        local r = c.__dfLook
        if r and r.role == "panel" then Skin.Chamfer(c,6) end
        chamferPanelBoxes(c, depth + 1)
    end
end

local function rowDivider(card, field, i)
    local list = card[field]
    if not list then
        list = {}
        card[field] = list
    end
    local t = list[i]
    if not t then
        t = card:CreateTexture(nil, "BORDER", nil, 1)
        H.divc(t)
        t:SetAlpha(0.42)
        list[i] = t
    end
    t:Show()
    return t
end

local function layoutCardRows(card, measure)
    local blocks = card.__rowBlocks or {}
    local y = -(card.__rowHdr or 36)
    local bounds = {}
    for bi, block in ipairs(blocks) do
        local rowH = 0
        for _, rf in ipairs(block.rows) do
            local h = measure(rf)
            if h > rowH then rowH = h end
        end
        for _, rf in ipairs(block.rows) do
            rf:SetHeight(rowH)
            rf:SetPoint("TOPLEFT", card, "TOPLEFT", rf.__rowX, y)
        end
        y = y - rowH
        if bi < #blocks then bounds[bi] = y end
    end
    local height = (-y) + PAD
    card:SetHeight(height)
    for bi = 1, math.max(#blocks - 1, 0) do
        local t = rowDivider(card, "__hDivs", bi)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, bounds[bi])
        t:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD, bounds[bi])
        t:SetHeight(1)
    end
    if card.__hDivs then
        for i = math.max(#blocks, 1), #card.__hDivs do card.__hDivs[i]:Hide() end
    end
    local used = 0
    for _, block in ipairs(blocks) do
        if #block.rows > used then used = #block.rows end
    end
    local ncols = card.__cols or 1
    local count = (ncols > 1 and used > 1) and (ncols - 1) or 0
    for i = 1, count do
        local x = PAD + i * (card.__colW + GAP) - GAP / 2
        local t = rowDivider(card, "__vDivs", i)
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", card, "TOPLEFT", x, -((card.__rowHdr or 36) - 8))
        t:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", x, PAD + 4)
        t:SetWidth(1)
    end
    if card.__vDivs then
        for i = count + 1, #card.__vDivs do card.__vDivs[i]:Hide() end
    end
    return height
end

function H.layoutSettings(pf, native)
    if Skin and pf then chamferPanelBoxes(pf, 0) end
    local body = pf.__body
    if not body or not body.__sections then return end
    if (pf.__nativeRows or false) == native and (not native or pf.__layoutGen == H.layoutGen) then return end
    pf.__nativeRows, pf.__layoutGen = native, H.layoutGen
    local shifts, growth = {}, 0
    for _,card in ipairs(body.__sections) do
        local x = card.__x
        local dy = card:GetWidth() == body:GetWidth() and growth or (shifts[x] or 0)
        card:SetPoint("TOPLEFT", body, "TOPLEFT", x, card.__y - dy)
        local height = layoutCardRows(card, function(r) return fitSetting(r,native) end)
        shifts[x] = dy + height - card.__baseH
        growth = math.max(growth,shifts[x])
    end
    local delta = growth - (pf.__growth or 0)
    pf.__growth = growth
    body:SetHeight(body:GetHeight()+delta)
    pf:SetHeight(pf:GetHeight()+delta)
end

local masterPills = setmetatable({}, { __mode = "k" })
local function placeMasterPill(cb, card)
    cb:ClearAllPoints()
    if Skin and Skin.IsActive() then
        cb:SetPoint("RIGHT", card, "TOPRIGHT", -(PAD + 4), -10)
    else
        cb:SetPoint("TOPRIGHT", card, "TOPRIGHT", -(PAD + 4), -8)
    end
end
if Skin and Skin.OnChange then
    Skin.OnChange(function()
        for cb, card in pairs(masterPills) do placeMasterPill(cb, card) end
    end)
end

function H.section(pf, y, w, sec, xoff)
    local card = H.card(pf, xoff or 0, y, w, sec.title)
    card.__isSection = true
    if H.building then H.building.section = sec.title end
    card.__secTitle = sec.title
    if sec.masterGet then
        local cb = CreateFrame("CheckButton", nil, card)
        cb:SetSize(36, 20)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(cb, 36, 20, { keepPill = true }) end
        masterPills[cb] = card
        placeMasterPill(cb, card)
        cb:SetChecked(sec.masterGet() and true or false)
        cb:SetScript("OnClick", function(self)
            ping()
            local nv = not (sec.masterGet() and true or false)
            if sec.masterSet then sec.masterSet(nv) end
            self:SetChecked(sec.masterGet() and true or false)
        end)
        card.__masterCb = cb
        if sec.onMasterCB then sec.onMasterCB(cb) end
    end
    local hdrH = 36
    local ncols = sec.single and 1 or (tonumber(sec.cols) or 2)
    local colW = math.floor((w - PAD * 2 - GAP * (ncols - 1)) / ncols)
    if Skin and pf.__page and not (H.building and H.building.capture) then
        pf.__sections = pf.__sections or {}
        pf.__sections[#pf.__sections + 1] = card
        card.__x, card.__y, card.__cols, card.__rows = xoff or 0, y, ncols, {}
    end
    card.__cols, card.__colW, card.__rowHdr = ncols, colW, hdrH
    local blocks = {}
    local open
    local function flush()
        if open then
            blocks[#blocks + 1] = open
            open = nil
        end
    end
    for _, spec in ipairs(sec.rows) do
        if spec.full then
            flush()
            local rf = H.row(card, spec, w - PAD * 2)
            if card.__rows then card.__rows[#card.__rows+1] = rf end
            rf.__rowX = PAD
            blocks[#blocks + 1] = { rows = { rf }, full = true }
        else
            if not open then open = { rows = {} } end
            local col = #open.rows + 1
            local x = PAD + (col - 1) * (colW + GAP)
            local rf = H.row(card, spec, colW)
            if card.__rows then card.__rows[#card.__rows+1] = rf end
            rf.__rowX, rf.__column = x, col
            open.rows[col] = rf
            if col >= ncols then flush() end
        end
    end
    flush()
    card.__rowBlocks = blocks
    local height = layoutCardRows(card, function(r) return r.__h end)
    if card.__rows then card.__baseH = height end
    return y - height - 8
end

function H.previewTheme(pf, y, w)
    local card = H.card(pf, 0, y, w, Skin and "实时预览" or "示例控件 · 强调色随主题实时变化", 12)
    card:SetHeight(100)
    local xs = { 20, 190, 360 }
    local labs = { "开关一", "开关二", "开关三" }
    for i = 1, 3 do
        local cb = CreateFrame("CheckButton", nil, card)
        cb:SetSize(36, 20)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(cb, 36, 20) end
        cb:SetPoint("TOPLEFT", card, "TOPLEFT", xs[i] + 50, -40)
        cb:SetChecked(i ~= 2)
        local l = H.fs(card, 12, C.txt)
        l:SetPoint("RIGHT", cb, "LEFT", -8, 0)
        l:SetText(H.T(labs[i]))
    end
    local lab = H.fs(card, 12, C.note)
    lab:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    lab:SetText(H.T(Skin and "点击这些开关可以预览效果，不会更改手册功能。" or "这些就是插件里真实使用的开关样式。"))
    return y - 100
end

function H.makeLootCard(parent, id, x, y, mode, modeLabel)
    local RING_DIR = "Interface/AddOns/DungeonsForever/Media/LibHUI/"
    local RING_TEX = RING_DIR .. "HUIRoundRectRing"
    local RING_TEX_GLOW = RING_DIR .. "HUIRoundRectRingGlow"
    local card = CreateFrame("Frame", nil, parent)
    card:SetSize(176, 96)
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    local icon = CreateFrame("Frame", nil, card)
    icon:SetSize(44, 44)
    icon:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -4)
    local bg = icon:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.65)
    local tex = icon:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(tex) end
    local ring
    if mode == "glow" or mode == "line" then
        local pad = (mode == "glow") and 2 or 1
        ring = icon:CreateTexture(nil, "BORDER")
        ring:SetPoint("TOPLEFT", tex, "TOPLEFT", -pad, pad)
        ring:SetPoint("BOTTOMRIGHT", tex, "BOTTOMRIGHT", pad, -pad)
        ring:SetTexture((mode == "glow") and RING_TEX_GLOW or RING_TEX)
    end
    local nameFS = H.fs(card, 12, { 1, 1, 1 })
    nameFS:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
    nameFS:SetWidth(116)
    nameFS:SetJustifyH("LEFT")
    nameFS:SetText("物品 #" .. id)
    local ilvlFS = H.fs(card, 12, C.dim)
    ilvlFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -4)
    ilvlFS:SetText("")
    local modeFS = H.fs(card, 12, C.txt)
    modeFS:SetPoint("TOP", icon, "BOTTOM", 0, -8)
    modeFS:SetText(H.T(modeLabel or ""))
    local function paint()
        local nm, _, q, ilvl
        if C_Item and C_Item.GetItemInfo then nm, _, q, ilvl = C_Item.GetItemInfo(id) end
        local iconPath
        if C_Item and C_Item.GetItemInfoInstant then iconPath = select(5, C_Item.GetItemInfoInstant(id)) end
        if iconPath then tex:SetTexture(iconPath); tex:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
        if nm then nameFS:SetText(nm) end
        local r, g, b = 1, 1, 1
        if ns.hui and ns.hui.QColor then r, g, b = ns.hui.QColor(q or 3) end
        nameFS:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, b))
        if ring then ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b)) end
        if ilvl and ilvl > 0 then ilvlFS:SetText(string.format(H.T("物品等级 %d"), ilvl)) else ilvlFS:SetText("") end
    end
    paint()
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    C_Timer.After(0.6, paint)
    C_Timer.After(1.6, paint)
    return card
end

function H.previewRing(pf, y, w)
    local card = H.card(pf, 0, y, w)
    local ch = 150
    card:SetHeight(ch)
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(H.T("图标描边预览 · 三种样式（真实 5人本掉落装备卡，图标已按插件规则裁剪圆角）"))
    local specs = { { 11684, "glow", "柔光" }, { 12940, "line", "实线" }, { 17182, "none", "无描边" } }
    local xs = { 24, 226, 428 }
    for i, s in ipairs(specs) do
        H.makeLootCard(card, s[1], xs[i], -34, s[2], s[3])
    end
    return y - ch
end

local DFScan
local function ensureDFScan()
    if not DFScan then
        DFScan = CreateFrame("GameTooltip", "DFScanTip", WorldFrame, "GameTooltipTemplate")
        DFScan:SetOwner(WorldFrame, "ANCHOR_NONE")
        if ns.TipLines and ns.TipLines.ExcludeTip then pcall(ns.TipLines.ExcludeTip, DFScan) end
    end
    return DFScan
end

function H.itemReady(id)
    if C_Item and C_Item.IsItemDataCachedByID then
        local ok, c = pcall(C_Item.IsItemDataCachedByID, id)
        return ok and c and true or false
    end
    return (GetItemInfo and GetItemInfo(id) ~= nil) and true or false
end

function H.ensureItemCached(id, cb)
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    local scan = ensureDFScan()
    scan:ClearLines()
    scan:SetOwner(WorldFrame, "ANCHOR_NONE")
    scan:SetItemByID(id)
    if H.itemReady(id) then C_Timer.After(0.04, cb); return end
    local elapsed = 0
    local done = false
    local function hit()
        if done then return end
        done = true
        if H.itemReady(id) then C_Timer.After(0.04, cb) else cb() end
    end
    if C_Timer.NewTicker then
        local ticker
        ticker = C_Timer.NewTicker(0.05, function()
            elapsed = elapsed + 0.05
            if H.itemReady(id) then
                if ticker then ticker:Cancel() end
                hit()
            elseif elapsed >= 3 then
                if ticker then ticker:Cancel() end
                hit()
            end
        end)
    else
        local function poll()
            if done then return end
            elapsed = elapsed + 0.05
            if H.itemReady(id) then
                hit()
            elseif elapsed >= 3 then
                hit()
            else
                C_Timer.After(0.05, poll)
            end
        end
        C_Timer.After(0.05, poll)
    end
end

function H.tipSetShown(tt, on)
    if not tt then return end
    if on then
        if tt.SetOwner then pcall(tt.SetOwner, tt, tt.__card or UIParent, "ANCHOR_NONE") end
        if tt.ClearLines then pcall(tt.ClearLines, tt) end
        if tt.rec_id and tt.SetItemByID then pcall(tt.SetItemByID, tt, tt.rec_id) end
        if ns.TipLines and ns.TipLines.Augment then pcall(ns.TipLines.Augment, tt, { id = tt.rec_id }) end
        tt:SetFrameStrata("TOOLTIP")
        tt:SetAlpha(1)
        if tt.__card and tt.__card.__tips then
            H.layoutCard(tt.__card)
        else
            tt:ClearAllPoints()
            if tt.__card then tt:SetPoint("TOPLEFT", tt.__card, "TOPLEFT", tt.__px or 0, -32) end
            tt:SetScale(0.62)
        end
    else
        tt:ClearAllPoints()
        tt:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -6000, -6000)
        tt:SetAlpha(0)
        if tt.SetOwner then pcall(tt.SetOwner, tt, UIParent, "ANCHOR_NONE") end
    end
end

function H.previewTip(pf, y, w)
    local card = H.card(pf, 0, y, w)
    local H0 = 320
    card:SetHeight(H0)
    card.__h0 = H0
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(H.T("提示框预览（原生 · 真实物品）：5人本掉落装备"))
    H.activeTips = H.activeTips or {}
    pf.__tips = pf.__tips or {}
    local ids = { 11684, 12940, 17182 }
    local xs = { 16, 250, 478 }
    local st = { filled = 0, maxScaled = 0 }
    card.__tipst = st
    H.__tipPrevSeq = (H.__tipPrevSeq or 0)
    for i = 1, #ids do
        local id = ids[i]
        H.__tipPrevSeq = H.__tipPrevSeq + 1
        pcall(function()
            local anchor = CreateFrame("Frame", nil, card)
            anchor:SetSize(1, 1)
            anchor:SetPoint("TOPLEFT", card, "TOPLEFT", xs[i], -32)
            local tt = CreateFrame("GameTooltip", "DFSettingsTipPrev" .. H.__tipPrevSeq, UIParent, "GameTooltipTemplate")
            tt.__card = card
            tt.__px = xs[i]
            tt.rec_id = id
            tt:SetOwner(anchor, "ANCHOR_NONE")
            tt:SetScale(0.62)
            tt:SetFrameStrata("TOOLTIP")
            tt:SetAlpha(0)
            tt:ClearAllPoints()
            tt:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -6000, -6000)
            if not tt.__reg then
                tt.__reg = true
                pf.__tips[#pf.__tips + 1] = tt
                H.activeTips[#H.activeTips + 1] = tt
            end
            H.ensureItemCached(id, function()
                pcall(function()
                    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
                    tt.rec_id = id
                    H.tipSetShown(tt, (pf:IsShown() and win and win:IsShown()) and true or false)
                    st.filled = st.filled + 1
                    local hh = (tt:GetHeight() or 0) * 0.62
                    if hh > st.maxScaled then st.maxScaled = hh end
                    if st.filled >= #ids then H.previewTipFit(pf, card, H0, st.maxScaled) end
                end)
            end)
        end)
    end
    local lab = H.fs(card, 12, C.note)
    lab:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    lab:SetText(H.T("以上均为客户端原生提示框；开启对应内容开关后，会在真实物品提示里追加相应行。"))
    return y - H0 - 14
end

function H.previewTipFit(pf, card, H0, maxScaled)
    if not card then return end
    local need = 32 + (maxScaled or 0) + 34
    local newH = H0
    if need > H0 then newH = need end
    local cur = card.__h0 or H0
    if newH <= cur then return end
    local delta = newH - cur
    card.__h0 = newH
    pcall(function() card:SetHeight(newH) end)
    if pf and pf.__body then
        local bt = pf.__bodyTop0 or 0
        pcall(function() pf.__body:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, bt - (newH - H0)) end)
        pcall(function() pf:SetHeight((pf:GetHeight() or 0) + delta) end)
        if pf:IsShown() then pcall(function() contentChild:SetHeight(pf:GetHeight()) end) end
    end
end

function H.refreshPreviewTips(pf)
    if not pf or not pf.__tips then return end
    for _, tt in ipairs(pf.__tips or {}) do
        H.tipSetShown(tt, (tt.__card and tt.__card:IsShown() and win and win:IsShown()) and true or false)
    end
end

function H.layoutCard(card)
    if not card or not card.__tips then return end
    local tips = card.__tips
    local n = #tips
    if n == 0 then return end
    local U = card.__U or 100
    local P = card.__P or 14
    local G = card.__G or 14
    local topPad = card.__topPad or 32
    if n >= 2 then
        local t1 = tips[1]
        local t2 = tips[2]
        t1:ClearAllPoints()
        t1:SetPoint("TOPLEFT", card, "TOPLEFT", P, -topPad)
        t2:ClearAllPoints()
        t2:SetPoint("TOPLEFT", t1, "TOPRIGHT", G, 0)
        local w1 = t1:GetWidth() or 0
        local w2 = t2:GetWidth() or 0
        local den = w1 + w2
        if den > 0 then
            local s = math.min(0.62, (U - G) / den)
            if s <= 0 then s = 0.35 end
            t1:SetScale(s)
            t2:SetScale(s)
        elseif (card.__fitTries or 0) < 6 then
            card.__fitTries = (card.__fitTries or 0) + 1
            C_Timer.After(0, function() H.layoutCard(card) end)
        end
    else
        local t1 = tips[1]
        t1:ClearAllPoints()
        t1:SetPoint("TOPLEFT", card, "TOPLEFT", P, -topPad)
        local w1 = t1:GetWidth() or 0
        local s = 0.62
        if w1 > 0 and w1 * s > U then s = U / w1 end
        if s <= 0 then s = 0.35 end
        t1:SetScale(s)
    end
end

function H.previewSample(body, x, y, w, itemOrKind, pageFrame)
    if H.indexing then return y - 20 end
    pageFrame = pageFrame or body
    local itemId = itemOrKind
    if type(itemOrKind) ~= "number" then itemId = H.tipSampleId(itemOrKind) end
    local card = H.card(body, x or 0, y, w)
    local H0 = 340
    card:SetHeight(H0)
    card.__h0 = H0
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(H.T("预览（原生 · 真实物品）"))
    H.activeTips = H.activeTips or {}
    pageFrame.__tips = pageFrame.__tips or {}
    H.__tipPrevSeq = (H.__tipPrevSeq or 0) + 1
    local tt = CreateFrame("GameTooltip", "DFSettingsTipPrev" .. H.__tipPrevSeq, UIParent, "GameTooltipTemplate")
    tt.__card = card
    tt.__px = 14
    tt.rec_id = itemId
    tt:SetScale(0.62)
    tt:SetFrameStrata("TOOLTIP")
    tt:SetAlpha(0)
    tt:ClearAllPoints()
    tt:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -6000, -6000)
    if not tt.__reg then
        tt.__reg = true
        pageFrame.__tips[#pageFrame.__tips + 1] = tt
        H.activeTips[#H.activeTips + 1] = tt
    end
    H.ensureItemCached(itemId, function()
        pcall(function()
            if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, itemId) end
            tt.rec_id = itemId
            H.tipSetShown(tt, (pageFrame:IsShown() and win and win:IsShown()) and true or false)
        end)
    end)
    local lab = H.fs(card, 12, C.note)
    lab:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    lab:SetWidth(w - 28)
    lab:SetJustifyH("LEFT")
    lab:SetText(H.T("以上为客户端原生提示框；开启右侧对应开关后，会在真实物品提示里追加相应行。"))
    return y - H0 - 14
end

function H.previewArea(body, x, y, w, ids, pageFrame, cardH)
    if H.indexing then return y - 20 end
    pageFrame = pageFrame or body
    local card = H.card(body, x or 0, y, w)
    card:SetHeight(cardH or 340)
    card.__tips = {}
    card.__U = w - 28
    card.__P = 14
    card.__G = 14
    card.__topPad = 32
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(H.T("预览（原生 · 真实物品）"))
    H.activeTips = H.activeTips or {}
    pageFrame.__tips = pageFrame.__tips or {}
    for i = 1, #ids do
        local idOrKind = ids[i]
        local itemId = idOrKind
        if type(idOrKind) ~= "number" then itemId = H.tipSampleId(idOrKind) end
        H.__tipPrevSeq = (H.__tipPrevSeq or 0) + 1
        local tt = CreateFrame("GameTooltip", "DFSettingsTipPrev" .. H.__tipPrevSeq, UIParent, "GameTooltipTemplate")
        tt.__card = card
        tt.__px = card.__P
        tt.rec_id = itemId
        tt:SetScale(0.62)
        tt:SetFrameStrata("TOOLTIP")
        tt:SetAlpha(0)
        tt:ClearAllPoints()
        tt:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -6000, -6000)
        if not tt.__reg then
            tt.__reg = true
            pageFrame.__tips[#pageFrame.__tips + 1] = tt
            H.activeTips[#H.activeTips + 1] = tt
        end
        card.__tips[#card.__tips + 1] = tt
        H.ensureItemCached(itemId, function()
            pcall(function()
                if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, itemId) end
                tt.rec_id = itemId
                H.tipSetShown(tt, (pageFrame:IsShown() and win and win:IsShown()) and true or false)
            end)
        end)
    end
    local lab = H.fs(card, 12, C.note)
    lab:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    lab:SetWidth(w - 28)
    lab:SetJustifyH("LEFT")
    lab:SetText(H.T("以上为客户端原生提示框；开启右侧对应开关后，会在真实物品提示里追加相应行。"))
    return y - cardH
end

function H.tipSampleId(kind)
    local api
    if type(ns.EnsureProfAPI) == "function" then
        local ok, a = pcall(ns.EnsureProfAPI)
        if ok and type(a) == "table" then api = a end
    end
    if not api and type(ns.ProfAPI) == "table" then api = ns.ProfAPI end
    if kind == "recipe" and api then
        if type(api.EnsureRecipes) == "function" then pcall(api.EnsureRecipes) end
        if type(api.PatternIndex) == "function" and type(api.PatternTipLines) == "function" then
            local ok, idx = pcall(api.PatternIndex)
            if ok and type(idx) == "table" then
                local n = 0
                for id, e in pairs(idx) do
                    n = n + 1
                    if n > 300 then break end
                    if type(e) == "table" and type(e.r) == "table" and type(e.r[12]) == "table" then
                        local cnt = #e.r[12]
                        if cnt >= 2 and cnt <= 3 then
                            local okr, rows = pcall(api.PatternTipLines, id, nil)
                            if okr and type(rows) == "table" and #rows > 0 then return id end
                        end
                    end
                end
            end
        end
        return 11684
    end
    if kind == "crate" and api then
        if type(api.CratesList) == "function" and type(api.CrateTipLines) == "function" then
            local ok, cr = pcall(api.CratesList)
            if ok and type(cr) == "table" then
                for i = 1, #cr do
                    local c = cr[i]
                    local cid = type(c) == "table" and (c.itemID or c.id) or nil
                    if type(cid) == "number" then
                        local okr, rows = pcall(api.CrateTipLines, cid)
                        if okr and type(rows) == "table" and #rows > 0 then return cid end
                    end
                end
            end
        end
        if type(api.WritsList) == "function" and type(api.WritTipLines) == "function" then
            local ok, wr = pcall(api.WritsList)
            if ok and type(wr) == "table" then
                for i = 1, #wr do
                    local w = wr[i]
                    local wid = type(w) == "table" and (w.writItemID or w.item) or nil
                    if type(wid) == "number" then
                        local okr, rows = pcall(api.WritTipLines, wid)
                        if okr and type(rows) == "table" and #rows > 0 then return wid end
                    end
                end
            end
        end
        return 11684
    end
    return 11684
end

function H.tipToggle(k, label, pageFrame)
    return {
        kind = "toggle", label = label,
        get = function() return H.tip()[k] end,
        set = function(v)
            local c = H.tip(); c[k] = v
            if ns.TipLines and ns.TipLines.RefreshPreview then pcall(ns.TipLines.RefreshPreview) end
            if k == "vendorRec" and ns.BagArrow and ns.BagArrow.Refresh then pcall(ns.BagArrow.Refresh) end
            if pageFrame then pcall(H.refreshPreviewTips, pageFrame) end
        end,
    }
end

function H.tipShared(body, pageFrame, y, rightW, x)
    return H.section(body, y, rightW, {
        title = "预览 / 刷新", single = true,
        rows = {
            { kind = "button", label = "刷新提示框预览", full = true, text = "刷新", onClick = function()
                if ns.TipLines and ns.TipLines.RefreshPreview then pcall(ns.TipLines.RefreshPreview) end
                if pageFrame then pcall(H.refreshPreviewTips, pageFrame) end
            end },
        },
    }, x)
end

function H.previewReminders(pf, y, w)
    local card = H.card(pf, 0, y, w)
    local ch = 142
    card:SetHeight(ch)
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(H.T("地图待办提醒预览"))
    local orb = CreateFrame("Frame", nil, card)
    orb:SetSize(48, 48)
    orb:SetPoint("TOPLEFT", card, "TOPLEFT", 30, -36)
    local oc = orb:CreateTexture(nil, "ARTWORK")
    oc:SetAllPoints()
    oc:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.78, 0.62, 0.26, 0.95))
    local on = H.fs(orb, 18, { 0, 0, 0 })
    on:SetPoint("CENTER")
    on:SetText("3")
    local ol = H.fs(card, 12, C.note)
    ol:SetPoint("TOP", orb, "BOTTOM", 0, -6)
    ol:SetText(H.T("待办圆球"))
    local box = CreateFrame("Frame", nil, card, "BackdropTemplate")
    box:SetSize(w - 150, ch - 40)
    box:SetPoint("TOPLEFT", card, "TOPLEFT", 110, -30)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(box, 6, ns.hui.layer.L3, "both", true, 1)
    else
        box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        box:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.09, 0.10, 0.12, 1))
    end
    local lines = {
        { "书籍提醒 · 本图还有 2 本未收集", { 0.43, 0.78, 0.43 } },
        { "未接任务提醒 · 可接 1 个副本任务", { 0.55, 0.70, 0.95 } },
        { "副本追踪卡 · 时长 / 击杀 / 经验 / 金币", { 0.85, 0.72, 0.36 } },
        { "新副本提示 · 进入即提醒", { 0.62, 0.62, 0.62 } },
    }
    local yy = -12
    for _, ln in ipairs(lines) do
        local l = H.fs(box, 12, ln[2])
        l:SetPoint("TOPLEFT", box, "TOPLEFT", 10, yy)
        l:SetText(H.T(ln[1]))
        yy = yy - 24
    end
    return y - ch
end

function H.preview(pf, y, w, kind)
    if kind == "theme" then return H.previewTheme(pf, y, w) end
    if kind == "ring" then return H.previewRing(pf, y, w) end
    if kind == "reminders" then return H.previewReminders(pf, y, w) end
    return H.previewTip(pf, y, w)
end

function H.addPage(group, key, title, sub, tabs, preview)
    pages[#pages + 1] = { group = group, key = key, title = title, sub = sub, tabs = tabs, preview = preview }
end

function H.tabToggles()
    local list = {
        { "Dungeons", "5人本" }, { "Raids", "团本" }, { "Professions", "专业" },
        { "Explore", "探索" }, { "Collections", "藏品" }, { "Factions", "声望" },
        { "Bis", "BIS 配装" }, { "Tier", "职业指南" }, { "PvP", "PvP" },
        { "Gear", "装备库" }, { "QuestSearch", "搜索" },
    }
    local rows = {}
    for _, t in ipairs(list) do
        local k, label = t[1], t[2]
        rows[#rows + 1] = {
            kind = "toggle", label = label,
            get = function() return H.quick().tabs[k] ~= false end,
            set = function(v) H.setTab(k, v) end,
        }
    end
    return rows
end

P.general = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "界面", rows = {
        { kind = "stepper", label = "界面缩放", help = "60%–140%", unit = "%", min = 60, max = 140, step = 5,
          get = function() return H.uiDB().scale or 100 end,
          set = function(v) local db = ns.DB(); db.ui.scale = v; if ns.MainFrame then ns.MainFrame:SetScale(v / 100) end end },
        { kind = "select", label = "主界面层级", help = "越高越盖住其它界面",
          get = function() return H.uiDB().strata or "HIGH" end,
          set = function(v) local db = ns.DB(); db.ui.strata = v; if ns.MainFrame then ns.MainFrame:SetFrameStrata(v) end end,
          options = { { "LOW", "低层" }, { "MEDIUM", "中层" }, { "HIGH", "高层" }, { "DIALOG", "对话框层" } } },
    } })
    y = H.section(pf, y, w, { title = "快捷按钮栏", masterGet = function() return H.quick().on end, masterSet = function(v) local q = H.quick(); q.on = v; H.applyQuick() end, rows = {
        { kind = "toggle", label = "快捷按钮栏", get = function() return H.quick().on end, set = function(v) local q = H.quick(); q.on = v; H.applyQuick() end },
        { kind = "toggle", label = "推荐五人本", get = function() return H.quick().groups.dungeon end, set = function(v) local q = H.quick(); q.groups.dungeon = v; H.applyQuick() end },
        { kind = "toggle", label = "专业分组", get = function() return H.quick().groups.prof end, set = function(v) local q = H.quick(); q.groups.prof = v end },
        { kind = "toggle", label = "探索分组", get = function() return H.quick().groups.explore end, set = function(v) local q = H.quick(); q.groups.explore = v end },
        { kind = "toggle", label = "职业指南分组", get = function() return H.quick().groups.tier end, set = function(v) local q = H.quick(); q.groups.tier = v end },
    } })
    y = H.section(pf, y, w, { title = "标签页", rows = H.tabToggles() })
    return -y + 6
end

P.generalInterface = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "界面", rows = {
        { kind = "stepper", label = "界面缩放", help = "60%–140%", unit = "%", min = 60, max = 140, step = 5,
          get = function() return H.uiDB().scale or 100 end,
          set = function(v) local db = ns.DB(); db.ui.scale = v; if ns.MainFrame then ns.MainFrame:SetScale(v / 100) end end },
        { kind = "select", label = "主界面层级", help = "越高越盖住其它界面",
          get = function() return H.uiDB().strata or "HIGH" end,
          set = function(v) local db = ns.DB(); db.ui.strata = v; if ns.MainFrame then ns.MainFrame:SetFrameStrata(v) end end,
          options = { { "LOW", "低层" }, { "MEDIUM", "中层" }, { "HIGH", "高层" }, { "DIALOG", "对话框层" } } },
    } })
    return -y + 6
end

function H.quickCollect()
    local specs = {}
    if ns.QuickBar and ns.QuickBar.Collect then
        local ok, res = pcall(ns.QuickBar.Collect, ns.QuickBar)
        if ok and type(res) == "table" then specs = res end
    end
    return specs
end

function H.quickRowsInto(panel, w, specs)
    local rows = {}
    local ry = -34
    for i, s in ipairs(specs) do
        if s.grp then
            local hasRow = false
            for j = i + 1, #specs do
                local nx = specs[j]
                if nx.grp then break elseif nx.text then hasRow = true; break end
            end
            if hasRow then
                local h = H.fs(panel, 12, { 0.85, 0.72, 0.36 })
                h:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, ry)
                h:SetText(s.grp)
                rows[#rows + 1] = h
                ry = ry - 18
            end
        elseif s.text then
            local row = CreateFrame("Frame", nil, panel, "BackdropTemplate")
            row:SetSize(w - 16, 26)
            row:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, ry - 1)
            rows[#rows + 1] = row
            if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
                ns.hui.BuildRoundedBG(row, 6, ns.hui.layer.L2, "both", true, 1)
            end
            local tx = 10
            if s.icon then
                local ic = row:CreateTexture(nil, "ARTWORK")
                ic:SetSize(20, 20)
                ic:SetPoint("LEFT", row, "LEFT", 6, 0)
                pcall(function() ic:SetTexture(s.icon) end)
                if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ic) end
                tx = 32
            end
            local f = H.fs(row, 12, s.gold and { 0.85, 0.72, 0.36 } or { 0.9, 0.9, 0.9 })
            f:SetPoint("LEFT", row, "LEFT", tx, 0)
            f:SetText(s.text)
            ry = ry - 28
        end
    end
    if #specs == 0 then
        local e = H.fs(panel, 12, C.dim)
        e:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, ry)
        e:SetText(H.T("快捷栏当前为空"))
        rows[#rows + 1] = e
        ry = ry - 18
    end
    return rows, (-ry) + 10
end

function H.quickPreview(pf, x, y, w)
    local panel = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    panel:SetPoint("TOPLEFT", pf, "TOPLEFT", x, y)
    panel:SetWidth(w)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(panel, 8, "both", ns.hui.layer.L1)
    else
        panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        panel:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
    end
    local t = H.fs(panel, 14, C.hdr)
    t:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    t:SetText(H.T("快捷栏（真实内容）"))
    local line = panel:CreateTexture(nil, "ARTWORK")
    H.divc(line)
    line:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -31)
    line:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -31)
    line:SetHeight(1)
    local rows, height = H.quickRowsInto(panel, w, H.quickCollect())
    panel:SetHeight(height)
    local maxH = (PAGE_H or 524) - 8
    local effH = height
    if height > maxH then
        local sc = maxH / height
        if sc < 0.5 then sc = 0.5 end
        panel:SetScale(sc)
        effH = height * sc
    else
        panel:SetScale(1)
    end
    SW.quickPanel = panel
    SW.quickW = w
    SW.quickRows = rows
    SW.quickMaxH = maxH
    return effH
end

function H.refreshQuick()
    local panel = SW.quickPanel
    if not panel then return end
    for _, f in ipairs(SW.quickRows or {}) do
        if f and f.Hide then f:Hide() end
    end
    local rows, height = H.quickRowsInto(panel, SW.quickW or panel:GetWidth(), H.quickCollect())
    SW.quickRows = rows
    panel:SetHeight(height)
    local maxH = SW.quickMaxH or ((PAGE_H or 524) - 8)
    if height > maxH then
        local sc = maxH / height
        if sc < 0.5 then sc = 0.5 end
        panel:SetScale(sc)
    else
        panel:SetScale(1)
    end
end
function H.showToast(text)
    if not win then return end
    if type(text) ~= "string" or text == "" then return end
    local toast = H.__settToast
    if not toast then
        toast = CreateFrame("Frame", nil, win, "BackdropTemplate")
        toast:SetHeight(28)
        toast:SetPoint("BOTTOMLEFT", win, "TOPLEFT", 10, 8)
        toast:SetPoint("BOTTOMRIGHT", win, "TOPRIGHT", -10, 8)
        toast:SetFrameLevel(win:GetFrameLevel() + 200)
        toast:EnableMouse(false)
        toast:SetAlpha(0)
        local amber = { 0.30, 0.21, 0.06, 0.97 }
        if ns.hui and ns.hui.BuildRoundedBG then
            ns.hui.BuildRoundedBG(toast, 8, amber, "both", true)
        else
            toast:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            toast:SetBackdropColor(_G.DF_NS.VisualComp.RGB(amber[1], amber[2], amber[3], amber[4]))
            toast:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0.35, 0.9))
        end
        local toastText = toast:CreateFontString(nil, "OVERLAY")
        toastText:SetFont(ns.FONT, 13, "")
        toastText:SetPoint("LEFT", toast, "LEFT", 16, 0)
        toastText:SetPoint("RIGHT", toast, "RIGHT", -16, 0)
        toastText:SetJustifyH("CENTER")
        toastText:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.90, 0.62))
        toast:SetScript("OnUpdate", function(self, elapsed)
            local target = (self.__fadingOut and 0) or 1
            local a = self:GetAlpha() or 0
            local d = elapsed / 0.28
            if a < target then a = math.min(target, a + d) elseif a > target then a = math.max(target, a - d) end
            self:SetAlpha(a)
        end)
        H.__settToast = toast
        H.__settToastText = toastText
    end
    toast.__ver = (toast.__ver or 0) + 1
    local ver = toast.__ver
    toast.__fadingOut = false
    H.__settToastText:SetText(H.T(text))
    toast:SetAlpha(0)
    toast:Show()
    C_Timer.After(5, function()
        if toast.__ver ~= ver then return end
        toast.__fadingOut = true
        C_Timer.After(0.4, function()
            if toast.__ver ~= ver then return end
            toast:Hide()
        end)
    end)
end

function H.resetTab(pageKey, ti)
    local db = ns.DB and ns.DB()
    if not db then return false end
    if pageKey == "quickbar" then
        if db.ui then db.ui.quick = nil end
        if H.applyQuick then pcall(H.applyQuick) end
        if H.refreshQuick then pcall(H.refreshQuick) end
        return true
    elseif pageKey == "general" then
        if db.ui then db.ui.scale = nil; db.ui.strata = nil end
        if ns.MainFrame then ns.MainFrame:SetScale(1); ns.MainFrame:SetFrameStrata("HIGH") end
        return true
    elseif pageKey == "appearance" then
        if ti == 1 then
            if Skin and Skin.IsActive() and not Skin.SetActive(false) then return false end
            if db.libHUI then db.libHUI.colorTheme = nil end
            if ns.hui and ns.hui.ApplyColorTheme then pcall(ns.hui.ApplyColorTheme, "green") end
            return true
        elseif ti == 2 then
            if db.libHUI then db.libHUI.iconRing = nil end
            if ns.hui and ns.hui.SetIconRingMode then pcall(ns.hui.SetIconRingMode, "glow") end
            return true
        elseif ti == 3 then
            if ns.ChipCalib and ns.ChipCalib.reset then pcall(ns.ChipCalib.reset) end
            if ns.hui and ns.hui.SetChipK then pcall(ns.hui.SetChipK, nil) end
            return true
        elseif ti == 4 then
            local was = db.libHUI and db.libHUI.colorComp == true
            if db.libHUI then db.libHUI.colorComp = nil end
            if was and ns.ConfirmReload then ns.ConfirmReload(H.T("「画面补偿」已关闭，重载界面后生效")) end
            return true
        end
    elseif pageKey == "maps" then
        local d = H.dg()
        if ti == 1 then
            if H.db() then local u = H.db().ui; if type(u) == "table" then u.instanceMap = nil end end
            if ns.SetInstanceMap then pcall(ns.SetInstanceMap, true) end
            d.mapBossHidden = nil; d.mapQuestHidden = nil; d.mapNoteHidden = nil; d.mapOtherHidden = nil
            d.mapSelfHidden = nil; d.mapRoutePal = nil; d.mapRouteThin = nil; d.mapNoSize = nil; d.mapStep = nil; d.mapRouteStyle = nil
            d.mapSkin = nil; d.mapWinScale = nil; d.miniAlpha = nil; d.autoMini = nil; d.mKeyOpen = nil; d.closeToMini = nil
            if H.db() then H.db().mapLocSize = nil end
            if H.applyMapFlags then pcall(H.applyMapFlags) end
            if H.applyRouteCfg then pcall(H.applyRouteCfg) end
            if ns.MapWindowModule and ns.MapWindowModule.ApplyMapKey then pcall(ns.MapWindowModule.ApplyMapKey) end
            return true
        elseif ti == 2 then
            if H.db() then local u = H.db().ui; if type(u) == "table" then u.mapEntry = nil; u.mapEntrySize = nil end end
            if ns.SetMapEntrySize then pcall(ns.SetMapEntrySize, 22) end
            if ns.SetMapEntry then pcall(ns.SetMapEntry, true) end
            if ns.ExploreSetPins then pcall(ns.ExploreSetPins, false) end
            d.mapQuestPinsCfg = nil
            d.mapQuestPins = nil
            d.mapPinsHidden = nil
            local M2 = ns.MapModule
            if M2 then
                if M2.SyncPins then pcall(M2.SyncPins) end
                if M2.SyncWorldQuestPins then pcall(M2.SyncWorldQuestPins) end
            end
            if ns.MapWorldModule and ns.MapWorldModule.RefreshPins then pcall(ns.MapWorldModule.RefreshPins) end
            if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
            if ns.SyncQuestPinIcon then pcall(ns.SyncQuestPinIcon) end
            if ns.MapWorldModule and ns.MapWorldModule.SyncPinLogo then pcall(ns.MapWorldModule.SyncPinLogo) end
            return true
        end
    elseif pageKey == "tooltip" then
        local c = H.tip()
        local keys
        if ti == 1 then keys = { "matPrice", "prodPrice", "prodOwnOnly", "disenchant", "disenchantEnchOnly" }
        elseif ti == 2 then keys = { "ilvl", "bis", "bisScore", "bisScoreCurSpec", "bisScoreUsable", "wish", "src", "vendorRec", "quest" }
        elseif ti == 3 then keys = { "price" }
        elseif ti == 4 then keys = { "need" } end
        if keys then
            for _, k in ipairs(keys) do c[k] = nil end
            c.global = true
            if ns.TipLines and ns.TipLines.RefreshPreview then pcall(ns.TipLines.RefreshPreview) end
            return true
        end
    elseif pageKey == "misc" then
        local d = H.db()
        if type(d.ui) == "table" then d.ui.minimap = nil; d.ui.gpWarnOff = nil end
        if ns.options then ns.options.buttonSound = nil end
        local dg = H.dg(); dg.dungeonQuestFilter = nil; dg.mapQuestPins = nil; dg.lootView = nil
        if ns.ApplyMinimapIcon then pcall(ns.ApplyMinimapIcon) end
        return true
    elseif pageKey == "reminders" then
        local map = { "explore", "job", "dungeon", "quest", "gain", "other" }
        local which = map[ti]
        if which and H.REM and H.REM[which] then
            local cfg = H.zone()
            for _, it in ipairs(H.REM[which]) do cfg[it.key] = nil end
            if which == "dungeon" then cfg.instToastSec = nil end
            cfg.on = true
            if H.zRefresh then pcall(H.zRefresh) end
            return true
        end
        if ti == 7 then
            local b = ns.BagCleanup and ns.BagCleanup.DB and ns.BagCleanup.DB()
            if b then b.on = nil; b.hideEmpty = nil; b.dblDestroy = nil; b.minValue = nil; b.minFree = nil end
            return true
        end
        if ti == 8 then
            local cfg = H.zone()
            cfg.onlyTodo = nil; cfg.noZonePopup = nil; cfg.noAutoPopup = nil; cfg.icon = nil
            if H.zRefresh then pcall(H.zRefresh) end
            return true
        end
    elseif pageKey == "enhance" then
        local db2 = H.db()
        if type(db2.ui) ~= "table" then db2.ui = {} end
        if ti == 1 then
            local wasT = db2.ui.talentEnh == false
            db2.ui.spellEnh = nil; db2.ui.talentEnh = nil
            if ns.SetSpellEnh then pcall(ns.SetSpellEnh, true) end
            if wasT and ns.SetTalentEnh then pcall(ns.SetTalentEnh, true) end
        elseif ti == 2 then
            local wasL = db2.ui.legacyEnh == false
            db2.ui.legacyEnh = nil
            if wasL and ns.SetLegacyEnh then pcall(ns.SetLegacyEnh, true) end
        elseif ti == 3 then
            db2.ui.ahScan = nil; db2.ui.tradePriceCard = nil; db2.ui.tradeMatPrice = nil; db2.ui.craftTimeHint = nil
            if ns.SetAHScan then pcall(ns.SetAHScan, true) end
            if ns.SetTradePrice then pcall(ns.SetTradePrice, false) end
            if ns.SetTradeMatPrice then pcall(ns.SetTradeMatPrice, false) end
            if ns.SetCraftTime then pcall(ns.SetCraftTime, true) end
        elseif ti == 4 then
            local gdb = ns.GearDB and ns.GearDB()
            local arr = gdb and gdb.gear and gdb.gear.arrow
            if type(arr) == "table" then arr.on = nil; arr.scope = nil; arr.yui = nil; arr.coin = nil; arr.scrollTag = nil end
            if type(arr) == "table" then arr.scrollTagText = nil; arr.scrollTagCustom = nil; arr.scrollTagColor = nil; arr.scrollTagRemoved = nil; arr.scrollTagDisabled = nil; arr.coinTypes = nil end
            if ns.BagArrow then
                if ns.BagArrow.SetYui then pcall(ns.BagArrow.SetYui, false) end
                if ns.BagArrow.SetOn then pcall(ns.BagArrow.SetOn, true) end
                if ns.BagArrow.SetCoin then pcall(ns.BagArrow.SetCoin, true) end
                if ns.BagArrow.SetScrollTag then pcall(ns.BagArrow.SetScrollTag, false) end
                if ns.BagArrow.ResetScrollTags then pcall(ns.BagArrow.ResetScrollTags) end
                if ns.BagArrow.Refresh then pcall(ns.BagArrow.Refresh) end
            end
        end
        return true
    end
    return false
end

function H.rebuildCurrentTab()
    local key = SW.curKey
    local ti = SW.currentTab or 1
    local ck = tostring(key) .. "#" .. ti
    local old = tabFrames[ck]
    if Skin and old and old.paintSkin then
        old.paintSkin()
        return
    end
    if old then
        if old.Hide then old:Hide() end
        if Skin then Skin.DetachTree(old) end
        if old.SetParent then pcall(old.SetParent, old, nil) end
        tabFrames[ck] = nil
    end
    if SW.SelectTab then pcall(SW.SelectTab, ti) end
end

function H.confirmResetAll()
    if not StaticPopupDialogs["DF_RESET_ALL_CONFIRM"] then
        StaticPopupDialogs["DF_RESET_ALL_CONFIRM"] = {
            text = H.T("确定要把全部设置恢复成默认吗？此操作不可撤销。"),
            button1 = H.T("确定"),
            button2 = H.T("取消"),
            OnAccept = function()
                if Skin and Skin.IsActive() and InCombatLockdown and InCombatLockdown() then
                    H.showToast("战斗结束后再重置设置")
                    return
                end
                if H.resetAll then pcall(H.resetAll) end
                if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end
                if H.syncPageMaster then pcall(H.syncPageMaster) end
                if H.refreshQuick then pcall(H.refreshQuick) end
                if H.showToast then H.showToast("全部设置已恢复默认") end
            end,
            timeout = 0,
            whileDead = true,
            hideOnEscape = true,
            preferredIndex = 3,
        }
    end
    StaticPopup_Show("DF_RESET_ALL_CONFIRM")
    for i = 1, 4 do
        local f = _G["StaticPopup" .. i]
        if f and f:IsShown() and f.which == "DF_RESET_ALL_CONFIRM" then
            f:SetFrameStrata("FULLSCREEN_DIALOG")
            f:ClearAllPoints()
            f:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
        end
    end
end

function H.resetAll()
    for _, p in ipairs(pages) do
        local n = #(p.tabs or {})
        for i = 1, n do pcall(H.resetTab, p.key, i) end
    end
    if H.applyQuick then pcall(H.applyQuick) end
    if H.applyMapFlags then pcall(H.applyMapFlags) end
    if H.refreshQuick then pcall(H.refreshQuick) end
    return true
end

function H.applyMapFlags()
    local M2 = ns.MapModule
    if not M2 then return end
    local d = H.dg()
    M2.hideBossPins = d.mapBossHidden and true or false
    M2.hideQuestPins = d.mapQuestHidden and true or false
    M2.hideNotePins = d.mapNoteHidden and true or false
    M2.hideOtherPins = d.mapOtherHidden and true or false
    M2.hideSelf = d.mapSelfHidden and true or false
    local MC = ns.MapCalib
    if MC and MC.Keep then
        if M2.hideSelf then
            pcall(MC.Keep, false)
        elseif ns.MapPlayer and ns.MapPlayer.armDriver then
            pcall(ns.MapPlayer.armDriver)
        end
    end
end

function H.drawSelf(inner, w, h)
    if not inner then return end
    if not (ns.PathLocator and ns.PathLocator.Enabled and ns.PathLocator.Enabled()) then
        if SW.selfMark then SW.selfMark:Hide() end
        return
    end
    if H.dg().mapSelfHidden then
        if SW.selfMark then SW.selfMark:Hide() end
        return
    end
    local s = (tonumber(H.db().mapLocSize) or 26) * (w / 760)
    if s < 10 then s = 10 end
    if not SW.selfMark then
        local bt = CreateFrame("Frame", nil, UIParent)
        bt:SetFrameStrata("FULLSCREEN_DIALOG")
        bt:SetFrameLevel(1015)
        local ring = bt:CreateTexture(nil, "BACKGROUND")
        ring:SetAllPoints()
        ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        ring:SetVertexColor(0, 0, 0, 1)
        local fill = bt:CreateTexture(nil, "ARTWORK")
        fill:SetPoint("TOPLEFT", bt, "TOPLEFT", 2, -2)
        fill:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 2)
        fill:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
        local _, cls = UnitClass("player")
        local cc = RAID_CLASS_COLORS and cls and RAID_CLASS_COLORS[cls]
        if cc then fill:SetVertexColor(_G.DF_NS.VisualComp.RGB(cc.r, cc.g, cc.b, 1)) else fill:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.2, 0.85, 1, 1)) end
        bt.ring, bt.fill = ring, fill
        SW.selfMark = bt
    end
    local bt = SW.selfMark
    bt:SetSize(s, s)
    bt:ClearAllPoints()
    bt:SetPoint("CENTER", inner, "TOPLEFT", w * 0.5, -h * 0.55)
    bt:Show()
end

function H.applyRouteCfg()
    local M2 = ns.MapModule
    if not M2 then return end
    local d = H.dg()
    if d.mapRoutePal then M2.routePalette = d.mapRoutePal end
    M2.routeThin = (d.mapRouteThin ~= false)
    if M2.SetRouteStyle then
        local st = d.mapRouteStyle
        if st ~= "dots" and st ~= "sparkle" then st = "line" end
        M2.SetRouteStyle(st)
    end
    if d.mapNoSize then ns.RouteNoSize = d.mapNoSize end
    do
        local base = M2.__stepBase or M2.ROUTE_STEP
        M2.__stepBase = base
        local st = tonumber(d.mapStep)
        if st ~= 4 and st ~= 2 and st ~= 1 then st = 2 end
        M2.ROUTE_STEP = base * st
    end
end

function H.resyncMaps()
    local M2 = ns.MapModule
    if M2 and M2.ResyncRouteAll then pcall(M2.ResyncRouteAll) end
    local MWm = ns.MapWindowModule
    if MWm and MWm.Sync then pcall(MWm.Sync) end
    if MWm and MWm.MiniSync then pcall(MWm.MiniSync, true) end
    local W = ns.MapWorldModule
    if W and W.Sync then pcall(W.Sync) end
end

function H.onChange()
    local sp = H.__last
    local live = sp and sp.live
    if SW.curKey == "quickbar" then
        if H.refreshQuick then H.refreshQuick() end
        return
    end
    if SW.curKey == "maps" and SW.currentTab == 1 and SW.mapHolder then
        local ih = SW.mapHolder
        if live == "self" then
            if H.drawSelf then H.drawSelf(ih, ih:GetWidth() or 700, ih:GetHeight() or 328) end
        elseif live == "route" or live == "pins" then
            if H.applyMapFlags then H.applyMapFlags() end
            if H.applyRouteCfg then H.applyRouteCfg() end
            if H.resyncMaps then H.resyncMaps() end
            if ns.MapWindowModule and ns.MapWindowModule.RenderPreview then
                local w, h = ih:GetWidth() or 700, ih:GetHeight() or 328
                pcall(ns.MapWindowModule.EndRenderPreview)
                pcall(ns.MapWindowModule.RenderPreview, ih, "shapers_terrace", w, h)
                if H.drawSelf then H.drawSelf(ih, w, h) end
            end
        end
    end
end

H.miniSaved = nil
function H.attachMiniMap(holder)
    local MW = ns.MapWindow
    if not (MW and MW.MiniOpen) then return end
    pcall(MW.MiniOpen)
    local shell = _G.DungeonsForeverMapMiniShell
    local mini = _G.DungeonsForeverMapMini
    if not (shell and mini) then return end
    if not H.miniSaved then
        H.miniSaved = { shell = shell, pt = { shell:GetPoint() }, scale = shell:GetScale(), shown = shell:IsShown() }
    end
    shell:ClearAllPoints()
    shell:SetPoint("TOPLEFT", holder, "TOPLEFT", 2, -26)
    local mw = mini:GetWidth() or 200
    local ms = mini:GetScale() or 1
    local targetW = (holder:GetWidth() or 300) - 6
    local k = targetW / math.max(1, mw * ms)
    pcall(shell.SetScale, shell, k)
    shell:Show()
end

function H.detachMiniMap()
    local s = H.miniSaved
    if not s then return end
    H.miniSaved = nil
    local shell = s.shell
    if shell and shell.ClearAllPoints then
        pcall(shell.ClearAllPoints, shell)
        local p = s.pt
        if p and p[1] then pcall(shell.SetPoint, shell, p[1], p[2], p[3], p[4], p[5]) end
        pcall(shell.SetScale, shell, s.scale)
        if not s.shown then pcall(shell.Hide, shell) end
    end
end

function H.mapBandDungeon(pf, y, w, id)
    local h = 200
    local card = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    card:SetSize(w, h)
    card:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(card, 8, "both", ns.hui.layer.L2)
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
    end
    local zn = (GetRealZoneText and GetRealZoneText()) or H.T("副本地图")
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    t:SetText(string.format(H.T("副本地图 · %s（真实地图）"), zn))
    local M = ns.MapModule
    local pad = 10
    local iw = w - 20
    local ih = h - 38
    local canvas = CreateFrame("Frame", nil, card)
    canvas:SetSize(iw, ih)
    canvas:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -28)
    local ok = false
    if M and M.Layout and M.PathAt and M.SetTile and M.LayersFor and M.LayersFor(id) then
        local aw = tonumber(M.ART_W) or iw
        local ah = tonumber(M.ART_H) or ih
        local S = math.min(iw / aw, ih / ah)
        local dw = math.floor(aw * S + 0.5)
        local dh = math.floor(ah * S + 0.5)
        canvas:ClearAllPoints()
        canvas:SetSize(dw, dh)
        canvas:SetPoint("TOPLEFT", card, "TOPLEFT", pad + math.floor((iw - dw) / 2), -28)
        local lay = M.Layout(dw, dh)
        local path = M.PathAt(id, 1)
        for _, p in ipairs(lay) do
            local tile = canvas:CreateTexture(nil, "ARTWORK")
            pcall(M.SetTile, tile, id, 1, path, p.n, nil)
            tile:SetTexCoord(p.u0, p.u1, p.v0, p.v1)
            tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", p.x, -p.y)
            tile:SetSize(p.w, p.h)
        end
        ok = true
    elseif M and M.CustomFor and M.CustomFor(id) then
        local cpath, cv1 = M.CustomFor(id)
        local aw = tonumber(M.ART_W) or 1
        local ah = tonumber(M.ART_H) or 1
        local S = math.min(iw / aw, ih / ah)
        local dw = math.floor(aw * S + 0.5)
        local dh = math.floor(ah * S + 0.5)
        canvas:ClearAllPoints()
        canvas:SetSize(dw, dh)
        canvas:SetPoint("TOPLEFT", card, "TOPLEFT", pad + math.floor((iw - dw) / 2), -28)
        local tile = canvas:CreateTexture(nil, "ARTWORK")
        tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, 0)
        tile:SetSize(dw, dh)
        tile:SetTexture(cpath)
        tile:SetTexCoord(0, 1, 0, cv1 or 1)
        ok = true
    end
    if not ok then
        local fb = card:CreateTexture(nil, "ARTWORK")
        fb:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -28)
        fb:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 10)
        fb:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        fb:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    else
        local cw2 = canvas:GetWidth() or 0
        local ch2 = canvas:GetHeight() or 0
        if cw2 > 0 and ch2 > 0 and M and M.PinsFor and not H.dg().mapBossHidden then
            local okp, ps = pcall(M.PinsFor, id, 1)
            if okp and type(ps) == "table" then
                for _, pn in ipairs(ps) do
                    local nx = (tonumber(pn.left) or 0) / 100
                    local ny = (tonumber(pn.top) or 0) / 100
                    local bt = CreateFrame("Frame", nil, canvas)
                    bt:SetSize(24, 24)
                    bt:SetPoint("CENTER", canvas, "TOPLEFT", nx * cw2, -ny * ch2)
                    local bg = bt:CreateTexture(nil, "BACKGROUND")
                    bg:SetAllPoints()
                    bg:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                    bg:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.12, 1))
                    local av = bt:CreateTexture(nil, "ARTWORK")
                    av:SetPoint("TOPLEFT", bt, "TOPLEFT", 2, -2)
                    av:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -2, 2)
                    local disp = ns.BossModelDisplay and ns.BossModelDisplay[id] and ns.BossModelDisplay[id][pn.en]
                    if disp and SetPortraitTextureFromCreatureDisplayID then
                        pcall(SetPortraitTextureFromCreatureDisplayID, av, disp)
                    else
                        av:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\BossSkull")
                    end
                    local rim = bt:CreateTexture(nil, "OVERLAY")
                    rim:SetAllPoints()
                    rim:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestRim")
                end
            end
        end
        if cw2 > 0 and ch2 > 0 and M then
            if M.NotePinsFor and not H.dg().mapNoteHidden then
                local okn, np = pcall(M.NotePinsFor, id, 1)
                if okn and type(np) == "table" then
                    for _, pn in ipairs(np) do
                        local nx = (tonumber(pn.left) or 0) / 100
                        local ny = (tonumber(pn.top) or 0) / 100
                        local bt = CreateFrame("Frame", nil, canvas)
                        bt:SetSize(16, 16)
                        bt:SetPoint("CENTER", canvas, "TOPLEFT", nx * cw2, -ny * ch2)
                        local d = bt:CreateTexture(nil, "OVERLAY")
                        d:SetAllPoints()
                        d:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                        d:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.95, 0.75, 0.30, 1))
                        local s = bt:CreateTexture(nil, "OVERLAY")
                        s:SetPoint("TOPLEFT", bt, "TOPLEFT", 3, -3)
                        s:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -3, 3)
                        s:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl")
                    end
                end
            end
            if M.ExtraPinsFor and not H.dg().mapOtherHidden then
                local oke, ep = pcall(M.ExtraPinsFor, id, 1)
                if oke and type(ep) == "table" then
                    for _, pn in ipairs(ep) do
                        local nx = (tonumber(pn.left) or 0) / 100
                        local ny = (tonumber(pn.top) or 0) / 100
                        local bt = CreateFrame("Frame", nil, canvas)
                        bt:SetSize(14, 14)
                        bt:SetPoint("CENTER", canvas, "TOPLEFT", nx * cw2, -ny * ch2)
                        local d = bt:CreateTexture(nil, "OVERLAY")
                        d:SetAllPoints()
                        d:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                        d:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.40, 0.85, 0.90, 1))
                    end
                end
            end
            local DR = ns.DungeonRoute and ns.DungeonRoute[id] and ns.DungeonRoute[id][1]
            if type(DR) == "table" then
                for _, seg in ipairs(DR) do
                    local pts = seg and seg.pts
                    if type(pts) == "table" and #pts > 1 then
                        for i = 2, #pts do
                            local a, b = pts[i - 1], pts[i]
                            local ax, ay = (tonumber(a[1]) or 0) / 100, (tonumber(a[2]) or 0) / 100
                            local bx, by = (tonumber(b[1]) or 0) / 100, (tonumber(b[2]) or 0) / 100
                            local dx, dy = (bx - ax) * cw2, (by - ay) * ch2
                            local len = math.sqrt(dx * dx + dy * dy)
                            local steps = math.max(1, math.floor(len / 6))
                            for s = 1, steps do
                                local u = s / steps
                                local dot = canvas:CreateTexture(nil, "ARTWORK")
                                dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.95, 0.70, 0.20, 0.9))
                                dot:SetSize(3, 3)
                                dot:SetPoint("CENTER", canvas, "TOPLEFT", ax * cw2 + dx * u, -(ay * ch2 + dy * u))
                            end
                        end
                    end
                end
            end
        end
    end
    return y - h - 14
end

function H.mapBand(pf, y, w, pins, forceMapID)
    local h = 320
    local card = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    card:SetSize(w, h)
    card:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(card, 8, "both", ns.hui.layer.L2)
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
    end
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    t:SetText(H.T(pins and "副本地图 · 图钉示意（真实地图）" or "副本地图 · 内容示意（真实地图）"))
    local mapID = forceMapID or (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")) or (GetCurrentMapAreaID and GetCurrentMapAreaID())
    local texs, lw, lh, tw, th
    if mapID and C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures then
        local ok, l = pcall(C_Map.GetMapArtLayers, mapID)
        if ok and type(l) == "table" and type(l[1]) == "table" then
            local layer = l[1]
            lw = tonumber(layer.layerWidth) or 0
            lh = tonumber(layer.layerHeight) or 0
            tw = tonumber(layer.tileWidth) or 256
            th = tonumber(layer.tileHeight) or 256
        end
        local ok2, r = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
        if ok2 and type(r) == "table" then texs = r end
    end
    local pad = 10
    local iw = w - 20
    local ih = h - 38
    if texs and lw > 0 and lh > 0 then
        local S = math.min(iw / lw, ih / lh)
        local dw = math.floor(lw * S + 0.5)
        local dh = math.floor(lh * S + 0.5)
        local ox = pad + math.floor((iw - dw) / 2)
        local canvas = CreateFrame("Frame", nil, card)
        canvas:SetSize(dw, dh)
        canvas:SetPoint("TOPLEFT", card, "TOPLEFT", ox, -28)
        local cols = math.ceil(lw / tw)
        local rows = math.ceil(lh / th)
        for r = 0, rows - 1 do
            for cc = 0, cols - 1 do
                local f = texs[r * cols + cc + 1]
                if f then
                    local tile = canvas:CreateTexture(nil, "ARTWORK")
                    local cwv = math.min(tw, lw - cc * tw)
                    local chv = math.min(th, lh - r * th)
                    tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", cc * tw * S, -r * th * S)
                    tile:SetSize(cwv * S, chv * S)
                    tile:SetTexture(f)
                    tile:SetTexCoord(0, cwv / tw, 0, chv / th)
                end
            end
        end
        if pins then
            local spots = { { 0.30, 0.34, "ask" }, { 0.55, 0.52, "turnin" }, { 0.70, 0.42, "ask" }, { 0.42, 0.72, "turnin" } }
            for _, p in ipairs(spots) do
                local bt = CreateFrame("Frame", nil, canvas)
                bt:SetSize(22, 22)
                bt:SetPoint("TOPLEFT", canvas, "TOPLEFT", dw * p[1], -dh * p[2])
                local dot = bt:CreateTexture(nil, "ARTWORK")
                dot:SetAllPoints()
                dot:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
                if p[3] == "ask" then
                    dot:SetVertexColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0, 1))
                else
                    dot:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.15, 0.82, 0.78, 1))
                end
                local sym = bt:CreateTexture(nil, "OVERLAY")
                sym:SetAllPoints()
                if p[3] == "ask" then
                    sym:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkExcl")
                else
                    sym:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn")
                end
            end
        end
    else
        local map = card:CreateTexture(nil, "ARTWORK")
        map:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -28)
        map:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 10)
        map:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        map:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    return y - h - 14
end

function H.closeQuickPicker()
    if H.__quickDunPop then H.__quickDunPop:Hide() end
    if H.__quickDunCatcher then H.__quickDunCatcher:Hide() end
end

function H.showQuickDunPopup(anchorBtn)
    local native = Skin and Skin.IsActive()
    local function q() return H.quick() end
    local pad, gap, cols, rowH = 10, 6, 4, 22
    local AC = (ns.hui and ns.hui.ACCENT) or { 0.27, 0.75, 0.45 }
    local function applyCheck(cell, on)
        if Skin then Skin.Select(cell,on) end
        if on then
            if cell.ring then cell.ring:Hide() end
            if cell.disc then cell.disc:Show(); cell.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(AC[1], AC[2], AC[3])) end
            if cell.tick then cell.tick:Show(); cell.tick:SetVertexColor(1, 1, 1, 1) end
        else
            if cell.ring then cell.ring:Show(); cell.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9)) end
            if cell.disc then cell.disc:Hide() end
            if cell.tick then cell.tick:Hide() end
        end
    end
    local pop = H.__quickDunPop
    if not pop then
        pop = CreateFrame("Frame", "DFQuickDunPop", UIParent, "BackdropTemplate")
        pop:SetFrameStrata("DIALOG")
        if pop.SetFrameLevel then pop:SetFrameLevel(200) end
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            ns.hui.SkinPopup(pop, 8, "both", ns.hui.layer.L1)
        else
            pop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            pop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
            pop:SetBackdropBorderColor(1, 1, 1, 0.15)
        end
        pop:SetFrameStrata("FULLSCREEN_DIALOG")
        if pop.SetFrameLevel then pop:SetFrameLevel(600) end
        pop:EnableMouse(true)
        pop.cells = {}
        pop:Hide()
        H.__quickDunPop = pop
        local catcher = CreateFrame("Frame", nil, UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN_DIALOG")
        if catcher.SetFrameLevel then catcher:SetFrameLevel(599) end
        catcher:EnableMouse(true)
        catcher:Hide()
        catcher:SetScript("OnMouseDown", function() if H.__quickDunPop then H.__quickDunPop:Hide() end end)
        H.__quickDunCatcher = catcher
        if Skin then
            pop:HookScript("OnHide", function()
                if pop.__dfPicker then catcher:Hide() end
            end)
            Skin.OnChange(H.closeQuickPicker)
        end
        ns.RegisterSpecialFrame("DFQuickDunPop")
    end
    local list = {}
    for _, d in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
        local key = d.key or d.id or d.name
        if key ~= nil and d.name then list[#list + 1] = { key = key, name = d.name or d.cn or tostring(key) } end
    end
    local avail = (UIParent:GetWidth() or 1000) - 40
    pop.__dfPicker = native
    local popW = math.min(4 * (native and 160 or 118) + 2 * pad + 3 * gap, avail)
    local cellW = math.floor((popW - 2 * pad - 3 * gap) / cols)
    local nrows = math.max(1, math.ceil(#list / cols))
    pop:SetSize(popW, 2 * pad + nrows * rowH + (nrows - 1) * gap)
    for i = 1, #list do
        local cell = pop.cells[i]
        if not cell then
            cell = CreateFrame("Button", nil, pop)
            cell:SetSize(cellW, rowH)
            local ring = cell:CreateTexture(nil, "ARTWORK")
            ring:SetSize(16, 16)
            ring:SetPoint("LEFT", cell, "LEFT", 2, 0)
            ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
            cell.ring = ring
            local disc = cell:CreateTexture(nil, "ARTWORK")
            disc:SetSize(16, 16)
            disc:SetPoint("LEFT", cell, "LEFT", 2, 0)
            disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
            cell.disc = disc
            local tick = cell:CreateTexture(nil, "OVERLAY")
            tick:SetSize(16, 16)
            tick:SetPoint("LEFT", cell, "LEFT", 2, 0)
            tick:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
            cell.tick = tick
            local tx = H.fs(cell, 12, { 0.9, 0.9, 0.9 })
            tx:SetPoint("LEFT", cell, "LEFT", 24, 0)
            tx:SetJustifyH("LEFT")
            cell.tx = tx
            if Skin then
                Skin.MenuRow(cell,nil,tx)
                local function clearTip()
                    local tip = _G.GameTooltip
                    if tip:GetOwner() == cell then tip:Hide() end
                end
                cell:HookScript("OnEnter",function()
                    if not Skin.IsActive() or not tx:IsTruncated() then return end
                    local tip = _G.GameTooltip
                    tip:SetOwner(cell,"ANCHOR_RIGHT")
                    tip:SetText(tx:GetText(),1,1,1,nil,true)
                    tip:Show()
                end)
                cell:HookScript("OnHide",clearTip)
                cell:HookScript("OnLeave",clearTip)
            end
            pop.cells[i] = cell
        end
    end
    for i, cell in ipairs(pop.cells) do cell:SetShown(i <= #list) end
    local s = q().customDungeons
    if type(s) ~= "table" then s = {}; q().customDungeons = s end
    for i, it in ipairs(list) do
        local cell = pop.cells[i]
        local c = (i - 1) % cols
        local r = math.floor((i - 1) / cols)
        cell:ClearAllPoints()
        cell:SetPoint("TOPLEFT", pop, "TOPLEFT", pad + c * (cellW + gap), -(pad + r * (rowH + gap)))
        cell:SetSize(cellW, rowH)
        cell.key = it.key
        local tx = cell.tx
        if not native and cell.__dfFit then
            tx:SetWidth(0)
            tx:SetWordWrap(true)
            tx:SetFont(FONT,12,"")
            cell.__dfFit = nil
        end
        tx:SetText(it.name)
        if native then
            Skin.FitLabel(tx,cellW-30,12,11)
            cell.__dfFit = true
        elseif tx.GetStringWidth and ((tx:GetStringWidth() or 0) > (cellW - 30)) then
            local chars = {}
            for ch in string.gmatch(it.name, "[%z\1-\127\194-\244][\128-\191]*") do chars[#chars + 1] = ch end
            local out = ""
            for ci = 1, #chars do
                tx:SetText(out .. chars[ci])
                if (tx:GetStringWidth() or 0) > (cellW - 30) then break end
                out = out .. chars[ci]
            end
            if out == "" then out = chars[1] or it.name end
            tx:SetText(out .. "..")
        end
        applyCheck(cell, s[it.key] and true or false)
        cell:SetScript("OnClick", function(self)
            local s2 = q().customDungeons
            if type(s2) ~= "table" then s2 = {}; q().customDungeons = s2 end
            s2[self.key] = not s2[self.key]
            applyCheck(self, s2[self.key] and true or false)
            local c2 = 0
            for _, v in pairs(s2) do if v then c2 = c2 + 1 end end
            if H.__quickDunLabel then H.__quickDunLabel:SetText(c2 > 0 and string.format(H.T("已选 %d 个"), c2) or H.T("未选择")) end
            if H.refreshQuick then H.refreshQuick() end
        end)
    end
    local btn = anchorBtn or H.__quickDunBtn
    pop:ClearAllPoints()
    if btn then pop:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -4) else pop:SetPoint("CENTER") end
    pop:Show()
    if pop.Raise then pcall(pop.Raise, pop) end
    if H.__quickDunCatcher then H.__quickDunCatcher:Show() end
    local right = pop:GetRight() or 0
    local sw = UIParent:GetWidth() or 1000
    if right > sw - 8 then
        pop:ClearAllPoints()
        if btn then pop:SetPoint("TOPRIGHT", btn, "BOTTOMRIGHT", 0, -4) else pop:SetPoint("CENTER") end
    end
    local bottom = pop:GetBottom() or 0
    if bottom < 8 then
        pop:ClearAllPoints()
        if btn then pop:SetPoint("BOTTOMLEFT", btn, "TOPLEFT", 0, 4) else pop:SetPoint("CENTER") end
    end
end

P.generalQuick = function(pf, w)
    local leftW = math.floor(w * 0.46)
    local realW = (ns.QuickBar and ns.QuickBar.W) or 160
    local ph = H.quickPreview(pf, 0, -2, realW)
    local pvScale = 1
    if SW.quickPanel and SW.quickPanel.GetScale then pvScale = SW.quickPanel:GetScale() or 1 end
    local pvW = math.floor(leftW * pvScale + 0.5)
    local rightX = pvW + 8
    local rightW = w - rightX
    local function q() return H.quick() end
    local function qa() if H.applyQuick then H.applyQuick() end; if H.refreshQuick then H.refreshQuick() end end
    local colGap = 8
    local rcolW = math.floor((rightW - colGap) / 2)
    local x1 = rightX
    local x2 = rightX + rcolW + colGap
    local y1 = -2
    local y2 = -2
    local cbRec, cbCus, cbMaster
    local function syncDungeonToggles()
        local d = q()
        local rec = (d.groups.dungeon and not d.dungeonCustom) and true or false
        local cus = (d.groups.dungeon and d.dungeonCustom) and true or false
        if cbRec and cbRec.SetChecked then cbRec:SetChecked(rec) end
        if cbCus and cbCus.SetChecked then cbCus:SetChecked(cus) end
        if cbMaster and cbMaster.SetChecked then cbMaster:SetChecked(d.groups.dungeon and true or false) end
    end
    y1 = H.section(pf, y1, rcolW, { title = "5人本", single = true, masterGet = function() return q().groups.dungeon and true or false end, masterSet = function(v) local d = q(); d.groups.dungeon = v and true or false; qa(); syncDungeonToggles(); if H.refreshQuick then H.refreshQuick() end end, onMasterCB = function(cb) cbMaster = cb end, rows = {
        { kind = "toggle", label = "推荐五人本", get = function() local d = q(); return (d.groups.dungeon and not d.dungeonCustom) and true or false end, set = function(v) local d = q(); if v then d.groups.dungeon = true; d.dungeonCustom = false else if not d.dungeonCustom then d.groups.dungeon = false end end; qa(); syncDungeonToggles(); if H.refreshQuick then H.refreshQuick() end end, onCheckButton = function(cb) cbRec = cb end },
        { kind = "toggle", label = "自定义五人本", get = function() local d = q(); return (d.groups.dungeon and d.dungeonCustom) and true or false end, set = function(v) local d = q(); if v then d.groups.dungeon = true; d.dungeonCustom = true else d.groups.dungeon = false end; qa(); syncDungeonToggles(); if H.refreshQuick then H.refreshQuick() end end, onCheckButton = function(cb) cbCus = cb end },
        { kind = "button", label = "选择要显示的 5 人本", repaint = true, stack = true, text = function() local c = 0; local s = q().customDungeons or {}; for _ in pairs(s) do c = c + 1 end; return c > 0 and string.format(H.T("已选 %d 个"), c) or "未选择" end, onButton = function(btn) H.__quickDunBtn = btn; H.__quickDunLabel = btn:GetFontString() end, onClick = function(self) local pop = H.__quickDunPop; if pop and pop:IsShown() then pop:Hide() else H.showQuickDunPopup(self) end end },
    } }, x1)
    y2 = H.section(pf, y2, rcolW, { title = "专业分组", single = true, masterGet = function() return q().groups.prof end, masterSet = function(v) q().groups.prof = v; qa() end, rows = {
        { kind = "select", label = "显示范围", options = { { "learned", "只看已学" }, { "all", "全部" } },
          get = function() local m = q().profMode; if m ~= "all" then m = "learned" end return m end, set = function(v) q().profMode = v; qa() end },
        { kind = "toggle", label = "板条箱", get = function() return q().profCrate and true or false end, set = function(v) q().profCrate = v; qa() end },
    } }, x2)
    y2 = H.section(pf, y2, rcolW, { title = "探索分组", single = true, masterGet = function() return q().groups.explore end, masterSet = function(v) q().groups.explore = v; qa() end, rows = {
        { kind = "toggle", label = "40本书", get = function() local e = q().expl or {}; return e.books ~= false end,
          set = function(v) local e = q().expl; if type(e) ~= "table" then e = {}; q().expl = e end; e.books = v; qa() end },
        { kind = "toggle", label = "睡袋", get = function() local e = q().expl or {}; return e.bag ~= false end,
          set = function(v) local e = q().expl; if type(e) ~= "table" then e = {}; q().expl = e end; e.bag = v; qa() end },
    } }, x2)
    y2 = H.section(pf, y2, rcolW, { title = "职业指南分组", single = true, masterGet = function() return q().groups.tier end, masterSet = function(v) q().groups.tier = v; qa() end, rows = {
        { kind = "toggle", label = "本职业", get = function() local t = q().tier or {}; return t["class"] ~= false end,
          set = function(v) local t = q().tier; if type(t) ~= "table" then t = {}; q().tier = t end; t["class"] = v; qa() end },
        { kind = "toggle", label = "团本前装备推荐", get = function() local t = q().tier or {}; return t.bis ~= false end,
          set = function(v) local t = q().tier; if type(t) ~= "table" then t = {}; q().tier = t end; t.bis = v; qa() end },
        { kind = "toggle", label = "团本前推荐任务", get = function() local t = q().tier or {}; return t.prep ~= false end,
          set = function(v) local t = q().tier; if type(t) ~= "table" then t = {}; q().tier = t end; t.prep = v; qa() end },
    } }, x2)
    local total = math.max(ph + 4, -math.min(y1, y2) + 2)
    local limit = (PAGE_H or 524) - 6
    if total > limit then total = limit end
    return total
end

P.appearance = function(pf, w)
    local y = -2
    local themes = { { "green", "绿", { 0.27, 0.75, 0.45 } }, { "youfeng", "青绿", { 0.38, 0.82, 0.49 } }, { "zhangliangying", "金棕", { 0.89, 0.73, 0.35 } }, { "orange", "橙", { 0.93, 0.64, 0.39 } }, { "orangered", "橙红", { 0.91, 0.49, 0.36 } }, { "red", "红", { 0.89, 0.36, 0.35 } }, { "pink", "暗粉", { 0.94, 0.66, 0.74 } }, { "tonghang", "青蓝", { 0.44, 0.79, 0.86 } }, { "qq", "湖蓝", { 0.44, 0.70, 0.88 } } }
    y = H.section(pf, y, w, { title = "主题色", rows = {
        { kind = "swatch", full = true, label = "主题配色", options = themes,
          get = function() local db = ns.DB(); return (db.libHUI and db.libHUI.colorTheme) or "green" end,
          set = function(v) if ns.hui and ns.hui.ApplyColorTheme then ns.hui.ApplyColorTheme(v) end end },
    } })
    y = H.section(pf, y, w, { title = "图标描边", rows = {
        { kind = "select", label = "图标描边", options = { { "glow", "柔光" }, { "line", "实线" }, { "none", "无描边" } },
          get = function() return (ns.hui and ns.hui.RingMode and ns.hui.RingMode()) or "glow" end,
          set = function(v) if ns.hui and ns.hui.SetIconRingMode then ns.hui.SetIconRingMode(v) end end },
    } })
    return -y + 6
end

local function skinChoice(row, x, width, native, name)
    local b = CreateFrame("Button", nil, row, "BackdropTemplate")
    b:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
    b:SetSize(width, 98)
    local solid = "Interface\\Buttons\\WHITE8X8"
    b:SetBackdrop({ bgFile = solid, edgeFile = solid, edgeSize = 2 })
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(34, 34)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 13, -13)
    icon:SetTexture(native and "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\logo_Fruit.tga"
        or "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp")
    local title = H.fs(b, 16, C.white)
    title:SetPoint("LEFT", icon, "RIGHT", 12, 0)
    title:SetText(H.T(name))
    local mark = b:CreateTexture(nil, "OVERLAY")
    mark:SetSize(22, 22)
    mark:SetPoint("RIGHT", b, "RIGHT", -12, 19)
    mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    local desc = H.fs(b, 12, { 0.82, 0.80, 0.76 })
    desc:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 14, 12)
    desc:SetText(H.T(native and "青铜边框、金色标题与游戏原生控件" or "圆角面板与自选主题色，沿用手册原有外观"))
    local samples = {}
    for i = 1, 4 do
        local swatch = b:CreateTexture(nil, "ARTWORK")
        swatch:SetSize(21, 14)
        swatch:SetPoint("RIGHT", mark, "LEFT", -12 - (4 - i) * 24, 0)
        samples[i] = swatch
    end
    local line = b:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPLEFT", b, "TOPLEFT", 14, -57)
    line:SetPoint("TOPRIGHT", b, "TOPRIGHT", -14, -57)
    line:SetHeight(2)
    local function paint()
        local selected = Skin.IsActive() == native
        local palette = not native and ns.hui.LayerSnapshotOf(b.themeKey or "green")
        local accent = native and C.native or palette.ACCENT
        local r, g, blue = ns.VisualComp.RGB(accent[1], accent[2], accent[3])
        local a = selected and 1 or (b.hover and 0.78 or 0.34)
        b:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(r, g, blue, a))
        if native then
            b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.04, 0.03, 0.01, 1))
            samples[1]:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.17, 0.11, 0.04))
            samples[2]:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.51, 0.37, 0.18))
            samples[4]:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.83, 0.75, 0.58))
        else
            local layer = palette.L1
            samples[1]:SetColorTexture(_G.DF_NS.VisualComp.RGB(unpack(palette.L3)))
            samples[2]:SetColorTexture(_G.DF_NS.VisualComp.RGB(unpack(palette.L5)))
            samples[4]:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.89, 0.90, 0.92))
            b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(layer[1], layer[2], layer[3], 1))
        end
        samples[3]:SetColorTexture(_G.DF_NS.VisualComp.RGB(r, g, blue))
        line:SetColorTexture(_G.DF_NS.VisualComp.RGB(r, g, blue, a))
        if selected then title:SetTextColor(1, 1, 1) else title:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, blue)) end
        mark:SetShown(selected)
    end
    b:SetScript("OnEnter", function() b.hover = true; paint() end)
    b:SetScript("OnLeave", function() b.hover = nil; paint() end)
    b:SetScript("OnClick", function()
        if Skin.IsActive() == native then return end
        ping()
        if not Skin.SetActive(native) then
            if InCombatLockdown and InCombatLockdown() then
                H.showToast("战斗结束后再切换皮肤")
            else
                H.showToast("未能切换皮肤，已保留原来的外观")
            end
        end
    end)
    return function(key) b.themeKey = key; paint() end
end

local function skinPicker(body, y, w, spec)
    local card = H.card(body, 0, y, w, spec.label)
    card.__isSection, card.__secTitle = true, spec.label
    card:SetHeight(150)
    local row = CreateFrame("Frame", nil, card)
    row.__label = spec.label
    row:SetSize(w - 2 * PAD, 98)
    row:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -36)
    local width = math.floor((w - 2 * PAD - 12) / 2)
    local modern = skinChoice(row, 0, width, false, spec.options[1][2])
    local native = skinChoice(row, width + 12, width, true, spec.options[2][2])
    return y - 158, function(key) modern(key); native(key) end
end

local function refreshAppearance()
    local tab = tabFrames["appearance#1"]
    if tab and tab.paintSkin then tab.paintSkin() end
end

P.appearanceTheme = function(pf, w)
    local y = -2
    local themes = { { "green", "绿", { 0.27, 0.75, 0.45 } }, { "youfeng", "青绿", { 0.38, 0.82, 0.49 } }, { "zhangliangying", "金棕", { 0.89, 0.73, 0.35 } }, { "orange", "橙", { 0.93, 0.64, 0.39 } }, { "orangered", "橙红", { 0.91, 0.49, 0.36 } }, { "red", "红", { 0.89, 0.36, 0.35 } }, { "pink", "暗粉", { 0.94, 0.66, 0.74 } }, { "tonghang", "青蓝", { 0.44, 0.79, 0.86 } }, { "qq", "湖蓝", { 0.44, 0.70, 0.88 } } }
    local colors = { kind = "swatch", full = true, label = "主题配色", options = themes, modern = Skin and true,
        get = function()
            local hui = DungeonsForeverDB and DungeonsForeverDB.libHUI
            return (hui and hui.colorTheme) or "green"
        end,
        set = function(v) if ns.hui and ns.hui.ApplyColorTheme then ns.hui.ApplyColorTheme(v) end end }
    local paint
    if Skin then
        local spec = {
            kind = "select", label = "界面皮肤", options = { { false, "手册默认风格" }, { true, "原生风格（水果版）" } },
            get = Skin.IsActive, alias = "原生风格 原生风格（水果版） 水果版 水果 魔兽世界无限 游戏皮肤 现代皮肤 原生皮肤 手册默认风格 风格 forever skin hui pifu",
        }
        if H.building and H.building.capture then
            H.building.section = spec.label
            H.recordIndex(pf, spec)
            H.building.section = "主题色"
            H.recordIndex(pf, colors)
            return 0
        end
        y, paint = skinPicker(pf, y, w, spec)
    end
    y = H.section(pf, y, w, { title = "主题色", rows = { colors } })
    if Skin then
        y = H.previewTheme(pf, y, w)
        local function refresh()
            local native = Skin.IsActive()
            local key = colors.get()
            paint(key)
            colors.__caption:SetText(H.T(native and "主题配色（切回手册默认风格后可调整，原配色已保留）" or colors.label))
            for i, dot in ipairs(colors.__dots) do
                dot:SetEnabled(not native)
                dot:SetAlpha(native and 0.55 or 1)
                dot.hl:SetShown(colors.options[i][1] == key)
            end
        end
        pf.__page.paintSkin = refresh
        refresh()
    end
    return -y + 6
end

P.appearanceRing = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "图标描边", rows = {
        { kind = "select", label = "图标描边", options = { { "glow", "柔光" }, { "line", "实线" }, { "none", "无描边" } },
          get = function() return (ns.hui and ns.hui.RingMode and ns.hui.RingMode()) or "glow" end,
          set = function(v) if ns.hui and ns.hui.SetIconRingMode then ns.hui.SetIconRingMode(v) end end },
    } })
    return -y + 6
end

P.appearanceComp = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "画面补偿", rows = {
        { kind = "toggle", label = "跟随游戏画面设置补偿颜色",
          help = "开启后，本插件会抵消游戏画面（伽马、亮度、对比度）对界面颜色的影响，让界面显示回设计原色。默认关闭；修改后需重载界面生效。",
          get = function() return (ns.VisualComp and ns.VisualComp.SettingOn and ns.VisualComp.SettingOn()) and true or false end,
          set = function(v)
              local db = ns.DB()
              db.libHUI = db.libHUI or {}
              db.libHUI.colorComp = v and true or false
              if ns.ConfirmReload then
                  ns.ConfirmReload(H.T(v and "「画面补偿」已开启，重载界面后生效" or "「画面补偿」已关闭，重载界面后生效"))
              end
          end },
    } })
    y = H.section(pf, y, w, { title = "说明", rows = {
        { kind = "note", full = true, text = "只改本插件自己的颜色，不会修改游戏画面设置，也不影响其它插件和游戏原生界面；图标与贴图不参与补偿，纯白与纯黑无法完全还原。" },
    } })
    return -y + 6
end

P.appearanceCalib = function(pf, w)
    local y = -2
    local card = H.card(pf, 0, y, w)
    local pad = 16
    local t = H.fs(card, 14, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -10)
    t:SetText(H.T("卡片与文字对齐"))
    local desc = H.fs(card, 12, C.dim)
    desc:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -34)
    desc:SetWidth(w - pad * 2)
    desc:SetJustifyH("LEFT")
    desc:SetText(H.T("对照下面这行，把卡片调到与文字上下齐平。"))
    local host = CreateFrame("Frame", nil, card)
    host:SetSize(math.min(388, w - pad * 2), 34)
    host:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -60)
    local main = H.fs(host, 14, { 0.95, 0.96, 0.98 })
    main:SetPoint("LEFT", host, "LEFT", 0, 0)
    main:SetText(H.T("寻找背包"))
    local chip
    if ns.hui and ns.hui.MakeSolidChip then
        chip = ns.hui.MakeSolidChip(host, (host:GetFrameLevel() or 0) + 2, (ns.hui.ChipH and ns.hui.ChipH(14)) or 14)
    end
    local function dy()
        if ns.ChipCalib and ns.ChipCalib.dy then return ns.ChipCalib.dy() end
        local k = (ns.hui and ns.hui.ChipK and ns.hui.ChipK()) or 0
        local lh = (ns.hui and ns.hui.ChipLineH and ns.hui.ChipLineH(14)) or 14
        return k * lh
    end
    local val = H.fs(card, 14, { 0.85, 0.93, 1.0 })
    val:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -104)
    local function repaint()
        if chip then
            chip:ClearAllPoints()
            chip:SetPoint("LEFT", main, "RIGHT", 6, dy())
            if ns.hui and ns.hui.PaintSolidChip then ns.hui.PaintSolidChip(chip, H.T("可共享"), { 0.45, 0.86, 0.55 }) end
        end
        val:SetText(string.format(H.T("当前偏移 %+.2f"), dy()))
    end
    local function stepFn(s)
        return function()
            if ns.ChipCalib and ns.ChipCalib.step then pcall(ns.ChipCalib.step, s) end
            repaint()
        end
    end
    local function resetFn()
        if ns.ChipCalib and ns.ChipCalib.reset then pcall(ns.ChipCalib.reset) end
        repaint()
    end
    repaint()
    local hint = H.fs(card, 12, C.note)
    hint:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -128)
    hint:SetWidth(w - pad * 2)
    hint:SetJustifyH("LEFT")
    hint:SetText(H.T("默认已对齐，一般不用动；只有换到字形差别很大的字体时才需微调。"))
    card:SetHeight(164)
    y = y - 164 - 8
    y = H.section(pf, y, w, { title = "微调", rows = {
        { kind = "button", label = "上移 0.5", text = "上移 0.5", onClick = stepFn(0.5) },
        { kind = "button", label = "上移 0.1", text = "上移 0.1", onClick = stepFn(0.1) },
        { kind = "button", label = "下移 0.5", text = "下移 0.5", onClick = stepFn(-0.5) },
        { kind = "button", label = "下移 0.1", text = "下移 0.1", onClick = stepFn(-0.1) },
        { kind = "button", label = "重置", text = "重置", full = true, onClick = resetFn },
    } })
    return -y + 6
end

local ENH_NOW = (_G.DF_NS.VisualComp.Code("6fd98a") .. H.T("即时生效") .. "|r")
local ENH_RELOAD = (_G.DF_NS.VisualComp.Code("d4b25a") .. H.T("重载生效") .. "|r")
_G.DF_NS.VisualComp.OnRefresh(function()
    ENH_NOW = _G.DF_NS.VisualComp.Text(ENH_NOW)
    ENH_RELOAD = _G.DF_NS.VisualComp.Text(ENH_RELOAD)
end)

local function EnhBG(f, cr, col)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(f, cr or 6, col or ns.hui.layer.L1, "both", true, 1)
    else
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.06, 0.07, 0.09, 0.96))
        f:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
end

local function EnhWin(parent, x, y, w, h, title, sub)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    EnhBG(f, 6, nil)
    local t = H.fs(f, 12, { 1, 0.82, 0 })
    t:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -6)
    t:SetText(H.T(title))
    local xb = H.fs(f, 12, C.note)
    xb:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, -6)
    xb:SetText("×")
    local s
    if sub and sub ~= "" then
        s = H.fs(f, 11, C.note)
        s:SetPoint("TOPLEFT", t, "TOPRIGHT", 8, 0)
        s:SetText(sub)
        s:SetWordWrap(false)
    end
    local line = f:CreateTexture(nil, "ARTWORK")
    H.divc(line)
    line:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -24)
    line:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -24)
    line:SetHeight(1)
    return f, s
end

local function EnhTabBar(parent, x, y, tabs)
    local out = {}
    local tx = x
    for i = 1, #tabs do
        local sp = tabs[i]
        local w = sp.w or 34
        local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        b:SetSize(w, 18)
        b:SetPoint("TOPLEFT", parent, "TOPLEFT", tx, y)
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            ns.hui.BuildRoundedBG(b, 4, sp.on and ns.hui.layer.L4 or ns.hui.layer.L2, "both", true, 1)
        else
            b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(sp.on and 0.20 or 0.09, sp.on and 0.22 or 0.10, sp.on and 0.28 or 0.13, 1))
            b:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(sp.on and 0.85 or 0.30, sp.on and 0.70 or 0.30, sp.on and 0.30 or 0.30, 1))
        end
        local fs = H.fs(b, 11, sp.added and { 1, 0.84, 0.35 } or { 0.86, 0.88, 0.92 })
        fs:SetPoint("CENTER", b, "CENTER", 0, 0)
        fs:SetText(H.T(sp.text))
        if sp.added then
            local dot = b:CreateTexture(nil, "OVERLAY")
            dot:SetSize(4, 4)
            dot:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
            dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.25, 0.85, 0.35, 1))
        end
        out[#out + 1] = b
        tx = tx + w + 4
    end
    return out
end

local function EnhIcon(parent, x, y, size, tex)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetSize(size, size)
    t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if tex then
        pcall(t.SetTexture, t, tex)
        t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    return t
end

local function EnhBadge(parent, relTo, x, y, num)
    local b = CreateFrame("Frame", nil, parent)
    b:SetSize(14, 14)
    b:SetPoint("TOPLEFT", relTo, "TOPLEFT", x, y)
    local g = b:CreateTexture(nil, "ARTWORK")
    g:SetAllPoints()
    g:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    g:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.64, 0.26, 0.18, 1))
    local t = H.fs(b, 10, { 1, 0.92, 0.82 }, "OUTLINE")
    t:SetPoint("CENTER", b, "CENTER", 0, 0)
    t:SetText(tostring(num))
    return b
end

local function EnhBtn(parent, x, y, w, h, text, gold)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local col = gold and { 0.30, 0.23, 0.11, 1 } or ns.hui.layer.L3
        ns.hui.BuildRoundedBG(b, 4, col, "both", true, 1)
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.13, 0.14, 0.17, 1))
        b:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(gold and 0.80 or 0.35, gold and 0.62 or 0.35, gold and 0.20 or 0.35, 1))
    end
    local fs = H.fs(b, 11, gold and { 1, 0.85, 0.35 } or { 0.90, 0.90, 0.90 })
    fs:SetPoint("CENTER", b, "CENTER", 0, 0)
    fs:SetText(H.T(text))
    return b
end

local ENH_BRAND_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp"
local ENH_WEAPON_TEX = "Interface\\AddOns\\DungeonsForever\\Media\\Brand\\WeaponBook.blp"
local ENH_TAB_LOGO = "|TInterface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp:17:17:0:0:128:128:0:128:0:128|t "
local ENH_SKILL_KIT = {
    alchemy = "Alchemy", blacksmithing = "Blacksmithing", enchanting = "Enchanting",
    engineering = "Engineering", herbalism = "Herbalism", inscription = "Inscription",
    jewelcrafting = "Jewelcrafting", leatherworking = "Leatherworking", mining = "Mining",
    skinning = "Skinning", tailoring = "Tailoring", cooking = "Cooking",
    ["first-aid"] = "FirstAid", fishing = "Fishing", poisons = "Poisons",
    comprehension = "Comprehension",
}
local ENH_CHECK_MARK = " |A:Talents-Checkmark-c60:15:20:0:0|a "

local function EnhTabHost(parent, minW, maxW)
    local h = CreateFrame("Frame", nil, parent)
    h.minTabWidth, h.maxTabWidth = minW or 1, maxW or 150
    h.tabs = {}
    function h:GetTabWidthConstraints() return self.minTabWidth, self.maxTabWidth end
    function h:PlayTabSelectSound() end
    function h:SetTabVisuallySelected() end
    function h:SetTab() end
    return h
end

local function EnhNativeWin(parent, x, y, w, h, title, portrait, targetW)
    local base = (parent:GetFrameLevel() or 0) + 30
    local ok, f = pcall(CreateFrame, "Frame", nil, parent, "PortraitFrameTemplate")
    if ok and f then
        f:SetSize(w, h)
        pcall(f.SetBorder, f, "PortraitFrameTemplate")
        local tc = f.TitleContainer
        local tx = tc and (tc.TitleText or tc.Title)
        if tx then pcall(tx.SetText, tx, H.T(title or "")) end
        local pc = f.PortraitContainer
        local ptex = pc and pc.portrait
        if ptex then
            if portrait then pcall(ptex.SetTexture, ptex, portrait) end
            pcall(ptex.SetTexCoord, ptex, 0, 1, 0, 1)
        end
        if f.CloseButton then
            pcall(f.CloseButton.EnableMouse, f.CloseButton, false)
            pcall(f.CloseButton.SetScript, f.CloseButton, "OnClick", function() end)
        end
        pcall(f.EnableMouse, f, false)
        f:SetFrameLevel(base)
        if f.NineSlice then pcall(f.NineSlice.SetFrameLevel, f.NineSlice, base + 20) end
        if pc then pcall(pc.SetFrameLevel, pc, base + 10) end
        if tc then pcall(tc.SetFrameLevel, tc, base + 30) end
        if f.CloseButton then pcall(f.CloseButton.SetFrameLevel, f.CloseButton, base + 30) end
    else
        f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        f:SetSize(w, h)
        EnhBG(f, 6, nil)
        local t = H.fs(f, 12, { 1, 0.82, 0 })
        t:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -6)
        t:SetText(H.T(title or ""))
        f:SetFrameLevel(base)
    end
    local s = (targetW and targetW > 0) and (targetW / w) or 1
    if s ~= 1 then f:SetScale(s) end
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", (x or 0) / s, (y or 0) / s)
    return f, base, math.floor(h * s + 0.5), s
end

local function EnhIconTab(host, icon, selected, base)
    local ok, b = pcall(CreateFrame, "Button", nil, host, "SpellBookCategoryTabTemplate")
    if not (ok and b) then return nil end
    pcall(b.Init, b, 0, nil, icon)
    pcall(b.EnableMouse, b, false)
    pcall(b.SetFrameLevel, b, base + 25)
    if b.SetTabSelected then pcall(b.SetTabSelected, b, selected and true or false) end
    return b
end

local function EnhTextTab(host, text, selected, tmpl, base, width)
    local ok, b = pcall(CreateFrame, "Button", nil, host, tmpl or "TabSystemButtonTemplate")
    if not (ok and b) then return nil end
    pcall(b.Init, b, 0, text, nil)
    if width and b.SetTabWidth then pcall(b.SetTabWidth, b, width) end
    pcall(b.EnableMouse, b, false)
    pcall(b.SetFrameLevel, b, base + 25)
    if b.SetTabSelected then pcall(b.SetTabSelected, b, selected and true or false) end
    return b
end

local function EnhNativeBtn(parent, x, y, w, h, text, base)
    local ok, b = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not (ok and b) then return nil end
    b:SetSize(w, h)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    pcall(b.SetText, b, H.T(text or ""))
    pcall(b.EnableMouse, b, false)
    if base then pcall(b.SetFrameLevel, b, base + 25) end
    return b
end

local function EnhWinBg(parent, atlas, l, r, t, b)
    local tex = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    if atlas then pcall(tex.SetAtlas, tex, atlas, false) end
    tex:SetPoint("TOPLEFT", parent, "TOPLEFT", l or 0, t or 0)
    tex:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", r or 0, b or 0)
    return tex
end

local function EnhBronzeFrame(b)
    if type(b) ~= "table" then return end
    local parts = {}
    local CT = _G.C_Texture
    local info
    if CT and CT.GetAtlasInfo then
        local ok, v = pcall(CT.GetAtlasInfo, "UI-HUD-ActionBar-Frame")
        if ok then info = v end
    end
    if type(info) == "table" and info.file and info.width and info.height then
        local file = info.file
        local l, r, tp, bo = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
        local w, h = info.width, info.height
        local du, dv = r - l, bo - tp
        local ml, mt, mr, mb = 16, 20, 16, 20
        if type(info.sliceData) == "table" and type(info.rawSize) == "table" and (info.rawSize.x or 0) > 0 then
            local k = w / info.rawSize.x
            ml = (info.sliceData.marginLeft or 32) * k
            mr = (info.sliceData.marginRight or 32) * k
            mt = (info.sliceData.marginTop or 40) * k
            mb = (info.sliceData.marginBottom or 40) * k
        end
        local us = { { 0, ml / w }, { ml / w, 1 - mr / w }, { 1 - mr / w, 1 } }
        local vs = { { 0, mt / h }, { mt / h, 1 - mb / h }, { 1 - mb / h, 1 } }
        for i = 1, 9 do
            local tx = b:CreateTexture(nil, "BORDER")
            local col = ((i - 1) % 3) + 1
            local row = math.floor((i - 1) / 3) + 1
            tx:SetTexture(file)
            tx:SetTexCoord(l + du * us[col][1], l + du * us[col][2], tp + dv * vs[row][1], tp + dv * vs[row][2])
            tx:SetBlendMode("BLEND")
            parts[i] = tx
        end
        local q = parts
        q[1]:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        q[1]:SetSize(ml, mt)
        q[3]:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
        q[3]:SetSize(mr, mt)
        q[7]:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        q[7]:SetSize(ml, mb)
        q[9]:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
        q[9]:SetSize(mr, mb)
        q[2]:SetPoint("TOPLEFT", q[1], "TOPRIGHT", 0, 0)
        q[2]:SetPoint("BOTTOMRIGHT", q[3], "BOTTOMLEFT", 0, 0)
        q[8]:SetPoint("TOPLEFT", q[7], "TOPRIGHT", 0, 0)
        q[8]:SetPoint("BOTTOMRIGHT", q[9], "BOTTOMLEFT", 0, 0)
        q[4]:SetPoint("TOPLEFT", q[1], "BOTTOMLEFT", 0, 0)
        q[4]:SetPoint("BOTTOMRIGHT", q[7], "TOPRIGHT", 0, 0)
        q[6]:SetPoint("TOPLEFT", q[3], "BOTTOMLEFT", 0, 0)
        q[6]:SetPoint("BOTTOMRIGHT", q[9], "TOPRIGHT", 0, 0)
        q[5]:Hide()
    else
        local br, bg, bb = 0.62, 0.45, 0.22
        local top = b:CreateTexture(nil, "BORDER")
        top:SetColorTexture(_G.DF_NS.VisualComp.RGB(br, bg, bb, 0.95))
        top:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        top:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
        top:SetHeight(2)
        local bot = b:CreateTexture(nil, "BORDER")
        bot:SetColorTexture(_G.DF_NS.VisualComp.RGB(br, bg, bb, 0.95))
        bot:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        bot:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
        bot:SetHeight(2)
        local lef = b:CreateTexture(nil, "BORDER")
        lef:SetColorTexture(_G.DF_NS.VisualComp.RGB(br, bg, bb, 0.95))
        lef:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
        lef:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        lef:SetWidth(2)
        local rig = b:CreateTexture(nil, "BORDER")
        rig:SetColorTexture(_G.DF_NS.VisualComp.RGB(br, bg, bb, 0.95))
        rig:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
        rig:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
        rig:SetWidth(2)
    end
end

local function EnhInnerFrame(parent, x, y, w, h, lvl)
    local f = CreateFrame("Frame", nil, parent)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y or 0)
    f:SetSize(w, h)
    if lvl then f:SetFrameLevel(lvl) end
    local function tx(atlas, ax, px, py, ax2, px2, py2, wd, hgt)
        local t = f:CreateTexture(nil, "BORDER")
        pcall(t.SetAtlas, t, atlas)
        t:SetPoint(ax, f, ax, px, py)
        if ax2 then t:SetPoint(ax2, f, ax2, px2, py2) end
        if wd then t:SetWidth(wd) end
        if hgt then t:SetHeight(hgt) end
        return t
    end
    tx("UI-Frame-InnerTopLeft", "TOPLEFT", 0, 0, nil, nil, nil, 6, 6)
    tx("UI-Frame-InnerTopRight", "TOPRIGHT", 0, 0, nil, nil, nil, 6, 6)
    tx("UI-Frame-InnerBotLeftCorner", "BOTTOMLEFT", 0, 0, nil, nil, nil, 6, 6)
    tx("UI-Frame-InnerBotRight", "BOTTOMRIGHT", 0, 0, nil, nil, nil, 6, 6)
    tx("_UI-Frame-InnerTopTile", "TOPLEFT", 6, 0, "TOPRIGHT", -6, 0, nil, 3)
    tx("_UI-Frame-InnerBotTile", "BOTTOMLEFT", 6, 0, "BOTTOMRIGHT", -6, 0, nil, 3)
    tx("!UI-Frame-InnerLeftTile", "TOPLEFT", 0, -6, "BOTTOMLEFT", 0, 6, 3, nil)
    tx("!UI-Frame-InnerRightTile", "TOPRIGHT", 0, -6, "BOTTOMRIGHT", 0, 6, 3, nil)
    return f
end

local function EnhLoadAddon(...)
    local names = { ... }
    for i = 1, #names do
        local nm = names[i]
        local loaded = false
        if type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function" then
            local ok, v = pcall(C_AddOns.IsAddOnLoaded, nm)
            loaded = ok and v and true or false
        end
        if not loaded then
            if type(C_AddOns) == "table" and type(C_AddOns.LoadAddOn) == "function" then
                pcall(C_AddOns.LoadAddOn, nm)
            elseif type(LoadAddOn) == "function" then
                pcall(LoadAddOn, nm)
            end
        end
    end
end

local function EnhMinButton(win, base)
    if not (win and win.CloseButton) then return nil end
    local ok, mm = pcall(CreateFrame, "Frame", nil, win, "MaximizeMinimizeButtonFrameTemplate")
    if not (ok and mm) then return nil end
    pcall(mm.SetPoint, mm, "RIGHT", win.CloseButton, "LEFT", 0, 0)
    pcall(mm.SetFrameLevel, mm, (base or 0) + 30)
    return mm
end

local function EnhSeqText(map, t, idx)
    local list = type(map) == "table" and map[t] and map[t][idx]
    if not (list and #list > 0) then return nil end
    local parts, i = {}, 1
    while i <= #list do
        local j = i
        local same = true
        while j < #list and (list[j + 1] == list[j] + 1 or list[j + 1] == list[j]) do
            if list[j + 1] ~= list[j] then same = false end
            j = j + 1
        end
        if j > i and not same then
            parts[#parts + 1] = list[i] .. "-" .. list[j]
        else
            parts[#parts + 1] = tostring(list[i])
        end
        i = j + 1
    end
    return table.concat(parts, ",")
end

local function EnhDungeonName(id)
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    if type(dd) == "table" then
        for i = 1, #dd do
            local d = dd[i]
            if type(d) == "table" and d.id == id then return d.name or d.id end
        end
    end
    return tostring(id or "")
end

local function EnhSpellLines()
    local out = {}
    local sb = _G.C_SpellBook
    if type(sb) ~= "table" then return out end
    local ok, n = pcall(sb.GetNumSpellBookSkillLines)
    if not ok or type(n) ~= "number" or n <= 0 then return out end
    for i = 1, n do
        local okl, info = pcall(sb.GetSpellBookSkillLineInfo, i)
        if okl and type(info) == "table" and not info.shouldHide then
            local line = { name = info.name or "", icon = info.iconID, items = {}, seen = {} }
            local cnt = tonumber(info.numSpellBookItems) or 0
            local off = tonumber(info.itemIndexOffset) or 0
            for j = 1, cnt do
                if #line.items >= 6 then break end
                local oki, it = pcall(sb.GetSpellBookItemInfo, off + j, 0)
                if oki and type(it) == "table" and type(it.name) == "string" and it.name ~= "" and not line.seen[it.name] then
                    line.seen[it.name] = true
                    local icon = it.iconID
                    if not icon and type(sb.GetSpellBookItemTexture) == "function" then
                        local okt, tex = pcall(sb.GetSpellBookItemTexture, off + j, 0)
                        if okt then icon = tex end
                    end
                    local sub = it.subName
                    if type(sub) ~= "string" or sub == "" then
                        local sid = tonumber(it.spellID)
                        if sid and _G.C_Spell and type(_G.C_Spell.GetSpellSubtext) == "function" then
                            local oks, v = pcall(_G.C_Spell.GetSpellSubtext, sid)
                            if oks and type(v) == "string" then sub = v end
                        end
                    end
                    local passive = it.isPassive and true or false
                    if (type(sub) ~= "string" or sub == "") and passive then sub = H.T("被动") end
                    line.items[#line.items + 1] = { name = it.name, icon = icon, sub = sub or "", passive = passive }
                end
            end
            if #line.items > 0 then out[#out + 1] = line end
            if #out >= 4 then break end
        end
    end
    return out
end

local function EnhTalentInfo()
    local cls
    local okc, _, token = pcall(UnitClass, "player")
    if okc and type(token) == "string" then cls = string.upper(token) end
    local TD = ns.TalentTrees
    local d = (type(TD) == "table" and cls and TD[cls]) or nil
    local ranks = {}
    local ct, tr = _G.C_ClassTalents, _G.C_Traits
    if type(ct) == "table" and type(tr) == "table" and type(ct.GetActiveConfigID) == "function" then
        local ok, cid = pcall(ct.GetActiveConfigID)
        if ok and cid then
            local ok1, ci = pcall(tr.GetConfigInfo, cid)
            if ok1 and type(ci) == "table" and type(ci.treeIDs) == "table" and ci.treeIDs[1] then
                local ok2, nodes = pcall(tr.GetTreeNodes, ci.treeIDs[1])
                if ok2 and type(nodes) == "table" then
                    for i = 1, #nodes do
                        local oki, ni = pcall(tr.GetNodeInfo, cid, nodes[i])
                        if oki and type(ni) == "table" then
                            local ae = ni.activeEntry
                            local eid = type(ae) == "table" and ae.entryID or nil
                            if eid then
                                local oke, e = pcall(tr.GetEntryInfo, cid, eid)
                                if oke and type(e) == "table" and e.definitionID then
                                    local okd, def = pcall(tr.GetDefinitionInfo, e.definitionID)
                                    if okd and type(def) == "table" and type(def.spellID) == "number" then
                                        ranks[def.spellID] = { cur = tonumber(ni.ranksPurchased) or 0, max = tonumber(ni.maxRanks) or 0 }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local order = {}
    local TP = type(cls) == "string" and ns.TalentPlans and ns.TalentPlans[cls] or nil
    local plan
    if type(TP) == "table" then
        for i = 1, #TP do
            if type(TP[i]) == "table" and type(TP[i].seq) == "table" and #TP[i].seq > 0 then plan = TP[i] break end
        end
    end
    if plan then
        local n = 0
        for k = 1, #plan.seq do
            local s = plan.seq[k]
            local t = type(s) == "table" and tonumber(s[1]) or nil
            local idx = type(s) == "table" and tonumber(s[2]) or nil
            if t and idx then
                local key = t .. ":" .. idx
                if not order[key] then
                    n = n + 1
                    order[key] = n
                end
            end
        end
    end
    return d, ranks, order, plan
end

local function EnhSpecHeads()
    local out = {}
    local ct, tr = _G.C_ClassTalents, _G.C_Traits
    if type(ct) ~= "table" or type(tr) ~= "table" then return out end
    if type(ct.GetActiveConfigID) ~= "function" then return out end
    local ok, cid = pcall(ct.GetActiveConfigID)
    if not ok or not cid then return out end
    local ok1, ci = pcall(tr.GetConfigInfo, cid)
    if not ok1 or type(ci) ~= "table" or type(ci.treeIDs) ~= "table" or not ci.treeIDs[1] then return out end
    local ok2, disps = pcall(tr.GetGroupDisplayInfoByTreeID, ci.treeIDs[1])
    if not ok2 or type(disps) ~= "table" then return out end
    local gids, giBy = {}, {}
    for i = 1, #disps do
        local d = disps[i]
        if type(d) == "table" and d.groupID then gids[#gids + 1] = d.groupID end
    end
    if #gids > 0 then
        local ok3, gis = pcall(tr.GetGroupCurrencyInfo, cid, gids)
        if ok3 and type(gis) == "table" then
            for i = 1, #gis do
                local g = gis[i]
                if type(g) == "table" and g.traitNodeGroupID then giBy[g.traitNodeGroupID] = g end
            end
        end
    end
    for i = 1, #disps do
        local d = disps[i]
        if type(d) == "table" then
            local g = giBy[d.groupID]
            local spent = 0
            if type(g) == "table" and type(g.currencyInfos) == "table" and type(g.currencyInfos[1]) == "table" then
                spent = tonumber(g.currencyInfos[1].spent) or 0
            end
            out[#out + 1] = { name = d.displayName or "", icon = d.icon, spent = spent }
        end
    end
    return out
end

local function EnhLegacyInfo()
    local trees, byNid = {}, {}
    local tr = _G.C_Traits
    if type(tr) ~= "table" or type(tr.GetConfigsByType) ~= "function" then return trees, byNid end
    local ok, cfgs = pcall(tr.GetConfigsByType, 3)
    if not ok or type(cfgs) ~= "table" or not cfgs[1] then return trees, byNid end
    local cid = cfgs[1]
    local ok1, ci = pcall(tr.GetConfigInfo, cid)
    if not ok1 or type(ci) ~= "table" or type(ci.treeIDs) ~= "table" then return trees, byNid end
    local names = { "专业", "冒险", "充裕" }
    for i = 1, #ci.treeIDs do
        if #trees >= 3 then break end
        local okl, list = pcall(tr.GetTreeNodes, ci.treeIDs[i])
        if okl and type(list) == "table" and #list > 0 then
            local tree = { name = names[#trees + 1] or "", nodes = {}, spent = 0 }
            for k = 1, #list do
                local nid = list[k]
                local okn, ni = pcall(tr.GetNodeInfo, cid, nid)
                if okn and type(ni) == "table" then
                    local nd = { nid = nid, name = "", icon = nil, cur = tonumber(ni.ranksPurchased) or 0, max = tonumber(ni.maxRanks) or 0,
                        posX = tonumber(ni.posX) or 0, posY = tonumber(ni.posY) or 0 }
                    local ae = ni.activeEntry
                    local eid = type(ae) == "table" and ae.entryID or nil
                    if eid then
                        local oke, e = pcall(tr.GetEntryInfo, cid, eid)
                        if oke and type(e) == "table" and e.definitionID then
                            local okd, def = pcall(tr.GetDefinitionInfo, e.definitionID)
                            if okd and type(def) == "table" and type(def.spellID) == "number" then
                                local oks, sp = pcall(C_Spell.GetSpellInfo, def.spellID)
                                if oks and type(sp) == "table" then
                                    nd.name = sp.name or ""
                                    nd.icon = sp.iconID
                                end
                            end
                        end
                    end
                    tree.nodes[#tree.nodes + 1] = nd
                    tree.spent = tree.spent + nd.cur
                    byNid[nid] = nd
                end
            end
            if #tree.nodes > 0 then trees[#trees + 1] = tree end
        end
    end
    return trees, byNid
end

local function EnhMapInfo()
    local mapID
    if _G.C_Map and _G.C_Map.GetBestMapForUnit then
        local ok, v = pcall(_G.C_Map.GetBestMapForUnit, "player")
        if ok and type(v) == "number" then mapID = v end
    end
    local bestMap = mapID
    local rows = {}
    local W = ns.MapWorldModule
    if type(W) == "table" and type(W.EntriesIn) == "function" and mapID then
        local ok, r = pcall(W.EntriesIn, mapID)
        if ok and type(r) == "table" then rows = r end
    end
    if #rows == 0 then
        local DE = ns.DungeonEntry
        if type(DE) == "table" then
            local best
            for id, e in pairs(DE) do
                if type(e) == "table" and type(e[1]) == "number" and type(e[2]) == "number" and type(e[3]) == "number" then
                    local key = tostring(id)
                    if not best or key < best.key then best = { id = id, key = key, x = e[2], y = e[3], mapID = e[1], raid = e[5] == true } end
                end
            end
            if best then
                rows = { { id = best.id, name = EnhDungeonName(best.id), x = best.x, y = best.y, raid = best.raid } }
                mapID = best.mapID
            end
        end
    end
    local mapName = ""
    if mapID and _G.C_Map and _G.C_Map.GetMapInfo then
        local ok, mi = pcall(_G.C_Map.GetMapInfo, mapID)
        if ok and type(mi) == "table" and type(mi.name) == "string" then mapName = mi.name end
    end
    return mapName, rows, mapID, bestMap
end

local function EnhProfInfo()
    local API = ns.ProfAPI
    if type(API) ~= "table" then return nil end
    local pset = type(API.PlayerProfSet) == "function" and API.PlayerProfSet() or {}
    local list = type(API.ProfessionList) == "function" and API.ProfessionList() or {}
    local slug, pname, plevel, picon
    for i = 1, #list do
        local s = list[i]
        if pset[s] and pset[s] > 0 then
            local info = type(API.ProfessionInfo) == "function" and API.ProfessionInfo(s) or nil
            if info and info.hasRecipes then
                slug, pname, plevel, picon = s, info.name, pset[s], info.icon
                break
            end
        end
    end
    if not slug then
        for i = 1, #list do
            local s = list[i]
            if pset[s] then
                local info = type(API.ProfessionInfo) == "function" and API.ProfessionInfo(s) or nil
                if info and info.hasRecipes then slug, pname, plevel, picon = s, info.name, pset[s], info.icon; break end
            end
        end
    end
    if not slug then return nil end
    local DS = ns.ProfDataStore
    local bucket = (type(DS) == "table" and type(DS.EnsureRecipes) == "function") and DS.EnsureRecipes(slug) or nil
    local recipes = type(bucket) == "table" and bucket.recipes or nil
    local picks = {}
    if type(recipes) == "table" then
        local sids = {}
        for sid, rec in pairs(recipes) do
            if type(rec) == "table" and rec.availability == "live" and type(rec.outputItemID) == "number" and type(rec.reagents) == "table" and #rec.reagents > 0 then
                sids[#sids + 1] = sid
            end
        end
        table.sort(sids)
        local function score(rec)
            local learn = tonumber(rec.learnedAt) or 0
            local grey = tonumber(rec.grey) or 0
            if learn <= (plevel or 0) and (grey == 0 or grey >= (plevel or 0)) then return 0 end
            return 1 + math.abs(learn - (plevel or 0)) / 100
        end
        local ranked = {}
        for i = 1, #sids do ranked[#ranked + 1] = { sid = sids[i], rec = recipes[sids[i]] } end
        table.sort(ranked, function(a, b)
            local sa, sb = score(a.rec), score(b.rec)
            if sa ~= sb then return sa < sb end
            return a.sid < b.sid
        end)
        local TPmod = ns.ProfTradePrice
        for i = 1, math.min(#ranked, 3) do
            local e = ranked[i]
            local rec = e.rec
            local sp = _G.C_Spell and type(_G.C_Spell.GetSpellInfo) == "function" and _G.C_Spell.GetSpellInfo(e.sid) or nil
            local nm = type(sp) == "table" and sp.name or nil
            if type(nm) == "string" and nm ~= "" then
                local recipe = { recipeID = e.sid, productID = rec.outputItemID, reagents = {} }
                local mats = {}
                for k = 1, #rec.reagents do
                    if k > 3 then break end
                    local m = rec.reagents[k]
                    if type(m) == "table" and type(m.itemID) == "number" then
                        local qty = tonumber(m.count) or 1
                        recipe.reagents[#recipe.reagents + 1] = { m.itemID, qty }
                        local iname = type(API.ItemName) == "function" and API.ItemName(m.itemID) or ("#" .. tostring(m.itemID))
                        local unit = type(API.MatPriceOf) == "function" and API.MatPriceOf(m.itemID) or nil
                        local icon2
                        if _G.C_Item and type(_G.C_Item.GetItemInfoInstant) == "function" then
                            local r = { pcall(_G.C_Item.GetItemInfoInstant, m.itemID) }
                            if r[1] and type(r[6]) == "number" then icon2 = r[6] end
                        end
                        mats[#mats + 1] = { id = m.itemID, name = iname, qty = qty, unit = tonumber(unit), icon = icon2 }
                    end
                end
                local lines, dur
                if i == 1 and type(TPmod) == "table" then
                    if type(TPmod.BuildLines) == "function" then
                        local okl, v = pcall(TPmod.BuildLines, recipe)
                        if okl and type(v) == "table" then lines = v end
                    end
                    if type(TPmod.Durations) == "function" then
                        local okd, v = pcall(TPmod.Durations, e.sid)
                        if okd and type(v) == "table" then dur = v end
                    end
                end
                picks[#picks + 1] = { sid = e.sid, name = nm, icon = type(sp) == "table" and sp.iconID or nil, recipe = recipe, mats = mats, lines = lines, dur = dur, count = tonumber(rec.outputCountMax) or 1 }
            end
        end
    end
    return { slug = slug, name = pname or slug, level = tonumber(plevel) or 0, icon = picon, picks = picks }
end

local function EnhPartText(on1, on2, on3)
    if on1 and on2 and on3 then return H.T("价格卡 · 材料单价 · 制作耗时 均取自当前配方与行情快照") end
    local off = {}
    if not on1 then off[#off + 1] = H.T("价格卡") end
    if not on2 then off[#off + 1] = H.T("材料单价") end
    if not on3 then off[#off + 1] = H.T("制作耗时") end
    return string.format(H.T("已关闭：%s"), table.concat(off, " / "))
end

function H.enhBookPreview(body, x, y, w)
    local card = H.card(body, x or 0, y or 0, w)
    EnhLoadAddon("Blizzard_PlayerSpells")
    local cw = w - 20
    local hd = H.fs(card, 12, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    hd:SetText(H.T("游戏内界面预览 · 你的角色数据"))
    local lines = EnhSpellLines()
    local sel = lines[1]
    local winW = 577
    local s = cw / winW
    local function dh(h) return math.floor(h * s + 0.5) end

    local y1, h1 = -30, 340
    local win1, base1 = EnhNativeWin(card, 10, y1, winW, h1, "法术书", (lines[1] and lines[1].icon) or 626003, cw)
    EnhMinButton(win1, base1)
    EnhWinBg(win1, "spellbook-Page-Right-C60", 0, 0, -14, 0)
    local ts1 = EnhTabHost(win1, 1, 150)
    ts1:SetFrameLevel(base1 + 25)
    local added1, prev1 = {}, nil
    local icons1 = {}
    for i = 1, #lines do icons1[#icons1 + 1] = { icon = lines[i].icon, added = false } end
    if #icons1 == 0 then icons1[1] = { icon = 626003, added = false } end
    icons1[#icons1 + 1] = { icon = ENH_BRAND_TEX, added = true }
    icons1[#icons1 + 1] = { icon = ENH_WEAPON_TEX, added = true }
    for i = 1, #icons1 do
        local b = EnhIconTab(ts1, icons1[i].icon, i == 1, base1)
        if b then
            if prev1 then b:SetPoint("LEFT", prev1, "RIGHT", 1, 0) else b:SetPoint("TOPLEFT", win1, "TOPLEFT", 70, -40) end
            prev1 = b
            if icons1[i].added then added1[#added1 + 1] = b end
        end
    end
    local okD, dd1 = pcall(CreateFrame, "DropdownButton", nil, win1, "SpellBookSettingsDropdownTemplate")
    if okD and dd1 then
        dd1:SetPoint("TOPRIGHT", win1, "TOPRIGHT", -30, -41)
        pcall(dd1.EnableMouse, dd1, false)
        pcall(dd1.SetFrameLevel, dd1, base1 + 25)
    end
    local okE, eb1 = pcall(CreateFrame, "EditBox", nil, win1, "SpellBookSearchBoxTemplate")
    if okE and eb1 then
        eb1:SetSize(185, 30)
        eb1:SetPoint("TOPRIGHT", win1, "TOPRIGHT", -52, -36)
        pcall(eb1.EnableMouse, eb1, false)
        pcall(eb1.SetAutoFocus, eb1, false)
        pcall(eb1.SetText, eb1, "")
        eb1.instructionText = H.T("输入搜索文本")
        if eb1.Instructions then eb1.Instructions:SetText(H.T("输入搜索文本")) end
        pcall(eb1.SetFrameLevel, eb1, base1 + 25)
    end
    local okH, hdr1 = pcall(CreateFrame, "Frame", nil, win1, "SpellBookHeaderTemplate")
    if okH and hdr1 then
        hdr1:SetPoint("TOPLEFT", win1, "TOPLEFT", 100, -100)
        if type(hdr1.Init) == "function" then pcall(hdr1.Init, hdr1, { text = H.T((sel and sel.name) or "综合") }) end
        pcall(hdr1.SetFrameLevel, hdr1, base1 + 25)
    end
    local items = sel and sel.items or {}
    for i = 1, math.min(#items, 4) do
        local col = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        local okI, itf = pcall(CreateFrame, "Frame", nil, win1, "SpellBookItemTemplate")
        if okI and itf then
            itf:SetPoint("TOPLEFT", win1, "TOPLEFT", 92 + col * 241, -206 - row * 70)
            pcall(itf.Name.SetText, itf.Name, items[i].name or "")
            pcall(itf.SubName.SetText, itf.SubName, items[i].sub or "")
            itf.RequiredLevel:SetText("")
            itf.RequiredLevel:Hide()
            pcall(itf.Button.Icon.SetTexture, itf.Button.Icon, items[i].icon)
            local border = itf.Button.Border
            if items[i].passive then
                border:SetAtlas("talents-node-circle-gray")
                border:ClearAllPoints()
                border:SetPoint("TOPLEFT", itf.Button, "TOPLEFT", 0, 0)
                border:SetPoint("BOTTOMRIGHT", itf.Button, "BOTTOMRIGHT", 0, 0)
                pcall(itf.Button.IconMask.SetAtlas, itf.Button.IconMask, "talents-node-circle-mask", true)
                pcall(itf.Button.IconMask.Show, itf.Button.IconMask)
            else
                border:SetAtlas("spellbook-item-iconframe")
                border:ClearAllPoints()
                border:SetPoint("TOPLEFT", itf.Button, "TOPLEFT", -11, 1)
                border:SetPoint("BOTTOMRIGHT", itf.Button, "BOTTOMRIGHT", 1, -7)
                pcall(itf.Button.IconMask.SetAtlas, itf.Button.IconMask, "spellbook-item-spellicon-mask", true)
                pcall(itf.Button.IconMask.Show, itf.Button.IconMask)
            end
            pcall(itf.SetFrameLevel, itf, base1 + 25)
        end
    end
    if #items == 0 then
        local e = H.fs(win1, 12, C.note)
        e:SetPoint("TOPLEFT", win1, "TOPLEFT", 70, -150)
        e:SetText(H.T("（当前技能书没有可显示的法术）"))
    end
    local hint1 = H.fs(card, 11, C.note)
    hint1:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - dh(h1) - 6)
    hint1:SetText("")

    local y2, h2 = y1 - dh(h1) - 26, 172
    local classFile
    local okc, _, token = pcall(UnitClass, "player")
    if okc and type(token) == "string" then classFile = string.upper(token) end
    local win2, base2 = EnhNativeWin(card, 10, y2, winW, h2, "天赋", nil, cw)
    EnhMinButton(win2, base2)
    if classFile and win2.SetPortraitToClassIcon then pcall(win2.SetPortraitToClassIcon, win2, classFile) end
    EnhWinBg(win2, "Talents-Background-c60", 2, -2, -78, 2)
    local ts2 = EnhTabHost(win2, 150, 200)
    ts2:SetFrameLevel(base2 + 25)
    local added2, prev2 = {}, nil
    local t2a = EnhTextTab(ts2, "主要" .. ENH_CHECK_MARK, true, "ClassTalentsFrameTabTemplate", base2, 150)
    local t2b = EnhTextTab(ts2, "次要", false, "ClassTalentsFrameTabTemplate", base2, 150)
    local t2c = EnhTextTab(ts2, ENH_TAB_LOGO .. H.T("天赋模拟"), false, "ClassTalentsFrameTabTemplate", base2, 150)
    local t2list = { t2a, t2b, t2c }
    for i = 1, #t2list do
        local b = t2list[i]
        if b then
            if prev2 then b:SetPoint("LEFT", prev2, "RIGHT", 1, 0) else b:SetPoint("TOPLEFT", win2, "TOPLEFT", 70, -40) end
            prev2 = b
        end
    end
    if t2c then added2[#added2 + 1] = t2c end
    local specHeads = EnhSpecHeads()
    for si = 1, math.min(#specHeads, 3) do
        local sp = specHeads[si]
        local okS, sh = pcall(CreateFrame, 'Frame', nil, win2, 'ClassTalentTreeHeaderTemplate')
        if okS and sh then
            sh:SetPoint('TOPLEFT', win2, 'TOPLEFT', 40 + (si - 1) * 168, -86)
            local info = { displayName = sp.name or '', icon = sp.icon }
            local ginfo = { currencyInfos = { { spent = sp.spent or 0 } } }
            if type(sh.Setup) == 'function' then
                pcall(sh.Setup, sh, info, ginfo)
            else
                pcall(sh.Name.SetText, sh.Name, info.displayName)
                pcall(sh.Icon.SetTexture, sh.Icon, info.icon)
                pcall(sh.Text.SetText, sh.Text, tostring(info.spent or 0))
            end
            pcall(sh.SetFrameLevel, sh, base2 + 25)
            specHeads[si].frame = sh
        end
    end
    if #specHeads == 0 then
        local e2 = H.fs(win2, 12, C.note)
        e2:SetPoint('TOPLEFT', win2, 'TOPLEFT', 70, -100)
        e2:SetText(H.T('（当前角色没有天赋专精）'))
    end
    local hint2 = H.fs(card, 11, C.note)
    hint2:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y2 - dh(h2) - 6)
    hint2:SetText("")

    local foot = H.fs(card, 11, C.note)
    foot:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y2 - dh(h2) - 26)
    foot:SetWidth(cw)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetText(H.T("数据取自你当前角色；切换开关即时更新。"))
    local function paint()
        local sOn = (ns.SpellEnhOn and ns.SpellEnhOn()) and true or false
        for i = 1, #added1 do added1[i]:SetShown(sOn) end
        if eb1 then pcall(eb1.SetWidth, eb1, sOn and 185 or 268) end
        hint1:SetText(H.T(sOn and "「职业技能」「训练师」两个页签为本插件新增，其余为原生分类" or "已关闭：技能书页签条恢复原生"))
        local tOn = (ns.TalentEnhOn and ns.TalentEnhOn()) and true or false
        for i = 1, #added2 do added2[i]:SetShown(tOn) end
        hint2:SetText(H.T(tOn and "「天赋模拟」页签为本插件新增；下方为你的三个专精树" or "已关闭：天赋界面不显示「天赋模拟」页"))
    end
    paint()
    local cardH = -(y2 - dh(h2) - 26) + 22
    card:SetHeight(cardH)
    return (y or 0) - cardH, paint
end

function H.enhLegacyPreview(body, x, y, w)
    local card = H.card(body, x or 0, y or 0, w)
    EnhLoadAddon("Blizzard_PlayerSpells", "Blizzard_LegacySystem")
    local cw = w - 20
    local hd = H.fs(card, 12, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    hd:SetText(H.T("游戏内界面预览 · 你的角色数据"))
    local y1, h1 = -30, 500
    local winL, baseL, dispL = EnhNativeWin(card, 10, y1, 577, h1, "传承树", 7960142, cw)
    EnhWinBg(winL, "Legacy-Tree-Frame-background", 1, -2, -10, 4)
    local cardF = CreateFrame("Frame", nil, winL)
    cardF:SetSize(67, 66)
    cardF:SetPoint("TOPLEFT", winL, "TOPLEFT", 35, -120)
    cardF:SetFrameLevel(baseL + 25)
    local cardBg = cardF:CreateTexture(nil, "BACKGROUND")
    cardBg:SetAtlas("Legacy-Tree-Frame-Card")
    cardBg:SetSize(142, 93)
    cardBg:SetPoint("CENTER")
    local cardIcon = cardF:CreateTexture(nil, "ARTWORK")
    cardIcon:SetSize(54, 53)
    cardIcon:SetPoint("CENTER")
    cardIcon:SetTexture(ENH_BRAND_TEX)
    local cardRing = cardF:CreateTexture(nil, "OVERLAY")
    cardRing:SetAtlas("Legacy-Tree-Frame-Card-Ring")
    cardRing:SetSize(70, 70)
    cardRing:SetPoint("CENTER")
    local okP, panel = pcall(CreateFrame, "Frame", nil, winL, "LegacyTreeSelectionPanelTemplate")
    if okP and panel then
        panel:SetPoint("TOPLEFT", winL, "TOPLEFT", -2, -205)
        pcall(panel.SetFrameLevel, panel, baseL + 25)
        local btns = panel.treeButtons or {}
        for i = 1, #btns do pcall(btns[i].EnableMouse, btns[i], false) end
        local curIdx = 1
        local live = _G.LegacySystemFrame and _G.LegacySystemFrame.TreePage and _G.LegacySystemFrame.TreePage.LegacyTreeSelectionPanel
        if live and live.treeButtons then
            for i = 1, #live.treeButtons do
                local okc2, ck = pcall(live.treeButtons[i].GetChecked, live.treeButtons[i])
                if okc2 and ck then curIdx = i; break end
            end
        end
        if panel.UpdateSelection then pcall(panel.UpdateSelection, panel, curIdx) end
    end
    local okT, legTrees = pcall(function() return select(1, EnhLegacyInfo()) end)
    if not okT or type(legTrees) ~= "table" then legTrees = {} end
    local pageF = CreateFrame("Frame", nil, winL)
    pageF:SetPoint("TOPLEFT", winL, "TOPLEFT", 139, -72)
    pageF:SetSize(438, 428)
    pageF:SetFrameLevel(baseL + 25)
    local LINKS = {
        { { 3300, 1750, 4200, 1750 }, { 2400, 2650, 3300, 2650 }, { 4200, 2650, 5100, 2650 } },
        { { 2400, 1750, 3150, 1800 }, { 3300, 2650, 4200, 2650 }, { 4200, 1750, 5100, 1750 } },
        { { 2400, 2650, 4200, 2650 }, { 2400, 1750, 3300, 1750 }, { 4200, 1750, 5100, 1750 } },
    }
    local LCOLW, LCELL, LCELLY, LNODE, LGRIDTOP, LGRIDX, LLEFT0, LCGAP = 240, 60, 70, 44, 176, 15, 15, 12
    local function SnapV(v) if v >= 0 then return math.floor(v + 0.5) end return -math.floor(-v + 0.5) end
    local function ndCx(nd) return SnapV(((tonumber(nd.posX) or 2400) - 2400) / 900) end
    local function ndCy(nd) return SnapV(((tonumber(nd.posY) or 850) - 850) / 900) end
    local function legBuild()
        local pgUnder = pageF:CreateTexture(nil, "BACKGROUND", nil, -8)
        pgUnder:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.115, 0.092, 0.075, 1))
        pgUnder:SetAllPoints()
        local pgBase = pageF:CreateTexture(nil, "BACKGROUND")
        pgBase:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock")
        pgBase:SetTexCoord(0.05, 0.95, 0.05, 0.95)
        pgBase:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.50, 0.43, 0.35, 0.50))
        pgBase:SetAllPoints()
        local function drawCol(t)
            local tree = legTrees[t]
            if not (tree and type(tree.nodes) == "table") then return end
            local rx = LLEFT0 + (t - 1) * (LCOLW + LCGAP)
            local cx = rx + LCOLW / 2
            local nm = H.fs(pageF, 16, { 0.91, 0.79, 0.54 })
            nm:SetPoint("TOP", pageF, "TOPLEFT", cx, 8)
            nm:SetJustifyH("CENTER")
            nm:SetText(H.T(tree.name or ""))
            local art = pageF:CreateTexture(nil, "ARTWORK")
            art:SetAtlas(t == 1 and "UI-Legacy-Tree-Professions" or (t == 2 and "UI-Legacy-Tree-Adventure" or "UI-Legacy-Tree-Progression"))
            art:SetSize(78, 78)
            art:SetPoint("TOP", pageF, "TOPLEFT", cx, -34)
            local ring = pageF:CreateTexture(nil, "OVERLAY")
            ring:SetAtlas("Legacy-Tree-Frame-Card-Ring")
            ring:SetSize(84, 84)
            ring:SetPoint("TOP", pageF, "TOPLEFT", cx, -30)
            local disc = pageF:CreateTexture(nil, "OVERLAY")
            disc:SetTexture(130924)
            disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.05, 0.04, 0.03, 0.96))
            disc:SetSize(36, 36)
            disc:SetPoint("TOP", pageF, "TOPLEFT", cx, -94)
            local bring = pageF:CreateTexture(nil, "OVERLAY")
            bring:SetAtlas("Legacy-Tree-Frame-Card-Ring")
            bring:SetSize(42, 42)
            bring:SetPoint("CENTER", disc, "CENTER", 0, 0)
            local tot = H.fs(pageF, 14, { 1, 1, 1 })
            tot:SetPoint("CENTER", disc, "CENTER", 0, 0)
            tot:SetJustifyH("CENTER")
            tot:SetShadowColor(0, 0, 0, 1)
            tot:SetShadowOffset(1, -1)
            tot:SetText(tostring(tree.spent or 0))
            local ln = pageF:CreateTexture(nil, "ARTWORK", nil, 1)
            ln:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.79, 0.64, 0.29, 0.32))
            ln:SetSize(math.min(LCOLW - 20, 438 - rx - 10), 1)
            ln:SetPoint("TOPLEFT", pageF, "TOPLEFT", rx + 10, -134)
            if t < 3 and rx + LCOLW + LCGAP / 2 < 438 then
                local dg = pageF:CreateTexture(nil, "ARTWORK", nil, 1)
                dg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.79, 0.64, 0.29, 0.09))
                dg:SetSize(7, 284)
                dg:SetPoint("TOPLEFT", pageF, "TOPLEFT", rx + LCOLW + LCGAP / 2 - 3.5, -134)
                local dv = pageF:CreateTexture(nil, "ARTWORK", nil, 2)
                dv:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.86, 0.70, 0.36, 0.55))
                dv:SetSize(1, 284)
                dv:SetPoint("TOPLEFT", pageF, "TOPLEFT", rx + LCOLW + LCGAP / 2 - 0.5, -134)
            end
            for k = 1, #tree.nodes do
                local nd = tree.nodes[k]
                local nx = rx + LGRIDX + ndCx(nd) * LCELL
                local ny = -(LGRIDTOP + ndCy(nd) * LCELLY)
                if nx + LNODE <= 438 then
                    local cur, mx = nd.cur or 0, nd.max or 0
                    local full = cur > 0 and cur >= mx
                    local bg = pageF:CreateTexture(nil, "BACKGROUND")
                    pcall(bg.SetAtlas, bg, full and "talents-node-square-yellow" or "talents-node-square-gray")
                    bg:SetSize(LNODE, LNODE)
                    bg:SetPoint("TOPLEFT", pageF, "TOPLEFT", nx, ny)
                    local ic = EnhIcon(pageF, nx + (LNODE - 34) / 2, ny - (LNODE - 34) / 2, 34, nd.icon)
                    ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                    if cur <= 0 then
                        pcall(ic.SetDesaturated, ic, true)
                        ic:SetAlpha(0.38)
                    end
                    local rng = pageF:CreateTexture(nil, "OVERLAY")
                    pcall(rng.SetAtlas, rng, full and "talents-node-square-yellow" or "talents-node-square-locked")
                    rng:SetSize(LNODE, LNODE)
                    rng:SetPoint("TOPLEFT", pageF, "TOPLEFT", nx, ny)
                    local plate = pageF:CreateTexture(nil, "OVERLAY", nil, 1)
                    plate:SetTexture(130871)
                    plate:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.34, 0.20, 0.85))
                    plate:SetSize(LNODE * 0.86 + 2, LNODE * 0.40 + 2)
                    plate:SetPoint("BOTTOMRIGHT", pageF, "TOPLEFT", nx + LNODE + LNODE * 0.10, ny - LNODE - LNODE * 0.10)
                    local plateIn = pageF:CreateTexture(nil, "OVERLAY", nil, 2)
                    plateIn:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.05, 0.04, 0.04, 0.97))
                    plateIn:SetSize(LNODE * 0.86, LNODE * 0.40)
                    plateIn:SetPoint("CENTER", plate, "CENTER", 0, 0)
                    local rk = H.fs(pageF, 13, cur > 0 and { 1, 1, 1 } or { 0.72, 0.72, 0.72 })
                    rk:SetPoint("RIGHT", plateIn, "RIGHT", -2, 0)
                    rk:SetJustifyH("RIGHT")
                    rk:SetShadowColor(0, 0, 0, 1)
                    rk:SetShadowOffset(1, -1)
                    rk:SetText(tostring(cur) .. "/" .. tostring(mx))
                end
            end
        end
        local function drawLinks(t)
            local tree = legTrees[t]
            local set = LINKS[t]
            if not (tree and set and type(tree.nodes) == "table") then return end
            local rx = LLEFT0 + (t - 1) * (LCOLW + LCGAP)
            local byPos = {}
            for k = 1, #tree.nodes do
                local nd = tree.nodes[k]
                byPos[tostring(nd.posX) .. ":" .. tostring(nd.posY)] = nd
            end
            local function center(nd)
                local nx = rx + LGRIDX + ndCx(nd) * LCELL
                local ny = -(LGRIDTOP + ndCy(nd) * LCELLY)
                return nx + LNODE / 2, ny - LNODE / 2, nx
            end
            for i = 1, #set do
                local it = set[i]
                local a = byPos[tostring(it[1]) .. ":" .. tostring(it[2])]
                local b = byPos[tostring(it[3]) .. ":" .. tostring(it[4])]
                if a and b then
                    local x1, y1, n1 = center(a)
                    local x2, y2, n2 = center(b)
                    if n1 + LNODE <= 438 and n2 + LNODE <= 438 then
                        local dx, dy = x2 - x1, y2 - y1
                        local len = math.sqrt(dx * dx + dy * dy)
                        if len > 1 then
                            local ux, uy = dx / len, dy / len
                            local r = LNODE / 2 + 1
                            local sx, sy = x1 + ux * r, y1 + uy * r
                            local ex, ey = x2 - ux * 24, y2 - uy * 24
                            local mx, my = (sx + ex) / 2, (sy + ey) / 2
                            local slen = math.sqrt((ex - sx) * (ex - sx) + (ey - sy) * (ey - sy))
                            local ang = math.atan2(dy, dx)
                            local on = (a.cur or 0) > 0
                            local line = pageF:CreateTexture(nil, "ARTWORK")
                            line:SetSize(slen, 7)
                            line:SetPoint("CENTER", pageF, "TOPLEFT", mx, my)
                            line:SetRotation(ang)
                            pcall(line.SetAtlas, line, on and "talents-arrow-line-yellow" or "talents-arrow-line-gray")
                            local head = pageF:CreateTexture(nil, "OVERLAY")
                            head:SetSize(17, 15)
                            head:SetPoint("CENTER", pageF, "TOPLEFT", ex, ey)
                            head:SetRotation(ang + math.pi / 2)
                            pcall(head.SetAtlas, head, on and "talents-arrow-head-yellow" or "talents-arrow-head-gray")
                        end
                    end
                end
            end
        end
        pcall(drawCol, 1)
        pcall(drawCol, 2)
        pcall(drawLinks, 1)
        pcall(drawLinks, 2)
    end
    pcall(legBuild)
    local legOff = H.fs(winL, 12, C.note)
    legOff:SetPoint("CENTER", winL, "CENTER", 60, 0)
    legOff:SetText(H.T("原生传承树"))
    legOff:Hide()
    local hint3 = H.fs(card, 11, C.note)
    hint3:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - dispL - 6)
    hint3:SetText("")
    local foot = H.fs(card, 11, C.note)
    foot:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - dispL - 26)
    foot:SetWidth(cw)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetText(H.T("数据取自你当前角色；切换开关即时更新。"))
    local function paint()
        local lOn = (ns.LegacyEnhOn and ns.LegacyEnhOn()) and true or false
        cardF:SetShown(lOn)
        pageF:SetShown(lOn)
        legOff:SetShown(not lOn)
        hint3:SetText(H.T(lOn and "推荐卡、推荐节点与推荐方案条为本插件新增" or "已关闭：传承界面恢复原生（不显示推荐卡与推荐方案）"))
    end
    paint()
    local cardH = -(y1 - dispL - 26) + 22
    card:SetHeight(cardH)
    return (y or 0) - cardH, paint
end

function H.enhMapPreview(body, x, y, w)
    local card = H.card(body, x or 0, y or 0, w)
    local cw = w - 20
    local hd = H.fs(card, 12, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    hd:SetText(H.T("游戏内界面预览 · 你当前所在地图"))
    local mapName, rows, mapID, bestMap = EnhMapInfo()
    local y1, h1 = -30, 360
    local mapW = 577
    local win1, mbase1, mh1, winS = EnhNativeWin(card, 10, y1, mapW, h1, "地图和任务日志", 136797, cw)
    if not (type(winS) == "number" and winS > 0) then winS = cw / mapW end
    local pinScale = 1 / winS
    local canvas = CreateFrame("Frame", nil, win1)
    local cwid = mapW - 24
    local mh = h1 - 54
    canvas:SetSize(cwid, mh)
    canvas:SetPoint("TOPLEFT", win1, "TOPLEFT", 12, -42)
    canvas:SetFrameLevel(mbase1 + 25)
    local mapBg = canvas:CreateTexture(nil, "BACKGROUND")
    mapBg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.035, 0.05, 0.075, 1))
    mapBg:SetAllPoints()
    local tiles
    local artMap = mapID or bestMap
    if artMap and _G.C_Map and type(_G.C_Map.GetMapArtLayerTextures) == "function" then
        local okt, tl = pcall(_G.C_Map.GetMapArtLayerTextures, artMap, 1)
        if okt and type(tl) == "table" and #tl == 12 then tiles = tl end
    end
    local mapRectX, mapRectW, mapRectH, mapRectY = 0, cwid, mh, 0
    if tiles then
        mapRectH = mh
        mapRectW = math.floor(mh * 4 / 3 + 0.5)
        if mapRectW > cwid then
            mapRectW = cwid
            mapRectH = math.floor(cwid * 3 / 4 + 0.5)
        end
        mapRectW = mapRectW * 2
        mapRectH = mapRectH * 2
        mapRectX = math.floor((cwid - mapRectW) / 2)
        mapRectY = math.floor((mh - mapRectH) / 2)
        local halfW, halfH = mapRectW / 4, mapRectH / 3
        for i = 1, #tiles do
            local c = (i - 1) % 4
            local r = math.floor((i - 1) / 4)
            local x0 = mapRectX + c * halfW
            local y0 = mapRectY + r * halfH
            local vx0 = math.max(0, x0)
            local vx1 = math.min(cwid, x0 + halfW)
            local vy0 = math.max(0, y0)
            local vy1 = math.min(mh, y0 + halfH)
            if vx1 > vx0 and vy1 > vy0 then
                local tex = canvas:CreateTexture(nil, "ARTWORK")
                tex:SetSize(vx1 - vx0, vy1 - vy0)
                tex:SetPoint("TOPLEFT", canvas, "TOPLEFT", vx0, -vy0)
                tex:SetTexCoord((vx0 - x0) / halfW, (vx1 - x0) / halfW, (vy0 - y0) / halfH, (vy1 - y0) / halfH)
                pcall(tex.SetTexture, tex, tiles[i])
            end
        end
    else
        for i = 1, 7 do
            local g = canvas:CreateTexture(nil, "ARTWORK")
            g:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.35, 0.48, 0.66, 0.07))
            g:SetPoint("TOPLEFT", canvas, "TOPLEFT", i * 62, 0)
            g:SetSize(1, mh)
        end
        for i = 1, 3 do
            local g = canvas:CreateTexture(nil, "ARTWORK")
            g:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.35, 0.48, 0.66, 0.07))
            g:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, -60 * i)
            g:SetSize(cwid, 1)
        end
        local land1 = canvas:CreateTexture(nil, "ARTWORK")
        land1:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.13, 0.19, 0.14, 0.75))
        land1:SetSize(160, 80)
        land1:SetPoint("TOPLEFT", canvas, "TOPLEFT", 40, -20)
        local land2 = canvas:CreateTexture(nil, "ARTWORK")
        land2:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.13, 0.19, 0.14, 0.75))
        land2:SetSize(140, 62)
        land2:SetPoint("TOPLEFT", canvas, "TOPLEFT", 270, -60)
    end
    local pinFrames = {}
    local maxPins = math.min(#rows, 6)
    local shownPins = 0
    local pinSz = math.floor(((ns.MapEntrySize and ns.MapEntrySize()) or 22) * pinScale + 0.5)
    if pinSz < 6 then pinSz = 6 end
    local pinPad = math.floor(pinSz / 2) + 1
    for i = 1, maxPins do
        local r = rows[i]
        local px = math.max(0, math.min(100, tonumber(r.x) or 50))
        local py = math.max(0, math.min(100, tonumber(r.y) or 50))
        local cx = mapRectX + mapRectW * px / 100
        local cy = mapRectY + mapRectH * py / 100
        local pin = canvas:CreateTexture(nil, "OVERLAY")
        pin:SetSize(pinSz, pinSz)
        pin:SetPoint("CENTER", canvas, "TOPLEFT", cx, -cy)
        pin:SetAtlas(r.raid and "raid" or "dungeon")
        pin.__pin = true
        pin.__cx = cx
        pin.__cy = cy
        pinFrames[#pinFrames + 1] = pin
        if cx >= pinPad and cx <= cwid - pinPad and cy >= pinPad and cy <= mh - pinPad then shownPins = shownPins + 1 end
    end
    if maxPins == 0 then
        local e = H.fs(canvas, 12, C.note)
        e:SetPoint("CENTER", canvas, "CENTER", 0, 0)
        e:SetText(H.T("当前地图没有副本入口"))
        pinFrames[#pinFrames + 1] = e
    elseif shownPins == 0 then
        local e = H.fs(canvas, 12, C.note)
        e:SetPoint("CENTER", canvas, "CENTER", 0, 0)
        e:SetText(H.T("当前地图的副本入口不在此视野内"))
        pinFrames[#pinFrames + 1] = e
    end
    local QPIN = {
        { key = "avail", label = "可接取" },
        { key = "pre", label = "前置" },
        { key = "locked", label = "未解锁" },
        { key = "active", label = "已接取" },
        { key = "ready", label = "可交付" },
        { key = "done", label = "已完成" },
    }
    local function qpinFrame(parent, key, sz)
        local f = CreateFrame("Frame", nil, parent)
        f:SetSize(sz, sz)
        f.dot = f:CreateTexture(nil, "OVERLAY")
        f.dot:SetAllPoints()
        f.rim = f:CreateTexture(nil, "OVERLAY", nil, 1)
        f.rim:SetAllPoints()
        f.sym = f:CreateTexture(nil, "OVERLAY", nil, 2)
        f.sym:SetAllPoints()
        local MQ = ns.MapModule
        if MQ and MQ.PaintQuestPin then pcall(MQ.PaintQuestPin, f, key, 1, "world") end
        if key == "pre" and f.sym then f.sym:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Pins\\QuestSymPre") end
        return f
    end
    local qpSpots = {
        { 0.24, 0.30 }, { 0.40, 0.46 }, { 0.60, 0.32 },
        { 0.71, 0.57 }, { 0.52, 0.64 }, { 0.32, 0.67 },
        { 0.18, 0.58 }, { 0.78, 0.36 }, { 0.46, 0.28 },
        { 0.84, 0.62 }, { 0.66, 0.72 }, { 0.28, 0.44 },
    }
    local qpFrames = {}
    local bpFrames = {}
    local BOOK_PIN_ICON = "Interface\\Icons\\INV_Misc_Book_09"
    local function bpinFrame(parent, idx, sz)
        local f = CreateFrame("Frame", nil, parent)
        f:SetSize(sz, sz)
        f.icon = f:CreateTexture(nil, "OVERLAY")
        f.icon:SetAllPoints()
        f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local ic
        local rec = ns.ExploreBooks and ns.ExploreBooks[idx]
        local DGm = ns.DungeonModule
        if rec and DGm and DGm.ItemIcon then ic = DGm.ItemIcon(rec[1]) end
        if type(ic) == "string" and ic:find("QuestionMark", 1, true) then ic = nil end
        if type(ic) ~= "string" and type(ic) ~= "number" then ic = nil end
        f.icon:SetTexture(ic or BOOK_PIN_ICON)
        return f
    end
    do
        local used = {}
        local qpGap = 44
        local function spotFree(cx, cy)
            for i = 1, #pinFrames do
                local pf = pinFrames[i]
                if pf.__pin then
                    local dx, dy = pf.__cx - cx, pf.__cy - cy
                    if dx * dx + dy * dy < qpGap * qpGap then return false end
                end
            end
            for i = 1, #used do
                local dx, dy = used[i][1] - cx, used[i][2] - cy
                if dx * dx + dy * dy < qpGap * qpGap then return false end
            end
            return true
        end
        for i = 1, #QPIN do
            local cx, cy
            for k = 1, #qpSpots do
                local tx, ty = qpSpots[k][1] * cwid, qpSpots[k][2] * mh
                if spotFree(tx, ty) then cx, cy = tx, ty break end
            end
            if not cx then
                cx, cy = qpSpots[i][1] * cwid, qpSpots[i][2] * mh
            end
            used[#used + 1] = { cx, cy }
            local f = qpinFrame(canvas, QPIN[i].key, 18)
            if f.SetFrameLevel then f:SetFrameLevel(((canvas.GetFrameLevel and canvas:GetFrameLevel()) or 0) + 2) end
            f:SetPoint("CENTER", canvas, "TOPLEFT", cx, -cy)
            qpFrames[#qpFrames + 1] = f
        end
        local bpSpots = {
            { 0.12, 0.22 }, { 0.86, 0.26 }, { 0.50, 0.82 },
            { 0.16, 0.78 }, { 0.90, 0.70 }, { 0.38, 0.18 },
        }
        for i = 1, 3 do
            local cx, cy
            for k = 1, #bpSpots do
                local tx, ty = bpSpots[k][1] * cwid, bpSpots[k][2] * mh
                if spotFree(tx, ty) then cx, cy = tx, ty break end
            end
            if not cx then
                cx, cy = bpSpots[i][1] * cwid, bpSpots[i][2] * mh
            end
            used[#used + 1] = { cx, cy }
            local f = bpinFrame(canvas, i, 14)
            if f.SetFrameLevel then f:SetFrameLevel(((canvas.GetFrameLevel and canvas:GetFrameLevel()) or 0) + 2) end
            f:SetPoint("CENTER", canvas, "TOPLEFT", cx, -cy)
            bpFrames[#bpFrames + 1] = f
        end
    end
    local hint1 = H.fs(card, 11, C.note)
    hint1:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - mh1 - 6)
    hint1:SetText("")
    local hintQ = H.fs(card, 11, C.note)
    hintQ:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - mh1 - 23)
    hintQ:SetText("")
    local hintB = H.fs(card, 11, C.note)
    hintB:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - mh1 - 40)
    hintB:SetText("")
    local qLegend = CreateFrame("Frame", nil, card)
    qLegend:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - mh1 - 58)
    qLegend:SetSize(cw, 18)
    do
        local slot = math.floor(cw / #QPIN)
        for i = 1, #QPIN do
            local ic = qpinFrame(qLegend, QPIN[i].key, 18)
            ic:SetPoint("LEFT", qLegend, "LEFT", (i - 1) * slot, 0)
            local lb = H.fs(qLegend, 10, C.dim)
            lb:SetPoint("LEFT", ic, "RIGHT", 2, 0)
            lb:SetText(H.T(QPIN[i].label))
        end
    end
    local function paint()
        local M2 = ns.MapModule
        local allOn = not (M2 and M2.PinsHidden and M2.PinsHidden())
        local mOn = allOn and (ns.MapEntryOn and ns.MapEntryOn()) and true or false
        local psz = math.floor(((ns.MapEntrySize and ns.MapEntrySize()) or 22) * pinScale + 0.5)
        if psz < 6 then psz = 6 end
        local pad = math.floor(psz / 2) + 1
        for i = 1, #pinFrames do
            local pf = pinFrames[i]
            if pf.__pin then
                pf:SetSize(psz, psz)
                pf:SetShown(mOn and pf.__cx >= pad and pf.__cx <= cwid - pad and pf.__cy >= pad and pf.__cy <= mh - pad)
            else
                pf:SetShown(mOn)
            end
        end
        hint1:SetText(H.T((not allOn) and "已关闭：世界地图不显示任何图钉" or (mOn and "图钉 = 副本入口（悬停看名字）" or "已关闭：世界地图不标出副本入口")))
        local qOn = allOn and H.dg().mapQuestPins ~= false
        local qc = H.dg().mapQuestPinsCfg
        local qSize = (type(qc) == "table" and tonumber(qc.size)) or 18
        local qsz = math.floor(qSize * pinScale + 0.5)
        if qsz < 6 then qsz = 6 end
        for i = 1, #qpFrames do
            local qf = qpFrames[i]
            qf:SetSize(qsz, qsz)
            qf:SetShown(qOn)
        end
        qLegend:SetShown(qOn)
        hintQ:SetText(H.T((not allOn) and "" or (qOn and "模拟任务图钉（仅预览）" or "已关闭：不显示任务图钉")))
        local bookOn = allOn and (ns.ExplorePinsOn and ns.ExplorePinsOn()) and true or false
        local bSize = (ns.ExplorePinSize and ns.ExplorePinSize()) or 14
        local bsz = math.floor(bSize * pinScale + 0.5)
        if bsz < 6 then bsz = 6 end
        for i = 1, #bpFrames do
            local bf = bpFrames[i]
            bf:SetSize(bsz, bsz)
            bf:SetShown(bookOn)
        end
        hintB:SetText((not allOn) and "" or (bookOn and ("|T" .. BOOK_PIN_ICON .. ":16:16|t " .. H.T("模拟40本书图钉（仅预览）")) or H.T("已关闭：不显示40本书图钉")))
    end
    paint()
    local foot = H.fs(card, 11, C.note)
    local yFoot = y1 - mh1 - 84
    foot:SetPoint("TOPLEFT", card, "TOPLEFT", 12, yFoot)
    foot:SetWidth(cw)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetText(H.T("数据取自你当前角色；切换开关即时更新。"))
    local mapCardH = -yFoot + 22
    card:SetHeight(mapCardH)
    return (y or 0) - mapCardH, paint
end

local function EnhProfGroups(prof)
    local groups = {}
    if not prof then return groups end
    local picks = prof.picks or {}
    local fav = { name = "偏好", rows = {} }
    for i = 1, #picks do fav.rows[#fav.rows + 1] = { name = picks[i].name, sel = i == 1 } end
    if #fav.rows > 0 then groups[#groups + 1] = fav end
    local DS = ns.ProfDataStore
    if type(DS) ~= "table" then return groups end
    local meta = (type(DS.Profession) == "function") and DS.Profession(prof.slug) or nil
    local bucket = (type(DS.EnsureRecipes) == "function") and DS.EnsureRecipes(prof.slug) or nil
    local recipes = type(bucket) == "table" and bucket.recipes or nil
    if type(recipes) ~= "table" or type(meta) ~= "table" or type(meta.categories) ~= "table" then return groups end
    for ci = 1, #meta.categories do
        if #groups >= 5 then break end
        local cat = meta.categories[ci]
        local key = type(cat) == "table" and cat.key or nil
        if type(key) == "string" and key ~= "camping" then
            local sids = {}
            for sid, rec in pairs(recipes) do
                if type(rec) == "table" and rec.availability == "live" and rec.categoryKey == key then
                    sids[#sids + 1] = { sid = tonumber(sid) or 0, learn = tonumber(rec.learnedAt) or 0 }
                end
            end
            if #sids > 0 then
                table.sort(sids, function(a, b) if a.learn ~= b.learn then return a.learn < b.learn end return a.sid < b.sid end)
                local label = (type(DS.CategoryName) == "function" and DS.CategoryName(key)) or key
                local rows = {}
                for i = 1, math.min(#sids, 4) do
                    local sp = _G.C_Spell and type(_G.C_Spell.GetSpellInfo) == "function" and _G.C_Spell.GetSpellInfo(sids[i].sid) or nil
                    local nm = type(sp) == "table" and sp.name or nil
                    if type(nm) == "string" and nm ~= "" then rows[#rows + 1] = { name = nm } end
                end
                if #rows > 0 then groups[#groups + 1] = { name = label, rows = rows } end
            end
        end
    end
    return groups
end

function H.enhAHPreview(body, x, y, w)
    local card = H.card(body, x or 0, y or 0, w)
    local cw = w - 20
    local hd = H.fs(card, 12, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    hd:SetText(H.T("游戏内界面预览 · 你的角色数据"))
    EnhLoadAddon("Blizzard_AuctionHouseUI", "Blizzard_Professions")
    local prof = EnhProfInfo()
    local pick = prof and prof.picks and prof.picks[1] or nil
    local API = ns.ProfAPI
    local ahPortrait = 136797
    local ahLive = _G.AuctionHouseFrame
    if type(ahLive) == "table" and ahLive.PortraitContainer and ahLive.PortraitContainer.portrait then
        local okp, v = pcall(ahLive.PortraitContainer.portrait.GetTexture, ahLive.PortraitContainer.portrait)
        if okp and type(v) == "string" and v ~= "" then
            ahPortrait = v
            ns.__enhAHPortrait = v
        elseif type(ns.__enhAHPortrait) == "string" and ns.__enhAHPortrait ~= "" then
            ahPortrait = ns.__enhAHPortrait
        end
    end
    local ahS = cw / 800
    local y1, h1 = -30 - math.ceil(68 * ahS) - 6, 130
    local win1, aBase1, aDisp1 = EnhNativeWin(card, 10, y1, 800, h1, "浏览拍卖", ahPortrait, cw)
    local ahAccent = { 0.46, 0.94, 0.65 }
    do
        local PM = ns.ProfModule
        if type(PM) == "table" and type(PM.NavAccent) == "function" then
            local okA, ar, ag, ab = pcall(PM.NavAccent)
            if okA and type(ar) == "number" and type(ag) == "number" and type(ab) == "number" then
                ahAccent = { ar, ag, ab }
            end
        end
    end
    local scanBtn, scanBan
    do
        local ban = CreateFrame("Frame", nil, win1, "BackdropTemplate")
        ban:SetSize(456, 60)
        ban:SetPoint("BOTTOM", win1, "TOP", 0, 8)
        ban:SetFrameLevel(aBase1 + 36)
        if type(ban.SetBackdrop) == "function" then
            ban:SetBackdrop({
                bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
                tile = true, tileSize = 16,
                insets = { left = 5, right = 5, top = 5, bottom = 5 },
            })
            pcall(ban.SetBackdropColor, ban, 0, 0, 0, 0.9)
        end
        EnhBronzeFrame(ban)
        local logo = ban:CreateTexture(nil, "OVERLAY")
        logo:SetTexture(ENH_BRAND_TEX)
        logo:SetSize(22, 22)
        logo:SetPoint("TOPLEFT", ban, "TOPLEFT", 12, -8)
        local bt = H.fs(ban, 13, { 0.95, 0.96, 0.98 })
        bt:SetPoint("LEFT", logo, "RIGHT", 6, 0)
        bt:SetShadowColor(0, 0, 0, 1)
        bt:SetShadowOffset(1, -1)
        bt:SetText(H.T("正在向服务器请求拍卖行数据…"))
        local br = H.fs(ban, 12, ahAccent)
        br:SetPoint("TOPRIGHT", ban, "TOPRIGHT", -14, -12)
        br:SetJustifyH("RIGHT")
        br:SetShadowColor(0, 0, 0, 1)
        br:SetShadowOffset(1, -1)
        br:SetText(H.T("已等待 00:00"))
        local bs = H.fs(ban, 11, { 0.92, 0.84, 0.58 })
        bs:SetPoint("TOPLEFT", ban, "TOPLEFT", 14, -33)
        bs:SetPoint("TOPRIGHT", ban, "TOPRIGHT", -14, -33)
        bs:SetJustifyH("LEFT")
        bs:SetShadowColor(0, 0, 0, 1)
        bs:SetShadowOffset(1, -1)
        bs:SetWordWrap(false)
        bs:SetText(H.T("服务器正在打包全量数据（大服高峰期约 30–120 秒），请勿关闭拍卖行。"))
        local track = ban:CreateTexture(nil, "ARTWORK")
        track:SetColorTexture(0, 0, 0, 0.45)
        track:SetPoint("BOTTOMLEFT", ban, "BOTTOMLEFT", 6, 4)
        track:SetPoint("BOTTOMRIGHT", ban, "BOTTOMRIGHT", -6, 4)
        track:SetHeight(4)
        local fill = ban:CreateTexture(nil, "OVERLAY")
        fill:SetColorTexture(_G.DF_NS.VisualComp.RGB(ahAccent[1], ahAccent[2], ahAccent[3], 0.95))
        fill:SetPoint("LEFT", track, "LEFT", 200, 0)
        fill:SetSize(124, 4)
        scanBan = ban
    end
    do
        local okb, b = pcall(CreateFrame, "Button", nil, win1, "UIPanelButtonTemplate")
        if okb and b then
            scanBtn = b
            b:SetSize(122, 24)
            b:SetPoint("RIGHT", win1.CloseButton, "LEFT", -8, 0)
            b:SetFrameLevel(aBase1 + 35)
            b:SetText(H.T("等待 0s"))
            b:EnableMouse(false)
            pcall(b.SetEnabled, b, false)
            local logo = b:CreateTexture(nil, "OVERLAY")
            logo:SetTexture(ENH_BRAND_TEX)
            logo:SetSize(20, 20)
            logo:SetPoint("LEFT", b, "LEFT", 6, 0)
            local fs = b.GetFontString and b:GetFontString()
            if fs then
                fs:ClearAllPoints()
                fs:SetPoint("CENTER", b, "CENTER", 12, 0)
                fs:SetJustifyH("CENTER")
                if type(fs.SetWordWrap) == "function" then fs:SetWordWrap(false) end
                logo:ClearAllPoints()
                logo:SetPoint("RIGHT", fs, "LEFT", -4, 0)
            end
        end
    end
    do
        local bar = CreateFrame("Frame", nil, win1)
        bar:SetPoint("TOPRIGHT", win1, "TOPRIGHT", -12, -29)
        bar:SetSize(618, 40)
        bar:SetFrameLevel(aBase1 + 25)
        local star = bar:CreateTexture(nil, "ARTWORK")
        star:SetTexture("Interface\\Buttons\\UI-SquareButton-Up")
        star:SetSize(32, 32)
        star:SetPoint("LEFT", bar, "LEFT", 0, 0)
        local starIc = bar:CreateTexture(nil, "OVERLAY")
        pcall(starIc.SetAtlas, starIc, "auctionhouse-icon-favorite")
        starIc:SetSize(16, 16)
        starIc:SetPoint("CENTER", star, "CENTER", 0, 0)
        local okE, eb = pcall(CreateFrame, "EditBox", nil, bar, "SearchBoxTemplate")
        if okE and eb then
            eb:SetSize(241, 22)
            eb:SetPoint("LEFT", bar, "LEFT", 41, 0)
            pcall(eb.EnableMouse, eb, false)
            pcall(eb.SetAutoFocus, eb, false)
            pcall(eb.SetText, eb, "")
            local okI, it = pcall(function() return eb.instructionText end)
            local inst = (okI and type(it) == "string" and it ~= "" and it) or H.T("搜索")
            pcall(function() eb.instructionText = inst end)
            if eb.Instructions and type(eb.Instructions.SetText) == "function" then pcall(eb.Instructions.SetText, eb.Instructions, inst) end
            pcall(eb.SetFrameLevel, eb, aBase1 + 26)
        else
            local q = CreateFrame("Frame", nil, bar)
            q:SetPoint("LEFT", bar, "LEFT", 41, 0)
            q:SetSize(241, 22)
            q:SetFrameLevel(aBase1 + 26)
            local ql = q:CreateTexture(nil, "BACKGROUND")
            pcall(ql.SetAtlas, ql, "common-search-border-left")
            ql:SetSize(8, 22)
            ql:SetPoint("LEFT", q, "LEFT", -5, 0)
            local qr = q:CreateTexture(nil, "BACKGROUND")
            pcall(qr.SetAtlas, qr, "common-search-border-right")
            qr:SetSize(8, 22)
            qr:SetPoint("RIGHT", q, "RIGHT", 0, 0)
            local qm = q:CreateTexture(nil, "BACKGROUND")
            pcall(qm.SetAtlas, qm, "common-search-border-middle")
            qm:SetPoint("TOPLEFT", ql, "TOPRIGHT", 0, 0)
            qm:SetPoint("BOTTOMRIGHT", qr, "BOTTOMLEFT", 0, 0)
            local qi = q:CreateTexture(nil, "OVERLAY")
            pcall(qi.SetAtlas, qi, "common-search-magnifyingglass")
            qi:SetSize(10, 10)
            qi:SetPoint("LEFT", q, "LEFT", 1, -1)
            local qs = H.fs(q, 12, { 0.55, 0.55, 0.55 })
            qs:SetPoint("LEFT", q, "LEFT", 16, 0)
            qs:SetText(H.T("搜索"))
        end
        local ft = bar:CreateTexture(nil, "ARTWORK")
        pcall(ft.SetAtlas, ft, "common-dropdown-b-button")
        ft:SetSize(107, 26)
        ft:SetPoint("TOPLEFT", bar, "TOPLEFT", 373, -7)
        local ftx = H.fs(bar, 13, { 1, 1, 0.05 })
        ftx:SetPoint("CENTER", ft, "CENTER", 0, 0)
        ftx:SetShadowColor(0, 0, 0, 1)
        ftx:SetShadowOffset(1, -1)
        ftx:SetText(H.T("过滤器"))
        local okS2, sbtn = pcall(CreateFrame, "Button", nil, bar, "UIPanelButtonTemplate")
        if okS2 and sbtn then
            sbtn:SetSize(132, 22)
            sbtn:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
            sbtn:SetFrameLevel(aBase1 + 26)
            sbtn:EnableMouse(false)
            sbtn:SetText(H.T("搜索"))
        end
    end
    local cap1 = H.fs(card, 11, C.note)
    cap1:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - aDisp1 - 6)
    cap1:SetText("")
    local y2, h2 = y1 - aDisp1 - 26, 594
    local win2, pBase2, pDisp2 = EnhNativeWin(card, 10, y2, 673, h2, prof and prof.name or "专业技能", prof and prof.icon, cw)
    local cLvl = pBase2 + 25
    local pname = (prof and tostring(prof.name)) or H.T("专业技能")
    local plevel = (prof and tonumber(prof.level)) or 0
    local kit = (prof and prof.slug and ENH_SKILL_KIT[prof.slug]) or nil
    local rankBar = CreateFrame("Frame", nil, win2)
    rankBar:SetPoint("TOPLEFT", win2, "TOPLEFT", 110, -40)
    rankBar:SetSize(453, 18)
    rankBar:SetFrameLevel(cLvl)
    do
        local rbg = rankBar:CreateTexture(nil, "BACKGROUND")
        pcall(rbg.SetAtlas, rbg, "Professions-skillbar-bg", false)
        rbg:SetSize(451, 29)
        rbg:SetPoint("CENTER", rankBar, "CENTER", 0, 0)
        local rbr = rankBar:CreateTexture(nil, "OVERLAY")
        pcall(rbr.SetAtlas, rbr, "Professions-skillbar-frame", false)
        rbr:SetSize(451, 29)
        rbr:SetPoint("CENTER", rankBar, "CENTER", 0, 0)
        local ratio = 0
        if plevel > 0 then ratio = math.min(plevel / 300, 1) end
        if ratio < 0.02 then ratio = 0.02 end
        local rfill = rankBar:CreateTexture(nil, "ARTWORK")
        rfill:SetSize(math.max(10, 441 * ratio), 18)
        rfill:SetPoint("LEFT", rankBar, "LEFT", 6, 0)
        if kit then
            pcall(rfill.SetAtlas, rfill, "Skillbar_Fill_Flipbook_" .. kit)
            rfill:SetTexCoord(0, 0.5, 10 / 30, 11 / 30)
        else
            pcall(rfill.SetAtlas, rfill, "Skillbar_Fill_Flipbook_DefaultBlue")
        end
        local rk = H.fs(rankBar, 12, { 1, 1, 1 })
        rk:SetPoint("CENTER", rankBar, "CENTER", 0, 1)
        rk:SetShadowColor(0, 0, 0, 1)
        rk:SetShadowOffset(1, -1)
        rk:SetText(pname .. " " .. tostring(plevel) .. "/300")
    end
    local rl = EnhInnerFrame(win2, 5, -72, 304, 517, cLvl)
    EnhWinBg(rl, "Professions-background-summarylist")
    do
        local sb = CreateFrame("Frame", nil, rl)
        sb:SetPoint("TOPLEFT", rl, "TOPLEFT", 13, -8)
        sb:SetSize(171, 20)
        sb:SetFrameLevel(cLvl + 1)
        local sL = sb:CreateTexture(nil, "ARTWORK")
        pcall(sL.SetAtlas, sL, "common-search-border-left")
        sL:SetSize(8, 20)
        sL:SetPoint("TOPLEFT", sb, "TOPLEFT", 0, 0)
        local sM = sb:CreateTexture(nil, "ARTWORK")
        pcall(sM.SetAtlas, sM, "common-search-border-middle")
        sM:SetPoint("TOPLEFT", sb, "TOPLEFT", 8, 0)
        sM:SetPoint("BOTTOMRIGHT", sb, "BOTTOMRIGHT", -8, 0)
        local sR = sb:CreateTexture(nil, "ARTWORK")
        pcall(sR.SetAtlas, sR, "common-search-border-right")
        sR:SetSize(8, 20)
        sR:SetPoint("TOPRIGHT", sb, "TOPRIGHT", 0, 0)
        local sI = sb:CreateTexture(nil, "OVERLAY")
        pcall(sI.SetAtlas, sI, "common-search-magnifyingglass")
        sI:SetSize(12, 12)
        sI:SetPoint("LEFT", sb, "LEFT", 7, 0)
        local sT = H.fs(sb, 12, { 0.52, 0.50, 0.46 })
        sT:SetPoint("LEFT", sb, "LEFT", 24, 0)
        sT:SetText(H.T("搜索"))
        local fb = CreateFrame("Frame", nil, rl)
        fb:SetPoint("TOPLEFT", rl, "TOPLEFT", 188, -9)
        fb:SetSize(108, 20)
        fb:SetFrameLevel(cLvl + 1)
        local fpl = fb:CreateTexture(nil, "ARTWORK")
        fpl:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.40, 0.32, 0.15, 0.96))
        fpl:SetPoint("TOPLEFT", fb, "TOPLEFT", 0, 0)
        fpl:SetSize(96, 20)
        local fpt = fb:CreateTexture(nil, "ARTWORK", nil, 1)
        fpt:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.60, 0.48, 0.23, 0.85))
        fpt:SetPoint("TOPLEFT", fb, "TOPLEFT", 0, 0)
        fpt:SetSize(96, 1.5)
        local fpb = fb:CreateTexture(nil, "ARTWORK", nil, 1)
        fpb:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.18, 0.14, 0.06, 0.9))
        fpb:SetPoint("TOPLEFT", fb, "TOPLEFT", 0, -18.5)
        fpb:SetSize(96, 1.5)
        local fT = H.fs(fb, 13, { 1, 0.86, 0.36 })
        fT:SetPoint("CENTER", fb, "TOPLEFT", 46, -10)
        fT:SetText(H.T("过滤器"))
        local fA = fb:CreateTexture(nil, "OVERLAY")
        pcall(fA.SetAtlas, fA, "talents-arrow-head-yellow")
        fA:SetSize(15, 13)
        fA:SetPoint("CENTER", fb, "TOPLEFT", 101, -10)
        fA:SetRotation(math.pi / 2)
        local fX = fb:CreateTexture(nil, "OVERLAY")
        pcall(fX.SetAtlas, fX, "RedButton-Exit")
        fX:SetSize(20, 20)
        fX:SetPoint("TOPLEFT", fb, "TOPLEFT", 94, 8)
    end
    do
        local sTrack = rl:CreateTexture(nil, "ARTWORK")
        pcall(sTrack.SetAtlas, sTrack, "!minimal-scrollbar-track-middle")
        sTrack:SetPoint("TOPLEFT", rl, "TOPLEFT", 284, -43)
        sTrack:SetPoint("BOTTOMRIGHT", rl, "BOTTOMRIGHT", -12, 20)
        local sCapT = rl:CreateTexture(nil, "ARTWORK")
        pcall(sCapT.SetAtlas, sCapT, "minimal-scrollbar-track-top")
        sCapT:SetSize(8, 8)
        sCapT:SetPoint("TOP", sTrack, "TOP", 0, 0)
        local sCapB = rl:CreateTexture(nil, "ARTWORK")
        pcall(sCapB.SetAtlas, sCapB, "minimal-scrollbar-track-bottom")
        sCapB:SetSize(8, 8)
        sCapB:SetPoint("BOTTOM", sTrack, "BOTTOM", 0, 0)
        local sThumb = rl:CreateTexture(nil, "OVERLAY")
        sThumb:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.48, 0.42, 0.32, 0.95))
        sThumb:SetSize(8, 110)
        sThumb:SetPoint("TOP", sTrack, "TOP", 0, -38)
        local groups = EnhProfGroups(prof)
        local ry = -38
        local rowW = 256
        for gi = 1, #groups do
            local g = groups[gi]
            if ry < -470 then break end
            local gT = rl:CreateTexture(nil, "ARTWORK")
            gT:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.33, 0.25, 0.13, 0.92))
            gT:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry)
            gT:SetSize(rowW, 23)
            local gL = rl:CreateTexture(nil, "ARTWORK", nil, 1)
            gL:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.56, 0.45, 0.22, 0.6))
            gL:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry)
            gL:SetSize(rowW, 1)
            local gB = rl:CreateTexture(nil, "ARTWORK", nil, 1)
            gB:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.15, 0.11, 0.05, 0.9))
            gB:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry - 22)
            gB:SetSize(rowW, 1)
            local gF = H.fs(rl, 13, { 0.99, 0.85, 0.42 })
            gF:SetPoint("LEFT", rl, "TOPLEFT", 22, ry - 11.5)
            gF:SetShadowColor(0, 0, 0, 1)
            gF:SetShadowOffset(1, -1)
            gF:SetText(g.name)
            local gM = H.fs(rl, 13, { 0.99, 0.85, 0.42 })
            gM:SetPoint("RIGHT", rl, "TOPLEFT", 12 + rowW - 10, ry - 11.5)
            gM:SetText("－")
            ry = ry - 24
            for ri = 1, #g.rows do
                local r = g.rows[ri]
                if ry < -495 then break end
                if r.sel then
                    local sB = rl:CreateTexture(nil, "ARTWORK", nil, 2)
                    sB:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.52, 0.41, 0.12, 0.92))
                    sB:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry)
                    sB:SetSize(rowW, 21)
                    local sL2 = rl:CreateTexture(nil, "ARTWORK", nil, 3)
                    sL2:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.88, 0.38, 0.95))
                    sL2:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry)
                    sL2:SetSize(rowW, 1.5)
                    local sB2 = rl:CreateTexture(nil, "ARTWORK", nil, 3)
                    sB2:SetColorTexture(_G.DF_NS.VisualComp.RGB(1, 0.88, 0.38, 0.95))
                    sB2:SetPoint("TOPLEFT", rl, "TOPLEFT", 12, ry - 20)
                    sB2:SetSize(rowW, 1)
                end
                local rF = H.fs(rl, 12, r.sel and { 1, 0.95, 0.72 } or { 0.88, 0.86, 0.8 })
                rF:SetPoint("LEFT", rl, "TOPLEFT", 22, ry - 10.5)
                rF:SetShadowColor(0, 0, 0, 1)
                rF:SetShadowOffset(1, -1)
                rF:SetText(r.name)
                ry = ry - 21
            end
        end
    end
    local sf = EnhInnerFrame(win2, 311, -72, 360, 484, cLvl)
    if kit then
        local sBG = sf:CreateTexture(nil, "BACKGROUND")
        pcall(sBG.SetAtlas, sBG, "Profession-background-card-" .. kit)
        sBG:SetAllPoints(sf)
    end
    local timeFS
    local priceFrames = {}
    local matLines = {}
    if pick then
        local oi = CreateFrame("Frame", nil, sf)
        oi:SetPoint("TOPLEFT", sf, "TOPLEFT", 28, -28)
        oi:SetSize(47, 47)
        oi:SetFrameLevel(cLvl + 2)
        local oic = oi:CreateTexture(nil, "ARTWORK")
        oic:SetTexture(pick.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        oic:SetAllPoints(oi)
        oic:SetTexCoord(0.06, 0.94, 0.06, 0.94)
        local okM, mt = pcall(oic.CreateMaskTexture, oic)
        if okM and mt then
            pcall(mt.SetTexture, mt, 130924)
            pcall(mt.SetAllPoints, mt, oic)
            if type(oic.AddMaskTexture) == "function" then pcall(oic.AddMaskTexture, oic, mt) end
        end
        local oib = oi:CreateTexture(nil, "OVERLAY")
        pcall(oib.SetAtlas, oib, "auctionhouse-itemicon-border-white")
        oib:SetAllPoints(oi)
        local oin = H.fs(oi, 13, { 1, 1, 1 })
        oin:SetPoint("BOTTOM", oi, "BOTTOM", 10, 2)
        oin:SetShadowColor(0, 0, 0, 1)
        oin:SetShadowOffset(1, -1)
        oin:SetText(tostring(tonumber(pick.count) or 1))
        local rnm = H.fs(sf, 16, { 0.96, 0.96, 0.94 })
        rnm:SetPoint("TOPLEFT", sf, "TOPLEFT", 86, -26)
        rnm:SetShadowColor(0, 0, 0, 1)
        rnm:SetShadowOffset(1, -1)
        rnm:SetText(pick.name or "")
        if pick.dur then
            local d = pick.dur
            local txt
            if d.count and d.count > 0 and d.totalText then
                txt = string.format(H.T("制作时间 %s · 可造 %d 件 · 共 %s"), d.perText or "?", d.count, d.totalText)
            else
                txt = string.format(H.T("制作时间 %s · 材料不足"), d.perText or "?")
            end
            timeFS = H.fs(sf, 13, { 0.95, 0.95, 0.95 })
            timeFS:SetPoint("TOPLEFT", sf, "TOPLEFT", 86, -46)
            timeFS:SetShadowColor(0, 0, 0, 1)
            timeFS:SetShadowOffset(1, -1)
            timeFS:SetText(txt)
            timeFS:Hide()
        end
        local star = sf:CreateTexture(nil, "ARTWORK")
        pcall(star.SetAtlas, star, "auctionhouse-icon-favorite")
        star:SetSize(20, 18)
        star:SetPoint("TOPLEFT", sf, "TOPLEFT", 318, -24)
        local matH = H.fs(sf, 15, { 1, 0.85, 0.32 })
        matH:SetPoint("TOPLEFT", sf, "TOPLEFT", 27, -104)
        matH:SetShadowColor(0, 0, 0, 1)
        matH:SetShadowOffset(1, -1)
        matH:SetText(H.T("材料："))
        local pmats = pick.mats or {}
        for i = 1, math.min(#pmats, 3) do
            local m = pmats[i]
            local my = -132 - (i - 1) * 64
            local mBG = sf:CreateTexture(nil, "BACKGROUND")
            mBG:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.08, 0.07, 0.06, 0.9))
            mBG:SetSize(40, 40)
            mBG:SetPoint("TOPLEFT", sf, "TOPLEFT", 22, my)
            local mIC = sf:CreateTexture(nil, "ARTWORK")
            mIC:SetTexture(m.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            mIC:SetSize(40, 40)
            mIC:SetPoint("TOPLEFT", sf, "TOPLEFT", 22, my)
            mIC:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            local have = 0
            if _G.C_Item and type(_G.C_Item.GetItemCount) == "function" then
                local okc, v = pcall(_G.C_Item.GetItemCount, m.id, false, false, true)
                if okc and type(v) == "number" then have = v end
            end
            local cFS = H.fs(sf, 13, { 0.88, 0.82, 0.66 })
            cFS:SetPoint("TOPLEFT", sf, "TOPLEFT", 72, my - 10)
            cFS:SetShadowColor(0, 0, 0, 1)
            cFS:SetShadowOffset(1, -1)
            cFS:SetText(tostring(have) .. "/" .. tostring(m.qty))
            local nFS = H.fs(sf, 13, { 0.90, 0.90, 0.88 })
            nFS:SetPoint("TOPLEFT", sf, "TOPLEFT", 100, my - 10)
            nFS:SetShadowColor(0, 0, 0, 1)
            nFS:SetShadowOffset(1, -1)
            nFS:SetText(tostring(m.name))
            local ptxt = ""
            if m.unit and m.unit > 0 and type(API) == "table" and type(API.MoneyStr) == "function" then
                local oku, us = pcall(API.MoneyStr, m.unit)
                if oku and type(us) == "string" then
                    if m.qty > 1 then
                        local okt, ts = pcall(API.MoneyStr, math.floor(m.unit * m.qty))
                        if okt and type(ts) == "string" then
                            ptxt = tostring(m.qty) .. " × " .. us .. " = " .. ts
                        else
                            ptxt = us
                        end
                    else
                        ptxt = us
                    end
                end
            end
            local pFS = H.fs(sf, 13, { 1, 1, 1 })
            pFS:SetPoint("RIGHT", sf, "TOPLEFT", 345, my - 20)
            pFS:SetJustifyH("RIGHT")
            pFS:SetShadowColor(0, 0, 0, 1)
            pFS:SetShadowOffset(1, -1)
            pFS:SetText(ptxt)
            matLines[#matLines + 1] = { fs = pFS }
        end
        local plines = pick.lines
        if type(plines) == "table" and #plines > 0 then
            for i = 1, math.min(#plines, 5) do
                local ln = plines[i]
                local top = 391 + (i - 1) * 18
                local lf = H.fs(sf, 13, { 1, 1, 1 })
                lf:SetPoint("TOPLEFT", sf, "TOPLEFT", 27, -top)
                lf:SetText(H.T(ln.label or ""))
                local vf = H.fs(sf, 13, { 1, 1, 1 })
                vf:SetPoint("TOPRIGHT", sf, "TOPRIGHT", -117, -top)
                vf:SetJustifyH("RIGHT")
                vf:SetText((string.gsub(H.T(ln.value or ""), "缺(%d+)样材料价", H.T("缺%1样材料价"))))
                priceFrames[#priceFrames + 1] = lf
                priceFrames[#priceFrames + 1] = vf
            end
        end
    end
    do
        local trk = sf:CreateTexture(nil, "ARTWORK")
        pcall(trk.SetAtlas, trk, "checkbox-minimal")
        trk:SetSize(20, 20)
        trk:SetPoint("TOPLEFT", sf, "TOPLEFT", 251, -448)
        local trkT = H.fs(sf, 12, { 0.64, 0.64, 0.64 })
        trkT:SetPoint("LEFT", sf, "TOPLEFT", 277, -458)
        trkT:SetText(H.T("追踪配方"))
        local okA, allBtn = pcall(CreateFrame, "Button", nil, win2, "UIPanelButtonTemplate")
        if okA and allBtn then
            allBtn:SetSize(135, 28)
            allBtn:SetPoint("TOPLEFT", win2, "TOPLEFT", 311, -559)
            allBtn:SetFrameLevel(cLvl + 3)
            allBtn:EnableMouse(false)
            allBtn:SetText(H.T("全部制造 [0]"))
            pcall(allBtn.SetEnabled, allBtn, false)
        end
        local okB, mkBtn = pcall(CreateFrame, "Button", nil, win2, "UIPanelButtonTemplate")
        if okB and mkBtn then
            mkBtn:SetSize(80, 28)
            mkBtn:SetPoint("TOPLEFT", win2, "TOPLEFT", 584, -559)
            mkBtn:SetFrameLevel(cLvl + 3)
            mkBtn:EnableMouse(false)
            mkBtn:SetText(H.T("制造"))
        end
        local ib = CreateFrame("Frame", nil, win2)
        ib:SetPoint("TOPLEFT", win2, "TOPLEFT", 488, -563)
        ib:SetSize(31, 20)
        ib:SetFrameLevel(cLvl + 3)
        local ibB = ib:CreateTexture(nil, "BACKGROUND")
        ibB:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.42, 0.35, 0.22, 0.9))
        ibB:SetAllPoints(ib)
        local ibG = ib:CreateTexture(nil, "BACKGROUND", nil, 1)
        ibG:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.10, 0.09, 0.07, 0.95))
        ibG:SetPoint("TOPLEFT", ib, "TOPLEFT", 1, -1)
        ibG:SetPoint("BOTTOMRIGHT", ib, "BOTTOMRIGHT", -1, 1)
        local ibF = H.fs(ib, 12, { 1, 1, 1 })
        ibF:SetPoint("CENTER", ib, "CENTER", 0, 0)
        ibF:SetText("0")
        local arrL = win2:CreateTexture(nil, "OVERLAY")
        pcall(arrL.SetAtlas, arrL, "talents-arrow-head-yellow")
        arrL:SetSize(15, 13)
        arrL:SetPoint("TOPLEFT", win2, "TOPLEFT", 466, -571)
        arrL:SetRotation(-math.pi / 2)
        local arrR = win2:CreateTexture(nil, "OVERLAY")
        pcall(arrR.SetAtlas, arrR, "talents-arrow-head-yellow")
        arrR:SetSize(15, 13)
        arrR:SetPoint("TOPLEFT", win2, "TOPLEFT", 578, -571)
        arrR:SetRotation(math.pi / 2)
    end
    local cap2 = H.fs(card, 11, C.note)
    cap2:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y2 - pDisp2 - 8)
    cap2:SetWidth(cw)
    cap2:SetJustifyH("LEFT")
    cap2:SetWordWrap(false)
    cap2:SetText("")
    local ahCardH = -(y2 - pDisp2 - 26 - 10) + 22 + 50
    local foot = H.fs(card, 11, C.note)
    foot:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y2 - pDisp2 - 26)
    foot:SetWidth(cw)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(false)
    foot:SetText(H.T("数据取自你当前角色；切换开关即时更新。"))
    local function paint()
        local aOn = (ns.AHScanOn and ns.AHScanOn()) and true or false
        if scanBtn then scanBtn:SetShown(aOn) end
        if scanBan then scanBan:SetShown(aOn) end
        cap1:SetText(H.T(aOn and "扫描中：窗口上方显示扫描提示条，右上角按钮显示等待时间与进度" or "已关闭：拍卖行窗口不显示扫描按钮与扫描提示条"))
        local pOn = (ns.TradePriceOn and ns.TradePriceOn()) and true or false
        local mOn = (ns.TradeMatPriceOn and ns.TradeMatPriceOn()) and true or false
        local cOn = (ns.CraftTimeOn and ns.CraftTimeOn()) and true or false
        for i = 1, #priceFrames do priceFrames[i]:SetShown(pOn) end
        for i = 1, #matLines do
            matLines[i].fs:SetShown(mOn)
        end
        if timeFS then timeFS:SetShown(cOn) end
        cap2:SetText(EnhPartText(pOn, mOn, cOn))
    end
    paint()
    card:SetHeight(ahCardH)
    return (y or 0) - ahCardH, paint
end

function H.enhBagPreview(body, x, y, w)
    local card = H.card(body, x or 0, y or 0, w)
    local cw = w - 20
    local hd = H.fs(card, 12, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    hd:SetText(H.T("物品预览"))
    local y1, h1 = -30, 112
    local win1 = EnhWin(card, 10, y1, cw, h1, "背包", "")
    local scopeTxt = H.fs(win1, 11, C.dim)
    scopeTxt:SetPoint("TOPRIGHT", win1, "TOPRIGHT", -12, -6)
    scopeTxt:SetText("")
    local function demoItem(id, fallback)
        local icon, quality = fallback, 1
        local CI = _G.C_Item
        if type(CI) == "table" then
            if type(CI.GetItemIconByID) == "function" then
                local ok, v = pcall(CI.GetItemIconByID, id)
                if ok and type(v) == "number" then icon = v end
            end
            if type(CI.GetItemQualityByID) == "function" then
                local ok, v = pcall(CI.GetItemQualityByID, id)
                if ok and type(v) == "number" then quality = v end
            end
        end
        return { id = id, icon = icon, quality = quality }
    end
    local eqItem = demoItem(11122, 134010)
    local sellItem = demoItem(7972, 134437)
    local scrollItem = demoItem(213548, 4549171)
    local tileW, tileH, gap = 46, 46, 44
    local startX = math.max(8, math.floor((cw - (tileW * 3 + gap * 2)) / 2))
    local function tile(parent, sx, sy, it, badgeTex, badgeAnchor, badgeDX, badgeDY, caption, getOn, tagText, tagColor)
        local cell = CreateFrame("Frame", nil, parent, "BackdropTemplate")
        cell:SetSize(tileW, tileH)
        cell:SetPoint("TOPLEFT", parent, "TOPLEFT", sx, sy)
        cell:EnableMouse(true)
        EnhBG(cell, 2, (ns.hui and ns.hui.layer and ns.hui.layer.L3) or nil)
        local qr, qg, qb = 0.5, 0.5, 0.5
        if _G.C_Item and type(_G.C_Item.GetItemQualityColor) == "function" and it.quality then
            local ok, r, g, b = pcall(_G.C_Item.GetItemQualityColor, it.quality)
            if ok and type(r) == "number" and type(g) == "number" and type(b) == "number" then qr, qg, qb = r, g, b end
        end
        local qbg = cell:CreateTexture(nil, "BACKGROUND", nil, 2)
        qbg:SetSize(tileW - 2, tileH - 2)
        qbg:SetPoint("CENTER", cell, "CENTER", 0, 0)
        qbg:SetTexture("Interface\\Buttons\\WHITE8x8")
        qbg:SetVertexColor(_G.DF_NS.VisualComp.RGB(qr, qg, qb))
        if ns.hui and ns.hui.RoundIcon then pcall(ns.hui.RoundIcon, qbg) end
        local ic = cell:CreateTexture(nil, "ARTWORK")
        ic:SetSize(tileW - 6, tileH - 6)
        ic:SetPoint("CENTER", cell, "CENTER", 0, 0)
        pcall(ic.SetTexture, ic, it.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        ic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then pcall(ns.hui.RoundIcon, ic) end
        local badge = cell:CreateTexture(nil, "OVERLAY")
        badge:SetSize(16, 16)
        badge:SetPoint(badgeAnchor, cell, badgeAnchor, badgeDX, badgeDY)
        badge:SetTexture(badgeTex)
        badge:Hide()
        local tag = nil
        local tagOutlines = {}
        if tagText then
            local tcol = tagColor or { 1, 1, 1 }
            local offs = ns.BagArrow and ns.BagArrow.SCROLL_OUTLINE_OFFSETS or {}
            for i = 1, #offs do
                local g = cell:CreateFontString(nil, "OVERLAY")
                g:SetFont(ns.FONT, 12, "")
                g:SetPoint("TOP", cell, "TOP", offs[i][1], -3 + offs[i][2])
                g:SetJustifyH("CENTER")
                g:SetWordWrap(false)
                g:SetDrawLayer("ARTWORK")
                g:SetText(tagText)
                g:SetTextColor(_G.DF_NS.VisualComp.RGB(tcol[1], tcol[2], tcol[3]))
                g:SetShown(false)
                tagOutlines[#tagOutlines + 1] = g
            end
            tag = cell:CreateFontString(nil, "OVERLAY")
            tag:SetFont(ns.FONT, 12, "")
            tag:SetPoint("TOP", cell, "TOP", 0, -3)
            tag:SetJustifyH("CENTER")
            tag:SetWordWrap(false)
            tag:SetText(tagText)
            tag:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 1, 1))
            tag:SetShown(false)
        end
        local cap = H.fs(cell, 11, C.hdr)
        cap:SetPoint("TOP", cell, "BOTTOM", 0, -6)
        cap:SetJustifyH("CENTER")
        cap:SetText(H.T(caption))
        local function tipHide()
            if type(GameTooltip) == "table" and GameTooltip.Hide then pcall(GameTooltip.Hide, GameTooltip) end
        end
        local function tipShow()
            if type(GameTooltip) ~= "table" then return end
            GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
            local ok = false
            if GameTooltip.SetItemByID then ok = pcall(GameTooltip.SetItemByID, GameTooltip, it.id) end
            if not ok and GameTooltip.SetHyperlink then pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(it.id)) end
            if GameTooltip.Show then pcall(GameTooltip.Show, GameTooltip) end
        end
        cell:SetScript("OnEnter", tipShow)
        cell:SetScript("OnLeave", tipHide)
        cell:SetScript("OnHide", tipHide)
        return { cell = cell, icon = ic, qbg = qbg, badge = badge, tag = tag, tagOutlines = tagOutlines, cap = cap, it = it, getOn = getOn }
    end
    local eqTile = tile(win1, startX, -32, eqItem, "Interface\\AddOns\\DungeonsForever\\Media\\Common\\ArrowUp", "TOPRIGHT", -3, -3, "装备提升", function()
        return (ns.BagArrow and ns.BagArrow.On and ns.BagArrow.On()) and true or false
    end)
    local sellTile = tile(win1, startX + tileW + gap, -32, sellItem, "Interface\\MoneyFrame\\UI-GoldIcon", "TOPLEFT", 3, -3, "直接卖店", function()
        return (ns.BagArrow and ns.BagArrow.CoinOn and ns.BagArrow.CoinOn()) and true or false
    end)
    local scrollTag = ns.BagArrow and ns.BagArrow.SCROLL_TAG and ns.BagArrow.SCROLL_TAG[213548]
    local scrollColor = scrollTag and ns.BagArrow.SCROLL_TAG_COLOR and ns.BagArrow.SCROLL_TAG_COLOR[scrollTag[2]]
    local scrollTile = tile(win1, startX + (tileW + gap) * 2, -32, scrollItem, nil, "TOPRIGHT", -3, -3, "法师卷轴", function()
        return (ns.BagArrow and ns.BagArrow.ScrollTagOn and ns.BagArrow.ScrollTagOn()) and true or false
    end, H.T(scrollTag and scrollTag[1] or "传送"), scrollColor or { 0.64, 0.21, 0.93 })
    local foot = H.fs(card, 11, C.note)
    foot:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y1 - h1 - 8)
    foot:SetWidth(cw)
    foot:SetJustifyH("LEFT")
    foot:SetWordWrap(true)
    foot:SetText(H.T("悬停图标可查看物品提示框；关闭对应功能后图标变灰。"))
    local function scopeName()
        local s = (ns.BagArrow and ns.BagArrow.Scope and ns.BagArrow.Scope()) or "spec"
        if s == "all" then return "任一专精" end
        if s == "manual" then return "跟随选择" end
        return "当前天赋"
    end
    local function apply(t)
        local on = t.getOn()
        t.icon:SetAlpha(on and 1 or 0.38)
        pcall(t.icon.SetDesaturated, t.icon, not on)
        t.qbg:SetAlpha(on and 1 or 0.35)
        pcall(t.qbg.SetDesaturated, t.qbg, not on)
        t.badge:SetShown(on)
        if t.tag then t.tag:SetShown(on) end
        if t.tagOutlines then for i = 1, #t.tagOutlines do t.tagOutlines[i]:SetShown(on) end end
        local col = on and C.hdr or C.dim
        t.cap:SetTextColor(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3]))
    end
    local function paint()
        scopeTxt:SetText(string.format(H.T("作用范围：%s"), H.T(scopeName())))
        apply(eqTile)
        apply(sellTile)
        apply(scrollTile)
    end
    ns.BagPreview = { equip = eqTile, sell = sellTile, scroll = scrollTile, paint = paint }
    ns.BagPreview.setScrollTagText = function(id, text)
        if id ~= 213548 then return end
        text = H.T(text or "")
        if scrollTile.tag then scrollTile.tag:SetText(text) end
        for i = 1, #scrollTile.tagOutlines do scrollTile.tagOutlines[i]:SetText(text) end
    end
    ns.BagPreview.setScrollTagColor = function(id, name)
        if id ~= 213548 then return end
        local c = ns.BagArrow and ns.BagArrow.SCROLL_TAG_COLOR and ns.BagArrow.SCROLL_TAG_COLOR[name]
        if not c then return end
        for i = 1, #scrollTile.tagOutlines do scrollTile.tagOutlines[i]:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3])) end
    end
    paint()
    card:SetHeight(196)
    return (y or 0) - 196, paint
end

local scrollAbbrWin
local SCROLL_ABBR_COLOR_NAMES = { "黑色", "橙色", "绿色", "蓝色", "紫色" }
local SCROLL_ABBR_NAME_CACHE = {}
local SCROLL_ABBR_ICON_CACHE = {}
local SCROLL_ABBR_FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local function ScrollAbbrName(id)
    local cached = SCROLL_ABBR_NAME_CACHE[id]
    if cached then return cached end
    local CI = _G.C_Item
    local nm
    if type(CI) == "table" then
        if type(CI.GetItemInfo) == "function" then
            local ok, v = pcall(CI.GetItemInfo, id)
            if ok then
                if type(v) == "string" and v ~= "" then nm = v
                elseif type(v) == "table" then nm = v.itemName or v.name end
            end
        end
        if not nm and type(CI.GetItemNameByID) == "function" then
            local ok, v = pcall(CI.GetItemNameByID, id)
            if ok and type(v) == "string" and v ~= "" then nm = v end
        end
    end
    if not nm and type(_G.GetItemInfo) == "function" then
        local ok, v = pcall(_G.GetItemInfo, id)
        if ok and type(v) == "string" and v ~= "" then nm = v end
    end
    if nm then
        SCROLL_ABBR_NAME_CACHE[id] = nm
        return nm
    end
    return "物品 #" .. tostring(id)
end

local function ScrollAbbrIcon(id)
    local cached = SCROLL_ABBR_ICON_CACHE[id]
    if cached ~= nil then return cached end
    local CI = _G.C_Item
    if type(CI) == "table" and type(CI.GetItemIconByID) == "function" then
        local ok, v = pcall(CI.GetItemIconByID, id)
        if ok and (type(v) == "number" or type(v) == "string") then
            SCROLL_ABBR_ICON_CACHE[id] = v
            return v
        end
    end
    return SCROLL_ABBR_FALLBACK_ICON
end

local function ScrollAbbrTip(owner, id)
    if type(GameTooltip) ~= "table" then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local ok = false
    if GameTooltip.SetItemByID then ok = pcall(GameTooltip.SetItemByID, GameTooltip, id) end
    if not ok and GameTooltip.SetHyperlink then pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(id)) end
    if GameTooltip.Show then pcall(GameTooltip.Show, GameTooltip) end
end

function H.BuildScrollAbbr()
    local A = ns.BagArrow or {}
    local ww, wh = 460, 758
    local ROW_H = 46
    local TAB_LAYOUT = {
        scroll = { header = 84, top = 106, h = 644, wh = 786 },
        potion = { header = 132, top = 154, h = 598, wh = 788 },
        custom = { header = 56, top = 78, h = 644, wh = 758 },
    }
    local listH = TAB_LAYOUT.custom.h
    local f = CreateFrame("Frame", "DungeonsForeverScrollAbbrFrame", UIParent, "BackdropTemplate")
    f:SetSize(ww, wh)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer and ns.hui.layer.L0 then
        ns.hui.SkinPopup(f, 8, nil, ns.hui.layer.L0)
    else
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.039, 0.047, 0.063, 1))
        f:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    if ns.ForeverSkin and ns.ForeverSkin.Register then pcall(ns.ForeverSkin.Register, f, "window") end
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)

    local logo = f:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp")
    logo:SetSize(30, 30)
    logo:SetPoint("LEFT", f, "TOPLEFT", 12, -20)
    local title = H.fs(f, 16, C.txt)
    title:SetPoint("LEFT", f, "TOPLEFT", 50, -20)
    title:SetJustifyH("LEFT")
    title:SetText(H.T("物品缩写"))
    local close = CreateFrame("Button", nil, f, "BackdropTemplate")
    close:SetSize(32, 32)
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
    close:SetHitRectInsets(-3, -3, -3, -3)
    if ns.hui and ns.hui.SkinButton then pcall(ns.hui.SkinButton, close, { noFrame = true }) end
    local gray = 0xa0 / 255
    local closeTex = close:CreateTexture(nil, "ARTWORK")
    closeTex:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
    closeTex:SetSize(20, 20)
    closeTex:SetPoint("CENTER", close, "CENTER", 0, 0)
    closeTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(gray, gray, gray))
    close:HookScript("OnEnter", function() closeTex:SetVertexColor(1, 1, 1) end)
    close:HookScript("OnLeave", function() closeTex:SetVertexColor(_G.DF_NS.VisualComp.RGB(gray, gray, gray)) end)
    close:SetScript("OnClick", function() f:Hide() end)
    close.tex = closeTex
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(title, "title", { size = 14 })
        ns.ForeverSkin.Register(close, "close")
        ns.ForeverSkin.Suppress(close, closeTex)
        local function PaintScrollAbbrHeader()
            local native = ns.ForeverSkin.IsActive()
            logo:SetShown(not native)
            title:ClearAllPoints()
            close:ClearAllPoints()
            title:SetDrawLayer("OVERLAY", native and 4 or 0)
            if native then
                title:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -5)
                close:SetSize(28, 28)
                close:SetHitRectInsets(0, 0, 0, 0)
                close:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 3)
            else
                title:SetPoint("LEFT", f, "TOPLEFT", 50, -20)
                close:SetSize(32, 32)
                close:SetHitRectInsets(-3, -3, -3, -3)
                close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
            end
        end
        ns.ForeverSkin.OnChange(PaintScrollAbbrHeader)
        if ns.ForeverSkin.IsActive() then PaintScrollAbbrHeader() end
    end

    local addBox = CreateFrame("EditBox", nil, f)
    addBox:SetSize(200, 24)
    addBox:SetPoint("RIGHT", close, "LEFT", -8, 0)
    addBox:SetAutoFocus(false)
    addBox:SetNumeric(true)
    addBox:SetMaxLetters(12)
    addBox:SetFont(FONT, 14, "")
    addBox:SetTextInsets(8, 8, 0, 0)
    addBox:SetJustifyH("LEFT")
    addBox:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3]))
    addBox:EnableMouse(true)
    if ns.hui and ns.hui.BuildRoundedBG then
        local _, addBoxBorder = ns.hui.BuildRoundedBG(addBox, 6, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", true, 1)
        if addBoxBorder then
            for i = 1, #addBoxBorder do
                addBoxBorder[i]:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x4A / 255, 0x52 / 255, 0x63 / 255))
                addBoxBorder[i]:SetAlpha(1)
            end
        end
    end
    local addHint = H.fs(addBox, 12, C.note)
    addHint:SetPoint("LEFT", addBox, "LEFT", 8, 0)
    addHint:SetJustifyH("LEFT")
    addHint:SetText(H.T("添加物品：输入物品ID后回车"))
    local addMsg = addHint
    if ns.ForeverSkin and ns.ForeverSkin.Register then
        ns.ForeverSkin.Register(addBox, "search", { edit = addBox })
    end

    local tabState = "scroll"
    local tabRow = CreateFrame("Frame", nil, f)
    tabRow:SetSize(ww - 24, 24)
    tabRow:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -28)
    local tabBtns = {}
    local tabDefs = { { "scroll", "卷轴" }, { "potion", "药剂" }, { "custom", "自定义" } }
    for i = 1, #tabDefs do
        local def = tabDefs[i]
        local bt = ns.CreateButton(tabRow)
        bt:SetSize(76, 24)
        bt:SetPoint("LEFT", tabRow, "LEFT", (i - 1) * 82, 0)
        bt:SetText(H.T(def[2]))
        local bf = bt:GetFontString()
        if bf then bf:SetFont(FONT, 14, "") end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(bt, "tab", { size = 14 }) end
        bt:SetScript("OnClick", function()
            tabState = def[1]
            f.tabState = tabState
            f:Refresh()
        end)
        tabBtns[def[1]] = bt
    end
    local function paintTabs()
        for key, bt in pairs(tabBtns) do
            local on = tabState == key
            local fs = bt:GetFontString()
            if fs and not (ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()) then
                local c = on and C.hdr or C.dim
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
            if ns.ForeverSkin and ns.ForeverSkin.Select then ns.ForeverSkin.Select(bt, on) end
        end
    end
    f.tabRow = tabRow
    f.tabBtns = tabBtns
    f.tabState = tabState
    f.SetTab = function(key)
        if key ~= "scroll" and key ~= "potion" and key ~= "custom" then return end
        tabState = key
        f.tabState = tabState
        f:Refresh()
    end

    local scrollCat = "mage"
    local scrollRow = CreateFrame("Frame", nil, f)
    scrollRow:SetSize(ww - 24, 24)
    scrollRow:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -56)
    local scrollBtns = {}
    local scrollDefs = A.SCROLL_CATEGORIES or { { "mage", "法师" }, { "normal", "普通" } }
    for i = 1, #scrollDefs do
        local def = scrollDefs[i]
        local key = def[1]
        local bt = ns.CreateButton(scrollRow)
        bt:SetSize(76, 24)
        bt:SetPoint("LEFT", scrollRow, "LEFT", (i - 1) * 82, 0)
        bt:SetText(H.T(def[2]))
        local bf = bt:GetFontString()
        if bf then bf:SetFont(FONT, 12, "") end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(bt, "tab", { size = 12 }) end
        bt:SetScript("OnClick", function()
            scrollCat = key
            f.scrollCat = scrollCat
            f:Refresh()
        end)
        scrollBtns[key] = bt
    end
    local function paintScrollCats()
        for key, bt in pairs(scrollBtns) do
            local on = scrollCat == key
            local fs = bt:GetFontString()
            if fs and not (ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()) then
                local c = on and C.hdr or C.dim
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
            if ns.ForeverSkin and ns.ForeverSkin.Select then ns.ForeverSkin.Select(bt, on) end
        end
    end
    scrollRow:Hide()
    f.scrollRow = scrollRow
    f.scrollBtns = scrollBtns
    f.scrollCat = scrollCat

    local potionCat = "all"
    local catRow = CreateFrame("Frame", nil, f)
    catRow:SetSize(ww - 24, 72)
    catRow:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -56)
    local catBtns = {}
    local catLabel = {}
    local catDefs = A.POTION_CATEGORIES or { { "all", "全部" } }
    for i = 1, #catDefs do
        local def = catDefs[i]
        local key = def[1]
        catLabel[key] = def[2]
        local bt = ns.CreateButton(catRow)
        bt:SetSize(58, 22)
        bt:SetPoint("TOPLEFT", catRow, "TOPLEFT", ((i - 1) % 7) * 62, -math.floor((i - 1) / 7) * 25)
        bt:SetText(H.T(def[2]))
        local bf = bt:GetFontString()
        if bf then bf:SetFont(FONT, 12, "") end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(bt, "tab", { size = 12 }) end
        bt:SetScript("OnClick", function()
            potionCat = key
            f.potionCat = potionCat
            f:Refresh()
        end)
        catBtns[key] = bt
    end
    local function paintCats()
        for key, bt in pairs(catBtns) do
            local on = potionCat == key
            local fs = bt:GetFontString()
            if fs and not (ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()) then
                local c = on and C.hdr or C.dim
                fs:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
            end
            if ns.ForeverSkin and ns.ForeverSkin.Select then ns.ForeverSkin.Select(bt, on) end
        end
    end
    catRow:Hide()
    f.catRow = catRow
    f.catBtns = catBtns
    f.potionCat = potionCat

    local function categoryArg()
        if tabState == "potion" then return potionCat end
        if tabState == "scroll" then return scrollCat end
        return nil
    end

    local bulkRow = CreateFrame("Frame", nil, f)
    bulkRow:SetSize(ww - 24, 22)
    bulkRow:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 8)
    local msg
    local goPage
    local function pageButton(text, x)
        local bt = ns.CreateButton(bulkRow)
        bt:SetSize(64, 22)
        bt:SetPoint("LEFT", bulkRow, "LEFT", x, 0)
        bt:SetText(H.T(text))
        local bf = bt:GetFontString()
        if bf then bf:SetFont(FONT, 12, "") end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(bt, "action", { size = 12 }) end
        return bt
    end
    local prevPage = pageButton("上一页", 0)
    local pageText = H.fs(bulkRow, 12, C.dim)
    pageText:SetPoint("LEFT", bulkRow, "LEFT", 68, 0)
    pageText:SetWidth(84)
    pageText:SetJustifyH("CENTER")
    pageText:SetText(string.format(H.T("第 %d / %d 页"), 1, 1))
    local nextPage = pageButton("下一页", 152)
    prevPage:SetScript("OnClick", function()
        ping()
        if goPage then goPage(-1) end
    end)
    nextPage:SetScript("OnClick", function()
        ping()
        if goPage then goPage(1) end
    end)
    local function bulkButton(text, on, x)
        local bt = ns.CreateButton(bulkRow)
        bt:SetSize(78, 22)
        bt:SetPoint("TOPRIGHT", bulkRow, "TOPRIGHT", x, 0)
        bt:SetText(H.T(text))
        local bf = bt:GetFontString()
        if bf then bf:SetFont(FONT, 12, "") end
        bt:SetScript("OnClick", function()
            ping()
            local list = A.ScrollTagList and A.ScrollTagList(tabState, categoryArg()) or {}
            local ids = {}
            for i = 1, #list do ids[i] = list[i].id end
            if #ids == 0 then return end
            if A.SetScrollTagsEnabled then A.SetScrollTagsEnabled(ids, on) end
            msg(on and "已全部启用" or "已全部关闭", false)
            f:Refresh()
        end)
        return bt
    end
    local enableAll = bulkButton("全部启用", true, -94)
    local disableAll = bulkButton("全部关闭", false, -10)
    f.bulkRow = bulkRow
    f.bulkEnable = enableAll
    f.bulkDisable = disableAll
    f.pagePrev = prevPage
    f.pageNext = nextPage
    f.pageLabel = pageText

    local header = CreateFrame("Frame", nil, f)
    header:SetSize(ww - 24, 20)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -80)
    local function headLabel(text, x, width, just)
        local h = H.fs(header, 12, C.dim)
        h:SetPoint("LEFT", header, "LEFT", x, 0)
        h:SetWidth(width)
        h:SetJustifyH(just)
        h:SetText(H.T(text))
        return h
    end
    headLabel("物品名称", 52, 152, "LEFT")
    headLabel("缩写", 210, 54, "CENTER")
    headLabel("描边颜色", 270, 64, "CENTER")
    headLabel("启用", 340, 36, "CENTER")
    headLabel("操作", 382, 44, "CENTER")
    local hline = header:CreateTexture(nil, "BACKGROUND")
    hline:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    hline:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    hline:SetHeight(1)
    hline:SetColorTexture(1, 1, 1, 0.12)

    local holder = CreateFrame("Frame", nil, f)
    holder:SetSize(ww - 24, listH)
    holder:SetPoint("TOPLEFT", f, "TOPLEFT", 12, listTop)
    local empty = H.fs(holder, 14, C.dim)
    empty:SetPoint("TOP", holder, "TOP", 0, -120)
    empty:SetWidth(ww - 60)
    empty:SetJustifyH("CENTER")
    empty:SetText("")
    empty:Hide()
    local sf = CreateFrame("ScrollFrame", nil, holder)
    sf:SetSize(ww - 24, listH)
    sf:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    local child = CreateFrame("Frame", nil, sf)
    child:SetWidth(ww - 24)
    child:SetHeight(10)
    sf:SetScrollChild(child)
    local currentList = {}
    local pageIndex = 1
    local pageSize = 12
    local totalPages = 1
    local pendingLayout = false
    local paintedTab, paintedPotionCat, paintedScrollCat
    local function targetLayout()
        return TAB_LAYOUT[tabState] or TAB_LAYOUT.scroll
    end
    local function applyTabLayout()
        local conf = targetLayout()
        local potion = tabState == "potion"
        local scroll = tabState == "scroll"
        catRow:SetShown(potion)
        scrollRow:SetShown(scroll)
        header:ClearAllPoints()
        holder:ClearAllPoints()
        listH = conf.h
        f:SetSize(ww, conf.wh)
        header:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -conf.header)
        holder:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -conf.top)
        holder:SetSize(ww - 24, listH)
        sf:SetSize(ww - 24, listH)
        child:SetHeight(listH)
        sf:SetVerticalScroll(0)
    end
    local lastPageText, lastPrevOn, lastNextOn
    local function updatePager()
        local txt = string.format(H.T("第 %d / %d 页"), pageIndex, totalPages)
        if txt ~= lastPageText then
            lastPageText = txt
            pageText:SetText(txt)
        end
        local prevOn = pageIndex > 1
        local nextOn = pageIndex < totalPages
        if prevOn ~= lastPrevOn then
            lastPrevOn = prevOn
            prevPage:SetEnabled(prevOn)
        end
        if nextOn ~= lastNextOn then
            lastNextOn = nextOn
            nextPage:SetEnabled(nextOn)
        end
    end

    local rows = {}
    msg = function(text, bad)
        addMsg:SetText(H.T(text or ""))
        if bad then addMsg:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.45, 0.4)) else addMsg:SetTextColor(_G.DF_NS.VisualComp.RGB(C.note[1], C.note[2], C.note[3])) end
    end
    local colorPop, colorRows, colorTarget
    local colorAcc = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    local function EnsureColorPop()
        if colorPop then return colorPop end
        local pop = CreateFrame("Frame", "DungeonsForeverScrollAbbrColorPop", f, "BackdropTemplate")
        pop:SetSize(170, 32 + #SCROLL_ABBR_COLOR_NAMES * 26 + 15)
        pop:SetFrameLevel(f:GetFrameLevel() + 20)
        pop:EnableMouse(true)
        pop:Hide()
        local fill, border, covers
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            fill, border, covers = ns.hui.BuildRoundedBG(pop, 6, ns.hui.layer.L3, "both", true, 1)
        else
            pop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            pop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.04, 0.04, 0.04, 0.98))
            pop:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.40, 0.31, 0.17, 1))
        end
        if fill and ns.ForeverSkin and ns.ForeverSkin.Menu then ns.ForeverSkin.Menu(pop, { fill, border, covers }) end
        local ptitle = pop:CreateFontString(nil, "OVERLAY")
        ptitle:SetFont(FONT, 14, "")
        ptitle:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -8)
        ptitle:SetText(H.T("描边颜色"))
        ptitle:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 0.82, 0))
        colorRows = {}
        for i = 1, #SCROLL_ABBR_COLOR_NAMES do
            local nm = SCROLL_ABBR_COLOR_NAMES[i]
            local bt = CreateFrame("Button", nil, pop)
            bt:SetSize(156, 26)
            bt:SetPoint("TOPLEFT", pop, "TOPLEFT", 7, -32 - (i - 1) * 26)
            bt.__colorName = nm
            bt.hl = bt:CreateTexture(nil, "BACKGROUND")
            bt.hl:SetAllPoints()
            bt.hl:SetColorTexture(0, 0, 0, 0)
            bt.gold = bt:CreateTexture(nil, "BACKGROUND", nil, 7)
            bt.gold:SetAllPoints()
            bt.gold:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            bt.gold:SetBlendMode("ADD")
            bt.gold:Hide()
            local box = CreateFrame("Frame", nil, bt)
            box:SetSize(18, 18)
            box:SetPoint("LEFT", bt, "LEFT", 4, 0)
            bt.ring = box:CreateTexture(nil, "ARTWORK")
            bt.ring:SetAllPoints()
            bt.ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
            bt.disc = box:CreateTexture(nil, "ARTWORK")
            bt.disc:SetAllPoints()
            bt.disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
            bt.tick = box:CreateTexture(nil, "OVERLAY")
            bt.tick:SetAllPoints()
            bt.tick:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
            bt.label = bt:CreateFontString(nil, "OVERLAY")
            bt.label:SetFont(FONT, 14, "")
            bt.label:SetPoint("LEFT", box, "RIGHT", 7, 0)
            bt.label:SetJustifyH("LEFT")
            bt:SetScript("OnEnter", function()
                if not (ns.ForeverSkin and ns.ForeverSkin.IsActive()) then
                    bt.hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(colorAcc[1], colorAcc[2], colorAcc[3], 0.16))
                end
            end)
            bt:SetScript("OnLeave", function()
                bt.gold:Hide()
                bt.hl:SetColorTexture(0, 0, 0, 0)
            end)
            bt:SetScript("OnHide", function()
                bt.gold:Hide()
                bt.hl:SetColorTexture(0, 0, 0, 0)
            end)
            if ns.ForeverSkin and ns.ForeverSkin.MenuRow then ns.ForeverSkin.MenuRow(bt, bt.hl, bt.label) end
            bt:HookScript("OnEnter", function()
                if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
                    local look = bt.__dfLook
                    if look then
                        look.over = false
                        if look.art and look.art.hot then look.art.hot:Hide() end
                    end
                    bt.gold:Show()
                end
            end)
            bt:SetScript("OnClick", function()
                local t = colorTarget
                local row = t and t.row
                local name = bt.__colorName
                if row and A.SetScrollTagColor(row.id, name) then
                    row.setColor(name)
                    row.__sig = nil
                    row.SetPreview(row.enabledOn and (A.ScrollTagText(row.id) or "") or "", name)
                    if ns.BagPreview then
                        if ns.BagPreview.setScrollTagColor then pcall(ns.BagPreview.setScrollTagColor, row.id, name) end
                        if ns.BagPreview.paint then pcall(ns.BagPreview.paint) end
                    end
                    msg("已保存", false)
                end
                pop:Hide()
            end)
            colorRows[i] = bt
        end
        pop:SetScript("OnHide", function()
            if colorTarget and colorTarget.btn and ns.ForeverSkin and ns.ForeverSkin.MenuOpen then ns.ForeverSkin.MenuOpen(colorTarget.btn, false) end
            for i = 1, #colorRows do
                colorRows[i].gold:Hide()
                colorRows[i].hl:SetColorTexture(0, 0, 0, 0)
            end
        end)
        ns.RegisterSpecialFrame("DungeonsForeverScrollAbbrColorPop")
        colorPop = pop
        f.colorPop = pop
        f.colorRows = colorRows
        return pop
    end
    local function ShowColorPop(btn, row)
        local pop = EnsureColorPop()
        colorTarget = { btn = btn, row = row }
        local cur = row.colorName or "黑色"
        for i = 1, #SCROLL_ABBR_COLOR_NAMES do
            local bt = colorRows[i]
            local nm = SCROLL_ABBR_COLOR_NAMES[i]
            local on = nm == cur
            bt.label:SetText(H.T(nm))
            if bt.__dfLook then
                bt.__dfLook.checked = on
                if ns.ForeverSkin and ns.ForeverSkin.Refresh then ns.ForeverSkin.Refresh(bt) end
            end
            bt.ring:SetShown(not on)
            bt.disc:SetShown(on)
            bt.tick:SetShown(on)
            if on then
                bt.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(colorAcc[1], colorAcc[2], colorAcc[3], 1))
                bt.tick:SetVertexColor(1, 1, 1, 1)
            else
                bt.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            end
            bt.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
        end
        pop:ClearAllPoints()
        pop:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -4)
        pop:Show()
        if ns.ForeverSkin and ns.ForeverSkin.MenuOpen then ns.ForeverSkin.MenuOpen(btn, true) end
    end
    local colorEvent = CreateFrame("Frame")
    colorEvent:RegisterEvent("GLOBAL_MOUSE_DOWN")
    colorEvent:SetScript("OnEvent", function()
        if not (colorPop and colorPop:IsShown()) then return end
        if colorPop:IsMouseOver() then return end
        if colorTarget and colorTarget.btn and colorTarget.btn:IsMouseOver() then return end
        colorPop:Hide()
    end)
    local function submitAdd()
        local raw = addBox:GetText() or ""
        local id = tonumber(raw)
        if not id or id <= 0 or id ~= math.floor(id) then
            msg("请输入有效的物品 ID", true)
            return
        end
        local ok, why = A.AddScrollTagID(id)
        if not ok then
            if why == "exists" then msg("该物品已在列表中", true) else msg("无法添加这个物品 ID", true) end
            return
        end
        addBox:SetText("")
        addBox:ClearFocus()
        msg(string.format(H.T("已添加：%s（%s）"), ScrollAbbrName(id), tostring(id)))
        tabState = "custom"
        f:Refresh()
    end
    addBox:SetScript("OnTextChanged", function(self) addHint:SetShown((self:GetText() or "") == "") end)
    addBox:SetScript("OnEnterPressed", function() submitAdd() end)
    addBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    addBox:SetScript("OnEditFocusGained", function() addHint:Hide() end)
    addBox:SetScript("OnEditFocusLost", function(self) addHint:SetShown((self:GetText() or "") == "") end)

    local function MakeRow()
        local r = CreateFrame("Button", nil, child)
        local nativeSkin = ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()
        r:SetSize(ww - 24, 44)
        r:RegisterForClicks("LeftButtonUp")
        if ns.hui and ns.hui.HuiCardFX then ns.hui.HuiCardFX(r, 6, 2) end
        r.iconBox = CreateFrame("Frame", nil, r)
        r.iconBox:SetSize(32, 32)
        r.iconBox:SetPoint("LEFT", r, "LEFT", 12, 0)
        r.icon = r.iconBox:CreateTexture(nil, "ARTWORK")
        r.icon:SetAllPoints()
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(r.icon) end
        local offs = (ns.BagArrow and ns.BagArrow.SCROLL_OUTLINE_OFFSETS) or {}
        local tagOutlines = {}
        for i = 1, #offs do
            local g = r.iconBox:CreateFontString(nil, "OVERLAY")
            g:SetFont(FONT, 12, "")
            g:SetPoint("TOP", r.iconBox, "TOP", offs[i][1], -3 + offs[i][2])
            g:SetJustifyH("CENTER")
            g:SetWordWrap(false)
            g:SetDrawLayer("ARTWORK")
            g:SetText("")
            g:SetShown(false)
            tagOutlines[#tagOutlines + 1] = g
        end
        r.tag = r.iconBox:CreateFontString(nil, "OVERLAY")
        r.tag:SetFont(FONT, 12, "")
        r.tag:SetPoint("TOP", r.iconBox, "TOP", 0, -3)
        r.tag:SetJustifyH("CENTER")
        r.tag:SetWordWrap(false)
        r.tag:SetText("")
        r.tag:SetTextColor(_G.DF_NS.VisualComp.RGB(1, 1, 1))
        r.tag:SetShown(false)
        r.tagOutlines = tagOutlines
        r.SetPreview = function(text, colorName)
            text = H.T(text or "")
            colorName = colorName or "黑色"
            local c = (ns.BagArrow and ns.BagArrow.SCROLL_TAG_COLOR and ns.BagArrow.SCROLL_TAG_COLOR[colorName]) or { 1, 1, 1 }
            local on = text ~= ""
            if r.__pvText ~= text then
                r.__pvText = text
                r.tag:SetText(text)
                for i = 1, #tagOutlines do tagOutlines[i]:SetText(text) end
            end
            local colorKey = colorName .. ":" .. tostring(c[1]) .. "," .. tostring(c[2]) .. "," .. tostring(c[3])
            if r.__pvColor ~= colorKey then
                r.__pvColor = colorKey
                for i = 1, #tagOutlines do
                    tagOutlines[i]:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                end
            end
            if r.__pvOn ~= on then
                r.__pvOn = on
                r.tag:SetShown(on)
                for i = 1, #tagOutlines do tagOutlines[i]:SetShown(on) end
            end
        end
        r.name = H.fs(r, 14, C.txt)
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 52, -5)
        r.name:SetWidth(152)
        r.name:SetWordWrap(false)
        r.name:SetJustifyH("LEFT")
        r.sub = H.fs(r, 12, C.dim)
        r.sub:SetPoint("TOPLEFT", r, "TOPLEFT", 52, -25)
        r.sub:SetWidth(152)
        r.sub:SetWordWrap(false)
        r.sub:SetJustifyH("LEFT")
        r.delBtn = ns.CreateButton(r)
        r.delBtn:SetSize(44, nativeSkin and 28.7 or 27.3)
        r.delBtn:SetPoint("RIGHT", r, "RIGHT", -10, nativeSkin and -1.4 or 0)
        r.delBtn:SetText(H.T("删除"))
        local delFont = r.delBtn:GetFontString()
        if delFont then delFont:SetFont(FONT, 12, "") end
        r.edit = CreateFrame("EditBox", nil, r)
        r.edit:SetSize(54, nativeSkin and 21.5 or 26.5)
        r.edit:SetPoint("RIGHT", r.delBtn, "LEFT", -6, 0)
        r.edit:SetFont(FONT, 14, "")
        r.edit:SetAutoFocus(false)
        r.edit:SetMaxLetters(3)
        r.edit:SetTextInsets(4, 4, 0, 0)
        r.edit:SetJustifyH("CENTER")
        r.edit:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3]))
        r.edit:EnableMouse(true)
        if ns.hui and ns.hui.BuildRoundedBG then
            local _, editBorder = ns.hui.BuildRoundedBG(r.edit, 6, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", true, 1)
            if editBorder then
                for i = 1, #editBorder do
                    editBorder[i]:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x4A / 255, 0x52 / 255, 0x63 / 255))
                    editBorder[i]:SetAlpha(1)
                end
            end
        end
        if ns.ForeverSkin and ns.ForeverSkin.Register then ns.ForeverSkin.Register(r.edit, "search", { edit = r.edit }) end
        r.colorBtn = ns.CreateButton(r)
        r.colorBtn.__huiKeepTextColor = true
        r.colorBtn:SetSize(64, 26.5)
        r.colorBtn:SetPoint("RIGHT", r, "RIGHT", -102, 0)
        r.edit:ClearAllPoints()
        r.edit:SetPoint("RIGHT", r.colorBtn, "LEFT", -6, 0)
        local colorFont = r.colorBtn:GetFontString()
        if colorFont then colorFont:SetFont(FONT, 12, "") end
        if ns.ForeverSkin and ns.ForeverSkin.Dropdown then ns.ForeverSkin.Dropdown(r.colorBtn) end
        r.setColor = function(name)
            name = name or "黑色"
            local native = ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()
            local colorKey = tostring(name) .. (native and "|n" or "|s")
            if r.__colorKey == colorKey then return end
            r.__colorKey = colorKey
            r.colorName = name
            r.colorBtn:SetText(H.T(tostring(name)) .. (native and "" or " ▽"))
            local fs = r.colorBtn:GetFontString()
            if fs and not native then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3])) end
        end
        r.colorBtn:SetScript("OnClick", function()
            ping()
            ShowColorPop(r.colorBtn, r)
        end)
        r.enabled = CreateFrame("CheckButton", nil, r)
        r.enabled:SetSize(36, 20)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(r.enabled, 36, 20) end
        r.enabled:SetPoint("RIGHT", r, "RIGHT", -60, 0)
        r.enabled:SetScript("OnClick", function(self)
            ping()
            local id = r.id
            if not id then return end
            local on = self:GetChecked() and true or false
            if A.SetScrollTagEnabled(id, on) then
                r.enabledOn = on
                r.__sig = nil
                if r.SetPreview then r.SetPreview(on and (A.ScrollTagText(id) or "") or "", r.colorName or "黑色") end
                msg(on and "已启用" or "已关闭", false)
            else
                self:SetChecked(not on)
            end
        end)
        r.delBtn:SetScript("OnClick", function()
            ping()
            if A.RemoveScrollTagID(r.id) then
                msg(string.format(H.T("已删除：%s"), ScrollAbbrName(r.id)), false)
                f:Refresh()
            end
        end)
        r.edit:SetScript("OnTextChanged", function(eb)
            if eb.__sync then return end
            local id = eb.__rowID
            local txt = eb:GetText() or ""
            if not id then return end
            if txt == (A.ScrollTagText(id) or "") or txt == H.T(A.ScrollTagText(id) or "") then eb.__last = txt; return end
            local ok = A.SetScrollTagText(id, txt)
            if ok then
                eb.__last = txt
                r.__sig = nil
                if r.SetPreview then r.SetPreview(r.enabledOn and txt or "", r.colorName or "黑色") end
                msg("已保存", false)
                if ns.BagPreview then
                    if ns.BagPreview.setScrollTagText then pcall(ns.BagPreview.setScrollTagText, id, txt) end
                    if ns.BagPreview.paint then pcall(ns.BagPreview.paint) end
                end
            else
                eb.__sync = true
                eb:SetText(eb.__last or "")
                eb.__sync = false
                msg("缩写只能输入 1-2 个字", true)
            end
        end)
        r.edit:SetScript("OnEscapePressed", function(eb)
            eb.__sync = true
            eb:SetText(eb.__last or "")
            eb.__sync = false
            eb:ClearFocus()
        end)
        r.edit:SetScript("OnEnterPressed", function(eb) eb:ClearFocus() end)
        r:SetScript("OnEnter", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
            if self.id then ScrollAbbrTip(self, self.id) end
        end)
        r:SetScript("OnLeave", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
            if type(GameTooltip) == "table" and GameTooltip.Hide then pcall(GameTooltip.Hide, GameTooltip) end
        end)
        r:Hide()
        return r
    end

    local POOL_SIZE = 14
    local FRAME_BUDGET_MS = 0.35
    local jobs = {}
    local jobCursor = 1
    local pumpScriptInstalled = false
    local stats = { frames = 0, binds = 0, creates = 0, maxJobs = 0, lastRefreshMs = 0, maxRefreshMs = 0, lastPumpMs = 0, maxPumpMs = 0, lastCreateMs = 0, maxCreateMs = 0, lastBindMs = 0, maxBindMs = 0 }
    local function nowMs()
        if type(debugprofilestop) == "function" then return debugprofilestop() end
        if type(GetTime) == "function" then return (GetTime() or 0) * 1000 end
        return 0
    end
    local function rowSub(it)
        local sub = "物品 ID " .. tostring(it.id)
        if it.custom then sub = sub .. " · " .. H.T("自定义") end
        return sub
    end
    local function itemSig(it)
        return tostring(it.id) .. "\0" .. ScrollAbbrName(it.id) .. "\0" .. tostring(ScrollAbbrIcon(it.id)) .. "\0"
            .. rowSub(it) .. "\0" .. tostring(it.text or "") .. "\0" .. tostring(it.color or "黑色") .. "\0"
            .. (it.enabled ~= false and "1" or "0")
    end
    local function bindRow(r, idx, it, sig, slot)
        r.__idx = idx
        r.__sig = sig
        r.id = it.id
        r.name:SetText(ScrollAbbrName(it.id))
        r.icon:SetTexture(ScrollAbbrIcon(it.id))
        r.sub:SetText(rowSub(it))
        r.setColor(it.color or "黑色")
        r.enabledOn = it.enabled ~= false
        r.enabled:SetChecked(r.enabledOn)
        r.SetPreview(r.enabledOn and (it.text or "") or "", it.color or "黑色")
        r.edit.__rowID = it.id
        r.edit.__sync = true
        r.edit:SetText(H.T(it.text or ""))
        r.edit.__sync = false
        r.edit.__last = H.T(it.text or "")
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -(slot - 1) * ROW_H)
        stats.binds = stats.binds + 1
    end
    local function collectJobs()
        local list = currentList
        local total = #list
        local base = (pageIndex - 1) * pageSize
        local first = base + 1
        if first < 1 then first = 1 end
        local last = 0
        if total > 0 then
            last = base + pageSize
            if last > total then last = total end
            if first > total then first = total end
        end
        jobs = {}
        jobCursor = 1
        local keep = {}
        for idx = first, last do
            local slot = idx - base
            keep[slot] = true
            local it = list[idx]
            local sig = itemSig(it)
            local r = rows[slot]
            if not r or r.__idx ~= idx or r.__sig ~= sig then
                jobs[#jobs + 1] = { slot = slot, idx = idx, item = it, sig = sig }
            elseif not r.__shown then
                r:Show()
            end
        end
        for slot = 1, POOL_SIZE do
            local r = rows[slot]
            if r and not keep[slot] then r:Hide() end
        end
        for slot = 1, POOL_SIZE do
            if not rows[slot] then jobs[#jobs + 1] = { slot = slot, warm = true } end
        end
    end
    local function Pump(budget)
        local active = jobs
        local total = #active
        local started = nowMs()
        local didWork = false
        if pendingLayout then
            pendingLayout = false
            applyTabLayout()
            didWork = true
        end
        local done = 0
        local function overBudget()
            return budget and budget > 0 and (nowMs() - started) >= budget
        end
        if not (didWork and overBudget()) then
            while jobCursor <= total do
                if jobs ~= active then break end
                local job = active[jobCursor]
                jobCursor = jobCursor + 1
                local r = rows[job.slot]
                if job.warm then
                    if not r then
                        local createStarted = nowMs()
                        r = MakeRow()
                        local createSpent = nowMs() - createStarted
                        stats.lastCreateMs = createSpent
                        if createSpent > stats.maxCreateMs then stats.maxCreateMs = createSpent end
                        rows[job.slot] = r
                        stats.creates = stats.creates + 1
                    end
                else
                    if not r then
                        local createStarted = nowMs()
                        r = MakeRow()
                        local createSpent = nowMs() - createStarted
                        stats.lastCreateMs = createSpent
                        if createSpent > stats.maxCreateMs then stats.maxCreateMs = createSpent end
                        rows[job.slot] = r
                        stats.creates = stats.creates + 1
                    end
                    local bindStarted = nowMs()
                    bindRow(r, job.idx, job.item, job.sig, job.slot)
                    local bindSpent = nowMs() - bindStarted
                    stats.lastBindMs = bindSpent
                    if bindSpent > stats.maxBindMs then stats.maxBindMs = bindSpent end
                    r:Show()
                end
                done = done + 1
                if overBudget() then break end
            end
        end
        if didWork or done > 0 then
            stats.frames = stats.frames + 1
            if done > stats.maxJobs then stats.maxJobs = done end
        end
        local pumpSpent = nowMs() - started
        stats.lastPumpMs = pumpSpent
        if pumpSpent > stats.maxPumpMs then stats.maxPumpMs = pumpSpent end
        if jobs ~= active then return #jobs > 0 or pendingLayout end
        local more = jobCursor <= total or pendingLayout
        if not more then
            jobs = {}
            jobCursor = 1
        end
        return more
    end
    local function OnPumpUpdate()
        if not Pump(FRAME_BUDGET_MS) then
            pumpScriptInstalled = false
            f:SetScript("OnUpdate", nil)
        end
    end
    local function FlushPump()
        Pump(0)
        if pumpScriptInstalled then
            pumpScriptInstalled = false
            f:SetScript("OnUpdate", nil)
        end
    end
    local function KickPump()
        if type(debugprofilestop) ~= "function" then
            FlushPump()
            return
        end
        if not pumpScriptInstalled then
            pumpScriptInstalled = true
            f:SetScript("OnUpdate", OnPumpUpdate)
        end
    end
    local function RefreshVisible()
        if f then f.__dirty = false end
        collectJobs()
        KickPump()
    end
    local function goPageTo(n)
        n = tonumber(n) or pageIndex
        if n < 1 then n = 1 end
        if n > totalPages then n = totalPages end
        if n == pageIndex then return false end
        pageIndex = n
        f.page = pageIndex
        updatePager()
        collectJobs()
        KickPump()
        return true
    end
    goPage = function(delta)
        return goPageTo(pageIndex + delta)
    end
    local function ScrollToIndex(_, idx)
        idx = tonumber(idx) or 1
        if idx < 1 then idx = 1 end
        local total = #currentList
        if total > 0 and idx > total then idx = total end
        return goPageTo(math.floor((idx - 1) / pageSize) + 1)
    end
    local function RowAt(_, idx)
        idx = tonumber(idx)
        if not idx or idx < 1 then return nil end
        local base = (pageIndex - 1) * pageSize
        local slot = idx - base
        if slot < 1 or slot > POOL_SIZE then return nil end
        local r = rows[slot]
        if r and r.__shown and r.__idx == idx then return r end
        return nil
    end
    local function RefreshRows()
        local refreshStarted = nowMs()
        if f.__layoutKey ~= tabState then
            f.__layoutKey = tabState
            listH = targetLayout().h
            pendingLayout = true
        end
        local viewKey = tabState .. "|" .. tostring(categoryArg())
        if f.__viewKey ~= viewKey then
            f.__viewKey = viewKey
            pageIndex = 1
        end
        currentList = A.ScrollTagList and A.ScrollTagList(tabState, categoryArg()) or {}
        f.items = currentList
        f.total = #currentList
        pageSize = math.max(1, math.floor(listH / ROW_H))
        totalPages = math.max(1, math.ceil(f.total / pageSize))
        if pageIndex < 1 then pageIndex = 1 elseif pageIndex > totalPages then pageIndex = totalPages end
        f.page = pageIndex
        f.pages = totalPages
        f.pageSize = pageSize
        child:SetHeight(listH)
        f.tabState = tabState
        if paintedTab ~= tabState then
            paintedTab = tabState
            paintTabs()
        end
        if paintedPotionCat ~= potionCat then
            paintedPotionCat = potionCat
            paintCats()
        end
        if paintedScrollCat ~= scrollCat then
            paintedScrollCat = scrollCat
            paintScrollCats()
        end
        if tabState == "custom" then
            empty:SetText(H.T("还没有自定义缩写，在上方输入物品 ID 回车添加"))
        elseif tabState == "potion" then
            empty:SetText(H.T("这个分类下暂无药剂"))
        else
            empty:SetText(H.T("暂无"))
        end
        empty:SetShown(#currentList == 0)
        updatePager()
        collectJobs()
        KickPump()
        local refreshSpent = nowMs() - refreshStarted
        stats.lastRefreshMs = refreshSpent
        if refreshSpent > stats.maxRefreshMs then stats.maxRefreshMs = refreshSpent end
        f.__dirty = false
        f.__primed = true
    end
    if ns.ForeverSkin and ns.ForeverSkin.OnChange then
        ns.ForeverSkin.OnChange(function()
            paintTabs()
            paintCats()
            paintScrollCats()
            for i = 1, #rows do
                local rr = rows[i]
                if rr.setColor then rr.setColor(rr.colorName or "黑色") end
                if rr.edit then rr.edit:SetSize(54, (ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()) and 21.5 or 26.5) end
                if rr.delBtn then
                    local nn = ns.ForeverSkin and ns.ForeverSkin.IsActive and ns.ForeverSkin.IsActive()
                    rr.delBtn:SetSize(44, nn and 28.7 or 27.3)
                    rr.delBtn:SetPoint("RIGHT", rr, "RIGHT", -10, nn and -1.4 or 0)
                end
            end
        end)
    end
    local bagBus = _G.DF_NS and _G.DF_NS.BagBus
    local itemDataScheduled = false
    local function OnItemData()
        if f then f.__dirty = true end
        if itemDataScheduled then return end
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            itemDataScheduled = true
            C_Timer.After(0.05, function()
                itemDataScheduled = false
                if f and f:IsShown() then RefreshVisible() end
            end)
        elseif f and f:IsShown() then
            RefreshVisible()
        end
    end
    if bagBus and type(bagBus.OnItemData) == "function" then
        bagBus.OnItemData("SettingsUI.scrollAbbr", function() if f and f.OnItemData then f:OnItemData() end end)
    else
        f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
        f:SetScript("OnEvent", function(self) if self:IsShown() and self.OnItemData then self:OnItemData() end end)
    end
    f:SetScript("OnShow", function(self)
        if self.__skipOnShow then
            self.__skipOnShow = false
            return
        end
        self:Refresh()
    end)
    f.Refresh = RefreshRows
    f.RefreshView = RefreshVisible
    f.OnItemData = OnItemData
    f.ScrollToIndex = ScrollToIndex
    f.RowAt = RowAt
    f.SetPage = goPageTo
    f.GetPage = function() return pageIndex end
    f.GetPages = function() return totalPages end
    f.GetScroll = function() return 0 end
    f.Flush = FlushPump
    f.rows = rows
    f.stats = stats
    f.items = currentList
    f.total = 0
    f.__dirty = true
    f.__primed = false
    f.page = pageIndex
    f.pages = totalPages
    f.pageSize = pageSize
    f.addBox = addBox
    f.addHint = addHint
    f.title = title
    f.logo = logo
    f.close = close
    f.header = header
    f.list = rows
    f.scroll = sf
    f.child = child
    f.addMsg = addMsg
    f.empty = empty
    ns.RegisterSpecialFrame("DungeonsForeverScrollAbbrFrame")
    f:Hide()
    return f
end

function H.OpenScrollAbbr()
    if not (ns.BagArrow and ns.BagArrow.ScrollTagList) then return end
    if not scrollAbbrWin then scrollAbbrWin = H.BuildScrollAbbr() end
    if scrollAbbrWin:IsShown() then
        scrollAbbrWin:Refresh()
    else
        scrollAbbrWin.__skipOnShow = true
        scrollAbbrWin:Show()
        scrollAbbrWin.__skipOnShow = false
        if not scrollAbbrWin.__primed then
            scrollAbbrWin:Refresh()
        elseif scrollAbbrWin.__dirty then
            if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
                C_Timer.After(0, function()
                    if scrollAbbrWin and scrollAbbrWin:IsShown() and scrollAbbrWin.__dirty then
                        scrollAbbrWin:RefreshView()
                    end
                end)
            else
                scrollAbbrWin:RefreshView()
            end
        end
    end
end

local function PrewarmScrollAbbr()
    if scrollAbbrWin then return end
    if not (ns.BagArrow and ns.BagArrow.ScrollTagList) then return end
    local ok, f = pcall(H.BuildScrollAbbr)
    if not ok or not f then return end
    scrollAbbrWin = f
    pcall(function()
        f:Refresh()
        f:Flush()
        for k in pairs(f.stats) do f.stats[k] = 0 end
    end)
end

local function WarmScrollAbbr()
    if not scrollAbbrWin or scrollAbbrWin:IsShown() then return end
    pcall(function()
        scrollAbbrWin.__skipOnShow = true
        scrollAbbrWin:Show()
        scrollAbbrWin.__skipOnShow = false
        scrollAbbrWin:Hide()
    end)
    if scrollAbbrWin:IsShown() then scrollAbbrWin:Hide() end
end

local prewarmFrame = CreateFrame("Frame")
prewarmFrame:RegisterEvent("PLAYER_LOGIN")
prewarmFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
prewarmFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        PrewarmScrollAbbr()
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(0.5, WarmScrollAbbr)
        else
            WarmScrollAbbr()
        end
    end
end)

SW.PrewarmScrollAbbr = PrewarmScrollAbbr
SW.OpenScrollAbbr = H.OpenScrollAbbr
ns.ScrollAbbrUI = { Open = function() return H.OpenScrollAbbr() end, Frame = function() return scrollAbbrWin end }

P.enhanceBook = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.52)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL, paint
    if not H.indexing then
        yL, paint = H.enhBookPreview(body, 0, -2, leftW)
    else
        yL = -2 - 600
    end
    if not paint then paint = function() end end
    pageFrame.__enhPaint = paint
    local rows = {
        { kind = "toggle", label = "技能页增强", help = "多出「职业技能」「训练师」两个页签", tag = ENH_NOW,
          get = function() return ns.SpellEnhOn and ns.SpellEnhOn() end,
          set = function(v) if ns.SetSpellEnh then ns.SetSpellEnh(v) end; paint() end },
        { kind = "toggle", label = "天赋页增强", help = "多出「天赋模拟」页与节点点亮序号", tag = ENH_RELOAD,
          get = function() return ns.TalentEnhOn and ns.TalentEnhOn() end,
          set = function(v) if ns.SetTalentEnh then ns.SetTalentEnh(v) end; paint() end },
    }
    local y = H.section(body, -2, rightW, { title = "职业界面", single = true, rows = rows }, xr)
    return -math.min(yL, y)
end

P.enhanceLegacy = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.52)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL, paint
    if not H.indexing then
        yL, paint = H.enhLegacyPreview(body, 0, -2, leftW)
    else
        yL = -2 - 560
    end
    if not paint then paint = function() end end
    pageFrame.__enhPaint = paint
    local rows = {
        { kind = "toggle", label = "传承点增强", help = "多出推荐卡、推荐节点与推荐方案条", tag = ENH_RELOAD,
          get = function() return ns.LegacyEnhOn and ns.LegacyEnhOn() end,
          set = function(v) if ns.SetLegacyEnh then ns.SetLegacyEnh(v) end; paint() end },
    }
    local y = H.section(body, -2, rightW, { title = "传承界面", single = true, rows = rows }, xr)
    return -math.min(yL, y)
end

P.mapsWorld = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.52)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL, paint
    if not H.indexing then
        yL, paint = H.enhMapPreview(body, 0, -2, leftW)
    else
        yL = -2 - 450
    end
    if not paint then paint = function() end end
    pageFrame.__enhPaint = paint
    local function qc()
        local c = H.dg().mapQuestPinsCfg
        if type(c) ~= "table" then c = {}; H.dg().mapQuestPinsCfg = c end
        if type(c.scope) ~= "table" then c.scope = {} end
        return c
    end
    local function questOn() return H.dg().mapQuestPins ~= false end
    local function qSync()
        local M2 = ns.MapModule
        if M2 and M2.SyncWorldQuestPins then pcall(M2.SyncWorldQuestPins) end
    end
    local function setQuestOn(v)
        H.dg().mapQuestPins = v and true or false
        local M2 = ns.MapModule
        if M2 then
            if M2.SyncPins then pcall(M2.SyncPins) end
            if M2.SyncWorldQuestPins then pcall(M2.SyncWorldQuestPins) end
        end
        if ns.MapWorldModule and ns.MapWorldModule.RefreshPins then pcall(ns.MapWorldModule.RefreshPins) end
        if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
        if ns.SyncQuestPinIcon then pcall(ns.SyncQuestPinIcon) end
        paint()
    end
    local function allPinsOn()
        local M2 = ns.MapModule
        if M2 and M2.PinsHidden then return not M2.PinsHidden() end
        return H.dg().mapPinsHidden ~= true
    end
    local function setAllPinsOn(v)
        local M2 = ns.MapModule
        if M2 and M2.SetPinsHidden then
            pcall(M2.SetPinsHidden, not v)
        else
            H.dg().mapPinsHidden = (not v) and true or nil
            if M2 then
                if M2.SyncPins then pcall(M2.SyncPins) end
                if M2.SyncWorldQuestPins then pcall(M2.SyncWorldQuestPins) end
            end
            if ns.MapWorldModule and ns.MapWorldModule.ResetPins then pcall(ns.MapWorldModule.ResetPins) end
            if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
        end
        if ns.MapWorldModule and ns.MapWorldModule.SyncPinLogo then pcall(ns.MapWorldModule.SyncPinLogo) end
        paint()
    end
    local function bookPinsOn()
        return (ns.ExplorePinsOn and ns.ExplorePinsOn()) and true or false
    end
    local function setBookPins(v)
        if ns.ExploreSetPins then pcall(ns.ExploreSetPins, v) end
        if ns.ExploreMapRefresh then pcall(ns.ExploreMapRefresh) end
        paint()
    end
    local rows = {
        { kind = "toggle", label = "启用世界地图图钉", help = "关闭后，世界地图上不显示任何图钉", tag = ENH_NOW, get = allPinsOn, set = setAllPinsOn },
        { kind = "toggle", label = "启用副本入口图钉", help = "世界地图上标出各副本入口", tag = ENH_NOW,
          get = function() return ns.MapEntryOn and ns.MapEntryOn() end,
          set = function(v) if ns.SetMapEntry then ns.SetMapEntry(v) end; paint() end },
        { kind = "stepper", label = "入口大小", help = "世界地图上的入口图钉大小", tag = ENH_NOW, min = 12, max = 48, step = 2,
          get = function() return ns.MapEntrySize and ns.MapEntrySize() or 22 end,
          set = function(v) if ns.SetMapEntrySize then ns.SetMapEntrySize(v) end; paint() end },
        { kind = "toggle", label = "启用任务图钉", help = "关闭后，副本地图与大地图上的任务图钉不再显示（下面设置保留，重新打开即恢复）", get = questOn, set = setQuestOn },
        { kind = "toggle", label = "启用40本书图钉", help = "世界地图上标出尚未收集的 40 本书（与探索页的「图钉」按钮同一个开关）", tag = ENH_NOW, get = bookPinsOn, set = setBookPins },
    }
    local y = H.section(body, -2, rightW, { title = "世界地图", single = true, rows = rows }, xr)
    y = H.section(body, y, rightW, { title = "显示", single = true, rows = {
        { kind = "stepper", label = "图钉大小", min = 12, max = 48, step = 2, get = function() return qc().size or 18 end,
          set = function(v) qc().size = v; qSync(); paint() end },
        { kind = "toggle", label = "世界地图显示", get = function() return qc().world == true end,
          set = function(v) qc().world = v; qSync(); paint() end },
        { kind = "select", label = "地图图钉层级", options = { { "above", "Questie 之上" }, { "below", "Questie 之下" } }, get = function() return qc().layer or "above" end,
          set = function(v)
              local M2 = ns.MapModule
              if M2 and M2.SetPinsLayer then pcall(M2.SetPinsLayer, v) else qc().layer = v; qSync() end
              paint()
          end },
    } }, xr)
    y = H.section(body, y, rightW, { title = "显示范围", single = true, rows = {
        { kind = "toggle", label = "不显示无法接取的任务", get = function() return qc().scope.take ~= false end,
          set = function(v)
              qc().scope.take = v
              qSync()
              local du = ns.DungeonUI
              if du and type(du.RenderDungeonQuests) == "function" then pcall(du.RenderDungeonQuests, du) end
              paint()
          end },
        { kind = "toggle", label = "按等级能接的", get = function() return qc().scope.lv ~= false end, set = function(v) qc().scope.lv = v; qSync(); paint() end },
        { kind = "toggle", label = "当前推荐副本", get = function() return qc().scope.reco ~= false end, set = function(v) qc().scope.reco = v; qSync(); paint() end },
        { kind = "toggle", label = "可进入的副本", get = function() return qc().scope.enter ~= false end, set = function(v) qc().scope.enter = v; qSync(); paint() end },
        { kind = "toggle", label = "全部任务", get = function() return qc().scope.all == true end, set = function(v) qc().scope.all = v; qSync(); paint() end },
        { kind = "toggle", label = "任务难度灰色不显示", get = function() return qc().scope.grey ~= false end, set = function(v) qc().scope.grey = v; qSync(); paint() end },
    } }, xr)
    return -math.min(yL, y)
end
P.enhanceAH = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.52)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL, paint
    if not H.indexing then
        yL, paint = H.enhAHPreview(body, 0, -2, leftW)
    else
        yL = -2 - 715
    end
    if not paint then paint = function() end end
    pageFrame.__enhPaint = paint
    local rows = {
        { kind = "toggle", label = "拍卖行扫描", help = "拍卖行窗口显示「扫描行情」按钮", tag = ENH_NOW,
          get = function() return ns.AHScanOn and ns.AHScanOn() end,
          set = function(v) if ns.SetAHScan then ns.SetAHScan(v) end; paint() end },
        { kind = "toggle", label = "专业页·价格卡", help = "专业窗口左下角显示价格卡", tag = ENH_NOW,
          get = function() return ns.TradePriceOn and ns.TradePriceOn() end,
          set = function(v) if ns.SetTradePrice then ns.SetTradePrice(v) end; paint() end },
        { kind = "toggle", label = "专业页·材料单价", help = "材料行右侧显示 数量×单价=总价", tag = ENH_NOW,
          get = function() return ns.TradeMatPriceOn and ns.TradeMatPriceOn() end,
          set = function(v) if ns.SetTradeMatPrice then ns.SetTradeMatPrice(v) end; paint() end },
        { kind = "toggle", label = "专业页·制作耗时", help = "制造按钮下方显示可造数量与总耗时", tag = ENH_NOW,
          get = function() return ns.CraftTimeOn and ns.CraftTimeOn() end,
          set = function(v) if ns.SetCraftTime then ns.SetCraftTime(v) end; paint() end },
    }
    local y = H.section(body, -2, rightW, { title = "拍卖行与专业界面", single = true, rows = rows }, xr)
    return -math.min(yL, y)
end

P.enhanceBag = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.46)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL, paint
    if not H.indexing then
        yL, paint = H.enhBagPreview(body, 0, -2, leftW)
    else
        yL = -2 - 236
    end
    if not paint then paint = function() end end
    pageFrame.__enhPaint = paint
    local function yuiBagOn()
        local A = ns.BagArrow
        if type(A) ~= "table" or type(A.YuiBagOn) ~= "function" then return false end
        local ok, v = pcall(A.YuiBagOn)
        return ok and v == true
    end
    local function yuiRowOn()
        local A = ns.BagArrow
        if type(A) ~= "table" or type(A.On) ~= "function" then return false end
        local ok, v = pcall(A.On)
        return ok and v == true and yuiBagOn()
    end
    local function coinTypeText()
        local A = ns.BagArrow
        local total = A and type(A.COIN_TYPES) == "table" and #A.COIN_TYPES or 0
        local n = A and A.CoinTypeCount and A.CoinTypeCount() or 0
        if n <= 0 then return "未选择" end
        if total > 0 and n >= total then return "全部类型" end
        return string.format(H.T("已选 %d 类"), n)
    end
    local SCOPE_OPTIONS = {
        { "spec", "当前天赋" },
        { "all", "任一专精" },
        { "manual", "跟随选择" },
    }
    local function scopeText()
        local s = (ns.BagArrow and ns.BagArrow.Scope and ns.BagArrow.Scope()) or "spec"
        for i = 1, #SCOPE_OPTIONS do
            if SCOPE_OPTIONS[i][1] == s then return SCOPE_OPTIONS[i][2] end
        end
        return SCOPE_OPTIONS[1][2]
    end
    local choiceAcc = (ns.hui and ns.hui.ACCENT) or { 0x46 / 255, 0xbf / 255, 0x72 / 255 }
    local function paintChoiceRows(rows, options, conf)
        for i = 1, #rows do
            local row, key = rows[i], options[i][1]
            local on = (conf.isChecked and conf.isChecked(key)) and true or false
            if row.__dfLook then
                row.__dfLook.checked = on
                if ns.ForeverSkin and ns.ForeverSkin.Refresh then ns.ForeverSkin.Refresh(row) end
            end
            row.ring:SetShown(not on)
            row.disc:SetShown(on)
            row.tick:SetShown(on)
            if on then
                row.disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(choiceAcc[1], choiceAcc[2], choiceAcc[3], 1))
                row.tick:SetVertexColor(1, 1, 1, 1)
            else
                row.ring:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.42, 0.41, 0.38, 0.9))
            end
            row.label:SetTextColor(_G.DF_NS.VisualComp.RGB(0.95, 0.96, 0.98))
        end
    end
    local function buildNativeChoicePop(owner, options, conf)
        local popW = tonumber(conf.width) or 132
        local pop = CreateFrame("Frame", nil, pageFrame, "BackdropTemplate")
        pop:SetSize(popW, 8 + #options * 26 + 15)
        pop:SetFrameStrata(pageFrame:GetFrameStrata())
        pop:SetFrameLevel(pageFrame:GetFrameLevel() + 40)
        pop:EnableMouse(true)
        pop:Hide()
        local fill, border, covers
        if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
            fill, border, covers = ns.hui.BuildRoundedBG(pop, 6, ns.hui.layer.L3, "both", true, 1)
        else
            pop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
            pop:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.04, 0.04, 0.04, 0.98))
            pop:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(0.40, 0.31, 0.17, 1))
        end
        if fill and ns.ForeverSkin and ns.ForeverSkin.Menu then ns.ForeverSkin.Menu(pop, { fill, border, covers }) end
        local rows = {}
        for i = 1, #options do
            local def = options[i]
            local key, label = def[1], def[2]
            local row = CreateFrame("Button", nil, pop)
            row:SetSize(popW - 14, 26)
            row:SetPoint("TOPLEFT", pop, "TOPLEFT", 7, -8 - (i - 1) * 26)
            row.__choiceKey = key
            row.hl = row:CreateTexture(nil, "BACKGROUND")
            row.hl:SetAllPoints()
            row.hl:SetColorTexture(0, 0, 0, 0)
            row.gold = row:CreateTexture(nil, "BACKGROUND", nil, 7)
            row.gold:SetAllPoints()
            row.gold:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            row.gold:SetBlendMode("ADD")
            row.gold:Hide()
            local box = CreateFrame("Frame", nil, row)
            box:SetSize(18, 18)
            box:SetPoint("LEFT", row, "LEFT", 4, 0)
            row.ring = box:CreateTexture(nil, "ARTWORK")
            row.ring:SetAllPoints()
            row.ring:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckRing")
            row.disc = box:CreateTexture(nil, "ARTWORK")
            row.disc:SetAllPoints()
            row.disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
            row.tick = box:CreateTexture(nil, "OVERLAY")
            row.tick:SetAllPoints()
            row.tick:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckMark")
            row.label = row:CreateFontString(nil, "OVERLAY")
            row.label:SetFont(FONT, 14, "")
            row.label:SetPoint("LEFT", box, "RIGHT", 7, 0)
            row.label:SetJustifyH("LEFT")
            row.label:SetText(H.T(label))
            row:SetScript("OnEnter", function()
                if not (ns.ForeverSkin and ns.ForeverSkin.IsActive()) then
                    row.hl:SetColorTexture(_G.DF_NS.VisualComp.RGB(choiceAcc[1], choiceAcc[2], choiceAcc[3], 0.16))
                end
            end)
            row:SetScript("OnLeave", function()
                row.gold:Hide()
                row.hl:SetColorTexture(0, 0, 0, 0)
            end)
            row:SetScript("OnHide", function()
                row.gold:Hide()
                row.hl:SetColorTexture(0, 0, 0, 0)
            end)
            if ns.ForeverSkin and ns.ForeverSkin.MenuRow then ns.ForeverSkin.MenuRow(row, row.hl, row.label) end
            row:HookScript("OnEnter", function()
                if ns.ForeverSkin and ns.ForeverSkin.IsActive() then
                    local look = row.__dfLook
                    if look then
                        look.over = false
                        if look.art and look.art.hot then look.art.hot:Hide() end
                    end
                    row.gold:Show()
                end
            end)
            row:SetScript("OnClick", function()
                if conf.multi then
                    local on = not ((conf.isChecked and conf.isChecked(key)) and true or false)
                    if conf.onToggle then conf.onToggle(key, on) end
                    paintChoiceRows(rows, options, conf)
                else
                    if conf.onPick then conf.onPick(key) end
                    pop:Hide()
                end
            end)
            rows[i] = row
        end
        pop:SetScript("OnHide", function()
            if ns.ForeverSkin and ns.ForeverSkin.MenuOpen then ns.ForeverSkin.MenuOpen(owner, false) end
            for i = 1, #rows do
                rows[i].gold:Hide()
                rows[i].hl:SetColorTexture(0, 0, 0, 0)
            end
        end)
        local ev = CreateFrame("Frame")
        ev:RegisterEvent("GLOBAL_MOUSE_DOWN")
        ev:SetScript("OnEvent", function()
            if not pop:IsShown() then return end
            if pop:IsMouseOver() then return end
            if owner:IsMouseOver() then return end
            pop:Hide()
        end)
        owner.__choicePop = pop
        owner.__choiceRows = rows
        return pop, rows
    end
    local function openChoicePop(owner, options, conf)
        local pop, rows = owner.__choicePop, owner.__choiceRows
        if not pop then pop, rows = buildNativeChoicePop(owner, options, conf) end
        if pop:IsShown() then pop:Hide(); return end
        paintChoiceRows(rows, options, conf)
        pop:ClearAllPoints()
        pop:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -4)
        pop:Show()
        if ns.ForeverSkin and ns.ForeverSkin.MenuOpen then ns.ForeverSkin.MenuOpen(owner, true) end
    end
    local yuiRow = yuiRowOn()
    local rows = {
        { kind = "toggle", label = "背包提升箭头", help = "背包 / 银行物品图标显示提升箭头", tag = ENH_NOW,
          sideWidth = 98,
          sideButton = function(r, cb)
              local bt = ns.CreateButton(r)
              bt:SetSize(98, 22)
              bt:SetPoint("RIGHT", cb, "LEFT", -6, 0)
              local bfs = bt:GetFontString()
              if bfs then bfs:SetFont(FONT, 12, "") end
              if ns.ForeverSkin and ns.ForeverSkin.Dropdown and not (H.building and H.building.capture) then ns.ForeverSkin.Dropdown(bt) end
              local function paintScope()
                  local fs = bt:GetFontString()
                  if fs then fs:SetText(H.T(scopeText())) end
              end
              paintScope()
              local scopeConf = {
                  width = 132,
                  multi = false,
                  isChecked = function(key)
                      local s = (ns.BagArrow and ns.BagArrow.Scope and ns.BagArrow.Scope()) or "spec"
                      return s == key
                  end,
                  onPick = function(key)
                      local A = ns.BagArrow
                      if A and A.SetScope then A.SetScope(key) end
                      paintScope()
                      paint()
                  end,
              }
              bt:SetScript("OnClick", function()
                  ping()
                  openChoicePop(bt, SCOPE_OPTIONS, scopeConf)
              end)
              r.__scopeButton = bt
              return bt
          end,
          get = function() return ns.BagArrow and ns.BagArrow.On and ns.BagArrow.On() end,
          set = function(v)
              if ns.BagArrow and ns.BagArrow.SetOn then ns.BagArrow.SetOn(v) end
              paint()
              if H.indexReady and not H.indexBuilding then
                  H.index = {}
                  H.indexReady = false
              end
              if H.rebuildCurrentTab and C_Timer and C_Timer.After then
                  C_Timer.After(0, function()
                      if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end
                  end)
              end
          end },
    }
    if yuiRow then
        rows[#rows + 1] = { kind = "toggle", label = "YUI 背包升级箭头", help = "开启后 YUI 背包的升级箭头改用本插件的提升判定显示", tag = ENH_NOW,
          reserveExtra = 104,
          get = function() return ns.BagArrow and ns.BagArrow.YuiOn and ns.BagArrow.YuiOn() end,
          set = function(v) if ns.BagArrow and ns.BagArrow.SetYui then ns.BagArrow.SetYui(v) end; paint() end }
    end
    rows[#rows + 1] = { kind = "toggle", label = "推荐卖商人金币图标", help = "提示框提示「推荐直接卖商人」时，在背包物品图标左上角显示金币", tag = ENH_NOW,
      sideWidth = 98,
      sideButton = function(r, cb)
          local bt = ns.CreateButton(r)
          bt:SetSize(98, 22)
          bt:SetPoint("RIGHT", cb, "LEFT", -6, 0)
          local bfs = bt:GetFontString()
          if bfs then bfs:SetFont(FONT, 12, "") end
          if ns.ForeverSkin and ns.ForeverSkin.Dropdown and not (H.building and H.building.capture) then ns.ForeverSkin.Dropdown(bt) end
          local function paintLook()
              local fs = bt:GetFontString()
              if fs then fs:SetText(H.T(coinTypeText())) end
          end
          paintLook()
          local coinConf = {
              width = 132,
              multi = true,
              isChecked = function(key)
                  local A = ns.BagArrow
                  return (A and A.CoinTypeOn and A.CoinTypeOn(key)) and true or false
              end,
              onToggle = function(key, on)
                  local A = ns.BagArrow
                  if A and A.SetCoinType then A.SetCoinType(key, on) end
                  paintLook()
              end,
          }
          bt:SetScript("OnClick", function()
              ping()
              local A = ns.BagArrow
              if not (A and type(A.COIN_TYPES) == "table") then return end
              openChoicePop(bt, A.COIN_TYPES, coinConf)
          end)
          r.__coinTypeButton = bt
          return bt
      end,
      get = function() return ns.BagArrow and ns.BagArrow.CoinOn and ns.BagArrow.CoinOn() end,
      set = function(v) if ns.BagArrow and ns.BagArrow.SetCoin then ns.BagArrow.SetCoin(v) end; paint() end }
    rows[#rows + 1] = { kind = "toggle", label = "物品缩写", help = "在背包的物品图标内上方居中显示缩写文字", tag = ENH_NOW,
      sideWidth = 98,
      sideButton = function(r, cb)
          local bt = ns.CreateButton(r)
          bt:SetSize(98, 22)
          bt:SetPoint("RIGHT", cb, "LEFT", -6, 0)
          bt:SetText(H.T("自定义缩写"))
          local bfs = bt:GetFontString()
          if bfs then bfs:SetFont(FONT, 12, "") end
          if Skin and not (H.building and H.building.capture) then Skin.Register(bt, "action", { size = 12 }) end
          bt:SetScript("OnClick", function()
              ping()
              if H.OpenScrollAbbr then H.OpenScrollAbbr() end
          end)
          r.__customAbbrButton = bt
          return bt
      end,
      get = function() return ns.BagArrow and ns.BagArrow.ScrollTagOn and ns.BagArrow.ScrollTagOn() end,
      set = function(v) if ns.BagArrow and ns.BagArrow.SetScrollTag then ns.BagArrow.SetScrollTag(v) end; paint() end }
    local y = H.section(body, -2, rightW, { title = "背包界面", single = true, rows = rows }, xr)
    if not H.indexing and pageFrame and type(pageFrame.SetScript) == "function" then
        local shownRow = yuiRow
        local acc, pending = 0, false
        pageFrame:SetScript("OnUpdate", function(_, elapsed)
            if pending then return end
            acc = acc + (elapsed or 0)
            if acc < 0.5 then return end
            acc = 0
            local now = yuiRowOn()
            if now == shownRow then return end
            if C_Timer and C_Timer.After then
                pending = true
                C_Timer.After(0, function()
                    pending = false
                    if SW.curKey == "enhance" and (SW.currentTab or 1) == 4 and H.rebuildCurrentTab then
                        pcall(H.rebuildCurrentTab)
                    end
                end)
            else
                shownRow = now
            end
        end)
    end
    return -math.min(yL, y)
end

P.tooltipProf = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 12360, 14526 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("src", "专业来源", pageFrame),
        H.tipToggle("matPrice", "配方·材料 价格", pageFrame),
        H.tipToggle("prodPrice", "产物·材料 价格", pageFrame),
        H.tipToggle("prodOwnOnly", "只显示已学专业", pageFrame),
        H.tipToggle("disenchant", "分解预测", pageFrame),
        H.tipToggle("disenchantEnchOnly", "仅学会附魔专业时显示", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "专业", rows = rows, single = true }, xr)
    return -math.min(yL, y)
end

P.tooltipGear = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 276072 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("ilvl", "物品等级", pageFrame),
        H.tipToggle("wish", "心愿标记", pageFrame),
        H.tipToggle("src", "掉落来源", pageFrame),
        H.tipToggle("vendorRec", "推荐直接卖商人", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "装备", rows = rows, single = true }, xr)
    local bisRows = {
        H.tipToggle("bis", "BIS 推荐", pageFrame),
        H.tipToggle("bisAllClass", "显示全职业", pageFrame),
        H.tipToggle("bisScore", "装备评分", pageFrame),
        H.tipToggle("bisScoreCurSpec", "仅显示当前专精评分", pageFrame),
        H.tipToggle("bisScoreUsable", "只显示可穿装备的评分", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "BIS 推荐", rows = bisRows, single = true }, xr)
    return -math.min(yL, y)
end

P.tooltipCrate = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 248683, 264038 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("price", "板条箱·工匠文书 价格", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "板条箱 · 工匠文书", rows = rows, single = true }, xr)
    return -math.min(yL, y)
end

P.tooltipOther = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 9240, 17191 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("need", "材料用处", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "其他", rows = rows, single = true }, xr)
    return -math.min(yL, y)
end

P.tooltipQuest = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 6181, 12219 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("quest", "来源任务", pageFrame),
        H.tipToggle("questStatus", "任务完成状态", pageFrame),
        H.tipToggle("questClassFilter", "只显示本职业可接任务", pageFrame),
        H.tipToggle("questFactionFilter", "只显示本阵营任务", pageFrame),
        H.tipToggle("questMat", "显示材料相关任务", pageFrame),
        H.tipToggle("questPotion", "显示药水相关任务", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "任务", rows = rows, single = true }, xr)
    return -math.min(yL, y)
end

P.tooltipAH = function(body, w)
    local pageFrame = body.__page or body
    local leftW = math.floor(w * 0.56)
    local rightW = w - leftW - 8
    local xr = leftW + 8
    local yL = H.previewArea(body, 0, -2, leftW, { 7078, 12359 }, pageFrame, TIP_PREVIEW_H)
    local y = -2
    y = H.tipShared(body, pageFrame, y, rightW, xr)
    local rows = {
        H.tipToggle("ahPrice", "拍卖行价格行", pageFrame),
        H.tipToggle("ahFiltered", "使用过滤后的价格", pageFrame),
        H.tipToggle("ahQty", "挂单数量", pageFrame),
        H.tipToggle("ahScanTime", "上次扫描时间", pageFrame),
        H.tipToggle("vendorPrice", "商人卖价", pageFrame),
    }
    y = H.section(body, y, rightW, { title = "拍卖行", rows = rows, single = true }, xr)
    return -math.min(yL, y)
end

P.modules = function(pf, w)
    local y = -2
    local mods = {
        { "Professions", "专业", "DungeonsForeverProf" }, { "Explore", "探索", "DungeonsForeverExplore" },
        { "Collections", "藏品", "DungeonsForeverExplore" }, { "Factions", "声望", "DungeonsForeverFaction" },
        { "Bis", "BIS 配装", "DungeonsForeverGear" }, { "Tier", "职业指南", "DungeonsForeverClass" },
        { "PvP", "PvP", "DungeonsForeverPvP" }, { "Gear", "装备库", "DungeonsForeverGear" },
        { "QuestSearch", "搜索", "DungeonsForeverSearch" },
    }
    local rows = {}
    for _, m in ipairs(mods) do
        local k, label, folder = m[1], m[2], m[3]
        rows[#rows + 1] = { kind = "toggle", label = label, help = "子插件 " .. folder, get = function() return H.quick().tabs[k] ~= false end, set = function(v) H.setTab(k, v) end }
    end
    rows[#rows + 1] = { kind = "toggle", label = "技能页增强", help = "子插件 DungeonsForeverSpell", get = function() return ns.SpellEnhOn and ns.SpellEnhOn() end, set = function(v) if ns.SetSpellEnh then ns.SetSpellEnh(v) end end }
    y = H.section(pf, y, w, { title = "子模块加载", rows = rows })
    y = H.section(pf, y, w, { title = "说明", rows = {
        { kind = "note", full = true, text = "主插件为核心始终加载；关闭子插件后其入口与后台功能一并停止，重载界面后生效。与「常规 > 标签页」是同一组底层开关（ui.quick.tabs.*）。" },
    } })
    return -y + 6
end

P.globalsearch = function(pf, w)
    local y = -2
    local function gdb() local db = ns.DB(); if type(db) ~= "table" then db = {} end return db end
    local function apply() if ns.GlobalSearch and ns.GlobalSearch.ApplyConfig then pcall(ns.GlobalSearch.ApplyConfig) end end
    y = H.section(pf, y, w, { title = "全局搜索", rows = {
        { kind = "toggle", label = "启用顶部全局搜索条", help = "关闭后顶部常驻搜索条隐藏（搜索页仍可用）",
          get = function() return gdb().globalSearchOn ~= false end,
          set = function(v) gdb().globalSearchOn = v; if ns.GlobalSearch and ns.GlobalSearch.SetVisible then pcall(ns.GlobalSearch.SetVisible, v) end end },
        { kind = "select", label = "距离主界面间距", help = "搜索框与主窗口的像素间距",
          options = { { "0", "0" }, { "4", "4 px" }, { "6", "6 px" }, { "8", "8 px" }, { "10", "10 px" }, { "12", "12 px" }, { "16", "16 px" } },
          get = function() return tostring(tonumber(gdb().gsGap) or 8) end,
          set = function(v) gdb().gsGap = tonumber(v) or 8; apply() end },
        { kind = "select", label = "宽度", options = { { "full", "全宽" }, { "half", "半宽" } },
          get = function() return gdb().gsWidth or "half" end,
          set = function(v) gdb().gsWidth = v; apply() end },
        { kind = "select", label = "位置", options = { { "top", "上方" }, { "bottom", "下方" } },
          get = function() return gdb().gsPos or "top" end,
          set = function(v) gdb().gsPos = v; apply() end },
        { kind = "select", label = "搜索内容弹出方向", options = { { "down", "向下弹出" }, { "up", "向上弹出" } },
          get = function() return gdb().gsDrop or "down" end,
          set = function(v) gdb().gsDrop = v; apply() end },
        { kind = "select", label = "半宽时靠边", help = "仅宽度为半宽时生效", options = { { "left", "靠左" }, { "right", "靠右" } },
          get = function() return gdb().gsSide or "right" end,
          set = function(v) gdb().gsSide = v; apply() end },
    } })
    return -y + 6
end

P.lootfilter = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "装备过滤", rows = {
        { kind = "note", full = true, text = "装备过滤是独立高级面板：按武器 / 护甲 / 装备词缀 / 其他四组、并按职业逐项勾选，可管理多套方案。" },
        { kind = "button", label = "打开装备过滤面板", text = "打开面板", onClick = function() if ns.LootFilterUI and ns.LootFilterUI.ToggleConfig then pcall(ns.LootFilterUI.ToggleConfig, ns.LootFilterUI) end end },
    } })
    return -y + 6
end

P.maps = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "地图与标记", rows = {
        { kind = "button", label = "任务图钉设置", text = "打开", onClick = function() if ns.MapModule and ns.MapModule.ToggleQuestPinPanel then pcall(ns.MapModule.ToggleQuestPinPanel) end end },
        { kind = "button", label = "探索地图设置", text = "打开", onClick = function() if ns.ExploreMapSettingsToggle then pcall(ns.ExploreMapSettingsToggle) end end },
        { kind = "button", label = "副本地图 · 图钉显示", text = "打开", onClick = function(self) if ns.MapModule and ns.MapModule.ShowPinMenu then pcall(ns.MapModule.ShowPinMenu, self) end end },
        { kind = "button", label = "副本地图 · 路线设置", text = "打开", onClick = function(self) if ns.MapModule and ns.MapModule.ShowRouteSetMenu then pcall(ns.MapModule.ShowRouteSetMenu, self) end end },
    } })
    return -y + 6
end

P.reminders = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "地图待办提醒", rows = {
        { kind = "note", full = true, text = "提醒内容（探索 / 副本 / 增益 / 其它，30+ 项）在待办圆球的「提醒设置」齿轮里逐项开关。" },
        { kind = "button", label = "打开地图待办 / 提醒", text = "打开", onClick = function() if ns.ZoneOrb and ns.ZoneOrb.ForceOpen then pcall(ns.ZoneOrb.ForceOpen) elseif ns.MainFrame then ns.MainFrame:Show() end end },
    } })
    return -y + 6
end

P.bis = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "BIS 配装", rows = {
        { kind = "note", full = true, text = "BIS 生成与筛选（品质 / 来源 / 副本 / 护甲 / 权重方案 / 权重编辑器）在「BIS 配装」页内。" },
        { kind = "button", label = "打开 BIS 配装页", text = "打开", onClick = function() if ns.OpenPage then pcall(ns.OpenPage, "Bis") end end },
    } })
    return -y + 6
end

P.gear = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "装备库", rows = {
        { kind = "note", full = true, text = "装备库属性筛选（等级 / 品质 / 来源 / 使用类型）在「装备库」页的筛选面板里。" },
        { kind = "button", label = "打开装备库页", text = "打开", onClick = function() if ns.OpenPage then pcall(ns.OpenPage, "Gear") end end },
    } })
    return -y + 6
end

P.keybinds = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "快捷键", rows = {
        { kind = "note", full = true, text = "为打开 / 关闭主界面等操作绑定按键，跳转到游戏按键设置并定位本插件分类。" },
        { kind = "button", label = "打开按键设置", text = "打开", onClick = function() if ns.OpenKeybindSettings then pcall(ns.OpenKeybindSettings) end end },
    } })
    return -y + 6
end

P.misc = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "其它", rows = {
        { kind = "note", full = true, text = "音效 / 小地图图标 / 详情页显示 / 更新提示等杂项。" },
        { kind = "button", label = "重载界面", text = "重载", onClick = function() if ReloadUI then ReloadUI() end end },
        { kind = "button", label = "打开关于面板", text = "关于", onClick = function() if ns.ShowAbout then ns.ShowAbout() end end },
    } })
    return -y + 6
end

P.about = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "无限副本手册", rows = {
        { kind = "note", full = true, text = "版本 2.2.17 · 数据来源：wowhead" },
        { kind = "button", label = "打开关于面板", text = "关于", onClick = function() if ns.ShowAbout then ns.ShowAbout() end end },
    } })
    return -y + 6
end

function H.db() return (ns.DB and ns.DB()) or {} end
function H.gearDB() return _G.DungeonsForeverGearDB or {} end
function H.dg()
    local d = H.db()
    if type(d.dungeon) ~= "table" then d.dungeon = {} end
    return d.dungeon
end
function H.zRefresh()
    if ns.ZoneHint and ns.ZoneHint.CheckNow then pcall(ns.ZoneHint.CheckNow, "manual") end
end

P.mapsDungeon = function(pf, w)
    local y = -2
    local GAP = 8
    local mapW = math.floor((w - GAP) * 0.66)
    local rightW = w - GAP - mapW
    local innerW = mapW - 12
    local innerH = math.floor(innerW / 1.5)
    local function instOn()
        return not (ns.InstanceMapOn and not ns.InstanceMapOn())
    end
    local function setInstOn(v)
        if ns.SetInstanceMap then ns.SetInstanceMap(v) end
        if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end
    end
    local function dsub(rows)
        local on = instOn()
        for _, r in ipairs(rows) do r.dim = not on end
        return rows
    end
    y = H.section(pf, y, rightW, { title = "副本地图", single = true, rows = {
        { kind = "toggle", full = true, label = "启用副本地图", help = "用手册地图替换原生地图", get = instOn, set = setInstOn },
    } }, mapW + GAP)
    local pinRows = {
        { kind = "toggle", live = "pins", label = "首领图钉", get = function() return not H.dg().mapBossHidden end, set = function(v) H.dg().mapBossHidden = not v end },
        { kind = "toggle", live = "pins", label = "未接取任务图钉", get = function() return not H.dg().mapQuestHidden end, set = function(v) H.dg().mapQuestHidden = not v end },
        { kind = "toggle", live = "pins", label = "提示图钉", get = function() return not H.dg().mapNoteHidden end, set = function(v) H.dg().mapNoteHidden = not v end },
        { kind = "toggle", live = "pins", label = "非未接取任务", get = function() return not H.dg().mapOtherHidden end, set = function(v) H.dg().mapOtherHidden = not v end },
    }
    if ns.PathLocator and ns.PathLocator.Enabled and ns.PathLocator.Enabled() then
        pinRows[#pinRows + 1] = { kind = "toggle", live = "pins", label = "自身位置", get = function() return not H.dg().mapSelfHidden end, set = function(v) H.dg().mapSelfHidden = not v end }
        pinRows[#pinRows + 1] = { kind = "stepper", live = "self", label = "自身圆点大小", min = 12, max = 48, step = 2,
          get = function() return H.db().mapLocSize or 26 end, set = function(v) H.db().mapLocSize = v end }
    end
    local routeRows = {
        { kind = "select", live = "route", label = "路线配色", options = { { "rainbow", "彩虹渐变" }, { "sunset", "落日渐变" }, { "lime", "青柠渐变" }, { "nebula", "蓝紫渐变" }, { "aurora", "极光渐变" } },
          get = function() return H.dg().mapRoutePal or "sunset" end, set = function(v) H.dg().mapRoutePal = v end },
        { kind = "select", live = "route", label = "路线样式", options = { { "line", "线条" }, { "dots", "圆点" }, { "sparkle", "星星" } },
          get = function() return H.dg().mapRouteStyle or "line" end, set = function(v) H.dg().mapRouteStyle = v end },
        { kind = "stepper", live = "route", label = "序号大小", min = 14, max = 34, step = 4, get = function() return H.dg().mapNoSize or 20 end, set = function(v) H.dg().mapNoSize = v end },
        { kind = "select", live = "route", label = "路线精度（性能向）", options = { { "4", "低" }, { "2", "中" }, { "1", "高" } }, get = function() local v = tonumber(H.dg().mapStep); if v ~= 4 and v ~= 2 and v ~= 1 then v = 2 end return tostring(v) end, set = function(v) H.dg().mapStep = tonumber(v) or 2 end },
    }
    local yPin = H.section(pf, y, rightW, { title = "图钉显示", single = true, rows = dsub(pinRows) }, mapW + GAP)
    local yRoute = H.section(pf, yPin, rightW, { title = "路线设置", single = true, rows = dsub(routeRows) }, mapW + GAP)
    local cardH = (-yRoute) - 10
    local availH = cardH - 34
    local fitH = math.min(innerH, availH)
    local fitW = math.floor(fitH * 1.5)
    if fitW > innerW then
        fitW = innerW
        fitH = math.floor(fitW / 1.5)
    end
    if ns.MapWindowModule and ns.MapWindowModule.RenderPreview then
        local holder = CreateFrame("Frame", nil, pf, "BackdropTemplate")
        holder:SetSize(mapW, cardH)
        holder:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, -2)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            ns.hui.SkinPopup(holder, 8, "both", ns.hui.layer.L2)
        end
        local ht = H.fs(holder, 12, C.hdr)
        ht:SetPoint("TOPLEFT", holder, "TOPLEFT", 12, -9)
        ht:SetText(H.T("副本地图 · 塑造者之台"))
        local inner = CreateFrame("Frame", nil, holder)
        local innerX = 6 + math.floor((innerW - fitW) / 2)
        local innerY = -26 - math.floor((availH - fitH) / 2)
        inner:SetPoint("TOPLEFT", holder, "TOPLEFT", innerX, innerY)
        inner:SetSize(fitW, fitH)
        SW.mapHolder = inner
        if H.applyMapFlags then H.applyMapFlags() end
        if H.applyRouteCfg then H.applyRouteCfg() end
        pcall(ns.MapWindowModule.RenderPreview, inner, "shapers_terrace", fitW, fitH)
        if H.drawSelf then H.drawSelf(inner, fitW, fitH) end
    end
    y = yRoute
    y = H.section(pf, y, w, { title = "外观与窗口", cols = 3, rows = dsub({
        { kind = "select", label = "大地图皮肤", options = { { "native", "原生" }, { "hui", "现代" }, { "auto", "自适应" } },
          get = function() return H.dg().mapSkin or "auto" end, set = function(v) H.dg().mapSkin = v end },
        { kind = "stepper", label = "大地图窗口缩放", min = 75, max = 150, step = 5, unit = "%",
          get = function() return math.floor((H.dg().mapWinScale or 1) * 100 + 0.5) end, set = function(v) H.dg().mapWinScale = v / 100 end },
        { kind = "select", label = "迷你地图透明度", options = { { "0.4", "40%" }, { "0.5", "50%" }, { "0.6", "60%" }, { "0.7", "70%" }, { "0.8", "80%" }, { "0.9", "90%" }, { "1.0", "100%" } },
          get = function() return tostring(H.dg().miniAlpha or 0.6) end, set = function(v) H.dg().miniAlpha = tonumber(v) or 0.6 end },
        { kind = "toggle", label = "副本内自动打开迷你地图", get = function() return H.dg().autoMini ~= false end, set = function(v) H.dg().autoMini = v end },
        { kind = "toggle", label = "M 键打开副本地图", get = function() return H.dg().mKeyOpen ~= false end, set = function(v) H.dg().mKeyOpen = v; if ns.MapWindowModule and ns.MapWindowModule.ApplyMapKey then pcall(ns.MapWindowModule.ApplyMapKey) end end },
        { kind = "toggle", label = "关闭大地图时打开迷你窗口", get = function() return H.dg().closeToMini ~= false end, set = function(v) H.dg().closeToMini = v end },
    }) })
    return -y + 6
end

P.reminders2 = function(pf, w)
    local y = -2
    local function zt(k, label, help, dflt)
        return { kind = "toggle", label = label, help = help,
            get = function() local v = H.zone()[k]; if v == nil then return dflt ~= false end return v end,
            set = function(v) H.zone()[k] = v; H.zRefresh() end }
    end
    y = H.section(pf, y, w, { title = "探索", rows = { zt("book", "书籍提醒"), zt("turnin", "书籍上交提醒"), zt("bag", "睡袋提醒"), zt("torch", "火炬提醒"), zt("banner", "旗帜提醒") } })
    y = H.section(pf, y, w, { title = "职业 / 专业", rows = { zt("spell", "技能提醒"), zt("weapon", "武器技能提醒"), zt("talent", "天赋提醒"), zt("profcd", "冷却可做提醒"), zt("legacycd", "传承技能冷却"),
        { kind = "stepper", label = "传承冷却提醒阈值（分钟）", min = 1, max = 1440, step = 5,
          get = function() return tonumber(H.zone().legacyWarnMin) or 30 end,
          set = function(v) H.zone().legacyWarnMin = v; H.zRefresh() end } } })
    y = H.section(pf, y, w, { title = "副本", rows = {
        zt("keyitem", "必备物品提醒"), zt("mapCard", "副本地图快捷入口"), zt("instCard", "显示副本追踪卡"),
        zt("instToast", "新副本提示"), zt("realToast", "雷亚尔拾取提示"),
        { kind = "select", label = "弹窗倒计时", options = { { "15", "15 秒" }, { "30", "30 秒" }, { "60", "60 秒" } },
          get = function() local v = tonumber(H.zone().instToastSec) or 60; return tostring(v) end, set = function(v) H.zone().instToastSec = tonumber(v) end },
    } })
    y = H.section(pf, y, w, { title = "副本任务", rows = { zt("quest", "未接任务提醒"), zt("questTaken", "已接任务提醒"), zt("questGrey", "任务难度灰色不显示") } })
    y = H.section(pf, y, w, { title = "增益", rows = {
        zt("food", "食物提醒"), zt("foodVoice", "食物语音"), zt("rested", "睡袋提醒"), zt("restedVoice", "睡袋语音"),
        zt("camp", "露营提醒"), zt("renew", "到期提醒"), zt("tent", "蹭帐篷卡片"), zt("tentOwn", "有帐篷时不提示"),
    } })
    y = H.section(pf, y, w, { title = "其它", rows = {
        zt("statusCard", "显示标记目标卡"), zt("rareTarget", "副本稀有目标"), zt("carrot", "胡萝卜提醒"), zt("argent", "银色黎明徽章提醒"),
        zt("onlyTodo", "仅有待办时显示", nil, false), zt("noZonePopup", "进新场景不弹窗"),
        { kind = "stepper", label = "待办图标大小", min = 12, max = 40, step = 4,
          get = function() return H.zone().icon or 32 end, set = function(v) H.zone().icon = v end },
    } })
    return -y + 6
end

P.bis2 = function(pf, w)
    local y = -2
    local function gb() local g = H.gearDB(); if type(g.bis) ~= "table" then g.bis = {} end return g.bis end
    y = H.section(pf, y, w, { title = "BIS 生成", rows = {
        { kind = "toggle", label = "只显示可用种类", get = function() return gb().fOnlyUsable ~= false end, set = function(v) gb().fOnlyUsable = v end },
        { kind = "stepper", label = "等级", min = 1, max = 60, step = 1, get = function() return gb().fFilterLv or 60 end, set = function(v) gb().fFilterLv = v end },
        { kind = "toggle", label = "推荐单手武器", get = function() return gb().fOneHand == true end, set = function(v) gb().fOneHand = v end },
        { kind = "toggle", label = "仅推荐单手武器", get = function() return gb().fOneOnly == true end, set = function(v) gb().fOneOnly = v end },
        { kind = "toggle", label = "全部中不显示 PVP", get = function() return gb().fHidePvpAll ~= false end, set = function(v) gb().fHidePvpAll = v end },
    } })
    y = H.section(pf, y, w, { title = "筛选 / 权重", rows = {
        { kind = "note", full = true, text = "来源 / 副本 / 品质 / 护甲 为多选、属性权重为可视化编辑器，位于「BIS 配装」页的生成设置里。" },
        { kind = "button", label = "打开 BIS 配装页", full = true, text = "打开", onClick = function() if ns.OpenPage then pcall(ns.OpenPage, "Bis") end end },
    } })
    return -y + 6
end

P.gear2 = function(pf, w)
    local y = -2
    local function gg() local g = H.gearDB(); if type(g.gear) ~= "table" then g.gear = {} end return g.gear end
    y = H.section(pf, y, w, { title = "属性筛选", rows = {
        { kind = "stepper", label = "等级下限", min = 0, max = 999, step = 1, get = function() return gg().ilvlMin or 0 end, set = function(v) gg().ilvlMin = v end },
        { kind = "stepper", label = "等级上限", min = 0, max = 999, step = 1, get = function() return gg().ilvlMax or 0 end, set = function(v) gg().ilvlMax = v end },
        { kind = "toggle", label = "使用类型", get = function() return gg().useType == true end, set = function(v) gg().useType = v end },
        { kind = "note", full = true, text = "品质 / 来源 为多选，位于「装备库」页的筛选面板里。" },
        { kind = "button", label = "打开装备库页", full = true, text = "打开", onClick = function() if ns.OpenPage then pcall(ns.OpenPage, "Gear") end end },
    } })
    return -y + 6
end

P.misc2 = function(pf, w)
    local y = -2
    local function ui() local d = H.db(); if type(d.ui) ~= "table" then d.ui = {} end return d.ui end
    y = H.section(pf, y, w, { title = "体验", rows = {
        { kind = "toggle", label = "按钮音效", get = function() return not (ns.options and ns.options.buttonSound == false) end, set = function(v) if ns.options then ns.options.buttonSound = v end end },
        { kind = "toggle", label = "小地图图标显示", get = function() local m = ui().minimap; return not (m and m.hide) end, set = function(v) local u = ui(); u.minimap = u.minimap or {}; u.minimap.hide = not v end },
        { kind = "stepper", label = "小地图图标位置", min = 0, max = 360, step = 15, unit = "°", get = function() local m = ui().minimap; return (m and m.minimapPos) or 315 end, set = function(v) local u = ui(); u.minimap = u.minimap or {}; u.minimap.minimapPos = v end },
        { kind = "toggle", label = "手柄模式提醒不再提示", get = function() return ui().gpWarnOff == true end, set = function(v) ui().gpWarnOff = v end },
    } })
    y = H.section(pf, y, w, { title = "详情页 / 更新", rows = {
        { kind = "toggle", label = "显示已完成任务", get = function() return H.dg().dungeonQuestFilter ~= false end, set = function(v) H.dg().dungeonQuestFilter = v end },
        { kind = "toggle", label = "地图图钉（详情页）", get = function() return H.dg().mapQuestPins ~= false end, set = function(v) H.dg().mapQuestPins = v end },
        { kind = "select", label = "掉落显示", options = { { "list", "列表" }, { "card", "卡片" } }, get = function() return H.dg().lootView or "list" end, set = function(v) H.dg().lootView = v end },
        { kind = "button", label = "重载界面", text = "重载", onClick = function() if ReloadUI then ReloadUI() end end },
    } })
    return -y + 6
end

function H.bagCardPreview(pf, x, y, w)
    local BC = ns.BagCleanup
    local h = 96
    local card = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    card:SetSize(w, h)
    card:SetPoint("TOPLEFT", pf, "TOPLEFT", x, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(card, 8, ns.hui.layer.L1, "both", true, 1)
    else
        card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        card:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
        card:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    if not BC then
        local t = H.fs(card, 14, { 0.9, 0.9, 0.9 })
        t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -12)
        t:SetText(H.T("背包清理模块未加载"))
        return h
    end
    local d = (BC.Get and BC.Get()) or { free = 0, totalSlots = 0, items = {}, count = 0, totalValue = 0 }
    local function money(v) return (BC.MoneyText and BC.MoneyText(v)) or tostring(v or 0) end
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(30, 30)
    icon:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -9)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    if d.items and d.items[1] and d.items[1].icon then icon:SetTexture(d.items[1].icon) else icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_08") end
    local title = H.fs(card, 15, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -10)
    title:SetText(H.T("背包清理"))
    local name = H.fs(card, 13, { 0.62, 0.64, 0.66 })
    name:SetPoint("LEFT", title, "RIGHT", 8, 0)
    name:SetText(string.format(H.T("合计 %s"), money(d.totalValue)))
    local chip = CreateFrame("Frame", nil, card, "BackdropTemplate")
    chip:SetSize(44, 20)
    chip:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -8)
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(chip, 10, { 0.16, 0.42, 0.24, 1 }, "both", true, 1)
    else
        chip:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        chip:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.16, 0.42, 0.24, 1))
    end
    local ct = H.fs(chip, 12, { 1, 1, 1 })
    ct:SetPoint("CENTER")
    ct:SetText(string.format(H.T("余%d"), d.free or 0))
    local it = d.items and d.items[1]
    if it then
        local body = H.fs(card, 13, { 0.86, 0.86, 0.88 })
        body:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -44)
        body:SetText((it.name or "?") .. " ×" .. (it.count or 0) .. " · " .. money(it.value))
    else
        local body = H.fs(card, 13, { 0.6, 0.6, 0.62 })
        body:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -44)
        body:SetText(H.T("没有可摧毁的灰色物品"))
    end
    local function mkBtn(label, bx)
        local b = ns.CreateButton(card)
        b:SetSize(84, 22)
        b:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", bx, 8)
        local f = b:GetFontString()
        if f then f:SetFont(ns.FONT, 12, ""); f:SetText(H.T(label)) end
        b:SetScript("OnClick", function()
            if label == "名单管理" and ns.BagCleanupUI and ns.BagCleanupUI.Open then pcall(ns.BagCleanupUI.Open) end
        end)
        return b
    end
    mkBtn("名单管理", -12)
    if it then
        mkBtn("跳过", -104)
        mkBtn("摧毁这一件", -196)
    end
    return h
end

P.bagCleanup = function(pf, w)
    local leftW = math.floor(w * 0.52)
    local rightX = leftW + 8
    local rightW = w - rightX
    local BCorb = ns.BagCleanup
    local orbN = 0
    if BCorb and BCorb.Get then local ok2, dd = pcall(BCorb.Get); if ok2 and dd and dd.items then orbN = #dd.items end end
    local orb = CreateFrame("Frame", nil, pf)
    orb:SetSize(44, 44)
    orb:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, -4)
    local disc = orb:CreateTexture(nil, "BACKGROUND")
    disc:SetAllPoints()
    disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
    local ring = orb:CreateTexture(nil, "BORDER")
    ring:SetPoint("CENTER", orb, "CENTER", 0, 0)
    ring:SetSize(52, 52)
    ring:SetAtlas("Talents-Main-Ring-c60")
    local oic = orb:CreateTexture(nil, "ARTWORK")
    oic:SetSize(28, 28)
    oic:SetPoint("CENTER", orb, "CENTER", 0, 0)
    oic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever")
    local badge = CreateFrame("Frame", nil, orb)
    badge:SetSize(20, 20)
    badge:SetPoint("TOPRIGHT", orb, "TOPRIGHT", 4, 4)
    local bd = badge:CreateTexture(nil, "BACKGROUND")
    bd:SetAllPoints()
    bd:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    bd:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x7F / 255, 0x1F / 255, 0x1F / 255, 1))
    local num = H.fs(badge, 12, { 1, 1, 1 })
    num:SetPoint("CENTER")
    num:SetFont(ns.FONT or FONT, 11, "OUTLINE")
    num:SetText(tostring(orbN))
    if orbN <= 0 then badge:Hide() end
    local ph = H.bagCardPreview(pf, 50, 0, leftW - 50)
    local y = -2
    local BC = ns.BagCleanup
    if not BC then
        y = H.section(pf, y, rightW, { title = "背包清理", rows = { { kind = "note", full = true, text = "背包清理模块未加载" } } }, rightX)
        return math.max(ph + 4, -y + 2)
    end
    local function db() return (BC.DB and BC.DB()) or {} end
    local function money(v) return BC.MoneyText and BC.MoneyText(v) or tostring(v or 0) end
    y = H.section(pf, y, rightW, { title = "背包清理卡", single = true, rows = {
        { kind = "toggle", label = "背包清理卡", get = function() return BC.On and BC.On() end, set = function(v) if BC.DB then BC.DB().on = (v and true or false) end end },
        { kind = "toggle", label = "没有可摧毁的物品时隐藏", get = function() return db().hideEmpty == true end, set = function(v) db().hideEmpty = (v and true or false) end },
        { kind = "toggle", label = "双击摧毁", get = function() return db().dblDestroy == true end, set = function(v) db().dblDestroy = (v and true or false) end },
        { kind = "stepper", label = "不提示摧毁金额（金）", min = 0, max = 9999, step = 1, get = function() return math.floor(((BC.MinValue and BC.MinValue() or 10000)) / 10000) end, set = function(v) if BC.SetMinValue then BC.SetMinValue(math.floor(v * 10000)) end end },
        { kind = "stepper", label = "剩余格提醒", min = 0, max = 30, step = 5, get = function() return (BC.MinFree and BC.MinFree() or 10) end, set = function(v) if BC.SetMinFree then BC.SetMinFree(v) end end },
        { kind = "button", label = "清空保留名单", text = "清空保留", onClick = function() if BC.ClearKeep then pcall(BC.ClearKeep) end end, repaint = true },
        { kind = "button", label = "打开背包清理", text = "打开", onClick = function() if ns.BagCleanupUI and ns.BagCleanupUI.Open then pcall(ns.BagCleanupUI.Open) end end },
    } }, rightX)
    local d = (BC.Get and BC.Get()) or { free = 0, totalSlots = 0, items = {}, count = 0, totalValue = 0 }
    local listRows = { { kind = "note", full = true, text = string.format(H.T("背包剩余 %d/%d 格 · 可摧毁 %d 件 · 合计 %s"), d.free or 0, d.totalSlots or 0, d.count or 0, money(d.totalValue)) } }
    listRows[#listRows + 1] = { kind = "button", label = "重新扫描", text = "重新扫描", onClick = function() if BC.Get then pcall(BC.Get, true) end; if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end end }
    local items = d.items or {}
    local n = 0
    for _, it in ipairs(items) do
        n = n + 1
        if n > 60 then break end
        listRows[#listRows + 1] = { kind = "note", full = true, text = (it.name or "?") .. " ×" .. (it.count or 0) .. "    " .. money(it.value) }
    end
    if #items == 0 then
        listRows[#listRows + 1] = { kind = "note", full = true, text = "暂无可摧毁的灰色物品（或背包剩余充足）" }
    end
    y = H.section(pf, y, rightW, { title = "可摧毁物品", single = true, rows = listRows }, rightX)
    return math.max(ph + 4, -y + 2)
end

H.ICONTEX = {
    bag = "Interface\\Icons\\INV_Misc_Bag_08",
    torch = "Interface\\Icons\\INV_Torch_Lit",
    spell = "Interface\\Icons\\Spell_Holy_HolyBolt",
    talent = 626004,
    keyitem = "Interface\\Icons\\INV_Misc_Key_11",
    mapCard = "Interface\\Icons\\INV_Misc_Map_01",
    food = 136000,
    rested = "Interface\\Icons\\Spell_Nature_Sleep",
    camp = "Interface\\Icons\\Spell_Fire_Fire",
    renew = "Interface\\Icons\\Spell_Nature_Regeneration",
    tent = "Interface\\Icons\\INV_Misc_Bag_10",
    tentOwn = "Interface\\Icons\\INV_Misc_Bag_10",
    statusCard = "Interface\\Icons\\Ability_Hunter_MarkedForDeath",
    rareTarget = "Interface\\Icons\\Ability_Hunter_SniperShot",
    carrot = 11122,
    argent = 12846,
    onlyTodo = "Interface\\Icons\\INV_Misc_Gear_01",
    noZonePopup = "Interface\\Icons\\INV_Misc_Gear_01",
    quest = "Interface\\Icons\\INV_Misc_Note_01",
    questTaken = "Interface\\Icons\\INV_Misc_Note_02",
    questGrey = "Interface\\Icons\\INV_Misc_Note_03",
}

H.REM = {
    explore = {
        { key = "book", label = "书籍提醒", desc = "本图还有未收集的书时提示", short = "书", color = { 0.55, 0.72, 0.95 }, item = 209844 },
        { key = "bag", label = "睡袋提醒", desc = "本图有睡袋任务链的一步时提示", short = "袋", color = { 0.85, 0.70, 0.40 } },
        { key = "banner", label = "旗帜提醒", desc = "血色修道院有未拾取的血色旗帜时提示", short = "旗", color = { 0.85, 0.40, 0.40 }, item = 278030 },
        { key = "turnin", label = "书籍上交提醒", desc = "在幽暗城且背包有可上交的书时提示", short = "交", color = { 0.60, 0.80, 0.50 }, item = 209845 },
        { key = "torch", label = "火炬提醒", desc = "本图有守夜人火炬可拾取时提示", short = "炬", color = { 0.95, 0.75, 0.35 } },
    },
    job = {
        { key = "spell", label = "技能提醒", desc = "主城有训练师且技能可学时提示", short = "技", color = { 0.55, 0.72, 0.95 } },
        { key = "weapon", label = "武器技能提醒", desc = "本城有武器训练师且还有武器技能可学时提示", short = "武", color = { 0.60, 0.80, 0.50 } },
        { key = "talent", label = "天赋提醒", desc = "有未分配的天赋点时提示", short = "天", color = { 0.70, 0.60, 0.95 } },
        { key = "profcd", label = "冷却可做提醒", desc = "任意角色冷却配方可再做时在待办提示", short = "冷", color = { 0.85, 0.70, 0.40 }, item = 12360 },
        { key = "legacycd", label = "传承技能冷却", desc = "冷却结束前会在待办里提示可施放", short = "研", color = { 0.85, 0.70, 0.40 }, spellId = 1225469, pvName = "潜心研究", pvSub = "圆圆 骑 · 剩余 2 小时 40 分", pvChip = "冷却中",
          extra = { kind = "stepper", label = "传承冷却提醒阈值（分钟）", min = 1, max = 1440, step = 5,
            help = "当任意已学「潜心研究」角色的冷却剩余时间小于该值时，在待办里提醒。",
            get = function() return tonumber(H.zone().legacyWarnMin) or 30 end,
            set = function(v) H.zone().legacyWarnMin = v; if H.zRefresh then pcall(H.zRefresh) end end } },
    },
    dungeon = {
        { key = "keyitem", label = "必备物品提醒", desc = "在副本里且背包没有要用的物品时提示", short = "物", color = { 0.55, 0.72, 0.95 } },
        { key = "mapCard", label = "副本地图快捷入口", desc = "副本内待办显示打开副本地图卡片", short = "图", color = { 0.60, 0.80, 0.50 } },
        { key = "instCard", label = "副本追踪卡", desc = "显示时长/击杀/经验/金币/进入限制", short = "追", color = { 0.85, 0.70, 0.40 } },
        { key = "instToast", label = "新副本提示", desc = "进入新副本时在待办圆球上方提示", short = "新", color = { 0.85, 0.40, 0.40 }, toast = true },
        { key = "realToast", label = "雷亚尔拾取提示", desc = "击杀雷亚尔首领后提示拾取", short = "雷", color = { 0.70, 0.60, 0.95 }, toast = true },
        { key = "bossDrop", label = "Boss 详情", desc = "副本追踪卡里显示 Boss 头像与掉落详情", short = "Boss", color = { 0.60, 0.80, 0.50 } },
        { key = "bossWin", label = "独立窗口", desc = "副本追踪卡下方的按钮打开独立的副本追踪窗口（内容与卡片一致）", short = "窗", color = { 0.60, 0.80, 0.50 }, noPreview = true },
    },
    quest = {
        { key = "quest", label = "未接任务提醒", desc = "本图有可接的副本任务时提示", short = "未", color = { 0.55, 0.72, 0.95 }, pvName = "寻找背包（怒焰裂谷）", discTex = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", discCol = { 1, 0.82, 0, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkAsk" },
        { key = "questTaken", label = "已接任务提醒", desc = "在副本里列出已接任务并显示进度", short = "已", color = { 0.60, 0.80, 0.50 }, pvName = "隐藏的敌人（怒焰裂谷）", discTex = "Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc", discCol = { 0.15, 0.82, 0.78, 1 }, sym = "Interface\\AddOns\\DungeonsForever\\Media\\icon\\QUEST\\QMarkTurnIn" },
        { key = "questGrey", label = "任务难度灰色不显示", desc = "难度对当前等级呈灰色时不列入待办", short = "灰", color = { 0.60, 0.60, 0.60 }, noPreview = true },
    },
    gain = {
        { key = "food", label = "食物提醒", desc = "没吃食物、缺少经验加成时提示", short = "食", color = { 0.85, 0.70, 0.40 }, item = 6890, pvName = "食物", btns = { "使用" } },
        { key = "rested", label = "睡袋提醒", desc = "背包有睡袋且未休息或 buff 将到期", short = "袋", color = { 0.55, 0.72, 0.95 }, item = 211527, pvName = "使用舒适的睡袋", desc2 = "", btns = { "使用" } },
        { key = "camp", label = "露营提醒", desc = "在营火旁且没有强化休息时提示", short = "营", color = { 0.60, 0.80, 0.50 }, item = 277968, pvName = "露营", btns = { "坐下" } },
        { key = "renew", label = "到期提醒", desc = "强化休息快到期时提示续一次", short = "续", color = { 0.70, 0.60, 0.95 }, pvName = "强化休息即将到期", spellId = 1229451 },
        { key = "tent", label = "蹭帐篷卡片", desc = "找到营地玩家且无强化休息时弹卡", short = "帐", color = { 0.85, 0.40, 0.40 }, item = 277968, pvName = "蹭帐篷", btns = { "私聊", "附近喊话", "坐下" } },
        { key = "tentOwn", label = "有帐篷时不提示", desc = "自己已有帐篷时不再弹蹭帐篷卡", short = "有", color = { 0.60, 0.60, 0.60 }, noPreview = true },
    },
    other = {
        { key = "statusCard", label = "显示标记目标卡", desc = "显示标记目标卡，右键圆球选中并 ping", short = "标", color = { 0.55, 0.72, 0.95 } },
        { key = "rareTarget", label = "副本稀有目标", desc = "进入副本自动把目标填成本副本稀有怪", short = "稀", color = { 0.70, 0.60, 0.95 } },
        { key = "carrot", label = "胡萝卜提醒", desc = "显示胡萝卜状态卡并上马自动换装", short = "萝", color = { 0.85, 0.70, 0.40 }, toast = true },
        { key = "argent", label = "银色黎明徽章提醒", desc = "在斯坦索姆、通灵学院、东西瘟疫之地提醒穿戴，离开时自动换回原饰品", short = "黎", color = { 0.85, 0.55, 0.30 }, toast = true },
    },
}

function H.remCard(parent, it, w, y, x)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    c:SetSize(w, 56)
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(c, 8, ns.hui.layer.L1, "both", true, 1)
        if Skin then Skin.Card(c, base, border, nil, true) end
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.10, 0.11, 0.13, 1))
    end
    local ic = CreateFrame("Frame", nil, c)
    ic:SetSize(32, 32)
    ic:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -10)
    local bg = ic:CreateTexture(nil, "ARTWORK")
    bg:SetAllPoints()
    local col = it.color or { 0.8, 0.65, 0.3 }
    bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 0.95))
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bg) end
    local ch = H.fs(ic, 15, { 0, 0, 0 })
    ch:SetPoint("CENTER")
    ch:SetText(H.T(it.short or ""))
    local title = H.fs(c, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -9)
    title:SetText(H.T(it.label))
    local sub = H.fs(c, 12, C.dim)
    sub:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -29)
    sub:SetWidth(w - 76)
    sub:SetJustifyH("LEFT")
    sub:SetText(H.T(it.desc or ""))
    local st = H.fs(c, 12, { 0.55, 0.80, 0.55 })
    st:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -10)
    st:SetText(H.T("已开启"))
    c.__title = title
    c.__st = st
    return c
end

function H.remAlpha(c, on)
    if not c then return end
    c:SetAlpha(on and 1 or 0.42)
    if c.__st then
        if on then
            c.__st:SetText(H.T("已开启"))
            c.__st:SetTextColor(_G.DF_NS.VisualComp.RGB(0.55, 0.80, 0.55))
        else
            c.__st:SetText(H.T("已关闭"))
            c.__st:SetTextColor(_G.DF_NS.VisualComp.RGB(0.90, 0.55, 0.50))
        end
    end
end

function H.remPanel(pf, x, y, w, title, items, cards)
    local hdrH = 32
    local rowH = 44
    local total = hdrH + #items * rowH + 10
    local panel = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    panel:SetSize(w, total)
    panel:SetPoint("TOPLEFT", pf, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(panel, 8, "both", ns.hui.layer.L2)
    else
        panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        panel:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.09, 0.10, 0.12, 0.98))
        panel:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    local t = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    t:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    t:SetText(H.T(title))
    local gear = H.fs(panel, 15, { 0.72, 0.74, 0.78 })
    gear:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -32, -8)
    gear:SetText("⚙")
    local cl = H.fs(panel, 15, { 0.72, 0.74, 0.78 })
    cl:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -13, -8)
    cl:SetText("×")
    local line = panel:CreateTexture(nil, "ARTWORK")
    H.divc(line)
    line:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -30)
    line:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -30)
    line:SetHeight(1)
    local ry = -34
    for _, it in ipairs(items) do
        local row = CreateFrame("Frame", nil, panel)
        row:SetSize(w - 16, rowH)
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, ry)
        local ic = CreateFrame("Frame", nil, row)
        ic:SetSize(30, 30)
        ic:SetPoint("LEFT", row, "LEFT", 2, 0)
        local bg = ic:CreateTexture(nil, "ARTWORK")
        bg:SetAllPoints()
        local col = it.color or { 0.8, 0.65, 0.3 }
        bg:SetColorTexture(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 0.95))
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bg) end
        local ch = H.fs(ic, 14, { 0, 0, 0 })
        ch:SetPoint("CENTER")
        ch:SetText(H.T(it.short or ""))
        local tt = H.fs(row, 14, { 0.95, 0.96, 0.98 })
        tt:SetPoint("TOPLEFT", row, "TOPLEFT", 40, -6)
        tt:SetText(H.T(it.label))
        local ss = H.fs(row, 12, C.dim)
        ss:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, -2)
        ss:SetWidth(w - 60)
        ss:SetJustifyH("LEFT")
        ss:SetText(H.T(it.desc or ""))
        row.__title = tt
        cards[it.key] = row
        ry = ry - rowH
    end
    return total
end

function H.mmss(sec)
    sec = math.floor(tonumber(sec) or 0)
    if sec < 0 then sec = 0 end
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

function H.coinText(c)
    c = math.floor(tonumber(c) or 0)
    if c < 0 then c = 0 end
    local g = math.floor(c / 10000)
    local s = math.floor((c % 10000) / 100)
    local b = c % 100
    local o = ""
    if g > 0 then o = o .. g .. H.T("金") end
    if s > 0 then o = o .. s .. H.T("银") end
    if b > 0 then o = o .. b .. H.T("铜") end
    if o == "" then o = "0" end
    return o
end

function H.remPreviewRow(parent, it, w, y)
    local iconSz = tonumber(H.zone().icon) or 32
    if iconSz < 12 then iconSz = 12 end
    if iconSz > 44 then iconSz = 44 end
    local O = ns.ZoneOrb
    if not (O and type(O.PreviewRow) == "function") then
        local c, hh = H.remItemInline(parent, it, w, y)
        return c, hh
    end
    local s = {}
    s.name = H.T(it.pvName or it.label)
    s.sub = H.T(it.pvSub or it.desc)
    if it.pvChip ~= nil then s.actLabel = H.T(it.pvChip) end
    if it.btns and not it.pvChip then s.actLabel = H.T(it.btns[1]) end
    local iconTex
    if it.discTex then
        s.discTex = it.discTex
        s.discCol = it.discCol
        s.sym = it.sym
        s.symCol = it.symCol
    elseif it.item and C_Item and C_Item.GetItemInfoInstant then
        local ok, tex = pcall(function() return select(5, C_Item.GetItemInfoInstant(it.item)) end)
        if ok and tex then iconTex = tex end
    end
    if not iconTex and it.spellId and C_Spell and C_Spell.GetSpellTexture then
        local ok, tex = pcall(C_Spell.GetSpellTexture, it.spellId)
        if ok and tex then iconTex = tex end
    end
    if not (s.discTex or iconTex) then
        local fallback = it.iconTex or (H.ICONTEX and H.ICONTEX[it.key])
        if fallback then iconTex = fallback end
    end
    s.icon = iconTex or "Interface\\Icons\\INV_Misc_QuestionMark"
    if it.foodID then s.foodID = it.foodID end
    if it.useMacro then s.useMacro = it.useMacro end
    local r, hh = O.PreviewRow(parent, s, { kind = it.key }, 8, y, w, iconSz)
    if r then r.__st = nil end
    return r, hh
end

function H.remItemInline(parent, it, w, y)
    local iconSz = tonumber(H.zone().icon) or 32
    if iconSz < 12 then iconSz = 12 end
    if iconSz > 44 then iconSz = 44 end
    local textLeft = iconSz + 16
    local rowH = math.max(44, iconSz + 12)
    if it.btns then rowH = math.max(rowH, 58) end
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    c:SetSize(w, rowH)
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
        if Skin then Skin.Card(c, base, border, nil, true) end
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.11, 0.12, 0.14, 1))
    end
    local ibg = c:CreateTexture(nil, "ARTWORK")
    ibg:SetSize(iconSz, iconSz)
    ibg:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
    local titleText = H.T(it.pvName or it.label)
    local tr, tg, tb = 0.95, 0.96, 0.98
    local iconTex, q
    if it.item and C_Item and C_Item.GetItemInfo then
        local nm, _, qq = C_Item.GetItemInfo(it.item)
        q = qq
        if C_Item.GetItemInfoInstant then iconTex = select(5, C_Item.GetItemInfoInstant(it.item)) end
        if nm and not it.pvName then titleText = H.T(it.label) .. " · " .. nm end
        if C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, it.item) end
    end
    if not iconTex and it.spellId and C_Spell and C_Spell.GetSpellTexture then
        local ok, tex = pcall(C_Spell.GetSpellTexture, it.spellId)
        if ok and tex then iconTex = tex end
    end
    if it.discTex then
        ibg:SetTexture(it.discTex)
        ibg:SetTexCoord(0, 1, 0, 1)
        local dc = it.discCol
        if dc then ibg:SetVertexColor(_G.DF_NS.VisualComp.RGB(dc[1], dc[2], dc[3], dc[4] or 1)) end
        if it.sym then
            local sym = c:CreateTexture(nil, "OVERLAY")
            sym:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
            sym:SetSize(iconSz, iconSz)
            sym:SetTexture(it.sym)
            local sc = it.symCol
            if sc then sym:SetVertexColor(_G.DF_NS.VisualComp.RGB(sc[1], sc[2], sc[3])) end
        end
    elseif iconTex then
        ibg:SetTexture(iconTex)
        ibg:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    else
        local fallback = it.iconTex or (H.ICONTEX and H.ICONTEX[it.key])
        if fallback then
            ibg:SetTexture(fallback)
            ibg:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        else
            local col = it.color or { 0.8, 0.65, 0.3 }
            ibg:SetColorTexture(_G.DF_NS.VisualComp.RGB(col[1], col[2], col[3], 0.95))
            local ch = H.fs(c, 14, { 0, 0, 0 })
            ch:SetPoint("CENTER", c, "TOPLEFT", 8 + iconSz / 2, -6 - iconSz / 2)
            ch:SetText(H.T(it.short or ""))
        end
    end
    if q and ns.hui and ns.hui.QColor then tr, tg, tb = ns.hui.QColor(q) end
    local tt = H.fs(c, 14, { tr, tg, tb })
    tt:SetPoint("TOPLEFT", c, "TOPLEFT", textLeft, -6)
    tt:SetText(titleText)
    local ss = H.fs(c, 12, C.dim)
    ss:SetPoint("TOPLEFT", c, "TOPLEFT", textLeft, -26)
    ss:SetWidth(w - textLeft - 40)
    ss:SetJustifyH("LEFT")
    ss:SetText(H.T(it.desc or ""))
    local xg = H.fs(c, 14, { 0.6, 0.6, 0.62 })
    xg:SetPoint("RIGHT", c, "RIGHT", -8, 0)
    xg:SetText("×")
    if it.btns then
        xg:Hide()
        local bx = -8
        for i = #it.btns, 1, -1 do
            local label = it.btns[i]
            local bt = ns.CreateButton(c)
            bt:SetSize(54, 22)
            bt:SetPoint("BOTTOMRIGHT", c, "BOTTOMRIGHT", bx, 6)
            local f = bt:GetFontString()
            if f then f:SetFont(FONT, 12, ""); f:SetText(H.T(label)); f:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.85, 0.85)) end
            bx = bx - 58
        end
    end
    c.__title = tt
    return c, rowH
end

function H.instCard(parent, w, y, withBoss)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
        if Skin then Skin.Card(c, base, border, nil, true) end
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.11, 0.12, 0.14, 1))
    end
    local snap
    if ns.InstanceTrack and ns.InstanceTrack.Snapshot then
        local ok, s = pcall(ns.InstanceTrack.Snapshot)
        if ok then snap = s end
    end
    local s = (snap and snap.has) and snap or {}
    local name = s.name or (GetRealZoneText and GetRealZoneText()) or "副本"
    local icon = c:CreateTexture(nil, "ARTWORK")
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -10)
    if ns.ZoneOrb and ns.ZoneOrb.SetRowArt then
        pcall(ns.ZoneOrb.SetRowArt, icon, name, s.slug)
    else
        icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    local title = H.fs(c, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -9)
    title:SetText(name)
    local rec = H.fs(c, 12, { 0.85, 0.72, 0.36 })
    rec:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -9)
    rec:SetText(H.T("副本记录"))
    local labels, values = {}, {}
    labels[#labels + 1] = H.T("击杀")
    values[#values + 1] = tostring(tonumber(s.kills) or 0)
    local lv = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
    if lv < 60 then
        labels[#labels + 1] = H.T("经验")
        values[#values + 1] = "+" .. tostring(tonumber(s.xp) or 0)
    end
    labels[#labels + 1] = H.T("金币")
    values[#values + 1] = "+" .. H.coinText(s.money or 0)
    local d = (ns.ZoneOrb and ns.ZoneOrb.FindDungeon) and ns.ZoneOrb.FindDungeon(name) or nil
    local dropsReal = d and d.id and ns.RealTrack and ns.RealTrack.DungeonDropsReal and ns.RealTrack.DungeonDropsReal(d.id)
    if dropsReal then
        labels[#labels + 1] = H.T("雷亚尔")
        values[#values + 1] = tostring(tonumber(s.real) or 0)
    end
    local nRows = #labels
    local bL = H.fs(c, 12, { 0.72, 0.74, 0.78 })
    bL:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -28)
    bL:SetWidth(46)
    bL:SetJustifyH("LEFT")
    bL:SetText(table.concat(labels, "\n"))
    local bV = H.fs(c, 12, { 0.92, 0.95, 0.98 })
    bV:SetPoint("TOPLEFT", c, "TOPLEFT", 96, -28)
    bV:SetWidth(70)
    bV:SetJustifyH("LEFT")
    bV:SetText(table.concat(values, "\n"))
    local Hc = bL:GetStringHeight() or (nRows * 16)
    local Lh = Hc / math.max(nRows, 1)
    local div = c:CreateTexture(nil, "ARTWORK")
    H.divc(div)
    div:SetPoint("TOPLEFT", c, "TOPLEFT", 168, -26)
    div:SetSize(1, math.max(Hc, Lh + 54) + 2)
    local dur = H.fs(c, 12, C.dim)
    dur:SetPoint("TOPLEFT", c, "TOPLEFT", 178, -28)
    dur:SetText(string.format(H.T("用时 %s"), H.mmss(s.seconds)))
    local rLab = H.fs(c, 12, C.dim)
    rLab:SetPoint("TOPLEFT", c, "TOPLEFT", 178, -28 - Lh)
    rLab:SetText(H.T("重置次数"))
    local hc = tonumber(s.hourCount) or 0
    local hl = tonumber(s.hourLimit) or 1
    local rBig = H.fs(c, 16, { 0.85, 0.72, 0.36 })
    rBig:SetPoint("TOPLEFT", rLab, "BOTTOMLEFT", 0, -1)
    rBig:SetText(tostring(hc) .. "/" .. tostring(hl))
    if hc > hl then
        rBig:SetTextColor(_G.DF_NS.VisualComp.RGB(0.90, 0.32, 0.30))
    elseif hc == hl then
        rBig:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.62, 0.20))
    else
        rBig:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.72, 0.36))
    end
    local rCd = H.fs(c, 12, C.dim)
    rCd:SetPoint("TOPLEFT", rBig, "BOTTOMLEFT", 0, -3)
    rCd:SetText(H.T(s.canEnter and "可进入" or "暂不可进入"))
    local height = 28 + math.max(Hc, Lh + 52) + 4
    if withBoss then
        height = height + 2 + H.bossEmbed(c, w, icon, -(height + 2))
    end
    c:SetSize(w, height)
    c.__title = title
    return c, height
end

function H.targetCard(parent, w, y)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    c:SetSize(w, 78)
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
        if Skin then Skin.Card(c, base, border, nil, true) end
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.11, 0.12, 0.14, 1))
    end
    local por = CreateFrame("Frame", nil, c)
    por:SetSize(32, 32)
    por:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -10)
    local pbg = por:CreateTexture(nil, "BACKGROUND")
    pbg:SetAllPoints()
    pbg:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.05, 0.06, 0.08, 1))
    local ptex = por:CreateTexture(nil, "ARTWORK")
    ptex:SetPoint("TOPLEFT", por, "TOPLEFT", 2, -2)
    ptex:SetPoint("BOTTOMRIGHT", por, "BOTTOMRIGHT", -2, 2)
    if SetPortraitTexture and UnitExists and UnitExists("target") then
        pcall(SetPortraitTexture, ptex, "target")
    else
        ptex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ptex) end
    local tag = H.fs(c, 12, { 0.85, 0.35, 0.35 })
    tag:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -46)
    tag:SetWidth(40)
    tag:SetJustifyH("CENTER")
    tag:SetText(H.T("导入目标"))
    local sn = (ns.DB and ns.DB().ui.statusCard and ns.DB().ui.statusCard.targetName) or H.T("未设置")
    local t = H.fs(c, 14, { 0.95, 0.96, 0.98 })
    t:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -9)
    t:SetText(string.format(H.T("标记目标  %s"), sn))
    local box = CreateFrame("Frame", nil, c, "BackdropTemplate")
    box:SetSize(w - 60, 22)
    box:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -30)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(box, 6, ns.hui.layer.L3, "both", true, 1)
        if Skin then Skin.Card(box, base, border, nil, true) end
    else
        box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        box:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.06, 0.07, 0.09, 1))
    end
    local bt = H.fs(box, 12, { 0.85, 0.85, 0.85 })
    bt:SetPoint("LEFT", box, "LEFT", 8, 0)
    bt:SetText(sn)
    local hint = H.fs(c, 12, C.dim)
    hint:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -56)
    hint:SetText(H.T("填好名字后，右键待办圆球"))
    c.__title = t
    return c, 78
end

function H.newInstBox(parent, x, y, w)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(w, 56)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        local fill = ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
        if fill then b.__dfWindowFill = fill end
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.10, 0.11, 0.13, 0.98))
    end
    if Skin and Skin.Register then Skin.Register(b, "hudWindow") end
    local zone = (GetRealZoneText and GetRealZoneText()) or H.T("当前副本")
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
    if ns.ZoneOrb and ns.ZoneOrb.SetRowArt then pcall(ns.ZoneOrb.SetRowArt, icon, zone) end
    local t1 = H.fs(b, 12, { 0.95, 0.96, 0.98 })
    t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
    t1:SetWidth(w - 68)
    t1:SetJustifyH("LEFT")
    t1:SetText(zone .. " " .. H.T("是新副本吗？") .. " (" .. string.format(H.T("本小时第 %d 次"), 1) .. ")")
    local labels = { { "是 60s", 74 }, { "不是", 46 }, { "永久关闭", 76 } }
    local bx = 58
    for _, l in ipairs(labels) do
        local bt = ns.CreateButton(b)
        bt:SetSize(l[2], 22)
        bt:SetPoint("TOPLEFT", b, "TOPLEFT", bx, -30)
        local f = bt:GetFontString()
        if f then f:SetFont(FONT, 12, ""); f:SetText(H.T(l[1])); f:SetTextColor(_G.DF_NS.VisualComp.RGB(0.85, 0.75, 0.45)) end
        bx = bx + l[2] + 6
    end
    return b, 64
end

function H.realBox(parent, x, y, w)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(w, 56)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        local fill = ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
        if fill then b.__dfWindowFill = fill end
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.10, 0.11, 0.13, 0.98))
    end
    if Skin and Skin.Register then Skin.Register(b, "hudWindow") end
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
    local cicon = ns.RealTrack and ns.RealTrack.CurIcon and ns.RealTrack.CurIcon()
    if type(cicon) == "number" and cicon > 0 then icon:SetTexture(cicon) elseif type(cicon) == "string" then icon:SetTexture(cicon) else icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02") end
    local t1 = H.fs(b, 12, { 1, 0.82, 0 })
    t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
    t1:SetWidth(w - 68)
    t1:SetJustifyH("LEFT")
    t1:SetText(H.T("拾取“盲眼猎手”雷亚尔"))
    local labels = { { "不再提示", 58 }, { "本次关闭", 140 } }
    for _, l in ipairs(labels) do
        local bt = ns.CreateButton(b)
        bt:SetSize(76, 22)
        bt:SetPoint("TOPLEFT", b, "TOPLEFT", l[2], -30)
        local f = bt:GetFontString()
        if f then f:SetFont(FONT, 12, ""); f:SetText(H.T(l[1])); f:SetTextColor(_G.DF_NS.VisualComp.RGB(0.80, 0.80, 0.80)) end
    end
    return b, 64
end

function H.toastBar(parent, x, y, text, on)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetHeight(28)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        b:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.12, 0.10, 0.06, 0.95))
    end
    local acc = { 0.85, 0.72, 0.36 }
    if ns.hui and ns.hui.ACCENT then acc = ns.hui.ACCENT end
    local fs = H.fs(b, 14, { acc[1], acc[2], acc[3] })
    fs:SetPoint("CENTER", b, "CENTER", 0, 0)
    fs:SetText(H.T(text))
    local w = (fs:GetStringWidth() or 60) + 30
    if w < 90 then w = 90 end
    if w > 320 then w = 320 end
    b:SetWidth(w)
    b:SetAlpha(on and 1 or 0.40)
    b.__title = fs
    return b, 28
end

function H.renderLiveTodo(pf, x, y, w)
    local Z = ns.ZoneHint
    local items = {}
    if Z and Z.Collect and Z.Context then
        local ok, res = pcall(Z.Collect, Z.Context())
        if ok and res and res.items then items = res.items end
    end
    local orbW = 44
    local panelX = x + orbW + 6
    local panelW = w - orbW - 6
    local total = 0
    for _, sec in ipairs(items) do total = total + #(sec.list or {}) end
    local orb = CreateFrame("Frame", nil, pf)
    orb:SetSize(orbW, orbW)
    orb:SetPoint("TOPLEFT", pf, "TOPLEFT", x, y - 4)
    local disc = orb:CreateTexture(nil, "BACKGROUND")
    disc:SetAllPoints()
    disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
    local ring = orb:CreateTexture(nil, "BORDER")
    ring:SetPoint("CENTER", orb, "CENTER", 0, 0)
    ring:SetSize(orbW + 8, orbW + 8)
    ring:SetAtlas("Talents-Main-Ring-c60")
    local oic = orb:CreateTexture(nil, "ARTWORK")
    oic:SetSize(28, 28)
    oic:SetPoint("CENTER", orb, "CENTER", 0, 0)
    oic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever")
    local badge = CreateFrame("Frame", nil, orb)
    badge:SetSize(20, 20)
    badge:SetPoint("TOPRIGHT", orb, "TOPRIGHT", 4, 4)
    local bd = badge:CreateTexture(nil, "BACKGROUND")
    bd:SetAllPoints()
    bd:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    bd:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x7F / 255, 0x1F / 255, 0x1F / 255, 1))
    local num = H.fs(badge, 12, { 1, 1, 1 })
    num:SetPoint("CENTER")
    num:SetFont(ns.FONT or FONT, 11, "OUTLINE")
    num:SetText(tostring(total))
    if total <= 0 then badge:Hide() end
    local panel = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    panel:SetPoint("TOPLEFT", pf, "TOPLEFT", panelX, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(panel, 8, "both", ns.hui.layer.L1)
    else
        panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        panel:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
    end
    local zone = (GetZoneText and GetZoneText()) or H.T("当前地图")
    if zone == "" then zone = H.T("当前地图") end
    local title = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    title:SetText(zone .. "   " .. string.format(H.T("本图待办 %d"), total))
    local cl = H.fs(panel, 15, { 0.72, 0.74, 0.78 })
    cl:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -13, -8)
    cl:SetText("×")
    local line = panel:CreateTexture(nil, "ARTWORK")
    H.divc(line)
    line:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -31)
    line:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -31)
    line:SetHeight(1)
    local ry = -34
    local iconSz = tonumber(H.zone().icon) or 32
    if iconSz < 12 then iconSz = 12 end
    if iconSz > 44 then iconSz = 44 end
    local textLeft = iconSz + 16
    for _, sec in ipairs(items) do
        local subs = sec.list or {}
        if #subs > 0 then
            if sec.title and sec.title ~= "" then
                local sh = H.fs(panel, 14, { 0.88, 0.78, 0.50 })
                sh:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, ry)
                sh:SetText(string.format(H.T("%s  %d 个"), H.T(sec.title), #subs))
                ry = ry - 20
            end
            for _, sub in ipairs(subs) do
                local rowH = math.max(44, iconSz + 12)
                local c = CreateFrame("Frame", nil, panel, "BackdropTemplate")
                c:SetSize(panelW - 16, rowH)
                c:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, ry - 2)
                if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
                    ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
                else
                    c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
                    c:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.11, 0.12, 0.14, 1))
                end
                local ibg = c:CreateTexture(nil, "ARTWORK")
                ibg:SetSize(iconSz, iconSz)
                ibg:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
                if sub.discTex then
                    pcall(function() ibg:SetTexture(sub.discTex) end)
                    ibg:SetTexCoord(0, 1, 0, 1)
                else
                    pcall(function() ibg:SetTexture(sub.icon or "Interface\\Icons\\INV_Misc_QuestionMark") end)
                    ibg:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                end
                local nm = sub.name or sub.title or "提醒"
                local tt = H.fs(c, 14, { 0.95, 0.96, 0.98 })
                tt:SetPoint("TOPLEFT", c, "TOPLEFT", textLeft, -6)
                tt:SetText(nm)
                local desc = sub.desc or sub.sub or sub.tip or sub.text
                if type(desc) == "string" and desc ~= "" then
                    local ss = H.fs(c, 12, C.dim)
                    ss:SetPoint("TOPLEFT", c, "TOPLEFT", textLeft, -26)
                    ss:SetWidth(panelW - textLeft - 40)
                    ss:SetJustifyH("LEFT")
                    ss:SetText(desc)
                end
                if sub.btn and sub.btn ~= "" then
                    local bg2 = H.fs(c, 12, { 0.85, 0.55, 0.45 })
                    bg2:SetPoint("RIGHT", c, "RIGHT", -8, 0)
                    bg2:SetText(sub.btn)
                end
                ry = ry - (rowH + 4)
            end
        end
    end
    if ry == -34 then
        local e = H.fs(panel, 12, C.dim)
        e:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, ry)
        e:SetText(H.T("当前没有待办提醒"))
        ry = ry - 20
    end
    local height = (-ry) + 10
    panel:SetSize(panelW, height)
    return height
end

function H.bossEmbed(host, w, icon, yBase)
    local demoSlug = "stratholme_service"
    local loot = ns.DungeonLoot and ns.DungeonLoot[demoSlug]
    local models = ns.BossModelDisplay and ns.BossModelDisplay[demoSlug]
    if type(loot) ~= "table" then
        local dd0 = ns.DungeonData and ns.DungeonData.dungeons
        if dd0 then for i = 1, #dd0 do if type(ns.DungeonLoot and ns.DungeonLoot[dd0[i].id]) == "table" then demoSlug = dd0[i].id; loot = ns.DungeonLoot[demoSlug]; models = ns.BossModelDisplay and ns.BossModelDisplay[demoSlug]; break end end end
    end
    loot = type(loot) == "table" and loot or {}
    local btn = CreateFrame("Frame", nil, host, "BackdropTemplate")
    btn:SetSize(40, 30)
    if icon then btn:SetPoint("TOP", icon, "BOTTOM", 0, -2) else btn:SetPoint("TOPLEFT", host, "TOPLEFT", 10, yBase) end
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        local base, border = ns.hui.BuildRoundedBG(btn, 5, ns.hui.layer.L1, "both", true, 1)
        if Skin then Skin.Card(btn, base, border, nil, true) end
    end
    local b1 = H.fs(btn, 12, { 0x46 / 255, 0xbf / 255, 0x72 / 255 })
    b1:SetPoint("TOP", btn, "TOP", 0, -4); b1:SetText("Boss")
    local b2 = H.fs(btn, 12, { 0x46 / 255, 0xbf / 255, 0x72 / 255 })
    b2:SetPoint("BOTTOM", btn, "BOTTOM", 0, 4); b2:SetText(H.T("详情"))
    local n = #loot
    local padL = 12
    local innerW = w - padL * 2
    local gap = 5
    local forced = tonumber(H.zone().bossCols) or 8
    if forced < 1 then forced = 8 end
    local cols = math.min(forced, n)
    if cols < 1 then cols = 1 end
    local cell = (innerW - (cols + 1) * gap) / cols
    if cell > 44 then cell = 44 end
    if cell < 12 then cell = 12 end
    local rowW = cols * cell + (cols - 1) * gap
    local startX = padL + (innerW - rowW) / 2
    local avY = yBase - 6
    local rowStep = cell + gap
    local killedSet = { [1] = true, [3] = true }
    local rows = math.ceil(n / cols)
    for i = 1, n do
        local bl = loot[i]
        local disp = models and models[bl[1]] or tonumber(bl[4])
        if not disp and ns.ZoneOrb and ns.ZoneOrb.BossFallbackIcon then disp = ns.ZoneOrb.BossFallbackIcon(bl[2] or bl[1]) end
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local av = CreateFrame("Frame", nil, host)
        av:SetSize(cell, cell)
        av:SetPoint("TOPLEFT", host, "TOPLEFT", startX + col * (cell + gap), avY - row * rowStep)
        local ring = av:CreateTexture(nil, "BACKGROUND")
        ring:SetAllPoints()
        ring:SetColorTexture(_G.DF_NS.VisualComp.RGB(0x46 / 255, 0xbf / 255, 0x72 / 255, 0.5))
        if ns.ZoneOrb and ns.ZoneOrb.BossRoundMask then pcall(ns.ZoneOrb.BossRoundMask, ring)
        elseif ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(ring) end
        local face = av:CreateTexture(nil, "ARTWORK")
        face:SetPoint("TOPLEFT", av, "TOPLEFT", 1, -1)
        face:SetPoint("BOTTOMRIGHT", av, "BOTTOMRIGHT", -1, 1)
        face:SetTexCoord(0, 1, 0, 1)
        if ns.ZoneOrb and ns.ZoneOrb.BossRoundMask then pcall(ns.ZoneOrb.BossRoundMask, face)
        elseif ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(face) end
        local okp = false
        if type(disp) == "string" then
            face:SetTexture(disp); face:SetTexCoord(0.07, 0.93, 0.07, 0.93); okp = true
        elseif disp and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
            okp = pcall(SetPortraitTextureFromCreatureDisplayID, face, disp)
        end
        if not okp then face:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark"); face:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
        if killedSet[i] then
            face:SetDesaturated(true); face:SetAlpha(0.55)
            local x = av:CreateTexture(nil, "OVERLAY")
            x:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CrossMark")
            x:SetPoint("CENTER", av, "CENTER", 0, 0)
            x:SetSize(math.max(cell - 4, 12), math.max(cell - 4, 12))
            x:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.95, 0.15, 0.15))
        end
    end
    local gridH = rows * rowStep - gap
    local cnt = H.fs(host, 12, C.dim)
    cnt:SetPoint("TOPLEFT", host, "TOPLEFT", padL, avY - gridH - 8)
    cnt:SetText(string.format(H.T("共 %d 个 Boss · 每行 %d 个 · 点头像看掉落"), n, cols))
    return 6 + gridH + 8 + 18 + 4
end

function H.remDrawer(pf, x, y, w, items, cards)
    local orbW = 44
    local panelX = x + orbW + 6
    local panelW = w - orbW - 6
    local onCount = 0
    for _, it in ipairs(items) do
        local v = H.zone()[it.key]
        if v == nil then v = it.dflt ~= false end
        if v then onCount = onCount + 1 end
    end
    local hdrH = 34
    local rowH = 46
    local footH = 40
    local total = hdrH + #items * rowH + footH + 4
    local orb = CreateFrame("Frame", nil, pf)
    orb:SetSize(orbW, orbW)
    orb:SetPoint("TOPLEFT", pf, "TOPLEFT", x, y - 4)
    local disc = orb:CreateTexture(nil, "BACKGROUND")
    disc:SetAllPoints()
    disc:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    disc:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x10 / 255, 0x13 / 255, 0x1A / 255, 1))
    local ring = orb:CreateTexture(nil, "BORDER")
    ring:SetPoint("CENTER", orb, "CENTER", 0, 0)
    ring:SetSize(orbW + 8, orbW + 8)
    ring:SetAtlas("Talents-Main-Ring-c60")
    local oic = orb:CreateTexture(nil, "ARTWORK")
    oic:SetSize(28, 28)
    oic:SetPoint("CENTER", orb, "CENTER", 0, 0)
    oic:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever")
    local badge = CreateFrame("Frame", nil, orb)
    badge:SetSize(20, 20)
    badge:SetPoint("TOPRIGHT", orb, "TOPRIGHT", 4, 4)
    local bd = badge:CreateTexture(nil, "BACKGROUND")
    bd:SetAllPoints()
    bd:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Common\\CheckDisc")
    bd:SetVertexColor(_G.DF_NS.VisualComp.RGB(0x7F / 255, 0x1F / 255, 0x1F / 255, 1))
    local num = H.fs(badge, 12, { 1, 1, 1 })
    num:SetPoint("CENTER")
    num:SetFont(ns.FONT or FONT, 11, "OUTLINE")
    num:SetText(tostring(onCount))
    if onCount <= 0 then badge:Hide() end
    local panel = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    panel:SetSize(panelW, total)
    panel:SetPoint("TOPLEFT", pf, "TOPLEFT", panelX, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        local fill = ns.hui.SkinPopup(panel, 8, "both", ns.hui.layer.L1)
        if fill then panel.__dfWindowFill = fill end
    else
        panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        panel:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
        panel:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    if Skin and Skin.Register then
        Skin.Register(panel, "window")
    end
    local zone = (GetZoneText and GetZoneText()) or ""
    if zone == "" then zone = H.T("当前地图") end
    local title = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    title:SetText(zone .. "   " .. string.format(H.T("本图待办 %d"), onCount))
    H.__remHdrTitle = title
    local hdrBtns = {}
    H.__remHdr = hdrBtns
    local function pvBtn(role, xoff, yoff, size)
        local bt = CreateFrame("Button", nil, panel, "BackdropTemplate")
        bt:SetSize(size, size)
        bt:SetPoint("TOPRIGHT", panel, "TOPRIGHT", xoff, yoff)
        bt:EnableMouse(false)
        if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(bt, { noFrame = true }) end
        if role == "close" then
            local old = bt:CreateTexture(nil, "ARTWORK")
            old:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close")
            old:SetSize(18, 18)
            old:SetPoint("CENTER")
            old:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.72, 0.74, 0.78))
            if Skin and Skin.Register then
                Skin.Register(bt, "close")
                if Skin.Suppress then Skin.Suppress(bt, old) end
            end
        elseif Skin and Skin.Register then
            Skin.Register(bt, role)
        end
        hdrBtns[#hdrBtns + 1] = bt
        return bt
    end
    pvBtn("close", 0, 3, 28)
    local manageHdr = pvBtn("icon", -30, -1, 20)
    manageHdr.tex = {}
    manageHdr.solid = true
    for i = 1, 3 do
        local yy = 4.5 - (i - 1) * 4.5
        local dot = manageHdr:CreateTexture(nil, "ARTWORK")
        dot:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51, 1))
        dot:SetSize(2.2, 2.2)
        dot:SetPoint("CENTER", manageHdr, "CENTER", -4.2, yy)
        manageHdr.tex[#manageHdr.tex + 1] = dot
        local bar = manageHdr:CreateTexture(nil, "ARTWORK")
        bar:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51, 1))
        bar:SetSize(7.2, 1.5)
        bar:SetPoint("CENTER", manageHdr, "CENTER", 0.8, yy)
        manageHdr.tex[#manageHdr.tex + 1] = bar
    end
    local function pvGlyph(bt, path)
        local tx = bt:CreateTexture(nil, "ARTWORK")
        tx:SetTexture(path)
        tx:SetSize(14, 14)
        tx:SetPoint("CENTER")
        tx:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.80, 0.69, 0.51, 1))
        bt.tex = { tx }
    end
    pvGlyph(pvBtn("icon", -60, -1, 20), "Interface\\AddOns\\DungeonsForever\\Media\\textures\\DF_Settings")
    local voiceOn = false
    if ns.ZoneHint and ns.ZoneHint.CFG then voiceOn = ns.ZoneHint.CFG().voice == true end
    local voiceHdr = pvBtn("icon", -90, -1, 20)
    pvGlyph(voiceHdr, voiceOn and "Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_voice_on.tga" or "Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_mute.tga")
    voiceHdr.muted = not voiceOn
    if not H.remPaintHeader then
        H.remPaintHeader = function()
            local native = Skin and Skin.IsActive()
            local r = native and 0.80 or 0.72
            local g = native and 0.69 or 0.74
            local b = native and 0.51 or 0.78
            for _, bt in ipairs(H.__remHdr or {}) do
                if bt.tex then
                    for _, tx in ipairs(bt.tex) do
                        if bt.solid then
                            tx:SetColorTexture(_G.DF_NS.VisualComp.RGB(r, g, b, 1))
                        else
                            if bt.muted then
                                tx:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.95, 0.32, 0.32, 0.98))
                            else
                                tx:SetVertexColor(_G.DF_NS.VisualComp.RGB(r, g, b, 1))
                            end
                            tx:SetSize(native and 14 or 16, native and 14 or 16)
                        end
                    end
                end
            end
            local t = H.__remHdrTitle
            if t then
                local host = t:GetParent()
                t:SetFont(ns.FONT, native and 15 or 14, "")
                t:ClearAllPoints()
                t:SetPoint("TOPLEFT", host, "TOPLEFT", 12, native and -5 or -9)
            end
        end
        if Skin and Skin.OnChange then Skin.OnChange(function() if H.remPaintHeader then H.remPaintHeader() end end) end
    end
    H.remPaintHeader()
    local line = panel:CreateTexture(nil, "ARTWORK")
    H.divc(line)
    line:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -31)
    line:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -8, -31)
    line:SetHeight(1)
    local ry = -hdrH
    local hasBoss = false
    for _, it in ipairs(items) do if it.key == "bossDrop" then hasBoss = true end end
    local bossOn = true
    if hasBoss then local v = H.zone().bossDrop; bossOn = (v == nil) and true or v end
    local bossHost
    for _, it in ipairs(items) do
        local c, hh = false, 0
        if it.key == "instCard" then
            c, hh = H.instCard(panel, panelW - 16, ry - 2, hasBoss and bossOn)
            bossHost = c
        elseif it.key == "bossDrop" then
            if bossHost then
                c, hh = bossHost, 0
            else
                c, hh = H.instCard(panel, panelW - 16, ry - 2, bossOn)
                bossHost = c
            end
        elseif it.key == "statusCard" then
            c, hh = H.targetCard(panel, panelW - 16, ry - 2)
        else
            c, hh = H.remPreviewRow(panel, it, panelW - 16, ry - 2)
        end
        if c then cards[it.key] = c end
        ry = ry - hh - (hh > 0 and 8 or 0)
    end
    panel:SetHeight((-ry) + footH)
    local labels = { "打开手册", "本次忽略", "永久忽略" }
    local bx = 8
    for _, lb in ipairs(labels) do
        local b = ns.CreateButton(panel)
        b:SetSize(76, 24)
        b:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", bx, 8)
        local f = b:GetFontString()
        if f then f:SetFont(FONT, 12, ""); f:SetTextColor(_G.DF_NS.VisualComp.RGB(0.8, 0.8, 0.8)); f:SetText(H.T(lb)) end
        bx = bx + 82
    end
    return total
end

function H.reminderTab(pf, w, items, title, extraRows)
    local leftW = math.floor(w * 0.52)
    local rightX = leftW + 8
    local rightW = w - rightX
    local cards = {}
    local toastItems, cardItems = {}, {}
    for _, it in ipairs(items) do
        if it.toast then
            toastItems[#toastItems + 1] = it
        elseif not it.noPreview then
            cardItems[#cardItems + 1] = it
        end
    end
    local tY = 0
    for _, it in ipairs(toastItems) do
        local v = H.zone()[it.key]
        if v == nil then v = it.dflt ~= false end
        local fr, h
        if it.key == "instToast" then
            fr, h = H.newInstBox(pf, 0, tY, leftW)
        elseif it.key == "realToast" then
            fr, h = H.realBox(pf, 0, tY, leftW)
        else
            fr, h = H.toastBar(pf, 0, tY, it.label, v)
        end
        fr:SetAlpha(v and 1 or 0.40)
        cards[it.key] = fr
        tY = tY - h
    end
    local ph = H.remDrawer(pf, 0, tY, leftW, cardItems, cards)
    local rows = {}
    for _, it in ipairs(items) do
        local function getv()
            local v = H.zone()[it.key]
            if v == nil then return it.dflt ~= false end
            return v
        end
        rows[#rows + 1] = {
            kind = "toggle", label = it.label, help = it.desc,
            get = getv,
            set = function(v) H.zone()[it.key] = v; H.zRefresh(); H.remAlpha(cards[it.key], v) end,
            countKey = H.zoneCounted(it.key) and it.key or nil,
        }
        if it.extra then rows[#rows + 1] = it.extra end
    end
    if extraRows then for _, r in ipairs(extraRows) do rows[#rows + 1] = r end end
    local yb = H.section(pf, -2, rightW, { title = "提醒开关", rows = rows, single = true }, rightX)
    for _, it in ipairs(items) do
        local v = H.zone()[it.key]
        if v == nil then v = it.dflt ~= false end
        H.remAlpha(cards[it.key], v)
    end
    return math.max(ph + 4 - tY, -yb + 2)
end

H.addPage("常规", "general", "常规", "界面缩放、快捷按钮栏与入口标签页的日常设置。", {
    { name = "界面", build = P.generalInterface },
})
H.addPage("常规", "quickbar", "快捷栏", "快捷按钮栏与主界面入口标签页。", {
    { name = "快捷栏", build = P.generalQuick },
})
H.addPage("常规", "appearance", "外观", Skin and "切换手册皮肤，调整主题色、图标描边与画面补偿。" or "主界面共用的主题色、图标描边与画面补偿。", {
    { name = "主题", build = P.appearanceTheme, preview = not Skin and "theme" },
    { name = "图标描边", build = P.appearanceRing, preview = "ring" },
    { name = "卡片对齐", build = P.appearanceCalib },
    { name = "画面补偿", build = P.appearanceComp },
})
H.addPage("功能", "enhance", "原生界面增强", "在暴雪原生界面上叠加的手册功能。", { { name = "职业", build = P.enhanceBook }, { name = "传承", build = P.enhanceLegacy }, { name = "拍卖·专业", build = P.enhanceAH }, { name = "背包", build = P.enhanceBag } })
H.addPage("功能", "tooltip", "提示框", "鼠标指向物品时，提示框里额外显示哪些信息。分专业 / 装备 / 板条箱·工匠文书 / 其他四组。", { { name = "专业", build = P.tooltipProf }, { name = "装备", build = P.tooltipGear }, { name = "板条箱 · 工匠文书", build = P.tooltipCrate }, { name = "其他", build = P.tooltipOther }, { name = "任务", build = P.tooltipQuest }, { name = "拍卖行", build = P.tooltipAH } })
H.addPage("功能", "modules", "模块加载", "各子模块（子插件）的加载开关，需重载界面生效。", { { name = "模块", build = P.modules } })
H.addPage("功能", "globalsearch", "全局搜索", "顶部常驻全局搜索条与搜索入口的开关。", { { name = "全局搜索", build = P.globalsearch } })
H.addPage("地图", "maps", "地图与标记", "副本地图与世界地图（任务图钉并入世界地图）。", {
    { name = "副本地图", build = P.mapsDungeon },
    { name = "世界地图", build = P.mapsWorld },
})
H.addPage("地图", "reminders", "地图待办提醒", "左侧为待办窗口的真实预览，右侧为对应开关，关闭项整行变暗。", {
    { name = "探索", build = function(pf, w) return H.reminderTab(pf, w, H.REM.explore, "待办 · 探索") end },
    { name = "职业", build = function(pf, w) return H.reminderTab(pf, w, H.REM.job, "待办 · 职业") end },
    { name = "副本", build = function(pf, w)
        local O = ns.ZoneOrb
        local cid = O and O.CurDungeonId and O.CurDungeonId()
        local n = 0
        if cid and type(ns.DungeonLoot) == "table" and type(ns.DungeonLoot[cid]) == "table" then n = #ns.DungeonLoot[cid] end
        for _, it in ipairs(H.REM.dungeon) do
            if it.key == "bossDrop" then
                if n > 0 then
                    it.label = string.format(H.T("Boss 详情（%d 个）"), n)
                    it.desc = string.format(H.T("本副本共 %d 个 Boss，副本追踪卡里点「Boss 详情」查看"), n)
                else
                    it.label = "Boss 详情"
                    it.desc = "进入有 Boss 数据的副本后，这里显示本副本 Boss 数量"
                end
            end
        end
        local zoneT = H.zone()
        local stepRow = { kind = "stepper", label = "每行 Boss 数量", min = 6, max = 10, step = 1, help = "控制真实卡里一行显示几个 Boss（6–10）",
            get = function() local v = tonumber(zoneT.bossCols) or 8; if v < 6 then v = 8 end; return v end,
            set = function(v)
                if v < 6 then v = 6 end
                if v > 10 then v = 10 end
                zoneT.bossCols = v
                if ns.ZoneOrb and ns.ZoneOrb.Refresh then pcall(ns.ZoneOrb.Refresh) end
                if H.zRefresh then pcall(H.zRefresh) end
                if C_Timer and C_Timer.After and H.rebuildCurrentTab then C_Timer.After(0, function() pcall(H.rebuildCurrentTab) end) end
            end }
        local toastRow = { kind = "select", label = "弹窗倒计时", help = "新副本提示在圆球上方停留多久（15 / 30 / 60 秒）", options = { { "15", "15 秒" }, { "30", "30 秒" }, { "60", "60 秒" } },
            get = function() local v = tonumber(H.zone().instToastSec) or 60; if v ~= 15 and v ~= 30 and v ~= 60 then v = 60 end; return tostring(v) end,
            set = function(v) H.zone().instToastSec = tonumber(v) or 60; H.zRefresh() end }
        return H.reminderTab(pf, w, H.REM.dungeon, "待办 · 副本", { stepRow, toastRow })
    end },
    { name = "副本任务", build = function(pf, w) return H.reminderTab(pf, w, H.REM.quest, "待办 · 副本任务") end },
    { name = "增益", build = function(pf, w) return H.reminderTab(pf, w, H.REM.gain, "待办 · 增益", { { kind = "button", label = "蹭帐篷密语", repaint = true, text = function() return string.format(H.T("第 %d 句"), tonumber(H.zone().tentText) or 1) end, onClick = function(self) local CW = ns.CampWatch; local texts = {}; if CW and CW.Texts then local ok, v = pcall(CW.Texts); if ok and type(v) == "table" then texts = v end end; if #texts == 0 then return end; local cur = tonumber(H.zone().tentText) or 1; local items = {}; for i = 1, #texts do items[i] = { text = texts[i], checked = (i == cur), func = function() local c = H.zone(); c.tentText = i; local fs = self.GetFontString and self:GetFontString(); if fs then fs:SetText(H.T(string.format(H.T("第 %d 句"), i))) end; if H.zRefresh then pcall(H.zRefresh) end end } end; if ns.hui and ns.hui.ShowMenu then ns.hui.ShowMenu(items, { owner = self, anchor = self, up = true }) end end }, { kind = "toggle", label = "食物语音", help = "开启后触发食物提醒时会语音播报一句", get = function() local v = H.zone().foodVoice; if v == nil then return true end; return v end, set = function(v) H.zone().foodVoice = v; if H.zRefresh then pcall(H.zRefresh) end end }, { kind = "toggle", label = "睡袋语音", help = "开启后触发睡袋提醒时会语音播报一句", get = function() local v = H.zone().restedVoice; if v == nil then return true end; return v end, set = function(v) H.zone().restedVoice = v; if H.zRefresh then pcall(H.zRefresh) end end } }) end },
    { name = "其它", build = function(pf, w) return H.reminderTab(pf, w, H.REM.other, "待办 · 其它") end },
    { name = "背包清理", build = P.bagCleanup },
    { name = "外观和提醒", build = function(pf, w)
        return H.reminderTab(pf, w, {
            { key = "onlyTodo", label = "仅有待办时显示", desc = "没有待办时隐藏圆形按钮", short = "隐", color = { 0.60, 0.60, 0.60 }, dflt = false, noPreview = true },
            { key = "noZonePopup", label = "进新场景不弹窗", desc = "进入新场景时不自动弹出待办窗口", short = "场", color = { 0.60, 0.80, 0.50 }, noPreview = true },
            { key = "noAutoPopup", label = "永久不弹窗", desc = "任何情况下都不自动弹出待办窗口（含新副本提示、蹭帐篷卡片、掉落提醒），只手动点圆球查看", short = "永", color = { 0.85, 0.45, 0.40 }, noPreview = true },
        }, "待办 · 外观和提醒", {
            { kind = "stepper", label = "待办图标大小", min = 12, max = 40, step = 4,
              get = function() return H.zone().icon or 32 end,
              set = function(v) H.zone().icon = v; if H.zRefresh then pcall(H.zRefresh) end; if ns.ZoneOrb and ns.ZoneOrb.Refresh then pcall(ns.ZoneOrb.Refresh) end; if H.rebuildCurrentTab and C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(H.rebuildCurrentTab) end) end end },
            { kind = "toggle", label = "可调整徽章数字大小", help = "开启后可用下面的数值调整待办圆球右上角数字的大小", get = function() return H.zone().badgeSizeOn ~= false end,
              set = function(v) H.zone().badgeSizeOn = v and true or false; if ns.ZoneOrb and ns.ZoneOrb.Refresh then pcall(ns.ZoneOrb.Refresh) end end },
            { kind = "stepper", label = "徽章数字大小（%）", min = 80, max = 200, step = 20,
              get = function() local v = tonumber(H.zone().badgeScale) or 10; if v < 8 then v = 8 end; if v > 20 then v = 20 end; return v * 10 end,
              set = function(v) v = math.floor(((tonumber(v) or 100) / 10) + 0.5); if v < 8 then v = 8 end; if v > 20 then v = 20 end; H.zone().badgeScale = v; if ns.ZoneOrb and ns.ZoneOrb.Refresh then pcall(ns.ZoneOrb.Refresh) end end },
        })
    end },
})
H.addPage("系统", "keybinds", "快捷键", "打开 / 关闭主界面的按键绑定。", { { name = "快捷键", build = P.keybinds } })
H.addPage("系统", "misc", "其它", "音效、小地图与杂项。", { { name = "其它", build = P.misc2 } })

local function pageByKey(key)
    for _, p in ipairs(pages) do if p.key == key then return p end end
    return nil
end

function H.ensureFrame(page, ti)
    local ck = page.key .. "#" .. ti
    if tabFrames[ck] then return tabFrames[ck] end
    local pf = CreateFrame("Frame", nil, contentChild)
    pf:SetPoint("TOPLEFT", contentChild, "TOPLEFT", 0, 0)
    pf:SetWidth(SCROLL_W)
    local bodyTop = -2
    local pv = page.tabs[ti].preview
    if pv then
        local ny = H.preview(pf, -2, SCROLL_W, pv)
        bodyTop = ny - 6
    end
    local body = CreateFrame("Frame", nil, pf)
    body:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, bodyTop)
    body:SetWidth(SCROLL_W)
    body.__page = pf
    pf.__body = body
    pf.__bodyTop0 = bodyTop
    pf.__ti = ti
    local prevBuilding = H.building
    H.building = { page = page, ti = ti, tabName = page.tabs[ti].name }
    local h = page.tabs[ti].build(body, SCROLL_W)
    H.building = prevBuilding
    body:SetHeight(h)
    pf:SetHeight(-bodyTop + h + 4)
    tabFrames[ck] = pf
    return pf
end

function H.renderTabs(page, layoutOnly)
    if not layoutOnly then
        for _, b in ipairs(tabButtons) do b:Hide() end
    end
    if not Skin then tabButtons = {} end
    local native = Skin and Skin.IsActive()
    if #page.tabs <= 1 then return end
    local x = 0
    for i, t in ipairs(page.tabs) do
        local bt = tabButtons[i]
        if not bt then
            bt = ns.CreateButton(tabBar)
            if Skin then Skin.Register(bt, "tab", {tabRow = true}) end
            bt:SetScript("OnClick", function() ping(); SW.SelectTab(i) end)
            tabButtons[i] = bt
        end
        local fs = bt.GetFontString and bt:GetFontString()
        local tw = 72
        if fs then
            fs:SetFont(native and Skin.TabFont() or FONT, native and 13 or 14, "")
            fs:SetText(H.T(t.name))
            local sw = tonumber(fs:GetStringWidth()) or 40
            tw = native and math.max(68, math.ceil(sw) + 28) or math.max(72, sw + 30)
        end
        bt:SetSize(tw, 26)
        bt:ClearAllPoints()
        bt:SetPoint("TOPLEFT", tabBar, "TOPLEFT", x, 0)
        bt:Show()
        if ns.hui and ns.hui.SetButtonSelected then
            ns.hui.SetButtonSelected(bt, i == currentTab, "tab")
        end
        if native then Skin.Refresh(bt) end
        x = x + tw + (native and 4 or 8)
    end
end

function H.closeOverlays()
    if not (Skin and Skin.IsActive()) then return end
    ns.hui.HideHandbookMenu(win)
    H.closeQuickPicker()
    H.hideDrop()
    H.closeSeeAll()
end

function SW.SelectTab(ti)
    if not currentPage or not currentPage.tabs[ti] then return end
    H.closeOverlays()
    currentTab = ti
    SW.currentTab = ti
    if H.detachMiniMap then H.detachMiniMap() end
    for _, tt in ipairs(H.activeTips or {}) do H.tipSetShown(tt, false) end
    for ck, f in pairs(tabFrames) do
        if f:GetParent() == contentChild then f:Hide() end
    end
    local pf = H.ensureFrame(currentPage, ti)
    if Skin then H.layoutSettings(pf,Skin.IsActive()) end
    pf:Show()
    if pf.__enhPaint then pcall(pf.__enhPaint) end
    if pf.__tips then
        for _, tt in ipairs(pf.__tips) do H.tipSetShown(tt, (win and win:IsShown()) and true or false) end
    end
    contentChild:SetHeight(pf:GetHeight())
    contentScroll:SetVerticalScroll(0)
    if searchBox and searchBox.GetText then
        local q = searchBox:GetText() or ""
        if q ~= "" and not H.searchActive then H.filter(pf, q) end
    end
    H.renderTabs(currentPage)
    if H.detachMiniMap then H.detachMiniMap() end
    if ns.MapWindowModule and ns.MapWindowModule.EndRenderPreview then
        pcall(ns.MapWindowModule.EndRenderPreview)
    end
    if SW.curKey == "maps" and currentTab == 1 and SW.mapHolder and ns.MapWindowModule and ns.MapWindowModule.RenderPreview then
        local ih = SW.mapHolder
        C_Timer.After(0.05, function()
            if currentTab == 1 and SW.curKey == "maps" and ih and ih:IsShown() then
                pcall(ns.MapWindowModule.RenderPreview, ih, "shapers_terrace", ih:GetWidth() or 700, ih:GetHeight() or 268)
                if H.drawSelf then H.drawSelf(ih, ih:GetWidth() or 700, ih:GetHeight() or 268) end
            end
        end)
    elseif SW.selfMark then
        SW.selfMark:Hide()
    end
end

local navSel

local function setActiveNav(key)
    local native = Skin and Skin.IsActive()
    for k, b in pairs(navButtons) do
        if Skin then Skin.Select(b, k == key) end
        if b.fs and not native then
            if k == key then b.fs:SetTextColor(1, 1, 1)
            else b.fs:SetTextColor(_G.DF_NS.VisualComp.RGB(C.nav[1], C.nav[2], C.nav[3])) end
        end
    end
    local sel = navButtons[key]
    if sel and navSel and not native then
        navSel:ClearAllPoints()
        navSel:SetPoint("TOPLEFT", sel, "TOPLEFT", 0, 0)
        navSel:SetSize(sel:GetWidth(), sel:GetHeight())
        if ns.hui and ns.hui.SetButtonSelected then pcall(ns.hui.SetButtonSelected, navSel, true, "tab") end
        navSel:Show()
    elseif navSel then
        navSel:Hide()
    end
end

function SW.Select(key)
    local p = pageByKey(key)
    if not p then return end
    currentPage = p
    SW.curKey = key
    titleFS:SetText(H.T(p.title))
    subFS:SetText(H.T(p.sub or ""))
    if H.syncPageMaster then H.syncPageMaster() end
    currentTab = 1
    SW.SelectTab(1)
    setActiveNav(key)
end

local function buildNav()
    local groups, order = {}, {}
    for _, p in ipairs(pages) do
        if not groups[p.group] then groups[p.group] = {}; order[#order + 1] = p.group end
        table.insert(groups[p.group], p)
    end
    if Skin then
        navSel = CreateFrame("Button", nil, sidebar, "BackdropTemplate")
        navSel.__dfSkinIgnore = true
        ns.hui.SkinButton(navSel)
    else
        navSel = ns.CreateButton(sidebar)
    end
    navSel:SetSize(LEFT_W - 20, 26)
    navSel:EnableMouse(false)
    if navSel.SetFrameLevel then navSel:SetFrameLevel(1) end
    navSel:Hide()
    local y = -6
    for _, gname in ipairs(order) do
        local gl = H.fs(sidebar, 12, C.dim)
        gl:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 16, y)
        gl:SetText(H.T(gname))
        y = y - 20
        for _, p in ipairs(groups[gname]) do
            local bt = CreateFrame("Button", nil, sidebar)
            bt:SetSize(LEFT_W - 20, 26)
            bt:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 10, y)
            if bt.SetFrameLevel then bt:SetFrameLevel(2) end
            local fs = H.fs(bt, 14, C.nav)
            fs:SetPoint("LEFT", bt, "LEFT", 12, 0)
            fs:SetText(H.T(p.title))
            bt.fs = fs
            if Skin then Skin.Register(bt, "nav", {caption = fs}) end
            bt:SetScript("OnClick", function() ping(); SW.Select(p.key) end)
            navButtons[p.key] = bt
            y = y - 27
        end
        y = y - 4
    end
end

local function nativeScrollBar(view,all)
    local bar = CreateFrame("Slider", nil, all and H.seeFrame or win)
    bar:SetOrientation("VERTICAL")
    bar:SetPoint("TOPLEFT", view, "TOPRIGHT", 1, -4)
    bar:SetPoint("BOTTOMLEFT", view, "BOTTOMRIGHT", 1, 4)
    bar:SetWidth(9)
    bar:SetThumbTexture("Interface\\Buttons\\WHITE8X8")
    bar:GetThumbTexture():SetSize(8, 32)
    bar:SetValueStep(1)
    bar:Hide()
    Skin.Register(bar, "scroll")
    local syncing
    local function sync()
        local limit = view:GetVerticalScrollRange() or 0
        if limit <= 0 or not Skin.IsActive() or H.seeFrame:IsShown() ~= all then bar:Hide(); return end
        syncing = true
        bar:SetMinMaxValues(0, limit)
        bar:SetValue(view:GetVerticalScroll())
        syncing = nil
        bar:Show()
    end
    bar:SetScript("OnValueChanged", function(_, value)
        if not syncing and bar:IsShown() then view:SetVerticalScroll(value) end
    end)
    view:HookScript("OnVerticalScroll", function()
        if bar:IsShown() and not syncing then
            syncing = true
            bar:SetValue(view:GetVerticalScroll())
            syncing = nil
        end
    end)
    view:HookScript("OnScrollRangeChanged", sync)
    H.seeFrame:HookScript("OnShow", sync)
    H.seeFrame:HookScript("OnHide", sync)
    return sync
end

local function buildWindow()
    win = CreateFrame("Frame", "DungeonsForeverSettingsFrame", UIParent, "BackdropTemplate")
    win:SetSize(WIN_W, WIN_H)
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetPoint("CENTER")
    win:SetScript("OnDragStart", function(self) self:StartMoving() end)
    win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    win:Hide()
    if not win.__escReg then
        win.__escReg = true
        ns.RegisterSpecialFrame("DungeonsForeverSettingsFrame")
    end
    win:SetScript("OnHide", function()
        H.closeOverlays()
        if H.detachMiniMap then H.detachMiniMap() end
        if SW.selfMark then SW.selfMark:Hide() end
        if ns.MapWindowModule and ns.MapWindowModule.EndRenderPreview then
            pcall(ns.MapWindowModule.EndRenderPreview)
        end
    end)
    win:HookScript("OnHide", function() for _, tt in ipairs(H.activeTips or {}) do H.tipSetShown(tt, false) end end)
    win:HookScript("OnShow", function()
        for _, tt in ipairs(H.activeTips or {}) do H.tipSetShown(tt, false) end
        if currentPage and currentTab and tabFrames[currentPage.key .. "#" .. currentTab] and tabFrames[currentPage.key .. "#" .. currentTab].__tips and win:IsShown() then for _, tt in ipairs(tabFrames[currentPage.key .. "#" .. currentTab].__tips) do H.tipSetShown(tt, true) end end
        if C_Timer and C_Timer.After and H.rebuildCurrentTab then
            C_Timer.After(0, function() if win:IsShown() and H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end end)
        end
    end)
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(win, 10, nil, ns.hui.layer and ns.hui.layer.L1 or nil)
        if ns.hui.SkinShadow then ns.hui.SkinShadow(win) end
    else
        win:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        win:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.08, 0.09, 0.11, 0.98))
        win:SetBackdropBorderColor(1, 1, 1, 0.10)
    end

    local brand = H.fs(win, 15, { 0.95, 0.96, 0.98 })
    brand:SetPoint("TOPLEFT", win, "TOPLEFT", 18, -14)
    brand:SetText(H.T("无限副本手册"))
    local bs = H.fs(win, 12, C.dim)
    bs:SetPoint("TOPLEFT", brand, "BOTTOMLEFT", 0, -2)
    bs:SetText(H.T("设置"))

    local vline = win:CreateTexture(nil, "ARTWORK")
    H.divc(vline)
    vline:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W, -12)
    vline:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", LEFT_W, FOOT_H)
    vline:SetWidth(1)

    titleFS = H.fs(win, 22, { 0.96, 0.93, 0.86 })
    titleFS:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W + 20, -14)
    subFS = H.fs(win, 12, C.dim)
    subFS:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -4)
    subFS:SetWidth(WIN_W - LEFT_W - 40)
    subFS:SetJustifyH("LEFT")

    H.pageMaster = CreateFrame("Frame", nil, win)
    H.pageMaster:SetSize(200, 26)
    H.pageMaster:SetPoint("LEFT", titleFS, "RIGHT", 16, 0)
    H.pageMasterLabel = H.fs(H.pageMaster, 14, C.hdr)
    H.pageMasterLabel:SetPoint("LEFT", H.pageMaster, "LEFT", 0, 0)
    H.pageMasterTog = CreateFrame("CheckButton", nil, H.pageMaster)
    H.pageMasterTog:SetSize(40, 20)
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(H.pageMasterTog, 36, 20, { keepPill = true }) end
    H.pageMasterTog:SetPoint("LEFT", H.pageMasterLabel, "RIGHT", 10, 0)
    H.pageMasterTog:SetScript("OnClick", function(self)
        local m = currentPage and H.PAGE_MASTERS[currentPage.key]
        if not m then return end
        ping()
        m.set(not (m.get() and true or false))
        self:SetChecked(m.get() and true or false)
        if H.syncPageMaster then H.syncPageMaster() end
    end)
    H.pageMaster:Hide()

    local close = CreateFrame("Button", nil, win, "BackdropTemplate")
    close:SetSize(30, 30)
    close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -8, -8)
    if ns.hui and ns.hui.SkinButton then ns.hui.SkinButton(close, { noFrame = true }) end
    local cx = H.fs(close, 16, C.dim)
    cx:SetPoint("CENTER")
    cx:SetText("×")
    close:SetScript("OnClick", function() ping(); SW.Close() end)

    searchBox = CreateFrame("EditBox", nil, win)
    searchBox:SetSize(260, 24)
    searchBox:SetPoint("TOPRIGHT", win, "TOPRIGHT", -50, -14)
    searchBox:SetAutoFocus(false)
    searchBox:SetFont(FONT, 14, "")
    searchBox:SetTextInsets(11, 10, 0, 0)
    searchBox:SetTextColor(_G.DF_NS.VisualComp.RGB(C.txt[1], C.txt[2], C.txt[3]))
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(searchBox, 8, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", false)
    end
    local shHolderFrame = CreateFrame("Frame", nil, win)
    shHolderFrame:SetAllPoints(searchBox)
    shHolderFrame:SetFrameLevel(searchBox:GetFrameLevel() + 5)
    searchHolder = H.fs(shHolderFrame, 12, C.note)
    searchHolder:SetDrawLayer("OVERLAY", 7)
    searchHolder:SetPoint("LEFT", shHolderFrame, "LEFT", 12, 0)
    searchHolder:SetText(H.T("搜索全部设置：例如 提示框 / 缩放 / 图钉"))
    searchBox:SetScript("OnTextChanged", function(self)
        local q = self:GetText() or ""
        searchHolder:SetShown(q == "")
        H.globalSearch(q)
    end)
    searchBox:SetScript("OnEscapePressed", function(self)
        if H.dropShown() then
            H.hideDrop()
        elseif Skin and Skin.IsActive() and H.seeFrame:IsShown() then
            H.closeSeeAll()
        else
            self:SetText("")
            self:ClearFocus()
        end
    end)
    searchBox:SetScript("OnEnterPressed", function(self)
        if H.dropShown() and #H.matches > 0 then
            local sel = H.sel
            if sel < 1 or sel > #H.matches then sel = 1 end
            H.jump(H.matches[sel].rec)
        elseif (self:GetText() or "") ~= "" then
            H.openSeeAll()
        end
    end)
    searchBox:SetScript("OnEditFocusGained", function() H.buildIndex() end)
    searchBox:SetScript("OnEditFocusLost", function()
        if not (H.dropFrame and H.dropFrame:IsMouseOver()) then H.hideDrop() end
    end)
    searchBox:SetScript("OnTabPressed", function() H.hideDrop() end)
    searchBox:SetScript("OnArrowPressed", function(self, key)
        if not H.dropShown() then
            if (self:GetText() or "") ~= "" then H.globalSearch(self:GetText()) end
            return
        end
        local n = math.min(#H.matches, H.DROP_ROWS)
        if n <= 0 then return end
        if key == "UP" then
            H.sel = H.sel - 1
            if H.sel < 1 then H.sel = n end
        elseif key == "DOWN" then
            H.sel = H.sel + 1
            if H.sel > n then H.sel = 1 end
        end
        H.paintLit()
    end)

    tabBar = CreateFrame("Frame", nil, win)
    tabBar:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W + 20, -62)
    tabBar:SetSize(WIN_W - LEFT_W - 40, 28)

    sidebar = CreateFrame("Frame", nil, win)
    sidebar:SetWidth(LEFT_W)
    sidebar:SetPoint("TOPLEFT", win, "TOPLEFT", 0, -50)
    sidebar:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 0, FOOT_H)

    contentScroll = CreateFrame("ScrollFrame", nil, win)
    contentScroll:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W + SIDE_GAP, -96)
    contentScroll:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -14, FOOT_H + SIDE_GAP)
    contentScroll:EnableMouseWheel(true)
    contentScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxr = self:GetVerticalScrollRange() or 0
        if maxr <= 0 then return end
        local cur = (self:GetVerticalScroll() or 0) - delta * 40
        self:SetVerticalScroll(math.max(0, math.min(maxr, cur)))
    end)
    contentChild = CreateFrame("Frame", nil, contentScroll)
    contentChild:SetWidth(SCROLL_W)
    contentChild:SetHeight(10)
    contentScroll:SetScrollChild(contentChild)

    H.buildSearchUI()

    local footLine = win:CreateTexture(nil, "ARTWORK")
    H.divc(footLine)
    footLine:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 12, FOOT_H)
    footLine:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, FOOT_H)
    footLine:SetHeight(1)

    local function footBtn(text, w, x, onClick, color)
        local bt = ns.CreateButton(win)
        bt:SetSize(w, 24)
        bt:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", x, 14)
        local fs = bt:GetFontString()
        if fs then fs:SetFont(FONT, 14, ""); fs:SetText(H.T(text)); if color then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end end
        if color then
            bt.__huiKeepTextColor = true
            bt:HookScript("OnEnter", function() if fs then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end end)
            bt:HookScript("OnLeave", function() if fs then fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3])) end end)
        end
        if Skin then Skin.Register(bt,"action",{size = 13}) end
        bt:SetScript("OnClick", function() ping(); onClick() end)
        return bt
    end
    footBtn("关闭", 80, -14, function() SW.Close() end)
    footBtn("重置本页", 96, -102, function() local ok = H.resetTab and H.resetTab(SW.curKey, SW.currentTab); if ok then H.rebuildCurrentTab(); if H.syncPageMaster then pcall(H.syncPageMaster) end; H.showToast("本页已恢复默认") else H.showToast("部分项目需在对应专用面板重置") end end)
    footBtn("重置全部设置", 110, -206, function() if H.confirmResetAll then H.confirmResetAll() end end, {0.95, 0.36, 0.36})

    buildNav()
    if Skin then
        Skin.settings = win
        Skin.Register(win, "window")
        Skin.Register(brand, "title", {size = 14})
        Skin.Register(titleFS, "title", {size = 16})
        Skin.Register(tabBar, "divider", {extend = 10})
        Skin.Register(close, "close")
        Skin.Suppress(close, cx)
        Skin.Register(searchBox, "search", { edit = searchBox })
        local glass = shHolderFrame:CreateTexture(nil, "ARTWORK")
        glass:SetPoint("LEFT", shHolderFrame, "LEFT", 9, 0)
        glass:SetSize(14, 14)
        local atlasInfo = C_Texture and C_Texture.GetAtlasInfo
        local withGlass = atlasInfo and atlasInfo("common-search-magnifyingglass") ~= nil
        if withGlass then glass:SetAtlas("common-search-magnifyingglass", false) end
        local stone = win:CreateTexture(nil, "BACKGROUND", nil, -4)
        stone:SetPoint("TOPLEFT", win, "TOPLEFT", 5, -23)
        stone:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -1, 0)
        if atlasInfo and atlasInfo("UI-Background-Rock-Brown") then
            stone:SetAtlas("UI-Background-Rock-Brown", false)
            stone:SetDesaturated(true)
        else
            stone:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.08, 0.08, 0.08, 1))
        end
        stone:SetVertexColor(_G.DF_NS.VisualComp.RGB(0.43, 0.43, 0.41))
        stone:SetAlpha(0.62)
        local emblem = win:CreateTexture(nil, "ARTWORK")
        emblem:SetPoint("TOPLEFT", win, "TOPLEFT", 15, -25)
        emblem:SetSize(22, 22)
        emblem:SetTexture("Interface\\AddOns\\DungeonsForever\\Media\\Brand\\DungeonsForever.blp")
        local syncBar = nativeScrollBar(contentScroll,false)
        local syncResults = nativeScrollBar(H.seeScroll,true)
        local function applyLook()
            local native = Skin.IsActive()
            H.layoutGen = (H.layoutGen or 0) + 1
            brand:ClearAllPoints()
            bs:ClearAllPoints()
            close:ClearAllPoints()
            if native then
                brand:SetPoint("CENTER", win, "TOP", 0, -11)
                bs:SetPoint("LEFT", emblem, "RIGHT", 8, 0)
                close:SetSize(28, 28)
                close:SetPoint("TOPRIGHT", win, "TOPRIGHT", 0, 3)
            else
                brand:SetPoint("TOPLEFT", win, "TOPLEFT", 18, -14)
                bs:SetPoint("TOPLEFT", brand, "BOTTOMLEFT", 0, -2)
                close:SetSize(30, 30)
                close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -8, -8)
            end
            brand:SetDrawLayer("OVERLAY", native and 4 or 0)
            tabBar:SetHeight(native and 26 or 28)
            tabBar:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W + 20, native and -63 or -62)
            titleFS:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W + 20, native and -24 or -14)
            subFS:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, native and -3 or -4)
            if native then
                vline:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.68,0.61,0.5,0.35))
                footLine:SetColorTexture(_G.DF_NS.VisualComp.RGB(0.68,0.61,0.5,0.35))
            else
                H.divc(vline)
                H.divc(footLine)
            end
            vline:SetPoint("TOPLEFT", win, "TOPLEFT", LEFT_W, native and -22 or -12)
            searchBox:SetSize(native and 284 or 260, native and 22 or 24)
            searchBox:SetPoint("TOPRIGHT", win, "TOPRIGHT", native and -18 or -50, native and -22 or -14)
            searchBox:SetTextInsets(native and withGlass and 28 or 11, 10, 0, 0)
            searchHolder:SetPoint("LEFT", shHolderFrame, "LEFT", native and withGlass and 28 or 12, 0)
            stone:SetShown(native)
            emblem:SetShown(native)
            glass:SetShown(native and withGlass)
            if currentPage then
                local pf = tabFrames[currentPage.key .. "#" .. currentTab]
                if pf then
                    local offset = contentScroll:GetVerticalScroll()
                    H.layoutSettings(pf,native)
                    contentChild:SetHeight(pf:GetHeight())
                    local limit = math.max(0,pf:GetHeight()-contentScroll:GetHeight())
                    contentScroll:SetVerticalScroll(math.min(offset,limit))
                end
                H.renderTabs(currentPage, true)
                setActiveNav(currentPage.key)
            end
            H.fitResultHeader(native)
            for _,row in ipairs(H.dropRows) do H.fitResult(row,native) end
            for _,row in ipairs(H.seeRows) do H.fitResult(row,native) end
            H.paintLit()
            syncBar()
            syncResults()
        end
        Skin.OnChange(applyLook)
        ns.hui.OnThemeChange(refreshAppearance)
        if Skin.IsActive() then applyLook() else stone:Hide(); glass:Hide(); emblem:Hide() end
    end
    SW.Select("general")
end

function SW.Open()
    if not win then buildWindow() end
    win:Show()
    win:Raise()
    if ns.CloseSettings then pcall(ns.CloseSettings) end
    if ns.CloseQuestPinSettings then pcall(ns.CloseQuestPinSettings) end
    if ns.CloseExploreMapSettings then pcall(ns.CloseExploreMapSettings) end
end

function SW.Close()
    if H.detachMiniMap then H.detachMiniMap() end
    if SW.selfMark then SW.selfMark:Hide() end
    if ns.MapWindowModule and ns.MapWindowModule.EndRenderPreview then
        pcall(ns.MapWindowModule.EndRenderPreview)
    end
    for _, tt in ipairs(H.activeTips or {}) do H.tipSetShown(tt, false) end
    if win then win:Hide() end
end

function SW.IsOpen()
    return (win and win:IsShown()) and true or false
end

function SW.Toggle()
    if win and win:IsShown() then SW.Close() else SW.Open() end
end

function SW.IsShown()
    return win and win:IsShown() and true or false
end

function SW.SetSearch(q)
    if not searchBox then return end
    searchBox:SetText(q or "")
    H.globalSearch(q or "")
end

function SW.SearchSettings(q)
    H.buildIndex()
    return H.search(q or "")
end

function SW.PrewarmIndex()
    H.buildIndex()
end

function SW.IsIndexReady()
    return H.indexReady == true
end

function SW.JumpSetting(rec)
    H.jump(rec)
end

function SW.SettingValue(rec)
    return H.valueText(rec)
end

if SlashCmdList and type(SlashCmdList) == "table" then
    SLASH_DUNGEONSFOREVERSETTINGS1 = "/dfset"
    SLASH_DUNGEONSFOREVERSETTINGS2 = "/dfsettings"
    SlashCmdList["DUNGEONSFOREVERSETTINGS"] = function() SW.Toggle() end
end
