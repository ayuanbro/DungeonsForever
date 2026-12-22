local _, ns = ...
if type(ns) ~= "table" or not ns.IsTitan then ns = _G.DF_NS end

if not ns or not ns.IsTitan then return end

local FONT = ns.FONT

-- 非中文界面：文案经 ns.L 查表，并替换英文字体缺失的符号；中文界面原样返回
-- Non-Chinese UI: look text up in ns.L and swap glyphs the English font lacks; Chinese UI gets it back untouched
local function T(s)
    if not ns.WIDE_UI or type(s) ~= "string" then return s end
    s = ns.L[s]
    return ns.Sym and ns.Sym(s) or s
end

local SW = {}
ns.SettingsWindow = SW

local C = {
    txt = { 0.90, 0.90, 0.90 },
    dim = { 0.58, 0.60, 0.64 },
    hdr = { 0.88, 0.77, 0.52 },
    note = { 0.55, 0.58, 0.62 },
    nav = { 0.74, 0.76, 0.80 },
    white = { 1, 1, 1 },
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
        set = function(v) local c = H.tip(); c.global = v; if ns.TipLines and ns.TipLines.RefreshPreview then pcall(ns.TipLines.RefreshPreview) end end },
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
    H.pageMasterLabel:SetText(T(m.label))
    H.pageMasterTog:SetChecked(m.get() and true or false)
    H.pageMaster:Show()
end

local function ping()
    if ns.PlaySound then ns.PlaySound(1) end
end

function H.fs(parent, size, color, flags)
    local t = parent:CreateFontString(nil, "OVERLAY")
    t:SetFont(FONT, size, flags or "")
    if color then t:SetTextColor(color[1], color[2], color[3]) end
    return t
end

function H.divc(t)
    local d = ns.hui and ns.hui.layer and ns.hui.layer.DIV
    if d then t:SetColorTexture(d[1], d[2], d[3], d[4]) else t:SetColorTexture(0.106, 0.125, 0.161, 1) end
end

function H.card(parent, x, y, w)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    f:SetWidth(w)
    f:SetHeight(10)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(f, 8, ns.hui.layer.L2, "both", true, 1)
    else
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        f:SetBackdropColor(0.10, 0.11, 0.13, 1)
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
                    ns.ConfirmReload(T("「") .. nm .. T("」已开启，重载界面后生效"))
                else
                    ns.ConfirmReload(T("「") .. nm .. T("」已关闭，重载后整套不再加载"))
                end
            end
        end
    end
    H.applyQuick()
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
    l:SetText(spec.label)
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        local reserve = spec.countKey and 108 or 52
        if spec.inlineHelp then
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
        hl:SetText(spec.help)
        r.__helpFS = hl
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
    l:SetText(spec.text or "")
    r.__noteFS = l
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
    local function labelOf(v)
        for _, o in ipairs(spec.options) do if o[1] == v then return o[2] end end
        return tostring(v)
    end
    local function paint()
        local fs = btn:GetFontString()
        if fs then fs:SetFont(FONT, 14, ""); fs:SetText(labelOf(spec.get and spec.get())); if ns.WIDE_UI and ns.FitFS then ns.FitFS(fs, bw - 10, 9) end end
    end
    paint()
    btn:SetScript("OnClick", function(self)
        ping()
        if not (ns.hui and ns.hui.ShowMenu) then return end
        local cur = spec.get and spec.get()
        local items = {}
        for _, o in ipairs(spec.options) do
            local val = o[1]
            items[#items + 1] = { text = o[2], checked = (cur == val), func = function() if spec.set then spec.set(val) end paint(); H.__last = spec; if H.onChange then H.onChange() end end }
        end
        ns.hui.ShowMenu(items, { owner = self, anchor = self })
    end)
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(spec.label)
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 52)
        hl:SetJustifyH("LEFT")
        hl:SetText(spec.help)
        r.__helpFS = hl
    end
    r.__labelFS = l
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
    edit:SetTextColor(C.txt[1], C.txt[2], C.txt[3])
    edit:EnableMouse(true)
    edit:Hide()
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(edit, 6, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", false)
    end
    valFS:EnableMouse(true)
    valFS:SetScript("OnEnter", function()
        valFS:SetTextColor(C.hdr[1], C.hdr[2], C.hdr[3])
    end)
    valFS:SetScript("OnLeave", function()
        valFS:SetTextColor(C.txt[1], C.txt[2], C.txt[3])
    end)
    local function setText(bt, s)
        local fs = bt:GetFontString()
        if fs then fs:SetFont(FONT, 14, ""); fs:SetText(s) end
    end
    setText(plus, "+")
    setText(minus, "-")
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
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(spec.label)
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 100)
        hl:SetJustifyH("LEFT")
        hl:SetText(spec.help)
        r.__helpFS = hl
    end
    r.__labelFS = l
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
            fs:SetText(T(txt or "打开"))
        end
    end
    paint()
    if spec.onButton then spec.onButton(btn) end
    btn:SetScript("OnClick", function()
        ping()
        if spec.onClick then spec.onClick(btn) end
        if spec.repaint then paint() end
    end)
    local l = H.fs(r, 14, C.txt)
    l:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -5)
    l:SetText(spec.label)
    if spec.help then
        local hl = H.fs(r, 12, C.dim)
        hl:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3)
        hl:SetWidth(w - 154)
        hl:SetJustifyH("LEFT")
        hl:SetText(spec.help)
        r.__helpFS = hl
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
    l:SetText(spec.label)
    local x = 6
    local y = -26
    for _, o in ipairs(spec.options) do
        local bt = CreateFrame("Button", nil, r)
        bt:SetSize(18, 18)
        bt:SetPoint("TOPLEFT", r, "TOPLEFT", x, y)
        local dot = bt:CreateTexture(nil, "ARTWORK")
        dot:SetAllPoints()
        dot:SetColorTexture(o[3][1], o[3][2], o[3][3])
        local ring = bt:CreateTexture(nil, "OVERLAY")
        ring:SetPoint("TOPLEFT", bt, "TOPLEFT", -2, 2)
        ring:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", 2, -2)
        ring:SetColorTexture(0, 0, 0, 0.35)
        ring:SetDrawLayer("BACKGROUND")
        bt:SetScript("OnClick", function()
            ping()
            if spec.set then spec.set(o[1]) end
            H.__last = spec; if H.onChange then H.onChange() end
            for _, b in ipairs(spec.__dots or {}) do b.hl:Hide() end
            bt.hl:Show()
        end)
        local hl = bt:CreateTexture(nil, "OVERLAY")
        hl:SetPoint("TOPLEFT", bt, "TOPLEFT", -3, 3)
        hl:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", 3, -3)
        hl:SetColorTexture(1, 1, 1, 0.9)
        hl:SetDrawLayer("OVERLAY", 7)
        hl:Hide()
        bt.hl = hl
        spec.__dots = spec.__dots or {}
        spec.__dots[#spec.__dots + 1] = bt
        x = x + 24
    end
    r.__labelFS = l
    return r
end

-- 非中文界面：行的文案在建行前统一查表（搜索索引也因此是译文）
-- Non-Chinese UI: translate a row's text once before it is built, so the search index holds the translation too
function H.loc(spec)
    if not ns.WIDE_UI or type(spec) ~= "table" or spec.__loc then return end
    spec.__loc = true
    spec.label = T(spec.label)
    spec.help = T(spec.help)
    if type(spec.text) == "string" then spec.text = T(spec.text) end
    if type(spec.options) == "table" then
        for _, o in ipairs(spec.options) do
            if type(o) == "table" then o[2] = T(o[2]) end
        end
    end
end

-- 非中文界面：译文更长，标签放不下先缩字号，说明文字折行时把行加高
-- Non-Chinese UI: text runs longer, so shrink a label that does not fit and grow the row when its help wraps
function H.fitRow(rf, kind, w)
    local res
    if kind == "toggle" then res = 52
    elseif kind == "select" then res = math.max(72, math.min(96, math.floor(w * 0.42))) + 14
    elseif kind == "stepper" then res = 122
    elseif kind == "button" then res = 154 end
    if res and rf.__labelFS and ns.FitFS then ns.FitFS(rf.__labelFS, w - res - 6, 10) end
    local nt = rf.__noteFS
    if nt and nt.GetStringHeight and rf.__h then
        local need = math.ceil(nt:GetStringHeight() or 0) + 10
        if need > rf.__h then
            rf.__h = need
            rf:SetHeight(need)
        end
    end
    local hl = rf.__helpFS
    if hl and hl.GetStringHeight and rf.__h then
        local extra = math.ceil((hl:GetStringHeight() or 0) - 13)
        if extra > 0 then
            rf.__h = rf.__h + extra
            rf:SetHeight(rf.__h)
        end
    end
end

function H.row(card, spec, w)
    H.loc(spec)
    local kind = spec.kind
    local rf
    if kind == "note" then rf = H.note(card, spec, w)
    elseif kind == "toggle" then rf = H.toggle(card, spec, w)
    elseif kind == "select" then rf = H.select(card, spec, w)
    elseif kind == "stepper" then rf = H.stepper(card, spec, w)
    elseif kind == "button" then rf = H.button(card, spec, w)
    elseif kind == "swatch" then rf = H.swatch(card, spec, w)
    else rf = H.note(card, spec, w) end
    if rf and ns.WIDE_UI then H.fitRow(rf, kind, w) end
    if rf and spec.dim then
        rf:SetAlpha(0.40)
        rf.__dim = true
    end
    if rf and H.building and H.indexing and kind ~= "note" then H.recordIndex(rf, spec) end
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
    if rec.kind == "button" then return T("动作") end
    if not rec.get then return "" end
    local ok, v = pcall(rec.get)
    if not ok then return "" end
    if rec.kind == "toggle" then
        if v then return T("开") end
        return T("关")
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
        parts[#parts + 1] = "|cffffd100" .. string.sub(text, s, e) .. "|r"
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
    return table.concat(parts, " ")
end

function H.recordIndex(rf, spec)
    local b = H.building
    if not b or not spec or not spec.label then return end
    H.index[#H.index + 1] = {
        pageKey = b.page.key,
        pageTitle = b.page.title,
        group = b.page.group,
        ti = b.ti,
        tabName = b.tabName,
        section = b.section or "",
        kind = spec.kind,
        label = spec.label,
        help = spec.help,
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
    H.building = { page = page, ti = ti, tabName = page.tabs[ti].name }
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

function H.paintLit()
    if not H.dropRows then return end
    for i, row in ipairs(H.dropRows) do
        if row.hl then row.hl:SetShown(row:IsShown() and i == H.sel) end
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
                row.valFS:SetText(H.valueText(rec))
                row:Show()
            else
                row.rec = nil
                row:Hide()
            end
        end
        H.dropFoot.fs:SetText(T("查看全部 ") .. n .. T(" 项结果  ·  上下键选择 · Enter 跳转 · Esc 关闭"))
        H.layoutDrop(shown)
        if H.sel < 1 then H.sel = 1 end
        if H.sel > shown then H.sel = shown end
    end
    H.paintLit()
end

function H.globalSearch(q)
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
        t:SetColorTexture(0.95, 0.78, 0.35, 0.30)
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
        local secok = (not rec.section or rec.section == "") or (card.__secTitle == rec.section)
        for _, r in ipairs({ card:GetChildren() }) do
            if r.__label == rec.label then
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
    hl:SetColorTexture(0.83, 0.66, 0.33, 0.12)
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
    go:SetText(T("跳转 >"))
    row.goFS = go
    row:SetScript("OnClick", function() if row.rec then H.jump(row.rec) end end)
    row:SetScript("OnEnter", function() if row.rec then row.hl:Show() end end)
    row:SetScript("OnLeave", function() if row.hl then row.hl:Hide() end end)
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
        f:SetBackdropColor(0.08, 0.09, 0.11, 0.99)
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
        bfs:SetText(T("返回"))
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

function H.closeSeeAll()
    if H.seeFrame then H.seeFrame:Hide() end
end

function H.openSeeAll()
    if not H.seeFrame then H.buildSeeAll() end
    local q = (searchBox and searchBox:GetText()) or ""
    local toks = H.effectiveTokens(q)
    local matches = H.search(q)
    H.hideDrop()
    H.seeTitle:SetText(T("搜索：") .. (q ~= "" and q or T("（空）")))
    local sub = #matches .. T(" 项设置匹配")
    if #toks > 0 then sub = sub .. T("（关键词：") .. table.concat(toks, " / ") .. T("）") end
    H.seeSub:SetText(sub)
    local entries = {}
    if #matches == 0 then
        entries[1] = { header = true, title = T("没有找到匹配的设置。") }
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
            row.labelFS:SetTextColor(0.88, 0.77, 0.52)
            row.labelFS:SetText(e.title)
            row.crumbFS:SetText("")
            row.valFS:SetText("")
            row.goFS:SetText("")
            row.rec = nil
        else
            row:SetHeight(34)
            row.labelFS:SetFont(FONT, 14, "")
            row.labelFS:SetTextColor(0.93, 0.94, 0.96)
            row.labelFS:SetText(H.markText(e.rec.label, toks))
            row.crumbFS:SetText(e.rec.section or "")
            row.valFS:SetText(H.valueText(e.rec))
            row.goFS:SetText(T("跳转 >"))
            row.rec = e.rec
        end
        row:SetPoint("TOPLEFT", H.seeChild, "TOPLEFT", 0, -y)
        row:Show()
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
        df:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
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
        hl:SetColorTexture(0.83, 0.66, 0.33, 0.18)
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
        row:SetScript("OnClick", function() if row.rec then H.jump(row.rec) end end)
        row:SetScript("OnEnter", function() H.sel = idx; H.paintLit() end)
        H.dropRows[i] = row
    end
    local empty = H.fs(df, 12, C.dim)
    empty:SetPoint("TOPLEFT", df, "TOPLEFT", 12, -14)
    empty:SetWidth(356)
    empty:SetJustifyH("LEFT")
    empty:SetText(T("没有找到匹配的设置，试试更短的关键词、英文或拼音首字母。"))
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

function H.section(pf, y, w, sec, xoff)
    local card = H.card(pf, xoff or 0, y, w)
    card.__isSection = true
    sec.title = T(sec.title)
    if H.building then H.building.section = sec.title end
    card.__secTitle = sec.title
    local hd = H.fs(card, 14, C.hdr)
    hd:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -10)
    hd:SetText(sec.title)
    if sec.masterGet then
        local cb = CreateFrame("CheckButton", nil, card)
        cb:SetSize(36, 20)
        if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(cb, 36, 20) end
        cb:SetPoint("TOPRIGHT", card, "TOPRIGHT", -(PAD + 4), -8)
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
    local colY = {}
    for i = 1, ncols do colY[i] = -hdrH end
    local idx = 0
    for _, spec in ipairs(sec.rows) do
        if spec.full then
            local top = colY[1]
            for i = 2, ncols do if colY[i] < top then top = colY[i] end end
            local rf = H.row(card, spec, w - PAD * 2)
            rf:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, top)
            for i = 1, ncols do colY[i] = top - rf.__h end
        else
            idx = idx + 1
            local col = ((idx - 1) % ncols) + 1
            local x = PAD + (col - 1) * (colW + GAP)
            local rf = H.row(card, spec, colW)
            rf:SetPoint("TOPLEFT", card, "TOPLEFT", x, colY[col])
            colY[col] = colY[col] - rf.__h
        end
    end
    local bottom = colY[1]
    for i = 2, ncols do if colY[i] < bottom then bottom = colY[i] end end
    local height = (-bottom) + PAD
    card:SetHeight(height)
    return y - height - 8
end

function H.previewTheme(pf, y, w)
    local card = H.card(pf, 0, y, w)
    card:SetHeight(100)
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -10)
    t:SetText(T("示例控件 · 强调色随主题实时变化"))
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
        l:SetText(T(labs[i]))
    end
    local lab = H.fs(card, 12, C.note)
    lab:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 14, 8)
    lab:SetText(T("这些就是插件里真实使用的开关样式。"))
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
    nameFS:SetText(T("物品 #") .. id)
    local ilvlFS = H.fs(card, 12, C.dim)
    ilvlFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -4)
    ilvlFS:SetText("")
    local modeFS = H.fs(card, 12, C.txt)
    modeFS:SetPoint("TOP", icon, "BOTTOM", 0, -8)
    modeFS:SetText(T(modeLabel or ""))
    local function paint()
        local nm, _, q, ilvl
        if C_Item and C_Item.GetItemInfo then nm, _, q, ilvl = C_Item.GetItemInfo(id) end
        local iconPath
        if C_Item and C_Item.GetItemInfoInstant then iconPath = select(5, C_Item.GetItemInfoInstant(id)) end
        if iconPath then tex:SetTexture(iconPath); tex:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
        if nm then nameFS:SetText(nm) end
        local r, g, b = 1, 1, 1
        if ns.hui and ns.hui.QColor then r, g, b = ns.hui.QColor(q or 3) end
        nameFS:SetTextColor(r, g, b)
        if ring then ring:SetVertexColor(r, g, b) end
        if ilvl and ilvl > 0 then ilvlFS:SetText(T("物品等级 ") .. ilvl) else ilvlFS:SetText("") end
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
    t:SetText(T("图标描边预览 · 三种样式（真实 5人本掉落装备卡，图标已按插件规则裁剪圆角）"))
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
    t:SetText(T("提示框预览（原生 · 真实物品）：5人本掉落装备"))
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
            if ns.TipLines and ns.TipLines.HookTip then pcall(ns.TipLines.HookTip, tt) end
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
    lab:SetText(T("以上均为客户端原生提示框；开启对应内容开关后，会在真实物品提示里追加相应行。"))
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
    t:SetText(T("预览（原生 · 真实物品）"))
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
    if ns.TipLines and ns.TipLines.HookTip then pcall(ns.TipLines.HookTip, tt) end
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
    lab:SetText(T("以上为客户端原生提示框；开启右侧对应开关后，会在真实物品提示里追加相应行。"))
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
    t:SetText(T("预览（原生 · 真实物品）"))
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
        if ns.TipLines and ns.TipLines.HookTip then pcall(ns.TipLines.HookTip, tt) end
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
    lab:SetText(T("以上为客户端原生提示框；开启右侧对应开关后，会在真实物品提示里追加相应行。"))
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
    t:SetText(T("地图待办提醒预览"))
    local orb = CreateFrame("Frame", nil, card)
    orb:SetSize(48, 48)
    orb:SetPoint("TOPLEFT", card, "TOPLEFT", 30, -36)
    local oc = orb:CreateTexture(nil, "ARTWORK")
    oc:SetAllPoints()
    oc:SetColorTexture(0.78, 0.62, 0.26, 0.95)
    local on = H.fs(orb, 18, { 0, 0, 0 })
    on:SetPoint("CENTER")
    on:SetText("3")
    local ol = H.fs(card, 12, C.note)
    ol:SetPoint("TOP", orb, "BOTTOM", 0, -6)
    ol:SetText(T("待办圆球"))
    local box = CreateFrame("Frame", nil, card, "BackdropTemplate")
    box:SetSize(w - 150, ch - 40)
    box:SetPoint("TOPLEFT", card, "TOPLEFT", 110, -30)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(box, 6, ns.hui.layer.L3, "both", true, 1)
    else
        box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        box:SetBackdropColor(0.09, 0.10, 0.12, 1)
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
        l:SetText(T(ln[1]))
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
    group, title, sub = T(group), T(title), T(sub)
    for _, t in ipairs(tabs) do t.name = T(t.name) end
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
        e:SetText(T("快捷栏当前为空"))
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
        panel:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
    end
    local t = H.fs(panel, 14, C.hdr)
    t:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    t:SetText(T("快捷栏（真实内容）"))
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
            toast:SetBackdropColor(amber[1], amber[2], amber[3], amber[4])
            toast:SetBackdropBorderColor(1, 0.82, 0.35, 0.9)
        end
        local toastText = toast:CreateFontString(nil, "OVERLAY")
        toastText:SetFont(ns.FONT, 13, "")
        toastText:SetPoint("LEFT", toast, "LEFT", 16, 0)
        toastText:SetPoint("RIGHT", toast, "RIGHT", -16, 0)
        toastText:SetJustifyH("CENTER")
        toastText:SetTextColor(1, 0.90, 0.62)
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
    H.__settToastText:SetText(text)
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
        end
    elseif pageKey == "maps" then
        local d = H.dg()
        if ti == 1 then
            d.mapBossHidden = nil; d.mapQuestHidden = nil; d.mapNoteHidden = nil; d.mapOtherHidden = nil
            d.mapSelfHidden = nil; d.mapRoutePal = nil; d.mapRouteThin = nil; d.mapNoSize = nil; d.mapStep = nil; d.mapRouteStyle = nil
            d.mapSkin = nil; d.mapWinScale = nil; d.miniAlpha = nil; d.autoMini = nil; d.mKeyOpen = nil; d.closeToMini = nil
            if H.db() then H.db().mapLocSize = nil end
            if H.applyMapFlags then pcall(H.applyMapFlags) end
            if H.applyRouteCfg then pcall(H.applyRouteCfg) end
            if ns.MapWindowModule and ns.MapWindowModule.ApplyMapKey then pcall(ns.MapWindowModule.ApplyMapKey) end
            return true
        elseif ti == 2 then
            d.mapQuestPinsCfg = nil
            if H.applyMapFlags then pcall(H.applyMapFlags) end
            return true
        end
    elseif pageKey == "tooltip" then
        local c = H.tip()
        local keys
        if ti == 1 then keys = { "matPrice", "prodPrice", "prodOwnOnly", "disenchant", "disenchantEnchOnly" }
        elseif ti == 2 then keys = { "ilvl", "bis", "bisScore", "wish", "src", "vendorRec", "quest" }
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
        db2.ui.spellEnh = nil; db2.ui.talentEnh = nil; db2.ui.legacyEnh = nil; db2.ui.mapEntry = nil; db2.ui.instanceMap = nil; db2.ui.ahScan = nil
        if ns.SetSpellEnh then pcall(ns.SetSpellEnh, true) end
        if ns.SetMapEntry then pcall(ns.SetMapEntry, true) end
        if ns.SetInstanceMap then pcall(ns.SetInstanceMap, true) end
        if ns.SetAHScan then pcall(ns.SetAHScan, true) end
        return true
    end
    return false
end

function H.rebuildCurrentTab()
    local key = SW.curKey
    local ti = SW.currentTab or 1
    local ck = tostring(key) .. "#" .. ti
    local old = tabFrames[ck]
    if old then
        if old.Hide then old:Hide() end
        if old.SetParent then pcall(old.SetParent, old, nil) end
        tabFrames[ck] = nil
    end
    if SW.SelectTab then pcall(SW.SelectTab, ti) end
end

function H.confirmResetAll()
    if not StaticPopupDialogs["DF_RESET_ALL_CONFIRM"] then
        StaticPopupDialogs["DF_RESET_ALL_CONFIRM"] = {
            text = T("确定要把全部设置恢复成默认吗？此操作不可撤销。"),
            button1 = T("确定"),
            button2 = T("取消"),
            OnAccept = function()
                if H.resetAll then pcall(H.resetAll) end
                if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end
                if H.syncPageMaster then pcall(H.syncPageMaster) end
                if H.refreshQuick then pcall(H.refreshQuick) end
                if H.showToast then H.showToast(T("全部设置已恢复默认")) end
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
        if cc then fill:SetVertexColor(cc.r, cc.g, cc.b, 1) else fill:SetVertexColor(0.2, 0.85, 1, 1) end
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
        card:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
    end
    local zn = (GetRealZoneText and GetRealZoneText()) or T("副本地图")
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    t:SetText(T("副本地图 · ") .. zn .. T("（真实地图）"))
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
                    bg:SetVertexColor(0.08, 0.09, 0.12, 1)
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
                        d:SetVertexColor(0.95, 0.75, 0.30, 1)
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
                        d:SetVertexColor(0.40, 0.85, 0.90, 1)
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
                                dot:SetColorTexture(0.95, 0.70, 0.20, 0.9)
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
        card:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
    end
    local t = H.fs(card, 12, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -9)
    t:SetText(T(pins and "副本地图 · 图钉示意（真实地图）" or "副本地图 · 内容示意（真实地图）"))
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
                    dot:SetVertexColor(1, 0.82, 0, 1)
                else
                    dot:SetVertexColor(0.15, 0.82, 0.78, 1)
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

function H.showQuickDunPopup(anchorBtn)
    local function q() return H.quick() end
    local pad, gap, cols, rowH = 10, 6, 4, 22
    local AC = (ns.hui and ns.hui.ACCENT) or { 0.27, 0.75, 0.45 }
    local function applyCheck(cell, on)
        if on then
            if cell.ring then cell.ring:Hide() end
            if cell.disc then cell.disc:Show(); cell.disc:SetVertexColor(AC[1], AC[2], AC[3]) end
            if cell.tick then cell.tick:Show(); cell.tick:SetVertexColor(1, 1, 1, 1) end
        else
            if cell.ring then cell.ring:Show(); cell.ring:SetVertexColor(0.42, 0.41, 0.38, 0.9) end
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
            pop:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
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
        if UISpecialFrames then
            local has = false
            for _, n in ipairs(UISpecialFrames) do if n == "DFQuickDunPop" then has = true end end
            if not has then table.insert(UISpecialFrames, "DFQuickDunPop") end
        end
    end
    local list = {}
    for _, d in ipairs((ns.DungeonData and ns.DungeonData.dungeons) or {}) do
        local key = d.key or d.id or d.name
        if key ~= nil and d.name then list[#list + 1] = { key = key, name = d.name or d.cn or tostring(key) } end
    end
    local avail = (UIParent:GetWidth() or 1000) - 40
    local popW = math.min(4 * 118 + 2 * pad + 3 * gap, avail)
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
        tx:SetText(it.name)
        if tx.GetStringWidth and ((tx:GetStringWidth() or 0) > (cellW - 30)) then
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
            if H.__quickDunLabel then H.__quickDunLabel:SetText((ns.WIDE_UI and (c2 > 0 and string.format(T("已选 %d 个"), c2) or T("未选择"))) or (c2 > 0 and ("已选 " .. c2 .. " 个") or "未选择")) end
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
        { kind = "button", label = "选择要显示的 5 人本", repaint = true, stack = true, text = function() local c = 0; local s = q().customDungeons or {}; for _ in pairs(s) do c = c + 1 end; if ns.WIDE_UI then return c > 0 and string.format(T("已选 %d 个"), c) or T("未选择") end; return c > 0 and ("已选 " .. c .. " 个") or "未选择" end, onButton = function(btn) H.__quickDunBtn = btn; H.__quickDunLabel = btn:GetFontString() end, onClick = function(self) local pop = H.__quickDunPop; if pop and pop:IsShown() then pop:Hide() else H.showQuickDunPopup(self) end end },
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

P.appearanceTheme = function(pf, w)
    local y = -2
    local themes = { { "green", "绿", { 0.27, 0.75, 0.45 } }, { "youfeng", "青绿", { 0.38, 0.82, 0.49 } }, { "zhangliangying", "金棕", { 0.89, 0.73, 0.35 } }, { "orange", "橙", { 0.93, 0.64, 0.39 } }, { "orangered", "橙红", { 0.91, 0.49, 0.36 } }, { "red", "红", { 0.89, 0.36, 0.35 } }, { "pink", "暗粉", { 0.94, 0.66, 0.74 } }, { "tonghang", "青蓝", { 0.44, 0.79, 0.86 } }, { "qq", "湖蓝", { 0.44, 0.70, 0.88 } } }
    y = H.section(pf, y, w, { title = "主题色", rows = {
        { kind = "swatch", full = true, label = "主题配色", options = themes,
          get = function() local db = ns.DB(); return (db.libHUI and db.libHUI.colorTheme) or "green" end,
          set = function(v) if ns.hui and ns.hui.ApplyColorTheme then ns.hui.ApplyColorTheme(v) end end },
    } })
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

P.appearanceCalib = function(pf, w)
    local y = -2
    local card = H.card(pf, 0, y, w)
    local pad = 16
    local t = H.fs(card, 14, C.hdr)
    t:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -10)
    t:SetText(T("卡片与文字对齐"))
    local desc = H.fs(card, 12, C.dim)
    desc:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -34)
    desc:SetWidth(w - pad * 2)
    desc:SetJustifyH("LEFT")
    desc:SetText(T("对照下面这行，把卡片调到与文字上下齐平。"))
    local host = CreateFrame("Frame", nil, card)
    host:SetSize(math.min(388, w - pad * 2), 34)
    host:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -60)
    local main = H.fs(host, 14, { 0.95, 0.96, 0.98 })
    main:SetPoint("LEFT", host, "LEFT", 0, 0)
    main:SetText(T("寻找背包"))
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
            if ns.hui and ns.hui.PaintSolidChip then ns.hui.PaintSolidChip(chip, T("可共享"), { 0.45, 0.86, 0.55 }) end
        end
        val:SetText(string.format(T("当前偏移 %+.2f"), dy()))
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
    hint:SetText(T("默认已对齐，一般不用动；只有换到字形差别很大的字体时才需微调。"))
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

P.enhance = function(pf, w)
    local y = -2
    y = H.section(pf, y, w, { title = "原生界面增强", rows = {
        { kind = "toggle", label = "技能页增强", get = function() return ns.SpellEnhOn and ns.SpellEnhOn() end, set = function(v) if ns.SetSpellEnh then ns.SetSpellEnh(v) end end },
        { kind = "toggle", label = "天赋页增强", help = "重载生效", inlineHelp = true, get = function() return ns.TalentEnhOn and ns.TalentEnhOn() end, set = function(v) if ns.SetTalentEnh then ns.SetTalentEnh(v) end end },
        { kind = "toggle", label = "地图增强", get = function() return ns.MapEntryOn and ns.MapEntryOn() end, set = function(v) if ns.SetMapEntry then ns.SetMapEntry(v) end end },
        { kind = "toggle", label = "传承点增强", help = "重载生效", inlineHelp = true, get = function() return ns.LegacyEnhOn and ns.LegacyEnhOn() end, set = function(v) if ns.SetLegacyEnh then ns.SetLegacyEnh(v) end end },
        { kind = "toggle", label = "副本内地图", get = function() return ns.InstanceMapOn and ns.InstanceMapOn() end, set = function(v) if ns.SetInstanceMap then ns.SetInstanceMap(v) end end },
        { kind = "toggle", label = "背包提升箭头", get = function() return ns.BagArrow and ns.BagArrow.On and ns.BagArrow.On() end, set = function(v) if ns.BagArrow and ns.BagArrow.SetOn then ns.BagArrow.SetOn(v) end end },
        { kind = "button", label = "箭头作用范围",
          text = function() local s = (ns.BagArrow and ns.BagArrow.Scope and ns.BagArrow.Scope()) or "cur"; if s == "all" then return "任一专精" elseif s == "manual" then return "跟随选择" end return "当前天赋" end,
          onClick = function() if ns.BagArrow and ns.BagArrow.CycleScope then ns.BagArrow.CycleScope() end end, repaint = true },
        { kind = "toggle", label = "拍卖行扫描", get = function() return ns.AHScanOn and ns.AHScanOn() end, set = function(v) if ns.SetAHScan then ns.SetAHScan(v) end end },
        { kind = "toggle", label = "专业页·价格卡", help = "专业窗口左下角显示拍卖行价/成本/收益", inlineHelp = true, get = function() return ns.TradePriceOn and ns.TradePriceOn() end, set = function(v) if ns.SetTradePrice then ns.SetTradePrice(v) end end },
        { kind = "toggle", label = "专业页·材料单价", help = "材料行右侧显示 数量×单价=总价", inlineHelp = true, get = function() return ns.TradeMatPriceOn and ns.TradeMatPriceOn() end, set = function(v) if ns.SetTradeMatPrice then ns.SetTradeMatPrice(v) end end },
    } })
    return -y + 6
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
        rows[#rows + 1] = { kind = "toggle", label = label, help = T("子插件 ") .. folder, get = function() return H.quick().tabs[k] ~= false end, set = function(v) H.setTab(k, v) end }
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
    local yPin = H.section(pf, y, rightW, { title = "图钉显示", single = true, rows = pinRows }, mapW + GAP)
    local yRoute = H.section(pf, yPin, rightW, { title = "路线设置", single = true, rows = routeRows }, mapW + GAP)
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
        holder:SetPoint("TOPLEFT", pf, "TOPLEFT", 0, y)
        if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
            ns.hui.SkinPopup(holder, 8, "both", ns.hui.layer.L2)
        end
        local ht = H.fs(holder, 12, C.hdr)
        ht:SetPoint("TOPLEFT", holder, "TOPLEFT", 12, -9)
        ht:SetText(T("副本地图 · 塑造者之台"))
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
    y = H.section(pf, y, w, { title = "副本地图", cols = 3, rows = {
        { kind = "select", label = "大地图皮肤", options = { { "native", "原生" }, { "hui", "现代" }, { "auto", "自适应" } },
          get = function() return H.dg().mapSkin or "auto" end, set = function(v) H.dg().mapSkin = v end },
        { kind = "stepper", label = "大地图窗口缩放", min = 75, max = 150, step = 5, unit = "%",
          get = function() return math.floor((H.dg().mapWinScale or 1) * 100 + 0.5) end, set = function(v) H.dg().mapWinScale = v / 100 end },
        { kind = "select", label = "迷你地图透明度", options = { { "0.4", "40%" }, { "0.5", "50%" }, { "0.6", "60%" }, { "0.7", "70%" }, { "0.8", "80%" }, { "0.9", "90%" }, { "1.0", "100%" } },
          get = function() return tostring(H.dg().miniAlpha or 0.6) end, set = function(v) H.dg().miniAlpha = tonumber(v) or 0.6 end },
        { kind = "toggle", label = "副本内自动打开迷你地图", get = function() return H.dg().autoMini ~= false end, set = function(v) H.dg().autoMini = v end },
        { kind = "toggle", label = "M 键打开副本地图", get = function() return H.dg().mKeyOpen ~= false end, set = function(v) H.dg().mKeyOpen = v; if ns.MapWindowModule and ns.MapWindowModule.ApplyMapKey then pcall(ns.MapWindowModule.ApplyMapKey) end end },
        { kind = "toggle", label = "关闭大地图时打开迷你窗口", get = function() return H.dg().closeToMini ~= false end, set = function(v) H.dg().closeToMini = v end },
    } })
    return -y + 6
end

P.mapsPins = function(pf, w)
    local y = -2
    local function qc() local c = H.dg().mapQuestPinsCfg; if type(c) ~= "table" then c = {}; H.dg().mapQuestPinsCfg = c end; if type(c.scope) ~= "table" then c.scope = {} end; return c end
    local function questOn() return H.dg().mapQuestPins ~= false end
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
        if H.rebuildCurrentTab then pcall(H.rebuildCurrentTab) end
    end
    local function dsub(rows)
        local on = questOn()
        for _, r in ipairs(rows) do r.dim = not on end
        return rows
    end
    y = H.section(pf, y, w, { title = "任务图钉", cols = 3, rows = {
        { kind = "toggle", full = true, label = "启用任务图钉", help = "总开关：关闭后，副本地图与大地图上的任务图钉一律不再显示（下面的细节设置保留，重新打开即恢复）", get = questOn, set = setQuestOn },
    } })
    y = H.section(pf, y, w, { title = "显示", cols = 3, rows = dsub({
        { kind = "stepper", label = "图钉大小", min = 12, max = 48, step = 2, get = function() return qc().size or 18 end, set = function(v) qc().size = v end },
        { kind = "toggle", label = "世界地图显示", get = function() return qc().world == true end, set = function(v) qc().world = v end },
        { kind = "select", label = "地图图钉层级", options = { { "above", "Questie 之上" }, { "below", "Questie 之下" } }, get = function() return qc().layer or "above" end, set = function(v) qc().layer = v end },
    }) })
    y = H.section(pf, y, w, { title = "显示范围", cols = 3, rows = dsub({
        { kind = "toggle", label = "不显示无法接取的任务", get = function() return qc().scope.take == true end, set = function(v) qc().scope.take = v end },
        { kind = "toggle", label = "按等级能接的", get = function() return qc().scope.lv ~= false end, set = function(v) qc().scope.lv = v end },
        { kind = "toggle", label = "当前推荐副本", get = function() return qc().scope.reco ~= false end, set = function(v) qc().scope.reco = v end },
        { kind = "toggle", label = "可进入的副本", get = function() return qc().scope.enter ~= false end, set = function(v) qc().scope.enter = v end },
        { kind = "toggle", label = "全部任务", get = function() return qc().scope.all == true end, set = function(v) qc().scope.all = v end },
        { kind = "toggle", label = "任务难度灰色不显示", get = function() return qc().scope.grey ~= false end, set = function(v) qc().scope.grey = v end },
    }) })
    return -y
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
        card:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
        card:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    if not BC then
        local t = H.fs(card, 14, { 0.9, 0.9, 0.9 })
        t:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -12)
        t:SetText(T("背包清理模块未加载"))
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
    title:SetText(T("背包清理"))
    local name = H.fs(card, 13, { 0.62, 0.64, 0.66 })
    name:SetPoint("LEFT", title, "RIGHT", 8, 0)
    name:SetText(T("合计 ") .. money(d.totalValue))
    local chip = CreateFrame("Frame", nil, card, "BackdropTemplate")
    chip:SetSize(ns.WIDE_UI and 60 or 44, 20)
    chip:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -8)
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(chip, 10, { 0.16, 0.42, 0.24, 1 }, "both", true, 1)
    else
        chip:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        chip:SetBackdropColor(0.16, 0.42, 0.24, 1)
    end
    local ct = H.fs(chip, 12, { 1, 1, 1 })
    ct:SetPoint("CENTER")
    ct:SetText((ns.WIDE_UI and string.format(T("余%d"), tonumber(d.free) or 0)) or ("余" .. tostring(d.free or 0)))
    local it = d.items and d.items[1]
    if it then
        local body = H.fs(card, 13, { 0.86, 0.86, 0.88 })
        body:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -44)
        body:SetText((it.name or "?") .. " ×" .. (it.count or 0) .. " · " .. money(it.value))
    else
        local body = H.fs(card, 13, { 0.6, 0.6, 0.62 })
        body:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -44)
        body:SetText(T("没有可摧毁的灰色物品"))
    end
    local function mkBtn(label, bx)
        local b = ns.CreateButton(card)
        b:SetSize(84, 22)
        b:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", bx, 8)
        local f = b:GetFontString()
        if f then f:SetFont(ns.FONT, 12, ""); f:SetText(T(label)); if ns.WIDE_UI and ns.FitFS then ns.FitFS(f, 78, 8) end end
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
    disc:SetVertexColor(0x10 / 255, 0x13 / 255, 0x1A / 255, 1)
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
    bd:SetVertexColor(0x7F / 255, 0x1F / 255, 0x1F / 255, 1)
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
    local listRows = { { kind = "note", full = true, text = string.format(T("背包剩余 %d/%d 格 · 可摧毁 %d 件 · 合计 %s"), d.free or 0, d.totalSlots or 0, d.count or 0, money(d.totalValue)) } }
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

-- 非中文界面：提醒条目的文案在载入时查表；色块里的单字改用标题首字母
-- Non-Chinese UI: translate the reminder entries once at load; the one-character badge becomes the label's initial
if ns.WIDE_UI then
    for _, list in pairs(H.REM) do
        for _, it in ipairs(list) do
            it.label = T(it.label)
            it.desc = T(it.desc)
            it.pvName = T(it.pvName)
            it.pvSub = T(it.pvSub)
            it.pvChip = T(it.pvChip)
            it.short = string.upper(string.sub(it.label or "", 1, 1))
            if it.btns then
                for i, b in ipairs(it.btns) do it.btns[i] = T(b) end
            end
        end
    end
end

function H.remCard(parent, it, w, y, x)
    local c = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    c:SetSize(w, 56)
    c:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(c, 8, ns.hui.layer.L1, "both", true, 1)
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(0.10, 0.11, 0.13, 1)
    end
    local ic = CreateFrame("Frame", nil, c)
    ic:SetSize(32, 32)
    ic:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -10)
    local bg = ic:CreateTexture(nil, "ARTWORK")
    bg:SetAllPoints()
    local col = it.color or { 0.8, 0.65, 0.3 }
    bg:SetColorTexture(col[1], col[2], col[3], 0.95)
    if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bg) end
    local ch = H.fs(ic, 15, { 0, 0, 0 })
    ch:SetPoint("CENTER")
    ch:SetText(it.short or "")
    local title = H.fs(c, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -9)
    title:SetText(it.label)
    local sub = H.fs(c, 12, C.dim)
    sub:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -29)
    sub:SetWidth(w - 76)
    sub:SetJustifyH("LEFT")
    sub:SetText(it.desc or "")
    local st = H.fs(c, 12, { 0.55, 0.80, 0.55 })
    st:SetPoint("TOPRIGHT", c, "TOPRIGHT", -10, -10)
    st:SetText("已开启")
    c.__title = title
    c.__st = st
    return c
end

function H.remAlpha(c, on)
    if not c then return end
    c:SetAlpha(on and 1 or 0.42)
    if c.__st then
        if on then
            c.__st:SetText("已开启")
            c.__st:SetTextColor(0.55, 0.80, 0.55)
        else
            c.__st:SetText("已关闭")
            c.__st:SetTextColor(0.90, 0.55, 0.50)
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
        panel:SetBackdropColor(0.09, 0.10, 0.12, 0.98)
        panel:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    local t = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    t:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    t:SetText(title)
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
        bg:SetColorTexture(col[1], col[2], col[3], 0.95)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(bg) end
        local ch = H.fs(ic, 14, { 0, 0, 0 })
        ch:SetPoint("CENTER")
        ch:SetText(it.short or "")
        local tt = H.fs(row, 14, { 0.95, 0.96, 0.98 })
        tt:SetPoint("TOPLEFT", row, "TOPLEFT", 40, -6)
        tt:SetText(it.label)
        local ss = H.fs(row, 12, C.dim)
        ss:SetPoint("TOPLEFT", tt, "BOTTOMLEFT", 0, -2)
        ss:SetWidth(w - 60)
        ss:SetJustifyH("LEFT")
        ss:SetText(it.desc or "")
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
    local wide = ns.WIDE_UI
    if g > 0 then o = o .. g .. (wide and "g " or "金") end
    if s > 0 then o = o .. s .. (wide and "s " or "银") end
    if b > 0 then o = o .. b .. (wide and "c" or "铜") end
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
    s.name = it.pvName or it.label
    s.sub = it.pvSub or it.desc
    if it.pvChip ~= nil then s.actLabel = it.pvChip end
    if it.btns and not it.pvChip then s.actLabel = it.btns[1] end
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
        ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(0.11, 0.12, 0.14, 1)
    end
    local ibg = c:CreateTexture(nil, "ARTWORK")
    ibg:SetSize(iconSz, iconSz)
    ibg:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
    local titleText = it.pvName or it.label
    local tr, tg, tb = 0.95, 0.96, 0.98
    local iconTex, q
    if it.item and C_Item and C_Item.GetItemInfo then
        local nm, _, qq = C_Item.GetItemInfo(it.item)
        q = qq
        if C_Item.GetItemInfoInstant then iconTex = select(5, C_Item.GetItemInfoInstant(it.item)) end
        if nm and not it.pvName then titleText = it.label .. " · " .. nm end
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
        if dc then ibg:SetVertexColor(dc[1], dc[2], dc[3], dc[4] or 1) end
        if it.sym then
            local sym = c:CreateTexture(nil, "OVERLAY")
            sym:SetPoint("TOPLEFT", c, "TOPLEFT", 8, -6)
            sym:SetSize(iconSz, iconSz)
            sym:SetTexture(it.sym)
            local sc = it.symCol
            if sc then sym:SetVertexColor(sc[1], sc[2], sc[3]) end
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
            ibg:SetColorTexture(col[1], col[2], col[3], 0.95)
            local ch = H.fs(c, 14, { 0, 0, 0 })
            ch:SetPoint("CENTER", c, "TOPLEFT", 8 + iconSz / 2, -6 - iconSz / 2)
            ch:SetText(it.short or "")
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
    ss:SetText(it.desc or "")
    if ns.WIDE_UI then
        if ns.FitFS then ns.FitFS(tt, w - textLeft - 12, 10) end
        ss:SetWordWrap(false)
    end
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
            if f then f:SetFont(FONT, 12, ""); f:SetText(label); f:SetTextColor(0.85, 0.85, 0.85); if ns.WIDE_UI and ns.FitFS then ns.FitFS(f, 48, 8) end end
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
        ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(0.11, 0.12, 0.14, 1)
    end
    local snap
    if ns.InstanceTrack and ns.InstanceTrack.Snapshot then
        local ok, s = pcall(ns.InstanceTrack.Snapshot)
        if ok then snap = s end
    end
    local s = (snap and snap.has) and snap or {}
    local name = s.name or (GetRealZoneText and GetRealZoneText()) or T("副本")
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
    rec:SetText(T("副本记录"))
    local labels, values = {}, {}
    labels[#labels + 1] = T("击杀")
    values[#values + 1] = tostring(tonumber(s.kills) or 0)
    local lv = (type(UnitLevel) == "function") and (UnitLevel("player") or 0) or 0
    if lv < 60 then
        labels[#labels + 1] = T("经验")
        values[#values + 1] = "+" .. tostring(tonumber(s.xp) or 0)
    end
    labels[#labels + 1] = T("金币")
    values[#values + 1] = "+" .. H.coinText(s.money or 0)
    local d = (ns.ZoneOrb and ns.ZoneOrb.FindDungeon) and ns.ZoneOrb.FindDungeon(name) or nil
    local dropsReal = d and d.id and ns.RealTrack and ns.RealTrack.DungeonDropsReal and ns.RealTrack.DungeonDropsReal(d.id)
    if dropsReal then
        labels[#labels + 1] = T("雷亚尔")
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
    dur:SetText(T("用时 ") .. H.mmss(s.seconds))
    local rLab = H.fs(c, 12, C.dim)
    rLab:SetPoint("TOPLEFT", c, "TOPLEFT", 178, -28 - Lh)
    rLab:SetText(T("重置次数"))
    local hc = tonumber(s.hourCount) or 0
    local hl = tonumber(s.hourLimit) or 1
    local rBig = H.fs(c, 16, { 0.85, 0.72, 0.36 })
    rBig:SetPoint("TOPLEFT", rLab, "BOTTOMLEFT", 0, -1)
    rBig:SetText(tostring(hc) .. "/" .. tostring(hl))
    if hc > hl then
        rBig:SetTextColor(0.90, 0.32, 0.30)
    elseif hc == hl then
        rBig:SetTextColor(1.00, 0.62, 0.20)
    else
        rBig:SetTextColor(0.85, 0.72, 0.36)
    end
    local rCd = H.fs(c, 12, C.dim)
    rCd:SetPoint("TOPLEFT", rBig, "BOTTOMLEFT", 0, -3)
    rCd:SetText(T(s.canEnter and "可进入" or "暂不可进入"))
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
        ns.hui.BuildRoundedBG(c, 6, ns.hui.layer.L2, "both", true, 1)
    else
        c:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        c:SetBackdropColor(0.11, 0.12, 0.14, 1)
    end
    local por = CreateFrame("Frame", nil, c)
    por:SetSize(32, 32)
    por:SetPoint("TOPLEFT", c, "TOPLEFT", 10, -10)
    local pbg = por:CreateTexture(nil, "BACKGROUND")
    pbg:SetAllPoints()
    pbg:SetColorTexture(0.05, 0.06, 0.08, 1)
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
    tag:SetText(T("导入目标"))
    local sn = (ns.DB and ns.DB().ui.statusCard and ns.DB().ui.statusCard.targetName) or T("未设置")
    local t = H.fs(c, 14, { 0.95, 0.96, 0.98 })
    t:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -9)
    t:SetText(T("标记目标  ") .. sn)
    local box = CreateFrame("Frame", nil, c, "BackdropTemplate")
    box:SetSize(w - 60, 22)
    box:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -30)
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then
        ns.hui.BuildRoundedBG(box, 6, ns.hui.layer.L3, "both", true, 1)
    else
        box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        box:SetBackdropColor(0.06, 0.07, 0.09, 1)
    end
    local bt = H.fs(box, 12, { 0.85, 0.85, 0.85 })
    bt:SetPoint("LEFT", box, "LEFT", 8, 0)
    bt:SetText(sn)
    local hint = H.fs(c, 12, C.dim)
    hint:SetPoint("TOPLEFT", c, "TOPLEFT", 50, -56)
    hint:SetText(T("填好名字后，右键待办圆球"))
    c.__title = t
    return c, 78
end

function H.newInstBox(parent, x, y, w)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(w, 56)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        b:SetBackdropColor(0.10, 0.11, 0.13, 0.98)
    end
    local zone = (GetRealZoneText and GetRealZoneText()) or T("当前副本")
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
    if ns.ZoneOrb and ns.ZoneOrb.SetRowArt then pcall(ns.ZoneOrb.SetRowArt, icon, zone) end
    local t1 = H.fs(b, 12, { 0.95, 0.96, 0.98 })
    t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
    t1:SetWidth(w - 68)
    t1:SetJustifyH("LEFT")
    t1:SetText(zone .. T(" 是新副本吗？ (本小时第 1 次)"))
    local labels = { { "是 60s", 74 }, { "不是", 46 }, { "永久关闭", 76 } }
    local bx = 58
    for _, l in ipairs(labels) do
        local bt = ns.CreateButton(b)
        bt:SetSize(l[2], 22)
        bt:SetPoint("TOPLEFT", b, "TOPLEFT", bx, -30)
        local f = bt:GetFontString()
        if f then f:SetFont(FONT, 12, ""); f:SetText(T(l[1])); f:SetTextColor(0.85, 0.75, 0.45); if ns.WIDE_UI and ns.FitFS then ns.FitFS(f, l[2] - 6, 8) end end
        bx = bx + l[2] + 6
    end
    return b, 64
end

function H.realBox(parent, x, y, w)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(w, 56)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(b, 8, "both", ns.hui.layer.L1)
    else
        b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
        b:SetBackdropColor(0.10, 0.11, 0.13, 0.98)
    end
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 10, -10)
    local cicon = ns.RealTrack and ns.RealTrack.CurIcon and ns.RealTrack.CurIcon()
    if type(cicon) == "number" and cicon > 0 then icon:SetTexture(cicon) elseif type(cicon) == "string" then icon:SetTexture(cicon) else icon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02") end
    local t1 = H.fs(b, 12, { 1, 0.82, 0 })
    t1:SetPoint("TOPLEFT", b, "TOPLEFT", 58, -10)
    t1:SetWidth(w - 68)
    t1:SetJustifyH("LEFT")
    t1:SetText(T("拾取“盲眼猎手”雷亚尔"))
    local labels = { { "不再提示", 58 }, { "本次关闭", 140 } }
    for _, l in ipairs(labels) do
        local bt = ns.CreateButton(b)
        bt:SetSize(76, 22)
        bt:SetPoint("TOPLEFT", b, "TOPLEFT", l[2], -30)
        local f = bt:GetFontString()
        if f then f:SetFont(FONT, 12, ""); f:SetText(T(l[1])); f:SetTextColor(0.80, 0.80, 0.80); if ns.WIDE_UI and ns.FitFS then ns.FitFS(f, 70, 8) end end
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
        b:SetBackdropColor(0.12, 0.10, 0.06, 0.95)
    end
    local acc = { 0.85, 0.72, 0.36 }
    if ns.hui and ns.hui.ACCENT then acc = ns.hui.ACCENT end
    local fs = H.fs(b, 14, { acc[1], acc[2], acc[3] })
    fs:SetPoint("CENTER", b, "CENTER", 0, 0)
    fs:SetText(text)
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
    disc:SetVertexColor(0x10 / 255, 0x13 / 255, 0x1A / 255, 1)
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
    bd:SetVertexColor(0x7F / 255, 0x1F / 255, 0x1F / 255, 1)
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
        panel:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
    end
    local zone = (GetZoneText and GetZoneText()) or T("当前地图")
    if zone == "" then zone = T("当前地图") end
    local title = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    title:SetText(zone .. T("   本图待办 ") .. total)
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
                sh:SetText(sec.title .. "  " .. #subs .. T(" 个"))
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
                    c:SetBackdropColor(0.11, 0.12, 0.14, 1)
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
                local nm = sub.name or sub.title or T("提醒")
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
        e:SetText(T("当前没有待办提醒"))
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
    if ns.hui and ns.hui.BuildRoundedBG and ns.hui.layer then ns.hui.BuildRoundedBG(btn, 5, ns.hui.layer.L1, "both", true, 1) end
    local b1 = H.fs(btn, 12, { 0x46 / 255, 0xbf / 255, 0x72 / 255 })
    b1:SetPoint("TOP", btn, "TOP", 0, -4); b1:SetText("Boss")
    local b2 = H.fs(btn, 12, { 0x46 / 255, 0xbf / 255, 0x72 / 255 })
    b2:SetPoint("BOTTOM", btn, "BOTTOM", 0, 4); b2:SetText(T("详情"))
    if ns.WIDE_UI and ns.FitFS then ns.FitFS(b2, 36, 8) end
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
        ring:SetColorTexture(0x46 / 255, 0xbf / 255, 0x72 / 255, 0.5)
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
            x:SetVertexColor(0.95, 0.15, 0.15)
        end
    end
    local gridH = rows * rowStep - gap
    local cnt = H.fs(host, 12, C.dim)
    cnt:SetPoint("TOPLEFT", host, "TOPLEFT", padL, avY - gridH - 8)
    cnt:SetText(string.format(T("共 %d 个 Boss · 每行 %d 个 · 点头像看掉落"), n, cols))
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
    disc:SetVertexColor(0x10 / 255, 0x13 / 255, 0x1A / 255, 1)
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
    bd:SetVertexColor(0x7F / 255, 0x1F / 255, 0x1F / 255, 1)
    local num = H.fs(badge, 12, { 1, 1, 1 })
    num:SetPoint("CENTER")
    num:SetFont(ns.FONT or FONT, 11, "OUTLINE")
    num:SetText(tostring(onCount))
    if onCount <= 0 then badge:Hide() end
    local panel = CreateFrame("Frame", nil, pf, "BackdropTemplate")
    panel:SetSize(panelW, total)
    panel:SetPoint("TOPLEFT", pf, "TOPLEFT", panelX, y)
    if ns.hui and ns.hui.SkinPopup and ns.hui.layer then
        ns.hui.SkinPopup(panel, 8, "both", ns.hui.layer.L1)
    else
        panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        panel:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
        panel:SetBackdropBorderColor(1, 1, 1, 0.1)
    end
    local zone = (GetZoneText and GetZoneText()) or ""
    if zone == "" then zone = T("当前地图") end
    local title = H.fs(panel, 14, { 0.95, 0.96, 0.98 })
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -9)
    title:SetText(zone .. T("   本图待办 ") .. onCount)
    local function hdrTex(path, xoff, sz)
        local tx = panel:CreateTexture(nil, "ARTWORK")
        tx:SetTexture(path)
        tx:SetSize(sz, sz)
        tx:SetPoint("TOPRIGHT", panel, "TOPRIGHT", xoff, -8)
        tx:SetVertexColor(0.72, 0.74, 0.78)
    end
    hdrTex("Interface\\AddOns\\DungeonsForever\\Media\\textures\\YY_close", -10, 18)
    hdrTex("Interface\\AddOns\\DungeonsForever\\Media\\textures\\DF_Settings", -48, 16)
    hdrTex("Interface\\AddOns\\DungeonsForever\\Media\\Prof\\prof_voice_on.tga", -66, 16)
    for i = 1, 3 do
        local bar = panel:CreateTexture(nil, "ARTWORK")
        bar:SetColorTexture(0.72, 0.74, 0.78, 1)
        bar:SetSize(11, 1.6)
        bar:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -28, -7 - (i - 1) * 4)
    end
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
        if f then f:SetFont(FONT, 12, ""); f:SetTextColor(0.8, 0.8, 0.8); f:SetText(T(lb)); if ns.WIDE_UI and ns.FitFS then ns.FitFS(f, 70, 8) end end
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
H.addPage("常规", "appearance", "外观", "主界面共用的主题色与图标描边。", {
    { name = "主题", build = P.appearanceTheme, preview = "theme" },
    { name = "图标描边", build = P.appearanceRing, preview = "ring" },
    { name = "卡片对齐", build = P.appearanceCalib },
})
H.addPage("功能", "enhance", "原生界面增强", "在暴雪原生界面上叠加的手册功能。", { { name = "增强", build = P.enhance } })
H.addPage("功能", "tooltip", "提示框", "鼠标指向物品时，提示框里额外显示哪些信息。分专业 / 装备 / 板条箱·工匠文书 / 其他四组。", { { name = "专业", build = P.tooltipProf }, { name = "装备", build = P.tooltipGear }, { name = "板条箱 · 工匠文书", build = P.tooltipCrate }, { name = "其他", build = P.tooltipOther }, { name = "任务", build = P.tooltipQuest }, { name = "拍卖行", build = P.tooltipAH } })
H.addPage("功能", "modules", "模块加载", "各子模块（子插件）的加载开关，需重载界面生效。", { { name = "模块", build = P.modules } })
H.addPage("功能", "globalsearch", "全局搜索", "顶部常驻全局搜索条与搜索入口的开关。", { { name = "全局搜索", build = P.globalsearch } })
H.addPage("地图", "maps", "地图与标记", "副本地图与图钉，分开设置。", {
    { name = "副本地图", build = P.mapsDungeon },
    { name = "图钉", build = P.mapsPins },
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
                    it.label = string.format(T("Boss 详情（%d 个）"), n)
                    it.desc = string.format(T("本副本共 %d 个 Boss，副本追踪卡里点「Boss 详情」查看"), n)
                else
                    it.label = T("Boss 详情")
                    it.desc = T("进入有 Boss 数据的副本后，这里显示本副本 Boss 数量")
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
    { name = "增益", build = function(pf, w) return H.reminderTab(pf, w, H.REM.gain, "待办 · 增益", { { kind = "button", label = "蹭帐篷密语", repaint = true, text = function() return string.format("第 %d 句", tonumber(H.zone().tentText) or 1) end, onClick = function(self) local CW = ns.CampWatch; local texts = {}; if CW and CW.Texts then local ok, v = pcall(CW.Texts); if ok and type(v) == "table" then texts = v end end; if #texts == 0 then return end; local cur = tonumber(H.zone().tentText) or 1; local items = {}; for i = 1, #texts do items[i] = { text = texts[i], checked = (i == cur), func = function() local c = H.zone(); c.tentText = i; local fs = self.GetFontString and self:GetFontString(); if fs then fs:SetText(string.format("第 %d 句", i)) end; if H.zRefresh then pcall(H.zRefresh) end end } end; if ns.hui and ns.hui.ShowMenu then ns.hui.ShowMenu(items, { owner = self, anchor = self, up = true }) end end }, { kind = "toggle", label = "食物语音", help = "开启后触发食物提醒时会语音播报一句", get = function() local v = H.zone().foodVoice; if v == nil then return true end; return v end, set = function(v) H.zone().foodVoice = v; if H.zRefresh then pcall(H.zRefresh) end end }, { kind = "toggle", label = "睡袋语音", help = "开启后触发睡袋提醒时会语音播报一句", get = function() local v = H.zone().restedVoice; if v == nil then return true end; return v end, set = function(v) H.zone().restedVoice = v; if H.zRefresh then pcall(H.zRefresh) end end } }) end },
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

function H.renderTabs(page)
    for _, b in ipairs(tabButtons) do b:Hide() end
    tabButtons = {}
    if #page.tabs <= 1 then return end
    local x = 0
    for i, t in ipairs(page.tabs) do
        local bt = ns.CreateButton(tabBar)
        local fs = bt.GetFontString and bt:GetFontString()
        local tw = 72
        if fs then
            fs:SetFont(FONT, 14, "")
            fs:SetText(t.name)
            local sw = tonumber(fs:GetStringWidth()) or 40
            tw = math.max(72, sw + 30)
        end
        bt:SetSize(tw, 26)
        bt:SetPoint("TOPLEFT", tabBar, "TOPLEFT", x, 0)
        bt:SetScript("OnClick", function() ping(); SW.SelectTab(i) end)
        if ns.hui and ns.hui.SetButtonSelected then
            ns.hui.SetButtonSelected(bt, i == currentTab, "tab")
        end
        tabButtons[#tabButtons + 1] = bt
        x = x + tw + 8
    end
end

function SW.SelectTab(ti)
    if not currentPage or not currentPage.tabs[ti] then return end
    currentTab = ti
    SW.currentTab = ti
    if H.detachMiniMap then H.detachMiniMap() end
    for _, tt in ipairs(H.activeTips or {}) do H.tipSetShown(tt, false) end
    for ck, f in pairs(tabFrames) do
        if f:GetParent() == contentChild then f:Hide() end
    end
    local pf = H.ensureFrame(currentPage, ti)
    pf:Show()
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
            if ih and ih:IsShown() then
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
    for k, b in pairs(navButtons) do
        if b.fs then
            if k == key then b.fs:SetTextColor(1, 1, 1) else b.fs:SetTextColor(C.nav[1], C.nav[2], C.nav[3]) end
        end
    end
    local sel = navButtons[key]
    if sel and navSel then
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
    titleFS:SetText(p.title)
    subFS:SetText(p.sub or "")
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
    navSel = ns.CreateButton(sidebar)
    navSel:SetSize(LEFT_W - 20, 26)
    navSel:EnableMouse(false)
    if navSel.SetFrameLevel then navSel:SetFrameLevel(1) end
    navSel:Hide()
    local y = -6
    for _, gname in ipairs(order) do
        local gl = H.fs(sidebar, 12, C.dim)
        gl:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 16, y)
        gl:SetText(gname)
        y = y - 20
        for _, p in ipairs(groups[gname]) do
            local bt = CreateFrame("Button", nil, sidebar)
            bt:SetSize(LEFT_W - 20, 26)
            bt:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 10, y)
            if bt.SetFrameLevel then bt:SetFrameLevel(2) end
            local fs = H.fs(bt, 14, C.nav)
            fs:SetPoint("LEFT", bt, "LEFT", 12, 0)
            fs:SetText(p.title)
            bt.fs = fs
            bt:SetScript("OnClick", function() ping(); SW.Select(p.key) end)
            navButtons[p.key] = bt
            y = y - 27
        end
        y = y - 4
    end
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
        tinsert(UISpecialFrames, "DungeonsForeverSettingsFrame")
    end
    win:SetScript("OnHide", function()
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
        win:SetBackdropColor(0.08, 0.09, 0.11, 0.98)
        win:SetBackdropBorderColor(1, 1, 1, 0.10)
    end

    local brand = H.fs(win, 15, { 0.95, 0.96, 0.98 })
    brand:SetPoint("TOPLEFT", win, "TOPLEFT", 18, -14)
    brand:SetText(T("无限副本手册"))
    local bs = H.fs(win, 12, C.dim)
    bs:SetPoint("TOPLEFT", brand, "BOTTOMLEFT", 0, -2)
    bs:SetText(T("设置"))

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
    if ns.hui and ns.hui.ReskinToggle then ns.hui.ReskinToggle(H.pageMasterTog, 36, 20) end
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
    searchBox:SetTextColor(C.txt[1], C.txt[2], C.txt[3])
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(searchBox, 8, (ns.hui.layer and ns.hui.layer.L2) or { 0.10, 0.12, 0.15, 0.95 }, "both", false)
    end
    local shHolderFrame = CreateFrame("Frame", nil, win)
    shHolderFrame:SetAllPoints(searchBox)
    shHolderFrame:SetFrameLevel(searchBox:GetFrameLevel() + 5)
    searchHolder = H.fs(shHolderFrame, 12, C.note)
    searchHolder:SetDrawLayer("OVERLAY", 7)
    searchHolder:SetPoint("LEFT", shHolderFrame, "LEFT", 12, 0)
    searchHolder:SetText(T("搜索全部设置：例如 提示框 / 缩放 / 图钉"))
    searchBox:SetScript("OnTextChanged", function(self)
        local q = self:GetText() or ""
        searchHolder:SetShown(q == "")
        H.globalSearch(q)
    end)
    searchBox:SetScript("OnEscapePressed", function(self)
        if H.dropShown() then
            H.hideDrop()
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
        if fs then fs:SetFont(FONT, 14, ""); fs:SetText(text); if color then fs:SetTextColor(color[1], color[2], color[3]) end end
        if color then
            bt.__huiKeepTextColor = true
            bt:HookScript("OnEnter", function() if fs then fs:SetTextColor(color[1], color[2], color[3]) end end)
            bt:HookScript("OnLeave", function() if fs then fs:SetTextColor(color[1], color[2], color[3]) end end)
        end
        bt:SetScript("OnClick", function() ping(); onClick() end)
        return bt
    end
    footBtn((ns.WIDE_UI and CLOSE) or "关闭", 80, -14, function() SW.Close() end)
    footBtn(T("重置本页"), 96, -102, function() local ok = H.resetTab and H.resetTab(SW.curKey, SW.currentTab); if ok then H.rebuildCurrentTab(); if H.syncPageMaster then pcall(H.syncPageMaster) end; H.showToast(T("本页已恢复默认")) else H.showToast(T("部分项目需在对应专用面板重置")) end end)
    footBtn(T("重置全部设置"), 110, -206, function() if H.confirmResetAll then H.confirmResetAll() end end, {0.95, 0.36, 0.36})

    buildNav()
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
