local ns = _G.DF_NS or {}
if not ns or not ns.IsTitan or not ns.MainFrame then return end

local L = ns.L
local skin = ns.ForeverSkin

local S = {}
ns.GlobalSearch = S

local BAR_H = 32
local BAR_GAP = 8
local MIN_H, MIN_GAP = 24, 3
local STACK_GAP = 8
local RADIUS = 14
local ICON = "Interface\\Common\\UI-Searchbox-Icon"

local COL_BG = { 0x10 / 255, 0x13 / 255, 0x1A / 255, 0.97 }
local COL_EDGE = { 0.24, 0.28, 0.34, 1 }
local COL_TEXT = { 0.87, 0.90, 0.94 }
local COL_PLACE = { 0.50, 0.55, 0.62 }
local COL_ICON = { 0.58, 0.64, 0.72 }
local COL_TAG = { 0.40, 0.45, 0.52 }
local COL_CLEAR = { 0.62, 0.66, 0.72 }
local SAND = { 174 / 255, 157 / 255, 129 / 255 }

local function AccentRGB()
    local h = ns.hui and ns.hui.ACCENT
    if h then return h[1], h[2], h[3] end
    return 0x46 / 255, 0xbf / 255, 0x72 / 255
end

local PH_TEXT = L["搜索 名称/数字ID/ 问题（例如：地图待办没了）"]
local TAG_TEXT = L["全局搜索"]

local function Show(o, b)
    if not o then return end
    if b then o:Show() else o:Hide() end
end

function S.GetQuery()
    if S.edit then return S.edit:GetText() or "" end
    return ""
end

function S.SetQuery(text)
    if not S.edit then return end
    S.edit:SetText(text or "")
    S.edit:SetCursorPosition(0)
end

function S.Focus()
    if S.edit then S.edit:SetFocus() end
end

function S.Build()
    if S.frame or not ns.MainFrame then return end
    local f = ns.MainFrame

    local bar = CreateFrame("Frame", "DungeonsForever_SearchBar", f, "BackdropTemplate")
    bar:SetHeight(BAR_H)
    bar:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, BAR_GAP)
    bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, BAR_GAP)
    bar:SetFrameLevel(f:GetFrameLevel() + 120)
    bar:EnableMouse(true)

    local bgCol = (ns.hui and ns.hui.layer and ns.hui.layer.L0) or COL_BG
    local edgeCol = (ns.hui and ns.hui.CARD_BORDER) or COL_EDGE
    local dimCol = (ns.ProfHost and ns.ProfHost.C_DIM) or { 0.63, 0.63, 0.63 }
    local fillPieces
    if ns.hui and ns.hui.BuildRoundedBG then
        fillPieces = ns.hui.BuildRoundedBG(bar, RADIUS, bgCol, "both", false)
    else
        bar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        bar:SetBackdropColor(_G.DF_NS.VisualComp.RGB(bgCol[1], bgCol[2], bgCol[3], bgCol[4]))
        bar:SetBackdropBorderColor(_G.DF_NS.VisualComp.RGB(edgeCol[1], edgeCol[2], edgeCol[3], edgeCol[4] or 1))
    end

    local border = {}
    if ns.hui and ns.hui.BuildRoundBorder then
        border = ns.hui.BuildRoundBorder(bar, RADIUS, edgeCol, nil, "OVERLAY", "both", 1) or {}
    end
    local function PaintBorder(c)
        for _, tex in ipairs(border) do
            if tex.__huiBorderStrip then
                tex:SetColorTexture(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
                tex:SetAlpha(c[4] or 1)
            else
                tex:SetVertexColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3]))
                tex:SetAlpha(c[4] or 1)
            end
        end
    end
    local function PaintIcon(c1, c2, c3)
        if S.icon then S.icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(c1, c2, c3, 1)) end
    end
    local function PaintFocus(focused)
        local native = skin and skin.IsActive()
        if focused then
            local r, g, b = AccentRGB()
            if native then S.tag:SetTextColor(_G.DF_NS.VisualComp.RGB(r, g, b, 1)) end
            PaintBorder({ r, g, b, 1 })
            PaintIcon(r, g, b)
        else
            PaintBorder(edgeCol)
            if native then S.tag:SetTextColor(_G.DF_NS.VisualComp.RGB(SAND[1], SAND[2], SAND[3], 1)) end
            local tint = native and SAND or COL_ICON
            PaintIcon(tint[1], tint[2], tint[3])
        end
    end

    local icon = bar:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", bar, "LEFT", 14, 0)
    icon:SetTexture(ICON)
    icon:SetVertexColor(_G.DF_NS.VisualComp.RGB(COL_ICON[1], COL_ICON[2], COL_ICON[3], 1))
    S.icon = icon

    local edit = CreateFrame("EditBox", nil, bar)
    edit:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    edit:SetPoint("RIGHT", bar, "RIGHT", -110, 0)
    edit:SetHeight(BAR_H - 8)
    edit:SetAutoFocus(false)
    edit:SetMultiLine(false)
    edit:SetMaxLetters(120)
    edit:SetFont(ns.FONT, 13, "")
    edit:SetTextColor(_G.DF_NS.VisualComp.RGB(dimCol[1], dimCol[2], dimCol[3], 1))
    edit:SetTextInsets(0, 0, 0, 0)
    S.edit = edit

    local ph = bar:CreateFontString(nil, "OVERLAY")
    ph:SetFont(ns.FONT, 13, "")
    ph:SetPoint("LEFT", edit, "LEFT", 1, 0)
    ph:SetJustifyH("LEFT")
    ph:SetTextColor(_G.DF_NS.VisualComp.RGB(dimCol[1], dimCol[2], dimCol[3], 1))
    ph:SetText(PH_TEXT)
    S.placeholder = ph

    local tag = bar:CreateFontString(nil, "OVERLAY")
    tag:SetFont(ns.FONT, 12, "")
    tag:SetPoint("RIGHT", bar, "RIGHT", -32, 0)
    tag:SetJustifyH("RIGHT")
    tag:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_TAG[1], COL_TAG[2], COL_TAG[3], 1))
    tag:SetText(TAG_TEXT)
    S.tag = tag

    local clear = CreateFrame("Button", nil, bar)
    clear:SetSize(20, 20)
    clear:SetPoint("RIGHT", bar, "RIGHT", -10, 0)
    local cx = clear:CreateFontString(nil, "OVERLAY")
    cx:SetFont(ns.FONT, 15, "")
    cx:SetPoint("CENTER", clear, "CENTER", 0, 0)
    cx:SetText("x")
    cx:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_CLEAR[1], COL_CLEAR[2], COL_CLEAR[3], 1))
    clear:SetScript("OnClick", function()
        edit:SetText("")
        edit:SetFocus()
    end)
    clear:Hide()
    S.clear = clear

    local function Sync()
        local text = edit:GetText() or ""
        local has = text ~= ""
        Show(ph, not has)
        Show(tag, not has and not S.compact)
        Show(clear, has)
    end

    edit:SetScript("OnTextChanged", Sync)
    edit:SetScript("OnCursorChanged", function()
        local text = edit:GetText() or ""
        Show(ph, text == "")
    end)
    edit:SetScript("OnEditFocusGained", function()
        PaintFocus(true)
    end)
    edit:SetScript("OnEditFocusLost", function()
        PaintFocus(false)
    end)
    edit:SetScript("OnEnterPressed", function(self)
        if type(S.OnSubmit) == "function" then S.OnSubmit(self:GetText() or "") end
        self:ClearFocus()
    end)
    edit:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    bar:SetScript("OnMouseDown", function()
        edit:SetFocus()
    end)

    S.frame = bar
    if skin then
        function S.SetCompact(on)
            if (not not S.compact)==on then return end
            S.compact = on
            local size = on and 14 or 18
            icon:SetSize(size,size)
            icon:SetPoint("LEFT",bar,"LEFT",on and 5 or 14,0)
            edit:SetPoint("LEFT",icon,"RIGHT",on and 5 or 10,0)
            edit:SetPoint("RIGHT",bar,"RIGHT",on and -24 or -110,0)
            ph:SetText(on and TAG_TEXT or PH_TEXT)
            clear:SetPoint("RIGHT",bar,"RIGHT",on and -2 or -10,0)
            clear:SetSize(on and 16 or 20,on and 16 or 20)
            Sync()
        end
        skin.Register(bar, "hudWindow")
        skin.Suppress(bar, border, fillPieces)
        bar:HookScript("OnSizeChanged", function() skin.Refresh(bar) end)
        local function paintSearch(native)
            ph:ClearAllPoints()
            ph:SetPoint("LEFT", edit, "LEFT", 1, 0)
            if native then ph:SetPoint("RIGHT", edit, "RIGHT", -1, 0) end
            ph:SetWordWrap(not native)
            local c = native and SAND or dimCol
            ph:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
            c = native and COL_TEXT or dimCol
            edit:SetTextColor(_G.DF_NS.VisualComp.RGB(c[1], c[2], c[3], 1))
            if not native then tag:SetTextColor(_G.DF_NS.VisualComp.RGB(COL_TAG[1], COL_TAG[2], COL_TAG[3], 1)) end
            PaintFocus(edit:HasFocus())
        end
        if skin.IsActive() then paintSearch(true) end
        skin.OnChange(function(native)
            paintSearch(native)
            S.ApplyConfig()
        end)
        local function fit()
            if skin.IsActive() then S.ApplyConfig() end
        end
        bar:HookScript("OnShow", fit)
        f:HookScript("OnDragStop", fit)
        _G.hooksecurefunc(f, "SetScale", fit)
        bar:RegisterEvent("UI_SCALE_CHANGED")
        bar:RegisterEvent("DISPLAY_SIZE_CHANGED")
        bar:SetScript("OnEvent", fit)
    end
    Sync()

    if ns.hui and ns.hui.AddRepaint then
        ns.hui.AddRepaint(bar, function()
            PaintFocus(edit:HasFocus() and true or false)
        end)
    end

    if type(ns.SetTopToastOffset) == "function" then
        ns.SetTopToastOffset(BAR_GAP + BAR_H + STACK_GAP)
    end
end

local function FitBar(f, pos, gap)
    local screen = _G.UIParent
    local scale = f:GetEffectiveScale()
    local top, bottom = f:GetTop(), f:GetBottom()
    local high, low = screen:GetTop(), screen:GetBottom()
    if not (top and bottom and high and low and scale and scale > 0) then return pos, gap, BAR_H end
    local ratio = screen:GetEffectiveScale() / scale
    local above = math.floor(high * ratio - top) - 2
    local below = math.floor(bottom - low * ratio) - 2
    local room, other = above, below
    if pos == "bottom" then room, other = below, above end
    local minGap = math.min(gap, MIN_GAP)
    if room < MIN_H + minGap then
        if other < MIN_H + minGap then return "compact",0,18 end
        pos, room = pos == "bottom" and "top" or "bottom", other
    end
    gap = math.max(minGap, math.min(gap, room - BAR_H))
    return pos, gap, math.max(MIN_H, math.min(BAR_H, room - gap))
end

function S.ApplyConfig()
    local f = ns.MainFrame
    local bar = S.frame
    if not f or not bar then return end
    local ok, db = false, nil
    if ns.DB then ok, db = pcall(ns.DB) end
    if not ok or type(db) ~= "table" then db = {} end
    local gap = tonumber(db.gsGap) or BAR_GAP
    local width = db.gsWidth or "half"
    local pos = db.gsPos or "top"
    local side = db.gsSide or "right"
    local fw = f:GetWidth() or 1000
    local height = BAR_H
    local native = skin and skin.IsActive and skin.IsActive()
    local edgeInset = native and 3 or 0
    S.dropOverride = nil
    if skin and skin.IsActive() then
        local preferred = pos
        pos, gap, height = FitBar(f, pos, math.max(0, gap))
        if pos ~= preferred then S.dropOverride = pos == "bottom" and "up" or "down" end
    end
    if skin then S.SetCompact(pos=="compact") end
    bar:SetHeight(height)
    S.edit:SetHeight(S.compact and 16 or height - 8)
    bar:ClearAllPoints()
    if S.compact then
        bar:SetWidth(310)
        bar:SetPoint("TOPRIGHT",f,"TOPRIGHT",-92-edgeInset,-2)
    elseif width == "half" then
        bar:SetWidth(fw / 2)
        if pos == "bottom" then
            if side == "right" then bar:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", -edgeInset, -gap)
            else bar:SetPoint("TOPLEFT", f, "BOTTOMLEFT", edgeInset, -gap) end
        else
            if side == "right" then bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -edgeInset, gap)
            else bar:SetPoint("BOTTOMLEFT", f, "TOPLEFT", edgeInset, gap) end
        end
    else
        if pos == "bottom" then
            bar:SetPoint("TOPLEFT", f, "BOTTOMLEFT", edgeInset, -gap)
            bar:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", -edgeInset, -gap)
        else
            bar:SetPoint("BOTTOMLEFT", f, "TOPLEFT", edgeInset, gap)
            bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -edgeInset, gap)
        end
    end
    if type(ns.SetTopToastOffset) == "function" then
        if pos == "top" then ns.SetTopToastOffset(gap + height + STACK_GAP) else ns.SetTopToastOffset(8) end
    end
    if ns.TopSearch and type(ns.TopSearch.SetDropDirection) == "function" then
        pcall(ns.TopSearch.SetDropDirection, S.dropOverride or db.gsDrop or "down")
    end
end

function S.SetVisible(on)
    if S.frame then S.frame:SetShown(on and true or false) end
end

S.Build()
S.ApplyConfig()

if ns.DB then
    local ok, db = pcall(ns.DB)
    if ok and type(db) == "table" and db.globalSearchOn == false then
        S.SetVisible(false)
    end
end
