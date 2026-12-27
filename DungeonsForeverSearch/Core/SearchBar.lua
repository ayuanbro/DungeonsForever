local ns = _G.DF_NS or {}
if not ns or not ns.IsTitan or not ns.MainFrame then return end

local L = ns.L

local S = {}
ns.GlobalSearch = S

local BAR_H = 32
local BAR_GAP = 8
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
    if ns.hui and ns.hui.BuildRoundedBG then
        ns.hui.BuildRoundedBG(bar, RADIUS, bgCol, "both", false)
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
        if focused then
            local r, g, b = AccentRGB()
            PaintBorder({ r, g, b, 1 })
            PaintIcon(r, g, b)
        else
            PaintBorder(edgeCol)
            PaintIcon(COL_ICON[1], COL_ICON[2], COL_ICON[3])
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
        Show(tag, not has)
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
    bar:ClearAllPoints()
    if width == "half" then
        bar:SetWidth(fw / 2)
        if pos == "bottom" then
            if side == "right" then bar:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -gap)
            else bar:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -gap) end
        else
            if side == "right" then bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, gap)
            else bar:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, gap) end
        end
    else
        if pos == "bottom" then
            bar:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -gap)
            bar:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -gap)
        else
            bar:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, gap)
            bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, gap)
        end
    end
    if type(ns.SetTopToastOffset) == "function" then
        if pos == "top" then ns.SetTopToastOffset(gap + BAR_H + STACK_GAP) else ns.SetTopToastOffset(8) end
    end
    if ns.TopSearch and type(ns.TopSearch.SetDropDirection) == "function" then
        pcall(ns.TopSearch.SetDropDirection, db.gsDrop or "down")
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
