local ns = _G.DF_NS or {}

if not ns.LoadForeverPages then return end

local format = string.format
local L = ns.L

local Host = ns.ProfHost
if not Host then return end

local DG = Host.DG
local TT = ns.TierModule
if not TT then return end

local MakeFS, NewButton = Host.MakeFS, Host.NewButton
local SetButtonSelected = Host.SetButtonSelected
local C_GREY, C_DIM, C_TEXT = Host.C_GREY, Host.C_DIM, Host.C_TEXT
local FALLBACK_ICON = Host.FALLBACK_ICON
local ENCH_ICON = "Interface\\Icons\\INV_Enchant_Disenchant"

local CU = ns.ClassCombatUI or {}
ns.ClassCombatUI = CU

CU.ROW_MAX = 40
CU.CARD_MAX = 48
CU.LABEL_MAX = 8
CU.TOP_PAD = 8
CU.GAP = 8
CU.ROW_PAD_BOT = 10
CU.ICON = 22
CU.TOP = 19
CU.PAD = TT.CARD_PAD
CU.OK = { 0.25, 0.85, 0.35 }
CU.LATER = { 1.00, 0.82, 0.00 }
CU.WARN = { 0.90, 0.62, 0.28 }
CU.CODE = { 0.62, 0.88, 0.70 }

CU.CARD_COLS = 3
CU.CARD_GAP = 8
CU.CARD_PAD = 12
CU.CARD_ICON = 32
CU.CARD_BTN_H = 24
CU.DET_W = 76
CU.MK_W = 114
CU.CP_W = 60
CU.MACRO_SUFFIX = " DF"
CU.CHIP_PAD = 3
CU.CHIP_Y = CU.CARD_PAD + 20
CU.WHAT_Y = CU.CHIP_Y + 14 + 8

local TEXT_W = TT.FULL_W - CU.PAD * 2 - CU.ICON - 8
local CARD_W = math.floor((TT.FULL_W - (CU.CARD_COLS - 1) * CU.CARD_GAP) / CU.CARD_COLS)
local CARD_IN = CARD_W - 2 * CU.CARD_PAD
local CARD_BODY_W = CARD_IN - 16

local function Fnt(size)
    local base = ns.FONT or "Fonts\\FRIZQT__.TTF"
    local flags = "OUTLINE"
    if ns.hui and ns.hui.FontFlags then flags = ns.hui.FontFlags("OUTLINE") end
    return base, size, flags
end

local function FSHeight(fs)
    local h = fs.GetStringHeight and fs:GetStringHeight()
    return tonumber(h) or 14
end

local function Combat()
    local d = ns.EnsureClassCombat and ns.EnsureClassCombat() or ns.ClassCombat
    if type(d) ~= "table" then return nil end
    return d
end

local SpellIndex = {}

local function SpellRow(d, cls, name)
    local list = d and d.spells and d.spells[cls]
    if type(list) ~= "table" then return nil end
    local idx = SpellIndex[cls]
    if not idx or idx.__src ~= list then
        idx = { __src = list }
        for i = 1, #list do
            local row = list[i]
            if type(row) == "table" and type(row[1]) == "string" then idx[row[1]] = row end
        end
        SpellIndex[cls] = idx
    end
    return idx[name]
end

local function Ranks(d, cls, name)
    return SpellRow(d, cls, name)
end

local function KnownId(ranks)
    if type(ranks) ~= "table" then return nil end
    for i = #ranks, 3, -1 do
        local ok, known = pcall(IsPlayerSpell, ranks[i])
        if ok and known then return ranks[i] end
    end
    return nil
end

local function BaseId(ranks)
    if type(ranks) ~= "table" then return nil end
    return ranks[3]
end

local function SpellName(id)
    if not id then return nil end
    if C_Spell and C_Spell.GetSpellName then
        local ok, n = pcall(C_Spell.GetSpellName, id)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    if type(GetSpellInfo) == "function" then
        local ok, n = pcall(GetSpellInfo, id)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    return nil
end

local function SpellIcon(id)
    if not id then return FALLBACK_ICON end
    if C_Spell and C_Spell.GetSpellTexture then
        local ok, t = pcall(C_Spell.GetSpellTexture, id)
        if ok and t then return t end
    end
    if type(GetSpellInfo) == "function" then
        local ok, _, _, t = pcall(GetSpellInfo, id)
        if ok and t then return t end
    end
    return FALLBACK_ICON
end

local function Notify(msg)
    print((_G.DF_NS.VisualComp.Code("ffd100")) .. L["宏命令"] .. "|r · " .. msg)
end

local function ResolveBody(d, cls, body)
    local missing, seen = {}, {}
    local out = body:gsub("{(.-)}", function(key)
        local chosen, anyKnown, firstKey, firstName
        for k in key:gmatch("[^|]+") do
            k = k:gsub("^%s+", ""):gsub("%s+$", "")
            local ranks = Ranks(d, cls, k)
            local known = KnownId(ranks)
            local nm = SpellName(known or BaseId(ranks)) or k
            firstKey = firstKey or k
            firstName = firstName or nm
            if known then
                chosen = nm
                anyKnown = true
                break
            end
            if not chosen and nm ~= k then chosen = nm end
        end
        if not chosen then chosen = firstName or key end
        if not anyKnown and not seen[firstKey or key] then
            seen[firstKey or key] = true
            missing[#missing + 1] = firstName or key
        end
        return chosen
    end)
    return out, missing
end

local function InCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown() and true or false
end

local function ShiftDown()
    return type(IsShiftKeyDown) == "function" and IsShiftKeyDown() and true or false
end

local function MacroIndexOf(name)
    if type(GetMacroIndexByName) ~= "function" then return 0 end
    local ok, i = pcall(GetMacroIndexByName, name)
    if ok and type(i) == "number" then return i end
    return 0
end

local function CursorKind()
    if type(GetCursorInfo) ~= "function" then return nil end
    local ok, kind = pcall(GetCursorInfo)
    if not ok then return nil end
    return kind
end

local function PickUpMacroSlot(slot)
    if type(PickupMacro) ~= "function" then return false end
    if InCombat() then return false end
    if type(ClearCursor) == "function" then pcall(ClearCursor) end
    if not pcall(PickupMacro, slot) then return false end
    local kind = CursorKind()
    if kind == nil then return true end
    return kind == "macro"
end

local function CreateMacroNamed(name, legacy, body, icon)
    if InCombat() then
        Notify(L["战斗状态无法创建宏"])
        return
    end
    if type(CreateMacro) ~= "function" then return end
    local iconArg = icon or "INV_Misc_QuestionMark"
    local slot
    local idx = MacroIndexOf(name)
    if idx == 0 and legacy and legacy ~= "" then
        idx = MacroIndexOf(legacy)
    end
    if idx > 0 and type(EditMacro) == "function" then
        local ok, res = pcall(EditMacro, idx, name, iconArg, body)
        if not ok then
            Notify(L["创建失败：角色宏已达上限"])
            return
        end
        if type(res) == "number" and res > 0 then slot = res else slot = idx end
    else
        local ok, res = pcall(CreateMacro, name, iconArg, body, true)
        if not ok then
            Notify(L["创建失败：角色宏已达上限"])
            return
        end
        if type(res) == "number" and res > 0 then slot = res end
    end
    local function drop()
        local live = MacroIndexOf(name)
        if live <= 0 and legacy and legacy ~= "" then live = MacroIndexOf(legacy) end
        if live > 0 then slot = live end
        if not slot or slot <= 0 then
            Notify(L["创建失败：角色宏已达上限"])
            return
        end
        if PickUpMacroSlot(slot) then
            Notify(format(L["宏已就绪：%s · 拖到动作条"], name))
        else
            Notify(format(L["宏已创建：%s · 用 /macro 拖到动作条"], name))
        end
    end
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, drop)
    else
        drop()
    end
end

local function PickUpSpell(id)
    if not id then return end
    if InCombat() then
        Notify(L["战斗状态无法拣起法术"])
        return
    end
    if C_Spell and C_Spell.PickupSpell then
        pcall(C_Spell.PickupSpell, id)
    elseif type(PickupSpell) == "function" then
        pcall(PickupSpell, id)
    end
end

local function BuildCopy()
    if CU.copy then return CU.copy end
    local f = CreateFrame("Frame", nil, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(430, 230)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    if ns.hui and ns.hui.SkinPopup then
        ns.hui.SkinPopup(f, 6, nil, ns.hui.layer.L1)
    elseif f.SetBackdrop then
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8",
                        edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        f:SetBackdropColor(_G.DF_NS.VisualComp.RGB(0.086, 0.102, 0.133, 1))
        f:SetBackdropBorderColor(1, 1, 1, 0.12)
    end
    local title = MakeFS(f, 16, C_GREY, "LEFT")
    title:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -12)
    f.title = title
    local box = CreateFrame("EditBox", nil, f)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetWidth(402)
    box:SetHeight(150)
    box:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -34)
    local a, b, c = Fnt(14)
    if box.SetFont then box:SetFont(a, b, c) end
    box:SetScript("OnEscapePressed", function() f:Hide() end)
    box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    f.box = box
    local close = NewButton(f, L["关闭"], 84, CU.CARD_BTN_H, 14)
    do
        local fs = close:GetFontString()
        close:SetWidth(math.max(84, math.floor((fs and fs:GetStringWidth() or 40) + 24)))
    end
    close:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12)
    close:SetScript("OnClick", function() f:Hide() end)
    f:Hide()
    CU.copy = f
    return f
end

local function ShowCopy(name, body)
    local f = BuildCopy()
    f.title:SetText(name .. "   " .. L["Ctrl+C 复制"])
    f.box:SetText(body)
    f:Show()
    f.box:SetFocus()
    f.box:HighlightText()
end

local function BodyLines(body)
    local t = {}
    for line in (body or ""):gmatch("[^\n]+") do
        t[#t + 1] = line
    end
    return t
end

local function ShowExplain(owner, name, body, explain)
    if type(explain) ~= "table" or #explain == 0 then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(name or "",_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
    GameTooltip:AddLine(L["宏命令详解"],_G.DF_NS.VisualComp.RGB( 0.55, 0.62, 0.70))
    local lines = BodyLines(body)
    for i, cmd in ipairs(lines) do
        GameTooltip:AddLine((_G.DF_NS.VisualComp.Code("9fe0b4")) .. cmd .. "|r", 1, 1, 1, true)
        if explain[i] then
            _G.DF_NS.VisualComp.AddLine(GameTooltip, "    " .. explain[i], 0.92, 0.92, 0.92, true)
        end
    end
    GameTooltip:Show()
end

local function Skin(frame, radius, layer)
    if ns.hui and ns.hui.SkinPopup and layer then
        ns.hui.SkinPopup(frame, radius, nil, layer)
    end
end

local function Ensure()
    if CU.built then return end
    local child = TT.child
    if not child then return end
    CU.built = true

    CU.rows = {}
    for i = 1, CU.ROW_MAX do
        local fr = CreateFrame("Button", nil, child)
        fr:SetWidth(TT.FULL_W)
        fr:SetHeight(CU.TOP + 20)
        fr:RegisterForClicks("LeftButtonUp")
        fr:Hide()
        if ns.hui and ns.hui.HuiCardFX then
            ns.hui.HuiCardFX(fr, 6, 2)
        else
            fr.bg = fr:CreateTexture(nil, "BACKGROUND", nil, 2)
            fr.bg:SetAllPoints()
            fr.bg:SetColorTexture(1, 1, 1, 0.04)
        end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(fr) end
        local tile = CreateFrame("Frame", nil, fr)
        tile:SetSize(CU.ICON, CU.ICON)
        tile:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.PAD, -4)
        local tex = tile:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints()
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(tex) end
        local a = MakeFS(fr, 14, C_TEXT, "LEFT")
        a:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.PAD + CU.ICON + 8, -3)
        a:SetWordWrap(false)
        local b = MakeFS(fr, 12, C_GREY, "RIGHT")
        b:SetPoint("TOPRIGHT", fr, "TOPRIGHT", -CU.PAD, -4)
        b:SetWordWrap(false)
        local c = MakeFS(fr, 14, C_DIM, "LEFT")
        c:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.PAD + CU.ICON + 8, -CU.TOP)
        c:SetWordWrap(true)
        c:SetWidth(TEXT_W)
        local d = MakeFS(fr, 14, C_DIM, "LEFT")
        d:SetWordWrap(true)
        d:SetWidth(TEXT_W)
        fr.__tile, fr.__tex = tile, tex
        fr.__a, fr.__b, fr.__c, fr.__d = a, b, c, d
        fr:SetScript("OnEnter", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
            if self.__tipText then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:ClearLines()
                GameTooltip:AddLine(self.__tipText, 1, 1, 1, true)
                if self.__tipSub then
                    _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__tipSub, 0.7, 0.7, 0.7, true)
                end
                GameTooltip:Show()
            end
        end)
        fr:SetScript("OnLeave", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
            GameTooltip:Hide()
        end)
        fr:SetScript("OnClick", function(self)
            if self.__act then self.__act() end
        end)
        CU.rows[i] = fr
    end

    CU.cards = {}
    for i = 1, CU.CARD_MAX do
        local fr = CreateFrame("Button", nil, child)
        fr:SetWidth(CARD_W)
        fr:RegisterForClicks("LeftButtonUp")
        fr:Hide()
        if ns.hui and ns.hui.HuiCardFX then
            ns.hui.HuiCardFX(fr, 6, 2)
        else
            Skin(fr, 6, ns.hui and ns.hui.layer.L2)
        end
        if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(fr) end
        local tile = CreateFrame("Frame", nil, fr)
        tile:SetSize(CU.CARD_ICON, CU.CARD_ICON)
        tile:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.CARD_PAD, -CU.CARD_PAD)
        local tex = tile:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints()
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        if ns.hui and ns.hui.RoundIcon then ns.hui.RoundIcon(tex) end
        local name = MakeFS(fr, 14, C_TEXT, "LEFT")
        name:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.CARD_PAD + CU.CARD_ICON + 8, -CU.CARD_PAD)
        name:SetWordWrap(false)
        local det = NewButton(fr, L["详解"], CU.DET_W, CU.CARD_BTN_H, 14)
        TT.RoundButtonFill(det)
        SetButtonSelected(det, false)
        det:SetPoint("TOPRIGHT", fr, "TOPRIGHT", -CU.CARD_PAD, -CU.CARD_PAD)
        local chip = DG.MakeBadge(fr, ns.hui and ns.hui.layer.L3)
        chip:EnableMouse(true)
        local chipFS = chip.lab
        chip:SetScript("OnEnter", function(self)
            if not self.__tip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            _G.DF_NS.VisualComp.AddLine(GameTooltip, self.__tip, 0.90, 0.62, 0.28, true)
            GameTooltip:Show()
        end)
        chip:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local what = MakeFS(fr, 14, C_TEXT, "LEFT")
        what:SetWordWrap(true)
        what:SetWidth(CARD_IN)
        local box = CreateFrame("Frame", nil, fr)
        box:Hide()
        if ns.hui and ns.hui.HuiCardFX and ns.hui.HuiCardFX(box, nil, 1) then
            if ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(box) end
        else
            Skin(box, 5, ns.hui and ns.hui.layer.L1)
        end
        local body = MakeFS(box, 14, CU.CODE, "LEFT")
        body:SetPoint("TOPLEFT", box, "TOPLEFT", 8, -8)
        body:SetWordWrap(true)
        body:SetWidth(CARD_BODY_W)
        local mk = NewButton(fr, L["创建宏"], CU.MK_W, CU.CARD_BTN_H, 14)
        TT.RoundButtonFill(mk)
        SetButtonSelected(mk, false)
        mk:SetPoint("BOTTOMLEFT", fr, "BOTTOMLEFT", CU.CARD_PAD, CU.CARD_PAD)
        local cp = NewButton(fr, L["复制"], CU.CP_W, CU.CARD_BTN_H, 14)
        TT.RoundButtonFill(cp)
        SetButtonSelected(cp, false)
        cp:SetPoint("LEFT", mk, "RIGHT", 8, 0)
        det:SetScript("OnEnter", function(self)
            ShowExplain(self, self.__macroName, self.__macroBody, self.__explain)
        end)
        det:SetScript("OnLeave", function() GameTooltip:Hide() end)
        mk:SetScript("OnClick", function()
            CreateMacroNamed(mk.__macroName, mk.__legacy, mk.__body, mk.__icon)
        end)
        cp:SetScript("OnClick", function()
            ShowCopy(cp.__macroName or "", cp.__macroBody or "")
        end)
        fr:SetScript("OnEnter", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "hover") end
        end)
        fr:SetScript("OnLeave", function(self)
            if ns.hui and ns.hui.HuiCardState then ns.hui.HuiCardState(self, "norm") end
        end)
        fr:SetScript("OnClick", function()
            if ShiftDown() then ShowCopy(fr.__macroName or "", fr.__macroBody or "") end
        end)
        local function FitButton(bt, minw)
            local fs = bt:GetFontString()
            bt:SetWidth(math.max(minw, math.floor((fs and fs:GetStringWidth() or 40) + 24)))
        end
        FitButton(det, 64)
        FitButton(mk, 88)
        FitButton(cp, 48)
        fr.__tile, fr.__tex = tile, tex
        fr.__name, fr.__det, fr.__chip, fr.__chipFS = name, det, chip, chipFS
        fr.__what, fr.__box, fr.__bodyFS = what, box, body
        fr.__mk, fr.__cp = mk, cp
        CU.cards[i] = fr
    end

    CU.labels = {}
    for i = 1, CU.LABEL_MAX do
        local fs = MakeFS(child, 14, C_DIM, "LEFT")
        fs:SetWidth(TEXT_W + CU.ICON + 8)
        fs:SetWordWrap(true)
        fs:Hide()
        CU.labels[i] = fs
    end
end

local function Reset()
    CU.used, CU.labeled = 0, 0
    if CU.rows then
        for i = 1, CU.ROW_MAX do CU.rows[i]:Hide() end
    end
    if CU.cards then
        for i = 1, CU.CARD_MAX do CU.cards[i]:Hide() end
    end
    if CU.labels then
        for i = 1, CU.LABEL_MAX do CU.labels[i]:Hide() end
    end
end

local function PutLabel(text, color, y, x, w)
    CU.labeled = (CU.labeled or 0) + 1
    local fs = CU.labels[CU.labeled]
    if not fs then return y end
    local a, b, c = Fnt(14)
    if fs.SetFont then fs:SetFont(a, b, c) end
    if w then fs:SetWidth(w) end
    fs:SetText(text)
    fs:SetTextColor(_G.DF_NS.VisualComp.RGB(color[1], color[2], color[3]))
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", TT.child, "TOPLEFT", x or CU.PAD, -y)
    fs:Show()
    local h = FSHeight(fs)
    fs.__cy, fs.__ch, fs.__cgen = y, h, TT.__renderGen
    return y + h + CU.GAP
end

local function PutRow(item, x, w, y)
    CU.used = (CU.used or 0) + 1
    local fr = CU.rows[CU.used]
    if not fr then return y end
    if w then fr:SetWidth(w) end
    local tw = (w or TT.FULL_W) - CU.PAD * 2 - CU.ICON - 8
    if tw < 40 then tw = 40 end
    if fr.__c.SetWidth then fr.__c:SetWidth(tw) end
    if fr.__d.SetWidth then fr.__d:SetWidth(tw) end
    fr:ClearAllPoints()
    fr:SetPoint("TOPLEFT", TT.child, "TOPLEFT", x or 0, -y)
    fr.__a:SetText(item.a)
    fr.__a:SetTextColor(_G.DF_NS.VisualComp.RGB(item.ac[1], item.ac[2], item.ac[3]))
    fr.__b:SetText(item.b or "")
    fr.__b:SetTextColor(_G.DF_NS.VisualComp.RGB(item.bc[1], item.bc[2], item.bc[3]))
    if fr.__tex.SetTexture then fr.__tex:SetTexture(item.icon or FALLBACK_ICON) end
    fr.__c:SetText(item.c or "")
    fr.__c:SetTextColor(_G.DF_NS.VisualComp.RGB(item.cc[1], item.cc[2], item.cc[3]))
    fr.__d:SetText(item.d or "")
    fr.__d:SetTextColor(_G.DF_NS.VisualComp.RGB((item.dc or C_DIM)[1], (item.dc or C_DIM)[2], (item.dc or C_DIM)[3]))
    fr.__showD = (item.d ~= nil and item.d ~= "")
    fr.__tipText = item.tip
    fr.__tipSub = item.tipSub
    fr.__act = item.act
    fr:Show()
    local hc = FSHeight(fr.__c)
    local hd = 0
    if fr.__showD then
        fr.__d:ClearAllPoints()
        fr.__d:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.PAD + CU.ICON + 8, -(CU.TOP + hc + 2))
        fr.__d:Show()
        hd = FSHeight(fr.__d)
    else
        fr.__d:Hide()
    end
    local h = CU.TOP + hc + (hd > 0 and (2 + hd) or 0) + CU.ROW_PAD_BOT
    fr:SetHeight(h)
    fr.__cy, fr.__ch, fr.__cgen = y, h, TT.__renderGen
    return y + h + CU.GAP
end

local function Finish(y, cap)
    TT.child:SetHeight(y + CU.GAP)
    TT.overflowed = (CU.used or 0) > (cap or CU.ROW_MAX)
end

function CU.HideRows()
    if not CU.built then return end
    for i = 1, CU.ROW_MAX do
        if CU.rows[i] then CU.rows[i]:Hide() end
    end
    for i = 1, CU.CARD_MAX do
        if CU.cards[i] then CU.cards[i]:Hide() end
    end
    for i = 1, CU.LABEL_MAX do
        if CU.labels[i] then CU.labels[i]:Hide() end
    end
end

function CU.Cull(gen, vTop, vBot)
    if not CU.built then return end
    local viewH = vBot - vTop
    local function one(el)
        if not el or el.__cgen ~= gen then return end
        local cy, ch = el.__cy, el.__ch
        if type(cy) ~= "number" or type(ch) ~= "number" then return end
        local show = ((cy + ch) > vTop) and (cy < vBot)
        if show then el:Show() else el:Hide() end
    end
    for i = 1, CU.ROW_MAX do
        if CU.rows[i] then one(CU.rows[i]) end
    end
    for i = 1, CU.CARD_MAX do
        if CU.cards[i] then one(CU.cards[i]) end
    end
    for i = 1, CU.LABEL_MAX do
        if CU.labels[i] then one(CU.labels[i]) end
    end
end

local function SpellEntry(d, cls, e)
    local ranks = Ranks(d, cls, e.spell)
    local id = KnownId(ranks)
    local known = id ~= nil
    local shown = id or BaseId(ranks)
    return {
        a = SpellName(shown) or e.spell,
        ac = known and CU.OK or CU.LATER,
        b = known and L["已掌握"] or "",
        bc = known and CU.OK or CU.LATER,
        c = e.note or "",
        cc = C_DIM,
        dc = C_DIM,
        icon = SpellIcon(shown),
        tip = SpellName(shown) or e.spell,
        tipSub = e.note or "",
        act = function()
            if known then PickUpSpell(id) end
        end,
    }
end

function CU.RenderRotation()
    local cls, spec = TT.PaintHeader()
    if not cls then return end
    Ensure()
    if not CU.built then return end
    Reset()
    local d = Combat()
    local y = CU.TOP_PAD
    y = PutLabel(L["自上而下 = 优先级，用第一个就绪的"] .. "，" .. L["金色 = 以后才解锁"]
        .. " · " .. L["点击拣起放入动作条"], C_DIM, y, 0, TT.FULL_W - 2 * CU.PAD)
    y = y + CU.GAP
    local rot = d and d.rotation and d.rotation[cls] and d.rotation[cls][spec]
    if rot and rot.note and rot.note ~= "" then
        y = PutLabel(rot.note, C_DIM, y, 0, TT.FULL_W - 2 * CU.PAD)
        y = y + CU.GAP
    end
    local colW = math.floor((TT.FULL_W - CU.CARD_GAP) / 2)
    local colX = colW + CU.CARD_GAP
    local yHdr = PutLabel(L["单体目标"], C_TEXT, y, 0, colW)
    local yAoe = PutLabel(L["多目标"], C_TEXT, y, colX, colW)
    if not rot then
        yHdr = PutLabel(L["暂无输出循环数据"], C_GREY, yHdr, 0, colW)
        yAoe = PutLabel(L["暂无输出循环数据"], C_GREY, yAoe, colX, colW)
        Finish(math.max(yHdr, yAoe), CU.ROW_MAX)
        return
    end
    for _, e in ipairs(rot.st or {}) do
        yHdr = PutRow(SpellEntry(d, cls, e), 0, colW, yHdr)
    end
    local aoe = rot.aoe or {}
    if #aoe == 0 then
        yAoe = PutLabel(L["暂无 AOE 循环数据"], C_DIM, yAoe, colX, colW)
    else
        for _, e in ipairs(aoe) do
            yAoe = PutRow(SpellEntry(d, cls, e), colX, colW, yAoe)
        end
    end
    Finish(math.max(yHdr, yAoe), CU.ROW_MAX)
end

local function LayoutCard(fr, card, y)
    fr:Show()
    fr:SetWidth(CARD_W)
    fr.__tex:SetTexture(card.icon or FALLBACK_ICON)
    fr.__name:SetText(card.name)
    fr.__name:SetTextColor(_G.DF_NS.VisualComp.RGB(card.color[1], card.color[2], card.color[3]))
    fr.__name:SetWidth(CARD_IN - CU.CARD_ICON - 8 - CU.DET_W - 8)
    if card.state then
        fr.__chipFS:SetText(card.state)
        if DG.BadgeTint then DG.BadgeTint(fr.__chip, card.color) end
        local cw = tonumber(fr.__chipFS:GetStringWidth()) or 40
        fr.__chip:SetWidth(cw + 2 * CU.CHIP_PAD)
        fr.__chip:ClearAllPoints()
        fr.__chip:SetPoint("TOPLEFT", fr, "TOPLEFT",
            CU.CARD_PAD + CU.CARD_ICON + 8, -(CU.CHIP_Y))
        fr.__chip.__tip = card.tip
        fr.__chip:Show()
    else
        fr.__chip.__tip = nil
        fr.__chip:Hide()
    end
    fr.__what:SetText((_G.DF_NS.VisualComp.Code("ffd100")) .. L["用途"] .. "|r " .. (card.what or ""))
    fr.__what:ClearAllPoints()
    fr.__what:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.CARD_PAD, -(CU.WHAT_Y))
    fr.__what:Show()
    local hw = FSHeight(fr.__what)
    local boxY = CU.WHAT_Y + hw + 8
    fr.__box:ClearAllPoints()
    fr.__box:SetPoint("TOPLEFT", fr, "TOPLEFT", CU.CARD_PAD, -boxY)
    fr.__box:SetWidth(CARD_IN)
    fr.__bodyFS:SetText(card.body or "")
    fr.__bodyFS:Show()
    local hb = FSHeight(fr.__bodyFS)
    fr.__box:SetHeight(hb + 16)
    fr.__box:Show()
    fr:SetHeight(boxY + hb + 16 + 10 + CU.CARD_BTN_H + CU.CARD_PAD)
    fr.__det.__macroName, fr.__det.__explain = card.name, card.explain
    fr.__det.__macroBody = card.body
    fr.__macroName, fr.__macroBody = card.name, card.body
    fr.__mk.__macroName, fr.__mk.__legacy, fr.__mk.__body = card.full, card.legacy, card.body
    fr.__mk.__icon = card.icon
    fr.__cp.__macroName, fr.__cp.__macroBody = card.name, card.body
    fr:ClearAllPoints()
    fr:SetPoint("TOPLEFT", TT.child, "TOPLEFT", (card.col - 1) * (CARD_W + CU.CARD_GAP), -y)
    fr.__cy, fr.__ch, fr.__cgen = y, fr:GetHeight() or 0, TT.__renderGen
    return fr
end

local function MacroCard(d, cls, m)
    local body, missing = ResolveBody(d, cls, m.body or "")
    local color, state, tip
    if #missing > 0 then
        color = CU.WARN
        state = L["还缺技能"]
        tip = format(L["还缺技能：%s"], table.concat(missing, "、"))
    end
    local icon
    local firstKey = (m.body or ""):match("{(.-)}")
    if firstKey then
        local ranks = Ranks(d, cls, firstKey)
        local tex = SpellIcon(KnownId(ranks) or BaseId(ranks))
        if tex and tex ~= FALLBACK_ICON then icon = tex end
    end
    local nm = m.name or ""
    return {
        name = nm,
        full = nm .. CU.MACRO_SUFFIX,
        legacy = m.legacy,
        body = body,
        what = m.what or "",
        explain = m.explain,
        missing = missing,
        color = color or CU.OK,
        state = state,
        tip = tip,
        icon = icon,
    }
end

function CU.RenderMacro()
    local cls = TT.PaintHeader()
    if not cls then return end
    Ensure()
    if not CU.built then return end
    Reset()
    local d = Combat()
    local y = CU.TOP_PAD
    local list = d and d.macros and d.macros[cls]
    if not list or #list == 0 then
        y = PutLabel(L["暂无宏数据"], C_GREY, y)
        Finish(y)
        return
    end
    local row = {}
    local function flush()
        if #row == 0 then return end
        local built, maxH = {}, 0
        for i, card in ipairs(row) do
            card.col = i
            local slot = CU.cards[CU.used + 1]
            if not slot then break end
            local fr = LayoutCard(slot, card, y)
            CU.used = (CU.used or 0) + 1
            built[i] = fr
            local h = fr:GetHeight() or 0
            if h > maxH then maxH = h end
        end
        for i = 1, #built do
            built[i]:SetHeight(maxH)
            built[i].__ch = maxH
        end
        y = y + maxH + CU.CARD_GAP
        row = {}
    end
    local col = 0
    for _, m in ipairs(list) do
        row[#row + 1] = MacroCard(d, cls, m)
        col = col + 1
        if col >= CU.CARD_COLS then
            col = 0
            flush()
        end
    end
    flush()
    Finish(y, CU.CARD_MAX)
end

local CB = ns.ClassBisUI or {}
ns.ClassBisUI = CB

local Host2 = ns.ProfHost
local MakeFS2, NewButton2 = Host2.MakeFS, Host2.NewButton
local GOLD, GREY, DIM, TXT = Host2.C_GOLD, Host2.C_GREY, Host2.C_DIM, Host2.C_TEXT

local function T(key, dflt)
    local v = L[key]
    if type(v) == "string" and v ~= "" then return v end
    return dflt
end

CB.MAX_SLOT = 17
CB.MAX_OPT = 18
CB.OPT_ROWS = 5
CB.OPT_MIN_H = 46
CB.OPT_MAX_H = 53
CB.BOX_MIN = 140
CB.TIER_F = 8
CB.TAG_F = 9
CB.TAG_ZH = { pre = T("团前", "团前") }
CB.KV_MAX = 7
CB.GAP = 8
CB.LABEL_W = 68
CB.MAT_PER_ROW = 2
CB.MAT_ROWS = 4
CB.MAT_MAX = CB.MAT_PER_ROW * CB.MAT_ROWS
CB.MAT_ROW_H = 26
CB.MAT_TEXT_DY = math.floor((CB.MAT_ROW_H - 12) / 2 + 0.5)
CB.MAT_GAP = 8
CB.MAT_ICON = 16
CB.MAT_NAME_X = 20
CB.MAT_CNT_W = 26
CB.TAG_GAP = 8
CB.LEFT_W = 420
CB.PIN_W = 56
CB.QM_W = 76
CB.BTN_H = 24
CB.ICON = 32
CB.SEL_H = 24
CB.SEL_GAP = 8
CB.SEL_MAX = 6
CB.CELL_MIN = 40
local RIGHT_W = tonumber(TT.RIGHT_W) or 319
CB.RIGHT_W = RIGHT_W
CB.BOX_W = math.max(200, RIGHT_W - CB.LEFT_W - CB.GAP)
CB.MAT_X = 10 + CB.LABEL_W
CB.INNER_W = math.max(120, RIGHT_W - 10 - CB.LABEL_W - 10)
CB.BOX_IN_W = math.max(96, CB.BOX_W - 10 - CB.LABEL_W - 10)
CB.VAL_W = CB.BOX_IN_W
CB.MAT_W = math.max(96, math.floor((CB.BOX_IN_W - CB.MAT_GAP) / CB.MAT_PER_ROW) - 1)
CB.MAT_PITCH = CB.MAT_W + CB.MAT_GAP
CB.MAT_CNT_X = CB.MAT_W - CB.MAT_CNT_W - 3
CB.MAT_NAME_W = math.max(36, math.min(60, CB.MAT_CNT_X - CB.MAT_NAME_X - 2))
CB.MAT_PREVIEW = 2
CB.DET_HEADER = 30
CB.DET_FOOT = 38
CB.DET_INLINE_H = 200
CB.OPT_BAR_VER = 2
local CNT_GREY = { 0x8a / 255, 0x94 / 255, 0xa2 / 255 }
local TIMES = T("×", "×")

CB.TAG_INK = {
    b = { 0.86, 0.70, 1.00 }, q = { 1.00, 0.82, 0.36 },
    c = { 0.40, 0.95, 0.78 }, v = { 1.00, 0.58, 0.42 },
}
CB.TAG_INK_N = { 0.62, 0.62, 0.68 }
CB.QCOL = {
    [5] = { 1.00, 0.50, 0.00 }, [4] = { 0.64, 0.21, 0.93 },
    [3] = { 0.00, 0.44, 0.87 }, [2] = { 0.12, 1.00, 0.00 },
    [1] = { 1.00, 1.00, 1.00 }, [0] = { 0.62, 0.62, 0.62 },
}
CB.SLOT_ZH = {
    head = T("头部", "头部"), neck = T("颈部", "颈部"), shoulder = T("肩部", "肩部"),
    back = T("背部", "背部"), chest = T("胸部", "胸部"), wrist = T("手腕", "手腕"),
    hands = T("手部", "手部"), waist = T("腰部", "腰部"), legs = T("腿部", "腿部"),
    feet = T("脚", "脚"), finger = T("戒指", "戒指"), finger2 = T("戒指", "戒指"),
    trinket = T("饰品", "饰品"), trinket2 = T("饰品", "饰品"),
    ["two-hand"] = T("双手武器", "双手武器"), main = T("主手", "主手"),
    off = T("副手", "副手"), ranged = T("远程", "远程"),
}
CB.COL_L = { "head", "neck", "shoulder", "back", "chest", "wrist" }
CB.COL_W = { "main", "off", "ranged" }
CB.COL_R = { "hands", "waist", "legs", "feet", "finger", "finger2", "trinket", "trinket2" }
CB.SLOT_LEFT = {}
for _, k in ipairs(CB.COL_L) do CB.SLOT_LEFT[#CB.SLOT_LEFT + 1] = k end
for _, k in ipairs(CB.COL_W) do CB.SLOT_LEFT[#CB.SLOT_LEFT + 1] = k end
CB.SLOT_RIGHT = {}
for _, k in ipairs(CB.COL_R) do CB.SLOT_RIGHT[#CB.SLOT_RIGHT + 1] = k end
CB.KIND = { b = T("掉落", "掉落"), q = T("任务", "任务"), c = T("制造", "制造"),
            v = T("商人", "商人"), r = T("稀有", "稀有"), w = T("世界", "世界"),
            n = T("未知", "未知") }

CB.TIER_ZH = {
    T("最佳", "最佳"), T("优异", "优异"), T("良好", "良好"),
    T("备选", "备选"), T("其他", "其他"),
}
CB.TIER_INK = {
    { 0.95, 0.78, 0.35 }, { 0.72, 0.48, 0.95 }, { 0.35, 0.68, 1.00 },
    { 0.45, 0.85, 0.55 }, { 0.62, 0.62, 0.68 },
}

CB.SRC_NAME_ZH = { Kormok = "库尔莫克", ["Lord Valthalak"] = "瓦塔拉克公爵" }
CB.SRC_CAT = {
    ["专业制作"] = "c", ["任务奖励"] = "q", ["商人"] = "v",
    ["世界掉落"] = "w", ["首领掉落"] = "b", ["任何敌人"] = "b",
    ["Tribute"] = "b", ["稀有"] = "b",
}

local TokenOutIdx = nil
local function TokenDropOf(n)
    local idx = TokenOutIdx
    if idx == nil then
        idx = {}
        TokenOutIdx = idx
        local toks = ns.LootToken and ns.LootToken.tokens
        if type(toks) == "table" then
            for tid, outs in pairs(toks) do
                if type(tid) == "number" and type(outs) == "table" then
                    for i = 1, #outs do
                        local oid = tonumber(outs[i])
                        if oid and not idx[oid] then idx[oid] = tid end
                    end
                end
            end
        end
    end
    local tid = idx[n]
    if not tid then return nil end
    local A = ns.T1Access
    local rec = type(A) == "table" and type(A.tokens) == "table" and A.tokens[tid] or nil
    if type(rec) ~= "table" or type(rec.drop) ~= "string" or rec.drop == "" then return nil end
    return tid, rec
end

function CB.GearSrcRaw(id)
    local n = tonumber(id)
    if not n then return nil end
    local fix = ns.BisSrcFix
    if type(fix) == "table" then
        local v0 = fix[n]
        if type(v0) == "string" and v0 ~= "" then return v0 end
    end
    local src = nil
    if type(ns.EnsureGearSrc) == "function" then
        local ok, t = pcall(ns.EnsureGearSrc)
        if ok and type(t) == "table" then src = t end
    end
    if type(src) ~= "table" and type(ns.GearSrc) == "table" then src = ns.GearSrc end
    if type(src) == "table" then
        local v = src[n]
        if type(v) == "string" and v ~= "" then return v end
    end
    local gd = nil
    if type(ns.GearData) == "table" then gd = ns.GearData end
    if type(gd) == "table" and type(gd.items) == "table" then
        local v2 = gd.items[n]
        if type(v2) == "string" and v2 ~= "" then return v2 end
    end
    local gm = ns.GearModule
    local so = gm and gm.srcOf and gm.srcOf[n]
    if type(so) == "table" and type(so.inst) == "table" then
        local iname = so.inst.name
        local lc = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
        if lc == "enUS" and type(so.inst.nameEn) == "string" and so.inst.nameEn ~= "" then
            iname = so.inst.nameEn
        end
        if type(iname) == "string" and iname ~= "" then
            if type(so.boss) == "string" and so.boss ~= "" then
                return so.boss .. "|" .. iname
            end
            return T("首领掉落", "首领掉落") .. "|" .. iname
        end
    end
    local tid, trec = TokenDropOf(n)
    if tid then
        local zoneName = ""
        local dz = trec.dropZone
        if type(dz) == "string" and dz ~= "" then
            local rd = ns.RaidModule and ns.RaidModule.DETAILS
            if type(rd) == "table" then
                for cn, r in pairs(rd) do
                    if type(cn) == "string" and type(r) == "table" and r.id == dz then zoneName = cn break end
                end
            end
        end
        local lc = (type(DF_Locale) == "function") and DF_Locale() or "zhCN"
        local boss = trec.drop
        local sep = (lc == "enUS") and " · " or "·"
        if zoneName ~= "" then return T("首领掉落", "首领掉落") .. "|" .. zoneName .. sep .. boss end
        return T("首领掉落", "首领掉落") .. "|" .. boss
    end
    return nil
end

function CB.GearSrc(id)
    local raw = CB.GearSrcRaw(id)
    if type(raw) ~= "string" then return nil end
    local segs = {}
    for s in string.gmatch(raw .. "|", "([^|]*)|") do
        local t = s:gsub("^%s+", ""):gsub("%s+$", "")
        if t ~= "" then segs[#segs + 1] = t end
    end
    if #segs == 0 then return nil end
    for i = 1, #segs do
        local z = CB.SRC_NAME_ZH and CB.SRC_NAME_ZH[segs[i]]
        if z and z ~= "" then segs[i] = z end
    end
    local kind, detail = nil, nil
    for i = 1, #segs do
        local s = segs[i]
        local hit = nil
        if CB.SRC_CAT[s] then
            hit = s
        else
            for cat in pairs(CB.SRC_CAT) do
                if s:sub(1, #cat) == cat then hit = cat break end
            end
        end
        if hit then
            kind = CB.SRC_CAT[hit]
            local rest = s:sub(#hit + 1):gsub("^[·:：%s]+", "")
            if rest ~= "" then
                detail = (detail and (detail .. "|" .. rest)) or rest
            end
        else
            detail = (detail and (detail .. "|" .. s)) or s
        end
    end
    if kind == "b" and detail then
        local m1, m2 = detail:match("^(.-)·(.*)$")
        if m1 and m1 ~= "" then return "b", m1, (m2 or "") end
        return "b", detail, ""
    end
    if kind then return kind, detail or "", "" end
    if #segs == 2 then return "b", segs[2], segs[1] end
    return "n", segs[1], ""
end

function CB.FixRec(rec)
    if type(rec) ~= "table" then return rec end
    local id = rec[1]
    if type(id) ~= "number" then return rec end
    local gk, gp, gb = CB.GearSrc(id)
    if gk ~= nil then
        rec[2] = gk
        rec[3] = gp or ""
        rec[4] = gb or ""
    end
    local q, lv = CB.ItemMeta(id)
    if type(q) == "number" and q > 0 then rec[6] = q end
    if type(lv) == "number" and lv > 0 then rec[5] = lv end
    return rec
end

local vendFacIdx = nil
local function FacIdByName(place)
    local fd = ns.FactionsData
    if type(fd) ~= "table" or type(place) ~= "string" or place == "" then return nil end
    if vendFacIdx == nil then
        vendFacIdx = {}
        for i = 1, #fd do
            local f = fd[i]
            if type(f) == "table" and type(f.name) == "string" then vendFacIdx[f.name] = f.id end
        end
    end
    return vendFacIdx[place]
end

function CB.VendMark(id, place)
    local fid = FacIdByName(place)
    if fid then
        local q = ns.FactionQM and ns.FactionQM[fid]
        if type(q) == "table" and type(q[1]) == "number" and type(q[2]) == "number"
            and type(q[3]) == "number" and type(q[4]) == "number" then
            return q[1], q[2], q[3], q[4], true
        end
        return nil, nil, nil, nil, true
    end
    local GV = nil
    if type(ns.EnsureGearVendors) == "function" then
        local ok, t = pcall(ns.EnsureGearVendors)
        if ok and type(t) == "table" then GV = t end
    end
    if type(GV) ~= "table" then GV = ns.GearVendors end
    local rows = GV and GV[id]
    if type(rows) ~= "table" or #rows == 0 then return nil end
    local f
    if UnitFactionGroup then
        local ok, eng = pcall(UnitFactionGroup, "player")
        if ok and eng == "Alliance" then f = "a"
        elseif ok and eng == "Horde" then f = "h" end
    end
    local SP = ns.GearVendorSpawns
    for i = 1, #rows do
        local r = rows[i]
        local nid, side = r[1], r[3]
        if type(nid) == "number" and (not side or not f or side == f) then
            local sp = SP and SP[nid]
            if type(sp) == "table" and type(sp[1]) == "table"
                and type(sp[1][2]) == "number" then
                return nid, sp[1][2], sp[1][3], sp[1][4], false
            end
        end
    end
    return nil
end

local function QColor(q)
    local c = CB.QCOL[tonumber(q) or 0] or CB.QCOL[0]
    return c[1], c[2], c[3]
end

local SRC_TXT = {
    b = T("五人本", "五人本"), q = T("任务", "任务"), c = T("专业", "专业"),
    v = T("商人", "商人"), w = T("世界", "世界"), r = T("稀有", "稀有"),
}
local SRC_CHIP = {
    b = T("五人本", "五人本"), q = T("任务", "任务"), c = T("专业", "专业"),
    v = T("商人", "商人"), w = T("世界", "世界"), r = T("稀有", "稀有"),
}
local SRC_INK = {
    b = CB.QCOL[3], q = CB.TAG_INK.q, c = CB.QCOL[5],
    v = CB.QCOL[2], w = CB.QCOL[0], r = CB.QCOL[4],
}
local SRC_INK_N = CB.QCOL[0]

local RaidPlaceCache = nil
local function RaidPlaceSet()
    if RaidPlaceCache ~= nil then return RaidPlaceCache end
    local t = {}
    RaidPlaceCache = t
    local function add(s)
        if type(s) == "string" and s ~= "" then t[s] = true end
    end
    local rd = ns.RaidModule and ns.RaidModule.DETAILS
    if type(rd) == "table" then
        for cn, rec in pairs(rd) do
            add(cn)
            if type(rec) == "table" then add(rec.nameEn) end
        end
    end
    local dd = ns.DungeonData and ns.DungeonData.dungeons
    if type(dd) == "table" then
        for i = 1, #dd do
            local d = dd[i]
            if type(d) == "table" and type(d.name) == "string" and d.name ~= "" then
                if d.name:find("巢穴", 1, true) or d.name:find("海加尔", 1, true) or d.name:find("深穴", 1, true) then
                    add(d.name)
                    add(d.nameEn)
                end
            end
        end
    end
    return t
end

local function IsRaidPlace(place)
    if type(place) ~= "string" or place == "" then return false end
    local t = RaidPlaceSet()
    if t[place] then return true end
    local core = place:match("^(.-)[·（(]")
    if core and core ~= "" and t[core] then return true end
    for nm in pairs(t) do
        if #place > #nm and place:find(nm, 1, true) then return true end
    end
    return false
end

local function TagOf(k, place)
    if k == "b" and IsRaidPlace(place) then return "r" end
    return k
end

local function PaintSrcTag(bt, k, place)
    local kk = TagOf(k, place)
    local txt = (kk == "r" and T("团本", "团本")) or SRC_TXT[k] or T("未知", "未知")
    local ink = (kk == "r" and CB.TAG_INK.b) or SRC_INK[k] or SRC_INK_N
    local hui = ns.hui
    if bt.tag and hui and hui.PaintSolidChip then
        hui.PaintSolidChip(bt.tag, txt, ink, nil, 12)
        bt.tag:ClearAllPoints()
        bt.tag:SetPoint("TOPRIGHT", bt, "TOPRIGHT", -8, -8)
        bt.tag:Show()
        if bt.tagTxt then bt.tagTxt:Hide() end
    elseif bt.tagTxt then
        bt.tagTxt:SetText(txt)
        bt.tagTxt:SetTextColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
        bt.tagTxt:ClearAllPoints()
        bt.tagTxt:SetPoint("TOPRIGHT", bt, "TOPRIGHT", -10, -8)
        bt.tagTxt:Show()
    end
end

local function Card(fr, r, base)
    if ns.hui and ns.hui.HuiCardFX then
        ns.hui.HuiCardFX(fr, r or 6, base or 2)
    else
        fr:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8",
                         edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        fr:SetBackdropColor(1, 1, 1, 0.04)
        fr:SetBackdropBorderColor(1, 1, 1, 0.10)
    end
    if (r or 6) == 6 and ns.ForeverSkin and ns.ForeverSkin.WardrobeCard then ns.ForeverSkin.WardrobeCard(fr) end
end

local function Ensure()
    if CB.built and CB.optView and not (CB.optView.SetScrollChild and CB.optView.GetVerticalScroll) then
        if CB.frame then CB.frame:Hide() end
        CB.built = nil
        CB.optView = nil
        CB.optChild = nil
        CB.opts = nil
        CB.box = nil
        CB.optTrack = nil
        CB.optThumb = nil
    end
    if CB.built then return end
    local child = TT.child
    if not child then return end
    CB.built = true
    local function y() if coroutine.running() then coroutine.yield() end end

    local fr = CreateFrame("Frame", nil, child)
    fr:SetWidth(TT.RIGHT_W)
    fr:Hide()
    CB.frame = fr
    CB.slotIdx = CB.slotIdx or 1
    CB.optIdx = CB.optIdx or 1

    CB.slots = {}
    for i = 1, CB.MAX_SLOT do
        local bt = CreateFrame("Button", nil, fr, "BackdropTemplate")
        bt:RegisterForClicks("LeftButtonUp")
        bt:Hide()
        Card(bt, 6, 2)
        bt.ic = bt:CreateTexture(nil, "ARTWORK")
        bt.ic:SetSize(CB.ICON, CB.ICON)
        bt.ic:SetPoint("LEFT", bt, "LEFT", 8, 0)
        bt.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        bt.ic:SetTexture(FALLBACK_ICON)
        bt.nm = MakeFS2(bt, 14, TXT, "LEFT")
        bt.nm:SetWordWrap(false)
        bt.ench = MakeFS2(bt, 12, DIM, "LEFT")
        bt.ench:SetWordWrap(false)
        bt.ench:SetWidth(120)
        bt.ench:Hide()
        bt.enchIc = bt:CreateTexture(nil, "ARTWORK")
        bt.enchIc:SetSize(14, 14)
        bt.enchIc:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        bt.enchIc:Hide()
        bt.enchBtn = CreateFrame("Frame", nil, bt)
        bt.enchBtn:EnableMouse(true)
        bt.enchBtn:SetScript("OnEnter", function(self)
            local e = self.__e
            if not e then return end
            local GT = GameTooltip
            if not GT then return end
            GT:SetOwner(self, "ANCHOR_RIGHT")
            local shown = false
            if e.spell and type(GT.SetSpellByID) == "function" then
                local ok = pcall(GT.SetSpellByID, GT, e.spell)
                shown = ok
            end
            if not shown and e.item and type(GT.SetItemByID) == "function" then
                local ok = pcall(GT.SetItemByID, GT, e.item)
                shown = ok
            end
            if shown then
                if e.effect and type(GT.AddLine) == "function" then
                    pcall(GT.AddLine, GT, "",_G.DF_NS.VisualComp.RGB( 0.6, 0.75, 1))
                    pcall(GT.AddLine, GT, tostring(e.effect), 1, 1, 1)
                end
                GT:Show()
            end
        end)
        bt.enchBtn:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        bt.enchBtn:SetScript("OnMouseDown", function() end)
        bt.enchBtn:Hide()
        if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH then
            bt.ownChip = ns.hui.MakeSolidChip(bt, (bt:GetFrameLevel() or 1) + 2, ns.hui.ChipH(11) + 4)
            bt.ownChip:Hide()
        else
            bt.ownTxt = MakeFS2(bt, 11, GREY, "RIGHT")
            bt.ownTxt:Hide()
        end
        bt:SetScript("OnEnter", function(self)
            self.__hover = true
            CB.PaintState(self)
            CB.Tip(self, true)
        end)
        bt:SetScript("OnLeave", function(self)
            self.__hover = false
            CB.PaintState(self)
            CB.Tip(self, false)
        end)
        bt:SetScript("OnClick", function(self, button)
            if CB.ModClick(self, button) then return end
            if self.__idx then
                CB.slotIdx = self.__idx
                CB.optIdx = 1
                CB.optFocus = nil
                CB.optAuto = true
                CB.Paint()
            end
        end)
        CB.slots[i] = bt
        if i % 2 == 0 then y() end
    end
    y()

    CB.selRow = CreateFrame("Frame", nil, fr)
    CB.selRow:SetSize(TT.RIGHT_W, CB.SEL_H)
    CB.selRow:Hide()
    CB.selLb = MakeFS2(CB.selRow, 14, GREY, "LEFT")
    CB.selLb:SetPoint("LEFT", CB.selRow, "LEFT", 10, 0)
    CB.selLb:SetText(T("方案选择", "方案选择"))
    CB.selLb:Hide()
    CB.selBtns = {}
    for i = 1, CB.SEL_MAX do
        local bt = NewButton2(CB.selRow, "", 60, CB.SEL_H, 12)
        bt:Hide()
        bt:SetScript("OnClick", function(self)
            local idx = self.__idx
            if not idx or idx == CB.presetIdx then return end
            CB.presetIdx = idx
            CB.slotIdx = 1
            CB.optIdx = 1
            CB.optFocus = nil
            CB.Paint()
        end)
        CB.selBtns[i] = bt
    end
    y()

    if not CB.optView then
        local v = CreateFrame("ScrollFrame", nil, fr)
        if v.SetClipsChildren then v:SetClipsChildren(true) end
        v:EnableMouseWheel(true)
        v:SetScript("OnMouseWheel", function(_, delta)
            if not CB.optWheel then return end
            CB.optWheel(delta)
        end)
        local ch = CreateFrame("Frame", nil, v)
        ch:SetSize(1, 10)
        v:SetScrollChild(ch)
        CB.optView = v
        CB.optChild = ch
    end
    if not CB.optTrack then
        local tr = CreateFrame("Frame", nil, fr)
        tr:SetWidth(7)
        tr:SetFrameLevel((fr:GetFrameLevel() or 1) + 4)
        if ns.hui and ns.hui.BuildCapsule then
            ns.hui.BuildCapsule(tr, 3, ns.hui.layer.L2)
        else
            local bg = tr:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(tr)
            bg:SetColorTexture(0, 0, 0, 0.25)
        end
        local th = CreateFrame("Button", nil, tr)
        th:SetWidth(5)
        th:EnableMouse(true)
        if ns.hui and ns.hui.BuildCapsule then
            ns.hui.BuildCapsule(th, 2, ns.hui.layer.L4)
            th.__hov = ns.hui.BuildCapsule(th, 2, ns.hui.layer.L5)
            for _, t in ipairs(th.__hov) do t:Hide() end
            th:SetScript("OnEnter", function(self)
                for _, t in ipairs(self.__hov) do t:Show() end
            end)
            th:SetScript("OnLeave", function(self)
                for _, t in ipairs(self.__hov) do t:Hide() end
            end)
        else
            local tex = th:CreateTexture(nil, "OVERLAY")
            tex:SetAllPoints(th)
            tex:SetColorTexture(1, 1, 1, 0.30)
        end
        th:SetPoint("TOP", tr, "TOP", 0, -1)
        th:SetScript("OnMouseDown", function(self, button)
            if button ~= "LeftButton" then return end
            local scale = (UIParent and UIParent:GetEffectiveScale()) or 1
            local _, cy0 = GetCursorPosition()
            cy0 = cy0 / scale
            local sc0 = (CB.optView and CB.optView:GetVerticalScroll()) or 0
            self:SetScript("OnUpdate", function()
                local ds = CB.optView
                if not ds then return end
                local _, cy = GetCursorPosition()
                cy = cy / scale
                local vh = ds:GetHeight() or 0
                local chh = (CB.optChild and CB.optChild:GetHeight()) or 0
                local ms = math.max(0, chh - vh)
                local trackH = ((CB.optTrack and CB.optTrack:GetHeight()) or 0) - 2
                local thH = self:GetHeight() or 0
                local span = trackH - thH
                if span <= 0 then return end
                local s = sc0 + (cy0 - cy) / span * ms
                if s < 0 then s = 0 elseif s > ms then s = ms end
                ds:SetVerticalScroll(s)
                if CB.UpdateOptBar then CB.UpdateOptBar() end
            end)
        end)
        th:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
        th:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
        if ns.ForeverSkin then ns.ForeverSkin.Scroll(tr, th) end
        tr:Hide()
        th:Hide()
        CB.optTrack = tr
        CB.optThumb = th
        CB.__optBarVer = CB.OPT_BAR_VER
    end
    CB.opts = {}
    for i = 1, CB.MAX_OPT do
        local bt = CreateFrame("Button", nil, CB.optChild, "BackdropTemplate")
        bt:RegisterForClicks("LeftButtonUp")
        bt:Hide()
        Card(bt, 6, 2)
        bt.rk = MakeFS2(bt, 11, DIM, "LEFT")
        bt.rk:SetPoint("LEFT", bt, "LEFT", 10, 0)
        bt.rk:SetWidth(38)
        if bt.rk.SetWordWrap then bt.rk:SetWordWrap(true) end
        bt.ic = bt:CreateTexture(nil, "ARTWORK")
        bt.ic:SetSize(CB.ICON, CB.ICON)
        bt.ic:SetPoint("LEFT", bt, "LEFT", 46, 0)
        bt.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        bt.ic:SetTexture(FALLBACK_ICON)
        bt.nm = MakeFS2(bt, 14, TXT, "LEFT")
        bt.nm:SetWordWrap(false)
        bt.nm:SetPoint("TOPLEFT", bt, "TOPLEFT", 84, -13)
        bt.src = MakeFS2(bt, 12, GREY, "LEFT")
        bt.src:SetWordWrap(false)
        bt.src:SetPoint("TOPLEFT", bt, "TOPLEFT", 84, -33)
        bt.iv = MakeFS2(bt, 12, GREY, "RIGHT")
        bt.iv:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -10, 8)
        bt.tag = nil
        bt.tagTxt = MakeFS2(bt, 12, GREY, "RIGHT")
        bt.tagTxt:SetWordWrap(false)
        bt.tagTxt:SetPoint("TOPRIGHT", bt, "TOPRIGHT", -10, -8)
        if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH and ns.hui.PaintSolidChip then
            bt.tag = ns.hui.MakeSolidChip(bt, (bt:GetFrameLevel() or 1) + 2, ns.hui.ChipH(12) + 4)
        end
        bt:EnableMouseWheel(true)
        bt:SetScript("OnMouseWheel", function(_, delta)
            if not CB.optWheel then return end
            CB.optWheel(delta)
        end)
        bt:SetScript("OnEnter", function(self)
            self.__hover = true
            CB.PaintState(self)
            CB.Tip(self, true)
        end)
        bt:SetScript("OnLeave", function(self)
            self.__hover = false
            CB.PaintState(self)
            CB.Tip(self, false)
        end)
        bt:SetScript("OnClick", function(self, button)
            if CB.ModClick(self, button) then return end
            if self.__idx then
                if CB.optFocus == self.__idx then
                    CB.optFocus = -1
                else
                    CB.optIdx = self.__idx
                    CB.optFocus = self.__idx
                end
                CB.Paint()
            end
        end)
        CB.opts[i] = bt
        if i % 2 == 0 then y() end
    end
    y()

    local box = CreateFrame("Frame", nil, CB.optChild, "BackdropTemplate")
    box:SetPoint("TOPLEFT", CB.optChild, "TOPLEFT", 0, 0)
    Card(box, 6, 2)
    CB.box = box
    y()

    CB.boxLb = MakeFS2(box, 14, GREY, "LEFT")
    CB.boxLb:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -10)
    CB.boxLb:SetText(T("来源", "来源"))
    CB.boxTitle = MakeFS2(box, 14, TXT, "LEFT")
    CB.boxTitle:SetWordWrap(false)
    CB.boxTitle:SetPoint("TOPLEFT", box, "TOPLEFT", CB.LABEL_W + 10, -10)
    CB.boxTag = MakeFS2(box, 14, TXT, "LEFT")
    CB.boxTag:SetPoint("LEFT", CB.boxTitle, "RIGHT", 8, 0)
    CB.boxChip = nil
    if ns.hui and ns.hui.MakeSolidChip and ns.hui.ChipH then
        CB.boxTag:Hide()
        CB.boxChip = ns.hui.MakeSolidChip(box, box:GetFrameLevel() + 2, ns.hui.ChipH(14) + 4)
    end
    CB.boxMeta = MakeFS2(box, 12, GREY, "LEFT")
    CB.boxMeta:SetWordWrap(false)
    local metaDY = 0
    if CB.boxChip and ns.hui and ns.hui.ChipDY then metaDY = -ns.hui.ChipDY(14) end
    CB.boxMeta:SetPoint("LEFT", CB.boxChip or CB.boxTag, "RIGHT", 8, metaDY)
    CB.boxMeta:SetPoint("RIGHT", box, "RIGHT", -10, 0)
    CB.boxMeta:SetJustifyH("LEFT")

    local dsf = CreateFrame("ScrollFrame", nil, box)
    dsf:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -CB.DET_HEADER)
    dsf:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, CB.DET_FOOT)
    if dsf.SetClipsChildren then dsf:SetClipsChildren(true) end
    dsf:EnableMouseWheel(true)
    dsf:SetScript("OnMouseWheel", function(_, delta) CB.WheelDetail(delta) end)
    local dsc = CreateFrame("Frame", nil, dsf)
    dsc:SetSize(1, 10)
    dsc:EnableMouseWheel(true)
    dsc:SetScript("OnMouseWheel", function(_, delta) CB.WheelDetail(delta) end)
    if dsf.SetScrollChild then dsf:SetScrollChild(dsc) end
    CB.detScroll = dsf
    CB.detChild = dsc
    y()
    box:EnableMouseWheel(true)
    box:SetScript("OnMouseWheel", function(_, delta) CB.WheelDetail(delta) end)

    local bob = CreateFrame("Button", nil, dsc)
    bob:SetFrameLevel(box:GetFrameLevel() + 6)
    bob:EnableMouse(true)
    bob:Hide()
    bob:SetScript("OnClick", function(self)
        if self.__dz then CB.JumpBoss(self.__dz, self.__boss) end
    end)
    bob:SetScript("OnEnter", function(self)
        if self.__txt then self.__txt:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.72, 0.24)) end
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(self.__boss or "", 1, 1, 1, true)
        _G.DF_NS.VisualComp.AddLine(GameTooltip, T("点击在地图上查看该首领", "点击在地图上查看该首领"), 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    bob:SetScript("OnLeave", function(self)
        if self.__txt then self.__txt:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.86, 0.40)) end
        if GameTooltip then GameTooltip:Hide() end
    end)
    CB.bossHit = bob
    y()

    CB.kv = {}
    for i = 1, CB.KV_MAX do
        local k = MakeFS2(dsc, 14, GREY, "LEFT")
        local v = MakeFS2(dsc, 14, TXT, "LEFT")
        v:SetWordWrap(false)
        v:SetWidth(CB.VAL_W)
        CB.kv[i] = { k = k, v = v }
    end
    y()

    CB.matLb = MakeFS2(dsc, 14, GREY, "LEFT")
    CB.matLb:SetText(T("材料", "材料"))
    CB.matLb:Hide()
    CB.matToggle = CreateFrame("Button", nil, dsc)
    CB.matToggle:SetSize(30, 16)
    CB.matToggle.txt = MakeFS2(CB.matToggle, 12, GREY, "LEFT")
    CB.matToggle.txt:SetAllPoints()
    CB.matToggle:SetScript("OnClick", function()
        CB.matOpen = not CB.matOpen
        CB.Paint()
    end)
    CB.matToggle:Hide()
    CB.matHost = CreateFrame("Frame", nil, dsc)
    CB.matHost:SetHeight(1)
    CB.mats = {}
    y()
    for i = 1, CB.MAT_MAX do
        local fr = CreateFrame("Frame", nil, CB.matHost)
        fr:SetSize(CB.MAT_W, CB.MAT_ROW_H)
        fr.ic = fr:CreateTexture(nil, "ARTWORK")
        fr.ic:SetSize(CB.MAT_ICON, CB.MAT_ICON)
        fr.ic:SetPoint("LEFT", fr, "LEFT", 0, 0)
        fr.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        fr.ic:SetTexture(FALLBACK_ICON)
        fr.nm = MakeFS2(fr, 12, TXT, "LEFT")
        fr.nm:SetWordWrap(false)
        fr.nm:SetWidth(CB.MAT_NAME_W)
        fr.nm:SetPoint("LEFT", fr, "LEFT", CB.MAT_NAME_X, 0)
        fr.cnt = MakeFS2(fr, 12, CNT_GREY, "RIGHT")
        fr.cnt:SetWordWrap(false)
        fr.cnt:SetWidth(CB.MAT_CNT_W)
        fr.cnt:SetPoint("RIGHT", fr, "RIGHT", -3, 0)
        fr:EnableMouse(true)
        fr:EnableMouseWheel(true)
        fr:SetScript("OnEnter", function(self) CB.MatTip(self, true) end)
        fr:SetScript("OnLeave", function(self) CB.MatTip(self, false) end)
        fr:SetScript("OnMouseWheel", function(_, delta) CB.WheelDetail(delta) end)
        fr:Hide()
        CB.mats[i] = fr
        if i % 3 == 0 then y() end
    end
    y()

    CB.qrow = {}
    CB.pin = {}
    for i = 1, 2 do
        local fs = MakeFS2(dsc, 14, TXT, "LEFT")
        fs:SetWordWrap(false)
        CB.qrow[i] = fs
        local bt = NewButton2(dsc, T("地图", "地图"), CB.PIN_W, CB.BTN_H, 14)
        bt:Hide()
        bt:SetScript("OnClick", function(self)
            if self.__mark then self.__mark() end
        end)
        CB.pin[i] = bt
    end

    CB.qmBt = NewButton2(box, T("商人位置", "商人位置"), CB.QM_W, CB.BTN_H, 14)
    CB.qmBt:Hide()
    CB.qmBt:SetScript("OnClick", function(self)
        if self.__mark then self.__mark() end
    end)
    CB.qmBt:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(T("点击：在地图上标记商人位置", "点击：在地图上标记商人位置"),_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
        if self.__map then
            local zn = ""
            if C_Map and C_Map.GetMapInfo then
                local ok, mi = pcall(C_Map.GetMapInfo, self.__map)
                if ok and type(mi) == "table" then zn = tostring(mi.name or "") end
            end
            GameTooltip:AddLine(string.format("%s %.2f, %.2f", zn, self.__vx or 0, self.__vy or 0),_G.DF_NS.VisualComp.RGB( 0.75, 0.75, 0.75))
        end
        GameTooltip:Show()
    end)
    CB.qmBt:SetScript("OnLeave", function(self)
        if GameTooltip then GameTooltip:Hide() end
    end)

    CB.empty = CreateFrame("Frame", nil, fr, "BackdropTemplate")
    Card(CB.empty, 6, 2)
    CB.empty:SetFrameLevel((fr:GetFrameLevel() or 1) + 3)
    CB.empty:Hide()
    CB.emptyMain = MakeFS2(CB.empty, 14, TXT, "CENTER")
    CB.emptyMain:SetPoint("CENTER", CB.empty, "CENTER", 0, 10)
    CB.emptyMain:SetText(T("待补充", "待补充"))
    CB.emptySub = MakeFS2(CB.empty, 12, GREY, "CENTER")
    CB.emptySub:SetPoint("TOP", CB.emptyMain, "BOTTOM", 0, -6)
    CB.emptySub:SetText(T("该专精暂无方案", "该专精暂无方案"))

    CB.jump = NewButton2(box, "", 160, CB.BTN_H, 14)
    CB.jump:SetScript("OnClick", function(self)
        if self.__q then CB.JumpSearch(self.__q) end
    end)

    CB.BuildViewButtons()
end

function CB.JumpSearch(target)
    if type(target) ~= "table" then return end
    if ns.ModuleOn and not ns.ModuleOn("QuestSearch") then
        if UIErrorsFrame and UIErrorsFrame.AddMessage then
            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame,
                  ns.NotifySearchDown(), 1, 0.82, 0.35)
        end
        return
    end
    ns.OpenPage("QuestSearch")
    local QS = ns.QuestSearchModule
    if QS and QS.OpenAt then QS.OpenAt(target.id, target.kind, target.text) end
end

local function SlugOf(cls)
    return string.lower(tostring(cls or ""))
end

local function SpecList(slug)
    local d = ns.BisPre
    if not d or not d.classes then return nil end
    for _, c in ipairs(d.classes) do
        if c.slug == slug then return c.specs end
    end
    return nil
end

function CB.SlotUnion(slug)
    local u = {}
    local list = SpecList(slug)
    if not list then return u end
    for _, sp in ipairs(list) do
        for k, v in pairs(sp.slots or {}) do
            if type(v) == "table" and #v > 0 then u[k] = true end
        end
    end
    return u
end

local function SlotCols(sp, slug)
    local u = CB.SlotUnion(slug)
    local left, right = {}, {}
    for _, k in ipairs(CB.COL_L) do if u[k] then left[#left + 1] = k end end
    for _, k in ipairs(CB.COL_W) do if u[k] then left[#left + 1] = k end end
    for _, k in ipairs(CB.COL_R) do if u[k] then right[#right + 1] = k end end
    return left, right
end

CB.RESOLVED = {}

function CB.Resolvable(id)
    local n = tonumber(id)
    if not n then return false end
    local hit = CB.RESOLVED[n]
    if hit ~= nil then return hit end
    if not (C_Item and type(C_Item.GetItemInfoInstant) == "function") then return true end
    local ok, info = pcall(C_Item.GetItemInfoInstant, n)
    local live = (ok and info ~= nil) and true or false
    CB.RESOLVED[n] = live
    return live
end

function CB.ItemMeta(id)
    local n = tonumber(id)
    if not n then return 0, 0 end
    local ok, _, _, quality, ilvl = pcall(GetItemInfo, n)
    if ok then
        local q = tonumber(quality) or 0
        local lv = tonumber(ilvl) or 0
        if q > 0 or lv > 0 then return q, lv end
    end
    if C_Item and type(C_Item.GetItemQualityByID) == "function" then
        local ok2, q2 = pcall(C_Item.GetItemQualityByID, n)
        if ok2 then return tonumber(q2) or 0, 0 end
    end
    return 0, 0
end

function CB.PresetList(slug, key)
    local d = ns.BisPreset
    if type(d) ~= "table" then return nil end
    for i = 1, #d do
        local c = d[i]
        if type(c) == "table" and c.slug == slug and type(c.specs) == "table" then
            for j = 1, #c.specs do
                local sp = c.specs[j]
                if type(sp) == "table" and sp.key == key and type(sp.presets) == "table" then
                    return CB.SortedPresets(sp.presets)
                end
            end
        end
    end
    return nil
end

function CB.PresetIsRaid(preset)
    if type(preset) ~= "table" then return false end
    local tab = preset.tab or preset.label
    if type(tab) ~= "string" or tab == "" then return false end
    local base = T("团本", "Raid Recommended")
    if tab == base then return true end
    local short = T("团本", "Raid")
    if tab == short then return true end
    if tab:find(short .. "·", 1, true) == 1 then return true end
    if tab:find(short .. " ", 1, true) == 1 then return true end
    if tab:find(base, 1, true) ~= nil then return true end
    return false
end

function CB.SortedPresets(presets)
    if type(presets) ~= "table" or #presets < 2 then return presets end
    local raid, rest = {}, {}
    for i = 1, #presets do
        if CB.PresetIsRaid(presets[i]) then
            raid[#raid + 1] = presets[i]
        else
            rest[#rest + 1] = presets[i]
        end
    end
    if #raid == 0 then return presets end
    local out = {}
    for i = 1, #raid do out[#out + 1] = raid[i] end
    for i = 1, #rest do out[#out + 1] = rest[i] end
    return out
end

function CB.GuidePreset(sp)
    if type(sp) ~= "table" or type(sp.slots) ~= "table" then return nil end
    local order = {}
    for _, k in ipairs(CB.SLOT_LEFT) do order[#order + 1] = k end
    for _, k in ipairs(CB.SLOT_RIGHT) do order[#order + 1] = k end
    local items, missing = {}, {}
    for _, k in ipairs(order) do
        local keys = { k }
        if k == "main" then keys = { "main", "two-hand" } end
        local row
        for _, sk in ipairs(keys) do
            local pool = sp.slots[sk]
            if type(pool) == "table" then
                for pi = 1, #pool do
                    local rr = pool[pi]
                    if type(rr) == "table" and rr[1] ~= nil and CB.ClassUsable(rr[1]) then
                        row = rr
                        break
                    end
                end
                if row then break end
            end
        end
        if row then items[k] = { row[1] } else missing[#missing + 1] = k end
    end
    if next(items) == nil then return nil end
    return { id = "guide", level = 60, items = items, missingSlots = missing, incomplete = false, __guide = true }
end

function CB.GuidePresetFromRank(slug, specKey)
    local R = ns.BisRank
    if type(R) ~= "table" then return nil end
    local cls = R[slug]
    if type(cls) ~= "table" then return nil end
    local rk = cls[specKey]
    if type(rk) ~= "table" then return nil end
    local order = {}
    for _, k in ipairs(CB.SLOT_LEFT) do order[#order + 1] = k end
    for _, k in ipairs(CB.SLOT_RIGHT) do order[#order + 1] = k end
    local items, missing = {}, {}
    for _, k in ipairs(order) do
        local rows = rk[k]
        local pick
        if type(rows) == "table" then
            for ri = 1, #rows do
                local rr = rows[ri]
                if type(rr) == "table" and rr[1] ~= nil and CB.ClassUsable(rr[1]) then
                    pick = rr[1]
                    break
                end
            end
        end
        if pick ~= nil then
            items[k] = { pick }
        else
            missing[#missing + 1] = k
        end
    end
    if next(items) == nil then return nil end
    return { id = "guide", label = T("团本", "Raid Recommended"), level = 60, items = items, missingSlots = missing, incomplete = false, __guide = true }
end

function CB.RankList(slug, specKey, slotKey)
    local d = ns.BisRank
    if type(d) ~= "table" or type(slug) ~= "string" or type(slotKey) ~= "string" then return nil end
    local cls = d[slug]
    if type(cls) ~= "table" then return nil end
    local cands = { specKey }
    local m = CB.SPEC_ALIAS[slug]
    if type(m) == "table" then
        if m[specKey] then cands[#cands + 1] = m[specKey] end
        for k, v in pairs(m) do
            if v == specKey then cands[#cands + 1] = k end
        end
    end
    local seen = {}
    for i = 1, #cands do
        local sk = cands[i]
        if type(sk) == "string" and not seen[sk] then
            seen[sk] = true
            local sp = cls[sk]
            if type(sp) == "table" then
                local pool = sp[slotKey]
                if type(pool) == "table" and #pool > 0 then return pool end
            end
        end
    end
    return nil
end

CB.optFocus = nil
CB.optKey = nil
CB.SPEC_ALIAS = { druid = { feral = "cat" } }

function CB.WantKey(slug, want)
    if type(want) ~= "string" then return want end
    local m = CB.SPEC_ALIAS[slug]
    if type(m) == "table" and m[want] then return m[want] end
    return want
end

local CB_CLS_BIT = { warrior = 1, paladin = 2, hunter = 4, rogue = 8, priest = 16,
                     deathknight = 32, dk = 32, shaman = 64, mage = 128,
                     warlock = 256, monk = 512, druid = 1024 }
function CB.ClassUsable(id)
    local m = ns.GearCls and ns.GearCls[tonumber(id) or id]
    if type(m) ~= "number" then return true end
    local b = CB_CLS_BIT[string.lower(tostring(CB.slug or ""))]
    if not b then return true end
    return bit.band(m, b) ~= 0
end

function CB.PresetLabel(preset)
    if type(preset) ~= "table" then return T("团前", "Pre-Raid Recommended") end
    if type(preset.label) == "string" and preset.label ~= "" then
        return preset.label
    end
    if type(preset.tab) == "string" and preset.tab ~= "" then
        return preset.tab
    end
    return T("团前", "Pre-Raid Recommended")
end

function CB.PresetCols(preset)
    local u = {}
    if type(preset) == "table" then
        if type(preset.items) == "table" then
            for k in pairs(preset.items) do u[k] = true end
        end
        if type(preset.missingSlots) == "table" then
            for i = 1, #preset.missingSlots do u[preset.missingSlots[i]] = true end
        end
    end
    local left, right = {}, {}
    for _, k in ipairs(CB.COL_L) do if u[k] then left[#left + 1] = k end end
    for _, k in ipairs(CB.COL_W) do if u[k] then left[#left + 1] = k end end
    for _, k in ipairs(CB.COL_R) do if u[k] then right[#right + 1] = k end end
    return left, right
end

CB.NAME_GIVEUP_AT = 3

local NAME_FAIL = {}
local NAME_FAIL_N = 0

local function NameFailed(id)
    local n = (NAME_FAIL[id] or 0) + 1
    NAME_FAIL[id] = n
    NAME_FAIL_N = NAME_FAIL_N + 1
    if NAME_FAIL_N > 3000 then
        for k in pairs(NAME_FAIL) do NAME_FAIL[k] = nil end
        NAME_FAIL_N = 0
        NAME_FAIL[id] = n
    end
    return n
end

local function NameOK(id)
    if not NAME_FAIL[id] then return end
    NAME_FAIL[id] = nil
    NAME_FAIL_N = NAME_FAIL_N > 0 and (NAME_FAIL_N - 1) or 0
end

local function NameOf(id)
    local n = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
    if type(n) == "string" and n ~= "" then NameOK(id) return n end
    local ok, n2 = pcall(GetItemInfo, id)
    if ok and type(n2) == "string" and n2 ~= "" then NameOK(id) return n2 end
    if (NAME_FAIL[id] or 0) >= CB.NAME_GIVEUP_AT then return format("#%d", id) end
    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, id)
    elseif type(Item) == "table" and type(Item.CreateFromItemID) == "function" then
        pcall(function() return Item:CreateFromItemID(id) end)
    end
    NameFailed(id)
    CB.__nameMiss = true
    return format("#%d", id)
end

local function ItemIcon(id)
    if id == nil then return FALLBACK_ICON end
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, ic = pcall(C_Item.GetItemIconByID, id)
        if ok and type(ic) == "number" and ic ~= 0 then return ic end
    end
    if type(GetItemIcon) == "function" then
        local ok, ic = pcall(GetItemIcon, id)
        if ok and type(ic) == "number" and ic ~= 0 then return ic end
    end
    return FALLBACK_ICON
end

local PROF_ZH = {
    alchemy = T("炼金", "炼金"), blacksmithing = T("锻造", "锻造"),
    enchanting = T("附魔", "附魔"), engineering = T("工程学", "工程学"),
    leatherworking = T("制皮", "制皮"), tailoring = T("裁缝", "裁缝"),
    cooking = T("烹饪", "烹饪"), poisons = T("毒药", "毒药"),
    comprehension = T("理解", "理解"), ["first-aid"] = T("急救", "急救"),
}
local PROF_SLUGS = {
    "alchemy", "blacksmithing", "enchanting", "engineering", "leatherworking",
    "tailoring", "cooking", "poisons", "comprehension", "first-aid",
}
local RECIPE_CACHE = {}

local function GetProfAPI()
    if type(ns.EnsureProfAPI) == "function" then
        local api = ns.EnsureProfAPI()
        if type(api) == "table" then return api end
    end
    return type(ns.ProfAPI) == "table" and ns.ProfAPI or nil
end

local function RecipeOf(itemID)
    local id = tonumber(itemID)
    if not id then return nil end
    local hit = RECIPE_CACHE[id]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local api = GetProfAPI()
    if not (api and type(api.CraftRecipesForItem) == "function") then return nil end
    local list = api.CraftRecipesForItem(id)
    local first = type(list) == "table" and list[1] or nil
    if type(first) == "table" then
        local rec = {
            slug = first.slug,
            skill = tonumber(first.learnedAt) or 0,
            mats = first.mats,
        }
        RECIPE_CACHE[id] = rec
        return rec
    end
    RECIPE_CACHE[id] = false
    return nil
end

local BOSS_NPC = {}

local function BossNpcOf(name)
    if type(name) ~= "string" or name == "" then return nil end
    local hit = BOSS_NPC[name]
    if hit ~= nil then
        if hit == false then return nil end
        return hit
    end
    local db = ns.DungeonLoot
    if type(db) ~= "table" then return nil end
    for _, list in pairs(db) do
        if type(list) == "table" then
            for i = 1, #list do
                local row = list[i]
                if type(row) == "table" and row[2] == name then
                    local npc = tonumber(row[4])
                    if npc then
                        BOSS_NPC[name] = npc
                        return npc
                    end
                end
            end
        end
    end
    BOSS_NPC[name] = false
    return nil
end

CB.BOSS_MAP = {}

function CB.BossMapOf(dz, name)
    if type(name) ~= "string" or name == "" then return nil end
    local key = tostring(dz or "") .. "\1" .. name
    local hit = CB.BOSS_MAP[key]
    if hit ~= nil then
        if hit == false then return nil end
        return hit[1], hit[2]
    end
    local db = ns.DungeonLoot
    if type(db) ~= "table" then return nil end
    local M = ns.MapModule
    local fb
    for slug, list in pairs(db) do
        if type(list) == "table" then
            for i = 1, #list do
                local row = list[i]
                if type(row) == "table" and row[2] == name and type(row[1]) == "string" then
                    if type(dz) == "string" and dz ~= "" then
                        local d = M and M.DetailOf and M.DetailOf(slug)
                        if d and d.name == dz then
                            CB.BOSS_MAP[key] = { slug, row[1] }
                            return slug, row[1]
                        end
                    end
                    fb = fb or { slug, row[1] }
                end
            end
        end
    end
    if fb then
        CB.BOSS_MAP[key] = fb
        return fb[1], fb[2]
    end
    CB.BOSS_MAP[key] = false
    return nil
end

function CB.JumpBoss(dz, name)
    local slug, en = CB.BossMapOf(dz, name)
    if not (slug and en) then return false end
    local U = ns.DungeonUI
    if U and U.SwitchSub then pcall(U.SwitchSub, U, "Dungeons") end
    local M = ns.MapModule
    if M and M.GotoDungeon then pcall(M.GotoDungeon, slug) end
    if M and M.Select and M.detailEn ~= en then pcall(M.Select, en) end
    if ns.PlaySound then pcall(ns.PlaySound, 1) end
    return true
end

function CB.Owned(id)
    if type(id) ~= "number" then return false end
    local ci = _G.C_Item
    if ci then
        if ci.IsEquippedItem then
            local ok, r = pcall(ci.IsEquippedItem, id)
            if ok and r then return true end
        end
        if ci.GetItemCount then
            local ok, n = pcall(ci.GetItemCount, id, true, false, false)
            if ok and (tonumber(n) or 0) > 0 then return true end
        end
    end
    return false
end

function CB.OwnState(slot, curId)
    if curId and CB.Owned(curId) then return "own" end
    local rows = CB.RankList(CB.slug, CB.skey, slot)
    if type(rows) == "table" then
        for i = 1, #rows do
            local id = tonumber(rows[i][1])
            if id and id ~= curId and CB.Owned(id) then return "alt" end
        end
    end
    return nil
end

function CB.HideOwnChip(bt)
    if not bt then return end
    if bt.ownChip then bt.ownChip:Hide() end
    if bt.ownTxt then bt.ownTxt:Hide() end
end

function CB.PaintOwnChip(bt, slot, curId)
    if not bt then return end
    local state = CB.OwnState(slot, curId)
    if not state then
        CB.HideOwnChip(bt)
        return
    end
    local label = (state == "own") and T("已拥有", "已拥有") or T("已有备选", "已有备选")
    local ink = (state == "own") and { 0.42, 0.94, 0.62 } or { 0.55, 0.78, 0.95 }
    if bt.ownChip and ns.hui and ns.hui.PaintSolidChip then
        ns.hui.PaintSolidChip(bt.ownChip, label, ink, nil, 11)
        bt.ownChip:ClearAllPoints()
        local chH = (bt.ownChip.GetHeight and bt.ownChip:GetHeight()) or 0
        bt.ownChip:SetPoint("TOPRIGHT", bt, "TOPRIGHT", -6, (bt.__enchY or 0) - 7 + chH / 2)
        bt.ownChip:Show()
    elseif bt.ownTxt then
        bt.ownTxt:SetText(label)
        bt.ownTxt:SetTextColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
        bt.ownTxt:ClearAllPoints()
        bt.ownTxt:SetPoint("BOTTOMRIGHT", bt, "BOTTOMRIGHT", -6, 6)
        bt.ownTxt:Show()
    end
end

local function AHOpen()
    local api = GetProfAPI()
    if not (api and type(api.AHAvailable) == "function") then return false end
    local ok, v = pcall(api.AHAvailable)
    return (ok and v) and true or false
end

local function Money(cu)
    local api = GetProfAPI()
    if not (api and type(api.MoneyStr) == "function") then return nil end
    local v = tonumber(cu)
    if not v then return nil end
    local ok, s = pcall(api.MoneyStr, v, "copper")
    if ok and type(s) == "string" and s ~= "" then return s end
    return nil
end

local function AHPriceOf(id)
    local api = GetProfAPI()
    if not (api and type(api.AHPriceOf) == "function") then return nil end
    local ok, p = pcall(api.AHPriceOf, id)
    if not ok then return nil end
    local v = tonumber(p)
    if v and v > 0 then return v end
    return nil
end

local function MatCost(mats)
    local api = GetProfAPI()
    if not (api and type(api.MatListCost) == "function") then return nil, 0 end
    if type(mats) ~= "table" or #mats == 0 then return nil, 0 end
    local ok, total, unpriced = pcall(api.MatListCost, mats)
    if not ok then return nil, 0 end
    return tonumber(total), tonumber(unpriced) or 0
end

local function MatCells(mats)
    local out = {}
    if type(mats) ~= "table" then return out end
    for i = 1, #mats do
        local m = mats[i]
        local id = (type(m) == "table") and tonumber(m[1]) or tonumber(m)
        if id and id > 0 then
            local cnt = (type(m) == "table") and (tonumber(m[2]) or 1) or 1
            out[#out + 1] = { id = id, cnt = cnt }
        end
    end
    return out
end

function CB.Hide()
    if CB.frame then CB.frame:Hide() end
end

function CB.PriceNote(missingCount)
    local api = GetProfAPI()
    local function grey(s) return (_G.DF_NS.VisualComp.Code("8a94a2")) .. s .. "|r" end
    if not (api and type(api.AHAvailable) == "function" and api.AHAvailable()) then
        return grey(T("没有拍卖行数据", "没有拍卖行数据"))
    end
    local st
    if type(api.FullScanSnapshotStatus) == "function" then
        local ok, snap = pcall(api.FullScanSnapshotStatus)
        if ok and type(snap) == "table" then st = snap.status end
    end
    if st == "expired" then return grey(T("拍卖数据过期", "拍卖数据过期")) end
    if st == "missing" then return grey(T("没有拍卖行数据", "没有拍卖行数据")) end
    if st == "mismatch" then return grey(T("拍卖数据不匹配", "拍卖数据不匹配")) end
    if st == "invalid" then return grey(T("拍卖数据无效", "拍卖数据无效")) end
    if missingCount and missingCount > 0 then
        return grey(format(T("缺少 %d 种材料价", "缺少 %d 种材料价"), missingCount))
    end
    return grey(T("无拍卖记录", "无拍卖记录"))
end

function CB.WheelDetail(delta)
    local ds = CB.detScroll
    local dc = CB.detChild
    if not (ds and dc) then return end
    local viewH = ds:GetHeight() or 0
    local contentH = dc:GetHeight() or 0
    local maxS = math.max(0, contentH - viewH)
    local s = (ds:GetVerticalScroll() or 0) - (delta or 0) * 32
    if s < 0 then s = 0 elseif s > maxS then s = maxS end
    ds:SetVerticalScroll(s)
end

function CB.Render()
    if CB.__ensuring then return end
    if not CB.built then
        local child = TT.child
        if not child then return end
        CB.__ensuring = true
        ns.ClassPhased(40, coroutine.create(function()
            Ensure()
            CB.__ensuring = false
            pcall(CB.Render)
        end), function() CB.__ensuring = false end)
        return
    end
    local fr = CB.frame
    if not fr then return end
    local cls, want = TT.PaintHeader()
    if not cls then return end
    local slug = SlugOf(cls)
    local list = SpecList(slug)
    if not list then list = {} end
    if #list == 0 then return end
    CB.slug = slug
    local wantKey = CB.WantKey(slug, want)
    local pick
    for _, sp in ipairs(list) do
        if sp.key == wantKey then pick = sp.key end
    end
    if not pick then
        for _, sp in ipairs(list) do
            if sp.key == CB.skey then pick = sp.key end
        end
    end
    if pick ~= CB.skey then
        CB.skey = pick or list[1].key
        CB.optIdx = 1
        CB.optFocus = nil
        CB.presetIdx = 1
        CB.optScroll = 0
        CB.optAuto = true
    end
    if not CB.skey then CB.skey = list[1].key end
    CB.presetIdx = CB.presetIdx or 1

    local H = (Host2.CONTENT_H or 648) - TT.MODE_TOP - TT.EDGE - TT.INSET
    local W = TT.RIGHT_W
    fr:ClearAllPoints()
    fr:SetPoint("TOPLEFT", TT.child, "TOPLEFT", 0, 0)
    fr:SetSize(W, H)
    fr:Show()
    if TT.child then TT.child:SetHeight(H + 8) end

    CB.specY = 0
    CB.Paint()
end

function CB.PaintSel(fr, top, presets)
    local row = CB.selRow
    if not row then
        CB.selOn = false
        return
    end
    local n = (type(presets) == "table") and #presets or 0
    if n <= 0 then
        CB.selOn = false
        row:Hide()
        CB.selLb:Hide()
        for i = 1, CB.SEL_MAX do
            local bt = CB.selBtns[i]
            bt.__idx = nil
            bt.__sel = false
            bt:Hide()
        end
        return
    end
    CB.selOn = true
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", fr, "TOPLEFT", 0, -top)
    row:SetSize(TT.RIGHT_W, CB.SEL_H)
    row:Show()
    CB.selLb:Show()
    local lbW = CB.selLb.GetStringWidth and tonumber(CB.selLb:GetStringWidth()) or nil
    if not lbW or lbW <= 0 then lbW = 56 end
    local totalAvail = TT.RIGHT_W - 10 - lbW - CB.SEL_GAP * n
    if totalAvail < 40 then totalAvail = 40 end

    local SEL_FS = CB.SEL_FS or 12
    local SEL_FS_MIN = CB.SEL_FS_MIN or 10
    local PAD = 8
    local MIN_W = 40

    local widths, fsUse = {}, SEL_FS
    local function applyFS(bt, fs)
        local f = bt.GetFontString and bt:GetFontString()
        if not f then return end
        if not bt.__fontPath then
            local okp, path = pcall(f.GetFont, f)
            bt.__fontPath = (okp and type(path) == "string" and path ~= "") and path or STANDARD_TEXT_FONT
        end
        pcall(f.SetFont, f, bt.__fontPath, fs)
    end
    local function measure(fs)
        local sum = 0
        for i = 1, n do
            local txt = CB.PresetLabel(presets[i])
            local w = 0
            local bt = CB.selBtns[i]
            if bt then
                bt:SetWidth(TT.RIGHT_W)
                bt:SetText(txt)
                applyFS(bt, fs)
                local f = bt.GetFontString and bt:GetFontString()
                if f and f.GetStringWidth then w = tonumber(f:GetStringWidth()) or 0 end
            end
            if w <= 0 then w = #txt * (fs * 0.9) end
            widths[i] = w + PAD
            sum = sum + widths[i]
        end
        return sum
    end

    local sumW = measure(fsUse)
    while sumW > totalAvail and fsUse > SEL_FS_MIN do
        fsUse = fsUse - 1
        sumW = measure(fsUse)
    end

    local scaleW = 1
    if sumW > totalAvail and sumW > 0 then scaleW = totalAvail / sumW end

    local prev = CB.selLb
    for i = 1, CB.SEL_MAX do
        local bt = CB.selBtns[i]
        if i <= n then
            local txt = CB.PresetLabel(presets[i])
            bt:SetWidth(TT.RIGHT_W)
            bt:SetText(txt)
            applyFS(bt, fsUse)
            local w = widths[i] or MIN_W
            if scaleW < 1 then w = w * scaleW end
            local txtW = widths[i] and (widths[i] - PAD) or 0
            if txtW > 0 and w < txtW + 2 then w = txtW + 2 end
            if w < MIN_W then w = MIN_W end
            bt:SetWidth(w)
            bt:ClearAllPoints()
            bt:SetPoint("LEFT", prev, "RIGHT", CB.SEL_GAP, 0)
            prev = bt
            bt.__idx = i
            local on = (i == CB.presetIdx)
            bt.__sel = on
            SetButtonSelected(bt, on, "tab")
            bt:Show()
        else
            bt.__idx = nil
            bt.__sel = false
            bt:Hide()
        end
    end
end

local function PageLive()
    local fr = CB.frame
    if not fr then return false end
    if fr.IsVisible then
        local ok, v = pcall(fr.IsVisible, fr)
        if ok then return v and true or false end
    end
    local ok2, v2 = pcall(fr.IsShown, fr)
    return (ok2 and v2) and true or false
end
CB.PageLive = PageLive

function CB.Paint()
    local fr = CB.frame
    if not fr then return end
    if not PageLive() then
        CB.__nameMiss = nil
        return
    end
    CB.__nameMiss = nil
    if CB.view == "route" then
        CB.ShowRoute()
        CB.PaintViewButtons()
        return
    end
    if CB.Route and CB.Route.frame then CB.Route.frame:Hide() end
    if CB.HideRoute then CB.HideRoute() end
    CB.PaintViewButtons()
    if not ns.BisPreset and ns.EnsureModuleLoaded then pcall(ns.EnsureModuleLoaded, "Gear") end
    local list = SpecList(CB.slug)
    local sp
    if list then
        for _, v in ipairs(list) do
            if v.key == CB.skey then sp = v end
        end
    end

    local W, top = TT.RIGHT_W, CB.specY
    local H = (Host2.CONTENT_H or 648) - TT.MODE_TOP - TT.EDGE - TT.INSET - top
    CB.slotIdx = CB.slotIdx or 1
    CB.optIdx = CB.optIdx or 1
    CB.presetIdx = CB.presetIdx or 1

    local presets = nil
    local guideMode = false
    presets = sp and CB.PresetList(CB.slug, sp.key) or nil
    if presets then presets = CB.SortedPresets(presets) end
    if not (presets and #presets > 0) then
        local gp = CB.GuidePresetFromRank(CB.slug, sp.key)
        if gp then presets = { gp } guideMode = true end
    end
    if not (presets and #presets > 0) then
        local gp2 = sp and CB.GuidePreset(sp) or nil
        if gp2 then presets = { gp2 } guideMode = true end
    end
    local preset = nil
    if presets and #presets > 0 then
        if CB.presetIdx > #presets then CB.presetIdx = 1 end
        preset = presets[CB.presetIdx]
    end

    local hasAny = false
    if preset then
        if preset.incomplete ~= true and type(preset.items) == "table" then
            for _, ids in pairs(preset.items) do
                if type(ids) == "table" then
                    for i = 1, #ids do
                        if CB.Resolvable(ids[i]) then hasAny = true break end
                    end
                end
                if hasAny then break end
            end
        end
    end
    if CB.empty then
        if hasAny then
            CB.empty:Hide()
        else
            CB.empty:ClearAllPoints()
            CB.empty:SetPoint("TOPLEFT", fr, "TOPLEFT", 0, -top)
            CB.empty:SetPoint("BOTTOMRIGHT", fr, "BOTTOMRIGHT", 0, 0)
            CB.empty:Show()
        end
    end
    if not hasAny then
        if CB.selRow then CB.selRow:Hide() end
        for i = 1, CB.MAX_SLOT do
            local bt = CB.slots[i]
            bt.__idx = nil
            bt.__it = nil
            bt.__sel = false
            bt:Hide()
        end
        for i = 1, CB.MAX_OPT do
            local bt = CB.opts[i]
            bt.__idx = nil
            bt.__it = nil
            bt.__sel = false
            bt:Hide()
        end
        if CB.optView then CB.optView:Hide() end
        if CB.optMore then CB.optMore:Hide() end
        if CB.box then CB.box:Hide() end
        CB.optScroll = 0
        CB.__maxScroll = 0
        CB.optAuto = true
        return
    end

    CB.PaintSel(fr, top, presets)
    local left, right = CB.SLOT_LEFT, CB.SLOT_RIGHT
    local cells, cn = {}, 0
    local function push(k, col, row)
        cn = cn + 1
        cells[cn] = { k = k, col = col, row = row, idx = cn }
    end
    for i, k in ipairs(left) do push(k, 0, i) end
    for i, k in ipairs(right) do push(k, 1, i) end
    local n = cn
    if n == 0 then return end
    if CB.slotIdx > n then CB.slotIdx = 1 end
    do
        local function live(k)
            if preset and type(preset.items) == "table" then
                local ids = preset.items[k]
                if type(ids) == "table" then return CB.Resolvable(ids[1]) end
            end
            return false
        end
        local cur = cells[CB.slotIdx]
        if not (cur and live(cur.k)) then
            for i = 1, n do
                if live(cells[i].k) then CB.slotIdx = i break end
            end
        end
    end
    local nrow = math.max(#left, #right)
    local cellW = math.floor((CB.LEFT_W - CB.GAP) / 2)
    local gridTop = top + CB.SEL_H + CB.SEL_GAP
    local gH = H - (gridTop - top)
    local cellH = math.floor((gH - (nrow - 1) * CB.GAP) / nrow)
    if cellH < CB.CELL_MIN then cellH = CB.CELL_MIN end
    local iconTop = math.floor((cellH - CB.ICON) / 2)
    local txtX = 8 + CB.ICON + 6
    local txtW = cellW - txtX - 6

    local byIdx = {}
    for _, c in ipairs(cells) do byIdx[c.idx] = c end
    local boxRow = {}

    for i = 1, CB.MAX_SLOT do
        local bt = CB.slots[i]
        local c = byIdx[i]
        local key = c and c.k
        if key then
            local it = nil
            if preset and type(preset.items) == "table" then
                local ids = preset.items[key]
                local id = (type(ids) == "table") and ids[1] or nil
                if id then
                    local q, lv = CB.ItemMeta(id)
                    local k2, pl2, bs2 = CB.GearSrc(id)
                    if k2 then
                        it = { id, k2, pl2 or "", bs2 or "", lv > 0 and lv or "", q }
                    else
                        it = { id, "n", "", "", lv > 0 and lv or "", q }
                    end
                end
            else
                it = nil
            end
            bt:ClearAllPoints()
            bt:SetSize(cellW, cellH)
            bt:SetPoint("TOPLEFT", fr, "TOPLEFT",
                        c.col * (cellW + CB.GAP), -gridTop - (c.row - 1) * (cellH + CB.GAP))
            if bt.enchIc then
                bt.enchIc:ClearAllPoints()
                bt.enchIc:SetPoint("TOPLEFT", bt, "TOPLEFT", txtX, -(iconTop + 20))
                bt.__enchY = -(iconTop + 20)
            end
            if bt.ench then
                bt.ench:ClearAllPoints()
                bt.ench:SetPoint("LEFT", bt.enchIc, "RIGHT", 3, 0)
            end
            if bt.enchBtn then
                bt.enchBtn:ClearAllPoints()
                bt.enchBtn:SetPoint("TOPLEFT", bt.enchIc, "TOPLEFT", -2, 2)
                bt.enchBtn:SetPoint("BOTTOMRIGHT", bt.ench, "BOTTOMRIGHT", 2, -2)
            end
            if it then
                local nm = NameOf(it[1])
                local cr, cg, cb = QColor(it[6])
                bt.nm:ClearAllPoints()
                bt.nm:SetPoint("TOPLEFT", bt, "TOPLEFT", txtX, -iconTop)
                bt.nm:SetWidth(txtW)
                bt.nm:SetText(nm)
                bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
                bt.ic:SetTexture(ItemIcon(it[1]))
                bt.ic:SetAlpha(1)
                bt.__idx = i
                bt.__it = it
                boxRow[key] = it
                CB.PaintOwnChip(bt, key, it[1])
            else
                bt.nm:ClearAllPoints()
                bt.nm:SetPoint("TOPLEFT", bt, "TOPLEFT", txtX, -iconTop)
                bt.nm:SetWidth(txtW)
                bt.nm:SetText(T("未收录", "未收录"))
                bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(GREY[1], GREY[2], GREY[3]))
                bt.ic:SetTexture(FALLBACK_ICON)
                bt.ic:SetAlpha(0.25)
                bt.__idx = nil
                bt.__it = nil
                CB.HideOwnChip(bt)
            end
            bt.__sel = (it ~= nil and i == CB.slotIdx)
            CB.PaintState(bt)
            bt:Show()
        else
            bt.__idx = nil
            bt.__it = nil
            bt.__sel = false
            CB.HideOwnChip(bt)
            bt:Hide()
        end
    end

    local hasPlanEnch = preset and type(preset.enchs) == "table"
    local enchList = not hasPlanEnch and ns.ClassEnchantSlot and ns.ClassEnchantSlot[tostring(CB.slug or "") .. "." .. tostring(CB.skey or "")] or nil
    for i = 1, CB.MAX_SLOT do
        local bt = CB.slots[i]
        if bt and bt.ench then
            local c = byIdx[i]
            local key = c and c.k
            local e
            if hasPlanEnch then e = key and preset.enchs[key] or nil
            else e = (key and enchList) and enchList[key] or nil end
            local enW = math.max(40, cellW - txtX - 23)
            bt.ench:SetWidth(enW)
            if e then
                local ename = ""
                if e.spell and C_Spell and C_Spell.GetSpellInfo then
                    local ok, info = pcall(C_Spell.GetSpellInfo, e.spell)
                    if ok and type(info) == "table" then ename = tostring(info.name or "") end
                end
                if ename == "" and e.item and C_Item and C_Item.GetItemInfo then
                    local ok, nm = pcall(C_Item.GetItemInfo, e.item)
                    if ok and type(nm) == "string" then ename = nm end
                end
                if ename == "" then ename = tostring(e.spell or e.item or "") end
                local mapIt = nil
                if e.spell then
                    mapIt = ns.BisEnchSpellItem and ns.BisEnchSpellItem[e.spell] or nil
                    if type(mapIt) == "number" then
                        local inm = nil
                        if C_Item and C_Item.GetItemInfo then
                            local ok2, v2 = pcall(C_Item.GetItemInfo, mapIt)
                            if ok2 and type(v2) == "string" then inm = v2 end
                        end
                        if (not inm or inm == "") and DG and DG.ItemName then
                            local dn = DG.ItemName(mapIt)
                            if type(dn) == "string" then inm = dn end
                        end
                        if type(inm) == "string" and inm ~= "" and inm ~= L["暂时没有客户端数据"] then
                            ename = inm
                        elseif DG and DG.RequestItem then
                            pcall(DG.RequestItem, mapIt)
                        end
                    end
                    local mapName = ns.BisEnchSpellName and ns.BisEnchSpellName[e.spell] or nil
                    if type(mapName) == "string" and mapName ~= "" then ename = mapName end
                end
                bt.ench:SetText(ename)
                bt.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(DIM[1], DIM[2], DIM[3]))
                local fp, fsz, ffl = bt.ench:GetFont()
                if fp and fsz ~= 12 then bt.ench:SetFont(fp, 12, ffl or "") end
                if ns.ForeverSkin and ns.ForeverSkin.FitLabel then
                    pcall(ns.ForeverSkin.FitLabel, bt.ench, enW, 12, 10)
                end
                bt.ench:Show()
                local tex = type(mapIt) == "number" and ItemIcon(mapIt) or nil
                if e.item then
                    local itx = ItemIcon(e.item)
                    if type(itx) == "string" or (type(itx) == "number" and itx > 0) then tex = itx end
                end
                if not tex and e.spell then
                    if C_Spell and C_Spell.GetSpellInfo then
                        local ok, info = pcall(C_Spell.GetSpellInfo, e.spell)
                        if ok and type(info) == "table" and info.iconID then tex = info.iconID end
                    end
                    if not tex and type(GetSpellInfo) == "function" then
                        local pok, pn, pr, pic = pcall(GetSpellInfo, e.spell)
                        if pok and pic then tex = pic end
                    end
                end
                if bt.enchIc then
                    bt.enchIc:SetTexture(tex or ENCH_ICON)
                    bt.enchIc:SetAlpha(1)
                    bt.enchIc:Show()
                end
                if bt.enchBtn then
                    bt.enchBtn.__e = e
                    bt.enchBtn:Show()
                end
            else
                if hasPlanEnch then
                    bt.ench:SetText(L["无附魔"])
                    bt.ench:SetTextColor(_G.DF_NS.VisualComp.RGB(GREY[1], GREY[2], GREY[3]))
                    local pth, _, flg = bt.ench:GetFont()
                    if pth then bt.ench:SetFont(pth, 11, flg or "") end
                    bt.ench:Show()
                else
                    bt.ench:Hide()
                end
                if bt.enchIc then bt.enchIc:Hide() end
                if bt.enchBtn then bt.enchBtn.__e = nil; bt.enchBtn:Hide() end
            end
        end
    end

    local rx = CB.LEFT_W + CB.GAP
    local rw = W - rx
    local key = (byIdx[CB.slotIdx] and byIdx[CB.slotIdx].k) or cells[1].k
    if CB.optKey ~= key then
        CB.optKey = key
        CB.optFocus = nil
        CB.optScroll = 0
        CB.optAuto = true
    end
    local zh = CB.SLOT_ZH[key] or key

    local list2, seen2 = {}, {}
    local pool = sp.slots and sp.slots[key]
    if (not pool or #pool == 0) and key == "main" and sp.slots then pool = sp.slots["two-hand"] end
    local byId = {}
    if type(pool) == "table" then
        for i = 1, #pool do
            local r = pool[i]
            if type(r) == "table" and r[1] ~= nil then byId[r[1]] = r end
        end
    end
    local ranked = CB.RankList(CB.slug, CB.skey, key)
    if type(ranked) == "table" then
        for i = 1, #ranked do
            local r = ranked[i]
            local id = (type(r) == "table") and tonumber(r[1]) or nil
            if id and CB.Resolvable(id) and CB.ClassUsable(id) and not seen2[id] then
                seen2[id] = true
                local rec = nil
                local row = byId[id]
                if type(row) == "table" then
                    rec = {}
                    for n = 1, 7 do rec[n] = row[n] end
                else
                    local q, lv = CB.ItemMeta(id)
                    local k2, pl2, bs2 = CB.GearSrc(id)
                    if k2 then
                        rec = { id, k2, pl2 or "", bs2 or "", lv > 0 and lv or "", q }
                    else
                        rec = { id, "n", "", "", lv > 0 and lv or "", q }
                    end
                end
                CB.FixRec(rec)
                rec[CB.TIER_F] = tonumber(r[2]) or 5
                rec[CB.TAG_F] = type(r[3]) == "string" and r[3] or nil
                list2[#list2 + 1] = rec
            end
        end
    end
    if #list2 == 0 and guideMode and type(pool) == "table" and #pool > 0 then
        for i = 1, #pool do
            local row = pool[i]
            local id = (type(row) == "table") and tonumber(row[1]) or nil
            if id and CB.Resolvable(id) and CB.ClassUsable(id) and not seen2[id] then
                seen2[id] = true
                local rec = {}
                for nn = 1, 7 do rec[nn] = row[nn] end
                CB.FixRec(rec)
                rec[CB.TIER_F] = math.min(i, 5)
                list2[#list2 + 1] = rec
            end
        end
    end
    if #list2 == 0 then
        local pids = (preset and type(preset.items) == "table") and preset.items[key] or nil
        if type(pids) == "table" then
            for i = 1, #pids do
                local id = pids[i]
                if id ~= nil and CB.ClassUsable(id) and not seen2[id] then
                    seen2[id] = true
                    local r = byId[id]
                    local rec
                    if type(r) == "table" then
                        rec = {}
                        for n = 1, 7 do rec[n] = r[n] end
                    else
                        local q, lv = CB.ItemMeta(id)
                        local k2, pl2, bs2 = CB.GearSrc(id)
                        if k2 then
                            rec = { id, k2, pl2 or "", bs2 or "", lv > 0 and lv or "", q }
                        else
                            rec = { id, "n", "", "", lv > 0 and lv or "", q }
                        end
                    end
                    CB.FixRec(rec)
                    rec[CB.TIER_F] = 1
                    list2[#list2 + 1] = rec
                end
            end
        end
    end
    local nopt = #list2
    local rowH = cellH
    if rowH < CB.CELL_MIN then rowH = CB.CELL_MIN end
    local pitch = rowH + CB.GAP
    local optTop2 = math.floor((rowH - CB.ICON) / 2)
    local detH = 0
    local slotKeyChanged = (CB.__optSlotKey ~= key)
    CB.__optSlotKey = key
    if slotKeyChanged then CB.optFocus = nil end
    if CB.optAuto then
        CB.optAuto = false
        CB.optIdx = 1
        local pids0 = (preset and type(preset.items) == "table") and preset.items[key] or nil
        local pid0 = (type(pids0) == "table") and tonumber(pids0[1]) or nil
        if pid0 then
            for i = 1, nopt do
                if list2[i] and tonumber(list2[i][1]) == pid0 then
                    CB.optIdx = i
                    break
                end
            end
        end
        if CB.optView then CB.optView:SetVerticalScroll(0) end
    end
    if CB.__routeJump then
        local jid = CB.__routeJump
        CB.__routeJump = nil
        for i = 1, nopt do
            if list2[i] and tonumber(list2[i][1]) == jid then
                CB.optIdx = i
                CB.optFocus = i
                break
            end
        end
    end
    local focus = CB.optFocus
    local expandIdx = (type(focus) == "number" and focus > 0) and focus or nil
    if expandIdx and expandIdx > nopt then expandIdx = nil CB.optFocus = nil end
    if not expandIdx and focus ~= -1 then expandIdx = CB.optIdx end
    if expandIdx then CB.optFocus = expandIdx end
    if expandIdx and (expandIdx < 1 or expandIdx > nopt) then expandIdx = nil end

    local listW = rw - 16
    if listW < 120 then listW = rw end

    CB.optView:ClearAllPoints()
    CB.optView:SetPoint("TOPLEFT", fr, "TOPLEFT", rx, -gridTop)
    CB.optView:SetPoint("BOTTOMRIGHT", fr, "BOTTOMRIGHT", 0, 0)
    CB.optView:Show()
    if CB.optMore then CB.optMore:Hide() end

    if expandIdx then
        CB.box:ClearAllPoints()
        CB.box:SetPoint("TOPLEFT", CB.optChild, "TOPLEFT", 0, 0)
        CB.box:SetWidth(listW)
        CB.box:SetHeight(CB.DET_HEADER + CB.DET_FOOT + 1)
        pcall(CB.PaintSrc, list2[expandIdx], zh)
        local chH = CB.__detContentH or (CB.detChild and CB.detChild:GetHeight()) or 60
        if type(chH) ~= "number" or chH < 1 then chH = 1 end
        detH = CB.DET_HEADER + chH + CB.DET_FOOT
        local P = rowH + CB.GAP
        local mm = math.ceil((detH + rowH + 2 * CB.GAP) / P)
        if mm < 2 then mm = 2 end
        local qH = mm * P - rowH - 2 * CB.GAP
        if qH < detH then qH = detH end
        detH = qH
    end

    local y = 0
    local expandTop = nil
    for i = 1, CB.MAX_OPT do
        local bt = CB.opts[i]
        if not bt then break end
        local it = (i <= nopt) and list2[i] or nil
        if it then
            local nm = NameOf(it[1])
            local cr, cg, cb = QColor(it[6])
            local tier = tonumber(it[CB.TIER_F]) or 5
            local tierTxt = CB.TIER_ZH[tier] or CB.TIER_ZH[5]
            local tagTxt = CB.TAG_ZH[it[CB.TAG_F]]
            if tagTxt then
                bt.rk:SetText(tagTxt .. "\n" .. tierTxt)
            else
                bt.rk:SetText(tierTxt)
            end
            local ink = CB.TIER_INK[tier] or CB.TIER_INK[5]
            bt.rk:SetTextColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
            bt.nm:ClearAllPoints()
            bt.nm:SetPoint("TOPLEFT", bt, "TOPLEFT", 84, -optTop2)
            bt.nm:SetText(nm)
            bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
            bt.src:ClearAllPoints()
            bt.src:SetPoint("TOPLEFT", bt, "TOPLEFT", 84, -(optTop2 + 20))
            bt.ic:SetTexture(ItemIcon(it[1]))
            bt.src:SetText(CB.SrcLine(it))
            local owned = CB.Owned(it[1])
            if owned then
                bt.iv:SetText(T("已拥有", "已拥有"))
                bt.iv:SetTextColor(_G.DF_NS.VisualComp.RGB(0.42, 0.94, 0.62))
            else
                bt.iv:SetText(T("未拥有", "未拥有"))
                bt.iv:SetTextColor(_G.DF_NS.VisualComp.RGB(GREY[1], GREY[2], GREY[3]))
            end
            bt.iv:Show()
            local room = listW - 84 - 6
            local need = bt.src.GetStringWidth and bt.src:GetStringWidth() or 0
            if type(need) ~= "number" or need < 0 then need = 0 end
            local iw = bt.iv.GetStringWidth and bt.iv:GetStringWidth() or 0
            if type(iw) ~= "number" or iw < 0 then iw = 0 end
            local srcW = room
            if bt.iv:IsShown() then
                local narrowed = room - iw - 8
                if narrowed < 60 then narrowed = 60 end
                if need + 2 > narrowed and not owned then
                    bt.iv:Hide()
                else
                    srcW = narrowed
                end
            end
            if srcW < 60 then srcW = 60 end
            bt.src:SetWidth(srcW)
            PaintSrcTag(bt, it[2], it[3])
            bt:ClearAllPoints()
            bt:SetSize(listW, rowH)
            bt:SetPoint("TOPLEFT", CB.optChild, "TOPLEFT", 0, -y)
            bt.__idx = i
            bt.__it = it
            bt.__sel = (i == CB.optIdx) or (i == expandIdx)
            CB.PaintState(bt)
            bt:Show()
            y = y + pitch
            if i == expandIdx then
                expandTop = y - pitch
                CB.box:ClearAllPoints()
                CB.box:SetPoint("TOPLEFT", CB.optChild, "TOPLEFT", 0, -y)
                CB.box:SetWidth(listW)
                CB.box:SetHeight(detH)
                CB.box:Show()
                y = y + detH + CB.GAP
            end
        else
            bt.__idx = nil
            bt.__it = nil
            bt.__sel = false
            bt:Hide()
        end
    end
    if not expandIdx then CB.box:Hide() end

    if CB.optTrack then
        CB.optTrack:ClearAllPoints()
        CB.optTrack:SetPoint("TOPRIGHT", CB.optView, "TOPRIGHT", -3, 0)
        CB.optTrack:SetPoint("BOTTOMRIGHT", CB.optView, "BOTTOMRIGHT", -3, 0)
    end

    local viewH = CB.optView:GetHeight() or 0
    if CB.optChild then
        CB.optChild:SetWidth(listW)
        CB.optChild:SetHeight(math.max(y, viewH))
    end
    local maxS = math.max(0, y - viewH)
    if expandTop and CB.__lastExpand ~= expandIdx then
        local cur = CB.optView:GetVerticalScroll() or 0
        local boxBottom = expandTop + rowH + detH
        if expandTop < cur then
            CB.optView:SetVerticalScroll(expandTop)
        elseif boxBottom > cur + viewH then
            CB.optView:SetVerticalScroll(math.min(maxS, boxBottom - viewH))
        end
    end
    CB.__lastExpand = expandIdx
    if slotKeyChanged then CB.optView:SetVerticalScroll(0) end

    CB.optWheel = function(delta)
        local ds = CB.optView
        if not ds then return end
        local vh = ds:GetHeight() or 0
        local chh = (CB.optChild and CB.optChild:GetHeight()) or 0
        local ms = math.max(0, chh - vh)
        local s = (ds:GetVerticalScroll() or 0) - (delta or 0) * 44
        if s < 0 then s = 0 elseif s > ms then s = ms end
        ds:SetVerticalScroll(s)
        if CB.UpdateOptBar then CB.UpdateOptBar() end
    end
    CB.UpdateOptBar = function()
        local ds = CB.optView
        local tr = CB.optTrack
        local th = CB.optThumb
        if not (ds and tr and th) then return end
        local vh = ds:GetHeight() or 0
        local chh = (CB.optChild and CB.optChild:GetHeight()) or 0
        local ms = math.max(0, chh - vh)
        if ms <= 0 then tr:Hide() th:Hide() return end
        tr:Show()
        local trackH = (tr:GetHeight() or 0) - 2
        local thH = math.max(24, trackH * vh / chh)
        if thH > trackH then thH = trackH end
        th:SetHeight(thH)
        local cur = ds:GetVerticalScroll() or 0
        local top = (ms > 0) and (cur / ms) * (trackH - thH) or 0
        th:ClearAllPoints()
        th:SetPoint("TOP", tr, "TOP", 0, -1 - top)
        th:Show()
    end
    CB.optView:SetScript("OnVerticalScroll", function()
        if CB.UpdateOptBar then CB.UpdateOptBar() end
    end)
    CB.UpdateOptBar()

    local TTm = ns.TierModule
    if TTm then
        if TTm.sbarTrack then TTm.sbarTrack:Hide() end
        if TTm.sbarThumb then TTm.sbarThumb:Hide() end
    end

    if DG and DG.RequestItem then
        for i = 1, cn do
            local c = cells[i]
            local row = c and sp.slots[c.k]
            local it = row and row[1]
            if it and type(it[1]) == "number" then DG.RequestItem(it[1]) end
        end
        for i = 1, #list2 do
            local it = list2[i]
            if it and type(it[1]) == "number" then DG.RequestItem(it[1]) end
        end
    end
end

function CB.OnItemData(itemID)
    if not itemID then return end
    local fr = CB.frame
    if not (fr and fr:IsShown()) then return end
    if CB.view == "route" then
        local hitR = false
        local RT2 = CB.Route
        if RT2 and RT2.chips then
            for i = 1, #RT2.chips do
                local bt = RT2.chips[i]
                local it = bt and bt.__it
                if it and it[1] == itemID then hitR = true break end
            end
        end
        if not hitR then return end
        if CB.__srcRepaint then return end
        CB.__srcRepaint = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0.15, function()
                CB.__srcRepaint = nil
                local f2 = CB.frame
                if f2 and f2:IsShown() and CB.view == "route" then pcall(CB.PaintRoute, CB) end
            end)
        else
            CB.__srcRepaint = nil
        end
        return
    end
    local hit = false
    for i = 1, CB.MAX_SLOT do
        local bt = CB.slots[i]
        local it = bt and bt.__it
        if it and it[1] == itemID then hit = true break end
    end
    if not hit then
        for i = 1, CB.MAX_OPT do
            local bt = CB.opts[i]
            local it = bt and bt.IsShown and bt:IsShown() and bt.__it
            if it and it[1] == itemID then hit = true break end
        end
    end
    if not hit then return end
    if CB.__srcRepaint then return end
    CB.__srcRepaint = true
    if C_Timer and C_Timer.After then
        C_Timer.After(0.15, function()
            CB.__srcRepaint = nil
            local f2 = CB.frame
            if f2 and f2:IsShown() then pcall(CB.Paint, CB) end
        end)
    else
        CB.__srcRepaint = nil
    end
end

function CB.PaintState(bt)
    if not (ns.hui and ns.hui.HuiCardState) then return end
    ns.hui.HuiCardState(bt, (bt.__sel or bt.__hover) and "hover" or "norm")
end

function CB.Tip(bt, on)
    if not on then
        if GameTooltip then GameTooltip:Hide() end
        return
    end
    local it = bt.__it
    if not it then return end
    if DG and DG.ShowItemTip then
        pcall(DG.ShowItemTip, bt, it)
        return
    end
    if DG and DG.ShowItemTipBody then
        pcall(DG.ShowItemTipBody, bt, it)
        return
    end
    if not GameTooltip then return end
    GameTooltip:SetOwner(bt, "ANCHOR_RIGHT")
    if GameTooltip.SetHyperlink then
        pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(it[1]))
    end
    GameTooltip:Show()
end

function CB.ModClick(bt, button)
    local it = bt.__it
    if not it then return false end
    if button and button ~= "LeftButton" then return false end
    local shift = type(IsShiftKeyDown) == "function" and IsShiftKeyDown()
    local ctrl = type(IsControlKeyDown) == "function" and IsControlKeyDown()
    if not shift and not ctrl then return false end
    if shift then
        if DG and DG.AHSearchItem and DG.AHSearchItem(it[1]) then return true end
        if DG and DG.InsertItemLink then
            DG.InsertItemLink(it[1])
            return true
        end
        local link = "item:" .. tostring(it[1]) .. ":0:0:0:0:0:0:0"
        if type(ChatEdit_GetActiveWindow) == "function" and type(ChatEdit_InsertLink) == "function"
            and ChatEdit_GetActiveWindow() then
            ChatEdit_InsertLink(link)
        elseif type(ChatFrame_OpenChat) == "function" then
            ChatFrame_OpenChat(link)
        end
        return true
    end
    if DG and DG.TryOn then
        DG.TryOn(it[1])
        return true
    end
    if not InCombat() and type(DressUpItemLink) == "function" then
        DressUpItemLink("item:" .. tostring(it[1]) .. ":0:0:0:0:0:0:0")
    end
    return true
end

function CB.SrcLine(it)
    local k = it[2]
    local p3, p4 = it[3], it[4]
    if (p3 == nil or p3 == "") and (p4 == nil or p4 == "") then
        local gk, gp, gb = CB.GearSrc(it[1])
        if gk ~= nil and gk == k then
            p3 = gp
            if gb ~= nil and gb ~= "" then p4 = gb end
        end
    end
    if k == "b" then
        local zn = CB.SRC_NAME_ZH and CB.SRC_NAME_ZH[p3]
        if zn then p3 = zn end
        local zn4 = CB.SRC_NAME_ZH and CB.SRC_NAME_ZH[p4]
        if zn4 then p4 = zn4 end
        if p4 and p4 ~= "" then return tostring(p3) .. " · " .. tostring(p4) end
        return tostring(p3 or "")
    elseif k == "q" then
        if it[7] and it[7][2] then return "《" .. tostring(it[7][2]) .. "》" end
        if p3 ~= nil and p3 ~= "" then return T("任务奖励", "任务奖励") .. " · " .. tostring(p3) end
        return tostring(CB.KIND.q)
    elseif k == "c" then
        if p3 ~= nil and p3 ~= "" then return tostring(p3) end
        return T("专业制造", "专业制造")
    end
    if p3 ~= nil and p3 ~= "" then return tostring(p3) end
    return tostring(CB.KIND[k] or CB.KIND.n or "")
end

function CB.PaintTag(k, place)
    local kk = TagOf(k, place)
    local txt
    if kk == "r" then
        txt = T("团本", "团本")
    else
        txt = SRC_CHIP[k] or CB.KIND[k] or CB.KIND.n
    end
    local ink = (kk == "r" and CB.TAG_INK.b) or CB.TAG_INK[k] or CB.TAG_INK_N
    local hui = ns.hui
    if CB.boxChip and hui and hui.PaintSolidChip then
        hui.PaintSolidChip(CB.boxChip, txt, ink)
        CB.boxChip:ClearAllPoints()
        CB.boxChip:SetPoint("LEFT", CB.boxTitle, "RIGHT", CB.TAG_GAP, hui.ChipDY(14))
        CB.boxChip:Show()
        CB.boxTag:Hide()
    else
        CB.boxTag:SetText(txt)
        CB.boxTag:Show()
    end
end

function CB.MatTip(fr, on)
    if not GameTooltip then return end
    if not on then
        local ok, owner = pcall(GameTooltip.GetOwner, GameTooltip)
        if not (ok and owner and owner ~= fr) then
            pcall(GameTooltip.Hide, GameTooltip)
        end
        return
    end
    local id = fr and fr.__id
    if not (type(id) == "number" and id > 0) then return end
    pcall(GameTooltip.SetOwner, GameTooltip, fr, "ANCHOR_RIGHT")
    pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. tostring(id))
    pcall(GameTooltip.Show, GameTooltip)
end

local function FitTitle(metaTxt)
    local fs = CB.boxTitle
    if not fs then return end
    local cap = CB.BOX_IN_W
    local cw = 0
    if CB.boxChip and CB.boxChip:IsShown() then cw = CB.boxChip:GetWidth() or 0 end
    if type(cw) ~= "number" or cw <= 0 then cw = 0 end
    if cw > 0 then cap = cap - cw - CB.TAG_GAP end
    if cap < 80 then cap = 80 end
    local w = fs.GetStringWidth and fs:GetStringWidth() or 0
    if type(w) ~= "number" or w <= 0 then w = cap end
    w = w + 2
    if w > cap then w = cap end
    fs:SetWidth(w)
    CB.boxMeta:SetText("")
    CB.boxMeta:Hide()
    if type(metaTxt) ~= "string" or metaTxt == "" then return end
    local room = CB.BOX_IN_W - (w + CB.TAG_GAP + cw + 8)
    CB.boxMeta:SetText(metaTxt)
    local need = CB.boxMeta.GetStringWidth and CB.boxMeta:GetStringWidth() or 0
    if type(need) ~= "number" then need = 0 end
    if need > 0 and need <= room then
        CB.boxMeta:Show()
    else
        CB.boxMeta:SetText("")
    end
end

function CB.PaintSrc(it, zh)
    local box = CB.box
    if not it then
        box:Hide()
        return
    end
    box:Show()
    local dsc = CB.detChild
    local detKey = tostring(it[1])
    if CB.detKey ~= detKey then
        CB.detKey = detKey
        CB.matOpen = false
        if CB.detScroll then CB.detScroll:SetVerticalScroll(0) end
    end
    local k = it[2]
    local q = it[7]
    CB.PaintTag(k, it[3])
    CB.boxTitle:SetText(" ")
    CB.boxMeta:SetText("")
    CB.boxMeta:Hide()
    for i = 1, #CB.kv do
        local kv = CB.kv[i]
        kv.k:SetText(" ")
        kv.v:SetText(" ")
        kv.v:SetTextColor(_G.DF_NS.VisualComp.RGB(TXT[1], TXT[2], TXT[3]))
        kv.k:Hide()
        kv.v:Hide()
    end
    if CB.bossHit then CB.bossHit:Hide() end
    if CB.qmBt then CB.qmBt:Hide() end
    CB.matLb:Hide()
    if CB.matToggle then CB.matToggle:Hide() end
    for i = 1, #CB.mats do
        CB.mats[i].__id = nil
        CB.mats[i]:Hide()
    end
    for i = 1, 2 do CB.qrow[i]:SetText(" "); CB.qrow[i]:Hide(); CB.pin[i]:Hide() end
    CB.jump:Hide()
    CB.jump.__q = nil

    local place = (type(it[3]) == "string" and it[3] ~= "") and it[3] or ""
    local rows = {}
    local function KV(lb, val)
        if val ~= nil and val ~= "" then rows[#rows + 1] = { t = "kv", lb = lb, val = val } end
    end
    local function MATS(list)
        if #MatCells(list) > 0 then rows[#rows + 1] = { t = "mats", list = list } end
    end

    local isQuest = (k == "q" and q) and true or false
    if isQuest then
        CB.boxTitle:SetText("《" .. tostring(q[2] or "") .. "》")
        local meta = {}
        if q[3] and q[3] ~= "" then meta[#meta + 1] = "Lv" .. tostring(q[3]) end
        if q[4] and q[4] ~= "" then meta[#meta + 1] = tostring(q[4]) end
        FitTitle(#meta > 0 and table.concat(meta, " · ") or nil)
    else
        local ttl = place
        if k == "c" then
            local rec0 = RecipeOf(it[1])
            local pz0 = rec0 and PROF_ZH[rec0.slug] or nil
            if pz0 and pz0 ~= "" then
                ttl = format("%s · %s %d", pz0, T("技能", "技能"), tonumber(rec0.skill) or 0)
            elseif ttl == "" then
                ttl = T("专业制造", "专业制造")
            end
        elseif k == "q" then
            ttl = T("任务奖励", "任务奖励")
        elseif ttl == "" then
            if k == "w" then
                ttl = T("世界掉落", "世界掉落")
            elseif k == "n" then
                ttl = T("掉落", "掉落")
            else
                ttl = CB.KIND[k] or CB.KIND.n
            end
        end
        CB.boxTitle:SetText(ttl)
        FitTitle(nil)
        if k == "v" then
            local npc, mapID, vx, vy, isFac = CB.VendMark(it[1], place)
            if npc or isFac then
                local bt = CB.qmBt
                bt.__id = it[1]
                bt.__place = place
                bt.__map, bt.__vx, bt.__vy = mapID, vx, vy
                bt.__mark = function()
                    local n2, m2, x2, y2, f2 = CB.VendMark(bt.__id, bt.__place)
                    if n2 then
                        DG.MarkNPC(n2, { m2, x2, y2 })
                        if ns.PlaySound then pcall(ns.PlaySound, 1) end
                    elseif f2 then
                        if UIErrorsFrame and UIErrorsFrame.AddMessage then
                            pcall(UIErrorsFrame.AddMessage, UIErrorsFrame,
                                  T("未收录该阵营的军需官位置", "未收录该阵营的军需官位置"), 1, 0.4, 0.4)
                        end
                    end
                end
                bt:ClearAllPoints()
                bt:SetPoint("TOPRIGHT", box, "TOPRIGHT", -10, -5)
                bt:Show()
            end
        end
        if k == "q" then KV(T("地点", "地点"), place) end
        if k == "b" then
            KV(T("首领", "首领"), it[4] ~= "" and it[4] or T("该副本任意首领", "该副本任意首领"))
            if it[4] ~= "" then
                rows[#rows].boss = it[4]
            end
        end
        if k == "c" then
            local id = it[1]
            local open = AHOpen()
            local rec = RecipeOf(id)
            local total, unpriced = nil, 0
            if rec then
                MATS(rec.mats)
                local costTxt
                if open then
                    total, unpriced = MatCost(rec.mats)
                    if total and total > 0 and (unpriced or 0) == 0 then
                        costTxt = Money(total)
                    end
                end
                if not costTxt then costTxt = CB.PriceNote(unpriced) end
                KV(T("自造成本", "自造成本"), costTxt)
            end
            local ah = open and AHPriceOf(id) or nil
            KV(T("拍卖售价", "拍卖售价"), Money(ah) or CB.PriceNote(0))
            if ah and total and total > 0 and (unpriced or 0) == 0 then
                local diff = ah - total
                if diff >= 0 then
                    KV(T("差价", "差价"), (_G.DF_NS.VisualComp.Code("40d959")) .. T("省", "省") .. "|r " .. tostring(Money(diff) or ""))
                else
                    KV(T("差价", "差价"), (_G.DF_NS.VisualComp.Code("e0685a")) .. T("贵", "贵") .. "|r " .. tostring(Money(-diff) or ""))
                end
            end
        end
    end

    local TOP, ROW, QROW = 6, 26, 26
    local y0 = TOP
    local contentBottom = 0

    if isQuest then
        local qid = q[1]
        local function Row(i, lb, nm, loc, isStart)
            local fs = CB.qrow[i]
            local txt = (_G.DF_NS.VisualComp.Code("8a94a2")) .. lb .. "：|r"
            if nm and nm ~= "" then
                txt = txt .. (_G.DF_NS.VisualComp.Code("ffd479")) .. nm .. "|r"
                if loc and loc ~= "" then txt = txt .. (_G.DF_NS.VisualComp.Code("5a6472") .. " · |r" .. _G.DF_NS.VisualComp.Code("8a94a2")) .. loc .. "|r" end
            else
                txt = txt .. (_G.DF_NS.VisualComp.Code("5c6675")) .. T("未记录", "未记录") .. "|r"
            end
            fs:SetText(txt)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", dsc, "TOPLEFT", 10, -(y0 + (i - 1) * QROW))
            fs:SetWidth(math.max(80, box:GetWidth() - 78))
            fs:Show()
            local bt = CB.pin[i]
            if nm and nm ~= "" then
                bt:ClearAllPoints()
                bt:SetPoint("TOPRIGHT", dsc, "TOPRIGHT", -10, -(y0 + (i - 1) * QROW + 5))
                bt.__mark = function()
                    if not qid then return end
                    if isStart then
                        local sl = ns.DungeonQuestStartLoc and ns.DungeonQuestStartLoc[qid]
                        if sl then
                            DG.MarkNPC(tonumber(sl[1]), { tonumber(sl[3]), tonumber(sl[4]), tonumber(sl[5]) })
                            return
                        end
                    else
                        local en = ns.DungeonQuestEndNpc and ns.DungeonQuestEndNpc[qid]
                        if en then DG.MarkNPC(en) return end
                    end
                    if UIErrorsFrame and UIErrorsFrame.AddMessage then
                        pcall(UIErrorsFrame.AddMessage, UIErrorsFrame,
                              T("未收录该位置的地图，无法标记", "未收录该位置的地图"), 1, 0.4, 0.4)
                    end
                end
                bt:Show()
            end
        end
        Row(1, T("起始", "起始"), q[5], nil, true)
        Row(2, T("结束", "结束"), q[8], nil, false)
        contentBottom = y0 + 2 * QROW
        CB.jump:SetText(T("在搜索中查看此任务", "在搜索中查看此任务"))
        CB.jump.__q = { id = tonumber(q[1]) or q[1], kind = "quest", text = q[2] }
    else
        local cap = CB.MAT_PER_ROW
        if cap < 1 then cap = 1 end
        local kvIdx, y = 0, y0 - (((rows[1] and rows[1].t == "mats")) and 6 or 0)
        for _, r in ipairs(rows) do
            if r.t == "mats" then
                local cells = MatCells(r.list)
                local n = #cells
                local maxCells = cap * CB.MAT_ROWS
                if maxCells > CB.MAT_MAX then maxCells = CB.MAT_MAX end
                if maxCells < 1 then maxCells = 1 end
                local vis, over = n, 0
                if not CB.matOpen and n > CB.MAT_PREVIEW then
                    vis = CB.MAT_PREVIEW
                    over = 0
                elseif n > maxCells then
                    vis = maxCells - 1
                    over = n - vis
                end
                local blocks = vis
                if over > 0 then blocks = vis + 1 end
                local lines = math.ceil(blocks / cap)
                if lines < 1 then lines = 1 end
                CB.matLb:ClearAllPoints()
                CB.matLb:SetPoint("LEFT", CB.mats[1].nm, "LEFT",
                                  -(CB.MAT_X + CB.MAT_NAME_X - 10), 0)
                CB.matLb:Show()
                if n > CB.MAT_PREVIEW then
                    local tg = CB.matToggle
                    tg:ClearAllPoints()
                    tg:SetPoint("LEFT", CB.matLb, "RIGHT", 5, 0)
                    tg.txt:SetText(CB.matOpen and T("收起", "收起") or T("展开", "展开"))
                    tg.txt:SetTextColor(_G.DF_NS.VisualComp.RGB(GREY[1], GREY[2], GREY[3]))
                    tg:Show()
                else
                    CB.matToggle:Hide()
                end
                for i = 1, CB.MAT_MAX do
                    local fr = CB.mats[i]
                    local cell = (i <= vis) and cells[i] or nil
                    local show = false
                    if cell then
                        fr.ic:Show()
                        fr.ic:SetTexture(ItemIcon(cell.id))
                        fr.nm:SetText(NameOf(cell.id))
                        if cell.cnt > 1 then
                            fr.cnt:SetText(TIMES .. tostring(cell.cnt))
                            fr.cnt:Show()
                        else
                            fr.cnt:SetText("")
                            fr.cnt:Hide()
                        end
                        fr.__id = cell.id
                        show = true
                    elseif over > 0 and i == vis + 1 then
                        fr.ic:Hide()
                        fr.nm:SetText("…+" .. tostring(over))
                        fr.cnt:SetText("")
                        fr.cnt:Hide()
                        fr.__id = nil
                        show = true
                    end
                    if show then
                        local cellW = CB.MAT_W
                        if i == blocks and (i - 1) % cap == 0 then
                            cellW = CB.MAT_W * 2 + CB.MAT_GAP
                        end
                        fr:SetWidth(cellW)
                        fr.nm:SetWidth(math.max(28, cellW - CB.MAT_NAME_X - CB.MAT_CNT_W - 5))
                        local topOff = y + math.floor((i - 1) / cap) * CB.MAT_ROW_H - CB.MAT_TEXT_DY
                        if topOff < 0 then topOff = 0 end
                        fr:ClearAllPoints()
                        fr:SetPoint("TOPLEFT", dsc, "TOPLEFT",
                                    CB.MAT_X + ((i - 1) % cap) * CB.MAT_PITCH, -topOff)
                        fr:Show()
                    else
                        fr.__id = nil
                        fr:Hide()
                    end
                end
                y = y + (lines - 1) * CB.MAT_ROW_H + ROW + 6
            else
                kvIdx = kvIdx + 1
                local kv = CB.kv[kvIdx]
                if kv then
                    kv.k:SetText(r.lb)
                    kv.k:ClearAllPoints()
                    kv.k:SetPoint("TOPLEFT", dsc, "TOPLEFT", 10, -y)
                    kv.k:Show()
                    kv.v:SetText(r.val)
                    kv.v:ClearAllPoints()
                    kv.v:SetPoint("TOPLEFT", kv.k, "TOPLEFT", CB.LABEL_W, 0)
                    kv.v:SetWidth(CB.VAL_W)
                    kv.v:Show()
                    if r.boss then
                        local slug, en = CB.BossMapOf(place, r.boss)
                        if slug and en then
                            kv.v:SetTextColor(_G.DF_NS.VisualComp.RGB(1.00, 0.86, 0.40))
                            local bob = CB.bossHit
                            bob.__dz = place
                            bob.__boss = r.boss
                            bob.__txt = kv.v
                            bob:ClearAllPoints()
                            bob:SetPoint("TOPLEFT", kv.v, "TOPLEFT", -2, 3)
                            local sw = kv.v.GetStringWidth and kv.v:GetStringWidth() or 60
                            if type(sw) ~= "number" or sw <= 0 then sw = 60 end
                            if sw > CB.BOX_IN_W then sw = CB.BOX_IN_W end
                            bob:SetSize(math.max(30, sw + 6), 18)
                            bob:Show()
                        end
                    end
                end
                y = y + ROW
            end
        end
        contentBottom = y
        local boss = nil
        if k == "b" and type(it[4]) == "string" and it[4] ~= "" then
            boss = BossNpcOf(it[4])
        end
        if boss then
            CB.jump:SetText(T("在搜索中查看该首领", "在搜索中查看该首领"))
            CB.jump.__q = { id = boss, kind = "npc", text = it[4] }
        else
            CB.jump:SetText(k == "b" and T("在搜索中查看该首领", "在搜索中查看该首领")
                or T("在搜索中查看该物品", "在搜索中查看该物品"))
            CB.jump.__q = { id = it[1], kind = "item", text = NameOf(it[1]) }
        end
    end
    CB.jump:ClearAllPoints()
    CB.jump:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", 10, 9)
    CB.jump:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -10, 9)
    CB.jump:Show()
    if dsc then
        local w = (CB.detScroll and CB.detScroll:GetWidth()) or 0
        if type(w) ~= "number" or w < 40 then w = (box:GetWidth() or 200) end
        dsc:SetWidth(w)
        CB.__detContentH = contentBottom
        local viewH = (CB.detScroll and CB.detScroll:GetHeight()) or 0
        if type(viewH) ~= "number" then viewH = 0 end
        dsc:SetHeight(math.max(contentBottom, 1))
        local maxS = math.max(0, contentBottom - viewH)
        local cur = (CB.detScroll and CB.detScroll:GetVerticalScroll()) or 0
        if type(cur) ~= "number" then cur = 0 end
        if cur > maxS and CB.detScroll then CB.detScroll:SetVerticalScroll(maxS) end
    end
end

local RT = {}
CB.Route = RT

RT.SLOT_W = 64
RT.PAD = 8
RT.GAP = 6
RT.LINE_H = 30
RT.CHIP_H = 28
RT.HDR_Y = 30
RT.SCROLL_Y = 52
RT.CHIP_MAX = 150
RT.LABEL_MAX = 20
RT.MORE_MAX = 90
RT.RANK = { "S", "A", "B", "C", "D" }
RT.SRC_SHORT = { q = "任务", c = "专业", b = "副本", v = "商人", w = "世界", r = "稀有", n = "未知" }
RT.SRC_NEUTRAL = {
    q = { 0.90, 0.86, 0.70 },
    c = { 0.85, 0.70, 0.55 },
    b = { 0.70, 0.80, 0.88 },
    v = { 0.66, 0.84, 0.76 },
    w = { 0.78, 0.78, 0.82 },
    r = { 0.80, 0.72, 0.86 },
    n = { 0.72, 0.74, 0.78 },
}
RT.SLOT_ORDER = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist",
                  "legs", "feet", "finger", "trinket", "main", "off", "ranged" }

RT.SRC_COLS = {
    { key = "q", label = T("任务", "任务") },
    { key = "c", label = T("专业制作", "专业制作") },
    { key = "b", label = T("副本", "副本") },
    { key = "v", label = T("声望·商人", "声望·商人") },
    { key = "w", label = T("稀有·世界", "稀有·世界"), wide = true },
}
RT.TIER_COLS = {
    { key = 5, label = "D" },
    { key = 4, label = "C" },
    { key = 3, label = "B" },
    { key = 2, label = "A" },
    { key = 1, label = "S" },
}

RT.slotIdx = {}
do
    local n = 0
    for _, k in ipairs(CB.SLOT_LEFT) do n = n + 1 RT.slotIdx[k] = n end
    for _, k in ipairs(CB.SLOT_RIGHT) do n = n + 1 RT.slotIdx[k] = n end
end

function CB.__BuildRouteBody(fr)
    local rt = CreateFrame("Frame", nil, fr)
    rt:Hide()
    RT.frame = rt

    RT.btnSrc = NewButton(rt, T("获取途径", "获取途径"), 84, 20, 12)
    RT.btnSrc:SetPoint("TOPLEFT", rt, "TOPLEFT", RT.PAD, -4)
    RT.btnTier = NewButton(rt, T("强度阶梯", "强度阶梯"), 84, 20, 12)
    RT.btnTier:SetPoint("TOPLEFT", RT.btnSrc, "TOPLEFT", 90, 0)
    RT.btnUnow = NewButton(rt, T("只看未拥有", "只看未拥有"), 96, 20, 12)
    RT.btnUnow:SetPoint("TOPLEFT", RT.btnTier, "TOPLEFT", 90, 0)
    RT.btnSrc:SetScript("OnClick", function() CB.routeGroup = "source" CB.PaintRoute() end)
    RT.btnTier:SetScript("OnClick", function() CB.routeGroup = "tier" CB.PaintRoute() end)
    RT.btnUnow:SetScript("OnClick", function() CB.routeUnowned = not CB.routeUnowned CB.PaintRoute() end)
    coroutine.yield()

    RT.hdr = {}
    for i = 1, 6 do
        local fs = MakeFS(rt, 12, GREY, "CENTER")
        fs:SetWordWrap(false)
        fs:Hide()
        RT.hdr[i] = fs
    end
    coroutine.yield()

    local sc = CreateFrame("ScrollFrame", nil, rt)
    sc:SetPoint("TOPLEFT", rt, "TOPLEFT", 0, -RT.SCROLL_Y)
    sc:SetPoint("BOTTOMRIGHT", rt, "BOTTOMRIGHT", 0, 0)
    if sc.SetClipsChildren then sc:SetClipsChildren(true) end
    sc:EnableMouseWheel(true)
    sc:SetScript("OnMouseWheel", function(_, d) CB.RouteWheel(d) end)
    local ch = CreateFrame("Frame", nil, sc)
    ch:SetSize(1, 10)
    ch:EnableMouseWheel(true)
    ch:SetScript("OnMouseWheel", function(_, d) CB.RouteWheel(d) end)
    sc:SetScrollChild(ch)
    RT.scroll = sc
    RT.child = ch

    RT.seps = {}
    for i = 1, 20 do
        local tx = ch:CreateTexture(nil, "ARTWORK")
        tx:SetColorTexture(1, 1, 1, 0.08)
        tx:SetHeight(1)
        tx:Hide()
        RT.seps[i] = tx
    end
    coroutine.yield()

    RT.expCard = CreateFrame("Frame", nil, ch)
    if ns.hui and ns.hui.BuildRoundedBG then
        pcall(ns.hui.BuildRoundedBG, RT.expCard, 6, { 1, 1, 1, 0.10 }, "both", true, 1)
    else
        local ecbg = RT.expCard:CreateTexture(nil, "BACKGROUND")
        ecbg:SetAllPoints()
        ecbg:SetColorTexture(1, 1, 1, 0.10)
    end
    RT.expCard:Hide()
    coroutine.yield()

    RT.labels = {}
    for i = 1, RT.LABEL_MAX do
        local bt = CreateFrame("Button", nil, ch, "BackdropTemplate")
        bt:RegisterForClicks("LeftButtonUp")
        Card(bt, 5, 1)
        bt.nm = MakeFS(bt, 12, TXT, "LEFT")
        bt.nm:SetWordWrap(false)
        bt.nm:SetPoint("LEFT", bt, "LEFT", 10, 0)
        bt:SetScript("OnClick", function(self)
            if CB.routeExp == self.__slot then
                CB.routeExp = nil
            else
                CB.routeExp = self.__slot
            end
            CB.PaintRoute()
        end)
        bt:Hide()
        RT.labels[i] = bt
        if i % 8 == 0 then coroutine.yield() end
    end

    RT.chips = {}
    for i = 1, RT.CHIP_MAX do
        local bt = CreateFrame("Button", nil, ch, "BackdropTemplate")
        bt:RegisterForClicks("LeftButtonUp")
        Card(bt, 5, 1)
        bt.ic = bt:CreateTexture(nil, "ARTWORK")
        bt.ic:SetSize(20, 20)
        bt.ic:SetPoint("BOTTOMLEFT", bt, "BOTTOMLEFT", 4, 3)
        bt.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        bt.ic:SetTexture(FALLBACK_ICON)
        bt.rk = MakeFS(bt, 20, C_WHITE, "CENTER")
        bt.rk:SetPoint("CENTER", bt.ic, "CENTER", 0, 0)
        bt.__rfont = bt.rk:GetFont()
        if bt.__rfont then bt.rk:SetFont(bt.__rfont, 20, "OUTLINE") end
        bt.nm = MakeFS(bt, 13, TXT, "LEFT")
        bt.nm:SetWordWrap(false)
        bt.nm:SetPoint("LEFT", bt, "LEFT", 28, -2)
        bt:SetScript("OnEnter", function(self) CB.Tip(self, true) end)
        bt:SetScript("OnLeave", function(self) CB.Tip(self, false) end)
        bt:SetScript("OnClick", function(self, button)
            if CB.ModClick(self, button) then return end
            local slot = self.__slot
            if slot and RT.slotIdx[slot] then
                CB.slotIdx = RT.slotIdx[slot]
            end
            local rec = self.__it
            if rec then CB.__routeJump = rec[1] end
            CB.optAuto = false
            CB.optFocus = nil
            CB.view = "overview"
            CB.Paint()
        end)
        bt:Hide()
        RT.chips[i] = bt
        if i % 5 == 0 then coroutine.yield() end
    end

    RT.mores = {}
    for i = 1, RT.MORE_MAX do
        local mb = NewButton(ch, "+1", 28, 20, 12)
        mb:SetScript("OnClick", function(self)
            if self.__slot then
                CB.routeExp = self.__slot
                CB.PaintRoute()
            end
        end)
        mb:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            GameTooltip:AddLine(T("展开", "展开"),_G.DF_NS.VisualComp.RGB( 1, 0.82, 0))
            GameTooltip:AddLine(format(T("还有 %d 件同部位装备，点击展开", "还有 %d 件同部位装备，点击展开"), self.__n or 0),_G.DF_NS.VisualComp.RGB( 0.88, 0.88, 0.88))
            GameTooltip:Show()
        end)
        mb:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        mb:Hide()
        RT.mores[i] = mb
        if i % 4 == 0 then coroutine.yield() end
    end
    RT.building = false
    RT.built = true
    if CB.view == "route" then pcall(CB.ShowRoute) end
end

function CB.BuildRouteUI()
    if RT.built or RT.building then return end
    local fr = CB.frame
    if not fr then return end
    RT.building = true
    ns.ClassPhased(24, coroutine.create(function() CB.__BuildRouteBody(fr) end))
end

function CB.RouteWheel(d)
    local sc = RT.scroll
    local ch = RT.child
    if not (sc and ch) then return end
    local vh = sc:GetHeight() or 0
    local chh = ch:GetHeight() or 0
    local maxs = math.max(0, chh - vh)
    local s = (sc:GetVerticalScroll() or 0) - (d or 0) * 48
    if s < 0 then s = 0 elseif s > maxs then s = maxs end
    sc:SetVerticalScroll(s)
end

function CB.RouteRows(slot)
    local R = CB.RankList(CB.slug, CB.skey, slot)
    if type(R) ~= "table" then return nil end
    local out = {}
    for i = 1, #R do
        local r = R[i]
        local id = (type(r) == "table") and tonumber(r[1]) or nil
        local tier = (type(r) == "table") and tonumber(r[2]) or 5
        if id and CB.Resolvable(id) and CB.ClassUsable(id) then
            local q, lv = CB.ItemMeta(id)
            local k, pl, bs = CB.GearSrc(id)
            local rec = { id, k or "n", pl or "", bs or "", (lv and lv > 0) and lv or "", q }
            rec[CB.TIER_F] = tier
            out[#out + 1] = rec
        end
    end
    return out
end

function CB.RouteColItems(list, col)
    local out = {}
    if CB.routeGroup == "tier" then
        for i = 1, #list do
            if (list[i][CB.TIER_F] or 5) == col.key then out[#out + 1] = list[i] end
        end
    else
        for i = 1, #list do
            local k = list[i][2]
            local hit
            if col.wide then
                hit = (k == "w" or k == "r" or k == "n")
            else
                hit = (k == col.key) or (col.key == "b" and k == "r")
            end
            if hit then out[#out + 1] = list[i] end
        end
    end
    table.sort(out, function(a, b) return (a[CB.TIER_F] or 5) < (b[CB.TIER_F] or 5) end)
    return out
end

function CB.PaintRouteChip(bt, rec, idx)
    local tier = tonumber(rec[CB.TIER_F]) or 5
    local k = rec[2]
    if DG and DG.RequestItem and type(rec[1]) == "number" then pcall(DG.RequestItem, rec[1]) end
    bt.ic:SetTexture(ItemIcon(rec[1]))
    bt.nm:SetText(NameOf(rec[1]))
    local cr, cg, cb = QColor(rec[6])
    local owned = CB.Owned(rec[1])
    if owned then
        bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr * 0.6 + 0.15, cg * 0.6 + 0.15, cb * 0.6 + 0.15))
    else
        bt.nm:SetTextColor(_G.DF_NS.VisualComp.RGB(cr, cg, cb))
    end
    if CB.routeGroup == "tier" then
        local ink = RT.SRC_NEUTRAL[k] or RT.SRC_NEUTRAL.n
        bt.rk:SetText(RT.SRC_SHORT[k] or "未知")
        bt.rk:SetTextColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
        if bt.__rfont then bt.rk:SetFont(bt.__rfont, 11, "OUTLINE") end
    else
        local ink = CB.TIER_INK[tier] or CB.TIER_INK[5]
        bt.rk:SetText(RT.RANK[tier] or "")
        bt.rk:SetTextColor(_G.DF_NS.VisualComp.RGB(ink[1], ink[2], ink[3]))
        if bt.__rfont then bt.rk:SetFont(bt.__rfont, 20, "OUTLINE") end
    end
    if tier <= 1 then
        if not bt.__glowPieces and ns.hui and type(ns.hui.SkinShadow) == "function" then
            local ok, v = pcall(ns.hui.SkinShadow, bt, 8, 0.85)
            if ok and type(v) == "table" then bt.__glowPieces = v end
        end
        if type(bt.__glowPieces) == "table" then
            for gi = 1, #bt.__glowPieces do
                local t = bt.__glowPieces[gi]
                pcall(t.SetVertexColor, t,_G.DF_NS.VisualComp.RGB( 1.0, 0.82, 0.0))
                if t.SetAlpha then t:SetAlpha(0.85) end
                t:Show()
            end
        end
    elseif type(bt.__glowPieces) == "table" then
        for gi = 1, #bt.__glowPieces do bt.__glowPieces[gi]:Hide() end
    end
    bt.__it = rec
    bt.__idx = idx
    bt:SetAlpha(owned and 0.55 or 1)
    bt:Show()
end

function CB.PaintRoute()
    local rt = RT.frame
    if not (rt and CB.slug) then return end
    local W = rt:GetWidth() or TT.RIGHT_W
    local cols = (CB.routeGroup == "tier") and RT.TIER_COLS or RT.SRC_COLS
    local colw = math.floor((W - 2 * RT.PAD - RT.SLOT_W - 5 * RT.GAP) / 5)
    if colw < 70 then colw = 70 end
    RT.COLW = colw

    SetButtonSelected(RT.btnSrc, CB.routeGroup == "source", "tab")
    SetButtonSelected(RT.btnTier, CB.routeGroup == "tier", "tab")
    SetButtonSelected(RT.btnUnow, CB.routeUnowned and true or false, "tab")

    local hdr = RT.hdr
    hdr[1]:ClearAllPoints()
    hdr[1]:SetPoint("TOPLEFT", rt, "TOPLEFT", RT.PAD, -RT.HDR_Y)
    hdr[1]:SetWidth(RT.SLOT_W)
    hdr[1]:SetText(T("部位", "部位"))
    hdr[1]:Show()
    for ci = 1, 5 do
        local x = RT.PAD + RT.SLOT_W + RT.GAP + (ci - 1) * (colw + RT.GAP)
        local fs = hdr[ci + 1]
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", rt, "TOPLEFT", x, -RT.HDR_Y)
        fs:SetWidth(colw)
        fs:SetText(cols[ci].label)
        fs:Show()
    end

    local y = 0
    local chipN = 0
    local moreN = 0
    local sepN = 0
    local slotN = 0
    local expShown = false
    for _, slot in ipairs(RT.SLOT_ORDER) do
        local list = CB.RouteRows(slot)
        if list then
            local colItems = {}
            local lines = 1
            local exp = (CB.routeExp == slot)
            for ci = 1, 5 do
                colItems[ci] = CB.RouteColItems(list, cols[ci])
                if exp and #colItems[ci] > lines then lines = #colItems[ci] end
            end
            if exp and RT.expCard then
                expShown = true
                RT.expCard:ClearAllPoints()
                RT.expCard:SetPoint("TOPLEFT", RT.child, "TOPLEFT", RT.PAD - 4, -(y - 4))
                RT.expCard:SetSize(math.max(60, W - 2 * RT.PAD + 8), lines * RT.LINE_H + 6)
                RT.expCard:SetFrameLevel((RT.child:GetFrameLevel() or 1) - 1)
                RT.expCard:Show()
            end
            slotN = slotN + 1
            sepN = sepN + 1
            local sep = RT.seps and RT.seps[sepN]
            if sep then
                sep:ClearAllPoints()
                sep:SetPoint("TOPLEFT", RT.child, "TOPLEFT", RT.PAD, -(y - 1))
                sep:SetSize(math.max(40, W - 2 * RT.PAD), 1)
                sep:Show()
            end
            local lb = RT.labels[slotN]
            if lb then
                lb:ClearAllPoints()
                lb:SetPoint("TOPLEFT", RT.child, "TOPLEFT", RT.PAD, -y)
                lb:SetSize(RT.SLOT_W, lines * RT.LINE_H)
                lb:SetFrameLevel((RT.child:GetFrameLevel() or 1) + 2)
                lb.__slot = slot
                lb.nm:SetText(CB.SLOT_ZH[slot] or slot)
                lb.nm:SetWidth(RT.SLOT_W - 16)
                lb:Show()
            end
            local prevY = {}
            for ci = 1, 5 do
                local arr = colItems[ci]
                local count = exp and #arr or (#arr > 0 and 1 or 0)
                local extra = 0
                if (not exp) and #arr > 1 then extra = #arr - 1 end
                local cwid = colw
                if extra > 0 then cwid = colw - 34 end
                prevY[ci] = y
                for li = 1, count do
                    local rec = arr[li]
                    if rec then
                        local owned = CB.Owned(rec[1])
                        if not (CB.routeUnowned and owned) then
                            chipN = chipN + 1
                            local bt = RT.chips[chipN]
                            if bt then
                                local x = RT.PAD + RT.SLOT_W + RT.GAP + (ci - 1) * (colw + RT.GAP)
                                local yy = y + (li - 1) * RT.LINE_H
                                bt:ClearAllPoints()
                                bt:SetPoint("TOPLEFT", RT.child, "TOPLEFT", x, -(yy + 2))
                                bt:SetSize(cwid, RT.CHIP_H)
                                bt:SetFrameLevel((RT.child:GetFrameLevel() or 1) + 2)
                                bt.__slot = slot
                                CB.PaintRouteChip(bt, rec, ((li - 1) * 5) + ci)
                                bt.nm:SetWidth(math.max(24, cwid - 32))
                                prevY[ci] = yy
                            end
                        end
                    end
                end
                if extra > 0 then
                    moreN = moreN + 1
                    local mb = RT.mores[moreN]
                    if mb then
                        local x = RT.PAD + RT.SLOT_W + RT.GAP + (ci - 1) * (colw + RT.GAP)
                        mb:ClearAllPoints()
                        mb:SetPoint("TOPLEFT", RT.child, "TOPLEFT", x + colw - 30, -(prevY[ci] + 4))
                        mb:SetSize(28, 20)
                        mb:SetFrameLevel((RT.child:GetFrameLevel() or 1) + 3)
                        mb.__slot = slot
                        mb.__n = extra
                        mb:SetText("+" .. tostring(extra))
                        SetButtonSelected(mb, true, "tab")
                        mb:Show()
                    end
                end
            end
            y = y + lines * RT.LINE_H + 2
        end
    end
    for i = slotN + 1, RT.LABEL_MAX do RT.labels[i]:Hide() end
    for i = chipN + 1, RT.CHIP_MAX do RT.chips[i]:Hide() end
    if RT.mores then
        for i = moreN + 1, RT.MORE_MAX do RT.mores[i]:Hide() end
    end
    if RT.seps then
        for i = sepN + 1, #RT.seps do RT.seps[i]:Hide() end
    end
    if RT.expCard and not expShown then RT.expCard:Hide() end
    local cw = (RT.scroll and RT.scroll:GetWidth()) or W
    RT.child:SetWidth(cw)
    RT.child:SetHeight(math.max(y + 4, 1))
    if CB.routeExp == nil and RT.scroll then RT.scroll:SetVerticalScroll(0) end
end

function CB.BuildViewButtons()
    if CB.btnOverview then return end
    local fr = CB.frame
    if not fr then return end
    local b1 = NewButton(fr, T("列表", "列表"), 64, 22, 12)
    b1:SetPoint("TOPRIGHT", fr, "TOPRIGHT", -72, -2)
    b1:SetFrameLevel((fr:GetFrameLevel() or 1) + 25)
    b1:SetScript("OnClick", function() CB.view = "overview" CB.Paint() end)
    CB.btnOverview = b1
    local b2 = NewButton(fr, T("总览", "总览"), 64, 22, 12)
    b2:SetPoint("TOPRIGHT", fr, "TOPRIGHT", -4, -2)
    b2:SetFrameLevel((fr:GetFrameLevel() or 1) + 25)
    b2:SetScript("OnClick", function() CB.view = "route" CB.Paint() end)
    CB.btnRoute = b2
end

function CB.PaintViewButtons()
    if CB.btnOverview then SetButtonSelected(CB.btnOverview, CB.view ~= "route", "tab") end
    if CB.btnRoute then SetButtonSelected(CB.btnRoute, CB.view == "route", "tab") end
end

function CB.HideRoute()
    if RT.frame then RT.frame:Hide() end
end

function CB.ShowRoute()
    local fr = CB.frame
    if not fr then return end
    CB.BuildRouteUI()
    if CB.selRow then CB.selRow:Hide() end
    if CB.optView then CB.optView:Hide() end
    if CB.optTrack then CB.optTrack:Hide() end
    if CB.box then CB.box:Hide() end
    if CB.empty then CB.empty:Hide() end
    for i = 1, CB.MAX_SLOT do if CB.slots[i] then CB.slots[i]:Hide() end end
    for i = 1, CB.MAX_OPT do if CB.opts[i] then CB.opts[i]:Hide() end end
    local rt = RT.frame
    if not rt then return end
    rt:ClearAllPoints()
    rt:SetPoint("TOPLEFT", fr, "TOPLEFT", 0, 0)
    rt:SetSize(fr:GetWidth(), fr:GetHeight())
    rt:Show()
    if RT.built then CB.PaintRoute() end
end

local nameWatch = CreateFrame("Frame")
local NAME_WATCH_MS = 0.25
local nameWait = 0
local NAME_MAX_ROUNDS = 6

local function NamePending()
    if not CB.__nameMiss then return false end
    if (CB.__nameRounds or 0) >= NAME_MAX_ROUNDS then
        CB.__nameMiss = nil
        CB.__nameRounds = nil
        return false
    end
    return true
end

local function NameTick(_, dt)
    if not NamePending() then
        CB.__nameArmed = nil
        nameWait = 0
        nameWatch:SetScript("OnUpdate", nil)
        return
    end
    nameWait = nameWait + (dt or 0)
    if nameWait < NAME_WATCH_MS then return end
    nameWait = 0
    if CB.built and PageLive() then
        CB.__nameRounds = (CB.__nameRounds or 0) + 1
        CB.__nameMiss = nil
        pcall(CB.Paint)
    else
        CB.__nameMiss = nil
    end
end

local function ArmNameTicker()
    if CB.__nameArmed then return end
    CB.__nameArmed = true
    CB.__nameRounds = 0
    nameWait = 0
    nameWatch:SetScript("OnUpdate", NameTick)
end

local function NameArrived()
    if not CB.__nameMiss then return end
    if not (CB.built and PageLive()) then
        CB.__nameMiss = nil
        return
    end
    CB.__nameMiss = nil
    CB.__nameRounds = 0
    ArmNameTicker()
end

CB.NameBecameAvailable = NameOK

local function ReviveOnItem(id)
    if not id then return end
    if not NAME_FAIL[id] then return end
    local ok, nm = pcall(function()
        local a = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
        if type(a) == "string" and a ~= "" then return a end
        local b = GetItemInfo and select(1, GetItemInfo(id))
        if type(b) == "string" and b ~= "" then return b end
        return nil
    end)
    if not (ok and type(nm) == "string" and nm ~= "") then return end
    NameOK(id)
    if CB.built and PageLive() and not CB.__nameMiss then
        CB.__nameMiss = true
        CB.__nameRounds = 0
        ArmNameTicker()
    end
end

nameWatch:SetScript("OnEvent", function(_, event, arg1)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        if type(arg1) == "number" then
            pcall(ReviveOnItem, arg1)
        end
        return
    end
    NameArrived()
end)

if ns.BagBus and type(ns.BagBus.OnItemData) == "function" then
    ns.BagBus.OnItemData("ClassCombat.nameItem", function(_, idMap)
        if type(idMap) ~= "table" then return end
        for id in pairs(idMap) do
            if type(id) == "number" then pcall(ReviveOnItem, id) end
        end
    end)
else
    nameWatch:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    nameWatch:RegisterEvent("ITEM_DATA_LOAD_RESULT")
end
